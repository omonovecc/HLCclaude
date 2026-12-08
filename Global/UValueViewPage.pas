unit UValueViewPage;

// Shift + Save as test - U->Z

interface

Uses
  Forms, Comctrls, Classes, Stdctrls, Controls, Windows, Grids, SysUtils, ExtCtrls,
  Menus,
  UInputValue, UInputTime, EnvOptionsForm, SystemPlus, USections, Keys, UConsts,
  CorpusModel, UEnumerateType, DataSources, BaseFilters, USystem, Resources,
  UCMConsts, MemoryExt, TimeNavigatorForm,
  UValueView, GroupHistoryGrid, UInputRange, UTestBuilder,
  DspPanel, dsPhrase, DumpBrowser, WindowsPlus,
  HistoryGrid, DiagramViewer, TimeRuler, TimeNavigator, LongScrollBar;

Type
  TViewerType = (vtNothing,vtHistory,vtDiagram,vtDSP,vtMemory);

  TBaseViewer = class
  private
    FUserName      : string;                // Имя страницы
    FType          : TViewerType;           // Тип страницы
    FForm          : TForm;                 // Окно
    FPage          : TTabSheet;             // Страница

    FMenuDragDrop,FMenuPopup : TPopupMenu;

    Function    GetName : string;
    Procedure   SetName(S : string);
  public
    property Name       : string      read GetName       write SetName;
    property ViewerType : TViewerType read FType         write FType;
    property Form       : TForm       read FForm;

    Constructor Create(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu);
    Constructor CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
    Procedure   SaveAsString(Prefix : string; DSK : TSectionStrings);                virtual;

    Procedure   AddItem(P : pointer);                                                virtual; abstract;
    Procedure   AddItems(L : TList);                                                 virtual; abstract;
    Function    Accepted(P : pointer) : boolean;                                     virtual; abstract;

    Procedure   CreateViewer;                                                        virtual; abstract;
    Function    GetBaseName : string;                                                virtual; abstract;
    Procedure   OnChangeMaxTime;                                                     virtual; abstract;
    Procedure   OnActivate;                                                          virtual; abstract;
    Procedure   OnDeactivate;                                                        virtual; abstract;
    Procedure   Update;                                                              virtual; abstract;

    Procedure   LoadPhrase;                                                          virtual; abstract;

    Procedure   UpdateCopy(C : TBaseViewer);                                         virtual;
  End;

  TValueViewer = class(TBaseViewer)
  private
    FMousePosition : TPoint;

    FFindValue     : string;

    FContacts      : TNList;                // Список всех контактов
    FFilteredContacts : TList;              // Список отфильтрованных контактов
    FFilter        : TFilter;               // Фильтр
    FBoxFilters    : TComboBox;
    FValueState    : integer;
    FLock          : integer;

    Function    GetFilterName : string;
    Procedure   SetFilterName(S : string);
    Function    GetName : string;
    Procedure   SetName(S : string);
    Procedure   SetViewerType(T : TViewerType);
    Procedure   OnFromTime(Sender : TObject);
    Function    CreateView(P : pointer) : TBaseView;
    Procedure   SetValueState(T : integer);
    Procedure   OnFilterClick(Sender : TObject);
    Procedure   OnFilterChange(Sender : TObject);
  public
    Procedure   UpdateContacts;
    Function    ClientToScreen(P : TPoint) : TPoint;                               virtual;
    Function    GetCurrentTime : TTime;                                            virtual;
    Procedure   SetCurrentTime(T : TTime);                                         virtual;
    Function    GetStartTime : TTime;                                              virtual;
    Procedure   SetStartTime(T : TTime);                                           virtual;
    Procedure   OnLeft(Sender: TObject);
    Procedure   OnRight(Sender: TObject);
    Procedure   OnShortLeft(Sender: TObject);
    Procedure   OnShortRight(Sender: TObject);
    Function    GetSelected : TBaseView;                                           virtual; abstract;
    Function    GetSelectedTime : TTime;                                           virtual; abstract;
    Function    GetRangeTime : TTime;                                              virtual; 
    Procedure   SelectTime(T : TTime);                                             virtual; abstract;
    Function    GetActiveItemIndex : integer;                                      virtual; 
    Function    GetTimeParameters : integer;                                       virtual;
    Procedure   SetTimeParameters(I : integer);                                    virtual;
    Procedure   SaveAsTest(IsCorrect : boolean; const Data : TTestBuilderOptions; aFileName : string);
  public
    property Contacts   : TNList      read FContacts;
    property FilterName : string      read GetFilterName write SetFilterName;
    property Name       : string      read GetName       write SetName;
    property ViewerType : TViewerType read FType         write SetViewerType;
    property ValueState : integer     read FValueState   write SetValueState;
    property TimeParameters : integer read GetTimeParameters write SetTimeParameters;

    Constructor Create(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu);
    Destructor  Destroy;         override;
    Constructor CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
    Procedure   SaveAsString(Prefix : string; DSK : TSectionStrings);              override;

    Procedure   AddItem(P : pointer);                                              override;
    Procedure   AddItems(L : TList);                                               override;

    Function    Accepted(P : pointer) : boolean;                                   override;

    Procedure   OnMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);   virtual;
    Procedure   OnDragOver(Sender, Source: TObject; X,Y: Integer; State: TDragState; var Accept: Boolean); virtual;
    Procedure   OnDragDrop(Sender, Source: TObject; X,Y: Integer);                 virtual;

    Procedure   CreateViewer;                                                      override;
    Function    GetBaseName : string;                                              override;
    Procedure   OnChangeMaxTime;                                                   override;
    Procedure   OnActivate;                                                        override;
    Procedure   OnDeactivate;                                                      override;
    Procedure   Update;                                                            override;

    Procedure   OnPopup(Sender : TObject);                                         virtual;
    Procedure   OnValueState(Sender : TObject);                                    virtual;
    Procedure   OnOutputParameters(Sender : TObject);                              virtual;
    Procedure   OnTimeParameter(Sender : TObject);                                 virtual;
    Procedure   OnFindValue(Sender : TObject);                                     virtual;
    Procedure   OnFindValueNext(Sender : TObject);                                 virtual;
    Procedure   OnOpenSource(Sender : TObject);                                    virtual;
    Procedure   OnAddLinked(Sender : TObject);                                     virtual;
    Procedure   OnDelete(Sender : TObject);                                        virtual;
    Procedure   OnSaveAsTest(Sender : TObject);                                    virtual;
    Procedure   OnShowFilters(Sender : TObject);

    Procedure   LoadPhrase;                                                        override;
    Procedure   UpdateCopy(C : TBaseViewer);                                       override;
    Procedure   OnMovedEvent(Sender: TObject; FromIndex, ToIndex: longint);
  End;

  //////////////////// THistoryViewer ////////////////////
  THistoryViewer = class(TValueViewer)
  private
    HG             : THistoryGrid;
  public
    Constructor CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
    Procedure   SaveAsString(Prefix : string; DSK : TSectionStrings);              override;
    Function    GetSelected : TBaseView;                                           override;
    Function    GetSelectedTime : TTime;                                           override;
    Procedure   SelectTime(T : TTime);                                             override;
    Function    ClientToScreen(P : TPoint) : TPoint;                               override;

    Procedure   CreateViewer;                                                      override;
    Function    GetBaseName : string;                                              override;
    Procedure   OnActivate;                                                        override;
    Procedure   Update;                                                            override;

    Function    GetTimeParameters : integer;                                       override;
    Procedure   SetTimeParameters(I : integer);                                    override;
    Function    GetActiveItemIndex : integer;                                      override;

    Procedure   HGDblClick(Sender: TObject);
    Procedure   HGMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
  End;

  TDiagramViewer = class(THistoryViewer)
  private
    DV             : DiagramViewer.TDiagramViewer;
    TR             : TTimeRuler;
    TN             : TTimeNavigator;
    LabelTime,LabelValue : TLabel;
  public
    Constructor CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
    Procedure   SaveAsString(Prefix : string; DSK : TSectionStrings);              override;
    Function    GetSelected : TBaseView;                                           override;
    Function    GetSelectedTime : TTime;                                           override;
    Procedure   SelectTime(T : TTime);                                             override;
    Function    ClientToScreen(P : TPoint) : TPoint;                               override;
    Function    GetCurrentTime : TTime;                                            override;
    Procedure   SetCurrentTime(T : TTime);                                         override;
    Function    GetRangeTime : TTime;                                              override;
    Function    GetStartTime : TTime;                                              override;
    Procedure   SetStartTime(T : TTime);                                           override;
    Function    GetActiveItemIndex : integer;                                      override;

    Procedure   CreateViewer;                                                      override;
    Function    GetBaseName : string;                                              override;
    Procedure   OnActivate;                                                        override;
    Procedure   Update;                                                            override;

    Procedure   DVOnChange(Sender: TObject);
    Procedure   TNSend(Sender: TObject);

    Procedure   LoadPhrase;                                                        override;
    Procedure   UpdateCopy(C : TBaseViewer);                                       override;

    Procedure   DVDblClick(Sender: TObject);
  End;

  TDSPViewer = class(THistoryViewer)
  private
    DSP            : TDSPPanel;
    TN             : TTimeNavigator;
  public
    Constructor CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
    Procedure   SaveAsString(Prefix : string; DSK : TSectionStrings);              override;

    Function    GetSelected : TBaseView;                                           override;
    Function    GetSelectedTime : TTime;                                           override;
    Procedure   SelectTime(T : TTime);                                             override;
    Procedure   CreateViewer;                                                      override;
    Function    GetBaseName : string;                                              override;
    Procedure   OnChangeMaxTime;                                                   override;
    Procedure   OnActivate;                                                        override;
    Procedure   Update;                                                            override;
    Function    GetCurrentTime : TTime;                                            override;
    Procedure   SetCurrentTime(T : TTime);                                         override;
    Function    GetStartTime : TTime;                                              override;
    Procedure   SetStartTime(T : TTime);                                           override;
    Function    GetTimeParameters : integer;                                       override;
    Procedure   SetTimeParameters(I : integer);                                    override;

    Function    GetPhrase(Sender: TObject; Index: Integer): string;
    Procedure   DSPOnChange(Sender: TObject);
    Procedure   TNSend(Sender: TObject);
    Procedure   LoadPhrase;                                                        override;
  End;

  //////////////////// MemoryViewer ////////////////////
  TMemoryViewer = class(TBaseViewer)
  private
    FCorpus        : TDLLLinker;
    FMemoryID      : integer;
    FMem           : TMemory;

    FPanelInfo     : TPanel;
    FDump          : TDumpBrowser;
    FBitPerWord,FColumnsCount,FAddressNotation,FDataNotation : TUpDown;
    FCheckAC,FCheckHZ : TCheckBox;
    Procedure    SetMemoryID(I : integer);
  public
    property   MemoryID : integer read FMemoryID write SetMemoryID;

    Constructor Create(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu);
    Constructor CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
    Procedure   SaveAsString(Prefix : string; DSK : TSectionStrings);              override;

    Destructor  Destroy;                                                           override;

    Procedure   SetMemory(aCorpus : TDLLLinker; aMemoryID : integer);

    Procedure   AddItem(P : pointer);                                              override;
    Procedure   AddItems(L : TList);                                               override;
    Function    Accepted(P : pointer) : boolean;                                   override;

    Procedure   CreateViewer;                                                      override;
    Function    GetBaseName : string;                                              override;
    Procedure   OnChangeMaxTime;                                                   override;
    Procedure   OnActivate;                                                        override;
    Procedure   OnDeactivate;                                                      override;
    Procedure   Update;                                                            override;

    Procedure   LoadPhrase;                                                        override;

    Procedure   LoadDesktop(DSK : TSectionStrings; IsSection : boolean);
    Procedure   SaveDesktop(DSK : TSectionStrings; IsSection : boolean);

    Procedure   OnChangeBitPerWord(Sender : TObject);
    Procedure   OnChangeColumnsCount(Sender : TObject);
    Procedure   OnChangeAddressNotation(Sender : TObject);
    Procedure   OnChangeDataNotation(Sender : TObject);
    Procedure   OnChangeAutoColumns(Sender : TObject);
    Procedure   OnChangeHideZero(Sender : TObject);
    Function    OnDumpBrowserRead(Addr, Count: cardinal) : string;
    Procedure   OnDumpBrowserWrite(Addr, Count: Cardinal; Value: string);

    Procedure   OnPopup(Sender : TObject);
    Procedure   OnShowParameters(Sender : TObject);
    Procedure   OnFromAddress(Sender : TObject);
    Procedure   OnFixedType(Sender : TObject);

    Procedure   UpdateCopy(C : TBaseViewer);                                       override;
  End;

