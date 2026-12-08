unit ModelingSession;
{=======================================================================
  Сеанс моделирования (всегда один!).
========================================================================}
{
  ======== Алгоритм компиляции схем с проверкой на цикличность. ===============

  В системе ведется однонаправленный список схем для компиляции:
  (1), (2), ..., (n)  (в каждом из этих элементов содержится PopCount:integer)
  и массив схем Inside, внутри которых мы сейчас компилируемся (если на одной
  из схем используется схема из этого массива, значит у нас циклическая ссылка,
  т.е. схема содержит саму себя, что недопустимо).

  Для компиляции:
  - выбирается первая схема из списка, т.е. (1),
  - из Inside убирается (1).PopCount последних элементов,
  - увеличивается на единицу (2).PopCount
  - проверяем, что (1) не содержится в Inside
  - заносим (1) в Inside
  - компилируем (1), с занесением внутренних схем в начало очереди

  При этом внутренние схемы из (1) будут ложиться в начало списка, т.е.
  (1.1), (1.2), ..., (1.m),  (2), ..., (n)

  Таким образом наша схема (1) должна находиться в Inside до тех пор,
  пока дело не дойдет до анализа схемы (2).

  Для этого при начале анализа схемы (1) она заносится в Inside, а в схеме
  (2) увеличивается счетчик PopCount. Когда начнет анализироваться (2)
  из Inside будут удалены PopCount последних элементов, в т.ч. и (1).
  =============================================================================}

interface

Uses
  USystem, SystemPlus, Modeling, SessionTreeForm, UProjectInspector,
  ContactModel, CorpusModel, SchemeModel, UScheme, Comctrls,
  DemoConstants, UMessageWindow, Sysutils, windows,
  TimeNavigatorForm, BroadCasting, Constants, UCorpus,
  CompileProcessForm, Classes, UDebug, EnvOptionsForm, GiveService,
  PerformanceBase, uTreeAdd,
  linemodel, uProject, uConsts;

const
  SessionFileID : string = 'SessionFile 1.0';

Type
{ Содержит список уже загруженным схем и создает копии их моделей }
  TCopyMaster = class (TPublic)
    Private
      FSchemes : TNList;
      function GetProject(n : integer):string;
      function GetFile(n : integer):string;
    Public
      property Projects[n : integer]: string read GetProject;
      property Files[n : integer]: string read GetFile;
      function IndexOf(AProjectName, AFileName : string):integer;
      constructor Create;
      destructor  Destroy; override;
      function    Copy(AProjectName, AFileName, ATitle : string):TSchemeModel;
      procedure   Add(AProjectName, AFileName : string; AModel : TSchemeModel);
  end;

  TSchemeContainer = class(TPublic)
    Corpus      : TCorpusModel; { Модель корпуса }
    SchemeName,
    ProjectName : string;      { Открытая для него схема }
    Name        : string;       { Имя (логическое) схемы с корпуса }

    Next: TSchemeContainer;
    PopCount: integer; // для проверки цикличности
    constructor Create(ACorpus : TCorpusModel; AProjectName,ASchemeName,AName : string; ANext: TSchemeContainer);
  end;

  // Компиляция, построение дерева модели, выполнение
  TOnContactModel  = procedure(c: TContactModel) of object;
  TOnCorpusModel   = procedure(c: pointer) of object;
  TOnLineModel     = procedure(c: TLine) of object;
  TModelingSession = class(TPublic)
    private
      FCopyMaster : TCopyMaster;
      FModel      : TSchemeModel;    // Для моделирования
      FirstScheme : TSchemeContainer;     // Список схем для анализа - TScheme
      FCheckOnly  : boolean;
      OldTime, CurTime : TTime;
      procedure   PreProcess;   // Выполнить перед моделированием
      procedure   PostProcess;  // Выполнить после моделирования
      Function    GetEnabledEdit : boolean; // Time equal last time
    public // Поля и методы этого обьекта должны быть доступны всем
      {$IFDEF Demo}
      Corpuses    : TRestrictedList;
      CorpusesBuf : array[0..demoCorpusLimit-1] of pointer;
      {$ELSE}
      Corpuses    : TList;
      {$ENDIF}
      CPUList    : TList;
      maxCallTime  : TTimeFormat; // для измерения относительного времени
      maxCallCount : int64;
      ModelItems  : TNList;          // ВСЕ модели схем TSchemeModel
      ModelManager : TModelManager; // Система моделирования событий
      SessionTree  : TSessionTree;  // Окно Дерева сеанса моделирования
      FMainCompiled : boolean;  // Признак скомпилированности гл. схемы
      FContactInit  : boolean;  { True - контакты инициализированы
                                 (можно моделировать)             }
      Shared        : TList; // общие обьекты - удаляются в конце моделирования
      StartTime     : TDateTime; // когда начался сеанс моделирования
      MemHeap       : pointer; // TMemory список всех памятей - для удаления
      ObjHeap       : TList; // Список объектов для удаления
    protected
      property    CheckOnly: boolean read FCheckOnly write FCheckOnly;
      property    ContactInit: boolean read FContactInit write FContactInit;
      procedure   SetModel(AModel : TSchemeModel);
      procedure   BuildTreeModels; // Из дер. модел. -> в дерево анализа
      procedure   Compile;                      // Анализ схем
      procedure   CheckAccordings(S : TScheme;  C : TCorpus; aList: TStringList);
      { Связывает модель схемы и корпуса }
      procedure   Link(ACorpus : TCorpusModel; AScheme : TSchemeModel);

    public
      property CopyMaster: TCopyMaster read FCopyMaster;
      property MainCompiled: boolean read FMainCompiled;
      property EnableEdit : boolean read GetEnabledEdit;
{ Необходимо проанализировать схему AScheme и связать с корпусом ACorpusModel }
      procedure   MakePerformanceInfo;
      procedure   MakeSchemeOutputHistory;
      procedure   AddScheme(ACorpusModel : TCorpusModel; AProjectName,ASchemeName,AName : string);
      Procedure   Load(S : TLoader); override;
      Procedure   Save(S : TSaver); override;
      constructor Create(AProjectName, AFileName, ATitle : string; ACheckOnly : boolean);
      destructor  Destroy; override;
      procedure   Process; // Выполнить моделирование
      procedure   Trace;   // Выполнить шаг моделирование

      procedure   ForEachContactModelOnCorpus(P : TOnContactModel); //
      procedure   ForEachContactModel(P : TOnContactModel);
      procedure   ForEachLine(P : TOnLineModel);
      procedure   ForEachCorpus(P : TOnCorpusModel);
      property    Model: TSchemeModel read FModel write SetModel;

      procedure   CheckContactSources(Contact: TContactModel);
      procedure   MakeContacts(g: TLinesGroup);
      procedure   ContactOptimization(c: TContactModel);
      procedure   CreateLineStateHistory(c: TContactModel);
      procedure   MakeGroup(Contact: TContactModel);
      procedure   RemoveOptimization(c: TContactModel);
      procedure   DirectOptimization(l: TLine);
      procedure   MakeDirectSendList(c: TContactModel);
      procedure   ContactDirectOptimization(c: TContactModel);
  //S
      Procedure   UnlockContact(P : TContactModel);
  end;

