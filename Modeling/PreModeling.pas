unit PreModeling;

interface

Uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Classes, SysUtils, SystemPlus;

(*  Для работы:
    Создать C:=TContactPreModeling.Create(Contact,Dimension);
    Занести информацию о связях:
    C[1].Add(L1); C[2].Add(L2);
    for i:=1 to C.Count do
      C[i].Add(Ground);

    ПРИМЕЧАНИЕ1: Если вы уверены что не вызываете Add(P) дважды для
    одного и того же P, то следует использовать AddLink(P) - она
    работает быстрее.

    ПРИМЕЧАНИЕ2: Если вы заносите связь в P1 (например P1.Add(P2) ),
    то в обьект P2 связь на P1 устанавливается автоматически и что бы
    использовать P1.AddLink(P2) нужно быть уверенным что и в P1 нет P2
    и в P2 нет P1.
*)
Type

  TContactPreModeling = class;

  TLinePreModeling = class(TPublic)
  private
    FScaned : boolean; { Признак, что сканировался (для GetLinked) }
    FUsed   : boolean; { Признак, что уже подключен к физической линии }
    FLinks  : TList; { С кем связан. Элемент - TLinePreModeling }
    FOwner  : TContactPreModeling;
    FLocked : integer; { >0 - игнорировать Add, AddLink }
    FLine   : pointer; { TLine }

    function GetLink(N : integer):TLinePreModeling;
    function GetLinksCount:integer;
    procedure SetLine(L : pointer);
    Function    GetIndexOf : integer;
{ Индекс связи (под каким индексом находится эта связь в Links) }
    function  GetLinked(c : TLinePreModeling): boolean;

    Public
      property    Scaned: boolean read FScaned write FScaned;
      property    LinksList : TList read FLinks;
    { True - если линии связаны (даже косвенно!) }
      property    Linked[c : TLinePreModeling]: boolean read GetLinked;
      property    Owner:TContactPreModeling read FOwner write FOwner;
      property    Count:integer read GetLinksCount;
      property    Links[i : integer]:TLinePreModeling read GetLink; default;
      property    Used: boolean read FUsed write FUsed;
  (*    property    IndexLine: integer read FIndex write FIndex;*)
      property    Line: pointer read FLine write SetLine;
      property    IndexOf : integer read GetIndexOf;

      constructor Create(AOwner : TContactPreModeling);
      destructor  Destroy; override;
      { Self  -> Source, Source[0], Source[1], ..., Source[Source.Count-1]}
      procedure   AddTarget(Source : TLinePreModeling);
      { Self  -> Source[0], Source[1], ..., Source[Source.Count-1]}
      procedure   SplitTarget(Source : TLinePreModeling);
      { Self <-> Source }
      procedure   Add(Dest : TLinePreModeling);
      { Self <-> Source[0],Source[1],...,Source[Source.Count-1] }
      procedure   Split(Source : TLinePreModeling);

      procedure   Lock;     { Блокирует команды Add,AddLink }
      procedure   Unlock;
      procedure   TotalUnlock;
      function    Locked:boolean;
      procedure   Delete(Link : TLinePreModeling); { Удалить ссылку на Link }
      function    GetConnections: TList; { Получить ВСЕХ TLinePreModeling с кем связан }
      procedure   ResetScaned(L : TLinePreModeling);
  {$IFDEF Debug}
      procedure   AboutLinks(D : TStrings);
      procedure   AboutMyself(D : TStrings); override;
  {$ENDIF}
  end;

  TContactPreModeling = class(TPublic)
    Private
{$IFDEF Debug}
      FName : string; { Имя контакта, для которого построен }
{$ENDIF}
      FLines    : TList;   { Инф-я о линиях. Элемент - TLinePreModeling }
      FContact  : pointer; { Owner - TContact }

      procedure SetLine(n : integer; Line : TLinePreModeling);
      function  GetLine(i : integer):TLinePreModeling;
      function  GetLinesCount:integer;
      procedure SetLinesCount(N : integer);
      function  GetLinked(i : integer):boolean;

  public
    // !!
    FInputName,FIEnableName,FOutputName,FOEnableName : string;
    FInputNeed,FEnableNeed,FOutputNeed : boolean;
    LinkNames : TStringList;
    IsLinked   : boolean;
    Procedure   CreateLinkNames;
    Function    GetLinkName(I  : integer) : string;
    // !!
    function    ExactConnection(c : TContactPreModeling): boolean;
    property    Lines[i : integer]:TLinePreModeling read GetLine write SetLine; default;
    property    Linked[i : integer]:boolean read GetLinked;
    property    Count:integer read GetLinesCount write SetLinesCount;
    property    Contact:pointer read FContact;

    { true - в случае успеха }
    { Self <-> Source[0],Source[1],...,Source[Source.Count-1] }
    function    Split(Source : TContactPreModeling):boolean;
    { Self  -> Source[0],Source[1],...,Source[Source.Count-1] }
    procedure   SplitTarget(Source : TContactPreModeling);
    { Self <-> Source }
    procedure   Add(Source : TContactPreModeling);
    { Self  -> Source, Source[0], Source[1], ..., Source[Source.Count-1]}
    procedure   AddTarget(Source : TContactPreModeling);
    procedure   Exchange(i1,i2 : integer);
    procedure   Turn;
    constructor Create(AContact : pointer; ADimension : integer);
    destructor  Destroy; override;

