unit GiveService;

interface

Uses
  UConsts, MemoryExt,
  UGiveServiceExt, uStrs, uWInterEditor,
  SystemPlus, SysUtils, Classes, IntTypes, CorpusModel, ContactModel,
  WinterSupport2,
  Windows, UMessageWindow, UCorpus, Modeling, Forms, TimeNavigatorForm;

Const // модели версий старше этой не поддерживаются.
  HighestModelVersion = 0;
  plLow    = 0;
  plNormal = 1;
  plHigh   = 2;

Type
  TCompileMode = (cmUnknown, cmCheck, cmModeling, cmVHDLBuild);

Const
  CompileMode : TCompileMode = cmUnknown;

Type
  THLCCAD = class(THLCCADExt, IHLCCAD)
    private
      ContactInterface: IContact;
      Stream: TStream;
      FLinkFault: boolean;
      FCorpus: TDLLLinker;
      LanguageName : string;
      class procedure SetProtectionLevel(n: integer);
      class function  GetProtectionLevel:integer;
      function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
    public
      VHDLList: TStringList;
      property ProtectionLevel: integer read GetProtectionLevel write SetProtectionLevel;
      property Corpus: TDLLLinker read FCorpus write FCorpus;
// internal use methods
      procedure Off; // вызывается при выключении моделирования
      procedure SetCorpus(ACorpus: TDLLLinker);
      procedure ResetCorpus;
