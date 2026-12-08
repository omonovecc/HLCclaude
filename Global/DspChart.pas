//*L*
//  Purpose: THChart - компонент просмотра временных графиков
//  Base   : TChart
//  Fields :
//     StartTime   - с какого времени
//     CurrentTime - текущее время (позиция вертикального указателя)
//     MaxTime     - предел времени
//     RangeTime   - размер отображаемого времени
//
//     HorScroll   - полоса скролинга по горизонтали (TLongScrollBar)
//     VerScroll   - полоса скролинга по вертикали   (TLongScrollBar)
//
//     OnFindValue - найти значение по времени
//     OnGetValue  - получить значение и время по индексу
//     OnChange    - сообщить об изменении индикатора (CurrentTime)
//     AddContact  - добавить контакт
//     AddContactSilence - добавить контакт, но не выводить
//     SilenceDone - обновить сонтакты
//     [Axis].Calc[XY]PosPoint( int )    - получить значение сигнала по пикселу
//     [Axis].Calc[XY]PosValue( double ) - получить значение пиксела сигналу
//  RCS:
//      $Source    : DSPChart.pas
//      $Revision  : 1.0
//      $Date      : 20/8/1999 - 6/2/2000 19:30 $
//      $Copyright : Nalegach Vyacheslav (Gomel State University)
//*L*
{$A+,B-,C+,D+,E-,F-,G+,H+,I+,J-,K-,L+,M-,N+,O-,P+,Q+,R+,S-,T-,U-,V+,W-,X+,Y+,Z1}

unit DspChart;
interface
Uses
  // Debuger window (Enable Only in debug version)
  {$IFDEF inDebug}  dbugintf, {$ENDIF}
  Forms, Messages, Windows, Classes, Grids, SysUtils, Graphics, Controls,
  {DsgnIntf,} StdCtrls, LongScrollBar, Menus, EditDelay,
  SystemPlus, Chart, TeEngine, TeeProcs, Series, UValueView;

const
  Dx_const     = 20000000;             // Max число значений сигнала, соотв. пикселю
  MinRangeValue= 3;              // Минимальный видимый промежуток
  ChartMinX    = 50;             // Минимальные размеры
  ChartMinY    = 60;             //                     компонента HChart
  Infinum      = 1E16;           // ОЧЕНЬ большое число - Max порядок comp'a
  // Cursors for different purpose
  dcDragXYCursor = crCross;      // Курсор при зуммировании сигнала
  dcDragXCursor  = crHSplit;     // Курсор для изменения FCountX
  dcDragYCursor  = crVSplit;     // Курсор для изменения FCountY
  dcScrollCursor = crHandPoint;
  
var                              // Курсор для перетаскивания контакта
  dcDragContact  : TCursor = crHandPoint;

type
  TTime      = comp;
  TDouble    = comp; //Extended;
  TDSPPoint  = record X, Y : integer; end;
  TCompPoint = record X : TTime; Y : TDouble; isValid : integer; end;

Type
  TLineMode = ( lmSimpleLine, lmStairs, lmFreq, lmApprox );
  TErrorMode= ( emOne, emZero, emRandom );
  TDragType = ( dtNoneDrag, dtDragX, dtDragY, dtDragChart,
                dtDragLegendItem, dtExernalDrag );

  TOnFindValue = Function (Sender : TObject; T : TTime; Contact : pointer;
                           Var Value : string) : integer of object;
  TOnGetValue  = Function (Sender : TObject; Index : integer; Contact : pointer;
                           Var T : TTime; Var Value : string) : integer of object;
  // Класс - внутрений перетаскиваемый объект (полосы скролинга, зумирование)
  TDSPInternalDragData = class(TDragObject)
    Function    GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor; override;
  End;

  TWorkLineSeries = Class(TFastLineSeries)
  protected
    oldAB      : record
                   A0, A, B, C : TDSPPoint;  // Предыдущие точки
                   SC, SB, SA  : boolean;    // is Solid Line
                 end;
    MZero, OldX, OldY : integer;
    LineMode   : TLineMode;
    procedure DrawValue(ValueIndex:Longint); override;
    procedure DrawXY( isFirst : boolean; isSolid : boolean;
                      AX, AY  : longint );
  end;

  THChart = class(TChart)
  private
    // Private declarations 
    FCurrentTime ,             // Текущий указатель
    FStartTime   ,             // С какого
    FRangeTime   ,             // Сколько
    FMaxTime     : TTime;      // Максимальное время

    FCV, FSV     ,             // Аналоги FCT, FST, FRT, FMT
    FRV, FMV     : TDouble;    // для оси ординат (OY)

    FAutoZoomY   : boolean;    // Флаг автомасштабирования по вертикали

    FCountX      ,             // Количество делений по гориготнали
    FCountY      : integer;    //   и по вертикали

    FInErrorMode : TErrorMode; // Коррекция входных ошибок(p,m,u) на шине
    FCurrentChart: integer;    // Текущий выделенный график

    MX, MY, MZero: integer;    // Позиция курсора при MouseDown

    OldStartValue: TDouble;    // Предыдущее значение при скролировании 
    ORangeX      : TTime ;     // RangeX и
    OMaxY, OMinY : TDouble;    //          MaxY и MinY при MouseDown

    FContacts    : TList;      // Список контактов
    FSystem      : integer;    // Система счисления

    FHorScroll   : TLongScrollBar;
    FVerScroll   : TLongScrollBar;

    FOnFindValue : TOnFindValue;      // Внешнее обработчики событий:
    FOnGetValue  : TOnGetValue ;      //         onFindValue, onGetValue
    FOnChange    : TNotifyEvent;      // Внешнее обработчик события OnChange

    // Drag&Drop Events
    FDragOverEvent : TDragOverEvent;  // Внешнее обработчик события OnDragOver
    FStartDragEvent: TStartDragEvent; // Внешнее обработчик события OnStartDrag
    FOnEndDrag     : TEndDragEvent;   // Внешнее обработчик события OnEndDrag

    Ser            : TWorkLineSeries; // Серия для отображения точек
    FStrRem        : integer;         // Параметр Rem определяет порядок времени

    Procedure   WMPaint(var     Msg: TWMPaint);  message WM_PAINT;
    Procedure   WMSize (var Message: TWMSize );  message WM_SIZE;
    
    procedure   DrawLabels     ( Hor, Ver     : boolean ); // Метки на осях
    procedure   DrawCurrentTime( DrawX, DrawY : boolean ); // Крест на CurX,CurY
    Procedure   ReDrawChart_pixels;   // Собственно отрисовка графиков

    // Установка параметров на времменой оси
    Procedure   SetCurrentTime(T : TTime); Procedure SetStartTime(T : TTime);
    Procedure   SetRangeTime  (T : TTime); Procedure SetMaxTime  (T : TTime);

    // Установка параметров на оси значений
    Procedure   SetCurrentValue(Y : TDouble); Procedure SetRangeValue(Y : TDouble);
    Procedure   SetStartValue  (Y : TDouble); Procedure SetMaxValue  (Y : TDouble);

    // Устанавливает/Снимает автоматическое зуммирование
    Procedure   SetAutoZoomY  (Fl: boolean);
    // Установка количества делений на осях с автонастройкой под размер
    Procedure   SetCountX     (T : integer); Procedure SetCountY (T : integer);

    // Устанавливает параметр замены ошибок (U,P,Z) и систему счисления
    procedure   SetInErrorMode(xMode : TErrorMode );
    procedure   SetSystem     ( Sys  : integer    );
    // Возвращает текущее количество сигналов (контактов)
    Function    GetCount : integer;

    // Обработчики событий OnEnter, OnReDraw, OnScroll, MouseXXXX, ....
    procedure   HandleOnEnter (Sender: TObject);
    procedure   HandleOnReDraw(Sender: TObject);
    procedure   HandleOnScroll(Sender: TObject);
    procedure   HandleMouseMove( Sender : TObject;
                                 Shift  : TShiftState;
                                 X, Y   : Integer    );
    procedure   HandleMouseUp  ( Sender : TObject;
                                 Button : TMouseButton;
                                 Shift  : TShiftState;
                                 X, Y   : Integer    );
    procedure   HandleOnClickSeries(Sender    : TCustomChart;
                                    Series    : TChartSeries;
                                    ValueIndex: Integer;
                                    Button    : TMouseButton;
                                    Shift     : TShiftState;
                                    X, Y      : Integer);
    // Обработка сообщения на нажатие клавиши мыши над легендой
    procedure   HandleClickLegend  (Sender    : TCustomChart;
                                    Button    : TMouseButton;
                                    Shift     : TShiftState;
                                    X, Y      : Integer );
    // Вызывает внешний обработчик OnChange (если есть)                                
    Procedure   HandleOnChange;

    // Обработка сообщений скролирования графика и полос прокрутки
    procedure   HandleAllowScroll(Sender: TChartAxis;
                var AMin, AMax: Double; var AllowScroll: Boolean);
    Procedure   HandleHorScroll(Sender : TObject);
    Procedure   HandleVerScroll(Sender : TObject);
    Procedure   HandleMouseDown(Sender : TObject;
                                Button : TMouseButton;
                                Shift  : TShiftState;
                                X, Y   : Integer);
    Procedure   HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
    Procedure   HandleDragOver (Sender, Source: TObject;
                                 X, Y         : Integer;
                                 State        : TDragState;
                                 var Accept   : Boolean);
    procedure   HandleEndDrag ( Sender, Source: TObject;
                                X, Y          : Integer);
  protected
    // Protected declarations
    Procedure ChangeHorScroll;  Procedure ChangeVerScroll;

    procedure SetActiveChart( Curr : integer );
  public
    // Public declarations 
    isRePaint      ,           // Флаг = можно ли перерисовать оси (Repaint)
    isCanReDraw    : boolean;  // Флаг = можно ли все полностью перерисовывать
    isUpdateSeries : boolean;  // Флаг = Изменились ли контакты или их число 

    Constructor Create(AOwner: TComponent); override;
    Destructor  Destroy; override;

    Procedure SetHorScroll(P : TLongScrollBar);
    Procedure SetVerScroll(P : TLongScrollBar);

    Function  GetContacts(Index : integer) : TBaseView; 
    Procedure SetContacts(L : TList);

    function  MyIntToSBinStr( X, Dim : integer ) : String;
    function  MySBinStrToInt( St : String ) : integer;

    Function  MyDelayToStr( T : TTime   ) : String;
    Function  MyValueToStr( T : TDouble ) : String;

    property  CountContacts  : integer read GetCount;
    property  Contacts[Index : integer] : TBaseView read GetContacts;

    property  StrRem       : integer   read FStrRem write FStrRem;

    property PopupMenu;
    property System        : integer   read FSystem    write SetSystem;
    property AutoZoomY     : boolean   read FAutoZoomY write SetAutoZoomY;
    property InErrorMode   : TErrorMode read FInErrorMode write SetInErrorMode;

    property CurrentTime   : TTime read FCurrentTime write SetCurrentTime;
    property RangeTime     : TTime read FRangeTime   write SetRangeTime;
    property StartTime     : TTime read FStartTime   write SetStartTime;
    property MaxTime       : TTime read FMaxTime     write SetMaxTime;

    property CountX        : integer read FCountX    write SetCountX;
    property CountY        : integer read FCountY    write SetCountY;

    property CurrentValue  : TDouble read FCV write SetCurrentValue;
    property RangeValue    : TDouble read FRV write SetRangeValue;
    property StartValue    : TDouble read FSV write SetStartValue;
    property MaxValue      : TDouble read FMV write SetMaxValue;

    property ContactsList  : TList   read FContacts     write SetContacts;
    property ActiveContact : integer read FCurrentChart write SetActiveChart;
    Procedure   ReDrawChart;
    Procedure   SilenceDone;
