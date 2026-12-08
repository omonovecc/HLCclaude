{$I-}
unit CorpusModel;
{=======================================================================
  Модель корпуса устройства.
========================================================================}
interface

Uses
  UCorpus, USystem, SystemPlus, DataSources, Modeling, SchemeModel,
  Windows, SysUtils, LineModel, UConsts, IntTypes,
  UMessageWindow, Classes, IntTypesExt, wiTypes, uStrs,
  CompileProcessForm, UDialog, Dialogs, EnvOptionsForm,
  Resources, IntModelSupport, Forms, comctrls,
  UMemorySet, UDeviceParameter, UExtDesigner, DemoConstants;

Type
  TMemoryType = (mtROM, mtRAM, mtNone);
  TModelValue = class;
  TModelValues = class;

  PContacts = ^TContacts;
  TContacts = array[0..high(integer) div 2 div sizeof(pointer)] of pointer;

  TModelType = (mtScheme, mtDLL, mtVHDL);
  TCorpusModel = class(TBaseModel)
    private
      fChangedContacts : PContacts; // TContactModel array
      fChangedCount    : integer;   // сколько контактов менялось (т.е. записано в fChangedCount)

      fDisabled    : boolean; // disabled modeling for device
      FMemSrcs     : TNList;       // Список памятей
      FMemSrcsView : TNList;       // Список памятей для просмотра истории
      FParams      : TStringList;  // Набор параметров
      FParameters  : TDeviceParameters;
      FMemSrc      : TMemoryDataSource;
      FMemSrcView  : TBitArray;
      FScheme      : TSchemeModel; // Схема (для устройств-схем)
      FID          : TID;
      FOwner       : TSchemeModel;
      FContacts    : TNList;       // TContactModel
      FManager     : TModelManager;
      FDelay       : TTime;
      FName        : string;
      FExecOn      : boolean;
      FMemTraced   : boolean;      // True - сохранение трассы обращения к памяти
      FSourceProjectName, // проект из которого корпус был перенесен на проектируемую схему.
      FOwnerProjectName,
      FOwnerFileName,
      FOwnerTitle  : string;
      FBounds      : TRect;        // Позиция корпуса на владельце-схеме
      FTmpStream   : TNStream;
      FValues      : TModelValues;
      property  PBounds: TRect read FBounds write FBounds;
      property  POwner: TSchemeModel read FOwner write FOwner;
      property  PContacts: TNList read FContacts write FContacts;
      property  PName: string read FName write FName;
      property  PID: TID read FID write FID;
      Function  GetMemSrcs(Index : integer) : TMemoryDataSource;
      Procedure SetMemSrcs(Index : integer; M : TMemoryDataSource);
      Function  GetCountMemSrc : integer;
      Function  GetMemSrcsView(Index : integer) : TBitArray;
      Procedure SetMemSrcsView(Index : integer; B : TBitArray);
      procedure SetScheme(aScheme: TSchemeModel);
    protected
      property PMemSrc: TMemoryDataSource read FMemSrc write FMemSrc;
      function GetContactChanges:integer; override;
      function GetCalls:integer; override;
      function GetCallsTime:TDateTime; override;

      Procedure MemError(S : string; HelpCtx : integer);
      function  GetPrincipical: boolean;
    public
      ExecModel               : procedure of object;
      Writer                  : boolean;
      FProjectName, FFileName : string;
      ModelType               : TModelType;
      property  ExecOn: boolean read FExecOn write FExecOn;
      property  Principical: boolean read GetPrincipical;
      property  Values : TModelValues read FValues;
      property  Manager: TModelManager read FManager write FManager;
      property  SourceProjectName: string read FSourceProjectName;
      property  OwnerProjectName: string read FOwnerProjectName write FOwnerProjectName;
      property  OwnerFileName: string read FOwnerFileName write FOwnerFileName;
      property  OwnerTitle: string read FOwnerTitle write FOwnerTitle;
      property  TmpStream : TNStream read FTmpStream;
      property  Parameters : TDeviceParameters read FParameters;

      procedure   AddItems(aList: TList; aSrcTypes: TSrcTypes); override;

      Function    CreateValue(Index : integer; Name : string; Addr,Size,AType : integer) : TModelValue;
      Function    FindValue(Index : integer; Name : string; Addr,Size : integer) : TModelValue;

      function    GetFullName : string;

      procedure AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode); override;
      procedure SetNeedCalculate; override;
      procedure Error(AError : TMessageType; AMsg : string; HelpCtx : integer; AContact : pointer);
      { AError: erWarning,erError,erRTError; AContact: TContactModel }
      property  MemSrc: TMemoryDataSource read FMemSrc;
      property  MemSrcs[Index : integer] : TMemoryDataSource read GetMemSrcs write SetMemSrcs;
      property  MemView[Index : integer] : TBitArray read GetMemSrcsView write SetMemSrcsView;
      property  CountMemSrc : integer read GetCountMemSrc;
      property  MemTraced: boolean read FMemTraced write FMemTraced;
      property  Scheme: TSchemeModel read FScheme write SetScheme;
      property  Name: string read FName;
      property  ID: TID read FID;
      property  Bounds: TRect read FBounds;
      property  Owner: TSchemeModel read FOwner write FOwner;
      property  Master: TSchemeModel read FOwner;
      property  Contacts: TNList read FContacts;
      property  Delay: TTime read FDelay write fDelay;

      function  GetParam(Index : string; var Data : Pointer; var Size : integer) : integer;
      Procedure ClearMemSrcView;
    // Работа с основной памятью
      // Обращения к памяти (по умолчанию трассируются)
      procedure Write(Addr : integer; Value : PChar); virtual;
      function  Read(Addr,Count : integer):PChar; virtual;
      procedure ReadBytes(Addr,Count : integer; Var Buf); virtual;
      procedure WriteBytes(Addr,Count : integer; Var Buf); virtual;
      // Прямая запись в память (минуя истему моделирования)
      procedure DirectWrite(Addr : integer; Value : PChar); virtual;
    // Работа с памятями
      // Обращения к памяти (по умолчанию трассируются)
      procedure mWrite(Index : integer; Addr : integer; Value : PChar); virtual;
      function  mRead(Index : integer; Addr,Count : integer):PChar; virtual;
      procedure mReadBytes(Index : integer; Addr,Count : integer; Var Buf); virtual;
      procedure mWriteBytes(Index : integer; Addr,Count : integer; Var Buf); virtual;
      // Прямая запись в память (минуя истему моделирования)
      procedure mDirectWrite(Index : integer; Addr : integer; Value : PChar); virtual;
      Function  CreateMemory(Size : integer; Name : string) : integer; virtual;

      { Обеспечивает ОДНОКРАТНОЕ помещение модели }

      function  FindContactPerName(Name : PChar):pointer; {TContactModel}
      function  FindContactPerIndex(Index : integer):pointer;
      function  SameName(AName : string):boolean;
      Function  FindContactByID(aID : TID) : pointer;

      constructor Create(ACorpus  : TCorpus;
                         AOwner   : TSchemeModel;
                         AManager : TModelManager;
                         AID      : TID;
                         aModelType : TModelType);
      constructor CreateCopy(APattern : TCorpusModel; AOwner : TSchemeModel);
      destructor  Destroy; override;
      Procedure   Load(S : TLoader); override;
      Procedure   Save(S : TSaver); override;
  { Преобразует список связей в контактах FLinks: TContact -> TContactModel }
      procedure   PostCompile;
      function    Copy(AOwner : TSchemeModel): TCorpusModel; virtual;

{ TODO : Delete load functions }
      function    LoadMemory(AFileName: string):integer; // грузит из файла в память
      function    mLoadMemory(Index : integer; AFileName: string):integer;
      Function    LoadMemory_MEM(Index : integer; aFileName : string) : integer;
      Function    LoadMemory_COFF(Index : integer; aFileName : string) : integer;
      Function    LoadMemory_HEX(Index : integer; aFileName : string) : integer;
      Function    LoadMemory_BIN(Index : integer; aFileName : string) : integer;

      function    GetPath: TList;
      function    GetPathAsString: string; override;
      function    GetPathAsNames: string;

      Procedure   AfterCreate; virtual;
      procedure   Exec; { Выполнить модель }
      procedure   ChangeContact(aContact: pointer; aNewValue: PChar);
      procedure   ChangeContactZ(aContact: pointer);
      procedure   ChangeDelayTo(aDelay: TTime);
    published
      procedure OnProcessChanged; // установить значения на менявшихся контактах.
  end;

  TSchemeLinker = class(TCorpusModel)
    Private
      FProjectName,
      FFileName : string;
      property ProjectName: string read FProjectName write FProjectName;
      property FileName: string read FFileName write FFileName;

    Public
      function    Copy(AOwner : TSchemeModel): TCorpusModel; override;
      constructor CreateCopy(APattern : TSchemeLinker; AOwner : TSchemeModel);
      constructor Create(ACorpus  : TCorpus;
                         AOwner   : TSchemeModel;
                         AManager : TModelManager;
                         AID      : TID);
      procedure   Write(Addr : integer; Value : PChar); override;
      function    Read(Addr,Count : integer):PChar; override;
      procedure   MakePerformanceInfo; override;
  end;

