unit WinterSupport2;

interface

{$IFDEF WithWInter}
{$IFDEF NewWInter}
Uses
  Forms, Classes, Windows, Messages, Broadcasting, Menus, Dialogs, Controls, ComObj,
  extctrls, stdctrls, Buttons, Graphics, ComCtrls, UCMConsts,
  USections, IntTypes, SystemPlus, MemoryExt, UHelp, UFormCascade, IntTypesExt, USystem,
  wiTypes, CorpusModel, SchemeModel, EnvOptionsForm, UCPU, Modeling, WindowsPlus,
  UMessageWindow, ContactModel, DataSources, UCorpus,
  uPacker, uTree, uTreeAdd, uStrs, Constants, DragDrop;

Type
  TValueType = (vtReg,vtBit,vtPin);
  TValueTypeSet = set of TValueType;

Const
  pgMems = 0;
  pgRegs = 1;
  pgFlgs = 2;
  pgBits = 3;
  pgPins = 4;

type
  IProcessorInfoPlus = interface(IUnknown)
    ['{6C4E987F-942C-4847-9AEA-DFB1DC452001}']
    // Возвращает количество памятей.
    function    GetMemoriesCount : HResult; stdcall;
    // Возвращает интерфейс с памятью.
    function    GetMemoryInfo(idx : integer; var MI : IMemory) : HResult; stdcall;
  end;

  IMemoryPlus = interface(IUnknown)
    ['{EBCFD6CE-6301-4138-B72C-B73D3996EB26}']
    function    GetEnabled : boolean; stdcall;
    function    GetOriginal: boolean; stdcall;
  end;

  THLCCADWInter = class(TBaseInterfaced, ISimulatorInfo)
    // Возвращает количество процессоров.
    function    GetProcessorsCount : HResult; stdcall;
    // Возвращает в pBuffer имя процессора с индексом idx. bufferSize размер буфера.
    function    GetProcessorType(idx : integer; Buffer : PChar; bufferSize : integer) : HResult; stdcall;
    // Возвращает в pBuffer имя процессора с индексом idx. bufferSize размер буфера.
    function    GetProcessorName(idx : integer; Buffer : PChar; bufferSize : integer) : HResult; stdcall;
    // Возвращает интерфейс с процессором.
    function    GetProcessor(idx : integer; var PI : IProcessorInfo) : HResult; stdcall;

    // Обновить только окна IEESD (окна WInter не трогать).
    function    Update : HResult; stdcall;

    // Result = 0 - нельзя редактировать
    function    GetEnableEdit : HResult; stdcall;
    // Хэндл приложения
    function    GetAppHandle : HWND; stdcall;
    // Установка обработчиков
    function    SetOnDeactivate(O : TNotifyEvent) : HResult; stdcall;
    function    SetOnActiveControlChange(O : TNotifyEvent) : HResult; stdcall;
    function    GetActiveControl : TWinControl; stdcall;

    // Освободить память заказанную в IEESD.
    function    FreePChar(S : PChar) : HResult; stdcall;

    function    AddMsg(MessageType : integer; Code : integer; Text,Param,HelpFile : PChar) : HResult; stdcall;
    // Get items by Path
    function    GetMemoryFromPath(Path : PChar; var P : IMemory) : HResult; stdcall;
    function    GetValueFromPath(Path : PChar; var P : IValue) : HResult; stdcall;

    procedure   sysctrlRegisterWindow(var FI : IFormControl); stdcall;
    procedure   sysctrlUnRegisterWindow(var FI : IFormControl); stdcall;
    function    IsCPUModified(ID : PChar) : HResult; stdcall;
    function    GetLocalPath : PChar; stdcall;
    function    GetAutoModeStatus : HResult; stdcall;
    function    GetScriptValue(Name : PChar) : PChar; stdcall;
    function    GetCPUNameList : PChar; stdcall;
    function    CloseWInter : HResult; stdcall;
  private
    WD         : IWInterDesktop;
    Proc       : TOnCreateWInterDesktop;
    WInter_dll : integer;
    Traced     : boolean;
    fTime      : TTime;
    function    HandleEvent(var Message: TMessage) : boolean;
    procedure OpenWInter;
  public
    property WInter : IWInterDesktop read WD;
    constructor Create(Corpus : TCorpus);
    destructor  Destroy;                                                             override;
    function    IsValid : boolean;
    procedure   UpdateCPU(CPUID : string);
    procedure   OpenSource(P : TDLLLinker; FileName : string);
    function    GetProcessorInfoByCorpus(P : TDLLLinker) : IProcessorInfo; safecall;
  end;

Const
  HLCCADWInter : THLCCADWInter = nil;

function  GetCPUSourceTree(P : TDLLLinker) : string;
procedure InitWinter(C : TCorpus = nil);
procedure DoneWinter;
procedure EraseWInter;
function  WindowRefCount(P : IWInterWindow) : integer;
procedure AddCPU(P : TDLLLinker);
function  CreateCPUList : TList;
procedure ShowCPUDesigner;
procedure BeforeSimulateWInter;
procedure UpdateWInter;
function  WInterBeforeStart : HResult;
function  WInterBeforeExecute(Data : pointer) : HResult;
function  WInterSimulate(Ptr : pointer) : HResult;
function  WInterDebug : HResult;
function  WInterCompileProjects : HResult;
function  GetCPUDesktopInfo : string;
function  StopModelingWInter : HResult;
procedure OpenMemoryWindow(M : TMemory);
procedure OpenDizAssemblerWindow(M : TMemory);
procedure OpenStackWindow(M : TMemory);
procedure OpenRegisterWindow(C : TDLLLinker);
procedure OpenBitWindow(C : TDLLLinker);
function  WinterPrepareClose : HResult;
function  WInterSynMessages : integer;
{$ENDIF}
{$ENDIF}

implementation

{$R cpu.res}
{$IFDEF WithWInter}
{$IFDEF NewWInter}
Uses
  SysUtils, UMain, ULanguage, Phrase,
  MemoryWizard, uProject, uCLBase,
  UCPUForm, UDebug, GiveService, UCPUDesigner,
  ModelingSession, UModelingStop, Shadow, UConsts,
  uProjectInspector,
  TimeNavigatorForm, UDesktop, UInputValue, UDeviceParameter;

