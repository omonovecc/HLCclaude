unit ContactModel;

interface

Uses
  comctrls, Classes, Windows, Resources, SysUtils,
  UCorpus, DataSources, SystemPlus, Modeling, LineModel,
  UMessageWindow, UConsts, PreModeling,
  IntTypes, UScheme, EnvOptionsForm, USystem,
  TimeNavigatorForm;

const IniChar = 'U'; // initial state for lines of contacts

Type
  TContactModel = class(TBaseModel, IContact)
    private
      iter_list : TList;
      fSettedValueStr : string; // для быстрого доступа - fSettedValue
      fSettedValue    : PChar; // что сейчас подано контактом на линии (через SetValueBy как правило
      FLineValueStr   : string; // Что читается с линий (на самом деле)
      FLineValue      : PChar;
      FValueStr       : string; // Что выдается при чтении (например инверсия FLineValue для NOT);
      FValue          : PChar;
// Значение, которое читается внешними моделями. Как правило fValueForRead=fValue, но
// некоторые модели (фронты например) обрабатывают fValue что бы получить fValueForRead
      fValueForRead   : PChar;
{ Число контактов из FLinks ссылки на которые были найдены при анализе
  схемы (внутренние). После могут быть добавлены другие (например для
  связи входа схемы и контакта корпуса этой схемы)        }
      FFixContacts : integer;
      FOriginal    : TContactModel; // С кого сделана копия (через Copy)
      FIndex : integer; // Индекс контакта в списке контактов схемы
      // Признак, что модель пересчета установлена
      FLockedOnChange : boolean;
      FPos         : TPoint; // Для сообщений об ошибках
      FID          : TID;
      FName        : string; // Имя контакта

      FSon          : TContactModel;
      FManager      : TModelManager;
      FOutType      : TOutType;     // otNormal, otZ, otOC, otOE
      FContactType  : TContactType; // ctIn, ctOut, ctBi
      FOutOptions   : TOutOptions;  // ctLine, ctDOT, ctCLK, ctDOTCLK, ctBus, ctDOTBus
      FDimension    : word;
      FLines        : TLinesManager;{ Собственно линии (линия может
                                      принадлежать нескольким TContactModel)}
      FTraced       : boolean; // сохранять историю
      FCorpusModel  : TObject; //  TCorpusModel, TSchemeModel - корпус модели
      fContact      : TContact;
      FLocked       : boolean; // Для блокировки бесконечной рекурсии
      fOutOwnerType : TOutOwnerType;
// IContact interface methods -------------------------------------------------------------
      function GetActiveHistoryType: HResult; stdcall; // ahReadValue, ...
//      function GetHistory(AHistoryType: integer):pointer; stdcall; // TBaseHistory
      procedure GetHistory(AHistoryType: integer; Var H : IHistory); stdcall;

      function GetHistoryLength       (aHistory: pointer):HResult; stdcall;
      function GetHistoryValue        (aHistory: pointer; AIndex: integer; var ATime: comp):PChar; stdcall;
      function GetHistoryValueIndex   (aHistory: pointer; ATime: comp):HResult; stdcall;

      function GetCurrentHistoryValue (aHistory: pointer):PChar; stdcall;
      function GetHistoryValueAtTime  (aHistory: pointer; ATime: comp):PChar; stdcall;

      procedure SetChangeHandler      (aHandler: PContactChangeHandler; aP1, aP2: pointer); stdcall;
