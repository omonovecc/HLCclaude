unit UVHDLViewer;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, UVHDLCompilerBase, StdCtrls, Menus;

type
  TVHDLViewerForm = class(TForm)
    TreeView1: TTreeView;
    PopupMenu: TPopupMenu;
    Expandall1: TMenuItem;
    Collapseall1: TMenuItem;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Expandall1Click(Sender: TObject);
    procedure Collapseall1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(MainP : TVHCBase);
  end;

var
  VHDLViewerForm: TVHDLViewerForm;

implementation

uses
  uDesktop;

{$R *.DFM}
Constructor TVHDLViewerForm.Create_(MainP : TVHCBase);
Var
  Count_ : integer;
  Level : integer;
  Procedure aBuild(P : TVHCBase; Node : TTreeNode);
  Var
    I : integer;
    N : TTreeNode;
    B : TVHCBase;
  Begin
    if Not Assigned(P) then Exit;
    Inc(Count_);
    Inc(Level);
    try
      if Level>10 then
        Begin
          TreeView1.Items.AddChild(Node,'########################');
          Exit;
        End;
      For I:=0 to P.Items.Count-1 do
        Begin
          B:=P.Items.List[I];
          N:=Self.TreeView1.Items.AddChild(Node,B.TextInfo);
          aBuild(B,N);
        End;
      if P.HideItems.Count=0 then Exit;
      TreeView1.Items.AddChild(Node,'---------------- Hide ----------------');
      For I:=0 to P.HideItems.Count-1 do
        Begin
          B:=P.HideItems.List[I];
          N:=TreeView1.Items.AddChild(Node,B.TextInfo);
          aBuild(B,N);
        End;
    finally
      Dec(Level);
    End;
  End;
Begin
  Create(Application); 
  if Not Assigned(MainP) then Abort;
  Level:=1; Count_:=0;
  TreeView1.HandleNeeded;
  TreeView1.Items.BeginUpdate;
  try
    aBuild(MainP,TreeView1.Items.AddChild(nil,MainP.TextInfo));
  finally
    TreeView1.Items.EndUpdate;
  End;
  Caption:='Items:'+IntToStr(Count_);
  ShowWindow(Self);
End;

procedure TVHDLViewerForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action:=caFree;
end;

procedure TVHDLViewerForm.Expandall1Click(Sender: TObject);
begin
  TreeView1.Items.BeginUpdate;
  try
    TreeView1.FullExpand;
  finally
    TreeView1.Items.EndUpdate;
  End;
end;

procedure TVHDLViewerForm.Collapseall1Click(Sender: TObject);
begin
  TreeView1.Items.BeginUpdate;
  try
    TreeView1.FullCollapse;
  finally
    TreeView1.Items.EndUpdate;
  End;
end;

end.
