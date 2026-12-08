unit UDeviceEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, Spin, Buttons, Menus, ExtCtrls,
  UHelp, UCPU, UFontName, UCLBase, USelectLine, uSectionEditor,
  {$IFNDEF NoUndo}
  UEditHistory,
  {$ENDIF}
  teTextEditor, UInputTime,
  SystemPlus, UExtDesigner, uFormCascade, IntTypesExt,
  UImageWithScroll, uTMySmartTabControl, UDevice, USystem, UCorpus, UScheme, UBaseClass,
  UMessageView,
  {$IFNDEF NoPrint}
  Printers,
  {$ENDIF}
  USections, UDelayEdit, SpinLongEdit, EditDelay, IntTypes,
  EditDelayForm, Mask, {ToolEdit, }uHIComps, OleCtrls, SHDocVw;

const
  { Режим редактора схемы }
  rgNone     = 0;
  rgLine     = 1;
  rgBus      = 2;
  rgErase    = 3;
  rgBlock    = 4;
  rgAutoLine = 5;
  rgText     = 7;
const
  edCorpus   = 0;
  edScheme   = 1;

type
  TDeviceEditorForm = class(TForm)
    NameControl: TMySmartTabControl;
    EditorControl: TPageControl;
    CorpusEditor: TTabSheet;
    SchemeEditor: TTabSheet;
    SImagePanel: TPanel;
    SImage: TImageWithScroll;
    SHScrollBar: TScrollBar;
    SVScrollBar: TScrollBar;
    SchemePopupMenu: TPopupMenu;
    MSchemeParameters: TMenuItem;
    MSchemeTestEditor: TMenuItem;
    N1: TMenuItem;
    MSchemeNewInOut: TMenuItem;
    MSchemeNewDevice: TMenuItem;
    SCorpusPopupMenu: TPopupMenu;
    MDeviceCorpus: TMenuItem;
    MDeviceScheme: TMenuItem;
    MDeviceDelete: TMenuItem;
    IOPopupMenu: TPopupMenu;
    MIOParameters: TMenuItem;
    MIODelete: TMenuItem;
    PrintDialog: TPrintDialog;
    ButtonPanel: TPanel;
    PanelProperty: TPanel;
    CLabelName: TLabel;
    CLabelProject: TLabel;
    CLabelModified: TLabel;
    CLabelContacts: TLabel;
    CLabelComment: TLabel;
    CLabelModifiedStr: TLabel;
    CLabelProjectName: TLabel;
    CButtonUp: TSpeedButton;
    CButtonDown: TSpeedButton;
    ContactList: TListBox;
    CEditName: TEdit;
    CButtonModelType: TButton;
    CImagePanel: TPanel;
    CHScrollBar: TScrollBar;
    CVScrollBar: TScrollBar;
    CorpusPopupMenu: TPopupMenu;
    MCorpusCut: TMenuItem;
    MCorpusCopy: TMenuItem;
    MenuItem1: TMenuItem;
    MCorpusDelete: TMenuItem;
    CEditComment: TMemo;
    MCorpusParameters: TMenuItem;
    N4: TMenuItem;
    ContactListMenu: TPopupMenu;
    MCut: TMenuItem;
    MCopy: TMenuItem;
    MPaste: TMenuItem;
    MDelete: TMenuItem;
    N3: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    MDeviceCut: TMenuItem;
    MDeviceCopy: TMenuItem;
    N8: TMenuItem;
    N9: TMenuItem;
    MIOCut: TMenuItem;
    MIOCopy: TMenuItem;
    N10: TMenuItem;
    MSchemePaste: TMenuItem;
    DeviceEditorMenu: TPopupMenu;
    MClosePage: TMenuItem;
    MSaveEditors: TMenuItem;
    CCorpusMenu: TPopupMenu;
    MCCorpusCopy: TMenuItem;
    CImage: TImageWithScroll;
    MContactParameters: TMenuItem;
    N2: TMenuItem;
    MIOLineName: TMenuItem;
    MCCorpusPaste: TMenuItem;
    BlockPopupMenu: TPopupMenu;
    MBlockCut: TMenuItem;
    MBlockCopy: TMenuItem;
    MBlockN1: TMenuItem;
    MBlockDelete: TMenuItem;
    N5: TMenuItem;
    MCCheckBlockLine: TMenuItem;
    MCorpusCheckBlockLine: TMenuItem;
    N12: TMenuItem;
    LabelDelay_: TLabel;
    MUndo: TMenuItem;
    MRedo: TMenuItem;
    MNone: TMenuItem;
    MLine: TMenuItem;
    MLines: TMenuItem;
    MBus: TMenuItem;
    MBusses: TMenuItem;
    MEraser: TMenuItem;
    MBlock: TMenuItem;
    MElasticline: TMenuItem;
    MDeviceParameters: TMenuItem;
    MDeviceDelay: TMenuItem;
    MDeviceModelType: TMenuItem;
    N13: TMenuItem;
    MSchemeClosePage: TMenuItem;
    N14: TMenuItem;
    MSCorpusClosePage: TMenuItem;
    MIOClosePage: TMenuItem;
    N15: TMenuItem;
    N16: TMenuItem;
    MBlockClosePage: TMenuItem;
    N17: TMenuItem;
    MCorpusClosePage: TMenuItem;
    N18: TMenuItem;
    MContactClosePage: TMenuItem;
    N19: TMenuItem;
    MCCorpusClosePage: TMenuItem;
    MDeviceSourceText: TMenuItem;
    N20: TMenuItem;
    MCCorpusSourceText: TMenuItem;
    EditDelay: TEditDelay;
    PopupAddCorpus: TPopupMenu;
    MAddCorpusCopy: TMenuItem;
    MAddCorpusReference: TMenuItem;
    MAddCorpusCancel: TMenuItem;
    CLabelHelpFile: TLabel;
    MDeviceHelp: TMenuItem;
    MZoom: TMenuItem;
    PanelButtons_: TPanel;
    PanelSSave: TPanel;
    BevelSPrint: TBevel;
    PanelSPrint: TPanel;
    BevelSUndo: TBevel;
    PanelSUndo: TPanel;
    ButtonSaveScheme: TSpeedButton;
    ButtonPrint: TSpeedButton;
    BevelSRegime: TBevel;
    ButtonUndo: TSpeedButton;
    ButtonRedo: TSpeedButton;
    PanelSRegime: TPanel;
    ButtonNone: TSpeedButton;
    ButtonLine: TSpeedButton;
    ButtonLines: TSpeedButton;
    ButtonBus: TSpeedButton;
    ButtonBuses: TSpeedButton;
    ButtonEraser: TSpeedButton;
    ButtonBlock: TSpeedButton;
    ButtonElasticLine: TSpeedButton;
    BevelSModeling: TBevel;
    PanelSModeling: TPanel;
    ButtonRun: TSpeedButton;
    ButtonTrace: TSpeedButton;
    ButtonCheck: TSpeedButton;
    MSchemeCorpus: TMenuItem;
    N21: TMenuItem;
    MBlockSetDelay: TMenuItem;
    Splitter: TSplitter;
    MSchemeSetdelay: TMenuItem;
    N22: TMenuItem;
    MDeviceReference: TMenuItem;
    MBlockReference: TMenuItem;
    MBlockSet: TMenuItem;
    MBlockReset: TMenuItem;
    CButtonParameters: TButton;
    MDeviceParameter: TMenuItem;
    ButtonIO2Contact: TSpeedButton;
    FHidePanelButton: TMenuItem;
    MIORotate: TMenuItem;
    PanelName: TPanel;
    LabelCorpusNames: TLabel;
    CorpusControl: TComboBox;
    PanelButtonSave: TPanel;
    Bevel1: TBevel;
    ButtonSaveCorpus: TSpeedButton;
    Bevel2: TBevel;
    PanelButtonAdd: TPanel;
    ButtonNewContact: TSpeedButton;
    ButtonNewText: TSpeedButton;
    Bevel3: TBevel;
    PanelButtonSpec: TPanel;
    ButtonContact2IO: TSpeedButton;
    MDeviceParametersList: TMenuItem;
    N11: TMenuItem;
    FNewContact: TMenuItem;
    FNewText: TMenuItem;
    Undo2: TMenuItem;
    Redo2: TMenuItem;
    MSchemeSaveAsBitmap: TMenuItem;
    MDeviceDLLModel: TMenuItem;
    MDeviceSchemeModel: TMenuItem;
    MDeviceModelParameters: TMenuItem;
    ButtonStartHelp: TSpeedButton;
    MCorpusExtEditor: TMenuItem;
    MSchemeNewBlackBox: TMenuItem;
    MDeviceBlackBox: TMenuItem;
    Setbusnames1: TMenuItem;
    MCorpusReloadPackage: TMenuItem;
    MCorpusScripts: TMenuItem;
    MDeleteAll: TMenuItem;
    CEditHelpFile: TEditFileName;
    MDeviceFPSLIClinks: TMenuItem;
    ButtonText: TSpeedButton;
    MUp: TMenuItem;
    MDown: TMenuItem;
    MLeft: TMenuItem;
    MRight: TMenuItem;
    MPgUp: TMenuItem;
    MPgDown: TMenuItem;
    MPgLeft: TMenuItem;
    MPgRight: TMenuItem;
    Bevel4: TBevel;
    ButtonGrid: TSpeedButton;
    TimerSRenderer: TTimer;
    TimerCRenderer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure AutoSave();
    procedure NameControlChange(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure CButtonModelTypeClick(Sender: TObject);
    procedure CButtonUpClick(Sender: TObject);
    procedure CButtonDownClick(Sender: TObject);
    procedure ContactListDblClick(Sender: TObject);
    procedure CVScrollBarChange(Sender: TObject);
    procedure ButtonNewContactClick(Sender: TObject);
    procedure ButtonNewTextClick(Sender: TObject);
    procedure CImageStartDrag(Sender: TObject;
      var DragObject: TDragObject);
    procedure CImageDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure CImageMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure CImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure MCorpusDeleteClick(Sender: TObject);
    procedure MCorpusCutClick(Sender: TObject);
    procedure MCorpusCopyClick(Sender: TObject);
    procedure MTextParametersClick(Sender: TObject);
    procedure MTextDeleteClick(Sender: TObject);
    procedure MDeleteClick(Sender: TObject);
    procedure MCutClick(Sender: TObject);
    procedure MCopyClick(Sender: TObject);
    procedure MPasteClick(Sender: TObject);
    procedure SVScrollBarChange(Sender: TObject);
    procedure CorpusEditorEnter(Sender: TObject);
    procedure EditorControlChanging(Sender: TObject;
      var AllowChange: Boolean);
    procedure EditorControlChange(Sender: TObject);
    procedure SImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SImageMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure NameControlChanging(Sender: TObject;
      var AllowChange: Boolean);
    procedure CorpusControlChange(Sender: TObject);
    procedure MSchemeParametersClick(Sender: TObject);
    procedure MSchemeTestEditorClick(Sender: TObject);
    procedure MSchemeNewInOutClick(Sender: TObject);
    procedure MSchemeNewDeviceClick(Sender: TObject);
    procedure MIOParametersClick(Sender: TObject);
    procedure MIODeleteClick(Sender: TObject);
    procedure MDeviceCorpusClick(Sender: TObject);
    procedure MDeviceDeleteClick(Sender: TObject);
    procedure MDeviceSchemeClick(Sender: TObject);
    procedure ButtonSaveSchemeClick(Sender: TObject);
    procedure ButtonSaveCorpusClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure SImageStartDrag(Sender: TObject;
      var DragObject: TDragObject);
    procedure SImageDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure CEditNameChange(Sender: TObject);
    procedure CEditCommentChange(Sender: TObject);
    procedure SImageDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ButtonElasticLineClick(Sender: TObject);
    procedure ButtonBlockClick(Sender: TObject);
    procedure ButtonNoneClick(Sender: TObject);
    procedure ButtonLineClick(Sender: TObject);
    procedure ButtonLinesClick(Sender: TObject);
    procedure ButtonBusClick(Sender: TObject);
    procedure ButtonBusesClick(Sender: TObject);
    procedure ButtonEraserClick(Sender: TObject);
    procedure MClosePageClick(Sender: TObject);
    procedure ButtonRunClick(Sender: TObject);
    procedure ButtonTraceClick(Sender: TObject);
    procedure ButtonCheckClick(Sender: TObject);
    procedure SImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure SImageDblClick(Sender: TObject);
    procedure MNoneClick(Sender: TObject);
    procedure MLineClick(Sender: TObject);
    procedure MBusClick(Sender: TObject);
    procedure MEraserClick(Sender: TObject);
    procedure MElasticlineClick(Sender: TObject);
    procedure MSaveEditorsClick(Sender: TObject);
    procedure MCCorpusCopyClick(Sender: TObject);
    procedure MSchemePasteClick(Sender: TObject);
    procedure MDeviceCutClick(Sender: TObject);
    procedure MDeviceCopyClick(Sender: TObject);
    procedure CImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure CImageDblClick(Sender: TObject);
    procedure ButtonPrintClick(Sender: TObject);
    procedure MIOLineNameClick(Sender: TObject);
    procedure MCCorpusPasteClick(Sender: TObject);
    procedure MBlockCutClick(Sender: TObject);
    procedure MBlockCopyClick(Sender: TObject);
    procedure MBlockDeleteClick(Sender: TObject);
    procedure ButtonContact2IOClick(Sender: TObject);
    procedure MCCheckBlockLineClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ContactListClick(Sender: TObject);
    procedure ContactListKeyPress(Sender: TObject; var Key: Char);
    procedure FormActivate(Sender: TObject);
    procedure ButtonUndoClick(Sender: TObject);
    procedure ButtonRedoClick(Sender: TObject);
    procedure MUndoClick(Sender: TObject);
    procedure MRedoClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure MDeviceDelayClick(Sender: TObject);
    procedure MDeviceSourceTextClick(Sender: TObject);
    procedure SCorpusPopupMenuPopup(Sender: TObject);
    procedure MAddCorpusCopyClick(Sender: TObject);
    procedure MAddCorpusCancelClick(Sender: TObject);
    procedure MDeviceHelpClick(Sender: TObject);
    procedure MZoomClick(Sender: TObject);
    procedure MSchemeCorpusClick(Sender: TObject);
    procedure MBlockSetDelayClick(Sender: TObject);
    procedure MSchemeSetdelayClick(Sender: TObject);
    procedure MDeviceReferenceClick(Sender: TObject);
    procedure MBlockSetClick(Sender: TObject);
    procedure CButtonParametersClick(Sender: TObject);
    procedure MDeviceParameterClick(Sender: TObject);
    procedure ButtonIO2ContactClick(Sender: TObject);
    procedure FHidePanelButtonClick(Sender: TObject);
    procedure MIORotateClick(Sender: TObject);
    procedure CEditCommentDblClick(Sender: TObject);
    procedure MCorpusParameterClick(Sender: TObject);
    procedure CEditHelpFileAfterDialog(Sender: TObject; var Name: String;
      var Action: Boolean);
    procedure FNewContactClick(Sender: TObject);
    procedure FNewTextClick(Sender: TObject);
    procedure MSchemeSaveAsBitmapClick(Sender: TObject);
    procedure MDeviceDLLModelClick(Sender: TObject);
    procedure MDeviceSchemeModelClick(Sender: TObject);
    procedure MDeviceModelParametersClick(Sender: TObject);
    procedure ButtonStartHelpClick(Sender: TObject);
    procedure MCorpusExtEditorClick(Sender: TObject);
    procedure SchemePopupMenuPopup(Sender: TObject);
    procedure MDeviceBlackBoxClick(Sender: TObject);
    procedure CLabelModifiedStrMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure Setbusnames1Click(Sender: TObject);
    procedure MCorpusReloadPackageClick(Sender: TObject);
    procedure MDeleteAllClick(Sender: TObject);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure MDeviceFPSLIClinksClick(Sender: TObject);
    procedure ButtonTextClick(Sender: TObject);
    procedure MKeysClick(Sender: TObject);
    procedure ButtonGridClick(Sender: TObject);
    procedure NameControlBeforeDeleteTab(Sender: TObject;
      TabIndex: Integer; var DoDelete: Boolean);
    procedure TimerSRendererTimer(Sender: TObject);
    procedure TimerCRendererTimer(Sender: TObject);
  private
    { Private declarations }
    Position : TPoint;
    FDevice  : TNList;
    FCorpus  : TCorpus;
    FScheme  : TScheme;
    FSelect  : TBaseClass;
    FPos     : TPoint;
    FShift   : TShiftState;
    FFC      : IFormControl;
    // Для вставки контактов в корпус
    ISide    : byte;
    IY       : integer;

    FZoom : double;
    FStep,FStep2,FStep4 : integer;

    //
    FIsDragging : Boolean;
    FIsMaybeClick : Boolean;
    FStartMousePos : TPoint;
    FStartScrollPos : TPoint;

    FNeedRedrawScheme : Boolean;
    FNeedRedrawCorpus : Boolean;
    //

    BlockRect  : TRect;   // Координаты выд. блока или рис. линий
    OldBlockRect : TRect;
    LineDir    : byte;    // Направление рисуемой линии
    SelectLine : boolean; // Признак рисовании линии

    FOnIdle    : TIdleEvent; // Старый обработчик
    IdleCorpus,IdleIO : integer;

    Function  GetModified : boolean;
    procedure GetCorpusData;
    Function  GetDevice(Index : integer) : TDevice;
    Function  GetADevice : TDevice;
    Function  GetAContact : TContact;
    Procedure InsertDevice(Index : integer; D : TDevice);
    Procedure LoadPhrase;
    Procedure UpdateCorpusEditor;
    Procedure UpdateSchemeEditor;
    Procedure SetContacts;
    Procedure OpenCorpusEditor(Index : integer);

    Function  GetElast : boolean;
    Procedure SetElast(F : boolean);
    procedure SetZoom(Z : double);
    Procedure DrawBlock;
    Procedure DrawLine;
    Function  GetRegime : integer;
    Procedure SetRegime(R : integer);

    Function  GetCMod : boolean;
    Procedure SetCMod(F : boolean);
    Function  GetSMod : boolean;
    Procedure SetSMod(F : boolean);
    Procedure SetFocusedPosition(P : TPoint);

    Procedure ChangeMode;
    procedure MCorpusParameterItemClick(Sender: TObject);
    Procedure CreateBlackBox(Sender : TObject);
    Procedure CallCorpusExtEditor(aCorpus : TCorpus; const aProcName : string);
    procedure MCorpusScriptsItem(Sender: TObject);
  public
    { Public declarations }
    ReadOnly    : boolean;
    procedure ReSize(I : integer);
    function GetFScheme : TScheme;
    property ActiveDevice : TDevice read GetADevice;
    property ActiveContact : TContact read GetAContact;
    property Device[Index : integer] : TDevice read GetDevice;
    property MainModified : boolean read GetModified;
    property CorpusModified : boolean read GetCMod write SetCMod;
    property SchemeModified : boolean read GetSMod write SetSMod;
    property Block : TRect read BlockRect write BlockRect;

    property Zoom : double read FZoom write SetZoom;
    property Step : integer read FStep;
    property Step2 : integer read FStep2;
    property Step4 : integer read FStep4;
    { for Scheme }
    property ElasticLine : boolean read GetElast  write SetElast;
    property Regime      : integer read GetRegime write SetRegime;
    property FocusedPosition : TPoint write SetFocusedPosition;

    Procedure SaveAll;
    Procedure NewDeviceEditor(ProjectName,ParentName,FileName,Name : string;
                Index : integer);
    Function  HandleEvent(var Message: TMessage) : boolean;
    Procedure CloseDeviceEditorsAllways(Index : integer; aQ : boolean);
    Procedure CloseDeviceEditors(Index : integer);
    Procedure SetEditor(I : integer);
    Procedure DrawCorpus;
    Procedure DrawScheme;
    Procedure SaveDesktop(DSK : TSectionStrings);
    Procedure LoadDesktop(DSK : TSectionStrings);

    Procedure Idle(Sender: TObject; var Done: Boolean);
    Procedure UpdateCursor;
  end;

var
  DeviceEditor : TDeviceEditorForm;

Function FindDeviceEditor(ProjectName,ParentName,FileName : string;
           Active : boolean) : TDeviceEditorForm;
Function OpenDeviceEditor(ProjectName,ParentName,FileName,Name : string;
           Index : integer) : TDeviceEditorForm;

implementation

{$R *.DFM}
Uses
  uDesktop,
  UMain, UMath, UConsts, UCLConsts, UProject, UProjectInspector,
  UCorpusParameters, UContactParameters, UDrag, USchemeParameters,
  Phrase, ULanguage, UTextParameters, UMemoEditor, UDialog,
  UCMConsts, UNet, UBlock, UMessageWindow,
  UDeviceParameters, UDeviceParameter,
  {$IFNDEF NoAndrew}
  Shadow,
  {$ENDIF}
  {$IFNDEF NoPrint}
  USchemePrint,
  MPAmaker,
  {$ENDIF}
  UEHItems, ULineParameters, UFPSLICEditor;

Procedure ReloadCorpus(Project : TProject; FileName : string); forward;

Procedure TDeviceEditorForm.AutoSave();
begin
  FScheme.Modified:=True;
  FScheme.SaveTo;
  FScheme.Project.Save;
  SchemeModified:=false;
end;

function TDeviceEditorForm.GetFScheme : TScheme;
begin
  Result:=FScheme;
end;

Function  TDeviceEditorForm.GetCMod : boolean;
begin
  Result:=ButtonSaveCorpus.Enabled;
end;

Procedure TDeviceEditorForm.SetCMod(F : boolean);
begin
  if Assigned(FCorpus) then FCorpus.Modified:=F;
  ButtonSaveCorpus.Enabled:=F;
  MainForm.Modified:=F;
end;

Procedure TDeviceEditorForm.SetZoom(Z : double);
begin
  FZoom:=Z;
  FStep:=Round(UConsts.Step*FZoom);
  FStep2:=Round(UConsts.Step2*FZoom);
  FStep4:=Round(UConsts.Step4*FZoom);
end;

Function  TDeviceEditorForm.GetSMod : boolean;
begin
  if Assigned(FScheme) then Result:=ButtonSaveScheme.Enabled
    else Result:=False;
end;

Procedure TDeviceEditorForm.SetSMod(F : boolean);
begin
  if Assigned(FScheme) then FScheme.Modified:=F;
  ButtonSaveScheme.Enabled:=F;
  MainForm.Modified:=F;
end;

Procedure TDeviceEditorForm.SetFocusedPosition(P : TPoint);
begin
  { Если не нужно скролировать }
 // if (P.X>=SImage.Delta.X) and (P.X<SImage.Delta.X+SImage.Width) and
    //(P.Y>=SImage.Delta.Y) and (P.Y<SImage.Delta.Y+SImage.Height) then
     // Exit;
  P.X:=Max( 0, Min( SImage.HorScrollBar.Max, P.X-(SImage.Width  div 2)));
  P.Y:=Max( 0, Min( SImage.VerScrollBar.Max, P.Y-(SImage.Height div 2)));
  SImage.Delta:=P;
  DrawScheme;
end;

procedure TDeviceEditorForm.ButtonNoneClick(Sender: TObject);
begin
  SetRegime(rgNone);
end;

procedure TDeviceEditorForm.ButtonLineClick(Sender: TObject);
begin
  SetRegime(rgLine);
end;

procedure TDeviceEditorForm.ButtonLinesClick(Sender: TObject);
begin
  SetRegime(rgLines);
end;

procedure TDeviceEditorForm.ButtonBusClick(Sender: TObject);
begin
  SetRegime(rgBus);
end;

procedure TDeviceEditorForm.ButtonBusesClick(Sender: TObject);
begin
  SetRegime(rgBuses);
end;

procedure TDeviceEditorForm.ButtonEraserClick(Sender: TObject);
begin
  SetRegime(rgErase);
end;

procedure TDeviceEditorForm.ButtonBlockClick(Sender: TObject);
begin
  SetRegime(rgBlock);
end;

Function  TDeviceEditorForm.GetDevice(Index : integer) : TDevice;
begin
  if Index<0 then Result:=nil
    else Result:=FDevice[Index];
end;

Function  TDeviceEditorForm.GetADevice : TDevice;
begin
  Result:=GetDevice(NameControl.TabIndex);
end;

Function  TDeviceEditorForm.GetAContact : TContact;
begin
  Result:=nil;
  if ActiveControl=ContactList then
    if ContactList.ItemIndex>=0 then
      Result:=FCorpus.Contact[ContactList.ItemIndex];
end;

Procedure TDeviceEditorForm.InsertDevice(Index : integer; D : TDevice);
begin
  FDevice.Insert(Index,D);
end;

Procedure TDeviceEditorForm.NewDeviceEditor(
            ProjectName,ParentName,FileName,Name : string; Index : integer);
Var
  P : TProject;
  D : TDevice;
  I : integer;
begin
  P:=GetProject(ProjectName);
  if Not Assigned(P) then
    raise Exception.CreateFMT(Ph(phmfProjectNotInclude),[ExtractFileName(ProjectName)]);
  if FDevice.Count>0 then
    ActiveDevice.ScrollPos:=SImage.Delta;
  D:=TDevice.Create;
  D.IsMain:=True;
  try
    if ParentName<>'' then
      begin
        D.PScheme:=ProjectInspector.LoadScheme(P,'',SetExt(ParentName,SchemeExt));
        D.MCorpus:=D.PScheme.Corpus[Index];
      end
    else
      D.MCorpus:=ProjectInspector.LoadCorpus(P,SetExt(FileName,CorpusExt));
    if Not Assigned(D.MCorpus) then
      raise EReadError.Create(ProjectName);

    if Name<>'' then D.MCorpus.Name:=Name;
    D.MCorpus.OldPos:=D.MCorpus.Bounds.TopLeft;
    D.MCorpus.Move(DefaultDeviceSize.Left,DefaultDeviceSize.Top);

    if Not D.MCorpus.Project.HideScheme then
      begin
        D.Scheme:=ProjectInspector.LoadScheme(D.MCorpus.Project,D.MCorpus.Name,
          SetExt(FileName,SchemeExt));
{        if Not Assigned(D.Scheme) then
          D.Scheme:=TScheme.Create(D.MCorpus.Name,
            SetExt(FileName,SchemeExt),D.MCorpus.ProjectName);}
      end;
    if Not Assigned(D.Scheme) then D.ActivePage:=0
      else D.Scheme.Owner:=D.MCorpus;
    I:=NameControl.TabIndex+1;
    NameControl.Tabs.Insert(I,D.MCorpus.Name);
    InsertDevice(I,D);
    NameControl.TabIndex:=I;
    NameControlChange(nil);
    ShowWindow(Self);
    ReSize(1);
  except
    D.Free; raise;
  end;
end;

procedure TDeviceEditorForm.LoadPhrase;
begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phDeviceEditorForm);
  {$IFDEF DrawControl}
  Caption:='0';
  {$ENDIF}
  CorpusEditor.Caption:=Ph(phdeCorpus);
  SchemeEditor.Caption:=Ph(phdeScheme);
  { for Corpus }

  LabelCorpusNames     .Caption:=Ph(phdeCorpusNames      );
  CLabelName           .Caption:=Ph(phdeCorpusName       );
  CLabelProject        .Caption:=Ph(phdeProject          );
  CLabelComment        .Caption:=Ph(phdeComments         );
  LabelDelay_          .Caption:=Ph(phdeDelay            );
  CLabelModified       .Caption:=Ph(phdeModified         );
  CButtonModelType     .Caption:=Ph(phdeModelType        );
  CButtonParameters    .Caption:=Ph(phdeMParameters      );
  CLabelHelpFile       .Caption:=Ph(phdeHelpFile         );
  CLabelContacts       .Caption:=Ph(phdeContacts         );
  CEditHelpFile        .Filter :=Ph(phHelpFileExtension  );

  ButtonSaveCorpus     .Hint   :=Ph(phdeHSave            );
  ButtonNewContact     .Hint   :=Ph(phdeHAddContact      );
  ButtonNewText        .Hint   :=Ph(phdeHAddText         );
  ButtonContact2IO     .Hint   :=Ph(phdeHContactToIO     );
  ButtonIO2Contact     .Hint   :=Ph(phdeIOToContact     );

  MCCheckBlockLine     .Caption:=Ph(phdeMCheckBlockLine  );
  MCorpusCheckBlockLine.Caption:=Ph(phdeMCheckBlockLine  );
  MCCorpusSourceText   .Caption:=Ph(phdeMDeviceSourceText);
  MCCorpusCopy         .Caption:=Ph(phmnCopy             );
  MCCorpusPaste        .Caption:=Ph(phmnPaste            );
  MCCorpusClosePage    .Caption:=Ph(phdeMClosePage       );

  MDeviceFPSLICLinks   .Caption:=Ph(phdeMDeviceFPSLICLink);


  MCorpusExtEditor     .Caption:=Ph(phdeExtEditor        );

  MContactParameters    .Caption:=Ph(phdeMParameters      );
  MContactClosePage     .Caption:=Ph(phdeMClosePage       );
  MCut                  .Caption:=Ph(phmnCut              );
  MCopy                 .Caption:=Ph(phmnCopy             );
  MPaste                .Caption:=Ph(phmnPaste            );
  MDelete               .Caption:=Ph(phdeMDelete          );
  MDeleteAll            .Caption:=Ph(phdeMDeleteAll       );
  MClosePage            .Caption:=Ph(phdeMClosePage       );

  MCorpusParameters    .Caption:=Ph(phdeMParameters      );
  MCorpusCheckBlockLine.Caption:=Ph(phdeMCheckBlockLine  );
  MCorpusCut           .Caption:=Ph(phmnCut              );
  MCorpusCopy          .Caption:=Ph(phmnCopy             );
  MCorpusDelete        .Caption:=Ph(phdeMDelete          );
  MCorpusClosePage     .Caption:=Ph(phdeMClosePage       );
  { for Scheme }
  MSchemeCorpus        .Caption:=Ph(phdeMCorpus            );
  MSchemeParameters    .Caption:=Ph(phdeMParameters        );
  MSchemeTestEditor    .Caption:=Ph(phdeMTestEditor        );
  MSchemeSetDelay      .Caption:=Ph(phdeMBlockSetDelay     );
  MSchemeSaveAsBitmap  .Caption:=Ph(phdeMSchemeSaveAsBitmap);
  MSchemeNewInOut      .Caption:=Ph(phdeMNewInOut        );
  MSchemeNewDevice     .Caption:=Ph(phdeMNewDevice       );
  MSchemePaste         .Caption:=Ph(phmnPaste            );
  MSchemeClosePage     .Caption:=Ph(phdeMClosePage       );
  MSchemeNewBlackBox   .Caption:=Ph(phdeMNewStandAloneDevice);

  MDeviceCorpus        .Caption:=Ph(phdeMCorpus          );
  MDeviceScheme        .Caption:=Ph(phdeMScheme          );
  MDeviceParametersList.Caption:=Ph(phdeMParametersList  );
  MDeviceHelp          .Caption:=Ph(phdeMDeviceHelp      );
  MDeviceParameters    .Caption:=Ph(phdeMDeviceParameters);
  MDeviceDelay         .Caption:=Ph(phdeMDeviceDelay     );
  MDeviceParameter     .Caption:=Ph(phdeMParameters      );
  MDeviceModelType     .Caption:=Ph(phdeMDeviceModelType );
  MDeviceModelParameters.Caption:=Ph(phdeModelParameters );
  MDeviceSchemeModel   .Caption:=Ph(phdeScheme           );
  MDeviceSourceText    .Caption:=Ph(phdeMDeviceSourceText);
  MDeviceReference     .Caption:=Ph(phdeMDeviceReference );
  MDeviceCut           .Caption:=Ph(phmnCut              );
  MDeviceCopy          .Caption:=Ph(phmnCopy             );
  MDeviceDelete        .Caption:=Ph(phdeMDelete          );
  MSCorpusClosePage    .Caption:=Ph(phdeMClosePage       );

  MCorpusReloadPackage .Caption:=Ph(phdeMReloadPackage   );
  MCorpusScripts       .Caption:=Ph(phdeMScripts         );

  MIOParameters        .Caption:=Ph(phdeMParameters      );
  MIORotate            .Caption:=Ph(phdeMIORotate        );
  MIOLineName          .Caption:=Ph(phdeMLineName        );
  MIOCut               .Caption:=Ph(phmnCut              );
  MIOCopy              .Caption:=Ph(phmnCopy             );
  MIODelete            .Caption:=Ph(phdeMDelete          );
  MIOClosePage         .Caption:=Ph(phdeMClosePage       );

  MBlockCut            .Caption:=Ph(phmnCut              );
  MBlockCopy           .Caption:=Ph(phmnCopy             );
  MBlockDelete         .Caption:=Ph(phdeMDelete          );
  MBlockSetDelay       .Caption:=Ph(phdeMBlockSetDelay   );
  MBlockReference      .Caption:=Ph(phdeMBlockReference  );
  MBlockSet            .Caption:=Ph(phdeMBlockSet        );
  MBlockReset          .Caption:=Ph(phdeMBlockReset      );

  MBlockClosePage      .Caption:=Ph(phdeMClosePage       );

  MAddCorpusCopy       .Caption:=Ph(phdeMAddCorpusCopy     );
  MAddCorpusReference  .Caption:=Ph(phdeMAddCorpusReference);
  MAddCorpusCancel     .Caption:=Ph(phCancel               );

  ButtonSaveScheme     .Hint   :=Ph(phdeHSave            );
  ButtonUndo           .Hint   :=Ph(phdeHUndo            );
  ButtonRedo           .Hint   :=Ph(phdeHRedo            );
  ButtonLine           .Hint   :=Ph(phdeHLine            );
  ButtonBus            .Hint   :=Ph(phdeHBus             );
  ButtonLines          .Hint   :=Ph(phdeHLine            );
  ButtonBuses          .Hint   :=Ph(phdeHBus             );
  ButtonEraser         .Hint   :=Ph(phdeHEraser          );
  ButtonBlock          .Hint   :=Ph(phdeHBlock           );
  ButtonElasticLine    .Hint   :=Ph(phdeHElasticLine     );
  ButtonPrint          .Hint   :=Ph(phdeHPrint           );
  ButtonRun            .Hint   :=Ph(phmfHRun             );
  ButtonCheck          .Hint   :=Ph(phmfHCheck           );
  ButtonTrace          .Hint   :=Ph(phmfHTrace           );
