/////////////////////////////////////////////////
// TDiagramViewer - компонент просмотра временных диаграмм
//   StartTime   - с какого времени
//   CurrentTime - текущее время (позиция вертикального указателя)
//   MaxTime     - предел времени
//   RangeTime   - размер отображаемого времени
//
//   CellHeight  - высота ячеек
//   HorScroll   - полоса скролинга (TLongScrollBar)
//   TimeRuler   - линейка времени
//
//   OnFindValue - найти значение по времени
//   OnGetValue  - получить значение и время по индексу
//   OnChange    - сообщить об изменении индикатора (CurrentTime)
//
//   AddContact  - добавить контакт
/////////////////////////////////////////////////
unit DiagramViewer;

interface

Uses
  Forms,Messages, Windows, Classes, Grids, SysUtils, Graphics, Controls,
  {$IFDEF HLCCAD}
  UEnumerateType, UConsts,
  {$ENDIF}
  StdCtrls, LongScrollBar, TimeRuler, Menus, SpinLongEdit, UValueView;

Type
  TTime = comp;

  TDiagramViewer = class(TDrawGrid)
  private
    { Private declarations }
    FCurrentTime : TTime;  // Текущий указатель
    FStartTime   : TTime;  // С какого
    FRangeTime   : TTime;  // Сколько
    FMaxTime     : TTime;  // До которого
    FContacts    : TList;  // Список контактов
    FSystem      : integer;// Система счисления для шин

    FLock        : integer;
    FOnChange    : TNotifyEvent;
    FDragOverEvent : TDragOverEvent;

    FShiftState : TShiftState;

    FCompress    : boolean; // Сжатое ли изображение (менее 1 пикосекунды на точку экрана)
    xpt          : Extended;// Количество точек на 1 времени
    tpx,tpxL,tpxB: TTime;   // Количество единиц времени на 1 точку

    OMX,MX,MY    : integer; // Mouse position
    ORange       : TTime;

    FDeleteItem,
    FSystemItem,
    FExpandAllItem,
    FCollapseAllItem,
    FFreshItem : TMenuItem;

    FHorScroll   : TLongScrollBar;
    FTimeRuler   : TTimeRuler;

    Procedure   WMPaint(var Msg: TWMPaint); message WM_PAINT;
    Procedure   WMSize(var Message: TWMSize);  message WM_SIZE;
    Procedure   SetCurrentTime(T : TTime);
    Procedure   SetStartTime(T : TTime);
    Procedure   SetRangeTime(T : TTime);
    Procedure   SetMaxTime(T : TTime);
    Procedure   HandleHorScroll(Sender : TObject);
    Procedure   HandleOnChange;
  protected
    { Protected declarations }
    Procedure  ColumnMoved(FromIndex, ToIndex: Longint); override;
    Procedure  DrawCell(ACol, ARow: Longint; ARect: TRect; AState: TGridDrawState); override;
    Function   GetEditMask(ACol, ARow: Longint): string; override;
    Function   GetEditText(ACol, ARow: Longint): string; override;
    Procedure  RowMoved(FromIndex, ToIndex: Longint); override;
    Function   SelectCell(ACol, ARow: Longint): Boolean; override;
    Procedure  SetEditText(ACol, ARow: Longint; const Value: string); override;
    Procedure  TopLeftChanged; override;
    Function   GetCellHeight : integer;
    Procedure  SetCellHeight(I : integer);
    Procedure  DrawPoint;
    Procedure  ChangeHorScroll;
    Procedure  SetHorScroll(P : TLongScrollBar);
    Function   TimeToX(T : TTime) : integer;
    Function   GetSelected : TBaseView;
    procedure  HandleKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    { Public declarations }

    Procedure  AddContact(C : TBaseView);
    Procedure  AddContacts(L : TList);
    Procedure  Redraw;

    Procedure  Lock;
    Procedure  Unlock;
    Procedure  Clear;
    Procedure  MouseToCell(X, Y: Integer; var ACol, ARow: Longint);
    Procedure  Loaded;                                                             override;
    Procedure  ShortLeft;
    Procedure  ShortRight;
  public
    property Options;
    property ColWidths;
    property RowHeights;
    property Selection;
    property PopupMenu;
    property MDeleteItem      : TMenuItem read FDeleteItem;
    property MSystemItem      : TMenuItem read FSystemItem;
    property MExpandAllItem   : TMenuItem read FExpandAllItem;
    property MCollapseAllItem : TMenuItem read FCollapseAllItem;
    property MFreshItem       : TMenuItem read FFreshItem;

    property CurrentTime   : TTime read FCurrentTime write SetCurrentTime;
    property StartTime     : TTime read FStartTime   write SetStartTime;
    property RangeTime     : TTime read FRangeTime   write SetRangeTime;
    property MaxTime       : TTime read FMaxTime     write SetMaxTime;

    property Selected      : TBaseView read GetSelected;

    Constructor Create(AOwner: TComponent); override;
    Destructor  Destroy; override;

    Procedure   HandleMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    Procedure   HandleMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    Procedure   HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
    Procedure   HandleDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
  published
    { Published declarations }
    property CellHeight : integer read GetCellHeight write SetCellHeight;
    property HorScroll  : TLongScrollBar read FHorScroll write SetHorScroll;
    property TimeRuler  : TTimeRuler read FTimeRuler write FTimeRuler;

    property OnChange   : TNotifyEvent read FOnChange    write FOnChange;

    property Align;
    property BorderStyle;
    property Color;
