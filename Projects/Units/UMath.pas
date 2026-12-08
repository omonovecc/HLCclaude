unit UMath;

interface

Uses
  {$IFDEF InHLCCAD}
  UConsts,
  {$ENDIF}
  Windows;

Function  CalcRate(SourcePos,SourceSize,DestSize : integer) : integer;
Function  PointBetweenPoints(P,A,B : TPoint) : boolean;
Function  IntInRange(I,A,B : integer) : boolean;
Function  Sign(A : integer) : integer;
Function  Max(A,B : integer) : integer;
Function  Min(A,B : integer) : integer;
Procedure BoundsToGrid(Var R : TRect; Step : integer);
Procedure RectToGrid(Var R : TRect; Step : integer);
Procedure PointToGrid(Var P : TPoint; Step : integer);
Procedure IntToGrid(Var I : integer; Step : integer);
{$IFDEF InHLCCAD}
{ Возращает расположение точек drUp... }
Function  GetDirect(P1,P2 : TPoint) : byte;
Function  GetDirectInt(X,Y : integer) : byte;
Function  GetDirectHor(X,Y : integer) : byte;
Function  GetDirectVer(X,Y : integer)  : byte;
Function  AntiDir(B : byte) : byte;
Function  DirectRotate(D,Direct : byte) : byte;
{$ENDIF}
Function  Distance(P1,P2 : TPoint) : real;
Function  EqualPoint(P1,P2 : TPoint) : boolean;

implementation

Function  CalcRate(SourcePos,SourceSize,DestSize : integer) : integer;
Begin
  Result:=(SourcePos*DestSize) div SourceSize;
End;

Function  Sign(A : integer) : integer;
Begin
  if A>0 then Result:=1
    else
  if A=0 then Result:=0
    else Result:=-1;
End;

Function PointBetweenPoints(P,A,B : TPoint) : boolean;
Begin
  Result:=False;
  if A.Y=B.Y then
    Begin
      if P.Y=A.Y then Result:=IntInRange(P.X,A.X,B.X);
    End else
  if A.X=B.X then
    Begin
      if P.X=A.X then Result:=IntInRange(P.Y,A.Y,B.Y);
    End
  else Result:=( (A.X-P.X)*(A.Y-B.Y) = (A.Y-P.Y)*(A.X-B.X) );
End;

Function  IntInRange(I,A,B : integer) : boolean;
Begin
  if A<=B then IntInRange:=(I>=A) and (I<=B)
    else IntInRange:=(I>=B) and (I<=A);
End;

Function  Max(A,B : integer) : integer;
Begin
  if A>B then Max:=A else Max:=B;
End;

Function  Min(A,B : integer) : integer;
Begin
  if A<B then Min:=A else Min:=B;
End;

Procedure RectToGrid(Var R : TRect; Step : integer);
Begin
  PointToGrid(R.TopLeft,Step);
  PointToGrid(R.BottomRight,Step);
End;

Procedure BoundsToGrid(Var R : TRect; Step : integer);
  Function  AXToGrid(const X : integer) : integer;
  Begin
    Result:=(X div Step)*Step;
  End;
Begin
  RectToGrid(R,Step);
  R.Right :=Max(R.Left+Step,AXToGrid(R.Right));
  R.Bottom:=Max(R.Top+Step,AXToGrid(R.Bottom));
End;

Procedure PointToGrid(Var P : TPoint; Step : integer);
Begin
  IntToGrid(P.X,Step);
  IntToGrid(P.Y,Step);
End;

Procedure IntToGrid(Var I : integer; Step : integer);
Begin
  I:=(I div Step)*Step;
End;

{$IFDEF InHLCCAD}
Function  GetDirect(P1,P2 : TPoint) : byte;
Begin
  if P1.X=P2.X then
    Begin
      if P1.Y<P2.Y then Result:=drDown
        else Result:=drUp
    End
  else
    if P1.X<P2.X then Result:=drRight
      else Result:=drLeft;
End;

Function  GetDirectInt(X,Y : integer) : byte;
Begin
  if X<Y then Result:=drLeft else Result:=drRight;
End;

Function GetDirectHor(X,Y : integer) : byte;
Begin
  Result:=GetDirectInt(X,Y);
End;

Function GetDirectVer(X,Y : integer)  : byte;
Begin
  if GetDirectInt(X,Y)=drRight then Result:=drDown
    else Result:=drUp;
End;

Function  AntiDir(B : byte) : byte;
Begin
  Case B of
    drUp    : Result:=drDown;
    drDown  : Result:=drUp;
    drLeft  : Result:=drRight;
    drRight : Result:=drLeft;
    else Result:=0;
  End;
End;

Function  DirectRotate(D,Direct : byte) : byte;
Begin
  Result:=0;
  Case Direct of
    drLeft  :
      Case D of
        drUp    : Result:=drLeft;
        drRight : Result:=drUp;
        drDown  : Result:=drRight;
        drLeft  : Result:=drDown;
      End;
    drRight :
      Case D of
        drUp    : Result:=drRight;
        drLeft  : Result:=drUp;
        drDown  : Result:=drLeft;
        drRight : Result:=drDown;
      End;
  End;
End;
{$ENDIF}

Function Distance(P1,P2 : TPoint) : real;
Begin
  Result:=Sqrt(Sqr(P1.X-P2.X)+Sqr(P1.Y-P2.Y));
End;

Function  EqualPoint(P1,P2 : TPoint) : boolean;
Begin
  Result:=(P1.X=P2.X) and (P1.Y=P2.Y);
End;

end.