// =========================================================================
    Function    HFindValue(       T : TTime;
                            Contact : pointer;
                          Var Value : string) : integer; Virtual;
    Function    HGetValue (   Index : integer;
                            Contact : pointer;
                          Var Value : string;
                          Var  Time : TTime  ) : integer; Virtual;
// =========================================================================
    Procedure   ShortLeft;  Procedure   ShortRight;
  published
    property Align;
    property BorderStyle;
    property Color;
    property Ctl3D;
    property DragCursor;
    property Enabled;
    property Font;
    property HorScroll  : TLongScrollBar read FHorScroll write SetHorScroll;
    property VerScroll  : TLongScrollBar read FVerScroll write SetVerScroll;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;

    property OnFindValue : TOnFindValue read FOnFindValue write FOnFindValue;
    property OnGetValue  : TOnGetValue  read FOnGetValue  write FOnGetValue;
    property OnChange    : TNotifyEvent read FOnChange    write FOnChange;

    property OnAfterDraw;
    property OnDragDrop;
    property OnDragOver_ : TDragOverEvent  read FDragOverEvent  write FDragOverEvent;
    property OnEndDrag   : TEndDragEvent   read FOnEndDrag      write FOnEndDrag;
    property OnStartDrag_: TStartDragEvent read FStartDragEvent write FStartDragEvent; 
    property OnClick;
    property OnZoom;
    property onMouseMove;
    property onMouseDown;
    property OnDblClick;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
  end;
  
procedure Register;

function  IntToSBinStr( X, Dim : integer ) : String;
function  SBinStrToInt( St     : String  ) : integer;

procedure MSBox( St : String );

var
  isValidCurPoint  : boolean = true;// Флаг корректности (без U,P,Z) тек. точки
  isValidPredPoint : boolean = true;// Определяет инвалидность пред. точек

  FDragType        : TDragType;     // Режим Drag&Drop (DragX,DraY,DragChart)
  FErrorFlag       : TErrorMode;
  FCountError      : integer = 0;   // Тестовый счетчик инвалидности тек. точки
  
implementation

function IntToSBinStr( X, Dim : integer ) : String;
begin
  result := IntToBinStr( Abs(X), Dim );
  if X < 0 then result[1] := '1';
end;

function SBinStrToInt( St : String ) : integer;
var
  Ch   : Char;
  i, N : integer;

function MakeRndChar : char;
var x : integer;
begin
  x := Round(Random(100));
  if X>50 then X := 1 else X:=0;
  result := chr( x+Ord('0') );
end;

Begin
(*// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  //       Remove after testing
  // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  N := Length(St);  inc(FCountError);
  if FCountError>=50 then  // Make every 10th Error
  begin
    St[Round(Random(N-1))+1]:='U';
    FCountError := 0;
  end;
  // !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
*)
  isValidCurPoint := true;      // Вначале текущая точка корректна
  repeat
    i := Pos('U',St);
    if i=0
      then i := Pos('P',St) else
      if i=0
        then i := Pos('Z',St);
    if i=0 then break;

    isValidCurPoint := false;    // Установить флаг инвалидности тек. точки
    isValidPredPoint:= false;    // Определяет инвалидность пред. точек

    if FErrorFlag = emZero
      then St[i] := '0' else
      if FErrorFlag = emOne
        then St[i] := '1'
        else St[i] := MakeRndChar;
  until false;

  Ch := St[1];
  if (Length(ST)<>1) then St[1] := '0';
  N := Length( St );
  for i:=1 to N do
    if not (St[i] in ['0','1']) then
    begin
      St := '0'; MSBox( 'Error: SBinStrToInt()' );
    end;
  result := BinStrToInt( St );
  if (Ch='1') and (Length(St)<>1) then Result := -result;