type
  TTreeMemoryItem = class(TTreeList, IInterfaceBase, IPackerItem, ITreeItemView, IMemory, IValue, IMemoryPlus)
  private
    Mem        : TMemory;
    BitPerWord : integer;
    Type_      : integer;
    FPointerName: string;
    Original   : boolean;
    Enabled    : boolean;
    function    ibaseGetSelf : pointer; stdcall;
    function    ibaseGetLink : pointer; stdcall;
    function    ibaseGetFlag(Index : integer) : boolean; stdcall;

    function    IMemoryPlus.GetEnabled = internalGetEnabled;
    function    IMemoryPlus.GetOriginal = internalGetOriginal;
    function    internalGetEnabled : boolean; stdcall;
    function    internalGetOriginal : boolean; stdcall;

    function    itreeNewInstance(var TI : ITreeItem) : HResult; override; stdcall;
    function    itreeStartDrag : HResult; override; stdcall;
    function    itreeDelete(Parent : ITreeItem) : HResult; override; stdcall;
    function    itreeDelItem(Item : ITreeItem) : HResult; override; stdcall;
    function    itreeAllowEdit : boolean; override; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; override;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; override; 

    function    ipackerIsSave: boolean; override;
    function    ipackerClassName : PChar; override;
    function    ipackerID : PChar; override;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var I : IPackerItem) : HResult; override;
    function    ipackerStore(W : IPackerWriter) : HResult; override;
    function    ipackerLoad (W : IPackerReader) : HResult; override;

    function    imemGetName : PChar; stdcall;
    function    imemGetSize : integer; stdcall;
    procedure   imemUpdate; stdcall;
    function    imemGetAttributes : integer; stdcall;
    function    imemGetWordSize : integer; stdcall;
    function    imemWrite(Addr,Size : integer; Data: pointer): HResult; stdcall;
    function    imemRead (Addr,Size : integer; Data: pointer): HResult; stdcall;
    function    imemGetPointer : PChar; stdcall;
    function    imemGetPath : PChar; stdcall;

    function    ivalGetName : PChar; stdcall;
    function    ivalGetType : integer; stdcall;
    function    ivalGetAddr : integer; stdcall;
    function    ivalGetSize : integer; stdcall;
    function    ivalWrite(Data: pointer) : HResult; stdcall;
    function    ivalRead (Data: pointer) : HResult; stdcall;
    function    ivalGetPath : PChar; stdcall;
  public
    constructor Create(Mem : TMemory; Original : boolean);
    destructor  Destroy;                                                             override;
  end;

  TTreePinItem = class(TBaseInterfaced, IInterfaceBase, IPackerItem, ITreeItem, ITreeItemView, IValue)
  private
    FNameStr : string;
    FImageStr : string;
    Pin : TContactModel;
    FNode : ITreeItemNode;
    Original : boolean;
    Enabled : boolean;
    function    ibaseGetSelf : pointer; stdcall;
    function    ibaseGetLink : pointer; stdcall;
    function    ibaseGetFlag(Index : integer) : boolean; stdcall;

    function    itreeGetText : PChar; stdcall;
    function    itreeGetCount : integer; stdcall;
    function    itreeGetItem(Index : integer; var Item : ITreeItem) : HResult; stdcall;
    function    itreeSetItemNode(Node : ITreeItemNode) : HResult; stdcall;
    function    itreeDelete(Parent : ITreeItem) : HResult; stdcall;
    function    itreeDelItem(Item : ITreeItem) : HResult; stdcall;
    function    itreeSetText(P : PChar) : HResult; stdcall;
    function    itreeAllowEdit : boolean; stdcall;

    function    ipackerSelf : pointer; stdcall;
    function    ipackerIsSave : boolean; stdcall;
    function    itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
    function    itreeImageHandle(var ImageName : PChar) : HBitmap; stdcall;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; stdcall;

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; stdcall;
    function    itreeHide : HResult; stdcall;
    function    itreeStartDrag : HResult; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; stdcall;

    function    ipackerClassName : PChar; stdcall;
    function    ipackerID: PChar; stdcall;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var P : IPackerItem) : HResult; stdcall;
    function    ipackerFindItem(ClassName,ID : PChar; var P : IPackerItem) : HResult; stdcall;
    function    ipackerDelItem(Itm : IPackerItem) : HResult; stdcall;
    function    ipackerStore(W : IPackerWriter) : HResult; stdcall;
    function    ipackerLoad (W : IPackerReader) : HResult; stdcall;

    function    ivalGetName : PChar; stdcall;
    function    ivalGetType : integer; stdcall;
    function    ivalGetAddr : integer; stdcall;
    function    ivalGetSize : integer; stdcall;
    function    ivalWrite(Data: pointer) : HResult; stdcall;
    function    ivalRead (Data: pointer) : HResult; stdcall;
    function    ivalGetPath : PChar; stdcall;
  public
    constructor Create(Pin : TContactModel; Original : boolean);
    destructor  destroy; override;
  end;

  TProcessorGroup = class(TTreeIList, ITreeItemDrag)
  private
    ItemType : TGUID;
    iSelfIndex,iGetIndex : integer;
    procedure Fresh;
  public
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID : PChar; var Itm : IPackerItem) : HResult; override;

    function    itreeStartDrag : HResult; override; stdcall;
    function    itreeDragOver(I: ITreeItem; X, Y: integer; State: TDragState; var Accept: Boolean) : HResult; stdcall;
    function    itreeDragDrop(I : ITreeItem; X,Y: integer) : HResult; stdcall;
    function    itreeDragOverExt(O: TObject; X,Y: integer; State: TDragState; var Accept: Boolean) : HResult; stdcall;
    function    itreeDragDropExt(O: TObject; X,Y: integer): HResult; stdcall;

    function    GetEnabledItemCount : integer;
    function    GetEnabledItem(Index : integer; var U : IUnknown) : HResult;

    constructor Create(ItemType : TGUID);
    destructor  Destroy; override;
  end;

  TProcessorInfo = class(TTreeList, IProcessorInfo, IPackerItem, ITreeItemView, IProcessorInfoPlus)
  private
    FModel : TDLLLinker;
    Data   : pointer;
    Control : TWinControl;
    Panel   : TPanel;
    FProject : string;

    // IPackerItem
    function    ipackerClassName : PChar; override;
    function    ipackerID: PChar; override;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var Itm : IPackerItem) : HResult; override;
    function    ipackerStore(W : IPackerWriter) : HResult; override;
    function    ipackerLoad (W : IPackerReader) : HResult; override;

    function    itreeAllowEdit : boolean; override;
    function    itreeDelete(Parent : ITreeItem) : HResult; override;
    function    itreeGetText : PChar; override;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;

    procedure   OnButtonClick(Sender : TObject);
  public
    FLock,FSimulateLock : boolean;
    FForward : boolean;
    FTime : TTime;
    ST : CSimulationType;
    constructor Create(Model : TDLLLinker);
    destructor  Destroy;                                                             override;

    function    IProcessorInfoPlus.GetMemoriesCount = internalGetMemoriesCount;
    function    IProcessorInfoPlus.GetMemoryInfo = internalGetMemoryInfo;
    // Возвращает количество памятей.
    function    internalGetMemoriesCount : HResult; stdcall;
    // Возвращает интерфейс с памятью.
    function    internalGetMemoryInfo(idx : integer; var MI : IMemory) : HResult; stdcall;

    // Возвращает количество памятей.
    function    GetMemoriesCount : HResult; stdcall;
    // Возвращает интерфейс с памятью.
    function    GetMemoryInfo(idx : integer; var MI : IMemory) : HResult; stdcall;
    // Возвращает количество переменных.
    function    GetValuesCount : HResult; stdcall;
    // Возвращает интерфейс с переменной.
    function    GetValueInfo(idx : integer; var VI : IValue) : HResult; stdcall;
    // Установить данные ассоцированные с этим процессором.
    // Надо будет передовать в IWInterDesktop::BeforeExecute().
    function    SetData(Data : pointer) : HResult; stdcall;
    // Начать моделирование. Отсюда над выйти только после останова.
    // Этот метод будет вызван из параллельного потока, т.е. можешь послать
    // себе сообщение о начале моделирования и ждать его окончания.
    function    Simulate(st : CSimulationType) : HResult; stdcall;
    function    GetLocalDesktop : PChar; stdcall;
    function    GetLocalName : PChar; stdcall;
    function    GetModelInterface(var I : IUnknown) : HResult; stdcall;
    function    TraceExt : integer;
    function    cpuGetProcessorName : PChar; stdcall;
    function    cpuGetID : PChar; stdcall;
  end;

function    GetCPUDesktopInfo : string;
var
  W : IPackerWriter;
  P : IPackerItem;
begin
  Result:='';
  if PackerFactory.CreatePackerWriter(W)<>s_Ok then exit;
  if not Session.CPUList.GetInterface(GID_IPackerItem,P) then exit;
  P.ipackerStore(W);
  Result:=W.SaveAsText;
end;

procedure ClearCorpusMemView(Corpus : TDLLLinker);
var I : integer;
begin
  if Corpus.Mems=nil then exit;
  For I:=0 to Corpus.Mems.Count-1 do
    TMemory(Corpus.Mems[I]).ClearViewTime;
end;

Function  WindowRefCount(P : IWInterWindow) : integer;
begin
  P._AddRef;
  Result:=P._Release;
end;

procedure InitWinter(C : TCorpus = nil);
var
  Pack : IObjPack;
  DSK : TSectionStrings;
  R : IPackerReader;
  P : IPackerItem;
begin
  {$IFDEF IEESD2000}
  Pack:=TObjPack.Create;
  DSK := Pack.Add(TSectionStrings.Create);

  DSK.Text:=Session.Model.ModelingState;
  DSK.ReadSection('CPU',nil);

  if PackerFactory.CreatePackerReader(R)=s_Ok then
    if Session.CPUList.GetInterface(GID_IPackerItem,P) then
      begin
        R.LoadFromText(DSK.Section.GetText);
        P.ipackerLoad(R);
      end;
  {$ENDIF}
  try
    THLCCADWInter.Create(C);
  except
    on E : Exception do
      MessageWindow.AddStrMessage(erError,E.Message,0);
  end;
end;

procedure DoneWinter;
begin
  if HLCCADWInter<>nil then
    HLCCADWInter.WD:=nil;

  HLCCADWInter.Free;
end;

procedure EraseWInter;
begin
  try
    EraseFile(TmpPath+'winter.wid');
  except end;
end;

function GetMemType(M : TMemory) : integer;
begin
  case M.Options.MemClass of
    mcRegister : Result:=wvtReg;
    mcFlag     : Result:=wvtFlag;
    mcBit      : Result:=wvtBit;
    else         Result:=wvtMem;
  end;
end;

function GetMemName(M : TMemory) : string;
begin
  case M.Options.MemClass of
    mcRegister : Result:='REG';
    mcFlag     : Result:='FLAG';
    mcBit      : Result:='BIT';
    else         Result:='MEMORY';
  end;
