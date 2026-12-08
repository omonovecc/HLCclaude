unit BaseFilters;

interface

uses
  Forms, Controls, Classes, SystemPlus, comctrls, IntTypes,
  SysUtils, ContactModel, CorpusModel, SchemeModel, ULanguage, Phrase;

type
  TFilterItemID = (fidContact, fidCorpus, fidScheme);
  TFilterItemIDSet = set of TFilterItemID;

  TFilterOption = (foEdit, foRename, foInsert);
  TFilterOptions = set of TFilterOption;

  TFilterType = (ftRoot, ftFolder, ftAnd, ftNotAnd, ftOr, ftNotOr, ftContactFilter);
Const
// Индекс картинок ImageList1 для разных типов в TV на форме FormFilter.PAS
  FilterNormalIndex: array[0..6] of integer = (
                 2,      1,        3,       4,      5,    6,       0   );
  FilterSelectedIndex: array[0..6] of integer = (
                 2,      1,        3,       4,      5,    6,       0   );
  FilterFileSignature : string [16] = 'Filter file v1.1';

Type

  TFilter = class(TList)
    Name: string;
    fNode: TTreeNode;
    Owner: TFilter;
    Options: TFilterOptions;
    FilterType: TFilterType;

    procedure SetNode(aNode: TTreeNode);
    property  Node: TTreeNode read fNode write SetNode;

    function  GetFilterName:string;
    procedure SetFilterName(aName: string);

    function  AcceptContact(c: TContactModel):boolean; virtual;
    function  AcceptCorpus(c: TCorpusModel):boolean; virtual;
    function  AcceptScheme(c: TSchemeModel):boolean; virtual;
    function  AcceptObject(c: TObject):boolean;

    function  Edit:boolean; virtual;
    function  New: TFilter; virtual;

    procedure Filtering(Options : TFilterItemIDSet; Src: TList; var Dst : TList);

//====================== User Interface ====================================
    function  GetFilterByName(Name : string) : TFilter;
    function  GetFiltersName : string; // Name1 + #10#13 + Name2 + ...
    function  GetFilteredItems(Options : TFilterItemIDSet; L : TList) : TList;


    destructor  destroy; override;
    constructor Create(AName: string; aFilterType: TFilterType);
    procedure   Add(f: TFilter);

    procedure Save(s: TNStream); virtual;
    procedure Load(s: TNStream); virtual;
    procedure SaveToFile(FileName: string);
    procedure LoadFromFile(FileName: string);

    function  GetFileName: string;
    procedure SetFileName(AName: string);
    procedure SetFileNameWL(AName: string);
    property  FileName: string read GetFileName write SetFileName;
    property  FileNameWL: string write SetFileNameWL;
    property  FilterName: string read GetFilterName write SetFilterName;
  End;

  TFilters = TFilter;

  TAnd = class(TFilter)
    function  AcceptContact(c: TContactModel):boolean; override;
    function  AcceptCorpus(c: TCorpusModel):boolean; override;
    function  AcceptScheme(c: TSchemeModel):boolean; override;
  end;

  TOr= class(TFilter)
    function  AcceptContact(c: TContactModel):boolean; override;
    function  AcceptCorpus(c: TCorpusModel):boolean; override;
    function  AcceptScheme(c: TSchemeModel):boolean; override;
  end;

  TNotAnd = class(TFilter)
    function  AcceptContact(c: TContactModel):boolean; override;
    function  AcceptCorpus(c: TCorpusModel):boolean; override;
    function  AcceptScheme(c: TSchemeModel):boolean; override;
  end;

  TNotOr = class(TFilter)
    function  AcceptContact(c: TContactModel):boolean; override;
    function  AcceptCorpus(c: TCorpusModel):boolean; override;
    function  AcceptScheme(c: TSchemeModel):boolean; override;
  end;

  TEmpty = class(TFilter)
    function  AcceptContact(c: TContactModel):boolean; override;
    function  AcceptCorpus(c: TCorpusModel):boolean; override;
    function  AcceptScheme(c: TSchemeModel):boolean; override;
  end;

  TContactFilter = class(TFilter)
  // gbType
    engbType: boolean;
    ContactTypes: TContactTypes;
    OutTypes: TOutTypes;
    OutOptions: TContactOptions;
    OutOwnerTypes: TOutOwnerTypes;
  // gbChangedInRange
    engbChangedInRange: boolean;
    ChangingCounterFrom, ChangingCounterTo: integer;
    ChangingTimeFrom, ChangingTimeTo: TTime;
  // gbHaveValueInRange
    engbHaveValueInRange: boolean;
    ValueInRangeEditTimeFrom, ValueInRangeEditTimeTo: TTime;
    ValueInRangeValue: string;
    ValueInRangeSys: integer;
  // gbDimensionInRange
    engbDimensionInRange: boolean;
    DimensionInRangeFrom, DimensionInRangeTo: integer;
  // gbNames
    engbNames: boolean;
    NamesContact, NamesCorpus: string;
    NamesSensContact, NamesSensCorpus: boolean;
  // gbChangingSpeed
    engbChangingSpeed: boolean;
    ChangintSpeedTimeFrom, ChangintSpeedTimeTo,
    ChangintSpeedSpeedFrom, ChangintSpeedSpeedTo : TTime;
    ChangintSpeedAll: boolean;

    constructor Create(AName: string; aFilterType: TFilterType);
    function  AcceptContact(c: TContactModel):boolean; override;
    function  Edit:boolean; override;

    procedure Save(s: TNStream); override;
    procedure Load(s: TNStream); override;
  end;

  TProcessContact = procedure(AContact: TContactModel) of object;
