unit Resources;

interface

Uses
  PerformanceBase,
  Comctrls, SystemPlus, SysUtils, Classes, USections;

Type
  TCLType =(
    clContact, // —хемы - схемы, корпус-корпуса, контакт-контакт
    clCorpus,  // —хемы - корпусов
    clAllLocal,// —хемы - корпусов и схемы
    clAll);    // —хемы - схемы и корпусов и вложенных

  TSrcType = (stSelf, stLocal, stInternal);
  TSrcTypes = set of TSrcType;

  TResources = class(TPerformanceInformedObject)
    private
      FNeedCalculate: boolean;
      FCalls, FContactChanges: integer;
      FCallsTime: TDateTime;
      function iGetContactChanges:integer;
      function iGetCalls:integer;
      function iGetCallsTime:TDateTime;
      procedure Calculate;
    protected
      function GetContactChanges:integer; virtual;
      function GetCalls:integer; virtual;
      function GetCallsTime:TDateTime; virtual;
    public
      procedure SetNeedCalculate; virtual;
      property  Calls:integer read iGetCalls;
      property  CallsTime: TDateTime read iGetCallsTime;
      property  ContactChanges: integer read iGetContactChanges;
//      constructor Create;
//      destructor  Destroy; override;
  end;

  TProcessContact = procedure(AContact: pointer) of object;

  TBaseModel = class(TResources)
  protected
    fTraced: boolean;
    fModified : boolean;
    fModelingStates : TSectionStrings;
    procedure SetTraced(aTraced: boolean); virtual;
    Function  GetModelingStates : TSectionStrings;

  public
    property  Modified: boolean read fModified write fModified;
    property  Traced: boolean read fTraced write SetTraced;
    property  ModelingStates: TSectionStrings read GetModelingStates;
    function  AssignStates:boolean;
    Function  GetPathAsString: string; virtual; abstract;
    procedure AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode); virtual; abstract;
    function  CreateContactsList(t: TSrcTypes):TList;
    procedure AddItems(aList: TList; aSrcTypes: TSrcTypes); virtual;
  end;

{procedure SetFlagOnResources;}

implementation

function  TBaseModel.AssignStates:boolean;
begin
  result := assigned(fModelingStates);
  if result then result := Length(fModelingStates.magicText)>0;
end;

procedure TBaseModel.AddItems(aList: TList; aSrcTypes: TSrcTypes);
begin
  if stSelf in aSrcTypes then aList.Add(Self);
end;

function  TBaseModel.CreateContactsList(t: TSrcTypes):TList;
begin
  result := TList.Create;
  try
    AddItems(result, t);
  except
    result.Free;
    raise;
  end;
end;

Function  TBaseModel.GetModelingStates : TSectionStrings;
Begin
  if Not Assigned(FModelingStates) then
    FModelingStates:=TSectionStrings.Create;
  Result:=FModelingStates;
End;

procedure TBaseModel.SetTraced(aTraced: boolean);
begin
  fTraced := aTraced;
end;

//const ResourcesList: TList = nil;

procedure TResources.Calculate;
begin
  if FNeedCalculate then FNeedCalculate:=false else exit;
  FCalls:=GetCalls;
  FCallsTime:=GetCallsTime;
  FContactChanges:=GetContactChanges;
end;

function TResources.iGetContactChanges:integer;
begin
  Calculate;
  Result:=FContactChanges;
end;

function TResources.iGetCalls:integer;
begin
  Calculate;
  Result:=FCalls;
end;

function TResources.iGetCallsTime:TDateTime;
begin
  Calculate;
  Result:=FCallsTime;
end;

function TResources.GetContactChanges:integer;
begin
  Result:=0;
end;

function TResources.GetCalls:integer;
begin
  Result:=0;
end;

function TResources.GetCallsTime:TDateTime;
begin
  Result:=0;
end;

procedure TResources.SetNeedCalculate;
begin
  FNeedCalculate:=true;
end;
{
procedure AddResource(r: TResources);
var i: integer;
begin
  i:=ResourcesList.IndexOf(nil);
  if i>=0 then ResourcesList[i]:=r else ResourcesList.Add(r);
end;

procedure DelResource(r: TResources);
var i: integer;
begin
  i:=ResourcesList.IndexOf(r);
  if i>=0 then ResourcesList[i]:=nil;
end;

constructor TResources.Create;
begin
  inherited;
  AddResource(Self);
end;

destructor  TResources.Destroy;
begin
  DelResource(Self);
  inherited;
end;

procedure SetFlagOnResources;
var i: integer;
begin
  for i:=0 to ResourcesList.Count-1 do
    if Assigned(ResourcesList[i]) then
      TResources(ResourcesList[i]).FNeedCalculate:=true;
end;

Procedure ResDone;
Var
  I : integer;
  S : TStringList;
  P : TObject;
Begin
  S:=TStringList.Create;
  For I:=0 to ResourcesList.Count-1 do
    Begin
      P:=ResourcesList[I];
      if Assigned(P) then S.Add(P.ClassName);
    End;
  S.SaveToFile('D:\reslist.err');
  S.Free;
End;

initialization
  ResourcesList:=TList.Create;

finalization
  ResDone;
  ResourcesList.Free;
}
end.