{ Для многопользовательского доступа к DLL. Когда исчезает последний
  пользователь - библиотеку можно выгружать.             }
  TLibManager = class(TPublic)
    Handle : THandle;
    Constructor Create;
    destructor Destroy; override;
  end;

  TDLLLinker = class(TCorpusModel)
    Private
      CallOnChanged : boolean; { True - вызывать модель при изм. конт.-ов }
      CallOnTime    : boolean;
      FMemType  : TMemoryType;
      FMemSize  : integer;
      FLibName, fProcName: string; // DLL name, Function name
      FLibManager : TLibManager;
      Correct       : boolean; { False-ошибка формата корпуса }
      OnChangedTime, ExecAfterTime: TDateTime;
      WasCalls      : integer;

      FDebugWindows : TNList;
      fLastStartTime: int64;
      procedure CheckDelay; { TODO : Нужно вызывать если режим поглощения вызовов! }
      { Инициализирует точки входа в DLL и устанавливает Enabled }
      Procedure   InitEntryPointsForCorpus(aCorpus : TCorpus);
      procedure   InitEntryPoints(LibName,ProcName : string);
      property    LibManager: TLibManager read FLibManager write FLibManager;

    protected
      property PMemSize: integer read FMemSize write FMemSize;
      property PMemTYpe: TMemoryType read FMemType write FMemType;
      function GetCalls:integer; override;
      function GetCallsTime:TDateTime; override;
      procedure InitModel(Action: integer);
    Public
      FillType: TMemorySet;
      fRContacts: TList; // те из FContacts, с которых могут читать модели
      Enabled       : boolean; { True - доступны все средства DLL }
      Model : IModel; // интерфейс во внешнюю модель
      ModelGeneralControl : IGeneralControl; //~
      ModelOptions: integer;
      _Init : TInit;
      Mems  : TList; // TMemory (from MemoryExt.pas)
      LastInstr : TInstrType;
      IsRunInstr : boolean;

      property  MemType: TMemoryType read FMemType;
      property  MemSize: integer read FMemSize;
      property  DebugWindows : TNList read FDebugWindows;
      property  LibName: string read fLibName;
      property  ProcName: string read fProcName;
      constructor CreateCopy(APattern : TDLLLinker; AOwner : TSchemeModel);
      constructor Create(ACorpus  : TCorpus;
                         AOwner   : TSchemeModel;
                         AManager : TModelManager;
                         AID      : TID);
      constructor CreateCPU(LibName,ProcName : string);
      destructor  Destroy; override;
      Procedure   Load(S : TLoader); override;
      Procedure   Save(S : TSaver); override;

    // Memory
      function    FindMemory(aMemoryName: string):pointer; // TMemory
      procedure   LoadMemoryFromFile(aMemoryName, aFileName: string);

      procedure   DirectWrite(Addr : integer; Value : PChar); override;
      procedure   Write(Addr : integer; Value : PChar); override;
      function    Read(Addr,Count : integer):PChar; override;
      procedure   ReadBytes(Addr,Count : integer; Var Buf); override;
      procedure   WriteBytes(Addr,Count : integer; Var Buf); override;
    // Memorys
      procedure   mWrite(Index : integer; Addr : integer; Value : PChar); override;
      function    mRead(Index : integer; Addr,Count : integer):PChar; override;
      procedure   mReadBytes(Index : integer; Addr,Count : integer; Var Buf); override;
      procedure   mWriteBytes(Index : integer; Addr,Count : integer; Var Buf); override;
      // Прямая запись в память (минуя истему моделирования)
      procedure   mDirectWrite(Index : integer; Addr : integer; Value : PChar); override;
      Function    CreateMemory(Size : integer; Name : string) : integer; override;

      function    Copy(AOwner : TSchemeModel): TCorpusModel; override;
      procedure   InsertContact(AName : PChar; ADim : integer; PContact : pointer; AOptions : integer);
      Procedure   DizAssembler(Data:Pointer; var AsmLine:PChar);
      Function    GetInstrSize(Data : pointer):integer;
      Procedure   AfterCreate; override;
      Function    GetMaxInstrLength : integer;
      Function    GetCodeMemoryWordSize : integer;
      procedure   ChangeModelOptions(AOptions: integer); // flOnTime, flOnChange
    // Debugging
      Procedure   AddWindow(P : Pointer);
      Procedure   DelWindow(P : Pointer);
      Procedure   CheckStoping;
      Procedure   AddStoping(InstrType : TInstrType);
      Function    FindStoping(T : TTime) : integer;
  private
    Function  GetStoping(Index : comp) : boolean;
  public
    ExecStep: procedure of object;
    FStopList : TCompList;
    FInstrList : TList;
    LineRuner : boolean; // Признак выполения моделью программы
    property  Stoping[Index : comp] : boolean read GetStoping;
    Function  NextStoping(Time : comp) : comp; virtual;
  published
    procedure   AutoStart; { для моделей реального времени - шаг }
    procedure   ExecStep_; { для моделей реального времени - шаг }
    procedure   ExecStep_Timed; { для моделей реального времени - шаг }
    procedure   ExecStep_CPU; { для моделей реального времени - шаг }
    procedure   ExecStep_CPU_Timed; { для моделей реального времени - шаг }
    procedure   ExecModel_;
    procedure   ExecModel_Timed; { Выполнить модель }
    procedure   ExecModel_CPU;
    procedure   ExecModel_CPU_Timed; { Выполнить модель }
    procedure   MakePerformanceInfo; override;
  end;

  TVHDLLinker = class(TCorpusModel)
    Arch, Entity : TObject;
    QUE          : pointer; // VHDL_Engine.TProcess
    constructor Create(ACorpus  : TCorpus;
                       AOwner   : TSchemeModel;
                       AManager : TModelManager;
                       AID      : TID);
    constructor CreateVHDL(ACorpus  : TCorpus;
                           AOwner   : TSchemeModel;
                           AManager : TModelManager;
                           AID      : TID);
    procedure   CompileVHDL(aVHDLFile : string);
    procedure   _ExecModel; // вызывается при изменении на контакте
    procedure   DebugInfo; // вызывается при изменении на контакте
  end;

  TModelValue = class
  protected
    FOwner : TCorpusModel;
    FIndex : integer;
    FName : string;
    FAddr, FSize : integer; // в битах
    FType  : integer;
    Function  GetValue : string;
    Procedure SetValue(S : string);
    Function  GetRealValue : string;
    Function  GetRealValueInt : integer;
    Function  GetValueInt : integer;
    Procedure SetValueInt(I : integer);
  public
    property Owner : TCorpusModel read FOwner;
    property Name  : string read FName;
    property Value : string read GetValue write SetValue;
    property RealValue : string read GetRealValue;
    property RealValueInt : integer read GetRealValueInt;
    property ValueInt : integer read GetValueInt write SetValueInt;
    property Addr  : integer read FAddr;
    property Size  : integer read FSize;
    property Type_ : integer read FType;
    property Index : integer read FIndex;
    constructor Create(AOwner: TCorpusModel; aIndex : integer; AName: string; AAddr, ASize,AType: integer);
  end;

  TModelValues = class(TNList)
  protected
    function GetValue(n: integer):TModelValue;
  public
    property Values[n: integer]: TModelValue read GetValue; default;
  End;

function CreateDLLLinker(ACorpus  : TCorpus;
                         AOwner   : TSchemeModel;
                         AManager : TModelManager;
                         AID      : TID):TDllLinker;

implementation

Uses
  WinterSupport, MemoryExt, FormPerformanceView, Shadow,
  ContactModel, GiveService, UScheme, ModelingSession, WInterSupport2,
  TimeNavigatorForm, ULanguage, Phrase, UModelingStop, UCPU, VHDL;

procedure   TCorpusModel.ChangeDelayTo(aDelay: TTime);
var i: integer;
begin
  fDelay := aDelay;
  for i:=0 to Contacts.Count-1 do
    TContactModel(Contacts.list[i]).fDelay := aDelay;
end;

//fChangedContacts : PContacts; // TContactModel array
//fChangedCount    : integer;   // сколько контактов менялось (т.е. записано в fChangedCount)
procedure TCorpusModel.OnProcessChanged; // установить значения на менявшихся контактах.
var i: integer;
begin
  for i := 0 to fChangedCount-1 do
    TContactModel(fChangedContacts[i]).DoSetValueAfter;
  fChangedCount := 0;
end;

procedure TCorpusModel.ChangeContact(aContact: pointer; aNewValue: PChar);
begin
  if fChangedCount>Contacts.Count-1 then
    begin
      Error(erError,Ph(pherDoubleSetValue), -1, aContact);
      exit;
    end;
  fChangedContacts[fChangedCount] := aContact;
  with TContactModel(aContact) do
    CopyPCharValue(aNewValue, pChar(fDelayValue), Dimension); // was move!!!
  if fChangedCount=0 then // если это первый изменившийся контакт
    Session.ModelManager.Add(OnProcessChanged, Delay, lvSetContact);
  inc(fChangedCount);
end;

procedure TCorpusModel.ChangeContactZ(aContact: pointer);
begin
  if fChangedCount>Contacts.Count-1 then
    begin
      Error(erError,Ph(pherDoubleSetValue), -1, aContact);
      exit;
    end;
  fChangedContacts[fChangedCount] := aContact;
  with TContactModel(aContact) do
    FillChar(fDelayValue[1], dimension, 'Z');
  if fChangedCount=0 then // если это первый изменившийся контакт
    Session.ModelManager.Add(OnProcessChanged, Delay, lvSetContact);
  inc(fChangedCount);
end;

procedure TCorpusModel.SetScheme(aScheme: TSchemeModel);
begin
  aScheme.Attach{$IFDEF DInfo}(Self){$ENDIF};
  fScheme.Detach{$IFDEF DInfo}(Self){$ENDIF};
  fScheme := aScheme;
end;

procedure TCorpusModel.AddItems(aList: TList; aSrcTypes: TSrcTypes);
var
  i: integer;
  t: TSrcTypes;
begin
  if stSelf in aSrcTypes then
    for i:=0 to fContacts.Count-1 do
      TBaseModel(fContacts.list[i]).AddItems(aList, [stSelf]);
  t := [];
  if stLocal in aSrcTypes then include(t, stLocal);
  if stInternal in aSrcTypes then include(t, stInternal);
  if assigned(fScheme) and (t<>[]) then fScheme.AddItems(aList, t);
end;

function    TCorpusModel.GetPath: TList;
{ Маршрут:
  CorpusN_ID
  ..
  Corpus2_ID
  Corpus1_ID
}
var
  Cur: TCorpusModel;
begin
  Result:=TList.Create;
  try
    Cur:=Self;
    while Assigned(Cur) do
      begin
        Result.Add(pointer(Cur.ID));
        Cur:=Cur.Owner.Corpus;
      end;
  except
    Result.Free;
    raise;
  end;
end;

function    TCorpusModel.GetPathAsString: string;
var l: TList;
Begin
  try
    l := GetPAth;
    Result:=ListToStr(l);
    l.Free;
  except
    Result:='';
  End;
End;

function    TCorpusModel.GetPathAsNames: string;
begin
  Result:=FName;
  if FOwner<>nil then
    if FOwner.Corpus<>nil then Result:=Result+'\'+TCorpusModel(FOwner.Corpus).GetPathAsNames;
end;

function TModelValues.GetValue(n: integer):TModelValue;
begin
  Result:=List^[n];
end;