//    property ColCount;
    property Ctl3D;
//    property DefaultColWidth;
//    property DefaultRowHeight;
//    property DefaultDrawing;
    property DragCursor;
//    property DragMode;
    property Enabled;
    property FixedColor;
//    property FixedCols;
//    property RowCount;
//    property FixedRows;
    property Font;
//    property GridLineWidth;
//    property Options;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property ScrollBars;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
//    property VisibleColCount;
//    property VisibleRowCount;
    property OnClick;
//    property OnColumnMoved: TMovedEvent read FOnColumnMoved write FOnColumnMoved;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver_ : TDragOverEvent read FDragOverEvent  write FDragOverEvent;
//    property OnDrawCell: TDrawCellEvent read FOnDrawCell write FOnDrawCell;
//    property OnEndDrag;
    property OnEnter;
    property OnExit;
//    property OnGetEditMask: TGetEditEvent read FOnGetEditMask write FOnGetEditMask;
//    property OnGetEditText: TGetEditEvent read FOnGetEditText write FOnGetEditText;
//    property OnKeyDown;
//    property OnKeyPress;
//    property OnKeyUp;
    property OnMouseMove;
//    property OnMouseUp;
//    property OnRowMoved: TMovedEvent read FOnRowMoved write FOnRowMoved;
//    property OnSelectCell: TSelectCellEvent read FOnSelectCell write FOnSelectCell;
//    property OnSetEditText: TSetEditEvent read FOnSetEditText write FOnSetEditText;
//    property OnStartDrag;
//    property OnTopLeftChanged: TNotifyEvent read FOnTopLeftChanged write FOnTopLeftChanged;
  end;

procedure Register;

implementation

{$IFDEF HLCCAD}
Uses
  ULanguage, Phrase, SystemPlus;
{$ENDIF}

Const
  XPerB = 10;
  XPerL = 3;

Type
  TDiagramViewerDrag = class(TDragObject)
    Shift : TShiftState;
    X     : integer;
    constructor Create(Shift : TShiftState);
    Function GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor; override;
  End;

Procedure SetInformationText(F : boolean; S : string); forward;

constructor TDiagramViewerDrag.Create(Shift : TShiftState);
begin
  inherited Create;
  Self.Shift:=Shift;
end;

Function TDiagramViewerDrag.GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;
Begin
  if Accepted then Result:=crHSplit
    else Result:=crNoDrop;
End;

//////////////////////// TDiagramViewer ////////////////////////////
Constructor TDiagramViewer.Create(AOwner: TComponent);
Var
  O : TGridOptions;
Begin
  Inherited;
  FContacts:=TList.Create;
  tpx:=0.2; tpxL:=tpx*XPerL; tpxB:=tpx*XPerB;
  FCompress:=True; xpt:=0;
  FixedRows:=0;
  FixedCols:=0;
  ColCount:=2;
  RowCount:=0;
  FMaxTime:=1;
  FSystem:=2;
  FRangeTime:=1;
