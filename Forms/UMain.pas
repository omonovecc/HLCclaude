unit UMain;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Menus, Buttons, ExtCtrls, USystem, StdCtrls, ComCtrls, UTestGetOptions,
  FileCtrl,
  {$IFDEF EKey}EKey2_unr,{$ENDIF}
  {$IFDEF Debug}
  MemoryWizard,
  {$ENDIF}
  {$IFDEF MailConnect} UMail, UMailInfo, {$ENDIF}
  {$IFDEF DemoList} DemoList, {$ENDIF}
  BroadCasting, Constants, EditDelay, SystemPlus, UExtDesigner, uSectionEditor,
  Registry, UDebug, DemoConstants, UFormCascade, IntTypesExt, uWInterEditor,
  UVHDLCompilerBase, UTeach, uWizardEnvironment,
  Help, UInputTime, UMemoEditor,
  UCMConsts, USystemParametersForm, Spin, ToolWin, UImageWithScroll,
  UPalette, USections, UDesktop, TimeNavigator, Gauges, ImgList,
  uStrs;
                 
type
  TExtProc = TProcedure;                 
  TMainForm = class(TForm)
    OpenDialog: TOpenDialog;
    PrinterSetupDialog: TPrinterSetupDialog;
    SaveDialog: TSaveDialog;
    TimerMail: TTimer;
    TimerCheck: TTimer;
    TimerSystem: TTimer;
    PopupMenuWinterDizAsm: TPopupMenu;
    PopupMenuWinterValue: TPopupMenu;
    MChangeCPU: TMenuItem;
    MNewPC: TMenuItem;
    MSetAsSP: TMenuItem;
    PopupMenuWinterMemory: TPopupMenu;
    MWordSize: TMenuItem;
    MVariableTypeMemory: TMenuItem;
    MDelta: TMenuItem;
    MProperties: TMenuItem;
    MTrace: TMenuItem;
    MRun: TMenuItem;
    MRunTo: TMenuItem;
    MSetAsPC: TMenuItem;
    PopupMenuWinterStack: TPopupMenu;
    MNewSP: TMenuItem;
    N9: TMenuItem;
    MProperty: TMenuItem;
    MShowDisasm: TMenuItem;
    MainMenu: TMainMenu;
    MFile: TMenuItem;
    MFileOpenFile: TMenuItem;
    MFileOpenDesktop: TMenuItem;
    MFileReopen: TMenuItem;
    N5: TMenuItem;
    MFileAddProject: TMenuItem;
    MFileRemoveProject: TMenuItem;
    MFileSaveDesktop: TMenuItem;
    MFileSaveDesktopAs: TMenuItem;
    MFileSaveAll: TMenuItem;
    N4: TMenuItem;
    MPrinterSetup: TMenuItem;
    N1: TMenuItem;
    MFileExit: TMenuItem;
    MParameters: TMenuItem;
    MObjectViewer: TMenuItem;
    MFileZoom: TMenuItem;
    MView: TMenuItem;
    MViewInspector: TMenuItem;
    MViewAnnotation: TMenuItem;
    MViewMessage: TMenuItem;
    MViewEnumeratetypes: TMenuItem;
    MViewCPUs: TMenuItem;
    MViewColorsEditor: TMenuItem;
    MViewFiltersEditor: TMenuItem;
    N3: TMenuItem;
    MViewWindowsList: TMenuItem;
    MModeling: TMenuItem;
    MModelingRunWithOptions: TMenuItem;
    MModelingRun: TMenuItem;
    MModelingCheck: TMenuItem;
    MModelingTrace: TMenuItem;
    MModelingStop: TMenuItem;
    MModelingReset: TMenuItem;
    MModelingTree: TMenuItem;
    MModelingTime: TMenuItem;
    MModelingCompileInformation: TMenuItem;
    MModelingN1: TMenuItem;
    MModelingSaveDesktop: TMenuItem;
    MModelingLoadDesktop: TMenuItem;
    N8: TMenuItem;
    MModelingSaveModeling: TMenuItem;
    MModelingLoadModeling: TMenuItem;
    MTools: TMenuItem;
    MToolsEnvironmentOptions: TMenuItem;
    MToolsLanguage: TMenuItem;
    MToolsCorpusWizard: TMenuItem;
    MToolsTextImport: TMenuItem;
    MHelp: TMenuItem;
    MHelpIntroduction: TMenuItem;
    MHelpTech: TMenuItem;
    MHelpModeling: TMenuItem;
    MHelpTechVHDL: TMenuItem;
    MHelpWindowsList: TMenuItem;
    MHelpWhatsnew: TMenuItem;
    N2: TMenuItem;
    MHelpAbout: TMenuItem;
    ImageList: TImageList;
    CoolBar: TControlBar;
    PanelGlobal: TPanel;
    ButtonLoadDesktop: TSpeedButton;
    ButtonSaveAll: TSpeedButton;
    ButtonOpen: TSpeedButton;
    PanelModeling: TPanel;
    ButtonRun: TSpeedButton;
    ButtonTrace: TSpeedButton;
    ButtonStop: TSpeedButton;
    ButtonReset: TSpeedButton;
    PanelModelingInfo: TPanel;
    LabelTime: TLabel;
    PanelTimePos: TPanel;
    LabelTimePos: TGauge;
    N6: TMenuItem;
    MToolsBuildTest: TMenuItem;
    N7: TMenuItem;
    VHDLcompiler1: TMenuItem;
    N10: TMenuItem;
    MFileNewProject: TMenuItem;
    MHelpContent: TMenuItem;
    N11: TMenuItem;
    MDizMake: TMenuItem;
    N12: TMenuItem;
    MViewTileVertical: TMenuItem;
    MViewTileHorizontal: TMenuItem;
    N13: TMenuItem;
    MHelpTeach: TMenuItem;
    N14: TMenuItem;
    MSrcOpenScheme: TMenuItem;
    MSrcMemory: TMenuItem;
    N15: TMenuItem;
    MSrcRegs: TMenuItem;
    MSrcBits: TMenuItem;
    MSrcDizAsm: TMenuItem;
    MSrcValues: TMenuItem;
    MSrcStack: TMenuItem;
    MValueOpenscheme: TMenuItem;
    N16: TMenuItem;
    MModelingFreeLibraries: TMenuItem;
    MModelingShowComment: TMenuItem;
    MTraceOver: TMenuItem;
    MTraceUntilReturn: TMenuItem;
    MForward: TMenuItem;
    MHelpDemonstration: TMenuItem;
    MModelingShowCPU: TMenuItem;
    MViewScriptEditor: TMenuItem;
    BarModelingView: TToolBar;
    ButtonModelTree: TToolButton;
    ButtonTimeNavigator: TToolButton;
    ToolButton1: TToolButton;
    ButtonTopScheme: TToolButton;
    MViewTeach: TMenuItem;
    MModelingShowSoftware: TMenuItem;
    MModelingTracewithoptions: TMenuItem;
    MViewNextwindow: TMenuItem;
    MViewPreviousWindow: TMenuItem;
    MFileDesktopcomments: TMenuItem;
    MFileOpenDesktopWithWizard: TMenuItem;
    ButtonOpenDesktopWizard: TSpeedButton;
    MHelpSAD: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure Inspector1Click(Sender: TObject);
    procedure MFileExitClick(Sender: TObject);
    procedure Objectinspector1Click(Sender: TObject);
    procedure ButtonSaveAllClick(Sender: TObject);
    procedure MParametersClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure MObjectViewerClick(Sender: TObject);
    procedure MViewMessageClick(Sender: TObject);
    procedure MViewEnumeratetypesClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure MModelingRunClick(Sender: TObject);
    procedure MTreeClick(Sender: TObject);
    procedure ButtonOpenClick(Sender: TObject);
    procedure MTimeClick(Sender: TObject);
    procedure MModelingContactsBrowserClick(Sender: TObject);
    procedure MModelingMemoryBrowserClick(Sender: TObject);
    procedure ButtonSaveClick(Sender: TObject);
    procedure MPrinterSetupClick(Sender: TObject);
    procedure MViewAnnotationClick(Sender: TObject);
    procedure MHelpAboutClick(Sender: TObject);
    procedure MModelingCheckClick(Sender: TObject);
    procedure MModelingTraceClick(Sender: TObject);
    procedure MResetClick(Sender: TObject);
    procedure ButtonLoadDesktopClick(Sender: TObject);
    procedure MViewColorsEditorClick(Sender: TObject);
    procedure MFileSaveDesktopClick(Sender: TObject);
    procedure MFileSaveDesktopAsClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure MToolsEnvironmentOptionsClick(Sender: TObject);
    procedure MToolsCorpusWizardClick(Sender: TObject);
    procedure MStopClick(Sender: TObject);
    procedure ButtonExternalCallClick(Sender: TObject);
    procedure MHelpIntroductionClick(Sender: TObject);
    procedure MHelpWindowsListClick(Sender: TObject);
    procedure MHelpModelingClick(Sender: TObject);
    procedure MHelpTechClick(Sender: TObject);
    procedure MToolsTextImportClick(Sender: TObject);
    procedure MInformationClick(Sender: TObject);
    procedure TimerMailTimer(Sender: TObject);
    procedure MHelpTechVHDLClick(Sender: TObject);
    procedure TimerCheckTimer(Sender: TObject);
    procedure MViewWindowsListClick(Sender: TObject);
    procedure MViewFiltersEditorClick(Sender: TObject);
    procedure MViewCPUsClick(Sender: TObject);
    procedure MHelpWhatsnewClick(Sender: TObject);
    procedure TimerSystemTimer(Sender: TObject);
    procedure MChangeCPUClick(Sender: TObject);
    procedure MSetAsSPClick(Sender: TObject);
    procedure MWordSizeClick(Sender: TObject);
    procedure MDeltaClick(Sender: TObject);
    procedure MPropertiesClick(Sender: TObject);
    procedure MModelingSaveDesktopClick(Sender: TObject);
    procedure MModelingLoadDesktopClick(Sender: TObject);
    procedure MModelingSaveModelingClick(Sender: TObject);
    procedure MModelingLoadModelingClick(Sender: TObject);
    procedure MTraceClick(Sender: TObject);
    procedure MRunClick(Sender: TObject);
    procedure MRunToClick(Sender: TObject);
    procedure MSetAsPCClick(Sender: TObject);
    procedure MNewSPClick(Sender: TObject);
    procedure MPropertyClick(Sender: TObject);
    procedure MShowDisasmClick(Sender: TObject);
    procedure MRunWithOptionsClick(Sender: TObject);
    Procedure MFileReopenClick(Sender : TObject);
    procedure MToolsBuildTestClick(Sender: TObject);
    procedure VHDLcompiler1Click(Sender: TObject);
    procedure MVariableTypeMemoryClick(Sender: TObject);
    procedure MModelingFeaturesOfProductionClick(Sender: TObject);
    procedure MFileNewProjectClick(Sender: TObject);
    procedure MModelingCompileInformationClick(Sender: TObject);
    procedure MHelpContentClick(Sender: TObject);
    procedure MDizMakeClick(Sender: TObject);
    procedure MViewTileVerticalClick(Sender: TObject);
    procedure MViewTileHorizontalClick(Sender: TObject);
    procedure MFileAddProjectClick(Sender: TObject);
    procedure MFileRemoveProjectClick(Sender: TObject);
    procedure MNewPCClick(Sender: TObject);
    procedure MSrcOpenSchemeClick(Sender: TObject);
    procedure PopupMenuWinterDizAsmPopup(Sender: TObject);
    procedure MValueOpenschemeClick(Sender: TObject);
    procedure MModelingFreeLibrariesClick(Sender: TObject);
    procedure MToolsClick(Sender: TObject);
    procedure MModelingShowCommentClick(Sender: TObject);
    procedure MForwardClick(Sender: TObject);
    procedure MHelpClick(Sender: TObject);
    procedure LabelTimeMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure MHelpTeachClick(Sender: TObject);
    procedure MModelingShowCPUClick(Sender: TObject);
    procedure MViewScriptEditorClick(Sender: TObject);
    procedure CoolBarBandMove(Sender: TObject; Control: TControl;
      var ARect: TRect);
    procedure ButtonTopSchemeClick(Sender: TObject);
    procedure MViewTeachClick(Sender: TObject);
    procedure MModelingShowSoftwareClick(Sender: TObject);
    procedure MModelingTracewithoptionsClick(Sender: TObject);
    procedure MViewPreviousWindowClick(Sender: TObject);
    procedure MViewNextwindowClick(Sender: TObject);
    procedure MFileDesktopcommentsClick(Sender: TObject);
    procedure MFileOpenDesktopWithWizardClick(Sender: TObject);
  private
    { Private declarations }
    HotKeyId1 : Integer;
    HotKeyId2 : Integer;
    FCI      : IFormControl;
    ExtProc : TExtProc;
    FAnalyse,FModeling : boolean;
    FModified : boolean;
    FNeedTerminate : boolean;

    FLNGName  : string;
    procedure WMHotKey(var Msg: TWMHotKey); message WM_HOTKEY;
    Function  GetModified : boolean;
    Procedure SetModified(F : boolean);
    Procedure SetAnalyse(F : boolean);
    Procedure SetModeling(F : boolean);
    Function  GetEnableEdit : boolean;
    Procedure SetModeID(S : string);
    Procedure ResetModeling(Sender : TObject);
    Procedure SetLNGName(const S : string);
    procedure OnDemoClick(Sender: TObject);
    Procedure SetNeedTerminate(F : boolean);
    procedure MHelpSADItem(Sender: TObject);
  public
    { Public declarations }
    DskName   : string;
    DskComments : TStringList;
    property  Modified   : boolean read GetModified write SetModified;
    property  Analyse    : boolean read FAnalyse write SetAnalyse;
    property  Modeling   : boolean read FModeling write SetModeling;
    property  EnableEdit : boolean read GetEnableEdit;
    property  ModeID     : string  write SetModeID;
    property  LNGName    : string  read FLNGName write SetLNGName;
    property  NeedTerminate : boolean read FNeedTerminate write SetNeedTerminate;

    Procedure LoadPhrase;
    Procedure ChangeMode;

    Procedure ModelingRun  (ProjectName,FileName,Name : string);
    Procedure ModelingTrace(ProjectName,FileName,Name : string);
    Procedure ModelingCheck(ProjectName,FileName,Name : string);
    Procedure ModelingReset;
    Procedure SaveDesktop(DSK : TSectionStrings);
    Procedure SavePalette(FileName : string);
    Procedure LoadPalette(FileName : string);
    {$IFDEF EKey}
    procedure LoadDesktop_(DSK : TSectionStrings);
    {$ENDIF}
    Procedure LoadDesktop(DSK : TSectionStrings);
    Procedure LoadGlobalDesktop(FileName : string);
    {$IFDEF EKey}
    Procedure SaveGlobalDesktop_;
    {$ENDIF}
    Procedure SaveGlobalDesktop;
    Procedure RenamePalette(Dst,Src : TPalette);
    Procedure ReloadPhrase;

    Function  InitReopenMenu : string;
    Procedure BuildReopenMenu;
    Procedure SaveReopenMenu;
    Procedure AddStateFile(S : string);

    procedure MToolsLanguageSelect(Sender: TObject);
    // For DLL methods
    Procedure SetExternalCall(P : TExtProc);
  protected
    {$IFDEF MailConnect}
    MailConnect :TMailConnect;
    {$ENDIF}
    Function  HandleEvent(var Message: TMessage) : boolean;
    Function  MaxTimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
  end;