Const
  Session : TModelingSession = nil;
  Memorial : TMemorial = nil;
  EnableSaveTrace : boolean = True;  // Сохраняем трассу
  PreSaveTrace    : boolean = False; // Не дошли до сохранения
  PostSaveTrace   : boolean = False; // Прошли сохранение

implementation

Uses
  UExtDesigner, UMain, IntTypes, Phrase, ULanguage, DataSources, MemoryExt,
  WinterSupport2;

Type
  TCopyContainer = class(TPublic)
    private
      FProjectName, FFileName : string;
      FModel                  : TSchemeModel;
      property ProjectName: string read FProjectName write FProjectName;
      property FileName: string read FFileName write FFileName;
      property Model: TSchemeModel read FModel write FModel;
    public
      constructor Create(AProject, AFile : string; AModel : TSchemeModel);
      function    IsIt(AProject, AFile : string):boolean;
  end;

{============================ TCopyContainer ========================}
constructor TCopyContainer.Create(AProject, AFile : string; AModel : TSchemeModel);
begin
  inherited Create;
  ProjectName:=UpperCase(AProject);
  FileName:=UpperCase(AFile);
  Model:=AModel;
end;

function    TCopyContainer.IsIt(AProject, AFile : string):boolean;
begin
  Result:=StrIComp(PChar(ProjectName),PChar(AProject))=0;
  Result:=Result and (StrIComp(PChar(FileName),PChar(AFile))=0);
end;

{============================ TCopyMaster ========================}
function TCopyMaster.GetProject(n : integer):string;
var
  c : TCopyContainer;
begin
  c:=FSchemes[n];
  Result:=c.ProjectName;
end;

function TCopyMaster.GetFile(n : integer):string;
var
  c : TCopyContainer;
begin
  c:=FSchemes[n];
  Result:=c.FileName;
end;

function TCopyMaster.IndexOf(AProjectName, AFileName : string):integer;
var
  c : TCopyContainer;
  i : integer;
begin
  for i:=0 to FSchemes.Count-1 do
    begin
      c:=FSchemes[i];
      if C.IsIt(AProjectName, AFileName) then
        begin
          Result:=i;
          exit;
        end;
    end;
  Result:=-1;
end;

constructor TCopyMaster.Create;
begin
  inherited Create;
  FSchemes:=TNList.Create;
end;

destructor  TCopyMaster.Destroy;
begin
  FSchemes.Free;
  inherited Destroy;
end;

function    TCopyMaster.Copy(AProjectName, AFileName, ATitle : string):TSchemeModel;
var
  i : integer;
  c : TCopyContainer;
begin
  AProjectName:=UpperCase(AProjectName);
  AFileName:=UpperCase(AFileName);
  for i:=0 to FSchemes.Count-1 do
    begin
      c:=FSchemes[i];
      if C.IsIt(AProjectName, AFileName) then
        begin
          Result:=C.Model.Copy;
          exit;
        end;
    end;
  Result:=nil;
end;

procedure TCopyMaster.Add(AProjectName, AFileName : string; AModel : TSchemeModel);
begin
  FSchemes.Add(TCopyContainer.Create(AProjectName, AFileName, AModel));
end;

{========================== TSchemeContainer ===========================}

constructor TSchemeContainer.Create(ACorpus : TCorpusModel; AProjectName,ASchemeName,AName : string; ANext: TSchemeContainer);
begin
  inherited Create;
  Corpus:=ACorpus;
  SchemeName:=ASchemeName;
  ProjectName:=AProjectName;
  Name:=AName;
  Next:=ANext;
end;

{========================== TModelingSession ===========================}