//  DefaultDrawing:=False;
  DefaultRowHeight:=16;

  O:=Options;
  Include(O,goRowMoving);
  Include(O,goColMoving);
  Include(O,goThumbTracking);
  Exclude(O,goRangeSelect);
  Options:=O;

  OnKeyDown:=HandleKeyEvent;

  DragMode:=dmManual; 
End;

Destructor  TDiagramViewer.Destroy;
Begin
  FContacts.Free;
  Inherited;
End;

Procedure   TDiagramViewer.Loaded;
Begin
  OnMouseMove:=HandleMouseMove;
  OnStartDrag:=HandleStartDrag;
  OnDragOver :=HandleDragOver;
  OnMouseDown:=HandleMouseDown;
//  DragMode:=dmAutomatic;

  TabStop:=True;
  RangeTime:=0;
  StartTime:=0;
End;

procedure   TDiagramViewer.HandleKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState);
Var
  P : TGridCoord;
  R : TGridRect;
Begin
  R:=Selection;
  P:=R.TopLeft;
  Case Key of
    vk_Up    : Dec(P.Y);
    vk_Down  : Inc(P.Y);
    vk_Prior : Dec(P.Y,VisibleRowCount);
    VK_NEXT  : Inc(P.Y,VisibleRowCount);
    VK_HOME  : P.Y:=0;
    vk_End   : P.Y:=RowCount;
    else Exit;
  End;
  if P.Y<0 then P.Y:=0;
  if P.Y>=FContacts.Count then P.Y:=FContacts.Count-1;
  if P.Y<>R.Top then
    Begin
      R.TopLeft:=P;
      R.BottomRight:=P;
      Selection:=R;
      if R.Top<TopRow then TopRow:=R.Top
        else
      if R.Top>TopRow+VisibleRowCount then TopRow:=R.Top-VisibleRowCount+1;
    End;
End;

Procedure   TDiagramViewer.WMPaint(var Msg: TWMPaint);
Begin
  DrawPoint;
  Inherited;
  DrawPoint;
End;

Procedure   TDiagramViewer.WMSize(var Message: TWMSize);
Begin
  Inherited;
  ColWidths[1]:=ClientWidth-ColWidths[0]-1;
  if Assigned(TimeRuler) then
    TimeRuler.Width:=ColWidths[1];
  RangeTime:=FRangeTime;
  Repaint;
End;

Procedure   TDiagramViewer.SetHorScroll(P : TLongScrollBar);
Begin
  FHorScroll:=P;
  if Assigned(FHorScroll) then
    Begin
      FHorScroll.OnChange:=HandleHorScroll;
      ChangeHorScroll;
    End;
End;

Procedure   TDiagramViewer.ChangeHorScroll;
Begin
  if Assigned(FHorScroll) then FHorScroll.SetLongParams(FStartTime,0,FMaxTime);
  if Assigned(FTimeRuler) then
    Begin
      FTimeRuler.MaxTime  :=FMaxTime;
      FTimeRuler.StartTime:=FStartTime;
      FTimeRuler.RangeTime:=FRangeTime;
    End;
End;

Procedure   TDiagramViewer.HandleHorScroll(Sender : TObject);
Begin
  StartTime:=FHorScroll.LongPosition;
End;

Procedure   TDiagramViewer.DrawPoint;
Var I : integer;
Begin
  I:=1+ColWidths[0]+TimeToX(FCurrentTime);
  if I<ColWidths[0] then Exit;
  With Canvas do
    Begin
      Pen.Mode:=pmXOR;
      Pen.Color:=clWhite;
      MoveTo(I,ClipRect.Top);
      LineTo(I,ClipRect.Bottom);
      Pen.Mode:=pmCopy;
    End;
End;

Procedure   TDiagramViewer.SetCurrentTime(T : TTime);
Var Old : TTime;
Begin
  DrawPoint;
  if T<FStartTime then T:=FStartTime
    else
  if T>FStartTime+FRangeTime then T:=FStartTime+FRangeTime;
  Old:=FCurrentTime;
  FCurrentTime:=T;
  if Old<>T then HandleOnChange;
  DrawPoint;