Type
  TViewMode = (
    vmEdit,      // Только редактирование
    vmModeling,  // Моделирование + анализ результатов
    vmViewMode); // Анализ результатов моделирования
Const
  ViewMode : TViewMode = vmEdit;
  MaxStateFile = 10;

var
  MainForm : TMainForm;
  StateFiles : array[0..MaxStateFile-1] of string;
Const
  Palette  : TPalette = nil;

Procedure SetViewMode(VM : TViewMode);
Procedure CreateAllForm;
Function  ChooseFile(Title,Filter,Ext : string; Var FileName : string; OpenSave : boolean; MultiSelect : boolean = False) : boolean;
Function  SendAppMessage(Command : integer; Data : longint) : longint;
Function  GetDefaultPalette : TPalette;

Procedure WriteINIFile;

procedure CloseModelingWindows;
function  SaveModelingDesktop : string;
procedure LoadModelingDesktop(FileText : string);
                                 
implementation

{$R *.DFM}
Uses
  UVHDLViewer, FormPerformanceView, UCPUDesigner, uScriptEditor,
  UProjectInspector, UProject, UConsts, UMessageWindow, UDialog,
  UScheme, UPassword, UCorpus, UCPUForm,
  UEnumeratesTypesEditor, UEnumerateType, UModelingInfo,
  ULanguage, Phrase, UsecConsts, Keys, TextImportWizardForm,
  EnvOptionsForm, MemoryExt, WinterSupport2, 
  UValueViewer, UValueViewPage, UModelingOptionsForm,
  {$IFDEF WithWinter} WinterSupport, {$ENDIF}
  {$IFNDEF NoFilter} BaseFilters, {$ENDIF}
  UHelp, ModelingSession, Shadow, RegisterAndrewsForms,
  UTextEditor, UFindDialog, UWindowsForm,
  {$IFNDEF NoAnnotate} UAnnotateForm, {$ENDIF}
  UProjectInfo, UAbout, teTextEditor,
  {$IFNDEF NoEditor} UDeviceEditor, {$ENDIF}
  UCLConsts,
  {$IFNDEF NoColor} UColorEditor, {$ENDIF}
  UMessageView, UNet, USelectLine,
  UInputInteger,
  DataSources, ContactModel, CorpusModel, SchemeModel,

  {$IFNDEF NoCorpusWizard} UMasterCorpus, {$ENDIF}
  UCorpusBuilder, UCPU, Modeling, SessionTreeForm;

{$IFDEF MailConnect}
Const
  MailName = 'HLCCAD';
{$ENDIF}

Procedure InitReg;
Var
  R : TRegistry;
