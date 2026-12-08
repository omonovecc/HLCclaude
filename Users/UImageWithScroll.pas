unit UImageWithScroll;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls;

Type
  TImageWithScroll = class(TImage)
  private
    FHorScrollBar,FVerScrollBar : TScrollBar;
    FOnChangeScroll             : TNotifyEvent;
    FDelta                      : TPoint;
    FontRec                     : TLogFont;

    FShowGrid : Boolean;
    FGridBrush : TBitmap;

    Function  GetDelta : TPoint;
    Procedure SetDelta(P : TPoint);
    Function  GetValidBounds : TRect;
    Function  GetDrawBounds : TRect;
  public
    FLocked : boolean;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure   AOnChangeScroll(Sender : TObject);
    property    Delta : TPoint read GetDelta write SetDelta;
    property    ValidBounds : TRect read GetValidBounds;
    property    DrawBounds : TRect read GetDrawBounds;

    Function  CursorIn(X,Y : integer) : boolean;
    Procedure MakeScroll(X,Y : integer);

    Procedure Ellipse(X1, Y1, X2, Y2: Integer; C,CB : longint);
    Procedure Circle(X, Y, R: Integer; C,CB : longint);
    Procedure MoveTo(X, Y: Integer);
    Procedure LineTo(X, Y: Integer; C : longint);
    procedure Line(X1, Y1, X2, Y2: Integer; C : longint);
    procedure Rectangle(Const Rect : TRect; C,CC : longint);
    Procedure RoundRect(X1,Y1,X2,Y2,D1,D2 : integer);
    procedure TextOut(X, Y: Integer; const Text: string; C,CC : longint);
    procedure VTextOut(X, Y: Integer; const Text: string; C,CC : longint);
    procedure FillRect(const Rect: TRect; C : longint);
    procedure Clear(C : longint);
    procedure DrawGrid(C : longint; Step : integer; Zoom : Double);
    Procedure DrawFocusRect(const Rect: TRect);
    Procedure Polygon(Points: array of TPoint; C,CC : longint);
    Procedure FrameRect(Bounds : TRect; C : TColor);

  published
    property HorScrollBar : TScrollBar read FHorScrollBar write FHorScrollBar default nil;
    property VerScrollBar : TScrollBar read FVerScrollBar write FVerScrollBar default nil;
    property OnChangeScroll : TNotifyEvent read FOnChangeScroll write FOnChangeScroll default nil;

    property ShowGrid : Boolean read FShowGrid write FShowGrid default false;
  End;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Additional', [TImageWithScroll]);
end;

{--------------------- TImageWithScroll ------------------------------}
Constructor TImageWithScroll.Create(AOwner: TComponent);
{Var F : TFont;}
Begin
  Inherited Create(AOwner);
  FOnChangeScroll:=AOnChangeScroll;

  FGridBrush := TBitmap.Create;
  FShowGrid := False;

  With FontRec do
    Begin
      lfHeight        := 26;
      lfWidth         := 0;
      lfEscapement    := 0;
      lfOrientation   := 0;
      lfWeight        := fw_Bold;
      lfItalic        := 0;
      lfUnderline     := 0;
      lfStrikeOut     := 0;
      lfCharSet       := ANSI_CharSet;
      lfOutPrecision  := Out_Default_Precis;
      lfClipPrecision := Clip_Default_Precis;
      lfQuality       := Proof_Quality;
      lfPitchAndFamily:= Variable_Pitch or FF_Roman;
      StrCopy(lfFaceName,'Times New Roman Cyr');
    End;
{
  F:=Canvas.Font;
  With FontRec do
    Begin
      lfHeight        := F.Height;
      lfWidth         := 0;
      lfEscapement    := 0;
      lfOrientation   := 0;
      if fsBold in F.Style then lfWeight:=FW_BOLD
        else lfWeight :=FW_NORMAL;
      lfItalic        :=Byte(fsItalic    in F.Style);
      lfUnderline     :=Byte(fsUnderline in F.Style);
      lfStrikeOut     :=Byte(fsStrikeOut in F.Style);
      lfCharSet       :=Byte(Font.Charset);
      lfOutPrecision  :=Out_Default_Precis;
      lfClipPrecision :=Clip_Default_Precis;
      lfQuality       :=Proof_Quality;
      Case F.Pitch of
        fpVariable : lfPitchAndFamily:=VARIABLE_PITCH;
        fpFixed    : lfPitchAndFamily:=FIXED_PITCH;
        else         lfPitchAndFamily:=DEFAULT_PITCH;
      End;
      StrPCopy(lfFaceName,F.Name);
      F.Handle:=CreateFontIndirect(FontRec);
    End;
}
End;

