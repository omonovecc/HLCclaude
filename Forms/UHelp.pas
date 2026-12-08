unit UHelp;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, uHidablePanel,
  Dialogs, Menus, StdCtrls, isp3, ExtCtrls, UConsts, uComExt, uStrs,
  SystemPlus, Gauges, SHDocVw, WindowsPlus, UFormCascade, IntTypesExt, ComObj,
  ComCtrls, Buttons, MSHTML, OleCtrls;

type
  THelpViewer = class(TForm)
    Panel1: TPanel;
    ButtonBackward: TButton;
    ButtonForward: TButton;
    ButtonFresh: TButton;
    ButtonStop: TButton;
    HelpHTML: TWebBrowser;
    PopupMenu1: TPopupMenu;
    MCancel: TMenuItem;
    ButtonEditor: TButton;
    Back1: TMenuItem;
    Forward1: TMenuItem;
    Fresh1: TMenuItem;
    PanelSearch: TPanel;
    Splitter1: TSplitter;
    ListSearch: TListView;
    ButtonSearchShow: TSpeedButton;
    PanelSearchParam: TPanel;
    LabelSearch: TLabel;
    EditSearch: TComboBox;
    ButtonSearch: TButton;
    PanelChecks: THidablePanel;
    CheckCase: TCheckBox;
    CheckAsm: TCheckBox;
    CheckProject: TCheckBox;
    CheckSAD: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ButtonBackwardClick(Sender: TObject);
    procedure ButtonFreshClick(Sender: TObject);
    procedure ButtonForwardClick(Sender: TObject);
    procedure HelpHTMLDownloadBegin(Sender: TObject);
    procedure HelpHTMLDownloadComplete(Sender: TObject);
    procedure MCancelClick(Sender: TObject);
    procedure ButtonEditorClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure HelpHTMLDocumentComplete(Sender: TObject;
      const pDisp: IDispatch; var URL: OleVariant);
    procedure HelpHTMLNewWindow2(Sender: TObject; var ppDisp: IDispatch;
      var Cancel: WordBool);
    procedure ButtonSearchClick(Sender: TObject);
    procedure EditSearchKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ButtonSearchShowClick(Sender: TObject);
    procedure ListSearchDblClick(Sender: TObject);
    procedure PanelChecksChangeVisible(Sender: TObject);
  private
    { Private declarations }
    FCaption, FFileName, FURL : string;
    FCI : IFormControl;
  public
    { for ContentBrowser only
     (enable/disable ReqestDoc redirection to HelpBrowser)  }
    procedure BringToScreen;
    { Public declarations }
    procedure OpenDocFile(AName : string);

    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
  end;

procedure StartHelp(AForm : TForm);           overload;
procedure StartHelp(URL : string);            overload;
Function  OpenHelp(URL : string) : THelpViewer;
Procedure HelpEditor(FileName : string);

Function  FullHelpFileName(const aPath,aFileName,aLanguage : string; var F : boolean) : string;

Const
  HelpPath : string = 'Help\';
  HelpViewer : THelpViewer = nil;
  BlankHTML  : string = '';

implementation

Uses
  uDesktop, uCPU,
  Registry,
  UProject, UCorpus, UMain, UCMConsts,
  USystem, 
  Phrase, ULanguage, Help, EnvOptionsForm;

{$R *.DFM}

Function    FullHelpFileName(const aPath,aFileName,aLanguage : string; var F : boolean) : string;
var
  tS,S,SS : string;
  Function aCheckFile(const a : string) : boolean;
  begin
    Result:=FileExists(a);
    if Result then S:=a;
  end;