function TModelValue.GetValue :string;
Var M : TBitArray;
begin
  M:=fOwner.MemView[FIndex];
  if Assigned(M) then Result:=M.Read(FAddr,FSize)
    else Result:='?';
end;

Procedure TModelValue.SetValue(S : string);
Var
  MS : TMemoryDataSource;
Begin
  MS:=fOwner.MemSrcs[Index];
  fOwner.MemView[Index]:=nil;
  if Length(S)>Size then S:=Copy(S,1,Size);
  MS.Write(Addr, S, Session.ModelManager.Time); // !!!!!!!!!!!!
End;

Function  TModelValue.GetRealValue : string;
Var MS : TMemoryDataSource;
Begin
  MS:=fOwner.MemSrcs[FIndex];
  Result:=MS.Read(Addr,Size);
End;

Function  TModelValue.GetRealValueInt : integer;
Begin
  Result:=BinStrToInt(GetRealValue);
End;

Function  TModelValue.GetValueInt : integer;
Begin
  Result:=BinStrToInt(GetValue);
End;

Procedure TModelValue.SetValueInt(I : integer);
Begin
  Value:=IntToBinStr(I,Size);
End;

constructor TModelValue.Create(AOwner: TCorpusModel; aIndex : integer; AName: string; AAddr, ASize,AType: integer);
begin
  inherited Create;
  FOwner:=AOwner;
  FIndex:=aIndex;
  FSize:=ASize;
  FAddr:=AAddr;
  FName:=AName;
  FType:=aType;
end;
//______________________________________________________________________________

Constructor TLibManager.Create;
begin
  Inherited Create;
  if HeapList=nil then HeapList:=TNList.Create;
  HeapList.Add(Self); Attach{$IFDEF DInfo}(self){$ENDIF};
end;

destructor TLibManager.Destroy;
begin
  if Handle<>0 then
    if not FreeLibrary(Handle) then re(Ph(pherNotUnloadLibrary));
  inherited Destroy;
end;

{ Список строк PChar, запрошенных из модели через ReadValue. Строки
  из этого списка очищаются по окончании выполнения модели.  }

{=========================== TSchemeLinker ===========================}
function    TSchemeLinker.Copy(AOwner : TSchemeModel): TCorpusModel;
begin
  result := TSchemeLinker.CreateCopy(Self, AOwner);
{ Теперь создадим также копию схемы собственно (пока у нас есть только
  корпус) и вызовем Link, что бы связать схему с корпусом) }
  Session.AddScheme(Result, ProjectName, FileName, '');
end;

constructor TSchemeLinker.CreateCopy(APattern : TSchemeLinker; AOwner : TSchemeModel);
begin
  inherited CreateCopy(APattern, AOwner);
  ProjectName := APattern.ProjectName;
  FileName    := APattern.FileName;
  OwnerProjectName:=aPattern.OwnerProjectName;
  OwnerFileName:=aPattern.OwnerFileName;
  OwnerTitle:=aPattern.OwnerTitle;
end;

constructor TSchemeLinker.Create(ACorpus  : TCorpus;
                                 AOwner   : TSchemeModel;
                                 AManager : TModelManager;
                                 AID      : TID);
begin
  inherited Create(ACorpus, AOwner, AManager, AID, mtScheme);
  ProjectName := ACorpus.ProjectName;
  FileName    := ACorpus.FileName;
end;

procedure   TSchemeLinker.Write(Addr : integer; Value : PChar);
begin { Для схем не поддерживается }
end;

function    TSchemeLinker.Read(Addr,Count : integer):PChar;
begin { Для схем не поддерживается }
  Read:=nil;
end;

{========================== TDLLLinker ===============================}
function    TDLLLinker.FindMemory(aMemoryName: string):pointer; // TMemory
var i: integer;
begin
  result := nil;
  if not Assigned(Mems) then exit;
  for i := 0 to Mems.Count-1 do
    if StrIComp(pChar(TMemory(Mems.list[i]).Name), pChar(aMemoryName))=0 then
      begin
        result := Mems.list[i];
        exit;
      end;
end;

procedure   TDLLLinker.LoadMemoryFromFile(aMemoryName, aFileName: string);
var D : TMemory;
begin
  if aMemoryName = '' then D := Mems[0] else D := FindMemory(aMemoryName);
  D.LoadFromFile(pChar(aFileName));
end;

procedure   TDLLLinker.ChangeModelOptions(AOptions: integer); // flOnTime, flOnChange
begin
  if not CallOnTime and ((AOptions and flOnTime)<>0) then
    Manager.AddSub(ExecStep, lvExecDevice);
  CallOnChanged:=(AOptions and flOnChange)<>0;
  CallOnTime:=(AOptions and flOnTime)<>0;
end;

function TDLLLinker.GetCalls:integer;
begin
  Result:=WasCalls;
end;

function TDLLLinker.GetCallsTime:TDateTime;
begin
  Result:=OnChangedTime+ExecAfterTime;
end;

Procedure TDLLLinker.InitEntryPointsForCorpus(aCorpus : TCorpus);
var CPU: TCPU;
Begin
  if aCorpus.ModelType[dmBlackBox] then
    begin
      CPU := CPUList.FindCPUByName(aCorpus.Parameters[dpBlackBoxName]);
      if Assigned(CPU) then
        InitEntryPoints(SetRelativePath(ProgramPath,CPU.ModelDLLFile),CPU.ModelDLLProc)
      else
        InitEntryPoints('','');
    end
  else
    if not aCorpus.Project.ExistData(ACorpus.FileName) then
      Error(erError,Ph(pherDeviceWasDeleted),0,nil)
    else
      InitEntryPoints(ACorpus.FullName(ACorpus.Parameters[dpDllFileName]),
                  ACorpus.Parameters[dpDllProcName]);
End;

procedure TDLLLinker.InitEntryPoints(LibName,ProcName : string);

  procedure CheckError(p : pointer; AError :TMessageType; AMsg : string; HelpCtx : integer);
  begin
    if Assigned(p) then exit;
    Error(AError, AMsg, HelpCtx, nil);
  end;

begin
  Enabled := not fDisabled;
  if not Enabled then exit;
  fLibName := ExpandFileName(LibName);
  fProcName := ProcName;
  _Init:=IntSupport.GetIntModel(LibName, ProcName);
  Enabled:=Assigned(@_Init);
  if Enabled then exit;
  LibManager:=TLibManager.Create;
  LibManager.Attach{$IFDEF DInfo}(Self){$ENDIF};
  LibManager.Handle := LoadLibrary(PChar(LibName));
  with LibManager do
    begin
      if Handle = 0 then
        begin
          Error(erError, Format(Ph(pherNotLoadModel),[LibName]), 30, nil);
          exit;
        end;
      @_Init       :=GetProcAddress(LibManager.Handle,PChar(ProcName+'_Init'));
    end;
  Enabled:=Assigned(@_Init);
  CheckError(@_Init,erError, Format(Ph(pherNotFoundInitFunction),[ProcName,LibName]),29);
end;

procedure TDLLLinker.ExecStep_;
var
  t: TTime;
  i: integer;
  p: PPointerList;
begin
  HLCCADInterfaceObj.SetCorpus(Self);

  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;

  t := Model.ExecAfter;

  CheckStoping;
  CallOnTime:=t>=0;
  if CallOnTime then Manager.Add(ExecStep, t, lvExecDevice);
end;

procedure TDLLLinker.ExecStep_Timed;
var
  t: TTime;
  i: integer;
  p: PPointerList;
begin
  HLCCADInterfaceObj.SetCorpus(Self);

  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;

  StartTimer;
  t := Model.ExecAfter;
  Inc(CallTime, StopTimer);
  inc(CallCount);

  CheckStoping;
  CallOnTime:=t>=0;
  if CallOnTime then Manager.Add(ExecStep, t, lvExecDevice);
end;

procedure TDLLLinker.ExecStep_CPU;
var
  t: TTime;
  i: integer;
  p: PPointerList;
begin
  HLCCADInterfaceObj.SetCorpus(Self);

  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;

  t := Model.ExecAfter;

  CheckStoping;
  CallOnTime:=t>=0;
  if CallOnTime then Manager.Add(ExecStep, t, lvExecDevice);
end;

procedure TDLLLinker.ExecStep_CPU_Timed;
var
  t: TTime;
  i: integer;
  p: PPointerList;
begin
  HLCCADInterfaceObj.SetCorpus(Self);

  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;

  StartTimer;
  t := Model.ExecAfter;
  inc(CallTime, StopTimer);
  inc(CallCount);

  CheckStoping;
  CallOnTime:=t>=0;
  if CallOnTime then Manager.Add(ExecStep, t, lvExecDevice);
end;

procedure TDLLLinker.AutoStart;
begin
  HLCCADInterfaceObj.SetCorpus(Self);
  Model.AutoStart;// _AutoStart(IntMem);
  CheckStoping;
  HLCCADInterfaceObj.ResetCorpus;
end;

function CreateDLLLinker(ACorpus  : TCorpus;
                         AOwner   : TSchemeModel;
                         AManager : TModelManager;
                         AID      : TID):TDllLinker;
begin
  result := TDLLLinker.Create(ACorpus, AOwner, AManager, AID);
end;

function    TDLLLinker.Copy(AOwner : TSchemeModel): TCorpusModel;
begin
  Result := TDLLLinker.CreateCopy(Self, AOwner);
end;

constructor TDLLLinker.CreateCopy(APattern : TDLLLinker;
                                  AOwner : TSchemeModel);
begin
  inherited CreateCopy(APattern,AOwner);
  OwnerProjectName:=aPattern.OwnerProjectName;
  OwnerFileName:=aPattern.OwnerFileName;
  OwnerTitle:=aPattern.OwnerTitle;

  Writer    := true;
  Mems      := TList.create;
  fRContacts:=TList.create; // те из FContacts, с которых могут читать модели - будет заполнен позже
  FSourceProjectName := aPattern.FSourceProjectName;
  fDisabled := aPattern.fDisabled;
  fLibName  := aPattern.LibName;
  fProcName := aPattern.ProcName;
  FillType  :=APattern.FillType;
  LibManager:=APattern.LibManager;
  LibManager.Attach{$IFDEF DInfo}(Self){$ENDIF};
  PMemType:=APattern.MemType;
  @_Init         :=@APattern._Init;
  Enabled:=APattern.Enabled;
  InitModel(acModel);
  AfterCreate;
  ExecOn := not Enabled; // disable model starting
