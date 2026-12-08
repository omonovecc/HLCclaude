unit UMessageWindow;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, Math,
  UHelp, UFormCascade, IntTypesExt, IntTypes,
  {$IFDEF Debug}
  MemoryWizard,
  {$ENDIF}
  EnvOptionsForm, USections, USecConsts, UFormDesktop, UConsts, USystem, UMessageView;

type
  ECompileError = class;
  TMessageType = (erWarning,erError,erRTError,erNone);

  TMessageItem = class;
  TMessageObject = class;

  TMessageWindow = class(TForm)
    MessageList: TListBox;
    StatusBar: TStatusBar;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure MessageListDblClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    FCI      : IFormControl;
    Bonus : array[0..3] of integer;
    MaxWidth : integer;
  public
    LockShow : boolean;
    property Errors: integer read Bonus[1];
    function Empty : boolean;
    function FirstErrorMessage : string;
    { Public declarations }
    procedure AddMessage(Item : TMessageItem);
    Procedure AddEditorMessage(aMessageType : TMessageType;  aText : string;
      aProjectName,aFileName,aName : string; aPosition : TPoint;
      aHelpCtx : longint);
    Procedure AddDebugMessage(aMessageType : TMessageType;  aText : string;
      aProjectName,aFileName,aName : string; aPosition : TPoint;
      aTime : TTime; aSchemeModel : Pointer; aHelpCtx : longint);
    Procedure AddTextMessage(aMessageType : TMessageType; aText : string;
      aPosition : TPoint; aTime : TTime; aHelpCtx : longint);
    Procedure AddTextFileMessage(aMessageType : TMessageType; aFileName,aText : string;
      aPosition : TPoint; aTime : TTime; aHelpCtx : longint);
    Procedure AddStrMessage(aMessageType : TMessageType; aText : string; aHelpCtx : longint);
    Procedure AddExceptionMessage(E : ECompileError);
    Procedure DeleteMessage(Item : TMessageObject);
    Procedure Clear;
    Procedure Draw;
    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
    Procedure CheckWidth(const S : string);
    procedure ReSize(I : integer);
  end;

  TMessageObject = class{$IFDEF Debug}(TBase){$ENDIF}
    HelpCtx                        : longint;
    Function  IndexOf(MW : TMessageWindow) : integer;
    Procedure Activate(MW : TMessageWindow); Virtual; Abstract;
    // Для изменения Capation
    //   Получить индекс через IndexOf
    //   MW.MessageList.Items[Index]:='New caption'
  End;

  TMessageItem = class(TMessageObject)
  private
    Text,ProjectName,FileName,Name : string;
    MessageType                    : TMessageType;
    Position                       : TPoint;
    Time                           : TTime;
    SchemeModel                    : Pointer;
    Function GetCaption : string;
  public
    property Caption : string read GetCaption;
    property Type_ : TMessageType read MessageType;
    Constructor CreateEditor(aMessageType : TMessageType; aText : string;
      aProjectName,aFileName,aName : string; aPosition : TPoint;
      aHelpCtx : longint);
    Constructor CreateDebug(aMessageType : TMessageType; aText : string;
      aProjectName,aFileName,aName : string; aPosition : TPoint;
      aTime : TTime; aSchemeModel : Pointer;
      aHelpCtx : longint);
    Procedure   Activate(MW : TMessageWindow); Override;
  End;

  ECompileError = class(Exception)
    MessageType               : TMessageType;
    HelpCtx                   : longint;
    ProjectName,FileName,Name : string;
    Position                  : TPoint;

    Constructor Create(aMessageType : TMessageType; aText : string;
      aProjectName,aFileName,aName : string; aPosition : TPoint;
      aHelpCtx : longint);
  End;

Function HelpCtxToHelpName(I : integer) : string;
Function MessageToStr(aMessage : TMessageType) : string;
Function IntToMessage(I : integer) : TMessageType;
Function MessageToInt(aMessage : TMessageType) : integer; 