procedure   TModelingSession.SetModel(AModel : TSchemeModel);
begin
{ Первую схему прописывает как главную!!!}
  if not Assigned(FModel) then FModel:=Touch(AModel{$IFDEF DInfo},Self{$ENDIF});
end;

Procedure   TModelingSession.Load(S : TLoader);
// Load model !!!!!!!
begin
//  FModel.Load(S);
end;

procedure   TModelingSession.Save(S : TSaver);
begin
//  FModel.Save(S);
end;

function InvContactTYpe(c: TContactType):TContactType;
begin
  case c of
    ctIn  : result:=ctOut;
    ctOut : result:=ctIn;
    ctBi  :  result:=ctBi;
    else raise exception.create('ModelingSession.pas.InvContactTYpe: Unknown contact type');
  end;
end;

procedure   TModelingSession.Link(ACorpus : TCorpusModel; AScheme : TSchemeModel);
var
  i   : integer;
  cc,cs : TContactModel;
begin
  ModelItems.Add(AScheme); { Новая модель }
  if not Assigned(ACorpus) then exit; { Главная схема не имеет корпуса }
  ACorpus.Scheme:=AScheme;
  aScheme.Corpus := aCorpus;
  for i:=0 to ACorpus.Contacts.Count-1 do
    begin
      cc:=ACorpus.Contacts[i];
      cs:=AScheme.FindInOutByName(cc.Name);
      if Assigned(cs) then
        begin
          if cc.Dimension<>cs.Dimension then
            MessageWindow.AddDebugMessage(
              erError,
              Format(Ph(pherDifferentDimension),[cc.Name]),
              ACorpus.OwnerProjectName, ACorpus.OwnerFileName, ACorpus.OwnerTitle,
              ACorpus.Bounds.TopLeft,
              0,AScheme,19);
          if (cc.ContactType <> InvContactType(cs.ContactType)) or (cc.OutType <> cs.OutType) {or (cc.OutOptions <> cs.OutOptions)} then
            ACorpus.Error(erError, 'Тип контакта на корпусе не совпадает с типом на схеме', 0, cc);
          cc.FixContacts:=cc.LinksCount;
          cs.FixContacts:=cs.LinksCount;

{          cc.AddLink(cs);
          cs.AddLink(cc);}

          cc.Son:=cs; //S
          cc.LinkWithContact(cs); // Спайка линий контактов
        end
      else
        begin
          MessageWindow.AddDebugMessage(
            erWarning,
            Format(Ph(pherContactNotFound),[cc.Name]),
            ACorpus.OwnerProjectName, ACorpus.OwnerFileName, ACorpus.OwnerTitle,
            ACorpus.Bounds.TopLeft,
            0,AScheme,20);
          continue;
        end;
    end;
end;

procedure TModelingSession.CheckContactSources(Contact: TContactModel);
const
  cnHaveReader      = 1;
  cnHaveWriter      = 2;
  cnHaveNormalOut   = 4;
var
  i,j,n: integer;
  C,L,LL: PPointerList;
  b: byte;
begin
// могут гореть 2 писателя типа Normal (OC,OE,Z - пусть связывает)
// каждый писатель должен иметь читателя (хотя бы одного)
// каждый читатель должен иметь писателя (хотя бы одного)
  L:=Contact.Lines.FLines.List; // TLine
  for i:=0 to Contact.Lines.FLines.Count-1 do
    TLine(l^[i]).TMP:=0; // Флаг, что линия имеет источник сигналов

  C:=Contact.fLinks.List;       // TContactModel
  for i:=0 to Contact.fLinks.Count-1 do // цикл по связанным контактам
    begin
       n:=TContactModel(c^[i]).Lines.FLines.Count;
       ll:=TContactModel(c^[i]).Lines.FLines.List;

       if TContactModel(c^[i]).CanWrite then b:=cnHaveWriter else b:=0;
       if TContactModel(c^[i]).CanRead then b:=b or cnHaveReader;
       if TContactModel(c^[i]).CanWrite and (TContactModel(c^[i]).OutType=otNormal) then b:=b or cnHaveNormalOut;

       for j:=0 to n-1 do // цикл по линиям
         TLine(ll^[j]).TMP:=TLine(ll^[j]).TMP or b;
    end;

  if Contact.CanRead then b:=cnHaveWriter else b:=0;
  if Contact.CanWrite then b:=b or cnHaveReader;
  if Contact.CanWrite and (Contact.OutType=otNormal) then b:=b or cnHaveNormalOut;
  for i:=Contact.Lines.FLines.Count-1 downto 0 do
    begin
      if (b and cnHaveWriter<>0) and (TLine(l^[i]).TMP and cnHaveWriter=0) then
        begin
          if Options.CheckSource then
            Contact.Error(erError, Format(Ph(pherLineUnconnectedSource),[ios(Contact.Dimension-i-1)]), 0);
          b:=b xor cnHaveWriter; // больше такое сообщение для контакта не выводить
        end;
      if (b and cnHaveReader<>0) and (TLine(l^[i]).TMP and cnHaveReader=0) then
        begin
          if Options.CheckReceiver then
            Contact.Error(erWarning, Format(Ph(pherLineUnconnectedDest),[ios(Contact.Dimension-i-1)]), 0);
          b:=b xor cnHaveReader; // больше такое сообщение для контакта не выводить
        end;
      if (b and cnHaveNormalOut<>0) and (TLine(l^[i]).TMP and cnHaveNormalOut<>0) then
        begin
          //if Options.CheckCanFired then
            Contact.Error(erError, Format(Ph(pherLineCanBlaze),[ios(Contact.Dimension-i-1)]), 0);
          b:=b xor cnHaveNormalOut; // больше такое сообщение для контакта не выводить
        end;
      if b=0 then break;
    end;
