// -1 не устанавливалось
// -2 больше значений нет
unit HistoryGrid;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Grids, EditDelay, StdCtrls, Math, LongScrollBar, UValueView,
  GroupHistoryGrid;

Type
  THistoryGrid = class(TCustomGrid)
  private
    FOnColumnMoved    : TMovedEvent;
    FOnGetEditMask    : TGetEditEvent;
    FOnGetEditText    : TGetEditEvent;
    FOnRowMoved       : TMovedEvent;
    FOnSelectCell     : TSelectCellEvent;
    FOnSetEditText    : TSetEditEvent;
    FOnTopLeftChanged : TNotifyEvent;
    // Self
    FTopTime          : comp;   // From this time
    FMaxTime          : comp;   // Max enabled time
    FValues           : string;  // Enables char
    FContacts         : TList;
    FCharWidth        : integer; // Width of char
    FNormalItemColor,FSelectItemColor : TColor;
    FTimeList         : TList;
    FMaxCount         : integer; // Max rows
    FRem              : integer;
    FLock             : integer;
    FVS               : TLongScrollBar;

    FNeedCheckName    : boolean;
    GH                : TGroupHistoryGrid;

    Function  GetCount : integer;
    Function  GetContacts(Index : integer) : TBaseView;
    Function  GetTimes(aRow : integer) : comp;
    Function  GetCharWidth : integer;
    Procedure SetRem(aRem : integer);
    Procedure SetTopTime(T : comp);
    Procedure SetMaxTime(T : TTime);
    Procedure SetVS(S : TLongScrollBar);
  protected
    Procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure ColumnMoved(FromIndex, ToIndex: Longint); override;
    procedure DrawCell(ACol, ARow: Longint; ARect: TRect; AState: TGridDrawState); override;
    function  GetEditMask(ACol, ARow: Longint): string; override;
    function  GetEditText(ACol, ARow: Longint): string; override;
    procedure RowMoved(FromIndex, ToIndex: Longint); override;
    function  SelectCell(ACol, ARow: Longint): Boolean; override;
    procedure SetEditText(ACol, ARow: Longint; const Value: string); override;
    procedure TopLeftChanged; override;
    Function  GetSelected : TBaseView;
    Function  GetSelectedTime : TTime;
    Procedure OnScrollEvent(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
  public
    // Self methods
    Procedure Lock;
    Procedure UnLock;
    Procedure AddContacts(List : TList);
    Procedure Clear;
    Procedure Fresh; // Обновить (перерисовать)
    Function  GetContactAt(X,Y : integer) : integer; // Получить номер контакта по позицям мыши
    Constructor Create(AOwner: TComponent); override;
    Destructor  Destroy; override;
    Procedure   Loaded; override;

    property Count : integer read GetCount; // Кол-во контактов
    property Contacts[Index : integer] : TBaseView read GetContacts;
    property Times[aRow : integer] : comp read GetTimes;
    property CharWidth : integer read GetCharWidth;
    property MaxTime : comp read FMaxTime write SetMaxTime;
    property TopTime : comp read FTopTime write SetTopTime;
    property NeedCheckName : boolean read FNeedCheckName write FNeedCheckName;

    property Selected : TBaseView read GetSelected;
    property SelectedTime : TTime read GetSelectedTime;

    // Standard methods
    function  CellRect(ACol, ARow: Longint): TRect;
    procedure MouseToCell(X, Y: Integer; var ACol, ARow: Longint);
    property Canvas;
    property Col;
    property ColWidths;
    property EditorMode;
    property GridHeight;
    property GridWidth;
    property LeftCol;
    property Selection;
    property Row;
    property RowHeights;
    property TabStops;
    property TopRow;
  published
    // Self
    property NormalItemColor : TColor read FNormalItemColor write FNormalItemColor;
    property SelectItemColor : TColor read FSelectItemColor write FSelectItemColor;
    property Values : string read FValues write FValues;
    property Rem : integer read FRem write SetRem;
    property VScrollBar : TLongScrollBar read FVS write SetVS;
    // Standard
    property Align;
    property BorderStyle;
    property Color;
    //property ColCount;
    property Ctl3D;
//    property DefaultColWidth;
//    property DefaultRowHeight;
//    property DefaultDrawing;
    property DragCursor;
    property DragMode;
    property Enabled;
    property FixedColor;
    //property FixedCols;
    //property RowCount;
    //property FixedRows;
    property Font;
    property GridLineWidth;
    //property Options;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    //property ScrollBars;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    //property VisibleColCount;
    //property VisibleRowCount;
    property OnClick;
    property OnColumnMoved: TMovedEvent read FOnColumnMoved write FOnColumnMoved;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
//    property OnGetEditMask: TGetEditEvent read FOnGetEditMask write FOnGetEditMask;
//    property OnGetEditText: TGetEditEvent read FOnGetEditText write FOnGetEditText;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
//    property OnRowMoved: TMovedEvent read FOnRowMoved write FOnRowMoved;
    property OnSelectCell: TSelectCellEvent read FOnSelectCell write FOnSelectCell;
//    property OnSetEditText: TSetEditEvent read FOnSetEditText write FOnSetEditText;
    property OnStartDrag;
    property OnTopLeftChanged: TNotifyEvent read FOnTopLeftChanged write FOnTopLeftChanged;
  end;

procedure Register;

implementation

Procedure SetInformationText(S : string);
Const
  SSS : string = #13#10;
Begin
  try
    With TFileStream.Create('D:\1.inf',fmOpenReadWrite) do
      try
        Position:=Size;
        Write(SSS[1],2);
        Write(S[1],Length(S));
      finally
        Free;
      End;
  except
    TFileStream.Create('D:\1.inf',fmCreate).Free;
    SetInformationText(S);
  End;
End;

////////////////// THistoryGrid ////////////////
Constructor THistoryGrid.Create(AOwner: TComponent);
Begin
  //SetInformationText('Create');
  Inherited Create(AOwner);
  ColCount:=0;
  RowCount:=0;
  FContacts:=TList.Create;
  FTimeList:=TList.Create;
  FNormalItemColor:=clBlack;
  FSelectItemColor:=clRed;
  FRem:=0;
  ScrollBars:=ssHorizontal;
  Options:=[goFixedHorzLine,goFixedVertLine,
    goVertLine,goHorzLine,goColMoving];
  GH:=TGroupHistoryGrid.Create;
  //SetInformationText('Create end');
End;

Procedure  THistoryGrid.Loaded;
Begin
  Inherited;
  DefaultRowHeight:=-Font.Height+2;
  Fresh;
End;

Destructor  THistoryGrid.Destroy;
Begin
  GH.Free;
  FContacts.Free;
  FTimeList.Free;
  Inherited;
End;

Procedure THistoryGrid.SetVS(S : TLongScrollBar);
Begin
  FVS:=S;
  if Assigned(VScrollBar) then
    VScrollBar.OnScroll:=OnScrollEvent;
End;

Procedure THistoryGrid.SetMaxTime(T : TTime);
Begin
  FMaxTime:=T;
  if Assigned(VScrollBar) then
    VScrollBar.SetLongParams(FTopTime,0,FMaxTime);
  Fresh;
End;

Procedure   THistoryGrid.OnScrollEvent(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
var
  Key: Word;
  Shift: TShiftState;
Begin
  Key:=0; Shift:=[];
  Case ScrollCode of
    scLineUp    : begin Key:=VK_UP; Shift:=[ssShift]; end;
    scLineDown  : begin Key:=VK_DOWN; Shift:=[ssShift]; end;
    scPageUp    : Key:=VK_PRIOR;
    scPageDown  : Key:=VK_NEXT;
    scPosition  : TopTime:=VScrollBar.LongPosition;    // User positioned the thumb tab and released it.
    scTrack     : TopTime:=VScrollBar.LongPosition;    // User is moving the thumb tab.
    scTop       : begin Key:=VK_PRIOR; Shift:=[ssCtrl]; end;
    scBottom    : begin Key:=VK_NEXT; Shift:=[ssCtrl]; end;
    scEndScroll : ; // User finished moving the thumb tab on the scroll bar;
  End;
  KeyDown(Key,Shift);
End;

Procedure THistoryGrid.SetRem(aRem : integer);
Begin
  if FRem=aRem then Exit;
  FRem:=aRem;
  Fresh;
End;

Procedure THistoryGrid.SetTopTime(T : comp);
Begin
  FTopTime:=T;
  if Assigned(VScrollBar) then VScrollBar.SetLongParams(T,0,FMaxTime);
  Fresh;
End;

Function THistoryGrid.GetCount : integer;
Begin
  Result:=FContacts.Count;
End;

Function THistoryGrid.GetContacts(Index : integer) : TBaseView;
Begin
  if (Index<0) or (Index>=FContacts.Count) then Result:=nil
    else Result:=FContacts[Index];
End;

Function  THistoryGrid.GetTimes(aRow : integer) : comp;
Begin
  Result:=GH.Times[aRow];
End;

Procedure THistoryGrid.Lock;
Begin
  Inc(FLock);
End;

Procedure THistoryGrid.UnLock;
Begin
  if FLock=0 then Exit;
  Dec(FLock);
  if FLock=0 then Fresh;
End;

Procedure THistoryGrid.AddContacts(List : TList);
Var I : integer;
Begin
  For I:=0 to List.Count-1 do FContacts.Add(List[I]);
  Fresh;
End;

Procedure THistoryGrid.Clear;
Begin
  FContacts.Clear;
  Fresh;
End;

Function  THistoryGrid.GetContactAt(X,Y : integer) : integer; // Получить номер контакта по позицям мыши
Var I : integer;
Begin
  //SetInformationText('GetAt');
  MouseToCell(X,Y,I,Result);
  if Result>0 then Dec(Result) else Result:=-1;
  //SetInformationText('GetAt end');
End;

Function  THistoryGrid.GetCharWidth : integer;
Var I,J : integer;
Begin
  //SetInformationText('GetCharWidth');
  Result:=FCharWidth;
  if Result>2 then Exit;
  if Length(Values)=0 then
    Begin Result:=2; Exit; End;
  Result:=Canvas.TextWidth(Values[1]+Values[1]) div 2;
  For I:=2 to Length(Values) do
    Begin
      J:=Canvas.TextWidth(Values[I]+Values[I]) div 2;
      if J>Result then Result:=J;
    End;
  //SetInformationText('GetCharWidth end');
End;

Procedure THistoryGrid.Fresh; // Обновить (перерисовать)
Var
  I,J,K   : integer;
  MaxLine : integer;
  BV      : TBaseView;
Begin
  if FLock<>0 then Exit;
  if ColCount=0 then Exit;
  // Build
  MaxLine:=(ClientHeight div DefaultRowHeight)-1;
  FMaxCount:=MaxLine;
  GH.Assign(FContacts.Count,MaxLine,FContacts,FTopTime);
  // Update parameters
  ColCount:=FContacts.Count+1;
  RowCount:=GH.Height+1;
  if ColCount>1 then FixedCols:=1;
  if RowCount>1 then FixedRows:=1;
  For I:=0 to ColCount-2 do
    begin
      BV:=FContacts[I];
      if FNeedCheckName then K:=Canvas.TextWidth(BV.GetName)+2
        else K:=0;
      For J:=0 to GH.Height-1 do
        K:=Max(K,Canvas.TextWidth(GH.Values[I,J]));
      ColWidths[I+1]:=K+4;
    end;
{
  For I:=0 to ColCount-2 do
    With TBaseView(FContacts[I]) do
      Begin
        J:=GetMaxLen*CharWidth+4;
        K:=Canvas.TextWidth(GetName)+4;
        if J>K then K:=J;
        ColWidths[I+1]:=K;
      End;
}
  K:=0;
  For I:=0 to RowCount-2 do
    Begin
      J:=Canvas.TextWidth(GH.TimesStr[I,FRem]);
      if J>K then K:=J;
    End;
  ColWidths[0]:=K+5;
  // Paint
  Repaint;
End;

procedure THistoryGrid.DrawCell(ACol, ARow: Longint; ARect: TRect;
  AState: TGridDrawState);
  procedure DrawCellText(S : string);
  begin
    ExtTextOut(Canvas.Handle, ARect.Left + 2, ARect.Top, ETO_CLIPPED or
      ETO_OPAQUE, @ARect, PChar(S), Length(S), nil);
  end;
Var S : string;
begin
  if FContacts.Count=0 then Exit;
  S:='';
  if aRow=0 then
    Begin
      if aCol>0 then S:=TBaseView(FContacts[aCol-1]).GetName;
    End else
  if aCol=0 then
    S:=GH.TimesStr[aRow-1,FRem]
  else
    Begin
      S:=GH.Values[aCol-1,aRow-1];
      if GH.Changed[aCol-1,aRow-1] then
        Canvas.Font.Color:=SelectItemColor
      else
        Canvas.Font.Color:=NormalItemColor;
    End;
  if Length(S)>0 then DrawCellText(S);
end;

procedure THistoryGrid.KeyDown(var Key: Word; Shift: TShiftState);
begin
  Case Key of
    VK_UP    :
      Begin
        if Shift=[] then
          if Row>1 then Begin Row:=Row-1; Exit; End;
        if FTopTime=0 then Exit;
        TopTime:=GH.Up(FContacts,1,FTopTime);
      End;
    VK_DOWN  :
      Begin
        if Shift=[] then
          if Row<VisibleRowCount+1 then
            Begin
              if Row<RowCount-1 then Row:=Row+1;
              Exit;
            End;
        TopTime:=GH.Down(FContacts,1,FTopTime);
      End;
    VK_PRIOR :
      if Shift=[] then
        TopTime:=GH.Up(FContacts,(ClientHeight div DefaultRowHeight)-1,FTopTime)
      else
        if Shift=[ssCtrl] then TopTime:=0;
    VK_NEXT  :
      Begin
        if Shift=[] then
          TopTime:=GH.Down(FContacts,(ClientHeight div DefaultRowHeight)-2,FTopTime)
        else
          if Shift=[ssCtrl] then
            TopTime:=GH.Up(FContacts,(ClientHeight div DefaultRowHeight)-3,FMaxTime)
      End;
    else Begin Inherited; Exit; End;
  End;
  Key:=0;
end;

Function THistoryGrid.SelectCell(ACol, ARow: Longint): Boolean;
begin
  //SetInformationText('SelectCell');
  Result := True;
  if aRow>TopRow+VisibleRowCount-1 then
    Begin
      TopTime:=GH.Down(FContacts,1,FTopTime);
      Result:=False;
      Exit;
    End;
  if Assigned(FOnSelectCell) then FOnSelectCell(Self, ACol, ARow, Result);
  //SetInformationText('SelectCell end');
end;

procedure THistoryGrid.ColumnMoved(FromIndex, ToIndex: Longint);
begin
  FContacts.Move(FromIndex-1,ToIndex-1);
  if Assigned(FOnColumnMoved) then FOnColumnMoved(Self, FromIndex-1, ToIndex-1);
  Fresh;
end;

// Standards ////////////////////////////
function THistoryGrid.CellRect(ACol, ARow: Longint): TRect;
begin
  Result := inherited CellRect(ACol, ARow);
end;

procedure THistoryGrid.MouseToCell(X, Y: Integer; var ACol, ARow: Longint);
var
  Coord: TGridCoord;
begin
  Coord := MouseCoord(X, Y);
  ACol := Coord.X;
  ARow := Coord.Y;
end;

function THistoryGrid.GetEditMask(ACol, ARow: Longint): string;
begin
  Result := '';
  if Assigned(FOnGetEditMask) then FOnGetEditMask(Self, ACol, ARow, Result);
end;

function THistoryGrid.GetEditText(ACol, ARow: Longint): string;
begin
  Result := '';
  if Assigned(FOnGetEditText) then FOnGetEditText(Self, ACol, ARow, Result);
end;

procedure THistoryGrid.RowMoved(FromIndex, ToIndex: Longint);
begin
  if Assigned(FOnRowMoved) then FOnRowMoved(Self, FromIndex, ToIndex);
end;

procedure THistoryGrid.SetEditText(ACol, ARow: Longint; const Value: string);
begin
  if Assigned(FOnSetEditText) then FOnSetEditText(Self, ACol, ARow, Value);
end;

procedure THistoryGrid.TopLeftChanged;
begin
  inherited TopLeftChanged;
  if Assigned(FOnTopLeftChanged) then FOnTopLeftChanged(Self);
end;

Function  THistoryGrid.GetSelected : TBaseView;
Begin
  if Col>0 then Result:=FContacts[Col-1] else Result:=nil;
End;

Function  THistoryGrid.GetSelectedTime : TTime;
Begin
  if Col>0 then Result:=GH.Times[Col-1] else Result:=-1;
End;

procedure Register;
begin
  RegisterComponents('HLCCAD', [THistoryGrid]);
end;

end.