(*  TBaseModel = class(TPublic)
    private
      FCList: TList;
      procedure ContactToList(AContact: TContactModel);
      procedure ProcessContacts(AProc: TProcessContact; AFilter: TTFilter); virtual; abstract;
    protected
      function  GetName: string; virtual; abstract;
      function  GetTraced:boolean; virtual; abstract;
      procedure SetTraced(ATraced: boolean); virtual; abstract;
    public
      property  Traced: boolean read GetTraced write SetTraced;
      property  Name: string read GetName; // для получения имени корпуса или схемы
      procedure AddContactsToList(AList: TList; AFilter: TTFilter); virtual; abstract;
      function  CreateContactsList(T : TCLType; AFilter: TTFilter):TList;
      Function  GetPathAsString : string; virtual; abstract;
      Constructor Create;
      Destructor  Destroy; override;
  end;*)

  procedure EditFilters;
  procedure LoadStandardFilters;

const
  Filters: TFilter = nil;
  Empty: TEmpty = nil;

implementation

uses
  uDesktop,
  FormFLTContact, FormFilters, UMain, Constants;

const
  DefaultAccept     = false;
  NL                = #13;

{================================ TFilters ==================================}
const
  FiltersFileName: string = '';

procedure TFilter.SetNode(aNode: TTreeNode);
begin
  if fNode = aNode then exit else fNode := aNode;
  if Assigned(aNode) then
    begin
//      SetTreeViewItemBold(EditFiltersForm.TV, aNode, FilterType<>ftContactFilter);
      fNode.ImageIndex    := FilterNormalIndex[Ord(FilterType)];
      fNode.SelectedIndex := FilterSelectedIndex[Ord(FilterType)];
    end;
end;

function  TFilter.GetFilterName:string;
begin
  Result := Name;
end;

procedure TFilter.SetFilterName(aName: string);
begin
  Name := aName;
  if Assigned(Node) then Node.Text := Name;
end;

function  TFilter.GetFileName: string;
begin
  Result:=FiltersFileName;
end;

procedure TFilter.SetFileName(AName: string);
begin
  FiltersFileName:=AName;
  EditFiltersForm.DeleteAllFilters;
  if not FileExists(AName) then exit;
  Filters.LoadFromFile(FileName);
  if Assigned(EditFiltersForm) then FilterToForm(Filters);
end;

procedure TFilter.SetFileNameWL(AName: string);
begin
  FiltersFileName:=AName;