End;

Procedure   TDiagramViewer.SetStartTime(T : TTime);
Begin
  FStartTime:=T;
  CurrentTime:=CurrentTime;
  ChangeHorScroll;
  HandleOnChange;
  Repaint;
End;

Procedure   TDiagramViewer.HandleOnChange;
Begin
  if Assigned(FOnChange) then FOnChange(Self);
End;

Procedure   TDiagramViewer.SetRangeTime(T : TTime);
Var TT : TTime;
Begin
  if T<2 then T:=2;
  TT:=1E18;
  if T>TT then T:=TT;
//  if FRangeTime=T then Exit;
  FRangeTime:=T;
  if ColWidths[1]>=FRangeTime then
    Begin
      tpx:=0;
      xpt:=ColWidths[1]/FRangeTime;
      if xpt<0.001 then
        Begin
          xpt:=0.001;
          FRangeTime:=Round(ColWidths[1]/xpt);
        End;
      FCompress:=False;
    End
  else
    Begin
      tpx:=FRangeTime/ColWidths[1];
      FCompress:=True;
    End;
  tpxL:=tpx*XPerL; tpxB:=tpx*XPerB;
  CurrentTime:=CurrentTime;
  ChangeHorScroll;
  Repaint;
End;

Procedure   TDiagramViewer.SetMaxTime(T : TTime);
Begin
  FMaxTime:=T;
  ChangeHorScroll;
  if FStartTime+FRangeTime<FMaxTime then Repaint;
End;

procedure TDiagramViewer.ColumnMoved(FromIndex, ToIndex: Longint);
begin
end;

function TDiagramViewer.GetEditMask(ACol, ARow: Longint): string;
begin
  Result:='';
end;

function TDiagramViewer.GetEditText(ACol, ARow: Longint): string;
begin
  Result:='';
end;

procedure TDiagramViewer.RowMoved(FromIndex, ToIndex: Longint);
begin
  FContacts.Exchange(FromIndex,ToIndex);
  Repaint;
  Update;
end;

Function TDiagramViewer.SelectCell(ACol, ARow: Longint): Boolean;
Begin
  Result:=False;
End;

Procedure TDiagramViewer.SetEditText(ACol, ARow: Longint; const Value: string);
Begin
End;

Function  TDiagramViewer.TimeToX(T : TTime) : integer;
Var
  C : comp;
Begin
  try
  C:=(T-StartTime);
  if C>RangeTime then Result:=Width
    else
      Begin
        if FCompress then
          Begin if tpx=0 then Result:=0 else Result:=Round(C/tpx); End
        else Result:=Round(C*xpt);
      End;
  except
    Result:=1;
  End;
End;

Procedure TDiagramViewer.DrawCell(ACol, ARow: Longint; ARect: TRect;
  AState: TGridDrawState);