begin
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=HKEY_CURRENT_USER;
      R.OpenKey('Software\'+CProduct,True);
    finally
      R.Free;
    end;
  except
  end;
end;

Procedure ChangeViewDLLMode(aSet : boolean);
Const
  SaveMode : byte = 1;
Var
  D : array[0..15] of byte;
  R : TRegistry;
begin
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=HKEY_CURRENT_USER;
      if R.OpenKey('Software\Microsoft\Windows\CurrentVersion\Explorer', False) then
        Begin
          R.ReadBinaryData('ShellState',D,16);
          if aSet then
            Begin
              SaveMode:=D[4];
              D[4]:=1;
            End
          else
            D[4]:=SaveMode;
          R.WriteBinaryData('ShellState',D,16);
        End;
    finally
      R.Free;
    end;
  except
  end;
end;

Procedure CreateExtKeys;
  Procedure aAdd(S1,S2,S3 : string);
  var R : TRegistry;
  Begin
    R:=TRegistry.Create;
    try
      R.RootKey:=HKEY_CLASSES_ROOT;
      if R.OpenKey(S1, True) then
        R.WriteString(S2,S3);
    finally
      R.Free;
    End;
  End;
var
  S : string;
begin
  S:=ParamStr(0)+' %1';
  //Failed
 { aAdd(EnvironmentExt,'',CProduct+EnvironmentExt);
  aAdd(CProduct+EnvironmentExt+'\DefaultIcon','',ProgramPath+'BIN\Environment.ico');
  aAdd(CProduct+EnvironmentExt+'\Shell\Open\Command','',S);

  aAdd(ClipExt,'',CProduct+ClipExt);
  aAdd(CProduct+ClipExt+'\DefaultIcon','',ProgramPath+'BIN\Clip.ico');
  aAdd(CProduct+ClipExt+'\Shell\Open\Command','',S);

  aAdd(ProjectExt,'',CProduct+ProjectExt);
  aAdd(CProduct+ProjectExt+'\DefaultIcon','',ProgramPath+'BIN\Project.ico');
  aAdd(CProduct+ProjectExt+'\Shell\Open\Command','',S); }
end;

Function  SendAppMessage(Command : integer; Data : longint) : longint;
Begin
  Result:=SendMessage(Application.Handle,Command,Data,Longint(MainForm));
End;

Procedure SetViewMode(VM : TViewMode);
Begin
  ViewMode:=VM;
  MainForm.ChangeMode;
End;

Procedure ReadINIFile;
Begin
  CPUList.Load;
End;

Procedure WriteINIFile;
Begin
  CPUList.Save;
End;

Procedure CreateAllForm;
Begin
  {$IFNDEF NoTextEditor}
  try TTextManager.Create;
  except on E : Exception do Application.HandleException(E);
  End;
  {$ENDIF}
  Application.CreateForm(TMessageWindow      , MessageWindow     );
  {$IFNDEF NoAnnotate}
  Application.CreateForm(TAnnotateForm       , AnnotateForm      );
  {$ENDIF}
  Application.CreateForm(TProjectInspector   , ProjectInspector  );
  Application.CreateForm(TEnumeratesTypesForm,EnumeratesTypesForm);
  Application.CreateForm(TFormCPU            , FormCPU           );
  RegisterAndrewsForms.RegisterForms;
  ReadINIFile;
End;

// For external debug
Procedure TMainForm.SetExternalCall(P : TExtProc);
Begin
//  ButtonExternalCall.Visible:=True;
  ExtProc:=P;
End;

procedure TMainForm.ButtonExternalCallClick(Sender: TObject);
begin
  if Assigned(ExtProc) then ExtProc;
end;

procedure CloseModelingWindows;
begin
  SendAppMessage(cmCloseModelingWindows, 0);
{        DoneWInter;
        EraseWInter;
        InitWInter;}
end;

Function SaveModelingDesktop : string;
Var
  DSK : TSectionStrings;
Begin
  DSK:=TSectionStrings.Create;
  try
    SendAppMessage(cmSaveModelingDesktop,Integer(DSK));

    {$IFDEF WithWInter}
    DoneWInter;
    with DSK do
      begin
        Section.Clear;
        Section.Values['WIDFile'] := StrToHex(FileToStr(TmpPath+'winter.wid'));
        WriteSection('WInter', nil);
      end;
    InitWInter;
    {$ENDIF}

    Result:=DSK.Text;
  finally
    DSK.Free;
  End;
End;

Procedure LoadModelingDesktop(FileText : string);
Var
  DSK : TSectionStrings;
Begin
  try
    DSK:=TSectionStrings.Create;
    try
      DSK.Text:=FileText;
      SendAppMessage(cmLoadModelingDesktop,Integer(DSK));

      {$IFDEF WithWInter}
      DoneWInter;
      EraseWInter;
      with DSK do
        begin
          ReadSection('WInter', nil);
          StrToFile(HexToStr(Section.Values['WIDFile']), TmpPath+'winter.wid');
        end;
      InitWInter;
      {$ENDIF}

    finally
      DSK.Free;
    End;
  except
    MessageDlg('Error load state',mtInformation,[mbOk],0);
  End;
End;

Function  TMainForm.InitReopenMenu : string;
Var
  I,K  : integer;
  S    : string;
  Function aFind : boolean;
  Var I : integer;
  Begin
    Result:=True;
    if S='' then Exit;
    For I:=0 to K-1 do
      if StrIComp(PChar(StateFiles[I]),PChar(S))=0 then Exit;
    Result:=False;
  End;
Begin
  Result:=GetRegStr('Files\StateFile','',False);
  if Result='' then
    Result:=ProgramPath+'Projects\Default.env';
  if Not ExistFile(Result) then Result:='';
  For I:=0 to MaxStateFile-1 do StateFiles[I]:='';
  K:=0;
  For I:=0 to MaxStateFile-1 do
    Begin
      S:=GetRegStr('Files\StateFile'+IntToStr(I),'',False);
      if aFind then Continue;
      StateFiles[K]:=S; Inc(K);
    End;
  BuildReopenMenu;
End;

Procedure TMainForm.SaveReopenMenu;
Var I : integer;
Begin
  SetRegStr('Files\StateFile',DSKName);
  For I:=0 to MaxStateFile-1 do
    SetRegStr('Files\StateFile'+IntToStr(I),StateFiles[I]);
End;

Procedure TMainForm.BuildReopenMenu;
Var
  I : integer;
  Item : TMenuItem;
Begin
  While MFileReopen.Count>0 do MFileReopen.Delete(0);
  For I:=0 to MaxStateFile-1 do
    if StateFiles[I]='' then Break
      else
        Begin
          Item:=TMenuItem.Create(MFileReopen);
          try
            Item.Caption:='&'+IntToStr(I)+' '+StateFiles[I];
            Item.Tag:=I;
            Item.OnClick:=MFileReopenClick;
            MFileReopen.Add(Item);
          except
            Item.Free; raise;
          End;
        End;
End;

Procedure TMainForm.MFileReopenClick(Sender : TObject);
Var
  I,J : integer;
  S   : string;
  R   : TCloseAction;
Begin
  R:=caFree; FormClose(Self,R); if R<>caFree then Exit;
  if SendAppMessage(cmCloseAll,5)>0 then Exit;
  J:=TMenuItem(Sender).Tag;
  S:=StateFiles[J];
  For I:=J downto 1 do StateFiles[I]:=StateFiles[I-1];
  StateFiles[0]:=DSKName;
  DskName:=S;
  if DSKName='' then
    DSKName:=ProgramPath+'Projects\Default.env';
  BuildReopenMenu;
  MainForm.LoadGlobalDesktop(MainForm.DskName);
  SaveReopenMenu;
End;

Procedure TMainForm.AddStateFile(S : string);
Var I,J : integer;
Begin
  if S=DSKName then Exit;
  For I:=0 to MaxStateFile-1 do
    if UpperCase(StateFiles[I])=UpperCase(S) then
      Begin
        For J:=I downto 1 do StateFiles[I]:=StateFiles[I-1];
        StateFiles[0]:=DSKName;
        DskName:=S; Exit;
      End;
  For I:=MaxStateFile-1 downto 1 do StateFiles[I]:=StateFiles[I-1];
  StateFiles[0]:=DSKName;
  DskName:=S;
  BuildReopenMenu;
End;

Procedure TMainForm.SetModeID(S : string);
Begin
End;

procedure TMainForm.FormCreate(Sender: TObject);
var S : string;
begin
  HotKeyId1 := GlobalAddAtom('Ctrl+');
  RegisterHotKey(Handle, HotKeyId1, MOD_CONTROL, VK_ADD);
  HotKeyId2 := GlobalAddAtom('Ctrl-');
  RegisterHotKey(Handle, HotKeyId2, MOD_CONTROL, VK_Subtract);
  DskComments := TStringList.Create;
  InitReg;
  SoftKey(cProduct);
  //LNGName := GetRegStr('Language','English',True);
  LNGName := GetRegStr('Language','Russian',True);

  Application.Title:=UpperCase(ChangeFileExt(ExtractFileName(ParamStr(0)),''));
//  ChangeViewDLLMode(True);    
  Caption:=cProduct+' '+cVersion;
  {$IFDEF Base}
  Caption:=Caption+' base';
  {$ELSE}
    {$IFDEF Standard}
    Caption:=Caption+' standard';
    {$ELSE}
      Caption:=Caption+' professional';
    {$ENDIF}
  {$ENDIF}
  {$IFDEF Demo}
  Caption:=Caption+'('+IntToStr(demoCorpusLimit)+')';
  {$ENDIF}
  {$IFDEF MailConnect}
  try
    MailConnect:=TMailConnect.Create('.',MailName);
    TimerMail.Enabled:=True;
  except End;
  {$ENDIF}
  {$IFDEF GSU}
  TimerCheck.Enabled:=True;
  {$ENDIF}
  {$IFNDEF NewWInter}
  MModelingShowCPU.Visible:=False;
  {$ENDIF}
  {$IFDEF Slava}
  MToolsTextImport.Visible:=True;
  MModelingSaveModeling.Visible:=True;
  MModelingLoadModeling.Visible:=True;
  N8.Visible:=True;
  {$ELSE}
    {$IFDEF Andrew}
    MToolsTextImport.Visible:=True;
    {$ENDIF}
  {$ENDIF}
  Top:=0;
  Left:=0;
  Width:=Screen.Width;

  Application.HelpFile := ProgramPath+flHelpFile;
  //OpenDialog.InitialDir := ProgramPath+'Projects';
  if DirectoryExists('D:\Olymp') then OpenDialog.InitialDir := 'D:\Olymp\'
  else OpenDialog.InitialDir := ProgramPath+'Projects';
  SaveDialog.InitialDir := OpenDialog.InitialDir;
  DskName := InitReopenMenu;

  try
    ReloadPhrase;
  except
  end;
  { Прочитаем курсоры }
  S:=ProgramPath+'BIN\';

  Screen.Cursors[crIntersect ]:=LoadCursor(hInstance, 'CURSORINTERSEC');
  Screen.Cursors[crTarget    ]:=LoadCursor(hInstance, 'CURSORTARGET');
  Screen.Cursors[crMove      ]:=LoadCursor(hInstance, 'CURSORMOVE');
  Screen.Cursors[crStop      ]:=LoadCursor(hInstance, 'CURSORSTOP');
  Screen.Cursors[crEmpty     ]:=LoadCursor(hInstance, 'CURSOREMPTY');
  Screen.Cursors[crDevice    ]:=LoadCursor(hInstance, 'CURSORDEVICE');
  Screen.Cursors[crEraser    ]:=LoadCursor(hInstance, 'CURSORERASER');
  Screen.Cursors[crFolder    ]:=LoadCursor(hInstance, 'CURSORFOLDER');
{
  Screen.Cursors[crIntersect ]:=LoadCursorFromFile(PChar(S+'intersec.cur'));
  Screen.Cursors[crTarget    ]:=LoadCursorFromFile(PChar(S+'target.cur'));
  Screen.Cursors[crMove      ]:=LoadCursorFromFile(PChar(S+'move.cur'));
  Screen.Cursors[crStop      ]:=LoadCursorFromFile(PChar(S+'stop.cur'));
  Screen.Cursors[crEmpty     ]:=LoadCursorFromFile(PChar(S+'empty.cur'));
  Screen.Cursors[crDevice    ]:=LoadCursorFromFile(PChar(S+'device.cur'));
  Screen.Cursors[crEraser    ]:=LoadCursorFromFile(PChar(S+'eraser.cur'));
  Screen.Cursors[crFolder    ]:=LoadCursorFromFile(PChar(S+'folder.cur'));
}
  Screen.Cursors[crSizeLeft  ]:=LoadCursor(0,IDC_SIZEWE);
  Screen.Cursors[crSizeRight ]:=LoadCursor(0,IDC_SIZEWE);
  Screen.Cursors[crSizeTop   ]:=LoadCursor(0,IDC_SIZENS);
  Screen.Cursors[crSizeBottom]:=LoadCursor(0,IDC_SIZENS);
  Screen.Cursors[crSizeTopLeft    ]:=LoadCursor(0,IDC_SIZENWSE);
  Screen.Cursors[crSizeTopRight   ]:=LoadCursor(0,IDC_SIZENESW);
  Screen.Cursors[crSizeBottomLeft ]:=LoadCursor(0,IDC_SIZENESW);
  Screen.Cursors[crSizeBottomRight]:=LoadCursor(0,IDC_SIZENWSE);

  ChangeMode;
  ShowWindow(Self);
  Application.HookMainWindow(HandleEvent);
//  Application.OnShowHint:=ShowHintEvent;
  // Make palette
  Palette:=GetDefaultPalette;

  {$IFDEF WithWInter}
  MModelingShowCPU.Visible:=True;
  MModelingShowSoftware.Visible:=True;
  {$ENDIF}

  {$IFDEF NoAnnotate}
  MViewAnnotation.Visible:=False;
  {$ENDIF}
  {$IFDEF NoCorpusWizard}
  MToolsCorpusWizard.Visible:=False;
  {$ENDIF}
  {$IFDEF NoModeling}
  MModelingRun                .Visible:=False;
  MModelingTrace              .Visible:=False;
  MModelingStop               .Visible:=False;
  MModelingReset              .Visible:=False;
  MModelingTerminate          .Visible:=False;
  MModelingTree               .Visible:=False;
  MModelingTime               .Visible:=False;
  MModelingShowComment        .Visible:=False;
  MModelingSaveModelingDesktop.Visible:=False;
  MModelingLoadModelingDesktop.Visible:=False;
  MModelingInformation        .Visible:=False;
  MModelingAnalysParameters   .Visible:=False;
  MModelingParameters         .Visible:=False;
  MModelingErrorParameters    .Visible:=False;
  MModelingN1                 .Visible:=False;
  MModelingN2                 .Visible:=False;
  {$ENDIF}
  {$IFDEF NoChecking}
  MModelingCheck              .Visible:=False;
  {$ENDIF}
  MModeling.Visible:=(MModelingRun.Visible or MModelingCheck.Visible);

  Dispatcher.AddMessageHandler(MaxTimeChanged, cmMaxTimeChanged);
  ClientHeight := CoolBar.Height;

  CreateExtKeys;

  UFormCascade.RegisterForm(Self,FCI);
  //Visible := false;
End;

Procedure TMainForm.LoadPhrase;
Var P : TPalette;
Begin
  if Not IsLanguageLoaded then Exit;

  DemoRestrictMessage:=Ph(pherDEMO);

  if Assigned(FormModelPerformanceInfo) then FormModelPerformanceInfo.LoadPhrase;
  MFile                       .Caption:=Ph(phmfMFile                    );
  MFileOpenDesktop            .Caption:=Ph(phmfMFileOpenDesktop         );
  MFileOpenFile               .Caption:=Ph(phmfMFileOpenFile            );
  MFileReopen                 .Caption:=Ph(phmfMFileReopen              );
  MFileOpenDesktopWithWizard  .Caption:=Ph(phmfMOpenDesktopWithWizard   );
  MFileDesktopcomments        .Caption:=Ph(phmfMDesktopComments         );
  MFileNewProject             .Caption:=Ph(phmfMFileNewProject          );
  MFileAddProject             .Caption:=Ph(phmfMFileAddProject          );
  MFileRemoveProject          .Caption:=Ph(phmfMFileRemoveProject       );
  MFileSaveDesktop            .Caption:=Ph(phmfMFileSaveDesktop         );
  MFileSaveDesktopAs          .Caption:=Ph(phmfMFileSaveDesktopAs       );
  MFileSaveAll                .Caption:=Ph(phmfMFileSaveAll             );
  MFileExit                   .Caption:=Ph(phmfMFileExit                );
  MView                       .Caption:=Ph(phmfMView                    );
  MViewInspector              .Caption:=Ph(phmfMViewInspector           );
  MViewMessage                .Caption:=Ph(phmfMViewMessage             );
  MViewEnumerateTypes         .Caption:=Ph(phmfMViewEnumerateTypes      );
  MViewScriptEditor           .Caption:=Ph(phScriptEditor               );
  MViewAnnotation             .Caption:=Ph(phmfMViewAnnotation          );
  MViewColorsEditor           .Caption:=Ph(phmfMViewColorEditor         );
  MViewFiltersEditor          .Caption:=Ph(phmfMViewFiltersEditor       );
  MViewCPUs                   .Caption:=Ph(phmfMViewStandAloneDevices   );
  MViewWindowsList            .Caption:=Ph(phmfMViewWindowsList         );
  MViewTileVertical           .Caption:=Ph(phmfMViewTileVertical        );
  MViewTileHorizontal         .Caption:=Ph(phmfMViewTileHorizontal      );
  MViewTeach                  .Caption:=Ph(phmfMHelpTeach               );
  MViewPreviousWindow         .Caption:=Ph(phmfMViewPrevWindow          );
  MViewNextwindow             .Caption:=Ph(phmfMViewNextWindow          );

  MModeling                   .Caption:=Ph(phmfMModeling                );
  MModelingRun                .Caption:=Ph(phmfMModelingRun             );
  MModelingRunWithOptions     .Caption:=Ph(phmfMModelingRunWithOptions  );
  MModelingCheck              .Caption:=Ph(phmfMModelingCheck           );
  MModelingTrace              .Caption:=Ph(phmfMModelingTrace           );
  MModelingTraceWithOptions   .Caption:=Ph(phmfMModelingTraceWithOptions);
  MModelingStop               .Caption:=Ph(phmfMModelingStop            );
  MModelingReset              .Caption:=Ph(phmfMModelingReset           );
  MModelingTree               .Caption:=Ph(phmfMModelingTree            );
  MModelingTime               .Caption:=Ph(phmfMModelingTimeNavigator   );
  MModelingShowComment        .Caption:=Ph(phmfMModelingShowComment     );
  MModelingCompileInformation .Caption:=Ph(phmfMModelingCompileInformation);
  MModelingFreeLibraries      .Caption:=Ph(phmfMModelingFreeLibraries   );
  MModelingLoadDesktop        .Caption:=Ph(phmfMModelingLoadDesktop     );
  MModelingSaveDesktop        .Caption:=Ph(phmfMModelingSaveDesktop     );
  MModelingShowCPU            .Caption:=Ph(phcpdCaption                 );
  MModelingShowSoftware       .Caption:=Ph(phmfMModelingShowSoftware    );
  MTools                      .Caption:=Ph(phmfMTools                   );
  MToolsEnvironmentOptions    .Caption:=Ph(phmfMToolsEnvironmentOptions );
  MToolsLanguage              .Caption:=Ph(phmfMToolsLanguage           );
  MToolsCorpusWizard          .Caption:=Ph(phmfMToolsCorpusWizard       );
  MToolsBuildTest             .Caption:=Ph(phmfMBuildTest               );
  MHelp                       .Caption:=Ph(phmfMHelp                    );
  MHelpContent                .Caption:=Ph(phmfMHelpContent             );
  MHelpIntroduction           .Caption:=Ph(phmfMHelpIntroduction        );
  MHelpTech                   .Caption:=Ph(phmfMHelpTech                );
  MHelpTechVHDL               .Caption:=Ph(phmfMHelpTechVHDL            );
  MHelpWindowsList            .Caption:=Ph(phmfMHelpWindowsList         );
  MHelpModeling               .Caption:=Ph(phmfMHelpModeling            );
  MHelpWhatsNew               .Caption:=Ph(phmfMHelpWhatsNew            );
  MHelpAbout                  .Caption:=Ph(phmfMHelpAbout               );
  MHelpDemonstration          .Caption:=Ph(phmfMHelpDemo                );

  MHelpTeach                  .Caption:=Ph(phmfMHelpTeach               );

  ButtonOpenDesktopWizard     .Hint   :=Ph(phmfHDesktopWizard           );
  ButtonLoadDesktop           .Hint   :=Ph(phmfHLoadDesktop             );
  ButtonSaveAll               .Hint   :=Ph(phmfHSaveAll                 );
  ButtonOpen                  .Hint   :=Ph(phmfHOpen                    );
  ButtonRun                   .Hint   :=Ph(phmfHRun                     );
  ButtonTrace                 .Hint   :=Ph(phmfHTrace                   );
  ButtonReset                 .Hint   :=Ph(phmfHReset                   );
  ButtonStop                  .Hint   :=Ph(phdfHStop                    );

  ButtonModelTree             .Hint   :=Ph(phmstTitle                   );
  ButtonTimeNavigator         .Hint   :=Ph(phtnTitle                    );
  ButtonTopScheme             .Hint   :=Ph(phDebugForm                  );

  // For Winter PopupMenu
  MNewPC                      .Caption:=Ph(phdaNewPC                    );
  MNewSP                      .Caption:=Ph(phdaNewSP                    );
  MChangeCPU                  .Caption:=Ph(phdaChangeCPU                );
  MShowDisAsm                 .Caption:=Ph(phdaShowDisasm               );
  MSetAsPC                    .Caption:=Ph(phmvSetAsPC                  );
  MSetAsSP                    .Caption:=Ph(phmvSetAsSP                  );
  MWordSize                   .Caption:=Ph(phmvBitPerWord               )+'..';
  MVariableTypeMemory         .Caption:=Ph(phmfMVariableType            );
  MDelta                      .Caption:=Ph(phmfMMemoryDelta             );
  MTrace                      .Caption:=Ph(phmfMModelingTrace           );
  MTraceOver                  .Caption:=Ph(phmfMModelingTraceOver       );
  MTraceUntilReturn           .Caption:=Ph(phmfMModelingTraceUntilReturn);
  MForward                    .Caption:=Ph(phmfMModelingForward         );
  MRun                        .Caption:=Ph(phmfMModelingRun             );
  MRunTo                      .Caption:=Ph(phRunTo                      );
  MDizMake                    .Caption:=Ph(phMake                       );
  MProperties                 .Caption:=Ph(phbpMProperty                );
  MProperty                   .Caption:=Ph(phbpMProperty                );

  MValueOpenScheme            .Caption:=Ph(phdfMOpenScheme              );
  
  MSrcOpenScheme              .Caption:=Ph(phdfMOpenScheme              );
  MSrcMemory                  .Caption:=Ph(phmstMemory                  );
  MSrcRegs                    .Caption:=Ph(phdfRegisters                );
  MSrcBits                    .Caption:=Ph(phdfBits                     );
  MSrcStack                   .Caption:=Ph(phdfStack                    );
  MSrcDizAsm                  .Caption:=Ph(phmstDizassembler            );
  MSrcValues                  .Caption:=Ph(phdfVariables                );

  P:=GetDefaultPalette;
  try
    RenamePalette(P,Palette);
  finally
    P.Free;
  End;
End;

Procedure TMainForm.SetAnalyse(F : boolean);
Begin
  if Analyse=F then Exit;
  FAnalyse:=F;
  SetAnalyseProperty(F);
End;

Function  TMainForm.GetEnableEdit : boolean;
Begin
  Result:=Not (Analyse or Modeling);
End;

Procedure TMainForm.SetModeling(F : boolean);
Begin
  if Modeling=F then Exit;
  FModeling:=F;
  SetModelingProperty(F);
End;

procedure TMainForm.Inspector1Click(Sender: TObject);
begin
  ShowWindow(ProjectInspector);
end;

procedure TMainForm.MFileExitClick(Sender: TObject);
begin
//  SaveGlobalDesktop;
  Close;
end;

function  ChooseFile(Title,Filter,Ext : string; Var FileName : string; OpenSave : boolean; MultiSelect : boolean = False) : boolean;
Var
  OD : TOpenDialog;
  Opt : TOpenOptions;
Begin
  if OpenSave then OD:=MainForm.OpenDialog else OD:=MainForm.SaveDialog;
  OD.Title     :=Title;
  if Filter='' then Filter:='All files|*.*';
  OD.Filter    :=Filter;
  OD.DefaultExt:=Ext;
  OD.FileName  :=FileName;

  Opt := OD.Options;
  if MultiSelect then Include(Opt, ofAllowMultiSelect)
    else Exclude(Opt, ofAllowMultiSelect);
  OD.Options := Opt;

  While OD.Execute do
    Begin
      if Not OpenSave and FileExists(OD.FileName) then
        Case MessageDlg(Format(Ph(phFileExists),[OD.FileName]),
          mtConfirmation,mbYesNoCancel,0) of
          mrYes :
            Begin
              if MultiSelect then FileName := OD.Files.Text
                else FileName:=OD.FileName;
              OD.InitialDir:=ExtractFilePath(FileName);
              ChooseFile:=True;
              Exit;
            End;
          mrNo : ;
          else Abort;
        End
      else
        Begin
          if MultiSelect then FileName := OD.Files.Text
            else FileName:=OD.FileName;
          OD.InitialDir:=ExtractFilePath(FileName);
          ChooseFile:=True;
          Exit;
        End;
    End;
  ChooseFile:=False;
End;

procedure TMainForm.Objectinspector1Click(Sender: TObject);
begin
  {$IFDEF Debug}
  ShowObjectsViewer;
  {$ENDIF}
end;

{$IFDEF EKey}
procedure TMainForm.SaveGlobalDesktop;
var Ptr : pointer;
begin
  try
    if not RollExt(@TMainForm.SaveGlobalDesktop_,@TMainForm.ButtonSaveAllClick,4,2,2,@Ptr) then
      raise Exception.Create('EKey not plugged/correct or port not valid');
    SaveGlobalDesktop_;
  finally
    if Ptr<>nil then
      RollBack(@TMainForm.SaveGlobalDesktop_,@TMainForm.ButtonSaveAllClick,Ptr);
  end;
end;
{$ENDIF}

Procedure TMainForm.{$IFDEF EKey}SaveGlobalDesktop_{$ELSE}SaveGlobalDesktop{$ENDIF};
Var
  Dsk : TSectionStrings;
Begin
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  if DskName='' then exit;
{    begin
      MFileSaveDesktopAsClick(nil);
      Exit;
    end;}
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  try
    WriteINIFile;
    if ReadOnlyFile(DSKName,False) then exit;
    Dsk:=TSectionStrings.Create;
    try
      SendAppMessage(cmSaveDesktop,Integer(Dsk));
      Dsk.SaveToFile(DskName);
      {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
      FModified:=False;
      Modified:=FModified;
    finally
      Dsk.Free;
    End;
    {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  except
    on E : exception do
      if not AdmitException(E) then Abort;
  end;
End;

procedure TMainForm.ButtonSaveAllClick(Sender: TObject);
begin
  SendAppMessage(cmSaveAll_Editor ,0);
  SendAppMessage(cmSaveAll_Project,0);
  SaveGlobalDesktop;
  SaveReopenMenu;
end;

Function  TMainForm.GetModified : boolean;
Begin
  Result:=ButtonSaveAll.Enabled;
End;

Procedure TMainForm.SetModified(F : boolean);
Begin
  if F then ButtonSaveAll.Enabled:=True
    else ButtonSaveAll.Enabled:=SendAppMessage(cmIsAllSave,0)<>0;
End;

procedure TMainForm.MParametersClick(Sender: TObject);
begin
  TPasswordForm.Create_('ButtonClass').Release;
  With TSystemParametersForm.Create(nil) do
    try
      ShowModal;
    finally
      Release;
    End;
end;

Procedure TMainForm.SetLNGName(const S : string);
begin
  FLNGName:=S;
  HelpPath:='Help\'+S+'\';
end;

Procedure TMainForm.ResetModeling(Sender : TObject);
Begin
  if Not Shadow.ResetModeling then Exit;
  Application.ProcessMessages;
  if ViewMode<>vmModeling then Close;
End;

procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  UnRegisterHotKey(HANDLE, HotKeyId1);
  GlobalDeleteAtom(HotKeyId1);
  UnRegisterHotKey(HANDLE, HotKeyId2);
  GlobalDeleteAtom(HotKeyId2);
  if (Action<>caFree) and (Action<>caHide) then Exit;
  Options.WizardMode := False;
  Action:=caNone;
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if CloseWProjects<>s_Ok then exit;
  {$ENDIF}
  {$ENDIF}

  if ViewMode in [vmModeling] then
    Begin
      StopModeling:=True;
      DoStopModeling:=ResetModeling;
      Exit;
    End;
  if ViewMode in [vmViewMode] then
    Begin
      MResetClick(Sender);
      Application.ProcessMessages;
    End;
{  if ViewMode in [vmViewMode,vmModeling] then
    Begin
      MyMessageDlg(Ph(phmfCloseModelingBefor),mtError,[mbOk],0);
      Action:=caNone;   // Пока Андрей не сделал выход
      Exit;
    End;}
  try
    if Modified then
      Case MessageDlg(Ph(phmfWasModifiedSave),mtConfirmation,mbYesNoCancel,0) of
        mrYes :
          Begin
            ButtonSaveAllClick(Sender);
            if Modified then Action:=caNone;
          End;
        mrNo  :
          Begin
            ButtonSaveAll.Enabled:=False;
            SendAppMessage(cmChangeNone,0);
          End;
        else Exit;
      End
    else
      if SendAppMessage(cmIsAllSave,0)<>0 then Exit;
    SaveGlobalDesktop;
    if SendAppMessage(cmCloseAll,0)<>0 then Exit;
    if SendAppMessage(cmPrepareClose,0)<>0 then Exit;
    SetRegStr('Language',LNGName);
    Action:=caFree;
  except
    Action:=caFree;
  End;
end;

procedure TMainForm.MObjectViewerClick(Sender: TObject);
begin
  {$IFDEF Debug}
  ShowObjectsViewer;
  {$ENDIF}
end;

procedure TMainForm.MViewMessageClick(Sender: TObject);
begin
  ShowWindow(MessageWindow);
end;

procedure TMainForm.MViewEnumeratetypesClick(Sender: TObject);
begin
  ShowWindow(EnumeratesTypesForm);
end;

Function  TMainForm.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
//  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmRun : if ViewMode=vmViewMode then Run('','','');
    {$IFDEF WithWInter}
    {$IFDEF NewWInter}
    cmTraceCPU : WInterSimulate(Pointer(Message.WParam));
    {$ENDIF}
    {$ENDIF}
    cmShowHelp : begin StartHelp(PChar(Message.WParam)); Result:=True; end;
    cmTimeChanging :
      begin
        MaxTimeChanged(Self,0,nil,nil,nil);
        {$IFDEF WithWInter}
        {$IFDEF NewWInter}
        UpdateWInter;
        {$ENDIF}
        {$ENDIF}
      end;
    cmReloadPhrase :
      Begin
        LoadPhrase;
        MessageWindow.LoadPhrase;
        ProjectInspector.LoadPhrase;
        FormTeach.LoadPhrase;
        {$IFNDEF NoAnnotate}
        AnnotateForm.LoadPhrase;
        {$ENDIF}
        {$IFDEF WithWInter}
        {$IFDEF NewWInter}
        if HLCCADWInter.IsValid then
           HLCCADWInter.WInter.SetLanguage(PChar(LNGName));
        {$ENDIF}
        {$ENDIF}
      End;
    cmSaveDesktop : SaveDesktop(TSectionStrings(Message.WParam));
    cmLoadDesktop : LoadDesktop(TSectionStrings(Message.WParam));
    cmIsAllSave   :
{      Begin
        Result:=FModified;
        if Result then Message.Result:=1;
      End;                               }
  End;
End;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  DskComments.Free;
  UFormCascade.UnRegisterForm(FCI);
  FCI:=nil;

//  ChangeViewDLLMode(False);
  Dispatcher.DelHandler(MaxTimeChanged);
  try WriteINIFile;
  except End;
  Application.UnhookMainWindow(HandleEvent);
  {$IFDEF MailConnect}
  TimerMail.Enabled:=False;
  MailConnect.Free;
  {$ENDIF}
  try SaveReopenMenu;
  except End;
  try DoneEnumeratesTypes;
  except
    On E : Exception do Application.ShowException(E);
  End;
end;

Function  TMainForm.MaxTimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
Var P : TTime;
Begin
  Result:=False;
  if Session=nil then P:=0 else P:=Session.ModelManager.Time;
  if LabelTime.Tag=0 then
    LabelTime.Caption:=DelayToStrDelayPoint(P,False)
  else
    LabelTime.Caption:=DelayToStrDelayPointName(P);
  if Options.TimeLimit=0 then P:=0 else
    if p>Options.TimeLimit then p:=1000000 else
      P:=(P/Options.TimeLimit)*1000000.0;
  LabelTimePos.Progress:=Trunc(P);
{  Result:=False;
  P:=Session.ModelManager.Time;
  LabelTime.Caption:=DelayToStrDelayPoint(P,False);
  if Session.ModelManager.MaxTime>0 then P:=(P/Session.MOdelManager.MaxTime)*1000000.0
    else P:=0;
  LabelTimePos.Progress:=Trunc(P);}
End;

procedure TMainForm.MTreeClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  ViewModelingTree;
  {$ENDIF}
end;

procedure TMainForm.ButtonOpenClick(Sender: TObject);
Var
  FileName : string;
begin
  if ChooseFile(Ph(phmfHOpen),Ph(phAllFileExtension),'',FileName,True) then
    Begin
{      TextEditorForm:=TTextEditorForm.CreateFromFile('',FileName,False);
      Application.InsertComponent(TextEditorForm);
      TextEditorForm.Show;}
      TextManager.OpenFromFile(FileName);
    End;
end;

procedure TMainForm.MTimeClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  TimeNavigatorClicked;
  {$ENDIF}
end;

procedure TMainForm.MModelingContactsBrowserClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  ContactsBrowserClicked;
  {$ENDIF}
end;

procedure TMainForm.MModelingMemoryBrowserClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  MemoryBrowserClicked;
  {$ENDIF}
end;

procedure TMainForm.ButtonSaveClick(Sender: TObject);
begin
  {$IFNDEF NoEditor}
  if Assigned(DeviceEditor) then
    DeviceEditor.SaveAll;
  {$ENDIF}
end;

procedure TMainForm.MPrinterSetupClick(Sender: TObject);
begin
  PrinterSetupDialog.Execute;
end;

procedure TMainForm.MViewAnnotationClick(Sender: TObject);
begin
  StartHelp('');
end;

procedure TMainForm.MHelpAboutClick(Sender: TObject);
begin
  TAboutForm.Create(nil).Release;
end;

Procedure TMainForm.ChangeMode;
Begin
  ButtonLoadDesktop.Enabled:=(ViewMode=vmEdit);
  if Assigned(ProjectInspector) then
    ProjectInspector.ButtonRemoveProject.Enabled:=(ViewMode=vmEdit);

  MFileOpenDesktop   .Enabled:=(ViewMode=vmEdit);
  MFileReopen        .Enabled:=(ViewMode=vmEdit);

  MModelingRun      .Enabled:=(ViewMode in [vmEdit,vmViewMode]);
  MModelingRunWithOptions
                    .Enabled:=(ViewMode=vmEdit);
  MModelingTrace    .Enabled:=(ViewMode in [vmEdit,vmViewMode]);
  MModelingTraceWithOptions
                    .Enabled:=(ViewMode=vmEdit);
  MModelingCheck    .Enabled:=(ViewMode=vmEdit);
  MModelingStop     .Enabled:=(ViewMode=vmModeling);
  MModelingReset    .Enabled:=(ViewMode=vmViewMode);

  ButtonRun         .Enabled:=MModelingRun  .Enabled;
  ButtonTrace       .Enabled:=MModelingTrace.Enabled;
  ButtonStop        .Enabled:=MModelingStop .Enabled;
  ButtonReset       .Enabled:=MModelingReset.Enabled;

  MModelingTree           .Enabled:=(ViewMode in [vmViewMode,vmModeling]);
  MModelingTime           .Enabled:=MModelingTree.Enabled;
  MModelingShowComment    .Enabled:=MModelingTree.Enabled;
  MModelingCompileInformation.Enabled:=MModelingTree.Enabled;
  MModelingFreeLibraries  .Enabled:=not MModelingTree.Enabled;

  MModelingLoadDesktop    .Enabled:=MModelingTree.Enabled;
  MModelingSaveDesktop    .Enabled:=MModelingTree.Enabled;

  ButtonModelTree         .Enabled:=(ViewMode<>vmEdit);
  ButtonTimeNavigator     .Enabled:=(ViewMode<>vmEdit);
  ButtonTopScheme         .Enabled:=(ViewMode<>vmEdit);
//  BarModelingView.AutoSize:=not BarModelingView.AutoSize;

  SendAppMessage(cmModeChange,0);
End;

Function IsFormActive(F : TForm) : boolean;
Begin
  if Not Assigned(F) then Result:=False
    else Result:=F.Active;
End;

procedure TMainForm.MModelingRunClick(Sender: TObject);
begin
  if Sender<>nil then
    begin
      Options.LoadWInterDesktop := True;
      Options.LoadDesktop := True;
    end;
  {$IFNDEF NoModeling}
  if ViewMode<>vmEdit then Run('','','')
  {$IFNDEF NoEditor}
    else
  if IsFormActive(DeviceEditor) then DeviceEditor.ButtonRunClick(Sender)
  {$ENDIF}
    else
  if IsFormActive(ProjectInspector) then ProjectInspector.MDeviceRunClick(Sender)
  {$IFNDEF NoEditor}
    else
  if Assigned(DeviceEditor)
  then DeviceEditor.ButtonRunClick(Sender)
  {$ENDIF}
    else
  if Assigned(ProjectInspector) then ProjectInspector.MDeviceRunClick(Sender);
  {$ENDIF}
end;

procedure TMainForm.WMHotKey(var Msg: TWMHotKey);
var
  I : integer;
begin
  if (Msg.Hotkey = HotKeyId1)    then I:=  1;
  if (Msg.Hotkey = HotKeyId2)    then I:= -1;
  if IsFormActive(DeviceEditor)  then DeviceEditor.ReSize(I);
  if IsFormActive(DebugForm)     then DebugForm.ReSize(I);
  if IsFormActive(MessageWindow) then MessageWindow.ReSize(I);
end;

procedure TMainForm.MRunWithOptionsClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  Options.LoadWInterDesktop := True;
  Options.LoadDesktop := True;
  if Not Options.ShowStartupOptions then
    if Not EditOptionsComplete then Exit;
  MModelingRunClick(nil);
  {$ENDIF}
end;

procedure TMainForm.MModelingCheckClick(Sender: TObject);
begin
  Options.LoadWInterDesktop:=True;
  Options.LoadDesktop := True;
  {$IFNDEF NoModeling}
  if ViewMode<>vmEdit then Exit
  {$IFNDEF NoEditor}
    else
  if IsFormActive(DeviceEditor) then DeviceEditor.ButtonCheckClick(Sender)
  {$ENDIF}
    else
  if IsFormActive(ProjectInspector) then ProjectInspector.MDeviceCheckClick(Sender)
  {$IFNDEF NoEditor}
    else
  if Assigned(DeviceEditor) then DeviceEditor.ButtonCheckClick(Sender)
  {$ENDIF}
    else
  if Assigned(ProjectInspector) then ProjectInspector.MDeviceCheckClick(Sender);
  {$ENDIF}
end;

procedure TMainForm.MModelingTraceClick(Sender: TObject);
begin
  if Sender<>nil then
    begin
      Options.LoadWInterDesktop:=True;
      Options.LoadDesktop := True;
    end;
  {$IFNDEF NoModeling}
  if ViewMode<>vmEdit then Trace('','','')
  {$IFNDEF NoEditor}
    else
  if IsFormActive(DeviceEditor) then DeviceEditor.ButtonTraceClick(Sender)
  {$ENDIF}
    else
  if IsFormActive(ProjectInspector) then ProjectInspector.MDeviceTraceClick(Sender)
  {$IFNDEF NoEditor}
    else
  if IsFormActive(DeviceEditor) then DeviceEditor.ButtonTraceClick(Sender)
  {$ENDIF}
    else
  if IsFormActive(ProjectInspector) then ProjectInspector.MDeviceTraceClick(Sender);
  {$ENDIF}
end;

procedure TMainForm.MResetClick(Sender: TObject);
begin
  if Modified then
    Case MessageDlg(Ph(phmfWasModifiedSave),mtConfirmation,mbYesNoCancel,0) of
      mrYes :
        Begin
          ButtonSaveAllClick(Sender);
          if Modified then Exit;
        End;
      mrNo  :
        Begin
          ButtonSaveAll.Enabled:=False;
          SendAppMessage(cmChangeNone,0);
        End;
      else Exit;
    End;
  ModelingReset;
  Application.ProcessMessages;
  if Options.WizardMode then
    case MessageDlg(Ph(phqSelectAnotherDevice), mtInformation, [mbYes, mbNo, mbCancel], 0) of
      mrYes : ChooseDeviceForRun;
      mrNo : MFileOpenDesktopWithWizardClick(nil);
    end;
end;

procedure TMainForm.ButtonLoadDesktopClick(Sender: TObject);
Var
  FileName : string;
  R   : TCloseAction;
begin
//  R:=caFree; FormClose(Self,R); if R<>caFree then Exit;
//  if SendAppMessage(cmCloseAll,0)>0 then Exit;
  Options.WizardMode := False;
  if Sender<>nil then
    begin
      if Not ChooseFile(Ph(phmfDesktop),Ph(phDesktopFileExtension),EnvironmentExt,FileName,True) then Exit;
      R:=caFree; FormClose(Self,R); if R<>caFree then Exit;
      if SendAppMessage(cmCloseAll,0)<>0 then Exit;
    end;
  ProjectInspector.Clear;
  LoadGlobalDesktop(FileName);
end;

Procedure TMainForm.LoadGlobalDesktop(FileName : string);
Var
  DSK : TSectionStrings;
  f : boolean;
Begin
  if not FileExists(FileName) then Exit;
  f := Options.WizardMode;
  try
    Options.WizardMode := False;
    if ViewMode <> vmEdit then
      ButtonReset.Click;
  finally
    Options.WizardMode := f;
  end;

  if ViewMode <> vmEdit then exit;

  if SendAppMessage(cmCloseAll, 0) <> 0 then exit;

  AddStateFile(FileName);
  MainForm.DskName:=FileName;
  WorkPath:=ExtractFilePath(FileName);
  SetCurrentDir(WorkPath);
  DSK:=TSectionStrings.CreateFromFile(FileName);
  try
    SendAppMessage(cmLoadDesktop,Integer(DSK));
  finally
    DSK.Free;
  End;
  ShowWindow(ProjectInspector);

  Application.ProcessMessages;
  ChooseDeviceForRun;
End;

Procedure TMainForm.ModelingRun  (ProjectName,FileName,Name : string);
Begin
  {$IFNDEF NoModeling}
  if Modified then
    if FAutoSave then ButtonSaveAllClick(Self)
    else
      Case MyMessageDlg(Ph(phmfProjectsWasModifiedSave),mtConfirmation,[mbYes, mbCancel],0) of
        mrYes : ButtonSaveAllClick(Self);
        else Exit;
      End;
  if Not Modified then
    begin
      if Options.ShowStartupOptions then
        if Not EditOptionsComplete then Exit;
      Run(ProjectName,FileName,Name);
    end;
  {$ENDIF}
End;

Procedure TMainForm.ModelingTrace(ProjectName,FileName,Name : string);
Begin
  {$IFNDEF NoModeling}
  if Modified then
    if FAutoSave then ButtonSaveAllClick(Self)
    else
      Case MyMessageDlg(Ph(phmfProjectsWasModifiedSave),mtConfirmation,[mbYes,mbCancel],0) of
        mrYes : ButtonSaveAllClick(Self);
        else Exit;
      End;
  if Not Modified then Trace(ProjectName,FileName,Name);
  {$ENDIF}
End;

Procedure TMainForm.ModelingCheck(ProjectName,FileName,Name : string);
Begin
  {$IFNDEF NoChecking}
  if Modified then
    if FAutoSave then ButtonSaveAllClick(Self)
    else
      Case MyMessageDlg(Ph(phmfProjectsWasModifiedSave),mtConfirmation,[mbYes,mbCancel],0) of
        mrYes : ButtonSaveAllClick(Self);
        else Exit;
      End;
  if Not Modified then Check(ProjectName,FileName,Name);
  {$ENDIF}
End;

Procedure TMainForm.ModelingReset;
Begin
  if SendAppMessage(cmSaveAll_Editor,0)<>0 then Exit;
  {$IFNDEF NoModeling}
  Shadow.ResetModeling;
  {$ENDIF}
End;

Var
  Scheme      : TScheme;
  MessageView : TMessageView;

Procedure DrawScheme(Image : TImageWithScroll; Palette : TPalette);
Var
  B : TRect;
Begin
  B:=Scheme.Bounds;
  B.Left:=B.Right-B.Left;
  B.Top :=B.Bottom-B.Top;
  if Image.Width<B.Left then
    Begin Image.Width:=B.Left; Image.Picture:=nil; End;
  if Image.Height<B.Top then
    Begin Image.Height:=B.Top; Image.Picture:=nil; End;
  With Image.Canvas do
    Begin
      Pen  .Color:=Palette[clSpace].Color;
      Brush.Color:=Palette[clSpace].Color;
      FillRect(ClipRect);
    End;
  Scheme.Draw(Image,Palette);
  Scheme.DrawValue(Image,Palette);
  Image.Update;
  MessageView.Draw(Image,Palette);
End;

Function  GetDefaultPalette : TPalette;
Var
  S : string;
Begin
  S:='Times New Roman';
  Result:=TPalette.Create;
  try
    With Result do
      Begin
        NewColor(clSpace            ,TPaletteItem.CreateLine (Ph(phclFill             ),clSilver));
        NewColor(clCorpusFill       ,TPaletteItem.CreateLine (Ph(phclCorpusFill       ),clSilver));
        NewColor(clCorpusDisable    ,TPaletteItem.CreateLine (Ph(phclCorpusDisable    ),clGray));
        NewColor(clCorpusNotScheme  ,TPaletteItem.CreateLine (Ph(phclCorpusNotScheme  ),clTeal));
        NewColor(clCorpusFrame      ,TPaletteItem.CreateShape(Ph(phclCorpusFrame      ),clWhite,clGray));
        NewColor(clCorpusDrag       ,TPaletteItem.CreateLine (Ph(phclCorpusDrag       ),clRed  ));
        NewColor(clContactFrame     ,TPaletteItem.CreateLine (Ph(phclContactFrame     ),clWhite));
        NewColor(clContactText      ,TPaletteItem.CreateText (Ph(phclContactText      ),clBlack,8,S,[]));
        NewColor(clContactDimension ,TPaletteItem.CreateText (Ph(phclContactDimension ),clBlack,7,S,[]));
        NewColor(clContactValue     ,TPaletteItem.CreateText (Ph(phclContactValue     ),clRed  ,8,S,[]));
        NewColor(clContactSelect    ,TPaletteItem.CreateLine (Ph(phclContactSelect    ),clBlue  ));
        NewColor(clIOFill           ,TPaletteItem.CreateLine (Ph(phclIOFill           ),clSilver));
        NewColor(clIOFrame          ,TPaletteItem.CreateShape(Ph(phclIOFrame          ),clWhite,clGray));
        NewColor(clIOText           ,TPaletteItem.CreateText (Ph(phclIOText           ),clBlack,8,S,[]));
        NewColor(clIODimension      ,TPaletteItem.CreateText (Ph(phclIODimension      ),clBlack,7,S,[]));
        NewColor(clIOValue          ,TPaletteItem.CreateText (Ph(phclIOValue          ),clRed  ,8,S,[]));
        NewColor(clIODrag           ,TPaletteItem.CreateLine (Ph(phclIODrag           ),clRed  ));
        NewColor(clIOSelect         ,TPaletteItem.CreateLine (Ph(phclIOSelect         ),clBlue  ));
        NewColor(clPoint            ,TPaletteItem.CreateShape(Ph(phclPoint            ),clGray,clWhite));
        NewColor(clLine             ,TPaletteItem.CreateLine (Ph(phclLine             ),clWhite));
        NewColor(clLineFrame        ,TPaletteItem.CreateShape(Ph(phclLineFrame        ),clSilver,clGray));
        NewColor(clBus              ,TPaletteItem.CreateLine (Ph(phclBus              ),clWhite));
        NewColor(clBusFrame         ,TPaletteItem.CreateShape(Ph(phclBusFrame         ),clSilver,clGray));
        NewColor(clLineName         ,TPaletteItem.CreateText (Ph(phclLineName         ),clBlack,8,S,[]));

        NewColor(clMessageFrame    ,TPaletteItem.CreateShape(Ph(phclMessageFrame    ),clBlack,clYellow));
        NewColor(clMessageText     ,TPaletteItem.CreateText (Ph(phclMessageText     ),clBlack,8,S,[]));

        NewColor(clCorpusNotHaveDescribe,TPaletteItem.CreateLine (Ph(phclCorpusNotHaveDescribe),clBlue));
        NewColor(clContactNotConnect    ,TPaletteItem.CreateLine (Ph(phclContactNotConnect  ),clBlue));

        NewColor(clSignal0         ,TPaletteItem.CreateLine (Ph(phclSignal0         ),clGreen));
        NewColor(clSignal1         ,TPaletteItem.CreateLine (Ph(phclSignal1         ),clBlue ));
        NewColor(clSignalZ         ,TPaletteItem.CreateLine (Ph(phclSignalZ         ),clBlack));
        NewColor(clSignalFail      ,TPaletteItem.CreateLine (Ph(phclSignalFail      ),clRed  ));
        NewColor(clDiagramValue    ,TPaletteItem.CreateText (Ph(phclDiagramValue    ),clBlack,8,S,[fsBold]));
{
        NewColor(clSpace            ,TPaletteItem.CreateLine (Ph(phclFill             ),clWhite));
        NewColor(clCorpusFill       ,TPaletteItem.CreateLine (Ph(phclCorpusFill       ),clGray));
        NewColor(clCorpusFrame      ,TPaletteItem.CreateShape(Ph(phclCorpusFrame      ),clBlack,clBlack));
        NewColor(clCorpusDrag       ,TPaletteItem.CreateLine (Ph(phclCorpusDrag       ),clRed  ));
        NewColor(clContactFrame     ,TPaletteItem.CreateLine (Ph(phclContactFrame     ),clBlack));
        NewColor(clContactText      ,TPaletteItem.CreateText (Ph(phclContactText      ),clBlack,8,S,[]));
        NewColor(clContactDimension ,TPaletteItem.CreateText (Ph(phclContactDimension ),clBlack,6,S,[]));
        NewColor(clContactValue     ,TPaletteItem.CreateText (Ph(phclContactValue     ),clRed  ,8,S,[]));
        NewColor(clContactSelect    ,TPaletteItem.CreateLine (Ph(phclContactSelect    ),clBlue  ));
        NewColor(clIOFill           ,TPaletteItem.CreateLine (Ph(phclIOFill           ),clGray));
        NewColor(clIOFrame          ,TPaletteItem.CreateShape(Ph(phclIOFrame          ),clBlack,clBlack));
        NewColor(clIOText           ,TPaletteItem.CreateText (Ph(phclIOText           ),clBlack,8,S,[]));
        NewColor(clIODimension      ,TPaletteItem.CreateText (Ph(phclIODimension      ),clBlack,6,S,[]));
        NewColor(clIOValue          ,TPaletteItem.CreateText (Ph(phclIOValue          ),clRed  ,8,S,[]));
        NewColor(clIODrag           ,TPaletteItem.CreateLine (Ph(phclIODrag           ),clRed  ));
        NewColor(clIOSelect         ,TPaletteItem.CreateLine (Ph(phclIOSelect         ),clBlue  ));
        NewColor(clPoint            ,TPaletteItem.CreateShape(Ph(phclPoint            ),clBlue ,clBlue));
        NewColor(clLine             ,TPaletteItem.CreateLine (Ph(phclLine             ),clBlue ));
        NewColor(clLineFrame        ,TPaletteItem.CreateShape(Ph(phclLineFrame        ),clWhite,clWhite));
        NewColor(clBus              ,TPaletteItem.CreateLine (Ph(phclBus              ),clBlue ));
        NewColor(clBusFrame         ,TPaletteItem.CreateShape(Ph(phclBusFrame         ),clWhite,clWhite));
        NewColor(clLineName         ,TPaletteItem.CreateText (Ph(phclLineName         ),clBlue ,8,S,[]));

        NewColor(clMessageFrame    ,TPaletteItem.CreateShape(Ph(phclMessageFrame    ),clBlack,clWhite));
        NewColor(clMessageText     ,TPaletteItem.CreateText (Ph(phclMessageText     ),clBlue ,8,S,[]));

        NewColor(clCorpusNotHaveDescribe,TPaletteItem.CreateLine (Ph(phclCorpusNotHaveDescribe),clBlue));
        NewColor(clContactNotConnect    ,TPaletteItem.CreateLine (Ph(phclContactNotConnect  ),clBlue));

        NewColor(clSignal0         ,TPaletteItem.CreateLine (Ph(phclSignal0         ),clGreen));
        NewColor(clSignal1         ,TPaletteItem.CreateLine (Ph(phclSignal1         ),clBlue ));
        NewColor(clSignalZ         ,TPaletteItem.CreateLine (Ph(phclSignalZ         ),clBlack));
        NewColor(clSignalFail      ,TPaletteItem.CreateLine (Ph(phclSignalFail      ),clRed  ));
        NewColor(clDiagramValue    ,TPaletteItem.CreateText (Ph(phclDiagramValue    ),clBlack,8,S,[fsBold]));
}
      End;
  except
    Result.Free; raise;
  End;
End;

Procedure TMainForm.RenamePalette(Dst,Src : TPalette);
Var I : integer;
Begin
  For I:=0 to Dst.Count-1 do Src[I].Name:=Dst[I].Name;
End;

procedure CopyPalette(Src,Dst : TPalette);
var I : integer;
begin
  for I:=0 to Src.Count-1 do
    if Assigned(Src[I]) then
      if not Assigned(Dst[I]) then Dst[I]:=Src[I].CopyTo
        else Dst[I].Name:=Src[I].Name;
end;

procedure TMainForm.MViewColorsEditorClick(Sender: TObject);
begin
  {$IFNDEF NoColor}
  MessageView:=nil;
  Scheme:=nil;
  try
    Scheme:=TScheme.Create_;
    Scheme.FileName:='Scheme';
    Scheme.AddCorpusTo(60,70,TCorpus.Create_,True);
    With Scheme.Corpus[0] do
      Begin
        Bounds:=DefaultDeviceSize;
        MoveTo(Step,0,False);
        Contact[CountContact]:=
          TContact.Create('I',drLeft,1,ctDOT,mtIN,1,Scheme.Corpus[0]);
        Contact[CountContact]:=
          TContact.Create('O',drRight,1,ctBus,mtOut,2,Scheme.Corpus[0]);
      End;
    Scheme.FContact.Add(TIOContact.Create('IN' ,Rect(15,18,63,18+Step),ctDOT,mtOut, 1,Scheme));
    Scheme.FContact.Add(TIOContact.Create('OUT',Rect(143,144,195,144+Step),ctBus,mtIn , 3,Scheme));
    Scheme.FullDraw:=True;
    With TNet(Scheme.Net) do
      Begin
        SetLine(Rect( 70, 20,170, 20),ltLine,'','A');
        SetLine(Rect(100, 20,100, 40),ltLine,'','');
        SetLine(Rect( 20, 40,100, 40),ltLine,'','');
        SetLine(Rect( 20, 40, 20, 80),ltLine,'','');
        SetLine(Rect( 20, 80, 60, 80),ltLine,'','');
        SetLine(Rect(130, 80,170, 80),ltBus ,'','B');

        SetLine(Rect(170, 20,170,130),ltBus ,'','');
        SetLine(Rect( 80,130,170,130),ltBus ,'','');
        SetLine(Rect( 80,130, 80,150),ltBus ,'','');
        SetLine(Rect( 80,150,130,150),ltBus ,'A,B','');
      End;
    MessageView:=TMessageView.Create(Ph(phclMessageText),Point(110,40));
    With TColorEditorForm.Create_(Palette,DrawScheme,GetDefaultPalette) do
      Begin
        CopyPalette(Palette,FPalette);
        Palette.Free; Palette:=FPalette; FPalette:=nil;
        Release;
        SendAppMessage(cmReDraw,0);
      End;
  finally
    Scheme.Free; MessageView.Free;
  End;
  FModified:=True; Modified:=True;
  {$ENDIF}
end;

procedure TMainForm.MFileNewProjectClick(Sender: TObject);
Var FileName : string;
begin
  if ChooseFile(Ph(phmfAddProject),Ph(phProjectFileExtension),ProjectExt,FileName,True) then
    Begin
      if ExistFile(FileName) then
        if MessageDlg(Format(Ph(phFileExists),[FileName]),mtWarning,
          mbYesNoCancel,0)<>mrYes then Exit;
      CreateProject(FileName);
      LoadProject(FileName);
    End;
end;

Procedure TMainForm.SavePalette(FileName : string);
{$IFNDEF NoColor}
Var S : TNStream;
{$ENDIF}
Begin
  {$IFNDEF NoColor}
  try
    if ReadOnlyFile(FileName,False) then exit;
    S:=TNStream.Create(FileName,fmCreate);
    try
      Palette.Store(S,sgPalette);
    finally
      FreeAndNil(S);
    end;
  except
    on E : Exception do
      if not AdmitException(E) then Abort;
  end;
  {$ENDIF}
End;

Procedure TMainForm.LoadPalette(FileName : string);
{$IFNDEF NoColor}
Var
  S : TNStream;
  P,P2 : TPalette;
{$ENDIF}
Begin
  {$IFNDEF NoColor}
  S:=TNStream.Create(FileName,fmOpenRead+fmShareDenyWrite);
  try
    P := TPalette.Load(S,sgPalette);
    try
      CopyPalette(Palette,P);
      P2:=Palette; Palette:=P; P:=P2;
    finally
      P.Free;
    End;
  finally
    S.Free;
  End;
  {$ENDIF}
End;

Procedure TMainForm.SaveDesktop(DSK : TSectionStrings);
Begin
  DSK.WriteSection(secComments,DskComments);

  EnumeratesTypes.Store(DSK);

  DSK.Clear;
  FormSaveDesktop(Self,DSK);
  PanelSaveDesktop(PanelModeling,DSK);
  PanelSaveDesktop(PanelGlobal,DSK);
  PanelSaveDesktop(PanelModelingInfo,DSK);
  PanelSaveDesktop(BarModelingView,DSK);
//  DSK.WriteString ('Language',LNGName);
//  DSK.WriteBoolean('TextWordWarp'      ,AnnotateForm.Editor.WordWrap);
  DSK.WriteSection(secMainWindow,nil);

  DSK.Clear;
  DSK.WriteString ('OutputDir',Options.VHDLOutputDir);
  DSK.WriteInteger('VHDLOptions',VHDLOptions);
  DSK.WriteInteger('VHDLSystem',VHDLType);
  DSK.WriteBoolean('VHDLShowText',flVHDLShowVHDLText);
  DSK.WriteInteger('VHDLTestType',Integer(flVHDLTestFileType));
  DSK.WriteInteger('VHDLVECType',Integer(flVHDLVECType));

  DSK.WriteSection(secVHDLOptions,nil);

  DSK.Clear;
  DSK.WriteBoolean('Question'            ,FAddCorpusQuest      );
  DSK.WriteBoolean('CopyCorpus'          ,FAddCorpusCopy       );
  DSK.WriteBoolean('AutoSave'            ,FAutoSave            );
  DSK.WriteBoolean('AutoSetContactName'  ,FAutoSetContactName  );
  DSK.WriteBoolean('FixedCorpusText'     ,FFixedCorpusText     );
  DSK.WriteColor  ('FixedCorpusTextColor',FFixedCorpusTextColor);
  DSK.WriteBoolean('EditorShowButtons'   ,FEditorShowButtons   );
  DSK.WriteSection(secDeviceEditor,nil);

  DSK.Clear;
  DSK.WriteInteger('DragCursor',DebugDragCursor);
  DSK.WriteSection(secDebugWindow,nil);

  {$IFNDEF NoColor}
  if DSKName<>'' then
    try SavePalette(SetExt(DSKName,PaletteExt));
    except on E : Exception do Application.HandleException(E); End;
  {$ENDIF}

  TEnvOptions.SaveDesktop(DSK);
End;

{$IFDEF EKey}
procedure TMainForm.LoadDesktop(DSK : TSectionStrings);
var Ptr : pointer;
begin
  try
    if not RollExt(@TMainForm.LoadDesktop_,@TMainForm.MFileSaveDesktopClick,8,2,2,@Ptr) then
      raise Exception.Create('EKey not plugged/correct or port not valid');
    LoadDesktop_(DSK);
  finally
    if Ptr<>nil then
      RollBack(@TMainForm.LoadDesktop_,@TMainForm.MFileSaveDesktopClick,Ptr);
  end;
end;
{$ENDIF}

Procedure TMainForm.{$IFDEF EKey}LoadDesktop_{$ELSE}LoadDesktop{$ENDIF}(DSK : TSectionStrings);
Begin
  DSK.ReadSection(secComments,DskComments);
  InitEnumeratesTypes;
  EnumeratesTypes.Load(DSK);
  if EnumeratesTypesForm <> nil then
    EnumeratesTypesForm.Rebuild;

  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  DSK.ReadSection(secMainWindow,nil);
  FormLoadDesktop(Self,DSK);
  PanelLoadDesktop(PanelModeling,DSK);
  PanelLoadDesktop(PanelGlobal,DSK);
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  PanelLoadDesktop(PanelModelingInfo,DSK);
  PanelLoadDesktop(BarModelingView,DSK);
  ClientHeight:=CoolBar.Height;

  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  {$IFNDEF NoFilter}
  try
    Filters.SetFileName(ChangeFileExt(DSKName,FilterExt));
  except
    on E : Exception do Application.HandleException(E);
  End;
  {$ENDIF}
//  LNGName:=CStrToStr(DSK.ReadString('Language',''));
  ReloadPhrase;
//  AnnotateForm.Editor.WordWrap:=DSK.ReadBoolean('TextWordWarp',AnnotateForm.Editor.WordWrap);
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}

  DSK.ReadSection(secVHDLOptions,nil);
  Options.VHDLOutputDir:=DSK.ReadString ('OutputDir','');
  VHDLOptions    :=DSK.ReadInteger('VHDLOptions',VHDLOptions);
  VHDLType       :=DSK.ReadInteger('VHDLSystem',VHDLType);
  flVHDLVECType  :=TVHDLVECType(DSK.ReadInteger('VHDLVECType',Integer(flVHDLVECType)));
  flVHDLShowVHDLText:=DSK.ReadBoolean('VHDLShowText',flVHDLShowVHDLText);

  flVHDLTestFileType:=TVHDLTestType(DSK.ReadInteger('VHDLTestType',Integer(flVHDLTestFileType)));

  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  DSK.ReadSection(secDeviceEditor,nil);
  FAddCorpusQuest      :=DSK.ReadBool ('Question'            ,FAddCorpusQuest      );
  FAddCorpusCopy       :=DSK.ReadBool ('CopyCorpus'          ,FAddCorpusCopy       );
  FAutoSave            :=DSK.ReadBool ('AutoSave'            ,False                );
  FAutoSetContactName  :=DSK.ReadBool ('AutoSetContactName'  ,FAutoSetContactName  );
  FFixedCorpusText     :=DSK.ReadBool ('FixedCorpusText'     ,FFixedCorpusText     );
  FFixedCorpusTextColor:=DSK.ReadColor('FixedCorpusTextColor',FFixedCorpusTextColor);
  FEditorShowButtons   :=DSK.ReadBool ('EditorShowButtons'   ,FEditorShowButtons   );

  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  DSK.ReadSection(secDebugWindow,nil);
  DebugDragCursor:=DSK.ReadInteger('DragCursor',DebugDragCursor);

  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  {$IFNDEF NoColor}
  try LoadPalette(SetExt(DSKName,PaletteExt));
  except End;
  {$ENDIF}

  TEnvOptions.LoadDesktop(DSK);
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
end;

procedure TMainForm.MFileSaveDesktopClick(Sender: TObject);
begin
  SaveGlobalDesktop;
  SaveReopenMenu;
end;

procedure TMainForm.MFileSaveDesktopAsClick(Sender: TObject);
Var
  FileName : string;
begin
  if Not ChooseFile(Ph(phmfDesktop),Ph(phDesktopFileExtension),EnvironmentExt,FileName,False) then Exit;
  AddStateFile(DskName);
  DskName:=FileName;
  WorkPath:=ExtractFilePath(FileName);
  SaveGlobalDesktop;
  SaveReopenMenu;
end;

function TMainForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  StartHelp(Self);
  Result:=True;
end;

procedure TMainForm.MToolsEnvironmentOptionsClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  ShowEnvOptionsForm;
  {$ENDIF}
end;

procedure TMainForm.MToolsCorpusWizardClick(Sender: TObject);
begin
  {$IFNDEF NoCorpusWizard}
  With TMasterCorpusForm.Create(nil) do
    try Run;
    finally Release;
    end;
  {$ENDIF}
end;

procedure TMainForm.MStopClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if StopModelingWInter<>s_Ok then exit;
  {$ENDIF}
  {$ENDIF}
  Shadow.StopModeling;
  {$ENDIF}
end;

Procedure TMainForm.ReloadPhrase;
Begin
  if Length(LNGName)>0 then
    try LoadLanguage(ProgramPath+'BIN\'+LNGName+'.LNG',LanguageSignature);
    except End;
  if Not IsLanguageLoaded then
    Begin
      LNGName:='ENGLISH';
      LoadLanguage(ProgramPath+'BIN\'+LNGName+'.LNG',LanguageSignature);
    End;
  SendAppMessage(cmReloadPhrase,0);
End;

procedure TMainForm.MToolsLanguageSelect(Sender: TObject);
begin
  LNGName:=CStrToStr(TMenuItem(Sender).Caption);
  ReloadPhrase;
end;

procedure TMainForm.MHelpContentClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Default.htm');
end;

procedure TMainForm.MHelpIntroductionClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Intro\Default.htm');
end;

procedure TMainForm.MHelpWindowsListClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Default.htm#Windows');
end;

procedure TMainForm.MHelpTechClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Manual\Book.htm');
end;

procedure TMainForm.MHelpModelingClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Modeling\Default.htm');
end;

procedure TMainForm.MHelpTechVHDLClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Manual\BookVHDL.htm');
end;

procedure TMainForm.MToolsTextImportClick(Sender: TObject);
begin
  ShowTextImportWizard;
end;

procedure TMainForm.MInformationClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  ShowInfoWindow;
  {$ENDIF}
end;

procedure TMainForm.TimerMailTimer(Sender: TObject);
{$IFDEF MailConnect}
Var
  Data : RMailMessage;
  S    : string;
{$ENDIF}
begin
  {$IFDEF MailConnect}
  if Not Assigned(MailConnect) then
    Begin TimerMail.Enabled:=False; Exit; End;
  try
    if MailConnect.Read(Data,SizeOf(Data)) then
      Begin
        S:=Data.DestName;
        Data.DestName:=ComputerName;
        Case Data.Command of
          mcInfo :
            try
              SendMailMessage(S,Data.Theme,Data,SizeOf(Data));
              SendMailMessage('MATH_SERVER',Data.Theme,Data,SizeOf(Data));
              SendMailMessage('MAIN_SERVER',Data.Theme,Data,SizeOf(Data));
              SendMailMessage('PHIS_SERVER',Data.Theme,Data,SizeOf(Data));
            except End;
          mcMessage : MessageDlg(Data.Message,mtConfirmation,[mbOk],0);
          mcExit : Application.Terminate;
        End;
      End;
  except
    TimerMail.Enabled:=False;
  End;
  {$ENDIF}
end;

procedure TMainForm.TimerCheckTimer(Sender: TObject);
{$IFDEF GSU}
Var S : string;
{$ENDIF}
begin
  {$IFDEF GSU}
  try
    TFileStream.Create('\\math_server\apps\sprl\HLCCAD\BIN\drawbus.cur',fmOpenRead).Free;
  except
    Application.Terminate;
  End;
  try
    TFileStream.Create('\\math_server\apps\sprl\HLCCAD\BIN\device.cur',fmOpenRead).Free;
  except
    if TimerCheck.Interval=20000 then
      S:='Пожалуйста, сохраните данные и выгрузите систему.'
    else
      begin
        S:='Через 2 минуты будет произведено обновление системы. Пожалуйста, сохраните данные и выгрузите систему.';
        TimerCheck.Interval:=20000;
      end;
    raise Exception.Create(S);
  End;
  {$ENDIF}
end;

procedure TMainForm.MViewWindowsListClick(Sender: TObject);
begin
  TFormWindows.Create_.Release;
end;

procedure TMainForm.MViewFiltersEditorClick(Sender: TObject);
begin
  {$IFNDEF NoFilter}
  EditFilters;
  {$ENDIF}
end;

procedure TMainForm.MViewCPUsClick(Sender: TObject);
begin
  ShowWindow(FormCPU);
end;

procedure TMainForm.MHelpWhatsnewClick(Sender: TObject);
begin
  StartHelp(ProgramPath+HelpPath+'Intro\WhatsNew.htm');
end;

procedure TMainForm.TimerSystemTimer(Sender: TObject);
begin
  if NeedTerminate then Application.Terminate;
  if not IsLanguageLoaded then
    begin
      TimerSystem.Enabled := False;
      raise Exception.Create('Invalid language files');
    end;
end;

procedure TMainForm.MChangeCPUClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).ChangeCPU;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MSetAsSPClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFNDEF NoValue}
  {$IFDEF WithWinter}
  ValueAsSP:=TValue(PopupMenuWinterValue.PopupComponent).Memory;
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MWordSizeClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  With TMemoryInfo(PopupMenuWinterMemory.PopupComponent) do
    WordSize:=InputInteger(WordSize);
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MVariableTypeMemoryClick(Sender: TObject);
{$IFNDEF NewWInter}
{$IFDEF WithWinter}
Var V : TMemoryViewer;
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  Options.EnableWinterWindows:=True;
  With TMemoryInfo(PopupMenuWinterMemory.PopupComponent) do
    Begin
      V:=CreateMemoryViewer(vtMemory);
      V.SetMemory(Corpus,Index);
      V.LoadDesktop(Corpus.ModelingStates,True);
    End;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MDeltaClick(Sender: TObject);
begin
  {$IFDEF WithWinter}
  {$IFNDEF NewWInter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).ChangeDelta;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MPropertiesClick(Sender: TObject);
begin
  {$IFDEF WithWinter}
  {$IFNDEF NewWInter}
  TValuesInfo(PopupMenuWinterValue.PopupComponent).ChangeProperties
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MModelingSaveDesktopClick(Sender: TObject);
Var
  FileName : string;
  SL       : TStringList;
begin
  if Not ChooseFile(Ph(phmfDesktop),Ph(phModelingDesktopFileExtension),ModelingDesktopExt,FileName,False) then Exit;
  SL:=TStringList.Create;
  try
    SL.Text:=SaveModelingDesktop;
    SL.SaveToFile(FileName);
  finally
    SL.Free;
  End;
end;

procedure TMainForm.MModelingLoadDesktopClick(Sender: TObject);
Var
  FileName : string;
  SL       : TStringList;
begin
  if Not ChooseFile(Ph(phmfDesktop),Ph(phModelingDesktopFileExtension),ModelingDesktopExt,FileName,True) then Exit;
  SL:=TStringList.Create;
  try
    SL.LoadFromFile(FileName);
    LoadModelingDesktop(SL.Text);
  finally
    SL.Free;
  End;
end;

procedure TMainForm.MModelingSaveModelingClick(Sender: TObject);
begin
  SaveModeling('D:\1.hmf');
end;

procedure TMainForm.MModelingLoadModelingClick(Sender: TObject);
begin
  LoadModeling('D:\1.hmf');
end;

procedure TMainForm.MTraceClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).TraceExt(TMenuItem(Sender).Tag);
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MForwardClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  With TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent) do FForward:=not FForward;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MRunClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).Run;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MRunToClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).RunTo;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MDizMakeClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).MakeFile;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MSetAsPCClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFNDEF NoValue}
  {$IFDEF WithWinter}
  ValueAsPC:=TValue(PopupMenuWinterValue.PopupComponent).Memory;
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MNewSPClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFNDEF NoValue}
  {$IFDEF WithWinter}
  With TMemoryInfo(PopupMenuWinterStack.PopupComponent) do
    SetPointerValue(ValueAsSP,FSP);
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MPropertyClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).ChangeProperties;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MShowDisasmClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).ShowDisasm;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MToolsBuildTestClick(Sender: TObject);
begin
  TFormTestOptions.Create_.Release;