// ----------------------------------------------------------------------------------------
      // Вычислить Value по состояниям на линиях
      procedure   SetMaster(aMaster: TObject);
      function    GetLink(i : integer):TContactModel;
      function    GetLinksCount:integer;
      property    Original: TContactModel read FOriginal write FOriginal;

    protected
      property    PID: TID read FID write FID;
{ Для сохранения в трассу различных значений (либо по состояниям линий,
  либо установленных контактом на линии! По умолчанию ничего не делают.}
      procedure   LineValueChanged; virtual;
{ True- сохранять в трассу значения линий, иначе - подаваемые значения }
      property    PPosition: TPoint read FPos write FPos;
      function    GetViewHistory: TBaseHistory; virtual;
      function    GetViewHistoryByType(CV : TContactViewType) : TBaseHistory;
      function    GetContactChanges:HResult; override;
      function    GetValue:PChar;
      procedure   SetLines(L: TLinesManager);
    public
      fDelay: TTime;
      Direct     : boolean; // fully direct-optimized
      fDelayValue: string;
      CallOnChange      : boolean;
    // в некоторых режимах оптимизации, если по смыслу OutputStateHistory = LineStateHistory,
    // то OutputStateHistoryForWrite=nil, а OutputStateHistory = LineStateHistory.
      OutputStateHistoryForWrite : TOutputHistory;
      OutputStateHistory : TBaseHistory;
      LineStateHistory   : TBaseHistory;
    public
       //TContactDataSource;

      DGroups    : TList; 
      Groups     : TList; // TLinesGroup список групп этого контакта
      FLinks     : TList; // Список TContactModel с которыми имеет общие линии
      ForceRight : boolean;
      ValueManager : TBufManager;
{$IFDEF Debug}
      DeviceName  : string;
      ContactName : string; { Полное имя контакта (имя устройства+имя контакта) }
      procedure   AboutMyself(D : TStrings); override;
{$ENDIF}
      property    Son : TContactModel read FSon write FSon;
      property    LockedOnChange: boolean read FLockedOnChange write FLockedOnChange;
      property    OutOwnerType:TOutOwnerType read fOutOwnerType write fOutOwnerType;
      // Master=CorpusModel is TCorpusModel or TSchemeModel
      property    CorpusModel:TObject read FCorpusModel;
      property    Master: TObject read fCorpusModel write SetMaster;
      property    Locked: boolean read FLocked write FLocked; //S
      property    ViewHistory: TBaseHistory read GetViewHistory;
      property    FixContacts: integer read FFixContacts write FFixContacts;
      property    Lines: TLinesManager read FLines write SetLines;
      property    Index: integer read FIndex write FIndex;
(*    { Устанавливает такой тип, как у контакта C (вход схемы=выход корпуса) }
      procedure   GetTypeFrom(C : TContactModel);*)
      { Возвращает значение, которое следует сохранить в трассу! }
      property    Position: TPoint read FPos;
      property    ID: TID read FID;
// DirectValue - указатель на строку, где сохраняются значения (авт. перед вызовом модели)
// Value       - то же, но с вызовом пересчета (для всех остальных, без автомата)
      property    Value: PChar read GetValue;
      property    DirectValue: PChar read fValue; //GetValue;
      property    DirectValueForRead: PChar read fValueForRead; //GetValue;
      property    Manager: TModelManager read FManager;
      property    Links[i : integer]:TContactModel read GetLink;
      property    LinksCount: integer read GetLinksCount;
      procedure   AddLink(ALink : TContactModel);
      property    Dimension: word read FDimension write FDimension;
      property    ContactType: TContactType read FContactType write FContactType;
      property    OutType: TOutType read FOutType;
      property    OutOptions: TOutOptions read FOutOptions;
      property    Name: string read FName;
      property    Traced: boolean read FTraced write FTraced;
      property    Contact: TContact read fContact write fContact;

      procedure   AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode); override;
{ ADepth - Глубина пересчета (0-не пересчитывать, 1-пересчитывать себя,
  2-пересчитывать прямых соседей, ... , бесконечность-пересчитать весь граф. }
      procedure   OnChange; virtual; { При изменении контактов }
      procedure   SetValueBy(P : pchar); virtual; //! abstract;
      procedure   SetBitValueBy(Index : integer; P : char); virtual; //! abstract;
      procedure   CallGroupChanges;
    published
      procedure   DoSetValueAfter;
    public
      procedure   CalcValue; virtual; abstract;
      function    SameName(AName : string):boolean;

      constructor Create(AManager : TModelManager; ACorpus : TObject; AContact : TContact; AID : TID; AList : TList);
      constructor CreateCopy(ACorpus : TObject;APattern : TContactModel; ALinesList : TList);
      destructor  Destroy; override;
{ Преобразует список связей FLinks: TContact -> TContactModel }
      procedure   PostCompile;

      function    GetPath: TList;
      Function    GetPathAsString : string; override;
      function    DetViewHistory(V : TContactViewType):TBaseHistory;

      procedure   LinkWithContact(AContact : TContactModel);
      procedure   UnLinkWithContact(AContact : TContactModel);

      function    Writer:boolean; // Для некоторых даже CanWrite=true, но Writer=false (например вход неглавной схемы-на него никто не может подать значение никогда)
      function    CanWrite:boolean;// Признак, что может выставлять значение на выход
      function    CanRead:boolean;
{ Переносит значение, отредактированное в редакторе в систему моделирования }
      procedure   ImportValue(AValue : string); virtual;
{ True - если значения корректно для данного формата }
      function    ValidValue(AValue : string):boolean;
      function    PValidValue(AValue : PChar):boolean;
      function    Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel; virtual;
{ После того, как все контакты схемы созданы (через Copy) нужно установить
  у них ссылки друг на друга (вызвав у все SetLinks) }
      procedure   SetLinks(AOwnerContactsList : TList);
// Добавить в список ВСЕ контакты, с которыми имеет общие линии
      procedure   FindLinkedContacts(l : TList);
      procedure   OnFindLinkedContacts(c : TContactModel);
// То же, только создает новый список
      function    GetLinkedContacts:TList;

      Procedure   Pack; // Pack lists
      procedure   Error(AError : TMessageType; AMsg : string; HelpCtx : integer);
      procedure   DirectOptimization;
      procedure   MakeDirectSendList;

      procedure   DoChangeValue; // ActiveModel.Data -> pChar!!!
  end;

  TSimpleContactModel = class(TContactModel)
  public

    procedure   CalcValue; override;
    procedure   SetValueBy(P : pchar); override;
    procedure   SetBitValueBy(Index : integer; P : char); override;

    function    Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel; override;

    constructor Create(AManager : TModelManager; ACorpus : pointer; AContact : TContact; AID : TID; AList : TList);
  end;

  TNotContactModel = class(TSimpleContactModel)
    Private
    public
      procedure   CalcValue; override;
      procedure   SetValueBy(P : pchar); override;
      procedure   SetBitValueBy(Index : integer; P : char); override;
      procedure   ImportValue(AValue : string); override;

      function    Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel; override;

      constructor Create(AManager : TModelManager; ACorpus : pointer; AContact : TContact; AID : TID; AList : TList);
      destructor  Destroy; override;
  end;

  TFrontContactModel = class(TContactModel)
    private
      fOldValue        : char;
      FCLKState        : char;
      fStrValueForRead : string;
       { Вычислить Value по состояниям на линиях }
   published
      procedure   ExecOnChange; // Выполняет пересчет (действительно)
      procedure   ResetIntState;
      procedure   InitialSection;
    public
      procedure   OnChange; override; { При изменении контактов }
      procedure   CalcValue; override;
      procedure   SetValueBy(P : pchar); override;
      function    Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel; override;
      constructor CreateCopy(ACorpus : TObject;APattern : TContactModel; ALinesList : TList);
      constructor Create(AManager : TModelManager; ACorpus : TObject; AContact : TContact;
                         AForward : boolean; AID : TID; AList : TList);
  end;

  TInOutContactModel = class(TSimpleContactModel)
  end;

implementation

Uses
  SchemeModel, CorpusModel, Phrase, ULanguage, ModelingSession;

procedure   TContactModel.DoChangeValue; // ActiveModel.Data -> pChar!!!
begin
  SetValueBy(ActiveModel.Data); // without ending #0!!!
  ValueManager.Release(ActiveModel.Data);
end;

function    TContactModel.DetViewHistory(V : TContactViewType):TBaseHistory;
begin
  case V of
    vtLineStateOnly   : Result := LineStateHistory;
    vtOutputStateOnly : Result := OutputStateHistory;
    vtBothStates      :
      if ContactType=ctIn then Result:=LineStateHistory else Result:=OutputStateHistory;
    else raise exception.create('TreeModels.pas: TTreeContactModel.GetViewHistory');
  end;
end;

function TContactModel.GetPath: TList;
{ Маршрут:
  OnScheme    // 1 - Scheme, 0 - Corpus
  Contact_ID
  CorpusN_ID
  ..
  Corpus2_ID
  Corpus1_ID

  Т.е. Top.Corpus1.Scheme.Corpus2.Scheme. ... .CorpusN[.Scheme].Contact
}
var
  Cur: TCorpusModel;
begin
  Result:=TList.Create;
  try
    if CorpusModel is TSchemeModel then
      begin
        Result.Add(pointer(1));
        Cur:=TSchemeModel(CorpusModel).Corpus;
      end
    else
      begin
        Result.Add(pointer(0));
        Cur:=TCorpusModel(CorpusModel);
      end;
    Result.Add(pointer(ID));
    while Assigned(Cur) do
      begin
        Result.Add(pointer(Cur.ID));
        Cur:=Cur.Master.Corpus;
      end;
  except
    Result.Free;
    raise;
  end;
end;

procedure TContactModel.AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode);
begin
  aNodes.AddChildObject(aOwner, Name, Self);
