//
//  Form1 = class(TForm)
//    Procedure   OnMoving(Var Message: TMessage); message WM_MOVING;
//    Procedure   OnSizing(Var Message: TMessage); message WM_SIZING;
//  End;
//
unit WindowsPlus;

interface

Uses
  Messages, Windows, Forms, Controls, Classes, stdctrls;

Procedure OnGridMoving(Var Message: TMessage; Grid : integer);
Procedure OnGridSizing(Var Message: TMessage; Grid : integer);
Function  ShowPopupForm(Form : TForm; Pos : TPoint) : integer;
Function  SelectFormTab(Form : TForm; Tab : integer) : TWinControl;
Function  GetTextSize(const Text : string; FontHeight : integer) : TPoint;
Function  IncFormCaption(Form : TForm; const Tail : string) : integer;

function AltKeyDown : boolean;
function CtrlKeyDown : boolean;
function ShiftKeyDown : boolean;

Const
  ShiftState : boolean = False;
  CtrlState  : boolean = False;

implementation

Uses
  SysUtils, USystem, Wintypes, Winprocs;

Const
  HookID : THandle = 0;

function AltKeyDown : boolean;
begin
 result:=(Word(GetKeyState(VK_MENU)) and $8000)<>0;
end;
function CtrlKeyDown : boolean;
begin
 result:=(Word(GetKeyState(VK_CONTROL)) and $8000)<>0;
end;
function ShiftKeyDown : boolean;
begin
 result:=(Word(GetKeyState(VK_SHIFT)) and $8000)<>0;
end;

procedure SetListBoxHorScroll(ListBox1 : TListBox);
var
  I, MaxWidth : Integer;
begin
  MaxWidth := 0;
  for I := 0 to ListBox1.Items.Count - 1 do
    if MaxWidth < ListBox1.Canvas.TextWidth(ListBox1.Items.Strings[I]) then
      MaxWidth := ListBox1.Canvas.TextWidth(ListBox1.Items.Strings[I]);
  SendMessage(ListBox1.Handle, LB_SETHORIZONTALEXTENT, MaxWidth + 2, 0);
end;

procedure FormHideTitlebar(Form : TForm);
var
  Save : Longint;
begin
  With Form do
    begin
      if BorderStyle = bsNone then Exit;
      Save := GetWindowLong(Handle, GWL_STYLE);
      if (Save and WS_CAPTION) = WS_CAPTION then
        begin
          case Form.BorderStyle of
            bsSingle, bsSizeable : SetWindowLong(Handle, GWL_STYLE, Save and (Not WS_CAPTION) or WS_BORDER);
            bsDialog : SetWindowLong(Handle, GWL_STYLE, Save and (Not WS_CAPTION) or DS_MODALFRAME or WS_DLGFRAME);
          end;
          Height := Form.Height - GetSystemMetrics(SM_CYCAPTION);
          Refresh;
        end;
    end;
end;

procedure FormShowTitlebar(Form : TForm);
var
  Save : Longint;
begin
  With Form do
    begin
      if BorderStyle = bsNone then Exit;
      Save := GetWindowLong(Handle, GWL_STYLE);
      if (Save and WS_CAPTION) <> WS_CAPTION then
        begin
          case BorderStyle of
            bsSingle, bsSizeable : SetWindowLong(Handle, GWL_STYLE, Save or WS_CAPTION or WS_BORDER);
            bsDialog : SetWindowLong(Handle, GWL_STYLE, Save or WS_CAPTION or DS_MODALFRAME or WS_DLGFRAME);
          end;
          Height := Height + getSystemMetrics(SM_CYCAPTION);
          Refresh;
        end;
    end;
end;

//Application.onDeactivate := FormDeactivate;

Function  SelectFormTab(Form : TForm; Tab : integer) : TWinControl;
Var I : integer;
Begin
  Result:=nil;
  For I:=0 to Form.ComponentCount-1 do
    Begin
      Result:=Pointer(Form.Components[I]);
      if Result is TWinControl then
        if Result.TabStop and (Result.TabOrder=Tab) then Break;
      Result:=nil;
    End;
End;

Function  ShowPopupForm(Form : TForm; Pos : TPoint) : integer;
Var
  SaveCursor  : TCursor;
  CloseAction : TCloseAction;
