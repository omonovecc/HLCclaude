unit FormPerformanceView;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, Grids, ExtCtrls, StdCtrls ,systemplus, SchemeModel, Menus,
  IntTypes, PerformanceBase, uHelp;

const
  NowTime       : function : TTimeFormat = nil;
  FieldsCount = 9; // сколько НЕФИКСИРОВАННЫХ (информационных) столбцов

type
  TSortField  = (sfCall, sfCallRel, sfCallRelLoc, sfTime, sfTimeRel, sfTimeRelAll, sfTimeRelLoc, sfPerformance, sfType, sfNone);
  TSortFields = array[0..FieldsCount-1] of TSortField;
  TField = packed record
    Sort: TSortField;
    Hide: boolean;
  end;
  TFields     = array[0..FieldsCount-1] of TField;

const
  // базовое расположение полей (столбцов) в таблице
  StartFields  : TSortFields = (sfCall, sfCallRel, sfCallRelLoc, sfTime, sfTimeRel, sfTimeRelAll, sfTimeRelLoc, sfPerformance, sfType);
  // текст по типу поля - TextField[Ord(TField)]
  TextFields   : array[0..FieldsCount-1] of string = (
    'Вызовов',        '%',      '%лок.',  'Время',        '%',      '%все',    '%лок.', 'Выз./сек.',     'Тип');
  // максимальные значения для столбцов (для определения ширины)
  MaxValues    : array[0..FieldsCount-1] of string = (
    '200.000.000.000', '100.000', '100.000', '99:99:99.999', '100.000', '100.000', '100.000', '2.000.000.000', 'xxxxxxx');
  FieldSizing  : array[0..FieldsCount-1] of integer = (111, 55, 55, 90, 55, 55, 55, 97, 55);