Var
  CV : TBaseView;
  Procedure aDrawName;
  Var
    S : string;
    I : integer;
  Begin
    // Draw name
    S:=CV.GetName;
    if gdSelected in aState then Canvas.Brush.Color:=clBlue
      else Canvas.Brush.Color:=clSilver;
    I:=Round(RowHeights[1]*0.8);
    if Canvas.Font.Height<>I then Canvas.Font.Height:=Round(RowHeights[1]*0.8);
    ExtTextOut(Canvas.Handle,ARect.Left+2,ARect.Top+2,ETO_CLIPPED or ETO_OPAQUE,@ARect,PChar(S),Length(S),nil);
    // Draw frame
  End;
  Procedure aDrawValue;
  Var
    y0,y1,ym,Index,J  : integer;
    SBlockTime,LastTime,CurTime  : TTime;
    Value,LastValue,S : string;
    LastX,PosX,LastY,Y: integer;
    C                 : TColor;
    P1,P2,P3,P4,P5,P6 : TPoint;
    FBlock,FOBlock    : boolean;
    tpxC              : comp;

    Procedure DrawBus;
    Var
      R : TRect;
      S : string;
    Begin
      if PosX=LastX then Exit;
      Canvas.Brush.Color:=clYellow;
      Canvas.Brush.Style:=bsSolid;
      if LastTime<=FStartTime then
        Begin P1:=Point(aRect.Left+LastX,y1); P2:=P1; P6:=Point(aRect.Left+LastX,y0); End
      else
        Begin P1:=Point(aRect.Left+LastX,ym); P2:=Point(aRect.Left+LastX+j,y1); P6:=Point(aRect.Left+LastX+j,y0); End;
      if CurTime>FMaxTime then
        Begin
          P3:=Point(aRect.Left+PosX,y1); P4.X:=P3.X; P4.Y:=y0; P5:=Point(aRect.Left+PosX,y0);
          if P2.X>P3.X then
            Begin
              P2.X:=(P1.X+P4.X) div 2;
              P3.X:=P2.X; P5.X:=P2.X;
              if LastTime>FStartTime then P6.X:=P2.X;
            End;
        End
      else
        Begin P3:=Point(aRect.Left+PosX-j,y1); P4:=Point(aRect.Left+PosX,ym); P5:=Point(aRect.Left+PosX-j,y0); End;
      Canvas.Polygon([P1,P2,P3,P4,P5,P6]);
      Canvas.Brush.Style:=bsClear;
      R.Left:=P2.X; R.Top:=P2.Y;
      R.Right:=P5.X; R.Bottom:=P5.Y;
      S:=CV.ValueToOutputValue(LastValue);
      ExtTextOut(Canvas.Handle,R.Left+2,R.Top,ETO_CLIPPED,@R,PChar(S),Length(S),nil);
    End;

    Function aTimeToX(T : TTime) : integer;
    Begin
      Result:=TimeToX(T);
      if Result<0 then Result:=0;
    End;

    Procedure aValueToY(Var DY : integer; Var L : TColor);
    Var C : char;
    Begin
      if Length(Value)>0 then C:=Value[1] else C:=#0;
      Case C of
        '0' : Begin DY:=y0; L:=clBlack;  End;
        '1' : Begin DY:=y1; L:=clBlack;  End;
        'Z' : Begin DY:=ym; L:=clBlue;   End;
        'P' : Begin DY:=ym; L:=clRed;    End;
        else  Begin DY:=ym; L:=clYellow; End;
      End;
    End;
  Begin
    // Линия или шина
    SBlockTime:=0;

    Canvas.Pen.Color:=clWindowText;
    Canvas.Brush.Color:=clWindow;
    Canvas.FillRect(aRect);

    ym:=(aRect.Bottom+aRect.Top) div 2;
    y1:=((ym-aRect.Bottom) div 2)-1;
    y0:=ym-y1; y1:=ym+y1;

    LastX:=0; FBlock:=False; PosX:=0;
    LastTime:=0; CurTime:=StartTime;
    Index:=CV.FindValue(StartTime,Value);
    aValueToY(LastY,C);
    LastValue:=Value;
//    GetValue(Index,CV.Contact,Value,CurTime);

    Canvas.Font.Height:=Round(RowHeights[1]*0.6);
    Canvas.Brush.Color:=clBlack;
    // Init variable
    if CV.IsLine then // For draw line
      Begin
        Canvas.Pen.Color:=C;
        Canvas.MoveTo(aRect.Left+PosX,LastY);
        tpxC:=tpxL;
      End
    else  // For draw bus
      Begin
        Canvas.Pen.Color:=clBlack;
        Canvas.Font.Color:=clBlack;
        J:=Canvas.Font.Height div 2;
        tpxC:=tpxB;
      End;
    Repeat
      // Получить следующее значение
      if Index<0 then CurTime:=MaxTime
        else Index:=CV.GetValue(Index,CurTime,Value);
      // Если вышли за правую границу
      if CurTime-FStartTime>FRangeTime then
        Begin
          if Not FBlock then Index:=-1;
{          Index:=-1;
          if FBlock then LastTime:=CurTime;}
        End;
      // Если сжато
      if FCompress and (tpxC>CurTime-LastTime) and (Index>=0) then
        Begin
          if Not FBlock then SBlockTime:=LastTime;
          FBlock:=True;
        End
      else
        Begin
          FOBlock:=FBlock;
          if FBlock then
            Begin
              LastX:=aTimeToX(LastTime);
              Canvas.Brush.Color:=clBlack;
              Canvas.FillRect(Rect(aRect.Left+aTimeToX(SBlockTime),Y1,aRect.Left+LastX,Y0));
              if CV.IsLine then
                Begin
                  S:=Value;
                  Value:=LastValue;
                  aValueToY(LastY,C);
                  Canvas.Pen.Color:=C;
                  Canvas.MoveTo(aRect.Left+LastX,LastY);
                  Value:=S;
                End;
              FBlock:=False;
