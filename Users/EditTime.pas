///////////////////////////////////////
// TEditDelay - строка ввода задержки
//   Delay - задержка
///////////////////////////////////////
unit EditTime;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, ComCtrls, Spin, SpinLongEdit;

type
  TEditTime = class(TCustomPanel)
  private
    { Private declarations }
    FEdit : TEdit;
    FBox  : TComboBox;
    FButton : TUpDown;
    procedure SetEditRect;
    Function  GetMinHeight : integer;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    Procedure BoxChange(Sender : TObject);
    Function  GetValue : int64;
    Procedure SetValue(C : int64);
    Function  GetItemIndex : integer;
    Procedure SetItemIndex(I : integer);
    Procedure SetDelayFull(T : int64);
    procedure OnUpDownClick(Sender: TObject; var AllowChange: Boolean; NewValue: SmallInt; Direction: TUpDownDirection);
  protected
    { Protected declarations }
    FOldIndex : integer;
    FEditing,FFilter : boolean;
  public
    { Public declarations }
    property Box : TComboBox read FBox;
    property DelayFull : int64 write SetDelayFull;
    property Button : TUpDown read FButton;
    Constructor Create(AOwner: TComponent); Override;
    Procedure   Loaded; Override;
  published
    { Published declarations }
    property Value : int64 read GetValue write SetValue;
    property ItemIndex : integer read GetItemIndex write SetItemIndex;
    property Editing : boolean read FEditing write FEditing;
  end;

Procedure Register;
Procedure PackDelay(Var Delay : int64; D : int64; S : integer);
Procedure UnpackDelay(Delay : int64; Var D : int64; Var S : integer);
Function  DelayOrderToStr(I : integer) : string;
Function  DelayToStr(Delay : int64) : string;
Function  DelayToStrDelayPoint(Delay : int64; NeedPack : boolean) : string;
Function  DelayToStrDelay(Delay : int64) : string;
Function  DelayToRemStr(Delay : int64; Rem : integer) : string;
Function  StrToDelay(S : string) : int64;
Function  TimeIndexToTime(I : integer) : int64;
Function  TimePrefixToTime(S : string) : int64;
Function  SetDelayPoint(S : string) : string;

implementation

Function  TimeIndexToTime(I : integer) : int64;
Begin
  PackDelay(Result,1,I);
End;

Function StrToDelay(S : string) : int64;
Var I : integer;
Begin
  Result:=0;
  For I:=1 to Length(S) do Result:=Result*10+StrToInt(S[I]);
End;

Function  TimePrefixToTime(S : string) : int64;
Begin
  S:=UpperCase(S);
  if S='PS' then Result:=1
    else
  if S='NS' then Result:=1000
    else
  if S='US' then Result:=1000000
    else
  if S='MS' then Result:=1000000000
    else
  if S='SEC' then
    Begin
      Result:=1000000;
      Result:=Result*1000000;
    End
  else Raise Exception.Create('Format error');
End;

Procedure UnpackDelay(Delay : int64; Var D : int64; Var S : integer);
Var I : int64;
Begin
  S:=0;
  While Delay<>0 do
    Begin
      I:=Delay div 1000;
      if Delay-I*1000=0 then Inc(S)
        else Break;
      Delay:=I;
      if S=4 then Break;
    End;
  D:=Delay;
End;

Procedure PackDelay(Var Delay : int64; D : int64; S : integer);
Begin
  try
    Delay:=D;
    While S>0 do Begin Delay:=Delay*1000; Dec(S); End;
  except
    Delay:=0;
  End;
End;

Function  DelayOrderToStr(I : integer) : string;
Begin
  Case I of
    0 : Result:='ps' ;  // -12
    1 : Result:='ns' ;  // -9
    2 : Result:='us' ;  // -6
    3 : Result:='ms' ;  // -3
    4 : Result:='sec';  // 1
    else Result:='';
  End;
End;

Function  DelayToStr(Delay : int64) : string;
Var I : integer;
Begin
  UnpackDelay(Delay,Delay,I);
  Result:=CompToStr(Delay)+' '+DelayOrderToStr(I);
End;

Function  SetDelayPoint(S : string) : string;
Var
  I,J,K,L : integer;
Begin
  J:=Length(S);
  L:=(J div 3);
  if (L>0) and (J mod 3=0) then Dec(L);
  SetLength(Result,J+L);
  K:=Length(Result);
  L:=3;
  For I:=J downto 1 do
    Begin
      Result[K]:=S[I]; Dec(K);
      Dec(L);
      if (L=0) and (K>0) then
        Begin
          L:=3;
          Result[K]:='.'; Dec(K);
        End;
    End;
End;

Function  DelayToStrDelayPoint(Delay : int64; NeedPack : boolean) : string;
Var P : integer;
Begin
  if NeedPack then
    Begin
      UnpackDelay(Delay,Delay,P);
      Result:=SetDelayPoint(CompToStr(Delay))+' '+DelayOrderToStr(P);
    End
  else
    Result:=SetDelayPoint(CompToStr(Delay))+' ps';
End;

Function  DelayToStrDelay(Delay : int64) : string;
Var P : integer;
Begin
  UnpackDelay(Delay,Delay,P);
  Result:=CompToStr(Delay)+' '+DelayOrderToStr(P);
End;

Function  DelayToRemStr(Delay : int64; Rem : integer) : string;
Var
  I : integer;
  T : int64;
  C : int64;