implementation

Uses
  Dialogs, teTextEditor, WinterSupport,
  ModelingSession, DragDrop, UValueViewer, EditDelay,
  UMain, ULanguage, Phrase, IntTypes, UDialog,
  UOutputParameters, UDebug, ContactModel, SchemeModel;

//////////////////// TBaseViewer ////////////////////
Constructor TBaseViewer.Create;
Begin
  Inherited Create;
  FForm:=aForm; FPage:=aPage;
  FMenuDragDrop:=aMenuDragDrop; FMenuPopup:=aMenuPopup;
End;

Constructor TBaseViewer.CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
Begin
  Create(aForm,aPage,aMenuDragDrop,aMenuPopup);
  Name:=DSK.ReadString (Prefix+'UserName'  ,FUserName);
End;

Procedure   TBaseViewer.SaveAsString(Prefix : string; DSK : TSectionStrings);
Begin
  DSK.WriteString (Prefix+'UserName',FUserName);
End;

Function    TBaseViewer.GetName : string;
Begin
  if Length(FUserName)<>0 then Result:=FUserName
    else Result:=GetBaseName;
End;

Procedure   TBaseViewer.SetName(S : string);
Begin
  FUserName:=S;
  if Assigned(FPage) then FPage.Caption:=GetName;
End;

Procedure   TBaseViewer.UpdateCopy(C : TBaseViewer);
Begin
  FUserName:=C.FUserName;
End;

Type
  //////////////////// TContactView ////////////////////
  TContactView = class(TBaseView)
  private
    Pos       : integer;
    Index     : integer;
    Contact   : TContactModel;
    FValues   : TStringList;

    FOutput   : TOutputType;
  public
    Constructor Create(P : TContactModel);
    Destructor  Destroy;                                                           override;
    Constructor CreateFromString(Prefix : string; P : pointer);                    override;
    Procedure   SaveAsString(Prefix : string; P : Pointer);                        override;
    Function    GetName : string;                                                  override;
    Function    GetDim : integer;                                                  override;
    Function    GetMaxLen : integer;                                               override;
    Function    GetLastTime(T : comp) : comp;                                      override;
    Function    GetNextTime(T : comp) : comp;                                      override;
    Function    FindValueFrom(Time : comp; Value : string; Sys : integer) : comp;  override;
    Function    GetValueFromList(Index : integer) : string;                        override;
    Function    GetPointerFromList(Index : integer) : pointer;                     override;
    Procedure   OpenSource;                                                        override;
    Function    GetLinked : TList;                                                 override;
    Procedure   SetValueState(I : integer);                                        override;
    Function    GetOutputOptions : pointer;                                        override;
    Procedure   SetOutputOptions(P : pointer);                                     override;
    Function    ValueToOutputValue(const S : string) : string;                     override;

    Function    IsLine : boolean;                                                  override;
    Function    FindValue(T: Comp; var Value: String): Integer;                    override;
    Function    GetValue(Index: Integer; var T: Comp; var Value: String): Integer; override;
  End;

//////////////////// TContactView ////////////////////
Constructor TContactView.Create(P : TContactModel);
Begin
  Inherited Create(P);
  Contact:=P;
  Contact.Attach;
  FValues:=TStringList.Create;
  FOutput:=TOutputType.Create;

  Pos:=0; Index:=-1;
  With FOutput do
    Begin
      System:=16;
      EnumEnable:=False;
      EnumName:='';
      Dimension:=P.Dimension;
      LeadingZero:=True;
    End;
  VH:=Contact.DetViewHistory(vtLineStateOnly);
End;

Destructor  TContactView.Destroy;
Begin
  FValues.Free;
  FOutput.Free;
//?  Contact.Detach;
  Inherited;
End;

Constructor TContactView.CreateFromString(Prefix : string; P : pointer);
Var DSK : TSectionStrings absolute P;
Begin
  Contact:=Session.Model.FindContactByPathString(DSK.ReadString(Prefix+'Contact',''));
  if Not Assigned(Contact) then Abort;
  Create(Contact);
  FOutput.System    :=DSK.ReadInteger(Prefix+'System'    ,FOutput.System);
  FOutput.EnumName  :=DSK.ReadString (Prefix+'EnumName'  ,FOutput.EnumName);
  FOutput.EnumEnable:=DSK.ReadBoolean(Prefix+'EnumEnable',FOutput.EnumEnable);
  FOutput.LeadingZero:=DSK.ReadBoolean(Prefix+'LeadingZero',FOutput.LeadingZero);
End;

Procedure   TContactView.SaveAsString(Prefix : string; P : pointer);
Var DSK : TSectionStrings absolute P;
Begin
  DSK.WriteString (Prefix+'Class'     ,'Contact'              );
  DSK.WriteString (Prefix+'Contact'   ,Contact.GetPathAsString);
  DSK.WriteInteger(Prefix+'System'    ,FOutput.System         );
  DSK.WriteString (Prefix+'EnumName'  ,FOutput.EnumName       );
  DSK.WriteBoolean(Prefix+'EnumEnable',FOutput.EnumEnable     );
  DSK.WriteBoolean(Prefix+'LeadingZero',FOutput.LeadingZero   );
End;

Function    TContactView.GetName : string;
Begin
  Result:=Contact.Name;
End;

Function    TContactView.GetDim : integer;
Begin
  Result:=Contact.Dimension;
End;

Function    TContactView.GetMaxLen : integer;
Begin
  Result:=GetDim;
End;

Function    TContactView.GetLastTime(T : comp) : comp;
Begin
  Result:=-1;
  VH.GoToTime(t,0);
  if VH.GetCurrentTime=T then
    if not VH.Go(hdPrevious) then exit;
  result := VH.GetCurrentTime;
End;

Function    TContactView.GetNextTime(T : comp) : comp;
Begin
  Result:=-1;
  VH.GoToTime(t,0);
  if VH.Go(hdNext) then result := VH.GetCurrentTime;