end;

procedure TModelingSession.MakeContacts(g: TLinesGroup);
var
  i,j   : integer;
  pl,pc : PPointerList;
begin
  pl := g.Lines.List;
  for i := 0 to g.Lines.Count-1 do
    begin
      pc := TLine(pl[i]).Contacts.List;
      for j := 0 to TLine(pl[i]).Contacts.Count-1 do
        g.Contacts.Add(pc[j]);
      TLine(pl[i]).Contacts.Free;
      TLine(pl[i]).Contacts:= nil;
    end;
  // delete equal
  g.Contacts.Sort(cmp_ptr);
  DeleteDuplicates(g.Contacts);
  // set group on contacts
  pl := g.Contacts.List;
  for i := 0 to g.Contacts.Count-1 do
    begin
      if TContactModel(pl[i]).Groups.IndexOf(G)>=0 then
        Self:=Self;
    TContactModel(pl[i]).Groups.Add(g);
    end;
  g.Links := g.Links + g.Contacts.Count*2;
  ObjHeap.Add(g);
end;

procedure TModelingSession.MakeGroup(Contact: TContactModel);
var
  i: integer;
  p: PPointerList;
  l,g : TList;
  ng  : TLinesGroup;
  lg  : pointer;
begin
  p := Contact.Lines.FLines.List;
  l := TList.Create;
  try
    // collect ungrouped lines of contact
    for i := 0 to Contact.Lines.fLines.Count-1 do
      if not TLine(p[i]).Grouped then
        begin
          TLine(p[i]).Grouped := true;
          l.Add(p[i]);
        end;

    if l.Count<1 then exit;
    // sort by Groups
    SortLineList(l);

    // collect groups
    g  := TList.Create; // group list
    try
      p  := l.List;
      ng := Touch(TLinesGroup.Create{$IFDEF DInfo},Self{$ENDIF});
      g.Add(ng);
      lg := p[0];
      ng.Lines.Add(lg);
      for i:=1 to l.Count-1 do
        if LineListCompare(p[i],lg)=0 then ng.Lines.Add(p[i]) else
          begin // make new group
            ng.Dim := ng.Lines.Count;
            lg := p[i];
            ng := TLinesGroup.Create;
            g.Add(ng);
            ng.Lines.Add(lg);
          end;
      ng.Dim := ng.Lines.Count;

  {   // вывести в лог количество линий в группах
      for i:=0 to g.count-1 do
        RTLog('Group: '+ios(TLinesGroup(g.list[i]).Lines.count));}

      // make contacts for groups
      p := g.List;
      for i:=0 to g.Count-1 do
        MakeContacts(p[i]);
    finally
      FreePublicList(g{$IFDEF DInfo},Self{$ENDIF});
    end;
  finally
    l.Free;
  end;
end;

// там где возможно - заменяет cпаянные линии на одну!
procedure TModelingSession.ContactOptimization(c: TContactModel);
var
  i : integer;
  p : PPointerList;
begin
  p := c.Lines.fLines.List;
  for i:=0 to c.Lines.fLines.Count-1 do
    TLine(p[i]).Optimization;
end;

procedure TModelingSession.RemoveOptimization(c: TContactModel);
var
  i,j : integer;
  p   : PPointerList;
begin
  // если модель не вызываемая, то убрать ее из списков вызовов!
  if c.CallOnChange then exit;
  p := c.Groups.List;
  for i:=0 to c.Groups.Count-1 do
    begin
      j := TLinesGroup(p[i]).Contacts.IndexOf(c);
      if j>=0 then TLinesGroup(p[i]).Contacts.Delete(j);
    end;
end;

procedure   TModelingSession.MakeDirectSendList(c: TContactModel);
begin
  c.MakeDirectSendList;
end;

procedure TModelingSession.DirectOptimization(l: TLine);
begin
  l.DirectOptimization;
end;

procedure TModelingSession.ContactDirectOptimization(c: TContactModel);
begin
  c.DirectOptimization;
end;

procedure TModelingSession.CreateLineStateHistory(c: TContactModel);
var
  i: integer;
  h: TGroupHistory;
  p: PPointerList;
begin
  h := TGroupHistory.Create;
  h.Attach{$IFDEF DInfo}(c){$ENDIF};
  c.LineStateHistory := h;
  p := c.Lines.fLines.List;
  for i:=0 to c.Lines.fLines.Count-1 do
    h.AddLineHistory(TLine(p[i]).fHistory);
end;