end;

procedure TFilter.SaveToFile(FileName: string);
var
  s: TNStream;
begin
  s:=TNStream.Create(FileName, fmOpenRead or fmOpenWrite or fmCreate);
  try
    s.WriteStrOnly(FilterFileSignature);
    Save(s);
  finally
    s.Free;
  end;
end;

procedure TFilter.LoadFromFile(FileName: string);
var
  s: TNStream;
begin
  s:=TNStream.Create(FileName, fmOpenRead);
  try
    if s.ReadStrOnly(length(FilterFileSignature))<>FilterFileSignature then RE(Ph(phmftIncorrectFormat));
    Load(s);
  finally
    s.Free;
  end;
end;

procedure TFilter.Save(s: TNStream);
var
  i: integer;
begin
  s.WriteString(Name);
  s.WriteInt(Count);
  s.Write(Options, SizeOf(Options));
  s.Write(FilterType, SizeOf(FilterType));
  for i:=0 to Count-1 do
    begin
      s.WriteString(TFilter(List^[i]).ClassName);
      TFilter(List^[i]).Save(s);
    end;
end;

procedure TFilter.Load(s: TNStream);
var
  i,n: integer;
  f: TFilter;
  cn: string;
begin
  Node:=nil;
  Owner:=nil;
  Clear;

  Name:=s.ReadString;
  n:=s.ReadInt;
  s.Read(Options, SizeOf(Options));
  s.Read(FilterType, SizeOf(FilterType));
  for i:=1 to n do
    begin
      cn:=s.ReadString;
      f:=TFilter(GetClass(cn).Create);
      try
        f.Load(s);
        f.Owner:=Self;
        Add(f);
      except
        f.Free;
        raise;
      end;
    end;
end;

procedure   TFilter.Add(f: TFilter);
begin
  inherited Add(f);
  f.Owner := Self;
end;

constructor TFilter.Create(AName: string; aFilterType: TFilterType);
begin
  inherited Create;
  Name:=AName;
  Options:=[foInsert, foRename];
  FilterType := aFilterType;
end;

destructor TFilter.destroy;
var i: integer;
begin
  if Assigned(Owner) then Owner.Delete(Owner.IndexOf(Self));
  if Assigned(Node) then Node.Data:=nil;
  for i:=Count-1 downto 0 do
    TFilter(List^[i]).Free;
  inherited;
end;

function  TFilter.GetFilteredItems(Options : TFilterItemIDSet; L : TList) : TList;
begin
  Result:=TList.Create;
  Filtering(Options, L, Result);
end;

procedure TFilter.Filtering(Options : TFilterItemIDSet; Src: TList; var Dst : TList);
var
  i: integer;
  o: TObject;
begin
  if not Assigned(Dst) then Dst:=TList.Create;
  try
    for i:=0 to Src.Count-1 do
      begin
        o:=Src.List^[i];
        if (o is TContactModel) and (fidContact in Options) then
          if AcceptContact(TContactModel(o)) then Dst.Add(o);
        if (o is TCorpusModel) and (fidCorpus in Options) then
          if AcceptCorpus(TCorpusModel(o)) then Dst.Add(o);
        if (o is TSchemeModel) and (fidScheme in Options) then
          if AcceptScheme(TSchemeModel(o)) then Dst.Add(o);
      end;
  except
    Dst.Free;
    Dst:=nil;
    raise;
  end;
end;

function  TFilter.AcceptContact(c: TContactModel):boolean;
begin
  Result:=DefaultAccept;
end;

function  TFilter.AcceptCorpus(c: TCorpusModel):boolean;
begin
  Result:=DefaultAccept;
end;

function  TFilter.AcceptScheme(c: TSchemeModel):boolean;
begin
  Result:=DefaultAccept;
end;

function  TFilter.AcceptObject(c: TObject):boolean;
begin
  result := false;
  if c is TContactModel then result := AcceptContact(TContactModel(c)) else
    if c is TCorpusModel then result := AcceptCorpus(TCorpusModel(c)) else
      if c is TSchemeModel then result := AcceptScheme(TSchemeModel(c)) else RE('BaseFilters.TFilter.AcceptObject: Unknown object type');
