unit ULayers;

interface

Uses
  Forms, Windows, Controls, Graphics, Classes, Stdctrls, SysUtils, ExtCtrls,
  USystem, UMath, Math, SystemPlus, PointGrid, UConsts, WindowsPlus, uStrs;

Const
  SelectWidth = 4;
  cGrid       = 9;
  cFontSize   = 11;
  // Draw level
  dlDefault  =  10;
  dlShape    =  20;
  dlPicture  =  30;
  dlEllipse  =  40;
  dlPolyLine =  50;
  dlPoint    =  60;
  dlString   =  70;
  dlText     =  80;

Const // Undo/Redo
  cmNone     =   0;
  cmSelect   =   1;
  cmMove     =   2;

Type
  TLayer       = class;
  TDrawBase    = class;
  TDrawString  = class;
  TDrawPoint   = class;

  TDrawDragType = (dbAll,dbTop,dbBottom,dbLeft,dbRight,dbTopLeft,dbTopRight,dbBottomLeft,dbBottomRight);
  TOnUpdate           = procedure of object;
  TGetImageOrigin     = function : TPoint of object;
  TChangeControlState = procedure(F : boolean) of object;

  TDrawDrag = class(TDragObject)
  private
    FDX,FDY        : integer;
    FType          : TDrawDragType;
    FItems         : TList;
    FItem          : TDrawBase;
    FMPos          : TPoint;
    FTimer         : TTimer;
    FScrollPos     : TPoint;
    FLock          : boolean;
    FDelta         : TPoint;
    FDelay         : integer;

    FOrigin        : array of TRect;
    FPos           : TPoint;
  public
    property MPos : TPoint read FMPos;
    property DX : integer read FDX write FDX;
    property DY : integer read FDY write FDY;
    Constructor Create(DX,DY : integer; aType : TDrawDragType; aItem : TDrawBase; aItems : TList = nil);
    Function    GetDragCursor(Accepted: Boolean; X,Y: Integer): TCursor;             override;

    Procedure   Moving;
    Procedure   Finished(Target: TObject; X, Y: Integer; Accepted: Boolean);         override;

    Procedure   OnTimer(Sender : TObject);
  End;

  PEditSave = ^REditSave;
  REditSave = record
    Next,Prev   : PEditSave;
    Cmd         : integer;
    Tag         : integer;
    Path        : string;
    Data1,Data2 : string;
  end;

  TDrawBase = class
  protected
    FLevel         : integer;
    FColor         : TColor;
    FBounds        : TRect;
    FSBounds       : TRect;  // Scaled bounds
    FLayer         : TLayer;
    FOwner         : TDrawBase;
    FCanResize     : boolean;
    FDelta         : TPoint;
    FOwnerRelation : boolean;
    FGridable      : boolean;
    FRect          : boolean;
    FDrawMoveOwner : boolean;
    FLock          : boolean;

    FTabStop       : boolean;
    FVisible       : boolean;
    FSelected      : boolean;
    FSelectedItem  : TDrawBase;
    FItems         : TNList;
    FLink          : TDrawBase;  // Linked owner object

    Function    GetSelectedInfo(Pos : TPoint; Var aPos : TPoint; Var aType : TDrawDragType) : boolean; virtual;
    Function    GetSelectedInfoFrom(Pos : TPoint; Var aPos : TPoint; Var aType : TDrawDragType; const R : TRect) : boolean;    virtual;
    Function    HOnMoving(Sender : TDrawDrag; Var NewBounds : TRect; NeedScale : boolean) : boolean;       virtual;
    Function    GetAllBounds : TRect;                                                 virtual;
    Procedure   SetVisible(F : boolean);                                              virtual;
    procedure   SetDelta(P : TPoint);
    Procedure   SetSelected(F : boolean);                                             virtual;
  public
    property Level     : integer read FLevel     write FLevel;
    property Color     : TColor  read FColor     write FColor;
    property Selected  : boolean read FSelected  write SetSelected;
    property Visible   : boolean read FVisible   write SetVisible;
    property TabStop   : boolean read FTabStop   write FTabStop;
    property CanResize : boolean read FCanResize write FCanResize;
    property Delta     : TPoint  read FDelta     write SetDelta;
    property OwnerRelation : boolean read FOwnerRelation write FOwnerRelation;
    property Gridable      : boolean read FGridable write FGridable;
    property DrawMoveOwner : boolean read FDrawMoveOwner write FDrawMoveOwner;
    property Lock          : boolean read FLock write FLock;

    property Items     : TNList  read FItems;
    property AllBounds : TRect   read GetAllBounds;
    property Bounds    : TRect   read FBounds write FBounds;
    property SBounds   : TRect   read FSBounds;
    property Layer     : TLayer  read FLayer;
    property Owner     : TDrawBase read FOwner;

    Constructor Create(aLayer : TLayer; aColor : TColor; aBounds : TRect);
    Constructor CreateNil;
    Destructor  Destroy;                                                             override;

    Procedure   AfterInsert;                                                         virtual;
    Procedure   CheckBounds;                                                         
    Procedure   Draw;                                                                virtual;
    Procedure   DrawSelectedFrame;                                                   virtual;
    Procedure   DrawItems;                                                           virtual;

    Procedure   AddItem(P : TDrawBase);
    Procedure   FindItemUnderMouse;                                                  virtual;

    Procedure   Popup;                                                               virtual;
    Procedure   Delete;                                                              virtual;

    Function    OnMouseDown : boolean;                                               virtual;
    Function    OnMouseUp   : boolean;                                               virtual;
    Function    OnMouseMove : boolean;                                               virtual;
    Function    OnStartDrag(var DragObject: TDragObject) : boolean;                  virtual;
    Function    OnDragOver : boolean;                                                virtual;
    Function    OnDragDrop(Sender : TDrawDrag; X,Y : integer) : boolean;             virtual;
    Procedure   OnFindDragAccept(P : TObject);                                       virtual;
    Procedure   OnDelete;                                                            virtual;

    Function    OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;         virtual;
    Function    OnMovingItem(Sender : TDrawBase) : boolean;                          virtual;

    Procedure   AddLink(aPos : TPoint; aItem : TDrawBase);                           virtual;
    Procedure   DelLink(Sender : pointer);                                           virtual;
    Procedure   OnLinking(Sender : TDrawBase);                                       virtual;
    Procedure   OnUnlinking(Sender : TDrawBase);                                     virtual;
    // Can item delete
    Function    CanDeleting(aItem : TDrawBase) : boolean;                            virtual;

    Function    CheckOwner(P : TDrawBase) : boolean;

    Function    PosOldToNew(const P : TPoint) : TPoint; overload;
    Function    PosOldToNew(const P : TRect) : TRect;   overload;

    Function    GetPath : string;
    Function    FindFromPath(I : integer; const aPath : string) : TDrawBase;

    Procedure   Undo(P : PEditSave);
    Procedure   Redo(P : PEditSave);
    Procedure   PutUndoBefore(Cmd : integer);
    Procedure   PutUndoAfter(Cmd : integer);

    Constructor Load(L : TLayer);
    Procedure   Save;
    Function    ToStr : string;
    Procedure   StrTo(const S : string);
  End;

  PPolylineLink = ^TPolylineLink;
  TPolylineLink = record
    Item       : TDrawPoint;
    PointIndex : integer;
    LineIndex  : integer;
    Next       : PPolylineLink;
  End;

  TDrawPoint = class(TDrawBase)
  private
    FName         : TDrawString;
    FPosition     : TPoint;
    FLinked       : integer;
    FShowLinked   : boolean;
    Function    GetName : string;                                 
    Procedure   SetName(const S : string);
    Procedure   SetPosition(const P : TPoint);
  protected
    Procedure   SetSelected(F : boolean);                                            override;
  public
    property ShowLinked : boolean read FShowLinked write FShowLinked;
    property Position   : TPoint  read FPosition write SetPosition;
    property Name       : string  read GetName   write SetName;
    Constructor Create(aLayer : TLayer; aColor : TColor; aPos : TPoint);
    Procedure   Draw;                                                                override;
    Function    OnMoving(Sender :  TObject; Var NewBounds : TRect) : boolean;        override;
    Procedure   OnLinking(Sender : TDrawBase);                                       override;
    Procedure   OnUnlinking(Sender : TDrawBase);                                     override;
    Function    OnDragDrop(Sender : TDrawDrag; X,Y : integer) : boolean;             override;
    Function    CanDeleting(aItem : TDrawBase) : boolean;                            override;
  End;

  TDrawPolyline = class(TDrawBase)
  private
    FPoints        : PArrayOfPoint;
    FSPoints       : PArrayOfPoint;
    FCount         : integer;
    FCapacity      : integer;
    FWidth         : integer;
    FUpdate        : boolean;
    FBezier        : boolean;

    FSelectedPoint : integer;
    FSelectedLine  : integer;
    FSelectedDir   : TAlign;

    FFPoint,FLPoint: TDrawPoint;
    FLinks         : PPolylineLink;
  protected
    procedure SetSelected(F : boolean);                                              override;
  public
    property Bezier        : boolean read FBezier write FBezier;
    property FPoint        : TDrawPoint read FFPoint;
    property LPoint        : TDrawPoint read FLPoint;
    property Count         : integer read FCount;
    property Width         : integer read FWidth write FWidth;
    Constructor Create         (aLayer : TLayer; aColor : TColor; aBezier : boolean; aWidth : integer);
    Destructor  Destroy;                                                             override;
    Procedure   AddPoint(Index : integer; P : TPoint);
    Procedure   DelPoint(Index : integer);
    Procedure   Draw;                                                                override;
    Procedure   DrawSelectedFrame;                                                   override;
    Function    GetSelectedInfoFrom(Pos : TPoint; Var aPos : TPoint; Var aType : TDrawDragType; const R : TRect) : boolean;    override;
    Function    OnMouseDown : boolean;                                               override;
    Function    OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;         override;
    Function    OnMovingItem(Sender : TDrawBase) : boolean;                          override;
    Procedure   OnFindDragAccept(P : TObject);                                       override;

    Procedure   AddLink(aPos : TPoint; aItem : TDrawBase);                           override;
    Procedure   DelLink(Sender : pointer);                                           override;
    Procedure   MoveItems(PointIndex : integer);
    Function    CanDeleting(aItem : TDrawBase) : boolean;                            override;
    Procedure   Delete;                                                              override;

    Function    NextPointPosition(P : TDrawPoint) : TPoint;
    // Попытаться соеденить крайние точки с другими линиями
    Procedure   FixedPosition;
  End;

  TDrawFrame = class(TDrawBase)
  private
    FPoints        : array[1..5] of TPoint;
    FFill,FFramed  : boolean;
    FTopLeftColor,FBottomRightColor,FFillColor : TColor;
  public
    property Bounds       : TRect   read FBounds       write FBounds;
    property Fill         : boolean read FFill         write FFill;
    property Framed       : boolean read FFramed       write FFramed;
    property FillColor    : TColor  read FFillColor    write FFillColor;
    property TopLeftColor : TColor  read FTopLeftColor write FTopLeftColor;
    property BottomRightColor : TColor  read FBottomRightColor write FBottomRightColor;

    Constructor Create         (aLayer : TLayer; aColor : TColor; aBounds : TRect);
    Constructor CreateFill     (aLayer : TLayer; aColor : TColor; aBounds : TRect; aFillColor : TColor);
    Constructor CreateFrame    (aLayer : TLayer; aColor : TColor; aBounds : TRect; aTopLeftColor,aBottomRightColor : TColor);
    Constructor CreateFillFrame(aLayer : TLayer; aColor : TColor; aBounds : TRect; aFillColor,aTopLeftColor,aBottomRightColor : TColor);
    Procedure   Draw;                                                                override;
  End;

  TDrawString = class(TDrawBase)
  protected
    FText      : string;
    FOnChanged : TNotifyEvent;
    FChanging  : boolean;
    FVisibleR  : boolean;
    FSize      : integer;
    FStyle     : TFontStyles;
    Procedure   SetText(S : string);
    Procedure   SetVisible(F : boolean);                                             override;
  public
    property Bounds : TRect  read FBounds write FBounds;
    property Text   : string read FText   write SetText;
    property Size   : integer read FSize write FSize;
    property OnChanged : TNotifyEvent read FOnChanged write FOnChanged;
    property Style  : TFontStyles read FStyle write FStyle;

    Constructor Create(aLayer : TLayer; aColor : TColor; aBounds : TRect);
    Procedure   Draw;                                                                override;
    Function    OnMouseDown : boolean;                                               override;
    Function    TextBounds : TPoint;
    Procedure   DoChanged;
  End;

  TDrawText = class(TDrawBase)
  private
    FText   : TStringList;
  public
    property Bounds : TRect       read FBounds write FBounds;
    property Text   : TStringList read FText;

    Constructor Create(aLayer : TLayer; aColor : TColor; aBounds : TRect; aText : string);
    Destructor  Destroy;                                                             override;
    Procedure   Draw;                                                                override;
  End;

  TDrawEllipse = class(TDrawBase)
  private
  public
    Constructor Create(aLayer : TLayer; aColor : TColor; aBounds : TRect; aEllipse : boolean);
    Procedure   Draw;                                                                override;
  End;

  TDrawPicture = class(TDrawBase)
  private
    FStretch : boolean;
    FBitmap  : TBitmap;
  public
    Constructor Create(aLayer : TLayer; aBounds : TRect; aBitmap : TBitmap; aStretch : boolean);
    Destructor  Destroy;                                                             override;
    Procedure   Draw;                                                                override;
  End;

  TLayer = class
  private
    FOwner         : TControl;
    FHSBar,FVSBar  : TScrollBar;
    FDX,FDY        : integer;
    FScale         : extended;
    FWidth,FHeight : integer;
    FCanvas        : TCanvas;
    FPen           : TPen;
    FBrush         : TBrush;
    FFont          : TFont;
    FHCanvas       : HDC;
    FHBrush        : HBrush;
    FHPen          : HPen;
    FDraw          : TDrawBase;
    FSGrid         : extended;
    FGrid          : integer;
    FBitMap        : TBitMap;