end;

Function    TContactModel.GetPathAsString : string;
var l: TList;
Begin
  try
    l := GetPath;
    Result:=ListToStr(l);
    l.free;
  except
    Result:='';
  End;
End;

{========================== TContactModel ==========================}

function TContactModel.GetActiveHistoryType: HResult; stdcall; // ahReadValue, ...
begin
  Result:=ahReadValue;
end;

procedure TContactModel.GetHistory(AHistoryType: integer; Var H : IHistory);
begin
  case AHistoryType of
    ahReadValue  : h:=LineStateHistory;
    ahWriteValue : h:=OutputStateHistory;
    else h:=nil;
  end;
end;

{function TContactModel.GetHistory(AHistoryType: integer):pointer; stdcall; //TBaseHistory
begin
  case AHistoryType of
    ahReadValue  : Result:=LineStateHistory;
    ahWriteValue : Result:=OutputStateHistory;
    else Result:=nil;
  end;
end;}

function TContactModel.GetHistoryLength(aHistory: pointer):HREsult; stdcall;
begin
  Result := TBaseHistory(aHistory).Count;
end;

function TContactModel.GetHistoryValue(aHistory: pointer; AIndex: integer; var ATime: comp):PChar; stdcall;
begin
//  Result    :=PChar(FTmpValue);
  Result:=nil;
end;

function TContactModel.GetHistoryValueIndex(aHistory: pointer; ATime: comp):HREsult; stdcall;
begin
  Result := -1; //TBaseHistory(aHistory).TimePos[ATime];
end;

function TContactModel.GetCurrentHistoryValue (aHistory: pointer):PChar; stdcall;
begin
//  fTmpValue := TBaseHistory(aHistory).ReadAtTime(TimeCommander.TN.CurrentTime);
//  Result    := PChar(fTMPValue);
  Result:=nil;
end;

function TContactModel.GetHistoryValueAtTime(aHistory: pointer; ATime: comp):PChar; stdcall;
begin
//  fTmpValue := TBaseHistory(aHistory).ReadAtTime(aTime);
//  Result    := PChar(fTMPValue);
  Result:=nil;
end;

procedure TContactModel.SetChangeHandler(aHandler: PContactChangeHandler; aP1,aP2: pointer); stdcall;
begin
end;

procedure   TContactModel.Error(AError : TMessageType; AMsg : string; HelpCtx : integer);
begin
  TCorpusModel(CorpusModel).error(AError, AMsg, HelpCtx, Self);