end;

function TFilter.GetFilterByName(Name : string) : TFilter;
var
  i: integer;
begin
  if Name='' then
    begin
      Result:=Empty;
      exit;
    end;
  for i:=0 to Count-1 do
    if StrIComp(PChar(TFilter(List^[i]).Name), PChar(Name))=0 then
      begin
        Result:=List^[i];
        exit;
      end;
  Result:=nil;
end;

function TFilter.GetFiltersName : string; // Name1 + #10#13 + Name2 + ...
var
  i: integer;
begin
  Result:='';
  for i:=0 to Count-1 do
    Result:=Result+TFilter(List^[i]).Name+NL;
  if length(Result)>0 then SetLength(Result, length(Result)-length(NL));
end;

function TFilter.Edit:boolean;
begin
  Result := true;
end;

function  TFilter.New: TFilter;
begin
  Result:=TFilter(ClassType.Create).Create(Name, FilterType);
end;

//========================== And ============================================
function  TAnd.AcceptContact(c: TContactModel):boolean;
var
  i: integer;
begin
  result:=false;
  for i:=0 to Count-1 do
    if not TFilter(List^[i]).AcceptContact(c) then exit;
  result:=true;
end;

function  TAnd.AcceptCorpus(c: TCorpusModel):boolean;
var
  i: integer;
begin
  result:=false;
  for i:=0 to Count-1 do
    if not TFilter(List^[i]).AcceptCorpus(c) then exit;
  result:=true;
end;

function  TAnd.AcceptScheme(c: TSchemeModel):boolean;
var
  i: integer;
begin
  result:=false;
  for i:=0 to Count-1 do
    if not TFilter(List^[i]).AcceptScheme(c) then exit;
  result:=true;
end;

//========================== And ============================================
function  TOr.AcceptContact(c: TContactModel):boolean;
var
  i: integer;
begin
  result:=true;
  for i:=0 to Count-1 do
    if TFilter(List^[i]).AcceptContact(c) then exit;
  result:=false;
end;

function  TOr.AcceptCorpus(c: TCorpusModel):boolean;
var
  i: integer;
begin
  result:=true;
  for i:=0 to Count-1 do
    if TFilter(List^[i]).AcceptCorpus(c) then exit;
  result:=false;
end;

function  TOr.AcceptScheme(c: TSchemeModel):boolean;
var
  i: integer;
begin
  result:=true;
  for i:=0 to Count-1 do
    if TFilter(List^[i]).AcceptScheme(c) then exit;
  result:=false;
end;

//========================== NotAnd ==========================================
function  TNotAnd.AcceptContact(c: TContactModel):boolean;
var
  i: integer;
begin
  result:=true;
  for i:=0 to Count-1 do
    if not TFilter(List^[i]).AcceptContact(c) then exit;
  result:=false;
end;

function  TNotAnd.AcceptCorpus(c: TCorpusModel):boolean;
var
  i: integer;
begin
  result:=true;
  for i:=0 to Count-1 do
    if not TFilter(List^[i]).AcceptCorpus(c) then exit;
  result:=false;
end;

function  TNotAnd.AcceptScheme(c: TSchemeModel):boolean;
var
  i: integer;
begin
  result:=true;
  for i:=0 to Count-1 do
    if not TFilter(List^[i]).AcceptScheme(c) then exit;
  result:=false;
end;

//========================== NotOr ==========================================
function  TNotOr.AcceptContact(c: TContactModel):boolean;
var
  i: integer;
begin
  result:=false;
  for i:=0 to Count-1 do
    if TFilter(List^[i]).AcceptContact(c) then exit;
  result:=true;
end;

function  TNotOr.AcceptCorpus(c: TCorpusModel):boolean;
var
  i: integer;
begin
  result:=false;
  for i:=0 to Count-1 do
    if TFilter(List^[i]).AcceptCorpus(c) then exit;
  result:=true;
end;

