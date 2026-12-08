unit UPicture;

interface

Uses
  Windows, Classes, Graphics;

Type
  TPic = class(TPicture)
  private
    Function  GetCanvas : TCanvas;
    Function  GetSize : TPoint;
    Procedure SetSize(P : TPoint);
  public
    property Size    : TPoint  read GetSize write SetSize;
    property Canvas  : TCanvas read GetCanvas;
    Procedure CopyPicture(DestCanvas : TCanvas; X,Y : integer; aOR : boolean);
  End;

implementation

Function    TPic.GetSize : TPoint;
Begin
  Result:=Point(Width,Height);
End;

Procedure   TPic.SetSize(P : TPoint);
Var
  B : TBitmap;
Begin
  B:=TBitmap.Create;
  try
    B.Width :=P.X;
    B.Height:=P.Y;
    Graphic :=B;
  finally
    B.Free;
  End;
End;

Function   TPic.GetCanvas: TCanvas;
Begin
  if Graphic=nil then
    raise EInvalidOperation.Create('Image canvas needs bitmap');
  if Graphic is TBitmap then Result:=TBitmap(Graphic).Canvas
    else raise EInvalidOperation.Create('Image canvas needs bitmap');
end;

Procedure   TPic.CopyPicture(DestCanvas : TCanvas; X,Y : integer; aOR : boolean);
Var Mode : longint;
Begin
  if aOr then Mode:=SRCPAINT else Mode:=SRCAND;
  BitBlt(DestCanvas.Handle,X,Y,Width,Height,Canvas.Handle,0,0,Mode);
End;

end.
