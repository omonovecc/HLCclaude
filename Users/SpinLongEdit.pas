/////////////////////////////////////////////////
// TSpinLongEdit - редактирование длинного числа
//   LongValue - значение
/////////////////////////////////////////////////
unit SpinLongEdit;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin;

type
  TSpinLongEdit = class(TSpinEdit)
  private
    { Private declarations }
    procedure WMSize(var Message: TWMSize);  message WM_SIZE;
    procedure SetEditRect;
  protected
    { Protected declarations }
    Function IsValidChar(Key: Char): Boolean; override;
    procedure UpClick   (Sender: TObject);    override;
    Procedure DownClick (Sender: TObject);    override;
  public
    { Public declarations }
    Function  GetLongValue : comp;    virtual;
    Procedure SetLongValue(V : comp); virtual;
  published
    { Published declarations }
    property LongValue : comp read GetLongValue write SetLongValue;
  end;

Function CompHigh : comp;
Function CompToInt(V : comp) : integer;
Function CompToStr(V : comp) : string;
Function StrToComp(S : string) : comp;

implementation

Function CompHigh : comp;
Begin
  Result:=922337203;
  Result:=Result*1000000000+685477580;
  Result:=Result*10+7;
End;

Function CompToInt(V : comp) : integer;
Var
  A : array[0..1] of integer absolute V;
Begin
  Result:=A[0];
End;

Function CompToStr(V : comp) : string;
Var
  I,J : comp;
Begin
  Result:='';
  While V>0 do
    Begin
      if V<10 then
        Begin
          Result:=IntToStr(CompToInt(V))+Result;
          Break;
        End;
      I:=V/10;
      J:=V-I*10;
      if J<0 then Begin I:=I-1; J:=10+J; End;
      Result:=IntToStr(CompToInt(J))+Result;
      V:=I;
    End;
  if Length(Result)=0 then Result:='0';
End;

Function StrToComp(S : string) : comp;
Var I : integer;
Begin
  Result:=0;
  For I:=1 to Length(S) do Result:=Result*10+StrToInt(S[I]);
End;

Function  TSpinLongEdit.GetLongValue : comp;
Begin
  try
    Result:=StrToComp(Text);
  except
    Result:=CompHigh;
  End;
End;

Procedure TSpinLongEdit.SetLongValue(V : comp);
Begin
  Text:=CompToStr(V);
End;

Function  TSpinLongEdit.IsValidChar(Key: Char): Boolean;
Begin
  Result := (Key in ['0'..'9']) or
    ((Key < #32) and (Key <> Chr(VK_RETURN)));
  if not EditorEnabled and Result and ((Key >= #32) or
      (Key = Char(VK_BACK)) or (Key = Char(VK_DELETE))) then
    Result := False;
End;

procedure TSpinLongEdit.UpClick (Sender: TObject);
begin
  if ReadOnly then MessageBeep(0)
    else
      try
        LongValue:=LongValue+Increment;
      except
        LongValue:=CompHigh;
      End;
end;

Procedure TSpinLongEdit.DownClick (Sender: TObject);
Begin
  if ReadOnly then MessageBeep(0)
    else
      if LongValue>=Increment then LongValue:=LongValue-Increment
        else LongValue:=0;
End;

procedure TSpinLongEdit.WMSize(var Message: TWMSize);
var
  MinHeight: Integer;
begin
  inherited;
  MinHeight := 7;
    { text edit bug: if size to less than minheight, then edit ctrl does
      not display the text }
  if Height < MinHeight then
    Height := MinHeight
  else if Button <> nil then
  begin
    if NewStyleControls and Ctl3D then
      Button.SetBounds(Width - Button.Width - 5, 0, Button.Width, Height - 5)
    else Button.SetBounds (Width - Button.Width, 1, Button.Width, Height - 3);
    SetEditRect;
  end;
end;

procedure TSpinLongEdit.SetEditRect;
var
  Loc: TRect;
begin
  SendMessage(Handle, EM_GETRECT, 0, LongInt(@Loc));
  Loc.Bottom := ClientHeight + 1;  {+1 is workaround for windows paint bug}
  Loc.Right := ClientWidth - Button.Width - 2;
  Loc.Top := 0;  
  Loc.Left := 0;  
  SendMessage(Handle, EM_SETRECTNP, 0, LongInt(@Loc));
  SendMessage(Handle, EM_GETRECT, 0, LongInt(@Loc));  {debug}
end;

end.
