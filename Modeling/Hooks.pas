unit Hooks;

interface

Uses
  SysUtils, Windows, Forms//, HTMLBrowserForm
  ,MemoryWizard ,SessionTreeForm;

Const
  ShiftState : boolean = False;

implementation

const
  HookID   : THandle = 0; { Key hook ID }
  HookStr1 : string[11] = ''#$17'&'#$17'%'#$12'#&..'#$1E' '; //'i like hlccad'
  HookStr2 : string[11] = '???????????';

const n: integer = 0;

procedure NewChar(c: byte);
begin
{$IFDEF Debug}
  HookStr2:=Copy(HookStr2,2,length(HookStr2)-1)+char(c);
  inc(n);
  if n=11 then
    n:=0;
  if HookStr1<>HookStr2 then exit;
  ShowObjectsViewer;
{$ENDIF}
end;

function HookKeysProc(code: Integer; wparam: WPARAM; lparam: LPARAM): LRESULT; stdcall;
begin
  if Code<0 then
    begin
      Result:=CallNextHookEx(HookID, code, wparam, lparam);
      exit;
    end;
  if WParam=vk_shift then
    ShiftState:=lparam and (1 shl 31)=0;
{$IFDEF Debug}
  if lparam and (1 shl 31)=0 then
    NewChar((lparam shr 16) and $FF);
{$ENDIF}
(*  if lparam and $A0000000=$20000000 then { Alt=1, Pressed }
    if (wparam=vk_F1) and Assigned(HelpBrowser) then { Alt+F1 }
      begin
        if HelpBrowser.WindowState=wsMinimized then
          HelpBrowser.WindowState:=HelpBrowser.AncientWindowState;
        HelpBrowser.BringToScreen;
      end;*)
  Result:=CallNextHookEx(HookID, code, wparam, lparam);
end;

Initialization
  HookID := SetWindowsHookEx(WH_KEYBOARD, HookKeysProc, 0,  GetCurrentThreadID);

finalization
  if HookID<>0 then
    UnhookWindowsHookEx(HookID);
end.