end;

function THChart.MyIntToSBinStr( X, Dim : integer ) : String;
begin
  result := IntToSBinStr( X, Dim );
end;

function THChart.MySBinStrToInt( St : String ) : integer;
Begin
  FErrorFlag := FInErrorMode;
  result := SBinStrToInt( St );
end;

procedure MSBox( St : String );
begin MessageBox( Application.Handle, PChar(St), '', 0 ); end;

//////////////  TDSPInternalDragData /////////////
Function TDSPInternalDragData.GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;
Begin
  if not Accepted
    then begin Result:=crNoDrop; exit; end;
  if FDragType=dtDragX
    then Result:=dcDragXCursor else
    if FDragType=dtDragY
       then Result:=dcDragYCursor else Result:=dcDragXYCursor;
End;

//////////////////////// THLCCADChart (THChart) ////////////////////////////
Constructor THChart.Create(AOwner: TComponent);
Begin
  Inherited;
//  Screen.Cursors[ScrollCursor] := LoadCursor(HInstance, 'SCROLL_CURSOR');
//  BevelInner := bvNone; BevelOuter  := bvNone;
  BevelWidth       := 1;
  BorderWidth      := 0;   BorderStyle:=bsNone;
  ChartRect.Right  := 100; ChartRect.Bottom := 50;
  DecimalSeparator := '.'; RemoveAllSeries;

  isCanReDraw := true; isRepaint := true;
  FAutoZoomY  := true; FInErrorMode := emZero;  FSystem := 10;

  // General TChart parameters
  Title.Visible  := false;
  Legend.Inverted:= true;  Legend.LegendStyle := lsSeries;
  AllowZoom      := false; View3D          := false;
  Legend.Visible := false; BufferedDisplay := true;
  AllowPanning   := pmBoth; // Scroll in Horizontal and Vertical by the right button

  // Setting Up Axis parameters 
  BottomAxis.Axis.Visible:= false; LeftAxis.Axis.Visible := false;
  TopAxis.Visible        := false; RightAxis.Visible     := false;

  BottomAxis.Labels    := false; LeftAxis.Labels     := false;
  BottomAxis.Automatic := false; LeftAxis.Automatic  := false;
  LeftAxis.Increment   := 1;     BottomAxis.Increment:= 1;

  BottomAxis.LabelStyle:= talMark; LeftAxis.LabelStyle:= talValue; 
  MarginBottom         := 5;

  FMV := 1000; FMaxTime     := 1000000;
  FSV := -10;  FStartTime   := 0;
  FCV := 0;    FCurrentTime := 0;
  FRV := 20;   FRangeTime   := 100;
  FStrRem   := 0;

  FCountX   := 5; FCountY := 5; DragCursor := dcDragXYCursor;
  FContacts := TList.Create; FContacts.Count := 0;

  TeeScrollMouseButton := mbLeft;
  TeeScrollKeyShift    := {[];} [ssShift]; //TShiftState(1);
  OnMouseMove  := HandleMouseMove; OnMouseUp    := HandleMouseUp;

  OnStartDrag := HandleStartDrag; OnDragOver := HandleDragOver;
  OnMouseDown := HandleMouseDown; OnEndDrag  := HandleEndDrag;
  DragMode    := dmManual;

  OnClickLegend:= HandleClickLegend;
  onClickSeries:= HandleOnClickSeries; onClickSeries:= nil;
  onEnter      := HandleOnEnter;       OnAfterDraw  := HandleOnReDraw;
  OnAllowScroll:= HandleAllowScroll;   OnScroll     := HandleOnScroll;

  Canvas.Font.Name:='Times New Roman';
End;

Destructor  THChart.Destroy;
Begin
  FContacts.Free;
  Inherited;
End;

Function THChart.MyDelayToStr( T : TTime   ) : String;
begin result := DelayToRemStr( T, FStrRem ); end;

Function THChart.MyValueToStr( T : TDouble ) : String;
begin
  if FSystem=10 then
    begin result := FloatToStr(T); exit; end;
  result := SignedDecToBin( FloatToStr(T), 10 );
  result := SystemExchange( result, 2, FSystem );
end;

procedure THChart.DrawLabels( Hor, Ver : boolean );
const ColorText = clBlack;
Var
  R          : TRect;
  NewMar,
  ClH , i,
  TxtY, TxtX : integer;
  FCompress  : boolean;
  FV, dt, T,
  sx, dx,zx ,//: TDouble;
  lt, TT     : Comp   ;
  St         : string;

  Procedure aDrawTime(T : TTime);
  var X : integer;
  Begin
    X := BottomAxis.CalcPosValue( T );
    // Draw tick
    if (X<ChartRect.Left) or (X>ChartRect.right) then exit;
    Canvas.Pen.Color:=ClGray; Canvas.Pen.Style:=psDot;
    // Draw Vertical psDot Line
    if (X<>R.Right) and (X<>R.left-1) then
    begin Canvas.MoveTo(X,R.Top); Canvas.LineTo(X,R.Top+CLH+2); end;

    // Draw text
    Canvas.Pen.Color:=ColorText; Canvas.Brush.Color := Color;
    St:=MyDelayToStr(T); Canvas.Pen.Style:=psSolid;
    with canvas do
    if (X<>R.left-1)
      then TextOut(X-(Canvas.TextWidth(St) div 2),TxtY,St)
      else TextOut(X,TxtY,St)
  End;

  Procedure aDrawValue(T : TDouble);
  var Y : integer;
  Begin
    Y := LeftAxis.CalcYPosValue( T );
    // Draw tick
    if (Y<ChartRect.Top) or (Y>ChartRect.Bottom) then exit;
    Canvas.Pen.Color:=ClGray; Canvas.Pen.Style:=psDot;
    with ChartRect do
    if (Y<>Top) and (Y<>Bottom) then
    begin Canvas.MoveTo(R.Left,Y); Canvas.LineTo(R.Right,Y); end;

    {$ifdef Demo_DSP} exit; {$endif}
    // Draw text
    with canvas.Pen do
    begin Color:=clBlack; Width := 1; Style:=psSolid;end;

    St:=MyValueToStr(T);
    Canvas.TextOut(R.Left-Canvas.TextWidth(St)-5,
                   Y-(Canvas.TextHeight(St) div 2),St)
  End;

Begin
  with Canvas do
  begin
    Brush.Color:=Color; //clWhite; 
    Brush.Style:=bsSolid; //bsClear;
    Pen.Color:=ColorText; Pen.Mode:=pmMask;  //pmCopy;
    Pen.Style:=psSolid; Pen.Width:=1;

    if TextWidth(MyValueToStr(FSV)) >
       TextWidth(MyValueToStr(FSV+FRV))
       then dx := FSV else dx := FSV+FRV;
    TxtX:=TextWidth(MyValueToStr(dx))+5;
  end;

  // Set Up Enough Left Margin for Left Axis values
  if Round(TxtX / ClientWidth *100) > 5
    then NewMar := Round(TxtX / ClientWidth *100)
    else NewMar := 5;

  if MarginLeft <> NewMar then
    begin MarginLeft := NewMar; RePaint; exit; end;

  NewMar := Round(Canvas.TextHeight('0')/ClientHeight *100);
  if NewMar<5 then Newmar := 5;

  if MarginBottom <> NewMar then
    begin MarginBottom := NewMar; RePaint; exit; end;
  
  with ChartRect do
  begin //   Left , Top, Right, Bottom
    R:=Rect(Left+1, Top+1,Right,Bottom+Canvas.TextHeight('0')+2);
    ClH := Bottom-Top; 
  end;
  TxtY:=R.Bottom-Canvas.TextHeight('0');

  isRepaint := false;
  SetCountX( FCountX ); SetCountY( FCountY );
  isRepaint := true;

  // Отрисовка значений и пунктирных линий для оси времени
