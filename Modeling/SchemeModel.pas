unit SchemeModel;

interface

uses
  USystem, SystemPlus, UCorpus, UScheme, Comctrls, LineModel,
  PreModeling, Windows, DataSources, UMessageWindow,
  ContactModel, SysUtils, Classes,
  Resources, IntTypes, UConsts, UExtDesigner, EnvOptionsForm;

Type
  TSchemeModel = class(TBaseModel)
    private
{ Для создания копий: список всех линий схемы (линия содержит поле Index,
  указывающее ее индекс в этом списке. }
      FLinesList   : TList;
{ Аналогично - контакты, поскольку они имеют ссылки друг на друга }
      FContactsList : TList;
      FFileName    : string;
      FProjectName : string;
      FName        : string;
      fCorpus      : pointer; // TCorpusModel - корпус этой схемы
      fScheme      : TScheme;
      fID          : TID;
      procedure CompileInOutItems(AManager : pointer; AScheme : TScheme); { Входы/выходы схемы }
      property PProjectName: string read FProjectName write  FProjectName;
      property PFileName: string Read FFileName write FFileName;
    protected
      function GetContactChanges:integer; override;
      function GetCalls:integer; override;
      function GetCallsTime:TDateTime; override;
    public
      ModelingState: string; // имя файла состояния для данной схемы
      Corpuses           : TNList; { Модели устройств               }
      InOutItems         : TList; { Входы/выходы схемы }
      property Scheme: TScheme read fScheme write fScheme;
      property Corpus: pointer read FCorpus write fCorpus; // TCorpusModel
      property ID:TID read fID write fID;
      procedure SetNeedCalculate; override;
      constructor Create(ASession : TObject; { TModelingSession }
                         AScheme  : TScheme);  { Схема }
      constructor CreateVHDL(aVHDLFile, aTestFile : string; aCorpus: TCorpus);
      constructor CreateCopy(APattern : TSchemeModel);
      // в режиме построения схемы для моделир. VHDL строит контакты схемы
      procedure   CompileVHDLInOutItems(AManager : pointer; aCorpus : TCorpus); { Входы/выходы схемы }
      // в режиме построения схемы для моделир. VHDL спаивает контакт корпуса с контактом схемы
      procedure   LinkVHDLContacts(aSC, aCC : TContactModel);
      procedure   AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode); override;
      Procedure   Load(S : TLoader); override;
      Procedure   Save(S : TSaver); override;
      procedure   AddItems(aList: TList; aSrcTypes: TSrcTypes); override;
      procedure   Compile(ASession : TObject; { TModelingSession }
                          AScheme : TScheme);  { Схема }
      function    FindCorpusByName(AName : string):pointer;
      function    FindInOutByName(AName : string):pointer;
      function    FindInOutByID(aID : TID):pointer;

      function    FindContactByPath(APath : TList): TContactModel;
      function    FindContactByPathString(Path : string) : TContactModel;
      function    FindContactByNames(Path : string) : TContactModel;
      function    FindCorpusByPath(APath : TList): pointer;
      function    FindCorpusByPathString(Path : string) : pointer;
      function    FindCorpusByNames(Path : string) : pointer;
      function    FindSchemeByPath(APath : TList): TSchemeModel;
      function    FindSchemeByPathString(Path : string) : TSchemeModel;
      function    FindSchemeByNames(Path : string) : TSchemeModel;
      function    FindMemoryByPathString(Path : string) : pointer;

      function    GetPath: TList;
      Function    GetPathAsString : string; override; 

      function    FindContactByID(AContactID: TID):TContactModel;
      function    FindCorpusByID(ACorpusID: TID):pointer;
      procedure   SetSourcesOnScheme(AScheme : TObject; V : TContactViewType);

      procedure   Error(AError : TMessageType; AMsg : string; HelpCtx : integer; AItem: pointer);
      destructor  Destroy; override;
{ После анализа - когда еще и модель и сама схема в памяти }
      procedure   PostCompile;
      property ProjectName: string read FProjectName;
      property FileName: string Read FFileName;
      property Name: string read FName write fName;
      function Copy: TSchemeModel; { Создает свою копию }
      property LinesList: TList read FLinesList write FLinesList;
      property ContactsList: TList read FContactsList write FContactsList;
      procedure MakePerformanceInfo; override;
  end;

