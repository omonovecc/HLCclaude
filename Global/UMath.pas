unit UMath;

interface

Uses
  {$IFDEF HLCCAD}
  UConsts,
  {$ENDIF}
  Windows, Classes, Math;

Function  CalcRate(SourcePos,SourceSize,DestSize : integer) : integer;
Function  PointBetweenPoints(P,A,B : TPoint) : boolean;
Function  IntInRange(I,A,B : integer) : boolean;
Function  Sign(const A : integer) : integer; overload;
Function  Sign(const A : comp) : integer;    overload;
Function  Sign(const A : int64) : integer;   overload;
Procedure BoundsToGrid(Var R : TRect; Step : integer);
Procedure RectToGrid(Var R : TRect; Step : integer);
Procedure PointToGrid(Var P : TPoint; Step : integer);
Procedure IntToGrid(Var I : integer; Step : integer);
Procedure MoveBoundsToGrid(Var R : TRect; Step : integer);
Procedure MoveRectToGrid(Var R : TRect; Step : integer);
Procedure MovePointToGrid(Var P : TPoint; Step : integer);
Procedure MoveIntToGrid(Var I : integer; Step : integer);
Procedure AddRectToRect(InR : TRect; Var OutR : TRect);
Function  RectRange(const R : TRect) : TPoint;
function  RectInRect(const Source,Target : TRect) : boolean;
Procedure ScaleUp(var R : TRect; K : extended);         overload;
Procedure ScaleDown(var R : TRect; K : extended);       overload;
Procedure ScaleUp(var P : TPoint; K : extended);        overload;
Procedure ScaleDown(var P : TPoint; K : extended);      overload;
{$IFDEF HLCCAD}
{ Возращает расположение точек drUp... }
Function  GetDirect(P1,P2 : TPoint) : byte;
Function  GetDirectInt(X,Y : integer) : byte;
Function  GetDirectHor(X,Y : integer) : byte;
Function  GetDirectVer(X,Y : integer)  : byte;
Function  AntiDir(B : byte) : byte;
Function  DirectRotate(D,Direct : byte) : byte;
{$ENDIF}
Function  Distance(const P1,P2 : TPoint) : real; 
Function  ADistance(const P1,P2 : TPoint) : integer;
Function  EqualPoint(const P1,P2 : TPoint) : boolean;
Function  PtOnLine(const Range : integer; const P : TPoint; const R : TRect) : boolean; overload;
Function  PtOnLine(const Range : integer; const P : TPoint; const L1,L2 : TPoint) : boolean; overload;
Function  NormalRect(R : TRect) : TRect;
// S2 - точка для перемещения
Function  ElasticPoint(const S1,S2,D1,D2 : TPoint) : TPoint;

implementation

Uses USystem;

Const
  drUp    = 0;
  drDown  = 1;
  drLeft  = 2;
  drRight = 3;

Function  CalcRate(SourcePos,SourceSize,DestSize : integer) : integer;
Begin
  Result:=(SourcePos*DestSize) div SourceSize;
End;

Function  Sign(const A : integer) : integer;
Begin
  if A>0 then Result:=1
    else
  if A=0 then Result:=0
    else Result:=-1;
End;

Function  Sign(const A : comp) : integer;
begin
  if A>0 then Result:=1
    else
  if A=0 then Result:=0
    else Result:=-1;
end;

Function  Sign(const A : int64) : integer;
begin
  if A>0 then Result:=1
    else
  if A=0 then Result:=0
    else Result:=-1;
end;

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

Procedure MoveRectToGrid(Var R : TRect; Step : integer);
Begin
  PointToGrid(R.TopLeft,Step);
  PointToGrid(R.BottomRight,Step);
End;

Procedure MoveBoundsToGrid(Var R : TRect; Step : integer);
  Function  AXToGrid(const X : integer) : integer;
  Begin
    Result:=(X div Step)*Step;
  End;
Begin
  MoveRectToGrid(R,Step);
  R.Right :=Max(R.Left+Step,AXToGrid(R.Right));
  R.Bottom:=Max(R.Top+Step,AXToGrid(R.Bottom));
End;

Procedure MovePointToGrid(Var P : TPoint; Step : integer);
Begin
  MoveIntToGrid(P.X,Step);
  MoveIntToGrid(P.Y,Step);
End;

Procedure MoveIntToGrid(Var I : integer; Step : integer);
Begin
  I:=((I+(Step div 2)) div Step)*Step;
End;

Procedure AddRectToRect(InR : TRect; Var OutR : TRect);
Begin
  if InR.Left<OutR.Left then OutR.Left:=InR.Left;
  if InR.Right>OutR.Right then OutR.Right:=InR.Right;
  if InR.Top<OutR.Top then OutR.Top:=InR.Top;
  if InR.Bottom>OutR.Bottom then OutR.Bottom:=InR.Bottom;
