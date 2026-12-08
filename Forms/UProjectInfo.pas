unit UProjectInfo;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls,
  UProject, UResourceFile, ComCtrls, Menus;

type
  TProjectInfoForm = class(TForm)
    PanelTree: TPanel;
    PanelButtons: TPanel;
    ButtonClose: TButton;
    ListItem: TListBox;
    Button1: TButton;
    Button2: TButton;
    PopupMenu1: TPopupMenu;
    Link1: TMenuItem;
    Root1: TMenuItem;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ButtonCloseClick(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure Root1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Project : TProject;
    List    : TStringList;
    Constructor Create_(P : TProject);
    Procedure   ReadItems;
  end;

var
  ProjectInfoForm: TProjectInfoForm;

implementation

{$R *.DFM}
Uses
  USystem, UPassword, UConsts, UCorpus, UScheme, UProjectInspector;

Constructor TProjectInfoForm.Create_(P : TProject);
Begin
  {$IFNDEF Slava}
  TPasswordForm.Create_('ButtonClass').Release;
  {$ENDIF}
  Create(nil);
  Project:=P;
  ReadItems;
End;

Procedure   TProjectInfoForm.ReadItems;
Var
  RI : TResourceItem;
  I  : integer;
  E  : string;

  Function AddPoint : string;
  Var C : string;
  Begin
    With Project.GetItem(RI.Key) do
      try
        if IsFolder then C:='F' else C:='D';
        Result:=Format('  %-8s - %-15s [Count=%2d, Link=%2d, Type=%s]',
          ['Point',Name,Count,CountLink,C]);
      finally
        Free;
      End;
  End;

  Function AddCorpus : string;
  Begin
    With ProjectInspector.LoadCorpus(Project,RI.Key) do
      try
        Result:=Format('  %-8s - "%-15s"',['Corpus',Name]);
      finally
        Free;
      End;
  End;

  Function AddScheme : string;
  Begin
    With ProjectInspector.LoadScheme(Project,'',RI.Key) do
      try
        Result:=Format('  %-8s - "%-15s"',['Scheme',Name]);
      finally
        Free;
      End;
  End;

Begin
  ListItem.Items.Clear; List.Clear;
  With Project.ResFile do
    For I:=0 to Index.Count-1 do
      Begin
        RI:=Index[I];
        List.Add(RI.Key);
        E:=ExtractFileExt(RI.Key);
        try
          if E=PointExt  then E:=AddPoint
            else
          if E=CorpusExt then E:=AddCorpus
            else
          if E=SchemeExt then E:=AddScheme
            else E:='  '+RI.Key;
        except {On Exc : Exception do Application.ShowException(Exc);} End;
        ListItem.Items.AddObject(Format('%-50s %-25s',[E,RI.Key]),Pointer(I));
      End;
End;

procedure TProjectInfoForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action:=caFree;
end;

procedure TProjectInfoForm.ButtonCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TProjectInfoForm.Button1Click(Sender: TObject);
begin
  ReadItems;
end;

procedure TProjectInfoForm.Button2Click(Sender: TObject);
begin
  if ListItem.ItemIndex<0 then Exit;
  Project.DeleteData(List[Integer(ListItem.Items.Objects[ListItem.ItemIndex])]);
  ReadItems;
end;

procedure TProjectInfoForm.FormDestroy(Sender: TObject);
begin
  List.Free;
end;

procedure TProjectInfoForm.FormCreate(Sender: TObject);
begin
  List:=TStringList.Create;
end;

procedure TProjectInfoForm.Root1Click(Sender: TObject);
Var SI,PI : TProjectItem;
begin
  if ListItem.ItemIndex<0 then Exit;
  if GetExt(List[Integer(ListItem.Items.Objects[ListItem.ItemIndex])])=PointExt then
    Begin
      SI:=nil; PI:=nil;
      try
        SI:=Project.GetItem(ProjectRootName);
        PI:=Project.GetItem(List[Integer(ListItem.Items.Objects[ListItem.ItemIndex])]);
        SI.InsertChild(0,'????',PI);
        SI.Save;
      finally
        SI.Free; PI.Free;
      End;
    End;
end;

end.