//    FGridMap       : TBitMap;

    FSelected      : TList;
    FFindResult    : TDrawBase;

    FButton        : TMouseButton;
    FShift         : TShiftState;
    FX,FY          : Integer;
    FMPos          : TPoint;

    FEditString    : TEdit;
    FEditing       : boolean;
    FOnUpdate      : TOnUpdate;
    FGetImageOrigin: TGetImageOrigin;

    FChangeControlState : TChangeControlState;

    FCurrentSave   : PEditSave;

    Procedure   SetFindResult(P : TDrawBase);
    Procedure   SetMPos(P : TPoint);
    Procedure   SetScale(S : extended);
    Procedure   HScrollChange(Sender: TObject);
    Procedure   UpdateScroll;
    Procedure   SetCanvas(P : TCanvas);
    Procedure   SetGrid(P : integer);
    Procedure   SetDX(I : integer);
    Procedure   SetDY(I : integer);
    Function    GetScreenPos : TPoint;
    Procedure   SetCurrentSave(P : PEditSave);
    Procedure   HEditStringExit(Sender : TObject);
    Procedure   HEditStringCorpusKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    Procedure   SetHeight(I : integer);

    Function    GetFocused : TDrawBase;
    Procedure   SetFocused(P : TDrawBase);

    Function    GetUndoEnabled : boolean;
    Function    GetRedoEnabled : boolean;
  public
    GridVisible : boolean;
    Lock        : boolean;
    property DX     : integer read FDX write SetDX;
    property DY     : integer read FDY write SetDY;
    property Height : integer read FHeight write SetHeight;
    property Width  : integer read FWidth  write FWidth;
    property Scale : extended read FScale  write SetScale;
    property Selected : TList read FSelected;
    property Focused : TDrawBase read GetFocused write SetFocused;
    property SGrid    : extended  read FSGrid;
    property Grid     : integer   read FGrid    write SetGrid;
    property BitMap   : TBitMap   read FBitMap   write FBitMap;

    property CurrentSave : PEditSave read FCurrentSave write SetCurrentSave;
    property UndoEnabled : boolean read GetUndoEnabled;
    property RedoEnabled : boolean read GetRedoEnabled;

    property Owner  : TControl read FOwner;
    property Canvas : TCanvas  read FCanvas write SetCanvas;
    property Pen    : TPen     read FPen;
    property Brush  : TBrush   read FBrush;
    property Font   : TFont    read FFont;
    property EditString : TEdit read FEditString;
    property FindResult : TDrawBase read FFindResult write SetFindResult;

    property handleDC    : HDC   read FHCanvas;
    property handleBrush : HBrush read FHBrush;
    property handlePen   : HPen   read FHPen;

    property Button      : TMouseButton read FButton;
    property Shift       : TShiftState read FShift;
    property PosX        : Integer read FX;
    property PosY        : Integer read FY;
    property MPos        : TPoint  read FMPos write SetMPos;
    property ScreenPos   : TPoint  read GetScreenPos;

    Procedure   UnselectAll;

    Function    GetItemAt(X,Y : integer) : TDrawBase;
    Function    FindItemAt : TDrawBase;
    Function    FindDragAccept(P : TObject) : TDrawBase;
    // Scroll topleft position
    // if Scroll then return True
    Function    CheckScroll(P,Delta : TPoint) : boolean;

    Constructor Create(aOwner : TControl;
                       aCanvas : TCanvas;
                       aWidth,aHeight : integer;
                       aHSBar,aVSBar : TScrollBar;
                       aOnUpdate : TOnUpdate;
                       aChangeControlState : TChangeControlState;
                       aGetImageOrigin : TGetImageOrigin;
                       aEditString : TEdit);
    Destructor  Destroy;                                                             override;
    Procedure   DrawFrom(aB : TBitMap);
    Procedure   SetGroup(G : TDrawBase);
    Procedure   Update;
    Procedure   ZoomUp;
    Procedure   ZoomDown;
    Procedure   ZoomAll;
    Procedure   ZoomArea(R : TRect);

    Function    OriginToScaleInt(P : integer) : integer;
    Procedure   ScaleToOrigin(Var P : TPoint); overload;
    Procedure   OriginToScale(Var P : TPoint); overload;
    Procedure   ScaleToOrigin(Var P : TRect);  overload;
    Procedure   OriginToScale(Var P : TRect);  overload;

    Function    MouseToOrigin(x,y : integer) : TPoint;

    Procedure   DoEditString(P : TDrawString);
    Procedure   SetFocus;

    // Undo/Redo
    Function    NewUndo(aCmd : integer) : PEditSave;
    Procedure   FreeUndo(ES : PEditSave);
    Procedure   Undo;
    Procedure   Redo;

    Function    OnMouseDown(aButton: TMouseButton; aShift: TShiftState; X,Y: Integer) : boolean; virtual;
    Function    OnMouseUp  (aButton: TMouseButton; aShift: TShiftState; X,Y: Integer) : boolean; virtual;
    Function    OnMouseMove(aShift: TShiftState; X,Y: Integer) : boolean;            virtual;
    Function    OnStartDrag(var DragObject: TDragObject) : boolean;                  virtual;
    Function    OnDragOver (DragObject: TDragObject; X,Y: Integer; State: TDragState; var Accept: Boolean) : boolean; virtual;
    Procedure   OnResize;
  End;

Function  SwapDrawDragType(T : TDrawDragType; Hor : boolean) : TDrawDragType;

implementation

uses
  uDesktop;

Function  SwapDrawDragType(T : TDrawDragType; Hor : boolean) : TDrawDragType;
Begin
  Result:=T;
  if Hor then
    Case T of
      dbLeft        : Result:=dbRight;
      dbRight       : Result:=dbLeft;
      dbTopLeft     : Result:=dbTopRight;
      dbTopRight    : Result:=dbTopLeft;
      dbBottomLeft  : Result:=dbBottomRight;
      dbBottomRight : Result:=dbBottomLeft;
    End
  else
    Case T of
      dbTop         : Result:=dbBottom;
      dbBottom      : Result:=dbTop;
      dbTopLeft     : Result:=dbBottomLeft;
      dbTopRight    : Result:=dbBottomRight;
      dbBottomLeft  : Result:=dbTopLeft;
      dbBottomRight : Result:=dbTopRight;
    End;
End;

Procedure   TLayer.SetHeight(I : integer);
Begin
  FHeight:=I;
End;

Function    TLayer.GetFocused : TDrawBase;
begin
  if Selected.Count=1 then Result:=Selected.List[0]
    else Result:=nil;
end;

Procedure   TLayer.SetFocused(P : TDrawBase);
begin
  UnselectAll;
  if P=nil then exit;
  Selected.Add(P);
  P.Selected:=True;
end;

Function    TLayer.GetUndoEnabled : boolean;
begin
  Result:=False;
  if FDraw=nil then exit;
  if FCurrentSave=nil then exit;
  Result:=FCurrentSave.Prev<>nil;
end;

Function    TLayer.GetRedoEnabled : boolean;
begin
  Result:=False;
  if FDraw=nil then exit;
  if FCurrentSave=nil then exit;
  Result:=FCurrentSave.Prev<>nil;
end;