// IHLCCAD methods
      function  GetContactCount:longint; stdcall;
      function  GetContact(Name : PChar):pointer; stdcall;
      function  GetContactAt(i : integer):pointer; stdcall;
      function  LinkFault:boolean; stdcall;
      function  GetContactName(Contact: pointer):PChar; stdcall;
      function  GetContactCType(Contact : pointer):word; stdcall;
      function  GetContactMType(Contact : pointer):word; stdcall;
      function  GetContactPType(Contact : pointer):word; stdcall;
      function  GetDeviceDelay:comp; stdcall;
      procedure ErrorMsg(Code : integer; Param : pointer); stdcall;
      function  GetContactDim(Contact : pointer):longint; stdcall;
      function  GetContactRWOptions(C: pointer):integer; stdcall; // flRead, flWrite, flReadWrite
      procedure InsertContact(AName : PChar; ADim : integer; PContact : pointer; AOptions : integer); stdcall;
      function  TerminationOn:boolean; stdcall;
      function  CreateValue(AName: PChar; AAddr,ASize,AType: integer) : Pointer; stdcall;
      Procedure GetDeviceParamValue(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
// Memory support
      function  ReadValue(Addr,Count : longint):PChar; stdcall;
      procedure WriteValue(Addr : longint; Value : PChar);  stdcall;
      function  LoadMemoryFromTextFile(ACapacity : integer; AName : PChar):integer; stdcall;
// VHDL support (GetVHDLDescribe only)
      procedure InsertVHDLString(S: PChar); stdcall;
// Run time (OnChanged, ExecAfter only)
      function  GetContactValue(Contact : pointer):PChar; stdcall;
      function  GetValidContactValue(Contact : pointer):PChar; stdcall;
      procedure SetContactValue(aContact : pointer; aValue : PChar); stdcall;
      procedure SetZ(aContact : pointer);  stdcall;
      function  MainHandle: HWND; stdcall;
      function  GetTime:comp; stdcall; // текущее модельное время
// Memory support
      procedure ReadBytes(Addr,Count : longint; Var Buf); stdcall;
      procedure WriteBytes(Addr,Count : longint; Var Buf);  stdcall;
      Function  CreateMemory(Size : integer; Name : PChar) : integer; stdcall;

      function  mReadValue(Index,Addr,Count : integer):PChar; stdcall;
      procedure mWriteValue(Index,Addr : integer; Value : PChar);  stdcall;
      procedure mReadBytes(Index,Addr,Count : integer; Var Buf); stdcall;
      procedure mWriteBytes(Index,Addr,Count : integer; Var Buf);  stdcall;
      function  mLoadMemoryFromTextFile(Index : integer; ACapacity : integer; AName : PChar):integer; stdcall;
      function  mCreateValue(Index : integer; AName: PChar; AAddr,ASize,AType: integer) : Pointer; stdcall;

      Function  GetVHDLOptions : longint; stdcall;

      Function  GetProjectPath : PChar; stdcall;
      Procedure FreePChar(P : PChar); stdcall;
      Procedure LoadData(Ptr : pointer; Size : integer); stdcall;
      Procedure SaveData(Ptr : pointer; Size : integer); stdcall;
      Procedure SaveMemFileAsHex(SourceFileName,DestFileName : PChar);
      // Stream
      function  GetPosition:integer; stdcall;
      procedure SetPosition(APos: integer); stdcall;
      function  Seek(Offset: Longint; Origin: Word): Longint; // Origin: soFromBeginning, soFromCurrent,
      procedure ReadBuffer(Dest: pointer; Count: integer); stdcall;    // Stream -> Dest
      procedure WriteBuffer(Source: pointer; Count: integer); stdcall; // Source->Stream
      procedure SetModelOptions(AOptions: integer); stdcall; // flOnTime,flOnChange,flCPU
      function  AddEvent(ME : TModelEvent; ALevel: integer; Time : TTime) : THLCCADEvent; stdcall;
      procedure DelEvent(HE : THLCCADEvent); stdcall;
      procedure SetSubTime(ASubTime: comp); stdcall;
      procedure GetContactInterface(AContact: pointer; var C: IContact); stdcall;
      function  GetViewTime:comp; stdcall;
      procedure SetViewTime(ATime: comp); stdcall;
      function  GetModelPath:PChar; stdcall;
      function  GetSourceProjectName: PChar; stdcall;
      Procedure SetDeviceParamValue(S : PChar; Value : Pointer; Size : integer); stdcall;
      Procedure SetDeviceParamData(S : PChar; Data : Pointer; Size : integer); stdcall;
  //  Procedure GetDeviceParamValue(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
      Procedure GetDeviceParamData(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
      procedure Log(aMsg: PChar; aImmediately: boolean); stdcall;
      function  GetHInstance:cardinal; stdcall;
      procedure Idle; stdcall;
      procedure MemNew (aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
      procedure MemReg (aName: PChar; aBuffer: pointer; aBitSize,aBitOffset,aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
      function  CheckFlag(cfFlag: integer):integer; stdcall;// return 1-true, 0-false, -1-unknown flag
      procedure SetDeviceDelay(const aDelay: comp); stdcall;
      function  GetVHDLoutputDir:pchar; stdcall;
      function  GetLanguage:pChar; stdcall; // get current language
      function  GetCompileMode:integer; stdcall; // mmCheck,mmModeling,mmVHDLBuild
      function  GetMTime : integer; stdcall;

      function  RunInstruction(aInstrType : TInstrType) : boolean;                    stdcall;
      procedure AddMsg(MSGType : integer; Text : PChar);                              stdcall;
      function  CompileWProject(FileName : PChar) : HResult; stdcall;
      function  GetCorpusName : PChar; stdcall;
      function  StopSimulateProcess : HResult; stdcall;
      function  GetDeviceParamValueType(S: PChar; var data: pointer; var size: integer) : integer; stdcall;
  end;

  THLCCADProtectionLevel1 = class(THLCCAD, IHLCCAD)
    function  GetContactValue(Contact : pointer):PChar; stdcall;
    procedure SetContactValue(aContact : pointer; aValue : PChar); stdcall;
    procedure WriteValue(Addr : longint; Value : PChar); stdcall;
    procedure SetZ(aContact : pointer); stdcall;
    procedure WriteBytes(Addr,Count : longint; Var Buf); stdcall;
    procedure mWriteValue(Index,Addr : integer; Value : PChar); stdcall;
    procedure mWriteBytes(Index,Addr,Count : integer; Var Buf); stdcall;
    procedure GetContactInterface(AContact: pointer; var C:IContact); stdcall;
    procedure Log(aMsg: PChar; aImmediately: boolean); stdcall;
  end;

  THLCCADProtectionLevel2 = class(THLCCADProtectionLevel1, IHLCCAD)
  end;

const
  HLCCADInterfaceObj : THLCCAD      = nil;
  HLCCADInterface    : IHLCCAD      = nil;

implementation

uses
  LineModel, ModelingSession, Phrase, ULanguage, EnvOptionsForm, DataSources, uMain;

const
  AbrMsg  : string  = ''  ;
  AbrCont : pointer = nil ;

procedure Abr(s: string);
begin
  AbrMsg:=s;
  abort;
end;

procedure AbrC(s: string; c: pointer);
begin
  AbrMsg  := s;
  AbrCont := c;
  abort;
end;

{======================= THLCCAD =============================}

function  THLCCAD.GetCompileMode:integer; stdcall; // mmCheck,mmModeling,mmVHDLBuild
begin
  result := Ord(CompileMode);
end;

function  THLCCAD.GetLanguage:pChar; stdcall; // get current language
begin
  LanguageName := MainForm.LngName;
  result       := pChar(LanguageName);
end;

procedure THLCCAD.MemNew (aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
begin
  IMem := TMemory.CreateNew(aName, aBitSize, aBitOffset, aBPW, aOptions, fCorpus);
end;

procedure THLCCAD.MemReg (aName: PChar; aBuffer: pointer; aBitSize,aBitOffset,aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
begin
  IMem := TMemory.CreateReg(aName, aBitSize, aBitOffset, aBPW, aOptions, fCorpus, aBuffer);
end;

function  THLCCAD.GetVHDLoutputDir:pchar; stdcall;
begin
  result :=pChar(String(Options.VHDLOutputDir));
end;

procedure THLCCAD.SetDeviceDelay(const aDelay: comp); stdcall;
begin
  Corpus.ChangeDelayTo(aDelay);
end;

function  THLCCAD.CheckFlag(cfFlag: integer):integer; stdcall;// return 1-true, 0-false, -1-unknown flag
begin
  result := 0;
  case cfFlag of
    cfSaveTrace : if Options.SaveTrace then result := 1;
    else result := -1;
  end;
end;

procedure THLCCAD.Idle; stdcall;
begin
  session.ModelManager.SendTimeChanges;
  application.ProcessMessages;
end;

function  THLCCAD.GetSourceProjectName: PChar; stdcall;
begin
  Result := PChar(Corpus.SourceProjectName);
end;

function  THLCCAD.GetModelPath:PChar; stdcall;
begin       
  Result := StoreString(ExtractFilePath(Corpus.LibName));
end;

function  THLCCAD.GetViewTime:comp; stdcall;
begin
  Result := TimeCommander.TN.CurrentTime;
end;

procedure THLCCAD.SetViewTime(ATime: comp); stdcall;
begin
  TimeCommander.TN.CurrentTime := ATime;
end;

function  THLCCAD.GetTime:comp; stdcall; // текущее модельное время
begin
  Result:=Session.ModelManager.Time;
end;

function  THLCCAD.GetMTime : integer; stdcall;
begin
  Result:=Trunc(Session.ModelManager.Time);
end;

function  THLCCAD.RunInstruction(aInstrType : TInstrType) : boolean;
begin
//  if Options.SaveTrace then
    Corpus.AddStoping(aInstrType);
  Result:=StopModeling;
end;

procedure THLCCAD.AddMsg(MSGType : integer; Text : PChar);
begin
  if Corpus<>nil then
    Corpus.Error(TMessageType(MSGType), Text, 0, nil)
  else
    MessageWindow.AddStrMessage(TMessageType(msgType),Text,0);
end;

function  THLCCAD.MainHandle: HWND; stdcall;
begin
  Result:=Application.Handle;
end;

procedure THLCCAD.InsertVHDLString(S: PChar);
begin
  VHDLList.Add(StrPas(S));
end;

function  THLCCAD.GetContactRWOptions(c: pointer):integer;
begin
  Result:=0;
  if TContactModel(c).ContactType in TContactTypeReadable then Result:=Result or flRead;
  if TContactModel(c).ContactType in TContactTypeWriteable then Result:=Result or flWrite;
end;

procedure THLCCAD.SetCorpus(ACorpus: TDllLinker);
begin
  Corpus:=ACorpus;
end;

procedure THLCCAD.ResetCorpus;
begin
  Corpus:=nil;
end;

function  THLCCAD.LinkFault:boolean;
begin
  Result:=FLinkFault;
  FLinkFault:=false;
end;

function  THLCCAD.TerminationOn:boolean;
begin
  Result:={not }StopModeling;
end;

function  THLCCAD.CreateValue(AName: PChar; AAddr,ASize,AType: integer) : Pointer; stdcall;
begin
  Result:=mCreateValue(-1,aName,aAddr,aSize,AType);
end;

function  THLCCAD.mCreateValue(Index : integer; AName: PChar; AAddr,ASize,AType: integer) : Pointer; stdcall;
begin
  Result:=TDLLLinker(Corpus).CreateValue(Index, AName, AAddr, ASize,AType);
end;

procedure THLCCAD.InsertContact(AName : PChar; ADim : integer; PContact : pointer; AOptions : integer);
begin
{$IFDEF Debug}
  if not (Corpus is TDLLLinker) then
    raise exception.create('GiveService.THLCCAD.InsertContact: ожидался TDLLLinker');
{$ENDIF}
  TDLLLinker(Corpus).InsertContact(AName, ADim, PContact, AOptions);
end;

procedure THLCCAD.ErrorMsg(Code : integer; Param : pointer);
var I : TMessageType;
begin
  case Code of
    erContactsCount :
      Corpus.Error(erError, Ph(pherIncorrectContactCount), 22, nil);
    erContactType :
      Corpus.Error(erError, Ph(pherIncorrectContactType), 23, Param);
    erContactDim :
      Corpus.Error(erError, Ph(pherIncorrectContactDimension), 24, Param);
    erContactFind :
      Corpus.Error(erError, Format(Ph(pherContactByNameNotFound),[PChar(Param)]), 25, nil);
    erContactAccess:
      Corpus.Error(erError, '', 0, Param); { Ошибка доступа к контакту (недопустимое обращение)
                                          Param - TContactModel }
    erVHDLAbsent:
      Corpus.Error(erError, Ph(pherVHDLAbsent), 26, nil);
    erParameters:
      Corpus.Error(erError, Ph(pherIncorrectParameters), 27, nil);
    erDebugError :
      Corpus.Error(erError, PChar(Param), 0, nil);
    erSynthesPinType :
      begin
        if GetCompileMode=mmVHDLBuild then I:=erError else I:=erWarning;
        Corpus.Error(I,Ph(pherErrorSynthesPin),0,Param);
      end;
    else
      Corpus.Error(erError, Ph(pherIncorrectErrorCode), 28, nil);
  end;
end;

function  THLCCAD.LoadMemoryFromTextFile(ACapacity : integer; AName : PChar):integer;
begin
  Result:=Corpus.LoadMemory(AName);
end;

function  THLCCAD.mLoadMemoryFromTextFile(Index : integer; ACapacity : integer; AName : PChar):integer;
Begin
  Result:=Corpus.mLoadMemory(Index,aName);
End;

function  THLCCAD.GetContact(Name : PChar):pointer;
begin
  Result:=Corpus.FindContactPerName(Name);
  if not Assigned(Result) then FLinkFault:=true;
end;

function  THLCCAD.GetContactAt(i : integer):pointer;
begin
  Result:=Corpus.FindContactPerIndex(i);
end;

function  THLCCAD.GetContactCount:longint;
begin
  Result:=Corpus.Contacts.Count;
end;

function  THLCCAD.GetValidContactValue(Contact : pointer):PChar;
var
  s: string;
  i: integer;
begin
  try
    s := TContactModel(Contact).DirectValueForRead;
    i := TContactModel(Contact).Dimension;
    if length(s)=0 then s:=RepChar('U',i);
    case CContactValueParameter of
      vp0: for i:=1 to length(s) do if not (s[i] in ['0','1']) then s[i]:='0';
      vp1: for i:=1 to length(s) do if not (s[i] in ['0','1']) then s[i]:='1';
  //    vpModel: s:=s;
    end;
    SaveString(s);
    Result:=PChar(s);
  except
    Corpus.Error(erError, Ph(pherIncorrectContact), -1, Contact);
    result := nil;
  end;
end;

function  THLCCAD.GetContactValue(Contact : pointer):PChar;
begin
  result := TContactModel(Contact).DirectValueForRead;
end;

procedure THLCCAD.SetContactValue(aContact : pointer; aValue : PChar);
begin
  with TContactModel(aContact) do
    with Session.ModelManager.Add(DoChangeValue, fDelay, lvSetContact)^ do
      begin
        Data := ValueManager.Get;
        Move(aValue^, Data^, Dimension+1);
      end;
//  TContactModel(Contact).ChangeValueTo(Value);
//  Corpus.ChangeContact(Contact, Value);
//  TContactModel(Contact).SetValueByPCharAfter(Value);
end;

procedure THLCCAD.SetZ(aContact : pointer);
begin
  with TContactModel(aContact) do
    with Session.ModelManager.Add(DoChangeValue, fDelay, lvSetContact)^ do
      begin
        Data := ValueManager.Get;
        pChar(Data)[Dimension] := #0;
        FillChar(Data^, Dimension, 'Z');
      end;
//  TContactModel(Contact).ChangeValueToZ;
//  Corpus.ChangeContactZ(Contact);
//  with TContactModel(Contact) do
//    SetValueByPCharAfter(PChar(RepChar('Z',Dimension)));
end;

function  THLCCAD.GetContactCType(Contact : pointer):word;
begin
  Result:=ContactOptionsToWord(TContactModel(Contact).OutOptions);
end;

function  THLCCAD.GetContactPType(Contact : pointer):word; stdcall;
begin
  Result:=OutTypeToWord(TContactModel(Contact).OutType);
end;

function  THLCCAD.GetContactMType(Contact : pointer):word;
begin
  Result:=ContactTypeToWord(TContactModel(Contact).ContactType);
end;

function  THLCCAD.GetContactDim(Contact : pointer):longint;
begin
  Result:=TContactModel(Contact).Dimension;
end;

function THLCCAD.ReadValue(Addr,Count : longint):PChar;
begin
  Result:=Corpus.Read(Addr, Count);
end;

procedure THLCCAD.WriteValue(Addr : longint; Value : PChar);
begin
  Corpus.Write(Addr, Value);
end;

procedure THLCCAD.ReadBytes(Addr,Count : longint; Var Buf);
begin
  Corpus.ReadBytes(Addr,Count,Buf);
end;

procedure THLCCAD.WriteBytes(Addr,Count : longint; Var Buf);
begin
  Corpus.WriteBytes(Addr,Count,Buf);
end;

Function  THLCCAD.CreateMemory(Size : integer; Name : PChar) : integer;
Begin
  Result:=Corpus.CreateMemory(Size,Name);
End;

function  THLCCAD.mReadValue(Index,Addr,Count : integer):PChar;
begin
  Result:=Corpus.mRead(Index, Addr, Count);
end;

procedure THLCCAD.mWriteValue(Index,Addr : integer; Value : PChar);
begin
  Corpus.mWrite(Index, Addr, Value);
end;

procedure THLCCAD.mReadBytes(Index,Addr,Count : integer; Var Buf);
begin
  Corpus.mReadBytes(Index,Addr,Count,Buf);
end;

procedure THLCCAD.mWriteBytes(Index,Addr,Count : integer; Var Buf);
begin
  Corpus.mWriteBytes(Index,Addr,Count,Buf);
end;

function THLCCAD.GetDeviceDelay:comp;
begin
  Result:=Corpus.Delay;
end;

function  THLCCAD.GetContactName(Contact: pointer):PChar;
begin
  Result:=PChar(TContactModel(Contact).Name);
end;

Function  THLCCAD.GetVHDLOptions : longint;
Begin
  Result:=VHDLOptions;
End;

Procedure THLCCAD.FreePChar(P : PChar); stdcall;
Begin
  StrDispose(P);
End;

Procedure THLCCAD.LoadData(Ptr : pointer; Size : integer);
Begin
  TDLLLinker(Corpus).TmpStream.Read(Ptr^,Size);
End;

Procedure THLCCAD.SaveData(Ptr : pointer; Size : integer);
Begin
  TDLLLinker(Corpus).TmpStream.Write(Ptr^,Size);
End;

Procedure THLCCAD.SaveMemFileAsHex(SourceFileName,DestFileName : PChar);
Begin
End;

Procedure THLCCAD.SetDeviceParamValue(S : PChar; Value : Pointer; Size : integer); stdcall;
begin
end;

Procedure THLCCAD.SetDeviceParamData(S : PChar; Data : Pointer; Size : integer); stdcall;
begin
end;

Procedure THLCCAD.GetDeviceParamValue(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
begin
  Corpus.GetParam(S,Data,Size);
end;

Procedure THLCCAD.GetDeviceParamData(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
begin
end;

procedure THLCCAD.Log(aMsg: PChar; aImmediately: boolean); stdcall;
begin
  if aImmediately then systemplus.RTLog(aMsg) else systemplus.Log(aMsg);
end;

function  THLCCAD.GetHInstance:cardinal; stdcall;
begin
  result := HInstance;
end;

Function  THLCCAD.GetProjectPath : PChar;
Var S : string;
Begin
  S:=ExtractFilePath(Corpus.OwnerProjectName);
  SaveString(S);
  Result:=PChar(S);
End;

function  THLCCAD.GetPosition:integer; stdcall;
begin
  Result:=Stream.Position;
end;

procedure THLCCAD.SetPosition(APos: integer); stdcall;
begin
  Stream.Position:=APos;
end;

function  THLCCAD.Seek(Offset: Longint; Origin: Word): Longint; // Origin: soFromBeginning, soFromCurrent,
begin
  Result:=Stream.Seek(Offset, Origin);
end;

procedure THLCCAD.ReadBuffer(Dest: pointer; Count: integer); stdcall;    // Stream -> Dest
begin
  Stream.ReadBuffer(Dest^, Count);
end;

procedure THLCCAD.WriteBuffer(Source: pointer; Count: integer); stdcall; // Source->Stream
begin
  Stream.WriteBuffer(Source^, Count);
end;

procedure THLCCAD.SetModelOptions(AOptions: integer); stdcall; // flOnTime,flOnChange,flCPU
begin
  Corpus.ChangeModelOptions(AOptions);
end;

Type
  TEvent = class
    FME: TModelEvent;
    FDevice: TDLLLinker;
    procedure Exec;
  end;

procedure TEvent.Exec;
begin
  if not Assigned(FDevice) then exit;
  HLCCADInterfaceObj.SetCorpus(FDevice);
  FDevice.Model.ExecEvent(FME);
  HLCCADInterfaceObj.ResetCorpus;
end;

function  THLCCAD.AddEvent(ME : TModelEvent; ALevel: integer; Time : TTime) : THLCCADEvent; stdcall;
begin
  with TEvent.Create do
    begin
	  FME:=ME;
	  FDevice:=Corpus;
      Result := Corpus.Manager.Add(Exec, Time ,ALevel);
    end;
end;

procedure THLCCAD.DelEvent(HE : THLCCADEvent); stdcall;
var m: TModel;
begin
  m:=TMC(HE).Model;
  TEvent(CutObjectPtr(m)).FDevice:=nil;
end;

procedure THLCCAD.SetSubTime(ASubTime: comp); stdcall;
begin
  IntSubTime:=ASubTime;
end;

const
  HLCCADProtectionLevel: integer = -1;

class function  THLCCAD.GetProtectionLevel:integer;
begin
  Result:=HLCCADProtectionLevel;
end;

class procedure THLCCAD.SetProtectionLevel(n: integer);
begin
  if (n<0) or (n>2) then raise exception.create('GiveService.pas.THLCCAD.SetProtectionLevel: Protection level range error!');
  if n=HLCCADProtectionLevel then exit;

  HLCCADInterface:=nil;
  case n of
    plLow: begin
         HLCCADInterfaceObj:=THLCCAD.Create;
         HLCCADInterface:=THLCCAD(HLCCADInterfaceObj);
       end;
    plNormal: begin
         HLCCADInterfaceObj:=THLCCADProtectionLevel1.Create;
         HLCCADInterface:=THLCCADProtectionLevel1(HLCCADInterfaceObj);
       end;
    plHigh: begin
         HLCCADInterfaceObj:=THLCCADProtectionLevel2.Create;
         HLCCADInterface:=THLCCADProtectionLevel2(HLCCADInterfaceObj);
       end;
  end;

  HLCCADProtectionLevel:=n;
end;

procedure THLCCAD.GetContactInterface(AContact: pointer; var c: IContact); stdcall;
begin
  c := TContactModel(AContact);
//  ContactInterface := TContactModel(AContact);
//  Result := @ContactInterface;
end;

procedure THLCCAD.Off;
begin
   ContactInterface := nil;
end;

//============================================================================

procedure THLCCADProtectionLevel1.Log(aMsg: PChar; aImmediately: boolean); stdcall;
begin
  try
    inherited Log(aMsg, aImmediately);
  except
    Corpus.Error(erRTError, 'Log',0,nil);
  end;
end;

procedure THLCCADProtectionLevel1.GetContactInterface(AContact: pointer; var C:IContact); stdcall;
begin
  try
    AbrMsg:='';
    //Result :=
    inherited GetContactInterface(AContact, C);
  except
    //Result := nil;
    Corpus.Error(erRTError, 'WriteValue '+abrmsg,0,nil);
  end;
end;

procedure THLCCADProtectionLevel1.WriteValue(Addr : longint; Value : PChar); stdcall;
begin
  try
    AbrMsg:='';
    if not PValidValue(Value) then abr(Ph(pherIncorrectValue));
    if (Addr+Length(Value)>Corpus.MemSize) or (Addr<0) then abr(Ph(pherIncorrectAddress));
    inherited WriteValue(Addr, Value);
  except
    Corpus.Error(erRTError, 'WriteValue '+abrmsg,0,nil);
  end;
end;

function  THLCCADProtectionLevel1.GetContactValue(Contact : pointer):PChar; stdcall;
begin
  result := nil;
  try
    AbrMsg:='';
    if not (TObject(Contact) is TContactModel) then abr(Ph(pherIncorrectContactPointer));
    result := inherited GetContactValue(Contact);
  except
    Corpus.Error(erRTError, 'GetContactValue '+AbrMsg,0,nil);
  end;
end;

procedure THLCCADProtectionLevel1.SetContactValue(aContact : pointer; aValue : PChar); stdcall;
begin
  try
    AbrMsg:='';
    if not (TObject(aContact) is TContactModel) then
      abr(Ph(pherIncorrectContactPointer));
    if not TContactModel(aContact).PValidValue(aValue) then
      begin
        if not TContactModel(aContact).PValidValue(aValue) then
          abrc(Ph(pherIncorrectValue),aContact);
      end;
    if length(aValue)<>TContactModel(aContact).Dimension then
      abrc(Ph(pherIncorrectDimension),aContact);
    inherited SetContactValue(aContact, aValue);
  except
    Corpus.Error(erRTError, 'SetContactValue '+AbrMsg,0,AbrCont);
  end;
end;

procedure THLCCADProtectionLevel1.SetZ(aContact : pointer); stdcall;
begin
  try
    AbrMsg:='';
    if not (TObject(aContact) is TContactModel) then abr(Ph(pherIncorrectContactPointer));
    if Not (TContactModel(aContact).OutType in [otZ,otOE,otOC]) then
      abr(Ph(pherContactWithoutZ));
    inherited SetZ(aContact);
  except
    Corpus.Error(erRTError, 'SetZ '+AbrMsg,0,acontact);
  end;
end;

procedure THLCCADProtectionLevel1.WriteBytes(Addr,Count : longint; Var Buf); stdcall;
begin
  try
    AbrMsg:='';
    if (Addr+Count>(Corpus.MemSize div 8)+Sign(Corpus.MemSize mod 8)) or (Addr<0) then abr(Ph(pherIncorrectAddress));
    inherited WriteBytes(Addr, Count, Buf);
  except
    Corpus.Error(erRTError, 'WriteBytes '+abrmsg,0,nil);
  end;
end;

procedure THLCCADProtectionLevel1.mWriteValue(Index,Addr : integer; Value : PChar); stdcall;
begin
  try
    inherited mWriteValue(index,addr,value);
  except
    Corpus.Error(erRTError, 'mWriteValue',0,nil);
  end;
end;

procedure THLCCADProtectionLevel1.mWriteBytes(Index,Addr,Count : integer; Var Buf); stdcall;
begin
  try
    inherited mWriteBytes(index,addr,count,buf);
  except
    Corpus.Error(erRTError, 'mWriteBytes',0,nil);
  end;
end;

function THLCCAD.CompileWProject(FileName: PChar): HResult;
begin
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  Result:=uWInterEditor.CompileWProject(FileName);
  {$ELSE}
  Result:=s_False;
  {$ENDIF}
  {$ELSE}
  result := s_False;
  {$ENDIF}
end;

function  THLCCAD.GetCorpusName : PChar; stdcall;
begin
  Result:=StoreString(FCorpus.Name);
end;

function THLCCAD.StopSimulateProcess: HResult;
begin
  StopModeling:=True;
  Result:=s_Ok;
end;

function THLCCAD.QueryInterface(const IID: TGUID; out Obj): HResult;
begin
  Result:=inherited QueryInterface(IID,Obj);
  if Result<>s_Ok then
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
    if HLCCADWInter.IsValid then
      Result:=HLCCADWInter.WInter.QueryInterface(IID,Obj);
  {$ENDIF}
  {$ENDIF}
end;

function THLCCAD.GetDeviceParamValueType(S: PChar; var data: pointer;
  var size: integer): integer;
begin
  result := Corpus.GetParam(S,Data,Size);
end;

initialization
  HLCCADInterfaceObj.ProtectionLevel := plHigh;

//  HLCCADInterfaceObj:=THLCCAD.Create;
//  HLCCADInterface:=HLCCADInterfaceObj;

finalization
  HLCCADInterface:=nil;

end.