end;

{ TTreeMemoryItem }

function TTreeMemoryItem.ibaseGetSelf : pointer; stdcall;
begin
  Result:=Self;
end;

function TTreeMemoryItem.ibaseGetFlag(Index : integer) : boolean; stdcall;
begin
  Result:=Enabled;
end;

function    TTreeMemoryItem.itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
var
  L : TTreeMemoryItem;
begin
  L:=nil;
  try
    L:=Pointer(NewInstance);
    L.Create(Mem,False);
    L.BitPerWord:=BitPerWord;
    L.FPointerName:=FPointerName;
    TI:=L;
    if TI=nil then abort;
    Result:=0;
  except
    L.Free;
    Result:=-1;
  end;
end;

constructor TTreeMemoryItem.Create(Mem : TMemory; Original : boolean);
var
  P : TTreeBase;
begin
  inherited Create;
  Enabled:=True;
  if Mem=nil then
    exit;//abort;
  Self.Mem:=Mem; FImageStr:=GetMemName(Mem); Self.Type_:=GetMemType(Mem);
  FNameStr:=Mem.Name; Self.Original:=Original; FPointerName:=Mem.fPointer;
  BitPerWord:=Mem.BitPerWord;
  if Type_=wvtMem then
    begin
      P:=TTreeItemInteger.Create(@BitPerWord,'Bit per word','INTEGER',Type_<>wvtMem);
      {$IFNDEF Debug}
      P.AddRef;
      {$ENDIF}
      Add(P);
      P:=TTreeItemString .Create(@FPointerName,'Pointer','STRING',False);
      {$IFNDEF Debug}
      P.AddRef;
      {$ENDIF}
      Add(P);
    end;
end;

destructor  TTreeMemoryItem.Destroy;
begin
  ClearIList(Self);
  inherited;
end;

function    TTreeMemoryItem.itreeStartDrag : HResult; stdcall;
begin
  Result:=0;
end;

function    TTreeMemoryItem.itreeAllowEdit : boolean;
begin
  Result:=True;
end;

function    TTreeMemoryItem.itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult;
begin
  Result:=s_Ok;
  Enabled:=not Enabled;
  View.itreeRefreshNodeInfo(FNode);
end;

function    TTreeMemoryItem.itreeStateImageHandle(var ImageName : PChar) : HBitmap;
begin
  if not Enabled then ImageName:='DISABLE' else ImageName:=nil;
  if ImageName<>nil then Result:=LoadBitmap(HInstance,ImageName) else Result:=0;
end;

function    TTreeMemoryItem.itreeDelete(Parent : ITreeItem) : HResult;
begin
  if Parent=nil then
    begin Result:=1; exit; end;
  if not Original then
    begin
      _AddRef;
      Result:=Parent.itreeDelItem(Self);
      if Result=0 then
        if FNode<>nil then Result:=FNode.itreeDelete;
      _Release;
    end
  else Result:=1;
end;

function    TTreeMemoryItem.itreeDelItem(Item : ITreeItem) : HResult;
begin
  Result:=1;
end;

function TTreeMemoryItem.imemGetAttributes: integer;
begin
  Result:=Mem.MOptions;
end;

function TTreeMemoryItem.imemGetWordSize: integer;
begin
  Result:=Max(1,Min(Mem.BitSize,BitPerWord));
end;

function TTreeMemoryItem.imemGetName: PChar;
begin
  Result:=PChar(Mem.Name);
end;

function TTreeMemoryItem.imemGetSize: integer;
begin
  Result:=Mem.BitSize;
end;

function TTreeMemoryItem.imemRead(Addr,Size: integer; Data: pointer): HResult;
begin
  Result:=0;
  if HLCCADWInter.Traced then Mem.SetViewTime(HLCCADWInter.fTime,0)
    else
  if ViewMode=vmModeling then
    Mem.SetViewTime(Session.ModelManager.Time,1)
  else
    Mem.SetViewTime(TimeCommander.SendedTime,0);
  Mem.ReadBitsTraced(Addr*8,Size*8,Data);
end;

procedure TTreeMemoryItem.imemUpdate;
begin
end;

function TTreeMemoryItem.imemWrite(Addr,Size : integer; Data: pointer): HResult;
begin
  Mem.WriteBits(Addr*8,Size*8,Data);
  ClearCorpusMemView(Mem.Corpus);
  Result:=0;
end;

function    TTreeMemoryItem.imemGetPointer : PChar; 
begin
  Result:=PChar(FPointerName);
end;

function TTreeMemoryItem.ivalGetAddr: integer;
begin
  Result:=Mem.BitAddr;
end;

function TTreeMemoryItem.ivalGetName: PChar;
begin
  Result:=PChar(Mem.Name);
end;

function TTreeMemoryItem.ivalGetSize: integer;
begin
  Result:=Mem.BitSize;
end;

function TTreeMemoryItem.ivalGetType: integer;
begin
  Case Mem.Options.MemClass of
    mcFlag : Result:=wvtFlag;
    mcBit : Result:=wvtBit;
    else Result:=wvtReg;
  end;
end;

function TTreeMemoryItem.ivalRead(Data: pointer) : HResult;
begin
  Result:=0;
  if HLCCADWInter.Traced then Mem.SetViewTime(HLCCADWInter.fTime,0)
    else
  if ViewMode=vmModeling then
    begin
      Mem.ReadBits(0,Mem.BitSize,Data);
      exit;
    end
  else
    Mem.SetViewTime(TimeCommander.SendedTime,0);
  Mem.ReadBitsTraced(0,Mem.BitSize,Data);
end;

function TTreeMemoryItem.ivalWrite(Data: pointer) : HResult;
begin
  Mem.WriteBits(0,Mem.BitSize,Data);
  ClearCorpusMemView(Mem.Corpus);
  Result:=0;
end;

function    TTreeMemoryItem.ipackerClassName : PChar;
begin
  Result:='MEMORY';
end;

function    TTreeMemoryItem.ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var I : IPackerItem) : HResult; stdcall;
begin
  Result:=s_False;
end;

function    TTreeMemoryItem.ipackerStore(W : IPackerWriter) : HResult;
begin
  Result:=s_Ok;
  if Self.Type_=wvtMem then
    begin
      if CompareText(Mem.fPointer,FPointerName)<>0 then
        W.SetStr('Pointer',PChar(FPointerName));
      if Mem.BitPerWord<>BitPerWord then
        W.SetInt('BitPerWord',BitPerWord);
    end;
  if not Enabled then
    W.SetBln('Enabled',Enabled);
  if not Original then
    W.SetStr('Model',StoreString(Mem.GetPathAsString));
end;

function    TTreeMemoryItem.ipackerLoad (W : IPackerReader) : HResult;
begin
  if FNameStr='' then
    try
      Create(Session.Model.FindMemoryByPathString(W.GetStr('Model','')),False);
    except
      Result:=s_False; exit;
    end;
  FPointerName:=W.GetStr('Pointer',PChar(FPointerName));
  BitPerWord:=W.GetInt('BitPerWord',BitPerWord);
  Enabled:=W.GetBln('Enabled',Enabled);
  Result:=s_Ok;
end;

function TTreeMemoryItem.ipackerIsSave: boolean;
begin
  Result:=True;
  if not Original then exit;
  if not Enabled then exit;
  if Self.Type_=wvtMem then
    begin
      if CompareText(Mem.fPointer,FPointerName)<>0 then exit;
      if Mem.BitPerWord<>BitPerWord then exit;
    end;
  Result:=False;
end;

function TTreeMemoryItem.imemGetPath: PChar;
begin
  Result:=StoreString(Mem.GetPathAsString);
end;

function TTreeMemoryItem.ivalGetPath: PChar;
begin
  Result:=StoreString(Mem.GetPathAsString);
end;

function TTreeMemoryItem.ipackerID: PChar;
begin
  if Original then Result:=PChar(FNameStr)
    else Result:=imemGetPath;
end;

function TTreeMemoryItem.internalGetEnabled: boolean;
begin
  Result:=Enabled;
end;

function TTreeMemoryItem.internalGetOriginal: boolean;
begin
  Result:=Original;
end;

function TTreeMemoryItem.ibaseGetLink: pointer;
begin
  Result:=Mem;
end;

{ TTreePinItem }

Constructor TTreePinItem.Create(Pin : TContactModel; Original : boolean);
begin
  inherited Create;
  Self.Pin:=Pin; FImageStr:='PIN'; Self.Original:=Original;
  FNameStr:=Pin.Name;
  Enabled:=True;
//  Dec(FRefCount); 
end;