End;

Function    TContactView.FindValueFrom(Time : comp; Value : string; Sys : integer) : comp;
Begin
  Result:=-1;
  if Not Assigned(VH) then Exit;
  Result:=VH.FindNextValue(Time,Value,Sys);
End;

Function    TContactView.GetValueFromList(Index : integer) : string;
Begin
  if Index<FValues.Count then Result:=FValues[Index] else Result:='';
End;

Function    TContactView.GetPointerFromList(Index : integer) : pointer;
Begin
  if Index<FValues.Count then Result:=Pointer(FValues.Objects[Index]) else Result:=nil;
End;

Procedure   TContactView.OpenSource;
Var O : TObject;
Begin
  o:=TContactModel(Value).Master;
  if o is TSchemeModel then OpenDebugWindow(Pointer(o)) else
    if o is TCorpusModel then
      begin
        o:=TCorpusModel(o).Owner;
        if Assigned(o) then OpenDebugWindow(Pointer(o));
      end;
End;

Function    TContactView.GetLinked : TList;
Begin
  Result:=TContactModel(Value).GetLinkedContacts;
End;
Procedure   TContactView.SetValueState(I : integer);
Begin
  VH:=Contact.DetViewHistory(TContactViewType(I));
End;
Function    TContactView.GetOutputOptions : pointer;
Begin
  Result:=FOutput;
End;
Procedure   TContactView.SetOutputOptions(P : pointer);
Begin
  FOutput.Assign(P);
End;
Function    TContactView.ValueToOutputValue(const S : string) : string;
Begin
  Result:=FOutput.Convert(S);
End;
Function    TContactView.IsLine : boolean;
Begin
  if Assigned(Contact) then Result:=Contact.Dimension=1
    else Result:=True;
End;

Function    TContactView.FindValue(T: Comp; var Value: String): Integer;
Begin
  if Not Assigned(VH) then
    Begin Result:=-1; Value:=''; Exit; End;
  VH.GotoTime(T,0);
  Value:=VH.GetCurrentValue;
  if Length(Value)<>Contact.Dimension then Value:=RepChar('U',Contact.Dimension);
  if VH.Go(hdNext) then Result:=0 else Result:=-1;
End;

Function    TContactView.GetValue(Index: Integer; var T: Comp; var Value: String): Integer;
Var
  ST : TTime;
Begin
  if Not Assigned(VH) or (Index<0) then
    Begin Result:=-1; Value:=''; Exit; End;
  Value:=VH.GetCurrent(T,ST);
  if Length(Value)<>Contact.Dimension then Value:=RepChar('U',Contact.Dimension);
  if VH.Go(hdNext) then Result:=0 else Result:=-1;
End;

//////////////////// TValueViewer ////////////////////
Constructor TValueViewer.Create;
Begin
  Inherited Create(aForm,aPage,aMenuDragDrop,aMenuPopup);
  FFilter:=nil;
  FContacts:=TNList.Create;
  FFilteredContacts:=TList.Create;
  FilterName:='';
End;

Destructor  TValueViewer.Destroy;
Begin
  FContacts.Free; FFilteredContacts.Free;
  Inherited;
End;

Constructor TValueViewer.CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
Var
  I : integer;
  V : TBaseView;
  S : string;
Begin
  Create(aForm,aPage,aMenuDragDrop,aMenuPopup);
  Name:=DSK.ReadString (Prefix+'UserName'  ,FUserName);
  For I:=1 to DSK.ReadInteger(Prefix+'Count',0) do
    Begin
      S:=Prefix+'Contact'+IntToStr(I-1);
      if DSK.ReadString(S+'Class','')='Contact' then V:=TContactView.CreateFromString(S,DSK)
        else V:=nil;
      if Assigned(V) then FContacts.Add(V);
    End;
  Update;
End;

Procedure   TValueViewer.SaveAsString(Prefix : string; DSK : TSectionStrings);
Var I : integer;
Begin
  Inherited;
  DSK.WriteInteger(Prefix+'ValueState',FValueState);
  DSK.WriteInteger(Prefix+'Count'    ,FContacts.Count);
  For I:=0 to FContacts.Count-1 do
    TBaseView(FContacts.List[I]).SaveAsString(Prefix+'Contact'+IntToStr(I),DSK);
End;

Function    TValueViewer.GetFilterName : string;
Begin
  {$IFNDEF NoFilter}
  if Assigned(FFilter) then Result:=FFilter.Name
    else {$ENDIF} Result:='';
End;

Procedure   TValueViewer.SetFilterName(S : string);
{$IFNDEF NoFilter}
Var F : TFilter;
{$ENDIF}
Begin
  {$IFNDEF NoFilter}
  F:=Filters.GetFilterByName(S);
  if F=FFilter then Exit;
  FFilter:=F;
  Update;
  {$ENDIF}
End;

Function    TValueViewer.GetName : string;
Begin
  if Length(FUserName)<>0 then Result:=FUserName
    else Result:=GetBaseName;
End;

Procedure   TValueViewer.SetName(S : string);
Begin
  FUserName:=S;
  if Assigned(FPage) then FPage.Caption:=GetName;
End;

Procedure   TValueViewer.SetViewerType(T : TViewerType);
Begin
  FType:=T;
End;

Procedure   TValueViewer.OnFromTime(Sender : TObject);
Begin
  SelectTime(InputTime(Ph(phTime),GetCurrentTime));
End;

Procedure   TValueViewer.OnMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
Begin
  FMousePosition.x:=x;
  FMousePosition.y:=y;
End;

Procedure   TValueViewer.OnDragOver(Sender, Source: TObject; X,Y: Integer; State: TDragState; var Accept: Boolean);
Begin
  if Source is TDragObjectPublic then Accept:=TDragObjectPublic(Source).Data is TBaseModel
    else Accept:=False;
End;

Procedure   TValueViewer.OnDragDrop(Sender, Source: TObject; X,Y: Integer);
Var P : TPoint;
Begin
  if Not (Source is TDragObjectPublic) then Exit;
  FMenuDragDrop.PopupComponent:=Pointer(TDragObjectPublic(Source).Data);
  P:=ClientToScreen(Point(X,Y));
  FMenuDragDrop.Popup(P.X,P.Y);
End;

Procedure   TValueViewer.SetValueState(T : integer);
Var I : integer;
Begin
  FValueState:=T;
  For I:=0 to FContacts.Count-1 do
    TBaseView(FContacts.List[I]).SetValueState(T);
End;

Procedure   TValueViewer.OnFilterClick(Sender : TObject);
Begin
  {$IFNDEF NoFilter}
  TComboBox(Sender).Items.Text:=Filters.GetFiltersName;
  {$ENDIF}
End;

Procedure   TValueViewer.OnFilterChange(Sender : TObject);
Begin
  FilterName:=TComboBox(Sender).Text;
End;

Procedure   TValueViewer.CreateViewer;
Begin
  {$IFNDEF NoFilter}
  FBoxFilters:=TComboBox.Create(FPage);
  FBoxFilters.Parent:=FPage;
  FBoxFilters.Align :=alBottom;
  FBoxFilters.OnChange:=OnFilterChange;
  FBoxFilters.OnDropDown:=OnFilterClick;
  FBoxFilters.Visible:=False;
  {$ENDIF}
End;

Function    TValueViewer.GetActiveItemIndex : integer;
begin
  Result:=-1;
end;

Function    TValueViewer.GetRangeTime : TTime;
begin
  Result:=0;
end;

Function    TValueViewer.GetTimeParameters  : integer;
Begin
  Result:=0;
End;

Procedure   TValueViewer.SetTimeParameters(I : integer);
Begin
End;

Function    TValueViewer.ClientToScreen(P : TPoint) : TPoint;
Begin
  Result:=P;
End;

Function    TValueViewer.GetCurrentTime : TTime;
Begin
  Result:=0;
End;

Procedure   TValueViewer.SetCurrentTime(T : TTime);
Begin
End;

Function    TValueViewer.GetStartTime : TTime;
Begin
  Result:=0;
End;

Procedure   TValueViewer.SetStartTime(T : TTime);
Begin
End;

Procedure   TValueViewer.OnShortLeft(Sender: TObject);
Begin
  SelectTime(GetSelectedTime-Max(1,Round(GetRangeTime/5)));
End;

Procedure   TValueViewer.OnShortRight(Sender: TObject);
Begin
  SelectTime(GetSelectedTime+Max(1,Round(GetRangeTime/5)));
End;

Procedure   TValueViewer.OnLeft(Sender: TObject);
Var
  ST,T,NewT : TTime;
  AI,I    : integer;
  V      : TBaseView;
begin
  ST:=GetSelectedTime;
  if ST=0 then Exit;
  NewT:=0;
  AI:=GetActiveItemIndex;
  if AI<0 then
    For I:=0 to FFilteredContacts.Count-1 do
      Begin
        V:=FFilteredContacts.List[I];
        V.VH.GoToTime(ST);
        if not V.VH.Go(hdNext) then continue;
        T:=V.VH.GetCurrentTime;
        if (T<ST) and (T>NewT) then NewT:=T;
      End
  else
    begin
      V:=FFilteredContacts.List[AI];
      V.VH.GoToTime(ST);
      if not V.VH.Go(hdPrevious) then exit;
      T:=V.VH.GetCurrentTime;
      if (T<ST) and (T>NewT) then NewT:=T;
    end;
  if NewT<ST then SelectTime(NewT);