implementation

Uses
  CorpusModel, ModelingSession, SessionTreeForm, Testes,
  Phrase, ULanguage, UTestes, GiveService;

function FindContactInList(AList: TList; AContactID: TID):TContactModel;
var
  i: integer;
  l: PPointerList;
begin
  L:=AList.List;
  for i:=AList.Count-1 downto 0 do
    if TContactModel(l^[i]).ID=AContactID then
      begin
        Result:=l^[i];
        exit;
      end;
  Result:=nil;
end;

function FindCorpusInList(AList: TList; ACorpusID: TID):TCorpusModel;
var
  i: integer;
  l: PPointerList;
begin
  L:=AList.List;
  for i:=AList.Count-1 downto 0 do
    if TCorpusModel(l^[i]).ID=ACorpusID then
      begin
        Result:=l^[i];
        exit;
      end;
  Result:=nil;
end;

procedure TSchemeModel.AddItems(aList: TList; aSrcTypes: TSrcTypes);
var
  i: integer;
  t: TSrcTypes;
begin
  if stSelf in aSrcTypes then
    for i:=0 to InOutItems.Count-1 do
      TBaseModel(InOutItems.list[i]).AddItems(aList, [stSelf]);
  t := [];
  if stLocal in aSrcTypes then include(t, stSelf);
  if stInternal in aSrcTypes then include(t, stInternal);
  if t<>[] then
    for i:=0 to Corpuses.count-1 do
      TBaseModel(corpuses.list[i]).AddItems(aList, t);
end;

procedure TSchemeModel.SetSourcesOnScheme(AScheme : TObject; V : TContactViewType);
var
  i,j : integer;
  D   : TCorpus;
  TD  : TCorpusModel;
  C   : TContact;
  TC  : TContactModel;
  S   : TScheme;
begin
  S:=AScheme as TScheme;
  S.SchemeModel:=Self;
  {======= Корпуса =======}
  for i:=0 to Corpuses.Count-1 do
    begin
      TD:=Corpuses.list[i];
      D:=S.GetCorpusByID(TD.ID);
      if not Assigned(D) then
        raise Exception.Create('TTreeSchemeModel.SetSourcesOnScheme');
      D.DataSrc:=TD.MemSrc;
      D.CorpusModel:=TD;
//      TD.CorpusModel.PCorpus:=D;
      {========= Контакты ========}
      for j:=0 to TD.Contacts.Count-1 do
        begin
          TC:=TD.Contacts[j];
          C:=D.GetContactByID(TC.ID);
          if not Assigned(C) then
            raise Exception.Create('TTreeSchemeModel.SetSourcesOnScheme');
          C.ValueHistory:=TC.DetViewHistory(V);
          C.ContactModel:=TC;
          TC.Contact:=C;
        end;
    end;
  {======= Входы/выходы ======}
  for i:=0 to InOutItems.Count-1 do
    begin
      TC:=InOutItems[i];
      C:=S.GetContactByID(TC.ID);
      if not Assigned(C) then
        raise Exception.Create('TTreeSchemeModel.SetSourcesOnScheme');
      C.ValueHistory:=TC.DetViewHistory(V);
      C.ContactModel:=TC;
      TC.Contact:=C;
    end;
end;

function    TSchemeModel.GetPath: TList;
{ Маршрут:
  CorpusN_ID
  ..
  Corpus2_ID
  Corpus1_ID
}
var
  Cor : TCorpusModel;
  Cur : TSchemeModel;
begin
  Result:=TList.Create;
  try
    Cur:=Self;
    Repeat
      Cor:=Cur.Corpus;
      if Not Assigned(Cor) then Break;
      Result.Add(pointer(Cor.ID));
      Cur:=Cor.Owner;
    until false;
  except
    Result.Free;
    raise;
  end;