Function    DrawDragToCursor(T : TDrawDragType; Default : TCursor) : TCursor;
Begin
  Case T of
    dbAll          : Result:=crSizeAll;
    dbTop,dbBottom : Result:=crSizeNS;
    dbLeft,dbRight : Result:=crSizeWE;
    dbTopLeft,dbBottomRight : Result:=crSizeNWSE;
    dbTopRight,dbBottomLeft : Result:=crSizeNESW;
    else Result:=Default
  End;
End;

Procedure DrawSelectedPoint(C : TCanvas; P : TPoint); overload;
Var R : TRect;
Begin
  R.Left  :=P.X-SelectWidth;
  R.Right :=P.X+SelectWidth;
  R.Top   :=P.Y-SelectWidth;
  R.Bottom:=P.Y+SelectWidth;
  C.FillRect(R);
End;

Procedure DrawSelectedPoint(C : TCanvas; X,Y : integer); overload;
Var R : TRect;
Begin
  R.Left  :=X-SelectWidth;
  R.Right :=X+SelectWidth;
  R.Top   :=Y-SelectWidth;
  R.Bottom:=Y+SelectWidth;
  C.FillRect(R);
End;

Function  PtInPt(const P1,P2 : TPoint) : boolean;
Var R : TRect;
Begin
  R.Left  :=P2.X-SelectWidth;
  R.Right :=P2.X+SelectWidth;
  R.Top   :=P2.Y-SelectWidth;
  R.Bottom:=P2.Y+SelectWidth;
  Result:=PtInRect(R,P1);
End;

//////////////////// TDrawDrag ////////////////////
Constructor TDrawDrag.Create;
var I : integer;
Begin
  Inherited Create;
  FType:=aType;
  FItems:=aItems;
  FItem:=aItem;
  FDX:=DX; FDY:=DY;
  FPos:=FItem.FLayer.MPos;
  FItem.FLayer.OriginToScale(FPos);
  FTimer:=TTimer.Create(nil);
  FTimer.OnTimer:=OnTimer;
  FTimer.Interval:=30;
  FDelta.X:=cGrid; FDelta.Y:=cGrid;
  if FItems<>nil then
    begin
      SetLength(FOrigin,FItems.Count);
      For I:=0 to FItems.Count-1 do
        FOrigin[I]:=TDrawBase(FItems.List).Bounds;
    end;
End;

Procedure   TDrawDrag.OnTimer(Sender : TObject);
var
  F : boolean;
begin
  if FLock then exit;
  FLock:=True; FItem.Layer.Lock:=True;
  try
    F:=FItem.FLayer.CheckScroll(FScrollPos,FDelta);
    if FTimer.Enabled and F then
      begin
        Inc(FDelay);
        if FDelay>5 then
          begin Inc(FDelta.X,cGrid); Inc(FDelta.Y,cGrid); FDelay:=0; end;
      end
    else
      begin FDelay:=0; FDelta.X:=cGrid; FDelta.Y:=cGrid; end;
    FTimer.Enabled:=F;
    Moving;
  finally
    FLock:=False; FItem.Layer.Lock:=False;
  end;
  FItem.Layer.Update;
end;

