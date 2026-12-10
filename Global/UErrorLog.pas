unit UErrorLog;
{ Catches every unhandled exception of the application and writes it to the
  error log (see ULog):
  - exception class and message (for an access violation the message contains
    the address), the component that raised it and the active form;
  - the unit and source line where it happened, if a detailed map file
    (Hlccad.map next to the exe, from the SAME build) is present;
  - the TRAIL of the last user actions before the error: mouse clicks (with the
    clicked control, click coordinates and, for images, the form caption),
    menu commands, hotkeys, window changes. For TImageWithScroll the click is
    also given in drawing coordinates (with the scroll offset applied).
    Typed text is NOT recorded.

  To enable: add  UErrorLog  to the "uses" clause of Hlccad.dpr.
  For source lines also set Project -> Options -> Linker -> Map file: Detailed
  and rebuild (Build All).
  Own steps can be added to the trail with  TraceAction('what happened');
  The standard error dialog is still shown. }

interface

procedure TraceAction(const Msg: string);
{ adds a step to the trail of recent actions (call it from the main thread or
  from any thread) }

implementation

uses
  Windows, Messages, SysUtils, Classes, Controls, Forms, Menus, StdCtrls,
  ExtCtrls, UImageWithScroll, ULog;

const
  TraceMax = 40;

type
  TErrorHook = class
    procedure HandleException(Sender: TObject; E: Exception);
    procedure ActiveFormChange(Sender: TObject);
  end;

var
  Hook: TErrorHook;
  OldFormChange: TNotifyEvent;
  MsgHook: HHOOK;
  MapLines: TStringList;
  MapTried: Boolean;
  TraceLock: TRTLCriticalSection;
  TraceText: array[0..TraceMax - 1] of string;
  TraceTime: array[0..TraceMax - 1] of string;
  TraceCnt: array[0..TraceMax - 1] of Integer;
  TracePos: Integer;     // next free slot
  TraceTotal: Integer;   // used slots (max TraceMax)
  ErrNo: Integer;
  LastKey: string;
  LastTick: DWORD;
  RepeatCnt: Integer;

{ ---------------- trail of actions ---------------- }

procedure TraceAction(const Msg: string);
var
  last: Integer;
begin
  try
    EnterCriticalSection(TraceLock);
    try
      if TraceTotal > 0 then
      begin
        last := (TracePos - 1 + TraceMax) mod TraceMax;
        if TraceText[last] = Msg then
        begin
          Inc(TraceCnt[last]);
          TraceTime[last] := FormatDateTime('hh:nn:ss.zzz', Now);
          Exit;
        end;
      end;
      TraceText[TracePos] := Msg;
      TraceTime[TracePos] := FormatDateTime('hh:nn:ss.zzz', Now);
      TraceCnt[TracePos] := 1;
      TracePos := (TracePos + 1) mod TraceMax;
      if TraceTotal < TraceMax then Inc(TraceTotal);
    finally
      LeaveCriticalSection(TraceLock);
    end;
  except
  end;
end;

procedure DumpTrace(No: Integer);
var
  i, idx, start: Integer;
  s: string;
begin
  EnterCriticalSection(TraceLock);
  try
    if TraceTotal = 0 then
    begin
      LogLine('Trail #' + IntToStr(No), '(no recorded actions)');
      Exit;
    end;
    start := (TracePos - TraceTotal + TraceMax) mod TraceMax;
    for i := 0 to TraceTotal - 1 do
    begin
      idx := (start + i) mod TraceMax;
      s := TraceTime[idx] + '  ' + TraceText[idx];
      if TraceCnt[idx] > 1 then
        s := s + '  x' + IntToStr(TraceCnt[idx]);
      LogLine('Trail #' + IntToStr(No) + ' ' + IntToStr(i + 1) + '/' +
        IntToStr(TraceTotal), s);
    end;
  finally
    LeaveCriticalSection(TraceLock);
  end;
end;

{ ---------------- describing controls ---------------- }

function Describe(Sender: TObject): string;
var
  C: TComponent;
