unit DataSources;

interface

Uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Windows, UMemConverter, EnvOptionsForm, IntTypes,
  Classes, SysUtils, GaugeForm, USystem, SystemPlus, UMemorySet, UExtDesigner;

Const
  StandardBufSize : integer = 200000;
  { Указывает через сколько команд записи сохранять всю таблицу }
Const
  IntSubTime : TTime = 0;

Type
// Униыерсальный интерфейс доступа к истории контактов, переменных, групп, памяти...
// При возможности предпочтительно использование последовательного доступа.
  THistoryDirection = (hdPrevious, hdCurrent, hdNext, hdFirst);

  TDataSource = class(TPublic)
    private
  { Предоставляет поиск нужного события по времени двоичным поиском }
      function TimeOf(Index : integer):TTime; virtual; abstract;
      function SubTimeOf(Index : integer):TTime; virtual; abstract;
      function IndexOf(First,Last : integer; Time, SubTime : TTime):integer;
  end;

  TBaseHistory = class(TDataSource, IHistory)
    private
      fDimension : integer;
      fHV        : string;
      function TimeOf(Index : integer):TTime; override;
      function SubTimeOf(Index : integer):TTime; override;

      function  HGetDimension:HResult;  stdcall;
      function  HGetCurrent(var aTime, aSubTime: TTime):pChar; stdcall;
      procedure HGoToTime(aTime, aSubTime: TTime); stdcall;
      function  HGo(aDir: integer):boolean; stdcall;

    public
    property  Dimension: integer read fDimension;
    function  Count: integer; virtual;

// основыные - их ОБЯЗАТЕЛЬНО и достаточно реализовывать в наследниках
    function  GetCurrent(var aTime, aSubTime: TTime):string; overload; virtual; abstract;
    function  GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; overload; virtual; abstract;
    procedure GoToTime(aTime, aSubTime: TTime); overload; virtual; abstract;
    function  Go(aDir: THistoryDirection):boolean; virtual; abstract;
// все остальное можно оставить так, как есть

    function  GetCurrent(var aTime: TTime):string; overload;
    function  GetCurrent:string; overload;
    function  GetChangeTime(aDir: THistoryDirection; var aTime: TTime):boolean; overload;
    procedure GoToTime(aTime: TTime); overload;

    function  GetCurrentValue:string;
    function  GetCurrentTime:TTime;

    // для совместимости ====================================================
    function  ReadAtTime(aTime: TTime):string; // Gototime(aTime), GetCurrentValue

    // TContactDataSource's users support
    // Работают достаточно быстро через последовательный (реализованный здесь) интерфейс,
    // поэтому необходимости перекрывать нет (в т.ч. и TContactDataSource)
    function ChangedInRange(a,b: TTime):boolean; virtual; // менялся в интервале времени ?
    function HasValueInRange(a,b: TTime; v: string):boolean; virtual;// принимал двоичное значение V в диапазоне времени [A-B] ?
    function HasExactValueInRange(a,b: TTime; v: string):boolean; virtual;// то же, но без метасимволов (а потому быстрее)
    function HasSysValueInRange(a,b: TTime; v: string; sys: integer):boolean; virtual;// то же, но значение - метастрока в системе счисления Sys
    function ChangingSpeedInRange(a,b: TTime; csa,csb: TTime; All: boolean):boolean; virtual;// в диап.времени [a,b] скорость изм-я значений в диап. [csa,csb] ?
    function ChangingCount(a,b : TTime) : integer; virtual;// Число изменений в диапазоне времени
    Function FindNextValue(FromTime : TTime; Value : string; Sys : integer) : TTime; virtual;
  end;

{===================== BITS memory source =============================}

  TMemorySourceCommandMode = (mdTable, mdBitsCommand);

  TMemorySourceCommand = class
    private
      FType       : TMemorySourceCommandMode; { fCommand, fTable }
      FTime,
      FSubTime    : TTime;

    public
      property  TType: TMemorySourceCommandMode read FType write FType;
      property  Time: TTime read FTime write FTime;
      property  SubTime: TTime read FSubTime write FSubTime;
      procedure   Apply(Dst: TBitArray); virtual; abstract;
// если команда затрагивает переменную, то строим команду обращения к переменной.
      function    CreateVariableCmd(bitAddrVar, bitSizeVar: integer; Variable: TBitArray):TMemorySourceCommand; virtual; abstract;

      {$IFDEF Debug}
      constructor Create;
      destructor  Destroy;                                                           override;
      {$ENDIF}
  end;

// Этот обьект может создаваться в памяти, распределяемой через TMemorial !
  TMemorySourceCommandWrite = class(TMemorySourceCommand)
    private
      FAddr, FCount: integer;
      FData: PBytes; // указатель на источник битов...
    public             //www.mpegx.com/vplayers.html
      procedure Apply(Dst: TBitArray); override;
      function  CreateVariableCmd(bitAddrVar, bitSizeVar: integer; Variable: TBitArray):TMemorySourceCommand; override;
// обычный конструктор
      constructor    Create(ATime : TTime; aBufAddr,aBitAddr,aBitSize : integer; Var Buf);
// конструкторы распределения в TMemorial.
      class function CreateStrCmd(ATime : TTime; AAddr : integer; AValue : PChar; APack : boolean):TMemorySourceCommandWrite;
      class function CreateBytesCmd(ATime : TTime; AAddr,aSize : integer; Var Buf):TMemorySourceCommandWrite;
      class function CreateBitsCmd(ATime : TTime; aBitAddr,aBitSize : integer; Var Buf):TMemorySourceCommandWrite;
  end;

// А это - обычный обьект (поскольку создается нечасто).
  TMemorySourceCommandTable = class(TMemorySourceCommand)
    private
      FTable      : TBitArray;

    protected
      property Table: TBitArray read FTable write FTable;

    public
      constructor CreateTable(ATime : TTime; ATable : TBitArray; APack : boolean);

      procedure   Apply(Dst: TBitArray); override;
      function    CreateVariableCmd(bitAddrVar, bitSizeVar: integer; Variable: TBitArray):TMemorySourceCommand; override;

      destructor  Destroy; override;
  end;

  EMemoryDataSourceInvalidCommand = class (Exception);

  TMemoryDataSource = class (TDataSource)
    Private
      BitOffset: integer;
      FillType: TMemorySet;
      FMemory : TBitArray; { Память - массив битов                      }
      FTraced : boolean;   { Флаг - при True сохраняется трасса         }
      FPack   : boolean;
      FTrace  : TList;    { Трасса обращений на запись                 }
      FTraceFree : TNList; { Дампы памяти из FTrace для быстрого удаления}
      FWritten,            { Сколько команд на запись поступило         }
      FBufSize  : integer; { Через сколько команд сохранять всю таблицу }
      FCaption  : string;

      FMemoryCache : TBitArray;
      FTimeCache,FSubTimeCache : TTime;

      Function  GetCaption : string;
    protected
      procedure SetPack(APack : boolean);
      function  TimeOf(Index : integer):TTime; override;
      function  SubTimeOf(Index : integer):TTime; override;
      procedure SetTraced(aTraced: boolean);
      property  Trace:TList read FTrace write FTrace;
      property  Memory:TBitArray read FMemory write FMemory;
      property  Written: integer read FWritten write FWritten;

    public
      property Caption : string read GetCaption write FCaption;
      property ROMemory:TBitArray read FMemory;
      property BufSize: integer read FBufSize write FBufSize;
      property Traced: boolean read FTraced write SetTraced;
      property Pack: boolean read FPack write SetPack;
      {                  Размер памяти в битах ; режим }
      constructor Create(ASize : integer; ATraced : boolean;
                         StartTable : TBitArray; APack : boolean; AFillType: TMemorySet);
      destructor  Destroy; override;

  { Modeling mode }