(*
  if CLW=0 then CLW := 10;  // !!!!!
  FCompress:=(ClW<FRangeTime);  dx:=ClW/FCountX;
  TT:=0; dt:=1;
  if FCompress
    then TT:=FRangeTime/ClW else dt:=ClW/FRangeTime;
  lt:=-1;  sx:=-dx;
  While SX<CLW-R.Left do
  Begin
    sx:=sx+dx;
    if FCompress
      then lt:=sx*TT else
      Begin
        T:=sx/dt;
        if T<=lt
          then lt:=lt+1 else lt:=T;
        Sx:=lt*dt;
      End;
    aDrawTime(CompToInt(sx),FStartTime+lt);
  End;
*)
  // Отрисовка значений и пунктирных линий для оси времени
  dx := FRangeTime / FCountX; i:=0;
  repeat
    lt := FStartTime+i*dx;
    if lt>FStartTime+FRangeTime then break;
    aDrawTime(lt);
    inc(i);
  until false;  

  // Отрисовка значений и пунктирных линий по горизонтали (для оси OY)
  if CLH=0 then CLH := 10;  // !!!!!

  FCompress:=(ClH<FRV);  dx:=ClH/FCountY;
  TT:=0; dt:=1;
  if FCompress
    then TT:=FRV/ClH else dt:=ClH/FRV;

  // Если нуль виден, то его обязательно отрисовываем
  zx := LeftAxis.CalcYPosValue( 0 ); 
  with ChartRect do
  if (Zx<Top) or (Zx>Bottom)
    then FV := LeftAxis.Maximum else FV := 0; 
  lt:=-1;  sx:=-dx;
  While SX<CLH{-R.Top} do
  Begin
    sx:=sx+dx;
    if FCompress
      then lt:=sx*TT else
      Begin
        T:=sx/dt;
        if T<=lt
          then lt:=lt+1 else lt:=T;
        Sx:=lt*dt;
      End;
    aDrawValue( FV-lt ); aDrawValue( FV+lt );
  End;
End;

Procedure THChart.WMPaint(var Msg: TWMPaint);
Begin
  if not isRepaint then exit;
  Inherited;
  DrawCurrentTime( true, true );
End;

Procedure THChart.WMSize(var Message: TWMSize);
Begin
  Inherited;
  if Width  < ChartMinX then Width  := ChartMinX;
  if Height < ChartMinY
    then Height := ChartMinY else RePaint;
End;

Procedure THChart.SetHorScroll(P : TLongScrollBar);
Begin
  FHorScroll:=P;
  if Assigned(FHorScroll) then
    Begin FHorScroll.OnChange:=HandleHorScroll; ChangeHorScroll; End;
End;

Procedure THChart.SetVerScroll(P : TLongScrollBar);
Begin
  FVerScroll:=P;
  if Assigned(FVerScroll) then
    Begin FVerScroll.OnChange:=HandleVerScroll; ChangeVerScroll; End;
End;

Procedure THChart.ChangeHorScroll;
Begin
  if Assigned(FHorScroll)
    then FHorScroll.SetLongParams(FStartTime, 0, FMaxTime-2);
End;

Procedure  THChart.ChangeVerScroll;
Begin
  if Assigned(FVerScroll)
    then FVerScroll.SetLongParams(FSV, -FMV, FMV);
End;

Procedure  THChart.HandleHorScroll(Sender : TObject);
Begin StartTime:=FHorScroll.LongPosition; end;

Procedure  THChart.HandleVerScroll(Sender : TObject);
Begin StartValue := FVerScroll.LongPosition; end;

procedure THChart.SetCurrentValue(Y : TDouble);
Var Old : TDouble;
Begin
  DrawCurrentTime( false, true );
  if Y<FSV
    then FSV:=Y else
    if Y>FSV+FRV then Y:=FSV+FRV;
  Old := FCV; FCV := Y;
  if Old<>Y then HandleOnChange;
  DrawCurrentTime( false, true );
end;

procedure THChart.SetStartValue(Y : TDouble);
begin
  if FSV = Y then exit;
  if Y >= FMV then Y := FMV;
  FSV:=Y;
  with LeftAxis do InternalSetMinimum( FSV ); 
  LeftAxis.AdjustMaxMin;

  CalcAxisRect; HandleOnChange;
  ChangeVerScroll; SetCurrentValue( FCV );
  if isCanReDraw then RePaint;
end;

procedure THChart.SetMaxValue(Y : TDouble);
begin
  if FMV=Y then Exit;  FMV:=Y;
  if FSV > FMV then FSV := FMV-MinRangeValue;

  CalcAxisRect; HandleOnChange;
  ChangeVerScroll; SetCurrentValue( FCV );
  if isCanReDraw then RePaint;
end;

procedure THChart.SetRangeValue(Y : TDouble);
Begin
  if AutoZoomY then exit;
  if Y<MinRangeValue then Y := MinRangeValue;
//  if Y>MaxLongInt then Y:=MaxLongInt;
  if FRV=Y then Exit; FRV:=Y;

  with LeftAxis do
  begin Maximum := FSV + FRV; Minimum := FSV;  end;
  LeftAxis.AdjustMaxMin;
  CalcAxisRect; HandleOnChange;
  ChangeVerScroll; SetCurrentValue( FCV );
  if isCanReDraw then RePaint;
End;

Procedure THChart.SetCurrentTime(T : TTime);
Var Old : TTime;
Begin
  DrawCurrentTime( true, false );
  if T<FStartTime
    then T:=FStartTime else
    if T>FStartTime+FRangeTime then T:=FStartTime+FRangeTime;
  Old:=FCurrentTime;
  FCurrentTime:=T;
  if Old<>T then HandleOnChange;
  DrawCurrentTime( true, false );
End;

Procedure  THChart.SetStartTime(T : TTime);
Begin
  if FStartTime = T then exit;
//  if (T+1) >= FMaxTime then T := FmaxTime-2;
  if T >= FMaxTime then T := FmaxTime;
  FStartTime:=T;
  ChangeHorScroll; ReDrawChart;
  SetCurrentTime( FCurrentTime );
End;

Procedure THChart.SetRangeTime(T : TTime);
Begin
  if T<2 then T:=2;
  if T>1E17 then T:=1E17+1;
  if FRangeTime=T then Exit;
  FRangeTime:=T;
//  BottomAxis.Maximum := BottomAxis.Minimum + T;

  ChangeHorScroll; ReDrawChart;
  SetCurrentTime( FCurrentTime );
End;

Procedure   THChart.SetMaxTime(T : TTime);
Begin
  if FMaxTime=T then Exit;
  FMaxTime:=T;
  if FStartTime >= FMaxTime then FStartTime := FmaxTime;
  if FMaxTime > FStartTime + FRangeTime then exit;
  ReDrawChart;  ChangeHorScroll;
  SetCurrentTime( FCurrentTime );
End;

Procedure THChart.SetAutoZoomY(Fl: boolean);
begin
  with LeftAxis do
  begin
    FAutoZoomY := Fl; Automatic := fl;
    CalcAxisRect;     Automatic := false;
    if FAutoZoomY then
    begin FSV := Minimum-1; FRV := Maximum-Minimum+2; end;
    
    if FRV<MinRangeValue then FRV := MinRangeValue;
    Minimum :=FSV; Maximum := FSV+FRV;

    if (FCV<FSV) or (FCV>FSV+FRV) then SetCurrentValue( FSV );
  end;  