var
  MessageWindow: TMessageWindow;

implementation

Uses
  uDesktop,
  UCMConsts,
  {$IFNDEF NoEditor}
  UDeviceEditor,
  {$ENDIF}
  {$IFNDEF NoModeling}
  UDebug, 
  {$ENDIF}
  ModelingSession, TimeNavigatorForm,
  ULanguage, Phrase, UProjectInspector,
  teTextEditor, UTextEditor, UScheme, UMain;

{$R *.DFM}

Function  TMessageObject.IndexOf(MW : TMessageWindow) : integer;
Begin
  For Result:=0 to MW.MessageList.Items.Count-1 do
    if MW.MessageList.Items.Objects[Result]=Self then Exit;
  Result:=-1;
End;

procedure TMessageWindow.FormCreate(Sender: TObject);
begin
  Clear;
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
  UFormCascade.RegisterForm(Self,FCI);
end;

Function  TMessageWindow.HandleEvent(var Message: TMessage) : boolean;
Var
  DSK : TSectionStrings;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmSaveDesktop  :
      Begin
        DSK:=TSectionStrings(Message.WParam);
        DSK.Clear;
        FormGetDesktop(Self,TempDesktop);
        TempDesktop.SectionName:=secMessageWindow;
        DSK.WriteBool('DoubleEqualOne',Assigned(MessageWindow.MessageList.OnClick));
        DSK.WriteBool('OnTop',(FormStyle=fsStayOnTop));
        UFormDesktop.FormSaveDesktop(TempDesktop,DSK,False);
       End;
    cmLoadDesktop :
      Begin
        DSK:=TSectionStrings(Message.WParam);
        FormGetDesktop(Self,TempDesktop);
        TempDesktop.SectionName:=secMessageWindow;
        UFormDesktop.FormLoadDesktop(TempDesktop,DSK);
        FormSetDesktop(Self,TempDesktop);
        if DSK.ReadBool('DoubleEqualOne',Assigned(MessageWindow.MessageList.OnClick)) then OnClick:=OnDblClick
          else OnClick:=nil;
        if DSK.ReadBool('OnTop',(FormStyle=fsStayOnTop)) then FormStyle:=fsStayOnTop
          else FormStyle:=fsNormal;
      End;
  End;
End;

Procedure TMessageWindow.CheckWidth(const S : string);
begin
  MaxWidth:=Math.Max(MaxWidth,MessageList.Canvas.TextWidth(S));
  SendMessage(MessageList.Handle, LB_SETHORIZONTALEXTENT, 5000{MaxWidth + 20}, 0);
end;

function TMessageWindow.Empty : boolean;
begin
  Result:=MessageList.Items.Count=0;
end;

function TMessageWindow.FirstErrorMessage : string;
var I : integer;
begin
  for i:=0 to MessageList.Items.Count-1 do
    if TMessageItem(MessageList.Items.Objects[I]).MessageType in [erError,erRTError] then
      begin
        Result:=MessageList.Items[I];
        exit;
      end;
end;

procedure TMessageWindow.ReSize(I : integer);
begin
  if(MessageList.Font.Size+I>10)and(MessageList.Font.Size+I<30) then
     MessageList.Font.Size:=MessageList.Font.Size+I;
end;

Procedure TMessageWindow.AddEditorMessage(aMessageType : TMessageType;  aText : string;
  aProjectName,aFileName,aName : string; aPosition : TPoint;
  aHelpCtx : longint);
Begin
  if Not (Options.CLMode or LockShow) then ShowWindow(Self);
  AddMessage(TMessageItem.CreateEditor(aMessageType,aText,aProjectName,aFileName,
    aName,aPosition,aHelpCtx));
End;

Procedure TMessageWindow.AddDebugMessage(aMessageType : TMessageType;  aText : string;
  aProjectName,aFileName,aName : string; aPosition : TPoint;
  aTime : TTime; aSchemeModel : Pointer; aHelpCtx : longint);
