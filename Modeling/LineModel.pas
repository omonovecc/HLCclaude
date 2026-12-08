{
}

{
  lvSetContact    = 0;
  lvSetTest       = 1;
  lvSetLine       = 2;
  lvDefineIn      = 3;
  lvExecAutostart = 4;
  lvExecDevice    = 5;
  lvCheckTest     = 6;
  
  TContactModel.SetValueByPCharAfter - AddModel(TContactModel.DoSetValueAfter, lvSetContact);

  * lvSetContact: TContactModel.DoSetValueAfter
      SetValueBy(fDelayValue);
        TLine.ChangeR - ApplyStateMatrix - AddModel(TLine.DoChangeLine, lvSetLine)
        TContactModel.CallGroupChanges
          TLinesGroup.OnChange
            AddModel(TLinesGroup.DoOnChange, lvSetLine)

  * lvSetLine: TLine.DoChangeLine - History.Add(newValue)
  * lvSetLine: TLinesGroup.DoOnChange
      TContactModel.OnChange
        AddModel(TContactModel.ExecOnChange ,lvDefineIn);

  * lvDefineIn: TContactModel.ExecOnChange
      TCorpusModel.Exec;
        AddModel(TCorpusModel.ExecModel, lvExecDevice);

  * lvExecDevice: TCorpusModel.ExecModel - IModel.OnChanged

  + (3s) 1 - прямая рассылка
  - ?    2 - тесты в отдельную структуру (сложить, отсортировать)
  3 - устройство Леши
  4 - direct memory access
  5 - время - только в формате int64
  6 - без обратных связей где не надо пром. знач. - прямые вызовы (без разм. в структуру)
}

unit LineModel;

interface

Uses
  {$IFDEF debug}MemoryWizard, {$ENDIF}
  IntTypes, SysUtils, Classes, SystemPlus, UConsts, USystem, PreModeling,
  Resources, DataSources, EnvOptionsForm;

(*
  Тип        Параметры
  ___________________________
  In     |
  ___________________________
  Out    | Normal, OC, OE, Z
  Bi     |
  ___________________________

  К линии подключаются выходы. Каждый выход может иметь 2 транзистора
  (не менее одного). Для каждого транзистора возможны 3 состояния:
   - транзистор открыт        (сопротивление 0)
   - ток течет через резистор (сопротивление 1)
   - транзистор закрыт        (сопротивление 2)

  Значения сопротивлений на транзисторах для различных типов выходов
  при различных их состояниях:
                                    _ верхний транзистор
                                  /      /- нижний транзистор
1. Обычный                 1  -  0    2
                           0  -  2    0

2. С 3-им состоянием (Z)   1  -  0    2
   Двунаправленный   (Bi)  0  -  2    0
                           Z  -  2    2

3. С общим коллектором     1  -  1    2
                           0  -  1    0

4. С общим эммитером       1  -  0    1
                           0  -  2    1


          '0' : begin inc(UCT,N); inc(LOT,N); end; { 0 }
          '1' : begin inc(UOT,N); inc(LCT,N); end; { 1 }
          else begin inc(UCT,N); inc(LCT,N); end;  { Z }
  Для определения состояния линии используется следующий алгоритм
  определения сопротивления на группах нижних и верхних транзисторов
  независимо:
    из всех сопротивлений выбирается меньшее (оно задает ток)

  Состояние линии можно определить по следующей таблице для полученных
  сопротивлений :
    1  -  0    2      0  -  2    0      Z - 2   2
          1    2            2    1
          0    1            1    0

    Запрещенное    - 0  0
    Неопределенное - 1  1

    Обозначения возможных состояний линии:
      0, 1, Z, P(rohibition), U(uncertainty)

  Линия может быть спаяна с другой и тогда работа с ней и со спаянной с
  ней осуществляется синхронно.
  Спаяно может быть несколько линий (должен существовать путь из любой
  из спаянных вместе в любую).
*)

{ Значение линии по значениям РЕЗУЛЬТИРУЮЩИХ сопротивлений на верхних
  и нижних транзисторах. }
