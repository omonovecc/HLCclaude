unit teTextEditor;

interface

Uses
  SysUtils, Forms, Classes, Windows, Messages,
  EnvOptionsForm, UMessageWindow, UFormCascade, IntTypesExt,
  USystem, teTypes, MemoryWizard;

Type
  TTextEditor = class(TBase)
  private
    FPage        : ILexEditorPage;
    FFileName    : string;
    FNone        : boolean;   // Не было изменений
    FOpen        : boolean;
    Function    HandleEvent(var Message: TMessage) : boolean;
  public
    property FileName   : string read FFileName;
    property Page       : ILexEditorPage read FPage;

    Constructor Create(aFileName : string);
    Destructor  Destroy; Override;

    Procedure   Open;
    Procedure   Close;
  End;

  TTextManager = class(TNList, ISystemControl)
  private
    FDLLHandle : integer;
    FLexEditor : ILexEditor;
    FRefCount: Integer;
    Function    HandleEvent(var Message: TMessage) : boolean;
    Procedure   OnDestroy(Sender : ILexEditorPage); stdcall;
    Procedure   OnError(Sender : ILexEditor; Code : integer; Msg : Pointer); stdcall;

    function QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
    function _AddRef: Integer; stdcall;
    function _Release: Integer; stdcall;

    procedure   sysctrlRegisterWindow(var FI : IFormControl); stdcall;
    procedure   sysctrlUnRegisterWindow(var FI : IFormControl); stdcall;
  public
    Constructor Create;
    Destructor  Destroy; override;

    Function    OpenFromFile(FileName : string) : TTextEditor;
    Function    FindWindowByFileName(FileName : string) : TTextEditor;
    Function    FindWindowByPage(Page : ILexEditorPage) : TTextEditor;
  End;

Const
  TextManager : TTextManager = nil;

implementation

Uses
  UConsts, PHrase, ULanguage, UMain, UCMConsts, Keys;

Const
  DLLName : string = '';
  SynEditRegPath = 'SynEdit';

/////////////////////////// TTextEditor ////////////////////////////////
Constructor TTextEditor.Create(aFileName : string);
Begin
  Inherited Create;
  FFileName:=aFileName;
  Application.HookMainWindow(HandleEvent);
End;

Destructor  TTextEditor.Destroy;
Begin
  Application.UnHookMainWindow(HandleEvent);
  FPage:=nil;
  Inherited;
End;

Procedure   TTextEditor.Open;
Begin
  // Если не открыт
  if Not FOpen then
    Begin
      // Init page
      FPage:=TextManager.FLexEditor.LoadFromFile(PChar(FileName),aoCurrentWindow);
      if Not Assigned(FPage) then
        raise Exception.Create(Ph(phErrorInitLibrary)+' '+DLLName);
      FOpen:=True;
    End;
  FPage.Select;
End;

Procedure   TTextEditor.Close;
Begin
  if Not FOpen then Exit;
  FPage:=nil;
  FOpen:=False;
End;

Function    TTextEditor.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Not FOpen then Exit;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmCloseAll :
      if Not Page.CanClose then
        Begin
          Message.Result:=1;
          Result:=True;
        End
      else
        {Page.Close};
    cmIsOpenEditors  :
      Begin
        Result:=True;
        Message.Result:=1;
      End;
//    cmSaveAll_Editor : Page.Save;
    cmChangeNone     : FNone:=True;
    cmIsAllSave :
      Begin
//        Result:=Page.IsModified;
//        if Result then Message.Result:=1;
      End;
  End;
End;

////////////////////// TTextManager ////////////////////////
Constructor TTextManager.Create;
Var
  LexEditorInit    : TLexEditorInit;