End;

Function  RectRange(const R : TRect) : TPoint;
Begin
  Result.X:=R.Right-R.Left;
  Result.Y:=R.Bottom-R.Top;
End;

function  RectInRect(const Source,Target : TRect) : boolean;
begin
  Result := PtInRect(Target,Source.TopLeft) and PtInRect(Target,Source.BottomRight);
end;

{$IFDEF HLCCAD}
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

Function Distance(const P1,P2 : TPoint) : real;
Begin
  Result:=Sqrt(Sqr(P1.X-P2.X)+Sqr(P1.Y-P2.Y));
End;

Function  PtOnLine(const Range : integer; const P : TPoint; const R : TRect) : boolean;
Var
  kx,ky : extended;
  RR    : TRect;
Begin
  RR:=NormalRect(R);
  Result:=PtInRect(RR,P);
  if Not Result then Exit;
  kx:=R.Right-R.Left;
  if kx=0 then Begin Result:=P.X=R.Left; if Result then Exit; End;
  ky:=R.Bottom-R.Top;
  if ky=0 then Begin Result:=P.Y=R.Top; if Result then Exit; End;
  Result:=abs(ky*(P.X-R.Left)-kx*(P.Y-R.Top))/sqrt(sqr(kx)+sqr(ky))<=Range;
End;

Function  PtOnLine(const Range : integer; const P : TPoint; const L1,L2 : TPoint) : boolean;
Var
  kx,ky : extended;
  RR    : TRect;
  R     : TRect;
Begin
  R.TopLeft:=L1; R.BottomRight:=L2;
  RR:=NormalRect(R);
  GrowRect(RR,Range,Range);
  Result:=PtInRect(RR,P);
  if Not Result then Exit;
  kx:=R.Right-R.Left;
  if kx=0 then Begin Result:=P.X=R.Left; if Result then Exit; End;
  ky:=R.Bottom-R.Top;
  if ky=0 then Begin Result:=P.Y=R.Top; if Result then Exit; End;
  Result:=abs(ky*(P.X-R.Left)-kx*(P.Y-R.Top))/sqrt(sqr(kx)+sqr(ky))<=Range;
End;

Function  ADistance(const P1,P2 : TPoint) : integer;
Begin
  Result:=Abs(P1.X-P2.X)+Abs(P1.Y-P2.Y);
End;

Function  EqualPoint(const P1,P2 : TPoint) : boolean;
Begin
  Result:=(P1.X=P2.X) and (P1.Y=P2.Y);
End;

Procedure ScaleUp(var R : TRect; K : extended);
begin
  R.Left  :=Trunc(R.Left  *K);
  R.Top   :=Trunc(R.Top   *K);
  R.Right :=Trunc(R.Right *K);
  R.Bottom:=Trunc(R.Bottom*K);
end;

Procedure ScaleDown(var R : TRect; K : extended);
begin
  R.Left  :=Trunc(R.Left   /K);
  R.Top   :=Trunc(R.Top    /K);
  R.Right :=Trunc(R.Right  /K);
  R.Bottom:=Trunc(R.Bottom /K);
end;

Procedure ScaleUp(var P : TPoint; K : extended);
begin
  P.X:=Trunc(P.X*K);
  P.Y:=Trunc(P.Y*K);
end;

Procedure ScaleDown(var P : TPoint; K : extended);
begin
  P.X:=Trunc(P.X/K);
  P.Y:=Trunc(P.Y/K);
end;

Function  NormalRect(R : TRect) : TRect;
var I : integer;
Begin
  if R.Left>R.Right  then begin I:=R.Left; R.Left:=R.Right; R.Right:=I; end;
  if R.Top >R.Bottom then begin I:=R.Top; R.Top:=R.Bottom; R.Bottom:=I; end;
  Result:=R;
End;

Function  ElasticPoint(const S1,S2,D1,D2 : TPoint) : TPoint;
Var
  R : TRect;
  A1,B1,C1,A2,B2,C2,d : extended;
begin
  A1:=S2.Y-S1.Y; B1:=S1.X-S2.X; C1:=-(B1*S1.Y+A1*S1.X);
  A2:=D2.Y-D1.Y; B2:=D1.X-D2.X; C2:=-(B2*D1.Y+A2*D1.X);
  d:=A1*B2-A2*B1;
  if d<>0 then
    begin
      Result.X:=-Round((C1*B2-C2*B1)/d);
      Result.Y:=-Round((A1*C2-A2*C1)/d);
      R.TopLeft:=D1; R.BottomRight:=D2;
      R:=NormalRect(R);
      GrowRect(R,1);
      if PtInRect(R,Result) then Exit;
    end;
  Result.X:=(D1.X+D2.X) div 2; Result.Y:=(D1.Y+D2.Y) div 2;
end;

end.