end;

procedure TDeviceEditorForm.FormCreate(Sender: TObject);
begin
  FNeedRedrawScheme := False;
  FNeedRedrawCorpus := False;

  FIsDragging := False;
  FIsMaybeClick := False;
  FStartMousePos := Point(0, 0);
  FStartScrollPos := Point(0, 0);

  DoubleBuffered:=true;
  Zoom:=UConsts.BaseZoom;
  ButtonContact2IO.Enabled := false;
  ButtonIO2Contact.Enabled := false;
  MIOParameters.Enabled := false;
  MIODelete.Enabled := false;
  MIOCut.Enabled := false;
  MIOCopy.Enabled := false;
  MSchemeNewInOut.Enabled := false;

  NameControl.Tabs.Clear;
  FDevice:=TNList.Create;
  LoadPhrase;
  ChangeMode;
  ReadOnly:=False;
  PanelButtons_.Visible:=FEditorShowButtons;
  ButtonPanel.Visible:=FEditorShowButtons;
  // for Scheme
  BlockRect.Right:=-1;
  ElasticLine:=True;

  Top := MainForm.Height;
  Left := Min( (Screen.Width div 64)*19, ProjectInspector.Left + ProjectInspector.Width + 1);
  Width:=Screen.Width-Left;
  Height:=Screen.Height-Top-20;

  Application.HookMainWindow(HandleEvent);
  DeviceEditor:=Self;
  {$IFDEF NoUndo}
  PanelSUndo.Visible:=False;
  BevelSUndo.Visible:=False;
  {$ENDIF}
  {$IFDEF NoPrint}
  PanelSPrint.Visible:=False;
  BevelSPrint.Visible:=False;
  {$ENDIF}
  {$IFDEF NoModeling}
  ButtonCheck.Left:=ButtonRun.Left;
  ButtonRun.Visible:=False;
  ButtonTrace.Visible:=False;
  {$ENDIF}
  {$IFDEF NoChecking}
  ButtonCheck.Visible:=False;
  {$ENDIF}
  PanelSModeling.Visible:=(ButtonRun.Visible or ButtonCheck.Visible);
  BevelSModeling.Visible:=PanelSModeling.Visible;

  CImage.Canvas.Font.Pitch:=fpFixed;
  SImage.Canvas.Font.Pitch:=fpFixed;

  ChangeMode;
  RegisterForm(Self, FFC);
end;

Procedure TDeviceEditorForm.UpdateCorpusEditor;
Var
  S : string;
  I : integer;
  F : boolean;
begin
  with ActiveDevice do
    if IsMain then FCorpus:=MCorpus else FCorpus:=Corpus;
//  if EditorControl.ActivePage<>CorpusEditor then Exit;
  if Not Assigned(FCorpus) then raise Exception.Create('Access error');
  FormResize(nil);
  F:=FCorpus.Modified;
  // Set delay
  EditDelay.Delay:=FCorpus.Delay;


  CEditName.Text           :=FCorpus.Name;
  if Length(FCorpus.Project.Name)=0 then
    CLabelProjectName.Caption:=FCorpus.Project.FileName
  else
    CLabelProjectName.Caption:=FCorpus.Project.Name;
  CEditComment.Lines.Text  :=FCorpus.Comment;
  CEditHelpFile.Text       :=FCorpus.Parameters[dpHelpFile];
  DateTimeToString(S,'mmmm d,yyyy  tt',FCorpus.Time);
  CLabelModifiedStr.Caption:=S;
  SetContacts;

  if ActiveDevice.IsMain then
    NameControl.Tabs[NameControl.TabIndex]:=FCorpus.Name;
  CorpusControl.Visible:=Assigned(ActiveDevice.Scheme);
  //ButtonContact2IO.Enabled:=Not Assigned(FCorpus.Owner) or
    //(FCorpus.Owner=ActiveDevice.PScheme);

  { Список корпусов }
  if CorpusControl.Visible then
  with ActiveDevice do
    begin
      CorpusControl.Items.Clear;
      CorpusControl.Items.Add(MCorpus.Name);
      for I:=0 to Scheme.CountCorpus-1 do
        CorpusControl.Items.Add(Scheme.Corpus[I].Name);
      CorpusControl.ItemIndex:=CIndex+1;
    end;
  CorpusModified:=F;
end;

Procedure TDeviceEditorForm.SetContacts;
Var I,Index : integer;
begin
  if Not Assigned(FCorpus) then Exit;
  Index:=ContactList.ItemIndex;
  ContactList.Items.Clear;
  for I:=0 to FCorpus.CountContact-1 do
    with FCorpus.Contact[I]  do
      ContactList.Items.Add(Format('%-8s%-8s%-8d%-4s%-7s',
        [Copy(Caption,1,7),Copy(Name,1,7),Dimension,MTypeToStr(MType),CTypeToStr(CType)]));
  if ContactList.Items.Count<=Index then Index:=ContactList.Items.Count-1;
  ContactList.ItemIndex:=Index;
end;

Procedure TDeviceEditorForm.DrawCorpus;
begin
  if EditorControl.ActivePage<>CorpusEditor then Exit;
  CImage.Canvas.Font.Name :=fnContactName;
  CImage.Clear(Palette[clSpace].Color);
  if Assigned(FCorpus) then FCorpus.Draw(CImage,Palette);
  SetContacts;
end;

Procedure TDeviceEditorForm.SetEditor(I : integer);
begin
  Case I of
    edCorpus : EditorControl.ActivePage:=CorpusEditor;
    edScheme : EditorControl.ActivePage:=SchemeEditor;
  end;
end;

procedure TDeviceEditorForm.NameControlChange(Sender: TObject);
begin
  BlockRect.Right:=-1;
  FCorpus:=nil; FScheme:=nil;
  SetEditor(ActiveDevice.ActivePage);
  SImage.Delta:=ActiveDevice.ScrollPos;
  EditorControlChange(Sender);
  ISide:=drLeft; IY:=-1;
end;

procedure TDeviceEditorForm.FormResize(Sender: TObject);
  Procedure aSetBounds(Panel : TPanel; Image : TImage; HSBar,VSBar : TScrollBar);
  begin
    VSBar.Top    :=0;
    VSBar.Left   :=Max(0,Panel.Width -VSBar.Width -3);
    VSBar.Height :=Max(0,Panel.Height-HSBar.Height-3);
    HSBar.Left   :=0;
    HSBar.Top    :=Max(0,Panel.Height-HSBar.Height-3);
    HSBar.Width  :=Max(10,Panel.Width -VSBar.Width -3);
    Image.Width  :=Max(10,Panel.Width -VSBar.Width -2);
    Image.Height :=Max(10,Panel.Height-HSBar.Height-2);
    Image.Picture:=nil;
    Image.UpDate;
    HSBar.SmallChange:=Step;
    VSBar.SmallChange:=Step;
    HSBar.LargeChange:=Image.Width;
    VSBar.LargeChange:=Image.Height;
  end;
begin
  ContactList.Height:=PanelProperty.Height-(CLabelContacts.Top+26);
  aSetBounds(CImagePanel,CImage,CHScrollBar,CVScrollBar);
  CHScrollBar.Max:=Max(1,MaxCorpusSize.X-CImage.Width);
  CVScrollBar.Max:=Max(1,MaxCorpusSize.Y-CImage.Height);
  DrawCorpus;

  aSetBounds(SImagePanel,SImage,SHScrollBar,SVScrollBar);
  SHScrollBar.Max:=Max(1,30000-SImage.Width);
  SVScrollBar.Max:=Max(1,30000-SImage.Height);
  DrawScheme;
end;

procedure TDeviceEditorForm.EditorControlChange(Sender: TObject);
Var S,SS : TScheme;
I:integer;
  Procedure aCheckCmd(I : TMenuItem; F : boolean);
  begin
    if I.Tag=0 then I.Tag:=I.ShortCut;
    if F then I.ShortCut:=I.Tag
      else I.ShortCut:=0;
  end;
  Procedure aSetCommands(F : boolean);
  begin
    aCheckCmd(MNone       ,Not F);
    aCheckCmd(MLine       ,Not F);
    aCheckCmd(MLines      ,Not F);
    aCheckCmd(MBus        ,Not F);
    aCheckCmd(MBusses     ,Not F);
    aCheckCmd(MEraser     ,Not F);
    aCheckCmd(MBlock      ,Not F);
    aCheckCmd(MElasticLine,Not F);
  end;
begin
  S:=ActiveDevice.Scheme;
  if Assigned(S) then
    if S.Reload then
      begin
        {$IFNDEF NoUndo}
        ActiveDevice.EditHistory.Clear;
        {$ENDIF}
        S.Reload:=False;
        SS:=ProjectInspector.LoadScheme(S.Project,S.Name,S.FileName);
        if Not Assigned(SS) then
          Raise EReadError.Create(SS.ProjectName);
        ActiveDevice.Scheme:=SS;
        FScheme:=SS;
        S.Free;
        with ActiveDevice do
          begin
            IsMain:=True; CIndex:=-1;
            Corpus.Free; Corpus:=nil;
          end;
      end;
  if(Sender<>nil)then
     CorpusControlChange(CorpusControl);
  UpdateCorpusEditor;
  UpdateSchemeEditor;
  ActiveControl:=EditorControl.ActivePage;
  if EditorControl.ActivePage=CorpusEditor then HelpContext:=1300
    else HelpContext:=1900;
  aSetCommands(EditorControl.ActivePage=CorpusEditor);
end;

{ for Corpus }
procedure TDeviceEditorForm.CButtonModelTypeClick(Sender: TObject);
begin
  TCorpusParametersForm.Create_(FCorpus).Release;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.CButtonUpClick(Sender: TObject);
Var I : integer;
begin
  CorpusModified:=True;
  I:=ContactList.ItemIndex;
  if I<1 then Exit;
  ContactList.Items.Exchange(I,I-1);
  ContactList.ItemIndex:=I-1;
  FCorpus.FContact.Exchange(I,I-1);
  //ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.CButtonDownClick(Sender: TObject);
Var I : integer;
begin
  CorpusModified:=True;
  I:=ContactList.ItemIndex;
  if (I<0) or (I>FCorpus.CountContact-2) then Exit;
  ContactList.Items.Exchange(I,I+1);
  ContactList.ItemIndex:=I+1;
  FCorpus.FContact.Exchange(I,I+1);
  //ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.ContactListDblClick(Sender: TObject);
begin
  TContactParametersForm.Create_(FCorpus.Contact[ContactList.ItemIndex],True,False).Release;
  DrawCorpus;
  ButtonSaveCorpusClick(Self);
  ButtonContact2IOClick(Self);
end;

procedure TDeviceEditorForm.CVScrollBarChange(Sender: TObject);
begin
  FNeedRedrawCorpus := True;

  if not TimerCRenderer.Enabled then
    TimerCRenderer.Enabled := True;

  //DrawCorpus;
end;

procedure TDeviceEditorForm.ButtonNewContactClick(Sender: TObject);
Var
  C    : TContact;
begin
  Inc(IY);
  if Not FCorpus.GetFreePlaceForContact(mtIn,ISide,IY) then
    raise Exception.Create(Ph(phdeContactOutOfBounds));
  C:=TContact.Create('',ISide,IY,ctLine,mtIN,1,FCorpus);
  try
    TContactParametersForm.Create_(C,False,False).Release;
    if Not FCorpus.GetFreePlaceForContact(C.MType,ISide,IY) then
      raise Exception.Create(Ph(phdeContactOutOfBounds));
    C.Side:=ISide; C.Y:=IY;
    FCorpus.Contact[FCorpus.CountContact]:=C;
    SetContacts;
    //CorpusModified:=True;
    ButtonSaveCorpusClick(Self);
    DrawCorpus;
  except
    C.Free; raise;
  end;
  ButtonContact2IOClick(nil);
end;

procedure TDeviceEditorForm.ButtonNewTextClick(Sender: TObject);
Var
  T : TCorpusText;
begin
  T:=TCorpusText.Create(FCorpus.Name,0,0,FCorpus);
  try
    TTextParametersForm.Create_(T).Release;
    FCorpus.FText.Add(T);       
    //CorpusModified:=True;
    ButtonSaveCorpusClick(Self);
    DrawCorpus;
  except
    T.Free; raise;
  end;
end;

procedure TDeviceEditorForm.CImageStartDrag(Sender: TObject;
  var DragObject: TDragObject);
Var
  C     : TContact;
  T     : TCorpusText;
  I1,I2 : integer;
begin
  FSelect:=nil;
  if Not Assigned(FCorpus) then Exit;
  // Resize 
  if IntInRange(Position.X,FCorpus.Bounds.Right-5,FCorpus.Bounds.Right) and
    IntInRange(Position.Y,FCorpus.Bounds.Bottom-5,FCorpus.Bounds.Bottom) then
    begin
      FCorpus.Color:=dcDrag;
      DragObject:=TDragObjectAuto.Create(dnCorpusSize,crSizeNWSE,FCorpus,False);
      DrawCorpus; Exit;
    end;
  if IntInRange(Position.Y,FCorpus.Bounds.Top,FCorpus.Bounds.Bottom) then
    begin
      I1:=FCorpus.Bounds.Left +FCorpus.LSide;
      I2:=FCorpus.Bounds.Right-FCorpus.RSide;
      if IntInRange(Position.X,I1-1,I1+1) then
        begin
          DragObject:=TDragObjectAuto.Create(dnCorpusLSide,crHSplit,
            FCorpus,False);
          Exit;
        end else
      if IntInRange(Position.X,I2-1,I2+1) then
        begin
          DragObject:=TDragObjectAuto.Create(dnCorpusRSide,crHSplit,
            FCorpus,False);
          Exit;
        end else
      if IntInRange(Position.X,FCorpus.Bounds.Left,FCorpus.Bounds.Right) then
        begin
          I1:=(Position.Y-FCorpus.Bounds.Top) div Step;
          if IntInRange((I1+1)*Step+FCorpus.Bounds.Top,
            Position.Y-4,Position.Y+2) then
            begin
              I2:=FCorpus.IndexOfBlock(drUp,I1);
              if I2>=0 then
                begin
                  BlockRect.Top:=I1;
                  DragObject:=TDragObjectAuto.Create(dnCorpusBlock,
                    crVSplit,FCorpus,False);
                  Exit;
                end;
            end;
        end;
    end;
  { Move text }
  T:=FCorpus.FindTextAtPos(Position.X,Position.Y);
  FSelect:=T;
  if Assigned(T) then
    begin
      T.Color:=dcDrag;
      DragObject:=TDragObjectAuto.Create(dnText,crDefault,T,False);
      TDragObjectAuto(DragObject).Delta:=
        Point(Position.X-FCorpus.Bounds.Left-T.DX,
              Position.Y-FCorpus.Bounds.Top-T.DY);
      DrawCorpus; Exit;
    end;
  { Move contact }
  C:=FCorpus.FindContactAtPos(Position.X,Position.Y);
  FSelect:=C;
  if Assigned(C) then
    begin
      C.Color:=dcDrag;
      ISide:=C.Side; IY:=C.Y;
      DragObject:=TDragObjectAuto.Create(dnContact,crDefault,C,False);
      DrawCorpus; Exit;
    end;
end;