end;

procedure TMainForm.MModelingFeaturesOfProductionClick(Sender: TObject);
begin
  ShowModelPerformanceInfo;
end;

procedure TMainForm.VHDLcompiler1Click(Sender: TObject);
begin
  {$IFDEF Slava}
  if ViewMode=vmViewMode then
    begin
    end;

//TVHDLAnalyzer.Create;
  TVHDLViewerForm.Create_(TVHCManager.Create('W:\VHDL\Multiplier2x2.VHD'));
//  TVHDLViewerForm.Create_(TVHCManager.Create('D:\0\HLCCAD\BNF\VHDL\Base\std1164.vhd'));
//  TVHCManager.Create('D:\0\HLCCAD\BNF\VHDL\All.vhd').Free;
//  TVHDLViewerForm.Create_(TVHCManager.Create('D:\0\HLCCAD\BNF\VHDL\All.vhd'));
//  TVHDLViewerForm.Create_(TVHCManager.Create('D:\0\HLCCAD\BNF\VHDL\Multiplier4x4.VHD'));
//  VHDLEntityToText(TVHCManager.Create('D:\0\HLCCAD\BNF\VHDL\Multiplier4x4.VHD').Work.GetEntity('AND_bi')).SaveToFile('D:\1.1');
//  TVHDLViewerForm.Create_(TVHCManager.Create('D:\Tester\VHDL\Test_Standard_Devices\CT_1\CT_1.VHD'));
//  VHDLManager.Work.GetEntity('Test_AND_bi');
  {$ENDIF}