begin
  if Sender = nil then
  begin
    Result := 'nil';
    Exit;
  end;
  try
    Result := Sender.ClassName;
    if Sender is TComponent then
    begin
      C := TComponent(Sender);
      if C.Name <> '' then
        Result := Result + ' ' + C.Name;
      if (C.Owner <> nil) and (C.Owner.Name <> '') then
        Result := Result + ' in ' + C.Owner.ClassName + ' ' + C.Owner.Name;
    end;
  except
    Result := '?';
  end;
end;

function ActiveFormName: string;
begin
  Result := '-';
  try
    if Screen.ActiveForm <> nil then
      Result := Screen.ActiveForm.ClassName + ' ' + Screen.ActiveForm.Name;
  except
  end;
end;

function ControlText(C: TControl): string;
var
  Buf: array[0..127] of Char;
begin
  Result := '';
  try
    { text typed by the user is not recorded }
    if (C is TCustomEdit) or (C is TCustomComboBox) then Exit;
    Buf[0] := #0;
    C.GetTextBuf(Buf, SizeOf(Buf));
    Result := StringReplace(StrPas(Buf), '&', '', [rfReplaceAll]);
    if Length(Result) > 50 then Result := Copy(Result, 1, 50) + '...';
  except
    Result := '';
  end;
end;

function ControlAt(const M: TMsg): string;
var
  W: TWinControl;
  C, C2: TControl;
  P, PC: TPoint;
  t: string;
begin
  W := FindControl(M.hwnd);
  if W = nil then
  begin
    Result := 'window ' + IntToHex(M.hwnd, 8);
    Exit;
  end;
  C := W;
  P := Point(SmallInt(LoWord(M.lParam)), SmallInt(HiWord(M.lParam)));
  PC := P;   { click position inside the clicked control }
  C2 := W.ControlAtPos(P, True);
  if C2 <> nil then
  begin
    C := C2;
    PC := Point(P.X - C2.Left, P.Y - C2.Top);
  end;
  Result := Describe(C);
  t := ControlText(C);
  if t <> '' then Result := Result + ' "' + t + '"';
  Result := Result + ' at (' + IntToStr(PC.X) + ',' + IntToStr(PC.Y) + ')';
  try
    { picture with scroll: also give the position on the whole drawing }
    if C is TImageWithScroll then
      Result := Result + ' drawing=(' +
        IntToStr(PC.X + TImageWithScroll(C).Delta.X) + ',' +
        IntToStr(PC.Y + TImageWithScroll(C).Delta.Y) + ')';
    { caption of the window that holds the picture }
    if (C is TImage) and (C.Owner is TForm) then
      Result := Result + ' form "' + TForm(C.Owner).Caption + '"';
  except
  end;
end;

function FocusName: string;
begin
  Result := '-';
  try
    if Screen.ActiveControl <> nil then
      Result := Describe(Screen.ActiveControl);
  except
  end;
end;

function MenuName(ID, Notify: Integer): string;
var
  Mn: TMenu;
  Item: TMenuItem;
begin
  Result := 'id=' + IntToStr(ID);
  try
    Mn := nil;
    if (Screen.ActiveForm <> nil) and (Screen.ActiveForm.Menu <> nil) then
      Mn := Screen.ActiveForm.Menu
    else if (Application.MainForm <> nil) and (Application.MainForm.Menu <> nil) then
      Mn := Application.MainForm.Menu;
    if Mn <> nil then
    begin
      Item := Mn.FindItem(ID, fkCommand);
      if Item <> nil then
      begin
        Result := 'menu "' + StringReplace(Item.Caption, '&', '', [rfReplaceAll]) + '"';
        if (Item.Parent <> nil) and (Item.Parent.Caption <> '') then
          Result := 'menu "' + StringReplace(Item.Parent.Caption, '&', '', [rfReplaceAll]) +
            ' > ' + StringReplace(Item.Caption, '&', '', [rfReplaceAll]) + '"';
        if Item.Name <> '' then Result := Result + ' (' + Item.Name + ')';
      end;
    end;
  except
  end;
  if Notify = 1 then Result := Result + ' [hotkey]';