procedure TDeviceEditorForm.CImageDragOver(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
Var
  CC   : TCorpus;
  C    : TContact;
  T    : TCorpusText;
  R    : TRect;
  DY   : integer;
  Side : byte;

  Function  IsContact(R : TRect; X,Y : integer; Var Side : byte; Var DY : integer) : boolean;
  begin
    Side:=255;
    if IntInRange(Y,R.Top+1,R.Bottom-1) then
      begin
        DY:=(Y-R.Top) div Step;
        if X<R.Left{IntInRange(X,R.Left-Step+1,R.Left-1)} then Side:=drLeft
          else
        if X>R.Right{IntInRange(X,R.Right+1,R.Right+Step)} then Side:=drRight;
      end else
    if IntInRange(X,R.Left+1,R.Right-1) then
      begin
        DY:=(X-R.Left) div Step;
        if Y<R.Top{IntInRange(Y,R.Top-Step+1,R.Top-1)} then Side:=drUp
          else
        if Y>R.Bottom{IntInRange(Y,R.Bottom+1,R.Bottom+Step-1)} then Side:=drDown;
      end;
    Result:=(Side<>255);
  end;

begin
  Accept:=False;
  if Sender<>CImage then Exit;
  Inc(X,CImage.Delta.X); Inc(Y,CImage.Delta.Y);
  if TDragObject(Source).GetName=dnCorpusSize then
    begin
      CC:=TCorpus(TDragObjectAuto(Source).Data);
      R:=CC.Bounds;
      Inc(X,Step2); Inc(Y,Step2);
      IntToGrid(X,Step); IntToGrid(Y,Step);
      Dec(X,R.Left); Dec(Y,R.Top);
      X:=Max(Step,Min(X,MaxCorpusSize.X-R.Left));
      Y:=Max(Step,Min(Y,MaxCorpusSize.Y-R.Top ));
      R.Right:=R.Left+X; R.Bottom:=R.Top+Y;
      CC.Bounds:=R;
      if State=dsDragLeave then CC.Color:=dcNormal
        else if State=dsDragEnter then CC.Color:=dcDrag;
      CC.Modified:=True;
      CorpusModified:=True;
      CImage.Clear(Palette[clSpace].Color);
      FCorpus.Draw(CImage,Palette);
    end else
  if TDragObject(Source).GetName=dnContact then
    begin
      C:=TContact(TDragObjectAuto(Source).Data);
      if IsContact(FCorpus.Bounds,X,Y,Side,DY) then
        if Not Assigned(FCorpus.GetContactAt(Side,DY)) then
          begin
            if (C.Side<>Side) or (C.Y<>DY) then CorpusModified:=True;
            C.Side:=Side;
            C.Y   :=DY;
            ISide :=Side;
            IY    :=DY;
          end;
      if State=dsDragLeave then C.Color:=dcNormal
        else if State=dsDragEnter then C.Color:=dcDrag;
      CImage.Clear(Palette[clSpace].Color);
      FCorpus.Draw(CImage,Palette);
    end else
  if TDragObject(Source).GetName=dnText then
    begin
      T:=TCorpusText(TDragObjectAuto(Source).Data);
      R.TopLeft:=Point(T.DX,T.DY);
      with TDragObjectAuto(Source) do
        R.BottomRight:=Point(X-Delta.X,Y-Delta.Y);
      CorpusModified:=True;
      T.MoveTo(R.Right,R.Bottom);
      if State=dsDragLeave then T.Color:=dcNormal
        else if State=dsDragEnter then T.Color:=dcDrag;
      CImage.Clear(Palette[clSpace].Color);
      FCorpus.Draw(CImage,Palette);
    end else
  if TDragObject(Source).GetName=dnCorpusLSide then
    begin
      CC:=TCorpus(TDragObjectAuto(Source).Data);
      FCorpus.LSide:=Max(0,Min(X-CC.Bounds.Left,CC.Width-CC.RSide-1));
      if State=dsDragLeave then CC.Color:=dcNormal
        else if State=dsDragEnter then CC.Color:=dcDrag;
      CC.Modified:=True;
      CorpusModified:=True;
      CImage.Clear(Palette[clSpace].Color);
      FCorpus.Draw(CImage,Palette);
    end else
  if TDragObject(Source).GetName=dnCorpusRSide then
    begin
      CC:=TCorpus(TDragObjectAuto(Source).Data);
      FCorpus.RSide:=Max(0,Min(CC.Bounds.Right-X,CC.Width-CC.LSide-1));
      if State=dsDragLeave then CC.Color:=dcNormal
        else if State=dsDragEnter then CC.Color:=dcDrag;
      CC.Modified:=True;
      CorpusModified:=True;
      CImage.Clear(Palette[clSpace].Color);
      FCorpus.Draw(CImage,Palette);
    end else
  if TDragObject(Source).GetName=dnCorpusBlock then
    begin
      CC:=TCorpus(TDragObjectAuto(Source).Data);
      DY:=Max(0,Min(Y-CC.Bounds.Top,CC.Height)) div Step;
      if CC.IndexOfBlock(drUp,DY)<0 then
        begin
          CC.SetBlock(drUp,BlockRect.Top);
          BlockRect.Top:=DY;
          CC.SetBlock(drUp,BlockRect.Top);
        end;
      if State=dsDragLeave then CC.Color:=dcNormal
        else if State=dsDragEnter then CC.Color:=dcDrag;
      CC.Modified:=True;
      CorpusModified:=True;
      CImage.Clear(Palette[clSpace].Color);
      FCorpus.Draw(CImage,Palette);
    end else Exit;
  Accept:=True;
end;

procedure TDeviceEditorForm.CImageMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
Var
  I1,I2 : integer;
  aCurrentMousePos: TPoint;
  aDeltaX, aDeltaY: Integer;
begin
  Position.X:=X+CImage.Delta.X; Position.Y:=Y+CImage.Delta.Y;

  if FIsDragging then
  begin
    aCurrentMousePos := Mouse.CursorPos;

    aDeltaX := aCurrentMousePos.X - FStartMousePos.X;
    aDeltaY := aCurrentMousePos.Y - FStartMousePos.Y;

    if (FIsMaybeClick) and
      ((Abs(aDeltaX) > GetSystemMetrics(SM_CXDRAG)) or
       (Abs(aDeltaY) > GetSystemMetrics(SM_CXDRAG))) then
    begin
      FIsMaybeClick := False;
      FStartMousePos := aCurrentMousePos;
    end;

    if (not FIsMaybeClick) then
    begin
      CHScrollBar.Position := FStartScrollPos.X - aDeltaX;
      CVScrollBar.Position := FStartScrollPos.Y - aDeltaY;
    end;
  end
  else
  begin
    CImage.Cursor:=crIntersect;
    if IntInRange(Position.X,FCorpus.Bounds.Right-5,FCorpus.Bounds.Right) and
      IntInRange(Position.Y,FCorpus.Bounds.Bottom-5,FCorpus.Bounds.Bottom) then
      CImage.Cursor:=crSizeNWSE else
    if Assigned(FCorpus.FindContactAtPos(Position.X,Position.Y)) or
      Assigned(FCorpus.FindTextAtPos(Position.X,Position.Y)) then
      CImage.Cursor:=crMove else
    if IntInRange(Position.Y,FCorpus.Bounds.Top,FCorpus.Bounds.Bottom) then
      begin
        I1:=FCorpus.Bounds.Left +FCorpus.LSide;
        I2:=FCorpus.Bounds.Right-FCorpus.RSide;
        if IntInRange(Position.X,I1-2,I1+2) or
          IntInRange(Position.X,I2-2,I2+2) then
            begin CImage.Cursor:=crHSplit; Exit; end;
        if Not IntInRange(Position.X,FCorpus.Bounds.Left,
          FCorpus.Bounds.Right) then Exit;
        I1:=(Position.Y-FCorpus.Bounds.Top) div Step;
        if Not IntInRange((I1+1)*Step+FCorpus.Bounds.Top,
          Position.Y-4,Position.Y+2) then Exit;
        I2:=FCorpus.IndexOfBlock(drUp,I1);
        if I2<0 then Exit;
        CImage.Cursor:=crVSplit;
    end;
  end;


end;

procedure TDeviceEditorForm.CImageMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var
  P : TPoint;
begin
  { Popup menu }
  if Button=mbRight then
    begin
      BlockRect.TopLeft:=Position;
      P:=CImage.ClientToScreen(Point(X,Y));
      FSelect:=FCorpus.FindContactAtPos(Position.X,Position.Y);
      if Not Assigned(FSelect) then
        FSelect:=FCorpus.FindTextAtPos(Position.X,Position.Y);
      if Not Assigned(FSelect) then
        begin
          FSelect:=FCorpus;
          MCCheckBlockLine.Enabled:=
            PointInRect(Position,FCorpus.Bounds) and
            ((Position.Y div Step)>0);
          CCorpusMenu.Popup(P.X,P.Y);
        end else CorpusPopupMenu.Popup(P.X,P.Y);
    end;

  if (Button = mbLeft) and FIsDragging then
  begin
    FIsDragging := False;
  end;
end;

procedure TDeviceEditorForm.MCorpusDeleteClick(Sender: TObject);
begin
  if FSelect is TContact then
    begin
      FCorpus.FContact.FreeItem(FSelect);
      SetContacts;
    end else
  if FSelect is TCorpusText then FCorpus.FText.FreeItem(FSelect)
    else Exit;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
  DrawCorpus;
end;

procedure TDeviceEditorForm.MCorpusParameterClick(Sender: TObject);
begin
  if FSelect=nil then exit;
  if FSelect is TContact then
    TContactParametersForm.Create_(FSelect as TContact,True,False).Release else
  if FSelect is TCorpusText then
    TTextParametersForm.Create_(FSelect as TCorpusText).Release else Exit;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
  DrawCorpus;
end;

procedure TDeviceEditorForm.MCorpusCutClick(Sender: TObject);
begin
  FSelect.CopyToClip;
  MCorpusDeleteClick(nil);
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.MCorpusCopyClick(Sender: TObject);
begin
  FSelect.CopyToClip;
end;

procedure TDeviceEditorForm.MTextParametersClick(Sender: TObject);
begin
  TTextParametersForm.Create_(FSelect as TCorpusText).Release;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
  DrawCorpus;
end;

procedure TDeviceEditorForm.MTextDeleteClick(Sender: TObject);
begin
  FCorpus.FText.FreeItem(FSelect);
  ButtonSaveCorpusClick(Self);
  DrawCorpus;
  //CorpusModified:=True;
end;

procedure TDeviceEditorForm.MDeleteClick(Sender: TObject);
begin
  FSelect:=ActiveContact;
  if Not Assigned(FSelect) then Exit;
  MCorpusDeleteClick(nil);
end;

procedure TDeviceEditorForm.MCutClick(Sender: TObject);
begin
  FSelect:=ActiveContact;
  if Not Assigned(FSelect) then Exit;
  MCorpusCutClick(nil);
end;

procedure TDeviceEditorForm.MCopyClick(Sender: TObject);
begin
  FSelect:=ActiveContact;
  if Not Assigned(FSelect) then Exit;
  MCorpusCopyClick(nil);
end;

procedure TDeviceEditorForm.MPasteClick(Sender: TObject);
Var
  S    : string;
  Side : byte;
  Y    : integer;
begin
  S:=GetNameFromClip;
  if S=cbCorpusText then
    begin
      FSelect:=TCorpusText.Create(FCorpus.Name,0,0,FCorpus);
      with TCorpusText(FSelect) do
        try
          CopyFromClip;
          FCorpus.FText.Add(FSelect);
          DrawCorpus;
          //CorpusModified:=True;
          ButtonSaveCorpusClick(Self);
        except
          Free; raise;
        end;
    end else
  if S=cbContact then
    begin
      if Not FCorpus.GetFreePlaceForContact(mtIn,Side,Y) then
        raise Exception.Create(Ph(phdeContactOutOfBounds));
      FSelect:=TContact.Create('',Side,Y,ctLine,mtIN,1,FCorpus);
      FSelect.CopyFromClip;
      FCorpus.FContact.Insert(ContactList.ItemIndex+1,FSelect);
      SetContacts;
      DrawCorpus;
      //CorpusModified:=True;
      ButtonSaveCorpusClick(Self);
      ButtonContact2IOClick(Self);
    end;
end;

procedure TDeviceEditorForm.CorpusEditorEnter(Sender: TObject);
begin
  FormResize(nil);
end;

procedure TDeviceEditorForm.CorpusControlChange(Sender: TObject);
Var I : integer;
begin
  I:=CorpusControl.ItemIndex;
  if Self.CorpusModified then
    if MessageDlg(Ph(phdeDeviceWasModified),mtConfirmation,[mbYes,mbNo],0)=mrYes
      then ButtonSaveCorpusClick(Sender);
  CorpusControl.ItemIndex:=I;
  with ActiveDevice do
    begin
      IsMain:=(CorpusControl.ItemIndex=0);
      Corpus.Free; Corpus:=nil;
      CIndex:=CorpusControl.ItemIndex-1;
      if Not IsMain then
        begin
          Corpus:=Scheme.Corpus[CIndex].CopyTo;
          Corpus.OldPos:=Corpus.Bounds.TopLeft;
          Corpus.Move(Round(Zoom*DefaultDeviceSize.Left),Round(Zoom*DefaultDeviceSize.Top));
        end;
    end;
  UpdateCorpusEditor;
  EditorControlChange(nil);
end;

Procedure TDeviceEditorForm.OpenCorpusEditor(Index : integer);
Var F : boolean;
begin
  with ActiveDevice do
    begin
      IsMain:=(Index=-1);
      CIndex:=Index;
      Corpus.Free;
      if IsMain then Corpus:=MCorpus.CopyTo
        else Corpus:=Scheme.Corpus[Index].CopyTo;
      Corpus.Color:=dcNormal;
      Corpus.OldPos:=Corpus.Bounds.TopLeft;
      Corpus.Move(DefaultDeviceSize.Left,DefaultDeviceSize.Top);
    end;
  EditorControl.ActivePage:=CorpusEditor;
  F:=True;
  EditorControlChanging(nil,F);
  if Not F then Exit;
  FCorpus:=nil;
  EditorControlChange(nil);
end;

{ for scheme }
Function  TDeviceEditorForm.GetElast : boolean;
begin
  Result:=ButtonElasticLine.Down;
end;

Procedure TDeviceEditorForm.SetElast(F : boolean);
begin
  ButtonElasticLine.Down:=F;
end;

Procedure TDeviceEditorForm.UpdateSchemeEditor;
begin
  FScheme:=ActiveDevice.Scheme;
  if Not Assigned(FScheme) then Exit;
  Zoom:=FScheme.Zoom;
//  if EditorControl.ActivePage<>SchemeEditor then Exit;
  FormResize(nil);
  SchemeModified:=FScheme.Modified;
  TNet(FScheme.Net).Elastic:=ButtonElasticLine.Down;
end;

Procedure TDeviceEditorForm.DrawScheme;
begin
  if Not Assigned(FScheme) then Exit;
  {$IFDEF DrawControl}
  Caption:=IntToStr(StrToInt(Caption)+1);
  {$ENDIF}
  if EditorControl.ActivePage<>SchemeEditor then Exit;
  SImage.Canvas.Font.Name :=fnContactName;
  //SImage.Clear(Palette[clSpace].Color);
  SImage.DrawGrid(Palette[clSpace].Color, Step, Zoom);

  FScheme.Draw(SImage,Palette);

  if (BlockRect.Right>-1) then
    Case Regime of
      rgBlock         : DrawBlock;
    end;
  if SelectLine then DrawLine;
  if FDevice.Count>0 then
    if Assigned(ActiveDevice.MessageView) then
      ActiveDevice.MessageView.Draw(SImage,Palette);
  {$IFNDEF NoUndo}
  with ActiveDevice.EditHistory do
    begin
      ButtonUndo.Enabled:=EnabledUndo;
      ButtonRedo.Enabled:=EnabledRedo;
    end;
  {$ENDIF}
end;

Procedure TDeviceEditorForm.DrawBlock;
Var
  R : TRect;
  M : TPenMode;
begin
  R:=BlockRect;
  if R.Top>R.Bottom then SwapInt(R.Top,R.Bottom);
  if R.Left>R.Right then Swapint(R.Left,R.Right);
  with SImage.Canvas do
    begin
      M       :=Pen.Mode;
      Pen.Mode:=pmXor;
      SImage.Rectangle(R,clWhite,clWhite);
      Pen.Mode:=M;
    end;
end;

Function  TDeviceEditorForm.GetRegime : integer;
begin
  if ButtonLine  .Down then Result:=rgLine
    else
  if ButtonBus   .Down then Result:=rgBus
    else
  if ButtonLines .Down then Result:=rgLines
    else
  if ButtonBuses .Down then Result:=rgBuses
    else
  if ButtonEraser.Down then Result:=rgErase
    else
  if ButtonBlock .Down then Result:=rgBlock
    else
  if ButtonText  .Down then Result:=rgText
    else Result:=rgNone;
end;

Procedure TDeviceEditorForm.SetRegime(R : integer);
begin
  BlockRect.Right:=-1; SelectLine:=False;
  Case R of
    rgNone  : ButtonNone  .Down:=True;
    rgLine  : ButtonLine  .Down:=True;
    rgBus   : ButtonBus   .Down:=True;
    rgLines : ButtonLines .Down:=True;
    rgBuses : ButtonBuses .Down:=True;
    rgErase : ButtonEraser.Down:=True;
    rgBlock : ButtonBlock .Down:=True;
    rgText  : ButtonText  .Down:=True;
  end;
  UpdateCursor;
  DrawScheme;
end;

procedure TDeviceEditorForm.SVScrollBarChange(Sender: TObject);
begin
  FNeedRedrawScheme := True;

  if not TimerSRenderer.Enabled then
    TimerSRenderer.Enabled := True;
    
  //DrawScheme;
end;

procedure TDeviceEditorForm.EditorControlChanging(Sender: TObject;
  var AllowChange: Boolean);
begin
  if EditorControl.ActivePage=SchemeEditor then
    ActiveDevice.Regime:=Regime
  else
    if Not Assigned(ActiveDevice.Scheme) then
      begin
        MyMessageDlg(Ph(phdeSchemeNotLoaded),mtInformation,[mbOk],0);
        AllowChange:=False;
      end
    else Regime:=ActiveDevice.Regime;
end;

procedure TDeviceEditorForm.NameControlChanging(Sender: TObject;
  var AllowChange: Boolean);
begin
  GetCorpusData;
  if EditorControl.ActivePage=SchemeEditor then ActiveDevice.ActivePage:=edScheme
    else ActiveDevice.ActivePage:=edCorpus;
  ActiveDevice.ScrollPos:=SImage.Delta;
end;

procedure TDeviceEditorForm.MSchemeParametersClick(Sender: TObject);
begin
  TSchemeParametersForm.Create_(FScheme,
    ActiveDevice.MCorpus.Project.ReadOnly).Release;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MSchemeTestEditorClick(Sender: TObject);
Var S : string;
begin
  S:=FScheme.TestFile;
  if S='' then
    if ChooseFile(Ph(phmfHOpen),Ph(phTestFileExtension),'*.TST',S,True) then
      begin
        S:=ExtractRelativePath(FScheme.Project.FileName,S);
        FScheme.TestFile:=S;
        //SchemeModified:=True;
        AutoSave;
      end else Exit;
  S:=SetRelativePath(ExtractFilePath(FScheme.Project.FileName),S);
  TextManager.OpenFromFile(S);
end;

// !!! функция не добавляет новый контакт на корпус, что приводит к не согласованности
// поэтому отключена
procedure TDeviceEditorForm.MSchemeNewInOutClick(Sender: TObject);
Var
  C : TIOContact;
  {$IFNDEF NoUndo}
  CC : TIOContact;
  {$ENDIF}
  P : TPoint;
begin
  P:=Position; PointToGrid(P,Step);
  C:=TIOContact.CreateFirst(Rect(P.X,P.Y,P.X+Step*2,P.Y+Step),FScheme);
  try
    TContactParametersForm.Create_(C,False,True).Release;
    FScheme.FContact.Add(C);
	SchemeModified:=True;
  except
    C.Free; raise;
  end;
  {$IFNDEF NoUndo}
  CC:=C.CopyTo;
  try
    ActiveDevice.AddToHistory(hnIO,TEHIOEdit.Create(C.IndexOf,nil,CC));
  except
    CC.Free; raise;
  end;
  {$ENDIF}
  DrawScheme;
end;

procedure TDeviceEditorForm.MSchemeNewDeviceClick(Sender: TObject);
Var
  C : TCorpus;
  P : TPoint;
begin
  C:=TCorpus.Create(Ph(phNewDeviceName),SetExt(FScheme.Project.NewFileName,CorpusExt),
    FScheme.Project.FileName,DefaultDeviceSize,FScheme);
  try
    P:=Position; PointToGrid(P,Step);
    FScheme.AddCorpusTo(P.X,P.Y,C,True);
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnCorpus,
      TEHCorpusEdit.Create(C.IndexOf,nil,C.CopyTo));
    {$ENDIF}
    //SchemeModified:=True;
    AutoSave;
    DrawScheme;
  except
    C.Free; raise;
  end;
  FScheme.Project.CreationFlags := FScheme.Project.CreationFlags or 2;
  DrawCorpus;
end;

procedure TDeviceEditorForm.MIOParametersClick(Sender: TObject);
Var
  P,OIO,NIO : TIOContact;
begin
  // !!! выключено редактирование параметров входных/выходных контактов на схеме
  exit;
  P:=TIOContact(FSelect);
  OIO:=P.CopyTo; NIO:=nil;
  try
    TContactParametersForm.Create_(Pointer(FSelect),True,True).Release;
    NIO:=P.CopyTo;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnIO,TEHIOEdit.Create(P.IndexOf,OIO,NIO));
    {$ENDIF}
    //SchemeModified:=True;
    AutoSave;
    DrawScheme;
  except
    OIO.Free;
    NIO.Free;
    raise;
  end;
end;

procedure TDeviceEditorForm.MIODeleteClick(Sender: TObject);
Var
  IO : TIOContact;
  I  : integer;
begin
  IO:=TIOContact(FSelect);
  I:=IO.IndexOf;
  FScheme.FContact.Delete(I); FSelect:=nil;
  {$IFNDEF NoUndo}
  ActiveDevice.AddToHistory(hnIO,TEHIOEdit.Create(I,IO,nil));
  {$ENDIF}
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MDeviceCorpusClick(Sender: TObject);
begin
  OpenCorpusEditor(FScheme.FCorpus.IndexOf(FSelect));
end;

procedure TDeviceEditorForm.MDeviceDeleteClick(Sender: TObject);
Var I : integer;
begin
  I:=FScheme.FCorpus.IndexOf(FSelect);
  with ActiveDevice do
    if CIndex>=I then
      begin
        IsMain:=True; CIndex:=-1;
        Corpus.Free;
        Corpus:=nil;
      end;
  {$IFNDEF NoUndo}
  ActiveDevice.AddToHistory(hnCorpus,
    TEHCorpusEdit.Create(TCorpus(FSelect).IndexOf,
    TCorpus(FSelect).CopyTo,nil));
  {$ENDIF}
  FScheme.FCorpus.FreeItem(FSelect);
  FSelect:=nil;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MDeviceSchemeClick(Sender: TObject);
Var
  C : TCorpus;
  S : string;
begin
  C:=TCorpus(FSelect);
  Case C.ModelTypeInt of
    dmScheme :
      begin
        if C.NotSave then
          raise Exception.Create(Ph(phdeDeviceNotSave));
{        if Not C.Project.ExistData(C.FileName) then
          ErrorBox(Format(Ph(phdeCorpusNotLoad),[C.Name,C.Project.FileName]),0)
        else}
          begin
//            if C.Reference then S:='' else
            S:=FScheme.FileName;
            OpenDeviceEditor(FScheme.Project.FileName,S,C.FileName,C.Name,
              FScheme.FCorpus.IndexOf(C));
          end;
      end;
  end;
end;

procedure TDeviceEditorForm.ButtonSaveSchemeClick(Sender: TObject);
begin
  if Not Assigned(FScheme) then Exit;
  if SchemeModified then FScheme.SaveTo;
  FScheme.Project.Save;
  SchemeModified:=FScheme.Modified;
end;

procedure TDeviceEditorForm.GetCorpusData;
Var
  D : TTime;
  S : string;
begin
  FCorpus.Name:=CEditName.Text;
  FCorpus.Comment:=CEditComment.Lines.Text;
  FCorpus.Parameters[dpHelpFile]:=CEditHelpFile.Text;
  try D:=EditDelay.Delay; except D:=1; end;
  if D<1 then D:=1;
  FCorpus.Delay:=D;
  DateTimeToString(S,'mmmm d,yyyy  tt',FCorpus.Time);
  CLabelModifiedStr.Caption:=S;
end;

procedure TDeviceEditorForm.ButtonSaveCorpusClick(Sender: TObject);
Var
  C,OC : TCorpus;
  S : string;
  D : comp;
  PS : TScheme;
begin
  FCorpus.Name:=CEditName.Text;
  FCorpus.Comment:=CEditComment.Lines.Text;
  FCorpus.Parameters[dpHelpFile]:=CEditHelpFile.Text;
  try D:=EditDelay.Delay; except D:=1; end;
  if D<1 then D:=1;
  FCorpus.Delay:=D;
  FCorpus.Time:=Now;
  DateTimeToString(S,'mmmm d,yyyy  tt',FCorpus.Time);
  CLabelModifiedStr.Caption:=S;
  if FCorpus.Reference then FCorpus.Save;
  if Not ActiveDevice.IsMain then
	begin
	  if FCorpus.Reference then
		begin
		  FCorpus.Save;
		  ReloadCorpus(FCorpus.Project,FCorpus.FileName);
