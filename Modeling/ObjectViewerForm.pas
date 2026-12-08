unit ObjectViewerForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, StdCtrls, ExtCtrls, Menus;

type
  EObjectViewerException = class(Exception);

  TObjectsViewer = class(TForm)
    Panel1: TPanel;
    Memo1: TMemo;
    TreeView1: TTreeView;
    Splitter1: TSplitter;
    PopupMenu1: TPopupMenu;
    Ontop1: TMenuItem;
    Fresh1: TMenuItem;
    Collapse1: TMenuItem;
    Expand1: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure TreeView1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormDestroy(Sender: TObject);
    procedure TreeView1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure TreeView1KeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure TreeView1DblClick(Sender: TObject);
    procedure Ontop1Click(Sender: TObject);
    procedure Fresh1Click(Sender: TObject);
    procedure Collapse1Click(Sender: TObject);
    procedure Expand1Click(Sender: TObject);
    procedure PopupMenu1Popup(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TreeView1Deletion(Sender: TObject; Node: TTreeNode);
  private
    { Private declarations }
{$IFDEF Debug}
    Drawed : TTreeNode;
    procedure UpDateInfo;
{$ENDIF}
  public
    { Public declarations }
  end;

implementation

Uses
  MemoryWizard;

{$R *.DFM}

procedure TObjectsViewer.FormCreate(Sender: TObject);
begin
{$IFDEF Debug}
  MakeTree(TreeView1.Items);
//  FormStyle := fsStayOnTop;
  RegObj(Self);
{$ENDIF}
end;

procedure TObjectsViewer.TreeView1MouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
{$IFDEF Debug}
  UpdateInfo;
{$ENDIF}
end;

procedure TObjectsViewer.FormDestroy(Sender: TObject);
begin
{$IFDEF Debug}
  if Viewer=Self then Viewer:=nil;
  UnRegObj(Self);
{$ENDIF}  
end;

{$IFDEF Debug}
procedure TObjectsViewer.UpdateInfo;
var
  O : TObject;
  B : TBase absolute O;
  N : TTreeNode;
begin
  N:=TreeView1.Selected;
  if not Assigned(N) or (N=Drawed) then exit else Drawed:=N;
  Memo1.Clear;
  if not Assigned(N.Parent) then exit;
  Memo1.Lines.Add('Allocate at '+IntToHex(Integer(N.Data),8));
  O:=N.Data;
  if Assigned(O) then
    if O.InheritsFrom(TBase) then
      B.AboutMyself(Memo1.Lines)
    else
      GetHierarchy(O,Memo1.Lines);
  Update;
end;
{$ENDIF}

procedure TObjectsViewer.TreeView1KeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
{$IFDEF Debug}
  UpdateInfo;
{$ENDIF}
end;

procedure TObjectsViewer.TreeView1KeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
{$IFDEF Debug}
  UpdateInfo;
{$ENDIF}
end;

procedure TObjectsViewer.TreeView1DblClick(Sender: TObject);
{$IFDEF Debug}
var
  O : TObject;
  B : TBase absolute O;
  N : TTreeNode;
{$ENDIF}
begin
{$IFDEF Debug}
  N:=TreeView1.Selected;
  if not Assigned(N) then exit;
  if not Assigned(N.Parent) then exit;
  O:=N.Data;
  if not Assigned(O) then exit;
  if not O.InheritsFrom(B.ClassType) then exit;
  B.ActivateEditor;
//  N.Text:=B.SClassName;
{$ENDIF}
end;

procedure TObjectsViewer.Ontop1Click(Sender: TObject);
var
  M: TMenuItem;
begin
  m:=TMenuItem(Sender);
  m.Checked:=not m.Checked;
  if m.Checked then
    FormStyle:=fsStayOnTop
  else
    FormStyle:=fsNormal;
end;

procedure TObjectsViewer.Fresh1Click(Sender: TObject);
begin
  {$IFDEF Debug} MemoryWizard.MakeTree(Viewer.TreeView1.Items); {$ENDIF}
end;

procedure TObjectsViewer.Collapse1Click(Sender: TObject);
begin
  if Assigned(TreeView1.Selected) then
    TreeView1.Selected.Collapse(true);
end;

procedure TObjectsViewer.Expand1Click(Sender: TObject);
begin
  if Assigned(TreeView1.Selected) then
    TreeView1.Selected.Expand(true);
end;

procedure TObjectsViewer.PopupMenu1Popup(Sender: TObject);
begin
  Collapse1.Enabled:=Assigned(TreeView1.Selected);
  Expand1.Enabled:=Assigned(TreeView1.Selected);
end;

procedure TObjectsViewer.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action:=caFree;
end;

procedure TObjectsViewer.TreeView1Deletion(Sender: TObject;
  Node: TTreeNode);
begin
  {$IFDEF Debug}
  if Assigned(Node.Data) then
    if TObject(Node.Data) is TBase then
      TBase(Node.Data).Node:=nil;
  {$ENDIF}
end;

end.