function  TNotOr.AcceptScheme(c: TSchemeModel):boolean;
var
  i: integer;
begin
  result:=false;
  for i:=0 to Count-1 do
    if TFilter(List^[i]).AcceptScheme(c) then exit;
  result:=true;
end;

// ================================ TContactFilter ============================
constructor TContactFilter.Create(AName: string; aFilterType: TFilterType);
begin
  inherited create(AName, aFilterType);
  Options:=[foEdit, foRename];
end;

procedure TContactFilter.Save(s: TNStream);
begin
  inherited Save(s);
  s.Write(engbType, SizeOf(engbType));
  s.Write(ContactTypes, SizeOf(ContactTypes));
  s.Write(OutTypes, SizeOf(OutTypes));
  s.Write(OutOptions, SizeOf(OutOptions));
  s.Write(OutOwnerTypes, SizeOf(OutOwnerTypes));
// gbChangedInRange
  s.Write(engbChangedInRange, SizeOf(engbChangedInRange));
  s.Write(ChangingCounterFrom, SizeOf(ChangingCounterFrom));
  s.Write(ChangingCounterTo, SizeOf(ChangingCounterTo));
  s.Write(ChangingTimeFrom, SizeOf(ChangingTimeFrom));
  s.Write(ChangingTimeTo, SizeOf(ChangingTimeTo));
// gbHaveValueInRange
  s.Write(engbHaveValueInRange, SizeOf(engbHaveValueInRange));
  s.Write(ValueInRangeEditTimeFrom, SizeOf(ValueInRangeEditTimeFrom));
  s.Write(ValueInRangeEditTimeTo, SizeOf(ValueInRangeEditTimeTo));
  S.WriteStr(ValueInRangeValue);
  s.Write(ValueInRangeSys, SizeOf(ValueInRangeSys));
// gbDimensionInRange
  s.Write(engbDimensionInRange, SizeOf(engbDimensionInRange));
  s.Write(DimensionInRangeFrom, SizeOf(DimensionInRangeFrom));
  s.Write(DimensionInRangeTo, SizeOf(DimensionInRangeTo));
// gbNames
  s.Write(engbNames, SizeOf(engbNames));
  s.WriteStr(NamesContact);
  s.WriteStr(NamesCorpus);
  s.Write(NamesSensContact, SizeOf(NamesSensContact));
  s.Write(NamesSensCorpus, SizeOf(NamesSensCorpus));
// gbChangingSpeed
  s.Write(engbChangingSpeed, SizeOf(engbChangingSpeed));
  s.Write(ChangintSpeedTimeFrom, SizeOf(ChangintSpeedTimeFrom));
  s.Write(ChangintSpeedTimeTo, SizeOf(ChangintSpeedTimeTo));
  s.Write(ChangintSpeedSpeedFrom, SizeOf(ChangintSpeedSpeedFrom));
  s.Write(ChangintSpeedSpeedTo, SizeOf(ChangintSpeedSpeedTo));
  s.Write(ChangintSpeedAll, SizeOf(ChangintSpeedAll));
end;

procedure TContactFilter.Load(s: TNStream);
begin
  inherited Load(s);
  s.Read(engbType, SizeOf(engbType));
  s.Read(ContactTypes, SizeOf(ContactTypes));
  s.Read(OutTypes, SizeOf(OutTypes));
  s.Read(OutOptions, SizeOf(OutOptions));
  s.Read(OutOwnerTypes, SizeOf(OutOwnerTypes));
// gbChangedInRange
  s.Read(engbChangedInRange, SizeOf(engbChangedInRange));
  s.Read(ChangingCounterFrom, SizeOf(ChangingCounterFrom));
  s.Read(ChangingCounterTo, SizeOf(ChangingCounterTo));
  s.Read(ChangingTimeFrom, SizeOf(ChangingTimeFrom));
  s.Read(ChangingTimeTo, SizeOf(ChangingTimeTo));