//          RenameDevice(FCorpus.ProjectName,FScheme.FileName,FCorpus.FileName,FCorpus.Name);
		end;
	  C:=FCorpus.CopyTo;
	  try
		C.Move(FCorpus.OldPos.X,FCorpus.OldPos.Y);
		OC:=FScheme.Corpus[ActiveDevice.CIndex].CopyTo;
		try
		  FScheme.Corpus[ActiveDevice.CIndex]:=C;
		  C.Net:=TNet(FScheme.Net);
		  C.MakeHubs(FScheme.Net);
		  {$IFNDEF NoUndo}
		  if Not FCorpus.Reference then
			ActiveDevice.AddToHistory(hnCorpus,
			  TEHCorpusEdit.Create(ActiveDevice.CIndex,OC.CopyTo,C.CopyTo));
		  {$ENDIF}
		finally
		  OC.Free;
		end;
		//SchemeModified:=True;
                AutoSave;
		// Сообщим об изменении имени
		RenameDevice(FScheme.Project.FileName,
		  FScheme.FileName,FCorpus.FileName,FCorpus.Name);
	  except
		C.Free;
	  end;
	end
  else
	begin
	  PS:=ActiveDevice.PScheme;
	  if Assigned(PS) then
		begin
//          PS.Corpus[FCorpus.IndexOf]:=FCorpus.CopyTo;
		  try
			PS.Modified:=True;
			FCorpus.Move(FCorpus.OldPos.X,FCorpus.OldPos.Y);
			PS.SaveTo;
		  finally
			FCorpus.Move(DefaultDeviceSize.Left,DefaultDeviceSize.Top);
		  end;
		end
	  else
		begin
		  if Assigned(FScheme) then FScheme.Name:=FCorpus.Name;
		  FCorpus.Save;
		  if Assigned(FScheme) then FScheme.Name:=FCorpus.Name;
		end;
	  //ReloadCorpus(FCorpus.Project,FCorpus.FileName);
	  // Сообщим об изменении имени
	  if Assigned(ActiveDevice.PScheme) then
		RenameDevice(ActiveDevice.PScheme.Project.FileName,
		  ActiveDevice.ParentName,FCorpus.FileName,FCorpus.Name)
	  else
		RenameDevice(FCorpus.Project.FileName,
		  ActiveDevice.ParentName,FCorpus.FileName,FCorpus.Name);
	end;
  CorpusModified:=False;
  //UpdateCorpusEditor;

  // синхронизируем контакты на корпусе и на схеме
  //ButtonContact2IOClick(nil);
end;

Function TDeviceEditorForm.GetModified : boolean;
Var I : integer;
begin
  for I:=0 to FDevice.Count-1 do
	begin
	  Result:=Device[I].MCorpus.Modified;
      if Assigned(Device[I].Scheme) then
        Result:=Result or Device[I].Scheme.Modified;
      if Result then Exit;
    end;
  Result:=False;
end;

procedure TDeviceEditorForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
Var I : integer;
begin
  if (Action<>caFree) and (Action<>caHide) then Exit;
  if MainModified then { Not saved }
    Case MessageDlg(Ph(phdeDevicesWasModified),mtConfirmation,mbYesNoCancel,0) of
      mrYes :
        begin
          SaveAll;
          if MainModified then begin Action:=caNone; Exit; end;
        end;
      mrNo  :
        begin
          for I:=0 to FDevice.Count-1 do
          with Device[I] do
            begin
              MCorpus.Modified:=False;
              if Assigned(Scheme) then Scheme.Modified:=False;
              if Assigned(Corpus) then Corpus.Modified:=False;
            end;
          MainForm.Modified:=False;
        end;
      else begin Action:=caNone; Exit; end;
    end;
  Release;
end;

Procedure TDeviceEditorForm.SaveAll;
Var
  I : integer;
  C : TCorpus;
begin
  if ButtonSaveCorpus.Enabled
  then ButtonSaveCorpus.OnClick(nil);
  if ButtonSaveScheme.Enabled
  then ButtonSaveScheme.OnClick(nil);
  for I:=0 to FDevice.Count-1 do
    begin
      if Device[I].MCorpus.Modified then Device[I].MCorpus.Save;
      if Assigned(Device[I].Scheme) then
      with Device[I].Scheme do
        begin
          if Assigned(Device[I].Corpus) then
          if Device[I].Corpus.Modified then
            begin
              C:=Device[I].Corpus.CopyTo;
              try
                C.Move(Device[I].Corpus.OldPos.X,
                  Device[I].Corpus.OldPos.Y);
                Corpus[Device[I].CIndex]:=C;
                Device[I].Scheme.Modified:=True;
                C.MakeHubs(Net);
                // Сообщим об изменении имени
                if Not C.NotSave then
                  RenameDevice(ProjectName,FileName,
                    Device[I].Corpus.FileName,
                    Device[I].Corpus.Name);
                Device[I].Corpus.Modified:=False;
             except
               C.Free;
             end;
           end;
          if Device[I].Scheme.Modified
          then SaveTo;
        end;
    end;
  CorpusModified:=FCorpus.Modified;
  if Assigned(FScheme) then
    SchemeModified:=FScheme.Modified;
  DrawCorpus; DrawScheme;
end;

procedure TDeviceEditorForm.FormDestroy(Sender: TObject);
begin
  UnRegisterForm(FFC);
  Application.OnIdle:=FOnIdle;
  Application.UnhookMainWindow(HandleEvent);
  FDevice.Free;
  DeviceEditor:=nil;
end;

procedure TDeviceEditorForm.ReSize(I : integer);
var
  Im         : TImageWithScroll;
  ScrollMult : double;
  NewZoom    : double;
begin
If(not Active) then exit;
CancelDrag;
BlockRect.right:=-1;
ScrollMult:=0;
if EditorControl.ActivePageIndex=0 then Im:=CImage else Im:=SImage;
if(corpusModified=true) then
   ButtonSaveCorpusClick(Self);
NewZoom:=Zoom+ZoomFactor*I;
with ActiveDevice.Scheme do
begin
 if (NewZoom>=1.0)and(NewZoom<=4.0) then
  begin
   ScrollMult:=NewZoom/Zoom;
   ActiveDevice.MCorpus.ReSize(NewZoom,Zoom);
   ReSizeToN(I);
   {$IFNDEF NoUndo}
        ActiveDevice.AddToHistory(hnSchemeZoomChange,
        TEHSchemeZoomChange.Create(Zoom-ZoomFactor*I,Zoom));
   {$ENDIF}
  end;
end;

if(ScrollMult<>0) then
  begin
   if(ScrollMult>1) then
      begin
        Im.HorScrollBar.Max:=Round(Im.HorScrollBar.Max*ScrollMult);
        Im.VerScrollBar.Max:=Round(Im.VerScrollBar.Max*ScrollMult);
      end;
    Im.HorScrollBar.Position:=Round(Im.HorScrollBar.Position*ScrollMult);
    Im.VerScrollBar.Position:=Round(Im.VerScrollBar.Position*ScrollMult);
    if (ScrollMult<1) then
       begin
         Im.HorScrollBar.Max:=Round(Im.HorScrollBar.Max*ScrollMult);
         Im.VerScrollBar.Max:=Round(Im.VerScrollBar.Max*ScrollMult);
       end;
  end;
  
Zoom:=FScheme.Zoom;
DrawScheme;
if(Im=CImage)then CorpusControlChange(CorpusControl);
end;

Procedure TDeviceEditorForm.CloseDeviceEditorsAllways(Index : integer; aQ : boolean);
Var I : integer;
begin
  if aQ then
    if CorpusModified or SchemeModified then
      Case MyMessageDlg(Ph(phdeDeviceWasModified),mtConfirmation,[mbYes,mbNo],0) of
        mrYes :
          begin
            ButtonSaveCorpusClick(Self);
            ButtonSaveSchemeClick(Self);
          end;
      end;
  FDevice.AtFree(Index);
  with NameControl do
    begin
      I:=TabIndex;
      Tabs.Delete(Index);
      if Tabs.Count=0 then Self.Hide
        else
          begin
            Dec(I);
            if I<0 then I:=0;
            TabIndex:=I;
            NameControlChange(nil);
          end;
    end;
end;

Procedure TDeviceEditorForm.CloseDeviceEditors(Index : integer);
Var I : integer;
begin
  if CorpusModified or SchemeModified then
    Case MyMessageDlg(Ph(phdeDeviceWasModified),mtConfirmation,[mbYes,mbNo,mbCancel],0) of
      mrYes :
        begin
          ButtonSaveCorpusClick(Self);
          ButtonSaveSchemeClick(Self);
        end;
      mrNo :
        with Device[Index] do
          begin
            FCorpus.Modified:=False;
            if Assigned(FScheme) then FScheme.Modified:=False;
            CorpusModified:=False;
            SchemeModified:=False;
          end;
      else Exit;
    end;
  FDevice.AtFree(Index);
  with NameControl do
    begin
      I:=TabIndex;
      Tabs.Delete(Index);
      if Tabs.Count=0 then Self.Release
        else
          begin
            Dec(I);
            if I<0 then I:=0;
            TabIndex:=I;
            NameControlChange(nil);
          end;
    end;
end;

Function  TDeviceEditorForm.HandleEvent(var Message: TMessage) : boolean;

  Function aCloseAll : boolean;
  Var I : integer;
  begin
    Result:=False;
    for I:=FDevice.Count-1 downto 0 do
      begin
        CloseDeviceEditors(I);
        if NameControl.Tabs.Count-1>=I then Exit;
      end;
    Result:=True;
    Release;
  end;

  Function  aIsOpenProjectEditor(P : TProject) : integer;
  Var
    I,J : integer;
    S : TScheme;
  begin
    for I:=0 to FDevice.Count-1 do
      begin
        Result:=I;
        if Device[I].MCorpus.Project=P then Exit;
        S:=Device[I].Scheme;
        if Assigned(S) then
          for J:=0 to S.CountCorpus-1 do
            if S.Corpus[J].Project=P then Exit;
      end;
    Result:=-1;
  end;

  Procedure aCloseProjectEditors(P : TProject);
  Var I : integer;
  begin
    repeat
      I:=aIsOpenProjectEditor(P);
      if I<0 then Break;
      CloseDeviceEditorsAllways(I,True);
    until False;
    if NameControl.Tabs.Count=0 then Release;
  end;

  Function aIsOpenEditor(ProjectName,ParentName,FileName : string;
             Active : boolean) : boolean;
  Var I : integer;
  begin
    FileName:=SetExt(FileName,CorpusExt);
    for I:=0 to FDevice.Count-1 do
      if IsEqualProject(Device[I].MCorpus.ProjectName,ProjectName) and
        (Device[I].MCorpus.FileName=FileName) then
        begin
{          if Length(ParentName)>0 then
            if Device[I].ParentName<>ParentName then Continue;}
          Result:=True;
          if Active then
            begin
              NameControl.TabIndex:=I;
              NameControlChange(nil);
              ShowWindow(Self);
            end;
          Exit;
        end;
    Result:=False;
  end;

  Function aIsOpenEditorDel(P : TProject; FileName : string) : boolean;
  Var I : integer;
  begin
    FileName:=SetExt(FileName,CorpusExt);
    for I:=0 to FDevice.Count-1 do
      if (Device[I].MCorpus.Project=P) and (Device[I].MCorpus.FileName=FileName) then
        begin
          Result:=True;
          NameControl.TabIndex:=I;
          NameControlChange(nil);
          Exit;
        end;
    Result:=False;
  end;

  Procedure aRefreshTitle(Project : TProject; FileName,NewName : string);
  Var I : integer;
  begin
    FileName:=SetExt(FileName,CorpusExt);
    for I:=0 to FDevice.Count-1 do
      with Device[I] do
        if (MCorpus.Project=Project) and (MCorpus.FileName=FileName) then
          begin
            MCorpus.Name:=NewName;
            if Assigned(Scheme) then Scheme.Name:=NewName;
            NameControl.Tabs[I]:=NewName;
          end;
    Result:=False;
  end;

  Procedure aChangeCorpusName(P : TProject; aParentName,aFileName,NewName : string);
  Var I,J : integer;
  begin
    aFileName:=SetExt(aFileName,SchemeExt);
    for I:=0 to FDevice.Count-1 do
      with Device[I] do
        if Assigned(Scheme) then
          if Scheme.Project=P then
            if Scheme.FileName=aParentName then
              begin
                for J:=0 to Scheme.CountCorpus-1 do
                  if Scheme.Corpus[J].FileName=aFileName then
                    begin
                      Scheme.Corpus[J].Name:=NewName;
                      if ActiveDevice=Device[I] then
                        CorpusControl.Items[J+1]:=NewName;
                    end;
              end
            else
              if Scheme.FileName=aFileName then
                begin
                  Scheme.Name:=NewName;
                  MCorpus.Name:=NewName;
                  if FCorpus=MCorpus then CEditName.Text:=NewName;
                  NameControl.Tabs[I]:=NewName;
                end;
  end;

  Procedure aReDraw;
  Var I,J : integer;
  begin
    for I:=0 to FDevice.Count-1 do
      with Device[I] do
        begin
          if Assigned(MCorpus) then MCorpus.ClearImage;
          if Assigned(Corpus) then Corpus.ClearImage;
          if Assigned(Scheme) then
            for J:=0 to Scheme.CountCorpus-1 do
              Scheme.Corpus[J].ClearImage;
        end;
    DrawCorpus;
    DrawScheme;
  end;

  Procedure aResave(P : TProject; FileName : string);
  Var I : integer;
  begin
    for I:=0 to FDevice.Count-1 do
      with Device[I] do
        if Assigned(Scheme) then
          if (Scheme.Project=P) and (Scheme.FileName=FileName) then
            Scheme.Reload:=True;
  end;

  Procedure aChangeNone;
  Var I : integer;
  begin
    for I:=0 to FDevice.Count-1 do
      with Device[I] do
        begin
          if Assigned(Scheme) then Scheme.Modified:=False;
          if Assigned(Corpus) then Corpus.Modified:=False;
        end;
    SchemeModified:=False;
    CorpusModified:=False;
  end;

  Procedure aReloadCorpus(aProject : TProject; aFileName : string);
  Var
    I,J : integer;
    C,CC : TCorpus;
    S    : TScheme;
    P    : pointer;
  begin
    for I:=0 to FDevice.Count-1 do
      with Device[I] do
        begin
          if (MCorpus.Project=aProject) and (MCorpus.FileName=aFileName) then
            begin
              if Assigned(PScheme) then
                begin
                  S:=ProjectInspector.LoadScheme(PScheme.Project,'',PScheme.FileName);
                  P:=PScheme; PScheme:=S; S:=P;
                  MCorpus:=PScheme.Corpus[MCorpus.IndexOf];
                  MCorpus.OldPos:=MCorpus.Bounds.TopLeft;
                  MCorpus.Move(DefaultDeviceSize.Left,DefaultDeviceSize.Top);
                  S.Free;
                end
              else
                begin
                  C:=ProjectInspector.LoadCorpus(MCorpus.Project,MCorpus.FileName);
                  if Assigned(C) then
                    try
                      CC:=MCorpus; MCorpus:=C; C:=CC;
                    finally C.Free;
                    end;
                end;
              if IsMain then
                UpdateCorpusEditor;
            end;
          if Assigned(Scheme) then
            for J:=0 to Scheme.CountCorpus-1 do
              begin
                C:=Scheme.Corpus[J];
                if C.Project<>aProject then Continue;
                if C.FileName<>aFileName then Continue;
                if C.Reference then Scheme.UpdateReference(C);
              end;
        end;
  end;

begin
  MainForm.ModeID:='TDeviceEditorForm.HandleEvent';
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then
    begin MainForm.ModeID:='TDeviceEditorForm.HandleEvent Done'; Exit; end;
  Case Message.MSG of
    cmCloseAll :
      if Not aCloseAll then
        begin
          Message.Result:=1;
          Result:=True;
        end;
    cmIsOpenEditors  :
      begin
        Result:=True;
        Message.Result:=1;
      end;
    cmReloadCorpus   :
      with TPointers(Message.WParam) do
        aReloadCorpus(TProject(Item[0]),PString(Item[1])^);
    cmReloadPhrase   : LoadPhrase;
    cmSaveAll_Editor : SaveAll;
    cmChangeNone     : aChangeNone;
    cmReDraw         : aReDraw;
    cmIsAllSave :
      begin
        Result:=MainModified;
        if Result then Message.Result:=1;
      end;
    cmCloseProjectEditors :
      aCloseProjectEditors(TProject(Message.WParam));
    cmResave :
      with TPointers(Message.WParam) do
        aResave(TProject(Item[0]),PString(Item[1])^);
    cmIsOpenProjectEditor :
      begin
        Result:=aIsOpenProjectEditor(TProject(Message.WParam))>=0;
        if Result then Message.Result:=1;
      end;
    cmIsOpenEditor :
      begin
        with TPointers(Message.WParam) do
          Result:=aIsOpenEditor(PString(Item[0])^,ChangeFileExt(PString(Item[1])^,SchemeExt),
            PString(Item[2])^,Boolean(Item[3]));
        if Result then
          Message.Result:=Longint(Self);
      end;
    cmIsOpenEditorForDel :
      begin
        with TPointers(Message.WParam) do
          Result:=aIsOpenEditorDel(TProject(Item[0]),PString(Item[1])^);
        if Result then
          Message.Result:=Longint(Self);
      end;
    cmRefreshTitle :
      with RChangeName(Pointer(Message.WParam)^) do
        aRefreshTitle(Project,FileName,NewName);
    cmChangeCorpusName :
      with TPointers(Message.WParam) do
        aChangeCorpusName(TProject(Item[0]),PString(Item[1])^,
          PString(Item[2])^,PString(Item[3])^);
    cmModeChange : ChangeMode;
  end;
  MainForm.ModeID:='TDeviceEditorForm.HandleEvent Done';
end;

Procedure TDeviceEditorForm.ChangeMode;
begin
  ButtonRun  .Enabled:=(ViewMode in [vmEdit]);
  ButtonTrace.Enabled:=(ViewMode in [vmEdit]);
  ButtonCheck.Enabled:=(ViewMode in [vmEdit]);
//  ReadOnly           :=(ViewMode<>vmEdit);
end;

// при изменении имени корпуса отбрасываем ненужные пробелы
procedure TDeviceEditorForm.CEditNameChange(Sender: TObject);
begin
	CEditName.Text := Trim(CEditName.Text);
	CorpusModified := True;
        //ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.CEditCommentChange(Sender: TObject);
begin
  CorpusModified:=True;
  //ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.ButtonElasticLineClick(Sender: TObject);
begin
  if Sender<>ButtonElasticLine then
    ButtonElasticLine.Down:=Not ButtonElasticLine.Down;
//  TNet(FScheme.Net).Elastic:=ButtonElasticLine.Down;
  FScheme.MakeHubs;
end;

Procedure TDeviceEditorForm.DrawLine;
Var
  I : TPenMode;
  C : TColor;
  H : integer;
  Step,Step2,Step4 : integer;
begin
Step:=FScheme.Step;
    Step2:=FScheme.Step2;
    Step4:=FScheme.Step4;
  with SImage do
    begin
      I:=Canvas.Pen.Mode;
      Canvas.Pen.Mode:=pmXor;
      C:=clRed;
      H:=Step div 2;
      if LineDir=drUp then
        begin
          Line(BlockRect.Left+H,BlockRect.Top+H,
            BlockRect.Left+H,BlockRect.Bottom+H,C);
          Line(BlockRect.Left+H,BlockRect.Bottom+H,
            BlockRect.Right+H,BlockRect.Bottom+H,C);
        end
      else
        begin
          Line(BlockRect.Left+H,BlockRect.Top+H,
            BlockRect.Right+H,BlockRect.Top+H,C);
          Line(BlockRect.Right+H,BlockRect.Top+H,
            BlockRect.Right+H,BlockRect.Bottom+H,C);
        end;
      Canvas.Pen.Mode:=I;
    end;
end;

procedure TDeviceEditorForm.SImageMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var
  P : TPoint;
  Pos : TPoint;
  
  Function  aGetMenu(X,Y : integer) : TPopupMenu;
  Var
    I     : integer;
    Event : string;
    P     : TPoint;
  begin
    if (Regime=rgBlock) and (BlockRect.Right>=0) then
      if PointInRect(Position,NormalRect(BlockRect)) then
        begin
          Result:=BlockPopupMenu;
          Exit;
        end;
    Event:=FScheme.Parameters[dpEvent];
    for I:=1 to Length(Event) do
      Case Event[I] of
        epDevice :
          begin
            FSelect:=FScheme.GetCorpusByXY(X,Y);
            if Assigned(FSelect) then
              begin
                Result:=SCorpusPopupMenu;
                Exit;
              end;
          end;
        epInOut  :
          begin
            FSelect:=FScheme.GetIOContactByXY(X,Y);
            if Assigned(FSelect) then
              begin Result:=IOPopupMenu; Exit; end;
          end;
      end;

    P:=Position;
    for I:=0 to fScheme.fItems.Count-1 do
      if TSchemeItem(fScheme.fItems.List[I]).CheckCursorType(P)<>crNone then
        abort;

    FSelect:=FScheme;
    Result:=SchemePopupMenu;
  end;
begin
  Position.X:=X+SImage.Delta.X; Position.Y:=Y+SImage.Delta.Y;
  if ReadOnly then Exit;
  { Popup menu }
  if Button=mbRight then
    begin
      if SelectLine then
        begin Regime:=Regime; Exit; end;
      P:=SImage.ClientToScreen(Point(X,Y));
      aGetMenu(Position.X,Position.Y).Popup(P.X,P.Y);
    end;

  if (Button = mbLeft) and FIsDragging then
  begin
    FIsDragging := False;

    if (FIsMaybeClick) then begin
      Pos:=Position;
      Dec(Pos.X,Step4); Dec(Pos.Y,Step4);
      IntToGrid(Pos.X,Step);
      IntToGrid(Pos.Y,Step2);
      TNet(FScheme.Net).ResetPoint(Pos);
      ActiveDevice.Scheme.MakeHubs;
      //SchemeModified:=True;
      AutoSave;
      DrawScheme;
    end;

  end;
end;

Procedure TDeviceEditorForm.UpdateCursor;
  Function aGetCursor(X,Y : integer) : TCursor;
  Var
    I : integer;
    Event : string;
    P : TPoint;
    C : TContact;
  begin
    Event:=FScheme.Parameters[dpEvent];
    FSelect:=nil;
    for I:=1 to Length(Event) do
      begin
        case Event[I] of
          epDevice : FSelect:=FScheme.GetCorpusByXY2(X,Y);
          epInOut  : FSelect:=FScheme.GetIOContactByXY(X,Y);
        end;
        if Assigned(FSelect) then Break;
      end;
    if Assigned(FSelect) then
      begin
        Result:=crMove;
        if FSelect is TIOContact then
          with TIOContact(FSelect).Bounds do
            if PointInRect(Point(X,Y),Rect(Right-2,Top,Right,Bottom)) then
              Result:=crSizeWE;
      end
    else
      begin
        P:=Point(X,Y);
        for I:=0 to fScheme.fItems.Count-1 do
          begin
            Result:=TSchemeItem(fScheme.fItems.List[I]).CheckCursorType(P);
            if Result<>crNone then exit;
          end;
        Result:=crIntersect;
      end;
  end;
  Function aMakeCursor : TCursor;
  begin
    Result:=crIntersect;
    Case Regime of
      rgNone,rgText : Result:=aGetCursor(Position.X,Position.Y);
      rgLine,rgBus : Result:=crIntersect;
      rgBlock :
        if BlockRect.Right>-1 then
          begin
            if IntInRange(Position.X-BlockRect.Right,-Step,Step) and
              IntInRange(Position.Y-BlockRect.Bottom,-Step,Step) then
              Result:=crSizeNWSE else
            if PointInRect(Position,BlockRect) then
              Result:=crMove;
          end;
      rgErase : Result:=crEraser;
    end;
  end;
begin
  if ReadOnly then Exit;
  SImage.Cursor:=aMakeCursor;
  case Regime of
    rgLines,rgBuses :
      if SelectLine then
        begin
          DrawLine;
          BlockRect.BottomRight:=Position;
          Dec(BlockRect.Bottom,Step4); Dec(BlockRect.Right,Step4);
          IntToGrid(BlockRect.Right,Step);
          IntToGrid(BlockRect.Bottom,Step2);
          if LineDir=drUp then
            begin
              if Sign(BlockRect.Bottom-BlockRect.Top)=0 then LineDir:=drLeft;
            end
          else
            if Sign(BlockRect.Right-BlockRect.Left)=0 then LineDir:=drUp;
          DrawLine;
        end;
  end;
end;

procedure TDeviceEditorForm.SImageMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var
  aCurrentMousePos: TPoint;
  aDeltaX, aDeltaY: Integer;
begin
  Position.X:=X+SImage.Delta.X; Position.Y:=Y+SImage.Delta.Y;
  UpdateCursor;

  if FIsDragging then
  begin
    aCurrentMousePos := Mouse.CursorPos;

    aDeltaX := aCurrentMousePos.X - FStartMousePos.X;
    aDeltaY := aCurrentMousePos.Y - FStartMousePos.Y;

    if (FIsMaybeClick) and
      ((Abs(aDeltaX) > GetSystemMetrics(SM_CXDRAG)) or
       (Abs(aDeltaY) > GetSystemMetrics(SM_CXDRAG))) then
    begin
      FIsMaybeClick := False;
      FStartMousePos := aCurrentMousePos;
    end;

    if (not FIsMaybeClick) then
    begin
      SHScrollBar.Position := FStartScrollPos.X - aDeltaX;
      SVScrollBar.Position := FStartScrollPos.Y - aDeltaY;
    end;

  end;

