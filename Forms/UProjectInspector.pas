unit UProjectInspector;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, Menus, UImageWithScroll, EnvOptionsForm,
  SystemPlus, UHelp, WindowsPlus, uWInterEditor,
  UCMConsts, UProject, UDialog, IntTypes, UFormCascade, IntTypesExt,
  USystem, UCorpus, UScheme, UDrag, USections, UsecConsts, ImgList,
  ExtCtrls, Buttons, USelectLine, ToolWin, UInputEnumerate, uTreeView,
  WinterSupport2, IniFiles,
  uComExt, ComObj, StdCtrls;

type
  TProjectInspector = class(TForm)
    TreeView: TTreeView;
    PopupMenuProject: TPopupMenu;
    MProjectNewDevice: TMenuItem;
    MProjectDelete: TMenuItem;
    PopupMenuDevice: TPopupMenu;
    MDeviceEditor: TMenuItem;
    MDeviceNModeling: TMenuItem;
    MDeviceDelete: TMenuItem;
    MProjectParameters: TMenuItem;
    MDeviceAnnotate: TMenuItem;
    MProjectAnnotate: TMenuItem;
    N1: TMenuItem;
    MDeviceRun: TMenuItem;
    MDeviceTrace: TMenuItem;
    MDeviceCheck: TMenuItem;
    ImageList: TImageList;
    MProjectNewFolder: TMenuItem;
    PopupMenuFolder: TPopupMenu;
    MFolderDelete: TMenuItem;
    MFolderNewFolder: TMenuItem;
    MFolderNewDevice: TMenuItem;
    MDeviceBuildVHDL: TMenuItem;
    MDeviceNVHDL: TMenuItem;
    N4: TMenuItem;
    N5: TMenuItem;
    MProjectRename: TMenuItem;
    PopupMenuDrag: TPopupMenu;
    MDragCopy: TMenuItem;
    MDragMove: TMenuItem;
    MDragCancel: TMenuItem;
    MDragCopyAll: TMenuItem;
    MDragCopyFromProject: TMenuItem;
    MFolderAnnotate: TMenuItem;
    N6: TMenuItem;
    N7: TMenuItem;
    MFolderRename: TMenuItem;
    MDeviceRename: TMenuItem;
    MDragInsert: TMenuItem;
    N2: TMenuItem;
    MProjectHelp: TMenuItem;
    N3: TMenuItem;
    MFolderHelp: TMenuItem;
    N8: TMenuItem;
    MDeviceHelp: TMenuItem;
    MDeviceProperties: TMenuItem;
    MDeviceMainDevice: TMenuItem;
    MDragLink: TMenuItem;
    Timer1: TTimer;
    ControlBar1: TControlBar;
    ToolBar1: TToolBar;
    ImageListButtons: TImageList;
    ButtonAddProject: TToolButton;
    ButtonAddWProject: TToolButton;
    ButtonRemoveProject: TToolButton;
    ToolButton4: TToolButton;
    PopupWProject: TPopupMenu;
    MWProjectOpen: TMenuItem;
    N9: TMenuItem;
    MWProjectDisconnect: TMenuItem;
    MWProjectHelp: TMenuItem;
    N10: TMenuItem;
    ITreeView: TITreeView;
    PanelEditors: TPanel;
    Splitter1: TSplitter;
    btnAddProjects: TToolButton;
    procedure FormCreate(Sender: TObject);
    procedure TreeViewEditing(Sender: TObject; Node: TTreeNode;
      var AllowEdit: Boolean);
    procedure TreeViewEdited(Sender: TObject; Node: TTreeNode;
      var S: string);
    procedure FormDestroy(Sender: TObject);
    procedure MProjectNewDeviceClick(Sender: TObject);
    procedure MProjectDeleteClick(Sender: TObject);
    procedure MDeviceDeleteClick(Sender: TObject);
    procedure TreeViewCollapsing(Sender: TObject; Node: TTreeNode;
      var AllowCollapse: Boolean);
    procedure TreeViewDeletion(Sender: TObject; Node: TTreeNode);
    procedure MDeviceSchemeClick(Sender: TObject);
    procedure TreeViewStartDrag(Sender: TObject;
      var DragObject: TDragObject);
    procedure TreeViewExpanding(Sender: TObject; Node: TTreeNode;
      var AllowExpansion: Boolean);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure MProjectParametersClick(Sender: TObject);
    procedure MDeviceAnnotateClick(Sender: TObject);
    procedure TreeViewKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure MDeviceRunClick(Sender: TObject);
    procedure MDeviceTraceClick(Sender: TObject);
    procedure MDeviceCheckClick(Sender: TObject);
    procedure MProjectNewFolderClick(Sender: TObject);
    procedure MFolderDeleteClick(Sender: TObject);
    procedure MFolderNewFolderClick(Sender: TObject);
    procedure MFolderNewSubFolderClick(Sender: TObject);
    procedure MFolderNewDeviceClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure MDeviceBuildVHDLClick(Sender: TObject);
    procedure MProjectRenameClick(Sender: TObject);
    procedure TreeViewDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure TreeViewDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure MDragCopyClick(Sender: TObject);
    procedure MDragMoveClick(Sender: TObject);
    procedure MDragCopyAllClick(Sender: TObject);
    procedure MDragCopyFromProjectClick(Sender: TObject);
    procedure TreeViewDblClick(Sender: TObject);
    procedure MFolderRenameClick(Sender: TObject);
    procedure PopupMenuProjectPopup(Sender: TObject);
    procedure PopupMenuFolderPopup(Sender: TObject);
    procedure PopupMenuDevicePopup(Sender: TObject);
    procedure MDragInsertClick(Sender: TObject);
    procedure MProjectHelpClick(Sender: TObject);
    procedure ButtonAddProjectClick(Sender: TObject);
    procedure ButtonRemoveProjectClick(Sender: TObject);
    procedure MDeviceMainDeviceClick(Sender: TObject);
    procedure TreeViewChange(Sender: TObject; Node: TTreeNode);
    procedure TreeViewMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure MDragLinkClick(Sender: TObject);
    procedure TreeViewMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure ButtonAddWProjectClick(Sender: TObject);
    procedure MWProjectHelpClick(Sender: TObject);
    procedure MWProjectOpenClick(Sender: TObject);
    procedure PanelEditorsResize(Sender: TObject);
    procedure PopupWProjectPopup(Sender: TObject);
    procedure btnAddProjectsClick(Sender: TObject);
  private
    { Private declarations }
    FCI      : IFormControl;
    SPRec,SRec,DRec : TProjectItemRecord;
    Mouse : TPoint;
    // Установить параметры из N в P
    Procedure GetNodeInfo(N : TTreeNode; Var P : TProjectItemRecord);
    Function  FindNodeByProject(aProject : TProject) : TTreeNode;
  public
    { Public declarations }
    // Добавить проект
    Procedure AddProject(Project : pointer);
    Procedure InsertProject(Index : integer; Project : pointer);
    { Удалить проект  }
    Procedure DeleteProject(const FileName : string);
    Function  GetProjectNode(ProjectName : string) : TTreeNode;
    { Удаляются все вложенные узлы }
    Procedure DeleteChild(Node : TTreeNode);

  public
    Procedure LoadPhrase;
    Function  LoadCorpus(Project : TProject; FileName : string) : TCorpus;
    Function  LoadScheme(Project : TProject; aName,FileName : string) : TScheme;
    Function  LoadSchemeByNames(ProjectName,FileName : string) : TScheme;

    Procedure InsertDevice(ParentName,DeviceName,FileName,HelpFile : string; SelfProject,Project : TProject; aDevice : byte);
    Procedure DeleteDevice(ParentName,FileName : string; SelfProject,Project : TProject);
    Procedure ChangeDeviceName(FileName,DeviceName : string; Project : TProject);
    Function  Save : boolean;

    Procedure RereadChildren(N : TTreeNode; PI : TProjectItem);
    Procedure RereadDevice(PI : TProjectItem);
    Procedure ChangeName(aProject : TProject; aParentName,aFileName : string; NewName : string);
    Function  ProjectList : TStringList;
    Procedure RemoveProject(I : integer);

    Function  GetProjectItem(N : TTreeNode) : TProjectItem;

    Procedure SaveDesktop(DSK : TSectionStrings);
    Procedure LoadDesktop(DSK : TSectionStrings);
    Procedure Clear;
  protected
    OldName : string;
    function  HandleEvent(var Message: TMessage) : boolean;
  end;