function    TTreePinItem.ibaseGetSelf : pointer; stdcall;
begin
  Result:=Self;
end;

function    TTreePinItem.ibaseGetFlag(Index : integer) : boolean; stdcall;
begin
  Result:=Enabled;
end;

function    TTreePinItem.itreeGetText : PChar;
begin
  Result:=PChar(FNameStr);
end;

function    TTreePinItem.itreeGetCount : integer;
begin Result:=0; end;
function    TTreePinItem.itreeGetItem(Index : integer; var Item : ITreeItem) : HResult;
begin Result:=1; end;

function    TTreePinItem.itreeSetItemNode(Node : ITreeItemNode) : HResult;
begin
  FNode:=Node;
  Result:=0;
end;

function    TTreePinItem.itreeDelete(Parent : ITreeItem) : HResult; stdcall;
begin
  if Parent=nil then
    begin Result:=1; exit; end;
  if not Original then
    begin
      _AddRef;
      Result:=Parent.itreeDelItem(Self);
      if (Result=0) and (FNode<>nil) then
        Result:=FNode.itreeDelete;
      _Release;
    end
    else Result:=1;
end;

function    TTreePinItem.itreeDelItem(Item : ITreeItem) : HResult; stdcall;
begin
  Result:=1;
end;

function    TTreePinItem.itreeSetText(P : PChar) : HResult;
begin
  FNameStr:=P;
  Result:=0;
end;

function    TTreePinItem.itreeAllowEdit : boolean;
begin
  Result:=True;
end;

function    TTreePinItem.itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
var T : TTreePinItem;
begin
  T:=nil;
  try
    T:=TTreePinItem(NewInstance);
    T.Create(Pin,False);
    TI:=T;
    Result:=0;
  except
    T.Free;
    Result:=-1;
  end;
end;

function    TTreePinItem.itreeImageHandle(var ImageName : PChar) : HBitmap;
begin
  ImageName:=PChar(FImageStr);
  if FImageStr<>'' then Result:=LoadBitmap(HInstance,PChar(FImageStr)) else Result:=0;
end;

function    TTreePinItem.itreeStateImageHandle(var ImageName : PChar) : HBitmap;
begin
  if not Enabled then ImageName:='DISABLE' else ImageName:=nil;
  if ImageName<>nil then Result:=LoadBitmap(HInstance,ImageName) else Result:=0;
end;

function    TTreePinItem.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
begin
  Result:=1;
end;

function    TTreePinItem.itreeHide : HResult;
begin
  Result:=0;
end;

function TTreePinItem.ivalGetAddr: integer;
begin
  Result:=0;
end;

function TTreePinItem.ipackerIsSave: boolean;
begin
  Result:=not Original or not Enabled;
end;

function    TTreePinItem.ipackerClassName : PChar;
begin
  Result:='PIN';
end;

function TTreePinItem.ipackerID: PChar;
begin
  Result:='CPU';
end;

function    TTreePinItem.ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var P : IPackerItem) : HResult; stdcall;
begin
  Result:=s_False;
end;

function    TTreePinItem.ipackerStore(W : IPackerWriter) : HResult;
begin
  Result:=s_Ok;
  if not Enabled then
    W.SetBln('Enabled',Enabled);
  if not Original then
    W.SetStr('Model',StoreString(Pin.GetPathAsString));
end;

function    TTreePinItem.ipackerLoad (W : IPackerReader) : HResult;
begin
  Enabled:=W.GetBln('Enabled',Enabled);
  if Pin=nil then
    Create(Session.Model.FindContactByPathString(W.GetStr('Model','')),False);
  Result:=s_Ok;
end;

function TTreePinItem.ivalGetName: PChar;
begin
  Result:=PChar(Pin.Name);
end;

function TTreePinItem.ivalGetSize: integer;
begin
  Result:=Pin.Dimension;
end;

function TTreePinItem.ivalGetType: integer;
begin
  Result:=wvtPin;
end;

function TTreePinItem.ivalRead(Data: pointer): HResult;
var
  S : string;
  H : TBaseHistory;
Begin
  Result:=0;
  if ViewMode=vmModeling then
    S:=Pin.DirectValue
  else
    begin
      H:=Pin.OutputStateHistory;
      if H=nil then H:=Pin.LineStateHistory;
      H.GoToTime(TimeCommander.SendedTime);
      S:=H.GetCurrentValue;
    end;
  PackBinStr(S);
  Delete(S,Length(S),1);
  Move(S[1],Data^,Length(S));
end;

function TTreePinItem.ivalWrite(Data: pointer): HResult;
var
  S : string;
  I : integer;
Begin
  Result:=Integer(not (Pin.ContactType in [ctOut,ctBI]));
  if Result<>0 then exit;
  I:=(Pin.Dimension+7) div 8;
  SetLength(S,I+1);
  Move(Data^,S[1],I);
  S[I+1]:=Char(Pin.Dimension mod 8);
  UnpackBinStr(S);
  HLCCADInterfaceObj.SetContactValue(Pin,PChar(S));
  Result:=0;
end;

function TTreePinItem.itreeStartDrag: HResult;
begin
  Result:=0;
end;

function TTreePinItem.ipackerSelf: pointer;
begin
  Result:=Self;
end;

function TTreePinItem.ipackerDelItem(Itm: IPackerItem): HResult;
begin
  Result:=s_False;
end;

destructor TTreePinItem.destroy;
begin
  inherited;
end;

function TTreePinItem.ipackerFindItem(ClassName,ID: PChar; var P: IPackerItem): HResult;
begin
  P:=nil;
  Result:=s_False;
end;

function TTreePinItem.ivalGetPath: PChar;
begin
  Result:=StoreString(Pin.GetPathAsString);
end;

function TTreePinItem.itreeOnDblClick(View : ITreeView; ViewShift : TShiftState): HResult;
begin
  Result:=s_Ok;
  Enabled:=not Enabled;
  View.itreeRefreshNodeInfo(FNode);
end;

function TTreePinItem.ibaseGetLink: pointer;
begin
  Result:=Pin;
end;

{ TProcessorGroup }

function TProcessorGroup.ipackerCreateObject(Reader : IPackerReader; ClassName, ID: PChar; var Itm: IPackerItem): HResult;
begin
  Result:=ipackerFindItem(ClassName,ID,Itm);
  if Result<>s_Ok then exit;
  if Itm=nil then
    if CompareText(ClassName,'Memory')=0 then
      begin
        Itm:=TTreeMemoryItem(TTreeMemoryItem.NewInstance) as IPackerItem;
        Add(Itm as ITreeItem);
      end else
    if CompareText(ClassName,'Pin')=0 then
      begin
        Itm:=TTreePinItem(TTreePinItem.NewInstance) as IPackerItem;
        Add(Itm as ITreeItem);
      end;
end;

function    TProcessorGroup.GetEnabledItemCount : integer;
var
  I : integer;
  U : IInterfaceBase;
begin
  Result:=0;
  for I:=0 to Count-1 do
    begin
      try
        U:=Items[I] as IInterfaceBase;
      except
        continue;
      end;
      if U.ibaseGetFlag(0) then Inc(Result);
    end;
end;

function    TProcessorGroup.GetEnabledItem(Index : integer; var U : IUnknown) : HResult;
var
  iB : IInterfaceBase;
begin
  U:=nil; iB:=nil;
  if iSelfIndex>Index then
    begin
      iGetIndex:=-1;
      iSelfIndex:=-1;
    end;
  if iSelfIndex=Index then
    iB:=Items[iGetIndex] as IInterfaceBase
  else
    while iSelfIndex<Index do
      begin
        // Следующий порядковый номер
        Inc(iGetIndex);
        // Если элементы закончились
        if iGetIndex>=Count then
          begin
            iB:=nil;
            iGetIndex:=-1;
            iSelfIndex:=-1;
            break;
          end;
        // Взять элемент
        try
          iB:=Items[iGetIndex] as IInterfaceBase;
        except Continue; end;
        // Проверить тип элемента
        if iB<>nil then
          if iB.ibaseGetFlag(0) then Inc(iSelfIndex);
      end;
  if iSelfIndex=Index then
    try
      U:=iB;
    except
    end;
  if U<>nil then Result:=s_Ok else Result:=s_False;
end;

constructor TProcessorGroup.Create(ItemType : TGUID);
begin
  inherited Create;
  Self.ItemType:=ItemType;
  FImageStr:='FOLDER';
  iGetIndex:=-1;
  iSelfIndex:=-1;
end;

procedure   TProcessorGroup.Fresh;
begin
  iGetIndex:=-1;
  iSelfIndex:=-1;
end;

