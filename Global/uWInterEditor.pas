unit uWInterEditor;

interface

Uses
  Messages, Forms, Windows, Classes, Controls, SysUtils, UFormCascade, IntTypesExt, uCpu,
  IntTypes, MemoryWizard, wiTypes, uProject, uMessageWindow, uStrs, uConsts, uCMConsts;

{$IFDEF NewWInter}
Type
  TWInterDesktop = class(TBaseInterfaced, IProcessorInfo, ISimulatorInfo, IMemory, IValue)
  private
    Lib : integer;
    WD  : IWInterDesktop;
    Project : TWProject;
    CountForms : integer;

    function    imemGetName : PChar; stdcall;
    function    imemGetSize : integer; stdcall;
    procedure   imemUpdate; stdcall;
    function    imemGetAttributes : integer; stdcall;
    function    imemGetWordSize : integer; stdcall;
    function    imemWrite(Addr,Size : integer; Data: pointer): HResult; stdcall;
    function    imemRead(Addr,Size : integer; Data: pointer): HResult; stdcall;
    function    imemGetPointer : PChar; stdcall;
    function    imemGetPath : PChar; stdcall;

    function    ivalGetName : PChar; stdcall;
    function    ivalGetType : integer; stdcall;
    function    ivalGetAddr : integer; stdcall;
    function    ivalGetSize : integer; stdcall;
    function    ivalWrite(Data: pointer): HResult; stdcall;
    function    ivalRead (Data: pointer): HResult; stdcall;
    function    ivalGetPath : PChar; stdcall;

    function    GetMemoriesCount : HResult; stdcall;
    function    GetMemoryInfo(idx : integer; var MI : IMemory) : HResult; stdcall;
    function    GetValuesCount : HResult; stdcall;
    function    GetValueInfo(idx : integer; var VI : IValue) : HResult; stdcall;
    function    SetData(Data : pointer) : HResult; stdcall;
    function    Simulate(st : CSimulationType) : HResult; stdcall;
    function    GetLocalDesktop : PChar; stdcall;
    function    GetLocalName : PChar; stdcall;

    function    GetProcessorsCount : HResult; stdcall;
    function    GetProcessorType(idx : integer; Buffer : PChar; bufferSize : integer) : HResult; stdcall;
    function    GetProcessorName(idx : integer; Buffer : PChar; bufferSize : integer) : HResult; stdcall;
    function    GetProcessor(idx : integer; var PI : IProcessorInfo) : HResult; stdcall;
    function    Update : HResult; stdcall;
    function    GetEnableEdit : HResult; stdcall;
    function    GetAppHandle : HWND; stdcall;
    function    SetOnDeactivate(O : TNotifyEvent) : HResult; stdcall;
    function    SetOnActiveControlChange(O : TNotifyEvent) : HResult; stdcall;
    function    GetActiveControl : TWinControl; stdcall;
    function    FreePChar(S : PChar) : HResult; stdcall;
    function    AddMsg(MessageType : integer; Code : integer; Text,Param,HelpFile : PChar) : HResult; stdcall;
    function    GetModelInterface(var I : IUnknown) : HResult; stdcall;
    function    cpuGetProcessorName : PChar; stdcall;
    function    cpuGetID : PChar; stdcall;
    function    GetMemoryFromPath(Path : PChar; var P : IMemory) : HResult; stdcall;
    function    GetValueFromPath(Path : PChar; var P : IValue) : HResult; stdcall;

    Procedure   sysctrlRegisterWindow(var FI : IFormControl); stdcall;
    Procedure   sysctrlUnRegisterWindow(var FI : IFormControl); stdcall;
    function    IsCPUModified(ID : PChar) : HResult; stdcall;
    function    GetLocalPath : PChar; stdcall;
    function    GetAutoModeStatus : HResult; stdcall;
    function    GetScriptValue(Name : PChar) : PChar; stdcall;
    function    GetCPUNameList : PChar; stdcall;
    function    CloseWInter : HResult; stdcall;
    function    HandleEvent(var Message: TMessage): boolean;
  private
    fNeedFree : boolean;
  public
    constructor Create(P : TWProject; PlatformID, CPUType : string; NeedFree : boolean = False);
    constructor CreateCompiler(P : TWProject);
    destructor  Destroy; override;
    procedure   Show;
    function    CanClose : boolean;
  end;