type
  TFormModelPerformanceInfo = class(TForm)
    PageControl: TPageControl;
    TabSheetModels: TTabSheet;
    PanelModelsInfo: TPanel;
    PanelModelsTree: TPanel;
    TreeViewModels: TTreeView;
    Splitter: TSplitter;
    DrawGridLocal: TDrawGrid;
    PopupMenuModels: TPopupMenu;
    MenuShowInternal: TMenuItem;
    MenuShowAfterDot: TMenuItem;
    N4: TMenuItem;
    MenuFresh: TMenuItem;
    N1: TMenuItem;
    M2: TMenuItem;
    M1: TMenuItem;
    M3: TMenuItem;
    M4: TMenuItem;
    M5: TMenuItem;
    M6: TMenuItem;
    M7: TMenuItem;
    M8: TMenuItem;
    M9: TMenuItem;
    MenuZoom: TMenuItem;
    MenuShowTree: TMenuItem;
    MenuOpenScheme: TMenuItem;
    Timer1: TTimer;
    TabSheetGeneral: TTabSheet;
    PanelGeneral: TPanel;
    GeneralGrid: TDrawGrid;
    TabSheetCPU: TTabSheet;
    PanelCPU: TPanel;
    CPUInfoGrid: TStringGrid;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure DrawGridLocalDrawCell(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    procedure TreeViewModelsChange(Sender: TObject; Node: TTreeNode);
    procedure DrawGridLocalMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure TimerUpdateTimer(Sender: TObject);
    procedure DrawGridLocalColumnMoved(Sender: TObject; FromIndex,
      ToIndex: Integer);
    procedure M1Click(Sender: TObject);
    procedure MenuFreshClick(Sender: TObject);
    procedure MenuShowInternalClick(Sender: TObject);
    procedure MenuShowAfterDotClick(Sender: TObject);
    procedure MenuShowTreeClick(Sender: TObject);
    procedure MenuZoomClick(Sender: TObject);
    procedure MenuOpenSchemeClick(Sender: TObject);
    procedure PopupMenuModelsPopup(Sender: TObject);
    procedure DrawGridLocalMouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure Timer1Timer(Sender: TObject);
    procedure GeneralGridDrawCell(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    procedure FormResize(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  public
    Items       : TList; // TSchemeModel, TDLLLinker
    TopScheme,
    Scheme      : TSchemeModel; // текущая отображаемая схема
    WantObject  : pointer;
    Wanted      : TTreeNode;
    SortField   : TSortField;  // по какому полю сортировать
    Fields             : TFields;   // массив полей
    VisibleFieldsCount : integer; // часть может быть не видна
    MouseObject        : TObject;
    // для отрисовки закладки основных (Values[n]='' -> Section)
    Names, Values : TStringList;

    procedure GetWanted(Sender: TObject);
    procedure UpdateInfo;
    function  CreateItemsList(aRoot: TTreeNode; aRecursive: boolean):TList;
    procedure InitDrawGrid(aGrid: TDrawGrid; aList: TList);
    procedure DrawCell(aCanvas: TCanvas; aItems: TList;  aCol,aRow: Integer;   aRect: TRect;   aState: TGridDrawState);
    procedure SetColSize;
    function  ColIndexInFields(aCol : TSortField):integer;
    procedure ExchangeCols(a1,a2: TSortField);
    procedure LoadPhrase;

    procedure InitCPUGrid;
    procedure FreshCPU;
    procedure FreshGeneralGrid;
  end;

var
  FormModelPerformanceInfo: TFormModelPerformanceInfo;

procedure ShowModelPerformanceInfo;

function  TimeFormatToStr(t : TTimeFormat): string;
function  TimeFormatToSec(t : TTimeFormat): integer;
function  TimeFormatToDateTime(aTime: TTimeFormat):TDateTime;
function  DateTimeToTimeFormat(aTime: TDateTime):TTimeFormat;

function  ModelingTime:TTimeFormat; // сколько времени шло моделирование за сеанс

procedure StartTimer;
function  StopTimer:TTimeFormat;

implementation

{$R *.DFM}
uses
  uDesktop,
  ULanguage, Phrase, CorpusModel, ModelingSession, UDebug;

function  ModelingTime:TTimeFormat; // сколько времени шло моделирование за сеанс
begin
  result := DateTimeToTimeFormat(Session.ModelManager.ModeledTime);
end;
  
function TimeFormatToStr(t : TTimeFormat): string;
var
  h,m,s,s1000: integer;
begin
  h := t div (TimeFrequency*60*60);
  t := t mod (TimeFrequency*60*60);

  m := t div (TimeFrequency*60);
  t := t mod (TimeFrequency*60);

  s := t div TimeFrequency;
  t := t mod TimeFrequency;

  s1000 := t div (TimeFrequency div 1000);

  result := IOSL(h,2)+':'+IOSL(m,2)+':'+IOSL(s,2)+'.'+IOSL(s1000,3);
end;

function TimeFormatToSec(t : TTimeFormat): integer;
begin
  result := t div TimeFrequency;
end;

function TimeFormatToDateTime(aTime: TTimeFormat):TDateTime;
var
  Hour, Min, Sec, MSec: Word;
begin
  aTime  := aTime div (TimeFrequency div 1000); // to MSec
  Hour   := aTime div 1000*60*60;
  aTime  := aTime mod 1000*60*60;
  Min    := aTime div 1000*60;
  aTime  := aTime mod 1000*60;
  Sec    := aTime div 1000;
  MSec   := aTime mod 1000;
  result := EncodeTime(Hour, Min, Sec, MSec);
end;

function DateTimeToTimeFormat(aTime: TDateTime):TTimeFormat;
var
  Hour, Min, Sec, MSec: Word;
begin
  DecodeTime(aTime, Hour, Min, Sec, MSec);
  result := ( MSec + Sec*1000 + Min*1000*60 + Hour*1000*60*60 ) * ( TimeFrequency div 1000 );
end;

function cmp_(Item1, Item2: Pointer): Integer;
var
  a: TPerformanceInformedObject absolute Item1;
  b: TPerformanceInformedObject absolute Item2;
begin
  with FormModelPerformanceInfo do
    case SortField of
      sfCall        : result := TPerformanceInformedObject.cmp_call   (a.CallCount, b.CallCount);
      sfCallRel     : result := TPerformanceInformedObject.cmp_percent(a.CallPercent(TopScheme.CallCount), b.CallPercent(TopScheme.CallCount));
      sfCallRelLoc  : result := TPerformanceInformedObject.cmp_percent(a.CallPercent(Scheme.CallCount), b.CallPercent(Scheme.CallCount));
      sfTime        : result := TPerformanceInformedObject.cmp_time   (a.CallTime, b.CallTime);
      sfTimeRel     : result := TPerformanceInformedObject.cmp_percent(a.TimePercent(TopScheme.CallTime), b.TimePercent(TopScheme.CallTime));
      sfTimeRelAll  : result := TPerformanceInformedObject.cmp_percent(a.TimePercent(ModelingTime), b.TimePercent(ModelingTime));
      sfTimeRelLoc  : result := TPerformanceInformedObject.cmp_percent(a.TimePercent(Scheme.CallTime), b.TimePercent(Scheme.CallTime));
      sfPerformance : result := TPerformanceInformedObject.cmp_percent(b.Performance, a.Performance);
      else result := 0;
    end;
end;

//==========================================================================
procedure SchemeToTree(s: TSchemeModel; RootNode: TTreeNode; Tree: TTreeNodes);
var
  i: integer;
  c: TObject;
begin
  if not assigned(s) then exit;
  RootNode := Tree.AddChildObject(RootNode, s.Name, s);
  for i:=0 to s.Corpuses.Count-1 do
    begin
      c := s.Corpuses.list[i];
      if c is TSchemeLinker then SchemeToTree(TSchemeLinker(c).Scheme, RootNode, Tree) else
        if c is TDLLLinker then Tree.AddChildObject(RootNode, TDLLLinker(c).Name, c);
    end;
end;

procedure TFormModelPerformanceInfo.SetColSize;
var i : integer;
begin
  for i:=1 to DrawGridLocal.ColCount-1 do
    DrawGridLocal.ColWidths[i] := FieldSizing[Ord(Fields[i-1].Sort)];
end;

procedure TFormModelPerformanceInfo.FormCreate(Sender: TObject);
var i: integer;
begin
  // general grid
  Names  := TStringList.create;
  Values := TStringList.create;
  FreshGeneralGrid;
  GeneralGrid.RowCount := Names.Count;

  InitCPUGrid;
  LoadPhrase;
  PanelModelsTree.Visible := MenuShowTree.Checked;
  // базовое расположение стобцов
  for i := Low(Fields) to High(Fields) do
    begin
      Fields[i].Sort := StartFields[i];
      Fields[i].Hide := false;
    end;
  TopScheme := Session.Model;
  SetColSize;

  TreeViewModels.Items.BeginUpdate;
  SchemeToTree(Session.Model, nil, TreeViewModels.Items);
  TreeViewModels.Items.EndUpdate;

  SortField  := sfTime;

  Items := CreateItemsList(TreeViewModels.Items.GetFirstNode, MenuShowInternal.Checked);
  InitDrawGrid (DrawGridLocal, Items);

  UpdateInfo; // calculate statistics and show it
  FormResize(Self);
end;

procedure TFormModelPerformanceInfo.FormDestroy(Sender: TObject);
begin
  Items.Free;
  FormModelPerformanceInfo := nil;
  Names.Free;
  Values.Free;
end;

procedure ShowModelPerformanceInfo;
begin
  if not Assigned(Session) then exit;
  if not assigned(FormModelPerformanceInfo) then
    Application.CreateForm(TFormModelPerformanceInfo, FormModelPerformanceInfo);
  ShowWindow(FormModelPerformanceInfo);
end;

procedure ResortList(Items: TList);
var i : integer;
begin
  for i:=0 to Items.Count-2 do
    if cmp_(Items.list[i], Items.list[i+1])=1 then
      begin
        Items.Sort(cmp_);
        exit;
      end;
end;

procedure TFormModelPerformanceInfo.UpdateInfo;
begin
  if Assigned(Session) then Session.MakePerformanceInfo else exit;
  if SortField = sfNone then exit;
  ResortList(Items);
  DrawGridLocal.Invalidate;
end;

procedure TFormModelPerformanceInfo.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

function Separate(s: string; c: char):string; // разделяет разряды
var
  i, j, l : integer;
begin
  l := length(s);
  i := l mod 3;
  if i<l then
    begin
      result := copy(s,1,i) + c;
      inc(i);
      for j := 0 to l div 3 - 2 do
        result := result + copy(s, i + j*3, 3) + c;
      if l div 3>0 then result := result + copy(s, i + ((l div 3)-1)*3, 3);
    end
  else result := copy(s,1,i);
end;

function StrDbl(const N : double; ShowAfterDot : boolean):string;
begin
  if ShowAfterDot then Str(N:10:3, Result) else Str(N:10:0, result);
end;

procedure TFormModelPerformanceInfo.DrawCell(aCanvas: TCanvas; aItems: TList; aCol,aRow: Integer;   aRect: TRect;   aState: TGridDrawState);
var s : string;
begin
  s := '';
  if aRow=0 then if aCol = 0 then s := Ph(phmpvUp) else s:=TextFields[Ord(Fields[aCol-1].Sort)] else
    if aCol=0 then s := ios(aRow)+': '+TPerformanceInformedObject(aItems[aRow-1]).PIOname else
      begin
        case Fields[aCol-1].Sort of
          sfCall        : s := Separate(int64tostr(TPerformanceInformedObject(aItems[aRow-1]).CallCount), ' ');
          sfCallRel     : s := StrDbl(TPerformanceInformedObject(aItems[aRow-1]).CallPercent(TopScheme.CallCount), MenuShowAfterDot.Checked);
          sfCallRelLoc  : s := StrDbl(TPerformanceInformedObject(aItems[aRow-1]).CallPercent(Scheme.CallCount), MenuShowAfterDot.Checked);
          sfTime        : s := TimeFormatToStr(TPerformanceInformedObject(aItems[aRow-1]).CallTime);
          sfTimeRel     : s := StrDbl(TPerformanceInformedObject(aItems[aRow-1]).TimePercent(TopScheme.CallTime), MenuShowAfterDot.Checked);
          sfTimeRelAll  : s := StrDbl(TPerformanceInformedObject(aItems[aRow-1]).TimePercent(ModelingTime), MenuShowAfterDot.Checked);
          sfTimeRelLoc  : s := StrDbl(TPerformanceInformedObject(aItems[aRow-1]).TimePercent(Scheme.CallTime), MenuShowAfterDot.Checked);
          sfPerformance : with TPerformanceInformedObject(aItems[aRow-1]) do if Performance<0 then s:='-' else Str(Performance:10:0,s);
          sfType        : if TObject(aitems.list[aRow-1]) is TDLLLinker then s := Ph(phmpvModel) else s := Ph(phmpvScheme);
        end;
        s := ChangeLength(s, length(maxValues[Ord(Fields[aCol-1].Sort)]), false);
      end;
  if (aRow>0) or (aCol<1) then aCanvas.Font.Style := [] else
    if Fields[aCol-1].Sort=SortField then aCanvas.Font.Style := [fsBold] else aCanvas.Font.Style := [];
  aCanvas.TextOut(aRect.Left+2, aRect.Top+1, s);
end;

function  TFormModelPerformanceInfo.CreateItemsList(aRoot: TTreeNode; aRecursive: boolean):TList;

  procedure AddSchemeContents(aScheme: TSchemeModel; aList: TList; aRecursive: boolean);
  var
    i : integer;
    c : TCorpusModel;
  begin
    for i := 0 to aScheme.Corpuses.count-1 do
      begin
        c := aScheme.Corpuses.list[i];
        if c is TDLLLinker then Result.Add(c) else
          if c is TSchemeLinker then
            if Assigned(TSchemeLinker(c).scheme) then
              begin
                Result.Add(TSchemeLinker(c).scheme);
                if aRecursive then AddSchemeContents(TSchemeLinker(c).scheme, aList, aRecursive);
              end;
      end;
  end;

begin
  MouseObject := nil;
  result  := TList.create;
  Scheme  := TSchemeModel(aRoot.data);
  result.add(Scheme);
  AddSchemeContents(aRoot.data, Result, aRecursive);
end;

procedure TFormModelPerformanceInfo.InitDrawGrid(aGrid: TDrawGrid; aList: TList);
begin
  aGrid.RowCount     := aList.Count + 1;
end;

procedure TFormModelPerformanceInfo.DrawGridLocalDrawCell(Sender: TObject;
  ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
begin
  DrawCell(TDrawGrid(Sender).Canvas, Items, aCol, aRow, Rect, State);
end;

procedure TFormModelPerformanceInfo.TreeViewModelsChange(Sender: TObject; Node: TTreeNode);
begin
  if not (TObject(Node.data) is TSchemeModel) then exit;
  Items.free;
  Items := CreateItemsList(Node, MenuShowInternal.Checked);
  InitDrawGrid (DrawGridLocal, Items);
  UpdateInfo;
end;

procedure TFormModelPerformanceInfo.GetWanted(Sender: TObject);
begin
  if TTreeNode(Sender).Data=WantObject then Wanted := TTreeNode(Sender);
end;

procedure TFormModelPerformanceInfo.DrawGridLocalMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  Col,Row : integer;
begin
  DrawGridLocal.MouseToCell(x,y, Col, Row);
  if Button<>mbLeft then
    begin
      exit;
      if (Col<>0) or (Row<1) then exit;
      if TObject(Items[Row-1]) is TSchemeModel then
        ShowWindow(OpenDebugWindow(TSchemeModel(Items[Row-1])));
      exit;
    end;
  // Sort type changing
  if (Row=0) and (Col>0) and (Col<FieldsCount) then
    if (Fields[Col-1].Sort<>SortField) then
      begin
        SortField := Fields[Col-1].Sort;
        ResortList(Items);    // sort list
        UpdateInfo;
      end;
  // Click on scheme -> go to scheme
  if (Col=0) and (Row>0) then
    if (TObject(Items.list[Row-1]) is TSchemeModel) then
      begin
        WantObject := Items.list[Row-1];
        Wanted     := nil;
        ForEachNodes(TreeViewModels.Items, GetWanted);
        TreeViewModels.Selected := Wanted;
      end;
  // pop to previous level
  if (Col=0) and (Row=0) and Assigned(TreeViewModels.Selected) then //go to TOP
    if Assigned(TreeViewModels.Selected.Parent) then
      TreeViewModels.Selected := TreeViewModels.Selected.Parent;
end;

procedure TFormModelPerformanceInfo.TimerUpdateTimer(Sender: TObject);
begin
  UpdateInfo;
end;

procedure TFormModelPerformanceInfo.DrawGridLocalColumnMoved(Sender: TObject; FromIndex, ToIndex: Integer);
var
  p : TField;
  i : integer;
begin
  dec(ToIndex);
  dec(FromIndex);
  p := Fields[FromIndex];
  // split
  for i:=FromIndex to FieldsCount-2 do
    Fields[i] := Fields[i+1];
  // clear new position
  for i := FieldsCount-1 downto ToIndex+1 do
    Fields[i] := Fields[i-1];
  Fields[ToIndex] := p;
  SetColSize;
  DrawGridLocal.Invalidate;
end;

function TFormModelPerformanceInfo.ColIndexInFields(aCol : TSortField):integer;
var
  i : integer;
begin
  for i:=Low(Fields) to High(Fields) do
    if Fields[i].Sort=aCol then
      begin
        result := i;
        exit;
      end;
  result := -1;
end;

procedure TFormModelPerformanceInfo.ExchangeCols(a1,a2: TSortField);
var
  p   : TField;
  i,j : integer;
begin
  i := ColIndexInFields(a1);
  j := ColIndexInFields(a2);
  p := Fields[i]; Fields[i] := Fields[j]; Fields[j] := p;
end;

procedure TFormModelPerformanceInfo.M1Click(Sender: TObject);
var
  i,n : integer;
  f : TField;
begin
  with TMenuItem(Sender) do
    begin
      Checked := not Checked;
      if checked then // явить нового стобца.
        begin
          ExchangeCols(Fields[DrawGridLocal.ColCount-1].sort, StartFields[Tag]);
          SetColSize;
          DrawGridLocal.ColCount := DrawGridLocal.ColCount + 1;
        end
      else
        begin // прибить столбец
          n := ColIndexInFields(StartFields[Tag]);
          f := Fields[n];
          for i := n to DrawGridLocal.ColCount-3 do
            Fields[i] := Fields[i+1];
          Fields[DrawGridLocal.ColCount-2] := f;
          SetColSize;
          DrawGridLocal.ColCount := DrawGridLocal.ColCount - 1;
        end;
    end;
  DrawGridLocal.Invalidate;
end;

procedure TFormModelPerformanceInfo.MenuFreshClick(Sender: TObject);
begin
  UpdateInfo;
end;

procedure TFormModelPerformanceInfo.MenuShowInternalClick(Sender: TObject);
begin
  with sender as TMenuItem do Checked := not Checked;
  Items.free;
  Items := CreateItemsList(TreeViewModels.Items.GetFirstNode, TMenuItem(Sender).Checked);
  DrawGridLocal.RowCount := Items.Count + 1;
  UpdateInfo;
end;

procedure TFormModelPerformanceInfo.MenuShowAfterDotClick(Sender: TObject);
begin
  with sender as TMenuItem do Checked := not Checked;
  UpdateInfo;
end;

procedure TFormModelPerformanceInfo.MenuShowTreeClick(Sender: TObject);
begin
  with Sender as TMenuItem do
    begin
      checked := not checked;
      PanelModelsTree.Visible := MenuShowTree.Checked;
    end;
end;

procedure TFormModelPerformanceInfo.MenuZoomClick(Sender: TObject);
begin
  if WindowState=wsMaximized then WindowState := wsNormal else WindowState := wsMAximized;
end;

procedure TFormModelPerformanceInfo.MenuOpenSchemeClick(Sender: TObject);
begin
  ShowWindow(OpenDebugWindow(TSchemeModel(MouseObject)));
end;

procedure TFormModelPerformanceInfo.PopupMenuModelsPopup(Sender: TObject);
begin
//  if Assigned(MouseObject) then N5.Enabled := MouseObject is TSchemeModel else N5.Enabled := false;
end;

procedure TFormModelPerformanceInfo.DrawGridLocalMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
var Col,Row: integer;
begin
  DrawGridLocal.MouseToCell(x,y, Col, Row);
  if (Col=0) and (Row>0) then MouseObject := Items[Row-1] else MouseObject := nil;
end;

procedure TFormModelPerformanceInfo.LoadPhrase;
begin
  if Not IsLanguageLoaded then Exit;
                     Caption:=Ph(phmpvCaption);
  TabSheetModels    .Caption:=Ph(phmpvModels);
  TextFields             [0]:=Ph(phmpvCalling);
  TextFields             [2]:=Ph(phmpvLocal);
  TextFields             [3]:=Ph(phmpvTime);
  TextFields             [5]:=Ph(phmpvAll);
  TextFields             [6]:=Ph(phmpvLocal);
  TextFields             [7]:=Ph(phmpvCallSec);
  TextFields             [8]:=Ph(phmpvType);
  DrawGridLocal.ReFresh;

  TabSheetGeneral   .Caption:=Ph(phmpvGeneral);
  TabSheetCPU       .Caption:=Ph(phmpvCPU);

  MenuShowInternal  .Caption:=Ph(phmpvShowInternal);
  MenuShowAfterDot  .Caption:=Ph(phmpvShowFractional);
  MenuShowTree      .Caption:=Ph(phmpvShowTree);
  MenuZoom          .Caption:=Ph(phmpvZoom);
  MenuFresh         .Caption:=Ph(phmpvUpdate);
  MenuOpenScheme    .Caption:=Ph(phmpvOpenScheme);
  M1                .Caption:=Ph(phmpvNumberOfCalling);
  M2                .Caption:=Ph(phmpvCallingInPercent);
  M3                .Caption:=Ph(phmpvCallingInPercentLocal);
  M4                .Caption:=Ph(phmpvTimeOfPerformances);
  M5                .Caption:=Ph(phmpvTimeOfPerformancesInPercent);
  M6                .Caption:=Ph(phmpvTimeOfPerformancesInpercentfromsession);
  M7                .Caption:=Ph(phmpvTimeofperformancesinpercentlocal);
  M8                .Caption:=Ph(phmpvProductionofcallingSecond);
  M9                .Caption:=Ph(phmpvTypeOfElement);

  FreshGeneralGrid;
end;

// CPUInfoGrid.Objects[0, 1..CPUInfoGrid.RowCount-1] - TDLLLinker
procedure TFormModelPerformanceInfo.InitCPUGrid;
var i,n: integer;
begin
  n := 0;
  for i:=0 to Session.Corpuses.Count-1 do
    if TCorpusModel(Session.Corpuses.List[i]).ModelType=mtDLL then
      with TDLLLinker(Session.Corpuses.List[i]) do
        if Enabled and (ModelOptions and flCPU<>0) then inc(n);
  CPUInfoGrid.RowCount := n + 1;
  TabSheetCPU.Enabled  := n>0;
  n := 0;
  for i:=0 to Session.Corpuses.Count-1 do
    if TCorpusModel(Session.Corpuses.List[i]).ModelType=mtDLL then
      with TDLLLinker(Session.Corpuses.List[i]) do
        if Enabled and (ModelOptions and flCPU<>0) then
          begin
            inc(n);
            CPUInfoGrid.Objects[0,n] := Session.Corpuses.List[i];
            CPUInfoGrid.Cells[0,n]   := Name;
          end;
  CPUInfoGrid.Cells[0,0] := Ph(phmpvCPU);
  CPUInfoGrid.Cells[1,0] := Ph(phmfpInstrSec);
  CPUInfoGrid.Cells[2,0] := Ph(phmfpInstr);
  CPUInfoGrid.Cells[3,0] := 'CPS';
  FreshCPU;
end;

// вычисляет стандартное время в миллисекунды. Медленная - жуть. Но работает везде.
// Frequency = 1000
function x86Time:TTimeFormat;
begin
  pcomp(@result)^ := TimeStampToMSecs(DateTimeToTimeStamp(Time));
end;

// снимает время со счетчика с высоким разрешением
// Frequency = QueryPErformanceFrequency
function PentiumTime:TTimeFormat;
begin
  QueryPerformanceCounter(Result);
end;

function TimeDiff(const aStartTime, aStopTime: TTimeFormat):TTimeFormat;
begin
  if aStartTime<aStopTime then result := aStopTime-aStartTime else
    result := (High(TTimeFormat) - aStopTime) + aStartTime;
end;

function NowTimeDiff(const aStartTime: TTimeFormat):TTimeFormat;
begin
  result := NowTime - aStartTime;
  if result<0 then
    inc(Result, High(TTimeFormat));
end;

const
  IntTime: TTimeFormat = 0;

procedure StartTimer; begin IntTime := NowTime; end;

function StopTimer:TTimeFormat;
begin
  result := NowTime - IntTime;
  if result<0 then
    inc(Result, High(TTimeFormat));
end;

procedure InstallTimer;
begin
  if PentiumTime<>0 then begin
    NowTime := PentiumTime;
    QueryPerformanceFrequency(TimeFrequency);
    exit;
  end;
  NowTime       := x86Time;
  TimeFrequency := 1000;
end;

procedure TFormModelPerformanceInfo.FreshCPU;
var
  i,n : integer;
  m   : TDLLLinker;
  t   : TTimeFormat;
begin
  for i:=1 to CPUInfoGrid.RowCount-1 do
    begin
      m := TDLLLinker(CPUInfoGrid.Objects[0,i]);
      n := m.Model.GetExecutedInstructionCount;
      t := DateTimeToTimeFormat(Session.ModelManager.ModeledTime);
      { TODO : 
надо еще столбец - производительность модели в опер/сек
 (т.е. инструкций/время работы ТОЛЬКО этой модели) }
      if (t=0) or (n=0) then
        CPUInfoGrid.Cells[1,i] := '-'
      else
        CPUInfoGrid.Cells[1,i] := IntToStr(Round((n*TimeFrequency)/t));
      CPUInfoGrid.Cells[2,i]   := IntToStr(n);

      if m.CallTime<>0 then
        CPUInfoGrid.Cells[3,i]   := IntToStr(n*TimeFrequency div m.CallTime)
      else
        CPUInfoGrid.Cells[3,i]   := '-';
    end;
end;

procedure TFormModelPerformanceInfo.Timer1Timer(Sender: TObject);
begin
  FreshCPU;
  UpdateInfo;
  FreshGeneralGrid;
  GeneralGrid.Refresh;
end;

procedure TFormModelPerformanceInfo.FreshGeneralGrid;

  procedure Init;                               begin Names.Clear;      Values.clear;      end;
  procedure Add       (aName, aValue : string); begin Names.Add(aName); Values.Add(aValue); end;
  procedure AddSection(aName         : string); begin Add(aName, '');                       end;

  function D3(s: string):string;
  var i,n: integer;
  begin
    if length(s)<4 then begin result := s; exit; end;
    n := (length(s) mod 3) + 1;
    result := copy(s,1,n-1);
    for i:=0 to (length(s) div 3) - 1 do
      result := result + ' ' + copy(s,n+3*i,3);
  end;

  function RealToStr(a: double):string;
  var n: integer;
  begin
    Str(a:10:0, result);
    n := pos('.',result);
    if n<1 then result := D3(result) else
      result := D3(copy(result, 1, n-1)) + copy(result, n, high(integer));
    result := TrimLeft(result);  
  end;

  function Performance(rt: TTimeFormat; mt: TTime):double;
  begin
    if mt<>0 then
      result := ( (rt*1000000000000.0) / TimeFrequency )/mt
    else
      result := 0;
  end;

var s : string;
begin
  Init;
  AddSection(Ph(phmfpRealTime));
  Add(Ph(phmfpSession)  ,sysutils.TimeToStr(Now - Session.StartTime)); // сеанс
  Add(Ph(phmfpModeling) ,TimeFormatToStr(ModelingTime)); // сеанс

  AddSection(Ph(phmfpModelingTime));
  Add(Ph(phmfpCurrent)      ,systemplus.TimeToStr(Session.ModelManager.Time)+' ps');
  Add(Ph(phmfpRealModeling) ,realToStr((Performance(ModelingTime, Session.ModelManager.Time))));

  AddSection(Ph(phmfpEvents));
  Add(Ph(phmfpAll)       ,RealToStr(Session.ModelManager.Executed));
  if Session.ModelManager.Time=0 then s :='0' else Str(Session.ModelManager.Executed/(Session.ModelManager.Time*1000000000):5:10,s);
  Add(Ph(phmfpInModSec)  ,s);
  if ModelingTime=0 then s := '0' else s:= RealToStr(Session.ModelManager.Executed/(ModelingTime/TimeFrequency));
  Add(Ph(phmfpInRealSec) ,s);

  AddSection(Ph(phmfpWidthOfFlowOfEvents));
  Add(Ph(phmfpMaximum) ,ios(Session.ModelManager.Models.Width));

  AddSection(Ph(phmpvSchemeInfo));
  Add(Ph(phmpvPackages),IntToStr(Session.Corpuses.Count));
end;

procedure TFormModelPerformanceInfo.GeneralGridDrawCell(Sender: TObject;
  ACol, ARow: Integer; Rect: TRect; State: TGridDrawState);
var
  c : TCanvas;
const
  SectionColor   = clWhite;
  SectionBkColor = clInActiveCaption;
  ValueColor     = clWindowText;
  ValueBkColor   = clWindow;
  GridColor      = clInActiveCaption; 
begin
  if aRow>Names.Count-1 then exit else c := GeneralGrid.Canvas;;
  if Values[aRow] = '' then // Section
    begin
      c.Brush.Color := SectionBkColor;
      c.FillRect(Rect);
      c.Font.Color  := SectionColor;
      if aCol = 0 then c.TextOut(Rect.Left+3, Rect.Top+2, Names[aRow]);
      exit;
    end;
  c.Brush.Color := ValueBkColor;
  c.FillRect(Rect);
  c.Font.Color  := ValueColor;
  if aCol = 0 then c.TextOut(Rect.Left+3, Rect.Top+2, Names[aRow]) else
    begin
      c.TextOut(Rect.Left+3, Rect.Top+2, Values[aRow]);
      c.MoveTo(rect.Left, rect.Top);
      c.Pen.Color := GridColor;
      c.LineTo(rect.Left, Rect.Bottom);
    end;
{  if aRow>0 then
    if Values[aRow-1]<>'' then
      begin
        c.MoveTo(rect.Left, rect.Top);
        c.Pen.Color := GridColor;
        c.LineTo(rect.Right, Rect.Top);
      end;}
end;

procedure TFormModelPerformanceInfo.FormResize(Sender: TObject);
var i,j : integer;
begin
  j := 0;
  for i:=1 to CPUInfoGrid.ColCount-1 do inc(j,CPUInfoGrid.ColWidths[i]);
  CPUInfoGrid.ColWidths[0] := CPUInfoGrid.ClientWidth-j-(1+CPUInfoGrid.ColCount)*CPUInfoGrid.GridLineWidth;
  GeneralGrid.ColWidths[0] := GeneralGrid.ClientWidth-GeneralGrid.ColWidths[1]-3*GeneralGrid.GridLineWidth;
end;

function TFormModelPerformanceInfo.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  StartHelp(HelpFile);
  CallHelp := False;
  result := True;
end;

initialization
  InstallTimer;

end.