end;

Procedure THChart.SetCountX (T : integer);
Var dx, j : integer; St : String;

  function MaxCountX : integer;
  begin
    St :=MyDelayToStr(FStartTime+FRangeTime);
    with ClientRect do
    result := (Right-Left) div (Canvas.TextWidth(St)+dx);
    if FRangeTime < result
      then result := CompToInt(FRangeTime);
  end;

Begin
  dx := 15;
  if Legend.Visible then
  with Legend.RectLegend do dx := right-left;
  
  j  := MaxCountX;  if j<2 then j:=2;
  if (j<T) and (j>=2) then T := j;
  if T<2 then T:=2;
  if T=FCountX then exit;
  FCountX := T;
  Repaint; HandleOnChange;
end;

Procedure THChart.SetCountY (T : integer);
Var j : integer;  St: String;

  function MaxCountY : integer;
  var MMX : Extended;
  begin
    if Abs(FSV) > Abs(FSV+FRV)
      then MMX := Abs(FSV) else MMX := Abs(FSV+FRV);
    St :=MyDelayToStr(MMX);
    with ClientRect do
    result := (Bottom-Top) div (Canvas.TextHeight(St)+5);
    if FRV < result
      then result := CompToInt(FRV);
  end;

Begin
  j  := MaxCountY; if j<2 then j:=2;
  if (j<T) and (j>=2) then T := j;

  if T<2 then T:=2;
  if T=FCountY then exit;
  FCountY := T;
  Repaint; HandleOnChange;
end;

procedure THChart.SetSystem ( Sys  : integer );
begin FSystem := Sys; Repaint; end;

procedure THChart.SetInErrorMode(xMode : TErrorMode );
begin
  if xMode = FInErrorMode then exit;
  FInErrorMode := xMode;
  ReDrawChart;
end;

Function THChart.GetContacts(Index : integer) : TBaseView;
Begin
  if (Index<0) or (Index>=FContacts.Count)
    then Result:=nil
    else Result:=FContacts[Index];
End;

Function THChart.HFindValue(     T       : TTime;
                                Contact : pointer;
                            Var Value   : string) : integer;
Begin
  Result:=TBaseView(Contact).FindValue(T,Value);
{
  if Assigned(FOnFindValue) then Result:=FOnFindValue(Self,T,Contact,Value)
    else Begin Value:=''; Result:=-2; MSBox('Не подключена функция FindValue'); End;
}
End;

Function  THChart.HGetValue (    Index   : integer;
                                 Contact : pointer;
                             Var Value   : string ;
                             Var Time    : TTime   ) : integer;
Begin
  Result:=TBaseView(Contact).GetValue(Index,Time,Value);
{
  if Assigned(FOnGetValue) then Result:=FOnGetValue(Self,Index,Contact,Time,Value)
    else Begin Value:=''; Result:=-2; MSBox('Не подключена функция GetValue'); End;
}
End;

Procedure THChart.SilenceDone;
Begin
  isUpdateSeries := true; ReDrawChart; isUpdateSeries := false;
End;

Procedure THChart.HandleOnChange;
Begin if Assigned(FOnChange) then FOnChange(Self); End;

procedure THChart.HandleOnClickSeries(Sender    : TCustomChart;
  Series : TChartSeries; ValueIndex: Integer;
  Button : TMouseButton; Shift     : TShiftState; X, Y: Integer);
begin
  with ChartRect do
  if (Y>=Bottom) or (X<=Left) then exit;

  if ssAlt in Shift then
    ActiveContact := Series.Tag;
end;

procedure THChart.HandleClickLegend  (Sender : TCustomChart;
   Button : TMouseButton; Shift : TShiftState; X, Y: Integer );
var xH, i : integer;
begin
  if Button<>mbleft then exit;
  with Legend.RectLegend do
  begin
    xH := (Bottom-Top) div CountContacts;
    i := (Y-Top) div xH;
  end;
  ActiveContact := i;  // Set Current Signal
  FDragType := dtDragLegendItem;
  BeginDrag(True);   // Эмулировать начало Drag&Drop
end;

Procedure THChart.HandleMouseDown(Sender : TObject;
                                  Button : TMouseButton;
                                  Shift  : TShiftState;
                                  X, Y   : Integer);
Begin
  if (Button=mbLeft) and {(Shift=[ssShift])} (Shift=[ssLeft])
    then BeginDrag(True);  // Нажата кнопка перетаскивания
  with ChartRect do
  begin
    if (X>Right) or (Y<Top)
      then begin EndDrag(true); exit; end else
    if (Y>=Bottom)
      then FDragType := dtDragX else
      if (X<=Left)
        then FDragType := dtDragY else FDragType := dtDragChart;
    MX:=X-Left;
    with LeftAxis do MZero := CalcYPosValue(0);
    My := Y-MZero;   // Калибровка по нулю
  end;
  ORangeX := FRangeTime;
  OMaxY:= LeftAxis.Maximum; OMinY := LeftAxis.Minimum;
End;

Procedure THChart.HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
Begin
  if FDragType<>dtDragLegendItem then
  begin
    FDragType  := dtNoneDrag;
    DragObject := TDSPInternalDragData.Create;
  end else
  if Assigned(FStartDragEvent)
    then FStartDragEvent(Sender, DragObject) else
End;

procedure THChart.HandleEndDrag( Sender, Source: TObject;
                                 X, Y          : Integer);
begin
  if Assigned(FOnEndDrag) then
    FOnEndDrag(Sender,Source,X,Y);
end;

Procedure THChart.HandleDragOver(Sender, Source: TObject; X, Y: Integer;
           State: TDragState; var Accept: Boolean);
                           // MX, MY - старая позиция курсора в пикселях
var                        // X, Y   - новая позиция курсора в пикселях
   NewMinY,AMX,            // - Новое MinY (FSV)
   NewMaxY     : TDouble;  // - Новое MaxY (FSV+FRV)
   NewRT, CWX  : Comp;     // Новый FRangeTime & ClientWidth
//   NewZero     ,
   SY          : integer;
//   T1, T2      : double;
   OverFlow    : boolean;