function TProcessorGroup.itreeDragDrop(I: ITreeItem; X,Y: integer): HResult;
  function aAdd(I : IUnknown) : HResult;
  var
    IM : IInterfaceBase;
    IT,Res : ITreeItem;
  begin
    // Есть ли поддержка нужного интерфейса?
    try
      IM:=I as IInterfaceBase;
    except
      Result:=s_False; exit;
    end;
    IM:=nil;
    // Создать копию
    Result:=I.QueryInterface(StringToGUID(IID_ITreeItem),IT);
    if Result<>0 then exit;
    Result:=IT.itreeNewInstance(Res);
    IT:=nil;
    if Result=0 then
      begin
        Add(Res);
        if FNode<>nil then FNode.itreeAddItem(Res);
      end;
    Res:=nil;
  end;
var
  ID,ICount : integer;
  IT : ITreeItem;
begin
  try
    Result:=aAdd(I);
    if Result=0 then exit;
    // Может это список?
    ICount:=I.itreeGetCount;
    if ICount>0 then
      For ID:=0 to ICount-1 do
        begin
          if I.itreeGetItem(ID,IT)<>0 then abort;
          Result:=aAdd(IT);
          IT:=nil;
          if Result<>0 then abort;
        end;
  except
    Result:=-1;
  end;
end;

function TProcessorGroup.itreeDragOver(I: ITreeItem; X, Y: integer;
  State: TDragState; var Accept: Boolean): HResult;
var
  IT : ITreeItem;
  IU : IUnknown;
  ID,ICount : integer;
begin
  Accept:=False;
  try
    // Нужный элемент?
    Result:=I.QueryInterface(ItemType,IU);
    IU:=nil;
    if Result<>0 then
      begin
        // Может это группа?
        ICount:=I.itreeGetCount;
        if ICount>0 then
          For ID:=0 to ICount-1 do
            begin
              if I.itreeGetItem(ID,IT)<>0 then abort;
              Result:=IT.QueryInterface(ItemType,IU);
              IT:=nil;
              IU:=nil;
              if Result<>0 then abort;
            end
          else exit;
      end;
    Accept:=True;
  except
    Result:=-1;
  end;
end;

function TProcessorGroup.itreeStartDrag: HResult;
begin
  Result:=0;
end;

function    TProcessorGroup.itreeDragOverExt(O: TObject; X,Y: integer; State: TDragState; var Accept: Boolean) : HResult; stdcall;
var
  S : string;
  IT : ITreeItem;
begin
  Accept:=False; Result:=0;
  if O=nil then exit;
  if O is TDragObjectPublic then
    begin
      S:=TDragObjectPublic(O).GetName;
      if S=dnTreeContactModel then
        IT:=TTreePinItem.Create(Pointer(TDragObjectPublic(O).Data),False)
        else
      if S=dnTreeMemoryModel then
        IT:=TTreeMemoryItem.Create(Pointer(TDragObjectPublic(O).Data),False);
      if IT<>nil then
        begin
          Result:=itreeDragOver(IT,X,Y,State,Accept);
          IT:=nil;
        end;
    end;
end;

function    TProcessorGroup.itreeDragDropExt(O: TObject; X,Y: integer): HResult; stdcall;
var
  S : string;
  IT : ITreeItem;
begin
  Result:=0;
  if O=nil then exit;
  if O is TDragObjectPublic then
    begin
      S:=TDragObjectPublic(O).GetName;
      if S=dnTreeContactModel then
        IT:=TTreePinItem.Create(Pointer(TDragObjectPublic(O).Data),False)
        else
      if S=dnTreeMemoryModel then
        begin
          IT:=TTreeMemoryItem.Create(Pointer(TDragObjectPublic(O).Data),False);
        end;
      if IT<>nil then
        begin
          Result:=itreeDragDrop(IT,X,Y);
          IT:=nil;
        end;
    end;
end;

{ TProcessorInfo }

function    TProcessorInfo.cpuGetProcessorName : PChar;
begin
  Result:=PChar(FNameStr);
end;

function    TProcessorInfo.cpuGetID : PChar;
begin
  if FModel=nil then
    Result:=PChar(FNameStr)
  else
    Result:=StoreString(FModel.GetPathAsString+'\'+FNameStr);
end;

function TProcessorInfo.GetModelInterface(var I: IUnknown): HResult;
begin
  if FModel=nil then I:=nil
    else I:=FModel.Model;
  if I=nil then Result:=s_False
    else Result:=s_Ok;
end;

function    TProcessorInfo.ipackerClassName : PChar; stdcall;
begin
  Result:='CPU';
end;

function    TProcessorInfo.ipackerID: PChar;
begin
  if FModel=nil then
    Result:=PChar(FNameStr)
  else
    Result:=StoreString(FModel.GetPathAsString);
end;

function TProcessorInfo.ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var Itm: IPackerItem): HResult;
var
  I: integer;
  P: TProcessorGroup;
begin
  Itm:=nil; Result:=s_Ok;
  if CompareText(ClassName,'LIST')=0 then
    for I:=0 to Count-1 do
      begin
        P:=TProcessorGroup(List[I]);
        if CompareText(P.FNameStr,ID)=0 then
          begin
            Itm:=P; break;
          end;
      end;
end;

function TProcessorInfo.ipackerLoad(W: IPackerReader): HResult;
begin
  if FModel=nil then
    FNameStr:=W.GetID;
  Result:=W.LoadObjects(Self,'LIST');
end;

function TProcessorInfo.ipackerStore(W: IPackerWriter): HResult;
Const
  cFolderNames : array[0..4] of string = (
    'MEMORY',
    'REGISTER',
    'FLAG',
    'BIT',
    'PIN'
  );
var
  I : integer;
begin
  W.SetBln('Original',FModel<>nil);
  for I:=0 to Count-1 do
    begin
      Result:=W.StoreObject(TProcessorGroup(Items[I]) as IPackerItem);
      if Result<>s_Ok then exit;
    end;
  Result:=0;
end;

procedure   TProcessorInfo.OnButtonClick(Sender : TObject);
begin
  if HLCCADWInter=nil then exit;
  if HLCCADWInter.WD=nil then exit;
  case TComponent(Sender).Tag of
    0 : HLCCADWInter.WD.OpenMemory(cpuGetID,nil);
    1 : HLCCADWInter.WD.OpenRegisters(cpuGetID);
    2 : HLCCADWInter.WD.OpenBits(cpuGetID);
    3 : HLCCADWInter.WD.OpenStack(cpuGetID,nil);
    4 : HLCCADWInter.WD.OpenDisAssembler(cpuGetID,nil);
//    5 : HLCCADWInter.WD.OpenProjects;
  end;
end;

function    TProcessorInfo.itreeAllowEdit : boolean;
begin
  Result:=FModel=nil;
end;

function    TProcessorInfo.itreeDelete(Parent : ITreeItem) : HResult;
begin
  if FModel=nil then
    begin
      Session.CPUList.Remove(Self);
      if FNode<>nil then Result:=FNode.itreeDelete else Result:=0;
      _Release;
    end
    else Result:=-1;
end;

function    TProcessorInfo.itreeGetText : PChar;
begin
  Result:=PChar(FNameStr);
end;

function    TProcessorInfo.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
  procedure aNewButton(const BtnName : string; I : integer);
  begin
    With TSpeedButton.Create(Panel) do
      begin
        Parent:=Panel;
        Left:=1000;
        Align:=alLeft;
        Flat:=True;
        Width:=21;
        try Glyph.LoadFromResourceName(HInstance,BtnName);
        except end;
        Tag:=I;
        Margin:=-1;
        OnClick:=Self.OnButtonClick;
      end;
  end;
  procedure aNewComboBox(const Text : string; I : integer);
  begin
    With TComboBox.Create(Panel) do
      begin
        Parent:=Panel;
        Left:=1000;
        Align:=alLeft;
        Width:=60;
        Tag:=I;
        Text:=FProject;
        OnChange:=Self.OnButtonClick;
      end;
  end;
begin
  if Control=nil then
    begin
      Control:=TWinControl.CreateParentedControl(H);
      Panel:=TPanel.Create(Control);
      Panel.Parent:=Control;
      Panel.Align:=alClient;
      Panel.BevelInner:=bvNone;
      Panel.BevelOuter:=bvNone;
      aNewButton('MEMORY' ,0);
      aNewButton('REG'    ,1);
      aNewButton('BIT'    ,2);
      aNewButton('STACK'  ,3);
      aNewButton('DIZASM' ,4);
    end;
  Control.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
  Result:=0;
end;

function    TProcessorInfo.itreeHide : HResult;
begin
  FreeAndNil(Control);
  Result:=0;