(*procedure TModelingSession.CheckContactSources(o: TObject);
const
  cnHaveReader = 1;
  cnHaveWriter = 2;
var
  Contact: TContactModel absolute o;
  i,j,n: integer;
  C,L,LL: PPointerList;
  b: byte;
begin
  b:=0;
  L:=Contact.Lines.FLines.List; // TLine
  for i:=0 to Contact.Lines.FLines.Count-1 do
    TLine(l^[i]).TMP:=0; // Флаг, что линия имеет источник сигналов

  C:=Contact.FLinks.List;       // TContactModel
  for i:=0 to Contact.flinks.Count-1 do // цикл по связанным контактам
    begin
       n:=TContactModel(c^[i]).Lines.FLines.Count;
       ll:=TContactModel(c^[i]).Lines.FLines.List;

       if TContactModel(c^[i]).CanWrite then b:=cnHaveWriter;
       if TContactModel(c^[i]).CanRead then b:=b or cnHaveReader;

       for j:=0 to n-1 do // цикл по линиям
         TLine(ll^[j]).TMP:=TLine(ll^[j]).TMP or b;
    end;

  if Contact.CanRead then
    for i:=0 to Contact.Lines.FLines.Count-1 do
      if TLine(l^[i]).TMP and cnHaveWriter=0 then
        begin
          Contact.Error(erWarning, 'Линия #'+ios(i)+' не связана с источником сигналов', 0);
          break;
        end;

  if Contact.CanWrite then
    for i:=0 to Contact.Lines.FLines.Count-1 do
      if TLine(l^[i]).TMP and cnHaveReader=0 then
        begin
          Contact.Error(erWarning, 'Линия #'+ios(i)+' не связана с приемником сигналов', 0);
          break;
        end;
end;
*)

procedure SchemeMessage(S : TScheme; aText : string; aItem: TObject);
var p : TPoint;
begin
  if not assigned(aItem) then p := point(1,1) else
    if aItem is TContact then p := TContact(aItem).Position else
      if aItem is TCorpus then p := TCorpus(aItem).Bounds.TopLeft else
        raise exception.create('Unknown object type');
  MessageWindow.AddDebugMessage(erError, aText, s.ProjectName, s.FileName, s.Name, p, 0, nil, -1);
end;

function BytesToInt(a,b,c: byte):integer; stdcall; assembler;
asm
   xor eax,eax
   mov ah,a
   shl eax,8
   mov al,c
   mov ah,b
end;

procedure   TModelingSession.CheckAccordings(S : TScheme;  C : TCorpus; aList: TStringList);
var
  i,j   : integer;
  c1,c2 : TContact;
begin
  if C.CountContact <> S.CountContact then SchemeMessage(s,Ph(pherPinCount),nil) else
    begin
      aList.Clear; for i:=0 to c.CountContact-1 do aList.AddObject(c.Contact[i].Name, c.Contact[i]); aList.Sort;
      for i:=0 to s.CountContact-1 do
        begin
          c1 := s.Contact[i];
          if not aList.Find(c1.name,j) then
            begin
              SchemeMessage(s,Ph(pherNotFoundSchemePin),c1);
              continue;
            end;
          c2 := TContact(aList.Objects[j]);
          if (BytesToInt(c1.CType, c1.MTypeR, c1.PType)<>BytesToInt(c2.CType, c2.MTypeR, c2.PType)) or
            (c1.Dimension <> c2.Dimension) then
            SchemeMessage(s,Ph(pherNotEqualPin),c1);
        end;
      aList.Clear;
    end;
end;

{      DefaultTestFile        : string;
      DefaultVHDLFile        : string;
      FlagVHDLTest           : boolean;}
procedure   TModelingSession.Compile; { Анализ схем }
Var
  C      : TSchemeContainer;
  S      : TScheme;
  CS     : TCorpus;
  M      : TSchemeModel;
  Skip   : boolean;
  Inside : TStringList;
  i      : integer;
  nm     : string;
  lst    : TStringList; // for check according Corpus==Scheme

  procedure CompileScheme;
  begin
    S := nil;
    if fMainCompiled then S := ProjectInspector.LoadSchemeByNames(C.ProjectName,C.SchemeName) else
      begin
        CS := ProjectInspector.LoadCorpus(GetProject(c.ProjectName),ChangeFileExt(C.SchemeName,CorpusExt));
        // В режиме тестир. VHDL - только VHDL!!!
        if Options.FlagVHDLTest then exit;
        if CS.ModelType[dmScheme] then
          begin // compile main SCHEME
            S := ProjectInspector.LoadSchemeByNames(C.ProjectName,C.SchemeName);
            CheckAccordings(S,CS, LST);
          end
        else
{          if CS.ModelType[dmVHDL] then
            begin // compile main VHDL

            end
          else} MessageWindow.AddDebugMessage(erError, 'Invalid model type', C.ProjectName,C.SchemeName, '', CS.FBounds.TopLeft,0,nil,0);
      CS.Free;
    end;
  end;

