unit HTMLBrowserForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, Menus, StdCtrls, OleCtrls, isp3, ExtCtrls, UConsts,
  SystemPlus, Gauges, SHDocVw;

type
  THTMLBrowser = class(TForm)
    Panel1: TPanel;
    ButtonBackward: TButton;
    ButtonForward: TButton;
    ButtonFresh: TButton;
    ButtonStop: TButton;
    HelpHTML: TWebBrowser;
    PopupMenu1: TPopupMenu;
    MCancel: TMenuItem;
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
  private
    { Private declarations }
  protected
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

Const
  HelpPath : string = 'Help\';
  HelpBrowser: THTMLBrowser = nil;

implementation

uses
  uDesktop,
  UMain, Phrase, ULanguage, UCMConsts, Help, EnvOptionsForm;

{$R *.DFM}

{ Внутренний браузер }
function  OpenHelpBrowser(AName, AContent : string):THTMLBrowser; forward;

function FileNameToURL(AName : string):string;
var
  s : string;
  i : integer;
begin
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

function URLtoFileName(url : string):string;
var
  i : integer;
begin
  i:=Pos('|',url);
  if i<2 then
    begin
      Result:=url;
      exit;
    end;
  Result:=url[i-1]+':'+Copy(url, i+1, high(integer));
  for i:=1 to length(Result) do
    if result[i]='/' then result[i]:='\';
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
var
  s1,s2,s3 : string;
begin
  SplitHelpFileName(AForm.HelpFile, s1, s2, s3);
  if s3='' then s3:=s1;
  if Options.HelpBrowser=btInternal then
    OpenHelpBrowser(s1, s2)
  else
    HelpNavigator.Browser.OpenHelp(ProgramPath+HelpPath+s3);  
end;

procedure StartHelp(URL : string);
var
  s1,s2,s3 : string;
begin
  SplitHelpFileName(URL, s1, s2, s3);
  if s3='' then s3:=s1;
  if Options.HelpBrowser=btInternal then
    OpenHelpBrowser(s1, s2)
  else
    HelpNavigator.Browser.OpenHelp(ProgramPath+HelpPath+s3);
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

function OpenHelpBrowser(AName, AContent : string):THTMLBrowser;
begin
  if not Assigned(HelpBrowser) then
    Application.CreateForm(THTMLBrowser, HelpBrowser);
  Result:=HelpBrowser;
  if Assigned(Result) then
    begin
      Result.BringToScreen;
      if StrIComp(PChar(AName), PChar(GetFileNameFromURL(Result.HelpHTML.LocationURL)))<>0 then
        Result.OpenDocFile(AName);
    end;
end;

{======================== THTMLBrowser =================================}
Procedure THTMLBrowser.LoadPhrase;
Begin
                        Caption:=Ph(phmhbTitle               );
  ButtonStop           .Caption:=Ph(phmhbStop                );
  ButtonFresh          .Caption:=Ph(phmhbFresh               );
End;

Function  THTMLBrowser.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

procedure THTMLBrowser.BringToScreen;
begin
  if WindowState=wsMinimized then WindowState:=wsNormal;
  ShowWindow(Self);
end;

procedure THTMLBrowser.OpenDocFile(AName : string);
begin
  HelpHTML.Navigate(FileNameToURL(AName));
end;

procedure THTMLBrowser.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
end;

procedure THTMLBrowser.FormDestroy(Sender: TObject);
begin
  Application.UnHookMainWindow(HandleEvent);
end;

function THTMLBrowser.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  Result:=false;
  CallHelp:=false;
  StartHelp(Self);
end;

function PosR(C : char; S : string):integer;
begin
  Result:=length(s);
  while Result>0 do
    if S[Result]=C then break else dec(Result);
end;

function IsContentName(s : string):boolean;
var
  i : integer;
begin
  i:=PosR('.',s);
  if i<1 then i:=length(s);
  if length(s)>0 then
    if s[length(s)]='"' then
      Result:=StrIComp(PChar(copy(s,i-5,4)), '_cnt')=0
    else
      Result:=StrIComp(PChar(copy(s,i-4,4)), '_cnt')=0
  else
    Result:=false;
end;

procedure THTMLBrowser.ButtonBackwardClick(Sender: TObject);
begin
  try HelpHTML.GoBack;
  except end;
end;

procedure THTMLBrowser.HelpHTMLDownloadBegin(Sender: TObject);
begin
  ButtonStop.Enabled:=True;
end;

procedure THTMLBrowser.HelpHTMLDownloadComplete(Sender: TObject);
begin
  ButtonStop.Enabled:=False;
end;

procedure THTMLBrowser.ButtonFreshClick(Sender: TObject);
begin
  if HelpHTML.Locationurl<>'' then
    HelpHTML.Navigate(HelpHTML.Locationurl);
end;

procedure THTMLBrowser.ButtonForwardClick(Sender: TObject);
begin
  try HelpHTML.GoForward;
  except end;
end;

procedure THTMLBrowser.MCancelClick(Sender: TObject);
begin
  Hide;
end;

end.
