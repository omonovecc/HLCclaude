unit GroupHistoryGrid;

interface

uses
  classes, ContactModel, SystemPlus, DataSources;

Type
  TCell = record
    Value   : string;
    Changed : boolean;
  end;

  TGroupHistoryGrid = class
    private
    fHeight : integer;
    xDim, yDim: integer;
    fCells: array of TCell;
    fTimes: array of TTime;

    function GetValue(x,y: integer):string;
    function GetChanged(x,y: integer):boolean;
    function GetTime(y: integer):TTime;
    function GetTimeStr(y,rem: integer):string;

    public
    property   Height: integer read fHeight;
    property   Values  [x,y: integer]   : string  read GetValue;   default;
    property   Changed [x,y: integer]   : boolean read GetChanged;
    property   Times   [y: integer]     : TTime   read GetTime;
    property   TimesStr[y,rem: integer] : string  read GetTimeStr;
    // xDim, yDim - cells field size
    // aList      - list of TBaseView.Value: TContactModel
    // aTime      - left-top cell time
    procedure  Assign(aXdim, aYdim: integer; aList: TList; aTime: TTime);
    function   Up  (aList: TList; aCount: integer; aTime: TTime):TTime;
    function   Down(aList: TList; aCount: integer; aTime: TTime):TTime;
    destructor Destroy; override;
  end;

implementation

uses
  UValueView, EditDelay;

function TGroupHistoryGrid.GetValue(x,y: integer):string;
begin
  result := fCells[y*xDim + x].Value;
end;

function TGroupHistoryGrid.GetChanged(x,y: integer):boolean;
begin
  result := fCells[y*xDim + x].Changed;
end;

function TGroupHistoryGrid.GetTime(y: integer):TTime;
begin
  result := fTimes[y];
end;

function TGroupHistoryGrid.GetTimeStr(y,rem: integer):string;
Var T : TTime;
begin
  T:=Times[y];
  if Rem<0 then Rem:=0;
  Result:=DelayToRemStr(T,Rem);
end;

destructor TGroupHistoryGrid.Destroy;
begin
  fCells := nil;
  fTimes := nil;
  inherited;
end;

procedure TGroupHistoryGrid.Assign(aXdim, aYdim: integer; aList: TList; aTime: TTime); // list of TBaseView.Value: TContactModel
var
  i,x,y : integer;
  g     : TGroupHistory;
  h     : TBaseHistory;
  c     : TTime;
begin
  if aList.Count<1 then exit;
  xDim := aXdim;
  yDim := aYdim;
  SetLength(fCells, xDim*yDim);
  SetLength(fTimes, yDim);
  g := TGroupHistory.Create;
  try
    for i:=0 to aList.Count-1 do
      begin
        h := TBaseView(aList.List[i]).VH;
        if assigned(h) then g.List.Add(Touch(h{$IFDEF DInfo},g{$ENDIF})) else g.List.Add(touch(EmptyHistory{$IFDEF DInfo},g{$ENDIF}));
      end;
    g.Gototime(aTime);
    for y:=0 to yDim-1 do
      begin
        c         := g.GetCurrentTime;
        fTimes[y] := c;
        for x:=0 to xDim-1 do
          with fCells[y*xDim + x] do
            begin
              h       := TBaseHistory(g.List[x]);
              Value   := TBaseView(aList.List[x]).ValueToOutputValue(h.GetCurrent);
              Changed := c=TBaseHistory(g.List[x]).GetCurrentTime;
            end;
        fHeight := y+1;
        if not g.Go(hdNext) then break;
      end;
  finally
    g.Free;
  end;
end;

function TGroupHistoryGrid.Up(aList: TList; aCount: integer; aTime: TTime):TTime; // list of TBaseView.Value: TContactModel
var
  g : TGroupHistory;
  h : TBaseHistory;
  i : integer;
begin
  result := aTime;
  if aList.Count<1 then exit;
  g := TGroupHistory.Create;
  try
    for i:=0 to aList.Count-1 do
      begin
        h := TBaseView(aList.List[i]).VH;
        if not assigned(h) then h := EmptyHistory;
        g.List.Add(Touch(h{$IFDEF DInfo},g{$ENDIF}));
      end;  
//      g.List.Add(Touch(TContactModel(TBaseView(aList.List[i]).Value).ViewHistory));
    g.Gototime(aTime);
    for i:=1 to aCount do
      if not g.Go(hdPrevious) then break;
    result := g.GetCurrentTime;
  finally
    g.Free;
  end;
end;

function TGroupHistoryGrid.Down(aList: TList; aCount: integer; aTime: TTime):TTime; // list of TBaseView.Value: TContactModel
var
  g : TGroupHistory;
  h : TBaseHistory;
  i : integer;
begin
  result := aTime;
  if aList.Count<1 then exit;
  g := TGroupHistory.Create;
  try
    for i:=0 to aList.Count-1 do
      begin
        h := TBaseView(aList.List[i]).VH;
        if not assigned(h) then h := EmptyHistory;
        g.List.Add(Touch(H{$IFDEF DInfo},g{$ENDIF}));
      end;  
    g.Gototime(aTime);
    for i:=1 to aCount do
      if not g.Go(hdNext) then break;
    result := g.GetCurrentTime;
  finally
    g.Free;
  end;
end;

end.
