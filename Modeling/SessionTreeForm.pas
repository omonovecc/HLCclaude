unit SessionTreeForm;

interface

uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, ComCtrls, ExtCtrls, USystem, SystemPlus, UScheme,
  Menus, UCorpus, UValueViewPage, UValueViewer,
  Constants, UConsts, WinterSupport, MemoryExt,
  UDebug, DragDrop, IntTypesExt, 
  ContactModel, CorpusModel, SchemeModel, 
  HTMLBrowserForm, Resources, USections, StdCtrls;

type
  TSessionTree = class(TForm)
    Panel1: TPanel;
    TreeView1: TTreeView;
    SessionTreePopupMenu: TPopupMenu;
    MenuScheme: TMenuItem;
    MenuOntop: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    MenuCollapseAll: TMenuItem;
    MenuExpandAll: TMenuItem;
    MenuHistory: TMenuItem;
    MenuDiagrams: TMenuItem;
    MenuFreshStatistics: TMenuItem;
    MenuShowforms: TMenuItem;
    MenuTraced: TMenuItem;
    Splitter: TSplitter;
    Optioins1: TMenuItem;
    MenuSchemeCorpusStat: TMenuItem;
    MenuModelCorpusStat: TMenuItem;
    MenuSchemeStat: TMenuItem;
    N3: TMenuItem;
    ShowCallStat: TMenuItem;
    ShowTimeStat: TMenuItem;
    N4: TMenuItem;
    Autoupdatestatistic1: TMenuItem;
    UpdateTimer: TTimer;
    procedure MenuSchemeClick(Sender: TObject);
    procedure MenuMemoryClick(Sender: TObject);
    procedure SessionTreePopupMenuPopup(Sender: TObject);
    procedure TreeView1MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormCreate(Sender: TObject);
    procedure MenuOntopClick(Sender: TObject);
    procedure MenuCollapseAllClick(Sender: TObject);
    procedure MenuExpandAllClick(Sender: TObject);
    procedure TreeView1StartDrag(Sender: TObject;
      var DragObject: TDragObject);
    procedure MenuHistoryClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure MenuDiagramsClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure MenuFreshStatisticsClick(Sender: TObject);
    procedure MenuShowformsClick(Sender: TObject);
    procedure MenuTracedClick(Sender: TObject);
    procedure MenuSchemeCorpusStatClick(Sender: TObject);
    procedure Autoupdatestatistic1Click(Sender: TObject);
    procedure UpdateTimerTimer(Sender: TObject);
  private
    { Private declarations }
    function GetTopScheme: TSchemeModel;
    procedure SetStatistics(Sender: TObject);
    Function  HandleEvent(var Message: TMessage) : boolean;
  public
    { Public declarations }
    procedure CloseSession;
    procedure OpenSession;
{ Сохранение дерева вместе с обьектами TSchemeModel }
    procedure StoreTree(S : TSaver);
    procedure LoadTree(S : TLoader);
{ Вставить в дерево схему }
    function  AddScheme(Title : string; S : TSchemeModel; ANode : TTreeNode):TTreeNode;
    function  AddCorpus(Title : string; C : TCorpusModel; ANode : TTreeNode):TTreeNode;
    function  AddContact(Title : string; C : TContactModel; ANode : TTreeNode):TTreeNode;
    function  AddMemory(Title : string; C : TMemory; ANode : TTreeNode):TTreeNode;
    property  TopScheme: TSchemeModel read GetTopScheme;
    function  FindContactByPath(Path : TList) : TContactModel;

    Procedure LoadPhrase;
    Procedure LoadDesktop(DSK : TSectionStrings);
    Procedure SaveDesktop(DSK : TSectionStrings);
  end;

var
  SessionTree: TSessionTree;
{$IFDEF Debug} OnReset: boolean; {$ENDIF}  

implementation

{$R *.DFM}
Uses
  ModelingSession, UProjectInspector, UProject, UDrag,
  UMain, UCMConsts, EnvOptionsForm,
  PerformanceBase,
  UCPU, WinterSupport2,
  UDesktop, UCPUDesigner,
  ULanguage, Phrase;

Const
  secSessionTree = 'TreeWindow';