// gbHaveValueInRange
  s.Read(engbHaveValueInRange, SizeOf(engbHaveValueInRange));
  s.Read(ValueInRangeEditTimeFrom, SizeOf(ValueInRangeEditTimeFrom));
  s.Read(ValueInRangeEditTimeTo, SizeOf(ValueInRangeEditTimeTo));
  ValueInRangeValue:=S.ReadStr;
  s.Read(ValueInRangeSys, SizeOf(ValueInRangeSys));
// gbDimensionInRange
  s.Read(engbDimensionInRange, SizeOf(engbDimensionInRange));
  s.Read(DimensionInRangeFrom, SizeOf(DimensionInRangeFrom));
  s.Read(DimensionInRangeTo, SizeOf(DimensionInRangeTo));
// gbNames
  s.Read(engbNames, SizeOf(engbNames));
  NamesContact:=s.ReadStr;
  NamesCorpus:=s.ReadStr;
  s.Read(NamesSensContact, SizeOf(NamesSensContact));
  s.Read(NamesSensCorpus, SizeOf(NamesSensCorpus));
// gbChangingSpeed
  s.Read(engbChangingSpeed, SizeOf(engbChangingSpeed));
  s.Read(ChangintSpeedTimeFrom, SizeOf(ChangintSpeedTimeFrom));
  s.Read(ChangintSpeedTimeTo, SizeOf(ChangintSpeedTimeTo));
  s.Read(ChangintSpeedSpeedFrom, SizeOf(ChangintSpeedSpeedFrom));
  s.Read(ChangintSpeedSpeedTo, SizeOf(ChangintSpeedSpeedTo));
  s.Read(ChangintSpeedAll, SizeOf(ChangintSpeedAll));
end;