end;

Procedure   TContactModel.Pack; // Pack lists
Begin
  if Assigned(FLinks) then FLinks.Pack;
End;

function TContactModel.GetContactChanges:HResult;
begin
  result := 0;
  if assigned(OutputStateHistory) then inc(Result,OutputStateHistory.Count);
  if assigned(LineStateHistory) then inc(Result,LineStateHistory.Count);
end;

// Добавить в список ВСЕ контакты, с которыми имеет общие линии
const
  find_iter_Key : int64 = 0;

procedure   TContactModel.FindLinkedContacts(l : TList);
var i: integer;
begin
  inc(find_iter_Key);
  for i:=0 to Lines.fLines.count-1 do
    TLine(Lines.fLines.list[i]).iter_Key := find_iter_Key;
  iter_list := l;
  Session.ForEachContactModel(OnFindLinkedContacts);
end;

procedure   TContactModel.OnFindLinkedContacts(c : TContactModel);
var i: integer;
begin
  for i:=0 to c.Lines.fLines.count-1 do
    if TLine(c.Lines.fLines.list[i]).iter_Key = find_iter_Key then
      begin
        iter_list.Add(c);
        exit;
      end;
end;

// То же, только создает новый список
function    TContactModel.GetLinkedContacts:TList;
begin
  Result:=TList.Create;
  FindLinkedContacts(Result);
end;

// Возвращает один из двух (OutputStateHistory или LineStateHistory),
// тот, который должен отображаться при текущих настройках
function    TContactModel.GetViewHistory: TBaseHistory;
{ Аналог функции - TTreeContactModel... }
begin
  case Options.ContactViewType of
    vtLineStateOnly   : Result:=LineStateHistory;
    vtOutputStateOnly : Result:=OutputStateHistory;
    vtBothStates      :
      if ContactType=ctIn then Result:=LineStateHistory else Result:=OutputStateHistory;
    else raise exception.create('ContactModel: TContactModel.GetViewHistory');
  end;
end;

function    TContactModel.GetViewHistoryByType(CV : TContactViewType) : TBaseHistory;
{ Аналог функции - TTreeContactModel... }
begin
  case CV of
    vtLineStateOnly   : Result:=LineStateHistory;
    vtOutputStateOnly : Result:=OutputStateHistory;
    vtBothStates      :
      if ContactType=ctIn then Result:=LineStateHistory else Result:=OutputStateHistory;
    else raise exception.create('ContactModel: TContactModel.GetViewHistoryByType');
  end;
end;

// Для некоторых даже CanWrite=true, но Writer=false (например вход неглавной
// схемы-на него никто не может подать значение никогда)
function    TContactModel.Writer:boolean;
begin
  result := false;
  if not CanWrite then exit;
  if Master is TSchemeModel then result := false else
    result := TCorpusModel(Master).Writer; //Master is TDLLLinker;
  if not result then result := Session.Model=CorpusModel; // на главной схеме контакт ?
end;

{ Признак, что может выставлять значение на выход }
function    TContactModel.CanWrite:boolean;
begin
  Result:=ContactType in TContactTypeWriteable;
(*  Result:=OutType in [otOut, otBi, otZ, otOC, otOE];*)
end;

function    TContactModel.CanRead:boolean;
begin
  Result:=ContactType in TContactTypeReadable;
(*  Result:=OutType in [otOut, otBi, otZ, otOC, otOE];*)
end;

{ Переносит значение, отредактированное в редакторе в систему моделирования }
procedure   TContactModel.ImportValue(AValue : string);
begin
  if not Assigned(Self) then raise exception.create('Error');
  SetValueBy(PChar(repchar('0',Dimension-length(aValue))+aValue));
end;

{ True - если значения корректно для данного формата }
function    TContactModel.PValidValue(AValue : PChar):boolean;
begin
  Result:=false;
  if (Length(AValue)>dimension) or (Length(AValue)<1) then exit;
  if OutType in [otZ,otOC,otOE] then result := ValidBiStr3(aValue, dimension) else result := ValidBiStr2(aValue, dimension);
end;

function    TContactModel.ValidValue(AValue : string):boolean;
begin
  Result := PValidValue(PChar(aValue));
end;

procedure   TContactModel.LineValueChanged;
begin
end;

procedure   TContactModel.SetValueBy(P : pchar);
begin
end;

procedure   TContactModel.SetBitValueBy(Index : integer; P : char);
begin
end;

procedure   TContactModel.CallGroupChanges;
var
  i: integer;
  l: PPointerList;
begin
  l := Groups.List;
  for i:=0 to Groups.Count-1 do
    TLinesGroup(l[i]).OnChange;
  if Assigned(OutputStateHistoryForWrite) then
    OutputStateHistoryForWrite.Add(fSettedValueStr);
end;

procedure TContactModel.MakeDirectSendList;
var
  i : integer;
  l : PPointerList;
begin
  if not (CanRead and (Master is TDLLLinker)) then exit;
