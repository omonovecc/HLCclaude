unit UMessageView;

interface

Uses
  Windows, Classes, UImageWithScroll, UConsts, UCLConsts, UFontName,
  UMath, UPalette, USystem, MemoryWizard;

Type
  TMessageView = class(TBase)
  private
    Bounds   : TRect;
  public
    FZoom  : ^double;
    Message  : string;
    Position : TPoint;
    Constructor Create(aMessage : string; aPosition : TPoint);
    Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);
    Function    CursorIn(Pos : TPoint) : boolean;
  End;

implementation


Constructor TMessageView.Create(aMessage : string; aPosition : TPoint);
Begin
  FZoom:=nil;
  Inherited Create;
  Message:=aMessage;
  Position:=aPosition;
  Bounds:=Rect(-1,-1,-1,-1);
End;

Procedure   TMessageView.Draw(Image : TImageWithScroll; Palette : TPalette);
Var
  Pos : TPoint;
  W,H : integer;
  Step,Step2 : integer;
  Zoom : double;
Begin
  Zoom:=UConsts.BaseZoom;
  Step:=Uconsts.Step;
  Step2:=Uconsts.Step2;
  if (FZoom<>nil) then
  begin
  Step:=Round(Uconsts.Step*(FZoom^));
  Step2:=Round(Uconsts.Step2*(FZoom^));
  Zoom:=FZoom^;
  end;
  With Image do
    Begin
      With Canvas.Font do
        Begin
          Name :=Palette[clMessageText].FontName;
          Size :=Round(Palette[clMessageText].Size*Zoom);
          Style:=Palette[clMessageText].FontStyles;
        End;
      Pos:=Position;
      Pos.X:=Round(Pos.X*Zoom);
      Pos.Y:=Round(Pos.Y*Zoom);
      H:=Canvas.TextHeight(Message);
      W:=Canvas.TextWidth (Message);
      Bounds:=Rect(
        Pos.X+Step,Pos.Y-Step2-H,Pos.X+Step*2+W,Pos.Y-Step2);
      MoveRect(Bounds,Step2,Step);

      Canvas.Pen  .Color:=Palette[clMessageFrame].Color;
      Canvas.Brush.Color:=Palette[clMessageFrame].BkColor;
      RoundRect(Bounds.Left,Bounds.Top,Bounds.Right,Bounds.Bottom,Step,Step);
      FillRect(Rect(Bounds.Left,Bounds.Top+(Bounds.Bottom-Bounds.Top) div 2,
        Bounds.Left+Step2, Bounds.Bottom),Palette[clMessageFrame].BkColor);
      Polygon([Point(Bounds.Left,
                 Bounds.Top+(Bounds.Bottom-Bounds.Top) div 2),
               Point(Bounds.Left-Step2 , Bounds.Bottom+Step2),
               Point(Bounds.Left+Step2, Bounds.Bottom)],
               Palette[clMessageFrame].BkColor,
               Palette[clMessageFrame].BkColor);
      Line(Bounds.Left,Bounds.Top+(Bounds.Bottom-Bounds.Top) div 2,
        Bounds.Left-Step2 , Bounds.Bottom+Step2,
          Palette[clMessageFrame].Color);
      Line(Bounds.Left-Step2 , Bounds.Bottom+Step2,
        Bounds.Left+Step2, Bounds.Bottom,
          Palette[clMessageFrame].Color);
      TextOut(Bounds.Left+(Bounds.Right-Bounds.Left-W) div 2,
        Bounds.Top+(Bounds.Bottom-Bounds.Top-H) div 2,
        Message,Palette[clMessageText].Color,Palette[clMessageText].BkColor);
    End;
End;

Function    TMessageView.CursorIn(Pos : TPoint) : boolean;
Begin
  Result:=PointInRect(Point(Pos.X,Pos.Y),Bounds);
End;

end.

