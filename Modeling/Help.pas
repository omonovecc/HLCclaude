unit Help;

interface

Uses
  DDEMan, SystemPlus, Windows, Keys, Registry, SysUtils;

Type
  TBrowserType = (btDefault, btIExplore, btNetscape, btInternal);
  THelpBrowser = class
    protected
      App, Topic, Activate, OpenURL, FileFormat : string;
      DDEClientConv : TDDEClientConv;
      function ExpFileName(AFile : string):string;
    public
      procedure OpenHelp(AFile : string); virtual;
      procedure Start; virtual;
      constructor Create;
      destructor  Destroy; override;
  end;

  THelp = class
    protected
      FBrowser: THelpBrowser;
      procedure SetBrowser(ABrowser: THelpBrowser);
      function  GetBrowser: THelpBrowser;
    public
      property Browser: THelpBrowser read GetBrowser write SetBrowser;
      destructor Destroy; override;
  end;

  { Ѕраузер HTML по умолчанию (стартует на расширение HTML) }
  TDefault = class(THelpBrowser)
    constructor Create;
  end;

  TNetscape = class(THelpBrowser)
    constructor Create;
  end;

  TIExplore = class(THelpBrowser)
    constructor Create;
  end;

procedure SetBrowserType(AType : TBrowserType);

const
  HelpNavigator: THelp = nil;

implementation

function THelpBrowser.ExpFileName(AFile : string):string;
var
  i : integer;
begin
  i:=Pos('%1', FileFormat);
  if i<=0 then
    Result:=AFile+FileFormat
  else
    Result:=Copy(FileFormat, 1, i-1)+AFile+Copy(FileFormat, i+2, High(integer));
  i:=Pos(',',Result);
  if i>0 then
    Result:='"'+Copy(Result,1,i-1)+'"'+Copy(Result,i,high(integer));
  for i:=1 to length(result) do
    if result[i]='\' then result[i]:='/';
end;

procedure THelpBrowser.OpenHelp(AFile : string);
begin
  DDEClientConv.ServiceApplication := App;
  DDEClientConv.SetLink(Topic,OpenURL);
  if DDEClientConv.OpenLink then
    begin
      DDEClientConv.RequestData(ExpFileName(AFile));
      DDEClientConv.CloseLink;
    end;
  DDEClientConv.SetLink(Topic, Activate);
  if DDEClientConv.OpenLink then { Opens the link}
    begin
      DDEClientConv.RequestData('0xFFFFFFFF'); { sets the session to the last active window, or a new window}
      DDEClientConv.CloseLink;
   end;
end;

procedure THelpBrowser.Start;
begin
  DDEClientConv.ServiceApplication := App;
  DDEClientConv.SetLink(Topic, Activate);
  if DDEClientConv.OpenLink then { Opens the link}
    DDEClientConv.CloseLink;
end;

constructor THelpBrowser.Create;
begin
  inherited Create;
  DDEClientConv:=TDDEClientConv.Create(nil);
  DDEClientConv.ConnectMode:=ddeManual;
end;

destructor  THelpBrowser.Destroy;
begin
  DDEClientConv.Free;
  inherited Destroy;
end;

{=====================================================================}

procedure THelp.SetBrowser(ABrowser: THelpBrowser);
begin
  if FBrowser=ABrowser then exit;
  FBrowser.Free;
  FBrowser:=ABrowser;
end;

function  THelp.GetBrowser: THelpBrowser;
begin
  Result:=FBrowser;
end;

destructor THelp.Destroy;
begin
  Browser:=nil;
  inherited Destroy;
end;

{====================================================================}

constructor TDefault.Create;
var
  i : integer;
begin
  inherited Create;
  App:=GetRegKey(HKEY_LOCAL_MACHINE, DefaultHTMLKey);
  if length(App)>0 then { ”далить обрамл€ющие апострофы }
    if App[length(App)]='"' then
      App:=Copy(App, 2, length(App)-2);
  Topic:=GetRegKey(HKEY_LOCAL_MACHINE, DefaultTopicKey);
  Activate:='WWW_Activate';
  OpenURL:=GetRegKey(HKEY_LOCAL_MACHINE, DefaultOpenURLKey);
  FileFormat:=GetRegKey(HKEY_LOCAL_MACHINE, DefaultFileFormat);
  repeat
    i:=Pos('"', FileFormat);
    if i<=0 then break;
    FileFormat:=Copy(FileFormat,1,i-1)+Copy(FileFormat,i+1, high(integer));
  until false;
end;

{====================================================================}

constructor TNetscape.Create;
begin
  inherited Create;
  App:=GetRegKey(HKEY_LOCAL_MACHINE, NetscapeKey);
  Topic:='Netscape';
  Activate:='WWW_Activate';
  OpenURL:='WWW_OpenURL';
  FileFormat:=',,-1,1,,,';
end;

{====================================================================}

constructor TIExplore.Create;
begin
  inherited Create;
  App:=GetRegKey(HKEY_LOCAL_MACHINE, IExploreKey);
  Topic:='IExplore';
  Activate:='WWW_Activate';
  OpenURL:='WWW_OpenURL';
  FileFormat:='file:%1,,-1,,,,,';
end;

{=====================================================================}
function StrToBrowserType(s : string):TBrowserType;
begin
  if StrIComp(PChar(s),'Internal')=0 then Result:=btInternal else
    if StrIComp(PChar(s),'Netscape')=0 then Result:=btNetscape else
      if StrIComp(PChar(s),'IExplore')=0 then Result:=btIExplore else
        Result:=btDefault;
end;

function BrowserTypeToStr(bt : TBrowserType):string;
const
  s : array[0..3] of string = (
    'Default', 'IExplore', 'Netscape', 'Internal'
    );
begin
  Result:=s[ord(bt)];
end;

procedure SetBrowserType(AType : TBrowserType);
begin
  Case AType of
    btDefault: HelpNavigator.Browser:=TDefault.Create;
    btIExplore: HelpNavigator.Browser:=TIExplore.Create;
    btNetscape: HelpNavigator.Browser:=TNetscape.Create;
  end;
end;

initialization
  HelpNavigator:=THelp.Create;
  HelpNavigator.Browser:=TDefault.Create;

finalization
  HelpNavigator.Free;

end.
