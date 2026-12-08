unit MemoryExt;

interface

Uses
  UExtDesigner, Classes, USystem,
  IntTypes, SystemPlus, DataSources, UMemorySet, EnvOptionsForm, CorpusModel;

Type
  TMemoryAccess = (maRead, maWrite, maHide);
  TMemoryClass  = (mcRegister, mcFlag, mcBit, mcMemory);
  TMemoryAccessSet = set of TMemoryAccess;
  TMemoryClassSet  = set of TMemoryClass;
  TMemoryOptions = packed record
    MemAccess  : TMemoryAccessSet;
    MemClass   : TMemoryClass;
  end;

  TMemory = class(TPublic, IMemory)
    Next       : TMemory; // ƒл€ организации списка (удал€ютс€ все)
    fName      : string;          // memory name   (for view)
    fPointer   : string;          // pointer name
    Options    : TMemoryOptions;  // memory options
    MOptions   : integer;         // Model memory options

    BitAddr    : integer;         // address of memory in DS (bits)
    BitSize    : integer;         // size (in bit)
    BitOffset  : integer;         // start address (FisAddr = LogAddr - BitOffsett)
    BitPerWord : integer;
    BitAdd     : integer;         // BitAddr - BitOffset

    Corpus     : TDLLLinker;      // owner
    DS         : TMemoryDataSource;
    Bits       : TBitArray;       // DS.ROMemory - copied for access optimization
    MemIndex   : integer;         // index in Corpus.Mems

    ViewTime,ViewSubTime : comp;
    ViewTable  : TBitArray;       // setted by SetViewTime from DS

    procedure   SetName(const aName: string);
    property    Name: string read fName write SetName;
    destructor  destroy; override;
    constructor CreateNew(aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; aCorpus: TDLLLinker);
    constructor CreateReg(aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; aCorpus: TDLLLinker; aBuffer: pointer);
    constructor CreateMap(aMap: TMemory; aName: PChar; aBitAddr, aBitSize, aBitOffset, aBPW: integer; aOptions: word);

    procedure   Map(aName: PChar; aBitAddr, aBitSize, aBitOffset, aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;

    function    LoadFromFile(aFileName: PChar):boolean;               stdcall;
    function    GetPtr:pointer;                                       stdcall;// Return first byte ptr for direct access

    procedure   ReadBits  (aBitAddr, aBitSize: integer; aDst: pointer); stdcall;
    procedure   Readln    (aDst: pointer);                              stdcall;  // read all!
    procedure   ReadStr   (aBitAddr, aBitCount: integer; aDst: PChar);  stdcall;
    procedure   WriteBits (aBitAddr, aBitSize: integer; aSrc: pointer); stdcall;
    procedure   WriteBytes(aByteAddr, aByteSize: integer; aSrc: pointer);stdcall;
    procedure   Writeln (aSrc: pointer);                              stdcall; // write all!
    procedure   WriteStr(aBitAddr, aBitCount: integer; aSrc: PChar);  stdcall;

    procedure   ClearViewTime;
    procedure   SetViewTime      (aTime,aSubTime : TTime);                             stdcall;
    procedure   ReadBitsTraced   (aBitAddr,aBitSize : integer; aDest : pointer);       stdcall;
    procedure   ReadBitsStrTraced(aBitAddr,aBitSize : integer; aDest : pChar);         stdcall;
    {$IFDEF Debug}
    procedure   AboutMyself(D : TStrings); override;
    {$ENDIF}
    procedure   AddToHeap; // добавить в список автоудалени€
    class procedure FreeList(aList: TMemory);
    Procedure   SetTraced(F : boolean); //stdcall;
    function    GetTraced : boolean; stdcall;

    function    GetPathAsNames : string;
    function    GetPathAsString : string;
    procedure   SetPointerName(P : PChar); stdcall;
  end;

implementation

uses
  SysUtils, ModelingSession, UDebug, UVHDLBuilder, UMessageWindow;

// конвертирует опции пам€ти (выданные моделью) во внутреннее представление
procedure ConvOptions(aSrc: word; var sDest: TMemoryOptions);
const a: array[0..3] of TMemoryClass = (mcRegister, mcFlag, mcBit, mcMemory);
begin
  with sDest do
    begin
      MemAccess := [];
      if aSrc and atRead <>0 then include(MemAccess, maRead);
      if aSrc and atWrite<>0 then include(MemAccess, maWrite);
      if aSrc and atHide <>0 then include(MemAccess, maHide);
      MemClass:=a[aSrc and $F];
    end;
end;

procedure   TMemory.SetName(const aName: string);
begin
  fName := aName;
  {$IFNDEF NoValue}
  if (CompareText(aName,'PC')=0) or (CompareText(aName,'IP')=0) then ValueAsPC:=Self
    else
  if CompareText(aName,'SP')=0 then ValueAsSP:=Self;
  {$ENDIF}
end;

destructor  TMemory.destroy;
begin
  ViewTable.Detach{$IFDEF DInfo}(Self){$ENDIF};
  DS.Detach{$IFDEF DInfo}(Self){$ENDIF};
  if Assigned(Corpus) then Corpus.Mems.Delete(MemIndex);
  inherited;
end;

const
  ZeroFill : TMemorySet = (SType:mtByte; Constant:0);

constructor TMemory.CreateNew(aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; aCorpus: TDLLLinker);
var F: ^TMemorySet;
begin
  inherited Create;
  AddToHeap;
  Name       := aName;
  MOptions   := aOptions;
  if MOptions and atClassMask = 0 then MOptions:=MOptions or atClassMask;
  ConvOptions(aOptions, Options);
  BitAddr    := 0;
  BitSize    := aBitSize;
  BitOffset  := aBitOffset;
  BitAdd     := BitAddr-BitOffset;
  BitPerWord := aBPW;
  Corpus     := aCorpus;
  if Assigned(Corpus) then F := @aCorpus.FillType else F := @ZeroFill;
  DS         := TMemoryDataSource.Create(aBitSize, EnvOptionsForm.Options.SaveTrace, nil, true, F^);
  DS.Attach{$IFDEF DInfo}(Self){$ENDIF};
  Bits       := DS.ROMemory;
  if assigned(Corpus) then MemIndex   := Corpus.Mems.Add(self);
//  SetPointerName('PC');
end;

constructor TMemory.CreateReg(aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; aCorpus: TDLLLinker; aBuffer: pointer);
var F: ^TMemorySet;
begin
  inherited Create;
  AddToHeap;
  Name       := aName;
  ConvOptions(aOptions, Options);
  BitAddr    := 0;
  BitSize    := aBitSize;
  BitOffset  := aBitOffset;
  BitAdd     := BitAddr-BitOffset;
  BitPerWord := aBPW;
  Corpus     := aCorpus;
  Bits       := TBitArray.CreateAt(aBuffer, aBitSize);
  if Assigned(Corpus) then F := @aCorpus.FillType else F := @ZeroFill;;
  DS         := TMemoryDataSource.Create(aBitSize, EnvOptionsForm.Options.SaveTrace, Bits, true, F^);
  DS.Attach{$IFDEF DInfo}(Self){$ENDIF};
  if assigned(Corpus) then MemIndex   := Corpus.Mems.Add(self);
end;

constructor TMemory.CreateMap(aMap: TMemory; aName: PChar; aBitAddr, aBitSize, aBitOffset, aBPW: integer; aOptions: word);
begin
  inherited Create;
  AddToHeap;
  Name       := aName;
  ConvOptions(aOptions, Options);
  BitAddr    := aBitAddr;
  BitSize    := aBitSize;
  BitOffset  := aBitOffset;
  BitAdd     := BitAddr-BitOffset;
  BitPerWord := aBPW;
  Corpus     := aMap.Corpus;
  DS         := Touch(aMap.DS{$IFDEF DInfo},Self{$ENDIF}); //!S aMap.DS);
  Bits       := DS.ROMemory;
  if assigned(Corpus) then MemIndex := Corpus.Mems.Add(self);
end;

procedure TMemory.Map(aName: PChar; aBitAddr, aBitSize, aBitOffset, aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
begin
  IMem := TMemory.CreateMap(Self, aName, aBitAddr + BitAdd, aBitSize, aBitOffset, aBPW, aOptions);
end;

function    TMemory.LoadFromFile(aFileName: PChar):boolean; stdcall;
begin
  result := true;
  try
    DS.LoadFromFile(aFileName, BitAddr);
  except
    on E : ETextException do
      if E.Message<>'' then
        MessageWindow.AddTextFileMessage(erError,E.FileName,E.Message,E.Pos,Session.ModelManager.Time,E.HelpContext);
    on E : Exception do
      if not (E is EAbort) then
        if E.Message<>'' then
          MessageWindow.AddDebugMessage(erError,E.Message,
            Corpus.OwnerProjectName,Corpus.OwnerFileName,Corpus.OwnerTitle,
            Corpus.Bounds.TopLeft,Session.ModelManager.Time,Corpus,E.HelpContext);
  end;
end;

function    TMemory.GetPtr:pointer;                         stdcall;// Return first byte ptr for direct access
begin
  Result := @Bits.Buffer[BitAddr div 8];
end;

procedure   TMemory.ReadBits (aBitAddr, aBitSize: integer; aDst: pointer); stdcall;
begin
  Bits.ReadBits(aBitAddr  + BitAdd, aBitSize, aDst^);
end;

procedure   TMemory.Readln  (aDst: pointer);                              stdcall;  // read all!
begin
  Bits.ReadBits(BitAddr, BitSize, aDst^);
end;

procedure   TMemory.WriteBits(aBitAddr, aBitSize: integer; aSrc: pointer); stdcall;
begin
  ViewTime:=-1;
  DS.WriteBits(aBitAddr + BitAdd, aBitSize, aSrc^);
end;

procedure   TMemory.WriteBytes(aByteAddr, aByteSize: integer; aSrc: pointer);stdcall;
begin
  ViewTime:=-1;
  DS.WriteBytes(aByteAddr + BitAdd div 8, aByteSize, aSrc^, session.modelmanager.time);
end;

procedure   TMemory.Writeln (aSrc: pointer);                              stdcall; // write all!
begin
  ViewTime:=-1;
  DS.WriteBits(BitAddr, BitSize, aSrc^);
end;

procedure   TMemory.ReadStr(aBitAddr, aBitCount: integer; aDst: PChar);  stdcall;
begin
  Bits.ReadToPChar(aBitAddr, aBitCount, aDst);
end;

procedure   TMemory.WriteStr(aBitAddr, aBitCount: integer; aSrc: PChar);  stdcall;
begin
  ViewTime:=-1;
  DS.WriteN(aBitAddr + BitAdd, aBitCount, aSrc, Session.ModelManager.Time);
end;

procedure   TMemory.ClearViewTime;
begin
  ViewTable.Detach{$IFDEF DInfo}(Self){$ENDIF};
  ViewTable:=nil;
end;

procedure   TMemory.SetViewTime      (aTime,aSubTime : TTime);
begin
  if (ViewTime=aTime) and (ViewSubTime=aSubTime) and Assigned(ViewTable) then Exit;
  ViewTime:=aTime; ViewSubTime:=aSubTime;
  ViewTable.Detach{$IFDEF DInfo}(Self){$ENDIF};
  ViewTable := DS.GetTable(aTime);
  ViewTable.Attach{$IFDEF DInfo}(Self){$ENDIF};
end;

procedure   TMemory.ReadBitsTraced   (aBitAddr,aBitSize : integer; aDest : pointer);
begin
  if Assigned(ViewTable) then 
  ViewTable.ReadBits(aBitAddr + BitAdd, aBitSize, aDest^);
end;

procedure   TMemory.ReadBitsStrTraced(aBitAddr,aBitSize : integer; aDest : pChar);
begin
  ViewTable.ReadToPChar(aBitAddr + BitAdd, aBitSize, aDest);
end;

{$IFDEF Debug}
procedure TMemory.AboutMyself(D : TStrings);
begin
  D.Add(fName+'('+inttostr(BitSize)+')');
end;
{$ENDIF}

procedure   TMemory.AddToHeap; // добавить в список автоудалени€
Begin
  Attach{$IFDEF DInfo}(Self){$ENDIF};
  if Assigned(Session) then
    begin
      Next := Session.MemHeap;
      Session.MemHeap := Touch(Self{$IFDEF DInfo},Session.MemHeap{$ENDIF});
    end
  else
    begin
      Next:=vhdlMemHeap;
      vhdlMemHeap:=Touch(Self{$IFDEF DInfo},vhdlMemHeap{$ENDIF});
    end;
end;

Procedure   TMemory.SetTraced(F : boolean);
begin
  DS.Traced:=F and EnvOptionsForm.Options.SaveTrace;
end;

function  TMemory.GetTraced : boolean; stdcall;
begin
  Result:=DS.Traced;
end;

class procedure TMemory.FreeList(aList: TMemory);
var a: TMemory;
begin
  while Assigned(aList) do
    begin
      a     := aList.Next;
      aList.Free; //Detach;
      aList := a;
    end;
end;

function TMemory.GetPathAsNames: string;
begin
  if Corpus<>nil then Result:=Corpus.GetPathAsNames+'\'+fName
    else Result:=fName;
end;

function    TMemory.GetPathAsString : string;
begin
  Result:=fName;
  if Corpus<>nil then Result:=Corpus.GetPathAsString+'\'+Result;
end;

procedure TMemory.SetPointerName(P: PChar);
begin
  FPointer:=P;
end;

end.