destructor TImageWithScroll.Destroy;
Begin
  FGridBrush.Free;

  inherited Destroy;
End;

Function  TImageWithScroll.GetDelta : TPoint;
Begin
  if FLocked then Begin Result:=FDelta; Exit; End;
  if Assigned(HorScrollBar) then Result.X:=HorScrollBar.Position
    else Result.X:=0;
  if Assigned(VerScrollBar) then Result.Y:=VerScrollBar.Position
    else Result.Y:=0;
End;

Procedure TImageWithScroll.SetDelta(P : TPoint);
Begin
  if FLocked then Begin FDelta:=P; Exit; End;
  if Assigned(HorScrollBar) then HorScrollBar.Position:=P.X;
  if Assigned(VerScrollBar) then VerScrollBar.Position:=P.Y;
End;

Function  TImageWithScroll.GetDrawBounds : TRect;
Begin
  Result.TopLeft:=Delta;
  Result.Bottom:=Result.Top +Height;
  Result.Right :=Result.Left+Width;
End;

Function  TImageWithScroll.GetValidBounds : TRect;
Begin
  Result:=Rect(0,0,0,0);
  if Assigned(HorScrollBar) then
    Begin
      Result.Left :=HorScrollBar.Min;
      Result.Right:=HorScrollBar.Max;
    End;
  if Assigned(VerScrollBar) then
    Begin
      Result.Top   :=VerScrollBar.Min;
      Result.Bottom:=VerScrollBar.Max;
    End;
End;

procedure TImageWithScroll.AOnChangeScroll(Sender : TObject);
Begin
End;

Function  TImageWithScroll.CursorIn(X,Y : integer) : boolean;
Begin
  Result:=(X>=Delta.X) and (Y>=Delta.Y) and
    (X<Delta.X+Width) and (Y<Delta.Y+Height);
End;

Procedure TImageWithScroll.MakeScroll(X,Y : integer);
Begin
  if X<0 then HorScrollBar.Position:=HorScrollBar.Position-HorScrollBar.SmallChange
    else
  if X>Width then HorScrollBar.Position:=HorScrollBar.Position+HorScrollBar.SmallChange;
  if Y<0 then VerScrollBar.Position:=VerScrollBar.Position-VerScrollBar.SmallChange
    else
  if Y>Height then VerScrollBar.Position:=VerScrollBar.Position+VerScrollBar.SmallChange;
End;

Procedure TImageWithScroll.Ellipse(X1, Y1, X2, Y2: Integer; C,CB : longint);
Begin
  Canvas.Pen.Color:=C;
  Canvas.Brush.Color:=CB;
  Canvas.Ellipse(X1-Delta.X,Y1-Delta.Y,X2-Delta.X,Y2-Delta.Y);
End;

Procedure TImageWithScroll.Circle(X, Y, R: Integer; C,CB : longint);
Begin
  Ellipse(X-R,Y-R,X+R,Y+R,C,CB);
End;

Procedure TImageWithScroll.MoveTo(X, Y: Integer);
Begin
  Canvas.MoveTo(X-Delta.X,Y-Delta.Y);
End;

Procedure TImageWithScroll.LineTo(X, Y: Integer; C : longint);
Begin
  Canvas.Pen.Color:=C;
  Canvas.LineTo(X-Delta.X,Y-Delta.Y);
End;

procedure TImageWithScroll.Line(X1, Y1, X2, Y2: Integer; C : longint);
Begin
  MoveTo(X1,Y1);
  LineTo(X2,Y2,C);
End;

procedure TImageWithScroll.Rectangle(Const Rect : TRect; C,CC : longint);
Begin
  Canvas.Pen.Color:=C;
  Canvas.Brush.Color:=CC;
  Canvas.Rectangle(Rect.Left-Delta.X,Rect.Top-Delta.Y,Rect.Right-Delta.X,Rect.Bottom-Delta.Y);
End;

procedure TImageWithScroll.TextOut(X, Y: Integer; const Text: string; C,CC : longint);
Begin
  Canvas.Font.Color:=C;
  Canvas.Brush.Style:=bsClear;
  Canvas.TextOut(X-Delta.X,Y-Delta.Y,Text);
  Canvas.Brush.Style:=bsSolid;
End;

procedure TImageWithScroll.VTextOut(X, Y: Integer; const Text: string; C,CC : longint);
Var
  F : TFont;