end;

constructor TDLLLinker.Create(ACorpus  : TCorpus;
                              AOwner   : TSchemeModel;
                              AManager : TModelManager;
                              AID      : TID);
begin
  inherited Create(ACorpus, AOwner, AManager, AID, mtDLL);
  Writer := true;
  Mems := TList.create;
  fRContacts:=TList.create; // те из FContacts, с которых могут читать модели
  fDisabled := aCorpus.Flags[cfNotModeling];
  FSourceProjectName := aCorpus.ProjectName;;
  FMemSrcs:=TNList.Create;
  FMemSrcsView:=TNList.Create;
  FillType:=ACorpus.MemorySet;
  PMemType:=mtNone;

  InitEntryPointsForCorpus(ACorpus);
  if Session=nil then InitModel(acVHDL)
    else InitModel(acModel);
  LineRuner:=True;
  AfterCreate;
  ExecOn := not Enabled; // disable model starting
end;

constructor TDLLLinker.CreateCPU(LibName,ProcName : string);
Begin
  inherited Create(nil, nil, nil, 0, mtDLL);
  InitEntryPoints(LibName,ProcName);
  InitModel(acDizAsm);
End;

procedure TDLLLinker.InitModel(Action: integer);
var
  i: integer;
  P : PModel;
begin
  if not Enabled then exit; { Если не удалось установить точки входа в DLL }
  HLCCADInterfaceObj.SetCorpus(self);
  Correct:=true;
  P:=_Init(@HLCCADInterface, Action); // создать модель - мсожет вызывать InsertContact где может Correct:=false
  if Not Assigned(P) then
    begin
      Error(erError, Ph(pherModelCreatingError), 0, nil);
      Enabled:=False;
      exit;
    end;
  Model:=P^;
{  if Model.Version>HighestModelVersion then
    begin
      Error(erError, ph(phmfeModelVersionError), nil);
      exit;
    end;}
  if Action=acDizAsm then
    Begin
      HLCCADInterfaceObj.ResetCorpus;
      Exit;
    End;
  ModelOptions:=Model.Options;// _Options;
  if ModelOptions and flCPU<>0 then
    begin
      if Options.SaveTime then
        begin
          if Options.SaveTrace then ExecStep  := ExecStep_CPU_Timed  else ExecStep  := ExecStep_Timed;
          if Options.SaveTrace then ExecModel := ExecModel_CPU_Timed else ExecModel := ExecModel_Timed;
        end
      else
        begin
          if Options.SaveTrace then ExecStep  := ExecStep_CPU  else ExecStep  := ExecStep_;
          if Options.SaveTrace then ExecModel := ExecModel_CPU else ExecModel := ExecModel_;
        end;
      if not Correct then
        begin
          Model.OnDestroy;
          Model := nil;
        end;
    end
  else
    begin
      if Options.SaveTime then ExecStep  := ExecStep_Timed  else ExecStep  := ExecStep_;
      if Options.SaveTime then ExecModel := ExecModel_Timed else ExecModel := ExecModel_;
      Correct   := Model.Correct;
    end;
  if Correct then
    begin
      if ModelOptions and flReadWrite<>0 then
        begin
          if ModelOptions and flReadWrite=flReadWrite then PMemType:=mtRAM else PMemType:=mtROM;
          i:=Model.MemorySize;
          PMemSize:=i;
        end;
      if Assigned(Session) then
      if Assigned(Session.ModelManager) then
        begin
          CallOnTime:=(ModelOptions and flOnTime)<>0;
          if CallOnTime then
            Session.ModelManager.Add(ExecStep, 0, lvExecDevice);
          Session.ModelManager.Add(AutoStart, 0, lvExecAutostart);
        end;
      CallOnChanged:=(ModelOptions and flOnChange)<>0;
    end
  else
    Error(erError, Ph(pherIncorrectDeviceParameters), 31, nil);
  PMemSrc:=TMemoryDataSource.Create(MemSize, Options.SaveTrace, nil, False, FillType);
  MemSrc.Attach{$IFDEF DInfo}(Self){$ENDIF};
  HLCCADInterfaceObj.ResetCorpus;
  if Delay<1 then
    Error(erError, Ph(pherIncorrectDeviceDelay), 32, nil);
  if Action=acModel then CompileProcess.AddDevice;
  Model.QueryInterface(GID_IGeneralControl,ModelGeneralControl);
end;

procedure   TDLLLinker.InsertContact(AName : PChar; ADim : integer; PContact : pointer; AOptions : integer);
Const
  Flags : array[0..5] of integer = (
    flRead, flWrite, flReadWrite, flWrite, flWrite, flWrite);
{   mtIn 0  mtOut 1  mtBi 2       mtZ 3    mtOC 4   mtOE 5 }
Type
  PPtr = ^Pointer;
var
  C : TContactModel;
  S : string;
begin
  C:=FindContactPerName(AName);
  PPtr(PContact)^:=C;
  if not Assigned(C) then
    begin
      Error(erError, Format(Ph(pherContactByNameNotFound),[AName]), 25, nil);
      Correct:=false;
      exit;
    end;
  if C.Dimension<>ADim then
    begin
      Error(erError, Ph(pherIncorrectContactDimension)+'('+IntToStr(ADim)+')', 24, C);
      Correct:=false;
      exit;
    end;
{ ContactOptions
  mtIn  = 0; mtOut = 1; mtBi  = 2; mtZ   = 3; mtOC  = 4; mtOE  = 5; }
  if AOptions and Flags[Ord(C.OutType)]<>AOptions then
    begin
      if AOptions and flReadWrite<>0 then s:=Ph(phRead)+'/'+Ph(phWrite) else
        if AOptions and flRead<>0 then s:=Ph(phRead) else
          if AOptions and flWrite<>0 then s:=Ph(phWrite) else
      Error(erError, Format(Ph(pherIncorrectContactTypeNeed),[s]), 33, C);
      Correct:=false;
      exit;
    end;
end;

Procedure   TDLLLinker.DizAssembler(Data:Pointer; var AsmLine:PChar);
Begin
  AsmLine:=nil;
  try
    Model.DizAssembler(Data,AsmLine)
  except End;
End;

Function    TDLLLinker.GetInstrSize(Data : pointer):integer;
Begin
  Result:=Model.GetInstrSize(Data)
End;

Procedure   TDLLLinker.AfterCreate;
Begin
  if Not Assigned(Model) then Exit;
  HLCCADInterfaceObj.SetCorpus(Self);
  Model.AfterCreate;
  HLCCADInterfaceObj.ResetCorpus;
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if (ModelOptions and flCPU)<>0 then AddCPU(Self);
  {$ENDIF}
  {$ENDIF}
End;

Function    TDLLLinker.GetMaxInstrLength : integer;
Begin
  Result:=1;
  if Not Assigned(Model) then Exit;
  HLCCADInterfaceObj.SetCorpus(Self);
  Result:=Model.GetMaxInstrLength;
  HLCCADInterfaceObj.ResetCorpus;
End;

Function    TDLLLinker.GetCodeMemoryWordSize : integer;
Begin
  Result:=8;
  if Not Assigned(Model) then Exit;
  Result:=Model.GetCodeMemoryWordSize;
End;

Procedure   TDLLLinker.AddWindow(P : Pointer);
Begin
  if Not Assigned(FDebugWindows) then FDebugWindows:=TNList.Create;
  FDebugWindows.Add(P);
End;

Procedure   TDLLLinker.DelWindow(P : Pointer);
Var I : integer;
Begin
  if Not Assigned(FDebugWindows) then Exit;
  For I:=FDebugWindows.Count-1 downto 0 do
    TModelingStopItem(FDebugWindows[I]).DeletePtr(P);
End;

// Проверка точек останова
Procedure   TDLLLinker.CheckStoping;
{$IFDEF WithWinter}
Var
  I : integer;
  F,FF : boolean;
  W    : TModelingStopItem;
{$ENDIF}
Begin
  // Если инструкция не выполнялась
  if not IsRunInstr then exit;
  IsRunInstr:=False;
//  if Model.IsInstructionRun=0 then Exit;
  // Добавить время исполения команды
//  AddStoping(itSimple);

  // Если список пуст
  if Not Assigned(FDebugWindows) then Exit;
  // Проверить все окна для этой модели на точки останова
  {$IFDEF WithWinter}
  F:=Modeling.StopModeling;
  For I:=FDebugWindows.Count-1 downto 0 do
    begin
      W:=TModelingStopItem(FDebugWindows[I]);
      FF:=W.IsStoping;
      if FF then
        begin
          if W.TraceType=ttEmpty then W.Free;
          F:=True;
        end;
    end;
  Modeling.StopModeling:=F;
  {$ENDIF}
End;

Procedure  TDLLLinker.AddStoping(InstrType : TInstrType);
begin
  LastInstr:=InstrType;
  IsRunInstr:=True;
  if not Options.SaveTrace then exit;
  if FStopList=nil then
    begin FStopList:=TCompList.Create; FInstrList:=TList.Create; end;
  FStopList.Add(Session.ModelManager.Time);
  FInstrList.Add(Pointer(InstrType));
end;

Function   TDLLLinker.FindStoping(T : TTime) : integer;
begin
  if FStopList=nil then Result:=-1
   else
     begin
       Result:=FStopList.Find(T);
       if Result<-1 then Result:=Abs(Result);
       if (Result=-1) and (FStopList.Count>0) then
         begin
           if FStopList.Count>0 then
             if FStopList.Comps[0]>T then
                Result:=0;
         end;
     end;
end;

destructor TDLLLinker.Destroy;
var i: integer;
begin
  if Assigned(Model) then Model.OnDestroy;
  if Assigned(FDebugWindows) then
    Begin
      FDebugWindows.Clear;
      FDebugWindows.Free;
    End;
  if assigned(mems) then
    for i:=0 to mems.count-1 do
      TMemory(mems.list[i]).Corpus := nil;
  mems.Free;
  ModelGeneralControl:=nil;
  Model:=nil;
  MemSrc.Detach{$IFDEF DInfo}(Self){$ENDIF};
  FStopList.Free;
  FInstrList.Free;

  LibManager.Detach{$IFDEF DInfo}(Self){$ENDIF};
  inherited destroy;