function CompileWProject(FileName : string) : HResult;
function OpenWProject(P : TWProject; PlatformID, CPUType : string; NeedFree : boolean = False) : HResult;
function CloseWProjects : HResult;
function GetWProjectCPUIDs(FileName,CPUType : string) : string;
function EditWProject(Project,ProjectID,CPUType : string) : HResult;
function GetWProjectESI(Platform,PlatformID,CPUType : string) : string;

function  LoadWInter : integer;
{$ENDIF}

implementation
{$IFDEF NewWInter}
Uses
  ModelingSession,
  UMain;

Const
  WEditor : TWInterDesktop = nil;
  WInterHandle : integer = 0;

function  LoadWInter : integer;
begin
  if WInterHandle=0 then
    WInterHandle:=LoadLibrary('WInter.dll');
  Result:=WInterHandle;
end;

procedure CloseWInter;
begin
  if WInterHandle<>0 then
    begin
      FreeLibrary(WInterHandle);
      WInterHandle:=0;
    end;
end;

function GetWProjectESI(Platform,PlatformID,CPUType : string) : string;
type
  TProc = function(Platform,PlatformID,CPUType : PChar) : PChar; stdcall;
var
  Lib : integer;
  Proc : TProc;
begin
  Result:=ChangeFileExt(Platform,'.esi');
  {$IFDEF WithWInter}
  Lib:=LoadWInter;
  if Lib=0 then{$ENDIF} exit;

  Proc:=GetProcAddress(Lib,'GetProjectName');
  if @Proc<>nil then
    Result:=Proc(PChar(Platform),PChar(PlatformID),PChar(CPUType));
end;

function EditWProject(Project,ProjectID,CPUType : string) : HResult;
type
  TProc = function(LangName,Project,ProjectID,CPUType : PChar) : HResult; stdcall;
var
  Lib : integer;
  Proc : TProc;
  WP : TWProject;
  fFree : boolean;
begin
  Result:=s_False;

  WP := GetWProject(Project);
  fFree := WP = nil;
  if fFree then WP := TWProject.Create(Project, '');
  OpenWProject(WP, ProjectID, CPUType, fFree);
  exit;

  {$IFDEF WithWInter}
  Lib:=LoadWInter;
  if Lib=0 then{$ENDIF} exit;

  Proc:=GetProcAddress(Lib,'EditProject');
  if @Proc<>nil then
    Result:=Proc(PChar(MainForm.LNGName),PChar(Project),PChar(ProjectID),PChar(CPUType));
end;

function GetWProjectCPUIDs(FileName,CPUType : string) : string;
type
  TProc = function(FileName,CPUType : PChar) : PChar; stdcall;
var
  Lib : integer;
  Proc : TProc;
begin
  Result:='';
  {$IFDEF WithWInter}
  Lib:=LoadWInter;
  if Lib=0 then{$ENDIF} exit;
  Proc:=GetProcAddress(Lib,'GetProjectsList');
  if @Proc<>nil then
    Result:=Proc(PChar(FileName),PChar(CPUType));
end;

function CloseWProjects : HResult;
begin
  if WEditor<>nil then
    begin
      Result:=WEditor.WD.PrepareClose;
      if Result<>s_Ok then exit;
      FreeAndNil(WEditor);
      WEditor:=nil;
    end;
  Result:=s_Ok;
end;

function OpenWProject(P : TWProject; PlatformID, CPUType : string; NeedFree : boolean = False) : HResult;
begin
  if WEditor<>nil then FreeAndNil(WEditor);
  WEditor:=P.Editor;
  if P.Editor<>nil then TWInterDesktop(P.Editor).Show
    else WEditor:=TWInterDesktop.Create(P, PlatformID, CPUType, NeedFree);
  Result:=S_Ok;
end;

function CompileWProject(FileName : string) : HResult;
var P : TWProject;
begin
  Result:=S_FALSE;
  try
    P:=GetProject(FileName);
    if P=nil then exit;
    if P is TProject then exit;
    TWInterDesktop.CreateCompiler(P).Destroy;
    Result:=S_Ok;
  except
  end;
end;

{ TWInterDesktop }

function TWInterDesktop.AddMsg(MessageType, Code: integer; Text, Param,
  HelpFile: PChar): HResult;
begin
  MessageWindow.AddStrMessage(TMessageType(MessageType),Text,0);
  Result:=S_Ok;
