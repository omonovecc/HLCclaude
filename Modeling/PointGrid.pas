unit PointGrid;

interface

uses
  Windows, Graphics;

procedure DrawGrid(x1,y1,x2,y2    : integer;        // field for draw in Canvas
                   Color, BkColor : TColor;         // colors
                   c              : TCanvas;        // canvas
                   GridWidth, GridHeight : extended); // grid size (pixel) - must be >=1 !

implementation

procedure DrawGrid(x1,y1,x2,y2 : integer;  Color, BkColor : TColor; c : TCanvas; GridWidth, GridHeight : extended);
var Dst, Src : TRect; i  : extended;
begin
  Src.Left := x1; Src.Top := y1; Src.Right := x2; Src.Bottom := y2;
  c.Brush.Color := BkColor; c.FillRect(Src);
  if (GridWidth<3) or (GridHeight<3) then Exit;
  i :=x1; Src.Bottom := Src.Top + 1; Dst := Src;
  while i<=x2 do begin
    c.Pixels[Trunc(i),y1] := Color;
    i                     := i + GridWidth;
  end;
  i := y1 + GridHeight; dec(y2);
  while i<y2 do begin
    Dst.Top    := trunc(i);
    Dst.Bottom := Dst.Top + 1;
    c.CopyRect(Dst, c, Src);
    i := i + GridHeight;
  end;
end;

end.