{  if Assigned(FSelect) and (FSelect is TCorpus) then
    SImage.Hint:=(FSelect as TCorpus).Comment
  else
    begin SImage.Hint:=''; Application.CancelHint; end;
}
end;

procedure TDeviceEditorForm.SImageStartDrag(Sender: TObject;
  var DragObject: TDragObject);
var
 Step,Step2,Step4 : integer;
  Procedure aMoveBlock; forward;
  function  aFindItem : boolean;
  var
    I : integer;
    Cur : TCursor;
    P : TPoint;
  begin
    P:=Position;
    for I:=0 to fScheme.fItems.Count-1 do
      begin
        fSelect:=fScheme.fItems.List[I];
        Cur:=TSchemeItem(fSelect).CheckCursorType(P);
        if Cur<>crNone then
          begin
            if (Cur = crSizeAll) and (GetKeyState(VK_CONTROL) and $80000000 <>0) then
              begin
                BlockRect := TSchemeItem(fSelect).Bounds;
                InflateRect(BlockRect,1,1);
                aMoveBlock;
                Result := True;
                exit;
              end;
            DragObject:=TDragObjectAuto.Create(dnItemMove,Cur,fSelect,False);
            TDragObjectAuto(DragObject).MemoryRect:=TSchemeItem(fSelect).Bounds;
            TDragObjectAuto(DragObject).Delta:=P;
            Result:=True;
            exit;
          end;
      end;
    fSelect:=nil;
    Result:=False;
  end;
  Procedure aInitDrag(X,Y : integer);
  Var
    I     : integer;
    Event : string;
    P     : TPoint;
    H     : THub;
    C     : TConnect;
  begin
    Event:=FScheme.Parameters[dpEvent];
    for I:=1 to Length(Event) do
      Case Event[I] of
        epDevice :
          begin
            FSelect:=FScheme.GetCorpusByXY(X,Y);
            if Assigned(FSelect) then
              begin
//                (FSelect as TCorpus).Color:=dcDrag;
                if ssCtrl in FShift then
                  begin
                    MDeviceCopyClick(nil);
                    MSchemePasteClick(nil);
                    FSelect:=FScheme.Corpus[FScheme.CountCorpus-1];
                  end;
                DragObject:=TDragObjectAuto.Create(dnCorpusMove,crMove,FSelect,False);
                P:=(FSelect as TCorpus).Bounds.TopLeft;
                with TDragObjectAuto(DragObject) do
                  begin
                    Delta:=Point(Position.X-P.X,Position.Y-P.Y);
                    MemoryRect.TopLeft:=P;
                    MemoryScroll:=SImage.Delta;
                    MemoryObj:=TNet(FScheme.Net).CopyTo;
                  end;
                Exit;
              end;
          end;
        epInOut  :
          begin
            FSelect:=FScheme.GetIOContactByXY(X,Y);
            if Assigned(FSelect) then
              begin
//                (FSelect as TIOContact).Color:=dcDrag;
                with TIOContact(FSelect).Bounds do
                  if PointInRect(Point(X,Y),Rect(Right-2,Top,Right,Bottom)) then
                    DragObject:=TDragObjectAuto.Create(dnIOSize,crSizeWE,FSelect,False)
                  else
                    DragObject:=TDragObjectAuto.Create(dnIO,crMove,FSelect,False);
                P:=(FSelect as TIOContact).Bounds.TopLeft;
                with TDragObjectAuto(DragObject) do
                  begin
                    Delta:=Point(Position.X-P.X,Position.Y-P.Y);
                    MemoryRect:=(FSelect as TIOContact).Bounds;
                    MemoryObj :=TNet(FScheme.Net).CopyTo;
                    MemoryScroll:=SImage.Delta;
                  end;
                Exit;
              end;
          end;
        epLine :
          begin
            P:=Position; Dec(P.X,Step4); Dec(P.Y,Step4);
            PointToGrid(P,Step2);
            TNet(FScheme.Net).EnabledAll;
            if Not TNet(FScheme.Net).FindLine(P,H,C) then Continue;
            if Assigned(C) then
              begin
                DragObject:=TDragObjectAuto.Create(dnLineMove,crMove,C,False);
                TDragObjectAuto(DragObject).Delta:=
                  Point(Position.X-C.H1.Position.X,Position.Y-C.H1.Position.Y);
              end
            else
              begin
                DragObject:=TDragObjectAuto.Create(dnPointMove,crMove,H,False);
                TDragObjectAuto(DragObject).Delta:=P;
              end;
            with TDragObjectAuto(DragObject) do
              begin
                MemoryObj:=TNet(FScheme.Net).CopyTo;
                MemoryScroll:=SImage.Delta;
              end;
            Exit;
          end;
      end;
    aFindItem;
  end;
  Procedure aDrawLine;

  begin

    DragObject:=TDragObjectAuto.Create(dnLineDraw,crIntersect,nil,False);
    BlockRect.BottomRight:=Position;
    Dec(BlockRect.Bottom,Step4); Dec(BlockRect.Right,Step4);
    IntToGrid(BlockRect.Right,Step);
    IntToGrid(BlockRect.Bottom,Step2);

    BlockRect.TopLeft:=BlockRect.BottomRight;
    DrawLine; SelectLine:=True;
  end;
  Procedure aEraseLines;
  begin
    DragObject:=TDragObjectAuto.Create(dnEraser,crEraser,nil,False);
    with TDragObjectAuto(DragObject) do
      begin
        MemoryObj:=TNet(FScheme.Net).CopyTo;
        MemoryScroll:=SImage.Delta;
      end;
  end;
  Procedure aSelectBlock(aContinue : boolean);
  begin
    DragObject:=TDragObjectAuto.Create(dnBlockSelect,crSizeNWSE,nil,False);
    BlockRect.BottomRight:=Position;
    PointToGrid(BlockRect.BottomRight,Step);
    if Not aContinue then BlockRect.TopLeft:=BlockRect.BottomRight;
    DrawScheme;
  end;
  Procedure aMoveBlock;
  Var
    B : TBlock;
  begin
    if IntInRange(Position.X-BlockRect.Right,-Step,Step) and
      IntInRange(Position.Y-BlockRect.Bottom,-Step,Step) then
      aSelectBlock(True) else
    if PointInRect(Position,BlockRect) then
      begin
        BlockRect:=NormalRect(BlockRect);
        OldBlockRect:=BlockRect;
        B:=TBlock.Create(BlockRect,FScheme);
        try
          B.Assign(ElasticLine);
          DragObject:=TDragObjectAuto.Create(dnBlockMove,crMove,B,True);
          with TDragObjectAuto(DragObject) do
            begin
              Delta:=Point(Position.X-BlockRect.Left,
                Position.Y-BlockRect.Top);
              MemoryObj:=TNet(FScheme.Net).CopyTo;
              MemoryScroll:=SImage.Delta;
            end;
        except
          B.Free; raise;
        end;
      end
    else aSelectBlock(False);
  end;
  Procedure aDrawLineR;
  Var
    LT : byte;
    ONet : TNet;
  begin
    if Not SelectLine then { Нет стартовой точки }
      begin
        BlockRect.BottomRight:=Position;
        Dec(BlockRect.Bottom,Step4); Dec(BlockRect.Right ,Step4);
        IntToGrid(BlockRect.Right,Step);
        IntToGrid(BlockRect.Bottom,Step2);
        BlockRect.TopLeft:=BlockRect.BottomRight;
        SelectLine:=True; DrawLine;
      end
    else
      begin
        DrawLine;
        BlockRect.BottomRight:=Position;
        Dec(BlockRect.Bottom,Step4); Dec(BlockRect.Right ,Step4);
        IntToGrid(BlockRect.Right,Step);
        IntToGrid(BlockRect.Bottom,Step2);
        if EqualPoint(BlockRect.TopLeft,BlockRect.BottomRight) then
          begin
            DrawLine; Exit;
          end;
        if LineDir=drUp then
          begin
            if Sign(BlockRect.Bottom-BlockRect.Top)=0 then LineDir:=drLeft;
          end
        else
          if Sign(BlockRect.Right-BlockRect.Left)=0 then LineDir:=drUp;
        Case Regime of
          rgLines : LT:=ltLine;
          rgBuses : LT:=ltBus;
          else begin DrawLine; Exit; end;
        end;
        if (BlockRect.Top<>BlockRect.Bottom) or
          (BlockRect.Left<>BlockRect.Right) then
          begin
            ONet:=TNet(FScheme.Net).CopyTo;
            try
              if LineDir=drUp then
                begin
                  if BlockRect.Top<>BlockRect.Bottom then
                    begin
                      TNet(FScheme.Net).SetLine(
                        Rect(BlockRect.Left,BlockRect.Top,
                          BlockRect.Left,BlockRect.Bottom),LT,'','');
                    end;
                  BlockRect.Top:=BlockRect.Bottom;
                end
              else
                begin
                  if BlockRect.Left<>BlockRect.Right then
                    TNet(FScheme.Net).SetLine(
                      Rect(BlockRect.Left,BlockRect.Top,
                        BlockRect.Right,BlockRect.Top),LT,'','');
                  BlockRect.Left:=BlockRect.Right;
                end;
              {$IFNDEF NoUndo}
              ActiveDevice.AddToHistory(hnNet,TEHNet.Create(
                ONet.CopyTo,TNet(FScheme.Net).CopyTo));
              {$ENDIF}
            finally
              ONet.Free;
            end;
          end;
        FScheme.MakeHubs;
        //SchemeModified:=True;
        AutoSave;
        DrawScheme;
      end;
  end;

  procedure aNewText;
  var
    Item : TSchemeText;
  begin
    aInitDrag(Position.X,Position.Y);
    if DragObject<>nil then exit;

    Item:=TSchemeText.Create;
    fScheme.fItems.Add(Item);
    Item.Bounds:=Rect(Position.X,Position.Y,Position.X+Step,Position.Y+Step);
    fSelect:=Item;

    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnSchemeItemChange,TEHSchemeItemChange.Create(
      fScheme.fItems.IndexOf(Item),nil,Item.CopyTo));
    {$ENDIF}


    SImage.Cursor:=crSizeBottomRight;
    DragObject:=TDragObjectAuto.Create(dnItemMove,crSizeBottomRight,Item,False);
    TDragObjectAuto(DragObject).MemoryRect:=Item.Bounds;
    TDragObjectAuto(DragObject).Delta:=Point(0,0);
  end;

begin
   Step:=FScheme.Step;
    Step2:=FScheme.Step2;
    Step4:=FScheme.Step4;
  // StartScheme:=True;
  if ReadOnly then Exit;
  FScheme.MakeHubs;
  Case Regime of
    rgNone          : aInitDrag(Position.X,Position.Y);
    rgLine,rgBus    : aDrawLine;
    rgErase         : aEraseLines;
    rgBlock         : if BlockRect.Right>-1 then aMoveBlock else aSelectBlock(False);
    rgLines,rgBuses : aDrawLineR;
    rgText          : aNewText;
  end;
  if Not Assigned(DragObject) then Abort
    else
      begin
        if DragObject is TDragObjectAuto then
          TDragObjectAuto(DragObject).MemoryScroll:=SImage.Delta;
      end;
end;

procedure TDeviceEditorForm.SImageDragOver(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
Var
  R    : TRect;
  OP,P : TPoint;
  C,CT    : TCorpus;
  IO   : TIOContact;
  F    : boolean; { ReDraw }
  DragName : string;
  I        : integer;
  Cn       : TConnect;
  H        : THub;
  PTR      : pointer;
  Step,Step2,Step4 : integer;
  Procedure aEraser;
  var
    I : integer;
    H : THub;
    C : TConnect;
    P : TPoint;
    ONet : TNet;
    Item : TSchemeItem;
  begin
    P:=Position;
    Dec(P.X,Step4); Dec(P.Y,Step4);
    PointToGrid(P,Step2);
    SchemeModified:=True;
    F:=True;
    with TNet(FScheme.Net) do
      begin
        EnabledAll;
        if FindLine(P,H,C) then
          begin
            ONet:=TNet(FScheme.Net).CopyTo;
            try
              if Assigned(C) then C.Disconnect
                else FHub.FreeItem(H);
              PackPoints;
              {$IFNDEF NoUndo}
              ActiveDevice.AddToHistory(hnNet,TEHNet.Create(ONet.CopyTo,
                TNet(FScheme.Net).CopyTo));
              {$ENDIF}
            finally
              ONet.Free;
            end;
            exit;
          end;
      end;
    P:=Position;
    for I:=0 to fScheme.fItems.Count-1 do
      begin
        Item:=fScheme.fItems.List[I];
        if Item.CheckCursorType(P)<>crNone then
          begin
            {$IFNDEF NoUndo}
            ActiveDevice.AddToHistory(hnSchemeItemChange,TEHSchemeItemChange.Create(
              I,
              Item.CopyTo,
              nil));
            {$ENDIF}
            fScheme.fItems.AtFree(I);
          end;
      end;
  end;
  Procedure aBlockMove;
  Var
    P,D : TPoint;
  begin
    D:=TDragObjectAuto(Source).Delta;
    P.X:=BlockRect.Right-BlockRect.Left;
    P.Y:=BlockRect.Bottom-BlockRect.Top;
    BlockRect.Left:=
      Max(0,Min(Position.X-D.X,SHScrollBar.Max-P.X));
    BlockRect.Top :=
      Max(0,Min(Position.Y-D.Y,SVScrollBar.Max-P.Y));
    with TBlock(TDragObjectAuto(Source).Data) do
      begin
        F:=Move(BlockRect.Left-Bounds.Left,BlockRect.Top -Bounds.Top);
        BlockRect:=Bounds;
      end;
  end;
  Procedure aScroll(D : byte);
  begin
    if D in [drLeft,drRight] then
      begin
        with SHScrollBar do
          if D=drLeft then Position:=Position-SmallChange
            else Position:=Position+SmallChange;
      end
    else
      begin
        with SVScrollBar do
          if D=drUp then Position:=Position-SmallChange
            else Position:=Position+SmallChange;
      end
  end;
begin
    Step:=FScheme.Step;
    Step2:=FScheme.Step2;
    Step4:=FScheme.Step4;
  //StartScheme:=false;
  Accept:=False;
  if ReadOnly then Exit;
  if Sender<>SImage then Exit;
  Position:=Point(X+SImage.Delta.X,Y+SImage.Delta.Y);
  if X<Step*1.5 then aScroll(drLeft)
    else if X>SImage.Width-Step*2 then aScroll(drRight);
  if Y<Step*1.5 then aScroll(drUp)
    else if Y>SImage.Height-Step*2 then aScroll(drDown);
  F:=True;
  DragName:=TDragObject(Source).GetName;
  if DragName=dnCorpusMove then
    begin
      C:=TCorpus(TDragObjectAuto(Source).Data);

      R:=C.Bounds; OP:=R.TopLeft;
      P:=TDragObjectAuto(Source).Delta;

{      P.X:=Position.X-P.X; P.Y:=Position.Y-P.Y;
      if (Abs(P.X-OP.X)>Step) and (Abs(P.Y-OP.Y)>Step) then
        MoveRectTo(R,P.X,P.Y);}
      MoveRectTo(R,Position.X-P.X,Position.Y-P.Y);
      with SImage do
        begin
          if R.Left-Step<0 then MoveRectTo(R,Step,R.Top);
          if R.Right+Step>=SHScrollBar.Max+Width then
            MoveRectTo(R,SHScrollBar.Max+Width-(R.Right-R.Left)-Step,R.Top);
          if R.Top<Step then MoveRectTo(R,R.Left,Step);
          if R.Bottom+Step>=SVScrollBar.Max+Height then
            MoveRectTo(R,R.Left,SVScrollBar.Max+Height-(R.Bottom-R.Top)-Step);
        end;
      BoundsToGrid(R,Step);
      if Not EqualPoint(OP,R.TopLeft) then
        begin
          { Перемещение контактов с узлами }
          C.Move(R.Left,R.Top);
          if ElasticLine then
            begin
              for I:=0 to C.CountContact-1 do
                if Assigned(C.Contact[I].Hub) then
                  THub(C.Contact[I].Hub).Position:=C.Contact[I].Position;
            end
          else
            for I:=0 to C.CountContact-1 do C.Contact[I].Hub:=nil;
        end else F:=False;
      Case State of
        dsDragEnter : if F then begin C.Color:=dcDrag; F:=True; end;
        dsDragLeave : if C.Color<>dcNormal then begin C.Color:=dcNormal; F:=True; end;
        else          if F and (C.Color=dcNormal) then C.Color:=dcDrag;
      end;
    end else
  if DragName=dnIO then
    begin
      IO:=TIOContact(TDragObjectAuto(Source).Data);
      { Перемещаем }
      R:=IO.Bounds; OP:=R.TopLeft;
      P:=TDragObjectAuto(Source).Delta;
      MoveRectTo(R,Position.X-P.X,Position.Y-P.Y);
      { Нельзя выходить за границы }
      with SImage do
        begin
          if R.Left<Step then MoveRectTo(R,Step,R.Top);
          if R.Right>=SHScrollBar.Max+Width then
            MoveRectTo(R,SHScrollBar.Max+Width-(R.Right-R.Left),R.Top);
          if R.Top<0 then MoveRectTo(R,R.Left,0);
          if R.Bottom>=SVScrollBar.Max+Height then
            MoveRectTo(R,R.Left,SVScrollBar.Max+Height-(R.Bottom-R.Top));
        end;
      BoundsToGrid(R,Step);
      { Перемещение контактов с узлами }
      if Not EqualPoint(OP,R.TopLeft) then IO.MoveTo(R.Left-OP.X,R.Top-OP.Y,ElasticLine)
        else F:=False;
      Case State of
        dsDragEnter : if F then begin IO.Color:=dcDrag; F:=True; end;
        dsDragLeave : if IO.Color<>dcNormal then begin IO.Color:=dcNormal; F:=True; end;
        else          if F and (IO.Color=dcNormal) then IO.Color:=dcDrag;
      end;
{      if State=dsDragLeave then
        begin
          IO.Color:=dcNormal; F:=True;
        end
      else
        if State=dsDragEnter then
          begin
            IO.Color:=dcDrag; F:=True;
          end;}
    end else
  if DragName=dnIOSize then
    begin
      IO:=TIOContact(TDragObjectAuto(Source).Data);
      { Перемещаем }
      R:=IO.Bounds; OP:=R.TopLeft;
      P:=Position; PointToGrid(P,Step); P.Y:=R.Right;
      R.Right:=Max(R.Left+Step*2,P.X);
      { Перемещение контактов с узлами }
      if IO.Side=drLeft then
        IO.MoveTo(R.Right-P.Y,0,True);
      if EqualRect(IO.Bounds,R) then F:=False
        else IO.Bounds:=R;
      if State=dsDragLeave then begin IO.Color:=dcNormal; F:=True; end
        else if State=dsDragEnter then begin IO.Color:=dcDrag; F:=True; end;
    end else
  if DragName=dnLineDraw then
    begin
      if State<>dsDragEnter then DrawLine;
      BlockRect.BottomRight:=Position;
      Dec(BlockRect.Bottom,Step4); Dec(BlockRect.Right,Step4);
      IntToGrid(BlockRect.Right,Step);
      IntToGrid(BlockRect.Bottom,Step2);
      if LineDir=drUp then
        begin
          if Sign(BlockRect.Bottom-BlockRect.Top)=0 then LineDir:=drLeft;
        end
      else
        if Sign(BlockRect.Right-BlockRect.Left)=0 then LineDir:=drUp;
      if State<>dsDragLeave then DrawLine;
      F:=False;
    end else
  if DragName=dnEraser then
    begin
      if State=dsDragMove then aEraser;
    end else
  if DragName=dnBlockSelect then
    begin
      DrawBlock;
      BlockRect.BottomRight:=Position;
      DrawBlock;
      F:=False;
    end else
  if DragName=dnLineMove then
    begin
      OP:=TDragObjectAuto(Source).Delta;
      Cn:=TConnect(TDragObjectAuto(Source).Data);
      P:=Point(Position.X-OP.X,Position.Y-OP.Y);
      IntToGrid(P.X,Step);
      IntToGrid(P.Y,Step2);
      if Not EqualPoint(P,Cn.H1.Position) then
        begin
          Cn.H2.Position:=Point(
            P.X+(Cn.H2.Position.X-Cn.H1.Position.X),
            P.Y+(Cn.H2.Position.Y-Cn.H1.Position.Y));
          Cn.H1.Position:=P;
          DrawScheme;
        end
      else F:=False;
    end else
  if DragName=dnPointMove then
    begin
      H:=THub(TDragObjectAuto(Source).Data);
      P:=Point(Position.X-Step4,Position.Y-Step4);
      IntToGrid(P.X,Step);
      IntToGrid(P.Y,Step2);
      if Not EqualPoint(P,H.Position) then
        begin
          H.Position:=P;
          DrawScheme;
        end
      else F:=False;
    end else
  if DragName=dnBlockMove then aBlockMove
    else
  if DragName=dnCorpus then
    begin
      if State=dsDragLeave then DrawScheme
        else
          begin
          CT:=TCorpus(TDragObjectAuto(Source).Data).CopyTo;
          CT.Owner:=FScheme;
          CT.ReSize(FScheme.Zoom,1);
                                         //yoyoy
          with CT do
            begin
              if DeleteExt(FileName)=DeleteExt(fScheme.FileName) then exit;
              Color:=dcDrag;
              P:=Self.Position; PointToGrid(P,Step);
              Move(P.X,P.Y);
              DrawScheme;
              Draw(SImage,Palette);
            end;
          end;
      F:=False;
    end else
  if DragName=dnItemMove then
    begin
      if State=dsDragLeave then DrawScheme
        else
          with TSchemeItem(TDragObjectAuto(Source).Data) do
            begin
              Move(Self.Position,TDragObjectAuto(Source).Delta,SImage.Cursor);
              DrawScheme;
            end;
      F:=False;
    end
    else Exit;
  if F then DrawScheme;
  if (State=dsDragLeave) and (DragName<>dnCorpus) then
    begin
      SImageDragDrop(Sender,Source,X,Y);
      TDragObjectAuto(Source).Signature:='';
      CancelDrag;
    end;
  Accept:=True;
end;

procedure TDeviceEditorForm.SImageDragDrop(Sender, Source: TObject; X,
  Y: Integer);
var
  Step,Step2,Step4 : integer;
  Procedure aLineDraw;
  Var
    LT : byte;
  begin
    DrawLine;
    BlockRect.BottomRight:=Position;
    Dec(BlockRect.Bottom,Step4); Dec(BlockRect.Right ,Step4);
    IntToGrid(BlockRect.Right,Step);
    IntToGrid(BlockRect.Bottom,Step2);
    if LineDir=drUp then
      begin
        if Sign(BlockRect.Bottom-BlockRect.Top)=0 then LineDir:=drLeft;
	  end
	else
      if Sign(BlockRect.Right-BlockRect.Left)=0 then LineDir:=drUp;
    Case Regime of
      rgLine : LT:=ltLine;
      rgBus  : LT:=ltBus;
      else Exit;
    end;
	TDragObjectAuto(Source).MemoryObj:=TNet(FScheme.Net).CopyTo;
    if LineDir=drUp then
      begin
        if BlockRect.Top<>BlockRect.Bottom then
          TNet(FScheme.Net).SetLine(
            Rect(BlockRect.Left,BlockRect.Top,
              BlockRect.Left,BlockRect.Bottom),LT,'','');
        if BlockRect.Left<>BlockRect.Right then
          TNet(FScheme.Net).SetLine(
            Rect(BlockRect.Left,BlockRect.Bottom,
              BlockRect.Right,BlockRect.Bottom),LT,'','');
      end
    else
      begin
        if BlockRect.Left<>BlockRect.Right then
          TNet(FScheme.Net).SetLine(
            Rect(BlockRect.Left,BlockRect.Top,
              BlockRect.Right,BlockRect.Top),LT,'','');
        if BlockRect.Top<>BlockRect.Bottom then
          TNet(FScheme.Net).SetLine(
            Rect(BlockRect.Right,BlockRect.Top,
              BlockRect.Right,BlockRect.Bottom),LT,'','');
      end;
    TNet(FScheme.Net).PackPoints;
    {$IFNDEF NoUndo}
	ActiveDevice.AddToHistory(hnNet,TEHNet.Create(
	  TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,TNet(FScheme.Net).CopyTo));
	ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
	  TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
    {$ENDIF}
	SchemeModified:=True; BlockRect.Right:=-1; SelectLine:=False;
	FScheme.MakeHubs; DrawScheme;
  end;
  Procedure AddCorpus;
  Var
        R: TRect;
	P : TPoint;
        I,J,N : integer;
  begin
        FScheme.Project.CreationFlags := FScheme.Project.CreationFlags or 2;
	P:=SImage.ClientToScreen(Point(X,Y));
	if DeleteExt(TCorpus(TDragObjectAuto(Source).Data).FileName) = DeleteExt(fScheme.FileName) then
	  exit;
	FSelect:=TCorpus(TDragObjectAuto(Source).Data).CopyTo;
        FSelect.ReSize(FScheme.Zoom,1);
	FPos:=TDragObjectAuto(Source).MemoryScroll;
	if FAddCorpusQuest then PopupAddCorpus.Popup(P.X,P.Y)
	  else
		if FAddCorpusCopy then MAddCorpusCopyClick(MAddCorpusCopy)
		  else MAddCorpusCopyClick(MAddCorpusReference);
        //FScheme.SaveTo;
        //FScheme.Project.Save;
        //SchemeModified:=FScheme.Modified;
  end;
  Procedure aSetConnect(C : TConnect);
  Var
	H1,H2 : THub;
	LType : byte;
	LName,RName : string;
  begin
	with TNet(ActiveDevice.Scheme.Net) do
	  begin
		FHub.DeleteItem(C.H1); FHub.Add(C.H1);
		FHub.DeleteItem(C.H2); FHub.Add(C.H2);
		H1:=C.H1; H2:=C.H2; LType:=C.LType; LName:=C.LName; RName:=C.RName;
		C.Disconnect;
		H1.Number:=-2; H2.Number:=-2;
		Line(H1.Position.X,H1.Position.Y,H2.Position.X,H2.Position.Y,
		  LType,LName,RName);
        CheckHub(H1);
        CheckHub(H2);
        H1.Number:=0; H2.Number:=0;
        PackPoints;
        {$IFNDEF NoUndo}
        ActiveDevice.AddToHistory(hnNet,TEHNet.Create(
		  TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,TNet(FScheme.Net).CopyTo));
        ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
          TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
        {$ENDIF}
        FScheme.MakeHubs;
        DrawScheme;
      end;
  end;
  Procedure aSetIO(IO : TIOContact);
  begin
    if EqualPoint(TDragObjectAuto(Source).MemoryRect.TopLeft,IO.Bounds.TopLeft) then Abort;
    IO.CheckLine;
    TNet(ActiveDevice.Scheme.Net).PackPoints;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnIO,TEHIOMove.Create(IO.IndexOf,
      TDragObjectAuto(Source).MemoryRect,IO.Bounds));
    ActiveDevice.PasteToHistory(hnNet,TEHNet.Create(
      TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,TNet(FScheme.Net).CopyTo));
    ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
      TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
    {$ENDIF}
    DrawScheme;
  end;
  Procedure aSetIOSize(IO : TIOContact);
  begin
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnIO,TEHIOMove.Create(IO.IndexOf,
      TDragObjectAuto(Source).MemoryRect,IO.Bounds));
    ActiveDevice.PasteToHistory(hnNet,TEHNet.Create(
      TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,TNet(FScheme.Net).CopyTo));
    ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
      TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
    {$ENDIF}
    FScheme.MakeHubs;
    DrawScheme;
  end;
  Procedure aSetBlock(B : TBlock);
  {$IFNDEF NoUndo}
  Var
    I : integer;
    O : TObject;
  {$ENDIF}
  begin
    B.Fixed;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnNet,TEHNet.Create(
      TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,
      TNet(FScheme.Net).CopyTo));
    ActiveDevice.PasteToHistory(hnScroll,TEHScroll.CreateBlock(
      TDragObjectAuto(Source).MemoryScroll,SImage.Delta,OldBlockRect,BlockRect));
    for I:=0 to B.Count-1 do
      begin
        O:=B.Items[I];
        if O is TIOContact then
          with TIOContact(O) do
            ActiveDevice.PasteToHistory(hnIO,TEHIOMove.Create(
              IndexOf,OldBounds,Bounds))
          else
        if O is TCorpus then
          with TCorpus(O) do
            ActiveDevice.PasteToHistory(hnCorpus,TEHCorpusMove.Create(
              IndexOf,OldPos,Bounds.TopLeft))
          else
        if O is TSchemeItem then
          with TSchemeItem(O) do
            ActiveDevice.AddToHistory(hnItemMove,TEHSchemeItemName.Create(
              fScheme.fItems.IndexOf(O),
              OldBounds,Bounds));
      end;
    {$ENDIF}
    DrawScheme;
  end;
  Procedure aSetPoint(H : THub);
  begin
    with TNet(ActiveDevice.Scheme.Net) do
      begin
		H.Number:=-2;
        CheckHub(H);
        H.Number:=0;
        PackPoints;
      end;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnNet,TEHNet.Create(
      TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,
      TNet(FScheme.Net).CopyTo));
    if not EqualPoint(TDragObjectAuto(Source).MemoryScroll, SImage.Delta) then
      ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
        TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
    {$ENDIF}
    FScheme.MakeHubs;
    DrawScheme;
  end;
  procedure aSetItem(Itm : TSchemeItem);
  begin
    if Itm=nil then exit;
    {$IFNDEF NoUndo}
    if not EqualRect(TDragObjectAuto(Source).MemoryRect, Itm.Bounds) then
      ActiveDevice.AddToHistory(hnItemMove,TEHSchemeItemName.Create(
        fScheme.fItems.IndexOf(Itm),
        TDragObjectAuto(Source).MemoryRect,Itm.Bounds));
    if not EqualPoint(TDragObjectAuto(Source).MemoryScroll, SImage.Delta) then
      ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
        TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
    {$ENDIF}
    DrawScheme;
  end;