end;

function KeyText(VK: Integer): string;
var
  Ctrl, Alt, Shift: Boolean;
  Base, Mods: string;
begin
  Ctrl := GetKeyState(VK_CONTROL) < 0;
  Alt := GetKeyState(VK_MENU) < 0;
  Shift := GetKeyState(VK_SHIFT) < 0;
  case VK of
    VK_SHIFT, VK_CONTROL, VK_MENU:
      begin
        Result := '';
        Exit;
      end;
    VK_RETURN: Base := 'Enter';
    VK_ESCAPE: Base := 'Esc';
    VK_TAB: Base := 'Tab';
    VK_DELETE: Base := 'Del';
    VK_BACK: Base := 'Backspace';
    VK_INSERT: Base := 'Ins';
    VK_HOME: Base := 'Home';
    VK_END: Base := 'End';
    VK_PRIOR: Base := 'PgUp';
    VK_NEXT: Base := 'PgDn';
    VK_UP: Base := 'Up';
    VK_DOWN: Base := 'Down';
    VK_LEFT: Base := 'Left';
    VK_RIGHT: Base := 'Right';
    VK_F1..VK_F12: Base := 'F' + IntToStr(VK - VK_F1 + 1);
  else
    if (Ctrl or Alt) and (((VK >= Ord('A')) and (VK <= Ord('Z'))) or
      ((VK >= Ord('0')) and (VK <= Ord('9')))) then
      Base := Chr(VK)
    else
      Base := '(text)';   { plain typing is not recorded character by character }
  end;
  Mods := '';
  if Ctrl then Mods := Mods + 'Ctrl+';
  if Alt then Mods := Mods + 'Alt+';
  if Shift and (Base <> '(text)') then Mods := Mods + 'Shift+';
  Result := Mods + Base;
end;

procedure TraceMessage(const M: TMsg);
var
  k: string;
begin
  case M.message of
    WM_LBUTTONDOWN: TraceAction('click ' + ControlAt(M));
    WM_LBUTTONDBLCLK: TraceAction('double-click ' + ControlAt(M));
    WM_RBUTTONDOWN: TraceAction('right-click ' + ControlAt(M));
    WM_KEYDOWN, WM_SYSKEYDOWN:
      begin
        k := KeyText(M.wParam);
        if k <> '' then TraceAction('key ' + k + ' in ' + FocusName);
      end;
    WM_COMMAND:
      if M.lParam = 0 then   { menu item or accelerator }
        TraceAction('command ' + MenuName(LoWord(M.wParam), HiWord(M.wParam)));
  end;
end;

function GetMsgProc(Code: Integer; wParam: WPARAM; lParam: LPARAM): LRESULT; stdcall;
begin
  if (Code = HC_ACTION) and (wParam = PM_REMOVE) then
  try
    TraceMessage(PMsg(lParam)^);
  except
  end;
  Result := CallNextHookEx(MsgHook, Code, wParam, lParam);
end;

{ ---------------- address -> unit and line (Hlccad.map) ---------------- }

function MapLookup(Addr: Pointer): string;
var
  fn, S, Tok, CurUnit, BestUnit: string;
  i, j, k, L, p, LastNum, BestLine, Off, BestOff, Target: Integer;