end;

function    TSchemeModel.GetPathAsString: string;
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

procedure TSchemeModel.SetNeedCalculate;
var i: integer;
begin
  inherited;
  for i:=0 to Corpuses.Count-1 do
    TCorpusModel(Corpuses[i]).SetNeedCalculate;
  for i:=0 to InOutItems.Count-1 do
    TInOutContactModel(InOutItems[i]).SetNeedCalculate;
end;

function TSchemeModel.GetContactChanges:integer;
var i: integer;
begin
  Result:=0;
  for i:=0 to Corpuses.Count-1 do
    Result:=Result+TCorpusModel(Corpuses[i]).ContactChanges;
  for i:=0 to InOutItems.Count-1 do
    Result:=Result+TInOutContactModel(InOutItems[i]).ContactChanges;
end;

function TSchemeModel.GetCalls:integer;
var i: integer;
begin
  Result:=0;
  for i:=0 to Corpuses.Count-1 do
    Result:=Result+TCorpusModel(Corpuses[i]).Calls;
end;

function TSchemeModel.GetCallsTime:TDateTime;
var i: integer;
begin
  Result:=0;
  for i:=0 to Corpuses.Count-1 do
    Result:=Result+TCorpusModel(Corpuses[i]).CallsTime;
end;

function TSchemeModel.Copy: TSchemeModel; { Создает свою копию }
begin
  Result:=TSchemeModel.CreateCopy(Self);
end;

constructor TSchemeModel.CreateCopy(APattern : TSchemeModel);
var
  i : integer;
  io, iom : TInOutContactModel;
begin
  inherited Create;
//  Attach{$IFDEF DInfo}(Self){$ENDIF}; // I am immortal!!! Almost...
  FLinesList:=TList.Create;
  for i:=0 to APattern.LinesList.Count-1 do
    TLine.Create(LinesList);
  ModelingState:=APattern.ModelingState;
  FContactsList:=TList.Create;
  FContactsList.Capacity:=APattern.ContactsList.Count;
  for i:=1 to APattern.ContactsList.Count do
    FContactsList.Add(nil);
{  for i:=0 to APattern.ContactsList.Count-1 do}

  PProjectName:=APattern.ProjectName;
  PFileName:=APattern.FileName;
  Name:=APattern.Name;

  InOutItems:=TList.Create;
  for i:=0 to APattern.InOutItems.Count-1 do
    begin
      IO:=TInOutContactModel(APattern.InOutItems[i]);
      IOM:=TInOutContactModel(IO.Copy(self, LinesList));
      FContactsList[IO.Index]:=Touch(IOM{$IFDEF DInfo},Self{$ENDIF});
      InOutItems.Add(Touch(IOM{$IFDEF DInfo},Self{$ENDIF}));
    end;
  Corpuses:=TNList.Create;
  for i:=0 to APattern.Corpuses.Count-1 do
    Corpuses.Add(Touch(TCorpusModel(APattern.Corpuses[i]).Copy(Self){$IFDEF DInfo},nil{$ENDIF}));
(*  if ModelingOptions.UseTest.Checked then
    if ModelingOptions.UseSubTest.Checked or (not Session.MainCompiled) then
      InstallTestFile(AScheme.FullName(AScheme.TestFile), Session.ModelManager, Self, AScheme);*)
{  InstallTestFile('d:\1\main.tst', Session.ModelManager, Self, AScheme);}
  Session.Model:=Self;
  for i:=0 to ContactsList.Count-1 do
    TContactModel(ContactsList[i]).SetLinks(ContactsList);
end;

procedure   TSchemeModel.CompileVHDLInOutItems(AManager : pointer; aCorpus : TCorpus); { Входы/выходы схемы }
var
  i    : integer;
  c    : TContactModel;
  Cont : TContact;
  T    : TID;