end;

constructor TProcessorInfo.Create(Model : TDLLLinker);
var
  I : integer;
  M : TMemory;
//  P  : TDeviceParameter;
//  PR : TWProject;
  U : IUnknown;
  procedure aAddList(P : TProcessorGroup; const aName : string);
  var
    I : IUnknown;
  begin
    Add(P);
    I:=P as IUnknown;
    I._AddRef;
    P.FNameStr:=aName;
  end;
begin
  inherited create;
  _AddRef;
  FImageStr:='CPU';
  FModel:=Model;
  FForward:=True;

  if FModel<>nil then
    begin
      FNameStr:='';
      While Assigned(Model) do
        begin
          if FNameStr<>'' then FNameStr:=FNameStr+'\';
          FNameStr:=FNameStr+Model.Name;
          Model:=Model.Owner.Corpus;
        end;
    end;
  aAddList(TProcessorGroup.Create(GID_IMemory),'Memories');
  aAddList(TProcessorGroup.Create(GID_IValue),'Registers');
  aAddList(TProcessorGroup.Create(GID_IValue),'Flags');
  aAddList(TProcessorGroup.Create(GID_IValue),'Bits');
  aAddList(TProcessorGroup.Create(GID_IValue),'Pins');
  Session.CPUList.Add(Self);
  if TTreeList(Session.CPUList).FNode<>nil then
    TTreeList(Session.CPUList).FNode.itreeAddItem(Self);

  if FModel=nil then exit;
  for I:=0 to FModel.Mems.Count-1 do
    begin
      M:=FModel.Mems.List[I];
      U:=TTreeMemoryItem.Create(M,True);
      case M.Options.MemClass of
        mcRegister : TTreeIList(Items[pgRegs]).Add(U as ITreeItem);
        mcFlag     : TTreeIList(Items[pgFlgs]).Add(U as ITreeItem);
        mcBit      : TTreeIList(Items[pgBits]).Add(U as ITreeItem);
        mcMemory   : TTreeIList(Items[pgMems]).Add(U as ITreeItem);
      end;
//      break;
    end;
  for I:=0 to FModel.Contacts.Count-1 do
    begin
      U:=TTreePinItem.Create(FModel.Contacts.List[I],True);
      TTreeIList(Items[pgPins]).Add(U as ITreeItem);
    end;
end;

destructor  TProcessorInfo.Destroy;
begin
  ClearIList(Self);
  inherited;
end;

function    TProcessorInfo.GetLocalDesktop : PChar;
var
  P : TDeviceParameter;
  PR : TWProject;
begin
  Result:=nil;
  if FModel=nil then exit;
  P:=FModel.Parameters.ParamsByType[dptProject];
  if P<>nil then
    begin
      PR:=GetProject(FModel.OwnerProjectName);
      if PR<>nil then
        Result:=StoreString(SetRelativePath(ExtractFilePath(PR.FileName),P.ValueAsString));
    end;
end;

function    TProcessorInfo.GetLocalName : PChar;
begin
  Result:=PChar(FNameStr);
  if FModel<>nil then
    Result:=StoreString(FModel.Parameters.ParamsValueByName['Project ID']);
end;

function TProcessorInfo.internalGetMemoriesCount: HResult;
begin
  Result:=TProcessorGroup(Items[pgMems]).Count;
end;

function TProcessorInfo.internalGetMemoryInfo(idx: integer; var MI: IMemory): HResult;
begin
  MI:=TProcessorGroup(Items[pgMems]).Items[idx] as IMemory;
  if MI=nil then Result:=s_False
    else Result:=s_Ok;
end;

// Возвращает количество памятей.
function    TProcessorInfo.GetMemoriesCount : HResult; stdcall;
begin
  With TProcessorGroup(Items[pgMems]) do
    begin
      Result:=GetEnabledItemCount;
      Fresh;
    end;
end;

// Возвращает интерфейс с памятью.
function    TProcessorInfo.GetMemoryInfo(idx : integer; var MI : IMemory) : HResult; stdcall;
var
  U : IUnknown;
begin
  Result:=TProcessorGroup(Items[pgMems]).GetEnabledItem(idx,U);
  if Result=s_Ok then
    try
      MI:=U as IMemory;
    except
      Result:=s_False;
    end;
end;

// Возвращает количество переменных.
function    TProcessorInfo.GetValuesCount : HResult; stdcall;
begin
  Result:=
    TTreeIList(Items[pgRegs]).Count+
    TTreeIList(Items[pgFlgs]).Count+
    TTreeIList(Items[pgBits]).Count;
end;

// Возвращает интерфейс с переменной.
function    TProcessorInfo.GetValueInfo(idx : integer; var VI : IValue) : HResult; stdcall;
var
  N,I : integer;
  function aGetIndex : boolean;
  begin
    Result:=True;
    if idx<TTreeIList(Items[pgRegs]).Count then begin N:=pgRegs; I:=idx; exit; end
      else dec(idx,TTreeIList(Items[pgRegs]).Count);
    if idx<TTreeIList(Items[pgFlgs]).Count then begin N:=pgFlgs; I:=idx; exit; end
      else dec(idx,TTreeIList(Items[pgFlgs]).Count);
    if idx<TTreeIList(Items[pgBits]).Count then begin N:=pgBits; I:=idx; exit; end;
    Result:=False;
  end;
begin
  VI:=nil;
  Result:=1;
  try
    if not aGetIndex then exit;
    TTreeIList(Items[N]).Items[I].QueryInterface(GID_IValue,VI);
    Result:=0;
  except
  end;
end;
// Установить данные ассоцированные с этим процессором.
// Надо будет передовать в IWInterDesktop::BeforeExecute().
function    TProcessorInfo.SetData(Data : pointer) : HResult; stdcall;
begin
  Self.Data:=Data;
  Result:=0;
end;

// Начать моделирование. Отсюда над выйти только после останова.
// Этот метод будет вызван из параллельного потока, т.е. можешь послать
// себе сообщение о начале моделирования и ждать его окончания.
function    TProcessorInfo.Simulate(st : CSimulationType) : HResult; stdcall;
begin
  Result:=0;
  if ViewMode<>vmViewMode then exit;

  Self.ST:=ST;
  FSimulateLock:=True;
  PostMessage(Application.Handle,cmTraceCPU,Integer(Self),0);
  While FSimulateLock do Sleep(10);
end;

function  TProcessorInfo.TraceExt : integer;
var
  {aCounter,}aIndex,I  : integer;
  C       : TDLLLinker;
//  T       : TTime;
  aTrace  : TTraceType;
  ISO,ISU : TInstrSet;
  aStop,aFirst  : boolean;
begin
  Result:=0;
  if FLock then exit;
  FLock:=True;
  try
    if ViewMode<>vmViewMode then exit;
    C:=FModel;
    if C=nil then exit;
    HLCCADWInter.fTime:=TimeCommander.SendedTime;
    HLCCADWInter.Traced:=True;
    try
      Modeling.StopModeling:=False;
      SetViewMode(vmModeling);

      if FForward then begin ISO:=CCallInstrs; ISU:=CRetInstrs; end
        else begin ISO:=CRetInstrs; ISU:=CCallInstrs; end;

      I:=256; aTrace:=TTraceType(ST);
      aIndex:=C.FindStoping(HLCCADWInter.fTime);
{      if FForward then
        if aIndex>=0 then Inc(aIndex);}
      if (aIndex>=0) and (aIndex<=C.FStopList.Count-1) then
        begin
          aFirst:=not FForward;
          While aIndex>=0 do
            begin
              HLCCADWInter.FTime:=C.FStopList.Comps[aIndex];
              if Options.UpdateAlways then TimeCommander.SendedTime:=HLCCADWInter.FTime
                else
                  if I>0 then Dec(I) else begin I:=1024; TimeCommander.SendedTime:=HLCCADWInter.fTime; Application.ProcessMessages; if Modeling.StopModeling then exit; end;

              aStop:=HLCCADWInter.WD.BeforeExecute(Data,Integer(C.FInstrList[aIndex]))<>0;
              if not aFirst then
                if aStop then
                  begin
                    if not FForward then Inc(aIndex);
                    Break;
                  end;
              aFirst:=False;
              if FForward then Inc(aIndex)
                else Dec(aIndex);
              if aIndex>C.FStopList.Count-1 then break; //aIndex:=-1;
            end;
          if not FForward then Dec(aIndex);
          if aIndex<0 then aIndex:=0;
          if (aIndex>=0) and (aIndex<C.FStopList.Count) then
            begin
              HLCCADWInter.FTime:=C.FStopList.Comps[aIndex];
              TimeCommander.SendedTime:=HLCCADWInter.FTime;
              Exit;
            end;
        end;
    finally
      HLCCADWInter.Traced:=False;
      Modeling.StopModeling:=False;
      SetViewMode(vmViewMode);
    end;
    if Not FForward then exit;
    TWinterModelingStopItem.Create(FModel,DATA,aTrace);
    if ContinueRun then Result:=1;
  finally
    FLock:=False; FSimulateLock:=False;
  end;