Const
  IValues : array[0..3,0..3] of char = (
    ('P', '1', '1', 'Q'), { 00, 01, 02 }
    ('0', 'U', '1', 'Q'), { 10, 11, 12 }
    ('0', '0', 'Z', 'Q'), { 20, 21, 22 }
    ('Q', 'Q', 'Q', 'Q')
  );

{                                 Reading
  mtIn  = 0;              0,1
  mtOut = 1;   Допустимы  0,1     -
  mtBi  = 2;   Допустимы  0,1,Z   +
  mtZ   = 3;   Допустимы  0,1,Z   -
-  mtOC  = 4;   Допустимы  0,1     +
  mtOE  = 5;   Допустимы  0,1     + }

Type
{  Выставлять на линию можно - 0,1,Z       }
{  Получить с линии          - 0,1,Z,P,U   }
  TLineState = record
    UOT,                   { Число открытых транзисторов (верхних) }
    UR,                    { Число сопротивлений (верхних)         }
    UCT,                   { Число закрытых транзисторов (верхних) }
    LOT,LR,LCT : integer;  { Аналогично - для нижних транзисторов. }
  end;

const
  v0: array[0..3] of TLineState = (
    (UOT:  0; UR:  0; UCT:  1; LOT:  1; LR:  0; LCT:  0), // Normal
    (UOT:  0; UR:  0; UCT:  1; LOT:  1; LR:  0; LCT:  0), // Z
    (UOT:  0; UR:  0; UCT:  1; LOT:  0; LR:  1; LCT:  0), // OE
    (UOT:  0; UR:  1; UCT:  0; LOT:  1; LR:  0; LCT:  0)  // OC
  );
  v1: array[0..3] of TLineState = (
    (UOT:  1; UR:  0; UCT:  0; LOT:  0; LR:  0; LCT:  1), // Normal
    (UOT:  1; UR:  0; UCT:  0; LOT:  0; LR:  0; LCT:  1), // Z
    (UOT:  1; UR:  0; UCT:  0; LOT:  0; LR:  1; LCT:  0), // OE
    (UOT:  0; UR:  1; UCT:  0; LOT:  0; LR:  0; LCT:  1)  // OC
  );
  vz: array[0..3] of TLineState = (
    (UOT:  0; UR:  0; UCT:  0; LOT:  0; LR:  0; LCT:  0), // Normal
    (UOT:  0; UR:  0; UCT:  1; LOT:  0; LR:  0; LCT:  1), // Z
    (UOT:  0; UR:  0; UCT:  0; LOT:  0; LR:  0; LCT:  0), // OE
    (UOT:  0; UR:  0; UCT:  0; LOT:  0; LR:  0; LCT:  0)  // OC
  );

procedure IncLS(var a,Dest: TLineState);
{procedure NegLS(var ls: TLineState);
procedure DecLS(var a,Dest: TLineState);
procedure AddLS(var a,b,Dest: TLineState);
procedure SubLS(var a,b,Dest: TLineState);}

type
  PLineStates = ^TLineStates;
  TLineStates = array[0..(high(integer) div SizeOf(TLineState))-1] of TLineState;
  TLinesGroup = class;
  TLinesManager = class;
  TLine = class;
  TOnChangeR = procedure(OutType : TOutType; FromValue, ToValue : char) of object;

  TBaseLine = class(TSharedModel)
    iter_Key : int64; // для организации вызовов не более 1 раза за сеанс работы
    procedure ApplyStateMatrix(ASrc: TLine; var AMatrix: TLineState); virtual; abstract;
  end;

  POutSrc = ^TOutSrc;
  TOutSrc = packed record
    Contact : pointer; //TContactModel
    Line    : integer;
    Next    : POutSrc;
  end;

  TLine = class(TBaseLine)
    private
      Value            : char;
      Valid            : boolean; // if valid then Value=GetState, else need calculate with GetState!
      UpdateActivated  : boolean;
      Signal           : pointer; // TExtSignal from VHDL.pas
      ActivateChange   : char;
      fTraced          : boolean;
      fOptimizedLinked : boolean;
      fOptimizedDirect : boolean;
      FIndex           : integer; // Индекс линии в списке линий схемы
      FLinks           : TList;   // TLine -  Линии, с которыми спаяна !!!
