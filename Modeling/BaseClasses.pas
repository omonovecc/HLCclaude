unit BaseClasses;

interface

Uses
  MemoryWizard,   
  SysUtils, Classes, DataSources, UBaseClass, SystemPlus;

Type
  TSupervisor  = procedure(Sender : TObject) of object;

  TBaseContact   = class(TBaseClass)
    ContactModel : pointer; { TContactModel  для связи TContact -> TContactModel }
    ValueHistory : TBaseHistory; // Нужный из OutputStateHistory или LineStateHistory
  End;

  TBaseCorpus    = class(TBaseClass)
    CorpusModel  : pointer; { TCorpusModel }
    DataSrc      : TMemoryDataSource;
  End;

  TBaseIOContact = class(TBaseClass)
//    ValueHistory : TContactDataSource;
  End;

  TBaseScheme    = class(TBaseClass)
    private
//      FTreeScheme  : TPublic; { TTreeSchemeModel }
//      procedure SetTreeScheme(s : TPublic);
    public
      SchemeModel : pointer; { TSchemeModel     }
      Supervisors : TList; { Список тех, кого следует предупредить о закрытии !}
//      property    TreeScheme: TPublic read FTreeScheme write SetTreeScheme;
      procedure   AddSupervisor(O : TObject; S : TSupervisor);
      procedure   DeleteSupervisor(O : TObject; S : TSupervisor);
      constructor Create;
      destructor  Destroy; override;
  End;

implementation

Type
  TContainer = class(TBase)
    SV : TSupervisor;
    O  : TObject;
    constructor Create(AObject : TObject; AMethod : TSupervisor);
    Destructor  Destroy; override;
  end;

constructor TContainer.Create(AObject : TObject; AMethod : TSupervisor);
begin
  if not Assigned(AObject) or not Assigned(AMethod) then
    raise Exception.Create('BaseClasses TContainer.Create failed');
  inherited Create;
  O:=AObject;
  SV:=AMethod;
end;
Destructor  TContainer.Destroy;
Begin
  Inherited;
End;

{============================= TBaseScheme ============================}

{procedure TBaseScheme.SetTreeScheme(s : TPublic);
begin
  S.Attach;
  FTreeScheme.Detach;
  FTreeScheme:=s;
end;}

constructor TBaseScheme.Create;
begin
  inherited Create;
  Supervisors:=TList.Create;
end;

destructor  TBaseScheme.Destroy;
var
  i : integer;
  c : TContainer;
begin
  //TreeScheme:=nil;
  if Assigned(Supervisors) then
    begin
      for i:=0 to Supervisors.Count-1 do
        begin
          c:=Supervisors[i];
          c.SV(Self);
          c.Free;
        end;
      Supervisors.Free;
    end;
  inherited Destroy;
end;

procedure   TBaseScheme.AddSupervisor(O : TObject; S : TSupervisor);
begin
  Supervisors.Add(TContainer.Create(O,S));
end;

procedure   TBaseScheme.DeleteSupervisor(O : TObject; S : TSupervisor);
var
  i : integer;
  c : TContainer;
begin
  for i:=Supervisors.Count-1 downto 0 do
    begin
      c:=Supervisors[i];
      if (C.O=O) and (@C.SV=@S) then
        Supervisors.Delete(i);
    end;
end;

end.