Procedure   TDrawDrag.Moving;
var R : TRect;
{  Procedure aCheckItem(Item : TDraw
  begin

  end;}
begin
  FMPos:=FScrollPos;
  FItem.FLayer.ScaleToOrigin(FMPos);
  R:=FItem.FBounds;
  Case FType of
    dbAll    : MoveRectTo(R,FMPos.X-FDX,FMPos.Y-FDY);
    dbTop    : R.Top:=FMPos.Y;
    dbBottom : R.Bottom:=FMPos.Y;
    dbLeft   : R.Left:=FMPos.X;
    dbRight  : R.Right:=FMPos.X;
    dbTopLeft : R.TopLeft:=FMPos;
    dbBottomRight : R.BottomRight:=FMPos;
    dbTopRight : Begin R.Top:=FMPos.Y; R.Right:=FMPos.X; End;
    dbBottomLeft : Begin R.Bottom:=FMPos.Y; R.Left:=FMPos.X; End;
    else Exit;
  End;
  if FItem.HOnMoving(Self,R,True) then
    FItem.FLayer.Update;
end;

Function    TDrawDrag.GetDragCursor(Accepted: Boolean; X,Y: Integer): TCursor;
Begin
  Result:=crNoDrop;
  if Accepted then
    Result:=DrawDragToCursor(FType,Result);
  FScrollPos:=FItem.FLayer.FOwner.ScreenToClient(Point(X,Y));
  OnTimer(nil);
End;

Procedure   TDrawDrag.Finished(Target: TObject; X, Y: Integer; Accepted: Boolean);
begin
  FTimer.Enabled:=False;
  if FItem.OnDragDrop(Self,X,Y) then
    FItem.FLayer.Update;
end;

///////////////////// TDrawBase /////////////////////
Function    TDrawBase.GetPath : string;
var P : TDrawBase;
begin
  Result:='';
  P:=Self.Owner;
  While P<>nil do
    begin
      Result:=Result+IntToHex(P.Items.IndexOf(Self),8);
      P:=P.Owner;
    end;
end;

Function    TDrawBase.FindFromPath(I : integer; const aPath : string) : TDrawBase;
begin
  if I=Length(aPath) then Result:=Self
    else Result:=TDrawBase(Items.Items[HexToInt(Copy(aPath,I,8))]).FindFromPath(I+8,aPath);
end;

Procedure   TDrawBase.Undo(P : PEditSave);
begin
end;

Procedure   TDrawBase.Redo(P : PEditSave);
begin
  Case P.Cmd of
    cmSelect  : ;
    cmMove    :
      begin
      end;
    else inherited;
  end;
end;

Procedure   TDrawBase.PutUndoBefore(Cmd : integer);
var P : PEditSave;
begin
  P:=FLayer.NewUndo(Cmd);
  Case Cmd of
    cmSelect : P.Data1:=GetPath;
    cmMove   : P.Data1:=PtrToStr(@Bounds,SizeOf(TRect));
    else exit;
  end;
end;

Procedure   TDrawBase.PutUndoAfter(Cmd : integer);
begin
  Case Cmd of
    cmSelect : ;
    cmMove   : FLayer.CurrentSave.Data2:=PtrToStr(@Bounds,SizeOf(TRect));
    else exit;
  end;
end;

Constructor TDrawBase.Load(L : TLayer);
begin
end;

Procedure   TDrawBase.Save;
begin
end;

Function    TDrawBase.ToStr : string;
begin
end;

Procedure   TDrawBase.StrTo(const S : string);
begin
end;

Constructor TDrawBase.Create;
Begin
  Inherited Create;
  FRect:=True;
  FColor:=aColor; FBounds:=aBounds; FLayer:=aLayer;
  FTabStop:=True; Visible:=False; FCanResize:=True;
  FGridable:=True;
  FSelected:=False;
  FSelectedItem:=nil;
  Level:=dlDefault;
End;

Constructor TDrawBase.CreateNil;
Begin
  Inherited Create;
End;

Destructor  TDrawBase.Destroy;
Begin
  FItems.Free;
  Inherited;
End;

Procedure   TDrawBase.CheckBounds;
Var W,H : integer;
Begin
  if Assigned(FOwner) and FOwnerRelation then
    Begin
      W:=FBounds.Right-FBounds.Left;
      H:=FBounds.Bottom-FBounds.Top;
      FBounds.TopLeft:=FOwner.FBounds.TopLeft;
      FBounds.Left  :=FBounds.Left+FDelta.X;
      FBounds.Top   :=FBounds.Top +FDelta.Y;
      FBounds.Right :=FBounds.Left+W;
      FBounds.Bottom:=FBounds.Top +H;
    End;
  FSBounds:=FBounds;
  FLayer.OriginToScale(FSBounds);
End;

Function    TDrawBase.HOnMoving(Sender : TDrawDrag; Var NewBounds : TRect; NeedScale : boolean) : boolean;
Var
  I : integer;
  R : TRect;
Begin
  Result:=False;
  if NeedScale then
    begin
      R.Left:=FLayer.DX;  R.Top:=FLayer.DY;
      R.BottomRight:=FLayer.FGetImageOrigin;
      FLayer.ScaleToOrigin(R.BottomRight);
//      Inc(R.Right,R.Left); Inc(R.Bottom,R.Top);
    end
  else
    R:=NewBounds;
  if FRect then
    Begin
      I:=NewBounds.Right-R.Right;
      if I>0 then
        Begin
          Dec(NewBounds.Left,I);
          NewBounds.Right:=R.Right;
        End;
      I:=NewBounds.Bottom-R.Bottom;
      if I>0 then
        Begin
          Dec(NewBounds.Top,I);
          NewBounds.Bottom:=R.Bottom;
        End;
      I:=R.Left-NewBounds.Left;
      if I>0 then
        Begin
          Inc(NewBounds.Right,I);
          NewBounds.Left:=R.Left;
        End;
      I:=R.Top-NewBounds.Top;
      if I>0 then
        Begin
          Inc(NewBounds.Bottom,I);
          NewBounds.Top:=R.Top;
        End;
    End
  else
    begin
      if NewBounds.Left<R.Left then begin NewBounds.Left:=R.Left; Sender.DX:=0; end
        else if NewBounds.Left>R.Right then begin NewBounds.Left:=R.Right; Sender.DX:=0; End;
      if NewBounds.Right<R.Left then NewBounds.Right:=R.Left
        else if NewBounds.Right>R.Right then NewBounds.Right:=R.Right;
      if NewBounds.Top<R.Top  then begin NewBounds.Top:=R.Top; Sender.DY:=0; end
        else if NewBounds.Top>R.Bottom then begin NewBounds.Top:=R.Bottom; Sender.DY:=0; end;
      if NewBounds.Bottom<R.Top then NewBounds.Bottom:=R.Top
        else if NewBounds.Bottom>R.Bottom then NewBounds.Bottom:=R.Bottom;
    end;
  if FGridable then
    Begin
      I:=FLayer.Grid;
      MoveRectToGrid(NewBounds,I);
    End
  else I:=1;
  if FRect then
    Begin
      if NewBounds.Right<=NewBounds.Left then NewBounds.Right:=NewBounds.Left+I;
      if NewBounds.Bottom<=NewBounds.Top then NewBounds.Bottom:=NewBounds.Top+I;
    End;
{  else
    Begin
      if NewBounds.Right<NewBounds.Left then
        Begin
          SwapInt(NewBounds.Right,NewBounds.Left);
          Sender.FType:=SwapDrawDragType(Sender.FType,True);
        End;
      if NewBounds.Bottom<NewBounds.Top then
        Begin
          FVSwap:=Not FVSwap;
          SwapInt(NewBounds.Bottom,NewBounds.Top);
          Sender.FType:=SwapDrawDragType(Sender.FType,False);
        End;
    End;}
  if Not OnMoving(Sender,NewBounds) then Exit;
  if Assigned(FOwner) and FOwnerRelation then
    Begin
//      FDelta:=FOwner.FBounds.TopLeft;
      R.Left:=NewBounds.Left-FOwner.FBounds.Left;
      R.Top:=NewBounds.Top  -FOwner.FBounds.Top;
      Delta:=R.TopLeft;
{      FDelta.X:=NewBounds.Left-Delta.X;
      FDelta.Y:=NewBounds.Top -Delta.Y;}
    End
  else FBounds:=NewBounds;
  Result:=True;
End;

Function    TDrawBase.GetAllBounds : TRect;
Var
  I : integer;
  R : TRect;
  F : boolean;
Begin
  F:=Visible;
  if F then Result:=FBounds;
  if Assigned(FItems) then
    For I:=0 to FItems.Count-1 do
      Begin
        R:=TDrawBase(FItems.List[I]).AllBounds;
        if R.Left>R.Right then Continue;
        if Not F then
          Begin
            Result:=R;
            F:=True;
          End
        else AddRectToRect(R,Result);
      End;
  if Not F then
    Begin
      Result.Left:=0;
      Result.Right:=-1;
    End;
End;

Procedure   TDrawBase.SetVisible(F : boolean);
begin
  FVisible:=F;
end;

Procedure   TDrawBase.SetSelected(F : boolean);
begin
  FSelected:=F;
end;

procedure   TDrawBase.SetDelta(P : TPoint);
begin
  FDelta:=P;
end;

Procedure   TDrawBase.Draw;
begin
  DrawItems;
end;

Procedure   TDrawBase.DrawItems;
Var I : integer;
Begin
  if Assigned(FItems) then
    For I:=0 to FItems.Count-1 do
      TDrawBase(FItems.List[I]).Draw;
End;

Procedure   TDrawBase.AfterInsert;
Begin
End;

Procedure   TDrawBase.AddItem(P : TDrawBase);
Begin
  if Not Assigned(FItems) then FItems:=TNList.Create;
  if Assigned(P) then
    Begin
      P.FOwner:=Self;
      FItems.Add(P);
      P.AfterInsert;
    End;
End;

Procedure   TDrawBase.FindItemUnderMouse;
Var
  I : integer;
  P : TPoint;
  T : TDrawDragType;
Begin
  if Assigned(FItems) then
    For I:=FItems.Count-1 downto 0 do
      TDrawBase(FItems.List[I]).FindItemUnderMouse;
  if Visible and TabStop then
    if GetSelectedInfo(FLayer.MPos,P,T) then Layer.FindResult:=Self;
End;

Procedure   TDrawBase.Popup;
begin
  if Owner<>nil then Owner.Popup;
end;

Procedure   TDrawBase.Delete;
var I : integer;
begin
  if Assigned(Owner) then
    if Not Owner.CanDeleting(Self) then Exit;
  if Assigned(FItems) then
    For I:=FItems.Count-1 downto 0 do
      TDrawBase(Items.List[I]).Delete;
  if Assigned(Owner) then Owner.Items.DeleteItem(Self);
  OnDelete;
  Free;
end;

Function    TDrawBase.OnMouseDown;
Begin
  Result:=False;
End;

Function    TDrawBase.OnMouseUp;
Begin
  if mbRight=FLayer.Button then Popup;
  Result:=False;
End;

Function    TDrawBase.OnMouseMove;
Var
  P : TPoint;
  T : TDrawDragType;
Begin
  if GetSelectedInfo(FLayer.MPos,P,T) then
    Begin
      if Not FSelected then FLayer.Owner.Cursor:=crDefault
        else
          if FCanResize then FLayer.Owner.Cursor:=DrawDragToCursor(T,crDefault)
            else FLayer.Owner.Cursor:=crSizeAll;
    End;
  Result:=False;
End;

Function    TDrawBase.OnStartDrag;
Var
  aPos : TPoint;
  aType : TDrawDragType;
Begin
  Result:=False;
  if Not FSelected or Not FVisible then Exit;
  if Not GetSelectedInfo(FLayer.MPos,aPos,aType) then Exit;
  aPos:=FLayer.MPos;
  if Not CanResize then aType:=dbAll;
  DragObject:=TDrawDrag.Create(aPos.X-FBounds.Left,aPos.Y-FBounds.Top,aType,Self);
End;

Function    TDrawBase.OnDragOver;
Begin
  Result:=False;
End;

Function    TDrawBase.OnDragDrop;
Begin
  Result:=False;
End;

Procedure   TDrawBase.OnFindDragAccept(P : TObject);
var I : integer;
begin
  if Assigned(FItems) then
    For I:=FItems.Count-1 downto 0 do
      TDrawBase(FItems.List[I]).OnFindDragAccept(P);
end;

Procedure   TDrawBase.OnDelete;
begin
  if Assigned(FLink) then FLink.DelLink(Self);
end;

Function    TDrawBase.OnMoving;
Begin
  if Assigned(FLink) then FLink.DelLink(Self);
  Result:=True;
End;

Function    TDrawBase.OnMovingItem(Sender : TDrawBase) : boolean;
begin
  Result:=False;
end;

Procedure   TDrawBase.AddLink(aPos : TPoint; aItem : TDrawBase);
begin
end;

Procedure   TDrawBase.DelLink(Sender : pointer);
begin
  OnUnlinking(Sender);
end;

Procedure   TDrawBase.OnLinking(Sender : TDrawBase);
begin
  FLink:=Sender;
end;

Procedure   TDrawBase.OnUnlinking(Sender : TDrawBase);
begin
  FLink:=nil;
end;

Function    TDrawBase.CanDeleting(aItem : TDrawBase) : boolean;
begin
  Result:=False;
end;

Function    TDrawBase.CheckOwner(P : TDrawBase) : boolean;
var PP : TDrawBase;
begin
  if P=nil then
    begin Result:=False; exit; end;
  PP:=Self; Result:=True;
  While PP<>nil do
    begin
      if PP=P then exit;
      PP:=PP.Owner;
    end;
  Result:=False;
end;

Function    TDrawBase.PosOldToNew(const P : TPoint) : TPoint;
begin
  Result:=P;
  ScaleUp(Result,2*cGrid/Step);
  Inc(Result.X,cGrid); Inc(Result.Y,cGrid);
end;

Function    TDrawBase.PosOldToNew(const P : TRect) : TRect;
begin
  Result:=P;
  ScaleUp(Result,2*cGrid/Step);
  MoveRect(Result,0,cGrid);
end;

Procedure   TDrawBase.DrawSelectedFrame;
Var
  DX,DY : integer;
Begin
  FLayer.Pen.Color:=clBlack;
  FLayer.Brush.Color:=clBlack;
  DX:=(FSBounds.Left+FSBounds.Right) div 2;
  DY:=(FSBounds.Top +FSBounds.Bottom) div 2;
//  FLayer.Canvas.FrameRect(FSBounds);

  DrawSelectedPoint(FLayer.Canvas,FSBounds.Left,FSBounds.Top);
  DrawSelectedPoint(FLayer.Canvas,FSBounds.Right,FSBounds.Top);
  DrawSelectedPoint(FLayer.Canvas,FSBounds.Right,FSBounds.Bottom);
  DrawSelectedPoint(FLayer.Canvas,FSBounds.Left,FSBounds.Bottom);
  if FCanResize then
    Begin
      DrawSelectedPoint(FLayer.Canvas,DX,FSBounds.Top);
      DrawSelectedPoint(FLayer.Canvas,FSBounds.Right,DY);
      DrawSelectedPoint(FLayer.Canvas,DX,FSBounds.Bottom);
      DrawSelectedPoint(FLayer.Canvas,FSBounds.Left,DY);
    End;
  if DrawMoveOwner and Assigned(Owner) then
    if Owner.Visible then
      Begin
        FLayer.Canvas.MoveTo((FSBounds.Left+FSBounds.Right) div 2,(FSBounds.Top+FSBounds.Bottom) div 2);
        FLayer.Canvas.LineTo((Owner.FSBounds.Left+Owner.FSBounds.Right) div 2,(Owner.FSBounds.Top+Owner.FSBounds.Bottom) div 2);
      End;
End;

Function    TDrawBase.GetSelectedInfoFrom(Pos : TPoint; Var aPos : TPoint; Var aType : TDrawDragType; const R : TRect) : boolean;
Var rr : TRect;
  Function aCheck(aX,aY : integer; bType : TDrawDragType) : boolean;
  Begin
    Result:=PtInRect(Rect(aX-SelectWidth,aY-SelectWidth,aX+SelectWidth,aY+SelectWidth),Pos);
    if Not Result then Exit;
    aType:=bType;
    aPos:=Point(aX,aY);
  End;
  Function aCheckSide(R : TRect; bType : TDRawDragType) : boolean;
  Begin
    Result:=PtInRect(R,Pos);
    if Not Result then Exit;
    aType:=bType;
    aPos:=R.TopLeft;
  End;
  Function aCheckHotPoint : boolean;
  Begin
    Result:=True;
    if Not aCheck(R.Left ,R.Top   ,dbTopLeft    ) then
    if Not aCheck(R.Right,R.Top   ,dbTopRight   ) then
    if Not aCheck(R.Right,R.Bottom,dbBottomRight) then
    if Not aCheck(R.Left ,R.Bottom,dbBottomLeft ) then
      if FCanResize then
        Begin
          if Not aCheckSide(Rect(R.Left,R.Top-SelectWidth,R.Right,R.Top+SelectWidth),dbTop) then
          if Not aCheckSide(Rect(R.Left,R.Bottom-SelectWidth,R.Right,R.Bottom+SelectWidth),dbBottom) then
          if Not aCheckSide(Rect(R.Left-SelectWidth,R.Top,R.Left+SelectWidth,R.Bottom),dbLeft) then
          if Not aCheckSide(Rect(R.Right-SelectWidth,R.Top,R.Right+SelectWidth,R.Bottom),dbRight) then
            Result:=False;
        End
      else Result:=False;
  End;
Begin
  if FSelected then
    Begin
      Result:=aCheckHotPoint;
      if Result then Exit;
    End;
  rr:=R; GrowRect(rr,1);
  Result:=PtInRect(rr,Pos);
  if Result then
    Begin
      aPos:=Pos;
      aType:=dbAll;
    End;
End;

Function    TDrawBase.GetSelectedInfo;
Begin
  Result:=GetSelectedInfoFrom(Pos,aPos,aType,FBounds);
End;

//////////////////// TDrawFrame ////////////////////
Constructor TDrawFrame.Create;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  Bounds:=aBounds;
  Level:=dlShape;
End;

Constructor TDrawFrame.CreateFill;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  Bounds:=aBounds;
  FFill:=True; FFillColor:=aFillColor;
  Level:=dlShape;
End;

Constructor TDrawFrame.CreateFrame;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  Bounds:=aBounds;
  FFramed:=True; FTopLeftColor:=aTopLeftColor; FBottomRightColor:=aBottomRightColor;
  Level:=dlShape;
End;

Constructor TDrawFrame.CreateFillFrame;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  Bounds:=aBounds;
  FFill:=True; FFillColor:=aFillColor;
  FFramed:=True; FTopLeftColor:=aTopLeftColor; FBottomRightColor:=aBottomRightColor;
  Level:=dlShape;
End;

Procedure   TDrawFrame.Draw;
var C : TCanvas;
begin
  if Not FVisible then Exit;
  CheckBounds;
  FPoints[1]:=FSBounds.TopLeft;
  FPoints[3]:=FSBounds.BottomRight;
  FPoints[2].X:=FPoints[3].X;  FPoints[2].Y:=FPoints[1].Y;
  FPoints[4].X:=FPoints[1].X;  FPoints[4].Y:=FPoints[3].Y;
  FPoints[5]:=FPoints[1];

  C:=FLayer.Canvas;
  FLayer.Pen.Color:=FColor;
  if FFill then
    Begin
      FLayer.Brush.Color:=FFillColor;
      C.FillRect(FSBounds);
    End
  else
    C.Polyline(Slice(FPoints,5));

  if FSelected then
    Begin
      FLayer.Brush.Color:=FColor;
      DrawSelectedFrame;
    End;
  if FFramed then
    Begin
      FLayer.Pen.Color:=FTopLeftColor;
      C.Polyline(Slice(FPoints,3));
      FLayer.Pen.Color:=FBottomRightColor;
      C.MoveTo(FPoints[3].X,FPoints[3].Y);
      C.LineTo(FPoints[4].X,FPoints[4].Y);
      FLayer.Canvas.LineTo(FPoints[5].X,FPoints[5].Y);
    End;
  Inherited;
end;

//////////////////// TDrawString ////////////////////
Constructor TDrawString.Create;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  FCanResize:=False;
  FChanging:=True;
  Level:=dlString;
  Size:=cFontSize;
End;

Function    TDrawString.TextBounds : TPoint;
Begin
  Result:=GetTextSize(FText,Size);
  Result.X:=Trunc(Result.X*1.1);
End;

Procedure   TDrawString.DoChanged;
begin
  if Assigned(FOnChanged) then FOnChanged(Self);
end;

Procedure   TDrawString.SetText(S : string);
begin
  FText:=S;
  Visible:=FVisibleR;

  if FChanging then Exit;
  CheckBounds;
  FBounds:=FSBounds;
  FLayer.ScaleToOrigin(FBounds);
  FBounds.Right:=FBounds.Left+TextBounds.X+1;
  FBounds.Bottom:=FBounds.Top+Size+1;
  HOnMoving(nil,FBounds,False);
end;

Procedure   TDrawString.SetVisible(F : boolean);
begin
  Inherited;
  FVisibleR:=F;
  FVisible:=FVisibleR and (Length(FText)>0);
end;

Procedure   TDrawString.Draw;
Var
  C          : TCanvas;
  I,L,X      : integer;
  SPos,SWord : string;
  FUpper     : boolean;
  Procedure aOut;
  var Sz : TSize;
  begin
    if L>0 then
      begin
        C.TextRect(FSBounds,X,FSBounds.Top,Copy(SWord,1,L));
        Sz:=C.TextExtent(Copy(SWord,1,L));
        if FUpper then
          begin
            C.MoveTo(X,FSBounds.Top);
            Inc(X,Sz.cx+1);
            C.LineTo(X,FSBounds.Top);
          end else Inc(X,Sz.cx);
        L:=0;
      end;
  end;
Begin
  if Not FVisible then Exit;
  if FChanging then
    Begin FChanging:=False; Text:=Text; End;
  CheckBounds;
  FLayer.Font.Color:=FColor;
  FLayer.Font.Height:=Trunc(Size*FLayer.Scale);
  FLayer.Font.Style:=Style;
  FLayer.Brush.Style:=bsClear;

  C:=FLayer.Canvas;
  X:=FSBounds.Left;
  C.Pen.Color:=FColor;

  I:=Length(FText);
  SetLength(SPos,I*2);
  SetLength(SWord,I);
  FUpper:=False; L:=0;
  For I:=1 to I do
    Case FText[I] of
      '^' :
        begin
          aOut;
          FUpper:=not FUpper;
        end;
      '[',',',']' :
        begin
          if FUpper then
            begin
              aOut;
              FUpper:=False;
            end;
          Inc(L); SWord[L]:=FText[I];
        end;
      else begin Inc(L); SWord[L]:=FText[I]; end;
    end;
  aOut;
  FLayer.Canvas.Brush.Style:=bsSolid;
  if FSelected then DrawSelectedFrame;
  Inherited;
End;

Function    TDrawString.OnMouseDown : boolean;
Begin
  Result:=False;
  if FSelected then
    if FLayer.Shift=[ssLeft,ssDouble] then
      Begin
        FLayer.DoEditString(Self);
        Result:=True;
      End;
End;

//////////////////// TDrawText ////////////////////
Constructor TDrawText.Create;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  FText:=TStringList.Create;
  FText.Text:=aText;
  Level:=dlText;
End;

Destructor  TDrawText.Destroy;
Begin
  FText.Free;
  inherited;
End;

Procedure   TDrawText.Draw;
Var
  I,Delta,FH : integer;
  S          : string;
Begin
  if Not FVisible then Exit;
  CheckBounds;
  FLayer.Font.Color:=FColor;
  FH:=cFontSize+2; Delta:=0;

  FLayer.Brush.Style:=bsClear;
  try
    For I:=0 to FText.Count-1 do
      Begin
        S:=FText[I];
        if Length(S)>0 then
          FLayer.Canvas.TextRect(FSBounds,FSBounds.Left,FSBounds.Top+Delta,S);
        Inc(Delta,FH);
      End;
  finally
    FLayer.Canvas.Brush.Style:=bsSolid;
  End;
  if FSelected then DrawSelectedFrame;
  Inherited;
End;

//////////////////// TDrawEllipse ////////////////////
Constructor TDrawEllipse.Create;
Begin
  Inherited Create(aLayer,aColor,aBounds);
  Visible:=True;
  Level:=dlEllipse;
End;

Procedure   TDrawEllipse.Draw;
Begin
  if Not FVisible then Exit;
  CheckBounds;
  FLayer.Canvas.Pen.Color:=FColor;
  FLayer.Canvas.Ellipse(FSBounds.Left,FSBounds.Top,FSBounds.Right,FSBounds.Bottom);
  if FSelected then DrawSelectedFrame;
  Inherited;
End;

//////////////////// TDrawPicture ////////////////////
Constructor TDrawPicture.Create;
Begin
  Inherited Create(aLayer,clBlack,aBounds);
  Visible:=True;
  FBitmap:=aBitmap;
  FStretch:=aStretch;
  Level:=dlPicture;
End;

Destructor  TDrawPicture.Destroy;
Begin
  FBitmap.Free;
  inherited;
End;

Procedure   TDrawPicture.Draw;
Begin
  if Not FVisible then Exit;
  CheckBounds;
  if FStretch then
    StretchBlt(FLayer.handleDC,FSBounds.Left,FSBounds.Top,
      FSBounds.Right-FSBounds.Left,FSBounds.Bottom-FSBounds.Top,
      FBitmap.Canvas.Handle,0,0,FBitmap.Width,FBitmap.Height,SRCCOPY)
  else
    BitBlt(FLayer.handleDC,FSBounds.Left,FSBounds.Top,
      FSBounds.Right-FSBounds.Left,FSBounds.Bottom-FSBounds.Top,FBitmap.Canvas.Handle,0,0,SRCCOPY);
  if FSelected then
    Begin
      FLayer.Brush.Color:=FColor;
      DrawSelectedFrame;
    End;
  Inherited;
End;

///////////////////// TLayer /////////////////////
Constructor TLayer.Create;
Begin
  Inherited Create;
  FOwner:=aOwner;
  FCanvas:=aCanvas;
  FSelected:=TList.Create;
  FHSBar:=aHSBar; FHSBar.OnChange:=HScrollChange;
  FVSBar:=aVSBar; FVSBar.OnChange:=HScrollChange;
  FWidth:=aWidth; FHeight:=aHeight;
  FHSBar.Max:=FWidth; FVSBar.Max:=FHeight; 
  FScale:=2;
  GridVisible:=True;
  FOnUpdate:=aOnUpdate;
  FChangeControlState:=aChangeControlState;
  FGetImageOrigin:=aGetImageOrigin;
  Grid:=cGrid;
  FEditString:=aEditString;
  if Assigned(FEditString) then
    Begin
      FEditString.OnExit:=HEditStringExit;
      FEditString.OnKeyDown:=HEditStringCorpusKeyDown;
    End;

  FDraw:=TDrawBase.CreateNil;
  FDraw.Visible:=False;
  FDraw.TabStop:=False;
  FDraw.AddItem(nil);

  UpdateScroll;
End;

Destructor  TLayer.Destroy;
Begin
  FDraw.Free;
  Inherited;
End;

Procedure   TLayer.SetCanvas(P : TCanvas);
Begin
  FCanvas:=P;
  FPen:=Canvas.Pen;
  FBrush:=Canvas.Brush;
  FFont:=Canvas.Font;

  FFont.Name:=Application.MainForm.Font.Name;
End;

Procedure   TLayer.SetGrid(P : integer);
Begin
  FGrid:=P;
  FSGrid:=P*FScale;
  if FSGrid<1 then FSGrid:=1;
End;

Procedure   TLayer.SetDX(I : integer);
Begin
  FDX:=Min(Max(0,I),Width);
  FHSBar.Position:=FDX;
End;

Procedure   TLayer.SetDY(I : integer);
Begin
  FDY:=Min(Max(0,I),Height);
  FVSBar.Position:=FDY;
End;

Procedure   TLayer.SetMPos(P : TPoint);
Begin
  FMPos:=P;
  FX:=P.X; FY:=P.Y;
End;

Procedure   TLayer.SetFindResult(P : TDrawBase);
begin
  if Assigned(FFindResult) and Assigned(P) then
    if FFindResult.Level>P.Level then Exit;
  FFindResult:=P;
end;

Procedure   TLayer.SetGroup(G : TDrawBase);
Begin
  FDraw.Items.Clear;
  if G=nil then exit;
  FDraw.FItems.Add(G);
  G.AfterInsert;
End;

Function    TLayer.GetItemAt(X,Y : integer) : TDrawBase;
Var P : TPoint;
Begin
  P:=Point(X,Y);
  ScaleToOrigin(P);
  MPos:=P;
  Result:=FindItemAt;
End;

Function    TLayer.FindItemAt : TDrawBase;
Begin
  FFindResult:=nil;
  try FDraw.FindItemUnderMouse;
  except  end;
  Result:=FFindResult;
End;

Function    TLayer.FindDragAccept(P : TObject) : TDrawBase;
Begin
  FFindResult:=nil;
  try FDraw.OnFindDragAccept(P);
  except end;
  Result:=FFindResult;
End;

Function   TLayer.CheckScroll(P,Delta : TPoint) : boolean;
var DP,PO : TPoint;
begin
  Result:=False;
  if Not Assigned(FGetImageOrigin) then Exit;
  PO:=FGetImageOrigin;
  DP.X:=0; DP.Y:=0;
  if P.X<cGrid      then Dec(DP.X,Delta.X);
  if P.X>PO.X-cGrid then Inc(DP.X,Delta.X);
  if P.Y<cGrid      then Dec(DP.Y,Delta.Y);
  if P.Y>PO.Y-cGrid then Inc(DP.Y,Delta.Y);
  if DP.X<>0 then
    begin Result:=True; DX:=DX+DP.X; end;
  if DP.Y<>0 then
    begin Result:=True; DY:=DY+DP.Y; end;
end;

Procedure   TLayer.UnselectAll;
var I : integer;
begin
  For I:=0 to Selected.Count-1 do
    TDrawBase(Selected.List[I]).Selected:=False;
  Selected.Clear;
end;

Function    TLayer.OnMouseDown;
Var
  P : TDrawBase;
Begin
  // Save parameters
  FButton:=aButton; FShift:=aShift;
  //
//  if Assigned(Selected) then
//    if Not Selected.Visible then
      Begin
        FEditString.Hide;
      End;
  // Get selected
  P:=GetItemAt(X,Y);
  if P=nil then
    UnselectAll 
  else
    // Если ещё не выделен
    if not P.Selected then
      // Если хотят добавить
      if ssShift in Shift then
        begin
          Selected.Add(P);
          P.Selected:=True;
        end
      // Выделим только его
      else
        Focused:=P;
  // Call handler
  if Assigned(P) then P.OnMouseDown;
  Result:=True;
End;

Function    TLayer.OnMouseUp;
Var P : TDrawBase;
Begin
  FButton:=aButton; FShift:=aShift;
  P:=Focused;
  if Assigned(P) then Result:=P.OnMouseUp
    else Result:=False;
End;

Function    TLayer.OnMouseMove;
Var P : TDrawBase;
Begin
  FShift:=aShift;
  if (ssLeft in Shift) {or (ssRight in Shift)} then
    Begin Result:=False; FOwner.BeginDrag(True); Exit; End;
  P:=GetItemAt(X,Y);
  if Assigned(P) then Result:=P.OnMouseMove
    else
     Begin
       Owner.Cursor:=crCross;
       Result:=False;
     End;
End;

Function    TLayer.OnStartDrag;
Var P : TDrawBase;
Begin
  Result:=False;
  if Selected.Count=0 then exit;
  P:=FindItemAt;
  if P=nil then exit;
  if not P.Selected then abort;
  Result:=P.OnStartDrag(DragObject);
End;

Function    TLayer.OnDragOver;
Begin
  Result:=False;
End;

Procedure   TLayer.Update;
Begin
  if Lock then exit;
  if Assigned(FOnUpdate) then FOnUpdate;
End;

Function    TLayer.OriginToScaleInt(P : integer) : integer;
begin
  Result:=Trunc(P*FScale);
end;

Procedure   TLayer.ScaleToOrigin(Var P : TPoint);
Begin
  P.X:=Trunc(P.X/FScale+FDX);
  P.Y:=Trunc(P.Y/FScale+FDY);
End;

Procedure   TLayer.OriginToScale(Var P : TPoint);
Begin
  P.X:=Trunc((P.X-FDX)*FScale);
  P.Y:=Trunc((P.Y-FDY)*FScale);
End;

Procedure   TLayer.ScaleToOrigin(Var P : TRect);
Begin
  P.Left  :=Trunc(P.Left  /FScale+FDX);
  P.Right :=Trunc(P.Right /FScale+FDX);
  P.Top   :=Trunc(P.Top   /FScale+FDY);
  P.Bottom:=Trunc(P.Bottom/FScale+FDY);
End;

Procedure   TLayer.OriginToScale(Var P : TRect);
Begin
  P.Left  :=Trunc((P.Left  -FDX)*FScale);
  P.Right :=Trunc((P.Right -FDX)*FScale);
  P.Top   :=Trunc((P.Top   -FDY)*FScale);
  P.Bottom:=Trunc((P.Bottom-FDY)*FScale);
End;

Procedure   TLayer.SetScale(S : extended);
Begin
  if S>20 then S:=20
    else
  if S<0.15 then S:=0.15;
  FScale:=S;
  Grid:=Grid;
  UpdateScroll;
End;

Procedure   TLayer.ZoomUp;
Begin
  Scale:=Math.Min(128,Scale*1.2);
  Update;
End;

Procedure   TLayer.ZoomDown;
Begin
  Scale:=Math.Max(0.02,Scale/1.2);
  Update;
End;

Procedure   TLayer.ZoomAll;
Var
  R     : TRect;
Begin
  // Get area
  R:=FDraw.AllBounds;
  // if empty then exit
  if R.Left>R.Right then Exit;
  RectToGrid(R,Grid);
  GrowRect(R,Grid);

  ZoomArea(R);
End;

Procedure   TLayer.ZoomArea(R : TRect);
Var
  H,W   : integer;
  SW,SH : extended;
Begin
  // Set top
  DX:=R.Left;
  DY:=R.Top;

  // Get widths and heights
  W:=R.Right-R.Left;
  H:=R.Bottom-R.Top;

  // Check scale
  R.BottomRight:=FGetImageOrigin;
  SW:=R.Right/W;
  SH:=R.Bottom/H;
  if SW<SH then Scale:=SW else Scale:=SH;

  // Update
  Update;
End;

Procedure   TLayer.UpdateScroll;
Var P : TPoint;
Begin
  P:=FGetImageOrigin;
  ScaleToOrigin(P);
  FHSBar.Position:=FDX; FHSBar.SmallChange:=Grid; FHSBar.PageSize:=Max(0,P.X); FHSBar.LargeChange:=P.X;
  FVSBar.Position:=FDY; FVSBar.SmallChange:=Grid; FVSBar.PageSize:=Max(0,P.Y); FVSBar.LargeChange:=P.Y;
End;

Procedure   TLayer.HScrollChange(Sender: TObject);
Begin
  FDX:=FHSBar.Position;
  FDY:=FVSBar.Position;
  Update;
End;

Function    TLayer.MouseToOrigin(x,y : integer) : TPoint;
begin
  Result.X:=X; Result.Y:=Y;
  ScaleToOrigin(Result);
  MovePointToGrid(Result,cGrid);
end;

Procedure   TLayer.DoEditString(P : TDrawString);
Var  R : TRect;
Begin
  if Not Assigned(FEditString) then Exit;
  FEditString.Tag:=Integer(P);
  FEditString.Text:=P.Text;
  FEditString.Color:=clSilver;
  R:=P.SBounds;
  FEditString.Left  :=R.Left;
  FEditString.Top   :=R.Top;
  FEditString.Width :=Max(R.Right-R.Left,50);
  FEditString.Height:=Max(R.Bottom-R.Top,20);
  FEditString.Font.Height:=R.Bottom-R.Top-2;
  FEditString.BringToFront;
  FEditString.Show;
  FEditString.SetFocus;
  P.DoChanged;
//  FEditString.Hide;
  FEditing:=True;

  P.Visible:=False;
End;

Function    TLayer.GetScreenPos : TPoint;
Begin
  Result:=MPos;
  OriginToScale(Result);
  Result:=Owner.ClientToScreen(Result);
End;

Procedure   TLayer.HEditStringExit(Sender : TObject);
Var P : TDrawString;
Begin
  P:=Pointer(FEditString.Tag);
  if P=nil then Exit;
  FEditString.Tag:=0;
  P.Text:=FEditString.Text;
  P.Visible:=True;
  FEditString.Hide;
  FEditString.Parent.SetFocus;
  if Assigned(P.OnChanged) then P.OnChanged(P);
  FEditing:=False;
  Update;
End;

Procedure   TLayer.HEditStringCorpusKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var I : integer;
Begin
  if FEditing then
    Begin
      if Key=13 then FEditString.Hide
        else
      if Key=27 then
        Begin
          TDrawString(FEditString.Tag).Visible:=True;
          FEditString.Tag:=0;
          FEditString.Parent.SetFocus;
          FEditString.Hide;
          FEditing:=False;
          Update;
        End;
    End
  else
    Begin
      if Shift=[] then
        Case Key of
          vk_Up    : FVSBar.Position:=FVSBar.Position-FVSBar.SmallChange;
          vk_Down  : FVSBar.Position:=FVSBar.Position+FVSBar.SmallChange;
          vk_Left  : FHSBar.Position:=FHSBar.Position-FHSBar.SmallChange;
          vk_Right : FHSBar.Position:=FHSBar.Position+FHSBar.SmallChange;
          vk_Prior : FVSBar.Position:=FVSBar.Position-FVSBar.LargeChange;
          vk_Next  : FVSBar.Position:=FVSBar.Position+FVSBar.LargeChange;
          VK_HOME  : FHSBar.Position:=0;
          VK_END   : FHSBar.Position:=FHSBar.Max-FHSBar.LargeChange;
          VK_DIVIDE: ZoomAll;
          VK_DELETE: if Assigned(FSelected) then
            begin
              For I:=0 to Selected.Count-1 do
                TDrawBase(Selected.List[I]).Delete;
              FSelected.Clear;
              Update;
            end;
        End else
      if Shift=[ssShift] then
        Case Key of
          vk_Up   : ZoomUp;
          vk_Down : ZoomDown;
        End else
      if Shift=[ssCtrl] then
        Case Key of
          VK_UP    : FVSBar.Position:=FVSBar.Position-FVSBar.LargeChange;
          VK_DOWN  : FVSBar.Position:=FVSBar.Position+FVSBar.LargeChange;
          VK_LEFT  : FHSBar.Position:=FHSBar.Position-FHSBar.LargeChange;
          VK_RIGHT : FHSBar.Position:=FHSBar.Position+FHSBar.LargeChange;
          VK_PRIOR : FVSBar.Position:=0;
          VK_NEXT  : FVSBar.Position:=FVSBar.Max-FVSBar.LargeChange;
        End;
    End;
End;

Procedure TLayer.SetFocus;
Var R : TRect;
Begin
  if Not Assigned(FEditString) then Exit;
  if FEditing then Exit;
  R:=FEditString.BoundsRect;
  FEditString.SetBounds(R.Right-R.Left,R.Bottom-R.Top,0,0);
  FEditString.Visible:=True;
  FEditString.SetFocus;
End;

Function    TLayer.NewUndo(aCmd : integer) : PEditSave;
begin
  SetCurrentSave(FCurrentSave);
  GetMem(Result,SizeOf(REditSave));
  try
    FillChar(Result^,SizeOf(REditSave),0);
    Result.Cmd:=aCmd;
  except
    FreeMem(Result);
  end;
  if FCurrentSave<>nil then
    begin
      Result.Prev:=FCurrentSave;
      FCurrentSave.Next:=Result;
    end;
  FCurrentSave:=Result;
end;

Procedure   TLayer.SetCurrentSave(P : PEditSave);
var PP : PEditSave;
begin
  if P=nil then
    begin
      P:=FCurrentSave;
      FCurrentSave:=nil;
    end
  else
    begin
      FCurrentSave:=P;
      P:=P.Next;
      FCurrentSave.Next:=nil;
    end;
  While P<>nil do
    begin
      PP:=P.Next;
      P.Data1:='';
      P.Data2:='';
      FreeMem(P);
      P:=PP;
    end;
end;

Procedure   TLayer.FreeUndo;
begin
  SetCurrentSave(nil);
end;

Procedure   TLayer.Undo;
var P : TDrawBase;
begin
  if FDraw=nil then exit;
  if FCurrentSave=nil then exit;
  if FCurrentSave.Prev=nil then exit;
  P:=FDraw.FindFromPath(1,FCurrentSave.Path);
  if P=nil then exit;
//  P.Undo(P);
  FCurrentSave:=FCurrentSave.Prev;
end;

Procedure   TLayer.Redo;
var P : TDrawBase;
begin
  if FDraw=nil then exit;
  if FCurrentSave=nil then exit;
  if FCurrentSave.Next=nil then exit;
  P:=FDraw.FindFromPath(1,FCurrentSave.Path);
  if P=nil then exit;
//  P.Redo(P);
  FCurrentSave:=FCurrentSave.Next;
end;

Procedure   TLayer.OnResize;
Begin
  UpdateScroll;
End;

Procedure   TLayer.DrawFrom;
Begin
  FBitMap:=aB;
  FHCanvas:=FCanvas.Handle;
  FHBrush:=FCanvas.Brush.Handle;
  FHPen:=FCanvas.Pen.Handle;

  Canvas.Lock;
  try
//    FFont.Height:=Trunc(cFontSize*FScale);

    FBrush.Color:=clSilver;
    FBrush.Style:=bsSolid;
    Canvas.FillRect(Rect(0,0,FWidth,FHeight));
    FBrush.Style:=bsSolid;
    FBrush.Color:=clWhite;

    if GridVisible then
      DrawGrid(0,0,FWidth,FHeight,clGray,clSilver,Canvas,SGrid,SGrid)
    else
      DrawGrid(0,0,FWidth,FHeight,clGray,clGray,Canvas,0,0);
    FDraw.Draw;
  finally
    Canvas.Unlock;
  End;
End;

//////////////////// TDrawPoint ////////////////////
Constructor TDrawPoint.Create;
Var R : TRect;
begin
  PointToGrid(aPos,aLayer.Grid);
  R.TopLeft:=aPos;
  R.BottomRight:=aPos;;
  Inherited Create(aLayer,aColor,R);
  CanResize:=False;
  Gridable:=False;
  OnMoving(nil,R);
  FBounds:=R;
  ShowLinked:=True;
  Visible:=True;
  Level:=dlPoint;
end;

Function    TDrawPoint.GetName : string;
begin
  if Assigned(FName) then Result:=FName.Text else Result:='';
end;

Procedure   TDrawPoint.SetSelected(F : boolean);
begin
  FSelected:=F;
  if Owner<>nil then Owner.Selected:=F; 
end;

Procedure   TDrawPoint.SetPosition(const P : TPoint);
begin
  if FLock then Exit;
  if EqualPoint(FPosition,P) then Exit;
  FLock:=True;
  try
    FBounds.TopLeft:=P;
    FBounds.BottomRight:=P;
    FPosition:=P;
    GrowRect(FBounds,Trunc(Layer.Grid/4));
    if Assigned(Owner) then Owner.OnMovingItem(Self);
    if Assigned(FLink) then FLink.DelLink(Self);
  finally
    FLock:=False;
  end;
end;

Procedure   TDrawPoint.SetName(const S : string);
var P : TPoint;
begin
  if Not Assigned(FName) then
    begin
      if S='' then Exit;
      FName:=TDrawString.Create(Layer,clGreen,Rect(0,0,0,0));
      AddItem(FName);
      FName.Text:=S;
      FName.FOwnerRelation:=True;
      FName.Gridable:=False;
      FName.DrawMoveOwner:=True;
      P.X:=Trunc(cGrid*1.2);
      if S<>'' then
        if Assigned(Owner) then
          if Owner is TDrawPolyline then
            begin
              P.Y:=TDrawPolyline(Owner).NextPointPosition(Self).X;
              if P.Y<Position.X then
                P.X:=-GetTextSize(S,cFontSize).X-(cGrid div 2);
            end;
      P.Y:=-cFontSize;
      FName.Delta:=P;
    end
  else
    begin
      if S='' then
        begin FName.Free; FName:=nil; end
      else
        FName.Text:=S;
    end;
end;

Procedure   TDrawPoint.Draw;
begin
  CheckBounds;
  FLayer.Pen.Color:=FColor;
  if FShowLinked then
    begin
      if Assigned(FLink) or (FLinked>0) then
        begin
          FLayer.Brush.Color:=FColor
        end
      else
        FLayer.Brush.Color:=clWhite;
      FLayer.Canvas.Ellipse(FSBounds);
      if Selected then DrawSelectedFrame;
    end;
  DrawItems;
end;

Function    TDrawPoint.OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;
var I : integer;
Begin
  I:=FLayer.Grid;
  MovePointToGrid(NewBounds.TopLeft,I);
  Position:=NewBounds.TopLeft;
  NewBounds:=FBounds;
  if Assigned(Owner) then
    Owner.OnMovingItem(Self);
  Result:=True;
  if Assigned(FLink) then
    FLink.DelLink(Self);
End;

Procedure   TDrawPoint.OnLinking(Sender : TDrawBase);
begin
  if Owner=Sender then Inc(FLinked)
    else FLink:=Sender;
  if Assigned(FLink) then FLevel:=dlPoint+1;
end;

Procedure   TDrawPoint.OnUnlinking(Sender : TDrawBase);
begin
  if Owner=Sender then Dec(FLinked)
    else FLink:=nil;
  if Not Assigned(FLink) then FLevel:=dlPoint;
end;

Function    TDrawPoint.OnDragDrop(Sender : TDrawDrag; X,Y : integer) : boolean;
var
  F,FF : boolean;
  P : TDrawPolyline;
  Pos : TPoint;
begin
  F:=Visible; Visible:=False;
  FF:=Owner.Visible; Owner.Visible:=False; Result:=True;
  try
    Pos.X:=X; Pos.Y:=Y;
    if Assigned(Sender) then FLayer.ScaleToOrigin(Pos);
    Layer.MPos:=Pos;

    P:=Pointer(Layer.FindDragAccept(Self));
    if Not Assigned(P) then Exit;
    if P=Owner then Exit;
    P.AddLink(Layer.MPos,Self);
  finally
    Visible:=F; Owner.Visible:=FF;
  end;
end;

Function    TDrawPoint.CanDeleting(aItem : TDrawBase) : boolean;
begin
  if aItem=FName then FName:=nil;
  Result:=True;
end;

//////////////////// TDrawPolyline ////////////////////
Constructor TDrawPolyline.Create(aLayer : TLayer; aColor : TColor; aBezier : boolean; aWidth : integer);
Begin
  Inherited Create(aLayer,aColor,Rect(0,0,0,0));
  Visible:=True;
  FWidth:=aWidth;
  FRect:=False;
  FPoints:=nil; FCount:=0;
  FCapacity:=0;
  FBezier:=aBezier;
  FRect:=False;
  FGridable:=True;
  
  FFPoint:=TDrawPoint.Create(aLayer,clBlack,FBounds.TopLeft);
  AddItem(FFPoint);
  FLPoint:=TDrawPoint.Create(aLayer,clBlack,FBounds.TopLeft);
  AddItem(FLPoint);

  Level:=dlPolyLine;
End;

Destructor  TDrawPolyline.Destroy;
begin
  FreeMem(FPoints);
  FreeMem(FSPoints);
  inherited;
end;

procedure   TDrawPolyline.SetSelected(F : boolean);
begin
  if Lock then exit;
  Lock:=True;
  try
    FSelected:=F;
    FFPoint.Selected:=F;
    FLPoint.Selected:=F;
  finally
    Lock:=False;
  end;
end;

Procedure   TDrawPolyline.AddPoint(Index : integer; P : TPoint);
var
  I : integer;
  A : PArrayOfPoint;
  L : PPolylineLink;
  F : boolean;
begin
  PointToGrid(P,Layer.Grid);
  // Grow
  if FCount=FCapacity then
    Begin
      I:=FCapacity+8;
      GetMem(A,I*SizeOf(TPoint));
      Move(FPoints^,A^,FCapacity*SizeOf(TPoint));
      FreeMem(FPoints);
      FPoints:=A; FCapacity:=I;
    End;
  if Index<0 then Index:=FCount;
  Inc(FCount);
  For I:=FCount-1 downto Index+1 do FPoints[I]:=FPoints[I-1];
  FPoints[Index]:=P;
  if FCount=1 then FPoint.Position:=P;
  LPoint.Position:=FPoints[FCount-1];

  L:=FLinks; F:=False;
  While Assigned(L) do
    begin
      if L.PointIndex>=0 then
        begin
          if Index<=L.PointIndex then Inc(L.PointIndex);
        end else
      if Index=L.LineIndex+1 then
        begin
          if Distance(FPoints[Index-1],FPoints[Index])<Distance(FPoints[Index-1],L.Item.Position) then
            FSelectedLine:=Index
          else
            FSelectedLine:=Index-1;
          FLock:=True;
          AddLink(L.Item.Position,L.Item);
          FLock:=False;
          L.Item:=nil;
          F:=True;
        end;
      L:=L.Next;
    end;
  if F then DelLink(nil);
  FUpdate:=False;
end;

Procedure   TDrawPolyline.DelPoint(Index : integer);
var
  P : PPolylineLink;
  F : boolean;
begin
  FLock:=True;
  try
    Move(FPoints[Index+1],FPoints[Index],(FCount-Index-1)*SizeOf(TPoint));
    Dec(FCount);
    if Index=FCount then
      FLPoint.Position:=FPoints[FCount-1];
    P:=FLinks; F:=False;
    While Assigned(P) do
      begin
        if P.PointIndex>=0 then
          begin
             if Index=P.PointIndex then
               begin
                 FSelectedLine:=P.PointIndex-1;
                 AddLink(P.Item.Position,P.Item);
                 P.Item:=nil; F:=True;
               End else
             if (Index>P.PointIndex) and (P.PointIndex>=0) then Dec(P.PointIndex);
          end else
        if P.LineIndex>=0 then
          if Index=P.LineIndex then
            begin
              FSelectedLine:=P.LineIndex-1;
              AddLink(P.Item.Position,P.Item);
              P.Item:=nil; F:=True;
            End else
          if Index=P.LineIndex+1 then
            begin
              FSelectedLine:=P.LineIndex;
              AddLink(P.Item.Position,P.Item);
              P.Item:=nil; F:=True;
            end;
        P:=P.Next;
      end;
  finally
    FLock:=False;
  end;
  if F then DelLink(nil);
end;

Procedure   TDrawPolyline.Draw;
Var
  I : integer;
  P : TPoint;
Begin
  if Not FVisible then Exit;
  // Update
  if Not FUpdate then
    Begin
      FreeMem(FSPoints); FSPoints:=nil;
      GetMem(FSPoints,FCapacity*SizeOf(TPoint));
      FUpdate:=True;
    End;
  // Check bounds
  For I:=0 to FCount-1 do
    Begin
      P:=FPoints[I];
      FLayer.OriginToScale(P);
      FSPoints[I]:=P;
    End;
  // Draw
  FLayer.Pen.Color:=FColor;
  FLayer.Pen.Width:=FWidth;
  if FBezier then
    Layer.Canvas.PolyBezier(Slice(FSPoints^,FCount))
  else
    Layer.Canvas.PolyLine(Slice(FSPoints^,FCount));
  FLayer.Pen.Width:=1;
  if FSelected then
    Begin
      Layer.Brush.Color:=clBlack;
      For I:=0 to FCount-1 do
        DrawSelectedPoint(FLayer.Canvas,FSPoints[I]);
    End;
  Inherited;
End;

Procedure   TDrawPolyline.DrawSelectedFrame;
Begin
End;

Function    TDrawPolyline.GetSelectedInfoFrom(Pos : TPoint; Var aPos : TPoint; Var aType : TDrawDragType; const R : TRect) : boolean;
var
  I : integer;
  P : TPoint;
Begin
  Result:=False; aType:=dbAll;
  FSelectedPoint:=-1;
  FSelectedLine:=-1;
  // Find point
  For I:=0 to FCount-1 do
    begin
      P:=FPoints[I];
      Result:=PtInRect(Rect(P.X-SelectWidth,P.Y-SelectWidth,P.X+SelectWidth,P.Y+SelectWidth),Pos);
      if Result then
        begin
          FSelectedPoint:=I;
          FBounds.TopLeft:=P;
          FBounds.BottomRight:=P;
          Exit;
        end;
    end;
  FSelectedPoint:=-1;
  // Find line
  For I:=0 to FCount-2 do
    begin
      Result:=PtOnLine(SelectWidth,Pos,FPoints[I],FPoints[I+1]);
      if Result then
        begin
          FSelectedLine:=I;
          FBounds.TopLeft:=FPoints[I];
          FBounds.BottomRight:=FPoints[I+1];
          if FBounds.Left=FBounds.Right then FSelectedDir:=alLeft
            else
          if FBounds.Top=FBounds.Bottom then FSelectedDir:=alTop
            else FSelectedDir:=alClient;
          if FSelectedDir<>alClient then
            begin
              if FSelectedLine=0 then
                if Assigned(FFPoint.FLink) then FSelectedDir:=alClient;
              if FSelectedLine=FCount-2 then
                if Assigned(FLPoint.FLink) then FSelectedDir:=alClient;
            end;
          Exit;
        end;
    end;
  FSelectedLine:=-1;
end;

Function    TDrawPolyline.OnMouseDown : boolean;
var P : TPoint;
begin
  Result:=False;
  if FSelected then
    if Layer.Shift=[ssLeft,ssDouble] then
      Begin
        P:=Layer.MPos;
        PointToGrid(P,Layer.Grid);
        if (FSelectedPoint>0) and (FSelectedPoint<FCount-1) then
          begin
            DelPoint(FSelectedPoint);
            Result:=True;
          end else
        if FSelectedLine>=0 then
          begin
            AddPoint(FSelectedLine+1,P);
            Result:=True;
          end;
      End;
end;

Procedure   TDrawPolyline.MoveItems(PointIndex : integer);
Var P : PPolylineLink;
begin
  FLock:=True;
  try
    P:=FLinks;
    While Assigned(P) do
      begin
        if P.PointIndex=PointIndex then
          P.Item.Position:=FPoints[P.PointIndex];
        if P.LineIndex>=0 then
          if (P.LineIndex=PointIndex) or (P.LineIndex+1=PointIndex) then
            P.Item.Position:=ElasticPoint(NextPointPosition(P.Item),P.Item.Position,
              FPoints[P.LineIndex],FPoints[P.LineIndex+1]);
        P:=P.Next;
      end;
  finally
    FLock:=False;
  end;
end;

Function    TDrawPolyline.OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;
var P : TPoint;
Begin
  Result:=True;
  if FSelectedPoint>=0 then
    Begin
      FPoints[FSelectedPoint]:=NewBounds.TopLeft;
      PointToGrid(FPoints[FSelectedPoint],Layer.Grid);
      if FSelectedPoint=0 then FPoint.Position:=FPoints[FSelectedPoint]
        else
      if FSelectedPoint=FCount-1 then LPoint.Position:=FPoints[FSelectedPoint];
      MoveItems(FSelectedPoint);
    End else
  if FSelectedLine>=0 then
    Begin
      P:=FPoints[FSelectedLine];
      FPoints[FSelectedLine]:=NewBounds.TopLeft;
      PointToGrid(FPoints[FSelectedLine],Layer.Grid);
      if FSelectedDir<>alClient then
        begin
          if FSelectedDir=alTop then FPoints[FSelectedLine].X:=P.X
            else
          if FSelectedDir=alLeft then FPoints[FSelectedLine].Y:=P.Y;
          Inc(FPoints[FSelectedLine+1].X,FPoints[FSelectedLine].X-P.X);
          Inc(FPoints[FSelectedLine+1].Y,FPoints[FSelectedLine].Y-P.Y);
        end
      else
        FPoints[FSelectedLine+1]:=NewBounds.BottomRight;

      if FSelectedLine=0 then
        if Assigned(FFPoint.FLink) then FPoints[0]:=FFPoint.Position
          else FFPoint.Position:=FPoints[0];
      if FSelectedLine=FCount-2 then
        if Assigned(FLPoint.FLink) then FPoints[FCount-1]:=FLPoint.Position
          else FLPoint.Position:=FPoints[FCount-1];

      MoveItems(FSelectedLine);
      MoveItems(FSelectedLine+1);

//      NewBounds.TopLeft:=FPoints[FSelectedLine];
//      NewBounds.BottomRight:=FPoints[FSelectedLine+1];
    End
  else Result:=False;
End;

Function    TDrawPolyline.OnMovingItem(Sender : TDrawBase) : boolean;
begin
  if Sender=FFPoint then
    begin
      FPoints[0]:=FFPoint.Position;
      MoveItems(0);
    end else
  if Sender=FLPoint then
    begin
      FPoints[FCount-1]:=FLPoint.Position;
      MoveItems(FCount-1);
    end;
  Result:=False;
end;

Procedure   TDrawPolyline.AddLink(aPos : TPoint; aItem : TDrawBase);
var P : PPolylineLink;
begin
  GetMem(P,SizeOf(TPolylineLink));
  P.Item:=Pointer(aItem);
  P.PointIndex :=FSelectedPoint;
  P.LineIndex  :=FSelectedLine;
  P.Next       :=FLinks;
  FLinks:=P;
  if P.PointIndex>=0 then
    begin
      P.Item.Position:=FPoints[P.PointIndex];
      if P.PointIndex=0 then FFPoint.OnLinking(Self)
        else
      if P.PointIndex=FCount-1 then FLPoint.OnLinking(Self);
    end
  else
    P.Item.Position:=ElasticPoint(NextPointPosition(P.Item),P.Item.Position,
      FPoints[P.LineIndex],FPoints[P.LineIndex+1]);
  TDrawPoint(aItem).OnLinking(Self);
end;

Procedure   TDrawPolyline.DelLink(Sender : pointer);
var LP,P : PPolylineLink;
begin
  if FLock then Exit;
  if Not Assigned(FLinks) then Exit;
  LP:=nil; P:=FLinks;
  While Assigned(P) do
    begin
      if P.Item=Sender then
        begin
          if Assigned(LP) then LP.Next:=P.Next else FLinks:=P.Next;
          if P.PointIndex=0 then FFPoint.OnUnLinking(Self)
            else
          if P.PointIndex=FCount-1 then FLPoint.OnUnLinking(Self);
          if Assigned(Sender) then P.Item.OnUnlinking(Self);
          FreeMem(P);
          if Assigned(LP) then P:=LP.Next else P:=FLinks;
        end
      else
        begin
          LP:=P;
          P:=P.Next;
        end;
    end;
end;

Function   TDrawPolyLine.NextPointPosition(P : TDrawPoint) : TPoint;
var O : TDrawPolyLine;
begin
  Result:=P.Position;
  if Not Assigned(P.Owner) then Exit;
  if Not (P.Owner is TDrawPolyLine) then Exit;
  O:=Pointer(P.Owner);
  if P=O.FFPoint then Result:=O.FPoints[1]
    else Result:=O.FPoints[FCount-2];
end;

Procedure   TDrawPolyline.OnFindDragAccept(P : TObject);
Var
  Pos : TPoint;
  T   : TDrawDragType;
begin
  if Not Visible then Exit;
  Inherited OnFindDragAccept(P);
  if P is TDrawPoint then
    if GetSelectedInfo(FLayer.MPos,Pos,T) then Layer.FindResult:=Self;
end;

Procedure   TDrawPolyline.FixedPosition;
begin
  FFPoint.OnDragDrop(nil,FFPoint.Position.X,FFPoint.Position.Y);
  FLPoint.OnDragDrop(nil,FLPoint.Position.X,FLPoint.Position.Y);
end;

Procedure   TDrawPolyline.Delete;
begin
  FLock:=True;
  Inherited Delete;
  FLock:=False;
end;

Function    TDrawPolyline.CanDeleting(aItem : TDrawBase) : boolean;
begin
  Result:=FLock;
end;

end.