Var
  S : string;
begin
    Step:=FScheme.Step;
    Step2:=FScheme.Step2;
    Step4:=FScheme.Step4;
  if ReadOnly then Exit;
  Position:=Point(X+SImage.Delta.X,Y+SImage.Delta.Y);
  S:=TDragObject(Source).GetName;
  if S=dnLineDraw then aLineDraw
	else
  if S=dnCorpus then AddCorpus
	else
  if S=dnCorpusMove then
	begin
	  // If not moved
	  if EqualPoint(TDragObjectAuto(Source).MemoryRect.TopLeft,
		TCorpus(TDragObjectAuto(Source).Data).Bounds.TopLeft) then Exit;
	  // Add undo
	  TCorpus(TDragObjectAuto(Source).Data).CheckLine;
	  TNet(ActiveDevice.Scheme.Net).PackPoints;
	  {$IFNDEF NoUndo}
	  ActiveDevice.AddToHistory(hnCorpus,
		TEHCorpusMove.Create(TCorpus(TDragObjectAuto(Source).Data).IndexOf,
		TDragObjectAuto(Source).MemoryRect.TopLeft,
		TCorpus(TDragObjectAuto(Source).Data).Bounds.TopLeft));
	  ActiveDevice.PasteToHistory(hnNet,TEHNet.Create(
		TNet(TDragObjectAuto(Source).MemoryObj).CopyTo,TNet(FScheme.Net).CopyTo));
	  ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
		TDragObjectAuto(Source).MemoryScroll,SImage.Delta));
	  {$ENDIF}
	  DrawScheme;
	end else
  if S=dnIO then aSetIO(TIOContact(TDragObjectAuto(Source).Data))
	else
  if S=dnIOSize then aSetIOSize(TIOContact(TDragObjectAuto(Source).Data))
	else
  if S=dnLineMove then aSetConnect(TConnect(TDragObjectAuto(Source).Data))
    else
  if S=dnPointMove then aSetPoint(THub(TDragObjectAuto(Source).Data))
    else
  if S=dnBlockMove then aSetBlock(TBlock(TDragObjectAuto(Source).Data))
    else
  if S=dnItemMove then aSetItem(TSchemeItem(TDragObjectAuto(Source).Data))
    else Exit;
  //SchemeModified:=True;
  AutoSave;
  //StartScheme:=False;
end;

procedure TDeviceEditorForm.MClosePageClick(Sender: TObject);
begin
  CloseDeviceEditors(NameControl.TabIndex);
end;

procedure TDeviceEditorForm.ButtonRunClick(Sender: TObject);
var J,I,N:Integer;
begin
  {$IFNDEF NoModeling}
  if Assigned(ActiveDevice.MessageView) then
    begin
      ActiveDevice.MessageView.Free; ActiveDevice.MessageView:=nil;
      DrawScheme;
    end;
  if ActiveDevice.Scheme=nil then
    raise exception.create(Ph(pherSchemeNotCreate));
  with ActiveDevice.Scheme do
  begin
    MainForm.ModelingRun(Project.FileName,FileName,Name);
  end;
  {$ENDIF}
end;

procedure TDeviceEditorForm.ButtonTraceClick(Sender: TObject);
begin
  {$IFNDEF NoModeling}
  if Assigned(ActiveDevice.MessageView) then
    begin
      ActiveDevice.MessageView.Free; ActiveDevice.MessageView:=nil;
      DrawScheme;
    end;
  with ActiveDevice.Scheme do
    MainForm.ModelingTrace(Project.FileName,FileName,Name);
  {$ENDIF}
end;

procedure TDeviceEditorForm.ButtonCheckClick(Sender: TObject);
begin
  {$IFNDEF NoChecking}
  if Assigned(ActiveDevice.MessageView) then
    begin
      ActiveDevice.MessageView.Free; ActiveDevice.MessageView:=nil;
      DrawScheme;
    end;
  with ActiveDevice.Scheme do
    MainForm.ModelingCheck(Project.FileName,FileName,Name);
  {$ENDIF}
end;

procedure TDeviceEditorForm.SImageMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var
  Pos : TPoint;
begin
  if ssDouble in Shift then DragCanceled;
  FShift:=Shift;
  Position.X:=X+SImage.Delta.X; Position.Y:=Y+SImage.Delta.Y;
  if Assigned(ActiveDevice.MessageView) then
    begin ActiveDevice.MessageView.Free; ActiveDevice.MessageView:=nil; end;
  if ReadOnly then Exit;
  if (Button=mbLeft) and (ssShift in Shift) then
    begin
      FIsDragging := True;
      FIsMaybeClick := True;
      FStartMousePos := Mouse.CursorPos;
      FStartScrollPos.X := SHScrollBar.Position;
      FStartScrollPos.Y := SVScrollBar.Position;
    end
  else
    if (Button=mbLeft) and (ssLeft in Shift) and not (SImage.Dragging) and not (ssDouble in Shift) then SImage.BeginDrag(True)
      else
    if Button=mbMiddle then SImageDblClick(Sender);
end;

procedure TDeviceEditorForm.SImageDblClick(Sender: TObject);
Var
  Pos : TPoint;
  Function  aFindLine : TBaseClass;
  Var
    H : THub;
    C : TConnect;
    P : TPoint;
  begin
    Result:=nil;
    P:=Pos; Dec(P.X,Step4); Dec(P.Y,Step4);
    PointToGrid(P,Step2);
    with TNet(FScheme.Net) do
      begin
        EnabledAll;
        if Not FindLine(P,H,C) then Exit;
        if Assigned(C) then Result:=C
          else Result:=H;
      end;
  end;
  Procedure aFind(X,Y : integer); { Поиск выбранного элемента }
  Var
    I     : integer;
    Event : string;
    P     : TPoint;
  begin
    FSelect:=nil;
    Event:=FScheme.Parameters[dpEvent];
    for I:=1 to Length(Event) do
      begin
        Case Event[I] of
          epDevice : FSelect:=FScheme.GetCorpusByXY(X,Y);
          epInOut  : FSelect:=FScheme.GetIOContactByXY(X,Y);
          epLine   : FSelect:=aFindLine;
        end;
        if Assigned(FSelect) then exit;
      end;
    P:=Point(X,Y);
    for I:=0 to fScheme.fItems.Count-1 do
      begin
        fSelect:=fScheme.fItems.List[I];
        if TSchemeItem(fSelect).CheckCursorType(P)<>crNone then exit;
      end;
    fSelect:=nil;
  end;
  Function  aFindConnect(H : THub) : TConnect;
  begin
    Result:=nil;
    if Position.X>H.Position.X+Step2 then Result:=H.AtConnect(drRight);
    if Assigned(Result) then Exit;
    if Position.X<H.Position.X+Step2 then Result:=H.AtConnect(drLeft);
    if Assigned(Result) then Exit;
    if Position.Y>H.Position.Y+Step2 then Result:=H.AtConnect(drDown);
    if Assigned(Result) then Exit;
    if Position.Y<H.Position.Y+Step2 then Result:=H.AtConnect(drUp);
  end;
  Procedure aAnalysHub(H : THub);
  Var
    C : TConnect;
    ONet : TNet;
  begin
    C:=aFindConnect(H);
    if Not Assigned(C) then Abort;
    ONet:=TNet(FScheme.Net).CopyTo;
    try
      TLineParametersForm.Create_(C).Release;
      FSelect:=nil;
      TNet(FScheme.Net).PackPoints;
      {$IFNDEF NoUndo}
      ActiveDevice.AddToHistory(hnNet,TEHNet.Create(ONet.CopyTo,
        TNet(FScheme.Net).CopyTo));
      {$ENDIF}
    finally
      ONet.Free;
    end;
  end;
  Procedure aIOParameters;
  Var
    IO : TIOContact;
    R  : TRect;
  begin
    IO:=TIOContact(FSelect);
    R:=IO.Bounds;
    if IO.Side=drRight then R:=Rect(R.Left-Step2,R.Top,R.Left+Step2,R.Bottom)
      else R:=Rect(R.Right-Step2,R.Top,R.Right+Step2,R.Bottom);
    if PointInRect(Position,R) then MIOLineNameClick(Sender)
      else MIOParametersClick(Sender);
    Abort;
  end;
  function  aFindContact : boolean;
  Var
    I   : integer;
    C   : TCorpus;
    R   : TRect;
    CC  : TContact;
    S   : string;
  begin
    Result := True;
    for I := 0 to FScheme.CountCorpus-1 do
      begin
        C:=FScheme.Corpus[I];
        R:=C.Bounds;
        GrowRect(R,Step,Step);
        if not PointInRect(Position,R) then Continue;
        CC:=C.FindContactAtPos(Position.X,Position.Y);
        if not Assigned(CC) then Continue;
        S:=CC.BusName;
        repeat
          if not InputQuery(Ph(phdeLineName),Ph(phdeName),S) then exit;
          break;
        until False;
        {$IFNDEF NoUndo}
        ActiveDevice.AddToHistory(hnCorpus,TEHCorpusName.Create(
          C.IndexOf,C.FContact.IndexOf(CC),CC.BusName,S));
        {$ENDIF}
        CC.BusName:=S; Exit;
      end;
    Result := False;
  end;

  procedure aEditItem(Item : TSchemeItem);
  var
    ItemCopy : TSchemeItem;
  begin
    ItemCopy:=Item.CopyTo;
    try
      if Item.Edit then
        begin
          {$IFNDEF NoUndo}
          ActiveDevice.AddToHistory(hnSchemeItemChange,TEHSchemeItemChange.Create(
            fScheme.fItems.IndexOf(Item),
            ItemCopy,
            Item.CopyTo));
          ItemCopy:=nil;
          {$ENDIF}
        end
      else Abort;
    finally
      ItemCopy.Free;
    end;
  end;

begin
  if ReadOnly then Exit;
  Pos:=Position;
  aFind(Pos.X,Pos.Y);
  if Assigned(FSelect) then
    begin
      if FSelect is TCorpus then
        begin
          if TCorpus(FSelect).ModelType[dmScheme] then
            MDeviceSchemeClick(Sender) else
          if TCorpus(FSelect).ModelType[dmVHDL] then
            with TCorpus(FSelect) do
              TextManager.OpenFromFile(FullName(Parameters[dpVHDLName]))
            else MDeviceCorpusClick(Sender);
          Exit;
        end else
      if FSelect is TIOContact then aIOParameters
        else
      if FSelect is TConnect then
        begin
          TLineParametersForm.Create_(FSelect as TConnect).Release;
          FSelect:=nil;
          TNet(FScheme.Net).PackPoints;
        end else
      if FSelect is THub then aAnalysHub(FSelect as THub)
        else
      if FSelect is TSchemeItem then
        begin
          if not AFindContact then
            aEditItem(TSchemeItem(FSelect))
        end
      else
        begin MSchemeParametersClick(Sender); Exit end;
    end
  else AFindContact;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

Procedure ReloadCorpus(Project : TProject; FileName : string);
Var PS : TPointers;
begin
  PS:=TPointers.Create(
    NewPtrItem(Longint(Project),
    NewPtrItem(Longint(@FileName),nil)));
  try
    SendAppMessage(cmReloadCorpus,Longint(PS));
  finally
    PS.Free;
  end;
end;

Function FindDeviceEditor(ProjectName,ParentName,FileName : string;
           Active : boolean) : TDeviceEditorForm;
Var PS : TPointers;
begin
  PS:=TPointers.Create(
    NewPtrItem(Longint(@ProjectName),
    NewPtrItem(Longint(@ParentName),
    NewPtrItem(Longint(@FileName),
    NewPtrItem(Longint(Active),nil)))));
  try
    Result:=TDeviceEditorForm(SendAppMessage(cmIsOpenEditor,Longint(PS)));
  finally
    PS.Free;
  end;
end;

Function OpenDeviceEditor(ProjectName,ParentName,FileName,Name : string;
           Index : integer) : TDeviceEditorForm;
begin
  Result:=FindDeviceEditor(ProjectName,ParentName,FileName,True);
  if Assigned(Result) then Exit;
  if Not Assigned(DeviceEditor) then
    Application.CreateForm(TDeviceEditorForm,DeviceEditor);
  try
    DeviceEditor.NewDeviceEditor(ProjectName,ParentName,FileName,Name,Index);
  except
    if Not Assigned(DeviceEditor.ActiveDevice) then DeviceEditor.Release;
    raise;
  end;
  Result:=DeviceEditor;
end;

procedure TDeviceEditorForm.MNoneClick(Sender: TObject);
begin
  Regime:=rgNone;
end;

procedure TDeviceEditorForm.MLineClick(Sender: TObject);
begin
  Regime:=rgLine;
end;

procedure TDeviceEditorForm.MBusClick(Sender: TObject);
begin
  Regime:=rgBus;
end;

procedure TDeviceEditorForm.MEraserClick(Sender: TObject);
begin
  Regime:=rgErase;
end;

procedure TDeviceEditorForm.MElasticlineClick(Sender: TObject);
begin
  ButtonElasticLine.Down:=Not ButtonElasticLine.Down;
end;

procedure TDeviceEditorForm.MSaveEditorsClick(Sender: TObject);
begin
  if EditorControl.ActivePage=CorpusEditor then
    ButtonSaveCorpusClick(Self);
  ButtonSaveSchemeClick(Self);
end;

procedure TDeviceEditorForm.MCCorpusCopyClick(Sender: TObject);
begin
  FCorpus.CopyToClip;
end;

procedure TDeviceEditorForm.MSchemePasteClick(Sender: TObject);
  Procedure aPasteCorpus;
  Var
    C : TCorpus;
    P : TPoint;
  begin
    C:=TCorpus.CreateFirst(FScheme.ProjectName,'',nil);
    try
      C.CopyFromClip; C.NotSave:=True;
      if Not Assigned(C.Project) then
        begin C.Free; C:=nil; Exit; end;
      P:=Position; PointToGrid(P,Step);
      FScheme.AddCorpusTo(P.X,P.Y,C,False);
      {$IFNDEF NoUndo}
      ActiveDevice.AddToHistory(hnCorpus,
        TEHCorpusEdit.Create(C.IndexOf,nil,C.CopyTo));
      {$ENDIF}
    except
      C.Free;
    end;
  end;
  Procedure aPasteIO;
  Var
    C : TIOContact;
    P : TPoint;
  begin
    C:=TIOContact.CreateFirst(Rect(0,0,Step,Step),FScheme);
    try
      C.CopyFromClip;
      P:=Position; PointToGrid(P,Step);
      C.MoveTo(P.X-C.Position.X,P.Y-C.Position.Y,False);
      FScheme.FContact.Add(C);
      {$IFNDEF NoUndo}
      ActiveDevice.AddToHistory(hnIO,
        TEHIOEdit.Create(C.IndexOf,nil,C.CopyTo));
      {$ENDIF}
    except
      C.Free;
    end;
  end;
  Procedure aPasteBlock;
  {$IFNDEF NoUndo}
  Var
    I : integer;
    B : TBlock;
    P : TPoint;
    ONet : TNet;
    O    : TObject;
  {$ENDIF}
  begin
    {$IFNDEF NoUndo}
    P:=Position; PointToGrid(P,Step);
    B:=TBlock.Create(Rect(P.X,P.Y,P.X,P.Y),FScheme);
    try
      ONet:=TNet(FScheme.Net).CopyTo;
      try
        B.CopyFromClip;
        ActiveDevice.AddToHistory(hnNet,
          TEHNet.Create(ONet.CopyTo,TNet(FScheme.Net).CopyTo));
        ActiveDevice.PasteToHistory(hnScroll,TEHScroll.CreateBlock(
          SImage.Delta,SImage.Delta,BlockRect,B.Bounds));
        BlockRect:=B.Bounds;
        for I:=0 to B.Count-1 do
          begin
            O:=B.Items[I];
            if O is TCorpus then
              ActiveDevice.PasteToHistory(hnCorpus,TEHCorpusEdit.Create(
                TCorpus(O).IndexOf,nil,TCorpus(O).CopyTo))
              else
            if O is TIOContact then
              ActiveDevice.PasteToHistory(hnIO,TEHIOEdit.Create(
                TIOContact(O).IndexOf,nil,TIOContact(O).CopyTo))
          end;
      finally
        ONet.Free;
      end;
      DrawScheme;
    except
      B.Free;
    end;
    FScheme.MakeHubs;
    {$ENDIF}
  end;
Var S : string;
begin
  S:=GetNameFromClip;
  if S=cbCorpus then aPasteCorpus
    else
  if S=cbIOContact then aPasteIO
    else
  if S=cbBlock then aPasteBlock
    else Exit;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MDeviceCutClick(Sender: TObject);
begin
  if Not Assigned(FSelect) then Exit;
  MDeviceCopyClick(Sender);
  if FSelect is TCorpus then FScheme.FCorpus.FreeItem(FSelect)
    else
  if FSelect is TContact then FScheme.FContact.FreeItem(FSelect)
    else Exit;
  SchemeModified:=True; DrawScheme;
end;

procedure TDeviceEditorForm.MDeviceCopyClick(Sender: TObject);
begin
  if Not Assigned(FSelect) then Exit;
  FSelect.CopyToClip;
end;

procedure TDeviceEditorForm.CImageMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var I : integer;
begin
  if Button=mbMiddle then
    begin
      Position.X:=X; Position.Y:=Y;
      FSelect:=FCorpus.FindContactAtPos(X,Y);
      if Not Assigned(FSelect) then
        FSelect:=FCorpus.FindTextAtPos(X,Y);
      CImageDblClick(Sender);
      exit;
    end;
  if (Button=mbLeft) and (ssShift in Shift) then
    begin
      FIsDragging := True;
      FIsMaybeClick := True;
      FStartMousePos := Mouse.CursorPos;
      FStartScrollPos.X := CHScrollBar.Position;
      FStartScrollPos.Y := CVScrollBar.Position;
      Exit;
    end;
  for I:=0 to FCorpus.CountContact-1 do FCorpus.Contact[I].Color:=dcNormal;
  if (Button=mbLeft) and (Shift=[ssLeft]) then CImage.BeginDrag(True);
end;

procedure TDeviceEditorForm.CImageDblClick(Sender: TObject);
begin
  MCorpusParameterClick(Sender);
end;

procedure TDeviceEditorForm.ButtonPrintClick(Sender: TObject);
begin
  {$IFNDEF NoPrint}
  if Not Assigned(FScheme) then Exit;
  TSchemePrintForm.Create_(FScheme);
  {$ENDIF}
end;

procedure TDeviceEditorForm.MIOLineNameClick(Sender: TObject);
Var
  IO          : TIOContact;
  OName,NName : string;
begin
  IO:=TIOContact(FSelect);
  NName:=IO.BusName;
  repeat
    NName:=InputBox(Ph(phdeLineName),Ph(phdeName),NName);
    try
      ValidLineName(NName);
      break;
    except
      on E : ECompileError do
        begin
          NName:=Copy(NName,1,E.Position.X)+'?'+Copy(NName,E.Position.X+1,Length(NName));
          E.Message:=Format(Ph(phdeInvalidLineName),[NName]); raise;
        end;
      else raise;
    end;
  until False;
  if NName=IO.BusName then Abort;
  OName:=IO.BusName;
  IO.BusName:=NName;
  {$IFNDEF NoUndo}
  ActiveDevice.AddToHistory(hnIO,TEHIOName.Create(IO.IndexOf,OName,NName));
  {$ENDIF}
  DrawScheme;
  //SchemeModified:=True;
  AutoSave;
end;

procedure TDeviceEditorForm.MCCorpusPasteClick(Sender: TObject);
  Procedure aPasteCorpus;
  Var
    C : TCorpus;
  begin
    C:=TCorpus.CreateFirst(FCorpus.ProjectName,'',nil);
    try
      C.CopyFromClip;
      C.FileName :=FCorpus.FileName;
      C.Project  :=FCorpus.Project;
      C.OldPos   :=FCorpus.OldPos;
      C.Move(DefaultDeviceSize.Left,DefaultDeviceSize.Top);
      C.NotSave  :=False;
      C.Owner    :=FCorpus.Owner;
      with ActiveDevice do
        if IsMain then MCorpus:=C
          else Corpus:=C;
    except
      C.Free; raise;
    end;
    FCorpus.Free;
    UpdateCorpusEditor;
  end;