Procedure TSessionTree.LoadDesktop(DSK : TSectionStrings);
Var
  I : integer;
  S : string;
  {$IFNDEF NoValue}
  P : TMemory;
  {$ENDIF}
  {$IFDEF WithWinter}
  CM : TCorpusModel;
  CL : TDLLLinker;
  {$ENDIF}
  Procedure aRead;
  Var
    P : TBaseModel;
    I,J : integer;
    S   : string;
    IGC : IGeneralControl;
  Begin
    J:=DSK.ReadInteger('CContact',0);
    For I:=1 to J do
      Begin
        P:=Session.Model.FindContactByPathString(
          DSK.ReadString('Contact'+IntToStr(I)+'_ptr',''));
        if Assigned(P) then
          P.ModelingStates.MagicText:=
            DSK.ReadString('Contact'+IntToStr(I),'');
      End;
    J:=DSK.ReadInteger('CCorpus',0);
    For I:=1 to J do
      Begin
        P:=Session.Model.FindCorpusByPathString(
          DSK.ReadString('Corpus'+IntToStr(I)+'_ptr',''));
        if Assigned(P) then
          begin
            P.ModelingStates.MagicText:=
              DSK.ReadString('Corpus'+IntToStr(I),'');
            if P is TDLLLinker then
              begin
                IGC:=TDLLLinker(P).ModelGeneralControl;
                if Assigned(IGC) then
                  try
                    P.ModelingStates.ReadSection('ModelDesktop',nil);
                    S:=P.Modelingstates.Text;
                    if S<>'' then IGC._LoadDesktop(PChar(S));
                  finally
                    IGC:=nil;
                  end;
              end;
          end;
      End;
    J:=DSK.ReadInteger('CScheme',0);
    For I:=1 to J do
      Begin
        P:=Session.Model.FindSchemeByPathString(
          DSK.ReadString('Scheme'+IntToStr(I)+'_ptr',''));
        if Assigned(P) then
          P.ModelingStates.MagicText:=
            DSK.ReadString('Scheme'+IntToStr(I),'');
      End;
  End;
Begin
  DSK.ReadSection(secSessionTree,nil);
  FormLoadDesktop(Self, dsk);
  SendToBack;

  {$IFNDEF NoValue}
  P:=ValueReadDesktop(DSK,'PC');
  if Assigned(P) then ValueAsPC:=P;
  P:=ValueReadDesktop(DSK,'SP');
  if Assigned(P) then ValueAsSP:=P;
  {$ENDIF}
  try aRead; except End;
  I:=1;
  Repeat
    DSK.ReadSection('Window'+IntToStr(I),nil);
    S:=DSK.ReadString('Type','');
    if S='' then Break;
//    CloseModelingWindows;
{$IFNDEF NewWInter}
    if S='WinterMemoryWindow' then
      Begin
        {$IFDEF WithWinter}
        CM:=Session.Model.FindCorpusByPathString(DSK.ReadString('Corpus',''));
        if CM is TDLLLinker then CL:=Pointer(CM) else CL:=nil;
        if Assigned(CM) then
          Case TMemoryInfoType(DSK.ReadInteger('MemoryInfoType',0)) of
            {$IFNDEF NoMemory}
            mtMem   : WISupport.OpenWinterMemoryWindow(DSK,I,CL,DSK.ReadInteger('Index',-1),8);
            {$ENDIF}
            {$IFNDEF NoDisAsm}
            mtAsm   : WISupport.OpenWinterDebugWindow(DSK,I,CL,DSK.ReadInteger('Index',-1));
            {$ENDIF}
            {$IFNDEF NoSourceAsm}
            mtSrc   : WISupport.OpenWinterSrcWindow(DSK,I,CL,DSK.ReadInteger('Index',-1));
            {$ENDIF}
            {$IFNDEF NoStack}
            mtStack : WISupport.OpenWinterStackWindow(DSK,I,CL,DSK.ReadInteger('Index',-1));
            {$ENDIF}
            {$IFNDEF NoVariable}
            mtVars : WISupport.OpenWinterVariablesWindow(DSK,I,CL,DSK.ReadInteger('Index',-1));
            {$ENDIF}
          End;
        {$ENDIF}
      End else
    if S='WinterValuesWindow' then
      Begin
        {$IFDEF WithWinter}
        {$IFNDEF NoValue}
        CM:=Session.Model.FindCorpusByPathString(DSK.ReadString('Corpus',''));
        if CM is TDLLLinker then CL:=Pointer(CM) else CL:=nil;
        if Assigned(CM) then
          if DSK.ReadBoolean('RegBit',True) then
            WISupport.OpenWinterValuesWindow(DSK,I,CL)
          else
            WISupport.OpenWinterBitsWindow(DSK,I,CL);
        {$ENDIF}
        {$ENDIF}
      End else
{$ENDIF}      
    if S='DebugWindow' then
      With OpenDebugWindow(nil) do
        try LoadDesktop(DSK);
        except Release;
        End
      else
    {$IFDEF WithWInter}
    {$IFDEF NewWInter}
    if S='CPUDesigner' then
      begin
        if FormCPUDesigner=nil then ShowCPUDesigner;
        if FormCPUDesigner<>nil then
          begin
            FormCPUDesigner.LoadDesktop(DSK);
          end;
       end else
    {$ENDIF}
    {$ENDIF}
    if S='ValueViewer' then
      With CreateValueViewerForm do
        try LoadDesktop(DSK);
        except Release;
        End;
    Inc(I);
  Until False;
