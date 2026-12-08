{ ****************************************************************** }
{                                                                    }
{   VCL component TDumpBrowser                                       }
{                                                                    }
{   Copyright © 1999 Gomel Fr. Scaryna State University              }
{   Developed By: Alexey Margulis                                    }
{   E-mail: margulis@gsu.unibel.by                                   }
{                                                                    }
{ ****************************************************************** }

unit DumpBrowser;

{$DEFINE HLCCAD}

interface

uses
  Windows, SysUtils, Classes, Grids, Graphics, Controls, Forms, StdCtrls, ExtCtrls
  {$IFDEF HLCCAD}, SystemPlus {$ENDIF};

const
  HeightTab  = 4;
  WidthTab   = 10;
  DefMemSize = 2096;

type

  { Internal DumpBrowser types }
  TDrGridOption  = (doFixedVertLine, doFixedHorzLine, doVertLine, doHorzLine,
     doAutoHeight, doAutoWidth, doRangeSelect, doDrawFocusSelected, doEditing,
     doTabs, doAlwaysShowEditor, doThumbTracking);
  TDrGridOptions = set of TDrGridOption;
  TConvertEvent  = function (Value: string): string of object;
  TReadEvent     = function (Addr, Count: Cardinal): string of object;
  TWriteEvent    = procedure (Addr, Count: Cardinal; Value: string) of object;
  NotationType   = 2..256;
  BitsType       = 1..256000;