// если есть линии, по которым не поддерживается прямая пересылка, то нужно
// будет пересчитывать значение контакта перед каждым стартом модели :(
  if not Direct or (OutOptions in [ooDOT, ooClk, ooDOTClk, ooDOTBus]) then
    TDLLLinker(Master).fRContacts.Add(Self);
  l := Lines.fLines.List;
  for i:=0 to Lines.fLines.count-1 do
    if TLine(l[i]).Direct then TLine(l[i]).DirectValues.Add(@DirectValue[i]);
end;

procedure   TContactModel.DirectOptimization;
var
  i : integer;
begin
  for i:=0 to Groups.count-1 do
    TLinesGroup(groups.list[i]).DirectOptimization;
  // если все линии с прямой рассылкой - уст. флаг Direct
  for i:=0 to Lines.fLines.count-1 do
    if not TLine(Lines.fLines.list[i]).Direct then exit;
  Direct := true;
  // если все линии - с прямой рассылкой, то нет смысла сохранять трассу
  // выходных значений (она будет совпадать с историей линий)
  // однако так делать нельзя в режиме отображения вых. схем (Options.SchemeOutputValue=true)
  if Options.SchemeOutputValue or Assigned(OutputStateHistoryForWrite) then exit;
  OutputStateHistoryForWrite.Detach{$IFDEF DInfo}(Self){$ENDIF};
  OutputStateHistoryForWrite := nil;
  OutputStateHistory := Touch(LineStateHistory{$IFDEF DInfo},Self{$ENDIF});
end;

procedure   TContactModel.DoSetValueAfter;
begin
  SetValueBy(PChar(fDelayValue));
end;

procedure   TContactModel.UnLinkWithContact(AContact : TContactModel);
var n: integer;
begin
  n:=FLinks.IndexOf(AContact);
  if n>=0 then FLinks.Delete(n);
  n:=AContact.FLinks.IndexOf(Self);
  if n>=0 then AContact.FLinks.Delete(n);

  for n:=0 to Lines.Count-1 do
    TLine(FLines[n]).UnLink(aContact.FLines[n]);
end;

// спаивает контакты схемы и ее корпуса
// вызывается у контакта корпуса (Son - контакат схемы TInOutContactModel)
//
procedure   TContactModel.LinkWithContact(AContact : TContactModel);
begin
  fLinks.Add(AContact);        { Ссылки - для предупреждения об изменениях }
  AContact.fLinks.Add(Self);
  Lines.Link(AContact.Lines); { Спаять линии - для синхронных изменений }
end;

procedure   TContactModel.PostCompile;
var
  i : integer;
  p : TContact;
begin
  FLinks.Pack;
  for i:=0 to FLinks.Count-1 do
    begin
      p         := fLinks[i]; {???????????}
      fLinks[i] := P.ContactModel;
{      P.ContactModel:=nil;  НЕЛЬЗЯ!!! - несколько эл-ов иогут ук-ть на один!!!}
    end;
end;

function    TContactModel.GetLink(i : integer):TContactModel;
begin
  GetLink:=FLinks[i];
end;

function    TContactModel.GetLinksCount:integer;
begin
  Result:=FLinks.Count;
end;

procedure TContactModel.AddLink(ALink : TContactModel);
begin
{ Если уже вставлялись внешние - обычные вставлять нельзя! }
  if FLinks.Count>FixContacts then
    raise exception.create('ContactModel.pas: TContactModel.AddLink');
  FLinks.Add(ALink);
  FixContacts:=FLinks.Count;
end;

{$IFDEF Debug}
procedure   TContactModel.AboutMyself(D : TStrings);
var
  i : integer;
  s : string;
begin
  inherited AboutMyself(D);
  D.Add('');
  Case ContactType of
    ctIn  : s:='In-';
    ctOut : s:='Out-';
    ctBi  : s:='Bi-';
  end;
  Case OutType of
    otNormal : s:=s+'Normal';
    otZ      : s:=s+'Z';
    otOE     : s:=s+'OE';
    otOC     : s:=s+'OC';
  end;
  D.Add(s+'['+IntToStr(Dimension)+']');
  D.Add('Links ('+IntToStr(FLinks.Count)+') :');
  for i:=0 to FLinks.Count-1 do
    D.Add(IntToStr(i)+': '+TContactModel(FLinks[i]).VClassName);
  D.Add('Lines ('+IOS(FLines.Count)+'):');
  for i:=0 to FLines.Count-1 do
    D.Add(ios(i)+' '+TLine(FLines[i]).State+' '+TLine(FLines[i]).StateToStr(True)+' '+TLine(FLines[i]).StateToStr(false));
end;
{$ENDIF}

function TContactModel.Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel;
begin
  Result:=nil; { Копии будут создавать наследники! }
end;

procedure TContactModel.SetLinks(AOwnerContactsList : TList);
Var
  i : integer;
  c : TContactModel;
begin
{========== Ищем контакты с которыми связан =====================}
  FLinks:=TList.Create;
  for i:=0 to Original.FixContacts-1 {Original.FLinks.Count-1} do
    begin
      c:=AOwnerContactsList[TContactModel(Original.FLinks[i]).Index];
      AddLink(c);
    end;
end;

constructor TContactModel.CreateCopy(ACorpus : TObject;{TCorpusModel} APattern : TContactModel; ALinesList : TList);
Var
  i           : integer;
  l           : TLine;
begin
  inherited Create;
  Groups := TList.Create;
