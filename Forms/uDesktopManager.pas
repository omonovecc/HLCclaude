unit uDesktopManager;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Buttons, ComCtrls, uFormCascade, IntTypesExt, zlib,
  ModelingSession, uStrs, uHidablePanel, uSections, IntTypes, uCMConsts,
  uDesktop, WInterSupport2;

type
  TFormDesktopManager = class(TForm)
    Tree: TTreeView;
    ButtonsPanel: THidablePanel;
    btnNew: TBitBtn;
    btnCopy: TBitBtn;
    btnDelete: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure TreeChanging(Sender: TObject; Node: TTreeNode;
      var AllowChange: Boolean);
    procedure TreeChange(Sender: TObject; Node: TTreeNode);
    procedure btnNewClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TreeEditing(Sender: TObject; Node: TTreeNode;
      var AllowEdit: Boolean);
    procedure TreeEdited(Sender: TObject; Node: TTreeNode; var S: String);
  private
    { Private declarations }
    FI : IFormControl;
    Strs : TStringList;
    procedure LoadPhrase;
  public
    { Public declarations }
    function GetModelingState : string;
    destructor Destroy; override;
    function HandleEvent(var Message: TMessage) : boolean;
  end;

var
  FormDesktopManager: TFormDesktopManager;

implementation

{$R *.DFM}

uses uMain, uLanguage, Phrase;

procedure TFormDesktopManager.FormCreate(Sender: TObject);
var
  s : string;
  i : integer;
  n : TTreeNode;
begin            
  LoadPhrase;
  Strs := TStringList.Create;
  Show;
  RegisterForm(Self, FI);

  s := Session.Model.ModelingState;
  if s <> '' then
    begin
      StrToStrings(UnpackStr(s), Strs);
      for i := 0 to Strs.Count-1 do
        begin
          s := Strs.Names[i];
          if s = '' then Continue;
          Tree.Items.Add(nil, s);
        end;
    end;
  n := Tree.Items.GetFirstNode;
  while n <> nil do
    if CompareText(n.Text, 'default') = 0 then break
      else n := n.getNextSibling;
  if n = nil then
    Tree.Items.AddFirst(nil, 'Default');
  Application.HookMainWindow(HandleEvent);
end;

procedure TFormDesktopManager.FormDestroy(Sender: TObject);
begin
  Application.UnHookMainWindow(HandleEvent);
  UnRegisterForm(FI);
end;

procedure TFormDesktopManager.TreeChanging(Sender: TObject;
  Node: TTreeNode; var AllowChange: Boolean);
begin
  Node := Tree.Selected;
  if Node <> nil then
    Strs.Values[Node.Text] := StrsToStr(SaveModelingDesktop);
end;

procedure TFormDesktopManager.TreeChange(Sender: TObject; Node: TTreeNode);
begin
        exit; // !!!
  if Node = nil then
    begin
      Tree.Selected := Tree.Items.GetFirstNode;
      exit;
    end;

  btnDelete.Enabled := CompareText(node.Text, 'default') <> 0;

  Application.ProcessMessages;
  CloseModelingWindows;
  Application.ProcessMessages;
  LoadModelingDesktop(StrToStrs(Strs.Values[Node.Text]));
end;

function TFormDesktopManager.GetModelingState: string;
var
  n : TTreeNode;
  AllowChange : boolean;
begin
  n := Tree.Selected;
  if n <> nil then
    TreeChanging(nil, n, AllowChange);

  result := '';
  n := Tree.Items.GetFirstNode;
  while n <> nil do
    begin
      result := result + StrsToStr(n.Text + '=' + Strs.Values[n.Text]);
      n := n.getNextSibling;
    end;

  result := PackStr(result);

    {$IFDEF WithWInter}
    {$IFDEF NewWInter}
{    DSK.Clear;
    DSK.Section.Text:=GetCPUDesktopInfo;
    DSK.WriteSection('CPU',nil);
}    {$ENDIF}
    {$ENDIF}
end;

destructor TFormDesktopManager.Destroy;
begin
  inherited;
  Strs.Free;
end;

procedure TFormDesktopManager.btnNewClick(Sender: TObject);
var
  s, ss : string;
  n : TTreeNode;
  f : boolean;
begin
  s := InputBox(Caption, Ph(phName), '');
  if s = '' then exit;

  n := Tree.Items.GetFirstNode;
  while n <> nil do
    if CompareText(n.Text, s) = 0 then
      raise Exception.Create(Ph(phObjectAlreadyExists))
    else
      n := n.GetNextSibling;

  n := Tree.Selected;
  if (Sender = btnCopy) and (n <> nil) then
    begin
      TreeChanging(Sender, n, f);
      ss := Strs.Values[n.Text];
    end
  else
    begin
      ss := '';
      CloseModelingWindows;
      Application.ProcessMessages;
    end;

  n := Tree.Items.AddChild(nil, s);
  Strs.Values[s] := ss;
  n.Selected := True;
end;

procedure TFormDesktopManager.btnDeleteClick(Sender: TObject);
var
  n, nn : TTreeNode;
begin
  n := Tree.Selected;
  if n = nil then exit;
  if CompareText(n.Text, 'default') = 0 then exit;

  Strs.Values[n.Text] := '';
  nn := n.GetNextSibling;
  if nn = nil then
    nn := n.GetPrevSibling;
  n.Delete;
  if nn <> nil then
    Tree.Selected := nn;
end;

procedure TFormDesktopManager.LoadPhrase;
begin
  Caption := Ph(phDesktops);
  btnNew.Caption := Ph(phNew);
  btnCopy.Caption := Ph(phCopy);
  btnDelete.Caption := Ph(phDelete);
end;

function TFormDesktopManager.HandleEvent(var Message: TMessage): boolean;
var
  dsk : TSectionStrings;
begin
  Result := false;
  Case Message.MSG of
    cmReloadPhrase   : LoadPhrase;
    cmSaveModelingDesktop :
      begin
        dsk := TSectionStrings(Message.WParam);
        dsk.Clear;
        FormSaveDesktop(Self, dsk);
        dsk.WriteBool('ButtonsPanelHide', ButtonsPanel.Minimized);
        dsk.WriteSection('DesktopManager', nil);
      end;
    cmLoadModelingDesktop :
      begin
        dsk := TSectionStrings(Message.WParam);
        dsk.ReadSection('DesktopManager', nil);
        ButtonsPanel.Minimized := dsk.readBool('ButtonsPanelHide', False);
        FormLoadDesktop(Self, dsk);
      end;
    cmCloseModelingWindows: if Visible then Hide;
  End;
end;

procedure TFormDesktopManager.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Hide;
  Action := caHide;
end;

procedure TFormDesktopManager.TreeEditing(Sender: TObject; Node: TTreeNode;
  var AllowEdit: Boolean);
begin
  AllowEdit := CompareText(Node.Text, 'default') <> 0;
end;

procedure TFormDesktopManager.TreeEdited(Sender: TObject; Node: TTreeNode;
  var S: String);
var
  n : TTreeNode;
  AllowChange: Boolean;
  sDsk : string;
begin
  if s = '' then abort;

  // Save desktop
  TreeChanging(Self, Node, AllowChange);
  sDsk := Strs.Values[Node.Text];
  Strs.Values[Node.Text] := '';

  // Find same name, if exists then exit
  n := Tree.Items.GetFirstNode;
  while n <> nil do
    if (n <> Node) and (CompareText(n.Text, s) = 0) then break
      else n := n.getNextSibling;
  if n <> nil then n.Delete;

  // Rename values
  Strs.Values[s] := sDsk;
end;

end.
