unit HistoryGrig;

interface

uses
  classes, UValueViewer, ContactModel, SystemPlus, DataSources;

Type
  TCell = record
    Value   : string;
    Changed : boolean;
  end;

  THistoryGrid = class
    private
    xDim, yDim: integer;
    fCells: array of TCell;
    fTimes: array of TTime;

    function GetValue(x,y: integer):string;
    function GetChanged(x,y: integer):boolean;
    function GetTime(y: integer):TTime;

    public
    property   Values [x,y: integer]: string  read GetValue;   default;
    property   Changed[x,y: integer]: boolean read GetChanged;
    property   Times  [y: integer]  : TTime   read GetTime;
    // xDim, yDim - cells field size
    // aList      - list of TBaseView.Value: TContactModel
    // aTime      - left-top cell time
    procedure  Assign(aXdim, aYdim: integer; aList: TList; aTime: TTime);
    destructor Destroy; override;
  end;

implementation

function THistoryGrid.GetValue(x,y: integer):string;
begin
  result := fCells[(y-1)*yDim + (x-1)].Value;
end;

function THistoryGrid.GetChanged(x,y: integer):boolean;
begin
  result := fCells[(y-1)*yDim + (x-1)].Changed;
end;

function THistoryGrid.GetTime(y: integer):TTime;
begin
  result := fTimes[y-1];
end;

destructor THistoryGrid.Destroy;
begin
  fCells := nil;
  fTimes := nil;
  inherited;
end;

procedure THistoryGrid.Assign(aXdim, aYdim: integer; aList: TList; aTime: TTime); // list of TBaseView.Value: TContactModel
var
  i,x,y : integer;
  g     : TGroupHistory;
  c     : TTime;
begin
  xDim := aXdim;
  yDim := aYdim;
  SetLength(fCells, xDim*yDim);
  SetLength(fTimes, yDim);
  g := TGroupHistory.Create;
  try
    for i:=0 to aList.Count-1 do
      g.AddContactHistory(aList.List[i]);
    g.Gototime(aTime);
    for y:=0 to yDim-1 do
      begin
        c         := g.GetCurrentTime;
        fTimes[y] := c;
        for x:=0 to xDim-1 do
          with fCells[y*yDim + x] do
            begin
              Value   := TBaseHistory(g.List[x]).GetCurrent;
              Changed := c=TBaseHistory(g.List[x]).GetCurrentTime;
            end;
        if not g.Go(hdNext) then break;
      end;
  finally
    g.Free;
  end;
end;

end.