Begin
  if Not ( (Source is TDSPInternalDragData) or
           (Source is THChart) ) then
  Begin
    Accept:=false;
    if Assigned(FDragOverEvent)
      then FDragOverEvent(Sender,Source,X,Y,State,Accept);
    Exit;
  End;

  Sy := Y; Accept:=true;
  if FDragType = dtDragY then  // Меняем количество делений по Y
  begin
    Y := -(Y-MZero);
    if X>=ChartRect.Left then exit;
    if Y<MY then   CountY := FCountY - 1 else
      if Y>MY then CountY := FCountY + 1;
    MY := Y;  Accept := true; exit;
  end;

  if FDragType = dtDragX then  // Меняем количество делений по X
  begin
    X := X-ChartRect.Left;
    if Y<ChartRect.Bottom then exit;
    if X<MX then   CountX := FCountX - 1 else
      if X>MX then CountX := FCountX + 1;
    MX := X;  Accept := true; exit;
  end;
  if FDragType = dtNoneDrag then exit;

  with ChartRect do
  if (X<=Left) or (X>Right) or (Y<Top) or (Y>Bottom)
    then begin {EndDrag(false);} exit; end;

  with ChartRect do
  begin
    X := X-Left; Y := Y-MZero;
    if X<=0 then X:=1;
    CWX := Right-Left; AMX := MX*ORangeX/CWX;
    NewRT  := (AMX*CWX) / X;

    NewMaxY := 0; NewMinY := 0;
    if abs(Y)<=0.00001 then OverFlow := true else
    begin
      OverFlow := false;
      NewMaxY  := MY*OMaxY/ Y; NewMinY  := MY*OMinY/ Y;
    end;
  end;

  if not (State = dsDragMove) then exit;
  isCanReDraw := false;
  if AutoZoomY
    then SetCurrentValue( LeftAxis.CalcPosPoint(SY) )
    else if (not OverFlow) and (NewMaxY>NewMinY) then
           begin FSV := NewMinY; RangeValue := NewMaxY - NewMinY; end;
{
  if (NewMaxY >=0) and (0>=NewMinY) then  // нуль попал в промежуток
  begin
    NewZero := LeftAxis.CalcYPosValue(0);
    if MZero<>NewZero then   // Ноль сдвинулся
    with ChartRect,LeftAxis do
    begin
//      SY := NewZero-MZero;
//      T1 := SY*abs(CalcPosPoint( 1 ) - CalcPosPoint( 0 ));
//      FSV:= NewMinY - T1;
      FSV := NewMinY*NewZero/MZero;
      CalcAxisRect;
      NewZero := CalcYPosValue(0);
//      SD( 'Delta='+ITS(NewZero-MZero)+' min='+DTS(FSV) );
    end;
  end;
}
  //Отключаем зумирование по горизонтали  !!!!
  RangeTime := NewRT;  isCanReDraw := true;  ReDrawChart;
End;

Procedure THChart.SetContacts(L : TList);
var i: integer;
Begin
  for i:=0 to L.Count-1 do
     FContacts.Add( L[i] );
  if (ActiveContact<>0) and (not (ActiveContact in [0..ActiveContact-1]))
    then ActiveContact := 0;
  isUpdateSeries:= true;
  ReDrawChart;
  isUpdateSeries:= false;
End;

Function THChart.GetCount : integer;
Begin  Result:=FContacts.Count; End;

Procedure THChart.ShortLeft;
Var
  T,NewT : TTime;
  V      : string;
  I,J    : integer;
  C      : pointer;
Begin
  if FStartTime=0 then Exit;
  NewT:=0;
  For I:=0 to CountContacts-1 do
    Begin
      C:=Contacts[I];
      J:=HFindValue(FStartTime-1,C,V);
      if J<0 then Continue;
      HGetValue(J,C,V,T);
      if (T<FStartTime) and (T>NewT) then NewT:=T;
    End;
  if NewT<FStartTime then StartTime:=NewT;
End;

Procedure THChart.ShortRight;
Var
  NewT : TTime;
{
Var
  T,NewT : TTime;
  V      : string;
  I,J    : integer;
  C      : pointer;
}
Begin
{
  NewT:=FMaxTime;
  For I:=0 to CountContacts-1 do
  Begin
    C:=Contacts[I];
    J:=HFindValue(FStartTime,C,V);
    if J<0 then Continue;
    J:=HGetValue(J,C,V,T);
    if J<0 then Continue;
    if T<=FStartTime then HGetValue(J,C,V,T);
    if (T>FStartTime) and (T<NewT) then NewT:=T;
  End;
}
  NewT := FStartTime + BottomAxis.CalcPosPoint( 1 ) - BottomAxis.CalcPosPoint( 0 );
  if NewT>FStartTime then StartTime:=NewT;
End;

procedure THChart.SetActiveChart( Curr : integer );
Begin
  if Curr=FCurrentChart then exit;
  if not (Curr in [0..CountContacts-1]) then Curr := 0;
  FCurrentChart := Curr;
  isUpdateSeries := true;
  ReDrawChart;
  isUpdateSeries := false;
end;

procedure THChart.HandleAllowScroll(Sender: TChartAxis; var AMin,
  AMax: Double; var AllowScroll: Boolean);
var Fl : boolean;
begin
  if Sender.Horizontal
    then Fl := (AMin>=0) and (AMin<=MaxTime)
    else Fl := not FAutoZoomY;
  if fl then OldStartValue := FSV;
  AllowScroll := fl;
end;

procedure THChart.HandleOnScroll(Sender: TObject);
begin
  FStartTime := BottomAxis.Minimum;
  FSV        := LeftAxis.Minimum;
{
  if abs(Frac(FSV)) < 0.1 then
    begin ReDrawChart; OldStartValue := FSV; end;
}
  Cursor     := dcScrollCursor;
  HandleOnChange;
end;

Procedure THChart.DrawCurrentTime( DrawX, DrawY : boolean );
var AX, AY : integer;
begin
  if FCurrentTime = FStartTime then DrawX := false;
  if FCurrentTime = FStartTime+FRangeTime then DrawX := false;
  if (FCV = FSV) or (FCV = FSV+FRV) then DrawY := false;

  Ax := BottomAxis.CalcXPosValue( FCurrentTime );
  AY := LeftAxis  .CalcYPosValue( FCV );
  With Canvas do
  begin
    Pen.Color:=Color; //clGray; //clBlack;
    Pen.Style:=psSolid;
    Pen.Mode:=pmXor;  Pen.Width:=1;
    if DrawX then
    begin
      MoveTo(Ax,ChartRect.Top+Height3D);
      LineTo(Ax,ChartRect.Bottom-Height3D);
    end;
    Pen.Mode:=pmXor;  Pen.Width:=1;
    if DrawY then
    begin
      MoveTo(ChartRect.Left+Width3D,Ay);
      LineTo(ChartRect.Right-Width3D,Ay);
    end;
  end;
end;

procedure THChart.HandleMouseUp  ( Sender : TObject;
                                   Button : TMouseButton;
                                   Shift  : TShiftState;
                                   X, Y   : Integer    );
begin
  FDragType:=dtNoneDrag; ReDrawChart;
end;

procedure THChart.HandleMouseMove( Sender : TObject;
                                   Shift  : TShiftState;
                                   X, Y   : Integer    );
{ This procedure draws the crosshair lines }
var tmpX, tmpY : TDouble;
begin
  tmpX := BottomAxis.CalcPosPoint( X );
  tmpY := LeftAxis  .CalcPosPoint( Y );
  if (X<ChartRect.Left) or (X>ChartRect.Right) or
     (Y<ChartRect.Top)  or (Y>ChartRect.Bottom) then
     begin
       tmpX := BottomAxis.Minimum;
       tmpY := LeftAxis.Minimum;
     end;
  CurrentTime := tmpX; CurrentValue := tmpY;
  HandleOnChange;
end;

Procedure THChart.ReDrawChart_pixels;
Var
  Contact     : pointer;         // Current contact
  FLastTime,
  LMinY, LMaxY,                  // Local min_y and max_y in dx cycle
  MinY, MaxY  : TDouble;
  Dx_comp     : Comp;            // Число точек графика на пиксель
  Dx, W, ps,                     // -//-, ClientWidth, Index
  isValid     ,                  // Определяет валидность точек в промежутке DX
  i, j, k, Oj : integer;
  stVal       : String;
  OldT, Time  ,
  X   , Value : comp;

procedure ADDPoint( Time : TTime; Value : TDouble; isValid : integer);
begin
  Ser.AddXY( Time, Value, '', Integer(isValidCurPoint) );
end;