//  Attach{$IFDEF DInfo}(Self){$ENDIF}; // Attach to self!
  Inc(CountContactModel);
  Original:=APattern;
  PID:=APattern.ID;
{$IFDEF Debug}
  ContactName:=APattern.ContactName;
{$ENDIF}
  Locked:=false;
  Traced:=APattern.Traced;
  PPosition:=APattern.Position;
(*{ Проверка на недопустимые комбинации }
  if (AContact.OType=mtCLK) and (AContact.Dimension<>1) then
  *)
  FManager     :=APattern.Manager;
  FOutType     :=APattern.OutType;
  FContactType :=APattern.ContactType;
  FOutOptions  :=APattern.OutOptions;
  Dimension    :=APattern.Dimension;
  ValueManager := TBufManager.Create(Dimension+1, 8);
  SetLength(fDelayValue, dimension);
  fSettedValueStr := RepChar('-',dimension);
  fSettedValue    := PChar(fSettedValueStr);
  FValueStr       := RepChar(IniChar,Dimension); {!!!!!!!!!!!!!!!!!!!!1 * !!!!!!!!!!!!1}
  FValue          := PChar(FValueStr);
  FLineValueStr   := RepChar(IniChar,Dimension);
  FLineValue      := PChar(fLineValueStr);
  fValueForRead   := fValue;
{========== Инициализируем линии контакта =====================}
  Lines:=Touch(TLinesManager.Create{$IFDEF DInfo},Self{$ENDIF});
  for i:=0 to APattern.Lines.Count-1 do
    begin
      l:=ALinesList[APattern.Lines[i].Index];
      Lines.Add(l);
      l.Contacts.add(Self);
    end;
  CallOnChange := aPattern.CallOnChange;
  Master:=ACorpus;
  FName:=APattern.Name;
  Index:=APattern.Index;
  if aCorpus is TDLLLinker then
    begin
      fDelay := TCorpusModel(aCorpus).Delay;
      if canWrite and Traced then
        begin
          OutputStateHistoryForWrite := Touch(TOutputHistory.Create(Dimension){$IFDEF DInfo},Self{$ENDIF});
          OutputStateHistory         := Touch(OutputStateHistoryForWrite{$IFDEF DInfo},Self{$ENDIF});
        end;
    end;
end;

constructor TContactModel.Create(AManager : TModelManager; ACorpus : TObject; AContact : TContact; AID : TID; AList : TList);
Var
  i,j         : integer;
  p           : TContactPreModeling;
  l           : TLinePreModeling;
  c           : pointer;
  pl          : PPointerList;
begin
  inherited Create;
//  Attach{$IFDEF DInfo}(self){$ENDIF}; // Attach to self!
  Inc(CountContactModel);
  PID:=AID;
{$IFDEF Debug}
  if not Assigned(AContact) then
    raise exception.create('ContactModel.PAS TContactModel.Create AContact=nil')
  else
    if not (AContact is TContact) then
      raise exception.create('ContactModel.PAS TContactModel.Create AContact type error');
  if TObject(aContact) is TIOContact then
    ContactName:=TContact(AContact).Name
  else
    ContactName:=TContact(aContact).Owner.Name+' - '+TContact(AContact).Name;
{$ENDIF}
  Locked := false;
  Traced := not AContact.HideValue and Options.SaveTrace and not Options.VHDL_making;
  PPosition:=AContact.Position;
(*{ Проверка на недопустимые комбинации }
  if (AContact.OType=mtCLK) and (AContact.Dimension<>1) then
  *)
  FManager     :=AManager;
{  DataSrc.Attach;??????????????????}
  FOutType     :=ptToOutType(AContact.PType);
  FContactType :=mtToContactType(AContact.MType);
  FOutOptions  :=ctToOutOptions(AContact.CType);
  Dimension    :=AContact.Dimension;
  ValueManager := TBufManager.Create(Dimension+1, 8);
  SetLength(fDelayValue, dimension);
  fSettedValueStr := RepChar('-',dimension);
  fSettedValue    := PChar(fSettedValueStr);
  FValueStr       := RepChar(IniChar,Dimension); {!!!!!!!!!!!!!!!!!!!!!!! * !!!!!!!!!!!!!}
  FValue          := PChar(fValueStr);
  FLineValueStr   := RepChar(IniChar,Dimension);
  FLineValue      := PChar(fLineValueStr);
  fValueForRead   := fValue;
{========== Инициализируем линии контакта =====================}
  P:=AContact.PreModelingInfo;
  if Assigned(P) then
    begin
      Lines:=Touch(TLinesManager.TakeFromContact(P){$IFDEF DInfo},Self{$ENDIF});
      pl := lines.fLines.list;
      for i:=0 to Lines.fLines.count-1 do
        TLine(pl[i]).Contacts.add(Self);
    end;
{========== Ищем контакты с которыми связан =====================}
  FLinks:=TList.Create;
  if Assigned(p) then
    for i:=0 to p.Count-1 do { Цикл по линиям }
      begin
        l:=p[i];
        for j:=0 to l.Count-1 do { Цикл по связям линий }
          begin
            c:=l[j].Owner.Contact; { Контакт, с которым связан }
            if FLinks.IndexOf(c)<0 then
              AddLink(c);
          end;
      end;    
{ FLinks: TContact -> TContactModel ????? }
{$IFDEF Debug} if not Assigned(AContact) then raise exception.create('Error'); {$ENDIF}
  AContact.ContactModel:=Self; { Потребуется для установки связи TContact -> TContactModel }
  CallOnChange := (aCorpus is TDLLLinker) and (ContactType in [ctIn, ctBi]); { Только по изменениям на входе стартовать модель!}
  Master:=ACorpus;