var
  ProjectInspector: TProjectInspector;

Procedure RenameDevice(ProjectName,ParentName,FileName,NewName : string);

implementation

{$R *.DFM}
Uses
  uDesktop,
  UMain, UConsts, UProjectInfo, UCopyDevice, UTestes, UInputFile,
  {$IFNDEF NoVHDL}
  UVHDLBuilder,
  {$ENDIF}
  Shadow, UDebug,
  UProjectParameters, ULanguage, Phrase,
  URenameProject,
  UTextEditor,
  {$IFNDEF NoEditor}
  UDeviceEditor,
  {$ENDIF}
  UMessageWindow;

Const
  piiProject    = 0;
  piiFolder     = 1;
  piiDevice     = 2;
  piiMainDevice = 3;

//////////////////// TPIDrag ////////////////////
Type
  TPIDrag = class(TDragObjectAuto)
  private
    FNode : TTreeNode;
    FTop,FBottom,FCnt  : integer;
  public
    destructor  Destroy;                                                             override;
    procedure   AfterCreate;                                                         override;
    procedure   OnTimer(Sender : TObject);
  end;

destructor  TPIDrag.Destroy;
begin
  ProjectInspector.Timer1.Enabled:=False;
  inherited;
end;

procedure   TPIDrag.AfterCreate;
begin
  ProjectInspector.Timer1.OnTimer:=OnTimer;
  ProjectInspector.Timer1.Enabled:=True;
  inherited;
end;

procedure   TPIDrag.OnTimer(Sender : TObject);
var N : TTreeNode;
begin
  if ProjectInspector.Mouse.Y<20 then
    begin
      Inc(FTop);
      if FTop>0 then
        begin
          N:=ProjectInspector.TreeView.TopItem.GetPrevVisible;
          if (N<>ProjectInspector.TreeView.TopItem) and (N<>nil) then
            begin
              ProjectInspector.TreeView.TopItem:=N;
              if ProjectInspector.TreeView.TopItem=N then
                FNode:=nil;
            end;
        end;
    end else
  if ProjectInspector.Mouse.Y>ProjectInspector.TreeView.ClientHeight-20 then
    begin
      Inc(FBottom);
      if FBottom>0 then
        begin
          N:=ProjectInspector.TreeView.TopItem.GetNextVisible;
          if (N<>ProjectInspector.TreeView.TopItem) and (N<>nil) then
            begin
              ProjectInspector.TreeView.TopItem:=N;
              if ProjectInspector.TreeView.TopItem=N then
                FNode:=nil;
            end;
        end;
    end
  else
    begin
      FTop:=0; FBottom:=0;
    end;

  N:=ProjectInspector.TreeView.GetNodeAt(ProjectInspector.Mouse.X,ProjectInspector.Mouse.Y);
  if N=FNode then
    begin
      if FNode<>nil then
        begin
          Inc(FCnt);
          if FCnt=15 then
            if not N.Expanded then N.Expand(False);
        end;
    end
  else
    begin
      FNode:=N;
      FCnt:=1;
    end;
end;

////////////////////  ////////////////////
Function OptionsToIndex(Options : integer) : integer;
begin
  if Options and pifFolder <> 0 then Result:=piiFolder
    else
      if Options and pifMain <> 0 then Result:=piiMainDevice
        else Result:=piiDevice;
end;

//////////////////// TProjectInspector ////////////////////
Function  TProjectInspector.GetProjectItem(N : TTreeNode) : TProjectItem;
var PN : string;
begin
  Result:=nil;
  if N=nil then exit;
  if N.Parent=nil then exit;
  if N.Parent.Parent=nil then PN:=ProjectRootName else PN:=TNodeData(N.Parent.Data).FileName;
  Result:=TNodeData(N.Parent.Data).Project.GetItem(PN);
end;

procedure TProjectInspector.FormCreate(Sender: TObject);
begin
  //MDragMove.Enable := false;
  LoadPhrase;
  ITreeView.EditorHandle:=PanelEditors.Handle;
  ITreeView.EditorBounds:=Rect(0,0,150,10);
  {$IFNDEF WithWInter}
  ButtonAddWProject.Visible:=False;
  MWProjectOpen.Enabled:=False;
  ToolBar1.Width := 78;
  {$ENDIF}
         
  {$IFDEF NewProject}
//  TreeView.Hide;
  {$ELSE}
  ITreeView.Hide;
  PanelEditors.Hide;
  Splitter1.Hide;
  TreeView.Align:=alClient;
  {$ENDIF}
  Timer1.Interval:=100;
  Top:=MainForm.Height+2;
  Left:=0;
  Width:=(Screen.Width div 64)*19;
  Height:=Screen.Height-Top-20;
  if Not Options.CLMode then ShowWindow(Self);
  InitProjectList;

  Application.HookMainWindow(HandleEvent);

  {$IFDEF NoEditor}
  MDeviceEditor.Visible:=False;
  {$ENDIF}
  {$IFDEF NoVHDL}
  MDeviceNVHDL.Visible:=False;
  MDeviceBuildVHDL.Visible:=False;
  {$ENDIF}
  {$IFDEF NoModeling}
  MDeviceRun.Visible:=False;
  MDeviceTrace.Visible:=False;
  {$ENDIF}
  {$IFDEF NoChecking}
  MDeviceCheck.Visible:=False;
  {$ENDIF}
  MDeviceNModeling.Visible:=MDeviceRun.Visible or MDeviceCheck.Visible;

  UFormCascade.RegisterForm(Self,FCI);
end;

Procedure TProjectInspector.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phProjectInspector);

  ButtonAddProject            .Hint   :=Ph(phmfHAddProject              );
  ButtonRemoveProject         .Hint   :=Ph(phmfHRemoveProject           );
  btnAddProjects              .Hint   :=Ph(phmfHAddExistsProject        );
  ButtonAddWProject           .Hint   :=Ph(phmfHAddSoftwareProject      );

  MProjectParameters  .Caption:=Ph(phpiMParameter_               );
  MProjectAnnotate    .Caption:=Ph(phpiMAnnotate_                );
  MProjectRename      .Caption:=Ph(phpiMRename_                  );
  MProjectNewDevice   .Caption:=Ph(phpiMNewDevice                );
  MProjectNewFolder   .Caption:=Ph(phpiMNewFolder                );
  MProjectDelete      .Caption:=Ph(phpiMDisconnect               );
  MProjectHelp        .Caption:=Ph(phHelp                        );

  MWProjectOpen       .Caption:=Ph(phOpen                        );
  MWProjectHelp       .Caption:=Ph(phHelp                        );
  MWProjectDisconnect .Caption:=Ph(phpiMDisconnect               );

  MFolderNewFolder    .Caption:=Ph(phpiMNewFolder                );
  MFolderNewDevice    .Caption:=Ph(phpiMNewDevice                );
  MFolderAnnotate     .Caption:=Ph(phpiMAnnotate_                );
  MFolderRename       .Caption:=Ph(phpiMRename                   );
  MFolderDelete       .Caption:=Ph(phpiMDelete                   );
  MFolderHelp         .Caption:=Ph(phHelp                        );

  MDeviceEditor       .Caption:=Ph(phpiMEditor                   );
  MDeviceAnnotate     .Caption:=Ph(phpiMAnnotate_                );
  MDeviceRename       .Caption:=Ph(phpiMRename                   );
  MDeviceRun          .Caption:=Ph(phpiMRun                      );
  MDeviceTrace        .Caption:=Ph(phpiMTrace                    );
  MDeviceCheck        .Caption:=Ph(phpiMCheck                    );
  MDeviceBuildVHDL    .Caption:=Ph(phpiMBuildVHDL                );
  MDeviceDelete       .Caption:=Ph(phpiMDelete                   );
  MDeviceHelp         .Caption:=Ph(phHelp                        );
  MDeviceMainDevice   .Caption:=Ph(phpiMainDevice                );
  MDeviceProperties   .Caption:=Ph(phpiProperties                );                

  MDragCopy           .Caption:=Ph(phpiMCopy                     );
  MDragCopyFromProject.Caption:=Ph(phpiMCopyFromProject          );
  MDragCopyAll        .Caption:=Ph(phpiMCopyAll                  );
  MDragMove           .Caption:=Ph(phpiMMove                     );
  MDragInsert         .Caption:=Ph(phpiMInsert                   );
  MDragLink           .Caption:=Ph(phpiMInsert                   );
  MDragCancel         .Caption:=Ph(phCancel                      );