begin
  if Pos(':',aFileName)>0 then
    begin F:=True; Result:=aFileName; exit; end;
  tS:=aFileName;
  if tS='' then
    begin
      Result:=FullHelpFileName(aPath,'Index.htm',aLanguage,F);
      if F then exit;
      Result:=FullHelpFileName(aPath,'Default.htm',aLanguage,F);
      if F then exit;
      F:=False;
      exit;
    end;
  S:=URLToFile(tS);
  SS:=aPath+'Help\'+aLanguage+'\'+S;
  if Not aCheckFile(SS) then
  if Not aCheckFile(aPath+'Help\English\'+S) then
  if Not aCheckFile(aPath+'Help\'+S) then
  if Not aCheckFile(SetRelativePath(aPath,aFileName)) then
    S:=SS;
  F:=FileExists(S);
  Result:=S+tS;
end;

{ Внутренний браузер }
function StartApp(AParams : string) : boolean;
var
  StartupInfo       : TStartupinfo;
  ProcessInfo       : TProcessInformation;
  ProcInfoPtr       : PProcessInformation;
begin
  FillChar(StartupInfo,Sizeof(StartupInfo),0);
  StartupInfo.cb:=Sizeof(StartupInfo);
  StartupInfo.dwFlags:=STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow:=SW_SHOWNORMAL;
  ProcInfoPtr:=@ProcessInfo;
  Result:=CreateProcess(nil,PChar(aParams),nil,nil,false,
    CREATE_NEW_CONSOLE or NORMAL_PRIORITY_CLASS,nil,nil,Startupinfo,ProcInfoPtr^);
end;

Procedure HelpEditor(FileName : string);
var
  FE,S : string;
  R : TRegistry;
  Function  aOpen(const Path : string) : boolean;
  var
    I : integer;
    S : string;
  begin
    Result:=False;
    if R.OpenKey(Path,False) then
      try
        if Not R.OpenKey('shell\Edit\command',False) then
          if Not R.OpenKey('shell\Open\command',False) then Exit;
        try
          S:=R.ReadString('');
          if Length(S)=0 then Exit;
          I:=Pos('%1',S);
          if I>0 then S:=Copy(S,1,I-1)+FileName+Copy(S,I+2,High(Integer))
            else S:=S+' '+FileName;
          StartApp(S);
          Result:=True;
      finally
        R.CloseKey;
      end;
    finally
      R.CloseKey;
    end;
  end;
begin
  S:=FileName;
  FileName:=URLToFile(S);
  try
    R:=TRegistry.Create;
    try
      FE:=ExtractFileExt(FileName);

      R.RootKey:=HKEY_CLASSES_ROOT;
      if R.OpenKey(FE,False) then
        begin
          try
            S:=R.ReadString('');
          finally
            R.CloseKey;
          end;
          if aOpen(S) then Exit;
        end;

      R.RootKey:=HKEY_CLASSES_ROOT;
      if aOpen(FE+'\') then Exit;
    finally
      R.Free;
    end;
  except
  end;
end;

function FileNameToURL(AName : string):string;
var
  s : string;
  i : integer;
begin
  if CompareText(Copy(aName,1,7),'mailto:')=0 then
    begin Result:=aName; Exit; end;
  if Pos('/',AName)<1 then
    begin { FileName -> URL }
      if Pos(':',AName)<1 then { if local path -> convert to full }
        s:=ProgramPath+HelpPath+AName
      else
        s:=AName;
      for i:=1 to Length(s) do
        if s[i]='\' then s[i]:='/';
      if length(s)>1 then
        if s[2]=':' then s[2]:='|';
      s:='file:///'+s;
    end
  else
    s:=AName; { URL->URL }
  Result:=s;
end;

procedure SplitHelpFileName(AFullName : string; var HelpFile, ContentFile, Framed :string);
{ Fullename example:   "TreeModel.html; Modeling.html" }
  function CutStr: string;
  var i : integer;
  begin
    i:=Pos(';', AFullName);
    if i<1 then i:=Length(AFullName)+1;
    Result:=ClearStr(Copy(AFullName, 1, i-1),['"']);
    inc(i);
    while i<=length(AFullName) do
      if (AFullName[i] in [';',' ',',',':']) then inc(i) else break;
    AFullName:=Copy(AFullName, i, High(integer));
  end;
begin
  HelpFile:=CutStr;
  ContentFile:=CutStr;
  Framed:=CutStr;
end;

procedure StartHelp(AForm : TForm);
var S : string;
begin
  S:=ProgramPath+HelpPath+aForm.HelpFile;
  ShowWindow(OpenHelp(S));
end;

procedure StartHelp(URL : string);
begin
  ShowWindow(OpenHelp(URL));
end;

function GetFileNameFromURL(url : string):string;
var
  i     : integer;
begin
  i:=length(url);
  while (i>0) do
    if url[i]='/' then break else dec(i);
  Result:=Copy(url, i+1, high(integer));
end;

Function  OpenHelp(URL : string) : THelpViewer;
begin
  if not Assigned(HelpViewer) then
    Application.CreateForm(THelpViewer, HelpViewer);
  Result:=HelpViewer;
  if StrIComp(PChar(URL), PChar(GetFileNameFromURL(HelpViewer.HelpHTML.LocationURL)))<>0 then
    HelpViewer.OpenDocFile(URL);
end;

//////////////////// THelpViewer ////////////////////
Procedure THelpViewer.LoadPhrase;
Begin
                       FCaption:=Ph(phmhbTitle               );
  ButtonStop           .Caption:=Ph(phmhbStop                );
  ButtonFresh          .Caption:=Ph(phmhbFresh               );
  ButtonEditor         .Caption:=Ph(phEditor                 );

  ButtonSearchShow     .Caption := Ph(phhlpSearch            );
  LabelSearch          .Caption := Ph(phhlpSearchFor         );
  ButtonSearch         .Caption := Ph(phhlpSearchNow         );
  CheckCase            .Caption := Ph(phhlpCaseSensitive     );
  CheckAsm             .Caption := Ph(phhlpIncludeAsm        );
  CheckProject         .Caption := Ph(phhlpIncludeProjects   );
  CheckSAD             .Caption := Ph(phhlpIncludeSAD        );

  ListSearch.Columns[0].Caption := Ph(phhlpitmTitle  );
  ListSearch.Columns[1].Caption := Ph(phhlpitmFileName);

  Caption:=FCaption+' '+FFileName;
End;

Function  THelpViewer.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

procedure THelpViewer.BringToScreen;
begin
  if WindowState=wsMinimized then WindowState:=wsNormal;
  ShowWindow(Self);
end;

procedure THelpViewer.OpenDocFile(AName : string);
begin
  if Length(aName)=0 then aName:=BlankHTML;
  if Length(aName)=0 then Exit;
  try
    FFileName:=aName;
    FURL:=FileNameToURL(AName);
    Caption:=FCaption+' '+FFileName;
    if Visible then FormShow(Self);
  except end
end;

procedure THelpViewer.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
  UFormCascade.RegisterForm(Self,FCI);
end;

procedure THelpViewer.FormDestroy(Sender: TObject);
begin
  Application.UnHookMainWindow(HandleEvent);
  UFormCascade.UnRegisterForm(FCI);
end;

function THelpViewer.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  Result:=false;
  CallHelp:=false;
  if Not CtrlState then StartHelp(Self);
end;

function PosR(C : char; S : string):integer;
begin
  Result:=length(s);
  while Result>0 do
    if S[Result]=C then break else dec(Result);
end;

procedure THelpViewer.ButtonBackwardClick(Sender: TObject);
begin
  try HelpHTML.GoBack;
  except end;
end;

procedure THelpViewer.HelpHTMLDownloadBegin(Sender: TObject);
begin
  ButtonStop.Enabled:=True;
end;

procedure THelpViewer.HelpHTMLDownloadComplete(Sender: TObject);
begin
  ButtonStop.Enabled:=False;
  Previous;
end;

procedure THelpViewer.ButtonFreshClick(Sender: TObject);
begin
  try HelpHTML.Refresh;
  except end;
end;

procedure THelpViewer.ButtonForwardClick(Sender: TObject);
begin
  try HelpHTML.GoForward;
  except end;
end;

procedure THelpViewer.MCancelClick(Sender: TObject);
begin
  Hide;
end;

procedure THelpViewer.ButtonEditorClick(Sender: TObject);
var
  F : File;
  S : string;
begin
  S:=HelpHTML.LocationURL;
  S:=URLToFile(S);
  if Not FileExists(S) then
    Case MessageDlg(Ph(phFileNotFoundCreate),mtConfirmation,[mbYes,mbNo,mbCancel],-1) of
      mrYes :
        begin
          MakeDirs(ExtractFilePath(S));
          try
            IOResult;
            AssignFile(F,S); Rewrite(F); CloseFile(F);
          except end;
        end;
      mrCancel : Exit;
    end;
  HelpEditor(S);
end;

procedure THelpViewer.FormShow(Sender: TObject);
begin
  HelpHTML.Navigate(FURL);
end;

procedure THelpViewer.HelpHTMLDocumentComplete(Sender: TObject;
  const pDisp: IDispatch; var URL: OleVariant);
begin
  Next;
end;

procedure THelpViewer.HelpHTMLNewWindow2(Sender: TObject;
  var ppDisp: IDispatch; var Cancel: WordBool);
begin
  Cancel:=True;
end;

procedure THelpViewer.ButtonSearchClick(Sender: TObject);
var
  i : integer;
  pdlg : IProgressDialog;
  sWords, strs : TStringList;
  p : TProject;
  c : TCPU;
  b : boolean;
  sSectionName, sStartSearchPath : string;

  procedure aAnalyse(const FileName : string);
  var
    i, ir : integer;
    sTag, sTitle , s, sr : string;
    c : char;
    itm : TListItem;
  begin
    if pdlg <> nil then
      begin
        pdlg.SetLine(1, FileName, True, nil);
        if pdlg.HasUserCancelled then abort;
      end;
    try
      for i := 0 to ListSearch.Items.Count-1 do
        if CompareText(ListSearch.Items[i].SubItems[2], FileName) = 0 then exit;
      Strs.LoadFromFile(FileName);
      // Delete tags
      s := strs.Text;
      strs.Clear;

      SetLength(sr, Length(s));
      sr := '';
      FillChar(sr[1], Length(sr), 0);
      ir := 1; sTag := ''; sTitle := '';
      for i := 1 to length(s) do
        begin
          c := s[i];
          if c in [#10,#13] then s[i] := ' '
            else
          if c = '<' then
            begin
              if i - 1 > ir then
                begin
                  sr := Copy(s, ir, (i - ir));
                  FrameStr(sr);
                  if sr <> '' then
                    begin
                      if sTitle = '' then
                        if CompareText(sTag, 'title') = 0 then
                          sTitle := sr;
                      Strs.Add(sr);
                    end;
                end;
              ir := i + 1;
              continue;
            end
            else
          if c = '>' then
            begin
              sTag := Copy(s, ir, i - ir);
              ir := i + 1;
              continue;
            end;
        end;
      i := length(s);
      if i - 1 > ir then
        Strs.Add(Copy(s, ir, (i - ir)));
      // Find words
      if not CheckCase.Checked then Strs.Text := AnsiUpperCase(Strs.Text);
      for i := 0 to sWords.Count-1 do
        if Pos(sWords[i], Strs.Text) < 1 then exit;
      if sTitle = '' then
        sTitle := Ph(phNoTitle);

      itm := ListSearch.Items.Add;
      itm.Caption := sTitle;
      itm.SubItems.Add(Copy(FileName, Length(sStartSearchPath)+1, MaxInt));
      itm.SubItems.Add(sSectionName);
      itm.SubItems.Add(FileName);
    except
    end;
  end;

  procedure aFind(const Path : string);
  var
    SR : TSearchRec;
  begin
    if pdlg <> nil then
      begin
        pdlg.SetLine(1, Path, True, nil);
        if pdlg.HasUserCancelled then abort;
      end;
    if FindFirst(Path + '*', faDirectory, SR) = 0 then
      try
        repeat
          if SR.Attr and faDirectory = 0 then continue;
          if SR.Name[1] = '.' then continue;
          aFind(Path + SR.Name + '\');
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;

    if pdlg <> nil then
      begin
        pdlg.SetLine(1, Path, True, nil);
        if pdlg.HasUserCancelled then abort;
      end;
    if FindFirst(Path + '*.htm', faAnyFile, SR) = 0 then
      try
        repeat
          if SR.Attr and faDirectory <> 0 then continue;
          aAnalyse(Path + SR.Name);
        until FindNext(SR) <> 0;
      finally
        FindClose(SR);
      end;
  end;

  procedure aPrepare;
  var
    s, ss : string;
  begin
    s := EditSearch.Text;
    repeat
      ss := CutFirstSubStr(s);
      if ss = '' then break;
      sWords.Add(ss);
    until False;
  end;

begin
  strs := nil;
  try
    strs := TStringList.Create;
    sWords := TStringList.Create;

    aPrepare;
    ListSearch.Items.Clear;
    if not CheckCase.Checked then
      sWords.Text := AnsiUpperCase(sWords.Text);

    pdlg := CreateComObject(CLSID_ProgressDialog) as IProgressDialog;
    if pdlg <> nil then
      begin
        pdlg.SetTitle(Ph(phSearch_));
        pdlg.StartProgressDialog(0, nil, PROGDLG_NORMAL or PROGDLG_MODAL or PROGDLG_AUTOTIME or PROGDLG_NOPROGRESSBAR or PROGDLG_NOMINIMIZE, nil);
        pdlg.SetAnimation(HInstance, 101);
      end;

    sStartSearchPath := ProgramPath+'Help\'+MainForm.LNGName+'\';
    sSectionName := Ph(phSystem);
    aFind(sStartSearchPath);

    if CheckAsm.Checked then
      begin
        sStartSearchPath := ProgramPath+'As\'+MainForm.LNGName+'\';
        sSectionName := Ph(phAssemblers);
        aFind(sStartSearchPath);
      end;

    if CheckProject.Checked then
      for i := 0 to ListProject.Count-1 do
        begin
          p := ListProject.List[i];
          if TObject(p) is TProject then
            begin
              sSectionName := Ph(phProject) + ' ' + P.Caption;

              sStartSearchPath := ''; b := False;
              if p.HelpFile <> '' then
                sStartSearchPath := p.FullHelpFileName(p.HelpFile, b);

              if not b then sStartSearchPath := '';

              if sStartSearchPath = '' then
                begin
                  sStartSearchPath := ExtractFilePath(p.FileName)+'Help\';
                  if DirExists(sStartSearchPath + MainForm.LNGName) then
                    sStartSearchPath := sStartSearchPath + MainForm.LNGName +'\';
                end
              else
                sStartSearchPath := ExtractFilePath(sStartSearchPath);
              aFind(sStartSearchPath);
            end;
        end;

    if CheckSAD.Checked then
      for i := 0 to CPUList.Count-1 do
        begin
          c := CPUList.List[i];

          sSectionName := 'SAD ' + C.Caption;
          sStartSearchPath := ExtractFilePath(C.ModelDLLFile)+'Help\';
          if DirExists(sStartSearchPath + MainForm.LNGName) then
            sStartSearchPath := sStartSearchPath + MainForm.LNGName+'\';
          aFind(sStartSearchPath);
        end;

  finally
    if pdlg <> nil then pdlg.StopProgressDialog;
    sWords.Free; Strs.Free;
  end;
end;

procedure THelpViewer.EditSearchKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = 13 then
    ButtonSearch.OnClick(nil);
end;

procedure THelpViewer.ButtonSearchShowClick(Sender: TObject);
begin
  PanelSearch.Visible := ButtonSearchShow.Down;
end;

procedure THelpViewer.ListSearchDblClick(Sender: TObject);
var
  itm : TListItem;
begin
  itm := ListSearch.Selected;
  if itm = nil then exit;
  OpenDocFile(itm.SubItems[2]);
end;

procedure THelpViewer.PanelChecksChangeVisible(Sender: TObject);
begin
  PanelSearchParam.ClientHeight :=
    ButtonSearch.Top + ButtonSearch.Height + 5 + PanelChecks.Height;  
end;

end.