end;

procedure TMainForm.MModelingCompileInformationClick(Sender: TObject);
begin
  ShowModelPerformanceInfo;
end;

procedure TMainForm.MViewTileVerticalClick(Sender: TObject);
begin
  TileForm(True);
end;

procedure TMainForm.MViewTileHorizontalClick(Sender: TObject);
begin
  TileForm(False);
end;

procedure TMainForm.MFileAddProjectClick(Sender: TObject);
begin
  ProjectInspector.ButtonAddProjectClick(Sender);
end;

procedure TMainForm.MFileRemoveProjectClick(Sender: TObject);
begin
  ProjectInspector.ButtonRemoveProjectClick(Sender);
end;

procedure TMainForm.MNewPCClick(Sender: TObject);
begin
  {$IFNDEF NewWInter}
  {$IFNDEF NoValue}
  {$IFDEF WithWinter}
  With TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent) do
    SetPointerValue(ValueAsPC,FPC);
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MSrcOpenSchemeClick(Sender: TObject);
{$IFNDEF NewWInter}
{$IFDEF WithWinter}
var
  V : TMemory;
  C : TDLLLinker;
  S : TSchemeModel;
  I : integer;
{$ENDIF}
{$ENDIF}
begin
  {$IFDEF WithWinter}
  {$IFNDEF NewWInter}
  V:=TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).FPC;
  if V=nil then exit;
  C:=V.Corpus;
  if C<>nil then S:=C.Owner else S:=nil;
  if TMenuItem(Sender).Parent.Name<>'' then I:=TMenuItem(Sender).Parent.Tag
    else I:=TMenuItem(Sender).Tag;
  Case I of
    0 : if S<>nil then OpenDebugWindow(S);
    1 : WISupport.OpenWinterValuesWindow(nil,0,C);
    2 : WISupport.OpenWinterBitsWindow  (nil,0,C);
    3 : WISupport.OpenWinterMemoryWindow(nil,0,C,TMenuItem(Sender).Tag,8);
    4 : WISupport.OpenWinterDebugWindow (nil,0,C,TMenuItem(Sender).Tag);
    5 : WISupport.OpenWinterVariablesWindow(nil,0,C,TMenuItem(Sender).Tag);
    6 : WISupport.OpenWinterStackWindow (nil,0,C,TMenuItem(Sender).Tag);
  end;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.PopupMenuWinterDizAsmPopup(Sender: TObject);
{$IFNDEF NewWInter}
{$IFDEF WithWinter}
var
  V : TMemory;
  C : TDLLLinker;
  S : string;
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  MNewPC.Caption:=Ph(phdaNewPC);
  V:=TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).FPC;
  S:=MNewPC.Caption+' (';
  if V<>nil then S:=S+V.Name;
  if V<>ValueAsPC then
   begin
     S:=S+'->';
     if ValueAsPC<>nil then S:=S+ValueAsPC.Name;
   end;
  MNewPC.Caption:=S+')';

  MForward.Checked:=TMemoryInfo(PopupMenuWinterDizAsm.PopupComponent).FForward;

  if V<>nil then C:=V.Corpus else C:=nil;
  InitValueMenuItems(C,MSrcRegs,MSrcBits,MSrcMemory,nil,MSrcDizAsm,MSrcStack,MSrcValues,MSrcOpenSchemeClick);
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MValueOpenschemeClick(Sender: TObject);
{$IFNDEF NewWInter}
{$IFNDEF NoValue}
{$IFNDEF WithWinter}
var
  C : TDLLLinker;
  S : TSchemeModel;
  V : TMemory;
{$ENDIF}
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NewWInter}
  {$IFNDEF NoValue}
  {$IFDEF WithWinter}
  V:=TValue(PopupMenuWinterValue.PopupComponent).Memory;
  if V=nil then exit;
  C:=V.Corpus;
  if C=nil then exit;
  S:=C.Owner;
  if S<>nil then OpenDebugWindow(S);
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MModelingFreeLibrariesClick(Sender: TObject);
begin
  Shadow.FreeLibraries;