end;

function TWInterDesktop.CanClose: boolean;
begin
  Result:=True;
end;

constructor TWInterDesktop.Create;
type
  TEditProject = function(LangName,Project,ProjectID,CPUType : PChar; pSI : ISimulatorInfo; var ppWID : IWInterDesktop) : HResult; stdcall;
var
  Proc : TOnCreateWInterDesktop;
  EditProject : TEditProject;
begin
  inherited Create;
  Project := P;
  fNeedFree := NeedFree;
  {$IFDEF WithWInter}
  Lib := LoadLibrary('WInter.dll');
  if Lib = 0 then{$ENDIF} abort;
  if (PlatformID = '') and (CPUType = '') then
    begin
      Proc := GetProcAddress(Lib,'CreateWInterDesktop');
      if @Proc = nil then abort;
        if Proc(PChar(P.FileName),PChar(MainForm.LNGName),Self,WD,Pchar(ProgramPath+'BIN\CPU.ini'))<>S_Ok then abort;
      Project.Editor:=Self;
    end
  else
    begin
      EditProject := GetProcAddress(Lib,'EditProject');
      if @EditProject = nil then abort;
        if EditProject(PChar(MainForm.LNGName), PChar(P.FileName), PChar(PlatformID), PChar(CPUType), Self, WD)<>S_Ok then abort;
    end;
  if WD = nil then abort;
  if WD.OpenProjects <> s_Ok then abort;
  Application.HookMainWindow(HandleEvent);
end;

constructor TWInterDesktop.CreateCompiler(P : TWProject);
var
  Proc : TOnCreateWInterDesktop;
begin
  inherited Create;
  Project:=P;
  {$IFDEF WithWInter}
  Lib:=LoadLibrary('WInter.dll');
  if Lib=0 then{$ENDIF} abort;
  Proc:=GetProcAddress(Lib,'CompileWInterDesktop');
  if @Proc=nil then abort;
  if Proc(PChar(P.FileName),PChar(MainForm.LNGName),Self,WD,
    PChar(ProgramPath+'BIN\CPU.INI'))<>S_Ok then abort;
  Destroy;
  Application.HookMainWindow(HandleEvent);
end;

destructor TWInterDesktop.Destroy;
begin
//  if WD<>nil then WD.CloseAll(False);
  Application.UnHookMainWindow(HandleEvent);
  WD:=nil;

  Project.Editor:=nil;
  if fNeedFree then
    FreeProject(Project.FileName);
  inherited;
end;

function TWInterDesktop.FreePChar(S: PChar): HResult;
begin
  Result:=S_Ok;
end;

function TWInterDesktop.GetActiveControl: TWinControl;
begin
  Result:=Screen.ActiveControl;
end;

function TWInterDesktop.GetAppHandle: HWND;
begin
  Result:=Application.Handle;
end;

function TWInterDesktop.GetEnableEdit: HResult;
begin
  Result:=Integer(Session.EnableEdit);
end;

function TWInterDesktop.GetMemoriesCount: HResult;
begin
  Result:=1;
end;

function TWInterDesktop.GetMemoryInfo(idx: integer; var MI: IMemory): HResult;
begin
  MI:=Self;
  Result:=S_Ok;
end;

function TWInterDesktop.GetProcessor(idx: integer; var PI: IProcessorInfo): HResult;
begin
  PI:=Self;
  Result:=S_Ok;
end;