//  Delay:=AContact.Delay;
  FName:=AContact.Name;
  if Assigned(AList) then Index:=AList.Add(Self) else Index:=-1;
  Groups := TList.Create;
  if aCorpus is TDLLLinker then
    begin
      fDelay := TCorpusModel(aCorpus).Delay;
      if canWrite and Traced then
        begin
          OutputStateHistoryForWrite := Touch(TOutputHistory.Create(Dimension){$IFDEF DInfo},Self{$ENDIF});
          OutputStateHistory         := Touch(OutputStateHistoryForWrite{$IFDEF DInfo},Self{$ENDIF});
        end;
    end;
end;

procedure TContactModel.SetMaster(aMaster: TObject);
begin
  fCorpusModel := aMaster;
  if Master is TSchemeModel then OutOwnerTYpe:=otOnScheme else
    if TCorpusModel(Master).Principical then OutOwnerTYpe:=otOnPrincipical
    else OutOwnerTYpe:=otOnCorpus;
end;

destructor  TContactModel.Destroy;
var I : integer;
begin
  ValueManager.Free;
  For I:=0 to Groups.Count-1 do
    if not (TObject(Groups.List[I]) is TPublic) then
      Self:=Self; 
//  FreePublicList(Groups{$IFDEF DInfo},nil{$ENDIF});
//  {!SFreePublic}Groups.Free; //!S{$IFDEF DInfo},Self{$ENDIF});
  OutputStateHistoryForWrite.Detach{$IFDEF DInfo}(Self){$ENDIF};
  LineStateHistory.Detach{$IFDEF DInfo}(Self){$ENDIF};
  OutputStateHistory.Detach{$IFDEF DInfo}(Self){$ENDIF}; //!S

  try
    Lines.Detach{$IFDEF DInfo}(Self){$ENDIF}; //Free;
  except
    Self:=Self;
  end;

  FLinks.Free;
  inherited Destroy;
end;

function    TContactModel.SameName(AName : string):boolean;
begin
  SameName:=StrIComp(PChar(Name),PChar(AName))=0;
end;

procedure   TContactModel.OnChange;
var i: integer;
begin
{ TODO : Need to be optimized }
  Locked := true;
  if fCorpusModel is TDLLLinker then
    TCorpusModel(fCorpusModel).Exec
  else
    for i:=0 to fLinks.count-1 do
      with TContactModel(fLinks.list[i]) do
        if CallOnChange and not Locked then OnChange;
  Locked := false;      
end;

{========================== TSimpleContactModel ==========================}
{ In,Bi  - возвращает то, что реально считывается с линии
  Прочие - возвращает то, что выставляется на линии  }

procedure   TSimpleContactModel.SetValueBy(P : PChar);
var
  i : integer;
  l : PPointerList;
begin
  if StrComp(p,FSettedValue)=0 then exit else l := Lines.fLines.list;
  for i:=0 to Dimension-1 do
    TLine(l[i]).ChangeR(OutType, FSettedValue[i], P[i]);
  Move(p^, fSettedValue^, dimension); //  FSettedValue := P;
  CallGroupChanges;
end;

procedure   TSimpleContactModel.SetBitValueBy(Index : integer; P : char);
begin
  if p=FSettedValue[Index] then exit
    else
      TLine(Lines.fLines[Index]).ChangeR(OutType, FSettedValue[Index], P);
  fSettedValue[Index]:=P;
  CallGroupChanges;
end;

function TContactModel.GetValue:PChar;
begin
  CalcValue;
  result := fValueForRead;
end;

procedure   TContactModel.SetLines(L: TLinesManager);
begin
  if FLines<>nil then
    FLines:=FLines;
  FLines:=L;