end;

procedure TMainForm.MToolsClick(Sender: TObject);
Var
  M,MM  : TMenuItem;
  SR    : TSearchRec;
  Found : integer;
  S     : string;
begin
  try
    // Delete all submenu
    M:=MToolsLanguage;
    While M.Count>0 do M.Items[0].Free;
    // Find all LNG files and create new submenu
    Found:=FindFirst(ProgramPath+'BIN\*.LNG',faAnyFile,SR);
    While Found=0 do
      Begin
        MM:=TMenuItem.Create(MToolsLanguage);
        S:=LowerCase(SetExt(ExtractFileName(SR.Name),''));
        if S<>'' then S[1]:=UpCase(S[1]);
        MM.Caption:=S;
        MM.OnClick:=MToolsLanguageSelect;
        M.Add(MM);
        Found:=FindNext(SR);
      End;
    FindClose(SR);
  except End;
end;

procedure TMainForm.MModelingShowCommentClick(Sender: TObject);
begin
  ShowComment;
end;

procedure TMainForm.MHelpClick(Sender: TObject);
var
  I : integer;
  SR : TSearchRec;
  Path, FileName, s : string;
  MI : TMenuItem;
  CPU : TCPU;
  f : boolean;
begin
  For I:=MHelpDemonstration.Count-1 downto 0 do MHelpDemonstration.Delete(I);
  Path:=ProgramPath+'Help\'+LNGName+'\Demo\';
  if FindFirst(Path+'*',faDirectory,SR)=0 then
  try
    while FindNext(SR) = 0 do
      if ((SR.Attr and faDirectory) = faDirectory) and (Copy(SR.Name,1,1)<>'.') then
        begin
          FileName:=Path+SR.Name+'\DirInfo';
          if FileExists(FileName) then
            begin
              S := FileToStr(FileName,True);
              if S<>'' then
                begin
                  MI:=TMenuItem.Create(MHelpDemonstration);
                  try
                    MI.Caption:=S;
                    MI.Hint:=Path+SR.Name+'\Index.htm';
                    MI.OnClick:=OnDemoClick;
                  except
                    Free; raise;
                  end;
                  MHelpDemonstration.Add(MI);
                end;
            end;
        end;
  finally
    FindClose(SR);
  end;
  MHelpDemonstration.Enabled:=MHelpDemonstration.Count>0;

  For I:=MHelpTeach.Count-1 downto 0 do MHelpTeach.Delete(I);
  Path:=ProgramPath+'Help\'+LNGName+'\Teach\';
  if FindFirst(Path+'*',faDirectory,SR)=0 then
  try
    while FindNext(SR) = 0 do
      if ((SR.Attr and faDirectory) = faDirectory) and (Copy(SR.Name,1,1)<>'.') then
        begin
          FileName:=Path+SR.Name+'\DirInfo';
          if FileExists(FileName) then
            begin
              S:=FileToStr(FileName,True);
              if S<>'' then
                begin
                  MI:=TMenuItem.Create(MHelpDemonstration);
                  try
                    MI.Caption:=S;
                    MI.Hint:=Path+SR.Name+'\';
                    MI.OnClick:=MHelpTeachClick;
                  except
                    Free; raise;
                  end;
                  MHelpTeach.Add(MI);
                end;
            end;
        end;
  finally
    FindClose(SR);
  end;
  MHelpTeach.Enabled:=MHelpTeach.Count>0;

  // Create help items for SAD
  MHelpSAD.Clear;
  for i := 0 to CPUList.Count-1 do
    begin
      CPU := CPUList.List[i];
      s := FullHelpFileName(ExtractFilePath(uSystem.SetRelativePath(ProgramPath,CPU.ModelDLLFile)),'',MainForm.LNGName,F);
      if not f then continue;
      mi := TMenuItem.Create(MHelpSAD);
      MHelpSAD.Add(mi);
      with mi do
        begin
          Caption := CPU.Caption;
          Hint := s;
          OnClick := MHelpSADItem;
        end;
    end;

  MHelpSAD.Enabled := MHelpSAD.Count > 0; 