End;

procedure TProjectInspector.FormDestroy(Sender: TObject);
begin
  UFormCascade.UnRegisterForm(FCI);
  FCI:=nil;

  DoneProjectList;
  Application.UnhookMainWindow(HandleEvent);
end;

Function  TProjectInspector.GetProjectNode(ProjectName : string) : TTreeNode;
Begin
  Result:=TreeView.Items.GetFirstNode;
  While Assigned(Result) do
    Begin
      if TNodeData(Result.Data).FileName=ProjectName then Break;
      Result:=Result.GetNextSibling;
    End;
End;

Procedure TProjectInspector.DeleteProject(const FileName : string);
Var N : TTReeNode;
Begin
  N:=GetProjectNode(FileName);
  if Assigned(N) then
    TreeView.Items.Delete(N);
End;

Procedure TProjectInspector.AddProject(Project : pointer);
var
  N : TTreeNode;
Begin
  With TProject(Project) do
    begin
      N:=TreeView.Items.AddObject(nil,Caption,TNodeData.Create(Project,FileName,FileName,HelpFile,1));
      if WInterProject then
        begin
          N.ImageIndex:=4;
          N.SelectedIndex:=4;
        end;
    end;
end;

Procedure TProjectInspector.InsertProject(Index : integer; Project : pointer);
var N : TTreeNode;
begin
  With TProject(Project) do
    begin
      N:=TreeView.Items.InsertObject(nil,Caption,TNodeData.Create(Project,FileName,FileName,HelpFile,1));
      if WInterProject then
        begin
          N.ImageIndex:=4;
          N.SelectedIndex:=4;
        end;
    end;
end;

procedure TProjectInspector.TreeViewEditing(Sender: TObject;
  Node: TTreeNode; var AllowEdit: Boolean);
begin
  OldName:=Node.Text;
  AllowEdit:=True;
  if Assigned(Node.Parent) then
    AllowEdit:=Not TNodeData(Node.Parent.Data).Project.ReadOnly
  else
    AllowEdit:=Not TNodeData(Node.Data).Project.ReadOnly;
end;

procedure TProjectInspector.TreeViewEdited(Sender: TObject;
  Node: TTreeNode; var S: string);
Var
  PrName,PName  : string;
begin
  S := Trim(S);
  if Not Assigned(Node.Parent) then
    begin
      TNodeData(Node.Data).Project.Name:=S;
      TNodeData(Node.Data).Project.Modified:=True;
    end
  else
    begin
      if Assigned(Node.Parent.Parent) then
        With TNodeData(Node.Parent.Data) do
          Begin
            PrName:=ProjectName;
            PName:=FileName;
          End
      else
        With TNodeData(Node.Data)do
          Begin
            PrName:=ProjectName;
            PName:='';
          End;
      RenameDevice(PrName,PName,TNodeData(Node.Data).FileName,S);
    end;
end;

procedure TProjectInspector.MProjectNewDeviceClick(Sender: TObject);
Var S : string;
begin
  // Если это не имя проекта - выход
  With TreeView.Selected do
    if Not Assigned(Parent) then
      Begin
        if TNodeData(Data).Project.ReadOnly then
          raise EReadOnly.Create(TNodeData(Data).ProjectName);
        S:=Ph(phNewDeviceName);
        if Not InputQuery(Ph(phpiInputNewDeviceName),Ph(phpiName),S) then Exit;
        if TNodeData(Data).Project.NewDevice('',S)='' then Exit;
        TreeView.Selected.Expanded:=True;
      End;
end;

procedure TProjectInspector.MProjectNewFolderClick(Sender: TObject);
Var S : string;
begin
  if Not Assigned(TreeView.Selected) then Exit;
  // Если это не имя проекта - выход
  With TreeView.Selected do
    if Not Assigned(Parent) then
      Begin
        if TNodeData(Data).Project.ReadOnly then
          raise EReadOnly.Create(TNodeData(Data).ProjectName);
        S:=Ph(phpiFolder);
        if Not InputQuery(S,S,S) then Exit;
        TNodeData(Data).Project.NewFolder('',S,0);
        TreeView.Selected.Expanded:=True;
      End;
end;

