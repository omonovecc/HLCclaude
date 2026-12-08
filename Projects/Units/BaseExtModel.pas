unit BaseExtModel;
// Макет внешней модели. Существенно упрощает создание моделей на Delphi.

interface

Uses
  Classes,
  IntTypes,
  SystemPlus, SysUtils;

Type
  PPointer = ^Pointer;
  TBaseModel = class(TInterfacedObject, IModel)
  public
    ISelf : IModel;
    HLCCAD: IHLCCAD;
    Name: string;     // имя модели - для генерации VHDL
    Valid: boolean;   // верное описание устройства (уст. в Create) ?
    Option: integer;  // flOnChange(default), flOnTime, flCPU
    MemSize: integer; // сколько памяти использовать ?

    // interface...
    function    Correct:boolean; virtual; stdcall;
    function    Options:longint; virtual; stdcall;
    function    MemorySize:longint; virtual; stdcall;
    procedure   AutoStart; virtual; stdcall; { AutoStart выз-ся во время 0 (наличие необязательно) }
    procedure   OnChanged; virtual; stdcall;
    function    ExecAfter:comp; virtual; stdcall;
    function    VHDLGetName: PChar; virtual; stdcall;
    procedure   VHDLBuildDescribe; virtual; stdcall;
    Procedure   AfterCreate; virtual; stdcall;
    Procedure   VHDLLibraryDescribe; virtual; stdcall;
    Procedure   Save; stdcall;
    Procedure   Load; stdcall;
    procedure   ShowForms; virtual; stdcall;
    function    Version:integer; virtual; stdcall;
    procedure   OnDestroy; virtual; stdcall;

    Function    DizAssembler(Data:Pointer; var AsmLine:PChar) : integer; virtual; stdcall;
    Function    GetInstrSize(Data:Pointer):integer; virtual; stdcall;
    Function    GetMaxInstrLength : integer; virtual; stdcall;

    Function    VHDLOptions : integer;
    Function    IsInstructionRun : integer; virtual; stdcall;
    Function    GetCodeMemoryWordSize : integer; virtual; stdcall;

    Procedure   SaveEvent(ME : TModelEvent); virtual; stdcall;
    Function    LoadEvent(HE : THLCCADEvent) : TModelEvent; virtual; stdcall;
    procedure   ExecEvent(ME : TModelEvent); virtual; stdcall;
    // other...
    constructor Create(aHLCCAD: IHLCCAD; AMemSize,AOption: integer);
    Destructor  Destroy; override;
    procedure   AddVHDL(s: string);
    function    FindContacts(Contacts: array of Ppointer;
                             Names   : array of string;
                             aMType : integer):boolean;
    function    FindExistContacts(Contacts: array of Ppointer;
                             Names   : array of string;
                             aMType : integer):boolean;
    function    CheckDimensions(Contacts: array of pointer;
                                Dimensions: array of integer):boolean;
    Function    CheckContactCType(Contacts: array of pointer; CTypes: array of integer):boolean;
  // Work with pin and pins bit
  private
    FPinBits : TList;
    Function  GetPin(Index : Pointer) : string;
    Procedure SetPin(Index : Pointer; S : string);
    Function  GetValidPin(Index : Pointer) : string;
    Function  GetPinB(Index : Pointer) : byte;
    Procedure SetPinB(Index : Pointer; S : byte);
    Function  GetPinW(Index : Pointer) : word;
    Procedure SetPinW(Index : Pointer; S : word);
    Function  GetPinDW(Index : Pointer) : cardinal;
    Procedure SetPinDW(Index : Pointer; S : cardinal);
    Function  GetPinZ(Index : Pointer) : boolean;
    Procedure SetPinZ(Index : Pointer; S : boolean);
    Function  GetPinBit(Index1 : Pointer; Index2 : integer) : boolean;
    Procedure SetPinBit(Index1 : Pointer; Index2 : integer; S : boolean);
    Function  GetPinBitByte(Index1 : Pointer; Index2 : integer) : byte;
    Procedure SetPinBitByte(Index1 : Pointer; Index2 : integer; S : byte);
    Function  GetPinBitZ(Index1 : Pointer; Index2 : integer) : boolean;
    Procedure SetPinBitZ(Index1 : Pointer; Index2 : integer; S : boolean);
    Function  GetPSelf : PModel;
  public
    property PSelf : PModel read GetPSelf;

    property VPin   [Index : Pointer] : string read GetValidPin;
    property Pin    [Index : Pointer] : string read GetPin write SetPin;
    property PinB   [Index : Pointer] : byte read GetPinB write SetPinB;
    property PinW   [Index : Pointer] : word read GetPinW write SetPinW;
    property PinDW  [Index : Pointer] : cardinal read GetPinDW write SetPinDW;
    property PinZ   [Index : Pointer] : boolean read GetPinZ write SetPinZ;
    property PinBit [Index1 : Pointer; Index2 : integer] : boolean read GetPinBit write SetPinBit;
    property PinBitB[Index1 : Pointer; Index2 : integer] : byte read GetPinBitByte write SetPinBitByte;
    property PinBitZ[Index1 : Pointer; Index2 : integer] : boolean read GetPinBitZ write SetPinBitZ;
    Function SetPinBitName(Pin : Pointer; Bit : integer) : Pointer;

    Function vhdlDelay : boolean;
    Function vhdlExtractZ : boolean;

    Procedure ErrorMessage(Code : integer; Param : Pointer);
    Procedure RTError(const S : string);
    Function  GetExecutedInstructionCount:integer; virtual; stdcall;

    Function  GetHistory(Contact : pointer; Var P : IHistory) : boolean;
  // Work with parameters
  private
  public
    Function GetParamFile(ParamName,DefValue : string) : string;
    Function GetParamFileSrc(ParamName,DefValue,Ext : string) : string;
    Function GetParamStr(ParamName,DefValue : string) : string;
    Function GetParamInt(ParamName : string; DefValue : integer) : integer;
    Function GetParamComp(ParamName : string; DefValue : comp) : comp;
    Function GetParamBoolean(ParamName : string; DefValue : Boolean) : boolean;
    function GetParamValue(const ParamName : string; Dim : integer; const DefValue : string) : string;
  end;

  {$IFDEF PinBit}
  TPinBitModel = class
    Pin : Pointer;
    Bit : integer;
    Constructor Create(aPin : Pointer; aBit : integer);
  End;
  {$ENDIF}