//              if Index<0 then Continue;
            End;
          PosX:=aTimeToX(CurTime);
          if CV.IsLine then
            Begin
              aValueToY(Y,C);
              Canvas.LineTo(aRect.Left+PosX,LastY);
              Canvas.Pen.Color:=C;
              Canvas.LineTo(aRect.Left+PosX,Y);
              if Index<0 then Canvas.LineTo(aRect.Left+aTimeTox(FMaxTime),Y);
              LastY:=Y;
            End
          else
            Begin
              if (Index>=0) or Not FOBlock then DrawBus;
              if Index<0 then
                Begin
                  LastTime:=CurTime;
                  CurTime:=FMaxTime+1;
                  LastValue:=Value; LastX:=PosX; PosX:=aTimeToX(FMaxTime);
                  DrawBus;
                End;
            End;
          LastX:=PosX;
        End;
      LastValue:=Value;
      LastTime:=CurTime;
    Until CurTime>=MaxTime;
  End;
Begin
  if Not Assigned(FContacts) then Canvas.FillRect(aRect)
    else
  if FContacts.Count=0 then Canvas.FillRect(aRect)
    else
      Begin
        CV:=TBaseView(FContacts[aRow]);
        if aCol=0 then aDrawName
          else aDrawValue;
      End;
End;

Procedure TDiagramViewer.TopLeftChanged;
Begin
  inherited TopLeftChanged;
End;

Function  TDiagramViewer.GetCellHeight : integer;
Begin
  Result:=DefaultRowHeight;
End;

Procedure TDiagramViewer.SetCellHeight(I : integer);
Var J : integer;
Begin
  DefaultRowHeight:=I;
  For J:=0 to RowCount-1 do RowHeights[J]:=I;
  Repaint;
End;

Procedure   TDiagramViewer.MouseToCell(X, Y: Integer; var ACol, ARow: Longint);
var
  Coord: TGridCoord;
begin
  Coord := MouseCoord(X, Y);
  ACol := Coord.X;
  ARow := Coord.Y;
end;

Procedure TDiagramViewer.AddContact(C : TBaseView);
Begin
  FContacts.Add(C);
  Redraw;
End;

Procedure TDiagramViewer.AddContacts(L : TList);
Var I : integer;
Begin
  For I:=0 to L.Count-1 do
    FContacts.Add(L[I]);
  Redraw;
End;

Procedure TDiagramViewer.Redraw;
Begin
  if FLock<>0 then Exit;
  RowCount:=FContacts.Count;
  Repaint;
End;

Procedure TDiagramViewer.Lock;
Begin
  Inc(FLock);
End;

Procedure TDiagramViewer.Unlock;
Begin
  Dec(FLock);
  if FLock=0 then Redraw;
End;

Procedure TDiagramViewer.Clear;
Begin
  FContacts.Clear;
  RowCount:=0;
End;

Function  TDiagramViewer.GetSelected : TBaseView;
Var I : integer;
Begin
  I:=Selection.Top;
  if (I>=0) and (I<FContacts.Count) then Result:=TBaseView(FContacts.Items[I])
    else Result:=nil;
End;

Procedure SetInformationText(F : boolean; S : string);
Const
  SSS : string = #13#10;
  Space : string = '';
Begin
  try
    if Not FileExists('D:\1.inf') then
      TFileStream.Create('D:\1.inf',fmCreate).Free;
    if F then Space:=Space+' ';
    S:=Space+S;
    if Not F then Begin S:=S+' end'; Delete(Space,1,1); End;
    With TFileStream.Create('D:\1.inf',fmOpenReadWrite) do
      try
        Position:=Size;
        Write(SSS[1],2);
        Write(S[1],Length(S));
      finally
        Free;
      End;
  except
  End;