Begin
  With Form do
    Begin
      CancelDrag;
      SaveCursor := Screen.Cursor;
      Screen.Cursor := crDefault;
      if Pos.X+Width>Screen.Width then Dec(Pos.X,Width);
      if Pos.Y+Height>Screen.Height then Pos.Y:=Screen.Height-Height;
      Left:=Pos.X; Top:=Pos.Y;
      try
        Show;
        try
          SendMessage(Handle, CM_ACTIVATE, 0, 0);
          ModalResult := 0;
          repeat
            Application.HandleMessage;
            if Application.Terminated then ModalResult := mrCancel else
              if ModalResult <> 0 then
                try
                  CloseAction := caNone;
                  if CloseQuery then
                  begin
                    CloseAction := caHide;
                    if Assigned(OnClose) then OnClose(Form,CloseAction);
                  end;
                  case CloseAction of
                    caNone: ModalResult := 0;
                    caFree: Release;
                  end;
                except
                  ModalResult := 0;
                  Application.HandleException(Form);
                end;
          until ModalResult <> 0;
          Result := ModalResult;
          SendMessage(Handle, CM_DEACTIVATE, 0, 0);
        finally
          Hide;
        end;
      finally
        Screen.Cursor := SaveCursor;
      End;
    End;
End;

Procedure OnGridMoving(Var Message: TMessage; Grid : integer);
Const
  RE : TPoint = (X:0;Y:0);
Var
  R    : TRect;
  P,PP : TPoint;
begin
  R:=TRect(Pointer(Message.LParam)^);
  P:=R.TopLeft;

  Dec(P.X,RE.X); Dec(P.Y,RE.Y);
  PP:=PointToGrid(P,Grid);
  RE.X:=PP.X-P.X; RE.Y:=PP.Y-P.Y;
  MoveRectTo(R,PP.X,PP.Y);
  TRect(Pointer(Message.LParam)^):=R;
end;

Procedure OnGridSizing(Var Message: TMessage; Grid : integer);
Const
  SEX : integer = 0;
  SEY : integer = 0;
Var
  R,RR : TRect;
  P,PP : TPoint;
begin
  R:=TRect(Pointer(Message.LParam)^);
  RR:=R;

  P.X:=R.Right-R.Left+SEX;
  P.Y:=R.Bottom-R.Top+SEY;
  PP:=PointToGrid(P,Grid);
  SEX:=PP.X-P.X; SEY:=PP.Y-P.Y;

  R.Right:=R.Left+PP.X;
  R.Bottom:=R.Top+PP.Y;
  Case Message.WParam of
    WMSZ_BOTTOM	      : RR.Bottom:=R.Bottom;
    WMSZ_BOTTOMLEFT   : begin RR.Bottom:=R.Bottom; RR.Left:=R.Left; end;
    WMSZ_BOTTOMRIGHT  : RR.BottomRight:=R.BottomRight;
    WMSZ_LEFT         : RR.Left:=R.Left;
    WMSZ_RIGHT        : RR.Right:=R.Right;
    WMSZ_TOP          : RR.Top:=R.Top;
    WMSZ_TOPLEFT      : RR.TopLeft:=R.TopLeft;
    WMSZ_TOPRIGHT     : begin RR.Top:=R.Top; RR.Right:=R.Right; end;
  end;
  TRect(Pointer(Message.LParam)^):=RR;
end;

Function  GetTextSize(const Text : string; FontHeight : integer) : TPoint;
var
  I,J : integer;
  S   : TSize;
  SS  : string;
begin
  if Length(Text)=0 then
    begin Result.X:=0; Result.Y:=0; Exit; end;

  I:=Application.MainForm.Font.Height;
  try
    Application.MainForm.Font.Height:=FontHeight;
    SS:=Text;
    For J:=Length(SS) downto 1 do
      if SS[J]='^' then Delete(SS,J,1);
    S:=Application.MainForm.Canvas.TextExtent(SS);
    Result.X:=S.cx; Result.Y:=S.cy;
  finally
    Application.MainForm.Font.Height:=I;
  end;
end;

Function  IncFormCaption(Form : TForm; const Tail : string) : integer;
begin
  if Not Assigned(Form) then
    begin Result:=-1; Exit; end;
  Result:=StrToIntDef(Copy(Form.Caption,1,Pos(' ',Form.Caption)-1),0)+1;
  Form.Caption:=IntToStr(Result)+' '+Tail;
end;

function HookKeysProc(code: Integer; wparam: WPARAM; lparam: LPARAM): LRESULT; stdcall;
begin
  if Code<0 then
    begin
      Result:=CallNextHookEx(HookID, code, wparam, lparam);
      exit;
    end;
  if WParam=vk_shift then ShiftState:=lparam and (1 shl 31)=0
    else
  if WParam=vk_control then CtrlState :=lparam and (1 shl 31)=0;
  Result:=CallNextHookEx(HookID, code, wparam, lparam);
end;

Initialization
  HookID := SetWindowsHookEx(WH_KEYBOARD, HookKeysProc, 0,  GetCurrentThreadID);
Finalization
  if HookID<>0 then
    UnhookWindowsHookEx(HookID);

end.