End;

Procedure TSessionTree.SaveDesktop(DSK : TSectionStrings);
  Procedure aWrite;
  Var
    N : TTreeNode;
    P : TBaseModel;
    PO : TObject;
    CContact,CCorpus,CScheme,I : integer;
    S : string;
    IGC : IGeneralControl;
  Begin
    CContact:=0; CCorpus:=0; CScheme:=0;
    N:=TreeView1.TopItem;
    While N<>nil do
      Begin
        P:=N.Data; PO:=P;
        if Assigned(P) and (PO is TBaseModel) then
          if P.AssignStates or (P is TDLLLinker) then
            Begin
              if P is TDLLLinker then
                begin
                  I:=0;
                  IGC:=TDLLLinker(P).ModelGeneralControl;
                  if Assigned(IGC) then
                    try
                      S:=IGC._SaveDesktop;
                      if S<>'' then
                        begin
                          P.ModelingStates.Clear;
                          P.ModelingStates.Text:=S;
                          P.ModelingStates.WriteSection('ModelDesktop',nil);
                          Inc(CCorpus);
                          I:=CCorpus; S:='Corpus';
                        end;
                    finally
                      IGC:=nil;
                    end;
                end else
              if P is TCorpusModel then
                Begin
                  Inc(CCorpus);
                  I:=CCorpus; S:='Corpus';
                End else
              if P is TContactModel then
                Begin
                  Inc(CContact);
                  I:=CContact; S:='Contact';
                End else
              if P is TSchemeModel then
                Begin
                  Inc(CScheme);
                  I:=CScheme; S:='Scheme';
                End else I:=0;
              if I>0 then
                Begin
                  DSK.WriteString(S+IntToStr(I),P.ModelingStates.MagicText);
                  DSK.WriteString(S+IntToStr(I)+'_ptr',P.GetPathAsString);
                End;
            End;
        N:=N.GetNext;
      End;
    DSK.WriteInteger('CCorpus' ,CCorpus);
    DSK.WriteInteger('CContact',CContact);
    DSK.WriteInteger('CScheme' ,CScheme);
  End;
Begin
  DSK.Clear;
  FormSaveDesktop(Self, dsk);

  {$IFNDEF NoValue}
  ValueSaveDesktop(ValueAsPC,DSK,'PC');
  ValueSaveDesktop(ValueAsSP,DSK,'SP');
  {$ENDIF}
  // Write all parameters
  aWrite;

  DSK.WriteSection(secSessionTree,nil);
End;

Function  TSessionTree.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmLoadModelingDesktop : LoadDesktop(Pointer(Message.WParam));
    cmSaveModelingDesktop : SaveDesktop(Pointer(Message.WParam));
    cmCloseModelingWindows: if Visible then Hide;
  End;
End;