end;

Procedure   TDLLLinker.Load(S : TLoader);
Begin
  Inherited Load(S);

  // Load parameters
  CallOnChanged:=S.Stream.ReadBoolean;
  Correct:=S.Stream.ReadBoolean;
  WasCalls:=S.Stream.ReadInt;
  Enabled:=S.Stream.ReadBoolean;
  if S.Stream.ReadBoolean then
    Begin
      if Not Assigned(FStopList) then FStopList:=TCompList.Create;
      FStopList.Load(S.Stream);
    End;

  // Load model
  HLCCADInterfaceObj.SetCorpus(Self);
  FTmpStream:=S.Stream;
  Model.Load;
  FTmpStream:=nil;
  HLCCADInterfaceObj.ResetCorpus;
End;

Procedure   TDLLLinker.Save(S : TSaver);
Var Pos : integer;
Begin
  Pos:=S.Stream.Position;
  Inherited Save(S);

  // Save parameters
  S.Stream.WriteBoolean(CallOnChanged);
  S.Stream.WriteBoolean(Correct);
  S.Stream.WriteInt(WasCalls);
  S.Stream.WriteBoolean(Enabled);
  S.Stream.WriteBoolean(Assigned(FStopList));
  if Assigned(FStopList) then FStopList.Save(S.Stream);

  // Save model
  HLCCADInterfaceObj.SetCorpus(Self);
  FTmpStream:=S.Stream;
  Model.Save;
  FTmpStream:=nil;
  HLCCADInterfaceObj.ResetCorpus;

  S.Stream.PutInt(Pos,S.Stream.Position);
End;

{ vTODO : Delete }procedure TDLLLinker.Write(Addr : integer; Value : PChar);
//Var Writer : TWriter;
begin
  MemSrc.Write(Addr, Value, Session.ModelManager.Time); // !!!!!!!!!!!!
//  Writer:=TWriter.Create(Addr, StrAssignByPChar(Value), MemSrc);
//  Manager.ExecAfter(Writer.Write, Delay, true);
end;

procedure TDLLLinker.DirectWrite(Addr : integer; Value : PChar);
begin
  if Assigned(Manager) then
    MemSrc.Write(Addr, Value, Manager.Time)
  else
    MemSrc.Write(Addr, Value, 0);
end;

function  TDLLLinker.Read(Addr,Count : integer):PChar;
var s: string;
begin
  s:=MemSrc.Read(Addr, Count);
  SaveString(s);
  Result:=PChar(s);
end;

function  TCorpusModel.GetPrincipical: boolean;
begin
  result := self is TDLLLinker;
end;

Function    TCorpusModel.CreateValue(Index : integer; Name : string; Addr,Size,AType : integer) : TModelValue;
Begin
  if Not Assigned(FValues) then FValues:=TModelValues.Create;
  // Создадим переменную
  Result:=TModelValue.Create(Self,Index,Name,Addr,Size,AType);
  try
    FValues.Add(Result);
  except
    Result.Free; raise;
  End;
End;

Function    TCorpusModel.FindValue(Index : integer; Name : string; Addr,Size : integer) : TModelValue;
Var I : integer;
Begin
  Result:=nil;
  if Not Assigned(FValues) then Exit;
  For I:=0 to FValues.Count-1 do
    Begin
      Result:=FValues.List[I];
      if (Result.Index=Index) and (Result.Name=Name) and (Result.Addr=Addr) and (Result.Size=Size) then Exit;
    End;
  Result:=nil;
End;

function  TCorpusModel.GetParam(Index : string; var Data : Pointer; var Size : integer) : integer;
Var P : TDeviceParameter;
begin
  P:=FParameters.ParamsByName[Index];
  if Assigned(P) then Begin result := p.GetType; Data:=P.Value; Size:=P.ValueSize; End
    else Begin result := -1; Data:=nil; Size:=0; End;
end;

Procedure TDLLLinker.ReadBytes(Addr,Count : integer; Var Buf);
begin
  MemSrc.ReadBytes(Addr, Count, Buf);
end;

Procedure TDLLLinker.WriteBytes(Addr,Count : integer; Var Buf);
begin
  MemSrc.WriteBytes(Addr, Count, Buf, Manager.Time);
end;

procedure TDLLLinker.mWrite(Index : integer; Addr : integer; Value : PChar);
Var MS : TMemoryDataSource;
begin
  MS:=MemSrcs[Index];
  MS.Write(Addr, Value, Session.ModelManager.Time); // !!!!!!!!!!!!
//  Writer:=TWriter.Create(Addr, StrAssignByPChar(Value), MemSrc);
//  Manager.ExecAfter(Writer.Write, Delay, true);
end;

procedure TDLLLinker.mDirectWrite(Index : integer; Addr : integer; Value : PChar);
Var MS : TMemoryDataSource;
begin
  MS:=MemSrcs[Index];
  if Assigned(Manager) then
    MS.Write(Addr, Value, Manager.Time)
  else
    MS.Write(Addr, Value, 0);
end;

function  TDLLLinker.mRead(Index : integer; Addr,Count : integer):PChar;
var
  s: string;
  MS : TMemoryDataSource;
begin
  MS:=MemSrcs[Index];
  s:=MS.Read(Addr, Count);
  SaveString(s);
  Result:=PChar(s);
end;

Procedure TDLLLinker.mReadBytes(Index : integer; Addr,Count : integer; Var Buf);
Var MS : TMemoryDataSource;
begin
  MS:=MemSrcs[Index];
  MS.ReadBytes(Addr, Count, Buf);
end;

Procedure TDLLLinker.mWriteBytes(Index : integer; Addr,Count : integer; Var Buf);
Var MS : TMemoryDataSource;
begin
  MS:=MemSrcs[Index];
  MS.WriteBytes(Addr, Count, Buf, Manager.Time);
end;

Function  TDLLLinker.CreateMemory(Size : integer; Name : string) : integer;
Var
  M : TMemoryDataSource;
Begin
  M:=TMemoryDataSource.Create(Size, Options.SaveTrace, nil, False, FillType);
  try
    M.Caption:=Name;
    Result:=FMemSrcs.Add(M);
  except
    M.Free; raise;
  End;
End;

procedure TDLLLinker.CheckDelay;
var t: int64;
begin
  t := Session.ModelManager.iTime;
  if t<>0 then
    if (t-fLastStartTime)<Delay then
      Error(erError,Ph(pherRecurrentCallingModels),-1,nil);
  fLastStartTime := t;
end;

procedure TDLLLinker.ExecModel_; { Выполнить модель }
var
  i: integer;
  p: PPointerList;
begin
  ExecOn:=false;
  if not CallOnChanged then exit;
  HLCCADInterfaceObj.SetCorpus(Self);
  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;
//  CheckDelay;
  Model.OnChanged;
end;

procedure TDLLLinker.ExecModel_Timed; { Выполнить модель }
var
  i: integer;
  p: PPointerList;
begin
  ExecOn:=false;
  if not CallOnChanged then exit;
  HLCCADInterfaceObj.SetCorpus(Self);
  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;
  StartTimer;
//  CheckDelay;
  Model.OnChanged;
  inc(CallTime, StopTimer);
  inc(CallCount);
end;

procedure TDLLLinker.ExecModel_CPU; { Выполнить модель }
var
  i: integer;
  p: PPointerList;
begin
  ExecOn:=false;
  if not CallOnChanged then exit;
  HLCCADInterfaceObj.SetCorpus(Self);
  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;
//  CheckDelay;
  Model.OnChanged;
  CheckStoping;
end;

procedure TDLLLinker.ExecModel_CPU_Timed; { Выполнить модель }
var
  i: integer;
  p: PPointerList;
begin
  ExecOn:=false;
  if not CallOnChanged then exit;
  HLCCADInterfaceObj.SetCorpus(Self);
  p := fRContacts.List;
  for i:= 0 to fRContacts.Count-1 do
    TContactModel(p[i]).CalcValue;
  StartTimer;
//  CheckDelay;
  Model.OnChanged;
  inc(CallTime, StopTimer);
  inc(CallCount);
  CheckStoping;
end;

procedure TCorpusModel.Exec; { Выполнить модель }
begin
  if ExecOn then exit else ExecOn := true;
  Manager.AddSub(ExecModel,lvExecDevice)
end;

Function  TDLLLinker.GetStoping(Index : comp) : boolean;
Begin
  Result:=Assigned(FStopList);
  if Not Result then Exit;
End;

Function  TDLLLinker.NextStoping(Time : comp) : comp;
Begin
  if Not Assigned(FStopList) then
    Begin Result:=Time; Exit; End;
  Result:=FStopList.Next(Time);
End;

{========================== TCorpusModel ===============================}
type
  PErrorParams = ^TErrorParams;
  TErrorParams = record
    AError   : TMessageType;
    AMsg     : string;
    AContact : pointer;
  end;

Procedure TCorpusModel.ClearMemSrcView;
Begin
  FMemSrcView.Free; FMemSrcView:=nil;
  if Assigned(FMemSrcsView) then FMemSrcsView.FreeAll;
End;

Function  TCorpusModel.GetMemSrcsView(Index : integer) : TBitArray;
Var I : integer;
Begin
  if Index=-1 then // Главная память
    Begin
      if Not Assigned(FMemSrcView) then
        FMemSrcView:=FMemSrc.GetTable(TimeCommander.SendedTime);
      Result:=FMemSrcView;
      Exit;
    End;
  For I:=FMemSrcsView.Count to Index do FMemSrcsView.Add(nil);
  if Not Assigned(FMemSrcsView[Index]) then
    FMemSrcsView[Index]:=MemSrcs[Index].GetTable(TimeCommander.SendedTime);
  Result:=FMemSrcsView[Index];
End;

Procedure TCorpusModel.SetMemSrcsView(Index : integer; B : TBitArray);
Var I : integer;
Begin
  if Assigned(B) then Exit;
  if Index=-1 then // Главная память
    Begin
      FMemSrcView.Free; FMemSrcView:=B;
      Exit;
    End;
  For I:=FMemSrcsView.Count to Index do FMemSrcsView.Add(nil);
  TObject(FMemSrcsView[Index]).Free;
  FMemSrcsView[Index]:=B;
End;

Function  TCorpusModel.GetCountMemSrc : integer;
Begin
  if Not Assigned(FMemSrcs) then Result:=0
    else Result:=FMemSrcs.Count;