Begin
  if Rem>0 then
    Begin
      I:=Rem; T:=1;
      While I>0 do
        Begin T:=T*1000; Dec(I); End;
      C:=Trunc(Delay/T);
      Delay:=C;
    End;
  Result:=SetDelayPoint(CompToStr(Delay))+' '+DelayOrderToStr({I+}Rem);
End;

//////////////////// TEditTime ////////////////////
Constructor TEditTime.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
//  MaxLength:=20;
  BorderStyle:=bsNone;
  BevelOuter:=bvNone;

  FEdit:=TEdit.Create(Self);
  FEdit.Parent:=Self;
  FEdit.Align:=alClient;

  FBox:=TComboBox.Create(Self);
  FBox.Parent  :=Self;
  FBox.Align   :=alRight;
  FBox.Width   :=50;
  FBox.Visible :=True;
  FBox.Ctl3D   :=False;
  FBox.Style   :=csDropDownList;
  FBox.OnChange:=BoxChange;

  FButton:=TUpDown.Create(Self);
  FButton.Parent:=Self;
  FButton.Align :=alRight;
  FButton.OnChangingEx:=OnUpDownClick;
end;

procedure   TEditTime.OnUpDownClick(Sender: TObject; var AllowChange: Boolean; NewValue: SmallInt; Direction: TUpDownDirection);
begin
  AllowChange:=True;
  Case Direction of
    updUp   : Value:=Value+1;
    updDown : Value:=Value-1;
  end;
end;

Procedure   TEditTime.Loaded;
Begin
  FBox.Items.Clear;
  With FBox.Items do
    Begin
      Add('ps' );
      Add('ns' );
      Add('us' );
      Add('ms' );
      Add('sec');
    End;
  FBox.ItemIndex := 0;
End;

Procedure   TEditTime.SetDelayFull(T : int64);
Var
  I : integer;
Begin
  if T=Value then Exit;
  if FEditing then
    if Focused then Exit;
  try
    UnPackDelay(T,T,I);
    Text:=IntToStr(T);
    FBox.ItemIndex:=I;
  except
    Text:='0';
  End;
End;

Procedure   TEditTime.SetValue(C : int64);
Var I : integer;
Begin
  if C<0 then C:=0;
  if C=Value then Exit;
  try
    if FFilter then
      Begin
        I:=FBox.ItemIndex;
        try
          While I>0 do Begin C:=C div 1000; Dec(I); End;
        except
          C:=0;
        End;
      End
    else
      Begin
        UnPackDelay(C,C,I);
        FBox.ItemIndex:=I;
      End;
    FEdit.Text:=IntToStr(C);
  except
    FEdit.Text:='0';
  End;
End;

Function    TEditTime.GetItemIndex : integer;
Begin
  Result:=FBox.ItemIndex;
End;

Procedure   TEditTime.SetItemIndex(I : integer);
Begin
  FBox.ItemIndex:=I;
End;

Function    TEditTime.GetValue : int64;
Var I : integer;
Begin
  try
    Result:=StrToIntDef(FEdit.Text,0);
    For I:=0 to FBox.ItemIndex-1 do Result:=Result*1000;
  except
    Result:=0;
  End;
End;

Procedure   TEditTime.BoxChange(Sender : TObject);
Var
  I : integer;
  S : string;
Begin
  if FFilter then
    Begin
      I:=FBox.ItemIndex-FOldIndex;
      if I>0 then
        Begin
          S:=Text;
          I:=I*3;
          if Length(S)<I then S:='0'
            else S:=Copy(S,1,Length(S)-I);
          if S='' then S:='0';
          Text:=S;
        End;
      FOldIndex:=FBox.ItemIndex;
    End;
  if Assigned(FEdit.OnChange) then FEdit.OnChange(Self);
End;

Function TEditTime.GetMinHeight: Integer;
Var
  DC: HDC;
  SaveFont: HFont;
  I: Integer;
  SysMetrics, Metrics: TTextMetric;
Begin
  DC := GetDC(0);
  GetTextMetrics(DC, SysMetrics);
  SaveFont := SelectObject(DC, Font.Handle);
  GetTextMetrics(DC, Metrics);
  SelectObject(DC, SaveFont);
  ReleaseDC(0, DC);
  I := SysMetrics.tmHeight;
  if I > Metrics.tmHeight then I := Metrics.tmHeight;
  Result := Metrics.tmHeight + I div 4 + GetSystemMetrics(SM_CYBORDER) * 4 + 3;
End;

procedure TEditTime.SetEditRect;
var
  Loc: TRect;
begin
  SendMessage(Handle, EM_GETRECT, 0, LongInt(@Loc));
  Loc.Bottom:=ClientHeight+1;  {+1 is workaround for windows paint bug}
  Loc.Right :=ClientWidth-Button.Width-FBox.Width+2;
  Loc.Top   :=0;
  Loc.Left  :=0;
  SendMessage(Handle, EM_SETRECTNP, 0, LongInt(@Loc));
  SendMessage(Handle, EM_GETRECT, 0, LongInt(@Loc));  {debug}
end;

procedure TEditTime.WMSize(var Message: TWMSize);
begin
  inherited;
  Height:=GetMinHeight;
  SetEditRect;
end;

procedure Register;
begin
  RegisterComponents('HLCCAD', [TEditTime]);
end;

end.