begin
  for i:=0 to aCorpus.CountContact-1 do
    begin
      Cont := aCorpus.Contact[i];
      T    := aCorpus.GetIDByContact(Cont);
      c    := TInOutContactModel.Create(aManager, Self, Cont, T, ContactsList);
      InOutItems.Add(Touch(c{$IFDEF DInfo},Self{$ENDIF}));
    end;
end;

procedure TSchemeModel.LinkVHDLContacts(aSC, aCC : TContactModel);
var
  i : integer;
  l : TLine;
begin
  aSC.Lines := Touch(TLinesManager.Create{$IFDEF DInfo},aSC{$ENDIF});
  aCC.Lines := Touch(TLinesManager.Create{$IFDEF DInfo},aCC{$ENDIF});
  aSC.FLinks.Add(aCC);
  aCC.FLinks.Add(aSC);
  for i:=0 to aSC.Dimension-1 do
    begin
      l := TLine.Create(LinesList);
      aSC.Lines.Add(l);
      aCC.Lines.Add(l);
    end;
end;

constructor TSchemeModel.CreateVHDL(aVHDLFile, aTestFile : string; aCorpus: TCorpus);
var
  i,j : integer;
  T   : TPoint;
  c   : TVHDLLinker;
  io  : TInOutContactModel;
  cc  : TContactModel;
begin
  inherited Create;
//  Attach{$IFDEF DInfo}(Self){$ENDIF};
  FLinesList    := TList.Create;
  FContactsList := TList.Create;

{ Проверим, возможно схема имеет несколько входов/выходов
  с одинаковыми именами.         }
  for i:=1 to aCorpus.CountContact-1 do
    for j:=0 to i-1 do
      if StrIComp(PChar(aCorpus.Contact[i].Name), PChar(aCorpus.Contact[j].Name))=0 then
        begin
          T := aCorpus.Contact[i].Position;
          MessageWindow.AddDebugMessage( erError,
            Format(Ph(pherContactWasCreate),[aCorpus.Contact[i].Name]),
            aCorpus.ProjectName, aCorpus.FileName, aCorpus.Name, T, 0, nil, 21);
        end;

  Session    := ModelingSession.Session;
  InOutItems := TList.Create;
  Corpuses   := TNList.Create;
  CompileVHDLInOutItems(Session.ModelManager, aCorpus); { Входы/выходы схемы }
  // Link Scheme.InOut<->Corpus.Contacts
  c          := TVHDLLinker.CreateVHDL(aCorpus, Self, Session.ModelManager, 0);
  Corpuses.Add(c);
  for i:=0 to InOutItems.Count-1 do
    begin
      io := InOutItems.List[i];
      cc := nil;
      for j:=0 to c.Contacts.Count-1 do
        if CompareText(io.Name, TContactModel(c.Contacts.List[j]).Name)=0 then
          begin
            cc := c.Contacts.List[j];
            break;
          end;
      LinkVHDLContacts(io,cc);
    end;
  c.CompileVHDL(Options.DefaultVHDLFile);
//  PostCompile; Can't be used for this mode!!!

  UTestes.LoadTestFile(aTestFile,Session.ModelManager,Self,nil);
//  TTestFileInstaller.Install(aTestFile, Session.ModelManager, Self, nil);
  Session.Model := Self; // Session воспримет только первую обратившуюся
end;

constructor TSchemeModel.Create(ASession : TObject; { TModelingSession }
                                AScheme : TScheme);  { Схема }
Var
  Session : TModelingSession;
  i,j     : integer;
  t       : TPoint;
begin
  inherited Create;
//!S  Attach{$IFDEF DInfo}(self){$ENDIF}; // I am immortal!!! Almost...
  PProjectName:=AScheme.ProjectName;
  PFileName:=AScheme.FileName;
  Name:=AScheme.Name;
  FLinesList:=TList.Create;
  FContactsList:=TList.Create;
  if Options.LoadDesktop then
    ModelingState:=AScheme.ModelingStateFile;