begin
  Inside := TStringList.Create;
  Lst    := TStringList.Create;
  s      := nil;
  try
    repeat
      C  := FirstScheme; if Assigned(C) then FirstScheme := FirstScheme.Next else break;
      for i:=1 to c.PopCount do Inside.Delete(Inside.Count-1);
      nm := c.ProjectName + ':' + c.SchemeName;
      if Inside.IndexOf(nm)>=0 then
        begin
          c.Corpus.Error(erError,Ph(pherCyclicScheme),0,nil);
          abort;
        end;
      Inside.Add(nm);
      if Assigned(FirstScheme) then inc(FirstScheme.PopCount);

      Skip:=CheckOnly; if CheckOnly then Skip := CopyMaster.IndexOf(C.ProjectName, C.SchemeName)>=0;
      if not Skip then
        begin
          M := CopyMaster.Copy(C.ProjectName, ChangeFileExt(C.SchemeName,SchemeExt), C.Name);
          if Assigned(M) then Link(C.Corpus, M) else
            begin
              CompileProcess.SchemeName := C.Name;
              try
                CompileScheme;
              except on E : Exception do Begin
                MessageWindow.AddDebugMessage(erError, E.Message, C.ProjectName,C.SchemeName, '', Point(0,0),0,nil,0);
                Abort;
              End; End;
              if Options.FlagVHDLTest then
                begin
                  if Assigned(Model) then RE_CALL;
                  M     := TSchemeModel.CreateVHDL(Options.DefaultVHDLFile, Options.DefaultTestFile, CS);
                  ModelItems.Add(M);
                  Model := Touch(M{$IFDEF DInfo},Self{$ENDIF});
                end
              else
                begin
                  if Not Assigned(S) then Abort;
                  S.Name := C.Name;
                  S.PrepareModeling;
                  M      := TSchemeModel.Create(Self,S);
                  if not Assigned(Model) then Model := Touch(M{$IFDEF DInfo},Self{$ENDIF});
                  if Assigned(M) then CopyMaster.Add(C.ProjectName, C.SchemeName, M);
                  Link(C.Corpus, M);
                  S.Free;
                end;
              CompileProcess.SchemeName := '';
            end;
        end;
      C.Free;
      FMainCompiled := true;
    until false;
  finally
    Inside.Free;
    Lst.Free;
  end;
  // после построения схемы установим жизненно важное поле - для работы
  // DEMO-ограничения.
  {$IFDEF Demo}
  if Corpuses.Overflow then Model.Error(erError, DemoRestrictMessage, -1, nil) else
  {$ENDIF}
    for i:=0 to Corpuses.Count-1 do
      TCorpusModel(Corpuses.List[i]).Manager := ModelManager;
  ForEachContactModelOnCorpus(CheckContactSources);

  if MessageWindow.Errors > 0 then exit;
  // Порядок вызовов именно такой!!!!
  // ContactOptimization требует что бы обьекты в TLine.Groups были типа
  // TContactModel, а после MakeGroup там будут TLinesGroup!
  ForEachContactModel(ContactOptimization);
  ForEachContactModel(CreateLineStateHistory);
  ForEachLine        (DirectOptimization); // before MakeGroup - becouse contacts list needed!
  ForEachContactModel(MakeGroup);
  ForEachContactModel(ContactDirectOptimization); // after MakeGroup - becouse groups list needed!
  ForEachContactModel(RemoveOptimization);
  ForEachContactModel(MakeDirectSendList); // настроить в линиях прямые пересылки
  if Options.SchemeOutputValue then MakeSchemeOutputHistory; // построить истории вых. сигналов для контактов схем
end;

procedure   TModelingSession.AddScheme(ACorpusModel : TCorpusModel; AProjectName,ASchemeName,AName : string);
begin
  if CheckSchemeOnExistence(AProjectName, ASchemeName) then
    FirstScheme:=TSchemeContainer.Create(ACorpusModel,AProjectName,ASchemeName,AName, FirstScheme)
  else
    if Assigned(ACorpusModel) then
      ACorpusModel.Error(erError,Ph(pherSchemeNotCreate),-1,nil)
    else
      raise exception.create(Ph(pherSchemeNotCreate){'Попытка загрузить несуществующую схему'});
end;

constructor TModelingSession.Create(AProjectName, AFileName, ATitle : string; ACheckOnly : boolean);
begin
  inherited Create;
  try
    {$IFDEF WithWInter}
    {$IFDEF NewWInter}
    CPUList:=CreateCPUList;
    {$ENDIF}
    {$ENDIF}

    Shared         := TList.create;
    Memorial       := Touch(TMemorial.Create{$IFDEF DInfo},Self{$ENDIF});
    {$IFDEF Demo}
    Corpuses       := TRestrictedList.Create(CorpusesBuf, SizeOf(CorpusesBuf));
    {$ELSE}
    Corpuses       := TList.Create;
    {$ENDIF}

//    CompileProcess.ModelingMode:=false;
    CheckOnly    := ACheckOnly;
    Session      := Self;
    FCopyMaster  := TCopyMaster.Create;
    CompileProcess.Clear;
    CompileProcess.ShowForm;
    CompileProcess.ProjectName:=ATitle;
    ModelManager := TModelManager.Create;
    SessionTree  := SessionTreeForm.SessionTree;
    ModelItems   := TNList.Create;
    ObjHeap      := TList.Create;
    AddScheme(nil,AProjectName,AFileName,ATitle); { Corpus=nil }
    CompileProcess.PushAction(Ph(phmcpCompile));
    Compile;
    CompileProcess.PopAction;
    if MessageWindow.Errors>0 then RE(Ph(pherAnalysError));
  // Нужно вызывать ТОЛЬКО если не было критических ошибок !!!!!!!!!!
    if not ACheckOnly then
      begin
        CompileProcess.PushAction(Ph(phmcpCreating));
        BuildTreeModels;
        CompileProcess.PopAction;
//        {$IFNDEF OldLink}
//        SetNewLink;
//        {$ENDIF}
      end;
    if MessageWindow.Errors>0 then
      Raise exception.Create(Ph(phmcpAnalysError));
  {  TViewMode = (vmEdit,vmModel,vmDebug);}
  {  SetViewMode(vmModel);}
  finally
    StartTime := Now;
//    CompileProcess.ModelingMode:=true;
  end;
end;

destructor  TModelingSession.Destroy;
var
  c: TSchemeContainer;
