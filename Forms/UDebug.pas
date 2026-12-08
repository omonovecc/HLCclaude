unit UDebug;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, ExtCtrls, StdCtrls, UImageWithScroll, Buttons, IntTypes,
  TimeNavigatorForm, Broadcasting, Constants, EnvOptionsForm,
  DragDrop, UConsts, SystemPlus, USections, UExtDesigner, Resources,
  UHelp, UFormCascade, IntTypesExt, UDeviceParameter,
  teTextEditor, WindowsPlus, SchemeModel, UMath,
  UValueViewer, UValueViewPage, uVCLExt, wiTypes, uTree,
  WinterSupport, MemoryExt, CorpusModel,
  USystem, UScheme, UCorpus, UBaseClass, Menus, UPicture, uStrs;

type
  TDebugID = (diCorpus,diContact,diIO);
  STDebugID = set of TDebugID;

  TDebugForm = class(TForm)
    PanelMain: TPanel;
    NameControl: TTabControl;
    PanelImage: TPanel;
    Image: TImageWithScroll;
    VScrollBar: TScrollBar;
    PanelButtons: TPanel;
    ButtonRun: TSpeedButton;
    ButtonTrace: TSpeedButton;
    ButtonSave: TSpeedButton;
    ButtonReturnValue: TSpeedButton;
    ButtonStop: TSpeedButton;
    DebugMenu: TPopupMenu;
    MClose: TMenuItem;
    CorpusMenu: TPopupMenu;
    MOpenScheme: TMenuItem;
    ButtonFrom: TSpeedButton;
    MSetNotation: TMenuItem;
    MHelp: TMenuItem;
    MZoom: TMenuItem;
    MMemory: TMenuItem;
    MShowforms: TMenuItem;
    MDizassembler: TMenuItem;
    ContactMenu: TPopupMenu;
    MHistory: TMenuItem;
    MDiagram: TMenuItem;
    MSetNotation2: TMenuItem;
    N1: TMenuItem;
    MCorpusHistory: TMenuItem;
    MCorpusHistoryContacts: TMenuItem;
    MCorpusHistoryWith: TMenuItem;
    MCorpusDiagram: TMenuItem;
    MCorpusDiagramContacts: TMenuItem;
    MCorpusDiagramWith: TMenuItem;
    MCorpusHistoryIOs: TMenuItem;
    MCorpusHistoryWithout: TMenuItem;
    MCorpusDiagramIOs: TMenuItem;
    MCorpusDiagramWithout: TMenuItem;
    MCorpusHistoryCorpuses: TMenuItem;
    MCorpusDiagramCorpuses: TMenuItem;
    Panel1: TPanel;
    HScrollBar: TScrollBar;
    PanelRightBottomConer: TPanel;
    MParameters: TMenuItem;
    N3: TMenuItem;
    MCorpusParameters: TMenuItem;
    MDSP: TMenuItem;
    MCorpusDSP: TMenuItem;
    MCorpusDSPContacts: TMenuItem;
    MCorpusDSPIOs: TMenuItem;
    MCorpusDSPCorpuses: TMenuItem;
    MCorpusDSPWithout: TMenuItem;
    MCorpusDSPWith: TMenuItem;
    MSource: TMenuItem;
    MStack: TMenuItem;
    MRegisters: TMenuItem;
    MBits: TMenuItem;
    ViewTypeComboBox: TComboBox;
    MVariables: TMenuItem;
    N2: TMenuItem;
    MTestFile: TMenuItem;
    N4: TMenuItem;
    MCorpusTestFile: TMenuItem;
    MUp: TMenuItem;
    MDown: TMenuItem;
    MLeft: TMenuItem;
    MRight: TMenuItem;
    mPgUp: TMenuItem;
    mPgDown: TMenuItem;
    mPgLeft: TMenuItem;
    mPgRight: TMenuItem;
    TimerRenderer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure VScrollBarChange(Sender: TObject);
    procedure NameControlChange(Sender: TObject);
    procedure ImageMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure ImageStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure ImageDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure ImageDblClick(Sender: TObject);
    procedure ImageMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure ButtonRunClick(Sender: TObject);
    procedure ButtonTraceClick(Sender: TObject);
    procedure ImageDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure ImageMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ButtonSaveClick(Sender: TObject);
    procedure ButtonReturnValueClick(Sender: TObject);
    procedure ButtonStopClick(Sender: TObject);
    procedure MCloseClick(Sender: TObject);
    procedure MOpenSchemeClick(Sender: TObject);
    procedure ButtonFromClick(Sender: TObject);
    procedure CorpusMenuPopup(Sender: TObject);
    procedure MSetNotationClick(Sender: TObject);
    procedure MHelpClick(Sender: TObject);
    procedure MZoomClick(Sender: TObject);
    procedure MMemoryClick(Sender: TObject);
    procedure MRegistersClick(Sender: TObject);
    procedure MDizassemblerClick(Sender: TObject);
    procedure MShowformsClick(Sender: TObject);
    procedure MHistoryClick(Sender: TObject);
    procedure MDiagramClick(Sender: TObject);
    procedure MCorpusHistoryClick(Sender: TObject);
    procedure MCorpusDiagramClick(Sender: TObject);
    procedure MCorpusHistoryContactsClick(Sender: TObject);
    procedure NameControlChanging(Sender: TObject;
      var AllowChange: Boolean);
    procedure FormActivate(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure MCorpusParametersClick(Sender: TObject);
    procedure ContactMenuPopup(Sender: TObject);
    procedure MDSPClick(Sender: TObject);
    procedure MSourceClick(Sender: TObject);
    procedure MStackClick(Sender: TObject);
    procedure MBitsClick(Sender: TObject);
    procedure ViewTypeComboBoxChange(Sender: TObject);
    procedure MVariablesClick(Sender: TObject);
    procedure MTestFileClick(Sender: TObject);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
    procedure MKeysClick(Sender: TObject);
    procedure TimerRendererTimer(Sender: TObject);
  private
    { Private declarations }
    FCI      : IFormControl;
    FCaption : string;

    HotKeyId1 : Integer;
    HotKeyId2 : Integer;
    FLocked  : integer;
    FTime    : TTime;
    FScheme  : TNList;
    Position : TPoint;
    FSelect  : TBaseClass;
    FLock    : boolean;
    ImageList : TImageListNamed;

    //
    FIsDragging : Boolean;
    FIsMaybeClick : Boolean;
    FStartMousePos : TPoint;
    FStartScrollPos : TPoint;

    FNeedRedraw : Boolean;
    //

    Function  GetAScheme : TScheme;
    Function  GetContactValueByXY(X,Y : integer; Var R : TRect) : TContact;

    procedure SetTime(ATime : TTime);
    property  Time: TTime read FTime write SetTime;
    function  TimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
    function  ExportContactsValues(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
    Procedure OnMemoryesClick(Sender : TObject);
    procedure Fresh;

    Function  GetModified : boolean;
    Procedure SetModified(F : boolean);
    Procedure SaveAll;


    Procedure Lock;
    Procedure Unlock;

    Function  GetCountPage : integer;
    Function  GetActivePage : integer;
    Procedure SetActivePage(I : integer);
    Function  GetScheme(Index : integer) : TScheme;

    Procedure SaveParameters(Index : integer);
    Procedure SelectLinkedContacts(C : TContact; State : integer);
    Procedure SetFocusedPosition(P : TPoint);

//    Procedure   OnMoving(Var Message: TMessage); message WM_MOVING;
//    Procedure   OnSizing(Var Message: TMessage); message WM_SIZING;
  public
    { Public declarations }
    EditEnabled : boolean;
    MenuPos     : TPoint;
    procedure ReSize(I:Integer);
    property  Modified   : boolean read GetModified write SetModified;
    property  AScheme    : TScheme read GetAScheme;
    property  CountPage  : integer read GetCountPage;
    property  ActivePage : integer read GetActivePage write SetActivePage;
    property  Schemes[Index : integer] : TScheme read GetScheme;
    property  FocusedPosition : TPoint write SetFocusedPosition;

    Procedure NewDevice(TS : TSchemeModel);
    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
    Procedure Draw;
    Procedure DrawAll;
    Procedure ChangeMode;

    Procedure LightItem(Item : TDebugID; ID,ID2 : TID);
    Procedure DarkItems(Items : STDebugID);
    Function  SelectTreeScheme(TS : TSchemeModel) : boolean;
    Procedure LoadDesktop(DSK : TSectionStrings);
    Procedure SaveDesktop(DSK : TSectionStrings; Index : integer);
  end;

Function  OpenDebugWindow(TS : TSchemeModel) : TDebugForm;
Function  SearchDebugWindow(TS : TSchemeModel) : integer;
Procedure InitValueMenuItems(Corpus : TDLLLinker; MRegs,MBits,MMemory,MSource,MDizAsm,MStack,MValues : TMenuItem; OnClick : TNotifyEvent; ImageList : TImageListNamed = nil);

var
  DebugForm: TDebugForm;
Const
  ValueAsPC : TMemory = nil;
  ValueAsSP : TMemory = nil;

implementation

{$R *.DFM}
Uses
  uDesktop,
  WInterSupport2,
  UContactParameters, UCorpusParameters,
  UProjectInspector, UCLConsts, UMain, UCMConsts,
  UProject, ULanguage, Phrase, UValueEditor, UDrag,
  UOutputParameters, UEnumerateType, ModelingSession,
  Shadow, ContactModel;

function OpenDebugWindow(TS : TSchemeModel):TDebugForm;
var I : integer;
begin
  if ShiftState then begin DebugForm:=nil; I:=-1; end
    else I:=SearchDebugWindow(TS);
  if DebugForm=nil then
    Application.CreateForm(TDebugForm, DebugForm);
  Result:=DebugForm;
  if DebugForm<>nil then
    if I<0 then DebugForm.NewDevice(TS)
      else DebugForm.ActivePage:=I;
  if Assigned(DebugForm) then ShowWindow(DebugForm); 
end;

{Procedure   TDebugForm.OnMoving(Var Message: TMessage);
Begin
  OnGridMoving(Message,WindowsGrid);
End;

Procedure   TDebugForm.OnSizing(Var Message: TMessage);
Var
  R : TRect;
Begin
  OnGridSizing(Message,WindowsGrid);
  R:=TRect(Pointer(Message.LParam)^);
  if R.Right-R.Left<80 then R.Right:=R.Left+80;
  if R.Bottom-R.Top<240 then R.Bottom:=R.Top+240;
  TRect(Pointer(Message.LParam)^):=R;
End;
}
Procedure TDebugForm.SetFocusedPosition(P : TPoint);
Begin
  { ≈сли не нужно скролировать }
  if (P.X>=Image.Delta.X) and (P.X<Image.Delta.X+Image.Width) and
    (P.Y>=Image.Delta.Y) and (P.Y<Image.Delta.Y+Image.Height) then
      Exit;
  P.X:=Max( 0, Min( Image.HorScrollBar.Max, P.X-(Image.Width  div 2)));
  P.Y:=Max( 0, Min( Image.VerScrollBar.Max, P.Y-(Image.Height div 2)));
  Image.Delta:=P;
  Draw;
End;

Procedure TDebugForm.LoadDesktop(DSK : TSectionStrings);
Var
  I,C : integer;
  P   : TPoint;
  F   : boolean;
Begin
  if Not Assigned(Self) then Exit;
  F:=Visible; FLock:=True;
  try
//    Hide;
    ClientWidth :=DSK.ReadInteger('ClientWidth' ,ClientWidth );
    ClientHeight:=DSK.ReadInteger('ClientHeight',ClientHeight);
    Top         :=DSK.ReadInteger('Top'   ,Top   );
    Left        :=DSK.ReadInteger('Left'  ,Left  );
    Width       :=DSK.ReadInteger('Width' ,Width );
    Height      :=DSK.ReadInteger('Height',Height);
    WindowState :=DSK.ReadWindowState('State',WindowState);
    C:=DSK.ReadInteger('Count',0);
    For I:=0 to C-1 do
      Begin
        NewDevice(Session.Model.FindSchemeByPathString(
          DSK.ReadString('Scheme'+IntToStr(I),'')));
        P.X:=DSK.ReadInteger('SchemeX'+IntToStr(I),0);
        P.Y:=DSK.ReadInteger('SchemeY'+IntToStr(I),0);
        if Assigned(AScheme) then AScheme.Delta:=P;
      End;
    if NameControl.Tabs.Count=0 then
      Begin Release; Exit; End;
    NameControl.TabIndex:=DSK.ReadInteger('Active',-1);
  //  AScheme.TempPtr.Free; AScheme.TempPtr:=nil;
    Image.Delta:=AScheme.Delta;
    Lock;
    try
      FormResize(Self);
      Fresh;
    finally
      Unlock;
    End;
    if DSK.ReadBoolean('Visible',F) then Show else Hide;
  finally
    FLock:=False;
  end;
End;

Procedure TDebugForm.SaveDesktop(DSK : TSectionStrings; Index : integer);
  Procedure aSave(S : TScheme; Index : integer);
  Begin
    DSK.WriteString('Scheme'+IntToStr(Index),TSchemeModel(S.SchemeModel).GetPathAsString);
    DSK.WriteInteger('SchemeX'+IntToStr(Index),S.Delta.X);
    DSK.WriteInteger('SchemeY'+IntToStr(Index),S.Delta.Y);
  End;
Var I : integer;
Begin
  DSK.Clear;
  DSK.WriteString ('Type','DebugWindow');
  DSK.WriteWindowState('State',WindowState);
  WindowState:=wsNormal;
  DSK.WriteBoolean('Visible',Visible);
  DSK.WriteInteger('Top'   ,Top   );
  DSK.WriteInteger('Left'  ,Left  );
  DSK.WriteInteger('Width' ,Width );
  DSK.WriteInteger('Height',Height);
  DSK.WriteInteger('ClientWidth' ,ClientWidth );
  DSK.WriteInteger('ClientHeight',ClientHeight);

  DSK.WriteInteger('Active',NameControl.TabIndex);
  DSK.WriteInteger('Count',CountPage);
  For I:=0 to CountPage-1 do aSave(Schemes[I],I);
  DSK.WriteSection('Window'+IntToStr(Index),nil);
End;

Function  TDebugForm.GetModified : boolean;
Begin
  Result:=AScheme.Modified;
End;

Procedure TDebugForm.SetModified(F : boolean);
Begin
  AScheme.Modified:=F;
//  ButtonSave.Enabled:=F;
//  MainForm.Modified:=F;
End;

Function  TDebugForm.GetAScheme : TScheme;
Begin
  if NameControl.TabIndex<0 then Result:=nil
    else Result:=FScheme[NameControl.TabIndex]
End;

Procedure TDebugForm.SaveAll;
Var
  I : integer;
  Ps : TPointers;
  S  : string;
begin
  S:='';
  Ps:=TPointers.Create(
    NewPtrItem(Longint(AScheme.Project),
    NewPtrItem(Longint(@S),
    nil)));
  try
    For I:=0 to FScheme.Count-1 do
      if TScheme(FScheme[I]).Modified then
        Begin
          TScheme(FScheme[I]).SaveTo;
          S:=TScheme(FScheme[I]).FileName;
          Ps.Item[1]:=Longint(@S);
          SendAppMessage(cmResave,Longint(Ps));
        End;
  finally
    Ps.Free;
  End;
  Modified:=Modified;
End;

Procedure TDebugForm.Lock;
Begin
  Inc(FLocked);
End;

Procedure TDebugForm.Unlock;
Begin
  Dec(FLocked);
  if FLocked<0 then FLocked:=0;
  if FLocked=0 then Fresh;
End;

Function  TDebugForm.GetCountPage : integer;
Begin
  Result:=NameControl.Tabs.Count;
End;

Function  TDebugForm.GetActivePage : integer;
Begin
  Result:=NameControl.TabIndex;
End;

Procedure TDebugForm.SetActivePage(I : integer);
Begin
  NameControl.TabIndex:=I;
End;

Function  TDebugForm.GetScheme(Index : integer) : TScheme;
Begin
  Result:=FScheme[Index];
End;

Function TDebugForm.SelectTreeScheme(TS : TSchemeModel) : boolean;
Var I : integer;
Begin
  For I:=0 to CountPage-1 do
    if Schemes[I].SchemeModel=TS then
      Begin
        if Not FLock then ShowWindow(Self);
        ActivePage:=I;
        Result:=True;
        Exit;
      End;
  Result:=False;
End;

Function  TDebugForm.HandleEvent(var Message: TMessage) : boolean;

  Procedure ReDraw;
  Var I,J : integer;
  Begin
    For I:=0 to FScheme.Count-1 do
      With TScheme(FScheme[I]) do
        For J:=0 to CountCorpus-1 do TCorpus(Corpus[J]).ClearImage;
    Draw;
  End;

  Function aFindScheme(TS : TSchemeModel) : integer;
  Var I : integer;
  Begin
    For I:=0 to FScheme.Count-1 do
      if TScheme(FScheme[I]).SchemeModel=TS then
        begin Result:=I; exit; end;
    Result:=-1;
  end;

{  Procedure ChangeNone;
  Var I : integer;
  Begin
    For I:=0 to FScheme.Count-1 do
      TScheme(FScheme[I]).Modified:=False;
  End;
}
Var I : integer;
Begin
  Result:=False;

  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReDraw       :
      Begin
        Time:=Session.ModelManager.Time;
        For I:=0 to CountPage-1 do
          With Schemes[I] do
            Begin AScheme.TempPtr.Free; AScheme.TempPtr:=nil; End;
        Fresh;
      End;
    cmReloadPhrase   : LoadPhrase;
    cmSaveAll_Editor : SaveAll;
    cmIsAllSave :
      Begin
        Result:=Modified;
        if Result then Message.Result:=1;
      End;
    cmModeChange : ChangeMode;
//    cmChangeNone : ChangeNone;
    cmIsOpenDebug :
      Begin
        Result:=True; //SelectTreeScheme(Pointer(Message.WParam));
        if Result then Message.Result:=Longint(Self);
      End;
    cmIsOpenScheme :
      begin
        if DebugForm=nil then DebugForm:=Self;
        Message.Result:=-1;
        if Message.WParam=0 then exit;
        Message.Result:=aFindScheme(Pointer(Message.WParam));
        Result:=(Message.Result>=0);
        if Result then
          begin
            DebugForm:=Self;
            Inc(Message.Result);
          end;
      end;
    cmSaveModelingDesktop :
      Begin
        Message.Result:=Message.Result+1;
        SaveDesktop(TSectionStrings(Message.WParam),Message.Result);
      End;
    cmCloseModelingWindows: Release;
  End;
End;

Procedure TDebugForm.ChangeMode;
Begin
  ButtonRun  .Enabled:=MainForm.MModelingRun  .Enabled;
  ButtonTrace.Enabled:=MainForm.MModelingTrace.Enabled;
  ButtonStop .Enabled:=MainForm.MModelingStop .Enabled;
End;

Procedure TDebugForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  FCaption:=Ph(phDebugForm);
  Caption:=FCaption;
  {$IFDEF DrawControl}
  Caption:='0';
  {$ENDIF}
  MOpenScheme            .Caption:=Ph(phdfMOpenScheme   );
  MHelp                  .Caption:=Ph(phdfMHelp         );
  MSetNotation           .Caption:=Ph(phdfMSetNotation  );
  MSetNotation2          .Caption:=Ph(phdfMSetNotation  );

  MMemory                .Caption:=Ph(phmstMemory       );
  MRegisters             .Caption:=Ph(phdfRegisters     );
  MBits                  .Caption:=Ph(phdfBits          );
  MSource                .Caption:=Ph(phdfSource        );
  MStack                 .Caption:=Ph(phdfStack         );
  MDizAssembler          .Caption:=Ph(phmstDizassembler );
  MShowForms             .Caption:=Ph(phmstShowForms    );
  MHistory               .Caption:=Ph(phmstHistory      );
  MDiagram               .Caption:=Ph(phmstDiagrams     );
  MDSP                   .Caption:=Ph(phdspTitle        );
  MVariables             .Caption:=Ph(phdfVariables     );
  MTestFile              .Caption:=Ph(phdeMTestEditor   );

  MCorpusHistory         .Caption:=Ph(phmstHistory      );
  MCorpusHistoryContacts .Caption:=Ph(phcvDropContacts  );
  MCorpusHistoryIOs      .Caption:=Ph(phcvDropIOs       );
  MCorpusHistoryCorpuses .Caption:=Ph(phcvDropCorpuses  );
  MCorpusHistoryWithout  .Caption:=Ph(phcvDropAllLocal  );
  MCorpusHistoryWith     .Caption:=Ph(phcvDropAll       );
  MCorpusDiagram         .Caption:=Ph(phmstDiagrams     );
  MCorpusDiagramContacts .Caption:=Ph(phcvDropContacts  );
  MCorpusDiagramIOs      .Caption:=Ph(phcvDropIOs       );
  MCorpusDiagramCorpuses .Caption:=Ph(phcvDropCorpuses  );
  MCorpusDiagramWithout  .Caption:=Ph(phcvDropAllLocal  );
  MCorpusDiagramWith     .Caption:=Ph(phcvDropAll       );
  MCorpusParameters      .Caption:=Ph(phdeMParameters   );
  MCorpusDSP             .Caption:=Ph(phdspTitle        );
  MCorpusDSPContacts     .Caption:=Ph(phcvDropContacts  );
  MCorpusDSPIOs          .Caption:=Ph(phcvDropIOs       );
  MCorpusDSPCorpuses     .Caption:=Ph(phcvDropCorpuses  );
  MCorpusDSPWithout      .Caption:=Ph(phcvDropAllLocal  );
  MCorpusDSPWith         .Caption:=Ph(phcvDropAll       );
  MParameters            .Caption:=Ph(phdeMParameters   );
  MCorpusTestFile        .Caption:=Ph(phdeMTestEditor   );

  ButtonSave         .Hint:=Ph(phdfHSave         );
  ButtonFrom         .Hint:=Ph(phdfHFrom         );
  ButtonRun          .Hint:=Ph(phmfHRun          );
  ButtonTrace        .Hint:=Ph(phmfHTrace        );
  ButtonStop         .Hint:=Ph(phdfHStop         );
  ButtonReturnValue  .Hint:=Ph(phdfHReturnValue  );

  ViewTypeComboBox.Items.Clear;
  ViewTypeComboBox.Items.Add(Ph(phmeoLineState           ));
  ViewTypeComboBox.Items.Add(Ph(phmeoOutputWithoutInput  ));
  ViewTypeComboBox.Items.Add(Ph(phmeoOutputValue         ));
End;

procedure TDebugForm.FormCreate(Sender: TObject);
Var
  R : TRect;
begin
  FNeedRedraw := False;

  FIsDragging := False;
  FIsMaybeClick := False;
  FStartMousePos := Point(0, 0);
  FStartScrollPos := Point(0, 0);

  DoubleBuffered:=true;

  HotKeyId1 := GlobalAddAtom('Ctrl+');
  RegisterHotKey(Handle, HotKeyId1, MOD_CONTROL, VK_ADD);
  HotKeyId2 := GlobalAddAtom('Ctrl-');
  RegisterHotKey(Handle, HotKeyId2, MOD_CONTROL, VK_Subtract);

  DebugForm:=Self;

  ImageList:=TImageListNamed.Create(17,17);
  CorpusMenu.Images:=ImageList.Images;
  MRegisters.ImageIndex:=ImageList.AddImage('REG');
  MBits.ImageIndex:=ImageList.AddImage('BIT');
  MMemory.ImageIndex:=ImageList.AddImage('MEMORY');
  MDizassembler.ImageIndex:=ImageList.AddImage('DIZASM');
  MSource.ImageIndex:=ImageList.AddImage('TEXTEDITOR');
  MStack.ImageIndex:=ImageList.AddImage('STACK');

  MCorpusHistory.ImageIndex:=ImageList.AddImage('HISTORY');
  MCorpusDiagram.ImageIndex:=ImageList.AddImage('DIAGRAMS');
  MCorpusDSP.ImageIndex:=ImageList.AddImage('DSPVIEW');

  MHistory.ImageIndex:=MCorpusHistory.ImageIndex;
  MDiagram.ImageIndex:=MCorpusDiagram.ImageIndex;
  MDSP.ImageIndex:=MCorpusDSP.ImageIndex;

  NameControl.Tabs.Clear;
  FScheme:=TNList.Create;

  VScrollBar.Align:=alRight;
  HScrollBar.Align:=alClient;

  LoadPhrase;
  ChangeMode;

  Dispatcher.AddMessageHandler(TimeChanged, cmDrawTime);
  Dispatcher.AddMessageHandler(ExportContactsValues, cmExportContactsValues);

  EditEnabled:=True;

  ViewTypeComboBox.ItemIndex:=0;

  R.Left  :=ProjectInspector.Width+1;
  R.Right :=Screen.Width;
  R.Top   :=MainForm.Height+1;
  R.Bottom:=Screen.Height-1;
  BoundsRect:=R;

  {$IFDEF NoDiagram}
  MCorpusDiagram.Visible:=False;
  MDiagram.Visible:=False;
  {$ENDIF}
  {$IFDEF NoHistory}
  MCorpusHistory.Visible:=False;
  MHistory.Visible:=False;
  {$ENDIF}
  {$IFDEF NoDSP}
  MCorpusDSP.Visible:=False;
  MDSP.Visible:=False;
  {$ENDIF}
  {$IFNDEF IEESD2000}
  MSource.Visible:=False;
  MDizassembler.Visible:=False;
  MStack.Visible:=False;
  MRegisters.Visible:=False;
  MBits.Visible:=False;
  {$ENDIF}

  Application.HookMainWindow(HandleEvent);

  UFormCascade.RegisterForm(Self,FCI);
end;

procedure TDebugForm.FormDestroy(Sender: TObject);
begin
  UnRegisterHotKey(HANDLE, HotKeyId1);
  GlobalDeleteAtom(HotKeyId1);
  UnRegisterHotKey(HANDLE, HotKeyId2);
  GlobalDeleteAtom(HotKeyId2);
  ImageList.Free;
  
  UFormCascade.UnRegisterForm(FCI);
  FCI:=nil;

  Dispatcher.DelHandler(TimeChanged);
  Dispatcher.DelHandler(ExportContactsValues);
  FScheme.Free;
  Application.UnhookMainWindow(HandleEvent);
end;

procedure TDebugForm.ReSize(I : integer);
var
  FScheme    : TScheme;
  NewZoom    : double;
begin
FScheme:=GetAScheme;
If(not Active) then exit;

NewZoom:=AScheme.Zoom+ZoomFactor*I;
 if (NewZoom>=1.0)and(NewZoom<=4.0) then
   AScheme.ReSizeToN(I);
   
DrawAll;
end;

procedure TDebugForm.FormResize(Sender: TObject);
Var I : integer;
begin
  PanelRightBottomConer.Width:=VScrollBar.Width-1;

  Image.Picture:=nil;
  Image.UpDate;
  HScrollBar.SmallChange:=Step;
  VScrollBar.SmallChange:=Step;
  HScrollBar.LargeChange:=Image.Width;
  VScrollBar.LargeChange:=Image.Height;

  HScrollBar.Max:=Max(1,30000-Image.Width);
  VScrollBar.Max:=Max(1,30000-Image.Height);
  For I:=0 to FScheme.Count-1 do
    Begin
      TScheme(FScheme[I]).TempPtr.Free;
      TScheme(FScheme[I]).TempPtr:=nil;
    End;
  if NameControl.TabIndex>=0 then Draw;
end;

Procedure TDebugForm.DrawAll;
Begin
  AScheme.TempPtr.Free; AScheme.TempPtr:=nil;
  Draw;
End;

Procedure TDebugForm.Draw;
Begin
  if FLocked<>0 then Exit;
  {$IFDEF DrawControl}
  Caption:=IntToStr(StrToInt(Caption)+1);
  {$ENDIF}
  Image.Clear(Palette[clSpace].Color);
  Caption:=AScheme.Name+' - '+FCaption;
  With AScheme do
    Begin
      if Assigned(TempPtr) then
        BitBlt(Image.Canvas.Handle,0,0,Image.Width,Image.Height,
          TPic(TempPtr).Canvas.Handle,0,0,SRCCOPY)
      else
        Begin
          Draw(Image,Palette);
          TempPtr:=TPic.Create;
          TPic(TempPtr).Size:=Point(Image.Width,Image.Height);
          BitBlt(TPic(TempPtr).Canvas.Handle,0,0,Image.Width,Image.Height,
            Image.Canvas.Handle,0,0,SRCCOPY);
        End;
      DrawValue(Image,Palette);
      if Assigned(MessageView) then
        MessageView.Draw(Image,Palette);
    End;
  Image.Refresh;
End;

procedure TDebugForm.VScrollBarChange(Sender: TObject);
begin
  FNeedRedraw := True;

  if not TimerRenderer.Enabled then
    TimerRenderer.Enabled := True;

  {try
    AScheme.TempPtr.Free;
  finally
    AScheme.TempPtr:=nil;
  End;
  
  Draw;}
end;

Procedure TDebugForm.NewDevice(TS : TSchemeModel);
Var
  P : TProject;
  S : TScheme;
  I : integer;
  ProjectName, FileName, Title : string;
Begin
  if Not Assigned(TS) then Exit;
  ProjectName:=TS.ProjectName;
  FileName:=TS.FileName;
  Title:=TS.Name;
  P:=GetProject(ProjectName);
  if Not Assigned(P) then
    raise Exception.CreateFMT(Ph(phmfProjectNotInclude),[ExtractFileName(ProjectName)]);
  if P.HideScheme then
    raise Exception.Create(Ph(phdeSchemeWasHidden));
  S:=ProjectInspector.LoadScheme(P,Title,FileName);
  if Not Assigned(S) then Exit;
  S.SchemeModel:=TS;
  TS.Scheme:=S;

  TS.SetSourcesOnScheme(S,Options.ContactViewType);
  I:=NameControl.TabIndex+1;
  NameControl.Tabs.Insert(I,S.Name);
  FScheme.Insert(I,S);
  NameControl.TabIndex:=I;
  Lock;
  try
    NameControlChange(nil);
    Time:=TimeCommander.TN.CurrentTime;
  finally
    Unlock;
  End;
  if Not FLock then ShowWindow(Self);
End;

procedure TDebugForm.NameControlChange(Sender: TObject);
Var
  I : integer;
  V : TContactViewType;
begin
//  ButtonSave.Enabled:=AScheme.Modified;
  I:=ViewTypeComboBox.ItemIndex; if I<0 then I:=0; V:=CContactViewType[I];
  TSchemeModel(AScheme.SchemeModel).SetSourcesOnScheme(AScheme,V);
  Image.Delta:=AScheme.Delta;
  Fresh;
end;

procedure TDebugForm.ImageMouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
Var
  R : TRect;
  aCurrentMousePos: TPoint;
  aDeltaX, aDeltaY: Integer;
begin
  Position.X:=X+Image.Delta.X; Position.Y:=Y+Image.Delta.Y;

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
      HScrollBar.Position := FStartScrollPos.X - aDeltaX;
      VScrollBar.Position := FStartScrollPos.Y - aDeltaY;
    end;
  end
  else
  begin
    if Assigned(GetContactValueByXY(Position.X,Position.Y,R)) then
      Image.Cursor:=crMove else Image.Cursor:=crIntersect;
  end;
end;

Function  TDebugForm.GetContactValueByXY(X,Y : integer; Var R : TRect) : TContact;
Var
  S   : TScheme;
  I,J : integer;
  Function aContains(C : TContact; D : byte) : boolean;
  Var P : TPoint;
  Begin
    P:=C.Position;
    R:=C.ValueRect;
    if D<>drLeft then Inc(R.Left,Step);
    Inc(R.Left,P.X); Inc(R.Top,P.Y);
    if D=drLeft then R.Right:=R.Left-R.Right
      else Inc(R.Right,R.Left);
    Inc(R.Bottom,R.Top);
    R:=NormalRect(R);
    Result:=PointInRect(Point(X,Y),R);
  End;
Begin
  S:=AScheme;
  For I:=0 to S.CountContact-1 do
    Begin
      Result:=S.Contact[I];
      if aContains(Result,AntiDir(Result.Side)) then Exit;
    End;
  For I:=0 to S.CountCorpus-1 do
    With S.Corpus[I] do
      For J:=0 to CountContact-1 do
        Begin
          Result:=Contact[J];
          if aContains(Result,Result.Side) then Exit;
        End;
  Result:=nil;
End;

Procedure TDebugForm.SelectLinkedContacts(C : TContact; State : integer);
Var
  I   : integer;
  L   : TList;
  CM  : TContactModel;
  TSM : TSchemeModel;
  P   : TObject;
Begin
  if Not Assigned(C) then Exit;
  C.Color:=State;
  L:=nil;
  try
    L:=TContactModel(C.ContactModel).GetLinkedContacts;
    For I:=0 to L.Count-1 do
      Begin
        CM:=L[I];
        P:=CM.Master;
        if P is TCorpusModel then P:=TCorpusModel(P).Master;
        TSM:=Pointer(P);
        if TSM.Scheme=AScheme then
          if Assigned(CM.Contact) then
            TContact(CM.Contact).Color:=State;
      End;
  finally;
    L.Free;
  End;
End;

procedure TDebugForm.ImageStartDrag(Sender: TObject;
  var DragObject: TDragObject);
Var
  C : TContact;
  R : TRect;
  O : TObject;
  ID : string;
  Function  aGetItem(X,Y : integer) : TObject;
  Var
    I     : integer;
    Event : string;
    C     : TContact;
  Begin
    Result:=nil;
    Event:=AScheme.Parameters[dpEvent];
    For I:=1 to Length(Event) do
      Begin
        Case Event[I] of
          epDevice :
            Begin
              Result:=AScheme.GetCorpusByXY(X,Y);
              if Assigned(Result) then
                Begin
                  C:=TCorpus(Result).FindContactAtPos(X,Y);
                  if Assigned(C) then Result:=C;
                End;
            End;
          epInOut  : Result:=AScheme.GetIOContactByXY(X,Y);
        End;
        if Assigned(Result) then Break;
      End;
    if Not Assigned(Result) then Result:=aScheme;
  End;
begin
  C:=GetContactValueByXY(Position.X,Position.Y,R);
  if Assigned(C) then
    Begin
      DragObject:=TDragObjectAuto.Create(dnValueMove,DebugDragCursor,C,False);
      TDragObjectAuto(DragObject).Delta:=
        Point(R.Left-Position.X,R.Top-Position.Y);
      C.Color:=dcDrag;
      With AScheme do
        Begin TempPtr.Free; TempPtr:=nil; End;
      Draw;
    End
  else
    Begin
      O:=aGetItem(Position.X,Position.Y);
      DragObject:=nil;
      if not Assigned(O) then Exit;
      ID:='';
      if O is TScheme then
        Begin
          O:=TSchemeModel(TScheme(O).SchemeModel);
          ID:=dnTreeSchemeModel;
        End else
      if O is TCorpus then
        Begin
          O:=TCorpus(O).CorpusModel;
          ID:=dnTreeCorpusModel;
        End else
      if O is TContact then // Select all connect and start drag contact
        Begin
//          TContactModel(TContactModel(TContact(O).ContactModel).TreeContact).Contact:=O;
          SelectLinkedContacts(Pointer(O),dcSelect);
          O:=TContact(O).ContactModel;
          ID:=dnTreeContactModel;
        End
      else Exit;
      DragObject:=TDragObjectPublic.Create(ID, crDevice, TPublic(O));
      Draw;
    End;
end;

procedure TDebugForm.ImageDragOver(Sender, Source: TObject; X, Y: Integer;
  State: TDragState; var Accept: Boolean);
Var
  C : TContact;
  R : TRect;
  P : TPoint;
  D : byte;
  F : boolean;
begin
  Accept:=false;
  F:=False;
  if Source is TDragObjectPublic then
    if TDragObject(Source).GetName=dnTreeSchemeModel then
      begin
        Accept:=(TSchemeModel(TDragObjectPublic(Source).Data)<>
          AScheme.SchemeModel);
        exit;
      end else
    // Select contacts
    if TDragObject(Source).GetName=dnTreeContactModel then
      Begin
        C:=TContactModel(TDragObjectPublic(Source).Data).Contact;
        if State=dsDragLeave then SelectLinkedContacts(C,dcNormal)
          else
        if State=dsDragEnter then SelectLinkedContacts(C,dcSelect)
          else Exit;
        With AScheme do
          Begin
            TempPtr.Free; TempPtr:=nil;
          End;
        Draw;
      End;
  if Sender<>Image then Exit;
  Inc(X,Image.Delta.X); Inc(Y,Image.Delta.Y);
  if TDragObject(Source).GetName=dnValueMove then
    Begin
      C:=TContact(TDragObjectAuto(Source).Data);
      R:=C.ValueRect; P:=TDragObjectAuto(Source).Delta;
      Inc(X,P.X); Inc(Y,P.Y);
      P:=C.Position;
      Dec(X,P.X); Dec(Y,P.Y);

      D:=C.Side;
      if C is TIOContact then D:=AntiDir(D);
      if D=drLeft then R.Left:=X+R.Right
        else R.Left:=X-Step;
      R.Top:=Y;

      if Not EqualRect(C.ValueRect,R) then
        Begin
          C.ValueRect:=R;
          F:=True;
        End;
      if State=dsDragLeave then Begin C.Color:=dcNormal; F:=True; End
        else if State=dsDragEnter then Begin C.Color:=dcDrag; F:=True; End;
    End else Exit;
  if F then
    Begin
      Draw;
      Modified:=True;
    End;
  Accept:=True;
end;

procedure TDebugForm.ImageDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  S : TSchemeModel;
begin
  if TDragObject(Source).GetName=dnValueMove then
    Begin
      TContact(TDragObjectAuto(Source).Data).Color:=dcNormal;
      With AScheme do
        Begin
          TempPtr.Free; TempPtr:=nil;
        End;
      Draw;
    End;
  if not (Source is TDragObjectPublic) then exit;
  if TDragObject(Source).GetName<>dnTreeSchemeModel then exit;
  s:=TSchemeModel(TDragObjectPublic(Source).Data);
  if S=AScheme.SchemeModel then Exit;
  NewDevice(s);
end;

{=====================================================================}

procedure TDebugForm.SetTime(ATime : TTime);
begin
  FTime:=ATime;
  Fresh;
end;

procedure TDebugForm.Fresh;
var
  i,j : integer;
  S : TScheme;
  C : TContact;
  V : string;
  Cor : TCorpus;
begin
  if FLocked<>0 then Exit;
  try
    s:=AScheme;
    if Not Assigned(S) then Exit;
    {======= ¬ходы/выходы =======}
    for i:=0 to S.CountContact-1 do
      begin
        C:=S.Contact[i];
        V:=C.ValueHistory.ReadAtTime(Time);
        C.Value:=V;
      end;
    for i:=0 to S.CountCorpus-1 do
      begin
        Cor:=S.Corpus[i];
        for j:=0 to Cor.CountContact-1 do
          begin
            C:=Cor.Contact[j];
            V:=C.ValueHistory.ReadAtTime(Time);
            C.Value:=V;
          end;
      end;
  finally
  end;
  Draw;
end;

function TDebugForm.TimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
{ Time changed (P1 = ^currency) }
begin
  Result:=false;
  Time:=PTime(P1)^;
  EditEnabled:=Time=TimeCommander.TN.MaxTime;
end;

function  TDebugForm.ExportContactsValues(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
Var I,J,K : integer;
begin
  Result:=false;
  try
    For I:=0 to FScheme.Count-1 do
      With TScheme(FScheme[I]) do
        Begin
          For J:=0 to CountContact-1 do
            With Contact[J] do
              if NewValue<>'' then
                Begin
                  TContactModel(ContactModel).ImportValue(NewValue);
                  NewValue:='';
                End;
          For J:=0 to CountCorpus-1 do
            With Corpus[J] do
              For K:=0 to CountContact-1 do
                With Contact[K] do
                  if NewValue<>'' then
                    Begin
                      TContactModel(ContactModel).ImportValue(NewValue);
                      NewValue:='';
                    End;
        End;
  finally
  end;
{ TContactModel:
     ѕризнак, что может выставл€ть значение на выход
       function    CanWrite:boolean;
     ѕереносит значение, отредактированное в редакторе в систему моделировани€
       procedure   ImportValue(AValue : string);
     True - если значени€ корректно дл€ данного формата
       function    ValidValue(AValue : string):boolean;        }
end;

procedure TDebugForm.ImageDblClick(Sender: TObject);
Var
  C  : TContact;
  CC : TCorpus;
  R  : TRect;
  Procedure aWorkWithContact(C : TContact);
  Begin
    C.Color:=dcNormal;
    if Not Assigned(C.ContactModel) then Exit;
    if {TContactModel(C.ContactModel).CanWrite and }EditEnabled then
      Begin
        TValueEditorForm.Create_(C).Release;
        C.NewValue:=C.NewValue;
      End
    else
      Begin
        TOutputParametersForm.Create_(C.OutputType).Release;
      End;
  End;
  Procedure aWorkWithCorpus(C : TCorpus);
  var SM : TSchemeModel;
  begin
    SM:=TCorpusModel(CC.CorpusModel).Scheme;
    if Not ShiftState and SelectTreeScheme(SM) then Draw
      else OpenDebugWindow(SM);
  End;
begin
  C:=GetContactValueByXY(Position.X,Position.Y,R);
  if Assigned(C) then aWorkWithContact(C)
    else
      Begin
        CC:=AScheme.GetCorpusByXY(Position.X,Position.Y);
        if Assigned(CC) then aWorkWithCorpus(CC)
          else Exit;
      End;
  Modified:=True; Fresh;
end;

procedure TDebugForm.ImageMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  AScheme.MessageView:=nil;
  if Button=mbMiddle then ImageDblClick(Sender);
  if (Button = mbLeft) then
  begin
    if(ssShift in Shift) then
    begin
      FIsDragging := True;
      FIsMaybeClick := True;
      FStartMousePos := Mouse.CursorPos;
      FStartScrollPos.X := HScrollBar.Position;
      FStartScrollPos.Y := VScrollBar.Position;
    end
    else if Shift=[ssLeft] then Image.BeginDrag(True);
  end;

end;

procedure TDebugForm.ButtonRunClick(Sender: TObject);
begin
  Run('','','');
end;

procedure TDebugForm.ButtonTraceClick(Sender: TObject);
begin
  Trace('','','');
end;

procedure TDebugForm.ImageMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
Var
  M : TPopupMenu;
  Function  aGetMenu(X,Y : integer) : TPopupMenu;
  Var
    I     : integer;
    Event : string;
    C     : TContact;
  Begin
    Result:=nil; FSelect:=nil;
    Event:=AScheme.Parameters[dpEvent];
    For I:=1 to Length(Event) do
      Begin
        Case Event[I] of
          epDevice :
            Begin
              FSelect:=AScheme.GetCorpusByXY(X,Y);
              if Assigned(FSelect) then
                Begin
                  C:=TCorpus(FSelect).FindContactAtPos(X,Y);
                  if Assigned(C) then FSelect:=C;
                End;
            End;
          epInOut  : FSelect:=AScheme.GetIOContactByXY(X,Y);
        End;
        if Assigned(FSelect) then Break;
      End;
    if Not Assigned(FSelect) then Exit;
    if (FSelect is TCorpus) then Result:=CorpusMenu
      else
    if (FSelect is TContact) then Result:=ContactMenu;
  End;
begin
  // Popup menu
  if Button=mbRight then
    Begin
      MenuPos:=Image.ClientToScreen(Point(X,Y));
      M:=aGetMenu(X+Image.Delta.X,Y+Image.Delta.Y);
      if Not Assigned(M) then M:=CorpusMenu; 
      if Assigned(M) then M.Popup(MenuPos.X,MenuPos.Y);
    End;

  if (Button = mbLeft) and FIsDragging then
  begin
    FIsDragging := False;
  end;
end;

procedure TDebugForm.FormClose(Sender: TObject; var Action: TCloseAction);
Var I : integer;
Begin
  if Modified then { Not saved }
    For I:=0 to FScheme.Count-1 do SaveParameters(I);
{    Case MessageDlg(Ph(phdeDeviceWasModified),mtConfirmation,mbYesNoCancel,0) of
      mrYes :
        Begin
          SaveAll;
          if Modified then Begin Action:=caNone; Exit; End;
        End;
      mrNo  :
        Begin
          For I:=0 to FScheme.Count-1 do
            TScheme(FScheme[I]).Modified:=False;
          Modified:=False;
        End;
      else Begin Action:=caNone; Exit; End;
    End;}
  if DebugForm=Self then DebugForm:=nil;

  Action:=caFree;
end;

procedure TDebugForm.ButtonSaveClick(Sender: TObject);
Var
  Ps : TPointers;
  S  : string;
begin
  AScheme.SaveTo;
  Modified:=Modified;
  S:=AScheme.FileName;
  Ps:=TPointers.Create(
    NewPtrItem(Longint(aScheme.Project),
    NewPtrItem(Longint(@S),
    nil)));
  try SendAppMessage(cmResave,Longint(Ps));
  finally Ps.Free;
  End;
end;

Procedure TDebugForm.SaveParameters(Index : integer);
Var
  Ps : TPointers;
  S  : TScheme;
  SS : string;
Begin
  S:=Schemes[Index];
  S.SaveTo;
  SS:=AScheme.FileName;
  Ps:=TPointers.Create(
    NewPtrItem(Longint(S.Project),
    NewPtrItem(Longint(@SS),
    nil)));
  try SendAppMessage(cmResave,Longint(Ps));
  finally Ps.Free;
  End;
End;

procedure TDebugForm.ButtonReturnValueClick(Sender: TObject);
Var I,J : integer;
begin
  For I:=0 to AScheme.CountCorpus-1 do
    With AScheme.Corpus[I] do
      For J:=0 to CountContact-1 do
        With Contact[J] do
          Begin
            FValueRect.Top:=-5; FValueRect.Left:=0;
          End;
  For J:=0 to AScheme.CountContact-1 do
    With AScheme.Contact[J] do
      Begin
        FValueRect.Top:=-5; FValueRect.Left:=0;
      End;
  Draw;
  Modified:=True;
end;

procedure TDebugForm.ButtonStopClick(Sender: TObject);
begin
  Shadow.StopModeling;
end;

Procedure TDebugForm.LightItem(Item : TDebugID; ID,ID2 : TID);
Var
  C : TCorpus;
  CC : TContact;
Begin
  Case Item of
    diCorpus  :
      Begin
        C:=AScheme.GetCorpusByID(ID);
        if Assigned(C) then C.Color:=dcSelect;
      End;
    diContact :
      Begin
        C:=AScheme.GetCorpusByID(ID);
        if Not Assigned(C) then Exit;
        CC:=C.GetContactByID(ID2);
        if Assigned(CC) then CC.Color:=dcSelect;
      End;
    diIO      :
      Begin
        CC:=AScheme.GetContactByID(ID);
        if Assigned(CC) then CC.Color:=dcSelect;
      End;
  End;
End;

Procedure TDebugForm.DarkItems(Items : STDebugID);
Var I,J : integer;
Begin
  With AScheme do
    Begin
      For I:=0 to CountCorpus-1 do
        With Corpus[I] do
          Begin
            Color:=dcNormal;
            For J:=0 to CountContact-1 do
              Contact[J].Color:=dcNormal;
          End;
      For I:=0 to CountContact-1 do
        Contact[I].Color:=dcNormal;
    End;
End;

Function  SearchDebugWindow(TS : TSchemeModel) : integer;
Begin
  DebugForm:=nil;
  Result:=SendAppMessage(cmIsOpenScheme,Longint(TS));
  if Not Assigned(DebugForm) then Result:=-1;
  Dec(Result);
End;

procedure TDebugForm.MCloseClick(Sender: TObject);
Var I : integer;
begin
{  if Modified then
    Case MessageDlg(Ph(phdeDeviceWasModified),mtConfirmation,mbYesNoCancel,0) of
      mrYes : ButtonSaveClick(Sender);
      mrNo  : Modified:=False;
      else Exit;
    End;}
  SaveParameters(ActivePage);
  I:=ActivePage-1; if I<0 then I:=0;
  FScheme.AtFree(ActivePage);
  NameControl.Tabs.Delete(ActivePage);
  if CountPage=0 then Begin Release; Exit; End;
  ActivePage:=I;
  Draw;
  NameControlChange(Self);
end;

procedure TDebugForm.MOpenSchemeClick(Sender: TObject);
var SM : TSchemeModel;
begin
  SM:=TCorpusModel(TCorpus(FSelect).CorpusModel).Scheme;
  if Not ShiftState and SelectTreeScheme(SM) then Draw
    else OpenDebugWindow(SM);
end;

procedure TDebugForm.ButtonFromClick(Sender: TObject);
var
  S : TSchemeModel;
begin
  S:=AScheme.SchemeModel;
  if Not Assigned(S) then Exit;
  if Not Assigned(S.Corpus) then Exit;
  if not SelectTreeScheme(TCorpusModel(S.Corpus).Master) then
    NewDevice(TCorpusModel(S.Corpus).Master);
  DarkItems([diCorpus]);
  LightItem(diCorpus, TCorpusModel(S.Corpus).ID, -1);
  DrawAll;
end;

Procedure InitValueMenuItems(Corpus : TDLLLinker; MRegs,MBits,MMemory,MSource,MDizAsm,MStack,MValues : TMenuItem; OnClick : TNotifyEvent; ImageList : TImageListNamed = nil);
  Procedure aAddMenuItem(MenuItem : TMenuItem; M : TMemory; Index : integer; ImageIndex : integer = -1; MemPath : string = '');

    Function  aCreateMenuItem(T : integer) : TMenuItem;
    Begin
      Result:=TMenuItem.Create(nil);
      try
        Result.Caption:=M.Name;
        Result.Tag:=Index;
        Result.HelpContext:=T;
        Result.Hint:=MemPath;
        Result.ImageIndex:=ImageIndex;
        Result.OnClick:=OnClick;
      except
        Result.Free; raise;
      End;
    End;
    Function ExistsSrc : boolean;
    var DP : TDeviceParameter;
    begin
      Result:=False;
      if Corpus.Parameters=nil then exit;
      DP:=Corpus.Parameters.ParamsByName[M.Name+',src'];
      Result:=(DP<>nil);
    end;
  begin
    if MMemory<>nil then begin MenuItem.Visible:=True; MenuItem.Add(aCreateMenuItem(2)); end;
    {$IFDEF IEESD2000}
    {$IFDEF WithWInter}
    {$IFNDEF NoDisAsm}
    if M.fPointer<>'' then
      if Corpus.FindMemory(M.fPointer)<>nil then
        if MDizAsm<>nil then
          begin MDizAsm.Visible:=True; MDizAsm.Add(aCreateMenuItem(1)); end;
    {$ENDIF}
    {$IFNDEF NoStack}
    if M.fPointer<>'' then
      if Corpus.FindMemory(M.fPointer)<>nil then
        if MStack<>nil then
          begin MStack .Visible:=True; MStack .Add(aCreateMenuItem(5)); end;
    {$ENDIF}
    {$ENDIF}
    {$ENDIF}
  end;
  Procedure aClearMenu(M : TMenuItem);
  Var I : integer;
  Begin
    if M=nil then exit;
    For I:=M.Count-1 downto 0 do M.Delete(I);
    M.Visible:=False;
  End;
  procedure aBuildSourceTree(M : TMenuItem; var SName : string);
  var
    MM : TMenuItem;
    S : string;
  begin
    repeat
      S:=uStrs.CutFirstSubStrExt(SName,[#13], False);
      Delete(SName,1,1);
      if S='' then exit;
      if S[1]='#' then
        begin
          Delete(S,1,1);
          MM:=TMenuItem.Create(M);
          MM.Caption:=S;
          if M.Hint<>'' then MM.Hint:=M.Hint+'\'+S else MM.Hint:=S;
          M.Add(MM);
          aBuildSourceTree(MM,SName);
        end else
      if S[1]='$' then
        begin
          Delete(S,1,1);
          MM:=TMenuItem.Create(M);
          MM.Caption:=ExtractFileName(S);
          {if M.Hint<>'' then MM.Hint:=M.Hint+'\'+S else} MM.Hint:=S;
          MM.HelpContext:=4;
          MM.OnClick:=OnClick;
          M.Add(MM);
        end;
    until false;
  end;
var
  I : integer;
  M : TMemory;
  {$IFDEF WithWInter}
  J : integer;
  S : string;
  PI : IProcessorInfoPlus;
  MI : IMemory;
  ImageIndex : integer;
  {$ENDIF}
begin
  if MRegs  <>nil then MRegs  .Visible:=False;
  if MBits  <>nil then MBits  .Visible:=False;
  if MMemory<>nil then MMemory.Visible:=False;
  if MSource<>nil then MSource.Visible:=False;
  if MDizAsm<>nil then MDizAsm.Visible:=False;
  if MValues<>nil then MValues.Visible:=False;
  if MStack <>nil then MStack .Visible:=False;
  if Not Assigned(Corpus) then Exit;
  if Not Assigned(Corpus.Mems) then Exit;
  aClearMenu(MMemory);
  aClearMenu(MDizAsm);
  aClearMenu(MSource);
  aClearMenu(MStack );
  aClearMenu(MValues);

  {$IFDEF WithWInter}
  PI:=HLCCADWInter.GetProcessorInfoByCorpus(Corpus) as IProcessorInfoPlus;
  {$ENDIF}

  for I:=0 to Corpus.Mems.Count-1 do
    begin
      M:=Corpus.Mems.List[I];
      if maHide in M.Options.MemAccess then Continue;
      case M.Options.MemClass of
        {$IFNDEF NoVariable}
        {$IFDEF WithWInter}
        mcRegister,mcFlag : MRegs.Visible:=True;
        mcBit : MBits.Visible:=True;
        {$ELSE}
        mcRegister,mcFlag : aAddMenuItem(MRegs,M,I);
        mcBit : aAddMenuItem(MBits,M,I);
        {$ENDIF}
        {$ENDIF}
        mcMemory : {$IFDEF WithWInter} if PI=nil then {$ENDIF} aAddMenuItem(MMemory,M,-1,-1,M.GetPathAsString);
      end;
    end;
  {$IFDEF WithWInter}
  if PI<>nil then
    // if CPU
    begin
      {$IFDEF WithWInter}
      for I:=0 to PI.GetMemoriesCount-1 do
        begin
          PI.GetMemoryInfo(i,MI);
          if MI=nil then continue;
          with MI as IMemoryPlus do
            begin
              if GetOriginal and GetEnabled then J:=I else J:=-1;
              if ImageList<>nil then
                begin
                  if not GetEnabled then ImageIndex:=ImageList.AddImage('MEMORY','DISABLE')
                    else
                  if not GetOriginal then ImageIndex:=ImageList.AddImage('MEMORY','SHARED')
                    else ImageIndex:=ImageList.AddImage('MEMORY');
                end
              else ImageIndex:=-1;
            end;
          M:=(MI as IInterfaceBase).ibaseGetLink;
          aAddMenuItem(MMemory,M,J,ImageIndex,M.GetPathAsString);
        end;

      // Ќайти его в списке
      S:=GetCPUSourceTree(Corpus);
      if S='' then exit;
      try
        aBuildSourceTree(MSource,S);
      except
      end;
      MSource.Visible:=MSource.Count>0;
     {$ENDIF}
    end;
  {$ENDIF}
end;

procedure TDebugForm.CorpusMenuPopup(Sender: TObject);
Var
  CM : TCorpusModel;
  CL : TDLLLinker;
  SM : TSchemeModel;

  F,FC,FIO,FCs,FWO,FW : boolean;
begin
  MOpenScheme     .Visible:=False;

  MMemory         .Visible:=False;
  MRegisters      .Visible:=False;
  MBits           .Visible:=False;
  MShowForms      .Visible:=False;
  MDizAssembler   .Visible:=False;
  MSource         .Visible:=False;
  MStack          .Visible:=False;
  MVariables      .Visible:=False;
  MHelp           .Visible:=False;
  MParameters     .Visible:=False;
  if Assigned(FSelect) then
    Begin
      MParameters.Visible:=True;
      CM:=Pointer(TCorpus(FSelect).CorpusModel);
      if CM is TDLLLinker then
        begin
          CL:=Pointer(CM);
          if cl.Model = nil then exit;
        end
      else CL:=nil;
      MOpenScheme.Visible:=Assigned(CM.Scheme);
      MShowforms.Visible:=CM.Principical;

      MHelp.Visible:=True;

      F  :=(CM.Contacts.Count>0);
      FC :=F;
      FIO:=False;
      FCs:=False;
      FWO:=False;
      FW :=MCorpusDiagram.Visible;
    End
  else
    Begin
      CL:=nil;
      SM:=Pointer(AScheme.SchemeModel);
      F  :=(SM.ContactsList.Count>0);
      FC :=False;
      FIO:=(SM.ContactsList.Count>0);
      FCs:=(SM.Corpuses.Count>0);
      FWO:=FCs;
      FW :=FCs;
    End;
  InitValueMenuItems(CL,MRegisters,MBits,MMemory,MSource,MDizAssembler,MStack,MVariables,OnMemoryesClick,ImageList);
  {$IFNDEF NoDiagram}
  MCorpusDiagram        .Visible:=F;
  MCorpusDiagramContacts.Visible:=FC;
  MCorpusDiagramIOs     .Visible:=FIO;
  MCorpusDiagramCorpuses.Visible:=FCs;
  MCorpusDiagramWithout .Visible:=FWO;
  MCorpusDiagramWith    .Visible:=FW;
  {$ENDIF}

  {$IFNDEF NoHistory}
  MCorpusHistory        .Visible:=F;
  MCorpusHistoryContacts.Visible:=FC;
  MCorpusHistoryIOs     .Visible:=FIO;
  MCorpusHistoryCorpuses.Visible:=FCs;
  MCorpusHistoryWithout .Visible:=FWO;
  MCorpusHistoryWith    .Visible:=FW;
  {$ENDIF}

  {$IFNDEF NoDSP}
  MCorpusDSP            .Visible:=F;
  MCorpusDSPContacts    .Visible:=FC;
  MCorpusDSPIOs         .Visible:=FIO;
  MCorpusDSPCorpuses    .Visible:=FCs;
  MCorpusDSPWithout     .Visible:=FWO;
  MCorpusDSPWith        .Visible:=FW;
  {$ENDIF}

  {$IFDEF NoDiagram}
  {$IFDEF NoHistory}
  N1.Visible:=MCorpusDiagram.Visible;
  {$ENDIF}
  {$ENDIF}
  {$IFDEF NoHistory}
  {$IFDEF NoDiagram}
  N1.Visible:=MCorpusDiagram.Visible;
  {$ENDIF}
  {$ENDIF}
end;

procedure TDebugForm.MSetNotationClick(Sender: TObject);
Var
  OT : TOutputType;
  F : boolean;
  W : word;
  Procedure aSetCorpus(C : TCorpus);
  var J : integer;
  begin
    For J:=0 to C.CountContact-1 do
      C.Contact[J].OutputType.Assign(OT);
  end;
  Procedure aSetScheme(F : boolean);
  Var I : integer;
  Begin
    For I:=0 to AScheme.CountContact-1 do
      AScheme.Contact[I].OutputType.Assign(OT);;
    if F then
      For I:=0 to AScheme.CountCorpus-1 do
        aSetCorpus(AScheme.Corpus[I]);
  End;
begin
  F:=(FSelect is TCorpus) or (FSelect is TIOContact);
  OT:=TOutputType.Create;
  try
    if FSelect is TContact then
      OT.Assign(TContact(FSelect).OutputType);
    TOutputParametersForm.CreateFromOptions(OT,W).Release;
    if Not F then W:=mrAll;
    Case W of
      mrOk :
        if FSelect is TCorpus then aSetCorpus(Pointer(FSelect))
          else
        if FSelect is TIOContact then TContact(FSelect).OutputType.Assign(OT)
          else aSetScheme(False);
      mrAll : aSetScheme(True);
      else Exit;
    End;
    Modified:=True;
    Fresh;
  finally
    OT.Free;
  end;
end;

procedure TDebugForm.MHelpClick(Sender: TObject);
begin
  TCorpus(FSelect).ShowHelp;
end;

procedure TDebugForm.MZoomClick(Sender: TObject);
begin
  if WindowState=wsNormal then
    WindowState:=wsMaximized
  else
    WindowState:=wsNormal;
end;

procedure TDebugForm.MMemoryClick(Sender: TObject);
{$IFNDEF NoMemory}
Var
  C : TDLLLinker;
  V : TMemoryViewer;
  I : integer;
  {$IFDEF WithWInter}
  PI : IProcessorInfo;
  {$ENDIF}
  M : TMemory;
{$ENDIF}
begin
  {$IFNDEF NoMemory}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=Pointer(TCorpus(FSelect).CorpusModel);
  I:=TMenuItem(Sender).Tag;

  {$IFDEF WithWInter}
  if Options.EnableWinterWindows then
    begin
      {$IFDEF NewWInter}
      if I<0 then
        WInterSupport2.OpenMemoryWindow(Session.Model.FindMemoryByPathString(TMenuItem(Sender).Hint))
      else
        begin
          PI:=WInterSupport2.HLCCADWInter.GetProcessorInfoByCorpus(C);
          if PI=nil then exit;
          WInterSupport2.HLCCADWInter.WInter.OpenMemory(PI.cpuGetID,StoreString2(CStrToStr(TMenuItem(Sender).Caption)));
        end;
      {$ELSE}
      WISupport.OpenWinterMemoryWindow(nil,0,C,TMenuItem(Sender).Tag,8)
    {$ENDIF}
    end
  else
  {$ENDIF}
    begin
      if I<0 then
        begin
          M:=Session.Model.FindMemoryByPathString(TMenuItem(Sender).Hint);
          if M=nil then exit;
          C:=M.Corpus;
          if C=nil then exit;
          I:=C.Mems.IndexOf(M);
        end;
      V:=CreateMemoryViewer(vtMemory);
      V.SetMemory(C,I);
      V.LoadDesktop(C.ModelingStates,True);
    end;
  {$ENDIF}
end;

procedure TDebugForm.MRegistersClick(Sender: TObject);
{$IFDEF WithWInter}
{$IFNDEF NoValue}
Var
  C : TDLLLinker;
{$ENDIF}
{$ENDIF}
begin
  {$IFDEF WithWInter}
  {$IFNDEF NoValue}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=TCorpus(FSelect).CorpusModel;

  {$IFDEF NewWInter}
  WInterSupport2.OpenRegisterWindow(C);
  {$ELSE}
  WISupport.OpenWinterValuesWindow(nil,0,C)
  {$ENDIF}

  {$ENDIF}
  {$ENDIF}
end;

procedure TDebugForm.MDizassemblerClick(Sender: TObject);
{$IFNDEF NoDisAsm}
{$IFDEF WithWInter}
var
  C : TDLLLinker;
  I : integer;
  PI : IProcessorInfo;
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NoDisAsm}
  {$IFDEF WithWInter}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=TCorpus(FSelect).CorpusModel;
//  I:=TMenuItem(Sender).Tag;
  {$IFDEF NewWInter}
//  WInterSupport2.OpenDizAssemblerWindow(C.Mems[TMenuItem(Sender).Tag]);
//  if I<0 then
//    WInterSupport2.___OpenMemoryWindow(Session.Model.FindMemoryByPathString(TMenuItem(Sender).Hint))
//  else
    begin
      PI:=WInterSupport2.HLCCADWInter.GetProcessorInfoByCorpus(C);
      if PI=nil then exit;
      WInterSupport2.HLCCADWInter.WInter.OpenDisAssembler(PI.cpuGetID,StoreString2(CStrToStr(TMenuItem(Sender).Caption)));
    end;
 {$ELSE}
  WISupport.OpenWinterDebugWindow(nil,0,C,TMenuItem(Sender).Tag);
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TDebugForm.MVariablesClick(Sender: TObject);
{$IFNDEF NewWInter}
{$IFNDEF NoVariable}
{$IFDEF WithWInter}
Var C : TDLLLinker;
{$ENDIF}
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NewWInter}
  {$IFNDEF NoVariable}
  {$IFDEF WithWInter}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=TCorpus(FSelect).CorpusModel;
  WISupport.OpenWinterVariablesWindow(nil,0,C,TMenuItem(Sender).Tag)
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

Procedure TDebugForm.OnMemoryesClick(Sender : TObject);
Begin
  Case TMenuItem(Sender).HelpContext of
    1 : MDizAssemblerClick(Sender);
    2 : MMemoryClick      (Sender);
    3 : MRegistersClick   (Sender);
    4 : MSourceClick      (Sender);
    5 : MStackClick       (Sender);
    6 : MBitsClick        (Sender);
    7 : MVariablesClick   (Sender);
  End;
End;

procedure TDebugForm.MShowformsClick(Sender: TObject);
Var C : TCorpusModel;
begin
  if Not (FSelect is TCorpus) then Exit;
  C:=TCorpus(FSelect).CorpusModel;
  TDLLLinker(C).Model.ShowForms;
end;

procedure TDebugForm.MHistoryClick(Sender: TObject);
{$IFNDEF NoHistory}
Var
  C : TContactModel;
  V : TValueViewer;
{$ENDIF}
begin
  {$IFNDEF NoHistory}
  if Not (FSelect is TContact) then Exit;
  C:=TContact(FSelect).ContactModel;

  V:=CreateValueViewer(vtHistory);
  V.AddItem(C);
  {$ENDIF}
end;

procedure TDebugForm.MDiagramClick(Sender: TObject);
{$IFNDEF NoDiagram}
Var C : TContactModel;
  V : TValueViewer;
{$ENDIF}
begin
  {$IFNDEF NoDiagram}
  if Not (FSelect is TContact) then Exit;
  C:=TContact(FSelect).ContactModel;

  V:=CreateValueViewer(vtDiagram);
  V.AddItem(C);
  {$ENDIF}
end;

procedure TDebugForm.MDSPClick(Sender: TObject);
{$IFNDEF NoDSP}
Var C : TContactModel;
  V : TValueViewer;
{$ENDIF}
begin
  {$IFNDEF NoDSP}
  if Not (FSelect is TContact) then Exit;
  C:=TContact(FSelect).ContactModel;

  V:=CreateValueViewer(vtDSP);
  V.AddItem(C);
//  AddDSPViewer(C).Show;
  {$ENDIF}
end;

procedure TDebugForm.MCorpusHistoryClick(Sender: TObject);
begin
  {$IFNDEF NoHistory}
  MCorpusHistory.Tag:=1;
  MCorpusDiagram.Tag:=0;
  {$ENDIF}
end;

procedure TDebugForm.MCorpusDiagramClick(Sender: TObject);
begin
  {$IFNDEF NoDiagram}
  MCorpusHistory.Tag:=0;
  MCorpusDiagram.Tag:=1;
  {$ENDIF}
end;

procedure TDebugForm.MCorpusHistoryContactsClick(Sender: TObject);
var
  l: TList;
  T : TSrcTypes;
  V : TValueViewer;
begin
  Case TMenuItem(Sender).Tag and $0F of
    $01 : T:=[stSelf];
    $02 : T:=[stLocal,stSelf];
    $03 : T:=[stLocal];
    else T:=[stSelf,stLocal,stInternal];
  End;
  if Assigned(FSelect) then
    FSelect:=TCorpus(FSelect).CorpusModel
  else
    FSelect:=AScheme.SchemeModel;
  L:=TBaseModel(FSelect).CreateContactsList(T);
  try
    V:=nil;
    Case TMenuItem(Sender).Tag and $F0 of
     {$IFNDEF NoHistory}
      $10 : V:=CreateValueViewer(vtHistory);
     {$ENDIF}
     {$IFNDEF NoDiagram}
      $20 : V:=CreateValueViewer(vtDiagram);
     {$ENDIF}
     {$IFNDEF NoDSP}
      $30 : V:=CreateValueViewer(vtDSP);
     {$ENDIF}
     $40  : MSourceClick(Sender);
    End;
    if Assigned(V) then V.AddItems(L);
  finally
    L.Free;
  end;
end;

procedure TDebugForm.NameControlChanging(Sender: TObject;
  var AllowChange: Boolean);
begin
  if Assigned(AScheme) then
    AScheme.Delta:=Image.Delta;
end;

procedure TDebugForm.FormActivate(Sender: TObject);
begin
  DebugForm:=Self;
end;

function TDebugForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TDebugForm.MCorpusParametersClick(Sender: TObject);
begin
  if FSelect is TCorpus then
    {$IFDEF NewEditor}
    TCorpusParametersForm.Create_(FSelect as TCorpus,Point(0,0)).Release
    {$ELSE}
    TCorpusParametersForm.Create_(FSelect as TCorpus).Release
    {$ENDIF}
    else
  if FSelect is TContact then
    {$IFDEF NewEditor}
    EditContactParameters(Pointer(FSelect),Point(0,0));
    {$ELSE}
    TContactParametersForm.Create_(Pointer(FSelect),True,TContact(FSelect).Owner=nil).Release;
    {$ENDIF}
  Modified:=True;
  Fresh;
end;

procedure TDebugForm.ContactMenuPopup(Sender: TObject);
begin
  MParameters.Visible:=(FSelect is TContact);
end;

procedure TDebugForm.MSourceClick(Sender: TObject);
{$IFNDEF NoDisAsm}
{$IFDEF WithWInter}
Var C : TDLLLinker;
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NoDisAsm}
  {$IFDEF WithWInter}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=TCorpus(FSelect).CorpusModel;
  {$IFNDEF NewWInter}
  WISupport.OpenWinterSrcWindow(nil,0,C,TMenuItem(Sender).Tag)
  {$ELSE}
  HLCCADWInter.OpenSource(C,TMenuItem(Sender).Hint);
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TDebugForm.MStackClick(Sender: TObject);
{$IFNDEF NoStack}
{$IFDEF WithWInter}
var
  C : TDLLLinker;
  PI : IProcessorInfo;
  I : integer;
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NoStack}
  {$IFDEF WithWInter}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=TCorpus(FSelect).CorpusModel;
  I:=TMenuItem(Sender).Tag;
  {$IFDEF NewWInter}
  if I<0 then
    WInterSupport2.OpenStackWindow(Session.Model.FindMemoryByPathString(TMenuItem(Sender).Hint))
  else
    begin
      PI:=WInterSupport2.HLCCADWInter.GetProcessorInfoByCorpus(C);
      if PI=nil then exit;
      WInterSupport2.HLCCADWInter.WInter.OpenStack(PI.cpuGetID,StoreString2(CStrToStr(TMenuItem(Sender).Caption)));
    end
  {$ELSE}
  WISupport.OpenWinterStackWindow(nil,0,C,TMenuItem(Sender).Tag)
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TDebugForm.MBitsClick(Sender: TObject);
{$IFDEF WithWInter}
{$IFNDEF NoValues}
Var C : TDLLLinker;
{$ENDIF}
{$ENDIF}
begin
  {$IFNDEF NoValues}
  {$IFDEF WithWInter}
  if Not (FSelect is TCorpus) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;
  C:=TCorpus(FSelect).CorpusModel;
  {$IFDEF NewWInter}
  WInterSupport2.OpenBitWindow(C)
  {$ELSE}
  WISupport.OpenWinterBitsWindow(nil,0,C)
  {$ENDIF}
  {$ENDIF}
  {$ENDIF}
end;

procedure TDebugForm.ViewTypeComboBoxChange(Sender: TObject);
var
  i : integer;
  S : TScheme;
  V : TContactViewType;
begin
  I:=ViewTypeComboBox.ItemIndex; if I<0 then I:=0; V:=CContactViewType[I];
  for i:=0 to FScheme.Count-1 do
    begin
      s:=TScheme(FScheme[i]);
      TSchemeModel(S.SchemeModel).SetSourcesOnScheme(S,V);
    end;
  Fresh; // получить новые значени€ контактов и перерисовать
end;

procedure TDebugForm.MTestFileClick(Sender: TObject);
Var S : string;
begin
  S:=AScheme.TestFile;
  if S='' then Exit;
  S:=SetRelativePath(ExtractFilePath(AScheme.Project.FileName),S);
  TextManager.OpenFromFile(S);
end;

procedure TDebugForm.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  S : TScrollBar;
  Key : TWMHotKey;
begin
  if PtInRect(Image.BoundsRect,Image.ScreenToClient(MousePos)) then
    if GetKeyState(VK_CONTROL)<0 then
        begin
          if WheelDelta > 0 then
             ReSize(1)
          else
             ReSize(-1);
          Handled:=true;
        end
    else
    begin
      if ssShift in Shift then
        S:=Image.HorScrollBar else S:=Image.VerScrollBar;
      if S<>nil then
        begin
          S.Position:=S.Position-(Round(WheelDelta*sqr(AScheme.Zoom)) div Round(AScheme.Zoom*Step));
          Handled:=True;
        end;
    end;
end;

procedure TDebugForm.MKeysClick(Sender: TObject);
begin
  if Sender = MUp then VScrollBar.Position := VScrollBar.Position - Step
    else
  if Sender = MDown then VScrollBar.Position := VScrollBar.Position + Step
    else
  if Sender = MLeft then HScrollBar.Position := HScrollBar.Position - Step
    else
  if Sender = MRight then HScrollBar.Position := HScrollBar.Position + Step
    else
  if Sender = MPgUp then VScrollBar.Position := VScrollBar.Position - VScrollBar.Height
    else
  if Sender = MPgDown then VScrollBar.Position := VScrollBar.Position + VScrollBar.Height
    else
  if Sender = MPgUp then VScrollBar.Position := VScrollBar.Position - VScrollBar.Height
    else
  if Sender = MPgLeft then HScrollBar.Position := HScrollBar.Position - HScrollBar.Width
    else
  if Sender = MPgRight then HScrollBar.Position := HScrollBar.Position + HScrollBar.Width;
end;

procedure TDebugForm.TimerRendererTimer(Sender: TObject);
begin
  TimerRenderer.Enabled := False;

  if not FNeedRedraw then
    Exit;

  FNeedRedraw := False;

  try
    AScheme.TempPtr.Free;
  finally
    AScheme.TempPtr:=nil;
  End;
  
  Draw;

  if FNeedRedraw then
    TimerRenderer.Enabled := True;
end;

end.