end;

//////////////////// THLCCADWInter ////////////////////
function THLCCADWInter.AddMsg(MessageType, Code: integer; Text, Param,
  HelpFile: PChar): HResult;
begin
  MessageWindow.AddStrMessage(TMessageType(MessageType),Text,0);
  Result:=S_Ok;
end;

constructor THLCCADWInter.Create(Corpus : TCorpus);
var
  Prj : TProject;
begin
  inherited Create;

  {$IFDEF OldMDesktop}
  Prj:=GetProject(Session.Model.ProjectName);
  if (Prj<>nil) and Options.LoadWInterDesktop then
    Prj.ItemToFile(ChangeFileExt(Session.Model.FileName,WIDExt),TmpPath+'winter.wid')
  else
    try
      EraseFile(TmpPath+'winter.wid');
    except end;
  {$ENDIF}

  HLCCADWInter:=Self;
  WInter_dll:=LoadLibrary(PChar(ProgramPath+'BIN\WInter.dll'));
  if WInter_dll=0 then raise Exception.Create('Can''t load WInter.dll');
  Proc:=GetProcAddress(WInter_dll,'CreateWInterDesktop');
  if not Assigned(Proc) then raise Exception.Create('Can''t find WInter:CreateWInterDesktop');
  OpenWInter;
  Application.HookMainWindow(HandleEvent);
end;

procedure   THLCCADWInter.OpenWInter;
begin
  if Proc(PChar(TmpPath+'winter.wid'), PChar(MainForm.LNGName), Self as ISimulatorInfo, WD, nil) <> 0 then
    raise Exception.Create('Can''t init WInter');
end;

destructor  THLCCADWInter.Destroy;
var
  Prj : TProject;
begin
  Application.UnHookMainWindow(HandleEvent);
  WD:=nil;
  Application.ProcessMessages;
  HLCCADWInter:=nil;
  Application.ProcessMessages;
//  FreeLibrary(WInter_dll);

  {$IFDEF OldMDesktop}
  Prj:=GetProject(Session.Model.ProjectName);
  if Prj<>nil then
    Prj.ItemFromFile(ChangeFileExt(Session.Model.FileName,WIDExt),TmpPath+'winter.wid');
  {$ENDIF}
  inherited;
end;

function    THLCCADWInter.IsValid : boolean;
begin
  Result:=False;
  if Self=nil then exit;
  if Self.WD=nil then exit;
  Result:=True;
end;

procedure   THLCCADWInter.UpdateCPU(CPUID : string);
var
  I : integer;
begin
  if WInter=nil then exit;
  if CPUID<>'' then
    begin
      WInter.UpdateCPUInfo(PChar(CPUID));
      exit;
    end;
  For I:=0 to Session.CPUList.Count-1 do
    WInter.UpdateCPUInfo(TProcessorInfo(Session.CPUList[I]).cpuGetID);
end;

function THLCCADWInter.FreePChar(S: PChar): HResult;
begin
  Result:=0;
end;

function THLCCADWInter.GetActiveControl: TWinControl;
begin
  Result:=Screen.ActiveControl;
end;

function THLCCADWInter.GetAppHandle: HWND;
begin
  Result:=Application.Handle;
end;

function THLCCADWInter.GetEnableEdit: HResult;
begin
  Result:=Integer(Session.EnableEdit);
end;

function THLCCADWInter.GetMemoryFromPath(Path: PChar;
  var P: IMemory): HResult;
Var
  M : TMemory;
begin
  Result:=s_False;
  M:=Session.Model.FindMemoryByPathString(Path);
  if M=nil then exit;
  P:=TTreeMemoryItem.Create(M,True);
  if P<>nil then Result:=s_Ok;
end;

function THLCCADWInter.GetProcessor(idx: integer; var PI: IProcessorInfo): HResult;
begin
  PI:=TProcessorInfo(Session.CPUList[idx]) as IProcessorInfo;
  Result:=s_Ok;
end;

function THLCCADWInter.GetProcessorName(idx: integer; Buffer: PChar; bufferSize: integer): HResult;
begin
  StrLCopy(Buffer,PChar(TProcessorInfo(Session.CPUList[idx]).cpuGetID),BufferSize-1);
  Result:=s_Ok;
end;

function THLCCADWInter.GetProcessorsCount: HResult;
begin
  Result:=Session.CPUList.Count;
end;

function THLCCADWInter.GetProcessorType(idx: integer; Buffer: PChar;
  bufferSize: integer): HResult;
begin
  Result:=s_False;
end;

function THLCCADWInter.GetValueFromPath(Path: PChar;
  var P: IValue): HResult;
var
  M : TMemory;
  C : TContactModel;
begin
  Result:=s_False;
  P:=nil;
  M:=Session.Model.FindMemoryByPathString(Path);
  if M<>nil then
    P:=TTreeMemoryItem.Create(M,True)
  else
    begin
      C:=Session.Model.FindContactByPathString(Path);
      if C<>nil then P:=TTreePinItem.Create(C,False);
    end;
  if P<>nil then Result:=s_Ok;
end;

function THLCCADWInter.SetOnActiveControlChange(O: TNotifyEvent): HResult;
begin
  Screen.OnActiveControlChange:=O;
  Result:=0;
end;

function THLCCADWInter.SetOnDeactivate(O: TNotifyEvent): HResult;
begin
  Application.OnDeactivate:=O;
  Result:=0;
end;

procedure THLCCADWInter.sysctrlRegisterWindow(var FI: IFormControl);
begin
  RegisterIForm(FI);
end;

procedure THLCCADWInter.sysctrlUnRegisterWindow(var FI: IFormControl);
begin
  UnRegisterForm(FI);
end;

function    THLCCADWInter.IsCPUModified(ID : PChar) : HResult;
begin
  Result:=s_False;
end;

function THLCCADWInter.Update: HResult;
begin
  SendAppMessage(cmRedraw,0);
  Result:=0;
end;

//////////////////// TCPUList ////////////////////
type
  TCPUList = class(TTreeList)
  private
    function    ipackerClassName : PChar; override;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var P : IPackerItem) : HResult; override;
    function    ipackerStore(W : IPackerWriter) : HResult; override;
    function    ipackerLoad (W : IPackerReader) : HResult; override;
  public
    constructor Create;
  end;

constructor TCPUList.Create;
begin
  inherited Create;
  FImageStr:='FOLDER';
end;

function    TCPUList.ipackerClassName : PChar; stdcall;
begin
  Result:=nil;
end;

function    TCPUList.ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var P : IPackerItem) : HResult;
var
  PI : TProcessorInfo;
begin
  Result:=ipackerFindItem(ClassName,ID,P);
  if Result<>s_Ok then exit;
  if (P=nil) and not Reader.GetBln('Original',False) then
    if CompareText(ClassName,'CPU')=0 then
      begin
        PI:=TProcessorInfo.Create(nil);
        P:=PI as IPackerItem;
      end;
  if P=nil then Result:=-1 else Result:=0;
end;

function    TCPUList.ipackerStore(W : IPackerWriter) : HResult;
var
  I : integer;
  PI : TProcessorInfo;
begin
  Result:=0;
  For I:=0 to Count-1 do
    begin
      PI:=TProcessorInfo(Items[I]);
      Result:=W.StoreObject(PI as IPackerItem);
      if Result<>0 then exit;
    end;
end;

function    TCPUList.ipackerLoad (W : IPackerReader) : HResult;
begin
  Result:=W.LoadObjects(Self,'CPU');
end;

////////////////////  ////////////////////
Const
  WinterDLL : integer = 0;

function  GetProcessorByCorpus(P : TDLLLinker) : TProcessorInfo;
var I : integer;
begin
  Result:=nil;
  for I:=0 to Session.CPUList.Count-1 do
    begin
      Result:=Session.CPUList[I];
      if Result.FModel=P then exit;
    end;
end;

function  GetCPUSourceTree(P : TDLLLinker) : string;
var
  PI : TProcessorInfo;
begin
  Result:='';
  if not HLCCADWInter.IsValid then exit;
  PI:=GetProcessorByCorpus(P);
  if PI=nil then exit;
  Result:=HLCCADWInter.WInter.GetSourceTree(PI);