//====================== from TLine begin ====================
//====================== from TLine end ====================
      function  GetState:char; 

    public
      Direct         : boolean; // выполняет прямую рассылку значений!
      OutSourcesCount: integer; // количество подкл. источников в OutSources
      OutSources     : POutSrc;
      fHistory       : TLineDataSource;
      Contacts       : TList; // список TContactModel к которым приклеена линия, потом nil!!!
      Models         : TList; // TDLLLinker, которые надо активизировать при изменении сост. линии
      DirectValues   : TList; // PChar for direct send!!!
      Grouped        : boolean; // уже добавлена в группу ?
      FState         : TLineState;
//====================== from TLine begin ====================
      TMP            : byte;
      ChangeR        : TOnChangeR;  //(OutType : TOutType; FromValue, ToValue : char);

      procedure ChangeR_calc            (OutType : TOutType; FromValue, ToValue : char);
      procedure ChangeR_direct_traced   (OutType : TOutType; FromValue, ToValue : char);
      procedure ChangeR_direct_nottraced(OutType : TOutType; FromValue, ToValue : char);
      procedure ChangeR_direct_VHDL     (OutType : TOutType; FromValue, ToValue : char);
  //====================== from TLine end ====================
      property  LineState: TLineState read FState;
      property  Index: integer read FIndex write FIndex;
      property  State: char read GetState; { 0,1,Z,P,U }
      procedure ApplyStateMatrix(ASrc: TLine; var AMatrix: TLineState); override;
{ Спаять с NewLink (взаимно!) }
      procedure Link(NewLink : TLine);
      procedure UnLink(aLink : TLine);
{ Контакт сначала убирает свое старое состояние (ResetR), а затем
  устанавливает новое (SetR). True - если изменилось состояние линии
  OutType: mtIn, mtOut, mrBi, mtZ, mtOE, mtOC
  Value: 0,1,Z                                                     }
      procedure RemoveState(var s: TLineState);
      procedure TakeState(var s: TLineState);
{ Указывает список, куда нужно занести себя и запомнить свой индекс }
      constructor Create(AList : TList);
      destructor  Destroy; override;
      function    StateToStr(Up: boolean):string;
      procedure   Optimization; // обьединение спаянных линий в одну
      procedure   DirectOptimization; // где можно - настроиться на прямые пересылки
      procedure   SetVHDLsignal(aSignal: pointer); // связать с сигналом VHDL
{$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
{$ENDIF}
      procedure   ActivateModels;
    published
      procedure   DoActivateModels;
      procedure   DoChangeLine;
  end;

// Используется для отслеживания переходов значений Int,<=>Ext
// и содержит РАЗДЕЛЬНЫЕ истории значений для внешней и внутренней частей линии
// Для передачи сигналов между спаянными линиями прозрачен (т.е. линии в кач.
// источника сигнала будут видеть друг друга, а не посредника TLineSeparator).
  TLineSeparator = class(TBaseLine)
    private
      IntLine, ExtLine   : TLine;
      IntState, ExtState : TLineState;
      IntV, ExtV         : char;
      IntDS, ExtDS       : TLineDataSource;
    public
      procedure   ApplyStateMatrix(ASrc: TLine; var AMatrix: TLineState); override;
      constructor Create(aIntLine, aExtLine : TLine);
      destructor  Destroy; override;
    published
      procedure   DoChangeExt;
      procedure   DoChangeInt;
  end;

  TLinesManager=class(TPublic)
    private
      function  GetLine(N : integer):TLine;
      function  GetCount:integer;

    public
      FLines : TList;
{$IFDEF Debug}
      OwnerName : string;
{$ENDIF}
      property  Lines[i : integer]: TLine read GetLine; default;
      property  Count: integer read GetCount;
      function  Add(L : TLine):integer;
{ Последовательно спаять все линии }
      procedure   Link(ALinesManager : TLinesManager);
{ Копирует физические линии TLine из TContact.PreModeling в Lines }
      constructor TakeFromContact(C : TContactPreModeling);
      constructor Create;
      destructor  Destroy; override;
{$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
{$ENDIF}
  end;

  TLinesGroup = class(TPublic)
  private
    fDirectOptimized : boolean;
    fDim             : integer;
    procedure SetDim(n: integer);
  public
    OnChange: procedure of object;
    Direct    : boolean; // can use direct sending ?
    Models    : TList; // TDLLLinker for direct calls
    Active    : boolean;
    StrLastValue : string;
    LastValue    : PChar;
    StrValue     : string;
    Value        : PChar;
    fContacts  : TList; // TContactModel
    Lines     : TList; // TLine
    function GetContacts:TList;
    property Contacts:TList read GetContacts write fContacts;
    property Dim: integer read fDim write SetDim;
    constructor Create;
    destructor  Destroy; override;
    procedure   OnChange_calc;
    procedure   OnChange_direct;
    procedure   DirectOptimization;
  published
    procedure   DoOnChange;
  end;

  // сортирует список TLine по приемникам
  function  LineListCompare(a,b: pointer):integer;
  procedure SortLineList(l: TList);
  function  GetStateFor(var aState : TLineState):char; stdcall; 

implementation

uses
  ModelingSession, ContactModel, CorpusModel, VHDL;

function LineListCompare(a,b: pointer):integer;
begin
  result := ListCompare(TLine(a).Contacts, TLine(b).Contacts);
end;

procedure SortLineList(l: TList);
begin
  l.Sort(LineListCompare);
end;

// ================================ TLinesManager ===========================

function TLinesGroup.GetContacts:TList;
begin
  result := fContacts;
end;

procedure TLinesGroup.SetDim(n: integer);
begin
  fDim := n;
  StrLastValue := RepChar('X', dim);
  LastValue    := PChar(strLastValue);
  SetLength(StrValue, dim);
  Value        := PChar(StrValue);
end;

constructor TLinesGroup.Create;
begin
  inherited create;
  Lines      := TList.Create;
  Contacts   := TList.Create;
  OnChange   := OnChange_calc;
end;

destructor  TLinesGroup.Destroy;
begin
  Lines.Free;
  Contacts.Free;
  Models.free;
  inherited destroy;
end;

procedure   TLinesGroup.DoOnChange;
var
  i: integer;
  p: PPointerList;
begin
  Active := false;
  p      := Lines.List;
  for i:=0 to dim-1 do
    Value[i] := TLine(p[i]).State;
  if StrComp(Value,LastValue)=0 then exit else Move(Value^, LastValue^, dim);

  // activate contact methods
  p := Contacts.List;
  for i:=0 to Contacts.Count-1 do
    TContactModel(p[i]).OnChange;
end;

procedure   TLinesGroup.OnChange_calc;
begin
  if Active then exit else Active := true;
  Session.ModelManager.AddSub(DoOnChange, lvSetLine);
end;

procedure   TLinesGroup.OnChange_direct;
var
  i : integer;
  p : PPointerList;
begin
  p      := Lines.List;
  for i:=0 to dim-1 do
    Value[i] := TLine(p[i]).State;
  if StrComp(Value,LastValue)=0 then exit else Move(Value^, LastValue^, dim);

  p := models.list; { TODO : Иногда туда попадает TSchemeModel!!! }
  for i:=0 to models.count-1 do
    TCorpusModel(p[i]).Exec;
end;

procedure   TLinesGroup.DirectOptimization;
var
  i: integer;
  c: TContactModel;
begin
  if fDirectOptimized then exit else fDirectOptimized := true;
  for i:=0 to Lines.Count-1 do
    if not TLine(Lines.list[i]).Direct then exit;
  Direct   := true;
  OnChange := OnChange_direct;
  Models   := TList.create;
  for i := 0 to Contacts.count-1 do
    begin
      c := TContactModel(contacts.list[i]);
      if c.CanRead and (c.Master is TCorpusModel) then // схемы не стартовать никогда!
        if TCorpusModel(c.Master).Writer then
          Models.add(c.Master);
    end;
end;

// ================================ End ===========================
procedure NegLS(var ls: TLineState);
begin
  with ls do
    begin
      UOT:=-UOT;
      UR:=-UR;
      UCT:=-UCT;
      LOT:=-LOT;
      LR:=-LR;
      LCT:=-LCT;
    end;
end;

procedure AddLS(var a,b,Dest: TLineState);
begin
  with Dest do
    begin
      UOT:=a.UOT+b.UOT;
      UR :=a.UR +b.UR;
      UCT:=a.UCT+b.UCT;
      LOT:=a.LOT+b.LOT;
      LR :=a.LR +b.LR;
      LCT:=a.LCT+b.LCT;
    end;
end;

procedure IncLS(var a,Dest: TLineState);
begin
  with Dest do
    begin
      Inc(UOT,a.UOT);
      Inc(UR ,a.UR);
      Inc(UCT,a.UCT);
      Inc(LOT,a.LOT);
      Inc(LR ,a.LR);
      Inc(LCT,a.LCT);
    end;
end;

procedure SubLS(var a,b,Dest: TLineState);
begin
  with Dest do
    begin
      UOT:=a.UOT-b.UOT;
      UR :=a.UR -b.UR;
      UCT:=a.UCT-b.UCT;
      LOT:=a.LOT-b.LOT;
      LR :=a.LR -b.LR;
      LCT:=a.LCT-b.LCT;
    end;
end;

procedure DecLS(var a,Dest: TLineState);
begin
  with Dest do
    begin
      Dec(UOT,a.UOT);
      Dec(UR ,a.UR);
      Dec(UCT,a.UCT);
      Dec(LOT,a.LOT);
      Dec(LR ,a.LR);
      Dec(LCT,a.LCT);
    end;
end;

{======================= TLine ====================================}

{$IFDEF Debug}
procedure   TLine.AboutMyself(D : TStrings);
var
  i : integer;
begin
  inherited AboutMyself(D);
  D.add('');
  D.Add('State: '+State);
  D.Add('Direct optimized: ' + BoolToStr(Direct));
  with FState do
    begin
      D.Add(StateToStr(True));
      D.Add(StateToStr(False));
    end;
  D.Add('Спаяна с линиями ('+IntToStr(FLinks.Count)+') :');
  for i:=0 to FLinks.Count-1 do
    D.Add(IntToStr(i)+': '+TLine(FLinks[i]).VClassName);
end;
{$ENDIF}

function TLine.StateToStr(Up: boolean):string;
begin
  with FState do
    if Up then
      Result:='UOT='+ios(uot)+' UR='+ios(UR)+' UCT='+ios(UCT)
    else
      Result:='LOT='+ios(lot)+' LR='+ios(LR)+' LCT='+ios(LCT);
end;

procedure TLine.UnLink(aLink : TLine);
var n: integer;
begin
  n:=FLinks.IndexOf(aLink);
  if n>=0 then FLinks.Delete(n);
  n:=aLink.FLinks.IndexOf(Self);
  if n>=0 then aLink.FLinks.Delete(n);
end;

procedure TLine.Link(NewLink : TLine);
begin
  fLinks.Add(NewLink);
  NewLink.fLinks.Add(Self);
end;

constructor TLine.Create(AList : TList);
begin
  inherited Create;
  fTraced     := Options.SaveTrace;
  FLinks      := TList.Create;
  Contacts    := TList.Create;
  ChangeR     := ChangeR_calc;
  fHistory    := TLineDataSource.Create;
  fHistory.Attach{$IFDEF DInfo}(Self){$ENDIF};
  if Assigned(AList) then Index:=AList.Add(Self) else Index:=-1;
end;

destructor  TLine.Destroy;
begin
  FLinks.Free;
  Contacts.Free;
  fHistory.Detach{$IFDEF DInfo}(Self){$ENDIF};
  inherited Destroy;
end;

//    UOT,UR,UCT : integer;  { Аналогично - для нижних транзисторов. }
//    LOT,LR,LCT : integer;  { Аналогично - для нижних транзисторов. }
//    scasd // A := UOT
//    jnz @11
//    inc bl
//
//    scasd // A := UOT
//    setz bl
//    shl bh,1
//    add bh,bl
//
function  GetStateFor(var aState : TLineState):char; stdcall; assembler;
Asm
    pushad
    push esi
    push edi
    xor eax,eax // a := 0   for TEST
    mov EDI, aState
    xor ebx,ebx // b := 0   for RESULT (bl=U, bh=L)
    mov ecx,EDI
    scasd // A := UOT
    jnz @11
    inc bl
    scasd // A := UR
    jnz @11
    inc bl
    scasd // A := UCT
    jnz @1
    mov Result, 'U'
    jmp @end

@11:
    mov EDI,ECX
    add EDI,12

@1:
    scasd // A := LOT
    jnz @2
    inc bh
    scasd // A := LR
    jnz @2
    inc bh
    scasd // A := LCT
    jnz @2
    mov Result, 'U'
    jmp @end

@2: // Result := IValues[U,L] -> [BL,BH]
    lea ESI, IValues
    shl BL,1
    shl BL,1
    add bl,bh
    xor bh,bh
    mov al,[ESI+EBX]
    mov Result,al
@end:
    pop edi
    pop esi
    popad
end;

function  TLine.GetState:char;
begin
  if not Valid then Value := GetStateFor(fState);
  Result := Value;
  Valid  := true;
end;

{function  TLine.GetState:char;
var
  L,U : integer; // Сопротивление групп верхних и нижних транзисторов
begin
  with FState do
    begin
      if UOT>0 then U:=0 else
        if UR>0 then U:=1 else
          if UCT>0 then U:=2 else
            begin
              GetState:='U';
              exit;
            end;
      if LOT>0 then L:=0 else
        if LR>0 then L:=1 else
          if LCT>0 then L:=2 else
            begin
              GetState:='U';
              exit;
            end;
    end;
  GetState:=IValues[U,L];
end;}

const ChangeState_iterkey : int64 = 0;

procedure TLine.ApplyStateMatrix(ASrc: TLine; var AMatrix: TLineState);
var i : integer;
begin
  if iter_Key = ChangeState_iterkey then exit else iter_Key := ChangeState_iterkey;

  //========================================
  if fTraced and not boolean(ActivateChange) {=#0} then // если еще не было инициировано изменение
    begin
      ActivateChange := state;
      TakeState(AMatrix);
      if ActivateChange=State then ActivateChange:=#0 else
        Session.ModelManager.AddSub(DoChangeLine, lvDefineIn);
    end
  else TakeState(AMatrix);

  //========================================
  for i:=0 to FLinks.Count-1 do
    TBaseLine(fLinks.list[i]).ApplyStateMatrix(Self, AMatrix);
end;

procedure TLine.TakeState(var s: TLineState);
begin
  Valid := false;
  IncLS(S, FState);
end;

procedure TLine.RemoveState(var s: TLineState);
begin
  DecLS(S, FState);
end;

{======================= TLinesManager ===============================}

function  TLinesManager.GetLine(N : integer):TLine;
begin
  GetLine:=FLines[n];
end;

function  TLinesManager.GetCount:integer;
begin
  GetCount:=FLines.Count;
end;

type
  TAList = class(TList)
    constructor create;
    destructor Destroy; override;
  end;

constructor TAList.create;
begin
  inherited create;
end;

destructor TAList.Destroy;
begin
  inherited;
end;

constructor TLinesManager.Create;
begin
  inherited Create;
  FLines:=TAList.Create;
end;

destructor  TLinesManager.Destroy;
begin
  FLines.Free; //FreePublicList(FLines);
  inherited Destroy;
end;

function TLinesManager.Add(L : TLine):integer;
begin
//  L.Attach;
  Result:=FLines.Add(L);
end;

constructor TLinesManager.TakeFromContact(C : TContactPreModeling);
var
  i : integer;
  l : TLinePreModeling;
begin
  Create;
  { В обратном порядке, так как Слава их анализирует не в том порядке }
  for i:=C.Count-1 downto 0 do
    begin
      l:=c[i];
      FLines.Add(l.Line);
    end;
end;

procedure   TLinesManager.Link(ALinesManager : TLinesManager);
var i: integer;
begin
  for i:=0 to fLines.Count-1 do
    TLine(fLines[i]).Link(aLinesManager.fLines[i]);
end;

{$IFDEF Debug}
procedure   TLinesManager.AboutMyself(D : TStrings);
var
  i : integer;
begin
  inherited AboutMyself(D);
  D.Add('');
  D.Add('Owner: '+OwnerName);
  D.Add('Lines ('+IntToStr(Count)+') :');
  for i:=0 to Count-1 do
    D.Add(IntToStr(i)+': '+Lines[i].VClassName);
end;
{$ENDIF}

procedure TLine.ChangeR_calc(OutType : TOutType; FromValue, ToValue : char);
// IntTypes.pas :  TOutType = (otNormal, otZ, otOE, otOC);
var
  s : TLineState;
begin
  if FromValue = ToValue then exit;
  Case ToValue of
    '0': s:=v0[Ord(OutType)];
    '1': s:=v1[Ord(OutType)];
    'Z': s:=vz[Ord(OutType)];
    else FillChar(s, SizeOf(s), #0);
  end;
  Case FromValue of
    '0': DecLS(v0[Ord(OutType)], s);
    '1': DecLS(v1[Ord(OutType)], s);
    'Z': DecLS(vz[Ord(OutType)], s);
  end;
  inc(ChangeState_iterkey);
  ApplyStateMatrix(Self, s);
end;

procedure TLine.ChangeR_direct_traced(OutType : TOutType; FromValue, ToValue : char);
begin
  if (FromValue = ToValue) then exit else Value := toValue;
  fHistory.AddValue(ToValue, Session.ModelManager.Time);
  FillPCharList(DirectValues.list, DirectValues.count, ToValue);
end;

procedure TLine.ChangeR_direct_nottraced(OutType : TOutType; FromValue, ToValue : char);
begin
  if (FromValue = ToValue) then exit else Value := toValue;
  FillPCharList(DirectValues.list, DirectValues.count, ToValue);
end;

procedure TLine.ChangeR_direct_VHDL(OutType : TOutType; FromValue, ToValue : char);
begin
  if (FromValue = ToValue) then exit else Value := toValue;
  if fTraced then fHistory.AddValue(ToValue, Session.ModelManager.Time);
  FillPCharList(DirectValues.list, DirectValues.count, ToValue);
  TExtSignal(signal).Changed(toValue);
end;

procedure TLine.DoChangeLine;
var C: char;
begin
  // если после нескольких изменений ИТОГОВОЕ состояние совпало с НАЧАЛЬНЫМ - не надо ничего делать
  C := State;
  if ActivateChange <> C then
    begin
      fHistory.AddValue(C, Session.ModelManager.Time);
      if assigned(Signal) then TExtSignal(signal).Changed(C);
    end;
  ActivateChange := #0;
end;

procedure TLine.Optimization;
var
  {Users,} i,j,n : integer;
  q   : PPointerList;
  m,mm : TLine;
begin
  if fOptimizedLinked then exit else fOptimizedLinked := true;
  i := 0;
//  Users := Contacts.Count;
  while i<=fLinks.Count-1 do // цикл по спаянным линиям
    begin
      m := fLinks.list[i];

      // забираем спаянные к себе
      for j:=0 to m.fLinks.Count-1 do
        begin
          mm := TLine(m.fLinks.List[j]);
          if mm=Self then continue;
          fLinks.Add(mm);
          mm.fLinks.List[mm.fLinks.IndexOf(m)] := Self;
          //Attach;
        end;

      // заменяем в контактах указатель на линию!
      q := m.Contacts.list;
      for j:=0 to m.Contacts.Count-1 do // цикл по TContactModel в которые входит линия
        begin
          Contacts.Add(q[j]);
          n := TContactModel(q[j]).Lines.fLines.IndexOf(m);
          if n>=0 then
            TContactModel(q[j]).Lines.fLines.List[n] := Self;
        end;

//      m.free;

      inc(i);
    end;
  // могли появиться одинаковые источники - надо убрать дупликаты!
  Contacts.Sort(cmp_ptr);
  DeleteDuplicates(Contacts);
//  if users<Contacts.Count then AttachN(Contacts.Count-users);
  fLinks.clear;
end;

procedure   TLine.DirectOptimization; // где можно - настроиться на прямые пересылки
var
  i : integer;
  f : boolean;
begin
  if fOptimizedDirect then exit else fOptimizedDirect := true;
  // проверим, вдруг только один писатель
  f := false;
  for i:=0 to Contacts.Count-1 do
    with TContactModel(Contacts.list[i]) do
      if Writer {CanWrite and ((master is TDLLLinker)} then      // WAS AS: if CanWrite then
        if f then exit else f := true;
  // если и впроавду приклеена только к одному писателю, то настраиваем прямые пересылки
  // collect contacts
  Direct       := true;
  DirectValues := TList.Create; // будет заполнен позже из контактов!
  Valid        := true;
  Value        := 'U';
  if Assigned(signal) then ChangeR := ChangeR_direct_VHDL else
    if ftraced then ChangeR := ChangeR_direct_traced else ChangeR := ChangeR_direct_nottraced;
end;

procedure   TLine.SetVHDLsignal(aSignal: pointer); // связать с сигналом VHDL
begin
  Signal  := aSignal;
end;

procedure   TLine.ActivateModels; // связать с сигналом VHDL
begin
  if UpdateActivated then exit else UpdateActivated := true;
  Session.ModelManager.Add(DoActivateModels, 0, lvUpdateLine);
end;

procedure   TLine.DoActivateModels; // связать с сигналом VHDL
var i: integer;
begin
  UpdateActivated := false;
  for i:=0 to Models.Count-1 do
    TDLLLinker(Models.list[i]).Exec;
end;

// Используется для отслеживания переходов значений Int,<=>Ext
// и содержит РАЗДЕЛЬНЫЕ истории значений для внешней и внутренней частей линии
//TLineSeparator = class(TBaseLine)
//IntLine, ExtLine   : TLine;
//IntState, ExtState : TLineState;
//IntV, ExtV         : char;
//IntDS, ExtDS       : TLineDataSource;
procedure   TLineSeparator.ApplyStateMatrix(ASrc: TLine; var AMatrix: TLineState);
begin
  if iter_Key = ChangeState_iterkey then exit else iter_Key := ChangeState_iterkey;
  if aSrc=IntLine then
    if boolean(IntV) then exit else
      begin
        if boolean(IntV) then IncLS(aMatrix, IntState) else
          begin
            IntV := GetStateFor(IntState);
            IncLS(aMatrix, IntState);
            if IntV = GetStateFor(IntState) then IntV := #0 else
              Session.ModelManager.AddSub(DoChangeInt, lvDefineIn);
          end;
        ExtLine.ApplyStateMatrix(aSrc, aMatrix);
      end
  else
    begin
      if boolean(ExtV) then IncLS(aMatrix, ExtState) else
        begin
          ExtV := GetStateFor(ExtState);
          IncLS(aMatrix, ExtState);
          if ExtV = GetStateFor(ExtState) then ExtV := #0 else
            Session.ModelManager.AddSub(DoChangeExt, lvDefineIn);
        end;
      IntLine.ApplyStateMatrix(aSrc, aMatrix);
    end;
end;

constructor TLineSeparator.Create(aIntLine, aExtLine : TLine);
begin
  inherited Create;
  IntLine := aIntLine;
  ExtLine := aExtLine;
  IntDS   := Touch(TLineDataSource.Create{$IFDEF DInfo},IntDS{$ENDIF});
  ExtDS   := Touch(TLineDataSource.Create{$IFDEF DInfo},ExtDS{$ENDIF});
end;

destructor  TLineSeparator.Destroy;
begin
  IntDS.Detach{$IFDEF DInfo}(Self){$ENDIF};
  ExtDS.Detach{$IFDEF DInfo}(Self){$ENDIF};
  inherited;
end;

procedure TLineSeparator.DoChangeInt;
var C: char;
begin
  C    := GetStateFor(IntState); // если после нескольких изменений ИТОГОВОЕ состояние совпало с НАЧАЛЬНЫМ - не надо ничего делать
  if IntV <> C then IntDS.AddValue(C, Session.ModelManager.Time);
  IntV := #0;
end;

procedure TLineSeparator.DoChangeExt;
var C: char;
begin
  C    := GetStateFor(ExtState); // если после нескольких изменений ИТОГОВОЕ состояние совпало с НАЧАЛЬНЫМ - не надо ничего делать
  if ExtV <> C then ExtDS.AddValue(C, Session.ModelManager.Time);
  ExtV := #0;
end;

end.
