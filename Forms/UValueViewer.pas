unit UValueViewer;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, UValueViewPage, USystem, Menus, StdCtrls, UHelp,
  UFormCascade, IntTypesExt, UTestBuilder,  
  WindowsPlus, USections, UConsts, Grids;

Type
  TFormValueViewer = class(TForm)
    Pages: TPageControl;
    MenuDragDrop: TPopupMenu;
    MDropContacts: TMenuItem;
    MDropIOs: TMenuItem;
    MDropCorpuses: TMenuItem;
    MDropAlllocal: TMenuItem;
    MDropAll: TMenuItem;
    ContactMenuPopup: TPopupMenu;
    MOutputParameters: TMenuItem;
    MValueState: TMenuItem;
    MLineState: TMenuItem;
    MOutputState: TMenuItem;
    MBothStates: TMenuItem;
    MTimeParameter: TMenuItem;
    MPS: TMenuItem;
    MNS: TMenuItem;
    MUS: TMenuItem;
    MMS: TMenuItem;
    MSEC: TMenuItem;
    N1: TMenuItem;
    MFromTime: TMenuItem;
    MFindValue: TMenuItem;
    MFindNext: TMenuItem;
    N2: TMenuItem;
    MOpenSource: TMenuItem;
    MAddLinked: TMenuItem;
    MShowFilters: TMenuItem;
    N3: TMenuItem;
    MDelete: TMenuItem;
    MSaveAsTest: TMenuItem;
    N4: TMenuItem;
    MClosePage: TMenuItem;
    MRenamePage: TMenuItem;
    MemoryMenuPopup: TPopupMenu;
    MShowParameters: TMenuItem;
    MMFromAddress: TMenuItem;
    MFixedType: TMenuItem;
    MCViewerType: TMenuItem;
    MCHistory: TMenuItem;
    MCDiagram: TMenuItem;
    MCDSP: TMenuItem;
    MCSplitPage: TMenuItem;
    N5: TMenuItem;
    MMRenamePage: TMenuItem;
    MMSplitPage: TMenuItem;
    MMClosePage: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure MDropContactsClick(Sender: TObject);
    procedure MenuDragDropPopup(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure PagesChange(Sender: TObject);
    procedure PagesChanging(Sender: TObject; var AllowChange: Boolean);
    procedure FormActivate(Sender: TObject);
    procedure MClosePageClick(Sender: TObject);
    procedure MRenamePageClick(Sender: TObject);
    procedure MCViewerTypeClick(Sender: TObject);
    procedure MSplitClick(Sender: TObject);
    procedure PagesStartDrag(Sender: TObject; var DragObject: TDragObject);
    procedure PagesMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PagesDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure PagesDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure FormResize(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    FCI      : IFormControl;
    FCaption : string;
    FViewers : TNList;
    Function    GetActiveViewer : TBaseViewer;

    Function    HandleEvent(var Message: TMessage) : boolean;
    Procedure   LoadPhrase;

    Procedure   OnMoving(Var Message: TMessage); message WM_MOVING;
    Procedure   OnSizing(Var Message: TMessage); message WM_SIZING;
  public
    { Public declarations }
    property    ActiveViewer : TBaseViewer read GetActiveViewer;
    Function    NewPage(aPage : TTabSheet; aViewerType : TViewerType) : TBaseViewer;
    Procedure   AddItem(C : Pointer);
    Procedure   AddItems(C : TList);

    Procedure   LoadDesktop(DSK : TSectionStrings);
    Procedure   SaveDesktop(DSK : TSectionStrings; Index : integer);
  end;

var
  FormValueViewer: TFormValueViewer;

Function    CreateValueViewer(aViewerType : TViewerType) : TValueViewer;
Function    CreateValueViewerForm : TFormValueViewer;
Function    CreateMemoryViewer(ViewerType : TViewerType) : TMemoryViewer;

Procedure   SaveModelingResultAsTest(TestFile : string);

implementation

{$R *.DFM}
Uses
  UCMConsts, UInputValue, Keys, Resources, CorpusModel, ContactModel, SchemeModel,
  ULanguage, Phrase, UDesktop, BaseFilters, UMain, Hooks, Modeling, ModelingSession;

Function    CreateValueViewerForm : TFormValueViewer;
Begin
  Application.CreateForm(TFormValueViewer,Result);
End;

Function    CreateValueViewer(aViewerType : TViewerType) : TValueViewer;
Var V : TValueViewer;
Begin
  if Not Assigned(FormValueViewer) or ShiftState then
    Application.CreateForm(TFormValueViewer,FormValueViewer);
  Result:=nil;
  if FormValueViewer.Pages.PageCount>0 then
    Begin
      V:=Pointer(FormValueViewer.Pages.ActivePage.Tag);
      if Assigned(V) then
        if (V.ViewerType=aViewerType) and (aViewerType in [vtHistory,vtDiagram,vtDSP]) then Result:=V;
    End;
  if Not Assigned(Result) then
    Result:=TValueViewer(FormValueViewer.NewPage(nil,aViewerType));
  ShowWindow(FormValueViewer);
  FormValueViewer.PagesChange(nil);
End;

Function    CreateMemoryViewer(ViewerType : TViewerType) : TMemoryViewer;
Begin
  if Not Assigned(FormValueViewer) or ShiftState then
    Application.CreateForm(TFormValueViewer,FormValueViewer);
  Result:=TMemoryViewer(FormValueViewer.NewPage(nil,ViewerType));
  ShowWindow(FormValueViewer);
End;

//////////////////// TFormValueViewer ////////////////////
Function    TFormValueViewer.NewPage(aPage : TTabSheet; aViewerType : TViewerType) : TBaseViewer;
Begin
  Result:=nil;
  if Not Assigned(aPage) then
    Begin
      aPage:=TTabSheet.Create(Pages);
      aPage.PageControl:=Pages;
      aPage.OnDragOver:=PagesDragOver;
      aPage.OnDragDrop:=PagesDragDrop;
    End;
  Pages.ActivePage:=aPage;
  Case aViewerType of
    {$IFNDEF NoHistory}
    vtHistory : Result:=THistoryViewer.Create(Self,aPage,MenuDragDrop,ContactMenuPopup);
    {$ENDIF}
    {$IFNDEF NoDiagram}
    vtDiagram : Result:=TDiagramViewer.Create(Self,aPage,MenuDragDrop,ContactMenuPopup);
    {$ENDIF}
    {$IFNDEF NoDSP}
    vtDSP     : Result:=TDSPViewer    .Create(Self,aPage,MenuDragDrop,ContactMenuPopup);
    {$ENDIF}
    {$IFNDEF NoMemory}
    vtMemory  : Result:=TMemoryViewer .Create(Self,aPage,MenuDragDrop,MemoryMenuPopup);
    {$ENDIF}
    vtNothing : ;
  End;
  if Not Assigned(Result) then Abort;
  FViewers.Add(Result);
  Result.ViewerType:=aViewerType;
  Result.CreateViewer;
  Result.LoadPhrase;
  Result.OnActivate;
  PagesChange(Self);
End;

Procedure   TFormValueViewer.AddItem(C : Pointer);
Var T : TBaseViewer;
Begin
  T:=ActiveViewer;
  if Not Assigned(T) then Exit;
  T.AddItem(C);
End;

Procedure   TFormValueViewer.AddItems(C : TList);
Var T : TBaseViewer;
Begin
  T:=ActiveViewer;
  if Not Assigned(T) then Exit;
  T.AddItems(C);
End;

procedure TFormValueViewer.FormCreate(Sender: TObject);
begin
  FViewers:=TNList.Create;
  Application.HookMainWindow(HandleEvent);
  FormValueViewer:=Self;
  LoadPhrase;

  {$IFDEF NoHistory}
  MCHistory.Enabled:=False;
  {$ENDIF}
  {$IFDEF NoDiagram}
  MCDiagram.Enabled:=False;
  {$ENDIF}
  {$IFDEF NoDSP}
  MCDSP.Enabled:=False;
  {$ENDIF}
  UFormCascade.RegisterForm(Self,FCI);
end;

procedure TFormValueViewer.FormDestroy(Sender: TObject);
begin
  UFormCascade.UnRegisterForm(FCI);
  FCI:=nil;

  FormValueViewer:=nil;
  Application.UnHookMainWindow(HandleEvent);
  FViewers.Free;
end;

Function    TFormValueViewer.GetActiveViewer : TBaseViewer;
Var
  T : TTabSheet;
Begin
  Result:=nil;
  T:=Pages.ActivePage;
  if Not Assigned(T) then Exit; 
  Result:=Pointer(T.Tag);  
End;

Function    TFormValueViewer.HandleEvent(var Message: TMessage) : boolean;
Var
  I : integer;
  V : TBaseViewer;
Begin
  Result:=False;
  Case Message.MSG of
    cmRedraw :
      begin
        V:=ActiveViewer;
        if Assigned(V) then V.Update;
      end;
    cmReloadPhrase : LoadPhrase;
    cmSaveModelingDesktop :
      Begin
        Message.Result:=Message.Result+1;
        SaveDesktop(TSectionStrings(Message.WParam),Message.Result);
      End;
    cmCloseModelingWindows : Release;
{    cmMaxTimeChanging : Begin
                     End;}
    cmTimeChanging :
      Begin
        For I:=0 to FViewers.Count-1 do
          TBaseViewer(FViewers.List[I]).OnChangeMaxTime;
        V:=ActiveViewer;
        if Assigned(V) then V.Update;
      End;
  End;
End;

Procedure TFormValueViewer.MDropContactsClick(Sender: TObject);
Var
  L : TList;
  T : TSrcTypes;
Begin
  if (Sender=MDropContacts) or (Sender=MDropIOs) then T:=[stSelf]
    else
  if Sender=MDropCorpuses then T:=[stLocal,stSelf]
    else
  if Sender=MDropAllLocal then T:=[stLocal]
    else T:=[stSelf,stLocal,stInternal];
  L:=TBaseModel(MenuDragDrop.PopupComponent).CreateContactsList(T);
  try
    AddItems(L);
  finally
    L.Free;
  End;
End;

procedure TFormValueViewer.MenuDragDropPopup(Sender: TObject);
Var B : TBaseModel;
begin
  B:=TBaseModel(MenuDragDrop.PopupComponent);
  if B is TContactModel then
    Begin
      AddItem(B);
      Abort;
    End;
  MDropContacts.Visible:=(B is TCorpusModel);
  MDropIOs     .Visible:=(B is TSchemeModel);
  MDropCorpuses.Visible:=(B is TSchemeModel);
  MDropAllLocal.Visible:=(B is TSchemeModel);
end;

procedure   TFormValueViewer.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action:=caFree;
end;

Procedure   TFormValueViewer.OnMoving(Var Message: TMessage);
Begin
  OnGridMoving(Message,WindowsGrid);
End;

Procedure   TFormValueViewer.OnSizing(Var Message: TMessage);
Var
  R : TRect;
Begin
  OnGridSizing(Message,WindowsGrid);
  R:=TRect(Pointer(Message.LParam)^);
  if R.Right-R.Left<80 then R.Right:=R.Left+80;
  if R.Bottom-R.Top<240 then R.Bottom:=R.Top+240;
  TRect(Pointer(Message.LParam)^):=R;
End;

procedure TFormValueViewer.PagesChange(Sender: TObject);
begin
  ActiveViewer.OnActivate;
  Caption:=ActiveViewer.Name+' - '+FCaption;
end;

procedure   TFormValueViewer.PagesChanging(Sender: TObject;
  var AllowChange: Boolean);
begin
  ActiveViewer.OnDeactivate;
end;

Procedure   TFormValueViewer.LoadDesktop(DSK : TSectionStrings);
Var
  I : integer;
  P,S : string;
  V   : TBaseViewer;
  T   : TTabSheet;
Begin
  FormLoadDesktop(Self,DSK);
  For I:=1 to DSK.ReadInteger('Count',Pages.PageCount) do
    Begin
      P:='Page'+IntToStr(I-1);
      S:=DSK.ReadString(P+'Class','');
      T:=TTabSheet.Create(Pages);
      T.PageControl:=Pages;
      T.OnDragOver:=PagesDragOver;
      T.OnDragDrop:=PagesDragDrop;
      if S='History' then V:={$IFNDEF NoHistory}THistoryViewer.CreateFromString(Self,T,MenuDragDrop,ContactMenuPopup,P,DSK){$ELSE}nil{$ENDIF}
        else
      if S='Diagram' then V:={$IFNDEF NoDiagram}TDiagramViewer.CreateFromString(Self,T,MenuDragDrop,ContactMenuPopup,P,DSK){$ELSE}nil{$ENDIF}
        else
      if S='DSP'     then V:={$IFNDEF NoDSP}    TDSPViewer    .CreateFromString(Self,T,MenuDragDrop,ContactMenuPopup,P,DSK){$ELSE}nil{$ENDIF}
        else
      if S='Memory'  then V:={$IFNDEF NoMemory} TMemoryViewer .CreateFromString(Self,T,MenuDragDrop,MemoryMenuPopup,P,DSK){$ELSE}nil{$ENDIF}
        else V:=nil;
      if Not Assigned(V) then Continue;
      FViewers.Add(V);
      V.LoadPhrase;
      V.Update;
    End;
  I:=DSK.ReadInteger('Active',0);
  if (I>=0) and (I<Pages.PageCount) then Pages.ActivePage:=Pages.Pages[I];
  V:=ActiveViewer;
  if Assigned(V) then V.OnActivate;
  PagesChange(nil);
  ShowWindow(Self);
End;

Procedure   TFormValueViewer.SaveDesktop(DSK : TSectionStrings; Index : integer);
Var I : integer;
Begin
  DSK.Clear;
  FormSaveDesktop(Self,DSK);
  DSK.WriteInteger('Count',Pages.PageCount);
  For I:=0 to Pages.PageCount-1 do
    TBaseViewer(Pages.Pages[I].Tag).SaveAsString('Page'+IntToStr(I),DSK);
  DSK.WriteInteger('Active',Pages.ActivePage.TabIndex);
  DSK.WriteString ('Type','ValueViewer');
  DSK.WriteSection('Window'+IntToStr(Index),nil);
End;

procedure TFormValueViewer.FormActivate(Sender: TObject);
begin
  FormValueViewer:=Self;
end;

procedure TFormValueViewer.MClosePageClick(Sender: TObject);
Var
  T : TTabSheet;
  V : TValueViewer;
begin
  T:=Pages.ActivePage;
  if Not Assigned(T) then Exit;
  V:=TValueViewer(T.Tag);
  Pages.SelectNextPage(False);
  FViewers.FreeItem(V);
  T.PageControl:=nil;
  T.Free;
  if Pages.PageCount=0 then Release;
end;

procedure TFormValueViewer.MRenamePageClick(Sender: TObject);
Var
  T : TTabSheet;
  S : string;
begin
  T:=Pages.ActivePage;
  if Not Assigned(T) then Exit;
  S:=TValueViewer(T.Tag).Name;
  if Not InputQuery(Ph(phCaption),Ph(phCaption),S) then Exit;
  TValueViewer(T.Tag).Name:=S;
  T.Caption:=TValueViewer(T.Tag).Name;
  PagesChange(Self);
end;

Procedure TFormValueViewer.LoadPhrase;
Var I : integer;
Begin
  if Not IsLanguageLoaded then Exit;
                             FCaption:=Ph(phvvTitle                  );
  Caption:=FCaption;
  MOutputParameters         .Caption:=Ph(phvvOutputParameters       );
  MValueState               .Caption:=Ph(phvvValueState             );
  MLineState                .Caption:=Ph(phvvLineState              );
  MOutputState              .Caption:=Ph(phvvOutputState            );
  MBothStates               .Caption:=Ph(phvvBothStates             );
  MTimeParameter            .Caption:=Ph(phvvTimeParameter          );
  MCViewerType              .Caption:=Ph(phvvViewerType             );
  MCHistory                 .Caption:=Ph(phvvHistory                );
  MCDiagram                 .Caption:=Ph(phvvDiagram                );
  MCDSP                     .Caption:=Ph(phvvDSP                    );
  MFromTime                 .Caption:=Ph(phvvFromTime               );
  MFindValue                .Caption:=Ph(phvvFindValue              );
  MFindNext                 .Caption:=Ph(phvvFindNext               );
  MOpenSource               .Caption:=Ph(phvvOpenSource             );
  MAddLinked                .Caption:=Ph(phvvAddLinked              );
  MShowFilters              .Caption:=Ph(phvvShowFilters            );
  MDelete                   .Caption:=Ph(phvvDelete                 );
  MSaveAsTest               .Caption:=Ph(phvvSaveAsTest             );
  MRenamePage               .Caption:=Ph(phvvRenamePage             );
  MClosePage                .Caption:=Ph(phvvClosePage              );
  MCSplitPage               .Caption:=Ph(phvvSplit                  );

  MMFromAddress             .Caption:=Ph(phvvFromAddress            );
  MShowParameters           .Caption:=Ph(phvvShowParameters         );
  MFixedType                .Caption:=Ph(phvvFixedType              );
  MMRenamePage              .Caption:=Ph(phvvRenamePage             );
  MMClosePage               .Caption:=Ph(phvvClosePage              );
  MMSplitPage               .Caption:=Ph(phvvSplit                  );

  MRenamePage               .Caption:=Ph(phvvRenamePage             );
  MClosePage                .Caption:=Ph(phvvClosePage              );

  MDropContacts             .Caption:=Ph(phcvDropContacts           );
  MDropIOs                  .Caption:=Ph(phcvDropIOs                );
  MDropCorpuses             .Caption:=Ph(phcvDropCorpuses           );
  MDropAllLocal             .Caption:=Ph(phcvDropAllLocal           );
  MDropAll                  .Caption:=Ph(phcvDropAll                );

  For I:=0 to FViewers.Count-1 do
    TValueViewer(FViewers.List[I]).LoadPhrase;
End;

procedure TFormValueViewer.MCViewerTypeClick(Sender: TObject);
Var
  V : TValueViewer;
  P : TTabSheet;
  L : TList;
  I : integer;
  S : string;
begin
  P:=Pages.ActivePage;
  if Not Assigned(P) then Exit;
  V:=Pointer(P.Tag);
  if Not Assigned(V) then Exit;
  if Not (V is TValueViewer) then Exit;

  V.OnDeactivate;
  L:=TList.Create;
  try
    For I:=0 to V.Contacts.Count-1 do L.Add(V.Contacts[I]);
    V.Contacts.Clear;
    S:=V.FilterName;
    FViewers.FreeItem(V);
    Pages.ActivePage.DestroyComponents;
    V:=Pointer(NewPage(P,TViewerType(TMenuItem(Sender).Tag)));
    For I:=0 to L.Count-1 do V.Contacts.Add(L.List[I]);
    V.UpdateContacts;
    V.FilterName:=S;
    V.Update;
    V.OnActivate;
  finally
    L.Free;
  end
end;

procedure TFormValueViewer.MSplitClick(Sender: TObject);
Var
  V,VV : TBaseViewer;         
begin
  V:=ActiveViewer;
  if Not Assigned(V) then Exit;

  FormValueViewer:=CreateValueViewerForm;
  try
    VV:=FormValueViewer.NewPage(nil,V.ViewerType);
    VV.UpdateCopy(V);
    VV.Update;
    MClosePageClick(Sender);
    ShowWindow(FormValueViewer);
  except
    FormValueViewer.Release; 
  End;
end;

//////////////////// TPageDrag ////////////////////
Type
  TPageDrag = class(TDragObject)
  private
    Viewer : TBaseViewer;
  public
    Constructor Create(V : TBaseViewer);
  End;

Constructor TPageDrag.Create(V : TBaseViewer);
Begin
  Viewer:=V;
End;

procedure TFormValueViewer.PagesStartDrag(Sender: TObject;
  var DragObject: TDragObject);
begin
  DragObject:=TPageDrag.Create(ActiveViewer);
end;

procedure TFormValueViewer.PagesMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Shift=[ssShift, ssLeft] then Pages.BeginDrag(True);
end;

procedure TFormValueViewer.PagesDragOver(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
begin
  Accept:=Source is TPageDrag;
  if Accept then
    Accept:=TPageDrag(Source).Viewer.Form<>Self;
end;

procedure TFormValueViewer.PagesDragDrop(Sender, Source: TObject; X,Y: Integer);
Var
  V,VV : TBaseViewer;
begin
  V:=TPageDrag(Source).Viewer;
  if Not Assigned(V) then Exit;
  VV:=NewPage(nil,V.ViewerType);
  VV.UpdateCopy(V);
  VV.Update;
  TFormValueViewer(TPageDrag(Source).Viewer.Form).MClosePageClick(Sender);
  ShowWindow(Self);
end;

procedure TFormValueViewer.FormResize(Sender: TObject);
Var V : TBaseViewer;
begin
  V:=ActiveViewer;
  if Assigned(V) then V.Update;
end;

function TFormValueViewer.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
Var V : TBaseViewer;
begin
  V:=ActiveViewer;
  CallHelp:=False;
  Result:=False;

  if Not Assigned(V) then Exit;
  Case V.ViewerType of
    vtHistory : HelpFile:='Windows\HistoryViewer.htm';
    vtDiagram : HelpFile:='Windows\Diagrams.htm';
    vtDSP     : HelpFile:='Windows\DSP\Default.htm';
    vtMemory  : HelpFile:='Windows\MemoryViewer.htm';
    else HelpFile:='';
  End;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

Procedure   SaveModelingResultAsTest(TestFile : string);
var
  VV : TValueViewer;
  I : integer;
  D : TTestBuilderOptions;
begin
  VV:=CreateValueViewer(vtHistory);
  For I:=0 to Session.Model.InOutItems.Count-1 do
    VV.AddItem(Session.Model.InOutItems[I]);
  D.TimeFrom:=1;
  D.TimeTo:=Session.Modelmanager.Time;
  D.CorrectBIState:=False;
  VV.SaveAsTest(False,D,TestFile);
end;

end.