Function  StrToPChar(const S : string) : PChar;

implementation

Function  StrToPChar(const S : string) : PChar;
Const
  CS : string = '';
begin
  CS:=S;
  Result:=PChar(CS);
end;

Function SetRelativePath(PathName,FileName : string) : string;
Begin
  Result:=FileName;
  if Length(FileName)>1 then
    if FileName[2] in [':','\'] then Exit;
  Result:=PathName+FileName;
End;

{$IFDEF PinBit}
///////////////// TPinBitModel//////////////////////
Constructor TPinBitModel.Create(aPin : Pointer; aBit : integer);
Begin
  Pin:=aPin; Bit:=aBit;
End;
{$ENDIF}

////////////////// TBaseModel ///////////////////////
function    TBaseModel.Version:integer;
begin
  Result:=0;
end;

function    TBaseModel.CheckDimensions(Contacts  : array of pointer;
                                       Dimensions: array of integer):boolean;
var
  i: integer;
begin
  Result:=true;
  for i:=Low(Contacts) to High(Contacts) do
    if Assigned(Contacts[I]) then
      if HLCCAD.GetContactDim(Contacts[i])<>Dimensions[i] then
        begin
          Result:=false;
          HLCCAD.ErrorMsg(erContactDim, Contacts[i]);
        end;
  Valid:=Valid and Result;
end;

Function    TBaseModel.CheckContactCType(Contacts: array of pointer; CTypes: array of integer):boolean;
Var
  I,J : integer;
  C   : pointer;
  F   : boolean;
Begin
  Result:=true;
  For i:=Low(Contacts) to High(Contacts) do
    Begin
      C:=Contacts[I];
      if Not Assigned(Contacts[I]) then Continue;
      F:=False;
      For J:=Low(CTypes) to High(CTypes) do
        Begin
          F:=(HLCCAD.GetContactCType(C)=CTypes[J]);
          if F then Break;
        End;
      if Not F then
        Begin
          Result:=False;
          HLCCAD.ErrorMsg(erContactType, C);
          Break;
        End;
      if Not Result then Break;
    End;
  Valid:=Valid and Result;
End;

function    TBaseModel.FindContacts(Contacts: array of Ppointer;
                                    Names   : array of string;
                                    aMType : integer):boolean;
var
  i: integer;
begin
  Result:=true;
  for i:=Low(Contacts) to High(Contacts) do
    begin
      Contacts[i]^:=HLCCAD.GetContact(PChar(Names[i]));
      if Assigned(Contacts[i]^) then
        begin
          if HLCCAD.GetContactMType(Contacts[i]^) and aMType<>aMType then
            begin
              Result:=false;
              HLCCAD.ErrorMsg(erContactType, Contacts[i]^);
            end
        end
      else
        begin
          Result:=false;
          HLCCAD.ErrorMsg(erContactFind, pointer(PChar(Names[i])));
        end;
    end;
  Valid:=Valid and Result;
end;

function    TBaseModel.FindExistContacts(Contacts: array of Ppointer;
                                         Names   : array of string;
                                         aMType : integer):boolean;
var
  i: integer;
begin
  Result:=true;
  for i:=Low(Contacts) to High(Contacts) do
    begin
      Contacts[i]^:=HLCCAD.GetContact(PChar(Names[i]));
      if Assigned(Contacts[i]^) then
        begin
          if HLCCAD.GetContactMType(Contacts[i]^) and aMType<>aMType then
            begin
              Result:=false;
              HLCCAD.ErrorMsg(erContactType, Contacts[i]^);
            end
        end;
    end;
  Valid:=Valid and Result;
end;

procedure   TBaseModel.AddVHDL(s: string);
begin
  HLCCAD.InsertVHDLString(PChar(s));
end;

Procedure   TBaseModel.VHDLLibraryDescribe;
Begin
End;

constructor TBaseModel.Create(aHLCCAD: IHLCCAD; AMemSize,AOption: integer);
begin
  inherited Create;
  Valid:=true;
  HLCCAD:=aHLCCAD;
  MemSize:=AMemSize;
  Option:=AOption;
  ISelf:=Self;
end;

Destructor  TBaseModel.Destroy;
Var I : integer;
Begin
  HLCCAD:=nil;
  if Assigned(FPinBits) then
    For I:=0 to FPinBits.Count-1 do TObject(FPinBits[I]).Free;
  FPinBits.Free;
//  Inherited;
End;

function  TBaseModel.Correct:boolean;
begin
  Result:=Valid;
end;

function  TBaseModel.Options:longint;
begin
  Result:=Option;
end;

function  TBaseModel.MemorySize:longint;
begin
  Result:=MemSize;
end;

procedure TBaseModel.AutoStart;  { AutoStart выз-ся во время 0 (наличие необязательно) }
begin
end;

procedure TBaseModel.OnChanged;
begin
end;

function  TBaseModel.ExecAfter:comp;
begin
  Result:=-1;
end;

function  TBaseModel.VHDLGetName: PChar;
begin
  Result:=PChar(Name);
end;

procedure TBaseModel.VHDLBuildDescribe;
begin
  HLCCAD.ErrorMsg(erVHDLAbsent,nil);
end;

Procedure TBaseModel.AfterCreate;
Begin
End;

Function  TBaseModel.GetMaxInstrLength : integer;
Begin
  Result:=1;
End;

Procedure TBaseModel.Save;
Begin
End;

Procedure TBaseModel.Load;
Begin
End;

Function  TBaseModel.GetPSelf : PModel;
Begin
  if Self=nil then Result:=nil else Result:=@ISelf;
End;

procedure TBaseModel.ShowForms;
begin
end;

procedure   TBaseModel.OnDestroy;
begin
  ISelf:=nil;
end;

Function    TBaseModel.DizAssembler(Data:Pointer; var AsmLine : PChar) : integer;
Begin
  AsmLine:=#0;
  Result:=1;
End;

Function    TBaseModel.GetInstrSize(Data:Pointer):integer;
Begin
  Result:=0;
End;

// Work with pins
Function  TBaseModel.GetPin(Index : Pointer) : string;
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Begin
      if PinBit[PB.Pin,PB.Bit] then Result:='1' else Result:='0';
    End
  else
  {$ENDIF}
    Result:=HLCCAD.GetContactValue(Index);
End;

Function  TBaseModel.GetValidPin(Index : Pointer) : string;
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Begin
      if PinBit[PB.Pin,PB.Bit] then Result:='1' else Result:='0';
    End
  else
  {$ENDIF}
    Result:=HLCCAD.GetValidContactValue(Index);
End;

Procedure TBaseModel.SetPin(Index : Pointer; S : string);
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    PinBit[PB.Pin,PB.Bit]:=(S='1')
  else
  {$ENDIF}
    HLCCAD.SetContactValue(Index,PChar(S));
End;

Function  TBaseModel.GetPinB(Index : Pointer) : byte;
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Result:=PinBitB[PB.Pin,PB.Bit]
  else
  {$ENDIF}
    Result:=BinStrToInt(HLCCAD.GetValidContactValue(Index));
End;

Procedure TBaseModel.SetPinB(Index : Pointer; S : byte);
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    PinBitB[PB.Pin,PB.Bit]:=S
  else
  {$ENDIF}
    HLCCAD.SetContactValue(Index,
      PChar(IntToBinStr(S,HLCCAD.GetContactDim(Index))));
End;

Function  TBaseModel.GetPinW(Index : Pointer) : word;
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Result:=PinBitB[PB.Pin,PB.Bit]
  else
  {$ENDIF}
    Result:=BinStrToInt(HLCCAD.GetValidContactValue(Index));
End;

Procedure TBaseModel.SetPinW(Index : Pointer; S : word);
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    PinBitB[PB.Pin,PB.Bit]:=S
  else
  {$ENDIF}
  HLCCAD.SetContactValue(Index,PChar(IntToBinStr(S,16)));
End;

Function  TBaseModel.GetPinDW(Index : Pointer) : cardinal;
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Result:=PinBitB[PB.Pin,PB.Bit]
  else
  {$ENDIF}
    Result:=BinStrToInt(HLCCAD.GetValidContactValue(Index));
End;

Procedure TBaseModel.SetPinDW(Index : Pointer; S : cardinal);
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    PinBitB[PB.Pin,PB.Bit]:=S
  else
  {$ENDIF}
  HLCCAD.SetContactValue(Index,PChar(IntToBinStr(S,16)));
End;

Function  TBaseModel.GetPinZ(Index : Pointer) : boolean;
Var
  S : string;
  I : integer;
{$IFDEF PinBit}
  PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Begin
      Result:=PinBitZ[PB.Pin,PB.Bit];
      Exit;
    End;
  {$ENDIF}
  Result:=False;
  S:=HLCCAD.GetContactValue(Index);
  For I:=1 to Length(S) do
    if S[I]<>'Z' then Exit;
  Result:=True;
End;

Procedure TBaseModel.SetPinZ(Index : Pointer; S : boolean);
{$IFDEF PinBit}
Var PB : TPinBitModel absolute Index;
{$ENDIF}
Begin
  {$IFDEF PinBit}
  if TObject(Index) is TPinBitModel then
    Begin
      PinBitZ[PB.Pin,PB.Bit]:=S;
      Exit;
    End;
  {$ENDIF}
  if S then HLCCAD.SetZ(Index);
//    else HLCCAD.SetContactValue(Index,HLCCAD.GetValidContactValue(Index));
End;

Function  TBaseModel.GetPinBit(Index1 : Pointer; Index2 : integer) : boolean;
Var I : integer;
Begin
  I:=HLCCAD.GetContactDim(Index1);
  Result:=String(HLCCAD.GetContactValue(Index1))[I-Index2]='1';
End;

Procedure TBaseModel.SetPinBit(Index1 : Pointer; Index2 : integer; S : boolean);
Var
  SS : string;
  I  : integer;
Begin
  SS:=HLCCAD.GetContactValue(Index1);
  I :=HLCCAD.GetContactDim(Index1);
  if S then
    SS[I-Index2]:='1'
  else
    SS[I-Index2]:='0';
  HLCCAD.SetContactValue(Index1,PChar(SS));
End;

Function  TBaseModel.GetPinBitByte(Index1 : Pointer; Index2 : integer) : byte;
Begin
  if PinBit[Index1,Index2] then Result:=1
    else Result:=0;
End;

Procedure TBaseModel.SetPinBitByte(Index1 : Pointer; Index2 : integer; S : byte);
Begin
  PinBit[Index1,Index2]:=(S=1);
End;

Function  TBaseModel.GetPinBitZ(Index1 : Pointer; Index2 : integer) : boolean;
Var I : integer;
Begin
  I:=HLCCAD.GetContactDim(Index1);
  Result:=String(HLCCAD.GetContactValue(Index1))[I-Index2]='Z';
End;

Procedure TBaseModel.SetPinBitZ(Index1 : Pointer; Index2 : integer; S : boolean);
Var
  SS : string;
  I  : integer;
Begin
  SS:=HLCCAD.GetContactValue(Index1);
  I :=HLCCAD.GetContactDim(Index1);
  SS[I-Index2]:='Z';
  HLCCAD.SetContactValue(Index1,PChar(SS));
End;

Function TBaseModel.SetPinBitName(Pin : Pointer; Bit : integer) : Pointer;
Begin
  {$IFDEF PinBit}
  if Not Assigned(FPinBits) then FPinBits:=TList.Create;
  Result:=TPinBitModel.Create(Pin,Bit);
  FPinBits.Add(Result);
  {$ELSE}
  Result:=nil;
  {$ENDIF}
End;

Function    TBaseModel.VHDLOptions : integer;
Begin
  Result:=HLCCAD.GetVHDLOptions;
End;

Function    TBaseModel.IsInstructionRun : integer;
Begin
  Result:=0;
End;

Function    TBaseModel.GetCodeMemoryWordSize : integer;
Begin
  Result:=8;
End;

Procedure   TBaseModel.SaveEvent(ME : TModelEvent);
Begin
End;

Function    TBaseModel.LoadEvent(HE : THLCCADEvent) : TModelEvent;
Begin
  Result:=nil;
End;

procedure   TBaseModel.ExecEvent(ME : TModelEvent); 
Begin
End;

Function    TBaseModel.vhdlDelay : boolean;
Begin
  Result:=(VHDLOptions and IntTypes.vhdlDelay)<>0;
End;

Function TBaseModel.vhdlExtractZ : boolean;
Begin
  Result:=(VHDLOptions and IntTypes.vhdlExtractZ)<>0;
End;

Procedure TBaseModel.ErrorMessage(Code : integer; Param : Pointer);
Begin
  HLCCAD.ErrorMsg(Code,Param);
  Valid:=False;
End;

Procedure TBaseModel.RTError(const S : string);
begin
  HLCCAD.ErrorMsg(erDebugError,PChar(S));
  Valid:=False;
end;

Function  TBaseModel.GetParamFile(ParamName,DefValue : string) : string;
Var
  P : pointer;
  PP : PChar;
  I : integer;
Begin
  HLCCAD.GetDeviceParamValue(PChar(ParamName),P,I);
  PP:=HLCCAD.GetProjectPath;
  if I=0 then Result:=DefValue else Result:=PChar(P);
  if Length(Result)>0 then
    Result:=SetRelativePath(PP,PChar(Result));
End;

Function TBaseModel.GetParamFileSrc(ParamName,DefValue,Ext : string) : string;
Begin
  Result:=GetParamFile(ParamName,DefValue);
  if Result<>DefValue then Exit;
  Result:=GetParamFile(ParamName+',src',DefValue);
  if Length(Result)=0 then Exit;
  if Ext<>'' then Result:=ChangeFileExt(Result,Ext);
End;

Function TBaseModel.GetParamStr(ParamName,DefValue : string) : string;
Var
  P : pointer;
  I : integer;
Begin
  HLCCAD.GetDeviceParamValue(PChar(ParamName),P,I);
  if I>0 then Result:=PChar(P) else Result:=DefValue;
End;

Function TBaseModel.GetParamInt(ParamName : string; DefValue : integer) : integer;
Var
  P : pointer;
  I : integer;
Begin
  result := DefValue;
  try
    case TDeviceParameterType(HLCCAD.GetDeviceParamValueType(PChar(ParamName),P,I)) of
      dptText, dptString : result := StrToIntDef(PChar(p), DefValue);
      dptLogical, dptNumber, dptEnumerate : if I=4 then Result:=PInteger(P)^ else Result:=DefValue;
      dptValue : result := PBinStrToInt(p);
    end;
  except
  end;
End;

Function TBaseModel.GetParamComp(ParamName : string; DefValue : comp) : comp;
Var
  P : pointer;
  I : integer;
Begin
  HLCCAD.GetDeviceParamValue(PChar(ParamName),P,I);
  if I=8 then Result:=PComp(P)^ else Result:=DefValue;
End;

Function TBaseModel.GetParamBoolean(ParamName : string; DefValue : Boolean) : boolean;
Var
  P : pointer;
  I : integer;
Begin
  HLCCAD.GetDeviceParamValue(PChar(ParamName),P,I);
  if I=4 then Result:=(PInteger(P)^<>0) else Result:=DefValue;
End;

function  TBaseModel.GetExecutedInstructionCount:integer;
Begin
  Result:=0;
End;

Function  TBaseModel.GetHistory(Contact : pointer; Var P : IHistory) : boolean;
var
  CI  : IContact;
begin
  HLCCAD.GetContactInterface(Contact,CI);
  if Assigned(CI) then
    try
      CI.GetHistory(ahReadValue,P);
    finally
      CI:=nil;
    end;
  Result:=Assigned(P);
end;

function TBaseModel.GetParamValue(const ParamName : string; Dim : integer; const DefValue : string) : string;
begin
  Result:=GetParamStr(ParamName, DefValue);
  Delete(Result,1,Length(Result)-Dim);
  Result:=RepChar(' ',Dim-Length(Result))+Result;
end;

end.
