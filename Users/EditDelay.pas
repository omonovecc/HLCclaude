///////////////////////////////////////
// TEditDelay - строка ввода задержки
//   Delay - задержка
///////////////////////////////////////
unit EditDelay;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin, SpinLongEdit, Math;

type
  TTime = comp;

  TEditDelay = class(TSpinLongEdit)
  private
    { Private declarations }
    FBox : TComboBox;
    procedure SetEditRect;
    Function  GetMinHeight : integer;
    procedure WMSize(var Message: TWMSize); message WM_SIZE;
    Procedure BoxChange(Sender : TObject);
    Function  GetDelay : TTime;
    Procedure SetDelay(C : TTime);
    Function  GetItemIndex : integer;
    Procedure SetItemIndex(I : integer);
    Procedure SetDelayFull(T : TTime);
  protected
    { Protected declarations }
    FOldIndex : integer;
    FEditing,FFilter : boolean;
  public
    { Public declarations }
    property Box : TComboBox read FBox;
    property DelayFull : TTime write SetDelayFull;
    Constructor Create(AOwner: TComponent); Override;
    Procedure   Loaded; Override;
  published
    { Published declarations }
    property Delay : TTime read GetDelay write SetDelay;
    property ItemIndex : integer read GetItemIndex write SetItemIndex;
    property Text;
    property Filter : boolean read FFilter write FFilter;
    property Editing : boolean read FEditing write FEditing;
  end;

Procedure Register;
Procedure PackDelay(Var Delay : TTime; D : TTime; S : integer);
Procedure UnpackDelay(Delay : TTime; Var D : TTime; Var S : integer);
Function  DelayOrderToStr(I : integer) : string;
Function  DelayToStr(Delay : TTime) : string;
Function  DelayToStrDelayPoint(Delay : TTime; NeedPack : boolean) : string;
Function  DelayToStrDelayPointName(Delay : TTime) : string;
Function  DelayToStrDelay(Delay : TTime) : string;
Function  DelayToRemStr(Delay : TTime; Rem : integer) : string;
Function  StrToDelay(S : string) : TTime;
Function  TimeIndexToTime(I : integer) : TTime;
Function  TimePrefixToTime(S : string) : TTime;
Function  SetDelayPoint(S : string) : string;

implementation

Function  TimeIndexToTime(I : integer) : TTime;
Begin
  PackDelay(Result,1,I);
End;

Function StrToDelay(S : string) : comp;
Var I : integer;
Begin
  Result:=0;
  For I:=1 to Length(S) do Result:=Result*10+StrToInt(S[I]);
End;

Function  TimePrefixToTime(S : string) : TTime;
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

Procedure UnpackDelay(Delay : TTime; Var D : TTime; Var S : integer);
Var I : TTime;
Begin
  S:=0;
  While Delay<>0 do
    Begin
      I:=Delay/1000;
      if Delay-I*1000=0 then Inc(S)
        else Break;
      Delay:=I;
      if S=4 then Break;
    End;
  D:=Delay;
End;

Procedure PackDelay(Var Delay : TTime; D : TTime; S : integer);
Begin
  try
    Delay:=D;
    While S>0 do Begin Delay:=Delay*1000; Dec(S); End;
  except
    Delay:=CompHigh;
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

Function  DelayToStr(Delay : TTime) : string;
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
          Result[K]:=','; Dec(K);
        End;
    End;
End;

Function  DelayToStrDelayPoint(Delay : TTime; NeedPack : boolean) : string;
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

Function  DelayToStrDelayPointName(Delay : TTime) : string;
Var
  S : string;
  P : integer;
Begin
  Result:='';
  S:=CompToStr(Delay);
  P:=0;
  While S<>'' do
    begin
      Result:=Copy(S,Length(S)-2,3)+' '+DelayOrderToStr(P)+' '+Result;
      Delete(S,Max(1,Length(S)-2),3);
      Inc(P);
    end;
End;

Function  DelayToStrDelay(Delay : TTime) : string;
Var P : integer;
Begin
  UnpackDelay(Delay,Delay,P);
  Result:=CompToStr(Delay)+' '+DelayOrderToStr(P);
End;

Function  DelayToRemStr(Delay : TTime; Rem : integer) : string;
Var
  I : integer;
  T : TTime;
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

Constructor TEditDelay.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  MaxLength:=20;
  FBox:=TComboBox.Create(Self);
  FBox.Width   :=50;
  FBox.Visible :=True;
  FBox.Ctl3D   :=False;
  FBox.Style   :=csDropDownList;
  FBox.OnChange:=BoxChange;
  FBox.Parent  :=Self;
end;

Procedure   TEditDelay.Loaded;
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
  Fbox.ItemIndex := 0;
End;

Procedure   TEditDelay.SetDelayFull(T : TTime);
Var I : integer;
Begin
  if T=Delay then Exit;
  if FEditing then
    if Focused then Exit;
  try
    UnPackDelay(T,T,I);
    LongValue:=T;
    FBox.ItemIndex:=I;
  except
    LongValue:=0;
  End;
End;

Procedure   TEditDelay.SetDelay(C : TTime);
Var I : integer;
Begin
  if C=Delay then Exit;
  try
    if FFilter then
      Begin
        I:=FBox.ItemIndex;
        try
          While I>0 do Begin C:=C/1000; Dec(I); End;
        except
          C:=0;
        End;
      End
    else
      Begin
        UnPackDelay(C,C,I);
        FBox.ItemIndex:=I;
      End;
    LongValue:=C;
  except
    LongValue:=0;
  End;
End;

Function    TEditDelay.GetItemIndex : integer;
Begin
  Result:=FBox.ItemIndex;
End;

Procedure   TEditDelay.SetItemIndex(I : integer);
Begin
  FBox.ItemIndex:=I;
End;

Function    TEditDelay.GetDelay : TTime;
Var I : integer;
Begin
  try
    Result:=LongValue;
    For I:=0 to FBox.ItemIndex-1 do Result:=Result*1000;
  except
    Result:=CompHigh;
  End;
End;

Procedure   TEditDelay.BoxChange(Sender : TObject);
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
  if Assigned(OnChange) then OnChange(Self);
End;

Function TEditDelay.GetMinHeight: Integer;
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
  Result := Metrics.tmHeight + I div 4 + GetSystemMetrics(SM_CYBORDER) * 4 + 2;
End;

procedure TEditDelay.SetEditRect;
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

procedure TEditDelay.WMSize(var Message: TWMSize);
var
  MinHeight: Integer;
begin
  inherited;
  MinHeight:=GetMinHeight;
    { text edit bug: if size to less than minheight, then edit ctrl does
      not display the text }
  if Height<>MinHeight then Height:=MinHeight;
  if Assigned(Button) then
    Button.SetBounds(Width-Button.Width-FBox.Width,0,Button.Width,MinHeight-4);
  if Assigned(FBox) then
    FBox.SetBounds(Width-2-FBox.Width,-2,FBox.Width,MinHeight);
  SetEditRect;
end;

procedure Register;
begin
  RegisterComponents('HLCCAD', [TEditDelay]);
//  RegisterComponents('HLCCAD', [TSpinLongEdit]);
end;

end.