procedure TSessionTree.CloseSession;
Var
  N : TTreeNodes;
begin
  N:=TreeView1.Items;
  N.Clear;
  Hide;
end;

procedure TSessionTree.OpenSession;
Var
  N : TTreeNodes;
begin
  N:=TreeView1.Items;
  N.Clear;
  ShowWindow(Self);
end;

procedure TSessionTree.StoreTree(S : TSaver);
var
  NS : TTreeNodes;
  N  : TTreeNode;
begin
  TreeView1.SaveToStream(S.Stream);
  NS:=TreeView1.Items;
  N:=NS.GetFirstNode;
  while Assigned(N) do
    begin
//      TSchemeModel(N.Data).Store(S);
      N:=N.GetNext;
    end;
end;

procedure TSessionTree.LoadTree(S : TLoader);
var
  NS : TTreeNodes;
  N  : TTreeNode;
begin
  TreeView1.LoadFromStream(S.Stream);
  NS:=TreeView1.Items;
  N:=NS.GetFirstNode;
  while Assigned(N) do
    begin
//      N.Data:=TSchemeModel.CrtLoad(S);
      N:=N.GetNext;
    end;
end;

{ Вставить в дерево схему }
function TSessionTree.AddScheme(Title : string; S : TSchemeModel; ANode : TTreeNode):TTreeNode;
Var
  N : TTreeNodes;
begin
  N:=TreeView1.Items;
  AddScheme:=N.AddChildObject(ANode,Title,S);
end;

{ Вставить в дерево корпус }
function TSessionTree.AddCorpus(Title : string; C : TCorpusModel; ANode : TTreeNode):TTreeNode;
Var
  N : TTreeNodes;
begin
  N:=TreeView1.Items;
  AddCorpus:=N.AddChildObject(ANode,Title,C);
end;

function  TSessionTree.AddContact(Title : string; C : TContactModel; ANode : TTreeNode):TTreeNode;
Var
  N : TTreeNodes;
begin
  N:=TreeView1.Items;
  Result:=N.AddChildObject(ANode,Title,C);
end;

function  TSessionTree.AddMemory(Title : string; C : TMemory; ANode : TTreeNode):TTreeNode;
Var
  N : TTreeNodes;
begin
  N:=TreeView1.Items;
  Result:=N.AddChildObject(ANode,Title,C);
end;

procedure TSessionTree.MenuSchemeClick(Sender: TObject);
Var
  T : TObject;
  P : pointer;
  TS : TSchemeModel;
begin
  if not Assigned(TreeView1.Selected) then exit;
  p:=TreeView1.Selected.Data;
  if assigned(p) then t:=TObject(P) else exit;
  if Assigned(T) then
    if T is TSchemeModel then
      begin
        TS:=T as TSchemeModel;
        ShowWindow(OpenDebugWindow(TS));
      end;
end;

procedure TSessionTree.MenuMemoryClick(Sender: TObject);
{$IFNDEF NoMemory}
Var
  C : TCorpusModel;
  V : TMemoryViewer;
{$ENDIF}
begin
  {$IFNDEF NoMemory}
  C:=TreeView1.Selected.Data;
  if Not Assigned(C) then Exit;
  if TMenuItem(Sender).Count>0 then Exit;

  {$IFDEF WithWInter}
  if Options.EnableWinterWindows then
    {$IFNDEF NewWInter}
    WISupport.OpenWinterMemoryWindow(nil,0,Pointer(C),TMenuItem(Sender).Tag,8)
    {$ELSE}
//    WIDesktop.OpenMemory(
    {$ENDIF}
  else
  {$ENDIF}
    Begin
      V:=CreateMemoryViewer(vtMemory);
      V.SetMemory(pointer(C),TMenuItem(Sender).Tag);
//      V.LoadDesktop(C.ModelingStates,True);
    End;
  {$ENDIF}
end;

procedure TSessionTree.SessionTreePopupMenuPopup(Sender: TObject);
Var
  T : TObject;
  P : pointer;