begin
  Result := 'address unknown';
  try
    if Addr = nil then Exit;
    Target := Integer(Cardinal(Addr)) - Integer(Cardinal(HInstance)) - $1000;
    if (Target < 0) or (Target > $7FFFFFF) then
    begin
      Result := 'address is outside Hlccad.exe';
      Exit;
    end;
    if not MapTried then
    begin
      MapTried := True;
      fn := ChangeFileExt(ParamStr(0), '.map');
      if FileExists(fn) then
      begin
        MapLines := TStringList.Create;
        MapLines.LoadFromFile(fn);
      end;
    end;
    if MapLines = nil then
    begin
      Result := 'no .map file next to exe (Project Options - Linker - Map file: Detailed)';
      Exit;
    end;

    BestOff := -1;
    BestLine := 0;
    BestUnit := '';
    CurUnit := '';
    for i := 0 to MapLines.Count - 1 do
    begin
      S := MapLines[i];
      if Copy(S, 1, 17) = 'Line numbers for ' then
      begin
        CurUnit := Copy(S, 18, MaxInt);
        p := Pos(' segment ', CurUnit);
        if p > 0 then CurUnit := Copy(CurUnit, 1, p - 1);
        Continue;
      end;
      if CurUnit = '' then Continue;
      LastNum := -1;
      L := Length(S);
      j := 1;
      while j <= L do
      begin
        while (j <= L) and ((S[j] = ' ') or (S[j] = #9)) do Inc(j);
        k := j;
        while (k <= L) and (S[k] <> ' ') and (S[k] <> #9) do Inc(k);
        if k > j then
        begin
          Tok := Copy(S, j, k - j);
          if Pos(':', Tok) > 0 then
          begin
            if (LastNum >= 0) and (Copy(Tok, 1, 4) = '0001') then
            begin
              Off := StrToIntDef('$' + Copy(Tok, 6, 8), -1);
              if (Off >= 0) and (Off <= Target) and (Off > BestOff) then
              begin
                BestOff := Off;
                BestLine := LastNum;
                BestUnit := CurUnit;
              end;
            end;
          end
          else
            LastNum := StrToIntDef(Tok, -1);
        end;
        j := k;
      end;
    end;

    if BestOff < 0 then
      Result := 'not found in .map'
    else
    begin
      Result := BestUnit + ' line ' + IntToStr(BestLine);
      if Target - BestOff > 1024 then
        Result := Result + ' (approx, probably not project code or .map from another build)';
    end;
  except
    Result := 'map lookup failed';
  end;
end;

{ ---------------- hooks ---------------- }

procedure TErrorHook.ActiveFormChange(Sender: TObject);
begin
  try
    if Screen.ActiveForm <> nil then
      TraceAction('window ' + Screen.ActiveForm.ClassName + ' "' +
        Screen.ActiveForm.Caption + '"');
  except
  end;
  if Assigned(OldFormChange) then OldFormChange(Sender);
end;

procedure TErrorHook.HandleException(Sender: TObject; E: Exception);
var
  Where, Key: string;
begin
  Where := MapLookup(ExceptAddr);
  Key := E.ClassName + '|' + E.Message + '|' + Where;
  if (Key = LastKey) and (GetTickCount - LastTick < 5000) then
  begin
    { the same error repeating: do not flood the log }
    Inc(RepeatCnt);
    LastTick := GetTickCount;
    LogLine('Unhandled #' + IntToStr(ErrNo),
      'same error again (x' + IntToStr(RepeatCnt + 1) + ')');
  end
  else
  begin
    Inc(ErrNo);
    LastKey := Key;
    RepeatCnt := 0;
    LastTick := GetTickCount;
    LogError('Unhandled #' + IntToStr(ErrNo), E.ClassName + ': ' + E.Message +
      ' | sender=' + Describe(Sender) +
      ' | activeform=' + ActiveFormName +
      ' | at ' + Where);
    DumpTrace(ErrNo);
  end;
  Application.ShowException(E);
end;

initialization
  InitializeCriticalSection(TraceLock);
  Hook := TErrorHook.Create;
  Application.OnException := Hook.HandleException;
  OldFormChange := Screen.OnActiveFormChange;
  Screen.OnActiveFormChange := Hook.ActiveFormChange;
  MsgHook := SetWindowsHookEx(WH_GETMESSAGE, GetMsgProc, 0, GetCurrentThreadId);

finalization
  if MsgHook <> 0 then UnhookWindowsHookEx(MsgHook);
  Screen.OnActiveFormChange := OldFormChange;
  Application.OnException := nil;
  Hook.Free;
  MapLines.Free;
  DeleteCriticalSection(TraceLock);

end.