end;

Procedure   TValueViewer.OnRight(Sender: TObject);
Var
  ST,T,NewT : TTime;
  S      : string;
  AI,I,J    : integer;
  V      : TBaseView;
Begin
  ST:=GetSelectedTime;
  NewT:=Session.ModelManager.Time;
  AI:=GetActiveItemIndex;
  if AI<0 then
    For I:=0 to FFilteredContacts.Count-1 do
      Begin
        V:=FFilteredContacts.List[I];
        J:=V.FindValue(ST,S);
        if J<0 then Continue;
        J:=V.GetValue(J,T,S);
        if J<0 then Continue;
        if T<=ST then V.GetValue(J,T,S);
        if (T>ST) and (T<NewT) then NewT:=T;
      End
  else
    begin
      V:=FFilteredContacts.List[AI];
      J:=V.FindValue(ST,S);
      if J<0 then exit;
      J:=V.GetValue(J,T,S);
      if J<0 then exit;
      if T<=ST then V.GetValue(J,T,S);
      if (T>ST) and (T<NewT) then NewT:=T;
    end;
  if NewT>ST then SelectTime(NewT);
End;

Procedure   TValueViewer.UpdateContacts;
{$IFNDEF NoFilter}
Var
  I : integer;
  V : TBaseView;
{$ENDIF}
Begin
  {$IFNDEF NoFilter}
  FFilteredContacts.Clear;
  if Not Assigned(FFilter) then Exit;
  For I:=0 to FContacts.Count-1 do
    Begin
      V:=TBaseView(FContacts.Items[I]);
      if FFilter.AcceptContact(V.Value) then FFilteredContacts.Add(V);
    End;
  {$ELSE}
  FFilteredContacts.Capacity:=FContacts.Capacity;
  Move(FContacts.List^,FFilteredContacts.List^,FContacts.Capacity);
 {$ENDIF}
End;

Procedure   TValueViewer.AddItem(P : pointer);
Var
  V : TBaseView;
  I : integer;
Begin
  For I:=0 to FContacts.Count-1 do
    if TBaseView(FContacts.List[I]).Value=P then Exit;
  V:=CreateView(P);
  if Assigned(V) then FContacts.Add(V);
  Update;
End;

Procedure   TValueViewer.AddItems(L : TList);
Var
  I : integer;
Begin
  Inc(FLock);
  try
    For I:=0 to L.Count-1 do AddItem(L.List[I]);
  finally
    Dec(FLock);
  end;
  Update;
End;

Function    TValueViewer.Accepted(P : pointer) : boolean;
Begin
  Result:=TObject(P) is TContactModel;
End;

Function    TValueViewer.CreateView(P : pointer) : TBaseView;
Begin
  Result:=TContactView.Create(P);
End;

Function    TValueViewer.GetBaseName : string;
Begin
  Result:='';
End;

Procedure   TValueViewer.OnChangeMaxTime;
Begin
End;

Procedure   TValueViewer.OnActivate;
Begin
  FMenuPopup.OnPopup:=OnPopup;
  With TFormValueViewer(FForm) do
    Begin
      MCViewerType.Visible:=FType in [vtHistory,vtDiagram,vtDSP];
      Case FType of
        vtHistory : MCHistory.Visible:=True;
        vtDiagram : MCDiagram.Visible:=True;
        vtDSP     : MCHistory.Visible:=True;
      End;

      MOutputParameters.OnClick:=OnOutputParameters;
      MLineState       .OnClick:=OnValueState;
      MOutputState     .OnClick:=OnValueState;
      MBothStates      .OnClick:=OnValueState;
      MTimeParameter   .Visible:=True;
      MPS              .OnClick:=OnTimeParameter;
      MNS              .OnClick:=OnTimeParameter;
      MUS              .OnClick:=OnTimeParameter;
      MMS              .OnClick:=OnTimeParameter;
      MSEC             .OnClick:=OnTimeParameter;
      MFromTime        .OnClick:=OnFromTime;
      MFindValue       .OnClick:=OnFindValue;
      MFindNext        .OnClick:=OnFindValueNext;
      MOpenSource      .OnClick:=OnOpenSource;
      MAddLinked       .OnClick:=OnAddLinked;
      MShowFilters     .OnClick:=OnShowFilters;
      MDelete          .OnClick:=OnDelete;
      MSaveAsTest      .OnClick:=OnSaveAsTest;
    End;
End;

Procedure   TValueViewer.OnDeactivate;
Begin
  FMenuPopup.OnPopup:=nil;
End;

Procedure   TValueViewer.Update;
Begin
  if FLock=0 then UpdateContacts;
End;

Procedure   TValueViewer.OnPopup(Sender : TObject);
Begin
  With TFormValueViewer(FForm) do
    Begin
      MShowFilters.Checked:=FBoxFilters.Visible;
      Case ValueState of
        0 : MLineState  .Checked:=True;
        1 : MOutputState.Checked:=True;
        2 : MBothStates .Checked:=True;
      End;
      Case TimeParameters of
        0 : MPS .Checked:=True;
        1 : MNS .Checked:=True;
        2 : MUS .Checked:=True;
        3 : MMS .Checked:=True;
        4 : MSec.Checked:=True;
      End;
      MShowFilters.Checked:=FBoxFilters.Visible;
      {$IFDEF NoFilter}
      MShowFilters.Enabled:=False;
      {$ENDIF}
    End;
End;

Procedure   TValueViewer.OnValueState(Sender : TObject);
Begin
  ValueState:=TMenuItem(Sender).Tag;
  Update;
End;

Procedure   TValueViewer.OnOutputParameters;
Var
  V : TBaseView;
  R : word;
  O : TOutputType;
  I : integer;
  VC : TContactView;
Begin
  V:=GetSelected;
  O:=TOutputType.Create;
  try
    if Assigned(V) then O.Assign(V.GetOutputOptions);
    R:=1;
    TOutputParametersForm.CreateFromOptions(O,R).Release;
    if R=mrAll then
      For I:=0 to FContacts.Count-1 do
        begin
          VC:=FContacts[I];
          O.Dimension:=VC.Contact.Dimension;
          VC.FOutput.Assign(O);
        end
    else
      if Assigned(V) then V.SetOutputOptions(O);
  except
  End;
  Update;
End;

Procedure   TValueViewer.OnTimeParameter;
Begin
  TimeParameters:=TMenuItem(Sender).Tag;
End;

Procedure   TValueViewer.OnFindValue;
Begin
  FFindValue:=InputBinStrParamFromReg('History\Value','History\ValueSys');
  OnFindValueNext(Sender);
End;

Procedure   TValueViewer.OnFindValueNext;
Var
  V : TBaseView;
  T : TTime;
Begin
  V:=GetSelected;
  if Not Assigned(V) then Exit;
  T:=V.FindValueFrom(GetSelectedTime,GetRegStr('History\Value','0',True),StrToIntDef(GetRegStr('History\ValueSys','0',True),2));
  if T>=0 then SelectTime(T)
    else raise Exception.CreateFMT(Ph(phvvValueNotFound),[GetRegStr('History\Value','0',True)+','+GetRegStr('History\ValueSys','0',True)]);
End;

Procedure   TValueViewer.OnOpenSource;
Var V : TBaseView;
Begin
  V:=GetSelected;
  if Not Assigned(V) then Exit;
  V.OpenSource;
End;

Procedure   TValueViewer.OnAddLinked;
Var
  I : integer;
  V : TBaseView;
  L : TList;
Begin
  V:=GetSelected;
  if Not Assigned(V) then Exit;
  L:=V.GetLinked;
  if Not Assigned(L) then Exit;
  try
    For I:=0 to L.Count-1 do L.List[I]:=TContactModel(L.List[I]);
    AddItems(L);
  finally
    L.Free;
  End;
End;

Procedure   TValueViewer.OnDelete;
Var V : TBaseView;
Begin
  V:=GetSelected;
  if Not Assigned(V) then Exit;
  FContacts.FreeItem(V);
  Update;
End;