{ Список ВСЕХ TContactPreModeling с кем связан }
    function    GetConnections: TList;
{ Список ВСЕХ TContactPreModeling с кем связан однозначно (те же линии
  в том же порядке) при AExact=true, список ВСЕХ TContactPreModeling
  с кем связан неоднозначно при AExact=false }
    function    GetExactConnections(AExact : boolean): TList;

{$IFDEF Debug}
    procedure   AboutMyself(D : TStrings); override;
{$ENDIF}
  end;

implementation

uses
  UScheme, UCorpus, UMain;
{========================= TLinePreModeling ============================}

procedure TLinePreModeling.ResetScaned(L : TLinePreModeling);
var i : integer;
begin
  if L.Scaned then L.Scaned:=false else exit;
  for i:=0 to L.Count-1 do
    ResetScaned(L[i]);
end;

Function    TLinePreModeling.GetIndexOf : integer;
begin
  Result:=Owner.FLines.IndexOf(Self);
end;

function  TLinePreModeling.GetLinked(c : TLinePreModeling): boolean;

  function aLinked(Who, Where : TLinePreModeling): boolean;
  var i : integer;
  begin
    if Who.Scaned then
      begin
        Result:=false;
        exit;
      end;
    Result:=Who=Where;
    if Result then exit;
    Who.Scaned:=true;
    for i:=0 to Who.Count-1 do
      if aLinked(Who[i], Where) then
        begin
          Result:=true;
          exit;
        end;
  end;

begin
  try
    Result:=aLinked(Self, C);
  finally
    ResetScaned(Self);
  end;
end;

function TLinePreModeling.GetConnections: TList; { Получить ВСЕХ TLinePreModeling с кем связан }

  procedure ScanLinks(AList : TList; ALine : TLinePreModeling);
  var i : integer;
  begin
    for i:=0 to ALine.Count-1 do
      if not ALine[i].Scaned then
        begin
          AList.add(ALine[i]);
          ALine[i].Scaned:=true;
          ScanLinks(AList, ALine[i]);
        end;
  end;

begin
  Result:=TList.Create;
  try
    try
      Scaned:=true;
      ScanLinks(Result, Self);
    finally
      ResetScaned(Self);
    end;
  except
    Result.Free;
    raise;
  end;
end;

procedure TLinePreModeling.SetLine(L : pointer);
begin
//  if Assigned(FLine) then
//    TPublic(FLine).Detach;
  FLine:=L;
//  if Assigned(L) then
//    TPublic(L).Attach;
end;

function TLinePreModeling.GetLink(N : integer):TLinePreModeling;
begin
  GetLink:=FLinks[N];
end;

function TLinePreModeling.GetLinksCount:integer;
begin
  GetLinksCount:=FLinks.Count;
end;

constructor TLinePreModeling.Create(AOwner : TContactPreModeling);
begin
  inherited Create;
  Owner:=AOwner;
  TotalUnlock;
  FLinks:=nil;
  FLinks:=TList.Create;
end;

procedure   TLinePreModeling.Delete(Link : TLinePreModeling); { Удалить ссылку на Link }
var
  i : integer;
begin
  i:=FLinks.IndexOf(Link);
  if i>=0 then FLinks.Delete(i);
end;

destructor  TLinePreModeling.Destroy;
begin
  if Assigned(FLinks) then
    begin
{ Так как они удаляются все сразу, то нет смысла в такой операции
      for i:=0 to Count-1 do
        Links[i].Delete(Self);}
      FLinks.Free;
    end;
  inherited Destroy;
end;

{ Self  -> Source[0], Source[1], ..., Source[Source.Count-1]}
procedure   TLinePreModeling.SplitTarget(Source : TLinePreModeling);
var
  i : integer;
  s : TLinePreModeling;
