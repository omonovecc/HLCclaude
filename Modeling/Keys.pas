unit Keys;

interface

uses
  Registry, Windows, SysUtils;

Const

{ Адреса в реестре команд для управления браузером HTML }
  DefaultHTMLKey = '\Software\Classes\Htmlfile\Shell\Open\Command';
  DefaultTopicKey = '\Software\Classes\Htmlfile\Shell\Open\DDEExec\Application';
  DefaultOpenURLKey = '\Software\Classes\Htmlfile\Shell\Open\DDEExec\Topic';
  DefaultFileFormat = '\Software\Classes\Htmlfile\Shell\Open\DDEExec';
  NetscapeKey = '\software\Microsoft\Windows\CurrentVersion\App paths\Netscape.exe';
  IExploreKey = '\software\Microsoft\Windows\CurrentVersion\App paths\IExplore.exe';

{ Адреса для сохранения переменных системы }
  Root = HKEY_CURRENT_USER; //HKEY_USERS;
  RootKey : string = '\Software\HLCCAD\'; //HKEY_USERS
  HelpBrowserTypeKey = 'HelpBrowser\BrowserType'; { string (Default, IExplore, NetScape, Internal }
  ModelingInSecondThreadKey = 'Modeling\SecondThread'; { string (Default, IExplore, NetScape, Internal }
  ContactViewTypeKey = 'Modeling\ContactViewTypeKey';
  SaveTimeKey           = 'ModelingOptions\Save time';
  UseTestKey            = 'ModelingOptions\Use test';
  UseSubTestKey         = 'ModelingOptions\Use sub test';
  SaveTraceKey          = 'ModelingOptions\Store trace';
  ShowStartupOptionsKey = 'ModelingOptions\Show startup options';
  TimeLimitKey          = 'ModelingOptions\Time limit';
  NoneStopModelingKey   = 'ModelingOptions\NoneStop Modeling';
  RealTimeKey           = 'ModelingOptions\RealTime Modeling';
  UpdateAlwaysKey       = 'ModelingOptions\Update always';

{ Читает строку относительно RootKey }
function  GetRegStr(const aKey,aDefault : string; aModified : boolean):string;
procedure SetRegStr(const aKey, aValue : string);
procedure SoftKey(s : string); { Example: SoftKey('PhraseEditor\1.0\') }

function  GetRegInt(const aKey: string; aDefault : integer; aModified : boolean):integer;
procedure SetRegInt(const aKey: string; aValue: integer);
procedure SetRegBoolean(const aKey: string; aValue: boolean);
function  GetRegBoolean(const aKey: string; aDefault,aModified : boolean):boolean;

implementation

{ From SystemPlus.pas !!! }
function  RCharPos(c : char; s : string):integer;
var p1,p2 : PChar;
begin
  if length(s)<1 then begin Result:=0; exit; end;
  p1:=PChar(s);
  p2:=StrRScan(p1, c);
  if Assigned(p2) then
    Result:=integer(p2-p1+1)
  else
    Result:=0;
end;

procedure SoftKey(s : string);
begin
  RootKey:='Software\'+s+'\';
end;

function GetRegStr(const aKey,aDefault : string; aModified : boolean):string;
var
  R : TRegistry;
  i : integer;
begin
  Result:='';
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=Root;
      i:=RCharPos('\', AKey);
      if R.OpenKey(RootKey+Copy(AKey,1,i-1), true) {and r.KeyExists(Copy(AKey,i+1,High(integer)))} then
        Result:=R.ReadString(Copy(AKey,i+1,High(integer)))
      else
        begin
          if aModified then SetRegStr(aKey,aDefault);
          Result:=aDefault;
        end;
    finally
      R.Free;
    end;
  except
    if aModified then SetRegStr(aKey,aDefault);
    Result:=aDefault;
  end;
end;

procedure SetRegStr(const aKey, aValue : string);
var
  R : TRegistry;
  i : integer;
begin
  R:=TRegistry.Create;
  try
    R.RootKey:=Root;
    i:=RCharPos('\', AKey);
    if R.OpenKey(RootKey+Copy(AKey,1,i-1), true) then
      R.WriteString(Copy(AKey,i+1,High(integer)), AValue);
  finally
    R.Free;
  end;
end;

procedure SetRegInt(const aKey: string; AValue: integer);
var
  R : TRegistry;
  i : integer;
begin
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=Root;
      i:=RCharPos('\', AKey);
      if R.OpenKey(RootKey+Copy(AKey,1,i-1), true) then
        R.WriteInteger(Copy(AKey,i+1,High(integer)),aValue);
    finally
      R.Free;
    end;
  except
  end;
end;

function  GetRegInt(const aKey: string; aDefault : integer; aModified : boolean):integer;
var
  R : TRegistry;
  i : integer;
begin
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=Root;
      i:=RCharPos('\', AKey);
      if R.OpenKey(RootKey+Copy(AKey,1,i-1), true) then
        Result:=R.ReadInteger(Copy(AKey,i+1,High(integer)))
      else
        begin
          SetRegInt(aKey,aDefault);
          Result:=aDefault;
        end;
    finally
      R.Free;
    end;
  except
    SetRegInt(aKey,aDefault);
    Result:=aDefault;
  end;
end;

procedure SetRegBoolean(const aKey: string; AValue: boolean);
var
  R : TRegistry;
  i : integer;
begin
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=Root;
      i:=RCharPos('\', AKey);
      if R.OpenKey(RootKey+Copy(AKey,1,i-1), true) then
        R.WriteBool(Copy(AKey,i+1,High(integer)),aValue);
    finally
      R.Free;
    end;
  except
  end;
end;

function  GetRegBoolean(const aKey: string; aDefault,aModified : boolean):boolean;
var
  R : TRegistry;
  i : integer;
begin
  try
    R:=TRegistry.Create;
    try
      R.RootKey:=Root;
      i:=RCharPos('\', AKey);
      if R.OpenKey(RootKey+Copy(AKey,1,i-1), true) then
        Result:=R.ReadBool(Copy(AKey,i+1,High(integer)))
      else
        begin
          Result:=aDefault;
          SetRegBoolean(aKey,aDefault);
        end;
    finally
      R.Free;
    end;
  except
    Result:=aDefault;
    SetRegBoolean(aKey,aDefault);
  end;
end;

end.