{ Проверим, возможно схема имеет несколько входов/выходов
  с одинаковыми именами.         }
  for i:=1 to AScheme.CountContact-1 do
    for j:=0 to i-1 do
      if StrIComp(PChar(AScheme.Contact[i].Name), PChar(AScheme.Contact[j].Name))=0 then
        begin
          T:=AScheme.Contact[i].Bounds.TopLeft;
          MessageWindow.AddDebugMessage(
            erError,
            Format(Ph(pherContactWasCreate),[AScheme.Contact[i].Name]),
            AScheme.ProjectName, AScheme.FileName, AScheme.Name,
            T,
            0, aScheme, 21);
        end;

  Session:=TModelingSession(ASession);
  InOutItems:=TList.Create;
  Corpuses:=TNList.Create;
  Compile(ASession,AScheme); { Связи и корпуса }
  CompileInOutItems(Session.ModelManager, AScheme); { Входы/выходы схемы }

  PostCompile;
  if Length(Options.DefaultTestFile)<>0 then
    Begin
      if Not Session.MainCompiled then
        UTestes.LoadTestFile(AScheme.FullName(Options.DefaultTestFile), Session.ModelManager, Self, AScheme);
    End
  else
    if options.UseTest then
      if options.UseSubTest or (not Session.MainCompiled) then
        UTestes.LoadTestFile(AScheme.FullName(AScheme.TestFile), Session.ModelManager, Self, AScheme);

  Session.Model:=Self; { Session воспримет только первую обратившуюся }
end;

Function    TSchemeModel.FindInOutByID(aID : TID):pointer;
Var I : integer;
Begin
  For I:=0 to InOutItems.Count-1 do
    Begin
      Result:=InOutItems.List[I];
      if TContactModel(Result).ID=aID then Exit;
    End;
  Result:=nil;
End;

//========================= imported form TreeModels ===========================
function TSchemeModel.FindContactByID(AContactID: TID):TContactModel;
begin
  Result:=FindContactInList(InOutItems, AContactID);
end;

function TSchemeModel.FindCorpusByID(ACorpusID: TID):pointer;
begin
  Result:=FindCorpusInList(Corpuses, ACorpusID);
end;

function TSchemeModel.FindContactByPath(APath : TList): TContactModel;
var
  Cur: TSchemeModel;
  Cor: TCorpusModel;
  CID: TID;
  i: integer;
begin
  Result:=nil;
  if APath.Count=0 then Exit;
  CID:=integer(APath[1]);
  if APath.Count<3 then
    begin
      Result:=FindContactByID(CID);
      exit;
    end;
  Cur:=Self;
  for i:=APath.Count-1 downto 3 do
    begin
      Cor:=Cur.FindCorpusByID(integer(APath[i]));
      if not Assigned(Cor) then exit;
      Cur:=Cor.Scheme;
      if not Assigned(Cur) then exit;
    end;
{  for i:=APath.Count-1 downto 3 do
    Cur:=Cur.FindCorpusByID(integer(APath[i])).Scheme;}
  if integer(APath[0])=0 then
    begin
      Cor:=Cur.FindCorpusByID(integer(APath[2]));
      if not Assigned(Cor) then exit;
      Result:=Cor.FindContactByID(CID);
    end
  else
    begin
      Cor:=Cur.FindCorpusByID(integer(APath[2]));
      if not Assigned(Cor) then exit;
      Cur:=Cor.Scheme;
      if Not Assigned(Cur) then Exit;
      Result:=Cur.FindContactByID(CID);
    end;
end;

function    TSchemeModel.FindContactByPathString(Path : string) : TContactModel;
Begin
  try
    Result:=FindContactByPath(StrToList(Path));
  except
    Result:=nil;
  End;
End;

function TSchemeModel.FindCorpusByPath(APath : TList): pointer;
var
  Cur: TSchemeModel;
  Cor: TCorpusModel;
  i: integer;
begin
  Result:=nil;
  Cur:=Self; Cor:=nil;
  for i:=APath.Count-1 downto 0 do
    begin
      Cor:=Cur.FindCorpusByID(integer(APath[i]));
      if not Assigned(Cor) then exit;
      if i=0 then Break;
      Cur:=Cor.Scheme;
      if not Assigned(Cur) then exit;
    end;
  Result:=Cor;