begin
  if Locked or (Self=Source) then exit;
{  Если использовать Add и Split, то нужно вызвать Source.Lock! }
  for i:=0 to Source.Count-1 do
    begin
      S:=Source[i];
      if S<>Self then
        if FLinks.IndexOf(S)<0 then FLinks.Add(S);
    end;
end;

procedure   TLinePreModeling.AddTarget(Source : TLinePreModeling);
begin
  if Locked or (Self=Source) then exit;
{  Если использовать Add и Split, то нужно вызвать Source.Lock! }
  if FLinks.IndexOf(Source)<0 then FLinks.Add(Source);
  SplitTarget(Source);
end;

procedure   TLinePreModeling.Add(Dest : TLinePreModeling);
begin
  if Locked or (Self=Dest) then exit;
  if FLinks.IndexOf(Dest)<0 then FLinks.Add(Dest);
  Lock;
  Dest.Add(Self);
  Unlock;
end;

procedure   TLinePreModeling.Split(Source : TLinePreModeling);
var
  i : integer;
begin
  for i:=0 to Source.Count-1 do
    Add(Source[i]);
end;

procedure   TLinePreModeling.Lock;
begin
  if FLocked<1000000000 then inc(FLocked);
end;

procedure   TLinePreModeling.Unlock;
begin
  if FLocked>0 then dec(FLocked);
end;

procedure   TLinePreModeling.TotalUnlock;
begin
  FLocked:=0;
end;

function TLinePreModeling.Locked:boolean;
begin
  Locked:=FLocked>0;
end;

{$IFDEF Debug}
procedure   TLinePreModeling.AboutLinks(D : TStrings);
var
  i : integer;
begin
  for i:=0 to Count-1 do
    D.Add(TLinePreModeling(Links[i]).VClassName);
end;

procedure   TLinePreModeling.AboutMyself(D : TStrings);
begin
  inherited AboutMyself(D);
  D.Add('');
  D.Add('Connected at next lines');
  AboutLinks(D);
  D.Add('');
  if Assigned(Owner) then
    if TObject(Owner) is TBase then
      D.Add('Owner: '+TBase(Owner).VClassName)
    else
      if TObject(Owner) is TObject then
        D.Add('Owner class: '+TBase(Owner).ClassName)
end;

{$ENDIF}

{========================= TContactPreModeling =========================}

{ Список ВСЕХ TContactPreModeling с кем связан }
function    TContactPreModeling.GetConnections: TList;
var
  i,j : integer;
  l   : TList;
  o   : TContactPreModeling;
begin
  Result:=TList.Create;
  try
    for i:=0 to Count-1 do
      begin
        l:=Lines[i].GetConnections;
        try
          for j:=0 to l.Count-1 do
            begin
              o:=TLinePreModeling(l[j]).Owner;
              if (o<>Self) and (Result.IndexOf(o)<0) then
                Result.Add(o);
            end;
        finally
          l.Free;
        end;
      end;
  except
    Result.Free;
    raise;
  end;
end;