End;

Function  TCorpusModel.GetMemSrcs(Index : integer) : TMemoryDataSource;
Begin
  if Index<0 then Result:=FMemSrc
    else
  if Index>=FMemSrcs.Count then Result:=nil
    else Result:=FMemSrcs[Index];
End;

Procedure TCorpusModel.SetMemSrcs(Index : integer; M : TMemoryDataSource);
Var I : integer;
Begin
  if Index=0 then
    Begin
      FMemSrc.Free;
      FMemSrc:=M;
    End
  else
    Begin
      Dec(Index);
      I:=FMemSrcs.Count;
      While I<Index do FMemSrcs.Add(nil);
      FMemSrcs[Index]:=M;
    End;
End;

Procedure TCorpusModel.MemError(S : string; HelpCtx : integer);
Var
  T : TTime;
  P : Pointer;
Begin
  T:=0;
  if Assigned(Session) then
    if Assigned(Session.ModelManager) then T:=Session.ModelManager.Time;
  P:=nil;
  if Assigned(FOwner) then P:=FOwner;
  MessageWindow.AddDebugMessage(
    erWarning, S, OwnerProjectName, OwnerFileName, OwnerTitle,
    Bounds.TopLeft, T, P, HelpCtx);
  Abort;
End;

Function TCorpusModel.LoadMemory(aFileName: string): integer;// грузит из файла в память
Begin
  Result:=mLoadMemory(-1,aFileName);
End;

Function TCorpusModel.mLoadMemory(Index : integer; aFileName: string): integer;
Var S : string;
Begin
  S:=UpperCase(ExtractFileExt(aFileName));
  if S='.HEX' then Result:=LoadMemory_HEX(Index,aFileName)
    else
  if S='.BIN' then Result:=LoadMemory_BIN(Index,aFileName)
    else
  if (S='.COFF') or (S='.COF') or (S='CFF') then Result:=LoadMemory_COFF(Index,aFileName)
    else Result:=LoadMemory_MEM(Index,aFileName);
End;

{ Формат прошивки
; $AN   - система счисления адреса
; $DN                                       данных

; $DD - размерность данных в битах
; $A    - установить адрес

; Эти установки по умолчанию
$AN 16
$DN 16
$DD 8
$A 20
11 12 13 14 15
}

Function TCorpusModel.LoadMemory_MEM(Index : integer; aFileName: string): integer;// грузит из файла в память
Var
  F : TextFile;
  AN,DN,DD,A : integer;
  Buf : string;
  Mem : TMemoryDataSource;

  Function  aNextStr : string;
  Var I : integer;
  Begin
    Result:='';
    if Buf='' then
      if EOF(F) then Buf:='' else
        While Not EOF(F) and (Buf='') do
          Begin
            Readln(F,Buf);
            Buf := TrimLeft(Buf);
            if Buf<>'' then
              if Buf[1]=';' then Buf:='';
          End;
    if Length(Buf)=0 then Exit;
    I:=Pos(' ',Buf);
    if I>0 then
      Begin
        Result:=System.Copy(Buf,1,I-1);
        Buf:=TrimLeft(System.Copy(Buf,I+1,High(Integer)));
      End
    else
      Begin
        Result:=Buf;
        Buf:='';
      End;
    if Result<>'' then
      if Result[1]=';' then
        Begin
          Buf:='';
          Result:=aNextStr;
        End;
  End;

  Procedure aInit;
  Begin
    IOResult;
    Assign(F,aFileName); System.Reset(F);
    if IOResult<>0 then
      MemError(Format(Ph(pherFileNotFound),[AFileName]),18);
    AN:=16; // Сс адреса
    DN:=16; // Сс данных
    DD:=8;  // Размерность данных
    A:=0;   // Адрес
    Buf:='';
  End;

  Function  aNextInt(Var S : string; N,NN : integer) : integer;
  Begin
    try
      if Length(S)=0 then S:=aNextStr;
      S:=SystemExchange(S,N,NN);
      if NN=10 then Result:=StrToInt(S) else Result:=0;
    except
      MemError(Format(Ph(pherIncorrectMemParameter),[S]), 34);
      Result:=0;
    End;
  End;

  Procedure aRun;
  Var
    S,NS,SS : string;
    I : integer;
  Begin
    Repeat
      NS:='';
      S:=aNextStr;
      S:=UpperCase(S);
      if S='$AN' then AN:=aNextInt(NS,10,10)
        else
      if S='$DN' then DN:=aNextInt(NS,10,10)
        else
      if S='$DD' then DD:=aNextInt(NS,10,10)
        else
      if S='$A' then A:=aNextInt(NS,AN,10)*DD
        else
      if System.Copy(S,1,1)='$' then // Old version
        Begin
          NS:=S;
          I:=Pos(',',S);
          if I<1 then MemError(Format(Ph(pherIncorrectMemFormat),[NS]),35);
          SS:=System.Copy(S,2,I-2);
          if Length(SS)>0 then A:=aNextInt(SS,10,10);
          S:=System.Copy(S,I+1,High(Integer));

          I:=Pos(',',S);
          if I<1 then MemError(Format(Ph(pherIncorrectMemFormat),[NS]),35);
          SS:=System.Copy(S,1,I-1);
          if Length(SS)>0 then DD:=aNextInt(SS,10,10);
          S:=System.Copy(S,I+1,High(Integer));
          A:=A*DD;

          if Length(SS)>0 then DN:=aNextInt(S,10,10);
        End
      else
        Begin
          if S='' then Abort;
          aNextInt(S,DN,2);
          if A+DD<=Mem.ROMemory.Capacity then
            begin
              mDirectWrite(Index,A,PChar(SetBinStrLength(S,DD)));
              A:=A+DD;
            end
          else
            MemError(Ph(pherOutOfMemoryModel),36);
        End;
    Until False;
  End;

Begin
  Result:=0;
  Mem:=MemSrcs[Index];
  try
    try
      if Not FileExists(aFileName) then
        MemError(Format(Ph(pherFileNotFound),[AFileName]),18);
      aInit;
      aRun;
    finally
      Close(f);
    End;
  except
  End;
End;

{
        Intel HEX
Record Format
:LLAAAARRDDDD......DDDDCC
 LL     Length field. Number of data bytes.
 AAAA   Address field. Address of first byte.
 RR     Record type field. 00 for data and 01 for end of record.
 DD     Data field.
 CC     Checksum field. One's complement of length, address, record type and data fields modulo 256.

Example:
:06010000010203040506E4
:00000001FF
  или
:06 0100 00 = 01 02 03 04 05 06 E4
:00 0000 01 = FF
}
Function TCorpusModel.LoadMemory_HEX(Index : integer; aFileName : string): integer;
Var
  F : TextFile;
  Line : string;
  Mem : TMemoryDataSource;
  Procedure aInit;
  Begin
    Assign(F,aFileName); System.Reset(F);
    if IOResult<>0 then
      MemError(Format(Ph(pherFileNotFound),[AFileName]),18);
    Line:='';
  End;
  Function aNextStr : boolean;
  Begin
    While Not EOF(F) do
      Begin
        Readln(F,Line);
        if Length(Line)<>0 then Break;
      End;
    Result:=Length(Line)>0;
  End;
  Procedure aDone;
  Begin
    Close(F);
  End;
  Procedure aRun;
  Var
    S : string;
    I,L,A : integer;
  Begin
    try
      Repeat
        if Not aNextStr then MemError(Ph(pherNotFoundEndOfHEXFile),37);
        S:=Line;
        if Length(S)<11 then MemError(Format(Ph(pherNotCorrectHEXLine),[Line]),38);
        if S[1]<>':' then Continue; // Comment
        L:=HexToInt(system.Copy(S,2,2)); // Length
        A:=HexToInt(system.Copy(S,4,4))*8; // Address
        S:=system.Copy(S,8,2);
        if S='01' then Break; // Correct exit
        if (S<>'00') then
          Begin
            try MemError(Format(Ph(pherNotSupportHEX),[Line]),40);
            except End;
            Continue;
          End;
        if Length(Line)<>11+L*2 then MemError(Format(Ph(pherNotCorrectHEXLength),[Line]),39);
        S:=system.Copy(Line,10,L*2);
        For I:=1 to L do
          Begin
            if A+8<=Mem.ROMemory.Capacity then
              begin
                mDirectWrite(Index,A,PChar(SetBinStrLength(SystemExchange(system.Copy(S,I*2-1,2),16,2),8)));
                A:=A+8;
              end
            else
              MemError(Ph(pherOutOfMemoryModel),36);
          End;
      Until False;
    except
      MemError(Format(Ph(pherIncorrectMemFormat),[Line]),35);
    End;
  End;
Begin
  Result:=0;
  Mem:=MemSrcs[Index];
  try
    try
      aInit;
      aRun;
    finally
      aDone;
    End;
  except
  End;
End;

Function TCorpusModel.LoadMemory_COFF(Index : integer; aFileName: string): integer;
Begin
  Result:=-1;
End;

// Load binary file
Function TCorpusModel.LoadMemory_BIN(Index : integer; aFileName: string): integer;
Var
  S : TFileStream;
  Buf : byte;
  A : integer;
  Mem : TMemoryDataSource;
  Procedure aInit;
  Begin
    try
      S:=TFileStream.Create(aFileName,fmOpenRead or fmShareDenyWrite);
    except
      on E : Exception do MemError(E.Message,0);
    End;
    A:=0;
  End;
  Procedure aDone;
  Begin
    S.Free;
  End;
  Procedure aRun;
  Var
    I : integer;
  Begin
    try
      Repeat
        I:=S.Read(Buf,1);
        if I=0 then Break;
        if A+8<=Mem.ROMemory.Capacity then
          begin
            mDirectWrite(Index,A,PChar(SetBinStrLength(SystemExchange(IntToStr(Buf),10,2),8)));
            A:=A+8;
          end
        else
          MemError(Ph(pherOutOfMemoryModel),36);
      Until False;
    except
      MemError(Format(Ph(pherReadFile),[aFileName]),3);
    End;
  End;
Begin
  Result:=0; S:=nil;
  Mem:=MemSrcs[Index];
  try
    try
      aInit;
      aRun;
    finally
      aDone;
    End;
  except
  End;
End;