begin
  MenuScheme.Visible:=false;
  MenuHistory.Visible:=false;
  MenuShowforms.Visible:=false;
  if not Assigned(TreeView1.Selected) then exit;

  p:=TreeView1.Selected.Data;
  if assigned(p) then t:=TObject(P) else exit;

  MenuTraced.Checked:=False;
  if T is TBaseModel then
    if TBaseModel(t).Traced then MenuTraced.Checked:=True;
  MenuScheme.Visible:=T is TSchemeModel;
  MenuHistory.Visible:=T is TContactModel;
  if T is TCorpusModel then
    MenuShowforms.Visible:=TCorpusModel(T).Principical;

  MenuDiagrams.Visible:=MenuHistory.Visible;
end;

procedure TSessionTree.TreeView1MouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  N : TTreeNode;
begin
  if Button=mbRight then
    begin
      N:=TreeView1.GetNodeAt(X,Y);
      if Assigned(N) then TreeView1.Selected:=N;
    end;
end;

procedure TSessionTree.FormCreate(Sender: TObject);
begin
  {$IFDEF Debug} RegObj(Self); OnReset:=false; {$ENDIF}
  Application.HookMainWindow(HandleEvent);
  LoadPhrase;
  Splitter.Visible:=false;
end;

function  TSessionTree.FindContactByPath(Path : TList) : TContactModel;
begin
  Result:=TopScheme.FindContactByPath(Path);
end;

function TSessionTree.GetTopScheme: TSchemeModel;
begin
//  Result:=TSchemeModel(TreeView1.TopItem.Data);
  Result:=TSchemeModel(TreeView1.Items.GetFirstNode.Data);
end;

procedure TSessionTree.MenuOntopClick(Sender: TObject);
begin
  MenuOntop.Checked:=not MenuOntop.Checked;
  if MenuOntop.Checked then
    SessionTree.FormStyle:=fsStayOnTop
  else
    SessionTree.FormStyle:=fsNormal;
end;

procedure TSessionTree.MenuCollapseAllClick(Sender: TObject);
begin
  TreeView1.FullCollapse;
end;

procedure TSessionTree.MenuExpandAllClick(Sender: TObject);
begin
  TreeView1.FullExpand;
end;

procedure TSessionTree.TreeView1StartDrag(Sender: TObject;
  var DragObject: TDragObject);
var
  id : string;
  t  : TObject;
  p  : pointer;
begin
  DragObject:=nil;
  if not Assigned(TreeView1.Selected) then exit;
  p:=TreeView1.Selected.Data;
  if assigned(p) then t:=TObject(P) else exit;
  ID:='';
  if T is TSchemeModel then ID:=dnTreeSchemeModel
    else
  if T is TCorpusModel then ID:=dnTreeCorpusModel
    else
  if T is TContactModel then ID:=dnTreeContactModel
    else
  if T is TMemory then ID:=dnTreeMemoryModel;
  if ID='' then abort;

  DragObject:=TDragObjectPublic.Create(ID, crDevice, TPublic(T));
end;

procedure TSessionTree.MenuHistoryClick(Sender: TObject);
{$IFNDEF NoHistory}
Var
  T : TObject;
  P : pointer;
  V : TValueViewer;
{$ENDIF}
begin
  {$IFNDEF NoHistory}
  p:=TreeView1.Selected.Data;
  if Assigned(p) then t:=TObject(P) else exit;
  if T is TContactModel then
    Begin
      V:=CreateValueViewer(vtHistory);
      V.AddItem(P);
    End;
  {$ENDIF}
end;

procedure TSessionTree.FormDestroy(Sender: TObject);
begin
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
  Application.UnHookMainWindow(HandleEvent);
end;

procedure TSessionTree.MenuDiagramsClick(Sender: TObject);
{$IFNDEF NoDiagram}
Var
  T : TObject;
  P : pointer;
  V : TValueViewer;
{$ENDIF}
begin
  {$IFNDEF NoDiagram}
  p:=TreeView1.Selected.Data;
  if assigned(p) then t:=TObject(P) else exit;
  if T is TContactModel then
    Begin
      V:=CreateValueViewer(vtDiagram);
      V.AddItem(P);
    End;
  {$ENDIF}
end;

function TSessionTree.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  Result:=false;
  CallHelp:=false;
  StartHelp(Self);
end;