Begin
  if Assigned(TextManager) then Abort;
  Inherited Create;
  FRefCount := 1;
  DLLName:=ProgramPath+'BIN\SynEdit.DLL';
  FDLLHandle:=LoadLibrary(PChar(DLLName));
  if FDLLHandle=0 then
    raise Exception.Create(Ph(phErrorLoadLibrary)+' '+DLLName);
  @LexEditorInit:=GetProcAddress(FDLLHandle,'LexEditorInit');
  if Not Assigned(LexEditorInit) then
    raise Exception.Create(Ph(phErrorInitLibrary)+' '+DLLName);
  FLexEditor:=LexEditorInit(Application.Handle,Self);
  FLexEditor.SetDestroyProc(OnDestroy);
  FLexEditor.SetErrorProc(OnError);
  FLexEditor.SetLanguageName(PChar(MainForm.LNGName));
  if Not Assigned(FLexEditor) then
    raise Exception.Create(Ph(phErrorInitLibrary)+' '+DLLName);
  try FLexEditor.InitSyntaxes; except End;
//  try FLexEditor.InitSyntaxes(PChar(RootKey+SynEditRegPath)); except End;
  TextManager:=Self;
  Application.HookMainWindow(HandleEvent);
End;

Destructor  TTextManager.Destroy;
Begin
  Application.UnHookMainWindow(HandleEvent);
  Clear;
  TextManager:=nil;
  if Assigned(FLexEditor) then FLexEditor:=nil;
  if FDLLHandle<>0 then FreeLibrary(FDLLHandle);
  Inherited;
End;

Procedure   TTextManager.OnDestroy(Sender : ILexEditorPage);
Var P : TTextEditor;
Begin
  P:=FindWindowByPage(Sender);
  if Not Assigned(P) then Exit;
  P.Close;
  FreeItem(P);
End;

Procedure   TTextManager.OnError(Sender : ILexEditor; Code : integer; Msg : Pointer);
Begin
  if Options.CLMode then
    MessageWindow.AddTextMessage(erError,PChar(Msg),Point(0,0),0,0)
  else
    Application.HandleException(Exception.Create(PChar(Msg)));
End;

Function    TTextManager.OpenFromFile(FileName : string) : TTextEditor;
Begin
  if Not Assigned(Self) then Begin Result:=nil; Exit; End;
{  if Not FileExists(FileName) then
    Begin Result:=nil; Exit; End;}
  Result:=FindWindowByFileName(FileName);
  if Not Assigned(Result) then
    Begin
      Result:=TTextEditor.Create(FileName);
      Add(Result);
    End;
  Result.Open;
End;

Function    TTextManager.FindWindowByFileName(FileName : string) : TTextEditor;
Var I : integer;
Begin
  if Not Assigned(Self) then Begin Result:=nil; Exit; End;
  For I:=0 to Count-1 do
    Begin
      Result:=List[I];
      if CompareText(Result.FileName,FileName)=0 then Exit;
    End;
  Result:=nil;
End;

Function    TTextManager.FindWindowByPage(Page : ILexEditorPage) : TTextEditor;
Var I : integer;
Begin
  if Not Assigned(Self) then Begin Result:=nil; Exit; End;
  For I:=0 to Count-1 do
    Begin
      Result:=List[I];
      if Result.Page=Page  then Exit;
    End;
  Result:=nil;
End;

Function    TTextManager.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  Case Message.MSG of
    cmReloadPhrase   : FLexEditor.SetLanguageName(PChar(MainForm.LNGName));
  End;
End;

procedure TTextManager.sysctrlRegisterWindow(var FI: IFormControl);
begin
  RegisterIForm(FI);
end;

procedure TTextManager.sysctrlUnRegisterWindow(var FI: IFormControl);
begin
  UnRegisterForm(FI);
end;

function TTextManager.QueryInterface(const IID: TGUID; out Obj): HResult;
const
  E_NOINTERFACE = HResult($80004002);
begin
  if GetInterface(IID, Obj) then Result := 0 else Result := E_NOINTERFACE;
end;

function TTextManager._AddRef: Integer;
begin
  Result := InterlockedIncrement(FRefCount);
end;

function TTextManager._Release: Integer;
begin
  Result := InterlockedDecrement(FRefCount);
  if Result = 0 then
    Destroy;
end;

Initialization
Finalization
  TextManager.Free;
end.
