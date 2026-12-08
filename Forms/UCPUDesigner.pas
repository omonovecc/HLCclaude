unit UCPUDesigner;

interface

{$IFDEF WithWInter}
{$IFDEF NewWInter}

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, ExtCtrls, StdCtrls, CommCtrl,
  WindowsPlus, MemoryWizard, SystemPlus, USystem, uPacker, uSections,
  uFormDesktop, uCMConsts, uHelp,
  uTree, Grids, Buttons, ToolWin, ImgList, MenuBar, Menus, uTreeView;

type
  PInteger = ^integer;

  TFormCPUDesigner = class(TForm)
    ControlBar1: TControlBar;
    ToolBar1: TToolBar;
    ButtonNew: TToolButton;
    ButtonDelete: TToolButton;
    ImageList1: TImageList;
    TreeView: TITreeView;
    PanelEditor: TPanel;
    Splitter1: TSplitter;
    ToolButton1: TToolButton;
    ButtonProject: TToolButton;
    ButtonRebuild: TToolButton;
    ToolButton2: TToolButton;
    ButtonAction: TToolButton;
    PopupMenu1: TPopupMenu;
    procedure FormCreate(Sender: TObject);
    procedure ButtonNewClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure ButtonDeleteClick(Sender: TObject);
    procedure TreeViewKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ButtonProjectClick(Sender: TObject);
    procedure ButtonRebuildClick(Sender: TObject);
    procedure ButtonActionClick(Sender: TObject);
    procedure PopupMenu1Popup(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    function HandleEvent(var Message: TMessage): boolean;
    { Private declarations }
  public
    { Public declarations }
    constructor Create_(MainItem : ITreeItem);
    procedure   LoadDesktop(DSK: TSectionStrings);
    procedure   LoadPhrase;
  end;

var
  FormCPUDesigner: TFormCPUDesigner;

{$ENDIF}
{$ENDIF}

implementation

{$IFDEF WithWInter}
{$IFDEF NewWInter}

{$R *.DFM}

Uses
  uLanguage, Phrase, ModelingSession, WinterSupport2, UMain;

procedure TFormCPUDesigner.FormCreate(Sender: TObject);
begin
  Application.HookMainWindow(HandleEvent);
  TreeView.EditorHandle:=PanelEditor.Handle;
  LoadPhrase;
end;

constructor TFormCPUDesigner.Create_(MainItem : ITreeItem);
begin
  FormCPUDesigner:=Self;
  Create(nil);
  TreeView.AddItem(nil,MainItem);
end;

procedure TFormCPUDesigner.ButtonNewClick(Sender: TObject);
begin
  AddCPU(nil);
end;

procedure TFormCPUDesigner.FormResize(Sender: TObject);
begin
  TreeView.EditorBounds:=Rect(2,0,PanelEditor.Width-2,PanelEditor.Height);
  TreeView.Refresh;
end;

procedure TFormCPUDesigner.ButtonDeleteClick(Sender: TObject);
begin
  TreeView.DelItem(TreeView.Selected);
end;

procedure TFormCPUDesigner.TreeViewKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (not TreeView.Editing) and (Key=vk_Delete) then
    begin
      TreeView.DelItem(TreeView.Selected);
      Key:=0;
    end;
end;

procedure TFormCPUDesigner.FormDestroy(Sender: TObject);
begin
  Application.UnHookMainWindow(HandleEvent);
  FormCPUDesigner:=nil;
end;

procedure TFormCPUDesigner.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action:=caFree;
end;

procedure TFormCPUDesigner.LoadDesktop(DSK : TSectionStrings);
begin
  TempDesktop.SectionName:='CPUDesigner';
  FormGetDesktop(Self,TempDesktop);
  FormLoadDesktop(TempDesktop,DSK);
  FormSetDesktop(Self,TempDesktop);
end;

function  TFormCPUDesigner.HandleEvent(var Message: TMessage) : boolean;
Var
  DSK : TSectionStrings;
begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmSaveModelingDesktop  :
      begin
        Message.Result:=Message.Result+1;
        DSK:=TSectionStrings(Message.WParam);
        DSK.Clear;
        FormGetDesktop(Self,TempDesktop);
        DSK.WriteString ('Type','CPUDesigner');
        FormSaveDesktop(TempDesktop,DSK,False);
        DSK.WriteSection('Window'+IntToStr(Message.Result),nil);
       end;
    cmLoadModelingDesktop : LoadDesktop(TSectionStrings(Message.WParam));
  End;
end;

procedure TFormCPUDesigner.ButtonProjectClick(Sender: TObject);
begin
  if HLCCADWInter.IsValid then
    HLCCADWInter.WInter.OpenProjects;
end;

procedure TFormCPUDesigner.ButtonRebuildClick(Sender: TObject);
begin
  if HLCCADWInter.IsValid then
    HLCCADWInter.UpdateCPU('');
end;

procedure TFormCPUDesigner.LoadPhrase;
begin
                    Caption:=Ph(phcpdCaption       );
  ButtonNew        .Hint:=Ph(phcpdNewCPU           );
  ButtonDelete     .Hint:=Ph(phcpdDelete           );
  ButtonProject    .Hint:=Ph(phcpdSoftwareProject  );
  ButtonRebuild    .Hint:=Ph(phcpdRebuildCPU       );
end;

procedure TFormCPUDesigner.ButtonActionClick(Sender: TObject);
begin
  PopupMenu1Popup(Sender);
end;

procedure TFormCPUDesigner.PopupMenu1Popup(Sender: TObject);
var R : TRect;
begin
  if not HLCCADWInter.IsValid then exit;
  With ButtonAction do
    begin
      R.TopLeft:=ClientToScreen(Point(0,0));
      R.BottomRight:=ClientToScreen(Point(Width,Height));
    end;
  HLCCADWInter.WInter.PopupActionMenu(R);
end;

function TFormCPUDesigner.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

{$ENDIF}
{$ENDIF}

end.