(*
function TCorpusModel.LoadMemory(AFileName: string):integer; // грузит из файла в память.
Var
// система счисления в которой задаются параметры $10,2,8
  CurANot, CurDNot, CurSNot, CurADim: integer;
  A : integer; { Текущий адрес для записи  }
  D : integer; { Текущая размерность       }
  S : integer; { Текущая система счисления }
// разрядность указанного адреса (настоящий адрес равен указанному
// умноженному на разрядность адреса!
  ADim: integer;
  FirstError : boolean;

{ Данные для прошивки }
  procedure TranslateData(t : string);
  var
    L : integer;
  begin
    try t:=SystemExchange(t,s,2); except exit; end;
    L:=Length(t);
    if L>D then
      T:=system.Copy(t,Length(t)-D+1,D)
    else
      if L<D then
        T:=RepChar('0',D-Length(T))+T;
    if A+D<=MemSrc.ROMemory.Capacity then
      begin
        DirectWrite(A,PChar(T));
        A:=A+D;
      end
    else
      if FirstError then
        begin
          FirstError:=false;
          Thread.PlaceMessage(
            erWarning,
            'Попытка обращения за границы памяти',
            OwnerProjectName, OwnerFileName, OwnerTitle,
            Bounds.TopLeft,
            0);
        end;

  end;

  procedure ValStr(s: string; var Dest, Code, Notation: integer);
  var i,j,n: integer;
  begin
    n:=Pos(':',s);
    if n<1 then
      begin
        Val(SystemExchange(s,Notation,10),Dest,Code);
        exit;
      end;
    Val(system.copy(s,n+1,length(s)), i,j);
    if (j=0) and (i>1) then Notation:=i;
    Val(SystemExchange(system.Copy(s,1,n-1),Notation,10), Dest, Code);
  end;

{ Команда изменения текущих параметров $A,D,S (например $0,8,10) }
  procedure TranslateCommand(t : string);
  var
    i,j,k,l,m : integer;
  begin
    i:=Pos(',',t);
    if i<2 then exit else t[i]:='-';
    j:=Pos(',',t);
    if j<3 then exit else t[j]:='-';
    m:=Pos(',',t);
    if m>0 then t[m]:='-' else m:=length(t);
    if m<length(t) then
      begin
        ValStr(system.Copy(t,m+1,length(t)),k,l, CurADim);
        if (l=0) and (k>1) then ADim:=k;
      end;
    if i>2 then { Задан A в диапазоне 2..I-1 }
      begin
        ValStr(system.Copy(t,2,i-2),k,l, CurANot);
        if l=0 then A:=k*ADim;
      end;
    if j-i>1 then
      begin { Задан D в диапазоне I+1..J-1 }
        ValStr(system.Copy(t,i+1,j-i-1),k,l, CurDNot);
        if (l=0) and (k>0) then D:=k;
      end;
    if m-j>=1 then
      begin { Задан S в диапазоне J+1..Length(t) }
        ValStr(system.Copy(t,j+1,m-j),k,l, CurSNot);
        if (l=0) and (k>1) and (k<40) then S:=k;
      end;
  end;

var
  F : TextFile;
  M : integer;
  SubSt,St : string;
begin
  CurANot:=10;
  CurDNot:=10;
  CurSNot:=10;
  CurADim:=10; // адрес указывается в битах
  Result:=-1; { Не загружено }
  A:=0; D:=8; S:=10; ADim:=1;
  {$I-}
  Assign(F, AFileName);
  Reset(F);
  if IOResult<>0 then
    begin
      Thread.PlaceMessage(
        erWarning,
        'Файл ('+AFileName+') для загрузки в память не найден',
        OwnerProjectName, OwnerFileName, OwnerTitle,
        Bounds.TopLeft,
        0);
      exit;
    end;
  M:=FileMode;  FileMode := 0;  { Set file access to read only }
  FirstError:=true;
  Try
    while not eof(f) do
      begin
        readln(f,st);
        if st='' then Continue;
        if st[1] in [';','{','\','/'] then Continue;
        subst:=CutFirstSubStr(st);
        while SubSt<>'' do
          begin
            if SubSt[1]='$' then
              TranslateCommand(SubSt)
            else
              TranslateData(SubSt);
            subst:=CutFirstSubStr(st);
          end;
      end;
  Finally
    FileMode:=M;
    Close(F);
  End;
  {$I+}
  Result:=0;
end;
*)
Procedure   TCorpusModel.AfterCreate;
Begin
End;

function TCorpusModel.GetContactChanges:integer;
var
  i: integer;
begin
  Result:=0;
  for i:=0 to Contacts.Count-1 do
    Result:=Result+TContactModel(Contacts[i]).ContactChanges;
  if Assigned(Scheme) then
    Result:=Result+Scheme.ContactChanges;
end;

procedure TCorpusModel.SetNeedCalculate;
var
  i: integer;
begin
  inherited;
  if Assigned(Scheme) then Scheme.SetNeedCalculate;
  for i:=0 to Contacts.Count-1 do
    TContactModel(Contacts[i]).SetNeedCalculate;
end;

function TCorpusModel.GetCalls:integer;
begin
  if Assigned(Scheme) then Result:=Scheme.Calls else Result:=0;
end;

function TCorpusModel.GetCallsTime:TDateTime;
begin
  if Assigned(Scheme) then Result:=Scheme.CallsTime else Result:=0;
end;

procedure TCorpusModel.Error(AError : TMessageType; AMsg : string; HelpCtx : integer; AContact : pointer);
var
  T : TPoint;
  P1: Pointer;
  Tm : TTime;
  s, ContactName: string;
begin
  if FOwnerProjectName='' then exit; // что бы не дублировать ошибки когда чип используется несколько раз!
  if not Assigned(AContact) then
    begin
      T:=Bounds.TopLeft;
      ContactName:='';
    end
  else
    if TObject(AContact) is TContactModel then
      begin
        T:=TContactModel(AContact).Position;
        ContactName:=TContactModel(AContact).Name;
      end
    else
      if TObject(AContact) is TContact then
        begin
          T:=TContact(AContact).Position;
          ContactName:=TContact(AContact).Name;
        end
      else raise exception.create('CorpusModel.pas TCorpusModel.error illegal call');
  P1:=nil;
  if Assigned(Session) then Tm:=Session.ModelManager.Time else Tm:=0;
//  Tm:=0;
  if Assigned(FOwner) then P1:=FOwner;
  if Assigned(Session) then
    if Assigned(Session.ModelManager) then Tm:=Session.ModelManager.Time;
  s:='['+Name+']';
  if ContactName<>'' then s:=s+'.['+ContactName+']';
  MessageWindow.AddDebugMessage(
    AError,
    s+' '+AMsg,
    OwnerProjectName,
    OwnerFileName,
    OwnerTitle,
    T,
  Tm, P1, HelpCtx);
end;

function    TCorpusModel.Copy(AOwner : TSchemeModel):TCorpusModel;
begin
  Result:=nil; { Создавать копии могут ТОЛЬКО наследники }
{  Result:=TCorpusModel.CreateCopy(Self, AOwner);}
end;

procedure TCorpusModel.ReadBytes(Addr,Count : integer; Var Buf);
Begin
End;

procedure TCorpusModel.WriteBytes(Addr,Count : integer; Var Buf);
Begin
End;

procedure TCorpusModel.Write(Addr : integer; Value : PChar);
begin
end;

function  TCorpusModel.Read(Addr,Count : integer):PChar;
begin
  result:=nil;
end;

procedure TCorpusModel.DirectWrite(Addr : integer; Value : PChar);
begin
end;

procedure TCorpusModel.mReadBytes(Index : integer; Addr,Count : integer; Var Buf);
Begin
End;

procedure TCorpusModel.mWriteBytes(Index : integer; Addr,Count : integer; Var Buf);
Begin
End;

procedure TCorpusModel.mWrite(Index : integer; Addr : integer; Value : PChar);
begin
end;

function  TCorpusModel.mRead(Index : integer; Addr,Count : integer):PChar;
begin
  result:=nil;
end;

procedure TCorpusModel.mDirectWrite(Index : integer; Addr : integer; Value : PChar);
begin
end;

Function  TCorpusModel.CreateMemory(Size : integer; Name : string) : integer;
Begin
  Result:=-1;
End;

function  TCorpusModel.FindContactPerName(Name : PChar):pointer;
var
  c : TContactModel;
  i : integer;
begin
  for i:=0 to Contacts.count-1 do
    begin
      c:=Contacts[i];
      if StrIComp(PChar(C.Name),Name)=0 then
        begin
          Result:=C;
          exit;
        end;
    end;
  Result:=nil;
end;

function  TCorpusModel.FindContactPerIndex(Index : integer):pointer;
begin
  Result:=Contacts[Index];
end;

Function  TCorpusModel.FindContactByID(aID : TID) : pointer;
Var I : integer;
Begin
  For I:=0 to FContacts.Count-1 do
    Begin
      Result:=FContacts.List[I];
      if TContactModel(Result).ID=aID then Exit;
    End;
  Result:=nil;
End;

function  TCorpusModel.SameName(AName : string):boolean;
begin
  Result:=UpperCase(Name)=UpperCase(AName);
end;

function    TCorpusModel.GetFullName : string;
begin
  Result:=Name;
  if Assigned(Owner.Corpus) then Result:=TCorpusModel(Owner.Corpus).GetFullName+'\'+Result; 
end;

procedure TCorpusModel.AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode);
var
  n: TTreeNode;
  i: integer;
  M : TMemory;
begin
  n := aNodes.AddChildObject(aOwner, Name, Self);
// вызываем входы-выходы
  for i:=0 to fContacts.Count-1 do
    TContactModel(fContacts.List[i]).AddToTree(aNodes, n);
// вызываем входы-выходы
  if Self is TDLLLinker then
    for i:=0 to TDLLLinker(Self).Mems.Count-1 do
      begin
        M:=TMemory(TDLLLinker(Self).Mems.List[i]);
        aNodes.AddChildObject(n,M.Name,M);
      end;
// вызываем корпус
  if Assigned(Scheme) then Scheme.AddToTree(aNodes, n);
end;

constructor TCorpusModel.CreateCopy(APattern : TCorpusModel; AOwner : TSchemeModel);
var
  i : integer;
  s,m : TContactModel;