Begin
  if Not (Options.CLMode or LockShow) then ShowWindow(Self);
  AddMessage(TMessageItem.CreateDebug(aMessageType,aText,aProjectName,aFileName,
    aName,aPosition,aTime,ASchemeModel,aHelpCtx));
End;

Procedure TMessageWindow.AddTextFileMessage(aMessageType : TMessageType; aFileName,aText : string;
  aPosition : TPoint; aTime : TTime; aHelpCtx : longint);
begin
  aPosition.X:=-aPosition.X;
  AddDebugMessage(aMessageType,aText,'',aFileName,'',aPosition,aTime,nil,aHelpCtx);
end;

Procedure TMessageWindow.AddStrMessage(aMessageType : TMessageType; aText : string; aHelpCtx : longint);
begin
  AddEditorMessage(aMessageType,aText,'','','',Point(0,0),aHelpCtx);
end;

Procedure TMessageWindow.AddTextMessage(aMessageType : TMessageType; aText : string;
  aPosition : TPoint; aTime : TTime; aHelpCtx : longint);
begin
  AddDebugMessage(aMessageType,aText,'','','',aPosition,aTime,nil,aHelpCtx);
end;

Procedure TMessageWindow.AddExceptionMessage(E : ECompileError);
Begin
  AddEditorMessage(E.MessageType,E.Message,E.ProjectName,
    E.FileName,E.Name,E.Position,E.HelpCtx);
End;

Procedure TMessageWindow.Draw;
Var I : integer;
Begin
  For I:=0 to 2 do
    StatusBar.Panels[I].Text:=
      MessageToStr(IntToMessage(I))+' : '+IntToStr(Bonus[I]);
End;

Procedure TMessageWindow.DeleteMessage(Item : TMessageObject);
Var
  I : integer;
  O : TMessageObject;
Begin
  For I:=0 to MessageList.Items.Count-1 do
    Begin
      O:=TMessageObject(MessageList.Items.Objects[I]);
      if O=Item then
        Begin
          Item.Free;
          MessageList.Items.Delete(I);
          Exit;
        End;
    End;
End;

Procedure TMessageWindow.Clear;
Var I : integer;
Begin
  With MessageList do
    For I:=0 to Items.Count-1 do
      Items.Objects[I].Free;
  MessageList.Items.Clear;
  For I:=Low(Bonus) to High(Bonus) do Bonus[I]:=0;
  Draw; Hide;
End;

procedure TMessageWindow.FormDestroy(Sender: TObject);
begin
  UFormCascade.UnRegisterForm(FCI);
  FCI:=nil;
  Clear;
end;

procedure TMessageWindow.MessageListDblClick(Sender: TObject);
Var O : TMessageObject;
begin
  if MessageList.ItemIndex<0 then Exit;
  O:=TMessageObject(MessageList.Items.Objects[MessageList.ItemIndex]);
  O.Activate(Self);
end;

Procedure TMessageWindow.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phMessageForm);
  Draw;
End;

Function HelpCtxToHelpName(I : integer) : string;
Begin
  Case I of
{     1 : Result:='Access';
     2 : Result:='Write';
     3 : Result:='Read';
     4 : Result:='ReadOnly';
     5 : Result:='Memory';
     6 : Result:='DataFormat';}
     7 : Result:='ProjectNotFound';
     8 : Result:='NotFoundConnectForLine';
     9 : Result:='CountLine';
    10 : Result:='BusWithContact';
    11 : Result:='BusSource';
    12 : Result:='IncorrectSymbol';
    13 : Result:='SchemeHidden';
    14 : Result:='EqualValue';
    15 : Result:='NotEqualValue';
    16 : Result:='EqualMemory';
    17 : Result:='NotEqualMemory';