End;

Procedure TDiagramViewer.ShortLeft;
Var
  T,NewT : TTime;
  S      : string;
  I,J    : integer;
  V      : TBaseView;
Begin
  if FStartTime=0 then Exit;
  NewT:=0;
  For I:=0 to FContacts.Count-1 do
    Begin
      V:=FContacts.List[I];
      J:=V.FindValue(FStartTime-1,S);
      if J<0 then Continue;
      V.GetValue(J,T,S);
      if (T<FStartTime) and (T>NewT) then NewT:=T;
    End;
  if NewT<FStartTime then StartTime:=NewT;
End;

Procedure TDiagramViewer.ShortRight;
Var
  T,NewT : TTime;
  S      : string;
  I,J    : integer;
  V      : TBaseView;
Begin
  NewT:=FMaxTime;
  For I:=0 to FContacts.Count-1 do
    Begin
      V:=FContacts.List[I];
      J:=V.FindValue(FStartTime,S);
      if J<0 then Continue;
      J:=V.GetValue(J,T,S);
      if J<0 then Continue;
      if T<=FStartTime then V.GetValue(J,T,S);
      if (T>FStartTime) and (T<NewT) then NewT:=T;
    End;
  if NewT>FStartTime then StartTime:=NewT;
End;

Procedure   TDiagramViewer.HandleMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var aCol,aRow : integer;
Begin
  SetFocus;
  MX:=X; MY:=Y;
  MouseToCell(X,Y,aCol,aRow);
  Selection:=TGridRect(Rect(0,aRow,0,aRow));
//  if Button<>mbLeft then Exit;
  FShiftState:=Shift;
  if aCol=0 then  //MouseDown(Button,Shift,X,Y)
    else
  if Button=mbLeft then BeginDrag(True);
End;

Procedure   TDiagramViewer.HandleMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
Var
  C : TGridCoord;
Begin
  //InformationText:='MouseMove';
  MX:=X; MY:=Y;
  C:=MouseCoord(X,Y);
  if C.X<>1 then Exit;
  X:=X-ColWidths[0]-1;
  if FCompress then CurrentTime:=X*tpx+FStartTime
    else CurrentTime:=X/xpt+FStartTime;
  HandleOnChange;
  //InformationText:='MouseMove End';
End;

Procedure   TDiagramViewer.HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
Var
  aCol,aRow : integer;
Begin
  SetFocus;
  MouseToCell(MX,MY,aCol,aRow);
  Selection:=TGridRect(Rect(0,aRow,0,aRow));
  if aCol=1 then
    Begin
//      Selection:=TGridRect(Rect(aCol,1,aCol,1));
      DragObject:=TDiagramViewerDrag.Create(FShiftState);
      TDiagramViewerDrag(DragObject).X:=MX;
      ORange:=FRangeTime;
      OMX:=MX-ColWidths[0]-1;
      if OMX<1 then OMX:=1;
    End else Abort;
End;

Procedure   TDiagramViewer.HandleDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
Var
  C,CC : comp;
  CCC : comp;
  E : Extended;
  DVD : TDiagramViewerDrag absolute Source;
Begin
  Accept:=False;
  if not (Source is TDiagramViewerDrag) then
    begin
      if Assigned(FDragOverEvent) then FDragOverEvent(Sender,Source,X,Y,State,Accept);
      Exit;
    end;
  if ssShift in DVD.Shift then
    begin
      C:=(X-ColWidths[0]-1);
      if C<1 then Exit;
      CC:=OMX;
      CCC:=C;
      E:=(ORange*CC)/CCC;
      if E>1e18 then E:=1e18;
      if State=dsDragMove then RangeTime:=Round(E);
    end
  else
    begin
      if X<ColWidths[0] then exit;
      if DVD.X=X then exit;
      if FCompress then C:=StartTime+tpx*(DVD.X-X)
        else C:=StartTime+xpt*(DVD.X-X);
      if C<0 then
        C:=0;
      StartTime:=C;
      DVD.X:=X;
    end;
  Accept:=True;
End;

procedure Register;
begin
  RegisterComponents('HLCCAD',[TDiagramViewer]);
end;

end.