end;
{
  Перед вызовом модели вызывается CalcValue, поскольку состояния линий могли
  измениться внутри, но это не отразилось снаружи (TLine.Valid=false - нужно
  вызвать
}
procedure TSimpleContactModel.CalcValue;
var
  i : integer;
  l : PPointerList;
  s : PChar;
begin
  l := Lines.fLines.List;
  s := FLineValue;
  for i:=0 to Dimension-1 do
    begin
      s^ :=TLine(l[i]).State;
      inc(s);
    end;
  Move(FLineValue^, FValue^, Dimension);
end;

function TSimpleContactModel.Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel;
begin
  Result:=TSimpleContactModel.CreateCopy(ACorpus, Self, ALinesList);
end;

constructor TSimpleContactModel.Create(AManager : TModelManager; ACorpus : pointer; AContact : TContact; AID : TID; AList : TList);
begin
  inherited Create(AManager, ACorpus, AContact, AID, AList);
end;

{========================== TNotContactModel ==========================}

procedure   TNotContactModel.CalcValue;
begin
  inherited CalcValue; // LineValue, Value:=LineValue
  ComBinStr(FValue);
end;

procedure   TNotContactModel.ImportValue(AValue : string);
begin
  inherited SetValueBy(PChar(aValue)); // set without inverting
end;

procedure   TNotContactModel.SetValueBy(P : PChar);
var
  i : integer;
  c : char;
  l : PPointerList;
begin
  if ContactType=ctIn then exit; { Входы не могут устанавливать значения! }
  if AinvB(P, FSettedValue) then exit;
  l := Lines.fLines.List;
  for i:=0 to Dimension-1 do
    begin
      c:=P[i];
      if c='1' then c:='0' else
        if c='0' then c:='1';
      TLine(l[i]).ChangeR(OutType, FSettedValue[i], c);
      FSettedValue[i]:=c;
    end;
  CallGroupChanges;
End;

procedure   TNOTContactModel.SetBitValueBy(Index : integer; P : char);
begin
  if p='1' then p:='0' else
    if p='0' then p:='1';
  if p=FSettedValue[Index] then exit
    else
      TLine(Lines.fLines[Index]).ChangeR(OutType, FSettedValue[Index], P);
  fSettedValue[Index]:=P;
  CallGroupChanges;
end;

function TNotContactModel.Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel;
begin
  Result:=TNotContactModel.CreateCopy(ACorpus, Self, ALinesList);
end;

constructor TNotContactModel.Create(AManager : TModelManager; ACorpus : pointer; AContact : TContact; AID : TID; AList : TList);
begin
  inherited Create(AManager, ACorpus, AContact, AID, AList);
end;

destructor  TNotContactModel.Destroy;
begin
  inherited Destroy;
end;

{========================== TFrontContactModel ==========================}
(*===== Алгоритм работы
   Предположим в некоторый момент времени T происходит смена
   состояний линий: 0->1->0->...->0
   и при этом будет постоянно вызываться SetState, который
   при первом вызове запомнит Начальное состояние линии и
   обеспечит вызов InitialSection после окончания изменений на линиях.
   (Вызов InitialSection помещается в список моделей устройств которые
   будут вызваны после выполнения моделей текущего времени. Т.к. эти
   устройства могут воздействовать на контакты ТОЛЬКО С ЗАДЕРЖКОЙ (>0),
   то значение линии теперь меняться не будет - можно подвести итоги).

   InitialSection устанавливает (в случае возникновения перепада в
   момент T) значение на чтение =1 (если в этот же момент времени
   срабатывает устройства, которому принадлежит фронт, то оно может
   при считывании получить как 0 так и 1 !!!) и обеспечивает
   вызов ResetIntState через время =1.

   ResetIntState устанавливает значение для чтение =0.
*)

procedure   TFrontContactModel.InitialSection;
begin
  fValueForRead^:='1';
  TCorpusModel(CorpusModel).Exec;
  Manager.Add(ResetIntState, 1, lvDefineIn);
end;

procedure   TFrontContactModel.ResetIntState;
begin
  fValueForRead^ := '0';
  TCorpusModel(CorpusModel).Exec;
end;

procedure   TFrontContactModel.ExecOnChange; // Выполняет пересчет (действительно)
begin
  LockedOnChange := false;
  if TLine(Lines.fLines.List[0]).State=fCLKState then InitialSection;
end;

procedure   TFrontContactModel.OnChange; // called if not Direct-optimized only
begin
  if LockedOnChange then exit else LockedOnChange:=true;
  Manager.AddSub(ExecOnChange, lvDefineIn);
end;

procedure TFrontContactModel.CalcValue; // called if Direct-optimized only!
begin
  if not Direct then exit;                                   // если акл. оптимизация
  if fValue^=fOldValue then exit else fOldValue := fValue^;  // и изменилось сост. линии
  if fOldValue<>fCLKState then exit;                         // и это - фронт...
  fValueForRead^ := '1';
  Manager.Add(ResetIntState, 1, lvDefineIn);
end;

function TFrontContactModel.Copy(ACorpus : TObject; { TCorpusModel} ALinesList : TList):TContactModel;
begin
  Result:=TFrontContactModel.CreateCopy(ACorpus, Self, ALinesList);
end;

constructor TFrontContactModel.CreateCopy(ACorpus : TObject;APattern : TContactModel; ALinesList : TList);
begin
  inherited CreateCopy(ACorpus, APattern, ALinesList);
  FCLKState:=TFrontContactModel(APattern).FCLKState;
  fStrValueForRead := '0';
  fValueForRead    := PChar(fStrValueForRead);
end;

constructor TFrontContactModel.Create(AManager : TModelManager; ACorpus : TObject; AContact : TContact;
                                   AForward : boolean; AID : TID; AList : TList);
begin
  inherited Create(AManager, ACorpus, AContact, AID, AList);
  if (AContact.MType<>mtIn) or (AContact.Dimension<>1) then
    TCorpusModel(ACorpus).Error(erError, Ph(pherIncorrectContactParameters), 41, Self);
  if AForward then FCLKState := '1' else FCLKState := '0';
  fStrValueForRead := '0';
  fValueForRead    := PChar(fStrValueForRead);
end;

procedure   TFrontContactModel.SetValueBy(P : PChar);
begin
  InitialSection;
end;

//--------------------------------------------------------------------------
end.