//    18 : Result:='FileNotFound';
    19 : Result:='DifferentDimension';
    20 : Result:='ContactNotFound';
    21 : Result:='ContactWasCreate';
    22 : Result:='IncorrectContactCount';
    23 : Result:='IncorrectContactType';
    24 : Result:='IncorrectContactDimension';
    25 : Result:='ContactByNameNotFound';
    26 : Result:='VHDLAbsent';
    27 : Result:='IncorrectParameters';
    28 : Result:='IncorrectErrorCode';
    29 : Result:='NotFoundInitFunction';
    30 : Result:='NotLoadModel';
    31 : Result:='IncorrectDeviceParameters';
    32 : Result:='IncorrectDeviceDelay';
    33 : Result:='IncorrectContactTypeNeed';
    34 : Result:='IncorrectMemParameter';
    35 : Result:='IncorrectMemFormat';
    36 : Result:='OutOfMemoryModel';
    37 : Result:='NotFoundEndOfHEXFile';
    38 : Result:='NotCorrectHEXLine';
    39 : Result:='NotCorrectHEXLength';
    40 : Result:='NotSupportHEX';
    41 : Result:='IncorrectContactParameters';
    else Result:='';
  End;
  if Length(Result)>0 then Result:='Errors\Index.htm#'+Result;
End;

function TMessageWindow.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
Var O : TMessageObject;
begin
  HelpFile:='';
  if MessageList.ItemIndex>=0 then
    Begin
      O:=TMessageObject(MessageList.Items.Objects[MessageList.ItemIndex]);
      HelpFile:=HelpCtxToHelpName(O.HelpCtx);
    End;
  if Length(HelpFile)=0 then HelpFile:='Windows\Message.htm';
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

//////////////////// TMessageItem ////////////////////
Constructor TMessageItem.CreateEditor(aMessageType : TMessageType;  aText : string;
  aProjectName,aFileName,aName : string; aPosition : TPoint;
  aHelpCtx : longint);
Begin
  Inherited Create;
  MessageType:=aMessageType;
  Text       :=aText;
  ProjectName:=aProjectName;
  FileName   :=aFileName;
  Name       :=aName;
  Position   :=aPosition; if Position.X>=0 then Dec(Position.Y,Step);
  HelpCtx    :=aHelpCtx;
End;

Constructor TMessageItem.CreateDebug(aMessageType : TMessageType;  aText : string;
  aProjectName,aFileName,aName : string; aPosition : TPoint;
  aTime : TTime; aSchemeModel : Pointer; aHelpCtx : longint);
Begin
  Inherited Create;
  MessageType:=aMessageType;
  Text       :=aText;
  ProjectName:=aProjectName;
  FileName   :=aFileName;
  Name       :=aName;
  Position   :=aPosition; if (Position.X>=0) and (ProjectName<>'') then Dec(Position.Y,Step);
  Time       :=aTime;
  SchemeModel:=aSchemeModel;
  HelpCtx    :=aHelpCtx;
End;

Function TMessageItem.GetCaption : string;
Begin
  Result:=MessageToStr(MessageType)+': '+Text;
End;

