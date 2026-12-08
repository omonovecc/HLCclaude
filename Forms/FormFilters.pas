unit FormFilters;

interface

uses
  BaseFilters, ImgList, Controls, Menus, Dialogs,
  Windows, Messages, SysUtils, Classes, Graphics, Forms,
  ComCtrls, ExtCtrls, StdCtrls, SystemPlus, UCMConsts,
  ToolWin, Buttons, UConsts, uHelp;

type
  TEditFiltersForm = class(TForm)
    Panel1: TPanel;
    TV: TTreeView;
    MainMenu1: TMainMenu;
    MEdit: TMenuItem;
    MDelete: TMenuItem;
    MEditFilter: TMenuItem;
    N5: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    MAddFilter: TMenuItem;
    MContact: TMenuItem;
    MFolder: TMenuItem;
    MAnd: TMenuItem;
    MOR: TMenuItem;
    MNOTAND: TMenuItem;
    MNOTOR: TMenuItem;
    MFile: TMenuItem;
    MOpen: TMenuItem;
    MSave: TMenuItem;
    MSaveAs: TMenuItem;
    MNew: TMenuItem;
    PopupMenu1: TPopupMenu;
    pmEdit: TMenuItem;
    pmDelete: TMenuItem;
    N1: TMenuItem;
    pmContact: TMenuItem;
    pmFolder: TMenuItem;
    pmAND: TMenuItem;
    pmOR: TMenuItem;
    pmNOTAND: TMenuItem;
    pmNOTOR: TMenuItem;
    ImageList1: TImageList;
    procedure MContactClick(Sender: TObject);
    procedure MFolderClick(Sender: TObject);
    procedure MAndClick(Sender: TObject);
    procedure MORClick(Sender: TObject);
    procedure MNOTANDClick(Sender: TObject);
    procedure MNOTORClick(Sender: TObject);
    procedure MEditFilterClick(Sender: TObject);
    procedure TVDeletion(Sender: TObject; Node: TTreeNode);
    procedure MDeleteClick(Sender: TObject);
    procedure MOpenClick(Sender: TObject);
    procedure MNewClick(Sender: TObject);
    procedure MSaveAsClick(Sender: TObject);
    procedure MSaveClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure TVChange(Sender: TObject; Node: TTreeNode);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormDestroy(Sender: TObject);
    procedure TVMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure TVDblClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    Function  HandleEvent(var Message: TMessage) : boolean;
    procedure TVClick(Sender: TObject);
    procedure PopupMenu1Popup(Sender: TObject);
    procedure TVEdited(Sender: TObject; Node: TTreeNode; var S: String);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    MousePosition: TPoint;
    LockReselecting: integer; // >0 - запрет на автоизменение текущего (подсвеченного) мышью
    NodeUnderMouse : TTreeNode;
    FileName : string;
    procedure SetEnable(o: TFilterOptions);
    function  GetSaveEnabled:boolean;
    procedure SetSaveEnabled(aSE :boolean);
  public
    procedure DeleteAllFilters;
    procedure NewFilter(nf: TFilter);
    property  SaveEnabled: boolean read GetSaveEnabled write SetSaveEnabled;
    Procedure LoadPhrase;
  end;

const
  EditFiltersForm: TEditFiltersForm = nil;

procedure FilterToForm(f: TFilter);

implementation

uses UMain, ULanguage, Phrase;

{$R *.DFM}

function  TEditFiltersForm.GetSaveEnabled:boolean;
begin
  Result := MSave.Enabled;
end;

procedure TEditFiltersForm.SetSaveEnabled(aSE :boolean);
begin
  MSave.Enabled := aSE;
  MainForm.Modified:=aSE;
end;

Function TEditFiltersForm.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmCloseAll :
      Begin
        FormCloseQuery(Self,Result);
        Result := not Result;
        if Result then Message.Result:=1;
      End;
    cmReloadPhrase   : LoadPhrase;
    cmIsAllSave :
      Begin
        Result:=SaveEnabled;
        if Result then Message.Result:=1;
      End;
    cmSaveAll_Editor : MSaveClick(nil);
  End;
End;

procedure TEditFiltersForm.NewFilter(nf: TFilter);
var
  f: TFilter;
begin
  if not Assigned(TV.Selected) then
    begin
      nf.Free;
      exit;
    end;
  try
    if not nf.Edit then nf.Free else
      begin
        f:=TFilter(TV.Selected.Data);
        f.Add(nf);
        nf.Node:=tv.Items.AddChildObject(TV.Selected, nf.Name, nf);
        SaveEnabled := true;
      end;
  except
    nf.FRee;
    raise;
  end;