begin
  HLCCADInterfaceObj.Off;
  FCopyMaster.Free;
  CompileProcess.HideForm;
  while Assigned(FirstScheme) do
    begin
      c:=FirstScheme;
      FirstScheme:=FirstScheme.Next;
      c.Free;
    end;
  ModelManager.Free;
  Model.Detach{$IFDEF DInfo}(self){$ENDIF};
  ModelItems.Clear;
  ModelItems.Free;
  FreeList(ObjHeap);
  FreeList(TList(CPUList));
  Corpuses.Free;
{  TViewMode = (vmEdit,vmModel,vmDebug);}
  SetViewMode(vmEdit);
  FreeList(Shared);
  TMemory.FreeList(MemHeap); //!
  inherited Destroy;
  Session:=nil;
//!  TMemory.FreeList(MemHeap);
  Memorial.Free;
  Memorial:=nil;
end;

Procedure   TModelingSession.UnlockContact(P : TContactModel);
Begin
  P.Locked:=False;
End;

procedure   TModelingSession.PreProcess; { Выполнить моделирование }
begin
  CompileProcess.PushAction(Ph(phmcpModeling));
  Dispatcher.SendMessage(Self, cmExportContactsValues, nil, nil, nil);
  OldTime:=Session.ModelManager.Time;
  SetViewMode(vmModeling);
end;

procedure   TModelingSession.PostProcess; { Выполнить моделирование }
begin
  SetViewMode(vmViewMode);
  CompileProcess.PopAction;
  CompileProcess.HideForm;

  CurTime:=Session.ModelManager.Time;
//  TimeCommander .SetMaxTime(CurTime);
  Dispatcher.SendMessage(Self, cmMaxTimeChanged, @CurTime, nil, nil);
  Dispatcher.SendMessage(Self, cmDrawTime, @CurTime, nil, nil);
  if OldTime<>CurTime then
    Dispatcher.SendMessage(Self, cmMaxTimeChanged, @CurTime, nil, nil);
end;

Function    TModelingSession.GetEnabledEdit : boolean; // Time equal last time
Begin
  Result:=TimeCommander.TN.IsLastTime;
End;

procedure   TModelingSession.Process; { Выполнить моделирование }
begin
  PreProcess;
  try
    ModelManager.ExecuteAll;
  finally
    PostProcess;
  end;
  if Assigned(DoStopModeling) then
    Begin
      DoStopModeling(Self);
      DoStopModeling:=nil;
    End;
end;

procedure   TModelingSession.Trace; { Выполнить шаг моделирования }
var
  OldTime, CurTime : TTime;
begin
  Dispatcher.SendMessage(Self, cmExportContactsValues, nil, nil, nil);
  OldTime:=Session.ModelManager.Time;
  SetViewMode(vmModeling);
  try
    ModelManager.Execute; { Выполнить шаг моделирования }
  finally
    SetViewMode(vmViewMode);
  end;
  CompileProcess.HideForm;
  CurTime:=Session.ModelManager.Time;
//  TimeCommander.SetMaxTime(CurTime);
  Dispatcher.SendMessage(Self, cmMAxTimeChanged, @CurTime, nil, nil);
  Dispatcher.SendMessage(Self, cmDrawTime, @CurTime, nil, nil);
  if OldTime<>CurTime then
    Dispatcher.SendMessage(Self, cmMaxTimeChanged, @CurTime, nil, nil);
end;

procedure   TModelingSession.ForEachContactModelOnCorpus(P : TOnContactModel);
var
  i,j,k : integer;
begin
  for i:=0 to ModelItems.Count-1 do
    with TSchemeModel(ModelItems.List[i]) do
      for j:=0 to Corpuses.count-1 do
        with TCorpusModel(Corpuses.List[j]) do
          for k:=0 to Contacts.count-1 do
            P(Contacts.List[k]);
end;

procedure   TModelingSession.ForEachContactModel(P : TOnContactModel);
var
  i,j,k : integer;
begin
  for i:=0 to ModelItems.Count-1 do
    with TSchemeModel(ModelItems.List[i]) do
      begin
        for j:=0 to InOutItems.Count-1 do
          P(InOutItems.List[j]);
        for j:=0 to Corpuses.count-1 do
          with TCorpusModel(Corpuses.List[j]) do
            for k:=0 to Contacts.count-1 do
              P(Contacts.List[k]);
      end;
end;

procedure   TModelingSession.ForEachLine(P : TOnLineModel);

  procedure Cont(c: TContactModel);
  var
    i: integer;
    l: PPointerList;
  begin
    l := c.Lines.FLines.List;
    for i:=0 to c.Lines.FLines.Count-1 do
      P(l[i]);
  end;

var
  i,j,k : integer;
begin
  for i:=0 to ModelItems.Count-1 do
    with TSchemeModel(ModelItems.List[i]) do
      begin
        for j:=0 to InOutItems.Count-1 do
          Cont(InOutItems.List[j]);
        for j:=0 to Corpuses.count-1 do
          with TCorpusModel(Corpuses.List[j]) do
            for k:=0 to Contacts.count-1 do
              Cont(Contacts.List[k]);
      end;
end;

procedure   TModelingSession.ForEachCorpus(P : TOnCorpusModel);
var
  i,j : integer;
begin
  for i:=0 to ModelItems.Count-1 do
    with TSchemeModel(ModelItems.List[i]) do
      for j:=0 to Corpuses.count-1 do
        P(Corpuses.list[j]);
end;

