unit ExtSoft;

interface

Uses
  Classes, SysUtils, Windows;

Type
  TShowWindow = (swShowHide, swShowMinimized, swShowMaximized,
                 swShowMinNoActive, swShowNA, swShowNormal);

  { Priority class }
  TPriority = (pcIdlePriority, pcNormalPriority, pcHighPriority, pcRealtimePriority);

// облегченная версия ExecApp
function ExecSoft(ASoft, AStartDir : string;
                  AShow            : TShowWindow;
                  AWait            : boolean;
                  APriority        : TPriority):boolean;

function ExecApp(ASoft, AParams, AStartDir : string;
                 AShow : TShowWindow;
                 APriority : TPriority;
                 Wait: boolean;
                 aProcInfo: PProcessInformation;
                 WaitProc : TNotifyEvent = nil):boolean;

function APIPriorityClass(APriority : TPriority):integer;

implementation

Uses
  uStrs;

function APIShowWindow(AShow : TShowWindow):integer;
Const
  sw_API : array[0..5] of integer = (
    SW_HIDE, SW_SHOWMINIMIZED, SW_SHOWMAXIMIZED,
    SW_SHOWMINNOACTIVE, SW_SHOWNA, SW_SHOWNORMAL );
begin
  Result:=sw_API[ord(AShow)];
end;

function APIPriorityClass(APriority : TPriority):integer;
Const
  pc_API : array[0..3] of integer = (IDLE_PRIORITY_CLASS,
    NORMAL_PRIORITY_CLASS, HIGH_PRIORITY_CLASS, REALTIME_PRIORITY_CLASS);
begin
  Result:=pc_API[ord(APriority)];
end;

function ExecApp(ASoft, AParams, AStartDir : string;
                 AShow : TShowWindow; APriority : TPriority; Wait: boolean;
                 aProcInfo: PProcessInformation; WaitProc : TNotifyEvent = nil):boolean;
var
  StartupInfo       : TStartupinfo;
  ProcessInfo       : TProcessInformation;
  ProcInfoPtr       : PProcessInformation;
begin
  FillChar(StartupInfo,Sizeof(StartupInfo),#0);
  StartupInfo.cb := Sizeof(StartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow := APIShowWindow(AShow);
  if assigned(aProcInfo) then ProcInfoPtr := aProcInfo else ProcInfoPtr := @ProcessInfo;
  Result := CreateProcess(PCHar(ASoft),
                   PChar(AParams),
                   nil,
                   nil,
                   False,
                   CREATE_NEW_CONSOLE or APIPriorityClass(APriority),
                   nil,
                   PChar(aStartDir),
                   Startupinfo,
                   ProcInfoPtr^);
  if Result and Wait then
    if @WaitProc=nil then WaitForSingleObject(ProcInfoPtr^.hProcess,INFINITE)
      else
        while WaitForSingleObject(ProcInfoPtr^.hProcess,1000)>0 do
          try
            WaitProc(nil);
          except
            Result:=False;
            exit;
          end;
end;

function ExecSoft(ASoft, AStartDir : string; AShow : TShowWindow; AWait: boolean; APriority : TPriority):boolean;
begin
  result := false;
  while length(aSoft)>0 do if aSoft[1]=' ' then aSoft:=copy(aSoft,2,high(integer)) else break;
//  CutFirstSubStr(
  if length(aSoft)<1 then exit;
  if Pos(' ',aSoft)>1 then
    result := ExecApp(copy(aSoft,1,Pos(' ',aSoft)-1), aSoft, aStartDir, aShow, aPriority, aWait, nil)
  else
    result := ExecApp(aSoft, aSoft, aStartDir, aShow, aPriority, aWait, nil);
end;

end.