Procedure   TValueViewer.SaveAsTest(IsCorrect : boolean; const Data : TTestBuilderOptions; aFileName : string);
Var
  I,J    : integer;
  VC     : TContactView;
  GH     : TGroupHistoryGrid;
  S,SS : string;
  Stm    : TNStream;
  T      : TTime;
  CT     : TContactType;
  Function aValid(var S : string) : boolean;
  var I : integer;
  begin
    Result:=False;
    if CompareText(S,'Z')=0 then
      begin S:=RepChar('Z',VC.Contact.Dimension); exit; end;
    if IsCorrect then
      For I:=1 to Length(S) do
         if S[I]='U' then S[I]:='Z';
    For I:=1 to Length(S) do
      if S[I] in ['P','U'] then Exit;
    Result:=True;
  end;
  Procedure aSaveTrace(TraceIndex : integer; const SCommand : string);
  begin
    VC.SetValueState(TraceIndex);
    T:=Data.TimeFrom;
    J:=VC.FindValue(T,S);
    Repeat
      if T>Data.TimeTo then break;
      if aValid(S) then
        begin
          if ValidValue(S) then
            begin
              SS:=IntToStr(VC.FOutput.System);
              S:=VC.ValueToOutputValue(S);
            end else SS:='2';
          Stm.WriteStrOnly(SCommand+' '+S+','+SS+' on '+VC.Contact.Name+' at '+DelayToStrDelay(T)+#13#10);
        end;
      if J<0 then Break;
      J:=VC.GetValue(J,T,S);
    until False;
  end;
  Procedure aSaveBI;
  var
    I,D : integer;
    FLine,FOut,FELine,FEOut : boolean;
    VLast,VCur,VLine,VOut : string;
    HLine,HOut : TBaseHistory;
    TCur,TLine,TOut : TTime;
  begin
    T:=Data.TimeFrom;
    D:=VC.GetDim;

    HLine:=VC.Contact.LineStateHistory;
    HOut :=VC.Contact.OutputStateHistory;

    HLine.Go(hdFirst);
    HOut .Go(hdFirst);

    VOut:=RepChar('Z',D);
    VLine:=VOut;
    SetLength(VCur,D);

    TLine:=0; TOut:=0; VLast:=''; TCur:=0; 
    FLine:=True; FOut:=True; FELine:=True; FEOut:=True;
    repeat
      if FLine and FELine then
        begin
          VLine:=HLine.GetCurrentValue;
          FELine:=HLine.Go(hdNext);
          if not (FELine or FEOut) then break;
          if FLine then TLine:=HLine.GetCurrentTime
            else TLine:=MaxTime;
        end;
      if FOut and FEOut then
        begin
          VOut:=HOut.GetCurrentValue;
          FEOut:=HOut.Go(hdNext);
          if not (FELine or FEOut) then break;
          if FOut then TOut:=HOut.GetCurrentTime
            else TOut:=MaxTime;
        end;
      if TCur=0 then
        if TLine<TOut then TCur:=TLine else TCur:=TOut;
      if TCur<>0 then
        begin
          // Correct changes
          For I:=1 to D do
            if VOut[I]<>'Z' then VCur[I]:='Z' else VCur[I]:=VLine[I];
          // Out test
          if VLast<>VCur then
            begin
              Stm.WriteStrOnly('Set '+VCur+',2 on '+VC.Contact.Name+' at '+DelayToStrDelay(TCur)+#13#10);
              VLast:=VCur;
            end;
        end;
      if TLine<TOut then
        begin
          TCur:=TLine;
          FLine:=True;
          FOut:=not FELine;
        end
      else
        begin
          TCur:=TOut;
          FOut:=True;
          FLine:=(TCur=TLine) or not FEOut;
        end;
    until False;
  end;
Begin
  // Input range
  Stm:=TNStream.Create(aFileName,fmCreate); GH:=nil;
  try
    Stm.WriteStrOnly('; With test file automatically created from '+cProduct+#13#10);
    Stm.WriteStrOnly('; Date: '+DateTimeToStr(Now)+#13#10);
    For I:=0 to FFilteredContacts.Count-1 do
      begin
        VC:=Pointer(FFilteredContacts.List[I]);
        Stm.WriteStrOnly(#13#10'; '+VC.Contact.Name+#13#10);

        CT:=VC.Contact.ContactType;
        if VC.Contact.CorpusModel is TSchemeModel then
          if CT=ctIN then CT:=ctOUT
            else
          if CT=ctOUT then CT:=ctIN;

        Case CT of
          ctIN  : aSaveTrace(0,'Set ');
          ctOUT : aSaveTrace(1,'Diff');
          ctBI  :
            begin
              aSaveBI;
              aSaveTrace(1,'Diff');
            end;
        end;
      end;
  finally
    GH.Free; Stm.Free;
  End;
end;

Procedure   TValueViewer.OnSaveAsTest;
var
  FShift : boolean;
  FileName : string;
  D : TTestBuilderOptions;
Begin
  // Input range
  D.TimeFrom:=1000; D.TimeTo:=Session.Modelmanager.Time;
  D.CorrectBIState:=True;
  D.TimeBefore:=0;
  D.TimeAfter:=0;
  FShift:=ShiftState;
  TFormTestBuilder.Create_(D).Release;
  // Init file
  if Not ChooseFile(CStrToStr(Ph(phSave)+' '+IntToStr(Byte(FShift))),Ph(phTestFileExtension),'*.tst',FileName,False) then Exit;
  SaveAsTest(fShift,D,FileName);
  if MyMessageDlg(Format(Ph(phIsOpenFile),[FileName]),mtInformation,[mbYes,mbNo],0)=mrYes then
    TextManager.OpenFromFile(FileName);
End;

Procedure   TValueViewer.OnShowFilters(Sender : TObject);
Begin
  FBoxFilters.Visible:=Not FBoxFilters.Visible;
End;

Procedure   TValueViewer.LoadPhrase;
Begin
  FPage.Caption:=Name;
End;

Procedure   TValueViewer.UpdateCopy(C : TBaseViewer);
Var
  I : integer;
  CC : TValueViewer absolute C;
Begin
  Inherited;
  FContacts.FreeAll;
  For I:=0 to CC.FContacts.Count-1 do FContacts.Add(CC.FContacts.List[I]);
  CC.FContacts.Clear;
  FilterName:=CC.FilterName;
  FValueState:=CC.ValueState;
  UpdateContacts;
  SetStartTime(CC.GetStartTime);
End;

Procedure   TValueViewer.OnMovedEvent(Sender: TObject; FromIndex, ToIndex: longint);
Begin
  FromIndex:=FContacts.IndexOf(FFilteredContacts.List[FromIndex]);
  ToIndex:=FContacts.IndexOf(FFilteredContacts.List[ToIndex]);
  FContacts.Move(FromIndex,ToIndex);
  UpdateContacts;
End;

//////////////////// THistoryViewer ////////////////////
Constructor THistoryViewer.CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
Begin
  Inherited;
  FValueState:=DSK.ReadInteger(Prefix+'ValueState',FValueState);
  if FType<>vtNothing then Exit;
  FType:=vtHistory;
  CreateViewer;
  if Assigned(HG) then
    Begin
      HG.Rem:=DSK.ReadInteger(Prefix+'Rem',HG.Rem);
      HG.TopTime:=DSK.ReadTime(Prefix+'TopTime',0);
      HG.NeedCheckName:=DSK.ReadBoolean(Prefix+'NeedCheckName',HG.NeedCheckName);
      {$IFNDEF NoFilter}
      FilterName         :=DSK.ReadString(Prefix+'Filter','');
      FBoxFilters.Visible:=DSK.ReadBoolean(Prefix+'FilterVisible',FBoxFilters.Visible);
      {$ENDIF}
    End;
End;

Procedure   THistoryViewer.SaveAsString(Prefix : string; DSK : TSectionStrings);
Begin
  Inherited;
  if Not Assigned(HG) then Exit;
  DSK.WriteInteger(Prefix+'Rem',HG.Rem);
  DSK.WriteTime(Prefix+'TopTime',HG.TopTime);
  DSK.WriteBoolean(Prefix+'NeedCheckName',HG.NeedCheckName);
  DSK.WriteString(Prefix+'Class','History');
  {$IFNDEF NoFilter}
  DSK.WriteString(Prefix+'Filter',FilterName);
  DSK.WriteBoolean(Prefix+'FilterVisible',FBoxFilters.Visible);
  {$ENDIF}
End;

Function    THistoryViewer.GetSelected : TBaseView;
Begin
  if Assigned(HG) then Result:=Pointer(HG.Selected) else Result:=nil;
End;

Function    THistoryViewer.GetSelectedTime : TTime;
Begin
  if Assigned(HG) then Result:=HG.SelectedTime else Result:=0;
End;

Procedure   THistoryViewer.SelectTime(T : TTime);
Begin
  if Not Assigned(HG) then Exit;
  HG.TopTime:=T;
  HG.Row:=1;
End;

Procedure   THistoryViewer.OnActivate;
Begin
  Inherited;
  if Not Assigned(HG) then Exit;
  FForm.PopupMenu:=FMenuPopup;
//  HG.PopupMenu:=FMenuPopup;
  Update;
End;

Function    THistoryViewer.ClientToScreen(P : TPoint) : TPoint;
Begin
  Result:=HG.ClientToScreen(P);
End;

Procedure   THistoryViewer.CreateViewer;
Var
  SB : TLongScrollBar;
Begin
  if FType=vtHistory then
    Begin
      FPage.Tag:=Integer(Self);
      FPage.Caption:=GetName;

      SB:=TLongScrollBar.Create(FPage);
      SB.Parent :=FPage;
      SB.Align  :=alRight;
      SB.TabStop:=False;
      SB.Kind   :=sbVertical;
      SB.Width  :=16;

      HG:=THistoryGrid.Create(FPage);
      HG.Parent:=FPage;
      HG.Align :=alClient;
      HG.VScrollBar:=SB;
      HG.Values:='01UZP';
      HG.OnDblClick:=HGDblClick;
      HG.OnMouseMove:=OnMouseMove;
      HG.OnDragDrop:=OnDragDrop;
      HG.OnDragOver:=OnDragOver;
      HG.OnMouseDown:=HGMouseDown;
      HG.OnColumnMoved:=OnMovedEvent;
      HG.Loaded;

      OnChangeMaxTime;
      Update;
    End;
  Inherited;
End;

Function    THistoryViewer.GetBaseName : string;
Begin
  if IsLanguageLoaded then Result:=Ph(phvvHistory)
    else Result:='History';
End;

Procedure   THistoryViewer.Update;
Begin
  Inherited;
  if Not Assigned(HG) then Exit;
  HG.Lock;
  try
    HG.Clear;
    HG.AddContacts(FFilteredContacts);
    HG.MaxTime:=Session.ModelManager.Time;
  finally
    HG.UnLock;
  End;
End;

Function   THistoryViewer.GetTimeParameters : integer;
Begin
  if Assigned(HG) then Result:=HG.Rem else Result:=0;
End;

Function    THistoryViewer.GetActiveItemIndex : integer;
begin
  Result:=HG.Col;
end;

Procedure  THistoryViewer.SetTimeParameters(I : integer);
Begin
  if Assigned(HG) then HG.Rem:=I;
End;

Procedure  THistoryViewer.HGDblClick(Sender: TObject);
Var aCol, aRow : integer;
begin
  HG.MouseToCell(FMousePosition.X,FMousePosition.Y,aCol,aRow);
  if aCol>0 then
    begin
      HG.NeedCheckName:=Not HG.NeedCheckName;
      Update;
      Exit;
    end;
  if aRow<1 then Exit;
  Options.AnalyseTime:=HG.Times[aRow-1];
end;

Procedure THistoryViewer.HGMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var
  P : TGridRect;
begin
  HG.MouseToCell(X,Y,P.Left,P.Top);
  if (P.Left>0) and (P.Top>0) then
    Begin
      P.Right:=P.Left; P.Bottom:=P.Top;
      HG.Selection:=P;
    End;
end;

//////////////////// TDiagramViewer ////////////////////
Constructor TDiagramViewer.CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
Begin
  if FType=vtNothing then FType:=vtDiagram;
  Inherited;
  if FType<>vtDiagram then Exit;
  CreateViewer;
  DV.RangeTime:=DSK.ReadTime(Prefix+'Range',DV.RangeTime);
  DV.StartTime:=DSK.ReadTime(Prefix+'TopTime',DV.StartTime);
  DV.RangeTime:=DSK.ReadTime(Prefix+'RangeTime',DV.RangeTime);
  TN.CurrentTime:=DV.StartTime;
  TR.Count    :=DSK.ReadInteger(Prefix+'StepCount',TR.Count);
  {$IFNDEF NoFilter}
  FilterName         :=DSK.ReadString(Prefix+'Filter','');
  if Assigned(FBoxFilters) then
    FBoxFilters.Visible:=DSK.ReadBoolean(Prefix+'FilterVisible',FBoxFilters.Visible);
  {$ENDIF}
End;

Procedure   TDiagramViewer.SaveAsString(Prefix : string; DSK : TSectionStrings);
Begin
  Inherited;
  DSK.WriteTime(Prefix+'TopTime',DV.StartTime);
  DSK.WriteTime(Prefix+'RangeTime',DV.RangeTime);
  DSK.WriteInteger(Prefix+'StepCount',TR.Count);
  DSK.WriteString (Prefix+'Class'     ,'Diagram');
  {$IFNDEF NoFilter}
  DSK.WriteString(Prefix+'Filter',FilterName);
  DSK.WriteBoolean(Prefix+'FilterVisible',FBoxFilters.Visible);
  {$ENDIF}
End;

Function    TDiagramViewer.GetSelected : TBaseView;
Begin
  if Assigned(DV) then Result:=Pointer(DV.Selected) else Result:=nil;
End;

Function    TDiagramViewer.GetSelectedTime : TTime;
Begin
  if Assigned(DV) then Result:=DV.StartTime else Result:=0;
End;

Procedure   TDiagramViewer.SelectTime(T : TTime);
Begin
  if Assigned(DV) then DV.StartTime:=T;
End;

Procedure   TDiagramViewer.OnActivate;
Begin
  Inherited;
  if Not Assigned(DV) then Exit;
  FForm.PopupMenu:=FMenuPopup;
//  DV.PopupMenu:=FMenuPopup;
  Update;
End;

Function    TDiagramViewer.ClientToScreen(P : TPoint) : TPoint;
Begin
  Result:=DV.ClientToScreen(P);
End;

Function    TDiagramViewer.GetCurrentTime : TTime;
Begin
  Result:=DV.CurrentTime;
End;

Procedure   TDiagramViewer.SetCurrentTime(T : TTime);
Begin
  DV.CurrentTime:=T;
End;

Function    TDiagramViewer.GetRangeTime : TTime;
begin
  Result:=DV.RangeTime;
end;

Function    TDiagramViewer.GetStartTime : TTime;
Begin
  Result:=DV.StartTime;
End;

Procedure   TDiagramViewer.SetStartTime(T : TTime);
Begin
  DV.StartTime:=T;
End;

Function    TDiagramViewer.GetActiveItemIndex : integer;
begin
  result:=DV.Row;
end;

Procedure   TDiagramViewer.CreateViewer;
Var
  P  : TPanel;
Begin
  if FType=vtDiagram then
    Begin
      FPage.Tag:=Integer(Self);
      FPage.Caption:=GetName;

      P:=TPanel.Create(FPage);
      P.Parent:=FPage;
      P.Align:=alTop;
      P.BevelInner:=bvNone;
      P.BevelOuter:=bvNone;
      P.Height:=40;

      LabelTime:=TLabel.Create(FPage);
      LabelTime.Parent:=P;
      LabelTime.BoundsRect:=Rect(80,1,100,18);
      LabelTime.Caption:='0 ps';

      LabelValue:=TLabel.Create(FPage);
      LabelValue.Parent:=P;
      LabelValue.BoundsRect:=Rect(196,1,206,18);
      LabelValue.Caption:='0';

      TR:=TTimeRuler.Create(FPage);
      TR.Parent     :=FPage;
      TR.Height     :=25;
      TR.Count      :=3;
      TR.Top        :=P.Height-TR.Height;

      TN:=TTimeNavigator.Create(FPage);
      TN.Parent     :=FPage;
      TN.Align      :=alBottom;
      TN.AutoSend   :=True;
      TN.Step       :=1;
      TN.Flat       :=False;

      TN.OnSend:=TNSend;
      TN.OnLeft:=OnLeft;
      TN.OnRight:=OnRight;
      TN.OnShortLeft:=OnShortLeft;
      TN.OnShortRight:=OnShortRight;

      DV:=DiagramViewer.TDiagramViewer.Create(FPage);
      DV.Parent     :=FPage;
      DV.CellHeight :=18;
      DV.TimeRuler  :=TR;
      DV.OnChange   :=DVOnChange;
      DV.OnMouseMove:=DV.OnMouseMove;
      DV.OnDragDrop :=OnDragDrop;
      DV.OnDragOver_:=OnDragOver;
      DV.Align      :=alClient;
      DV.OnDblClick :=DVDblClick;
      DV.TabOrder   :=0;
      TR.Left       :=DV.ColWidths[0]+3;

      DV.Loaded;
      OnChangeMaxTime;

      Update;
      DV.RangeTime  :=Session.ModelManager.Time;
    End;
  Inherited;
End;

Procedure   TDiagramViewer.DVDblClick(Sender: TObject);
begin
  TimeCommander.SendedTime:=DV.CurrentTime;
end;

Function    TDiagramViewer.GetBaseName : string;
Begin
  if IsLanguageLoaded then Result:=Ph(phvvDiagram)
    else Result:='Diagram';
End;

Procedure   TDiagramViewer.Update;
Begin
  Inherited;
  if Not Assigned(DV) then Exit;
  if Session=nil then exit;
  DV.Lock;
  try
    DV.Clear;
    DV.AddContacts(FFilteredContacts);
    DV.MaxTime:=Session.ModelManager.Time;
    TN.MaxTime:=Session.ModelManager.Time;
  finally
    DV.UnLock;
  End;
End;

procedure   TDiagramViewer.TNSend(Sender: TObject);
begin
  if DV.StartTime<>TN.CurrentTime then DV.StartTime:=TN.CurrentTime;
end;

procedure   TDiagramViewer.DVOnChange(Sender: TObject);
Var
  VC : TBaseView;
  S  : string;
Begin
  TN.CurrentTime:=DV.StartTime;
  // Update time info
  LabelTime.Caption:=DelayToStrDelayPoint(DV.CurrentTime,False);
  // Update value info
  VC:=GetSelected;
  if Assigned(VC) then
    Begin
      S:='';
      VC.FindValue(DV.CurrentTime,S);
      LabelValue.Caption:=VC.GetName+'='+VC.ValueToOutputValue(S);
    End
  else
    LabelValue.Caption:='';
end;

Procedure   TDiagramViewer.LoadPhrase;
Begin
  Inherited;
  TN.LoadPhrase;
End;

Procedure   TDiagramViewer.UpdateCopy(C : TBaseViewer);
Begin
  Inherited;
  DV.RangeTime:=TDiagramViewer(C).DV.RangeTime;
End;

//////////////////// TDSPViewer ////////////////////
Constructor TDSPViewer.CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
Begin
  FType:=vtDSP;
  Inherited;
  CreateViewer;
  DSP.LoadDesktop(DSK);
  {$IFNDEF NoFilter}
  FilterName         :=DSK.ReadString(Prefix+'Filter','');
  if Assigned(FBoxFilters) then
    FBoxFilters.Visible:=DSK.ReadBoolean(Prefix+'FilterVisible',FBoxFilters.Visible);
  {$ENDIF}
End;

Procedure   TDSPViewer.SaveAsString(Prefix : string; DSK : TSectionStrings);
Begin
  Inherited;
  DSP.SaveDesktop(DSK);
  DSK.WriteString (Prefix+'Class'     ,'DSP');
  {$IFNDEF NoFilter}
  DSK.WriteString(Prefix+'Filter',FilterName);
  DSK.WriteBoolean(Prefix+'FilterVisible',FBoxFilters.Visible);
  {$ENDIF}
End;

Procedure   TDSPViewer.OnActivate;
Begin
  Inherited;
  if Not Assigned(DSP) then Exit;
  FForm.PopupMenu:=Self.FMenuPopup;
//  DSP.PopupMenu:=Self.FMenuPopup;
  Update;
End;

Procedure   TDSPViewer.CreateViewer;
Begin
  if FType=vtDSP then
    Begin
      FPage.Tag:=Integer(Self);
      FPage.Caption:=GetName;

      TN:=TTimeNavigator.Create(FPage);
      TN.Parent     :=FPage;
      TN.Align      :=alBottom;
      TN.AutoSend   :=True;
      TN.Step       :=1;
      TN.Flat       :=False;

      TN.OnSend:=TNSend;
      TN.OnLeft:=OnLeft;
      TN.OnRight:=OnRight;
      TN.OnShortLeft:=OnShortLeft;
      TN.OnShortRight:=OnShortRight;

      DSP:=TDSPPanel.Create(FPage);
      DSP.Parent:=FPage;
      DSP.Align:=alClient;
      DSP.OnGetPhrase:=GetPhrase;
      DSP.OnChange:=DSPOnChange;
      DSP.Loaded;

      OnChangeMaxTime;
      Update;
    End;
  Inherited;
End;

Function    TDSPViewer.GetBaseName : string;
Begin
  if IsLanguageLoaded then Result:=Ph(phvvDSP)
    else Result:='DSP';
End;

Procedure   TDSPViewer.OnChangeMaxTime;
Begin
End;

Procedure   TDSPViewer.Update;
Begin
  Inherited;
  if Not Assigned(DSP) then Exit;
  DSP.Lock;
  try
    DSP.Clear;
    DSP.AddContacts(FFilteredContacts);
    DSP.HChart.MaxTime:=Session.ModelManager.Time;
    TN.MaxTime:=Session.ModelManager.Time;
  finally
    DSP.UnLock;
  End;
End;

Function    TDSPViewer.GetCurrentTime : TTime;
Begin
  Result:=DSP.HChart.CurrentTime;
End;

Procedure   TDSPViewer.SetCurrentTime(T : TTime);
Begin
  DSP.HChart.CurrentTime:=T;
End;

Function    TDSPViewer.GetStartTime : TTime;
Begin
  Result:=DSP.HChart.StartTime;
End;

Procedure   TDSPViewer.SetStartTime(T : TTime);
Begin
  DSP.HChart.StartTime:=T;
End;

procedure   TDSPViewer.TNSend(Sender: TObject);
begin
  if DSP.HChart.StartTime<>TN.CurrentTime then DSP.HChart.StartTime:=TN.CurrentTime;
end;

Procedure   TDSPViewer.LoadPhrase;
Begin
  Inherited;
  DSP.LoadPhrase;
  TN.LoadPhrase;
End;

Function    TDSPViewer.GetPhrase(Sender: TObject; Index: Integer): string;
Begin
  Result:=dspGetPhrase(Index);
End;

Function    TDSPViewer.GetSelected : TBaseView;
Begin
  Result:=nil;
  if Assigned(DSP) then
    try Result:=DSP.HChart.Contacts[DSP.HChart.ActiveContact];
    except end;
End;

Function   TDSPViewer.GetSelectedTime : TTime;
Begin
  if Assigned(DSP) then Result:=DSP.HChart.StartTime else Result:=0;
End;

Procedure  TDSPViewer.SelectTime(T : TTime);
Begin
  if Assigned(DSP) then DSP.HChart.StartTime:=T;
End;

Function   TDSPViewer.GetTimeParameters : integer;
Begin
  if Assigned(DSP) then Result:=DSP.StrRem else Result:=0;
End;

Procedure  TDSPViewer.SetTimeParameters(I : integer);
Begin
  if Assigned(DSP) then DSP.StrRem:=I;
End;

Procedure  TDSPViewer.DSPOnChange(Sender: TObject);
Begin
  TN.CurrentTime:=DSP.HChart.StartTime;
End;

//////////////////// TMemoryViewer ////////////////////
Destructor  TMemoryViewer.Destroy;
Begin
  try if Assigned(FCorpus) then SaveDesktop(FCorpus.ModelingStates,True);
  except end;
  Inherited;
End;
Constructor TMemoryViewer.Create(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu);
Begin
  Inherited Create(aForm,aPage,aMenuDragDrop,aMenuPopup);
  FType:=vtMemory;
End;
Constructor TMemoryViewer.CreateFromString(aForm : TForm; aPage : TTabSheet; aMenuDragDrop,aMenuPopup : TPopupMenu; Prefix : string; DSK : TSectionStrings);
Begin
  Inherited CreateFromString(aForm,aPage,aMenuDragDrop,aMenuPopup,Prefix,DSK);
  FType:=vtMemory;
  CreateViewer;
  FCorpus:=Session.Model.FindCorpusByPathString(DSK.ReadString(Prefix+'Corpus',''));
  if Not Assigned(FCorpus) then Abort;
  FMemoryID:=DSK.ReadInteger(Prefix+'MemID',FMemoryID);
  LoadDesktop(DSK,False);
  Update;
End;
Procedure   TMemoryViewer.SaveAsString(Prefix : string; DSK : TSectionStrings);
Begin
  Inherited SaveAsString(Prefix,DSK);
  DSK.WriteString(Prefix+'Corpus',FCorpus.GetPathAsString);
  DSK.WriteInteger(Prefix+'MemID',FMemoryID);
  DSK.WriteString (Prefix+'Class','Memory');
  SaveDesktop(DSK,False);
End;

Procedure   TMemoryViewer.LoadDesktop(DSK : TSectionStrings; IsSection : boolean);
Begin
  if IsSection then DSK.ReadSection('Memory'+IntToStr(FMemoryID),nil);
  FDump.AutoColCount   :=DSK.ReadBoolean('CheckAutoCol'  , FDump.AutoColCount);
  FDump.ZeroVisible    :=DSK.ReadBoolean('CheckHideZero' , FDump.ZeroVisible);
  FPanelInfo.Visible   :=DSK.ReadBoolean('ShowParameters', FPanelInfo.Visible);
  FDump.StartAddress   :=DSK.ReadInteger('StartAddr'     , FDump.StartAddress);
  FBitPerWord.Position :=DSK.ReadInteger('BitPerWord'    , FBitPerWord.Position);
  FDump.ColCount       :=DSK.ReadInteger('ColumnsCount'  , FDump.ColCount);
  FDump.AddressNotation:=DSK.ReadInteger('AddrSystem'    , FDump.AddressNotation);
  FDump.DataNotation   :=DSK.ReadInteger('DataSystem'    , FDump.DataNotation);

  FDump           .BitsInCell:=FBitPerWord.Position;
  FColumnsCount   .Position :=FDump.ColCount-1;
  FAddressNotation.Position :=FDump.AddressNotation;
  FDataNotation   .Position :=FDump.DataNotation;

  FCheckAC.Checked:=FDump.AutoColCount;
  FCheckHZ.Checked:=not FDump.ZeroVisible;
End;

Procedure   TMemoryViewer.SaveDesktop(DSK : TSectionStrings; IsSection : boolean);
Begin
  if IsSection then DSK.Clear;
  DSK.WriteInteger('StartAddr'     , FDump.StartAddress);
  DSK.WriteInteger('BitPerWord'    , FBitPerWord.Position);
  DSK.WriteInteger('ColumnsCount'  , FDump.ColCount);
  DSK.WriteInteger('AddrSystem'    , FDump.AddressNotation);
  DSK.WriteInteger('DataSystem'    , FDump.DataNotation);
  DSK.WriteBoolean('CheckAutoCol'  , FCheckAC  .Checked);
  DSK.WriteBoolean('CheckHideZero' , not FCheckHZ  .Checked);
  DSK.WriteBoolean('ShowParameters', FPanelInfo.Visible);
  if IsSection then DSK.WriteSection('Memory'+IntToStr(FMemoryID),nil);
End;

Procedure   TMemoryViewer.SetMemory(aCorpus : TDLLLinker; aMemoryID : integer);
Begin
  FCorpus:=aCorpus;
  MemoryID:=aMemoryID;

  Update;
End;

Procedure   TMemoryViewer.AddItem(P : pointer);
Begin
End;

Procedure   TMemoryViewer.AddItems(L : TList);
Begin
End;

Function    TMemoryViewer.Accepted(P : pointer) : boolean;
Begin
  Result:=False;
End;

Procedure   TMemoryViewer.CreateViewer;
Const
  cHeight     =  21;
  cLabelLeft  =   8;
  cLabelWidth =  90;
  cEditLeft   = 100;
  cEditWidth  =  56;
Var
  aTop : integer;
  aOpt : TDrGridOptions;
  Function aCreateInput(Text : string; Min,Max : integer; OnChange : TNotifyEvent) : TUpDown;
  Var
    L : TLabel;
    E : TEdit;
  Begin
    Result:=TUpDown.Create(FPage);
    Result.Parent:=FPanelInfo;
    Result.SetBounds(cEditLeft+cEditWidth-Result.Width,aTop,Result.Width,cHeight);
    Result.Min:=Min; Result.Max:=Max;
    Result.Position:=Result.Position;

    E:=TEdit.Create(FPage);
    E.Parent:=FPanelInfo;
    E.SetBounds(cEditLeft,aTop,cEditWidth-Result.Width,cHeight);
    Result.Associate:=E;
    E.OnChange:=OnChange;

    L:=TLabel.Create(FPage);
    L.Parent:=FPanelInfo;
    L.AutoSize:=False;
    L.Alignment:=taRightJustify;
    L.SetBounds(cLabelLeft,aTop+3,cLabelWidth,cHeight-3);
    L.FocusControl:=Result;
    L.Caption:=Text;

    Result.Tag:=Integer(L);

    Inc(aTop,cHeight+2);
  End;
  Function aCreateCheck(Text : string; OnChange : TNotifyEvent) : TCheckBox;
  Begin
    Result:=TCheckBox.Create(FPage);
    Result.Parent:=FPanelInfo;
    Result.BoundsRect:=Rect(cLabelLeft,aTop,cEditLeft+cEditWidth,aTop+cHeight);
    Result.Caption:=Text;
    Result.OnClick:=OnChange;
    Inc(aTop,cHeight+2);
  End;
Begin
  FPage.Tag:=Integer(Self);

  FDump:=TDumpBrowser.Create(FPage);
  FDump.Parent:=FPage;
  FDump.Align :=alClient;
  FDump.OnRead:=OnDumpBrowserRead;
  FDump.OnWrite:=OnDumpBrowserWrite;
  FDump.AutoColCount:=True;
  aOpt:=FDump.Options;
  Include(aOpt,doEditing);
  FDump.Options:=aOpt;

  FDump.AutoColCount   :=True;
  FDump.ZeroVisible    :=False;
  FDump.StartAddress   :=0;
  FDump.ColCount       :=8;
  FDump.AddressNotation:=16;
  FDump.DataNotation   :=16;

  FPanelInfo:=TPanel.Create(FPage);
  FPanelInfo.Parent:=FPage;
  FPanelInfo.Align:=alRight;
  FPanelInfo.Width:=160;

  aTop:=8;

  FBitPerWord     :=aCreateInput('Bit per word'    ,1,16384,OnChangeBitPerWord);
  FColumnsCount   :=aCreateInput('Columns count'   ,2,1024,OnChangeColumnsCount);
  FAddressNotation:=aCreateInput('Address notation',2,256,OnChangeAddressNotation);
  FDataNotation   :=aCreateInput('Data notation'   ,2,256,OnChangeDataNotation);
  FCheckAC        :=aCreateCheck('Auto size column',OnChangeAutoColumns);
  FCheckHZ        :=aCreateCheck('Hide zero',OnChangeHideZero);

  FBitPerWord.Position :=8;

  FPage.Caption:=GetName;

  OnChangeMaxTime;
  Update;
End;

Function    TMemoryViewer.GetBaseName : string;
Begin
  if IsLanguageLoaded then Result:=Ph(phvvMemory)
    else Result:='Memory';
  if Assigned(FMem) then Result:=Result+': '+FMem.fName;
End;

Procedure   TMemoryViewer.OnChangeMaxTime;
Begin
  if Assigned(FCorpus) then
    TCorpusModel(FCorpus).ClearMemSrcView;
End;

Procedure   TMemoryViewer.OnActivate;
Begin
  if Not Assigned(FDump) then Exit;
  FForm.PopupMenu:=FMenuPopup;
//  FDump.PopupMenu:=FMenuPopup;
  FMenuPopup.OnPopup:=OnPopup;
  With TFormValueViewer(FForm) do
    Begin
      MShowParameters.OnClick:=OnShowParameters;
      MMFromAddress.OnClick:=OnFromAddress;
      MFixedType.OnClick:=OnFixedType;
    End;
  Update;
End;

Procedure   TMemoryViewer.OnDeactivate;
Begin
  FMenuPopup.OnPopup:=nil;
End;

Procedure   TMemoryViewer.Update;
Begin
  SetName(FUserName);
  if Not Assigned(FDump) then Exit;
  if Not Assigned(FCorpus) then Exit;
  MemoryID:=FMemoryID;
  if Not Assigned(FMem) then Exit;
  FDump.MemSize:=FMem.BitSize;
  FDump.Refresh;
End;

Procedure   TMemoryViewer.LoadPhrase;
Begin
  TLabel(FBitPerWord     .Tag).Caption:=Ph(phvvBitPerWord     );
  TLabel(FColumnsCount   .Tag).Caption:=Ph(phvvColumnsCount   );
  TLabel(FAddressNotation.Tag).Caption:=Ph(phvvAddressNotation);
  TLabel(FDataNotation   .Tag).Caption:=Ph(phvvDataNotation   );
  FCheckAC                    .Caption:=Ph(phvvAutoColumns    );
  FCheckHZ                    .Caption:=Ph(phvvHideZero       );
End;

Procedure   TMemoryViewer.OnChangeBitPerWord(Sender : TObject);
Begin
  FDump.BitsInCell:=FBitPerWord.Position;
End;

Procedure   TMemoryViewer.OnChangeColumnsCount(Sender : TObject);
Begin
  FDump.ColCount:=FColumnsCount.Position+1;
End;

Procedure   TMemoryViewer.OnChangeAddressNotation(Sender : TObject);
Begin
  FDump.AddressNotation:=FAddressNotation.Position;
End;

Procedure   TMemoryViewer.OnChangeDataNotation(Sender : TObject);
Begin
  FDump.DataNotation:=FDataNotation.Position;
End;

Procedure   TMemoryViewer.OnChangeAutoColumns(Sender : TObject);
Begin
  FDump.AutoColCount:=FCheckAC.Checked;
  OnChangeColumnsCount(Sender);
End;

Procedure   TMemoryViewer.OnChangeHideZero(Sender : TObject);
Begin
  FDump.ZeroVisible:=FCheckHZ.Checked;
End;

Procedure   TMemoryViewer.SetMemoryID(I : integer);
Begin
  FMemoryID:=I;
  FMem:=FCorpus.Mems[I];
End;

Function    TMemoryViewer.OnDumpBrowserRead(Addr, Count: Cardinal): String;
Begin
  try
    if Assigned(FMem) then
      Begin
        SetLength(Result,Count);
        FMem.SetViewTime(TimeCommander.SendedTime,0);
        FMem.ReadBitsStrTraced(Addr,Count,PChar(Result))
      End
    else
      Result:=RepChar('0',Count);
  except
    Result:='';
  End;
End;

Procedure   TMemoryViewer.OnDumpBrowserWrite(Addr, Count: Cardinal; Value: String);
Begin
  if Not Assigned(FCorpus) then Exit;
  FMem.WriteStr(Addr,Length(Value),PChar(Value));
  SendAppMessage(cmReDraw,0);
End;

Procedure   TMemoryViewer.OnPopup(Sender : TObject);
Begin
  TFormValueViewer(FForm).MShowParameters.Checked:=FPanelInfo.Visible;
End;

Procedure   TMemoryViewer.OnShowParameters(Sender : TObject);
Begin
  FPanelInfo.Visible:=Not FPanelInfo.Visible;
End;

Procedure   TMemoryViewer.OnFromAddress(Sender : TObject);
Begin
  FDump.FindAddress(CompToInt(InputAddress));
End;

Procedure   TMemoryViewer.OnFixedType(Sender : TObject);
Begin
  {$IFNDEF NewWInter}
  {$IFDEF WithWinter}
  Options.EnableWinterWindows:=True;
  WISupport.OpenWinterMemoryWindow(nil,0,TDLLLinker(FCorpus),FMemoryID,FDump.BitsInCell);
  {$ENDIF}
  {$ENDIF}
End;

Procedure   TMemoryViewer.UpdateCopy(C : TBaseViewer);
Var CC : TMemoryViewer absolute C;
Begin
  Inherited;
  SetMemory(CC.FCorpus,CC.MemoryID);
  FBitPerWord.Position:=CC.FBitPerWord.Position; OnChangeBitPerWord(Self);
  FColumnsCount.Position:=CC.FColumnsCount.Position; OnChangeColumnsCount(Self);
  FAddressNotation.Position:=CC.FAddressNotation.Position; OnChangeAddressNotation(Self);
  FDataNotation.Position:=CC.FDataNotation.Position; OnChangeDataNotation(Self);
  FCheckAC.Checked:=CC.FCheckAC.Checked; OnChangeAutoColumns(Self);
  FCheckHZ.Checked:=CC.FCheckHZ.Checked; OnChangeHideZero(Self);
End;

end.