{ Список ВСЕХ TContactPreModeling с кем связан однозначно (те же линии
в том же порядке  }
function    TContactPreModeling.ExactConnection(c : TContactPreModeling): boolean;
var
  i : integer;
begin
  Result:=c.Count=Count;
  if Result then
    for i:=0 to Count-1 do
      if not Lines[i].Linked[c[i]] then
        begin
          Result:=false;
          exit;
        end;
end;

function    TContactPreModeling.GetExactConnections(AExact : boolean): TList;
var
  l : TList;
  i : integer;
begin
  l:=GetConnections;
  try
    Result:=l;
  { Удалим элементы, с которыми нет однозначной связи }
    for i:=0 to l.Count-1 do
      if ExactConnection(l[i])<>AExact then l[i]:=nil;
    l.Pack;
  except
    l.free;
    raise;
  end;
end;

procedure TContactPreModeling.SetLine(n : integer; Line : TLinePreModeling);
begin
  if Lines[n]=Line then exit;
  Lines[n].Detach{$IFDEF DInfo}(Self){$ENDIF};
  FLines[n]:=Line;
  Line.Attach{$IFDEF DInfo}(Self){$ENDIF};
end;

function  TContactPreModeling.GetLine(i : integer):TLinePreModeling;
begin
  GetLine:=FLines[i];
end;

function  TContactPreModeling.GetLinesCount:integer;
begin
  GetLinesCount:=FLines.Count;
end;

procedure TContactPreModeling.SetLinesCount(n : integer);
var
  l : TLinePreModeling;
  i : integer;
begin
  if n<0 then n:=0;
  for i:=Count-1 downto n do { Удалим лишние }
    begin
      Lines[i-1].Detach{$IFDEF DInfo}(Self){$ENDIF};
      FLines.Delete(i-1);
    end;
  FLines.Capacity:=n;
  for i:=Count+1 to n do { Добавим новые }
    begin
      L:=TLinePreModeling.Create(Self);
      L.Attach{$IFDEF DInfo}(Self){$ENDIF};
      FLines.Add(L);
    end;
end;

function  TContactPreModeling.GetLinked(i : integer):boolean;
begin
  GetLinked:=Lines[i].Count>0;
end;

procedure   TContactPreModeling.Exchange(i1,i2 : integer);
begin
  FLines.Exchange(i1,i2);
end;

procedure   TContactPreModeling.Turn;
var
  i,n1,n2 : integer;
begin
{  j:=FLines.Count-1;
  for i:=0 to (FLines.Count div 2)-1 do
    FLines.Exchange(i,j-i);}
  n1:=0; n2:=FLines.Count-1;
  for i:=1 to FLines.Count div 2 do
    begin
      FLines.Exchange(n1,n2);
      inc(n1); dec(n2);
    end;
end;

procedure   TContactPreModeling.AddTarget(Source : TContactPreModeling);
var
  i : integer;
begin
  for i:=0 to Count-1 do
    Lines[i].AddTarget(Source[i]);
end;

{ Self  -> Source[0],Source[1],...,Source[Source.Count-1] }
procedure TContactPreModeling.SplitTarget(Source : TContactPreModeling);
var
  i : integer;
begin
  if Source.Count<>Count then exit;
  for i:=0 to Count-1 do
    Lines[i].SplitTarget(Source[i]);
end;

function    TContactPreModeling.Split(Source : TContactPreModeling):boolean;
var
  i : integer;
begin
  Split:=false;
  if not Assigned(Source) then exit;
  if Source.Count<>Count then exit;
  Split:=true;
  for i:=0 to Count-1 do
    Lines[i].Split(Source[i]);
end;

procedure   TContactPreModeling.Add(Source : TContactPreModeling);
var
  i : integer;
begin
  for i:=0 to Count-1 do
    Lines[i].Add(Source[i]);
end;

constructor TContactPreModeling.Create(AContact : pointer; ADimension : integer);
var
  i : integer;
  L : TLinePreModeling;
begin
  inherited Create;
{$IFDEF Debug}
  if Assigned(aContact) then
    if TObject(aContact) is TIOContact then
      FName:=TContact(AContact).Name
    else
      FName:=TContact(aContact).Owner.Name+' - '+TContact(AContact).Name;
{$ENDIF}
  FContact:=AContact;
  FLines:=nil;
  FLines:=TList.Create;
  FLines.Capacity:=ADimension;
  for i:=1 to ADimension do
    begin
      L:=TLinePreModeling.Create(Self);
      try
        L.Attach{$IFDEF DInfo}(Self){$ENDIF};
        FLines.Add(L);
      except
        L.Free;
        raise;
      end;
    end;
end;

destructor  TContactPreModeling.Destroy;
begin
  LinkNames.Free;
  FreePublicList(FLines{$IFDEF DInfo},Self{$ENDIF});
  inherited Destroy;
end;

Procedure   TContactPreModeling.CreateLinkNames;
var I : integer;
begin
  if LinkNames<>nil then exit;
  LinkNames:=TStringList.Create;
  For I:=0 to TContact(FContact).Dimension-1 do LinkNames.AddObject('',Pointer(-1));
end;

Function    TContactPreModeling.GetLinkName(I  : integer) : string;
begin
  if LinkNames=nil then Result:=''
    else Result:=LinkNames[I];
end;

{$IFDEF Debug}
procedure   TContactPreModeling.AboutMyself(D : TStrings);
var
  i : integer;
begin
  inherited AboutMyself(D);
  D.Add('');
  D.Add('Links count = '+IntToStr(Count));
  D.Add('');
  for i:=0 to Count-1 do
    begin
      D.Add('Line['+IntToStr(i)+'] ('+Lines[i].VClassName+') connected:');
      TLinePreModeling(Lines[i]).AboutLinks(D);
    end;
end;

{$ENDIF}

// function    TContactPreModeling.GetConnections: TList;
// можно существенно ускорить, сделав рекурсивной (флаг, что отработан)

end.