{      Список свойств, событий и методов компонента TDumpBrowser.

                     СВОЙСТВА

AddressColWidth
  Ширина ячеек адресной области
AddressNotation
  Система счисления адреса
AutoColCount
  Разрешает автоматическое число столбцов
BitsInCell
  Определяет количество бит в ячейке - длину слова
BorderStyle
  Определяет наличие или отсутствие внешней рамки таблицы
Col
  Содержит номер столбца сфокусированной ячейки
ColCount
  Содержит количество столбцов таблицы
ColWidth
  Ширина ячеек таблицы
DataNotation
  Система счисления данных
EditorMode
  Разрешает/запрещает редактирование ячеек.
  Игнорируется, если свойство Options включает doAlwaysShowEditor
  или не включает doEditing
EnumerateType
  Разрешает использование перечислимых типов
FixedColor
  Цвет фиксированных ячеек
GridHeight
  Содержит высоту таблицы
GridLineWidth
  Определяет толщину линий, расчерчивающих таблицу
GridWidth
  Содержит ширину таблицы
LeftCol
  Содержит номер самого левого столбца, видимого в зоне прокрутки.
  При установленном AutoColCount - игнорируется
MemSize
  Содержит размер доступной памяти (последний адрес)
Options
  Содержит следующие параметры таблицы:
    doFixedVertLine
      Столбцы фиксированной зоны разделяются вертикальными линиями
    doFixedHorzLine
      Ряды фиксированной зоны разделяются горизонтальными линиями
    doVertLine
      Столбцы рабочей зоны разделяются вертикальными линиями
    doHorzLine
      Ряды рабочей зоны разделяются горизонтальными линиями
    doAutoHeight
      Автоматическое вычисление высоты ячеек
    doAutoWidth
      Автоматическое вычисление ширины ячеек
    doRangeSelect
      Разрешено выделение нескольких ячеек. Игнорируется, если включён
      элемент doEditing
    doDrawFocusSelected
      Разрешено выделять сфокусированную ячейку так же, как выделенные
    doEditing
      Разрешено редактирование ячейки. Редактирование начинаетя после
      щелчка мыши или нажатия клавиши F2 и завершается при щелчке по
      другой ячейке или нажатии Enter
    doTabs
      Разрешено выбирать ячейки клавишей Tab (Shift+Tab)
    doAlwaysShowEditor
      Разрешено редактировать сфокусированную ячейку: редактирование
      возможно после выбора ячейки клавишей Tab (Shift+Tab). Игнорируется,
      если не включён элемент doEditing
    doThumbTracking
      Разрешено обнавление при прокрутке. Если этот элемент отсутствует,
      обновление произойдёт только после окончания прокрутки
Row
  Содержит номер ряда сфокусированной ячейки
RowCount
  Содержит количество рядов таблицы (только для чтения)
RowHeight
  Высота ячеек таблицы
Selection
  Определяет группу выделенных ячеек в координатах:
  левая-верхняя и правая-нижняя ячейки
StartAddress
 Содержит адрес отсчета
VScrollPos
 Содержит положение бегунка вертикальной полосы прокрутки
VisibleColCount
  Содержит количество столбцов, полностью видимых в зоне прокрутки
VisibleRowCount
  Содержит количество рядов, полностью видимых в зоне прокрутки
ZeroVisible
  Разрешает показ нуля в таблице

                       СОБЫТИЯ

OnConvert
  Возникает, если установлено свойство EnumerateType,
  должно возвращать значения перечислимого типа
OnGetEditMask
  Возникает при редактировании текста в ячейке,
  должно вернуть шаблон для редактора TEditMask
OnGetEditText
  Возникает при редактировании текста в ячейке,
  должно вернуть текст для редактора TEditMask
OnLeftColChanged
  Возникает после изменения значения LeftCol - номера левого столбца
OnRead
  Возникает при рисовании ячейки, должно вернуть значение для отображения
OnSetEditText
  Возникает при завершении редактирования ячейки.
  Обработчик получает результат ввода или редактирования текста
OnWrite
  Возникает после изменения значения в ячейке и используется
  для возврата данных записываемых в таблицу

                      МЕТОДЫ

CellRect
  Возвращает прямоугольник ячейки по номерам столбца и ряда
FindAddress, FindAddressStr
  Перемещает сфокусированную ячейку на задаваемый адрес
MouseToCell
  Возвращает табличные координаты ячейки по экранным координатам точки

protected Cell3D
  Рисует ячейку в прямоугольнике Rect, заполнеят цветом Color,
  пишет техт Text и рисует границу Type3D, где Type3D принимает значения
    1 - резко выпуклая
    2 - плавно вдавленная
    4 - плавно выпуклая
    8 - резко вдавленная
}
  TDumpGrid = class(TDrawGrid)
  public
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  published
    property OnKeyDown;
  end;

  TDumpBrowser = class(TCustomPanel)
  private
  { Private fields of TDumpBrowser }
    FOptions: TDrGridOptions;
    FDrGrid: TDumpGrid;
    FScBar: TScrollBar;
    FAutoColCount: Boolean;
    FAddressNotation: NotationType;
    FBitsInCell: BitsType;
    FCharInCell: integer;
    FEnumerateType: Boolean;
    FMemSize: Integer;
    FSetCellText: String;
    FDataNotation: NotationType;
    FLeftCol: Integer;
    FStartAddress: Integer;
    FZeroVisible: Boolean;
    FOnConvert: TConvertEvent;
    FOnLeftColChanged: TNotifyEvent;
    FOnRead: TReadEvent;
    FOnSetEditText: TSetEditEvent;
    FOnWrite: TWriteEvent;
  { Private methods of TDumpBrowser }
    { for public component's properties }
    function GetCol: Integer;
    procedure SetCol(Value: Integer);
    function GetEditorMode: Boolean;
    procedure SetEditorMode(Value: Boolean);
    function GetGridHeight: Integer;
    function GetGridLineWidth: Integer;
    procedure SetGridLineWidth(Value: Integer);
    function GetGridWidth: Integer;
    function GetLeftCol: Integer;
    procedure SetLeftCol(Value: Integer);
    function GetRow: Integer;
    procedure SetRow(Value: Integer);
    function GetSelection: TGridRect;
    procedure SetSelection(Value: TGridRect);
    function GetTabStops(Index: Integer): Boolean;
    procedure SetTabStops(Index: Integer; Value: Boolean);
    function GetVScrollPos: Integer;
    procedure SetVScrollPos(Value: Integer);
    { for published component's properties }
    function GetAddressColWidth: Integer;
    procedure SetAddressColWidth(Value: Integer);
    function GetAddressNotation: NotationType;
    procedure SetAddressNotation(Value: NotationType);
    procedure SetAutoColCount(Value: Boolean);
    procedure SetBitsInCell(Value: BitsType);
    function GetBorderStyle: TBorderStyle ;
    procedure SetBorderStyle(Value: TBorderStyle);
    function GetColCount: Integer;
    procedure SetColCount(Value: Integer);
    function GetColWidth: Integer;
    procedure SetColWidth(Value: Integer);
    function GetDataNotation: NotationType;
    procedure SetDataNotation(Value: NotationType);
    procedure SetEnumerateType(Value: Boolean);
    function GetFixedColor: TColor;
    procedure SetFixedColor(Value: TColor);
    procedure SetMemSize(Value: Integer);
    procedure SetOptions(Value: TDrGridOptions);
    function GetRowCount: Integer;
    function GetRowHeight: Integer;
    procedure SetRowHeight(Value: Integer);
    procedure SetStartAddress(Value: Integer);
    function GetVisibleColCount: Integer;
    function GetVisibleRowCount: Integer;
    procedure SetZeroVisible(Value: Boolean);
    { for component's events }
    function GetEditMask: TGetEditEvent;
    procedure SetEditMask(Value: TGetEditEvent);
    function GetEditText: TGetEditEvent;
    procedure SetEditText(Value: TGetEditEvent);
    function GetClick: TNotifyEvent;
    procedure SetClick(Value: TNotifyEvent);
    function GetDblClick: TNotifyEvent;
    procedure SetDblClick(Value: TNotifyEvent);
    function GetDragDrop: TDragDropEvent;
    procedure SetDragDrop(Value: TDragDropEvent);
    function GetDragOver: TDragOverEvent;
    procedure SetDragOver(Value: TDragOverEvent);
    function GetEndDrag: TEndDragEvent;
    procedure SetEndDrag(Value: TEndDragEvent);
    function GetMouseDown: TMouseEvent;
    procedure SetMouseDown(Value: TMouseEvent);
    function GetMouseMove: TMouseMoveEvent;
    procedure SetMouseMove(Value: TMouseMoveEvent);
    function GetMouseUp: TMouseEvent;
    procedure SetMouseUp(Value: TMouseEvent);
    function GetStartDrag: TStartDragEvent;
    procedure SetStartDrag(Value: TStartDragEvent);

  { Method to set variable and property values and create objects }
    procedure AutoInitialize;
  { Method to free any objects created by AutoInitialize }
    procedure AutoDestroy;

  protected
  { Protected methods of TDumpBrowser }
    procedure CompResize(Sender: TObject);
    function CellText(ACol, ARow: Integer): string;
    procedure CreateCompParams;
    procedure Cell3D(Rect: TRect; Color: TColor; Type3D: Integer; Text: string);
    procedure DoScChange(Sender: TObject);
    procedure DoScroll(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    procedure GridDrawCell(Sender: TObject; ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
    procedure GridKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    function GetAddrWidth: Integer;
    function GetCellHeight: Integer;
    function GetCellWidth: Integer;
    function GetColQuantity: Integer;
    function GetRowQuantity: Integer;
    procedure GridParams;
    procedure Loaded; override;
    procedure GridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
    procedure GridGetEditEvent(Sender: TObject; ACol, ARow: Longint; var Value: string);

    procedure SetCellEditText(Sender: TObject; ACol, ARow: Integer; const Value: String);
    procedure SetVScBarParams(APosition, AMinPos, AMaxPos: Integer; ALargeChange, ASmallChange: TScrollBarInc);
    procedure TopLeftChange(Sender: TObject);
    function WordsCount: Integer;
    procedure DoEnter; override;
  public
  { Public methods of TDumpBrowser }
    function CellRect(ACol, ARow: Integer): TRect;
    constructor Create(AOwner:TComponent); override;
    function FindAddressStr(Address: String): Boolean;
    function FindAddress(Address: Integer): Boolean;
    procedure MouseToCell(X, Y: Integer; var ACol, ARow: Integer);
    procedure Refresh;
    destructor Destroy; override;
  { Public properties of TDumpBrowser }
    property Canvas;
    property Col: Integer read GetCol write SetCol;
    property EditorMode: Boolean read GetEditorMode write SetEditorMode default True;
    property GridHeight: Integer read GetGridHeight;
    property GridLineWidth: Integer read GetGridLineWidth write SetGridLineWidth default 1;
    property GridWidth: Integer read GetGridWidth;
    property LeftCol: Integer read GetLeftCol write SetLeftCol;
    property Row: Integer read GetRow write SetRow;
    property Selection: TGridRect read GetSelection write SetSelection;
    property TabStops[Index: Integer]: Boolean read GetTabStops write SetTabStops;
    property VScrollPos: Integer read GetVScrollPos write SetVScrollPos;
  published
  { Published properties of TDumpBrowser }
    property Align;
    property Color;
    property Ctl3D;
    property DragCursor;
    property DragMode;
    property Enabled;
    property Font;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnEnter;
    property OnExit;
    {-- Propeties --}
    property AddressColWidth: Integer read GetAddressColWidth write SetAddressColWidth default 28;
    property AddressNotation: NotationType read GetAddressNotation write SetAddressNotation default 10;
    property AutoColCount: Boolean read FAutoColCount write SetAutoColCount default true;
    property BitsInCell: BitsType read FBitsInCell write SetBitsInCell default 8;
    property BorderStyle: TBorderStyle read GetBorderStyle write SetBorderStyle;
    property ColCount: Integer read GetColCount write SetColCount default 2;
    property ColWidth: Integer read GetColWidth write SetColWidth default 37;
    property DataNotation: NotationType read GetDataNotation write SetDataNotation default 10;
    property EnumerateType: Boolean read FEnumerateType write SetEnumerateType;
    property FixedColor: TColor read GetFixedColor write SetFixedColor default clBtnFace;
    property MemSize: Integer read FMemSize write SetMemSize;
    property Options: TDrGridOptions read FOptions write SetOptions;
    property RowCount: Integer read GetRowCount;
    property RowHeight: Integer read GetRowHeight write SetRowHeight default 24;
    property StartAddress: Integer read FStartAddress write SetStartAddress default 0;
    property VisibleColCount: Integer read GetVisibleColCount;
    property VisibleRowCount: Integer read GetVisibleRowCount;
    property ZeroVisible: Boolean read FZeroVisible write SetZeroVisible default True;
    {-- Events --}
    property OnConvert: TConvertEvent read FOnConvert write FOnConvert;
    property OnLeftColChanged: TNotifyEvent read FOnLeftColChanged write FOnLeftColChanged;
    property OnRead: TReadEvent read FOnRead write FOnRead;
    property OnWrite: TWriteEvent read FOnWrite write FOnWrite;
    property OnGetEditMask: TGetEditEvent read GetEditMask write SetEditMask;
    property OnGetEditText: TGetEditEvent read GetEditText write SetEditText;
    property OnSetEditText: TSetEditEvent read FOnSetEditText write FOnSetEditText;
    property OnClick: TNotifyEvent read GetClick write SetClick;
    property OnDblClick: TNotifyEvent read GetDblClick write SetDblClick;
    property OnDragDrop: TDragDropEvent read GetDragDrop write SetDragDrop;
    property OnDragOver: TDragOverEvent read GetDragOver write SetDragOver;
    property OnEndDrag: TEndDragEvent read GetEndDrag write SetEndDrag;
    property OnMouseDown: TMouseEvent read GetMouseDown write SetMouseDown;
    property OnMouseMove: TMouseMoveEvent read GetMouseMove write SetMouseMove;
    property OnMouseUp: TMouseEvent read GetMouseUp write SetMouseUp;
    property OnStartDrag: TStartDragEvent read GetStartDrag write SetStartDrag;
  end;

procedure Register;

implementation

Procedure SetInformationText(F : boolean; S : string);
{Const
  SSS : string = #13#10;
  Space : string = '';}
Begin
{  try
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
  End;}
End;

function Max(A,B : Integer) : Integer;
begin
  if A>B then Max:=A else Max:=B;
end;

procedure TDumpGrid.KeyDown(var Key: Word; Shift: TShiftState);
begin
  // SetInformationText(True,'KeyDown');
  if (ssCtrl in Shift)and not(Key in [VK_HOME, VK_END, VK_UP, VK_DOWN]) then begin inherited; exit; end;
  if not(ssCtrl in Shift)and not(Key in [VK_NEXT, VK_PRIOR]) then begin inherited; exit; end;
  if Assigned(OnKeyDown) then OnKeyDown(Self, Key, Shift);
  // SetInformationText(False,'KeyDown');
end;

                          { TDumpBrowser }
procedure Register;
begin
  // SetInformationText(True,'KeyDown');
  { Register TDumpBrowser with HLCCAD as its
    default page on the Delphi component palette }
  RegisterComponents('HLCCAD', [TDumpBrowser]);
  // SetInformationText(False,'KeyDown');
end;

{ Method to set variable and property values and create objects }
procedure TDumpBrowser.AutoInitialize;
begin
  // SetInformationText(True,'AutoInitialize');
  FDrGrid := TDumpGrid.Create(Self);
  FDrGrid.Parent := Self;
  with FDrGrid do
  begin
    Align := alClient;
    BorderStyle := bsSingle;
    ColCount := 2;
    Ctl3D := True;
    DefaultColWidth := 37;
    DefaultDrawing := True;
    DefaultRowHeight := 24;
    Enabled := True;
    FixedColor := clBtnFace;
    FixedCols := 1;
    FixedRows := 1;
    GridLineWidth := 1;
    HelpContext := 0;
    Options := [goFixedVertLine,goFixedHorzLine,goVertLine,goHorzLine, goThumbTracking];
    ParentColor := True;
    ParentCtl3D := True;
    ParentFont := True;
    ParentShowHint := True;
    RowCount := 2;
    ScrollBars := ssNone;
    TabStop := False;
    Visible := True;
    OnDrawCell := GridDrawCell;
    OnKeyDown := GridKeyDown;
    OnSelectCell := GridSelectCell;
    OnGetEditText := GridGetEditEvent;
    OnSetEditText := SetCellEditText;
    OnTopLeftChanged := TopLeftChange;
  end;
  FScBar := TScrollBar.Create(Self);
  FScBar.Parent := Self;
  with FScBar do
  begin
    Align := alRight;
    Ctl3D := False;
    Enabled := True;
    Kind := sbVertical;
    LargeChange := 2;
    Max := 3;
    Min := 0;
    ParentCtl3D := True;
    Position := 0;
    SmallChange := 1;
    TabStop := False;
    Width := 16;
    Visible := True;
    OnChange := DoScChange;
    OnScroll := DoScroll;
  end;
  // SetInformationText(False,'AutoInitialize');
end;

{ Method to free any objects created by AutoInitialize }
procedure TDumpBrowser.AutoDestroy;
begin
  // SetInformationText(True,'AutoDestroy');
  FDrGrid.Free;
  FScBar.Free;
  // SetInformationText(False,'AutoDestroy');
end;

constructor TDumpBrowser.Create(AOwner:TComponent);
begin
  // SetInformationText(True,'Create');
  { Call the Create method of the container's parent class       }
  inherited Create(AOwner);

  { AutoInitialize method }
  AutoInitialize;
  { Code to perform other tasks when the container is created    }
  FAutoColCount := True;
  FAddressNotation := 10;
  FBitsInCell := 8;
  FEnumerateType := False;
  FSetCellText := '';
  FDataNotation := 10;
  FLeftCol := 1;
  FMemSize := DefMemSize;
  FZeroVisible := True;
  ControlStyle := [csCaptureMouse, csClickEvents, csDoubleClicks];
  Align := alNone;
  BevelOuter := bvNone;
  Caption := '';
  Color := clWindow;
  Ctl3D := True;
  Cursor := crDefault;
  DragCursor := crDrag;
  DragMode := dmManual;
  Enabled := True;
  Height := 175;
  HelpContext := 0;
  Hint := '';
  ParentColor := False;
  ParentCtl3D := True;
  ParentFont := True;
  ParentShowHint := True;
  ShowHint := False;
  TabOrder := 0;
  TabStop := True;
  Visible := True;
  Width := 345;
  OnResize := CompResize;
  FOptions := [doFixedVertLine, doFixedHorzLine, doVertLine, doHorzLine,
               doAutoHeight, doAutoWidth];
  // SetInformationText(False,'Create');
end;

destructor TDumpBrowser.Destroy;
begin
  // SetInformationText(True,'Destroy');
  { AutoDestroy, frees any objects created by AutoInitialize. }
  AutoDestroy;

  { Last, free the component by calling the Destroy method of the    }
  { parent class.                                                    }
  inherited Destroy;
  // SetInformationText(False,'Destroy');
end;

procedure TDumpBrowser.Loaded;
begin
  // SetInformationText(True,'Loaded');
  Inherited Loaded;
  FDrGrid.DefaultRowHeight:=-FDrGrid.Font.Height+2;
  CreateCompParams;
  // SetInformationText(False,'Loaded');
end;

procedure TDumpBrowser.CompResize(Sender: TObject);
begin
  // SetInformationText(True,'CompResize');
  if not(csDestroying in ComponentState)then CreateCompParams;
  // SetInformationText(False,'CompResize');
end;

procedure TDumpBrowser.Refresh;
begin
  // SetInformationText(True,'Refresh');
  FDrGrid.Refresh;
  // SetInformationText(False,'Refresh');
end;

procedure TDumpBrowser.GridParams;
var A: Integer;
begin
  // SetInformationText(True,'GridParams');
  with FDrGrid do
  begin
    DefaultRowHeight:=GetCellHeight;
    RowCount:=GetRowQuantity;
    ColWidths[0]:=GetAddrWidth;
    ColCount:=GetColQuantity;
    A:=(ClientWidth-AddressColWidth)div(ColCount-1)-GridLineWidth;
    if A<0 then A:=0;
    DefaultColWidth:=A;
    ColWidths[0]:=GetAddrWidth;
    TopRow:=2;
    LeftCol:=1;
  end;
  // SetInformationText(False,'GridParams');
end;

procedure TDumpBrowser.CreateCompParams;
var AMax, AMin, APos, WC: Integer;
begin
  // SetInformationText(True,'CreateCompParams');
  GridParams;
  WC:=(WordsCount div (ColCount-1))*(ColCount-1)-1;
  AMax:=Max(1, 1+WC-(ColCount-1)*(VisibleRowCount-1));
  if AMax=1 then FScBar.Visible:=False else FScBar.Visible:=True;
  if (StartAddress div BitsInCell)<AMax then
    AMin:=Max(0, StartAddress div BitsInCell)
  else AMin:=0;
  if not(csDesigning in ComponentState)and(VScrollPos>=AMin)and(VScrollPos<=AMax)then APos:=VScrollPos
  else APos:=AMin;
  SetVScBarParams(APos, AMin, AMax, (ColCount-1)*(VisibleRowCount-1), ColCount-1);
  // SetInformationText(False,'CreateCompParams');
end;

function TDumpBrowser.GetAddrWidth: Integer;
var  S: string;
begin
  // SetInformationText(True,'GetAddrWidth');
  if WordsCount<0 then S:='0'
    else S:=IntToStr(WordsCount);
{$IFDEF HLCCAD}
  S:=SystemExchange(S,10,AddressNotation);
{$ENDIF}
  GetAddrWidth:=Canvas.TextWidth(S)+WidthTab;
  // SetInformationText(False,'GetAddrWidth');
end;

function TDumpBrowser.GetCellHeight: Integer;
begin
  // SetInformationText(True,'GetCellHeight');
  if doAutoHeight in Options
  then Result:=Canvas.TextHeight('1')+HeightTab
  else Result:=RowHeight;
  // SetInformationText(False,'GetCellHeight');
end;

function TDumpBrowser.GetCellWidth: Integer;
var s : string; Count: Integer;
begin
  // SetInformationText(True,'GetCellWidth');
  if not (doAutoWidth in Options) then
    begin
      GetCellWidth:=ColWidth;
      exit;
    end;
  if BitsInCell>1 then Count:=BitsInCell
  else case AddressNotation of
         2 : Count:=10;
         3 : Count:=7;
         4..6 : Count:=4;
       else Count:=3;
       end;
  SetLength(S,Count);
  FillChar(S[1],Count,'1');
{$IFDEF HLCCAD}
  S:=SystemExchange(S,2,DataNotation);
{$ENDIF}
  Result:=Canvas.TextWidth(S)+WidthTab;
  // SetInformationText(False,'GetCellWidth');
end;

function TDumpBrowser.GetColQuantity: Integer;
begin
  // SetInformationText(True,'GetColQuantity');
  if AutoColCount then
   Result:=1+Max(1,(FDrGrid.ClientWidth-AddressColWidth)div(GetCellWidth+GridLineWidth))
  else Result:=ColCount;
  // SetInformationText(False,'GetColQuantity');
end;

function TDumpBrowser.GetRowQuantity: Integer;
begin
  // SetInformationText(True,'GetRowQuantity');
  Result:=2+Max(1,FDrGrid.ClientHeight div(RowHeight-GridLineWidth));
  // SetInformationText(False,'GetRowQuantity');
end;

const Fr : boolean = True;

procedure TDumpBrowser.DoScChange(Sender: TObject);
begin
  // SetInformationText(True,'DoScChange');
  FScBar.Position:=VScrollPos;
  if Fr then Refresh;
  Fr:=False;
  // SetInformationText(False,'DoScChange');
end;

procedure TDumpBrowser.DoScroll(Sender: TObject; ScrollCode: TScrollCode;
  var ScrollPos: Integer);
var Len: Integer;
begin
  // SetInformationText(True,'DoScroll');
  if (ScrollCode=scTrack)and not(doThumbTracking in Options) then Fr:=False
    else Fr:=True;
  if (ScrollCode=scPosition)and not(doThumbTracking in Options) then Refresh;
  if (ScrollCode=scEndScroll) then
  begin
    Len:=Length(CellText(Col,Row));
    if Len=0 then begin Row:=Row-1; Refresh; end;
  end;
  // SetInformationText(False,'DoScroll');
end;

function TDumpBrowser.CellText(ACol, ARow: Integer): string;
var  A: Integer;
begin
  // SetInformationText(True,'CellText');
  Result:='0';
  // Get address
  if ACol=0 then
  begin
    if ARow=0 then begin Result:=' '; exit; end;
    A:=VScrollPos+(ARow-2)*(ColCount-1);
    if A<0 then A:=0;
    Result:=IntToStr(A);
    {$IFDEF HLCCAD}
    Result:=' '+SystemExchange(Result,10,AddressNotation);
    {$ENDIF}
    exit;
  end;
  if ARow=0 then
  begin
    if ACol<1 then Result:='0'
      else Result:=IntToStr(ACol-1);
    {$IFDEF HLCCAD}
    Result:=' '+SystemExchange(Result,10,AddressNotation);
    {$ENDIF}
    exit;
  end;
  // Get data
  A:=VScrollPos+(ARow-2)*(ColCount-1)+ACol-1;
  if A>=WordsCount then A:=-1;
  if (Assigned(FOnRead))and(A>=0) then
  begin
    Result:=FOnRead(A*BitsInCell,BitsInCell);
    {$IFDEF HLCCAD}
    if DataNotation<>2 then Result:=SystemExchange(Result,2,DataNotation);
    {$ENDIF}
  end;
  {$IFDEF HLCCAD}
  if not ZeroVisible then
    Begin
      if OnlyChar('0',PChar(Result),Length(Result)) then Result:=' ';
    End
  else
    Begin
      Result:=RepChar('0',FCharInCell-Length(Result))+Result;
    End;
  {$ENDIF}
  if A<0 then Result:='';
  FSetCellText:=Result;
  if EnumerateType and Assigned(FOnConvert) then Result:=OnConvert(FSetCellText);
  // SetInformationText(False,'CellText');
end;

function TDumpBrowser.CellRect(ACol, ARow: Integer): TRect;
begin
  // SetInformationText(True,'CellRect');
  Result:=FDrGrid.CellRect(ACol, ARow);
  // SetInformationText(False,'CellRect');
end;

procedure TDumpBrowser.MouseToCell(X, Y: Integer; var ACol, ARow: Integer);
begin
  // SetInformationText(True,'MouseToCell');
  FDrGrid.MouseToCell(X, Y, ACol, ARow);
  if ARow>0 then Dec(ARow);
  // SetInformationText(False,'MouseToCell');
end;

procedure TDumpBrowser.Cell3D(Rect: TRect; Color: TColor; Type3D: Integer; Text: string);
begin
  // SetInformationText(True,'Cell');
  FDrGrid.Canvas.Brush.Color:=Color;
  FDrGrid.Canvas.FillRect(Rect);
  if Text<>'' then FDrGrid.Canvas.TextRect(Rect, Rect.Left, Rect.Top, Text);
  DrawEdge(FDrGrid.Canvas.Handle, Rect, Type3D, BF_RIGHT or BF_BOTTOM);
  DrawEdge(FDrGrid.Canvas.Handle, Rect, Type3D, BF_LEFT or BF_TOP);
  // SetInformationText(False,'Cell');
end;

procedure TDumpBrowser.GridDrawCell(Sender: TObject; ACol, ARow: Integer; Rect: TRect;
    State: TGridDrawState);
var  S: string; Len: Integer;
begin
  // SetInformationText(True,'GridDrawCell');
  Inc(Rect.Left,4);
  S:=CellText(ACol,ARow);
  Len:=Length(S);
  if Len=0 then
  begin
    FDrGrid.Canvas.Brush.Color:=FixedColor;
    FDrGrid.Canvas.FillRect(Rect);
    Cell3D(CellRect(ACol,ARow),FixedColor,4,'');
  end
  else FDrGrid.Canvas.TextRect(Rect, Rect.Left, Rect.Top, S);
  // SetInformationText(False,'GridDrawCell');
end;

procedure TDumpBrowser.GridKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
var A: integer;
begin
  // SetInformationText(True,'GridKeyDown');
  if ssCtrl in Shift then
    case Key of
      VK_HOME: begin
                 FindAddress(StartAddress);
               end;
      VK_END: begin
                FindAddress(WordsCount-1);
              end;
      VK_UP: begin
               Row:=Row-1;
             end;
      VK_DOWN: begin
                 Row:=Row+1;
               end;
    end
  else
    case Key of
      VK_NEXT:
               begin
                 A:=VScrollPos+FScBar.LargeChange;
                 if A<=FScBar.Max then begin VScrollPos:=A; Refresh; end
                 else FindAddress(WordsCount-1);
               end;
      VK_PRIOR:
               begin
                 A:=VScrollPos-FScBar.LargeChange;
                 if A>=FScBar.Min then begin VScrollPos:=A; Refresh; end
                 else FindAddress(StartAddress);
               end;
    end;
  // SetInformationText(False,'GridKeyDown');
end;

procedure TDumpBrowser.GridGetEditEvent(Sender: TObject; ACol, ARow: Longint; var Value: string);
Begin
  // SetInformationText(True,'GridGetEditEvent');
  Value:=Self.CellText(aCol,aRow);
  // SetInformationText(False,'GridGetEditEvent');
End;

procedure TDumpBrowser.GridSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
var A, Len: Integer;
  AddrCell: string;
  FirstCell: TRect;
begin
  // SetInformationText(True,'GridSelectCell');
  Len:=Length(CellText(ACol,ARow));
  if Len=0 then CanSelect:=False;
  if not(csDesigning in ComponentState) and CanSelect then
  begin
    A:=VScrollPos+(ARow-2)*(ColCount-1)+ACol-1;
    if A<0 then A:=0;
    AddrCell:=IntToStr(A);
  {$IFDEF HLCCAD}
    AddrCell:=' '+SystemExchange(AddrCell,10,AddressNotation);
  {$ENDIF}
    with FirstCell do
    begin
      Left:=0;
      Top:=0;
      Right:=AddressColWidth;
      Bottom:=RowHeight;
    end;
    Cell3D(FirstCell, FixedColor, 4, AddrCell);
  end;
  if not(CanSelect)and(VScrollPos=FScBar.Max)and(Row=ARow)then
    Col:=WordsCount-(FScBar.Max+(ColCount-1)*(VisibleRowCount-1));
  // SetInformationText(False,'GridSelectCell');
end;

procedure TDumpBrowser.SetCellEditText(Sender: TObject; ACol, ARow: Integer; const Value: String);
Var S : string;
begin
  // SetInformationText(True,'SetCellEditText');
  if Assigned(FOnSetEditText) then FOnSetEditText(Self, ACol, ARow, Value);
  try
    S:=SystemExchange(Value,DataNotation,2);
  except End;
  S:=RepChar('0',BitsInCell-Length(S))+S;
  if (Value=FSetCellText)and(Assigned(FOnWrite)) then
    OnWrite(BitsInCell*(VScrollPos+(ARow-2)*(ColCount-1)+ACol-1), BitsInCell, S);
  FSetCellText:=Value;
  // SetInformationText(False,'SetCellEditText');
end;

procedure TDumpBrowser.SetVScBarParams(APosition, AMinPos, AMaxPos: Integer;
  ALargeChange, ASmallChange: TScrollBarInc);
begin
  // SetInformationText(True,'SetVScBarParams');
  with FScBar do
  begin
    if APosition>=0 then Position:=APosition;
    if AMaxPos>=0 then Max:=AMaxPos;
    if AMinPos>=0 then Min:=AMinPos;
    LargeChange:=ALargeChange;
    SmallChange:=ASmallChange;
  end;
  // SetInformationText(False,'SetVScBarParams');
end;

procedure TDumpBrowser.TopLeftChange(Sender: TObject);
begin
  // SetInformationText(True,'TopLeftChange');
  with FDrGrid do
  begin
    if LeftCol<>FLeftCol then
    begin
      FLeftCol:=LeftCol;
      if Assigned(FOnLeftColChanged) then FOnLeftColChanged(Self);
      Refresh;
    end;
    if TopRow>2 then
    begin
      TopRow:=2;
      if FScBar.Max>=(VScrollPos+ColCount-1)then
      begin
        Fr:=False;
        VScrollPos:=VScrollPos+ColCount-1;
        Refresh;
      end;
      if Row>(1+VisibleRowCount) then Row:=VisibleRowCount+1;
    end;
    if TopRow<2 then
    begin
      TopRow:=2;
      if FScBar.Min<=(VScrollPos+1-ColCount)then
      begin
        Fr:=False;
        VScrollPos:=VScrollPos+1-ColCount;
        Refresh;
      end;
      if Row<2 then Row:=2;
    end;
  end;
  // SetInformationText(False,'TopLeftChange');
end;

function TDumpBrowser.FindAddress(Address: Integer): Boolean;
var I: Integer;
begin
  // SetInformationText(True,'FindAddress');
  Result:=False;
  I:=Address;
  if (I>=FScBar.Min) then
    if (I<=FScBar.Max) then
    begin
      VScrollPos:=I;
      I:=I-VScrollPos;
      Refresh;
      Row:=2;
      Col:=I+1;
      Result:=True;
    end
    else
    if I<WordsCount then
    begin
      VScrollPos:=I;
      I:=I-VScrollPos;
      Refresh;
      Row:=I div (ColCount-1)+2;
      Col:=I mod (ColCount-1)+1;
    end;
  // SetInformationText(False,'FindAddress');
end;

function TDumpBrowser.FindAddressStr(Address: String): Boolean;
var I, Code: Integer;
begin
  // SetInformationText(True,'FindAddressStr');
  Code:=1;
  Result:=False;
 {$IFDEF HLCCAD}
  Val(SystemExchange(Address,AddressNotation,10),I,Code);
 {$ENDIF}
  if Code<>0 then Exit;
  if (I>=FScBar.Min) then
    if (I<=FScBar.Max) then
    begin
      VScrollPos:=I;
      I:=I-VScrollPos;
      Refresh;
      Row:=2;
      Col:=I+1;
      Result:=True;
    end
    else
    if I<WordsCount then
    begin
      VScrollPos:=I;
      I:=I-VScrollPos;
      Refresh;
      Row:=I div (ColCount-1)+2;
      Col:=I mod (ColCount-1)+1;
    end;
  // SetInformationText(False,'FindAddressStr');
end;

function TDumpBrowser.WordsCount: Integer;
begin
  // SetInformationText(True,'WordsCount');
  // SetInformationText(True,'WordsCount '+IntToStr(MemSize)+' '+IntToStr(BitsInCell));
  Result:=MemSize div BitsInCell;
  // SetInformationText(False,'WordsCountEnd');
  // SetInformationText(False,'WordsCount');
end;

procedure TDumpBrowser.DoEnter;
begin
  // SetInformationText(True,'DoEnter');
  inherited;
  FDrGrid.SetFocus;
  // SetInformationText(False,'DoEnter');
end;
{ for property Col }
function TDumpBrowser.GetCol: Integer;
begin
  // SetInformationText(True,'GetCol');
  Result:=FDrGrid.Col;
  // SetInformationText(False,'GetCol');
end;
procedure TDumpBrowser.SetCol(Value: Integer);
begin
  // SetInformationText(True,'SetCol');
  FDrGrid.Col:=Value;
  // SetInformationText(False,'SetCol');
end;
{ for property EditorMode }
function TDumpBrowser.GetEditorMode: Boolean;
begin
  // SetInformationText(True,'GetEditorMode');
  Result:=FDrGrid.EditorMode;
  // SetInformationText(False,'GetEditorMode');
end;
procedure TDumpBrowser.SetEditorMode(Value: Boolean);
begin
  // SetInformationText(True,'SetEditorMode');
  FDrGrid.EditorMode:=Value;
  // SetInformationText(False,'SetEditorMode');
end;
{ for property GridHeight }
function TDumpBrowser.GetGridHeight: Integer;
begin
  // SetInformationText(True,'GetGridHeight');
  Result:=FDrGrid.GridHeight;
  // SetInformationText(False,'GetGridHeight');
end;
{ for property GridWidth }
function TDumpBrowser.GetGridWidth: Integer;
begin
  // SetInformationText(True,'GetGridWidth');
  Result:=FDrGrid.GridHeight;
  // SetInformationText(False,'GetGridWidth');
end;
{ for property LeftCol }
function TDumpBrowser.GetLeftCol: Integer;
begin
  // SetInformationText(True,'GetLeftCol');
  Result:=FDrGrid.LeftCol;
  // SetInformationText(False,'GetLeftCol');
end;
procedure TDumpBrowser.SetLeftCol(Value: Integer);
begin
  // SetInformationText(True,'SetLeftCol');
  FDrGrid.LeftCol:=Value;
  // SetInformationText(False,'SetLeftCol');
end;
{ for property Row }
function TDumpBrowser.GetRow: Integer;
begin
  // SetInformationText(True,'GetRow');
  Result:=FDrGrid.Row;
  // SetInformationText(False,'GetRow');
end;
procedure TDumpBrowser.SetRow(Value: Integer);
begin
  // SetInformationText(True,'SetRow');
  FDrGrid.Row:=Value;
  // SetInformationText(False,'SetRow');
end;
{ for property Selection }
function TDumpBrowser.GetSelection: TGridRect;
begin
  // SetInformationText(True,'GetSelection');
  Result:=FDrGrid.Selection;
  // SetInformationText(False,'GetSelection');
end;
procedure TDumpBrowser.SetSelection(Value: TGridRect);
begin
  // SetInformationText(True,'SetSelection');
  FDrGrid.Selection:=Value;
  // SetInformationText(False,'SetSelection');
end;
{ for property TabStops }
function TDumpBrowser.GetTabStops(Index: Integer): Boolean;
begin
  // SetInformationText(True,'GetTabStops');
  Result:=FDrGrid.TabStops[Index];
  // SetInformationText(False,'GetTabStops');
end;
procedure TDumpBrowser.SetTabStops(Index: Integer; Value: Boolean);
begin
  // SetInformationText(True,'SetTabStops');
  FDrGrid.TabStops[Index]:=Value;
  // SetInformationText(False,'SetTabStops');
end;
{ for property VScrollPos }
function TDumpBrowser.GetVScrollPos: Integer;
begin
  // SetInformationText(True,'GetVScrollPos');
  Result:=(FScBar.Position div (ColCount-1))*(ColCount-1);
  // SetInformationText(False,'GetVScrollPos');
end;
procedure TDumpBrowser.SetVScrollPos(Value: Integer);
begin
  // SetInformationText(True,'SetVScrollPos');
  FScBar.Position:=Value;
  // SetInformationText(False,'SetVScrollPos');
end;
{ for property AddressColWidth }
function TDumpBrowser.GetAddressColWidth: Integer;
begin
  // SetInformationText(True,'GetAddressColWidth');
  Result:=FDrGrid.ColWidths[0];
  // SetInformationText(False,'GetAddressColWidth');
end;
procedure TDumpBrowser.SetAddressColWidth(Value: Integer);
begin
  // SetInformationText(True,'SetAddressColWidth');
  if not (doAutoWidth in Options) then FDrGrid.ColWidths[0]:=Value;
  // SetInformationText(False,'SetAddressColWidth');
end;
{ for property AddressNotation }
function TDumpBrowser.GetAddressNotation : NotationType;
begin
  // SetInformationText(True,'GetAddressNotation');
  Result:=FAddressNotation;
  // SetInformationText(False,'GetAddressNotation');
end;
procedure TDumpBrowser.SetAddressNotation(Value: NotationType);
begin
  // SetInformationText(True,'SetAddressNotation');
  if (Value>1)and(Value<>FAddressNotation) then
  begin
    FAddressNotation:=Value;
    CreateCompParams;
  end;
  // SetInformationText(False,'SetAddressNotation');
end;
{ for property AutoColCount }
procedure TDumpBrowser.SetAutoColCount(Value: Boolean);
begin
  // SetInformationText(True,'SetAutoColCount');
  if Value<>FAutoColCount then
  begin
    FAutoColCount:=Value;
    CreateCompParams;
  end;
  // SetInformationText(False,'SetAutoColCount');
end;
{ for property BitsInCell }
procedure TDumpBrowser.SetBitsInCell(Value: BitsType);
begin
  // SetInformationText(True,'SetBitsInCell');
  if (Value>0)and(Value<>FBitsInCell) then
  begin
    FBitsInCell:=Value;
    FCharInCell:=Length(SystemExchange(RepChar('1',FBitsInCell),2,DataNotation));
    CreateCompParams;
  end;
  // SetInformationText(False,'SetBitsInCell');
end;
{ for property BorderStyle }
function TDumpBrowser.GetBorderStyle: TBorderStyle;
begin
  // SetInformationText(True,'GetBorderStyle');
  Result:=FDrGrid.BorderStyle;
  // SetInformationText(False,'GetBorderStyle');
end;
procedure TDumpBrowser.SetBorderStyle(Value: TBorderStyle);
begin
  // SetInformationText(True,'SetBorderStyle');
  FDrGrid.BorderStyle :=Value;
  // SetInformationText(False,'SetBorderStyle');
end;
{ for property ColCount }
function TDumpBrowser.GetColCount: Integer;
begin
  // SetInformationText(True,'GetColCount');
  Result:=FDrGrid.ColCount;
  // SetInformationText(False,'GetColCount');
end;
procedure TDumpBrowser.SetColCount(Value: Integer);
var A: Integer;
begin
  // SetInformationText(True,'SetColCount');
  if (not AutoColCount)and(Value>1)and(Value<>FDrGrid.ColCount) then
  begin
   A:=(ClientWidth-AddressColWidth)div(WidthTab+GridLineWidth);
   if Value<A then begin FDrGrid.ColCount:=Value; CreateCompParams; end;
  end;
  // SetInformationText(False,'SetColCount');
end;
{ for property ColWidth }
function TDumpBrowser.GetColWidth: Integer;
begin
  // SetInformationText(True,'GetColWidth');
  Result:=FDrGrid.DefaultColWidth;
  // SetInformationText(False,'GetColWidth');
end;
procedure TDumpBrowser.SetColWidth(Value: Integer);
begin
  // SetInformationText(True,'SetColWidth');
  if not (doAutoWidth in Options) and (Value<>ColWidth) then
  begin
    FDrGrid.DefaultColWidth:=Value;
    CreateCompParams;
  end;
  // SetInformationText(False,'SetColWidth');
end;
{ for property DataNotation }
function TDumpBrowser.GetDataNotation : NotationType;
begin
  // SetInformationText(True,'GetDataNotation');
  Result:=FDataNotation;
  // SetInformationText(False,'GetDataNotation');
end;
procedure TDumpBrowser.SetDataNotation(Value: NotationType);
begin
  // SetInformationText(True,'SetDataNotation');
  if (Value>1)and(Value<>FDataNotation) then
  begin
    FDataNotation:=Value;
    FCharInCell:=Length(SystemExchange(RepChar('1',FBitsInCell),2,DataNotation));
    CreateCompParams;
  end;
  // SetInformationText(False,'SetDataNotation');
end;
{ for property EnumerateType }
procedure TDumpBrowser.SetEnumerateType(Value: Boolean);
begin
  // SetInformationText(True,'SetEnumerateType');
  if Value<>FEnumerateType then
  begin
    FEnumerateType:=Value;
    CreateCompParams;
  end;
  // SetInformationText(False,'SetEnumerateType');
end;
{ for property FixedColor }
function TDumpBrowser.GetFixedColor: TColor;
begin
  // SetInformationText(True,'GetFixedColor');
  Result:=FDrGrid.FixedColor;
  // SetInformationText(False,'GetFixedColor');
end;
procedure TDumpBrowser.SetFixedColor(Value: TColor);
begin
  // SetInformationText(True,'SetFixedColor');
  FDrGrid.FixedColor:=Value;
  // SetInformationText(False,'SetFixedColor');
end;
{ for property GridLineWidth }
function TDumpBrowser.GetGridLineWidth: Integer;
begin
  // SetInformationText(True,'GetGridLineWidth');
  Result:=FDrGrid.GridLineWidth;
  // SetInformationText(False,'GetGridLineWidth');
end;
procedure TDumpBrowser.SetGridLineWidth(Value: Integer);
begin
  // SetInformationText(True,'SetGridLineWidth');
  FDrGrid.GridLineWidth:=Value;
  // SetInformationText(False,'SetGridLineWidth');
end;
{ for property MemSize }
procedure TDumpBrowser.SetMemSize(Value: Integer);
begin
  // SetInformationText(True,'SetMemSize');
  if (Value<>FMemSize)and(Value>=0) then
  begin
    FMemSize:=Value;
    CreateCompParams;
  end;
  // SetInformationText(False,'SetMemSize');
end;
{ for property Options }
procedure TDumpBrowser.SetOptions(Value: TDrGridOptions);
 procedure RefreshOptions;
 begin
   if doFixedVertLine in Options
    then FDrGrid.Options:=FDrGrid.Options+[goFixedVertLine]
    else FDrGrid.Options:=FDrGrid.Options-[goFixedVertLine];
   if doFixedHorzLine in Options
    then FDrGrid.Options:=FDrGrid.Options+[goFixedHorzLine]
    else FDrGrid.Options:=FDrGrid.Options-[goFixedHorzLine];
   if doVertLine in Options
    then FDrGrid.Options:=FDrGrid.Options+[goVertLine]
    else FDrGrid.Options:=FDrGrid.Options-[goVertLine];
   if doHorzLine in Options
    then FDrGrid.Options:=FDrGrid.Options+[goHorzLine]
    else FDrGrid.Options:=FDrGrid.Options-[goHorzLine];
   if doAutoHeight in Options then CreateCompParams;
   if doAutoWidth in Options then CreateCompParams;
   if doRangeSelect in Options
    then FDrGrid.Options:=FDrGrid.Options+[goRangeSelect]
    else FDrGrid.Options:=FDrGrid.Options-[goRangeSelect];
   if doDrawFocusSelected in Options
    then FDrGrid.Options:=FDrGrid.Options+[goDrawFocusSelected]
    else FDrGrid.Options:=FDrGrid.Options-[goDrawFocusSelected];
   if doEditing in Options
    then FDrGrid.Options:=FDrGrid.Options+[goEditing]
    else FDrGrid.Options:=FDrGrid.Options-[goEditing];
   if doTabs in Options
    then FDrGrid.Options:=FDrGrid.Options+[goTabs]
    else FDrGrid.Options:=FDrGrid.Options-[goTabs];
   if doAlwaysShowEditor in Options
    then FDrGrid.Options:=FDrGrid.Options+[goAlwaysShowEditor]
    else FDrGrid.Options:=FDrGrid.Options-[goAlwaysShowEditor];
   if doThumbTracking in Options
    then FDrGrid.Options:=FDrGrid.Options+[goThumbTracking]
    else FDrGrid.Options:=FDrGrid.Options-[goThumbTracking];
 end;
begin
  // SetInformationText(True,'SetOptions');
  if FOptions <> Value then
  begin
    FOptions := Value;
    RefreshOptions;
    CreateCompParams;
    Invalidate;
  end;
  // SetInformationText(False,'SetOptions');
end;
{ for property RowCount }
function TDumpBrowser.GetRowCount: Integer;
begin
  // SetInformationText(True,'GetRowCount');
  Result:=FDrGrid.RowCount;
  // SetInformationText(False,'GetRowCount');
end;
{ for property RowHeight }
function TDumpBrowser.GetRowHeight: Integer;
begin
  // SetInformationText(True,'GetRowHeight');
  Result:=FDrGrid.DefaultRowHeight;
  // SetInformationText(False,'GetRowHeight');
end;
procedure TDumpBrowser.SetRowHeight(Value: Integer);
begin
  // SetInformationText(True,'SetRowHeight');
  if not (doAutoHeight in Options) and (Value<>RowHeight)then
  begin
    FDrGrid.DefaultRowHeight:=Value;
    CreateCompParams;
  end;
  // SetInformationText(False,'SetRowHeight');
end;
{ for property StartAddress }
procedure TDumpBrowser.SetStartAddress(Value: Integer);
begin
  // SetInformationText(True,'SetStartAddress');
  if (FStartAddress<>Value)and(Value<MemSize)and(Value>=0) then
  begin
    FStartAddress:=Value;
    CreateCompParams;
    VScrollPos:=FScBar.Min;
    Refresh;
  end;
  // SetInformationText(False,'SetStartAddress');
end;
{ for property VisibleColCount }
function TDumpBrowser.GetVisibleColCount: Integer;
begin
  // SetInformationText(True,'GetVisibleColCount');
  Result:=FDrGrid.VisibleColCount;
  // SetInformationText(False,'GetVisibleColCount');
end;
{ for property VisibleRowCount }
function TDumpBrowser.GetVisibleRowCount: Integer;
begin
  // SetInformationText(True,'GetVisibleRowCount');
  Result:=FDrGrid.VisibleRowCount;
  // SetInformationText(False,'GetVisibleRowCount');
end;
{ for property ZeroVisible }
procedure TDumpBrowser.SetZeroVisible(Value: Boolean);
begin
  // SetInformationText(True,'SetZeroVisible');
  if Value<>FZeroVisible then
  begin
    FZeroVisible:=Value;
    Refresh;
  end;
  // SetInformationText(False,'SetZeroVisible');
end;
{ for event OnGetEditMask }
function TDumpBrowser.GetEditMask: TGetEditEvent;
begin
  // SetInformationText(True,'GetEditMask');
  Result:=FDrGrid.OnGetEditMask;
  // SetInformationText(False,'GetEditMask');
end;
procedure TDumpBrowser.SetEditMask(Value: TGetEditEvent);
begin
  // SetInformationText(True,'SetEditMask');
  FDrGrid.OnGetEditMask:=Value;
  // SetInformationText(False,'SetEditMask');
end;
{ for event OnGetEditText }
function TDumpBrowser.GetEditText: TGetEditEvent;
begin
  // SetInformationText(True,'GetEditText');
  Result:=FDrGrid.OnGetEditText;
  // SetInformationText(False,'GetEditText');
end;
procedure TDumpBrowser.SetEditText(Value: TGetEditEvent);
begin
  // SetInformationText(True,'SetEditText');
  FDrGrid.OnGetEditText:=Value;
  // SetInformationText(False,'SetEditText');
end;
{ for event OnClick }
function TDumpBrowser.GetClick: TNotifyEvent;
begin
  // SetInformationText(True,'GetClick');
  Result:=FDrGrid.OnClick;
  // SetInformationText(False,'GetClick');
end;
procedure TDumpBrowser.SetClick(Value: TNotifyEvent);
begin
  // SetInformationText(True,'SetClick');
  FDrGrid.OnClick:=Value;
  // SetInformationText(False,'SetClick');
end;
{ for event OnDblClick }
function TDumpBrowser.GetDblClick: TNotifyEvent;
begin
  // SetInformationText(True,'GetDblClick');
  Result:=FDrGrid.OnDblClick;
  // SetInformationText(False,'GetDblClick');
end;
procedure TDumpBrowser.SetDblClick(Value: TNotifyEvent);
begin
  // SetInformationText(True,'SetDblClick');
  FDrGrid.OnDblClick:=Value;
  // SetInformationText(False,'SetDblClick');
end;
{ for event OnDragDrop }
function TDumpBrowser.GetDragDrop: TDragDropEvent;
begin
  // SetInformationText(True,'GetDragDrop');
  Result:=FDrGrid.OnDragDrop;
  // SetInformationText(False,'GetDragDrop');
end;
procedure TDumpBrowser.SetDragDrop(Value: TDragDropEvent);
begin
  // SetInformationText(True,'SetDragDrop');
  FDrGrid.OnDragDrop:=Value;
  // SetInformationText(False,'SetDragDrop');
end;
{ for event OnDragOver }
function TDumpBrowser.GetDragOver: TDragOverEvent;
begin
  // SetInformationText(True,'GetDragOver');
  Result:=FDrGrid.OnDragOver;
  // SetInformationText(False,'GetDragOver');
end;
procedure TDumpBrowser.SetDragOver(Value: TDragOverEvent);
begin
  // SetInformationText(True,'SetDragOver');
  FDrGrid.OnDragOver:=Value;
  // SetInformationText(False,'SetDragOver');
end;
{ for event OnEndDrag }
function TDumpBrowser.GetEndDrag: TEndDragEvent;
begin
  // SetInformationText(True,'GetEndDrag');
  Result:=FDrGrid.OnEndDrag;
  // SetInformationText(False,'GetEndDrag');
end;
procedure TDumpBrowser.SetEndDrag(Value: TEndDragEvent);
begin
  // SetInformationText(True,'SetEndDrag');
  FDrGrid.OnEndDrag:=Value;
  // SetInformationText(False,'SetEndDrag');
end;
{ for event OnMouseDown }
function TDumpBrowser.GetMouseDown: TMouseEvent;
begin
  // SetInformationText(True,'GetMouseDown');
  Result:=FDrGrid.OnMouseDown;
  // SetInformationText(False,'GetMouseDown');
end;
procedure TDumpBrowser.SetMouseDown(Value: TMouseEvent);
begin
  // SetInformationText(True,'SetMouseDown');
  FDrGrid.OnMouseDown:=Value;
  // SetInformationText(False,'SetMouseDown');
end;
{ for event OnMouseMove }
function TDumpBrowser.GetMouseMove: TMouseMoveEvent;
begin
  // SetInformationText(True,'GetMouseMove');
  Result:=FDrGrid.OnMouseMove;
  // SetInformationText(False,'GetMouseMove');
end;
procedure TDumpBrowser.SetMouseMove(Value: TMouseMoveEvent);
begin
  // SetInformationText(True,'SetMouseMove');
  FDrGrid.OnMouseMove:=Value;
  // SetInformationText(False,'SetMouseMove');
end;
{ for event OnMouseUp }
function TDumpBrowser.GetMouseUp: TMouseEvent;
begin
  // SetInformationText(True,'GetMouseUp');
  Result:=FDrGrid.OnMouseUp;
  // SetInformationText(False,'GetMouseUp');
end;
procedure TDumpBrowser.SetMouseUp(Value: TMouseEvent);
begin
  // SetInformationText(True,'SetMouseUp');
  FDrGrid.OnMouseUp:=Value;
  // SetInformationText(False,'SetMouseUp');
end;
{ for event OnStartDrag }
function TDumpBrowser.GetStartDrag: TStartDragEvent;
begin
  // SetInformationText(True,'GetStartDrag');
  Result:=FDrGrid.OnStartDrag;
  // SetInformationText(False,'GetStartDrag');
end;
procedure TDumpBrowser.SetStartDrag(Value: TStartDragEvent);
begin
  // SetInformationText(True,'SetStartDrag');
  FDrGrid.OnStartDrag:=Value;
  // SetInformationText(False,'SetStartDrag');
end;

end.