end;

procedure AddFilter(n: TTreeNode; f: TFilter);
var i: integer;
begin
  f.Node:=EditFiltersForm.TV.items.AddChildObject(n, f.Name, f);
  for i:=0 to f.Count-1 do
    AddFilter(f.Node, TFilter(f.List^[i]));
end;

procedure FilterToForm(f: TFilter);
begin
  EditFiltersForm.TV.items.Clear;
  AddFilter(nil, f);
end;

procedure TEditFiltersForm.MContactClick(Sender: TObject);
begin
  NewFilter(TContactFilter.Create('Filter', ftContactFilter));
end;

procedure TEditFiltersForm.MFolderClick(Sender: TObject);
begin
  NewFilter(TFilter.Create('Folder', ftFolder));
end;

procedure TEditFiltersForm.MAndClick(Sender: TObject);
begin
  NewFilter(TAnd.Create('AND', ftAnd));
end;

procedure TEditFiltersForm.MORClick(Sender: TObject);
begin
  NewFilter(TOr.Create('OR', ftOr));
end;

procedure TEditFiltersForm.MNOTANDClick(Sender: TObject);
begin
  NewFilter(TNotAnd.Create('NOT+AND', ftNotAnd));
end;

procedure TEditFiltersForm.MNOTORClick(Sender: TObject);
begin
  NewFilter(TNotOr.Create('NOT+OR', ftNotOr));
end;

procedure TEditFiltersForm.MEditFilterClick(Sender: TObject);
begin
  if Assigned(tv.Selected) then
    TFilter(tv.Selected.Data).Edit;
end;

procedure TEditFiltersForm.TVDeletion(Sender: TObject; Node: TTreeNode);
begin
  if Assigned(Node.Data) then TFilter(Node.Data).Node:=nil;
end;

procedure TEditFiltersForm.DeleteAllFilters;
var
  f: TFilter;
  n: TTreeNode;
  i: integer;
begin
  if Assigned(Self) then
    begin
      if TV.Items.GetFirstNode<>nil then
        begin
          n:=TV.Items.GetFirstNode.GetFirstChild;
          while Assigned(n) do
            begin
              f:=TFilter(n.Data);
              n.Delete;
              f.Free;
              n:=TV.Items.GetFirstNode.GetFirstChild;
            end;
        end;
    end
  else
    for i:=Filters.Count-1 downto 0 do
      TFilter(Filters.List^[i]).Free;
end;

procedure TEditFiltersForm.MDeleteClick(Sender: TObject);
var
  f: TFilter;
begin
  if not Assigned(TV.Selected) then exit;
  if TV.Selected.Data<>Filters then
    begin
      f:=TFilter(TV.Selected.Data);
      TV.Selected.Delete;
      f.Free;
      SaveEnabled := true;
      exit;
    end;
  DeleteAllFilters;
end;