Var S : string;
begin
  S:=GetNameFromClip;
  if S=cbCorpus then aPasteCorpus
    else Exit;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
  ButtonContact2IOClick(nil);
  DrawCorpus;
end;

procedure TDeviceEditorForm.MBlockCutClick(Sender: TObject);
begin
  MBlockCopyClick(Sender);
  MBlockDeleteClick(Sender);
end;

procedure TDeviceEditorForm.MBlockCopyClick(Sender: TObject);
Var Block : TBlock;
begin
  Block:=TBlock.Create(BlockRect,FScheme);
  try
    Block.Assign(False);
    Block.CopyToClip;
  finally
    Block.Free;
  end;
end;

procedure TDeviceEditorForm.MBlockDeleteClick(Sender: TObject);
Var
  Block : TBlock;
  ONet  : TNet;
  {$IFNDEF NoUndo}
  I     : integer;
  F     : boolean;
  O     : TObject;
  {$ENDIF}
  {$IFNDEF NoUndo}
  Procedure aAdd(N : integer; I : TEHItem);
  begin
    if F then ActiveDevice.AddToHistory(N,I)
      else ActiveDevice.PasteToHistory(N,I);
    F:=False;
  end;
 {$ENDIF}
begin
  {$IFNDEF NoUndo}
  F:=True;
  {$ENDIF}
  ONet:=TNet(FScheme.Net).CopyTo;
  try
    Block:=TBlock.Create(BlockRect,FScheme);
    try
      Block.Assign(ElasticLine);
      {$IFNDEF NoUndo}
      for I:=0 to Block.Count-1 do
        begin
          O:=Block.Items[I];
          if O is TCorpus then
            aAdd(hnCorpus,TEHCorpusEdit.Create(
              TCorpus(O).IndexOf,TCorpus(O).CopyTo,nil))
            else
          if O is TIOContact then
            aAdd(hnIO,TEHIOEdit.Create(
              TIOContact(O).IndexOf,TIOContact(O).CopyTo,nil))
        end;
      {$ENDIF}
      Block.Delete;
      {$IFNDEF NoUndo}
      aAdd(hnNet,TEHNet.Create(ONet.CopyTo,TNet(FScheme.Net).CopyTo));
      {$ENDIF}
    finally
      Block.Free;
    end;
    FScheme.MakeHubs;
  finally
    ONet.Free;
  end;
  BlockRect.Right:=-1;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.ButtonContact2IOClick(Sender: TObject);
Var
  I,Y1,Y2,DY,X1,X2,DX,MT : integer;
  C                         : TContact;
  IO,OIO                    : TIOContact;
  Cnt                       : integer;
  S                         : string;
  R                         : TRect;
  Function aGetWidth(S : string):integer;
  begin
	if Length(S)>0 then
	  if S[1]='^' then S:=Copy(S,2,Length(S));
	Result:=Max(Step*2,MainForm.Canvas.TextWidth(S)+Step);
	IntToGrid(Result,Step);
  end;
begin
  if Not Assigned(FScheme) or Not ActiveDevice.IsMain then Exit;
  R:=FScheme.Bounds;
  Y1:=(R.Bottom div Step);
  if Y1=0 then Y1:=1;
  Y2:=Y1; X1:=Step*2; X2:=Step*20; Cnt:=0;

  // Для установки размера входа
  with MainForm.Canvas.Font do
	begin
	  Name :=Palette[clIOText].FontName;
	  Size :=Palette[clIOText].Size;
	  Style:=Palette[clIOText].FontStyles;
	end;

  // По всем контактам
  for I:=0 to FCorpus.CountContact-1 do
	with FCorpus.Contact[I] do
	  begin
		C:=nil;
		if Side in [drLeft,drUp] then begin DX:=X1; DY:=Y1; Inc(Y1); end
		  else begin DX:=X2; DY:=Y2; Inc(Y2); end;
		if MType=mtIn then MT:=mtOut
		  else
		if MType=mtOut then MT:=mtIn
		  else MT:=MType;
		if Not FScheme.GetContactByName(Name,C) then
		  begin
			IO:=TIOContact.Create(Name,Rect(DX,Step*DY,DX+aGetWidth(Caption),Step*(DY+1)),CType,MT,Dimension,FScheme);
			IO.Caption:=Caption;
			IO.CType:=CType;
			if Side in [drLeft,drUp] then IO.Side:=drLeft
			  else IO.Side:=drRight;
			IO.PType:=PType;
			FScheme.FContact.Add(IO);
			{$IFNDEF NoUndo}
			ActiveDevice.AddToHistory(hnIO,TEHIOEdit.Create(IO.IndexOf,nil,IO.CopyTo));
			{$ENDIF}
		  end
		else
		  begin
			IO:=Pointer(C);
			OIO:=IO.CopyTo;
			IO.Dimension:=Dimension;
			IO.Caption:=Caption;
			IO.PType:=PType;
			R:=IO.Bounds; R.Right:=IO.Bounds.Left+aGetWidth(Caption); IO.Bounds:=R;
			IO.CType:=CType;
			IO.MType:=MT;
			{$IFNDEF NoUndo}
			ActiveDevice.AddToHistory(hnIO,TEHIOEdit.Create(IO.IndexOf,OIO,IO.CopyTo));
			{$ENDIF}
		  end;
		Inc(Cnt);
		//SchemeModified:=True;
                AutoSave;
	  end;

  if (Sender = nil) then exit;

  //EditorControl.SelectNextPage(True);
  //S:=Format(Ph(phdeContactsWasAdd),[IntToStr(Cnt)]);
  //if FCorpus.CountContact<>FScheme.CountContact then
	//S:=S+#13#10+Ph(phdeCorpusHaveManyContacts);
  //MessageDlg(S,mtInformation,[mbOk],0);

end;

procedure TDeviceEditorForm.MCCheckBlockLineClick(Sender: TObject);
Var I : integer;
begin
  if BlockRect.Left<=FCorpus.Bounds.Left+FCorpus.LSide then I:=drLeft
    else
  if BlockRect.Left>=FCorpus.Bounds.Right-FCorpus.RSide then I:=drRight
    else I:=drUp;
  FCorpus.SetBlock(I,(BlockRect.Top-FCorpus.Bounds.Top) div Step);
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
  DrawCorpus;
end;

Procedure TDeviceEditorForm.SaveDesktop(DSK : TSectionStrings);
begin

end;

Procedure TDeviceEditorForm.LoadDesktop(DSK : TSectionStrings);
begin

end;

function TDeviceEditorForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  if EditorControl.ActivePage=CorpusEditor then
    HelpFile:='Windows\CorpusEditor.htm'
  else
    HelpFile:='Windows\SchemeEditor.htm';
  HelpFile:=HelpFile+';Windows\Окна_cnt.htm';
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TDeviceEditorForm.ContactListClick(Sender: TObject);
Var I : integer;
begin
  for I:=0 to FCorpus.CountContact-1 do FCorpus.Contact[I].Color:=dcNormal;
  with FCorpus.Contact[ContactList.ItemIndex] do
    begin
      Color:=dcDrag;
      ISide:=Side;
      IY:=Y;
    end;
  DrawCorpus;
end;

procedure TDeviceEditorForm.ContactListKeyPress(Sender: TObject;
  var Key: Char);
begin
  if Key=#13 then ContactListDblClick(Sender);
end;

procedure TDeviceEditorForm.FormActivate(Sender: TObject);
begin
  DeviceEditor:=Self;   
  EditorControlChange(Sender);
  FOnIdle:=Application.OnIdle;
  Application.OnIdle:=Self.Idle;
end;

procedure TDeviceEditorForm.ButtonUndoClick(Sender: TObject);
begin
  {$IFNDEF NoUndo}
  FScheme.Owner:=Self;
  ActiveDevice.EditHistory.Go(False);
  Zoom:=FScheme.Zoom;
  FScheme.MakeHubs;
  SchemeModified:=True;
  DrawScheme;
  {$ENDIF}
end;

procedure TDeviceEditorForm.ButtonRedoClick(Sender: TObject);
begin
  {$IFNDEF NoUndo}
  FScheme.Owner:=Self;
  ActiveDevice.EditHistory.Go(True);
  Zoom:=FScheme.Zoom;
  FScheme.MakeHubs;
  SchemeModified:=True;
  DrawScheme;
  {$ENDIF} 
end;

procedure TDeviceEditorForm.MUndoClick(Sender: TObject);
begin
  if EditorControl.ActivePage<>SchemeEditor then Exit;
  if ButtonUndo.Enabled then ButtonUndoClick(Sender);
end;

procedure TDeviceEditorForm.MRedoClick(Sender: TObject);
begin
  if EditorControl.ActivePage<>SchemeEditor then Exit;
  if ButtonRedo.Enabled then ButtonRedoClick(Sender);
end;

procedure TDeviceEditorForm.FormDeactivate(Sender: TObject);
begin
//  DeviceEditor:=nil;
  Application.OnIdle:=FOnIdle;
end;

Procedure TDeviceEditorForm.Idle(Sender: TObject; var Done: Boolean);
Var
  ReDraw : boolean;
  Procedure aCheckCorpus(C : TCorpus);
  Var
    I : integer;
    S : integer;
  begin
    if Not Assigned(C) then Exit;
    if C.ModelTypeInt=dmScheme then
    if C.Color<>dcDrag then
      begin
        if C.Project.ExistData(SetExt(C.FileName,SchemeExt)) then S:=dcNormal
          else S:=dcError;
        if C.Color<>S then
          begin
            C.Color:=S;
            ReDraw:=True;
          end;
      end;
    for I:=0 to C.CountContact-1 do
      with C.Contact[I] do
        begin
          if Not Assigned(Hub) and (BusName='') then S:=dcError
            else S:=dcNormal;
          if Color<>S then
            begin
              Color:=S;
              ReDraw:=True;
            end;
        end;
  end;
  Procedure aCheckIO(IO : TIOContact);
  Var
    S : integer;
  begin
    if Not Assigned(IO) then Exit;
    with IO do
      begin
        if Color=dcDrag then Exit;
        if Not Assigned(Hub) and (BusName='') then S:=dcError
          else S:=dcNormal;
        if Color<>S then
          begin
            Color:=S;
            ReDraw:=True;
          end;
      end;
  end;
begin
  Done:=True;
  if Not Assigned(FScheme) then Exit;
  ReDraw:=False;
  // Check corpus
  Inc(IdleCorpus);
  if IdleCorpus>FScheme.CountCorpus-1 then IdleCorpus:=0;
  if FScheme.CountCorpus>0 then aCheckCorpus(FScheme.Corpus[IdleCorpus]);
  // Check IO
  Inc(IdleIO);
  if IdleIO>FScheme.CountContact-1 then IdleIO:=0;
  if FScheme.CountContact>0 then aCheckIO(FScheme.Contact[IdleIO]);
  // Check picture
  if ReDraw then
    begin
      Done:=False;
      try DrawScheme;
      except end;
    end;
end;

procedure TDeviceEditorForm.MDeviceDelayClick(Sender: TObject);
Var
  D : Comp;
  C : TCorpus;
begin
  D:=TCorpus(FSelect).Delay;

  D:=InputTime(CStrToStr(Ph(phdeDelay)),D);
//  if Not InputDelayQuery(CStrToStr(Ph(phdeDelay)),Ph(phdeDelay),D) then Exit;

  {$IFNDEF NoUndo}
  C:=TCorpus(FSelect).CopyTo;
  try
    {$ENDIF}
    TCorpus(FSelect).Delay:=D;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnCorpus,
      TEHCorpusEdit.Create(TCorpus(FSelect).IndexOf,C,TCorpus(FSelect).CopyTo));
    C:=nil;
  finally
    C.Free;
  end;
  {$ENDIF}
  //SchemeModified:=True;
  AutoSave;
end;

procedure TDeviceEditorForm.MDeviceSourceTextClick(Sender: TObject);
Var
  S,SS,aName,aFileName : string;
  Lines : TStringList;
  L     : integer;
  C     : TCorpus;
  CC    : TContact;
  Strs,Strs2 : TStringList;
  Lang  : integer;
  Procedure aReadData;
  begin
    with TCorpus(FSelect) do
      begin
        aName:=Parameters[dpDllProcName];
        aFileName:=FullName(Parameters[dpDllFileName]);
      end;
  end;