end;

procedure TMainForm.OnDemoClick(Sender: TObject);
begin
  StartHelp(TMenuItem(Sender).Hint);
end;

Procedure TMainForm.SetNeedTerminate(F : boolean);
begin
  FNeedTerminate:=F;
  TimerSystem.Interval:=500;
end;

procedure TMainForm.LabelTimeMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var P : TTime;
begin
  if ssShift in Shift then
    begin
      LabelTime.Tag:=Integer(not Boolean(LabelTime.Tag));
      MaxTimeChanged(nil,cmMaxTimeChanged,nil,nil,nil);
    end
  else
    begin
      P:=InputTime(Ph(phmeoTimeLimit),Options.TimeLimit);
      if ViewMode<>vmEdit then
        if P<Session.ModelManager.Time then P:=Session.ModelManager.Time;
      Options.TimeLimit:=P;
      if ViewMode<>vmEdit then Session.ModelManager.TimeLimit:=CompToInt64(P);
      Dispatcher.SendMessage(Self,cmMaxTimeChanged,@P,nil,nil);
    end;
end;

procedure TMainForm.MHelpTeachClick(Sender: TObject);
begin
  if TMenuItem(Sender).Hint <> '' then
    StartTeach(TMenuItem(Sender).Hint);
end;

procedure TMainForm.MModelingShowCPUClick(Sender: TObject);
begin
  {$IFDEF IEESD2000}
  {$IFDEF NewWInter}
  ShowCPUDesigner;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MViewScriptEditorClick(Sender: TObject);