Begin
  with BottomAxis do
  begin
    Maximum := 1E16;
    Minimum := FStartTime;
    Maximum := FStartTime + FRangeTime;
    FLastTime := FStartTime+FRangeTime;

    CalcRect( ChartRect {$IFNDEF VER100},false{$endif} );

    CalcAxisRect;
    Dx_Comp := CalcPosPoint( 1 ) - CalcPosPoint( 0 );
    if Dx_comp > Dx_const
      then Dx := Dx_const else Dx := Round( Dx_comp );
    if DX=0 then Dx := 1;
  end;

  FreeAllSeries;
  if CountContacts=0 then exit;
  MinY := 1E16; MaxY := -MinY;

  for i := FContacts.Count-1 downto 0 do
  begin
    Contact := FContacts[i];

    Ser := TWorkLineSeries.Create( Self );
    Ser.Title := TBaseView(Contact).GetName; Ser.tag := i;
    if i=FCurrentChart
      then Ser.LinePen.Width :=2
      else Ser.LinePen.Width :=1;
    Ser.LineMode := TLineMode(TBaseView(Contact).LineMode);
    Ser.MZero := LeftAxis.CalcYPosValue( 0 );

    j:=ChartRect.Left; W := ChartRect.Right; //Ser.Repaint;
    AddSeries( Ser );

    // Всегда добавляем первую точку на StartTime
    ps := HFindValue( FStartTime, Contact, stVal );
    if ps=-2 then
      begin FRV := 2; FreeAllSeries; continue; end;

    if ps=-1 then
      begin FRV := 2; continue; end;

    ps := HGetValue( ps, Contact, stVal, Time );
    if ps=-2 then
      begin FRV := 2; FreeAllSeries; continue; end;

    Time :=-1; value := -1; ps := 0; Oj := j-1; OldT := -1;
    // Цикл по всем пикселям по горизонтали
    while (j<=W) do
    begin
      if j=Oj then inc(j); oj :=j;
      X := BottomAxis.CalcPosPoint( j );
//      if (Time<X) then
      begin
        if ps<0 then break;
        ps := HFindValue( X, Contact, stVal );
        if ps<0 then break;
        ps := HGetValue( ps, Contact, stVal, Time );
        Value := MySBinStrToInt( StVal );
{
        if (Time=OldT) then
          begin inc(j); continue; end;
}
      end;

      // Add first point and then another dx points
      LMinY := 1E16; LMaxY := -LMinY; isValid := 1;
      for k:=1 to dx do
      begin
        if Value > LMaxY then LMaxY := Value;
        if Value < LMinY then LMinY := Value;

        if dx=1 then
          AddPoint( Time, Value, Integer(isValidCurPoint) );

        if not isValidCurPoint then
          isValid := Integer(isValidCurPoint);

        if ps<0 then break;
        oldT := Time;
        ps := HGetValue( ps, Contact, stVal, Time );

        Value := MySBinStrToInt( StVal );
        if (Time>X+Dx) then   ///  if (Time>=X+Dx) then
        begin
          if (k=1) and (DX<>1) then
            AddPoint( OldT, LMinY, Integer(isValid) );
          break;
        end;
      end;
      if LMaxY > MaxY then MaxY := LMaxY;
      if LMinY < MinY then MinY := LMinY;

      if k>1 then  // Add more then one point
      begin
        AddPoint( OldT, LMinY, isValid );
        if (LmaxY<>LMinY) then
          AddPoint( OldT, LMaxY, isValid );
      end;
      if (Time > FLastTime) or (Time>=FMaxTime) then break;

//      if Time>=X+Dx then
//        begin j:=BottomAxis.CalcXPosValue(Time); continue; end
//      else inc(j);
      inc(j);

      if ps<0 then break;
    end;
    if (OldT<>FLastTime) then
    begin
      AddPoint( Time, Value, 1 );
      if (Time<FMaxTime)  then Time := FMaxTime;
      if (Time>FLastTime) then Time := FLastTime;
      AddPoint( Time, Value, 1 );
    end;
  end;
  if AutoZoomY then
    AutoZoomY := true
    else with LeftAxis do
         begin Minimum := FSV; Maximum := FSV+FRV; end;

  CalcAxisRect;
  HandleOnChange; RePaint;
end;

Procedure  THChart.ReDrawChart;
begin
  if not isCanReDraw then exit;
  ReDrawChart_pixels;
end;

procedure TWorkLineSeries.DrawValue(ValueIndex:Longint);
Var x,y:Longint;
Begin    { calculate coordinates in pixels }
  x := CalcXPos(ValueIndex); y := CalcYPos(ValueIndex);
  isValidCurPoint := Boolean( GetValueColor(ValueIndex) );

  MZero := ParentChart.LeftAxis.CalcYPosValue( 0 );
  if (ValueIndex=FirstValueIndex) then    // <-- first visible point
  begin
    isValidPredPoint := true;
    if (FirstValueIndex<>0) then          // есть первая невидимая точка 
         DrawXY( true, Boolean( GetValueColor(ValueIndex-1) ),
                 CalcXPos(ValueIndex-1), CalcYPos(ValueIndex-1) )
    else DrawXY( true, isValidCurPoint, X, Y );
    isValidPredPoint := isValidCurPoint; exit;
  end;

  if isValidCurPoint then
  begin
    if (x<>OldX) or (y<>OldY)             // <-- next points....    
      then DrawXY( false, isValidPredPoint, X, Y );

    // Отрисовываем последнюю и невидимую точку
    if (ValueIndex = LastValueIndex) and (LastValueIndex<>Count-1) then
      DrawXY( false, true, CalcXPos(Count-1), CalcYPos(Count-1) );

    // Отрисовываем последннюю точку при аппроксимации
    if (LineMode = lmApprox) and (ValueIndex = LastValueIndex) then
      DrawXY( false, true, CalcXPos(Count-1)+5, CalcYPos(Count-1)+5 );
    isValidPredPoint := true;
  end else isValidPredPoint := false;
End;

function isEqualAB( A, B : TDSPPoint ) : bool;
begin result := (A.X=B.X); end;

procedure TWorkLineSeries.DrawXY( isFirst : boolean; isSolid : boolean;
                                  AX, AY  : longint );
type TABC = record A, B, C : double; end;
type TABCD = record A, B, C, D : double; end;
var
  Temp : TDSPPoint; Func3: TABCD;
  SaveWidth : integer;