const
  ssOnChanged = 0;
  ssExecAfter = 1;
  ssForm      = 2;
  ssAutoStart = 3;
  ssUnit      = 4;

  procedure BuildPascalSource;
    procedure aCheckType(MType : byte; SName : string);
    var I : integer;
    begin
      S:=''; SS:='';
      for I:=0 to C.CountContact-1 do
        begin
          CC:=C.Contact[I];
          if CC.MType<>MType then Continue;
          if Length(S)<>0 then begin S:=S+','; SS:=SS+','; end;
          S :=S +'@P'+StrToID(CC.GetName);
          SS:=SS+''''+StrToID(CC.GetName)+'''';
        end;
      if S<>'' then
      Lines.Add('  if Not FindContacts(['+S+'],['+SS+'],'+SName+') then Exit;');
    end;
  var I : integer;
  begin
    aFileName:=TmpPath+'temp.dpr';
    Lines:=TStringList.Create;
    try
      Lines.Add('/////////////////////////////////////////////////////');
      Lines.Add('//  Project name : '+TCorpus(FSelect).Project.Name);
      Lines.Add('//  Devices : ');
      Lines.Add('//    '+C.Name);
      Lines.Add('/////////////////////////////////////////////////////');
      if Strs.Objects[ssUnit]<>nil then
        begin
          Lines.Add('unit '+S+';');
          Lines.Add('interface');
        end
      else
        Lines.Add('Library '+S+';');
      Lines.Add('');
      Lines.Add('uses');
      Lines.Add('  SysUtils, Classes,');
      Lines.Add('  BaseExtModel, IntTypes, SystemPlus,');
      if Strs.Objects[ssForm]<>nil then
        Lines.Add('  Forms, UModelPatterns, IntTypesExt,');
      Lines.Add('  ModelLibrary;');
      Lines.Add('');
      Lines.Add('type');
      if Strs.Objects[ssForm]<>nil then
        begin
          Lines.Add('  T'+aName+' = class(TBaseFormModel)');
          Lines.Add('    Form : TForm;');
        end
      else
        Lines.Add('  T'+aName+' = class(TBaseModel)');
      S:=''; L:=0;
      for I:=0 to C.CountContact-1 do
        begin
          if Length(S)<>0 then S:=S+',';
          SS:=C.Contact[I].GetName;
          L:=Max(L,Length(SS));
          S:=S+'P'+SS;
        end;
      if S<>'' then Lines.Add('    '+S+' : pointer;');
      S:='';
      for I:=0 to C.CountContact-1 do
        begin
          CC:=C.Contact[I];
          if Not CC.IsCanReciveValue then Continue;
          if Length(S)<>0 then S:=S+',';
          S:=S+'V'+C.Contact[I].GetName;
        end;
      if S<>'' then Lines.Add('    '+S+' : PChar;');
      Lines.Add('    constructor Create(aHLCCAD: IHLCCAD; aAction : integer);');
      if Strs.Objects[ssForm]<>nil then
        Lines.Add('    procedure   AfterCreate;                                    override;');
      if Strs.Objects[ssAutoStart]<>nil then
        Lines.Add('    procedure   AutoStart;                                      override;');
      if Strs.Objects[ssOnChanged]<>nil then
        Lines.Add('    procedure   OnChanged;                                      override;');
      if Strs.Objects[ssExecAfter]<>nil then
        Lines.Add('    function    ExecAfter:comp;                                 override;');
      Lines.Add('  end;');
      Lines.Add('');
      if Strs.Objects[ssUnit]<>nil then
        begin
          Lines.Add('implementation');
          Lines.Add('');
        end;
      Lines.Add('/////////////////////////// T'+aName+' //////////////////////////////////');
      Lines.Add('constructor T'+aName+'.Create(aHLCCAD: IHLCCAD; aAction : integer);');
      Lines.Add('begin');
      Lines.Add('  inherited Create(aHLCCAD, 0, flOnTime+flOnChange);');

      aCheckType(mtIn ,'mtIN');
      aCheckType(mtOut,'mtOUT');
      aCheckType(mtBI ,'mtBI');

      S:=''; SS:='';
      for I:=0 to C.CountContact-1 do
        begin
          CC:=C.Contact[I];
          if Length(S)<>0 then begin S:=S+','; SS:=SS+','; end;
          S :=S +'P'+CC.GetName;
          SS:=SS+IntToStr(CC.Dimension);
        end;
      if S<>'' then
        Lines.Add('  if not CheckDimensions(['+S+'],['+SS+']) then Exit;');

      for I:=0 to C.CountContact-1 do
        begin
          CC:=C.Contact[I];
          if Not CC.IsCanReciveValue then Continue;
          Lines.Add('  if P'+SetLenStr(CC.Name,L,False)+'<>nil then V'+SetLenStr(CC.Name,L,False)+':=HLCCAD.GetContactValue(P'+CC.GetName+');');
        end;

      Lines.Add('  Name:='''+aName+''';');
      Lines.Add('end;');
      Lines.Add('');
      if Strs.Objects[ssAutoStart]<>nil then
        begin
          Lines.Add('procedure   T'+aName+'.AutoStart;');
          Lines.Add('begin');

          for I:=0 to C.CountContact-1 do
            begin
              CC:=C.Contact[I];
              if Not CC.IsCanSendValue then Continue;
              Lines.Add('  if P'+SetLenStr(CC.Name,L,False)+'<>nil then HLCCAD.SetContactValue(P'+SetLenStr(CC.GetName,L,False)+','''+RepChar('0',CC.Dimension)+''');');
            end;

          Lines.Add('end;');
          Lines.Add('');
        end;
      if Strs.Objects[ssForm]<>nil then
        begin
          Lines.Add('procedure   T'+aName+'.AfterCreate;');
          Lines.Add('begin');
          Lines.Add('  // Если это первое окно -> установить Handle');
          Lines.Add('  // If this first window -> install Handle');
          Lines.Add('  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;');
          Lines.Add('  // Создать окно');
          Lines.Add('  // Create window');
          Lines.Add('  Form:=TForm.Create(nil);');
          Lines.Add('  // Отобразить окно');
          Lines.Add('  // Display window');
          Lines.Add('  Form.Show; Form.Update;');
          Lines.Add('  // Занести указатель окно в спецпеременную');
          Lines.Add('  // Set pointer a window in variable');
          Lines.Add('  FForm:=Form;');
          Lines.Add('  // Вызвать метод предка для регистрации окна');
          Lines.Add('  // Call method of ancestor for registrations of window');
          Lines.Add('  inherited;');
          Lines.Add('end;');
          Lines.Add('');
        end;
      if Strs.Objects[ssExecAfter]<>nil then
        begin
          Lines.Add('function    T'+aName+'.ExecAfter:comp;');
          Lines.Add('begin');
          Lines.Add('  Result:=1;');
          Lines.Add('end;');
          Lines.Add('');
        end;
      if Strs.Objects[ssOnChanged]<>nil then
        begin
          Lines.Add('procedure   T'+aName+'.OnChanged;');
          Lines.Add('begin');
          Lines.Add('end;');
          Lines.Add('');
        end;
      Lines.Add('function '+aName+'_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;');
      Lines.Add('begin');
      Lines.Add('  Result:=T'+aName+'.Create(HLCCAD^,Action).PSelf;');
      Lines.Add('end;');
      Lines.Add('');
      Lines.Add('exports');
      Lines.Add('  '+aName+'_Init;');
      Lines.Add('');
      Lines.Add('end.');
      Lines.SaveToFile(aFileName);
    finally
      Lines.Free;
    end;
  end;

  procedure BuildCppSource;
    procedure aCheckType(MType : byte; SName : string);
    var I : integer;
    begin
      for I := 0 to C.CountContact-1 do
        begin
          CC := C.Contact[I];
          if CC.MType <> MType then Continue;
          Lines.Add('    // Contact "' + CC.Name + '"');
          Lines.Add('    if (!FindContact(&p'+CC.Name+', "'+CC.Name+'", '+sName+', &dim, false)) return;');
          Lines.Add('    if (dim != ' + IntToStr(CC.Dimension) + ')');
          Lines.Add('      { HLCCAD->ErrorMsg(erContactDim, p' + CC.Name + '); return; }');
          if CC.IsCanReciveValue then
            Lines.Add('    v'+C.Contact[I].GetName + ' = HLCCAD.GetContactValue(p'+C.Contact[I].GetName+');');
          if CC.IsCanSendValue then
            Lines.Add('    ov'+C.Contact[I].GetName + ' = "'+StringOfChar('0', CC.Dimension)+'";');
        end;
    end;
  var I : integer;
  begin
    aFileName:=TmpPath+'temp.cpp';
    Lines:=TStringList.Create;
    try
      Lines.Add('/////////////////////////////////////////////////////');
      Lines.Add('//  Project name : '+TCorpus(FSelect).Project.Name);
      Lines.Add('//  Devices : ');
      Lines.Add('//    '+C.Name);
      Lines.Add('/////////////////////////////////////////////////////');
      if Strs.Objects[ssUnit]<>nil then
        begin
//          Lines.Add('unit '+S+';');
//          Lines.Add('interface');
        end
      else
        Lines.Add('//library '+S+';');
      Lines.Add('');
      Lines.Add('#include <string.h>');
      Lines.Add('#include <stdlib.h>');
      Lines.Add('#include "inttypes.h"');
      Lines.Add('#include "uBaseExtModel.h"');
      Lines.Add('');

      if Strs.Objects[ssForm]<>nil then
        begin
          Lines.Add('class '+aName+' : public BaseExtModel');
        end
      else
        Lines.Add('class '+aName+' : public BaseExtModel');

      Lines.Add('{');
      Lines.Add('  public:');

      Lines.Add('    char sName['+IntToStr(Length(aName)+1)+'];');
      S:=''; L:=0;
      for I:=0 to C.CountContact-1 do
        begin
          if Length(S)<>0 then S:=S+',';
          SS:=C.Contact[I].GetName;
          L:=Max(L,Length(SS));
          S:=S+'*p'+SS;
        end;
      if S<>'' then Lines.Add('    void '+S+'; // Pins pointers');
      S:='';
      for I:=0 to C.CountContact-1 do
        begin
          CC:=C.Contact[I];
          if Not CC.IsCanReciveValue then Continue;
          if Length(S)<>0 then S:=S+',';
          S:=S+'*v'+C.Contact[I].GetName;
        end;
      if S<>'' then Lines.Add('    char '+S+'; // Pins values (input)');
      S:='';
      for I:=0 to C.CountContact-1 do
        begin
          CC:=C.Contact[I];
          if Not CC.IsCanSendValue then Continue;
          if Length(S) <> 0 then S := S + ',';
          S := S + 'ov' + C.Contact[I].GetName + '[' + IntToStr(C.Contact[I].Dimension + 1) + ']';
        end;
      if S<>'' then Lines.Add('    char '+S+'; // Pins values (output)');
      Lines.Add('');

      Lines.Add('  '+aName+'(IHLCCAD* aHLCCAD)');
      Lines.Add('  {');
      Lines.Add('    Valid = false;');
      Lines.Add('    HLCCAD = aHLCCAD;');
      Lines.Add('    int dim;');
      Lines.Add('');
      Lines.Add('    // Check contacts');
      Lines.Add('    if (HLCCAD->GetContactCount() != '+IntToStr(C.CountContact)+')');
      Lines.Add('      { HLCCAD->ErrorMsg(erContactsCount, NULL); return; };');
      Lines.Add('');
      aCheckType(mtIn ,'mtIN');
      aCheckType(mtOut,'mtOUT');
      aCheckType(mtBI ,'mtBI');
      Lines.Add('    sName = "'+aName+'";');
      Lines.Add('    Valid = true;');
      Lines.Add('  }');
      Lines.Add('');
      if Strs.Objects[ssAutoStart]<>nil then
        begin
          Lines.Add('  void AutoStart()');
          Lines.Add('  {');

          for I:=0 to C.CountContact-1 do
            begin
              CC:=C.Contact[I];
              if Not CC.IsCanSendValue then Continue;
              Lines.Add('    if (p'+CC.Name+') HLCCAD.SetContactValue(p'+CC.GetName+', ov'+CC.GetName+');');
            end;

          Lines.Add('  }');
          Lines.Add('');
        end;
      if Strs.Objects[ssForm]<>nil then
        begin
{          Lines.Add('procedure   T'+aName+'.AfterCreate;');
          Lines.Add('begin');
          Lines.Add('  // Если это первое окно -> установить Handle');
          Lines.Add('  // If this first window -> install Handle');
          Lines.Add('  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;');
          Lines.Add('  // Создать окно');
          Lines.Add('  // Create window');
          Lines.Add('  Form:=TForm.Create(nil);');
          Lines.Add('  // Отобразить окно');
          Lines.Add('  // Display window');
          Lines.Add('  Form.Show; Form.Update;');
          Lines.Add('  // Занести указатель окно в спецпеременную');
          Lines.Add('  // Set pointer a window in variable');
          Lines.Add('  FForm:=Form;');
          Lines.Add('  // Вызвать метод предка для регистрации окна');
          Lines.Add('  // Call method of ancestor for registrations of window');
          Lines.Add('  inherited;');
          Lines.Add('end;');
          Lines.Add('');}
        end;
      if Strs.Objects[ssExecAfter]<>nil then
        begin
          Lines.Add('  __int64  ExecAfter()');
          Lines.Add('  {');
          Lines.Add('    return 1;');
          Lines.Add('  };');
          Lines.Add('');
        end;
      if Strs.Objects[ssOnChanged]<>nil then
        begin
          Lines.Add('  void OnChanged()');
          Lines.Add('  {');
          Lines.Add('  };');
          Lines.Add('');
        end;
      Lines.Add('};');
      Lines.Add('');
      Lines.Add('extern "C" IModel** __stdcall __export '+C.Name+'_Init(IHLCCAD **HLCCAD, int Action)');
      Lines.Add('{');
      Lines.Add('   static IModel *m;');
      Lines.Add('   m = new '+C.Name+'(*HLCCAD);');
      Lines.Add('   return &m;');
      Lines.Add('}');
      Lines.SaveToFile(aFileName);
    finally
      Lines.Free;
    end;
  end;

begin
  Strs:=TStringList.Create;
  try
    Strs.Add('OnChanged');
    Strs.Add('ExecAfter');
    Strs.Add('Form support');
    Strs.Add('AutoStart');
    Strs.Add('Unit, not library');
    if not SelectStrings('Source', Strs, False, True) then abort;

    if EditorControl.ActivePage=CorpusEditor then FSelect:=FCorpus;
    aReadData;
    C:=TCorpus(FSelect);
    if aName='' then aName:=C.Name;
    aFileName:='';
    if aFileName = '' then
      begin
        Strs2 := TStringList.Create;
        try
          Strs2.Add('C++');
          Strs2.Add('Object pascal');
          if not SelectStrings('Language', Strs2, False, False) then abort;

          Lang := -1;
          if Strs2.Objects[0] <> nil then Lang := 0
            else
          if Strs2.Objects[1] <> nil then Lang := 1
            else abort;
        finally
          Strs2.Free;
        end;

        case Lang of
          0 : BuildCppSource;
          1 : BuildPascalSource;
          else abort;
        end;
      end;
  finally
    Strs.Free;
  end;
     
  if ExistFile(aFileName) then
    TextManager.OpenFromFile(aFileName);
end;

procedure TDeviceEditorForm.SCorpusPopupMenuPopup(Sender: TObject);
  Function  aUpdateParametersMenu(C : TCorpus) : boolean;
  Var
    I : integer;
    P : TDeviceParameter;
    M : TMenuItem;
  begin
    Result:=False;
    // Clear submenu
    for I:=MDeviceParametersList.Count-1 downto 0 do MDeviceParametersList.Delete(I);
    // If empty then exit
    if Not Assigned(C) then Exit;
    if Not Assigned(C.FParameters) then Exit;
    // Create submenu
    for I:=0 to C.FParameters.Count-1 do
      begin
        P:=C.FParameters[I];
        if Not P.ShowMenu then Continue;
        M:=TMenuItem.Create(MDeviceParametersList);
        try
          M.Caption:=P.Caption;
          M.Tag:=Integer(P);
          M.OnClick:=MCorpusParameterItemClick;
          MDeviceParametersList.Add(M);
        except
          M.Free; raise;
        end;
      end;
    if MDeviceParametersList.Count=0 then Exit;
    Result:=True;
  end;
  procedure ReadScripts;
  var
    L : TStringList;
    I : integer;
    M : TMenuItem;
    SS : TSectionStrings;
  begin
    MCorpusScripts.Clear;
    L:=FindFiles('.sct', ProgramPath+'Scripts\', True);
    SS:=nil;
    try
      MCorpusScripts.Visible:=L<>nil;
      if L=nil then exit;
      SS:=TSectionStrings.Create;
      for I:=0 to L.Count-1 do
        begin
          M:=TMenuItem.Create(MCorpusScripts);
          try
            M.Hint:=L[I];
            try
              SS.LoadFromFile(M.Hint);
              SS.ReadSection('Default',nil);
              M.Caption:=SS.ReadString('Caption',ExtractFileName(M.Hint));
            except
            end;
            if M.Caption='' then M.Caption:=M.Hint;
            M.OnClick:=MCorpusScriptsItem;
            MCorpusScripts.Add(M);
          except
            M.Free; raise;
          end;
        end;

    finally
      SS.Free; L.Free;
    end;
  end;
begin
//  MDeviceSourceText.Visible:=TCorpus(FSelect).ModelTypeInt=dmDLL;
  MDeviceReference .Checked:=TCorpus(FSelect).Reference;
  MDeviceParametersList.Visible:=aUpdateParametersMenu(Pointer(FSelect));
  MDeviceScheme.Enabled:=TCorpus(FSelect).ModelType[dmScheme] and Not (FSelect as TCorpus).Project.HideScheme;

  MDeviceDLLModel.Checked:=TCorpus(FSelect).ModelType[dmDLL];
  MDeviceSchemeModel.Checked:=TCorpus(FSelect).ModelType[dmScheme];
  MDeviceBlackBox.Checked:=TCorpus(FSelect).ModelType[dmBlackBox];

  ReadScripts;
end;

procedure TDeviceEditorForm.MCorpusScriptsItem(Sender: TObject);
var
  SS : TSectionStrings;
  Params : string;
  I      : integer;
  S      : string;
begin
  SS:=TSectionStrings.Create;
  try
    SS.LoadFromFile({ProgramPath+'Scripts\'+}TMenuItem(Sender).Hint);
    SS.ReadSection('Default',nil);
    for I:=0 to SS.ReadInteger('ParamCount',-1)-1 do
      begin
        S:=SS.ReadString('Param'+IntToStr(I),'');
        if S<>'' then
          if S[1]='%' then
            if CompareText(S,'%Project')=0 then S:=TCorpus(FSelect).Project.FileName
              else
            if CompareText(S,'%DeviceName')=0 then S:=TCorpus(FSelect).FileName
              else
            if CompareText(S,'%ScriptDir')=0 then S:=ExtractFilePath(ProgramPath+SS.ReadString('Script',''))
              else
            S:='';
        Params:=Params+#13+S;
      end;
    if Params<>'' then Delete(Params,1,1);
    try
      CLManager.CScheme:=FScheme;
      CLManager.CCorpus:=TCorpus(FSelect);
      CLManager.Run(SetRelativePath(ProgramPath, SS.ReadString('Script','')),Params);
    finally
      CLManager.CScheme:=nil;
      CLManager.CCorpus:=nil;
    end;
  finally
    SS.Free;
  end;
end;

procedure TDeviceEditorForm.MCorpusParameterItemClick(Sender: TObject);
Var
  P     : TDeviceParameter;
  CO,CN : TCorpus;
begin
  P:=TDeviceParameter(TMenuItem(Sender).Tag);
  CN:=Pointer(FSelect);
  CO:=TCorpus(CN).CopyTo;
  try
    if Not P.EditValue(CN,FScheme, nil) then
      begin FScheme.Corpus[CN.IndexOf]:=CO; CO:=nil; Exit; end;
    if CN.Reference then FScheme.UpdateReference(CN);
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnCorpus,
      TEHCorpusEdit.Create(CN.IndexOf,CO,TCorpus(CN).CopyTo));
    CO:=nil; 
    {$ENDIF}
  finally
    CO.Free;
  end;
  P.Default:=False;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MAddCorpusCopyClick(Sender: TObject);
Var
  C   : TCorpus;
  P   : TPoint;
  //Step : integer;
begin
  //Step:=FScheme.Step;
  C:=TCorpus(FSelect);
  try
    C.Reference:=(Sender=MAddCorpusReference);
    P:=Position; PointToGrid(P,Step);
    FScheme.AddCorpusTo(P.X,P.Y,C,True);
    FScheme.MakeHubs;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnCorpus,
      TEHCorpusEdit.Create(C.IndexOf,nil,C.CopyTo));
    ActiveDevice.PasteToHistory(hnScroll,TEHScroll.Create(
      FPos,SImage.Delta));
    {$ENDIF}
  except
    C.Free; raise;
  end;
  DrawCorpus; DrawScheme;
end;

procedure TDeviceEditorForm.MAddCorpusCancelClick(Sender: TObject);
begin
  FSelect.Free;
  FSelect:=nil;
end;

procedure TDeviceEditorForm.MDeviceHelpClick(Sender: TObject);
begin
  TCorpus(FSelect).ShowHelp;
end;

procedure TDeviceEditorForm.MZoomClick(Sender: TObject);
begin
  if WindowState=wsNormal then
    WindowState:=wsMaximized
  else
    WindowState:=wsNormal;
end;

procedure TDeviceEditorForm.MSchemeCorpusClick(Sender: TObject);
begin
  OpenCorpusEditor(-1);
end;

procedure TDeviceEditorForm.MBlockSetDelayClick(Sender: TObject);
Var
  Block : TBlock;
  C     : TCorpus;
  I     : integer;
  D     : TTime;
begin
  D:=1;
  TDelayEditForm.Create_(D).Release;
  Block:=TBlock.Create(BlockRect,FScheme);
  try
    Block.Assign(False);
    for I:=0 to Block.Count-1 do
      if Block[I] is TCorpus then
        begin
          C:=Pointer(Block[I]);
          C.Delay:=D;
        end;
  finally
    Block.Free;
  end;
  //SchemeModified:=True;
  AutoSave;
end;

procedure TDeviceEditorForm.MSchemeSetdelayClick(Sender: TObject);
Var
  I : integer;
  D : TTime;
begin
  D:=1;
  TDelayEditForm.Create_(D).Release;
  for I:=0 to FScheme.CountCorpus-1 do
    FScheme.Corpus[I].Delay:=D;
  FScheme.Modified:=True;
  //SchemeModified:=True;
  AutoSave;
end;

procedure TDeviceEditorForm.MDeviceReferenceClick(Sender: TObject);
begin
  with TCorpus(FSelect) do Reference:=Not Reference;
  FScheme.UpdateReference(TCorpus(FSelect));
  SchemeModified:=True;
  UpdateSchemeEditor;
end;

procedure TDeviceEditorForm.MBlockSetClick(Sender: TObject);
Var
  Block : TBlock;
  C     : TCorpus;
  I     : integer;
  F     : boolean;
begin
  F:=(Sender=MBlockSet);
  Block:=TBlock.Create(BlockRect,FScheme);
  try
    Block.Assign(False);
    for I:=0 to Block.Count-1 do
      if Block[I] is TCorpus then
        begin
          C:=Pointer(Block[I]);
          C.Reference:=F;
          FScheme.UpdateReference(C);
        end;
  finally
    Block.Free;
  end;
  SchemeModified:=True;
end;

procedure TDeviceEditorForm.CButtonParametersClick(Sender: TObject);
begin
  TFormDeviceParameters.Create_(FCorpus.FParameters,FCorpus).Release;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.MDeviceParameterClick(Sender: TObject);
begin
  TFormDeviceParameters.Create_(TCorpus(FSelect).FParameters,FSelect).Release;
  //SchemeModified:=True;
  AutoSave;
end;

procedure TDeviceEditorForm.ButtonIO2ContactClick(Sender: TObject);
Var
  MC : TCorpus;
  MS : TScheme;
  IO : TIOContact;
  C  : TContact;
  I,Cnt : integer;
  Side  : byte;
  Y     : integer;
  R     : TRect;
  S     : string;
  T     : byte;
  Function aInvertType(T : byte) : byte;
  begin
    if T=mtIn then Result:=mtOut
      else
    if T=mtOut then Result:=mtIn
      else Result:=T;
  end;
  Function aCheckSide(T : byte) : byte;
  begin
    if T=mtIn then Result:=drLeft
      else Result:=drRight;
  end;
begin
  // Копирование входов схемы на корпус
  MC:=ActiveDevice.MCorpus;
  MS:=ActiveDevice.Scheme;
  if Not Assigned(MC) or Not Assigned(MS) then Exit;
  Cnt:=0;
  // По всем контактам
  for I:=0 to MS.CountContact-1 do
    begin
      IO:=MS.Contact[I]; C:=nil;
      // Если контакт не найден
      if Not MC.FindContactByName(IO.Name,C) then
        begin
          // Найдём место
          T:=aInvertType(IO.MType); Side:=aCheckSide(T); Y:=0;
          While Not MC.GetFreePlaceForContact(T,Side,Y) do
            begin R:=MC.Bounds; Inc(R.Bottom,Step); MC.Bounds:=R; end;
          // Создадим контакт
          C:=TContact.Create(IO.Name,Side,Y,0,aInvertType(IO.MType),IO.Dimension,MC);
          C.PType:=IO.PType;
          C.CType:=IO.CType;
          MC.FContact.Add(C);
          C.Caption:=IO.Caption;
          if IO.Dimension>1 then C.CType:=ctBus;
          Inc(Cnt);
        end
      else
        // Если контакт найден
        begin
          // Скопируем параметры
          C.MType:=aInvertType(IO.MType);
          C.PType:=IO.PType;
          C.CType:=IO.CType;
          C.Dimension:=IO.Dimension;
          C.Caption:=IO.Caption;
        end;
    end;
  CorpusControl.ItemIndex:=0;
  EditorControl.SelectNextPage(False);
  CorpusModified:=True; DrawCorpus;
  S:=Format(Ph(phdeContactsWasAdd),[IntToStr(Cnt)]);
  if MC.CountContact<>MS.CountContact then
    S:=S+#13#10+Ph(phdeCorpusHaveManyContacts);
  MessageDlg(S,mtInformation,[mbOk],0);
end;

procedure TDeviceEditorForm.FHidePanelButtonClick(Sender: TObject);
begin
  FEditorShowButtons:=Not PanelButtons_.Visible;
  PanelButtons_.Visible:=FEditorShowButtons;
  ButtonPanel.Visible:=FEditorShowButtons;
  FormResize(Sender);
end;

procedure TDeviceEditorForm.MIORotateClick(Sender: TObject);
Var
  P,OIO,NIO : TIOContact;
begin
  P:=TIOContact(FSelect);
  OIO:=P.CopyTo; NIO:=nil;
  try
    if P.Side=drLeft then P.Side:=drRight else P.Side:=drLeft;
    NIO:=P.CopyTo;
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnIO,TEHIOEdit.Create(P.IndexOf,OIO,NIO));
    {$ENDIF}
    //SchemeModified:=True;
    AutoSave;
    DrawScheme;
  except
    OIO.Free;
    NIO.Free;
    raise;
  end;
end;

procedure TDeviceEditorForm.CEditCommentDblClick(Sender: TObject);
begin
//  CEditComment.Lines.Text:=InputMemo(CEditComment.Lines.Text);
  TFormSectionEditor.Create_(CEditComment.LInes);
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
end;

procedure TDeviceEditorForm.CEditHelpFileAfterDialog(Sender: TObject;
  var Name: String; var Action: Boolean);
begin
  Name:=ExtractRelativePath(ExtractFilePath(FCorpus.ProjectName),Name);
end;

procedure TDeviceEditorForm.FNewContactClick(Sender: TObject);
begin
  if EditorControl.ActivePage<>CorpusEditor then Exit;
  if ButtonNewContact.Enabled then ButtonNewContactClick(Sender);
end;

procedure TDeviceEditorForm.FNewTextClick(Sender: TObject);
begin
  if EditorControl.ActivePage<>CorpusEditor then Exit;
  if ButtonNewText.Enabled then ButtonNewTextClick(Sender);
end;

procedure TDeviceEditorForm.MSchemeSaveAsBitmapClick(Sender: TObject);
Var
  FileName : string;
  Stm      : TFileStream;
  R        : TRect;
  Img      : TImageWithScroll;
begin
  FileName:='';
  if Not ChooseFile(Ph(phdeMSchemeSaveAsBitmap),Ph(phBitmapFileExtension),'.bmp',FileName,False) then Exit;
  R:=FScheme.Bounds;
  R.Right:=R.Right-R.Left;
  R.Bottom:=R.Bottom-R.Top;
  Stm:=nil; Img:=TImageWithScroll.Create(nil);
  try
    Img.Width:=R.Right; Img.Height:=R.Bottom;
    Img.Picture:=nil; Img.UpDate;
    Img.Clear(Palette[clSpace].Color);
    FScheme.Draw(Img,Palette);
    Stm:=TFileStream.Create(FileName,fmCreate);
    Img.Picture.Bitmap.SaveToStream(Stm);
  finally
    Stm.Free; Img.Free;
  end;
end;

procedure TDeviceEditorForm.MDeviceDLLModelClick(Sender: TObject);
begin
  TCorpus(FSelect).SetModelType(dmDLL);
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MDeviceSchemeModelClick(Sender: TObject);
begin
  TCorpus(FSelect).SetModelType(dmScheme);
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.MDeviceModelParametersClick(Sender: TObject);
begin
  TCorpusParametersForm.Create_(TCorpus(FSelect)).Release;
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.ButtonStartHelpClick(Sender: TObject);
begin
  FSelect:=FCorpus;
  MDeviceHelpClick(Sender);
end;

procedure TDeviceEditorForm.CallCorpusExtEditor(aCorpus : TCorpus; const aProcName : string);
var
  CO,C : TCorpus;
begin
  {$IFNDEF NoUndo}
  CO:=aCorpus;
  C:=CO.CopyTo;
  try
  {$ENDIF}
    CallDeviceEditor(CO,FScheme,aProcName);
    if CO.Reference then FScheme.UpdateReference(CO);
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnCorpus,
      TEHCorpusEdit.Create(CO.IndexOf,C,CO.CopyTo));
    C:=nil;
  finally
    C.Free;
  end;
  {$ENDIF}
  //SchemeModified:=True;
  AutoSave;
  UpdateSchemeEditor;
end;

procedure TDeviceEditorForm.MCorpusExtEditorClick(Sender: TObject);
begin
  CallCorpusExtEditor(TCorpus(FSelect),'');
  fScheme.MakeHubs;
  UpdateSchemeEditor;
end;

procedure TDeviceEditorForm.SchemePopupMenuPopup(Sender: TObject);
var I : integer;
  Function aNewItem : TMenuItem;
  var C : TCPU;
  begin
    C:=CPUList[I];
    Result:=TMenuItem.Create(MSchemeNewBlackBox);
    try
      Result.Caption:=C.Caption;
      Result.OnClick:=CreateBlackBox;
      Result.Tag:=I;
    except
      Result.Free; raise;
    end;
  end;
begin
  MSchemeNewBlackBox.Clear;
  MSchemeNewBlackBox.Enabled:=CPUList.Count>0;
  for I:=0 to CPUList.Count-1 do
    begin
      MSchemeNewBlackBox.Add(aNewItem);
    end;
end;

Procedure TDeviceEditorForm.CreateBlackBox(Sender : TObject);
Var
  C : TCorpus;
  P : TPoint;
begin

  if TMenuItem(Sender).Caption = '&MPA' then
    begin
	  BuildMpa(FCorpus, FScheme, 'src.mpc');
	  UpdateCorpusEditor;
	  UpdateSchemeEditor;
	  SchemeModified := false;
	  CorpusModified := false;
      exit;
    end;

  C:=TCorpus.Create(Ph(phNewDeviceName),SetExt(FScheme.Project.NewFileName,CorpusExt),
    FScheme.Project.FileName,DefaultDeviceSize,FScheme);
  try
    C.ModelTypeInt:=dmBlackBox;
    C.Parameters[dpBlackBoxName]:=CStrToStr(TMenuItem(Sender).Caption);
    P:=Position; PointToGrid(P,Step);
    FScheme.AddCorpusTo(P.X,P.Y,C,True);
    {$IFNDEF NoUndo}
    ActiveDevice.AddToHistory(hnCorpus,
      TEHCorpusEdit.Create(C.IndexOf,nil,C.CopyTo));
    {$ENDIF}
    //SchemeModified:=True;
    AutoSave;
    DrawScheme;
  except
    C.Free; raise;
  end;
  DrawCorpus;
  CallCorpusExtEditor(C,'Creator');
end;

procedure TDeviceEditorForm.MDeviceBlackBoxClick(Sender: TObject);
begin
  TCorpus(FSelect).SetModelType(dmBlackBox);
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.CLabelModifiedStrMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Shift=[ssAlt,ssCtrl,ssLeft,ssDouble] then
    CLabelModifiedStr.Caption:=FCorpus.FileName+CLabelModifiedStr.Caption;
end;

procedure TDeviceEditorForm.Setbusnames1Click(Sender: TObject);
var I,J : integer;
begin
  for I:=0 to FScheme.GetContactCount-1 do
    with TContact(FScheme.FContact[I]) do
      if (BusName='') and (Hub=nil) then
        if Caption='' then BusName:=Name else BusName:=Caption;
  for I:=0 to FScheme.GetCorpusCount-1 do
    with TCorpus(FScheme.FCorpus[I]) do
      for J:=0 to Contacts.Count-1 do
        with TContact(Contacts[J]) do
          if (BusName='') and (Hub=nil) then
        if Caption='' then BusName:=Name else BusName:=Caption;
  //SchemeModified:=True;
  AutoSave;
  UpdateSchemeEditor;
end;

procedure TDeviceEditorForm.MCorpusReloadPackageClick(Sender: TObject);
begin
  FScheme.UpdateReference(TCorpus(FSelect),True);
  //SchemeModified:=True;
  AutoSave;
  UpdateSchemeEditor;
end;

procedure TDeviceEditorForm.MDeleteAllClick(Sender: TObject);
begin
  if FCorpus=nil then Exit;
  FSelect:=nil;
  FCorpus.Contacts.FreeAll;
  //CorpusModified:=True;
  ButtonSaveCorpusClick(Self);
  ButtonContact2IOClick(Self);
  DrawCorpus;
end;

procedure TDeviceEditorForm.FormMouseWheel(Sender: TObject;
  Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint;
  var Handled: Boolean);
var
  S : TScrollBar;
  I : TImageWithScroll;
begin
  if EditorControl.ActivePageIndex=0 then I:=CImage else I:=SImage;

  if GetKeyState(VK_CONTROL)<0 then
  begin
  if PtInRect(I.BoundsRect,I.ScreenToClient(MousePos)) then
  begin
    if WheelDelta > 0 then
        ReSize(1)
    else
        ReSize(-1);
    Handled:=true;
  end
  end
  else
  if PtInRect(I.BoundsRect,I.ScreenToClient(MousePos)) then
    begin
      if ssShift in Shift then
        S:=I.HorScrollBar else S:=I.VerScrollBar;
      if S<>nil then
        begin
          S.Position:=S.Position-(Round(WheelDelta*sqr(FScheme.Zoom)) div Step);
          Handled:=True;
        end;
    end;
end;

procedure TDeviceEditorForm.MDeviceFPSLIClinksClick(Sender: TObject);
begin
  TFormFPSLICEditor.Create_(Pointer(FSelect),True);
  //SchemeModified:=True;
  AutoSave;
  DrawScheme;
end;

procedure TDeviceEditorForm.ButtonTextClick(Sender: TObject);
begin
  SetRegime(rgText);
end;

procedure TDeviceEditorForm.MKeysClick(Sender: TObject);
begin
  if EditorControl.ActivePage <> SchemeEditor then exit;
  if Sender = MUp then SVScrollBar.Position := SVScrollBar.Position - Step
    else
  if Sender = MDown then SVScrollBar.Position := SVScrollBar.Position + Step
    else
  if Sender = MLeft then SHScrollBar.Position := SHScrollBar.Position - Step
    else
  if Sender = MRight then SHScrollBar.Position := SHScrollBar.Position + Step
    else
  if Sender = MPgUp then SVScrollBar.Position := SVScrollBar.Position - SVScrollBar.Height
    else
  if Sender = MPgDown then SVScrollBar.Position := SVScrollBar.Position + SVScrollBar.Height
    else
  if Sender = MPgUp then SVScrollBar.Position := SVScrollBar.Position - SVScrollBar.Height
    else
  if Sender = MPgLeft then SHScrollBar.Position := SHScrollBar.Position - SHScrollBar.Width
    else
  if Sender = MPgRight then SHScrollBar.Position := SHScrollBar.Position + SHScrollBar.Width;
end;

procedure TDeviceEditorForm.ButtonGridClick(Sender: TObject);
begin
  SImage.ShowGrid := ButtonGrid.Down;
  Self.DrawScheme;
end;

procedure TDeviceEditorForm.NameControlBeforeDeleteTab(Sender: TObject;
  TabIndex: Integer; var DoDelete: Boolean);
begin
  CloseDeviceEditors(TabIndex);
  DoDelete := False;
end;

procedure TDeviceEditorForm.TimerSRendererTimer(Sender: TObject);
begin
  TimerSRenderer.Enabled := False;

  if not FNeedRedrawScheme then
    Exit;

  FNeedRedrawScheme := False;

  DrawScheme;

  if FNeedRedrawScheme then
    TimerSRenderer.Enabled := True;
end;

procedure TDeviceEditorForm.TimerCRendererTimer(Sender: TObject);
begin
  TimerCRenderer.Enabled := False;

  if not FNeedRedrawCorpus then
    Exit;

  FNeedRedrawCorpus := False;

  DrawCorpus;

  if FNeedRedrawCorpus then
    TimerCRenderer.Enabled := True;
end;

end.