procedure TProjectInspector.MProjectDeleteClick(Sender: TObject);
Var N : TTreeNode;
begin
  // Удаление проекта
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if MyMessageDlg(Ph(phIsSureDisconnect),mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
  // Если это не имя проекта
  if Assigned(N.Parent) then Exit;
  TNodeData(N.Data).Project.PrepareClose;
  N.Delete;
end;

procedure TProjectInspector.MDeviceDeleteClick(Sender: TObject);
Var
  N : TTreeNode;
  D : TPointers;
  S,SP : string;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  // Если это не то устройство
  if Assigned(N.Parent) then
    Begin
      if MyMessageDlg(Ph(phIsSureDelete),mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
      if TNodeData(N.Data).Project.ReadOnly then
        raise EReadOnly.Create(TNodeData(N.Data).ProjectName);
      S:=TNodeData(N.Data).FileName;
      D:=TPointers.Create(
        NewPtrItem(Longint(TNodeData(N.Data).Project),
        NewPtrItem(Longint(@S),
        nil)));
      try
        if SendAppMessage(cmIsOpenEditorForDel,Longint(D))<>0 then
          Begin
            ErrorBox(Ph(phpiCloseEditor),0);
            Exit;
          End;
      finally
        D.Free;
      End;
      if Assigned(N.Parent.Parent) then
        SP:=TNodeData(N.Parent.Data).FileName else SP:='';
      With TNodeData(N.Data) do
        Project.DeleteChildByName(SP,FileName,Project);
      TreeView.Items.Delete(N);
    End;
end;

Procedure TProjectInspector.DeleteChild(Node : TTreeNode);
Var I : integer;
Begin
  For I:=0 to Node.Count-1 do Node.Item[I].DeleteChildren;
End;

procedure TProjectInspector.TreeViewCollapsing(Sender: TObject;
  Node: TTreeNode; var AllowCollapse: Boolean);
begin
  DeleteChild(Node);
end;

procedure TProjectInspector.TreeViewDeletion(Sender: TObject;
  Node: TTreeNode);
begin
//  DeleteChild(Node);
  TNodeData(Node.Data).Free;
end;

procedure TProjectInspector.MDeviceSchemeClick(Sender: TObject);
{$IFNDEF NoEditor}
Var
  N : TTreeNode;
  PrN,PaN : string;
{$ENDIF}
begin
  {$IFNDEF NoEditor}
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if Not Assigned(N.Parent) then Exit;
  if TNodeData(N.Data).IsFolder then Exit;
  if Not TNodeData(N.Parent.Data).IsFolder and Assigned(N.Parent.Parent) then
    Begin
      PrN:=TNodeData(N.Parent.Data).ProjectName;
      PaN:=TNodeData(N.Parent.Data).FileName;
    End
  else
    Begin
      PrN:=TNodeData(N.Data).ProjectName;
      PaN:='';
    End;
  OpenDeviceEditor(PrN,PaN,TNodeData(N.Data).FileName,N.Text,N.Index);
  {$ENDIF}
end;

Procedure TProjectInspector.GetNodeInfo(N : TTreeNode; Var P : TProjectItemRecord);
Begin
  P.Node:=N;
  if Assigned(N) then
    With TNodeData(N.Data) do
      Begin
        P.Project :=Project;
        P.FileName:=FileName;
        if Not Assigned(N.Parent) then
          Begin
            P.Type_:=itProject;
            P.FileName:=ProjectRootName;
          End
        else
          if IsFolder then P.Type_:=itFolder
            else P.Type_:=itCorpus;
      End
  else
    Begin
      P.Project:=nil;
      P.FileName:='';
    End;
End;

procedure TProjectInspector.TreeViewStartDrag(Sender: TObject;
  var DragObject: TDragObject);
Var
  I : integer;
  N : TTreeNode;
  S : TScheme;
  C,CT : TCorpus;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Abort;
  // Set copy info
  GetNodeInfo(N,SRec);
  // Если это проект
  if Not Assigned(N.Parent) then
    begin
      DragObject:=TPIDrag.Create(dnProject,crFolder,N,False);
      Exit;
    end;
  GetNodeInfo(N.Parent,SPRec);
  // Если это папка
  if TNodeData(N.Data).IsFolder then
    DragObject:=TPIDrag.Create(dnFolder,crFolder,N.Data,False)
  else
  // Если это корпус схемы
  if Not TNodeData(N.Parent.Data).IsFolder and Assigned(N.Parent.Parent) then
    Begin
      With TNodeData(N.Parent.Data) do
        S:=LoadScheme(Project,N.Text,FileName);
      if Not Assigned(S) then Exit;
      try
        C:=S.Corpus[N.Index].CopyTo;
        C.Owner:=nil;
        DragObject:=TPIDrag.Create(dnCorpus,crDevice,C,True);
      finally
        S.Free;
      End;
    End
  else
    Begin
      With TNodeData(N.Data) do
        C:=LoadCorpus(Project,FileName);
      if Not Assigned(C) then Exit;
      try
        C.Name:=N.Text;
        For I:=0 to C.CountContact-1 do C.Contact[I].BusName:='';
        
        CT:=C.CopyTo;
        
        DragObject:=TPIDrag.Create(dnCorpus,crDevice,CT,True);
      finally
        C.Free;
      End;
    End;
end;

procedure TProjectInspector.TreeViewDragOver(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
Var
  N : TTreeNode;
  S : string;
begin
  Accept:=False;
  if Sender<>TreeView then Exit;
  if Not (Source is TDragObjectAuto) then Exit;
  Mouse.X:=X; Mouse.Y:=Y;
  N:=TreeView.GetNodeAt(X,Y);
  if Not Assigned(N) then Exit;
  S:=TDragObjectAuto(Source).GetName;
  if (CompareText(S,dnProject)<>0) and (CompareText(S,dnFolder)<>0) and (CompareText(S,dnCorpus)<>0) then exit; 
  Accept:=TNodeData(N.Data).IsFolder;
  if Not Accept then Accept:=(N.Parent=SRec.Node.Parent);
end;

procedure TProjectInspector.TreeViewDragDrop(Sender, Source: TObject; X,
  Y: Integer);
Var
  N : TTreeNode;
  P : TPoint;
  FM,FS : boolean;
begin
  if Sender<>TreeView then Exit;
  N:=TreeView.GetNodeAt(X,Y);
  if Not Assigned(N) then Exit;
  // Получить информацию о приёмнике
  GetNodeInfo(N,DRec);
  // Можно ли перемещать
  FM:=(Not Assigned(N.Parent) or TNodeData(N.Data).IsFolder) and (SRec.Type_<>itProject);
  // Можно ли измененять порядок
  FS:=(SRec.Type_=DRec.Type_) and (SRec.Type_=itProject);
  if Not FS then FS:=SPRec.Node=N.Parent;
  if Not FM and FS then
    begin
      MDragInsertClick(nil);
      Exit;
    end;
  // Выдать запрос
  if FS or FM then
    Begin
      MDragCopy           .Visible:=FM;
      MDragCopyFromProject.Visible:=FM;
      MDragCopyAll        .Visible:=FM;
      MDragMove           .Visible:=(SPRec.Type_ in [itProject,itFolder]) and FM;
      MDragInsert         .Visible:=FS;
      MDragLink           .Visible:=FM and (SRec.Type_=itCorpus) and (DRec.Type_ in [itProject,itFolder]) and (SRec.Project=DRec.Project);
      P:=ClientToScreen(Point(X,Y));
      PopupMenuDrag.Popup(P.X,P.Y);
    End;
end;

procedure TProjectInspector.MDragInsertClick(Sender: TObject);
var
  PI : TProjectItem;
  SI,DI : integer;
begin
  // Порядок в проектах
  if DRec.Node.Parent=nil then
    Begin
      SI:=SRec.Project.IndexOf;
      DI:=DRec.Project.IndexOf;
      SRec.Project.IndexOf:=DI;
    End
  else
    begin
      PI:=SPRec.Project.GetItem(SPRec.FileName);
      try
        SI:=SRec.Node.Index;
        DI:=DRec.Node.Index;
        if SI<DI then Dec(DI);
        PI.Children.Move(SI,DI);
        PI.Save;
      finally
        PI.Free;
      end;
    end;
  if SI+1<>DI then
    SRec.Node.MoveTo(DRec.Node,naInsert)
  else
    DRec.Node.MoveTo(SRec.Node,naInsert);
end;

procedure TProjectInspector.MDragMoveClick(Sender: TObject);
begin
  // Move project items
  MoveProjectItems(TreeView,SPRec,SRec,DRec);
  Save();
end;

procedure TProjectInspector.MDragCopyClick(Sender: TObject);
begin
  // Copy project items
  CopyProjectItems(TreeView,SPRec,SRec,DRec,ctOne);
  Save();
end;

procedure TProjectInspector.MDragCopyFromProjectClick(Sender: TObject);
begin
  // Copy project items
  CopyProjectItems(TreeView,SPRec,SRec,DRec,ctProject);
  Save();
end;

procedure TProjectInspector.MDragCopyAllClick(Sender: TObject);
begin
  // Copy project items
  CopyProjectItems(TreeView,SPRec,SRec,DRec,ctAll);
  Save();
end;

Function  TProjectInspector.Save : boolean;
Var
  N : TTreeNode;
Begin
  Result:=True;
  N:=TreeView.Items.GetFirstNode;
  While Assigned(N) do
    Begin
      if Not Assigned(N.Parent) then
        if Not TNodeData(N.Data).Project.ReadOnly then
          Result:=Result and TNodeData(N.Data).Project.Save;
      N:=N.GetNext;
    End;
End;

Function  TProjectInspector.HandleEvent(var Message: TMessage) : boolean;
Var
  I : integer;
  P : TProject;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
//    cmReDraw : TreeView.CustomSort(nil,0);
    cmChangeCorpusName :
      With TPointers(Message.WParam) do
        ChangeName(TProject(Item[0]),PString(Item[1])^,PString(Item[2])^,PString(Item[3])^);
    cmSaveDesktop : SaveDesktop(TSectionStrings(Message.WParam));
    cmLoadDesktop : LoadDesktop(TSectionStrings(Message.WParam));
    cmPrepareClose :
      Begin
        For I:=ListProject.Count-1 downto 0 do
          if Not TProject(ListProject[I]).PrepareClose then
            Begin
              Message.Result:=1;
              Result:=True;
            End;
      End;
    cmSaveAll_Project :
      begin
        For I:=ListProject.Count-1 downto 0 do
          begin
            P:=TProject(ListProject[I]);
            if not P.WInterProject then
              if Not P.Save then
                begin
                  Message.Result:=1;
                  Result:=True;
                end;
          end;
      end;
  End;
End;

Function  TProjectInspector.LoadCorpus(Project : TProject; FileName : string) : TCorpus;
Begin
  Result:=nil;
  try
    Result:=TCorpus.CreateFromProject(Project,SetExt(FileName,CorpusExt),nil);
  except
    on E : Exception do
      Begin
        Result.Free; Result:=nil;
        ErrorBox(E.Message,0);
      End;
    else Result.Free; Result:=nil;
  End;
End;

Function  TProjectInspector.LoadScheme(Project : TProject; aName,FileName : string) : TScheme;
Begin
  Result:=nil;
  try
    Result:=TScheme.CreateFromProject(Project,aName,SetExt(FileName,SchemeExt));
    if aName<>'' then Result.Name:=aName;
  except
    on E : Exception do
      Begin
        Result.Free; 
        raise;
      End;
  End;
End;

Function GetNodeChild(N : TTreeNode; FileName : string) : TTreeNode;
Var I : integer;
Begin
  Result:=nil;
  if Not Assigned(N) then Exit;
  For I:=0 to N.Count-1 do
    Begin
      Result:=N.Item[I];
      if TNodeData(Result.Data).FileName=FileName then Exit;
    End;
  Result:=nil;
End;

Procedure TProjectInspector.InsertDevice(
            ParentName,DeviceName,FileName,HelpFile : string;
            SelfProject,Project : TProject;
            aDevice : byte);
Var
  N,NN : TTreeNode;
Begin
  N:=TreeView.Items.GetFirstNode;
  While Assigned(N) do
    Begin
      if (TNodeData(N.Data).Project=SelfProject) and
         (
           ( (ParentName='') and Not Assigned(N.Parent) ) or
           ( (ParentName<>'') and (TNodeData(N.Data).FileName=ParentName) )
         ) then
        Begin
          if Not Assigned(GetNodeChild(N,FileName)) then
            Begin
              NN:=TreeView.Items.AddChildObject(N,DeviceName,
                TNodeData.Create(Project,Project.FileName,FileName,'',aDevice));
              NN.ImageIndex:=OptionsToIndex(aDevice);
              NN.SelectedIndex:=NN.ImageIndex;
            End;
        End;
      N:=N.GetNext;
    End;
End;

Procedure TProjectInspector.DeleteDevice(ParentName,FileName : string; SelfProject,Project : TProject);
Var
  N,NN : TTreeNode;
Begin
  N:=TreeView.Items.GetFirstNode;
  While Assigned(N) do
    Begin
      if (TNodeData(N.Data).Project=SelfProject) and
         (
           ( (ParentName='') and Not Assigned(N.Parent) ) or
           ( (ParentName<>'') and (TNodeData(N.Data).FileName=ParentName) )
         ) then
        Begin
          NN:=GetNodeChild(N,FileName);
          if Assigned(NN) then NN.Delete;
        End;
      N:=N.GetNext;
    End;
End;

Procedure TProjectInspector.ChangeDeviceName(FileName,DeviceName : string; Project : TProject);
Var
  N : TTreeNode;
Begin
  if Project.ReadOnly then
    raise EReadOnly.Create(Project.FileName);
  N:=TreeView.Items.GetFirstNode;
  While Assigned(N) do
    Begin
      if (TNodeData(N.Data).Project=Project) and
         (TNodeData(N.Data).FileName=FileName) then N.Text:=DeviceName;
      N:=N.GetNext;
    End;
End;

procedure TProjectInspector.TreeViewExpanding(Sender: TObject;
  Node: TTreeNode; var AllowExpansion: Boolean);
  Procedure aBuildChildren(N : TTreeNode);
  Var
    PI : TProjectItem;
    PC : TProjectItemConnect;
    I  : integer;
    NN : TTreeNode;
    P  : TProject;
  Begin
    With TNodeData(N.Data) do
      PI:=Project.GetItem(FileName);
    if Not Assigned(PI) then Exit;
    try
      N.DeleteChildren;
      For I:=0 to PI.Count-1 do
        Begin
          PC:=PI[I];                              ///
          if IsEqualProject(PI.Project.FileName,PC.ProjectName) then P:=PI.Project
            else P:=nil;
          NN:=TreeView.Items.AddChildObject(N,PC.Name,
            TNodeData.Create(P,PC.ProjectName,PC.FileName,HelpFile,PC.Options));
          NN.ImageIndex:=OptionsToIndex(PC.Options);
          NN.SelectedIndex:=NN.ImageIndex;
        End;
    finally
      PI.Free;
    End;
  End;
Var
  I : integer;
  P : TProject;
begin
  // Построим для всех невидимых узлов их внутренние
  AllowExpansion:=False;
  For I:=0 to Node.Count-1 do
    Begin
      P:=TNodeData(Node.Item[I].Data).Project; ///
      if Not Assigned(P) then Continue;
      if IsEqualProject(TNodeData(Node.Data).ProjectName,P.FileName) then
        aBuildChildren(Node.Item[I]);
    End;
  AllowExpansion:=True;
//  if ProjectSort then TreeView.CustomSort(nil,0); //?
end;

procedure TProjectInspector.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if (Action<>caFree) or (Action<>caHide) then Exit;
  Save;
end;

Function  TProjectInspector.LoadSchemeByNames(ProjectName,FileName : string) : TScheme;
Begin
  Result:=LoadScheme(GetProject(ProjectName),'',FileName);
End;

{ Параметры проекта }
procedure TProjectInspector.MProjectParametersClick(Sender: TObject);
Var
  N : TTreeNode;
  S : string;
  F : boolean;
  Flags : word;
  Stm   : TNStream;
begin
  N:=TreeView.Selected;
  if Assigned(N) then
    if Assigned(N.Parent) then Exit;
  TProjectParameters.Create_(TNodeData(N.Data).Project,F).Release;
  With TNodeData(N.Data) do
    Begin
      { Информация для перезагрузки }
      Project.Modified:=True;
      S    :=ProjectName;
      Flags:=Project.Flags;
      if Project.Name='' then N.Text:=ProjectName
        else N.Text:=Project.Name;
      if F then
        Begin
          MProjectDeleteClick(Sender);
          Stm:=TNStream.Create(S,fmOpenReadWrite);
          Stm.SeekFromBegin(Length(ProjectRootName));
          Stm.WriteWord(Flags);
          Stm.Free;
          LoadProject(S);
        End;
    End;
end;

Procedure TProjectInspector.RereadChildren(N : TTreeNode; PI : TProjectItem);
Var
  I : integer;
  F : boolean;
  NN : TTreeNode;
Begin
  if Assigned(N.Parent) then
    if Not N.Parent.IsVisible then Exit;
  F:=N.Expanded;
{  N.DeleteChildren;}
  For I:=0 to PI.Count-1 do
    With PI[I] do
      Begin
        if N.Count>I then
          Begin
            if (TNodeData(N.Item[I].Data).ProjectName=ProjectName) and
              (TNodeData(N.Item[I].Data).FileName=FileName) then
              Begin
                if N[I].Text<>Name then N[I].Text:=Name;
                Continue;
              End;
             While N.Count>I do N[N.Count-1].Delete;
          End;
        NN:=TreeView.Items.AddChildObject(N,Name,
          TNodeData.Create(GetProject(ProjectName),ProjectName,FileName,HelpFile,Options));
        NN.ImageIndex:=OptionsToIndex(Options);
        NN.SelectedIndex:=NN.ImageIndex;
      End;
  While N.Count>PI.Count do N[N.Count-1].Delete;
  N.Expanded:=F;
End;

{ Пересчитывание проектов }
Procedure TProjectInspector.RereadDevice(PI : TProjectItem);
Var N : TTreeNode;
Begin
  N:=TreeView.Items.GetFirstNode;
  While Assigned(N) do
    Begin
      if Assigned(N.Parent) then
        With TNodeData(N.Data) do
          if (Project=PI.Project) and (FileName=PI.FileName) then
            RereadChildren(N,PI);
      N:=N.GetNext;
    End;
//  if ProjectSort then TreeView.CustomSort(nil,0); //?
End;

Function TProjectInspector.FindNodeByProject(aProject : TProject) : TTreeNode;
Begin
  Result:=TreeView.Items.GetFirstNode;
  While Assigned(Result) do
    Begin
      if TNodeData(Result.Data).Project=aProject then Exit;
      Result:=Result.GetNextSibling;
    End;
End;

Procedure TProjectInspector.ChangeName(aProject : TProject; aParentName,aFileName : string; NewName : string);
Var
  N : TTreeNode;
  I : integer;
//  F : boolean;
Begin
//  F:=True;
  aFileName:=SetExt(aFileName,PointExt);
  if Length(aParentName)>0 then
    aParentName:=SetExt(aParentName,PointExt);
  N:=FindNodeByProject(aProject);
  While Assigned(N) do
    Begin
      if N.Count>0 then
        With TNodeData(N.Data) do
          if (Project=aProject) and ((FileName=aParentName) or (aParentName='')) then
            Begin
              For I:=0 to N.Count-1 do
                if TNodeData(N.Item[I].Data).FileName=aFileName then
                  N.Item[I].Text:=NewName;
//              TreeViewExpanding(Self,N,F); //////////////
            End;
      N:=N.GetNext;
    End;
//  if ProjectSort then TreeView.CustomSort(nil,0); //?
End;

procedure TProjectInspector.MDeviceAnnotateClick(Sender: TObject);
Var
  N        : TTreeNode;
  Project  : TProject;
  FileName : string;
  PI       : TProjectItem;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  Project :=TNodeData(N.Data).Project;
  FileName:=TNodeData(N.Data).HelpFile;
  FileName:=InputFile(FileName);

  TNodeData(N.Data).HelpFile:=FileName;
  if Assigned(N.Parent) then
    begin
      PI:=Project.GetItem(TNodeData(N.Data).FileName);
      try
        PI.HelpFile:=FileName;
        PI.Save;
      finally
        PI.Free;
      end;
    end
  else
    begin
      Project.HelpFile:=FileName;
      Project.Modified:=True;
    end;
end;

procedure TProjectInspector.TreeViewKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
Var N : TTreeNode;
begin
  if (Key=Byte('P')) and (ssCtrl in Shift) then
    Begin
      N:=TreeView.Selected;
      if Not Assigned(N) then Exit;
      if Assigned(N.Parent) then Exit;
      With TProjectInfoForm.Create_(TNodeData(N.Data).Project) do ShowWindow(Self);
    End{ else
  if (Key=13) and (Shift=[ssShift]) then
    Begin
      MDeviceSchemeClick(Sender);
      Key:=0;
    End};
//  TreeViewClick(Sender);
end;

procedure TProjectInspector.MDeviceRunClick(Sender: TObject);
{$IFNDEF NoModeling}
Var N : TTreeNode;
{$ENDIF}
begin
  {$IFNDEF NoModeling}
  if ViewMode<>vmEdit then
    begin
      MainForm.ModelingRun('','','');
      exit;
    end;
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if Not Assigned(N.Parent) then Exit;
  if Options.ConfirmInternal then
    if TNodeData(N.Data).Options and pifMain = 0 then
      if MyMessageDlg(Ph(phpiThisInternalScheme),mtConfirmation,[mbYes,mbNo],0,Options.Data.ConfirmInternal)=mrNo then exit;
  With TNodeData(N.Data) do
    begin
      MainForm.ModelingRun(ProjectName,SetExt(FileName,SchemeExt),N.Text);
    end;
  {$ENDIF}
end;

procedure TProjectInspector.MDeviceTraceClick(Sender: TObject);
{$IFNDEF NoModeling}
Var N : TTreeNode;
{$ENDIF}
begin
  {$IFNDEF NoModeling}
  if ViewMode<>vmEdit then
    begin
      MainForm.ModelingTrace('','','');
      exit;
    end;
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if Not Assigned(N.Parent) then Exit;
  With TNodeData(N.Data) do
    MainForm.ModelingTrace(ProjectName,SetExt(FileName,SchemeExt),N.Text);
  {$ENDIF}
end;

procedure TProjectInspector.MDeviceCheckClick(Sender: TObject);
{$IFNDEF NoChecking}
Var N : TTreeNode;
{$ENDIF}
begin
  {$IFNDEF NoChecking}
  if ViewMode<>vmEdit then exit;
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if Not Assigned(N.Parent) then Exit;
  With TNodeData(N.Data) do
    MainForm.ModelingCheck(ProjectName,SetExt(FileName,SchemeExt),N.Text);
  {$ENDIF}
end;

Procedure TProjectInspector.SaveDesktop(DSK : TSectionStrings);
Var
  I : integer;
  S : string;
  P : TWProject;
Begin
  DSK.Clear;
  DSK.WriteInteger('Top'   ,Top   );
  DSK.WriteInteger('Left'  ,Left  );
  DSK.WriteInteger('Width' ,Width );
  DSK.WriteInteger('Height',Height);
  DSK.WriteInteger('ClientWidth' ,ClientWidth);
  DSK.WriteInteger('ClientHeight',ClientHeight);
  DSK.WriteInteger('Count' ,ListProject.Count);
  For I:=0 to ListProject.Count-1 do
    begin
      P:=ListProject.Items[I];
      S:=ExtractRelativePath(WorkPath,ExpandFileName(P.FileName));
      if not (P is TProject) then
        S:=S+'?'+P.Name;
      DSK.WriteString('Project'+IntToStr(I),S);
    end;
  DSK.WriteSection(secProjectInspector,nil);
End;

Procedure TProjectInspector.LoadDesktop(DSK : TSectionStrings);
Var
  I,J,K : integer;
  S : string;
Begin
  DSK.ReadSection(secProjectInspector,nil);
  ListProject.FreeAll;
  Top   :=DSK.ReadInteger('Top'   ,MainForm.Height+5);
  Left  :=DSK.ReadInteger('Left'  ,0);
  Width :=DSK.ReadInteger('Width' ,(Screen.Width div 64)*19);
  Height:=DSK.ReadInteger('Height',Screen.Height-(MainForm.Height+5)-20);
  ClientWidth :=DSK.ReadInteger('ClientWidth' ,ClientWidth );
  ClientHeight:=DSK.ReadInteger('ClientHeight',ClientHeight);
  J     :=DSK.ReadInteger('Count' ,0);
  For I:=0 to J-1 do
    begin
      S:=DSK.ReadString('Project'+IntToStr(I),'');
      K:=Pos('?',S);
      if K>0 then
        LoadWProject(SetFilePath(Copy(S,1,K-1),WorkPath),Copy(S,K+1,MaxInt))
      else
        LoadProject(SetFilePath(S,WorkPath));
    end;
End;

Procedure RenameDevice(ProjectName,ParentName,FileName,NewName : string);
Var
  P  : TProject;
  PI : TProjectItem;
  Ps : TPointers;
  Function  aRename(PI : TProjectItem) : boolean;
  Var
    I : integer;
//    PC : TProjectItemConnect;
//    PI_ : TProjectItem;
    F   : boolean;
  Begin
//    Result:=True;
    F:=False;
    For I:=0 to PI.Count-1 do
      Begin
{       PC:=PI.Connect[I];
        if PC.IsFolder then
          Begin
            PI_:=PI.Item[I];
            try
              if aRename(PI_) then Exit;
            finally
              PI_.Free;
            End;
          End else}
        if PI.Connect[I].FileName=FileName then
          begin
            PI.Connect[I].Name:=NewName;
            F:=True;
          end;
      End;
    if F then PI.Save;
    Result:=False;
  End;
Begin
  P:=GetProject(ProjectName);
  if Not Assigned(P) then
    raise Exception.CreateFMT(Ph(phmfProjectNotInclude),[ExtractFileName(ProjectName)]);
  if Length(ParentName)=0 then PI:=P.GetItem(ProjectRootName)
    else PI:=P.GetItem(SetExt(ParentName,PointExt));
  if Not Assigned(PI) then Abort; //raise EReadError.Create(ExtractFileName(ProjectName));
  FileName:=SetExt(FileName,PointExt);
  try
    aRename(PI);
  finally
    PI.Free;
  End;
  { Сообщение об измене }
//  if ParentName='' then ParentName:=P.FileName;
  Ps:=TPointers.Create(
    NewPtrItem(Longint(P),
    NewPtrItem(Longint(@ParentName),
    NewPtrItem(Longint(@FileName),
    NewPtrItem(Longint(@NewName),nil)))));
  try
    SendAppMessage(cmChangeCorpusName,Longint(Ps));
  finally
    Ps.Free;
  End;
End;

procedure TProjectInspector.MFolderDeleteClick(Sender: TObject);
Var
  N : TTreeNode;
  S : string;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if MyMessageDlg(Ph(phIsSureDelete),mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
  { Если это не то устройство }
  if TNodeData(N.Data).Project.ReadOnly then
    raise EReadOnly.Create(TNodeData(N.Data).ProjectName);
  if Assigned(N.Parent.Parent) then S:=TNodeData(N.Parent.Data).FileName
    else S:='';
  With TNodeData(N.Data) do
    Project.DeleteChildByName(S,FileName,Project);
  TreeView.Items.Delete(N);
end;

procedure TProjectInspector.MFolderNewFolderClick(Sender: TObject);
Var
  S,PN : string;
  N : TTreeNode;
begin
  { Если это не имя проекта - выход }
  With TreeView.Selected do
    Begin
      if TNodeData(Data).Project.ReadOnly then
        raise EReadOnly.Create(TNodeData(Data).ProjectName);
      S:=Ph(phpiFolder);
      if Not InputQuery(S,S,S) then Exit;
      N:=TreeView.Selected.Parent;
      if Not Assigned(N) then PN:=''
        else if Not Assigned(N.Parent) then PN:=''
          else PN:=TNodeData(Parent.Data).FileName;
      TNodeData(Data).Project.NewFolder(PN,S,TreeView.Selected.Index);
    End;
end;

procedure TProjectInspector.MFolderNewSubFolderClick(Sender: TObject);
Var S : string;
begin
  { Если это не имя проекта - выход }
  With TreeView.Selected do
    Begin
      S:=Ph(phpiFolder);
      if Not InputQuery(S,S,S) then Exit;
      TNodeData(Data).Project.NewFolder(TNodeData(Data).FileName,S,0);
      Expanded:=True;
    End;
end;

procedure TProjectInspector.MFolderNewDeviceClick(Sender: TObject);
Var S : string;
begin
  { Если это не имя проекта - выход }
  With TreeView.Selected do
    Begin
      if TNodeData(Data).Project.ReadOnly then
        raise EReadOnly.Create(TNodeData(Data).ProjectName);
      S:=Ph(phNewDeviceName);
      if Not InputQuery(Ph(phpiInputNewDeviceName),Ph(phpiName),S) then Exit;
      if TNodeData(Data).Project.NewDevice(TNodeData(Data).FileName,S)='' then Exit;
      Expanded:=True;
    End;
end;

Procedure TProjectInspector.Clear;
Begin
  ClearProjects;
  TreeView.Items.Clear;
End;

Function  TProjectInspector.ProjectList : TStringList;
Var N : TTreeNode;
Begin
  Result:=TStringList.Create;
  try
    N:=TreeView.Items.GetFirstNode;
    While Assigned(N) do
      Begin
        Result.Add(N.Text);
        N:=N.GetNextSibling;
      End;
  except
    Result.Free; raise;
  End;
End;

Procedure TProjectInspector.RemoveProject(I : integer);
Var N : TTreeNode;
Begin
  { Удаление проекта }
  N:=TreeView.Items.GetFirstNode;
  While I>0 do
    Begin
      if Not Assigned(N) then Exit;
      N:=N.GetNextSibling;
      Dec(I);
    End;
  TNodeData(N.Data).Project.PrepareClose;
End;

function TProjectInspector.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  if Not CtrlState then StartHelp(Self);
  Result:=True;
end;                           

procedure TProjectInspector.MDeviceBuildVHDLClick(Sender: TObject);
{$IFNDEF NoVHDL}
Var
  N : TTreeNode;
  P : TProject;
  S : string;
{$ENDIF}
begin
  {$IFNDEF NoVHDL}
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if Not Assigned(N.Parent) then Exit;
  if Assigned(N.Parent.Parent) then
    Begin
      S:=TNodeData(N.Parent.Data).FileName;
      P:=TNodeData(N.Parent.Data).Project;
    End
  else
    Begin
      S:='';
      P:=TNodeData(N.Data).Project;
    End;
  TVHDLBuilderForm.Create_(P.FileName,S,TNodeData(N.Data).FileName,N.Text).Release;
  Application.ProcessMessages;
//  if not MessageWindow.Empty then MessageWindow.Show;
  {$ENDIF}
end;

procedure TProjectInspector.MProjectRenameClick(Sender: TObject);
begin
  TRenameProjectForm.Create_(TNodeData(TreeView.Selected.Data).FileName).Release;
  TreeView.Selected.Text := TNodeData(TreeView.Selected.Data).Project.Caption;
end;

procedure TProjectInspector.TreeViewDblClick(Sender: TObject);
var N : TTreeNode;
begin
  N:=TreeView.Selected;
  if N=nil then Exit;
  if N.Parent=nil then
    begin
      if TObject(TNodeData(N.Data).Project) is TProject then
        MProjectParametersClick(Sender)
      else if ViewMode = vmEdit then
        MWProjectOpenClick(Sender);
    end
  else
    MDeviceSchemeClick(Sender);
end;

procedure TProjectInspector.MFolderRenameClick(Sender: TObject);
Var N : TTreeNode;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  N.EditText;
end;

procedure TProjectInspector.PopupMenuProjectPopup(Sender: TObject);
begin
  if Not Assigned(TreeView.Selected) then Abort;
  MProjectParameters.Enabled:=(ViewMode in [vmEdit]);
//  MProjectRename    .Enabled:=(ViewMode in [vmEdit]);
// !!! запрещено переименование проектов
  MProjectRename    .Enabled := False;
  MProjectDelete    .Enabled:=(ViewMode in [vmEdit]);
end;

procedure TProjectInspector.PopupMenuFolderPopup(Sender: TObject);
begin
  if Not Assigned(TreeView.Selected) then Abort;
  MFolderRename.Enabled:=(ViewMode in [vmEdit]);
  MFolderDelete.Enabled:=(ViewMode in [vmEdit]);
end;

procedure TProjectInspector.PopupMenuDevicePopup(Sender: TObject);
Var N : TTreeNode;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Abort;
  MDeviceRename.Enabled:=(ViewMode in [vmEdit]);
  MDeviceDelete.Enabled:=True;
  if Assigned(N.Parent.Parent) then
    MDeviceDelete.Enabled:=TNodeData(N.Parent.Data).IsFolder;
  if Not (ViewMode in [vmEdit]) then MDeviceDelete.Enabled:=False;
  MDeviceBuildVHDL.Enabled:=(ViewMode in [vmEdit]);
{  MDeviceRun   .Enabled:=(ViewMode in [vmEdit]);
  MDeviceTrace .Enabled:=(ViewMode in [vmEdit]);}
  MDeviceCheck .Enabled:=(ViewMode in [vmEdit]);

  MDeviceMainDevice.Checked:=TNodeData(N.Data).Options and pifMain<>0;
end;

procedure TProjectInspector.MProjectHelpClick(Sender: TObject);
var
  F : boolean;
  N : TTreeNode;
  D : TNodeData;
  S,SS : string;
begin
  N:=TreeView.Selected;
  if N=nil then Exit;
  F:=False; SS:='';
  While Assigned(N) do
    begin
      D:=Pointer(N.Data);
      if Not Assigned(D.Project) then Exit;
      if D.HelpFile<>'' then S:=D.Project.FullHelpFileName(D.HelpFile,F);
      if F then Break;
      if Assigned(N.Parent) then
        begin
          S:=D.Project.FullHelpFileName(ChangeFileExt(D.FileName,'.rtf'),F);
          if F then Break;
        end;
      N:=N.Parent;
    end;
  if not F then
    begin
      D:=Pointer(TreeView.Selected.Data);
      s := D.Project.HelpFile;
      if s = '' then
        S:=D.Project.FullHelpFileName('',F)
      else
        f := True;
    end;
  if F then
    begin
      if N<>TreeView.Selected then
        begin
          SS:=ExtractFileExt(S);
          if (CompareText(SS,'.htm')=0) or (CompareText(SS,'.html')=0) then
            S:=S+'#'+TreeView.Selected.Text;
        end;
      StartHelp(S);
    end;
end;

procedure TProjectInspector.ButtonAddProjectClick(Sender: TObject);
var
  FileNames, FileName : string;

  procedure AddFile(FileName : string);
  var
    s : string;
  begin
    if not ExistFile(FileName) then
      begin
        if MessageDlg(Format(Ph(phmfFileNotFoundAdd),[FileName]),Dialogs.mtWarning,
          mbYesNoCancel,0) <> mrYes then Exit;
        CreateProject(FileName);
      end;
    if GetAnyProject(FileName)<>nil then
      begin
        if MyMessageDlg(Format(Ph(phProjectWasLinkedExchange),[ExtractFileName(FileName)]),mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
        FreeProject(FileName);
      end;
    LoadProject(FileName);
  end;

  procedure AddFolder(FolderName : string);
  var
    SR : TSearchRec;
    Stm : TStream;
    s : string;
  begin
    if FindFirst(FolderName + '\*.*', faAnyFile, SR) = 0 then
      try
        repeat
          if SR.Attr and faDirectory <> 0then
            AddFolder(FolderName+'\'+SR.Name)
          else
            try
              Stm := TFileStream.Create(FolderName+'\'+SR.Name, fmOpenRead);
              try
                SetLength(s, Length(ProjectSignature));
                Stm.Read(s[1], Length(s));
              finally
                Stm.Free;
              end;
              if S = ProjectSignature then AddFile(FolderName+'\'+SR.Name);
            except
            end;
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
  end;

  procedure AddUrl(FileName : string);
  var
    Strs : TINIFile;
  begin
    Strs := TIniFile.Create(FileName);
    try
      FileName := SetRelativePath(ExtractFileDir(FileName), Strs.ReadString('HLCCAD', 'Project', ''));
    finally
      Strs.Free;
    end;
    if FileName = '' then exit;
    AddFile(FileName);
  end;

begin
  if ChooseFile(Ph(phmfAddProject), Ph(phProjectFileExtension), ProjectExt, FileNames, True, True) then
    repeat
      FileName := CutFirstSubStrExt(FileNames, [#10,#13]);
      if FileName = '' then exit;
      if CompareText(ExtractFileExt(FileName), '.urd') = 0 then
        AddUrl(FileName)
      else
        AddFile(FileName);
    until False;
end;

procedure TProjectInspector.ButtonRemoveProjectClick(Sender: TObject);
Var I : integer;
begin
  With TSelectLineForm.Create_(Ph(phmfRemoveProject),
    ProjectInspector.ProjectList,True, False) do
    try
      I:=LastSelected;
      While I<>-1 do
        Begin
          ProjectInspector.RemoveProject(I);
          I:=NextSelected;
        End;
    finally
      Release;
    End;
end;

procedure TProjectInspector.MDeviceMainDeviceClick(Sender: TObject);
var
  N : TTreeNode;
  D : TNodeData;
  PI  : TProjectItem;
  PC  : TProjectItemConnect;
begin
  N:=TreeView.Selected;
  if Not Assigned(N) then Exit;
  if Not Assigned(N.Parent) then Exit;
  D:=Pointer(N.Data);
  if Not Assigned(D.Project) then Exit;
  D.Options:=D.Options xor pifMain;
  if D.Options and pifMain <> 0 then
    N.ImageIndex:=piiMainDevice
  else
    N.ImageIndex:=piiDevice;

  PI:=GetProjectItem(N);
  if PI<>nil then
    try
      PC:=PI.ChildByName(D.FileName,D.Project);
      if PC<>nil then
        begin
          PC.Options:=D.Options;
          PI.Save;
        end;
    finally
      PI.Free;
    end;
  N.SelectedIndex:=N.ImageIndex;
//  TreeView.Update;
end;

procedure TProjectInspector.TreeViewChange(Sender: TObject;
  Node: TTreeNode);
Const
  NN : TTreeNode = nil;
Var
  P : TProject;
  N : TTreeNode;
//  S : string;
  Function aCheckNew : boolean;
  begin
    Result:=N<>NN;
    NN:=N;
  end;
begin
  TreeView.PopupMenu:=nil;
  N:=Node;
  try
    if Assigned(N) then
      begin
        if Assigned(N.Parent) then
          begin
            if TNodeData(N.Data).IsFolder then TreeView.PopupMenu:=PopupMenuFolder
              else TreeView.PopupMenu:=PopupMenuDevice;
            P:=TNodeData(N.Data).Project;
            if Not Assigned(P) then Exit;
          end
        else
          begin
            if TObject(TNodeData(N.Data).Project) is TProject then
              TreeView.PopupMenu:=PopupMenuProject
            else
              TreeView.PopupMenu:=PopupWProject;
          end;
      end;
  finally
  end;
end;

procedure TProjectInspector.TreeViewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var P : pointer;
begin
  P:=TreeView.GetNodeAt(X,Y);
  if P<>nil then TreeView.Selected:=P;
end;

procedure TProjectInspector.MDragLinkClick(Sender: TObject);
var
  PI,PI2 : TProjectItem;
  N      : TTreeNode;
  ND     : TNodeData;
  DI     : integer;
begin
  if DRec.Type_=itProject then
    begin DI:=DRec.Node.Count; N:=DRec.Node; end
  else
    begin DI:=DRec.Node.Index; N:=DRec.Node.Parent; end;
  PI2:=DRec.Project.GetItem(DRec.FileName);
  try
    PI:=SRec.Project.GetItem(SRec.FileName);
    try
      ND:=TNodeData(SRec.Node.Data);
      PI2.InsertChild(DI,SRec.Node.Text,PI);
      N:=TreeView.Items.AddChildObject(N,SRec.Node.Text,ND.CopyTo);
      N.ImageIndex:=OptionsToIndex(ND.Options);
      N.SelectedIndex:=N.ImageIndex;
      N.MoveTo(DRec.Node,naAddChild);
      RereadChildren(N,PI);
    finally
      PI.Free;
    end;
    PI2.Save;
  finally
    PI2.Free;
  end;
end;

procedure TProjectInspector.TreeViewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
begin
  Mouse.X:=X; Mouse.Y:=Y;
end;

procedure TProjectInspector.ButtonAddWProjectClick(Sender: TObject);
{$IFDEF WithWInter}
var FileName : string;
{$ENDIF}
begin
  {$IFDEF WithWInter}
  if ChooseFile(Ph(phmfAddProject),Ph(phWProjectExtension),'wid',FileName,True) then
    begin
      if Not ExistFile(FileName) then
        begin
          if MessageDlg(Format(Ph(phmfFileNotFoundAdd),[FileName]),Dialogs.mtWarning,
            mbYesNoCancel,0)<>mrYes then Exit;
        end;
      if GetAnyProject(FileName)<>nil then
        begin
          if MyMessageDlg(Format(Ph(phProjectWasLinkedExchange),[ExtractFileName(FileName)]),mtConfirmation,[mbYes,mbNo],0)<>mrYes then Exit;
          CloseProject(FileName);
        end;
      LoadWProject(FileName,ChangeFileExt(ExtractFileName(FileName),''));
    end;
  {$ENDIF}
end;

procedure TProjectInspector.MWProjectHelpClick(Sender: TObject);
var
  S : string;
  F : boolean;
begin
  With TNodeData(TreeView.Selected.Data) do
    begin
      if HelpFile<>'' then S:=HelpFile
        else S:=uHelp.FullHelpFileName(ExtractFilePath(FileName),'',MainForm.LNGName,F);
    end;
  if F then
    StartHelp(S);
end;

procedure TProjectInspector.MWProjectOpenClick(Sender: TObject);
begin
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  OpenWProject(TWProject(TNodeData(TreeView.Selected.Data).Project),'','');
  {$ENDIF}
  {$ENDIF}
end;

procedure TProjectInspector.PanelEditorsResize(Sender: TObject);
begin
  ITreeView.EditorBounds:=Rect(0,0,PanelEditors.ClientWidth-1,PanelEditors.ClientHeight);
  ITreeView.Invalidate;
end;

procedure TProjectInspector.PopupWProjectPopup(Sender: TObject);
begin
  if Not Assigned(TreeView.Selected) then Abort;
  MWProjectOpen.Enabled:=(ViewMode in [vmEdit]);
end;

procedure TProjectInspector.btnAddProjectsClick(Sender: TObject);
var
  i : integer;
  Files, Files2 : TStringList;
  pdlg : IProgressDialog;
begin
  TToolButton(Sender).Enabled := False;
  try
    pdlg := CreateComObject(CLSID_ProgressDialog) as IProgressDialog;
    if pdlg <> nil then
      begin
        pdlg.SetTitle(Ph(phSearch_));
        pdlg.StartProgressDialog(0, nil, PROGDLG_NORMAL or PROGDLG_MODAL or PROGDLG_AUTOTIME or {PROGDLG_NOPROGRESSBAR or }PROGDLG_NOMINIMIZE, nil);
        pdlg.SetAnimation(HInstance, 101);
      end;
    try
      Files := FindFiles('.prd;.prj;.urd;', ProgramPath+'Projects\', True, True, pdlg, True);
      if MainForm.DskName <> '' then
        Files2 := FindFiles('.prd;.prj;.urd;', ExtractFilePath(MainForm.DskName), True, True, pdlg, True);
    finally
      if pdlg <> nil then
        begin pdlg.StopProgressDialog; pdlg := nil; end;
    end;
    if (Files = nil) and (Files2 = nil) then exit;
    try
      if Files = nil then
        begin Files := Files2; Files2 := nil; end
      else
        begin
          Files.AddStrings(Files2); FreeAndNil(Files2);
          Files.Text := Files.Text; 
        end;

      if not SelectStrings('Select project', Files, True, True, True) then exit;
      for i := 0 to Files.Count-1 do
        if Files.Objects[i] <> nil then
          LoadProject(Files[i]);
    finally
      Files.Free;
      Files2.Free;
    end;
  finally
    TToolButton(Sender).Enabled := True;
  end;
end;

end.