procedure TSessionTree.MenuFreshStatisticsClick(Sender: TObject);
begin
  Session.MakePerformanceInfo;
  ForEachNode(TreeView1.Items[0], SetStatistics);
end;

procedure TSessionTree.SetStatistics(Sender: TObject);
var
  o: TObject;
  r: TPerformanceInformedObject absolute o;
  i: integer;
  s: string;
begin
  o := TTreeNode(Sender).Data;
  if not (o is TPerformanceInformedObject) then exit;
  s:=TTreeNode(Sender).Text;
  i:=RCharPos('(',s); if i>0 then s:=Copy(s,1,i-2);
  if ((o is TSchemeLinker) and MenuSchemeCorpusStat.Checked or
     (o is TDLLLinker) and MenuModelCorpusStat.Checked or
     (o is TSchemeModel) and MenuSchemeStat.Checked)
        and
     (ShowCallStat.Checked or ShowTimeStat.Checked) then
    begin
      s := s + ' (';
//      if ShowTimeStat.Checked then s:=s+'Time:'+TimeFormatToStr(r.CallTime)+'='+RealToStr(r.CallTimeRelativeModels,3,3)+'%';
//      if ShowCallStat.Checked and ShowTimeStat.Checked then s := s + ' ,';
//      if ShowCallStat.Checked  then s := s + 'Calls:' + Int64ToStr(r.CallCount) + '=' + RealToStr(r.CallCountRelativeModels,3,3) + '%';
      s := s + ')';
    end;  
  TTreeNode(Sender).Text := s ;
end;

procedure TSessionTree.MenuShowformsClick(Sender: TObject);
Var
  T : TCorpusModel;
  P : pointer;
begin
  p:=TreeView1.Selected.Data;
  if assigned(p) then t:=TCorpusModel(P) else exit;
  if not Assigned(T) then exit;
  TDLLLinker(T).Model.ShowForms;
end;

procedure TSessionTree.MenuTracedClick(Sender: TObject);
var t: TBaseModel;
begin
  t:=TObject(TreeView1.Selected.Data) as TBaseModel;
  with Sender as TMenuItem do
    begin
      Checked:=not Checked;
      t.Traced:=Checked;
   end;
end;

Procedure TSessionTree.LoadPhrase;
Begin
                      Caption:=Ph(phmstTitle           );
  MenuScheme         .Caption:=Ph(phmstScheme          );
  MenuHistory        .Caption:=Ph(phmstHistory         );
  MenuDiagrams       .Caption:=Ph(phmstDiagrams        );
  MenuShowForms      .Caption:=Ph(phmstShowForms       );
  MenuTraced         .Caption:=Ph(phmstTraced          );
  MenuCollapseAll    .Caption:=Ph(phmstCollapseAll     );
  MenuExpandAll      .Caption:=Ph(phmstExpandAll       );
  MenuFreshStatistics.Caption:=Ph(phmstFreshStatistics );
  MenuOnTop          .Caption:=Ph(phmstOnTop           );

  Optioins1           .Caption:=Ph(phmstOptions                );
  MenuSchemeCorpusStat.Caption:=Ph(phmstCorpusOfSchemeStatistic);
  MenuModelCorpusStat .Caption:=Ph(phmstCorpusOfModelStatistic );
  MenuSchemeStat      .Caption:=Ph(phmstSchemeStatistic        );
  ShowCallStat        .Caption:=Ph(phmstShowCallStatistic      );
  ShowTimeStat        .Caption:=Ph(phmstShowTimeStatistic      );
  Autoupdatestatistic1.Caption:=Ph(phmstAutoUpdateStatistic    );
End;

procedure TSessionTree.MenuSchemeCorpusStatClick(Sender: TObject);
begin
  with Sender as TMenuItem do Checked := not Checked;
  MenuFreshStatisticsClick(self);
end;

procedure TSessionTree.Autoupdatestatistic1Click(Sender: TObject);
begin
  with TMenuItem(Sender) do
    begin
      checked             := not checked;
      UpdateTimer.Enabled := checked;
    end;
end;

procedure TSessionTree.UpdateTimerTimer(Sender: TObject);
begin
  MenuFreshStatisticsClick(self);
end;

end.