function TWInterDesktop.GetProcessorName(idx: integer; Buffer: PChar; bufferSize: integer): HResult;
begin
  if BufferSize>0 then Move('CPU'#0,Buffer^,4) else Buffer^:=#0;
  Result:=S_Ok;
end;

function TWInterDesktop.GetProcessorsCount: HResult;
begin
  Result:=1;
end;

function TWInterDesktop.GetProcessorType(idx: integer; Buffer: PChar; bufferSize: integer): HResult;
begin
  Result:=s_False;
end;

function TWInterDesktop.GetValueInfo(idx: integer; var VI: IValue): HResult;
begin
  VI:=Self;
  Result:=S_Ok;
end;

function TWInterDesktop.GetValuesCount: HResult;
begin
  Result:=1;
end;

function TWInterDesktop.imemGetAttributes: integer;
begin
  Result:=atCode;
end;

function TWInterDesktop.imemGetName: PChar;
begin
  Result:='Code memory';
end;

function TWInterDesktop.imemGetPointer: PChar;
begin
  Result:='PC';
end;

function TWInterDesktop.imemGetSize: integer;
begin
  Result:=8;
end;

function TWInterDesktop.imemGetWordSize: integer;
begin
  Result:=8;
end;

function TWInterDesktop.imemRead(Addr, Size: integer;
  Data: pointer): HResult;
begin
  Result:=s_Ok;;
end;

procedure TWInterDesktop.imemUpdate;
begin
end;

function TWInterDesktop.imemWrite(Addr, Size: integer;
  Data: pointer): HResult;
begin
  Result:=s_Ok;
end;

function TWInterDesktop.ivalGetAddr: integer;
begin
  Result:=0;
end;

function TWInterDesktop.ivalGetName: PChar;
begin
  Result:='PC';
end;

function TWInterDesktop.ivalGetSize: integer;
begin
  Result:=8;
end;

function TWInterDesktop.ivalGetType: integer;
begin
  Result:=wvtReg;
end;

function TWInterDesktop.ivalRead(Data: pointer): HResult;
begin
  Result:=s_Ok;
end;

function TWInterDesktop.ivalWrite(Data: pointer): HResult;
begin
  Result:=s_Ok;
end;

function TWInterDesktop.SetData(Data: pointer): HResult;
begin
  Result:=S_Ok;
end;

function TWInterDesktop.SetOnActiveControlChange(O: TNotifyEvent): HResult;
begin
  Screen.OnActiveControlChange:=O;
  Result:=S_Ok;
end;

function TWInterDesktop.SetOnDeactivate(O: TNotifyEvent): HResult;
begin
  Application.OnDeactivate:=O;
  Result:=S_Ok;
end;

procedure TWInterDesktop.Show;
begin
  WD.OpenProjects;
end;

function TWInterDesktop.Simulate(st: CSimulationType): HResult;
begin
  Result:=S_Ok;
end;

function    TWInterDesktop.GetLocalDesktop : PChar;
begin
  Result:=StoreString(Project.FileName);
end;

function    TWInterDesktop.GetLocalName : PChar;
begin
  Result:='CPU';
end;

procedure TWInterDesktop.sysctrlRegisterWindow(var FI: IFormControl);
begin
  RegisterIForm(FI);
  Inc(CountForms);
end;

procedure TWInterDesktop.sysctrlUnRegisterWindow(var FI: IFormControl);
begin
  UnRegisterForm(FI);
  Dec(CountForms);
//  if CountForms=0 then Free;
end;

function    TWInterDesktop.IsCPUModified(ID : PChar) : HResult;
begin
  Result:=s_False;
end;

function TWInterDesktop.Update: HResult;
begin
  Result:=S_Ok;
end;

function TWInterDesktop.GetModelInterface(var I: IUnknown): HResult;
begin
  I:=nil;
  Result:=s_False;
end;

function    TWInterDesktop.cpuGetProcessorName : PChar; stdcall;
begin
  Result:=nil;
end;

function TWInterDesktop.GetMemoryFromPath(Path: PChar; var P: IMemory): HResult;
begin
  Result:=s_False;
end;

function TWInterDesktop.GetValueFromPath(Path: PChar;
  var P: IValue): HResult;
begin
  Result:=s_False;
end;

function TWInterDesktop.imemGetPath: PChar;
begin
  Result:=nil;
end;

function TWInterDesktop.ivalGetPath: PChar;
begin
  Result:=nil;
end;

function TWInterDesktop.cpuGetID: PChar;
begin
  Result:=nil;
end;

function TWInterDesktop.GetLocalPath: PChar;
begin
  Result:=nil;
end;

function TWInterDesktop.GetAutoModeStatus: HResult;
begin
  Result:=s_False;
end;

function TWInterDesktop.GetScriptValue(Name: PChar): PChar;
begin
  Result:=nil;
end;

function TWInterDesktop.GetCPUNameList: PChar;
begin
  Result:=StoreString(GetCPUNameListStr);
end;

function TWInterDesktop.CloseWInter: HResult;
begin
  Result:=CloseWProjects;
end;

Function  TWInterDesktop.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  case Message.MSG of
    cmReloadPhrase : WD.SetLanguage(PChar(MainForm.LNGName));
  end;
end;

initialization
finalization
  CloseWInter;

{$ENDIF}

end.