end;

function TSchemeModel.FindContactByNames(Path: string): TContactModel;
begin
  Result:=nil;
end;

function TSchemeModel.FindCorpusByNames(Path: string): pointer;
begin
  Result:=nil;
end;

function TSchemeModel.FindSchemeByNames(Path: string): TSchemeModel;
begin
  Result:=nil;
end;

function    TSchemeModel.FindCorpusByPathString(Path : string) : pointer;
Begin
  try
    Result:=FindCorpusByPath(StrToList(Path));
    if not (TCorpusModel(Result) is TDLLLInker) then Result:=nil;
  except
    Result:=nil;
  End;
End;

function    TSchemeModel.FindSchemeByPath(APath : TList): TSchemeModel;
var
  Cur: TSchemeModel;
  Cor: TCorpusModel;
  i: integer;
begin
  Result:=nil;
  Cur:=Self;
  for i:=APath.Count-1 downto 0 do
    begin
      Cor:=Cur.FindCorpusByID(integer(APath[i]));
      if not Assigned(Cor) then exit;
      Cur:=Cor.Scheme;
      if not Assigned(Cur) then exit;
    end;
  Result:=Cur;
end;

function    TSchemeModel.FindSchemeByPathString(Path : string) : TSchemeModel;
Begin
  try
    Result:=FindSchemeByPath(StrToList(Path));
  except
    Result:=nil;
  End;
End;

function    TSchemeModel.FindMemoryByPathString(Path : string) : pointer;
var
  I : integer;
  C : TCorpusModel;