Procedure TMessageItem.Activate;
  Procedure aOpenTextEditor(FileName : string; Pos : TPoint);
  Var T : TTextEditor;
  Begin
    T:=TextManager.OpenFromFile(FileName);
    if Assigned(T) then T.Page.SetCaretPos(Pos);
{    With TTextEditorForm.CreateFromFile('',FileName,False) do
      try Show; SetCursor(Pos.X,Pos.Y); except Free; End;}
  End;
{$IFNDEF NoEditor}
  Procedure aOpenEditor;
  Var
    Editor : TDeviceEditorForm;
    A : TPoint;
  Begin
    // Поищем редактор
    if ProjectName='' then // Текстовый редактор
      Begin
        if FileExists(FileName) then
          aOpenTextEditor(FileName,Point(Abs(Position.X),Position.Y));
        Exit;
      End;
    Editor:=OpenDeviceEditor(ProjectName,'',FileName,Name,-1);
    if Not Assigned(Editor) then Exit;
    {$IFNDEF NewEditor}
    Editor.SetEditor(edScheme);
    {$ENDIF}
    // Активизируем его
    if Position.X>=0 then
      Begin
        A:=Position;
        A.X:=Round(A.X*Editor.GetFScheme.Zoom);
        A.Y:=Round(A.Y*Editor.GetFScheme.Zoom);
        {$IFDEF NewEditor}
        Editor.ViewPos:=A;
        {$ELSE}
        Editor.FocusedPosition:=A;
        {$ENDIF}
        // Укажем ошибку
        Editor.ActiveDevice.MessageView.Free;
        Editor.ActiveDevice.MessageView:=
          TMessageView.Create(Text,Position);
        Editor.ActiveDevice.MessageView.FZoom:=@Editor.GetFScheme.Zoom;
      End;
    {$IFDEF NewEditor}
    Editor.Draw;
    {$ELSE}
    Editor.DrawScheme;
    {$ENDIF}
    if Position.X<0 then
      With Editor.ActiveDevice.Scheme do
        aOpenTextEditor(FullName(TestFile),Point(-Self.Position.X,Self.Position.Y)); 
  End;
  {$ENDIF}
  {$IFNDEF NoModeling}
  Procedure aOpenDebug;
  Var
    Debug : TDebugForm;
  Begin
    if ProjectName='' then Exit;
    Debug:=OpenDebugWindow(SchemeModel);
    if Not Assigned(Debug) then Exit;
    if Position.X>=0 then
      Begin
        Position.Y:=Max(Position.Y,Step);
        With Debug.AScheme do
          MessageView:=TMessageView.Create(Self.Text,Self.Position);
        Debug.FocusedPosition:=Position;
        Debug.Draw;
      End
    else
      With Debug.AScheme do
        aOpenTextEditor(FullName(TestFile),Point(1,Self.Position.Y));
    TimeCommander.SendedTime:=Time;
  End;
  {$ENDIF}
Begin
  if (ViewMode<>vmEdit) and Assigned(SchemeModel) then
    {$IFNDEF NoDebugWindow}
    aOpenDebug
    {$ENDIF}
  else
    {$IFNDEF NoEditor}
    aOpenEditor;
    {$ENDIF}
End;

Function MessageToStr(aMessage : TMessageType) : string;
Begin
  Case aMessage of
    erWarning : Result:=Ph(phmfWarning);
    erError   : Result:=Ph(phmfError  );
    erRTError : Result:=Ph(phmfRTError);
    erNone    : Result:=Ph(phmfMessage);
    else raise Exception.Create('Message window : invalid message type ');
  End;
End;

Function IntToMessage(I : integer) : TMessageType;
Begin
  Case I of
    0 : Result:=erWarning;
    1 : Result:=erError  ;
    2 : Result:=erRTError;
    3 : Result:=erNone;
    else raise Exception.Create('Message window : invalid message type ');
  End;
End;

Function MessageToInt(aMessage : TMessageType) : integer;
Begin
  Result:=Ord(aMessage);
End;

{------------------ ECompileError -----------------------}
Constructor ECompileError.Create(aMessageType : TMessageType; aText : string;
      aProjectName,aFileName,aName : string; aPosition : TPoint;
      aHelpCtx : longint);
Begin
  Inherited Create(aText);
  MessageType:=aMessageType;
  ProjectName:=aProjectName; FileName:=aFileName;
  Position:=aPosition;
  HelpCtx:=aHelpCtx;
End;

procedure TMessageWindow.AddMessage(Item: TMessageItem);
begin
  MessageList.Items.AddObject(Item.Caption,Item);
  Inc(Bonus[MessageToInt(Item.Type_)]);
  CheckWidth(Item.Caption);
  Draw;
end;

end.