procedure TEditFiltersForm.MOpenClick(Sender: TObject);
begin
  if SaveEnabled then
    case MessageDlg(Format(Ph(phteQSaveChange),[Filters.FileName]), mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
      id_Yes: MSaveClick(Self);
      id_Cancel: exit;
    end;
  SaveEnabled := false;
  if ChooseFile('',Ph(phFilterFileExtension),FilterExt,FileName,True) then
    Filters.FileName:=FileName;
end;

procedure TEditFiltersForm.MNewClick(Sender: TObject);
begin
  if SaveEnabled then
   case MessageDlg(Format(Ph(phteQSaveChange),[Filters.FileName]), mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
     id_Yes: MSaveClick(Self);
     id_Cancel: exit;
   end;
  SaveEnabled := true;
  Filters.FileName:='';
end;

procedure TEditFiltersForm.MSaveAsClick(Sender: TObject);
begin
  if not ChooseFile('',Ph(phFilterFileExtension),FilterExt,FileName,False) then exit;
  Filters.SaveToFile(FileName);
  Filters.FileNameWL:=FileName;
  SaveEnabled := false;
end;

procedure TEditFiltersForm.MSaveClick(Sender: TObject);
begin
  if Filters.FileName='' then MSaveAsClick(Self) else
    begin
      Filters.SaveToFile(Filters.FileName);
      SaveEnabled := false;
    end;
end;

procedure TEditFiltersForm.FormCreate(Sender: TObject);
begin
//  Panel2.InsertControl(mainmenu1);
  Application.HookMainWindow(HandleEvent);
  FilterToForm(Filters);
  //Filters.FileName:='HLCCAD.'+OpenDialog.DefaultExt;
  LoadPhrase;
end;

procedure TEditFiltersForm.SetEnable(o: TFilterOptions);
begin
  Self.MEditFilter.Enabled := foEdit in o;
  TV.ReadOnly := not (foRename in o);
  self.MAddFilter.Enabled := foInsert in o;

  MAddFilter.Enabled := foInsert in o;

  pmEdit.Enabled    := foEdit in o;
  pmContact.Enabled := foInsert in o;
  pmFolder.Enabled  := foInsert in o;
  pmAND.Enabled     := foInsert in o;
  pmOR.Enabled      := foInsert in o;
  pmNOTAND.Enabled  := foInsert in o;
  pmNOTOR.Enabled   := foInsert in o;
end;

procedure TEditFiltersForm.TVChange(Sender: TObject; Node: TTreeNode);
begin
  SetEnable(TFilter(Node.Data).Options);
end;

procedure TEditFiltersForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  case SaveEnabled of
    false : Action:=caFree;
    true  :
      case MessageDlg(Format(Ph(phteQSaveChange),[Filters.FileName]), mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
        id_Yes: begin
                  MSaveClick(Self);
                  Action:=caFree;
                end;
        id_No: Action:=caFree;
        id_Cancel: Action:=caNone;
      end;
  end;
end;

procedure TEditFiltersForm.FormDestroy(Sender: TObject);
begin
  Application.UnhookMainWindow(HandleEvent);
  EditFiltersForm:=nil;
end;

procedure TEditFiltersForm.TVMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  MousePosition.X:=X;
  MousePosition.Y:=Y;
end;

procedure TEditFiltersForm.TVDblClick(Sender: TObject);
var Node: TTreeNode;
begin
  Node := TV.GetNodeAt(MousePosition.x, MousePosition.Y);
  if Assigned(Node) then
    if foEdit in TFilter(Node.Data).Options then
      TFilter(Node.Data).Edit;
end;

procedure TEditFiltersForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  case SaveEnabled of
    false : CanClose := true;
    true  :
      case MessageDlg(Format(Ph(phteQSaveChange),[Filters.FileName]), mtConfirmation, [mbYes, mbNo, mbCancel], 0) of
        id_Yes: begin
                  MSaveClick(Self);
                  CanClose := true;
                end;
        id_No: CanClose := true;
        id_Cancel: CanClose := false;
      end;
  end;
end;

procedure TEditFiltersForm.TVClick(Sender: TObject);
var
  Node: TTreeNode;
begin
  if LockReselecting>0 then exit;
  Node := tv.GetNodeAt(MousePosition.x,MousePosition.y);
  if Assigned(Node) and (Node<>tv.Selected) then
    begin
      tv.Selected := Node;
      SetEnable(TFilter(Node.Data).Options);
    end;
end;

procedure TEditFiltersForm.PopupMenu1Popup(Sender: TObject);
begin
  NodeUnderMouse := TV.GetNodeAt(MousePosition.x,MousePosition.y);
  if Assigned(NodeUnderMouse) then TV.Selected := NodeUnderMouse else NodeUnderMouse := TV.Selected;
  if Assigned(NodeUnderMouse) then
    SetEnable(TFilter(NodeUnderMouse.Data).Options);
end;

//  SetTreeViewItemBold(TV, Node, TFilter(Node.Data).FilterType<>ftContactFilter);
procedure TEditFiltersForm.TVEdited(Sender: TObject; Node: TTreeNode;
  var S: String);
begin
  if s=TFilter(Node.Data).Name then exit else TFilter(Node.Data).Name := s;
  SaveEnabled := true;
end;

Procedure TEditFiltersForm.LoadPhrase;
begin
  if not IsLanguageLoaded then exit;
               Caption:=Ph(phFilters);
  MFile       .Caption:=Ph(phFile);
  MNew        .Caption:=Ph(phNew);
  MOpen       .Caption:=Ph(phOpen);
  MSave       .Caption:=Ph(phSave);
  MSaveAs     .Caption:=Ph(phSaveAs);
  MEdit       .Caption:=Ph(phEdit);
  MDelete     .Caption:=Ph(phDelete);
  MEditFilter .Caption:=Ph(phEdit_);
  MAddFilter  .Caption:=Ph(phAddFilter);
  MContact    .Caption:=Ph(phContact);
  MFolder     .Caption:=Ph(phFolder);
  pmEdit      .Caption:=Ph(phEdit);
  pmDelete    .Caption:=Ph(phDelete);
  pmContact   .Caption:=Ph(phContact);
  pmFolder    .Caption:=Ph(phFolder);
end;

function TEditFiltersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  StartHelp(Self);
  Result:=True;
end;

end.