begin
  inherited Create;
  if Assigned(Session) then Session.Corpuses.Add(Self);
  ModelType   := aPattern.ModelType;
  FParameters:=TDeviceParameters.Create;
  For I := 0 to APattern.FParameters.Count-1 do
    FParameters.Add(APattern.FParameters.Params[I].CopyTo);
  MemTraced  := APattern.MemTraced;
  PID        := APattern.ID;
  PBounds    := APattern.Bounds; { Для сообщений об ошибках }
  POwner     := AOwner;
  PContacts  := TNList.Create;  { TContactModel }
  Contacts.Capacity := APattern.Contacts.Capacity;

  Delay      := APattern.Delay;
//  Manager    := APattern.Manager;
  PName      := APattern.Name;
  for i:=0 to APattern.Contacts.Count-1 do
    begin
      s := APattern.Contacts[i];
      m := TContactModel(s).Copy(Self, AOwner.LinesList);
      Contacts.Add(Touch(m{$IFDEF DInfo},Self{$ENDIF}));
      AOwner.ContactsList[s.Index]:=Touch(m{$IFDEF DInfo},AOwner{$ENDIF});
    end;
  fChangedContacts := AllocMem(sizeof(pointer)*Contacts.Count);
{===========!!!!!}
{ Установится позже - отдельным методом TSessionTree.SetSourcesOnScheme !
  MemSrc:=ACorpus.Source;}
// В копиях не надо генерировать ошибки - иначе они будут продублированы!
{  FOwnerProjectName:=APattern.FOwnerProjectName;
  FOwnerFileName:=APattern.FOwnerFileName;
  FOwnerTitle:=APattern.FOwnerTitle;}
end;

constructor TCorpusModel.Create(ACorpus    : TCorpus;
                                AOwner     : TSchemeModel;
                                AManager   : TModelManager;
                                AID        : TID;
                                aModelType : TModelType);
var
  i,j : integer;
  c : TContact;
  m : TContactModel;
  cid : TID;
  l: TList;
  P : TDeviceParameter;
begin
  inherited Create;
  if assigned(Session) then Session.Corpuses.Add(Self);
  ModelType := aModelType;
  Inc(CountCorpusModel);
  MemTraced:=true;
  PID:=AID;
  POwner:=AOwner;
  PContacts:=TNList.Create;  { TContactModel }
  Manager:=AManager;
  if Not Assigned(aCorpus) then Exit;

  FProjectName := ACorpus.ProjectName;
  FFileName    := ACorpus.FileName;

  FParams:=TStringList.Create;
  FParameters:=TDeviceParameters.Create;
  if Assigned(ACorpus.Owner) then
    begin
      OwnerProjectName:=TScheme(ACorpus.Owner).ProjectName;
      OwnerFileName:=TScheme(ACorpus.Owner).FileName;
      OwnerTitle:=TScheme(ACorpus.Owner).Name;
    end;
  if (ACorpus.ParamName<>'') and assigned(aCorpus.owner) then
    Begin
      FParams.Add(TScheme(ACorpus.Owner).FullName(ACorpus.ParamName));
      FParams.Add(ACorpus.ParamName);
    End;
  For I:=0 to aCorpus.FParameters.Count-1 do
    Begin
      P:=aCorpus.FParameters[I];
      if Not P.Default then
        FParameters.Add(aCorpus.FParameters[I].CopyTo);
    End;
  PBounds:=ACorpus.Bounds; { Для сообщений об ошибках }
  Contacts.Capacity:=ACorpus.CountContact;

{ Проверим, возможно корпус имеет несколько контактов
   с одинаковыми именами.         !!!!!!!!!!!!!!!!!!!!!!!!}
  for i:=1 to ACorpus.CountContact-1 do
    for j:=0 to i-1 do
      if StrIComp(PChar(ACorpus[i].Name), PChar(ACorpus[j].Name))=0 then
        Error(erError, Format(Ph(pherContactWasCreate),[ACorpus[i].Name]), 21, ACorpus[i]);

  Delay := ACorpus.Delay;
  PName := ACorpus.Name;

  if Assigned(AOwner) then L:=AOwner.ContactsList else l:=nil;
  for i:=0 to ACorpus.CountContact-1 do
    begin
      c:=ACorpus[i];
      cid:=ACorpus.GetIDByContact(c);
      case c.CType of
        ctLine   : m:=TSimpleContactModel.Create(AManager, Self, C, cid, L);
        ctDOT    : m:=TNotContactModel.Create(AManager, Self, C, cid, L);
        ctClk    : m:=TFrontContactModel.Create(AManager, Self, C, true, cid, L);
        ctDOTClk : m:=TFrontContactModel.Create(AManager, Self, C, false, cid, L);
        ctBus    : m:=TSimpleContactModel.Create(AManager, Self, C, cid, L);
        ctDOTBus : m:=TNotContactModel.Create(AManager, Self, C, cid, L);
        else m:=nil;
      end;
      if Assigned(AOwner) then M.Attach{$IFDEF DInfo}(AOwner){$ENDIF};
{$IFDEF Debug}
      M.DeviceName:=ACorpus.Name;
{$ENDIF}
      Contacts.Add(Touch(m{$IFDEF DInfo},Self{$ENDIF}));
    end;
  fChangedContacts := AllocMem(sizeof(pointer)*Contacts.Count);
end;

destructor TCorpusModel.Destroy;
begin
  FreePublicList(Contacts{$IFDEF DInfo},Self{$ENDIF});
  FParams.Free;
  FParameters.Free;
  FMemSrcs.Free;
  FMemSrcsView.Free;
  FMemSrcView.Free;
  DeTouch(fScheme{$IFDEF DInfo},Self{$ENDIF});
  ReallocMem(fChangedContacts, 0);
  inherited Destroy;
end;

Procedure   TCorpusModel.Save(S : TSaver);
Var Pos,I : integer;
Begin
  Pos:=S.Stream.Position; S.Stream.WriteInt(0);
  S.Stream.WriteInt(FID);

  // Save contacts
  S.Stream.WriteInt(FContacts.Count);
  For I:=0 to FContacts.Count-1 do
    TContactModel(FContacts.List[I]).Save(S);

  // Save memories
  ClearMemSrcView;
  S.Stream.WriteBoolean(Assigned(FMemSrc));
  if Assigned(FMemSrc) then FMemSrc.Save(S);
  S.Stream.WriteBoolean(Assigned(FMemSrcs));
  if Assigned(FMemSrcs) then
    Begin
      S.Stream.WriteInt(FMemSrcs.Count);
      For I:=0 to FMemSrcs.Count-1 do
        TMemoryDataSource(FMemSrcs.List[I]).Save(S);
    End;
  S.Stream.PutInt(Pos,S.Stream.Position);
End;

Procedure   TCorpusModel.Load(S : TLoader);
Var
  PosL,I,J : integer;
  P        : Pointer;
Begin
  // Load contacts
  J:=S.Stream.ReadInt;
  For I:=1 to J do
    Begin
      PosL:=S.Stream.ReadInt;
      P:=FindContactByID(S.Stream.ReadInt);
      if Assigned(P) then TContactModel(P).Load(S);
      S.Stream.Position:=PosL;
    End;

  // Load memories
  if S.Stream.ReadBoolean then
    Begin
      PosL:=S.Stream.ReadInt;
      if Assigned(FMemSrc) then FMemSrc.Load(S);
      S.Stream.Position:=PosL;
    End;
  if S.Stream.ReadBoolean then
    Begin
      J:=S.Stream.ReadInt;
      For I:=0 to J-1 do
        Begin
          PosL:=S.Stream.ReadInt;
          if Assigned(FMemSrcs) then
            if FMemSrcs.Count>I then MemSrcs[I].Load(S);
          S.Stream.Position:=PosL;
        End;
    End;
End;

procedure   TCorpusModel.PostCompile;
var
  i : integer;
begin
  for i:=0 to Contacts.Count-1 do
    TContactModel(Contacts[i]).PostCompile;
end;

procedure   TSchemeLinker.MakePerformanceInfo;
begin
  PIOName := Name;
  if assigned(Scheme) then
    begin
      Scheme.MakePerformanceInfo;
      CallCount := Scheme.CallCount;
      CallTime  := Scheme.CallTime;
    end;
  inherited;
end;

procedure   TDLLLinker.MakePerformanceInfo;
begin
  PIOName := Name;
  inherited;
end;

// нужно добиться что бы Exec (а значит и ExecModel=_ExecModel вызывался и у
// TVHDLLinker (пока по проверке вызывается только у TDLLLinker)
constructor TVHDLLinker.Create(ACorpus  : TCorpus;       AOwner   : TSchemeModel;
                               AManager : TModelManager; AID      : TID);
begin
  inherited Create(aCorpus, aOwner, aManager, aID, mtVHDL);
  Writer    := true;
  Entity    := TEntity.Create(aCorpus.FullName( aCorpus.Parameters[dpVHDLName]), aCorpus.Name, self);
  Arch      := TEntity(Entity).Arch;
  ExecModel := _ExecModel;
  // initial start
  ExecOn    := true;
  Manager.Add(ExecModel, 0, lvExecAutostart);
end;

// need to call Compile_VHDL after CreateVHDL
constructor TVHDLLinker.CreateVHDL(ACorpus  : TCorpus; AOwner   : TSchemeModel;
                                   AManager : TModelManager; AID : TID);
begin
  inherited Create(aCorpus, aOwner, aManager, aID, mtVHDL);
  Writer    := true;
  ExecModel := _ExecModel;
  // initial start
  ExecOn    := true;
  Manager.Add(ExecModel, 0, lvExecAutostart);
end;

procedure TVHDLLinker.CompileVHDL(aVHDLFile : string);
begin
  Entity := TEntity.Create(aVHDLFile, Name, self);
  Arch   := TEntity(Entity).Arch;
end;

procedure TVHDLLinker._ExecModel; // вызывается при изменении на контакте
begin
  ExecOn := false;
  TArchitecture(Arch).ExecActiveProcesses;
  DebugInfo;
end;

procedure TVHDLLinker.DebugInfo; // вызывается при изменении на контакте
var
  d: TStringList;
begin
  exit;
  d := TStringList.create;
  {$IFDEF Debug}
  TArchitecture(Arch).AboutMyself(d);
  {$ENDIF}
  d.SaveToFile('e:\0\vhdl\state.txt');
  d.free;
end;

end.