begin
  ScriptEditor;
end;

procedure TMainForm.CoolBarBandMove(Sender: TObject; Control: TControl;
  var ARect: TRect);
begin
  ClientHeight:=CoolBar.Height;
end;

procedure TMainForm.ButtonTopSchemeClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  ShowWindow(OpenDebugWindow(Session.Model));
  {$ENDIF} 
end;

procedure TMainForm.MViewTeachClick(Sender: TObject);
begin
  if FormTeach<>nil then
    ShowWindow(FormTeach);
end;

procedure TMainForm.MModelingShowSoftwareClick(Sender: TObject);
begin
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if HLCCADWInter.IsValid then
    HLCCADWInter.WInter.OpenProjects;
  {$ENDIF}
  {$ENDIF}
end;

procedure TMainForm.MModelingTracewithoptionsClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  Options.LoadWInterDesktop:=True;
  Options.LoadDesktop := True;
  if Not Options.ShowStartupOptions then
    if Not EditOptionsComplete then Exit;
  MModelingTraceClick(nil);
  {$ENDIF}
end;

procedure TMainForm.MViewPreviousWindowClick(Sender: TObject);
begin
  PrevForm;
end;

procedure TMainForm.MViewNextwindowClick(Sender: TObject);
begin
  NextForm;
end;

procedure TMainForm.MFileDesktopcommentsClick(Sender: TObject);
begin
//  DskComments.Text := InputMemo(DskComments.Text);
  TFormSectionEditor.Create_(DskComments);
end;

procedure TMainForm.MFileOpenDesktopWithWizardClick(Sender: TObject);
var
  s : string;
begin
  Options.WizardMode := True;
  s := ChooseEnvironment;
  if s = '' then exit;
  LoadGlobalDesktop(s);
end;

procedure TMainForm.MHelpSADItem(Sender : TObject);
begin
  StartHelp(TMenuItem(Sender).Hint);
end;



end.