end;

procedure AddCPU(P : TDLLLinker);
begin
  {$IFDEF IEESD2000}
  TProcessorInfo.Create(P);
  {$ENDIF}
end;

function  CreateCPUList : TList;
begin
  Result:=TCPUList.Create;
  With TCPUList(Result) do
    begin
      _AddRef;
      FNameStr:='CPU';
      FImageStr:='FOLDER';
    end;
end;

procedure ShowCPUDesigner;
begin
  if Session=nil then exit;
  if FormCPUDesigner=nil then
    FormCPUDesigner:=TFormCPUDesigner.Create_(TTreeList(Session.CPUList) as ITreeItem);
  ShowWindow(FormCPUDesigner);
end;

procedure BeforeSimulateWInter;
begin
  if HLCCADWInter<>nil then
    if HLCCADWInter.WD<>nil then
      if HLCCADWInter.WD.BeforeSimulate<>S_Ok then Abort;
end;

procedure UpdateWInter;
begin
  try
    if HLCCADWInter<>nil then
      if HLCCADWInter.WD<>nil then
        if HLCCADWInter.WD.Update<>S_Ok then Abort;
  except
  end;
end;

function  WInterSynMessages : integer;
var
  Strs : TStringList;
  I : integer;
begin
  Result:=0;
  if not HLCCADWInter.IsValid then exit;
  Strs := TStringList.Create;
  try
    Strs.Text:=HLCCADWInter.WInter.GetMessageList(0);
    for I:=0 to Strs.Count-1 do
      MessageWindow.AddTextMessage(erError,Strs[I],Point(0,0),0,0);
    Result:=Strs.Count;
  finally
    Strs.Free;
  end;
end;

function  WInterBeforeStart : HResult;
const
  f : boolean = false;
begin
  Result:=s_False;
  if HLCCADWInter<>nil then
    if HLCCADWInter.WD<>nil then
      Result:=HLCCADWInter.WD.LoadDebugInfo;
end;

{
function  WInterBeforeStart : HResult;
const
  f : boolean = false;
begin
  Result:=s_False;
  if HLCCADWInter<>nil then
    if HLCCADWInter.WD<>nil then
      begin
        f := not f;
        if f then
          result := s_Ok
        else
          Result:=HLCCADWInter.WD.LoadDebugInfo;
//        WInterSynMessages;
      end;
end;
}
function  WInterBeforeExecute(Data : pointer) : HResult;
begin
  Result:=s_False;
  if HLCCADWInter<>nil then
    if HLCCADWInter.WD<>nil then
      Result:=HLCCADWInter.WD.BeforeExecute(Data,0);
end;

function  WInterSimulate(Ptr : pointer) : HResult;
begin
  Result:=TProcessorInfo(Ptr).TraceExt;
end;

function  StopModelingWInter : HResult;
begin
  Result:=s_False;
  if HLCCADWInter<>nil then
    if HLCCADWInter.WD<>nil then
      Result:=HLCCADWInter.WD.StopSimulate;
end;

function  WInterDebug : HResult;
begin
//  TProcessorInfo(Session.CPUList[0]).Simulate(stTrace);
  Result:=s_Ok;
end;

procedure OpenMemoryWindow(M : TMemory);
begin
  if HLCCADWInter<>nil then
    if HLCCADWInter.WD<>nil then
      HLCCADWInter.WD.SeparateOpenMemory(TTreeMemoryItem.Create(M,False));
end;

procedure OpenDizAssemblerWindow(M : TMemory);
var
  PI : TProcessorInfo;
begin
  if not HLCCADWInter.IsValid then exit;

  PI:=GetProcessorByCorpus(M.Corpus);
  if PI<>nil then HLCCADWInter.WD.OpenDisAssembler(PI.cpuGetID,PChar(M.Name))
    else
  HLCCADWInter.WD.SeparateOpenDisAssembler(nil,TTreeMemoryItem.Create(M,False),
    TTreeMemoryItem.Create(M.Corpus.FindMemory(M.fPointer),False));
end;

procedure OpenStackWindow(M : TMemory);
var
  PI : TProcessorInfo;
begin
  if not HLCCADWInter.IsValid then exit;
  PI:=GetProcessorByCorpus(M.Corpus);
  if PI<>nil then HLCCADWInter.WD.OpenStack(PI.cpuGetID,PChar(M.Name))
    else
  HLCCADWInter.WD.SeparateOpenStack(TTreeMemoryItem.Create(M,False),
    TTreeMemoryItem.Create(M.Corpus.FindMemory(M.fPointer),False));
end;

function  WInterCompileProjects : HResult;
begin
  Result:=s_False;
  if not HLCCADWInter.IsValid then exit;
    begin
      Result:=HLCCADWInter.WD.CompileProjects;
//      WInterSynMessages;
    end;
end;

destructor TProcessorGroup.Destroy;
begin
  inherited;
end;

function  WinterPrepareClose : HResult;
begin
  Result:=s_Ok;
  if not HLCCADWInter.IsValid then exit;
  Result:=HLCCADWInter.WD.PrepareClose;
end;

procedure OpenRegisterWindow(C : TDLLLinker);
var
  L : TInterfaceList;
  I : integer;
  M : TMemory;
  PI : TProcessorInfo;
begin
  if not HLCCADWInter.IsValid then exit;

  L:=TInterfaceList.Create;
  try
    for I:=0 to C.Mems.Count-1 do
      begin
        M:=C.Mems[I];
        if M.Options.MemClass in [mcRegister,mcFlag] then
          L.Add(TTreeMemoryItem.Create(M,False) as IValue);
      end;

    PI:=GetProcessorByCorpus(C);
    if PI<>nil then HLCCADWInter.WD.OpenRegisters(PI.cpuGetID)
      else if HLCCADWInter.WD.SeparateOpenRegisters(L)<>S_Ok then Abort;
  finally
    L.Free;
  end;
end;

procedure OpenBitWindow(C : TDLLLinker);
var
  L : TInterfaceList;
  I : integer;
  M : TMemory;
  PI : TProcessorInfo;
begin
  if not HLCCADWInter.IsValid then exit;

  L:=TInterfaceList.Create;
  try
    for I:=0 to C.Mems.Count-1 do
      begin
        M:=C.Mems[I];
        if M.Options.MemClass=mcBit then
          L.Add(TTreeMemoryItem.Create(M,False) as IValue);
      end;

    PI:=GetProcessorByCorpus(C);
    if PI<>nil then HLCCADWInter.WD.OpenBits(PI.cpuGetID)
      else
    if HLCCADWInter.WD.SeparateOpenBits(L)<>S_Ok then Abort;
  finally
    L.Free;
  end;
end;

procedure THLCCADWInter.OpenSource(P: TDLLLinker; FileName: string);
var PI : TProcessorInfo;
begin
  if not HLCCADWInter.IsValid then exit;
  PI:=GetProcessorByCorpus(P);
  if PI=nil then exit;
  HLCCADWInter.WInter.OpenSource(PI.cpuGetID,PChar(FileName));
end;

function THLCCADWInter.GetAutoModeStatus: HResult;
begin
  Result:=HResult(Options.CLMode);
end;

function THLCCADWInter.GetLocalPath: PChar;
begin
  Result:=StoreString(ExtractFilePath(Session.Model.ProjectName));
end;

function THLCCADWInter.GetScriptValue(Name: PChar): PChar;
begin
  Result:=nil;
  if CLManager=nil then exit;
  Result:=StoreString(CLManager.Values.Values[Name]);
end;

function THLCCADWInter.GetCPUNameList: PChar;
begin
  Result:=StoreString(GetCPUNameListStr);
end;

function THLCCADWInter.CloseWInter: HResult;
begin
  if WD = nil then result := s_Ok
    else result := WD.PrepareClose;
  if result <> s_Ok then exit;
  WD:=nil;
//  Application.ProcessMessages;
//  FreeLibrary(WInter_dll);
end;

function THLCCADWInter.GetProcessorInfoByCorpus(
  P: TDLLLinker): IProcessorInfo;
var
  I : integer;
  PI : TProcessorInfo;
begin
  for I:=0 to Session.CPUList.Count-1 do
    begin
      PI:=Session.CPUList[I];
      if PI.FModel=P then
        begin
          Result:=PI;
          exit;
        end;
    end;
  Result:=nil;
end;

function THLCCADWInter.HandleEvent(var Message: TMessage): boolean;
var
  c : TCorpus;
begin
  Result:=False;
  case Message.MSG of
    cmReloadPhrase : WD.SetLanguage(PChar(MainForm.LNGName));
  end;
end;
{$ENDIF}
{$ENDIF}

end.