Begin
  F:=Canvas.Font;
  With FontRec do
    Begin
      lfHeight        := F.Height;
      lfWidth         := 0;
      lfEscapement    := 900;
      lfOrientation   := 0;
      if fsBold in F.Style then lfWeight:=FW_BOLD
        else lfWeight :=FW_NORMAL;
      lfItalic        :=Byte(fsItalic    in F.Style);
      lfUnderline     :=Byte(fsUnderline in F.Style);
      lfStrikeOut     :=Byte(fsStrikeOut in F.Style);
      lfCharSet       :=Byte(Font.Charset);
      lfOutPrecision  :=Out_Default_Precis;
      lfClipPrecision :=Clip_Default_Precis;
      lfQuality       :=Proof_Quality;
      Case F.Pitch of
        fpVariable : lfPitchAndFamily:=VARIABLE_PITCH;
        fpFixed    : lfPitchAndFamily:=FIXED_PITCH;
        else         lfPitchAndFamily:=DEFAULT_PITCH;
      End;
      StrPCopy(lfFaceName,F.Name);
    End;
  try
    Canvas.Font.Handle:=CreateFontIndirect(FontRec);
    TextOut(X,Y,Text,C,CC);
  finally
    FontRec.lfEscapement:=0;
    Canvas.Font.Handle:=CreateFontIndirect(FontRec);
  End;
End;

procedure TImageWithScroll.FillRect(const Rect: TRect; C : longint);
Begin
  Canvas.Brush.Color:=C;
  Canvas.FillRect(Classes.Rect(Rect.Left-Delta.X,Rect.Top-Delta.Y,
    Rect.Right-Delta.X,Rect.Bottom-Delta.Y));
End;

Procedure TImageWithScroll.RoundRect(X1,Y1,X2,Y2,D1,D2 : integer);
Begin
  Canvas.RoundRect(X1-Delta.X,Y1-Delta.Y,X2-Delta.X,Y2-Delta.Y,D1,D2);
End;

procedure TImageWithScroll.Clear(C : longint);
Begin
  Canvas.Pen.Color:=C;
  Canvas.Brush.Color:=C;
  Canvas.FillRect(Canvas.ClipRect);
End;

procedure TImageWithScroll.DrawGrid(C : longint; Step : integer; Zoom : Double);
var
  HalfStep : integer;
  Thickness : integer;
  DotPoint : TPoint;
Begin
  if (not FShowGrid) or (FGridBrush = nil) then
  begin
    Clear(C);
  end
  else
  begin
    if (FGridBrush.Width <> Step) then FGridBrush.Width := Step;
    if (FGridBrush.Height <> Step) then FGridBrush.Height := Step;

    with FGridBrush.Canvas do
    begin
      FGridBrush.Canvas.Pen.Color := C;
      FGridBrush.Canvas.Brush.Color := C;
      FGridBrush.Canvas.FillRect(FGridBrush.Canvas.ClipRect);

      FGridBrush.Canvas.Pen.Color := clBlack;
      FGridBrush.Canvas.Brush.Color := clBlack;

      HalfStep := Step div 2;

      DotPoint.X := Step - (Delta.X + HalfStep) mod Step;
      DotPoint.Y := Step - (Delta.Y + HalfStep) mod Step;
      Thickness := Trunc(Zoom);

      if DotPoint.X >= Step then DotPoint.X := 0;
      if DotPoint.Y >= Step then DotPoint.Y := 0;

      if DotPoint.X + Thickness > Step then DotPoint.X := Step - Thickness;
      if DotPoint.Y + Thickness > Step then DotPoint.Y := Step - Thickness;

      FGridBrush.Canvas.FillRect(Rect(DotPoint.X, DotPoint.Y, DotPoint.X+Thickness, DotPoint.Y+Thickness));
    end;

    Canvas.Brush.Bitmap := FGridBrush;
    Canvas.FillRect(Canvas.ClipRect);
    Canvas.Brush.Bitmap := nil;
  end;
End;

Procedure TImageWithScroll.DrawFocusRect(const Rect: TRect);
Begin
  DrawFocusRect(Classes.Rect(Rect.Left-Delta.X,Rect.Top-Delta.Y,
    Rect.Right-Delta.X,Rect.Bottom-Delta.Y));
End;

Procedure TImageWithScroll.Polygon(Points: array of TPoint; C,CC : longint);
Var
  D : TPoint;
  I : integer;
Begin
  Canvas.Pen.Color:=C;
  Canvas.Brush.Color:=CC;
  D:=Delta;
  For I:=Low(Points) to High(Points) do
    Begin Dec(Points[I].X,D.X); Dec(Points[I].Y,D.Y); End;
  Canvas.Polygon(Points);
End;

Procedure TImageWithScroll.FrameRect(Bounds : TRect; C : TColor);
Begin
  Inc(Bounds.Top   ,Delta.Y);
  Inc(Bounds.Bottom,Delta.Y);
  Inc(Bounds.Left  ,Delta.X);
  Inc(Bounds.Right ,Delta.X);
  Canvas.Pen.Color:=C;
  Canvas.FrameRect(Bounds);
End;

end.