{ *********************************************************************
   - По модели устройства TSchemeModel строит дерево TSchemeModel
   - Создает элементы памяти для контактов и устройств с памятью, а также
      связывает их с моделями контактов и таких устройств (как обьектов
      моделирования, так и обьектов анализа!).

    Должен вызываться ТОЛЬКО если анализ прошел без ошибок перед тем, как
  приступить к моделированию.
  ********************************************************************* }
// Корпус схемы
// Корпус не схемы
// Контакт
procedure   TModelingSession.BuildTreeModels;
begin
  CompileProcess.Gauge.MinValue:=0;
  CompileProcess.Gauge.MaxValue:=CompileProcess.TotalDevices;
  CompileProcess.TreeDeviceCount:=0;
  SessionTree.TreeView1.Items.BeginUpdate;
  Model.AddToTree(SessionTree.TreeView1.Items, nil);
  SessionTree.TreeView1.Items.EndUpdate;
end;

procedure TModelingSession.MakePerformanceInfo;
begin
  Model.MakePerformanceInfo; // Absolute abilities
  maxCallTime  := Model.CallTime; // для измерения относительного времени
  maxCallCount := Model.CallCount;
  Model.MakePerformanceInfo; // Absolute&relative abilities
end;

procedure MakeSOH(aScheme : TSchemeModel; aMemorial : TMemorial);
var
  i,j,k,n : integer;
  l,m,o   : PPointerList;
  t       : POutSrc;
  b       : array of integer;
  lh      : TMultiplyLineHistory;
  ch      : TGroupHistory;
begin
  // Зафиксируем в массив A тек. адреса накопления источников сигналов для кажд. линии
  if Not Assigned(aScheme) then Exit;
  l := aScheme.InOutItems.List;
  j := 0;
  for i := 0 to aScheme.InOutItems.count-1 do
    inc(j, TInOutContactModel(l[i]).Dimension);
  SetLength(b,j);
  n := 0;
  for i := 0 to aScheme.InOutItems.count-1 do
    begin
      m := TInOutContactModel(l[i]).Lines.fLines.List; // массив линий контакта
      for j := 0 to TInOutContactModel(l[i]).Lines.fLines.Count-1 do
        begin
          b[n] := TLine(m[j]).OutSourcesCount;
          inc(n);
        end
    end;

  // построим выходы на внутренних схемах
  l := aScheme.Corpuses.List;
  for i:=0 to aScheme.Corpuses.Count-1 do
    if TCorpusModel(l[i]).ModelType=mtScheme then
      MakeSOH(TSchemeLinker(l[i]).Scheme, aMemorial);

  // теперь занесем с источников на этой схеме
  for i:=0 to aScheme.Corpuses.Count-1 do
    with TCorpusModel(l[i]) do if ModelType=mtDLL then
      begin
        m := TCorpusModel(l[i]).Contacts.List;
        for j:=0 to TCorpusModel(l[i]).Contacts.Count-1 do
          with TContactModel(m[j]) do if ContactType<>ctIn then
            begin
              o := Lines.fLines.List;
              for k := 0 to Lines.fLines.Count-1 do with TLine(o[k]) do
                begin
                  t          := aMemorial.GetMemory(SizeOf(TOutSrc));
                  t.Next     := OutSources;
                  OutSources := t;
                  inc(OutSourcesCount);
                  t.Contact  := m[j];
                  t.Line     := k;
                end;
            end;
      end;

  // скопируем истории контактов схем на контакты их корпусов    
  for i:=0 to aScheme.Corpuses.Count-1 do
    with TCorpusModel(l[i]) do if ModelType=mtScheme then
      begin
        m := TCorpusModel(l[i]).Contacts.List;
        for j:=0 to TCorpusModel(l[i]).Contacts.Count-1 do
          with TContactModel(m[j]) do
            if Assigned(Son) then 
            OutputStateHistory := Touch(Son.OutputStateHistory{$IFDEF DInfo},TContactModel(m[j]){$ENDIF});
      end;

  // все источники для этой схемы собраны, можно строить истории выходов
  n := 0;
  l := aScheme.InOutItems.List;
  for i := 0 to aScheme.InOutItems.count-1 do
    begin
      m  := TInOutContactModel(l[i]).Lines.fLines.List; // массив линий контакта
      ch := TGroupHistory.Create;
      if Assigned(TInOutContactModel(l[i]).OutputStateHistory) then RE_CALL;
      TInOutContactModel(l[i]).OutputStateHistory := Touch(ch{$IFDEF DInfo},TInOutContactModel(l[i]){$ENDIF});
      for j := 0 to TInOutContactModel(l[i]).Lines.fLines.Count-1 do
        begin // для линии m[j] источники начиная с m[j].OutSources и m[j].OutSourcesCount-b[n] штук
          t  := TLine(m[j]).OutSources;
          lh := TMultiplyLineHistory.CreateWithSize(b[n]);
          for k := 0 to TLine(m[j]).OutSourcesCount-b[n]-1 do
            begin
              lh.AddSingleLine(t.Contact, t.Line);
              t := t.Next;
            end;
          ch.Add(lh);
          inc(n);
        end
    end;

  // осв. динамически выделенную память
  b := nil;
end;

procedure TModelingSession.MakeSchemeOutputHistory;
var m : TMemorial;
begin
  m := TMemorial.Create;
  try
    MakeSOH(Model, M);
  finally
    m.Free;
  end;
end;

end.
