///////////////////////////////////////
// TTimeRuler - линейка времени
//   StartTime - с какого времени
//   RangeTime - сколько времени
//   MaxTime   - до какого времени
//   Count     - количество делений
//   Color     - цвет фона
//   ColorText - цвет текста
///////////////////////////////////////
unit TimeRuler;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, EditDelay, SpinLongEdit;

type
  TTimeRuler = class(TCustomPanel)
  private
    FStartTime   : TTime;  // С какого
    FRangeTime   : TTime;  // Сколько
    FMaxTime     : TTime;  // До которого
    FColorText   : TColor;

    FCount       : integer; // Количество делений
    mx           : integer;

    Procedure   WMPaint(var Msg: TWMPaint); message WM_PAINT;
    Procedure   WMSize(var Msg: TWMPaint); message WM_SIZE;
    Procedure   HandleMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    Procedure   HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
    Procedure   HandleDragOver(Sender, Source: TObject; X, Y: Integer;
                  State: TDragState; var Accept: Boolean);
  protected
    Procedure   SetStartTime(T : TTime);
    Procedure   SetRangeTime(T : TTime);
    Procedure   SetMaxTime(T : TTime);
    Procedure   SetCount(T : integer);
  public
    Constructor Create(aOwner : TComponent); override;
  published
    property StartTime   : TTime   read FStartTime  write SetStartTime;
    property RangeTime   : TTime   read FRangeTime  write SetRangeTime;
    property MaxTime     : TTime   read FMaxTime    write SetMaxTime;
    property Count       : integer read FCount      write SetCount;
    property ColorText   : TColor  read FColorText  write FColorText;

    property Align;
//    property Alignment;
//    property BevelInner;
//    property BevelOuter;
//    property BevelWidth;
//    property BorderWidth;
//    property BorderStyle;
    property DragCursor;
    property DragMode;
    property Enabled;
    property FullRepaint;
//    property Caption;
    property Color;
    property Ctl3D;
    property Font;
    property Locked;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
//    property OnDragOver;
//    property OnEndDrag;
    property OnEnter;
    property OnExit;
//    property OnMouseDown;
//    property OnMouseMove;
//    property OnMouseUp;
    property OnResize;
//    property OnStartDrag;
  end;

procedure Register;

implementation

Uses
  SystemPlus;

Type
  TTimeRulerDrag = class(TDragObject)
    Function GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor; override;
  End;

Function TTimeRulerDrag.GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;
Begin
  if Accepted then Result:=crHSplit
    else Result:=crNoDrop;
End;

{ TTimeRuler }
Constructor TTimeRuler.Create(aOwner : TComponent);
Begin
  Inherited;
  FColorText:=clBlack;
  Color:=clWhite;
  DragCursor:=crHSplit;
  Height:=25;
  Width:=100;
  Caption:='';
  BevelInner:=bvNone;
  BevelOuter:=bvNone;
  BevelWidth:=1;
  BorderWidth:=0;
  BorderStyle:=bsNone;
  FRangeTime:=Width;
  FStartTime:=0;
  FMaxTime:=1;
  FCount:=5;
  DragMode:=dmAutomatic;

  OnMouseDown:=HandleMouseDown;
  OnStartDrag:=HandleStartDrag;
  OnDragOver :=HandleDragOver;
End;

Procedure   TTimeRuler.WMSize(var Msg: TWMPaint);
Begin
  Count:=FCount;
End;

Procedure   TTimeRuler.WMPaint(var Msg: TWMPaint);
Var
  R       : TRect;
  TextTop : integer;
  FCompress : boolean;

  sx,dx,dt : Extended;
  T       : Extended;

  lt,TT      : Comp;
  Procedure aDrawTime(X : integer; T : TTime);
  Const
    TT : TTime = 0;
  Var
    S : string;
  Begin
    // Draw line
    Canvas.MoveTo(X,R.Bottom-10);
    Canvas.LineTo(X,R.Bottom-3);

    // Draw text
    TT:=T;
    S:=DelayToStrDelayPoint(T,True);
    Canvas.TextOut(X+2,TextTop,S);
  End;
Begin
  // Draw region
  Inherited;
  R:=Rect(0,0,Width,Height);
  Canvas.Brush.Color:=Color;
  Canvas.FillRect(R);
  Canvas.Brush.Color:=clBlack;
  Canvas.FrameRect(R);

  // Draw ruler
  Canvas.MoveTo(R.Left,R.Bottom-5);
  Canvas.LineTo(R.Right,R.Bottom-5);

  // Draw scale
  Canvas.Pen.Color:=ColorText;
  Canvas.Pen.Mode:=pmCopy;
  Canvas.Brush.Style:=bsClear;
  TextTop:=R.Bottom-9-Canvas.TextHeight('0');

  FCompress:=(ClientWidth<FRangeTime);
  if FCount=0 then dx:=1 else dx:=ClientWidth/FCount;
  lt:=0;  sx:=0; TT:=0; dt:=1;
  if FCompress then TT:=FRangeTime/ClientWidth
    else
      Begin
        dt:=ClientWidth/FRangeTime;
        if dt=0 then dt:=0.00000000000001;
      End;
  While SX<ClientWidth do
    Begin
      sx:=sx+dx;
      if FCompress then lt:=Round(sx)*TT
        else
          Begin
            T:=Round(sx/dt);
            if T<=lt then lt:=lt+1
              else lt:=T;
            Sx:=lt*dt;
          End;
      aDrawTime(Round(sx),FStartTime+lt);
    End;
End;

Procedure   TTimeRuler.SetStartTime(T : TTime);
Begin
  FStartTime:=T;
  Repaint;
End;

Procedure   TTimeRuler.SetRangeTime(T : TTime);
Begin
  if T<1 then T:=1;
  FRangeTime:=T;
  FCount:=Count;
  Repaint;
End;

Procedure   TTimeRuler.SetMaxTime(T : TTime);
Begin
  FMaxTime:=T;
  if FStartTime+FRangeTime>FMaxTime then Repaint;
End;

Procedure   TTimeRuler.SetCount(T : integer);
Var TT : integer;
Begin
  if T<2 then T:=2;
  TT:=ClientWidth div 30;
  if T>TT then T:=TT;
  if T=FCount then Exit;
  FCount:=T;
  Repaint;
End;

Procedure   TTimeRuler.HandleMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Begin
  MX:=X;
End;

Procedure   TTimeRuler.HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
Begin
  DragObject:=TTimeRulerDrag.Create;
End;

Procedure   TTimeRuler.HandleDragOver(Sender, Source: TObject; X, Y: Integer;
              State: TDragState; var Accept: Boolean);
Begin
  Accept:=False;
  if Not (Source is TTimeRulerDrag) then Exit;
  if X<MX then Count:=FCount-1
    else
  if X>MX then Count:=FCount+1;
  MX:=X;
  Accept:=True;
End;

Procedure Register;
Begin
  RegisterComponents('HLCCAD', [TTimeRuler]);
End;

end.