begin
  Result:=nil;
  I:=Pos('\',Path);
  C:=FindCorpusByPathString(System.Copy(Path,1,I-1));
  if C<>nil then
    if C is TDLLLinker then
      Result:=TDLLLinker(C).FindMemory(System.Copy(Path,I+1,MaxInt));
end;

Procedure   TSchemeModel.Save(S : TSaver);
Var
  Pos,I : integer;
begin
  Pos:=S.Stream.Position;
  S.Stream.WriteInt(0);

  // Save IO contacts
  S.Stream.WriteInt(InOutItems.Count);
  For I:=0 to InOutItems.Count-1 do
    TContactModel(InOutItems.List[I]).Save(S);

  // Save corpuses
  S.Stream.WriteInt(Corpuses.Count);
  For I:=0 to Corpuses.Count-1 do
    TCorpusModel(Corpuses.List[I]).Save(S);

  S.Stream.PutInt(Pos,S.Stream.Position);
end;

procedure   TSchemeModel.Load(S : TLoader);
Var
  I,J,PosL : integer;
  P        : pointer;
begin
  // Load IO contacts
  J:=S.Stream.ReadInt;
  For I:=1 to J do
    Begin
      PosL:=S.Stream.ReadInt;
      P:=FindInOutByID(S.Stream.ReadInt);
      if Assigned(P) then TContactModel(P).Load(S);
      S.Stream.Position:=PosL;
    End;

  // Load corpuses
  J:=S.Stream.ReadInt;
  For I:=1 to J do
    Begin
      PosL:=S.Stream.ReadInt;
      P:=FindCorpusByID(S.Stream.ReadInt);
      if Assigned(P) then TCorpusModel(P).Load(S);
      S.Stream.Position:=PosL;
    End;
end;

procedure TSchemeModel.Compile(ASession : TObject; { TModelingSession }
                               AScheme  : TScheme);  { Схема }
{ Находит все соединения для физической линии }

  procedure LinkLine(FisLine : TLine; LogicLine : TLinePreModeling);
  var
    i : integer;
    L : TLinePreModeling;
  begin
    for i:=0 to LogicLine.Count-1 do
      Begin
        L:=LogicLine[i];
        if L.Used then continue;
        L.Line:=FisLine;
        L.Used:=true;
        LinkLine(FisLine,L);
      end;
  end;

  procedure ScanContact(Contact : TContact);
  var
    n       : integer;
    FisLine : TLine; { Физическая линия }
    L       : TLinePreModeling;
  begin
    for n:=0 to Contact.PreModelingInfo.Count-1 do
      begin
        L:=Contact.PreModelingInfo[n];
        if L.Used then Continue; { Если уже подключен }
        FisLine:=TLine.Create(LinesList);
        L.Line:=FisLine;
        L.Used:=true;
        LinkLine(FisLine,L); { Установить FisLine тем, кто связан с L }
      end;
  end;

Var
  Session : TModelingSession;
  i,j,n   : integer;
  Corpus  : TCorpus;
  CorpusModel : TCorpusModel;
  Contact : TContact;
  L       : TLinePreModeling;
  ID      : TID;
begin
  Session := TModelingSession(ASession);
{======================= Сканирование соединений для линий ============}
  for i:=0 to AScheme.CountCorpus-1 do
    begin
      Corpus:=AScheme[i];
      for j:=0 to Corpus.CountContact-1 do
        ScanContact(Corpus[j]); {!!!!!!!!!!!!!!!!!!!!!!!!!!!!!11}
    end;
{================ Сканирование соединений для входов/выходов ==========}
  for i:=0 to AScheme.CountContact-1 do
    ScanContact(AScheme.Contact[i]);
{================ Сообщения о ненайденных связях =====================}
  for i:=0 to AScheme.CountCorpus-1 do
    begin
      Corpus:=AScheme[i];
      for j:=0 to Corpus.CountContact-1 do
        begin
          Contact:=Corpus[j];
          for n:=0 to Contact.PreModelingInfo.Count-1 do
            begin
              L:=Contact.PreModelingInfo[n];
              if L.Used then Continue; { Если уже подключен }
              Error(erError, 'Не найдено соединение для линий контакта', -1, Contact);
//              MessageOptions.AddContactMessage(erLineNotFound, Contact, AScheme);
              break;
            end;
        end;
    end;
{========================= Построение моделей корпусов ===============}
  for i:=0 to AScheme.CountCorpus-1 do
    begin
      Corpus:=AScheme[i];
      ID:=AScheme.GetIDByCorpus(Corpus);
      if Corpus.ModelType[dmScheme] then
        begin
          CorpusModel := Touch(TSchemeLinker.Create(Corpus, Self, Session.ModelManager, ID){$IFDEF DInfo},nil{$ENDIF});
          Corpuses.Add(CorpusModel);
          if Corpus.ModelingEnabled then
            Session.AddScheme(CorpusModel, Corpus.ProjectName, Corpus.FileName, Corpus.Name);
        end else
      if (Corpus.ModelType[dmDLL]) or (Corpus.ModelType[dmBlackBox]) then
        begin
          CorpusModel := Touch(CreateDLLLinker(Corpus, Self, Session.ModelManager, ID){$IFDEF DInfo},nil{$ENDIF});
          Corpuses.Add(CorpusModel);
        end
       else
         if Corpus.ModelType[dmVHDL] then
           begin
             CorpusModel := Touch(TVHDLLinker.Create(Corpus, Self, Session.ModelManager, ID){$IFDEF DInfo},nil{$ENDIF});
             Corpuses.Add(CorpusModel);
           end
         else Error(erError, 'Не найдена модель для устройства', -1, Corpus);
    end;
end;

procedure TSchemeModel.Error(AError : TMessageType; AMsg : string; HelpCtx : integer; AItem: pointer);
var
  T : TPoint;
  Tm : TTime;
  s, ContactName: string;
begin
//  if FOwnerProjectName='' then exit; // что бы не дублировать ошибки когда чип используется несколько раз!
  if not Assigned(aItem) then begin T.X:=1; T.Y:=1; end else
    if TObject(aItem) is TContact then T:=TContact(aItem).Position else
      if TObject(aItem) is TCorpus then T:=TCorpus(aItem).Bounds.TopLeft else
        if TObject(aItem) is TContactModel then T:=TContactModel(aItem).Position else
          if TObject(aItem) is TCorpusModel then T:=TCorpusModel(aItem).Bounds.TopLeft;
  if TObject(aItem) is TContactModel then ContactName := TContactModel(aItem).Name else
    if TObject(aItem) is TContact then ContactName := TContact(aItem).Name else ContactName := '';
  if Assigned(Session) then Tm:=Session.ModelManager.Time else Tm:=0;
  s:='['+Name+']';
  if ContactName<>'' then s:=s+'.['+ContactName+']';
  MessageWindow.AddDebugMessage(
    AError,
    s+' '+AMsg,
    ProjectName,
    FileName,
    Name,
    T,
  Tm, nil, HelpCtx);
end;

function    TSchemeModel.FindCorpusByName(AName : string):pointer;
var
  i : integer;
  c : TCorpusModel;
begin
  for i:=0 to Corpuses.Count-1 do
    begin
      c:=Corpuses[i];
      if c.SameName(AName) then
        begin
          Result:=c;
          exit;
        end;
    end;
  Result:=nil;
end;

function    TSchemeModel.FindInOutByName(AName : string):pointer;
var
  i : integer;
  c : TContactModel;
begin
  for i:=0 to InOutItems.Count-1 do
    begin
      c:=InOutItems[i];
      if c.SameName(AName) then
        begin
          Result:=c;
          exit;
        end;
    end;
  Result:=nil;
end;

procedure TSchemeModel.AddToTree(aNodes: TTreeNodes; aOwner: TTreeNode);
var
  n: TTreeNode;
  i: integer;
begin
  n := aNodes.AddChildObject(aOwner, Name, Self);
// вызываем входы-выходы
  for i:=0 to InOutItems.Count-1 do
    TContactModel(InOutItems.List[i]).AddToTree(aNodes, n);
// вызываем корпуса
  for i:=0 to Corpuses.Count-1 do
    TCorpusModel(Corpuses.List[i]).AddToTree(aNodes, n);
end;

destructor  TSchemeModel.Destroy;
begin
  FLinesList.Free;
  FreePublicList(FContactsList{$IFDEF DInfo},Self{$ENDIF});
  FreePublicList(Corpuses{$IFDEF DInfo},Self{$ENDIF});
  FreePublicList(InOutItems{$IFDEF DInfo},Self{$ENDIF});
  inherited Destroy;
end;

procedure   TSchemeModel.PostCompile;
var i : integer;
begin
  for i:=0 to Corpuses.Count-1 do
    TCorpusModel(Corpuses[i]).PostCompile;
  for i:=0 to InOutItems.Count-1 do
    TContactModel(InOutItems[i]).PostCompile;
end;

procedure   TSchemeModel.CompileInOutItems(AManager : pointer; AScheme : TScheme); { Входы/выходы схемы }
var
  i    : integer;
  c    : TContactModel;
  Cont : TContact;
  T    : TID;
begin
  for i:=0 to AScheme.CountContact-1 do
    begin
      Cont:=AScheme.Contact[i];
      T:=AScheme.GetIDByContact(Cont);
      c:=TInOutContactModel.Create(AManager, Self,Cont, T, ContactsList);
      Touch(C{$IFDEF DInfo},Self{$ENDIF});
{$IFDEF Debug}      c.DeviceName:=AScheme.Name; {$ENDIF}
      InOutItems.Add(Touch(c{$IFDEF DInfo},Self{$ENDIF}));
    end;
end;

procedure TSchemeModel.MakePerformanceInfo;
var
  i: integer;
  c: TCorpusModel;
begin
  PIOName := Name;
  CallTime  := 0;
  CallCount := 0;
  for i:=0 to Corpuses.Count-1 do
    begin
      c := Corpuses.list[i];
      c.MakePerformanceInfo;
      inc(CallTime , c.CallTime);
      inc(CallCount, c.CallCount);
    end;
  inherited;
end;

end.