(*
procedure MakeFuncP2( var L : TABC );
var f1, f2, f3 : double;
begin
//  P2(x) = F(x0)+f(x0,x1)(X-X0) + F(x0,x1,x2)(X-X0)(X-x1)
//  ------------------------------------------------------
//  P2(x) = F(x0,x1,x2)*x^2 + X*( F(X0,X1)-(X0+X1)*F(X0,X1,X2) )+
//          + F(X0) - F(X0,X1)*X0 + X0*X1*F(X0,X1,X2)
// --------------------------------------------------------------
//  P2(x) = LA*X^2 + LB*X + LC
// --------------------------------------------------------------
// X0,Y0 = A.X,A.Y   X1,Y1 = B.X,B.Y    X2,Y2 = AX,AY
// F1 = F(x0,x1)    = (y1-y0)/(x1-x0)     F(x0) = A.Y
// F2 = F(x1,x2)    = (y2-y1)/(x2-x1)
// F3 = F(x0,x1,x2) = (F2-F1)/(x2-x0)
// --------------------------------------------------------------
  with OldAB do
  begin
    F1 := (B.Y-A.Y)/(B.X-A.X);  // F(x0,x1)
    F2 := (AY-B.Y)/(AX-B.X);    // F(x1,x2)
    F3 := (F2-F1)/(AX-A.X);     // F(x0,x1,x2)

    L.A := F3;  L.B := F1 - (A.X+B.X)*F3;
    L.C := A.Y - F1*A.X + A.X*B.X*F3;
  end;
end;
*)
procedure MakeFuncP3( var L : TABCD; A, B, C, D : TDSPPoint );
var f21, f22, f23, F31, F32, F41 : double;
begin
//  P3(x) = F(x0)+f(x0,x1)(X-X0) + F(x0,x1,x2)(X-X0)(X-x1) +
//          F(x0,x1,x2, x3)(X-X0)(X-x1)(X-x2)
// --------------------------------------------------------------
//  P3(x) = LA*X^3 + LB*X^2 + LC*X + LD
// --------------------------------------------------------------

  L.A:=0; L.B:=0; L.C:=0; L.D:=0;
  if isEqualAB(A, B) or isEqualAB(B,C) or
     isEqualAB(C,D)  or isEqualAB(C,A) or isEqualAB(D,A)
  then exit;

  with OldAB do
  begin
    try
      F21 := (B.Y-A.Y)/(B.X-A.X);   // F(x0,x1)
      F22 := (C.Y-B.Y)/(C.X-B.X);   // F(x1,x2)
      F23 := (D.Y-C.Y)/(D.X-C.X);   // F(x2,x3)

      F31 := (F22 - F21)/(C.X-A.X); // F(x0,x1,x2)
      F32 := (F23 - F22)/(D.X-B.X); // F(x1,x2,x3)

      F41 := (F32 - F31)/(D.X-A.X); // F(x0,x1,x2,x3)
    except
      on EZeroDivide do
      begin F21:=0; F31:=0; F41:=0; end;
    end;
    L.A := F41;
    L.B := F31 - (A.X+B.X+C.X)*F41;
    L.C := F21 - (A.X+B.X)*F31 + (B.X+C.X)*A.X*F41 + B.X*C.X*F41;
    L.D := A.Y - A.X*F21 + A.X*B.X*F31 - A.X*B.X*C.X*F41;
  end;
end;

procedure DrawAB( Func : TABCD; AX, AY, BX, BY : longint; isSolid : boolean );
var i, Znat : longint;
begin
  with ParentChart.Canvas do
  begin
    if Ax<0 then begin AX:=0; AY := BY; end;

    MoveTo( Ax, Ay );  // Move to the first position
    for i:=AX+1 to BX do
    with Func do
    begin
      Znat := round(A*i*i*i + B*i*i + C*i+D);
      LineTo(i,Znat);
//      Pixels[i,Znat] := Pen.Color;
    end;
  end;
end;

Begin
  if (LineMode=lmApprox) and (OldAB.A.X<0)
  then {OldAB.B.X := 0} else       // Second point in lmApprox mode

  with ParentChart.Canvas do
  if not isFirst  then
  begin
    SaveWidth := Pen.Width;
    Pen.Color := SeriesColor;
    Pen.Mode  := pmCopy; 
    if isSolid
      then  Pen.Style := psSolid else
      begin Pen.Style := psDot; Pen.Width := 1; end;
    MoveTo(OldX,OldY);           // <-- pre-current point
    if LineMode=lmStairs then                          // Лесенка
       begin LineTo(AX,oldY); LineTo(AX,AY); end       // <--- Current point
    else
    if LineMode=lmFreq then                            // Частоты
    begin
       MoveTo(OldX,MZero); LineTo(AX, MZero);
       LineTo(AX,AY);      MoveTo(AX,MZero);
    end else
      if LineMode=lmSimpleLine then LineTo(AX,AY) else
      if LineMode=lmApprox then
      with OldAB do
      begin
        if (AX = C.X) then  exit;   // Duplicate points
        Temp.X := AX; Temp.Y := AY;

        with OldAB do
        MakeFuncP3( Func3, A, B, C, Temp );    // Make F(x) = A*X^2+B*X+C
        if A0.X<0 then            // Draw 3 First points
        begin
           DrawAB( Func3, A.X, A.Y, B.X, B.Y, SB );
           A0.X := 0;
         end;
        DrawAB( Func3, B.X, B.Y, C.X, C.Y, isSolid );
      end;
    Pen.Width := SaveWidth;
  end else
    if LineMode = lmApprox then  // <-- first point
      with OldAB do
      begin A.X := -1; B.X := -1; A0.X := -1; end;
  OldX:=AX;  OldY:=AY;

  with OldAB do                    // Сделать сдвиг на одну точку слево
  if (AX <> C.X) then
  begin
    if not (B.X<0) then
      begin A := B; SA := SB; end;
    if not isFirst then
      begin B := C; SB := SC; end;
    C.X := AX; C.Y := Ay; SC := isSolid;
  end;
End;

procedure THChart.HandleOnEnter(Sender: TObject);
begin repaint; end;

procedure THChart.HandleOnReDraw(Sender: TObject);
begin
//  ReDrawChart_pixels
  DrawLabels( true, true );
end;

procedure Register;
begin
  RegisterComponents('HLCCAD', [THChart]);
(*
  //Remove Some Handles from Properties in Object Inspector
  RegisterPropertyEditor(TypeInfo(Boolean)    ,THChart, 'AnimatedZoom'    ,nil);
  RegisterPropertyEditor(TypeInfo(Integer)    ,THChart,'AnimatedZoomSteps',nil);
  RegisterPropertyEditor(TypeInfo(Boolean)    ,THChart, 'AllowZoom'       ,nil);
  RegisterPropertyEditor(TypeInfo(Boolean)    ,THChart, 'AxisVisible'     ,nil);
  RegisterPropertyEditor(TypeInfo(TChartWall) ,THChart, 'BackWall'        ,nil);
  RegisterPropertyEditor(TypeInfo(TChartAxis) ,THChart, 'BottomAxis'      ,nil);
  RegisterPropertyEditor(TypeInfo(TChartWall) ,THChart, 'BottomWall'      ,nil);
  RegisterPropertyEditor(TypeInfo(Integer)    ,THChart, 'Chart3DPercent'  ,nil);
//  RegisterPropertyEditor(TypeInfo(TChartDepthAxis) ,THChart,'DepthAxis'   ,nil);
  RegisterPropertyEditor(TypeInfo(TChartTitle),THChart, 'Foot'            ,nil);
  RegisterPropertyEditor(TypeInfo(TChartAxis ),THChart, 'LeftAxis'        ,nil);
  RegisterPropertyEditor(TypeInfo(TChartLegend),THChart,'Legend'          ,nil);
  RegisterPropertyEditor(TypeInfo(TChartWall ),THChart, 'LeftWall'        ,nil);
  RegisterPropertyEditor(TypeInfo(Integer)    ,THChart, 'MaxPointsPerPage',nil);
  RegisterPropertyEditor(TypeInfo(Integer)    ,THChart, 'Page'            ,nil);
  RegisterPropertyEditor(TypeInfo(TChartAxis ),THChart, 'RightAxis'       ,nil);
  RegisterPropertyEditor(TypeInfo(Boolean)    ,THChart, 'ScaleLastPage'   ,nil);
  RegisterPropertyEditor(TypeInfo(TChartAxis) ,THChart, 'TopAxis'         ,nil);
  RegisterPropertyEditor(TypeInfo(Boolean)    ,THChart, 'View3D'          ,nil);
  RegisterPropertyEditor(TypeInfo(Boolean)    ,THChart, 'View3DWalls'     ,nil);

  {Remove Some Handles from Events in Object Inspector}
  RegisterPropertyEditor(TypeInfo(TNotifyEvent),THChart,'OnClick',nil);
  RegisterPropertyEditor(TypeInfo(TNotifyEvent),THChart,'OnClick',nil);
*)
//  RegisterPropertyEditor(TypeInfo(TOnMouseMove),THChart,'OnMouseMove',nil);
//  RegisterPropertyEditor(TypeInfo(TOnFindValue),THChart,'OnFindValue',nil);
end;

end.