function TContactFilter.Edit:boolean;
begin
  if not Assigned(FormContactFilter) then Application.CreateForm(TFormContactFilter, FormContactFilter);
  try
    FormContactFilter.ContactTypes                  := ContactTypes;
    FormContactFilter.OutTypes                      := OutTypes;
    FormContactFilter.OutOptions                    := OutOptions;
    FormContactFilter.OutOwnerTypes                 := OutOwnerTypes;
    FormContactFilter.ChangingCounterFrom.Value     := ChangingCounterFrom;
    FormContactFilter.ChangingCounterTo.Value       := ChangingCounterTo;
    FormContactFilter.ChangingTimeFrom.DelayFull    := ChangingTimeFrom;
    FormContactFilter.ChangingTimeTo.DelayFull      := ChangingTimeTo;
    FormContactFilter.ValueInRangeEditTimeFrom.DelayFull := ValueInRangeEditTimeFrom;
    FormContactFilter.ValueInRangeEditTimeTo.DelayFull   := ValueInRangeEditTimeTo;
    FormContactFilter.ValueInRangeValue.Text        := ValueInRangeValue;
    FormContactFilter.ValueInRangeSys.Value         := ValueInRangeSys;
    FormContactFilter.DimensionInRangeFrom.Value    := DimensionInRangeFrom;
    FormContactFilter.DimensionInRangeTo.Value      := DimensionInRangeTo;
    FormContactFilter.NamesContact.Text             := NamesContact;
    FormContactFilter.NamesCorpus.Text              := NamesCorpus;
    FormContactFilter.NamesSensContact.Checked      := NamesSensContact;
    FormContactFilter.NamesSensCorpus.Checked       := NamesSensCorpus;
    FormContactFilter.ChangintSpeedTimeFrom.DelayFull  := ChangintSpeedTimeFrom;
    FormContactFilter.ChangintSpeedTimeTo.DelayFull    := ChangintSpeedTimeTo;
    FormContactFilter.ChangintSpeedSpeedFrom.DelayFull := ChangintSpeedSpeedFrom;
    FormContactFilter.ChangintSpeedSpeedTo.DelayFull   := ChangintSpeedSpeedTo;
    FormContactFilter.ChangintSpeedAll.Checked      := ChangintSpeedAll;
    FormContactFilter.EditFilterName.Text           := FilterName;
    EnableWinControl(FormContactFilter.gbType,             engbType);
    EnableWinControl(FormContactFilter.gbChangedInRange,   engbChangedInRange);
    EnableWinControl(FormContactFilter.gbHaveValueInRange, engbHaveValueInRange);
    EnableWinControl(FormContactFilter.gbDimensionInRange, engbDimensionInRange);
    EnableWinControl(FormContactFilter.gbNames,            engbNames);
    EnableWinControl(FormContactFilter.gbChangingSpeed,    engbChangingSpeed);
    Result := FormContactFilter.ShowModal = mrOk;
    if result then
      begin
        EditFiltersForm.SaveEnabled := true;
        ContactTypes             := FormContactFilter.ContactTypes                             ;
        OutTypes                 := FormContactFilter.OutTypes                                 ;
        OutOptions               := FormContactFilter.OutOptions                               ;
        OutOwnerTypes            := FormContactFilter.OutOwnerTypes                            ;
        ChangingCounterFrom      := FormContactFilter.ChangingCounterFrom.Value                ;
        ChangingCounterTo        := FormContactFilter.ChangingCounterTo.Value                  ;
        ChangingTimeFrom         := FormContactFilter.ChangingTimeFrom.Delay;
        ChangingTimeTo           := FormContactFilter.ChangingTimeTo.Delay           ;
        ValueInRangeEditTimeFrom := FormContactFilter.ValueInRangeEditTimeFrom.Delay ;
        ValueInRangeEditTimeTo   := FormContactFilter.ValueInRangeEditTimeTo.Delay   ;
        ValueInRangeValue        := FormContactFilter.ValueInRangeValue.Text                   ;
        ValueInRangeSys          := FormContactFilter.ValueInRangeSys.Value                    ;
        DimensionInRangeFrom     := FormContactFilter.DimensionInRangeFrom.Value               ;
        DimensionInRangeTo       := FormContactFilter.DimensionInRangeTo.Value                 ;
        NamesContact             := FormContactFilter.NamesContact.Text                        ;
        NamesCorpus              := FormContactFilter.NamesCorpus.Text                         ;
        NamesSensContact         := FormContactFilter.NamesSensContact.Checked                 ;
        NamesSensCorpus          := FormContactFilter.NamesSensCorpus.Checked                  ;
        ChangintSpeedTimeFrom    := FormContactFilter.ChangintSpeedTimeFrom.Delay    ;
        ChangintSpeedTimeTo      := FormContactFilter.ChangintSpeedTimeTo.Delay      ;
        ChangintSpeedSpeedFrom   := FormContactFilter.ChangintSpeedSpeedFrom.Delay   ;
        ChangintSpeedSpeedTo     := FormContactFilter.ChangintSpeedSpeedTo.Delay     ;
        ChangintSpeedAll         := FormContactFilter.ChangintSpeedAll.Checked                 ;
        FilterName               := FormContactFilter.EditFilterName.Text                      ;
        engbType             :=EnabledWinControl(FormContactFilter.gbType)                     ;
        engbChangedInRange   :=EnabledWinControl(FormContactFilter.gbChangedInRange)           ;
        engbHaveValueInRange :=EnabledWinControl(FormContactFilter.gbHaveValueInRange)         ;
        engbDimensionInRange :=EnabledWinControl(FormContactFilter.gbDimensionInRange)         ;
        engbNames            :=EnabledWinControl(FormContactFilter.gbNames)                    ;
        engbChangingSpeed    :=EnabledWinControl(FormContactFilter.gbChangingSpeed)            ;
      end;
  finally
    FormContactFilter.Release;
    FormContactFilter:=nil;
  end;
end;

{ +FLTHaveTypeForm,
  +FLTChangedInRangeForm,
  +FLTHasValueInRangeForm,
  +FLTDimInRangeForm,
  +FLTBelongToForm,
  +FLTChangingSpeedInRangeForm,}
function ContactType(c: TContactModel):TContactType;
begin
  if c is TInOutContactModel then
    case c.ContactType of
      ctIn: result := ctOut;
      ctOut: result := ctIn;
      else result := ctBi;
    end
  else result := c.ContactType;
end;