// строчные операции
      procedure LoadFromFile(aFileName: string; aBitOffset: integer);
      function  WriteNow(aBitAddr : integer; Data : Pointer; aBitSize : integer) : HResult;

      procedure Write(Addr : integer; Value : string; Time : TTime);
      procedure WriteN(Addr,Count : integer; Value : PChar; Time : TTime);
      function  Read(Addr,Count : integer):string;
      procedure ReadToPChar(Addr,Count : integer; Dst : PChar);

// байтовые операции
      procedure WriteBytes(Addr,Count : integer; Var Buf; Time : TTime);
      procedure ReadBytes(Addr,Count : integer; Var Buf);

// битовые операции
      procedure ReadBits(BitAddr,SizeInBits : integer; var Dst);
      procedure WriteBits(BitAddr,SizeInBits : integer; var Src);

  { Debug mode }
      function  GetTableWithSub(ATime,ASubTime : TTime):TBitArray;
      function  GetTable(ATime: TTime):TBitArray;

  {$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
  {$ENDIF}
  end;

  PLineDataValue = ^TLineDataValue;
  TLineDataValue = record
    Time  : TTime;
    Value : char;
  end;

  TLineDataSource = class(TDataSource)
  private
    function TimeOf(Index : integer):TTime; override;
    function SubTimeOf(Index : integer):TTime; override;
  public
    Values: TList;
    procedure   AddValue(aValue: char; aTime: TTime);
    constructor Create;
    destructor  Destroy; override;
  end;

  TLineHistory = class(TBaseHistory)
    fIndex : integer;
    fLine  : TLineDataSource;

    constructor Create(aLine: TLineDataSource);
    destructor  destroy; override;

    function  Count: integer; override;

    function  GetCurrent(var aTime, aSubTime: TTime):string; override;
    function  Go(aDir: THistoryDirection):boolean; override;

    function  GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; override;
    procedure GoToTime(aTime, aSubTime: TTime); override;
  end;

  TMemoryVarHistory = class(TBaseHistory)
    private
      fAddr, fSize : integer; // адрес и размер переменной
      fMemory      : TMemoryDataSource;
      fCurrent     : integer; // current position inself (for Users)
      fCurMem      : integer; // current position in fMemory.Trace
    public
    // последовательный доступ
      function  GetCurrent(var aTime, aSubTime: TTime):string; override;
      function  Go(aDir: THistoryDirection):boolean; override;
      procedure GoToTime(aTime, aSubTime: TTime); override;
      function  GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; override;

      constructor Create(aM: TMemoryDataSource; aAddr, aSize: integer);
      destructor  destroy; override;
  end;

  TGroupHistory = class(TBaseHistory)
    private
      FItems          : TList;   // TBaseHistory
      fCurrent        : integer; // current position
      fTime, fSubTime : TTime;   // current Time position
      Valid           : boolean; // value calculated ?
      Value           : string;  // current calculated value
    public
      property  List: TList read fItems; //TMemoryVarHistory, TContactVarHistory

      procedure AddLineHistory        (aL: TLineDataSource);
      procedure AddMemoryHistory      (aM: TMemoryDataSource);
      procedure AddMemoryHistoryVar   (aM: TMemoryDataSource; aAddr, aSize: integer);

      procedure Add(aHistory: TBaseHistory);

      constructor Create;
      destructor  Destroy; override;

    // последовательный доступ
      function  GetCurrent(var aTime, aSubTime: TTime):string; override;
      function  Go(aDir: THistoryDirection):boolean; override;
      procedure GoToTime(aTime, aSubTime: TTime); override;
      function  GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; override;
  end;

  // История выходных значений - для выходных контактов TDLLLinker
  TOutputHistory = class(TBaseHistory)
    private
      fItems    : TList; // POutputValue in Memorial
      fPosition : integer;
      // for binary search
      function TimeOf(Index : integer):TTime; override;
      function SubTimeOf(Index : integer):TTime; override;

    public
      // for analyse
      function  GetCurrent(var aTime, aSubTime: TTime):string; override;
      function  GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; override;
      procedure GoToTime(aTime, aSubTime: TTime); override;
      function  Go(aDir: THistoryDirection):boolean; override;

      // for users
      function    GetLineValue(aLine : integer; var aTime, aSubTime : TTime):char;
      // for modeling system
      constructor Create(aDim: integer);
      constructor CreateEmpty;
      destructor  Destroy; override;
      procedure   Add(Value: string);
      procedure   AddTest(Value: string; aTime: TTime);
  end;

  TEmptyHistory = class(TOutputhistory) end;

(*  // Выбирает из истории указанные линии (маской) и строит из них новую трассу
  TMaskHistory = class(TBaseHistory)
    Line          : integer;        // index in History
    Mask          : PInts;          // Mask for History (length=fDimension)
    History       : TOutputHistory; // History source
    Time, SubTime : TTime;          // Current time
    Value         : string;         // Current value
    Valid         : boolean;
    constructor Create(aHistory: TBaseHistory; aMaskLength : integer);
    destructor  Destroy; override;
    // последовательный доступ
    function    GetCurrent(var aTime, aSubTime: TTime):string; override;
    function    Go(aDir: THistoryDirection):boolean; override;
    procedure   GoToTime(aTime, aSubTime: TTime); override;
    function    GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; override;
  end;*)

  TSingleOutputLineHistory = class(TBaseHistory)
    Line          : integer;        // index in History
    History       : TOutputHistory; // History source
    Position      : integer;        // Current position in History
    Time, SubTime : TTime;          // Current time
    Value         : char;           // Current value
    OutType       : TOutType;
    constructor Create(aHistory: TOutputHistory; aLine: integer; aOutType: TOutType);
    // последовательный доступ
    function    GetCurrent(var aTime, aSubTime: TTime):string; override;
    function    Go(aDir: THistoryDirection):boolean; override;
    procedure   GoToTime(aTime, aSubTime: TTime); override;
    function    GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; override;
  end;

  // История нескольких спаянных линий.
  TMultiplyLineHistory = class(TGroupHistory)
    constructor CreateWithSize(aSize : integer); // можно и старый исп.
    function    GetCurrent(var aTime, aSubTime: TTime):string; override;
    procedure   AddSingleLine(aContact : pointer; aLine: integer);
  end;

const
  EmptyHistory : TEmptyHistory = nil;

implementation

Uses
  umessagewindow, GiveService, LineModel, ContactModel, ModelingSession, UConsts,
  ULanguage, Phrase;

// ===================== TBaseHistory ================================
(*
 //      Универсальный алгоритм, но через последовательный доступ и потому медленный.

procedure TBaseHistory.GoToTime(aTime, aSubTime: TTime);
var fTime, fSubTime: TTime;
begin
  GetChangeTime(hdCurrent, fTime, fSubTime);
  if (aTime=fTime) and (aSubTime=fSubtime) then exit;
  if (aTime<fTime) or ((aTime=fTime) and (aSubTime<fSubTime)) then
    begin // go back
      repeat
        if not Go(hdPrevious) then re('DataSources.TBaseHistory.GoToTime');
        GetChangeTime(hdCurrent, fTime, fSubTime);
      until (aTime>fTime) or ((aTime=fTime) and (aSubTime>fSubTime));
      exit;
    end;
  // go forward
  repeat
    if not Go(hdNext) then re('DataSources.TBaseHistory.GoToTime');
    GetChangeTime(hdCurrent, fTime, fSubTime);
  until (aTime<fTime) or ((aTime=fTime) and (aSubTime<fSubTime));
end;
*)

//=============================== TLineDataSource =========================
function TLineDataSource.TimeOf(Index : integer):TTime;
begin
  result := PLineDataValue(Values[index]).Time;
end;

function TLineDataSource.SubTimeOf(Index : integer):TTime;
begin
  result := 0;
end;

procedure   TLineDataSource.AddValue(aValue: char; aTime: TTime);
var p: PLineDataValue;
begin
  p := Memorial.GetMemory(SizeOf(TLineDataValue));
  Values.Add(p);
  p.Value := aValue;
  p.Time  := aTime;
end;

constructor TLineDataSource.Create;
begin
  inherited;
  Values := TList.Create;
  AddValue('U', 0);
  Memorial.Attach{$IFDEF DInfo}(Self){$ENDIF};
end;

destructor  TLineDataSource.Destroy;
begin
  Values.Free;
  inherited;
  Memorial.Detach{$IFDEF DInfo}(Self){$ENDIF};
end;

// ================================ TLineHistory ==============================
//fIndex : integer;
//fLine  : TLineDataSource;
constructor TLineHistory.Create(aLine: TLineDataSource);
begin
  inherited create;
  fIndex := -1;
  fLine  := aLine;
  aLine.Attach{$IFDEF DInfo}(Self){$ENDIF};
  fDimension := 1;
end;

destructor  TLineHistory.destroy;
begin
  fLine.Detach{$IFDEF DInfo}(Self){$ENDIF};
  fLine := nil;
  inherited;
end;

function  TLineHistory.Count: integer;
begin
  result := fLine.Values.Count;
end;

function  TLineHistory.GetCurrent(var aTime, aSubTime: TTime):string;
begin
  with PLineDataValue(fLine.Values.List[fIndex])^ do
    begin
      aTime    := time;
      Result   := value;
      aSubTime := 0;
    end;
end;

//  THistoryDirection = (hdPrevious, hdCurrent, hdNext, hdFirst);
function  TLineHistory.Go(aDir: THistoryDirection):boolean;
begin
  result := true;
  case aDir of
    hdPrevious : if fIndex>0 then dec(fIndex) else result := false;
    hdCurrent  : result  := fIndex>=0;
    hdNext     : if fIndex<fLine.Values.Count-1 then inc(fIndex) else result := false;
    hdFirst    : if fLine.Values.Count>0 then fIndex := 0 else result := false;
  end;
end;

function  TLineHistory.GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean;
begin
  result := true;
  case aDir of
    hdPrevious : if fIndex>0 then aTime := PLineDataValue(fLine.Values.List[fIndex-1]).Time else result := false;
    hdCurrent  : if fIndex>=0 then aTime := PLineDataValue(fLine.Values.List[fIndex]).Time else result := false;
    hdNext     : if fIndex<fLine.Values.Count-1 then aTime := PLineDataValue(fLine.Values.List[fIndex+1]).Time else result := false;
    hdFirst    : if fLine.Values.Count>0 then aTime :=PLineDataValue(fLine.Values.List[0]).Time else result := false;
  end;
  if result then aSubTime := 0;
end;

procedure TLineHistory.GoToTime(aTime, aSubTime: TTime);
begin
  fIndex := fLine.IndexOf(0, fLine.Values.Count-1, aTime, aSubTime);
  if fIndex<0 then RE('DataSource.TLineHistory.GoToTime');
end;

//============================================

function  TBaseHistory.HGetDimension:HResult;
begin
  result := Dimension;
end;

function  TBaseHistory.HGetCurrent(var aTime, aSubTime: TTime):pChar;
begin
  fHV    := GetCurrent(aTime, aSubTime);
  result := pChar(fHV);
end;

procedure TBaseHistory.HGoToTime(aTime, aSubTime: TTime);
begin
  GotoTime(aTime, aSubTime);
end;

function  TBaseHistory.HGo(aDir: integer):boolean;
begin
  Result:=Go(THistoryDirection(aDir));
end;

function  TBaseHistory.TimeOf(Index : integer):TTime;
begin
  result := 0;
  RE('Abstract method called');
end;

function TBaseHistory.SubTimeOf(Index : integer):TTime;
begin
  result := 0;
  RE('Abstract method called');
end;

Function TBaseHistory.FindNextValue(FromTime : TTime; Value : string; Sys : integer) : TTime;

  function EQ(s: string):boolean;
  begin
    if Sys>1 then S:=SystemExchangeSilence(S,2,Sys);
    Result :=EqualValueStr(Value,S);
  end;

begin
  result := -1;
  Gototime(fromTime,0);
  if GetCurrentTime<=FromTime then
    if not Go(hdNext) then exit;
  while not EQ(GetCurrentValue) do
    if not Go(hdNext) then exit;
  result := GetCurrentTime;
end;

function  TBaseHistory.ReadAtTime(aTime: TTime):string;
var n: TTime;
begin
  if not Assigned(self) then result := '' else
    begin
      GoToTime(aTime,0);
      result := GetCurrent(n,n);
    end;  
end;

//=========================================================================

function  TBaseHistory.GetCurrent:string;
var aTime, aSub: TTime;
begin
  result := getCurrent(aTime, aSub);
end;

function  TBaseHistory.GetCurrent(var aTime: TTime):string;
var aSub: TTime;
begin
  result := GetCurrent(aTime, aSub);
end;

function  TBaseHistory.GetCurrentValue:string;
var a,b: TTime;
begin
  result := GetCurrent(a,b);
end;

procedure TBaseHistory.GoToTime(aTime: TTime);
begin
  try
    GoToTime(aTime, 0);
  except { TODO : for Debug only! }
    GoToTime(aTime, 0);
  end;
end;

function  TBaseHistory.GetChangeTime(aDir: THistoryDirection; var aTime: TTime):boolean;
var aSub: TTime;
begin
  result := GetChangeTime(aDir, aTime, aSub);
end;

function  TBaseHistory.GetCurrentTime:TTime;
var a: TTime;
begin
  GetCurrent(result, a);
end;

function  TBaseHistory.Count: integer;
var
  t, st: TTime;
begin
  GetChangeTime(hdCurrent, t, st);
  Result := 0;
  if Go(hdFirst) then
    repeat
      inc(Result)
    until not Go(hdNext);
  GoToTime(t,st);
end;

//===================== from TContactDataSource imported

function TBaseHistory.ChangedInRange(a,b: TTime):boolean;  // менялся в интервале времени ?
var
  cTime, cSub: TTime;
begin
  GotoTime(a,0);
  GetCurrent(cTime,cSub);
  result := a=cTime;
  if result then exit;

  result := GetChangeTime(hdNext, cTime, cSub);
  if not result then exit;

  result := cTime<=b;
end;

function TBaseHistory.HasValueInRange(a,b: TTime; v: string):boolean; // принимал двоичное значение V в диапазоне времени [A-B] ?
begin
  GotoTime(a,0);
  result := true;
  repeat
    if EqualStr(v, UpperCase(GetCurrentValue)) then exit;
    if not Go(hdNext) then break;
  until GetCurrentTime>b;
  result := false;
end;

function TBaseHistory.HasExactValueInRange(a,b: TTime; v: string):boolean; // то же, но без метасимволов (а потому быстрее)
begin
  GotoTime(a,0);
  result := true;
  repeat
    if v=GetCurrentValue then exit;
    if not Go(hdNext) then break;
  until GetCurrentTime>b;
  result := false;
end;

function TBaseHistory.HasSysValueInRange(a,b: TTime; v: string; sys: integer):boolean; // то же, но значение - метастрока в системе счисления Sys
var
  s           : string;
begin
  GotoTime(a,0);
  result := true;
  repeat
    s:=GetCurrentValue;
    if IsBinStr(s) then
      if EqualStr(v, SystemExchange(s, 2, Sys)) then exit;
    if not Go(hdNext) then break;
  until GetCurrentTime>b;
  result := false;
end;

function TBaseHistory.ChangingSpeedInRange(a,b: TTime; csa,csb: TTime; All: boolean):boolean; // в диап.времени [a,b] скорость изм-я значений в диап. [csa,csb] ?
var c: TTime;
begin
  GotoTime(a,0);
  result := true;
  repeat
    if not Go(hdNext) then if all then exit else break;
    c := GetCurrentTime;
    if c>b then if all then exit else break;
    if all then // В это случае - хоть одно изменение вне диапазона - return FALSE!
      if ((c-a)<csa) or ((c-a)>csb) then break else a := c
    else        // D 'njv ckexft - хоть одно изменение в диапазоне - return TRUE!
      if ((c-a)>=csa) and ((c-a)<=csb) then exit else a := c;
  until GetCurrentTime>b;
  result := false;
end;

function TBaseHistory.ChangingCount(a,b : TTime) : integer; // Число изменений в диапазоне времени
begin
  GotoTime(a,0);
  result := 0;
  while Go(hdNext) do
    if GetCurrentTime<=b then inc(result) else break;
end;

// ===================== TMemoryVarHistory ================================

{function  TMemoryVarHistory.Count: integer;
var i: integer;
begin
  Result := 0;
  for i:=0 to fMemory.FTrace.Count-1 do
    if TMemorySourceCommand(fMemory.fTrace.List[i]).tType<>mdTable then inc(Result);
end;}

function  TMemoryVarHistory.GetCurrent(var aTime, aSubTime: TTime):string;
var wc: TMemorySourceCommandWrite;
begin
  wc := TMemorySourceCommandWrite(fMemory.fTrace[fCurMem]);
  aTime    := wc.Time;
  aSubTime := wc.SubTime;
  SetLength(Result,fSize);
  TBitArray.BitToStr(wc.fData^, PChar(Result), fAddr, fSize);
end;

function  TMemoryVarHistory.Go(aDir: THistoryDirection):boolean;
var
  n, maxN : integer;
begin
  Result := true;
  case aDir of
    hdFirst    : fCurMem := 0;

    hdNext     :
      begin
        n := fCurMem+1;
        maxN := fMemory.fTrace.Count-1;
        while n<=maxN do
          if TMemorySourceCommand(fMemory.fTrace.List[n]).tType<>mdTable then break else inc(n);
        Result := n<=maxN;
        if not Result then exit;
        if fCurrent>=0 then inc(fCurrent);
        fCurMem  := n;
      end;

    hdPrevious :
      begin
        n := fCurMem-1;
        while n>=0 do
          if TMemorySourceCommand(fMemory.fTrace.List[n]).tType<>mdTable then break else dec(n);
        Result := n>=0;
        if not Result then exit;
        if fCurrent>=0 then dec(fCurrent);
        fCurMEm  := n;
      end;

    else result := false;
  end;
end;

procedure TMemoryVarHistory.GoToTime(aTime, aSubTime: TTime);
var n: integer;
begin
  n := fMemory.IndexOf(0, fMemory.FTrace.Count-1, aTime, aSubTime);
  if n<0 then re('DataSources.TMemoryVarHistory.GoToTime');
  fCurMem := n;
  fCurrent := -1; // lose current position number !!!
  while fCurMem>=0 do
    if TMemorySourceCommand(fMemory.fTrace.List[fCurMEm]).tType = mdTable then dec(fCurMem) else break;
end;

function  TMemoryVarHistory.GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean;
var
  n, maxN : integer;
  wc      : TMemorySourceCommandWrite;
begin
  Result := false;

  case aDir of
    hdNext     :
      begin
        n := fCurMem+1;
        maxN := fMemory.fTrace.Count-1;
        while n<=maxN do
          if TMemorySourceCommand(fMemory.fTrace.List[n]).tType<>mdTable then break else inc(n);
        if n>maxN then exit;
      end;

    hdPrevious :
      begin
        n := fCurMem-1;
        while n>=0 do
          if TMemorySourceCommand(fMemory.fTrace.List[n]).tType<>mdTable then break else dec(n);
        if n<0 then exit;
      end;

    else exit;
  end;

  wc := TMemorySourceCommandWrite(fMemory.Trace.List[n]);
  aTime    := wc.Time;
  aSubTime := wc.SubTime;
end;

constructor TMemoryVarHistory.Create(aM: TMemoryDataSource; aAddr, aSize: integer);
begin
  inherited Create;
  fMemory  := aM;
  fMemory.Attach{$IFDEF DInfo}(Self){$ENDIF};
  fAddr    := aAddr;
  fSize    := aSize;
  fCurrent := -1;
  fCurMem  := -1;
  fDimension := aSize;
end;

destructor  TMemoryVarHistory.destroy;
begin
  fMemory.Detach{$IFDEF DInfo}(Self){$ENDIF};
  inherited;
end;

// ==================================== TGroupHistory =================================

constructor TGroupHistory.Create;
begin
  inherited;
  fItems   := TList.Create;
  fCurrent := -1;
end;

destructor  TGroupHistory.Destroy;
begin
  FreePublicList(fItems{$IFDEF DInfo},Self{$ENDIF}); // fItems[0..Count-1].Detach
  inherited;
end;

procedure TGroupHistory.Add(aHistory: TBaseHistory);
begin
  if aHistory=Self then
    Self:=Self;
  fItems.Add(Touch(aHistory{$IFDEF DInfo},Self{$ENDIF}));
  inc(fDimension, aHistory.fDimension);
end;

procedure TGroupHistory.AddMemoryHistory   (aM: TMemoryDataSource);
begin
  AddMemoryHistoryVar(aM, 0, aM.Memory.Capacity);
end;

procedure TGroupHistory.AddLineHistory(aL: TLineDataSource);
begin
  fItems.Add(Touch(TLineHistory.Create(aL){$IFDEF DInfo},Self{$ENDIF}));
  inc(fDimension);
end;

procedure TGroupHistory.AddMemoryHistoryVar(aM: TMemoryDataSource; aAddr, aSize: integer);
begin
  fItems.Add(TMemoryVarHistory.Create(aM, aAddr, aSize));
  aM.Attach{$IFDEF DInfo}(Self){$ENDIF};
  inc(fDimension, aSize);
end;

// последовательный доступ
function TGroupHistory.GetCurrent(var aTime, aSubTime: TTime):string;
var
  i: integer;
  t,s: TTime;
begin
  if not Valid then
    begin
      GotoTime(fTime, fSubTime);
{      fTime    := 0;
      fSubTime := 0;}
      Value := '';
      for i:=0 to fItems.Count-1 do
        begin
          Value := Value + TBaseHistory(fItems.List[i]).GetCurrent(t,s);
      {    if (t>aTime) or (t=aTime) and (s>aSubTime) then
            begin
              aTime    :=t;
              aSubTime := s;
            end}
        end;
      Valid := true;
    end;
  aTime    := fTime;
  aSubTime := fSubTime;
  Result   := Value;
end;

function TGroupHistory.GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean;
var
  minT,minSub, _minT,_minSub : TTime;
  i,n                        : integer;
begin
  Result := fItems.Count>0;
  if Result then GotoTime(fTime, fSubTime) else exit;

  case aDir of
    hdNext:
      begin
        // find initial MIN next change time
        n := 0;
        while n<=fItems.Count-1 do
          if TBaseHistory(fItems.List[n]).GetChangeTime(hdNext, minT, minSub) then break else inc(n);
        Result := n<=fItems.Count-1; // was >
        if not result then exit;

        // find min time
        for i:=n+1 to fItems.Count-1 do
          if TBaseHistory(fItems.List[i]).GetChangeTime(hdNext, _minT, _minSub) then
            if (_minT<minT) or ((_minT=minT) and (_minSub<minSub)) then
              begin
                minT   := _minT;
                minSub := _minSub;
              end;

        // exit if no next
        Result := (minT>fTime) or ((minT=fTime) and (minSub>fSubTime));
        if not Result then exit;

        aTime    := minT;
        aSubTime := minSub;
      end;

    hdPrevious:
      begin

        // find initial MAX previous change time
        n := 0;
        while n<=fItems.Count-1 do
          if TBaseHistory(fItems.List[n]).GetChangeTime(hdPrevious, minT, minSub) then break else inc(n);
        Result := n<=fItems.Count-1;
        if not result then exit;

        // find MAX time
        for i:=n+1 to fItems.Count-1 do
          if TBaseHistory(fItems.List[i]).GetChangeTime(hdPrevious, _minT, _minSub) then
            if (_minT>minT) or ((_minT=minT) and (_minSub>minSub)) then
              begin
                minT   := _minT;
                minSub := _minSub;
              end;

        aTime    := minT;
        aSubTime := minSub;
      end;

    hdCurrent:
      begin
        Result   := true;
        aTime    := fTime;
        aSubTime := fSubTime;
      end;

    else Result := false;
  end;
end;

function TGroupHistory.Go(aDir: THistoryDirection):boolean;
var
  ct,cs, CurSub,Cur, a,b : TTime;
  f                      : boolean;
  i                      : integer;
begin
  Result := fItems.Count>0;
  if Result then GotoTime(fTime, fSubTime) else begin fCurrent := -1; exit; end;
  case aDir of

    hdNext:
      begin
        // find MIN next change time
        Cur    := maxTime;
        CurSub := maxTime;
        result := false;
        for i:=0 to fItems.count-1 do
          begin
            f      := TBaseHistory(fItems.list[i]).GetChangeTime(aDir, a,b);
            result := result or f;
            if f and ((a<Cur) or (a=Cur) and (b<CurSub)) then
              begin
                Cur    := a;
                CurSub := b;
              end;
          end;
        if not result then begin fCurrent := -1; exit; end;;
        fTime    := Cur;
        fSubTime := CurSub;
        Valid    := false;

        // go next
        for i:=0 to fItems.Count-1 do
          begin
            f := TBaseHistory(fItems.list[i]).GetChangeTime(aDir, a,b);
            if f and (a=Cur) and (b=CurSub) then
              TBaseHistory(fItems.List[i]).Go(aDir);
          end;

        if (fCurrent>=0) then inc(fCurrent);
      end;

    hdPrevious:
      begin
        // find MAX prev change time
        GetCurrent(ct, cs);
        Cur := 0; CurSub := 0;
        result := false;
        for i:=0 to fItems.count-1 do
          begin
            TBaseHistory(fItems.list[i]).GetCurrent(a,b);
            f := (a<>ct) or (b<>cs);
            if not f then f := TBaseHistory(fItems.list[i]).GetChangeTime(hdPrevious, a,b);
            result := result or f;
            if f and ((a>Cur) or (a=Cur) and (b>CurSub)) then
              begin
                Cur    := a;
                CurSub := b;
              end;
          end;
        if not result then begin fCurrent := -1; exit; end;
        fTime    := Cur;
        fSubTime := CurSub;
        Valid    := false;

        // go prev
        for i:=0 to fItems.Count-1 do
          begin
            TBaseHistory(fItems.list[i]).GetCurrent(a,b);
            if (a=ct) and (b=cs) then TBaseHistory(fItems.List[i]).Go(hdPrevious);
          end;

        if (fCurrent>=0) then dec(fCurrent);
      end;

    hdFirst:
      begin
        for i:=0 to fItems.Count-1 do
          Result := Result and TBaseHistory(fItems.List[i]).Go(hdFirst);
        fTime    := 0;
        fSubTime := 0;
        fCurrent := 0;
        Valid    := false;
      end;

    else Result := false;
  end;
  if not result then fCurrent:=-1;
end;

procedure TGroupHistory.GoToTime(aTime, aSubTime: TTime);
var
  i   : integer;
  t,s : TTime;
begin
  fCurrent := -1; // lose current position number
  Valid    := true;
  fTime    := 0;
  fSubTime := 0;
  Value    := '';
  for i:=0 to fItems.Count-1 do
    with TBaseHistory(fItems.List[i]) do
      begin
        GoToTime(aTime, aSubTime);
        Value := Value + GetCurrent(t,s);
        if (t>fTime) or ((t=fTime) and (s>fSubTime)) then
          begin fTime := t; fSubTime := s; end;
      end;
end;

{========================== TDataSource ====================}

function TDataSource.IndexOf(First,Last : integer; Time,SubTime : TTime):integer;
var
  i : integer;
begin
  if (Time<0) then
    begin
      IndexOf:=-1;
      exit;
    end;
  while Last-First>1 do
    begin
      i:=(First+Last) div 2;
      if TimeOf(i)<Time then First:=i else
        if TimeOf(i)>Time then Last:=i else
          if SubTimeOf(i)<=SubTime then First:=i else Last:=i;
//      if TimeOf(i)<=Time then First:=i else Last:=i;
    end;
  if (TimeOf(Last)>Time) or ((TimeOf(Last)=Time) and (SubTimeOf(Last)>SubTime)) then
    Result:=First else Result:=Last;
  if (TimeOf(Result)>Time) or ((TimeOf(Result)=Time) and (SubTimeOf(Result)>SubTime)) { Возможно значение еще не инициализировано! }
    then Result:=-1;
end;

{========================== TContactDataSourceValue ====================}

// =========================== TMemorySourceCommandWrite =====================

procedure TMemorySourceCommandWrite.Apply(Dst: TBitArray);
begin
  Dst.WriteBits(fAddr, fCount, fData^);
end;

function  TMemorySourceCommandWrite.CreateVariableCmd(bitAddrVar, bitSizeVar: integer; Variable: TBitArray):TMemorySourceCommand;
var
  l,r: integer;
begin
  Result := nil;
  if not CommonPart(fAddr, fAddr+fCount-1, bitAddrVar, bitAddrVar+bitSizeVar-1, l,r) then exit;
  Result := TMemorySourceCommandWrite.Create(fTime, l-fAddr, 0, r-l+1, fData^);
end;

class function TMemorySourceCommandWrite.CreateStrCmd(ATime : TTime; AAddr : integer; AValue : PChar; APack : boolean):TMemorySourceCommandWrite;
begin
  Result := Memorial.CreateObj(TMemorySourceCommandWrite);
  with Result do
    begin
      fType  := mdBitsCommand;
      fTime  := aTime;
      fAddr  := aAddr;
      fCount := length(AValue);
      fData  := Memorial.GetMemory(TBitArray.BitSize(fCount));
      TBitArray.StrToBit(aValue, fData^, 0, fCount);
    end;
end;

class function TMemorySourceCommandWrite.CreateBytesCmd(ATime : TTime; AAddr,aSize : integer; Var Buf):TMemorySourceCommandWrite;
begin
  Result := Memorial.CreateObj(TMemorySourceCommandWrite);
  with Result do
    begin
      fType  := mdBitsCommand;
      fTime  := aTime;
      fAddr  := aAddr*8;
      fCount := aSize*8;
      fData  := Memorial.GetMemory(aSize);
      Move(Buf, fData^, aSize);
    end;
end;

constructor    TMemorySourceCommandWrite.Create(ATime : TTime; aBufAddr,aBitAddr,aBitSize : integer; Var Buf);
begin
  inherited Create;
  fType  := mdBitsCommand;
  fTime  := aTime;
  fAddr  := aBitAddr;
  fCount := aBitSize;
  fData  := Memorial.GetMemory(TBitArray.BitSize(aBitSize));
  TBitArray.BitToBit(Buf, fData^, aBufAddr, 0, aBitSize);
end;

class function TMemorySourceCommandWrite.CreateBitsCmd(ATime : TTime; aBitAddr,aBitSize : integer; Var Buf):TMemorySourceCommandWrite;
begin
  Result := Memorial.CreateObj(TMemorySourceCommandWrite);
  Result.Create(aTime, 0, aBitAddr, aBitSize, Buf);
end;

//========================= TMemorySourceCommandTable =========================
constructor TMemorySourceCommandTable.CreateTable(ATime : TTime; ATable : TBitArray; APack : boolean);
begin
  inherited Create;
  fType  := mdTable;
  fTime  := aTime;
  fTable := aTable;
  fTable.Attach{$IFDEF DInfo}(Self){$ENDIF};
end;

destructor  TMemorySourceCommandTable.Destroy;
begin
  fTable.Detach{$IFDEF DInfo}(Self){$ENDIF};
  inherited;
end;

procedure   TMemorySourceCommandTable.Apply(Dst: TBitArray);
begin
  Dst.Past(fTable);
end;

function    TMemorySourceCommandTable.CreateVariableCmd(bitAddrVar, bitSizeVar: integer; Variable: TBitArray):TMemorySourceCommand;
var t: TBitArray;
begin
  t := TBitArray.Create(bitSizeVar);
  try
    fTable.MoveBits(bitAddrVar, 0, bitSizeVar, t.Buffer^);
    result := TMemorySourceCommandTable.CreateTable(fTime, t, false);
  except
    t.free;
    raise;
  end;
end;

{========================== TMemoryDataSource ====================}
Procedure MDSOnErrorDef(Sender : TMemoryBase; Code,Help : integer);
var S : string;
begin
  Case Code of
    ermFileNotOpen       : S:=Ph(pherFileNotOpen);
    ermIncorrectFormat   : S:=Ph(pherFileIncorrectFormat);
    ermNotFoundEndOfFile : S:=Ph(pherFileNotFoundEndOfFile);
    ermNotSupport        : S:=Ph(pherNotSupport);
    ermFileNotRead       : S:=Ph(pherFileNotRead);
    ermCantConvertToHex  : S:=Ph(pherCantConvertToHex);
    else Exit;
  end;
  raise ETextException.CreateFmt(Sender.FileName,Sender.Position,S,[Sender.FileName]);
end;
           
procedure TMemoryDataSource.LoadFromFile(aFileName: string; aBitOffset: integer);
var r: TMemoryReader;
begin
  case MemoryFileToType(aFileName) of
    mfHEX : r := THexReader.Create(aFileName, MDSOnErrorDef, 0);
    mfBIN : r := TBinReader.Create(aFileName, MDSOnErrorDef, 0);
    else    r := TMemReader.Create(aFileName, MDSOnErrorDef, 0);
  end;
  try
    BitOffset := aBitOffset;
    r.OnWrite := WriteNow;
    r.OnError := MDSOnErrorDef;
    r.Run;
  finally
    r.free;
  end;
end;

procedure TMemoryDataSource.SetTraced(aTraced: boolean);
var
  P : pointer;
begin
  fTraced := aTraced;
  if Traced and (Trace.Count<1) then
    begin
      P:=TMemorySourceCommandTable.CreateTable(0,TBitArray.Copy(Memory),Pack);
      Trace.Add(P);
      fTraceFree.Add(P);
    end;
end;

{$IFDEF Debug}
procedure   TMemoryDataSource.AboutMyself(D : TStrings);
begin
  inherited AboutMyself(D);
  D.Add('');
  D.Add(Memory.Read(0,Min(2048,Memory.Capacity)));
  D.Add('');
  D.Add('Count : '+IntToStr(Trace.Count));
end;

{$ENDIF}

Function  TMemoryDataSource.GetCaption : string;
Begin
  if Length(FCaption)=0 then Result:='Memory'
    else Result:=FCaption;
End;

procedure TMemoryDataSource.SetPack(APack : boolean);
begin
  if FPack=APack then exit else FPack:=APack;
end;

function TMemoryDataSource.TimeOf(Index : integer):TTime;
begin
  TimeOf:=TMemorySourceCommand(Trace[Index]).Time;
end;

function TMemoryDataSource.SubTimeOf(Index : integer):TTime;
begin
  Result:=TMemorySourceCommand(Trace[Index]).SubTime;
end;

constructor TMemoryDataSource.Create(ASize : integer; ATraced : boolean;
                                     StartTable : TBitArray; APack : boolean;
                                     AFillType: TMemorySet);
begin
  Memory:=nil;
  Trace:=nil;
  fTraceFree:=nil;
  FPack:=APack;
  inherited Create;
  Memorial.Attach{$IFDEF DInfo}(Self){$ENDIF};
  FillType := aFillType;
  if Assigned(StartTable) then Memory:=StartTable else
    begin
      Memory:=TBitArray.Create(ASize);
      if Options.GlobalMemorySet then
        Memory.FillBy(Options.GlobalMemorySetData) 
      else
        Memory.FillBy(FillType);
    end;
  Memory.Attach{$IFDEF DInfo}(Self){$ENDIF};
  Trace:=TList.Create;
  fTraceFree:=TNList.Create;
  Written:=0;            { Сколько команд на запись поступило         }
  { >32 байт - сохранять таблицу лишь периодически ! }
//  if ASize<=32*8 then BufSize:=0 else BufSize:=StandardBufSize;
  BufSize:=StandardBufSize;
  Traced:=ATraced;
end;

destructor  TMemoryDataSource.Destroy;
//var i: integer;
begin
{  if Assigned(Trace) then
    begin // TMemorySourceCommand не нужно удалять - они будут удалены автоматически!
      for i:=0 to Trace.Count-1 do
        if TMemorySourceCommand(Trace.List[i]).TType = mdTable then
          TObject(Trace.List[i]).Free
      Trace.Clear;
    end;}
  Trace.Free;
  fTraceFree.Free;
  Memory.Detach{$IFDEF DInfo}(Self){$ENDIF};
  Memorial.Detach{$IFDEF DInfo}(Self){$ENDIF};
  FMemoryCache.Detach{$IFDEF DInfo}(Self){$ENDIF};
  inherited Destroy;
end;

function TMemoryDataSource.WriteNow(aBitAddr : integer; Data : Pointer; aBitSize : integer) : HResult;
begin
{ TODO : Litvinov!!! }
  Result:=s_False;
  if aBitAddr<0 then exit;
  if aBitAddr+BitOffset+aBitSize>FMemory.Capacity then
    begin
      HLCCADInterfaceObj.Corpus.Error(erError,Ph(pherMemoryRange),-1,nil);
      exit;
    end
  else
    WriteBits(aBitAddr+BitOffset, aBitSize, Data^);
  FTimeCache:=-1;
  Result:=s_Ok;
end;

procedure TMemoryDataSource.WriteBits(BitAddr,SizeInBits : integer; var Src);
begin
  FTimeCache:=-1;
  Memory.WriteBits(bitAddr, sizeInBits, Src);

  if not Traced then exit;
  if (sizeInBits=0) or Not EnableSaveTrace then exit;
  Written:=Written + SizeInBits div 8 + Sign(SizeInBits mod 8);

   if Not Assigned(Session) then Exit;
  Trace.Add(TMemorySourceCommandWrite.CreateBitsCmd(Session.ModelManager.Time, bitAddr, SizeInBits, Src));
  if Written>=BufSize then
    begin
      Trace.Add(TMemorySourceCommandTable.CreateTable(Session.ModelManager.Time,TBitArray.Copy(Memory),Pack));
      Written:=0;
    end;
end;

procedure TMemoryDataSource.ReadBits(BitAddr,SizeInBits : integer; var Dst);
begin
  FMemory.ReadBits(bitAddr, SizeInBits, Dst);
end;

function  TMemoryDataSource.Read(Addr,Count : integer):string;
begin
  Result:=Memory.Read(Addr,Count);
end;

{ TODO : Везде можно не передавать время, а писать текущее модельное }
procedure TMemoryDataSource.Write(Addr : integer; Value : string; Time : TTime);
begin
  WriteN(Addr, length(Value), PChar(Value), Time);
end;

procedure TMemoryDataSource.WriteN(Addr,Count : integer; Value : PChar; Time : TTime);
begin
  FTimeCache:=-1;
  Memory.StrToBit(Value, memory.Buffer^, Addr, Count);
  if not Traced or (Value=nil) then exit;
  if Not EnableSaveTrace then Exit;
  Written:=Written+Count;

  Trace.Add(TMemorySourceCommandWrite.CreateStrCmd(Time,Addr,Value,Pack));
  if Written>=BufSize then
    begin
      Trace.Add(TMemorySourceCommandTable.CreateTable(Time,TBitArray.Copy(Memory),Pack));
      Written:=0;
    end;
end;

procedure   TMemoryDataSource.ReadToPChar(Addr,Count : integer; Dst : PChar);
begin
  Memory.ReadToPChar(Addr,Count,Dst);
end;

procedure TMemoryDataSource.ReadBytes(Addr,Count : integer; Var Buf);
Begin
  Memory.ReadBytes(Addr,Count,Buf);
End;

procedure TMemoryDataSource.WriteBytes(Addr,Count : integer; Var Buf; Time : TTime);
Begin
  FTimeCache:=-1;
  Memory.WriteBytes(Addr,Count,Buf);
  if not Traced or (Count=0) then exit;
  if Not EnableSaveTrace then Exit;
  Written:=Written+Count;

  Trace.Add(TMemorySourceCommandWrite.CreateBytesCmd(Time,Addr,Count,Buf));
  if Written>=BufSize then
    begin
      Trace.Add(TMemorySourceCommandTable.CreateTable(Time,TBitArray.Copy(Memory),Pack));
      Written:=0;
    end;
End;

{ Debug mode }
function  TMemoryDataSource.GetTable(ATime: TTime):TBitArray;
begin
  Result:=GetTableWithSub(ATime, MaxTime);
end;

function  TMemoryDataSource.GetTableWithSub(ATime, ASubTime : TTime):TBitArray;
var
  i,j,n : integer;
begin
  if not Traced then
    begin
      Result:=Memory;
      exit;
    end;

  if (aTime=FTimeCache) and (aSubTime=FSubTimeCache) and (FMemoryCache<>nil) then
    begin Result:=FMemoryCache; exit; end;
  FMemoryCache.Detach{$IFDEF DInfo}(Self){$ENDIF}; FMemoryCache:=nil;

  n:=IndexOf(0,Trace.Count-1,aTime, ASubTime);
  if n<0 then
    begin
      Result:=nil;
      exit;
    end;
  j:=n;
  while TMemorySourceCommand(Trace[j]).TType<>mdTable do
    dec(j);
  Result:=TBitArray.Copy(TMemorySourceCommandTable(Trace[j]).Table);
  if (n-j>200000) then
    begin
      OpenGauge('Calculate');
      try
        Gauge.MaxValue:=n-j;
        Gauge.Progress:=0;
        for i:=j+1 to n do { Execute commands }
          Begin
            TMemorySourceCommand(Trace.List[i]).Apply(Result);
            if (i-j) mod 3000=0 then Gauge.Progress:=i-j;
          end;
      finally
        CloseGauge;
      end;
    end
  else
    for i:=j+1 to n do { Execute commands }
      TMemorySourceCommand(Trace.List[i]).Apply(Result);
  FTimeCache:=aTime;
  FSubTimeCache:=aSubTime;
  FMemoryCache:=Result; FMemoryCache.Attach{$IFDEF DInfo}(Self){$ENDIF};
end;

// ================================= TOutputHistory ============================
Type
  POutputValue = ^TOutputValue;
  TOutputValue = packed record
    Time  : TTime;
    Value : array[0..high(integer)-9] of char;
  end;

function  TOutputHistory.GetLineValue(aLine : integer; var aTime, aSubTime : TTime):char;
var s: string;
begin
  s := GetCurrent(aTime, aSubTime);
  if aLine<=Length(s)-1 then result := s[aLine+1] else result := 'U';
end;

function    TOutputHistory.TimeOf(Index : integer):TTime;
begin
  result := POutputValue(fItems.list[Index]).Time;
end;

function    TOutputHistory.SubTimeOf(Index : integer):TTime;
begin
  result := 0;
end;

function    TOutputHistory.GetCurrent(var aTime, aSubTime: TTime):string;
begin
  if fPosition<0 then
    RE('DataSources.TOutputHistory.GetCurrent: Range check error');
  setlength(result,fDimension);
  with POutputValue(fItems.list[fPosition])^ do
    begin
      Move(Value, result[1], fDimension);
      aTime    := time;
      aSubTime := 0;
    end;
end;

function    TOutputHistory.GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean;
begin
  result := true;
  case aDir of
    hdPrevious : if fPosition<=0 then result := false else aTime := POutputValue(fItems.list[fPosition-1]).Time;
    hdCurrent  : if fPosition<0 then result := false else aTime := POutputValue(fItems.list[fPosition]).Time;
    hdNext     : if fPosition>=fItems.count-1 then result := false else aTime := POutputValue(fItems.list[fPosition+1]).Time;
  end;
  if result then aSubTime := 0;
end;

procedure   TOutputHistory.GoToTime(aTime, aSubTime: TTime);
begin
  fPosition := IndexOf(0, fItems.Count-1, aTime, aSubTime);
end;

function    TOutputHistory.Go(aDir: THistoryDirection):boolean;
begin
  result := true;
  case aDir of
    hdPrevious : if fPosition<=0 then result := false else dec(fPosition);
    hdNext     : if fPosition>=fItems.count-1 then result := false else inc(fPosition);
    hdFirst    : if fItems.count<1 then result := false else fPosition := 0;
  end;
end;

constructor TOutputHistory.CreateEmpty;
var p : POutputValue;
begin
  inherited create;
  fPosition  := -1;
  fItems     := TList.create;
  fDimension := 1;

  p := AllocMem(SizeOf(TTime)+fDimension);
  p.Time := 0;
  FillChar(p.Value, fDimension, '-');
  fItems.Add(p);
end;

constructor TOutputHistory.Create(aDim : integer);
begin
  inherited Create;
  fPosition  := -1;
  fItems     := TList.create;
  fDimension := aDim;
  Add(repchar('U',fDimension));
end;

destructor  TOutputHistory.Destroy;
begin
  fItems.free;
  inherited;
end;

procedure   TOutputHistory.Add(Value: string);
var
  p : POutputValue;
begin
  p := Memorial.GetMemory(SizeOf(TTime)+fDimension);
  {$IFDEF Test} p.Time := 0; {$ELSE} p.Time := session.ModelManager.Time; {$ENDIF}
  Move(Value[1], p.Value, fDimension);
  fItems.Add(p);
end;

procedure   TOutputHistory.AddTest(Value: string; aTime: TTime);
var
  p : POutputValue;
begin
  p := Memorial.GetMemory(SizeOf(TTime)+fDimension);
  p.Time := aTime;
  Move(Value[1], p.Value, fDimension);
  fItems.Add(p);
end;

//============================ TSingleOutputLineHistory =======================
constructor TSingleOutputLineHistory.Create(aHistory: TOutputHistory; aLine: integer; aOutType: TOutType);
begin
  inherited Create;
  History := aHistory;
  Line    := aLine+1; // indexing from 1!!!
  OutType := aOutType;
end;

function  TSingleOutputLineHistory.GetCurrent(var aTime, aSubTime: TTime):string;
begin
  result   := Value;
  aTime    := Time;
  aSubTime := SubTime;
end;

function  TSingleOutputLineHistory.Go(aDir: THistoryDirection):boolean;
var
  New : char;
begin
  if History = nil then exit;
  History.fPosition := Position;
  result            := false;
  New               := #255;
  case aDir of
    hdPrevious : repeat
                   if History.Go(aDir) then New := History.GetCurrent(Time, SubTime)[Line] else exit;
                 until New<>Value;
    hdCurrent  : begin Result := true; exit; end;
    hdNext     : repeat
                   if History.Go(aDir) then New := History.GetCurrent(Time, SubTime)[Line] else exit;
                 until New<>Value;
    hdFirst    : if History.Go(aDir) then New := History.GetCurrent(Time, SubTime)[Line] else exit;
  end;
  Position := History.fPosition;
  Result   := true;
  Value    := New;
end;

procedure TSingleOutputLineHistory.GoToTime(aTime, aSubTime: TTime);
begin
  if History = nil then exit;
  History.GoToTime(aTime, aSubTime);
  Position := History.fPosition;
  Value    := History.GetCurrent(Time, SubTime)[Line];
end;

function  TSingleOutputLineHistory.GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean;
var
  nT,nST : TTime;
  New    : char;
begin
  if History = nil then begin Result := false; exit; end;
  History.fPosition := Position;
  result            := false;
  New               := #255;
  case aDir of
    hdPrevious : repeat
                   if History.Go(hdPrevious) then New := History.GetCurrent(nT, nST)[Line] else break;
                   result := New<>Value;
                 until result;
    hdCurrent  : RE_Call;
    hdNext     : repeat
                   if History.Go(hdNext) then New := History.GetCurrent(nT, nST)[Line] else break;
                   result := New<>Value;
                 until result;
    hdFirst    : RE_Call;
  end;
  if Result then begin aTime := nT; aSubTime := nST; end;
end;

// ---------------------- TMultiplyLineHistory ---------------------------------

constructor TMultiplyLineHistory.CreateWithSize(aSize : integer); // можно и старый исп.
begin
  inherited Create;
  fItems.Capacity := aSize;
end;

function  TMultiplyLineHistory.GetCurrent(var aTime, aSubTime: TTime):string;
var
  i : integer;
  s : TLineState;
begin
  aTime    := fTime;
  aSubTime := fSubTime;
  FillChar(s,SizeOf(s),#0);
  for i:=0 to fItems.Count-1 do
    with TSingleOutputLineHistory(fItems.list[i]) do
      case Value of
        '0': IncLS(v0[Ord(OutType)], s);
        '1': IncLS(v1[Ord(OutType)], s);
        'Z': IncLS(vz[Ord(OutType)], s);
      end;
  Result := GetStateFor(S);
end;

procedure TMultiplyLineHistory.AddSingleLine(aContact : pointer; aLine: integer);
begin
  with TContactModel(aContact) do
    Add(TSingleOutputLineHistory.Create(OutputStateHistoryForWrite as TOutputHistory, aLine, OutType));
end;

(*
TMaskHistory = class(TBaseHistory)
Line          : integer;        // index in History
Mask          : PInts;          // Mask for History (length=fDimension)
History       : TOutputHistory; // History source
Time, SubTime : TTime;          // Current time
Value         : string;         // Current value
Valid         : boolean; *)
// -------------------------- TMaskHistory -------------------------------------
(*constructor TMaskHistory.Create(aHistory: TBaseHistory; aMaskLength : integer);
begin
  inherited Create;
  History    := Touch(aHistory);
  fDimension := aMaskLength;
  Mask       := AllocMem(aMaskLength*SizeOf(integer));
end;

destructor  TMaskHistory.Destroy;
begin
  History.Detach;
end;

// последовательный доступ
function    TMaskHistory.GetCurrent(var aTime, aSubTime: TTime):string;
begin
  aTime    := Time;
  aSubTime := SubTime;
  Result   := Value;
end;

function    TMaskHistory.Go(aDir: THistoryDirection):boolean;
begin
  result := true;
  case aDir of
    hdPrevious : if fIndex>0 then dec(fIndex) else result := false;
    hdCurrent  : result  := fIndex>=0;
    hdNext     : if fIndex<fLine.Values.Count-1 then inc(fIndex) else result := false;
    hdFirst    : if fLine.Values.Count>0 then fIndex := 0 else result := false;
  end;
end;

procedure   TMaskHistory.GoToTime(aTime, aSubTime: TTime);
begin
end;

function    TMaskHistory.GetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean;
begin
end;
*)

{$IFDEF Debug}
constructor TMemorySourceCommand.Create;
begin
  RegObj(Self);
  inherited Create;
end;

destructor  TMemorySourceCommand.Destroy;
begin
  UnRegObj(Self);
  inherited;
end;
{$ENDIF}

initialization
  EmptyHistory := touch(TEmptyHistory.CreateEmpty{$IFDEF DInfo},nil{$ENDIF});

end.