function  TContactFilter.AcceptContact(c: TContactModel):boolean;
var
  n: integer;
  v: string;
begin
  Result:=true;

  if engbType then Result:=Result and
    (c.OutType in OutTypes)      and (ContactType(c) in ContactTypes) and
    (c.OutOptions in OutOptions) and (c.OutOwnerType in OutOwnerTypes);

  if engbChangedInRange and Result then
    begin
      n:=c.ViewHistory.ChangingCount(ChangingTimeFrom, ChangingTimeTo);
      Result:=Result and (n>=ChangingCounterFrom) and (n<=ChangingCounterTo);
    end;

  if engbHaveValueInRange and Result then
    begin
      if ValueInRangeSys=2 then
        begin
          if HaveMetaSymbols(ValueInRangeValue) then
            Result:=c.ViewHistory.HasValueInRange(ValueInRangeEditTimeFrom, ValueInRangeEditTimeTo, ValueInRangeValue )
          else
            Result:=c.ViewHistory.HasExactValueInRange(ValueInRangeEditTimeFrom, ValueInRangeEditTimeTo, ValueInRangeValue);
        end
      else
        if HaveMetaSymbols(ValueInRangeValue) then
          Result:=c.ViewHistory.HasSysValueInRange(ValueInRangeEditTimeFrom, ValueInRangeEditTimeTo, ValueInRangeValue, ValueInRangeSys)
        else
          begin
          // без метасимволов можно перегнать образец в двоичную строку и
          // сравнивать прямо, а иначе надо постоянно гнать значения
          // из двоичной в систему образца
            v:=SystemExchange(ValueInRangeValue, ValueInRangeSys, 2);
            Result:=false;
            if Length(v)>c.Dimension then exit else
              if Length(v)<c.Dimension then
                v:=RepChar('0', C.Dimension-length(ValueInRangeValue))+v;
            Result:=c.ViewHistory.HasExactValueInRange(ValueInRangeEditTimeFrom, ValueInRangeEditTimeTo, v);
          end;
    end;

  if engbDimensionInRange and Result then
    Result:=(c.Dimension>=DimensionInRangeFrom) and (c.Dimension<=DimensionInRangeTo);

  if engbNames and result then
    begin
      if NamesSensContact then Result:=EqualStr(NamesContact, c.Name) else
        Result:=EqualStr(UpperCase(NamesContact), UpperCase(c.Name));
      if NamesSensCorpus then result:=result and EqualStr(NamesCorpus, c.Name) else
        result:=result and EqualStr(UpperCase(NamesCorpus), UpperCase(c.Name));
    end;

  if engbChangingSpeed and Result then
    Result:=c.ViewHistory.ChangingSpeedInRange(
         ChangintSpeedTimeFrom, ChangintSpeedTimeTo,
         ChangintSpeedSpeedFrom,ChangintSpeedSpeedTo, ChangintSpeedAll);
  
end;

function  TEmpty.AcceptContact(c: TContactModel):boolean;
begin
  Result:=true;
end;

function  TEmpty.AcceptCorpus(c: TCorpusModel):boolean;
begin
  Result:=true;
end;

function  TEmpty.AcceptScheme(c: TSchemeModel):boolean;
begin
  Result:=true;
end;

procedure EditFilters;
begin
  if not Assigned(EditFiltersForm) then Application.CreateForm(TEditFiltersForm, EditFiltersForm);
  ShowWindow(EditFiltersForm);
end;

procedure LoadStandardFilters;
begin
  Filters.FileName := ExtractFileDir(MainForm.DSKName)+SystemFile+'.'+FilterExtension;
end;

initialization
  RegClass(TFilter);
  RegClass(TAnd);
  RegClass(TOr);
  RegClass(TNotAnd);
  RegClass(TNotOr);
  RegClass(TEmpty);
  RegClass(TContactFilter);
  Filters:=TFilter.Create('', ftRoot);
  Exclude(Filters.Options, foRename);
  Empty:=TEmpty.Create('', ftRoot);

finalization
  Filters.Free;
  Empty.Free;

end.
