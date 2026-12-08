unit SystemPlus;

interface

Uses
  Classes, SysUtils, Comctrls, Registry, Windows, Menus, Controls, Commctrl
  {$IFDEF Debug}    ,MemoryWizard   {$ENDIF}
  {$IFDEF InHLCCAD} ,Constants      {$ENDIF}
  {$IFDEF InHLCCAD} ,UConsts        {$ENDIF}
  {$IFDEF HLCCAD}   ,UMemorySet     {$ENDIF}
  {$IFDEF HLCCAD}   ,UExtDesigner   {$ENDIF}
  {$IFDEF HLCCAD}   ,IntTypes       {$ENDIF}
  ;

Type
  TBORF = integer;
  ESystemExchange = class(Exception);

Const
  DemoRestrictMessage : string = 'The number of cases is exceeded admitted for this version of system';
  CPID : cardinal = 0;
  LogName = 'hlccad.log';
  LogList : TStringList = nil; // read only!

// - подать на выходы значения (поменять состояния линий)
// - подать тестовые (также меняет состояния линий)
// - пересчитать состояния входов (использует состояния линий)
// - определить состояния входов с фронтами (вып-ся вместе с предыдущим)
// - выполнить модели устр-в
// - сравнить тестовые

  lvLowest        = 1;

  lvSetContact    = 1;
  lvSetTest       = 2;
  lvSetLine       = 3;

  lvUpdateLine    = 4;

  lvDefineIn      = 5;
  lvExecAutostart = 6;
  lvExecDevice    = 7;
  lvCheckTest     = 8;

  lvHighest       = 8;

  MaxTime : comp = 0;
  SysReg : TRegistry = nil;
  BORF : TBORF = 1234554321; { Begin Of Record Flag - Признак начала
                                 сохраненных данных в потоке }
  MetaSymbols = ['?','*'];

Type
  PPointer = ^Pointer;
  PCardinal = ^cardinal;
  PBoolean = ^Boolean;
  PInteger = ^Integer;
  PComp = ^Comp;
  PTime = ^TTime;
  TTime = comp;
  TCharSet = set of char;
  TMethod = procedure of object;
  TProc = procedure(P : TObject) of object;
  TBytes = array[0..2*1023*1024*1024] of byte;
  PBytes = ^TBytes;
  TBools = array[0..2*1023*1024*1024] of boolean;
  PBools = ^TBools;
  TChars = array[0..2*1023*1024*1024] of char;
  PChars = ^TChars;
  TWords = array[0..1*1023*1024*1024] of word;
  PWords = ^TWords;
  TInts  = array[0..1023*1024*512] of integer;
  PInts  = ^TInts;
  TTimes  = array[0..1023*1024*51] of TTime;
  PTimes  = ^TTimes;
  PIntegers = PInts;
  TIntegers = TInts;
  PLongints = PInts;
  TLongints = TInts;

{ Может принадлежать сразу нескольким обьекта (его НЕЛЬЗЯ удалять через
  явный вызов Destroy - нужно вызывать Detach). В случае попытки
  уничтожить его не вовремя вызывает Exception!                         }
  EInvalidDestruction = class(Exception);

  TBaseInterfaced = class({$IFDEF Debug}TBase{$ELSE}TInterfacedObject{$ENDIF})
  {$IFDEF HLCCAD}
    procedure BeforeDestruction; override; // что бы убить метод предка!
  {$ENDIF}
  end;

  TNStream = class(TFileStream)
    _ErrorCode : integer;
    Constructor Create(const FileName : string; Mode : word);
    Destructor  Destroy; Override;
    Procedure   SeekFromBegin(Pos : longint);
    Procedure   PutInt(Pos,Value : integer);

    Procedure WriteStrOnly(const S : string);
    Function  ReadStrOnly(Len : integer) : string;

    Procedure WriteBinStr(S : string);
    Function  ReadBinStr:string;
    Procedure WriteBoolean(C : boolean);
    Function  ReadBoolean: boolean;
    Procedure WriteCurrency(C : Currency);
    Function  ReadCurrency: Currency;
    Procedure WriteStr(const S : string);
    Function  ReadStr : string;
    Procedure WriteStrZero(const S : string);
    Function  ReadStrZero : string;
    Procedure WriteString(const S : string);
    Function  ReadString : string;
    Procedure WriteByte(B : byte);
    Function  ReadByte : Byte;
    Procedure WriteWord(B : Word);
    Function  ReadWord : Word;
    Procedure WriteInt(I : longint);
    Function  ReadInt : longint;
    Procedure WriteLongInt(I : longint);
    Function  ReadLongInt : longint;
    Procedure WriteComp(I : comp);
    Function  ReadComp : comp;
    Procedure WritePoint(P : TPoint);
    Function  ReadPoint : TPoint;
    Procedure WriteRect(P : TRect);
    Function  ReadRect : TRect;
    Procedure WriteTime(T : comp);
    Function  ReadTime : comp;
    Procedure WriteDateTime(T : TDateTime);
    Function  ReadDateTime : TDateTime;
    {$IFNDEF NoAndrew}
    procedure WriteBORF;
    procedure CheckBORF(const MSG : string);
    {$ENDIF}
  End;

  TPtrCorrector = class
    private
      FList: TList;
      FSorted: boolean;
      FForceSort: boolean;
      procedure Sort;
      function GetSource(n: integer):TObject;
      function GetDests(n: integer):TObject;
    public
      property Sources[n: integer]: TObject read GetSource;
      property Dests[n: integer]: TObject read GetDests;
      property ForceSort: boolean read FForceSort write FForceSort;
      constructor Create;
      destructor  Destroy; override;
// найти индекс нужного обьекта
      function    FindObject(ASource: TObject):integer;
// проверить наличие обьктов: ASource приоритетнее чем ADest
      function    Present(ASource, ADest: TObject):boolean;
// зарегестрировать указатель на обьект ASource-старый ADest-новый
      procedure   RegObject(ASource, ADest: TObject);
// получить новый указатель по старому
      function    GetDest(ASource: TObject):TObject;
      procedure   CorrectPtr(var O: TObject);
      procedure   CorrectList(L: TList);
  end;

{$IFDEF InHLCCAD}
  TSharedModel = class{$IFDEF Debug}(TBase){$ENDIF}
    SharedN : integer;
    constructor create;
    destructor  destroy; override;
  end;
{$ENDIF}

  TSaver = class;
  TLoader = class;
  TPublic = class{$IFDEF Debug}(TBase){$ENDIF}
    Private
      FLinks : integer;
      FChecked : boolean;

      {$IFDEF DInfo}
      FDebugLinks : TStringList;
      {$ENDIF}

     public
      SSID: integer; // код сеанса сохранения, которым сохранен в последний раз
      property Links: integer read FLinks write fLinks;
      property _Checked : boolean read FChecked write FChecked;

      constructor Create;
      destructor  Destroy; override;
      {$IFNDEF DInfo}
      procedure   Detach; 
      procedure   Attach;
      {$ENDIF}
      procedure   DetachP(var WhereIAm);
      procedure   DetachN(n : integer);
      procedure   AttachN(n : integer);
      procedure   DetachAll;
      procedure   CorrectPtr(ACorrector: TPtrCorrector); virtual;
//      {$IFDEF InHLCCAD}
      procedure Save(S: TSaver); virtual;
      procedure Load(S: TLoader); virtual;
//      {$ENDIF}
      {$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
      {$ENDIF}
      {$IFDEF DInfo}
      procedure   Attach(P : TObject); overload;
      procedure   Detach(P : TObject); overload;
      {$ENDIF}
   function QueryInterface(const IID: TGUID; out Obj): Integer; stdcall;
   function _AddRef: Integer; stdcall;
   function _Release: Integer; stdcall;
  end;

  TSSID = integer; // Save session identifier
  TSaver = class (TPublic)
    SSesID   : TSSID;
    Stream : TNStream;
    procedure   SaveObject(c: TPublic);
    procedure   SaveObjectMethod(var AClassMethod);
    constructor Create(AStream: TNStream);
    destructor  Destroy; override;
  end;

  TLoader = class (TPublic)
    Stream : TNStream;
    Corrector: TPtrCorrector;
    ObjectList: TList;  // обьекты, для которых надо вызвать Correct
    CorrectList: TList; // указатели, по которым надо скорректировать значения
    procedure   LoadObject(var c: TPublic);
    procedure   LoadObjectMethod(var AClassMethod);
    procedure   Correct;
    constructor Create(AStream: TNStream);
    destructor  Destroy; override;
  end;

  TFileSaver = class(TSaver)
    constructor Create(AFileName: string);
  end;

  TFileLoader = class(TLoader)
    constructor Create(AFileName: string);
  end;
{
  Постоянный владелец ресурса обязан периодически предосавлять ресурс
  другим посредством вызова GiveResource.
  Временный пользователь ресурса (ТОЛЬКО ОДИН!):
    - Перед использование ресурса запросить его (GetResource)
    - После окончания работы с ресурсом освободить его (FreeResource)
}
  TSemafor = class(TPublic)
    private
      FRequered : boolean;
      FFree     : boolean;
      property ResourceRequered:boolean read FRequered write FRequered;
      property ResourceFree:boolean read FFree write FFree;

    public
      constructor Create;
    { Для постоянного владельца }
      procedure GiveResource; { Предоставить ресурс другим }
    { Для временных пользователей ресурса }
      procedure GetResource;
      procedure FreeResource;
  end;

Type
  EInvalidBitArraySize = class (Exception);
// ============================================================================
// Нумерация битов рассматривается в строке и в байтах памяти.
// В памяти старшие биты (не с большим номером, а более значимые) - слева.
// В строке значимость битов не рассматривается.
// Сейчас =====================================================================
// В строке: 0 1 2 3 4 5 6 7 8 9 10 11 ...
// В памяти: [ 0  1  2  3  4  5  6  7] [ 8  9 10 11 12 13 14 15] ...
// Славка мечтает =============================================================
// В строке: ... 11 10 9 8 7 6 5 4 3 2 1 0
// В памяти: [ 7  6  5  4  3  2  1  0] [15 14 13 12 11 10  9  8] ...
// ============================================================================
  TBitArray = class(TPublic)
    private
      FMem     : PBytes;  { Страници по 16384 байт (кроме последней) }
      FBitSize : integer;  { Число бит в структуре }
      FBufSize : integer;  { Число байт в FMem     }
// переставлять байты в обратном порядке - при создании копии не наследуется !

//    protected
      Procedure WriteCharBit(AAddr : integer; ABit : char);
      Function  ReadCharBit(AAddr : integer):char;
      Procedure WriteBit(AAddr : integer; ABit : byte);
      Function  ReadBit(AAddr : integer):byte;
      procedure SetBitSize(ASize : integer);
  { Ассемблерные процедуры - вызывабтся из Read, Write  }
//      procedure ReadStr(AAddr,Count : integer; s : pointer);
//      procedure WriteStr(AAddr,Count : integer; s : pointer);

    public
      property    Capacity : integer read FBitSize write SetBitSize; // Емкость в битах
      property    Size     : integer read FBufSize; // сколько реально занимает байт
      property    Buffer   : PBytes read FMem;

      destructor  Destroy; override;
      constructor Create         (ABitSize : integer);
      constructor CreateAt       (aBuf: pointer; aBitSize: integer);
      constructor Copy           (Pattern  : TBitArray);
      constructor LoadFromStream (S        : TStream);
      procedure   Store          (S        : TStream);

// single bit operations
      property    CharBits [Index : integer]:char read ReadCharBit write WriteCharBit; default;
      property    Bits     [Index : integer]:byte read ReadBit     write WriteBit;

// bit-chain operations
      procedure   ReadBits(Addr,Count : integer; Var DstBuf);
      procedure   WriteBits(Addr,Count : integer; Var SrcBuf);
      procedure   MoveBits(SrcAddr, DstAddr, Count : integer; Var DstBuf);

// string operations
      function    Read(Addr,Count : integer):string;
      procedure   Write(Addr : integer; Value : string);
      procedure   WritePChar(Addr : integer; Value : PChar);
      procedure   ReadToPChar(Addr,Count : integer; Dst : PChar);

// byte operations
      procedure   ReadBytes(Addr,Count : integer; Var Buf);
      procedure   WriteBytes(Addr,Count : integer; Var Buf);
      procedure   Past(aPattern: TBitArray); // сколько можно - пишет в себя из Pattern

// filling and other
      procedure   Fill(C : char);
      procedure   FillByte(C : byte);
      procedure   FillWord(C : word);
      procedure   FillInt(n : integer);
      procedure   FillRnd;
      {$IFDEF HLCCAD} procedure   FillBy(const aFillType: TMemorySet); {$ENDIF}
      function    Equal(aPattern: TBitArray):boolean; // equal contents ?

// class functions
      class  function  BitSize (StrSize: integer):integer;
      class  procedure StrToBit(    Src: PChar; var Dst;        Addr,Count: integer); stdcall;
      class  procedure BitToStr(var Src;            Dst: PChar; Addr,Count: integer); stdcall;
      class  procedure BitToBuf(var aSrc,           DstBuf;     Addr,Count: integer);
      class  procedure BufToBit(var SrcBuf,        aDst;        Addr,Count: integer);
      class  procedure BitToBit(var Src, Dst; SrcAddr, DstAddr, Count: integer);

// debug
  {$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
  {$ENDIF}
  end;

// Система распределения памяти.
// достоинства:
// - очень быстрое выделение памяти
// - быстрое освобождение памяти
// недостатки:
// - освобождать можно только ВСЮ выделенную память.
const
  tmBlockSize        = 256*1024; // захватывает память блоками по 1mb
Type
  TStaticMemorial = class(TPublic)
    private
      // static fields
      fBuffer    : pointer;
      fBufSize   : integer;
      // dynamic fields
      fCurrent   : pchar; // first free byte pointer
      fLeft      : integer;
    public
      property    MemoryLeft: integer read fLeft; 
      constructor Create(aBuffer : pointer; aBufSize : integer);
      function    GetMemory(Size: integer):pointer;
      function    CreateObj(c: TClass):pointer; // у таких обьектов нельзя вызывать деструктор!
      procedure   FreeMemory;
  end;

  // минимально необходимый набор методов совместимых с аналогичными из TList
  TRestrictedList = class
    private
      fItemSize  : integer;
    public
      Count      : integer;
      List       : PPointerList;
      Overflow   : boolean;
      constructor Create(var aBuffer; aBufSize : integer);
      function    Add(aItem : pointer):integer;
  end;
  
  TMemorial = class(TPublic)
  private
    List      : TList;   // страницы памяти
    LastPage  : PBytes;  // последняя (неполная) страница из List
    PageSize  : integer; // размер последней страницы памяти
    FreeNum   : integer; // номер первого свободного байта на последней странице
    TotalSize : integer; // сколько всего байт занято

  public
    constructor Create;
    destructor  Destroy; override;

    function    GetMemory(Size: integer):pointer;
    function    CreateObj(c: TClass):pointer; // у таких обьектов нельзя вызывать деструктор!
    procedure   FreeMemory;

{$IFDEF Debug}
    procedure   AboutMyself(D : TStrings); override;
{$ENDIF}
  end;

// Left-Right bit-numerted array (32-bit vervion, not optimized with asm!
(*

  TLRBitArray = class(TBitArray)
    protected
      Procedure WriteCharBit(AAddr : integer; ABit : char);
      Function  ReadCharBit(AAddr : integer):char;
      Procedure WriteBit(AAddr : integer; ABit : byte);
      Function  ReadBit(AAddr : integer):byte;
  { Ассемблерные процедуры - вызывабтся из Read, Write  }
      procedure ReadStr(AAddr,Count : integer; s : pointer);
      procedure WriteStr(AAddr,Count : integer; s : pointer);

    public

// single bit operations
      property    CharBits [Index : integer]:char read ReadCharBit write WriteCharBit; default;
      property    Bits     [Index : integer]:byte read ReadBit     write WriteBit;

// bit-chain operations
      procedure   ReadBits(Addr,Count : integer; Var DstBuf);
      procedure   WriteBits(Addr,Count : integer; Var SrcBuf);
      procedure   ReadBits32(Addr,Count : integer; Var DstBuf);
      procedure   WriteBits32(Addr,Count : integer; Var SrcBuf);

// string operations
      function    Read(Addr,Count : integer):string;
      procedure   Write(Addr : integer; Value : string);
      procedure   ReadToPChar(Addr,Count : integer; Dst : PChar);

// byte operations
      procedure   ReadBytes(Addr,Count : integer; Var Buf);
      procedure   WriteBytes(Addr,Count : integer; Var Buf);
  end;*)

  TStringStack = class(TPublic)
    private
      FList  : TStringList; { Count<=Limit+1             }
      FCurIndex : integer;  { CurIndex  1..FList.Count+1 }
      FMaxLen   : integer;  { Максимум строк в структуре }
      FSubLen   : integer;  { Сколько убрать при переполнении 1..MaxLen }
      function GetCurrent: string;
      function GetCount: integer;
      function GetItem(n : integer):string;
      procedure SetItem(n : integer; s : string);
      function  GetForwardEnabled: boolean;
      function  GetBackEnabled: boolean;
    public
      property  MaxLen: integer read FMaxLen write FMaxLen;
      property  SubLen: integer read FSubLen write FSubLen;
      property  ForwardEnabled: boolean read GetForwardEnabled;
      property  BackEnabled: boolean read GetBackEnabled;
      property  Current: string read GetCurrent;
      property  Count: integer read GetCount;
      property  Items[n : integer]: string read GetItem write SetItem; default;
      procedure Push(s : string); { Forward }
      function  Back:string;       { Back }
      function  Frwrd:string;       { Back }
      constructor Create;
      destructor  Destroy; override;
  end;

  TRectangle = class(TPublic)
    private
    public
      R : TRect;
      property Left: integer read R.Left write R.Left;
      property Bottom: integer read R.Bottom write R.Bottom;
      property Top: integer read R.Top write R.Top;
      property Right: integer read R.Right write R.Right;

      procedure Assign(x1,y1,x2,y2 : integer);
      procedure Move(dx,dy : integer);
      procedure MoveTo(x,y : integer);
      function  Area: integer;
  end;

  TTimeExceed = class(exception);
  TMutex = class(TPublic)
    private
      FID         : integer;
      FTimeExceed : integer; { Через сколько мс эксепшин }
      function MutexWasOpened: boolean;
    public
      property Handle: integer read FID;
      property TimeExceed: integer read FTimeExceed write FTimeExceed;
      property MutexOpened: boolean read MutexWasOpened;
      destructor  Destroy; override;
      constructor Create;
      constructor OpenMutex(AAccess: integer; AInherit: boolean; AName: string);
      constructor CreateMutex(PSecurity: pointer; AInitialOwner: boolean; AName: string);
      procedure   Get;     { Получить ресурс в свое пользование         }
      procedure   Release; { Освободить ресурс для пользования другими  }
  end;

  TSemaphore = class(TPublic) // Не закончен!!!
    private
      FID         : integer;
      FTimeExceed : integer; { Через сколько мс эксепшин }
      function SemaphoreWasOpened: boolean;
    public
      property TimeExceed: integer read FTimeExceed write FTimeExceed;
      property SemaphoreOpened: boolean read SemaphoreWasOpened;
      destructor  Destroy; override;
      constructor Create;
      constructor OpenSemaphore(AAccess: integer; AInherit: boolean; AName: string);
      constructor CreateSemaphore(PSecurity: pointer; AInitialCount, AMaximumCount: integer; AName: string);
  end;

// ============================================================================
// Равномерно размещает контролы внутри владельца.
// ============================================================================
  TControlArranger = class(TPublic)
    private
      FControls: TList; // TControl
      FMain: TControl;
    protected
    public
      function MinWidth:integer;
      function MinHeight:integer;
      property Main: TControl read FMain write FMain;
      property ControlList: TList read FControls;
      constructor Create;
      destructor Destroy; override;
      procedure Arrange;
  end;

  TListPlus = class(TList)
    public
      Compare: TListSortCompare;
      function  FindInSorted(Pattern: pointer):integer;
      procedure Sort;
  end;

  // размещает и удаляет блоки фиксированной длины. Т.е. на самом деле только
  // размещает и никогда не удаляет.
  PBufManagerItem = ^TBufManagerItem;
  TBufManagerInfo = packed record
    Next, NextMain : PBufManagerItem;
  end;
  TBufManagerItem = packed record
    Info : TBufManagerInfo;
    Data : array[0..high(integer)-12] of byte;
  end;

  TBufManager = class(TPublic)
    private
      MainList, FreeList : PBufManagerItem;
      CurrentBuf : pchar; // ^array[1..GrowSize] of TItem;
      Count,              // in CurrentBuf!
      ItemSize, GrowSize : integer;
    public
      constructor Create(aItemSize, aGrowSize: integer);
      destructor  Destroy; override;
      function    Get:pointer;
      procedure   Release(aItem: pointer);
  end;
{$IFNDEF StaticModel}
  TMenuDisabler = class
    private
      fItems    : TList;
      fExcludes : TList;
      fMenu     : TMenu;
      procedure  DisableMenu(aMenu: TMenuItem);
      procedure  EnableMenu(aMenu: TMenuItem);
    public
      destructor Destroy; override;
      procedure  Disable(aMenu: TMenu); overload;
      procedure  Disable(aMenu: TMenu; aExcludes : array of TMenuItem); overload;
      procedure  Enable;
      class procedure _Disable(var aDisabler : TMenuDisabler; aMenu : TMenu); overload;
      class procedure _Disable(var aDisabler : TMenuDisabler; aMenu : TMenu; aExcludes : array of TMenuItem); overload;
      class procedure _Enable(var aDisabler : TMenuDisabler);
  end;
{$ENDIF}

  TOpenMode = (omAppend, omRewrite);

{$IFDEF InHLCCAD} function  CompToInt64(c: comp):int64; {$ENDIF}

procedure StringListToFile(aList: TStringList; aFile: string; aOpenMode: TOpenMode);
function  ReadString(S : TStream):string;
procedure WriteString(S : TStream; const T : string);
procedure ReadListContents(S : TStream; L: TList);
procedure WriteListContents(S : TStream; L: TList);

// MUST BE: ax1<=ax2, bx1<=bx2
function  CommonPart(ax1,ax2,bx1,bx2: integer; var l,r: integer):boolean; // in PIXEL sense
function  ContainSetOnly(const SetA: TCharSet; A: string):boolean; // A содержит только символы из SetA ?
function  PContainSetOnly(const SetA: TCharSet; A: PChar):boolean; // A содержит только символы из SetA ?
procedure MirrorStr(S : PChar; Len : integer); stdcall;
function  MaxByteStr(S : PChar; Len : integer):char; stdcall;
function  MinByteStr(S : PChar; Len : integer):char; stdcall;
function  BitsCount(N : integer):integer; stdcall;
function  Pos1Backward(N : integer):integer; stdcall;
function  Pos1Forward(N : integer):integer; stdcall;
function  RndStr(Len : integer; Min,Max : char):string;
function  CurrencyToStr(C : Currency; a,b : integer):string;
function  Min(a,b : integer):integer;
function  Max(a,b : integer):integer;
function  Sign(a : integer):integer;
procedure PackBinStr(var S : string);
procedure UnpackBinStr(var S : string);
function  RepChar(C : char; Count : integer):string;
function  PCharCount(c: char; s: PChar):integer;
function  AllocPChar(l: integer; c:char):PChar;
function  CharCount(c: char; s: string):integer;
function  OnlyChar(Sym : char; Map : PChar; Len : integer):boolean; stdcall;
procedure FillRandom(var Map; Size : integer);
procedure BackCode(S : PChar; Len : integer); stdcall;
function  IncStr(S : PChar; Len : integer):char; stdcall;
function  DecStr(S : PChar; Len : integer):char; stdcall;
Procedure NegBinStr(var S : string);
function  IncBinStr(var S : string):char;
function  DecBinStr(var S : string):char;
function  AddBinStr(var a: string; b: string; offs: integer):char;
function  AddSignBinStr(var a: string; b: string):char;
function  SubBinStr(var a: string; b: string):char;
function  MulBinStr(a,b: string):string;
function  DivBinStr(a,b: string; Var C,O : string):char;
function  StrAssign(S : string):string;
function  StrAssignByPChar(S : PChar):string;
function  BinToSignedDec(s : string; BitPerWord : integer):string;
function  SignedDecToBin(s : string; BitPerWord : integer):string;
function  BinStrToInt(s: string):integer;
function  PBinStrToInt(s: PChar):integer; stdcall;
function  BinStrToInt64(s: string):int64;
function  IntToBinStr(n,dim: integer):string;
function  IntToPBinStr(n,dim: integer; Res: PChar):PChar; stdcall;
function  RotateBinStr(s: string):string; // переставляет байты в обратном порядке
procedure FreeTreeObjects(Tree : TTreeNodes);
function  BackCharSet(const Src : TCharSet):TCharSet;
function  CutFirstSubStrExt(var S : string; DSet : TCharSet):string;
function  CutFirstSubStr(var S : string):string;
function  SameLen(s1,s2 : string):integer; { 0..max(length(s1),length(s2)) }
function  IsBinStr(s : string):boolean;
function  IsBinValue(s : string):boolean;
procedure ComStr(var S : string);
procedure ComBinStr(S : PChar);
function  AInvB(A,B : PChar):boolean;
procedure ClearPublicList(List : TList{$IFDEF DInfo}; Owner : TObject{$ENDIF}); // TPublic(List[0..Count-1]).Detach
procedure FreePublicList(List : TList{$IFDEF DInfo}; Owner : TObject{$ENDIF});  // Clear... , List.Free
procedure FreeObjectList(List : TList);  // Clear... , List.Free
procedure ClearList(List : TList);       // TObject(List[0..Count-1]).Free
procedure ClearIList(List : TList);
procedure FreeList(var List : TList);    // ClearList(List), List.Free, List:=nil
function  cmp_ptr(a, b: Pointer): Integer; // as integer
procedure DeleteDuplicates(l: TList);    // удаляет РЯДОМ СТОЯЩИЕ дупликаты!
function  RCharPos(c : char; s : string):integer;
procedure MoveBack(var aSrc, aDst; aCount : integer); 

function  IOS(n: integer):string; // IntToStr...
function  IOSL(n,len: integer):string; // IntToStr...
{$IFNDEF StaticModel}
function  Int64tostr(const n: int64):string;
{$ENDIF}
function  RealToStr(const n: double; l1,l2: integer):string;

function  IntCSStr(s : string):integer; { Считает контрольную сумму для строки }
function  RolCSStr(s : string):integer; { Считает контрольную сумму для строки }
function  WordCSStr(s : string):word;   { Считает контрольную сумму для строки }
procedure UpStr(var s: string);
function  Eval(s: string):string;
procedure RE(s: string); // raise exception
procedure RE_Call; // raise exception - invalid call
procedure RE_Demo;
procedure SaveObjectContents(o: TObject; s: TStream);
procedure LoadObjectContents(o: TObject; s: TStream);
procedure CopyObjectContents(src,dst: TObject);

Type
  TOneIn       = function(Input: pChar; Dim: integer):char; stdcall;
  TManyEqualIn = procedure(Inputs: pointer; InCount: integer; Output: pChar; dim: integer); stdcall;
  T2DiffIn     = procedure(In1: pChar; In2: char; Output: pChar; dim: integer); stdcall;

procedure FillPCharList(aPointerList: pointer; aCount: integer; aC: char); stdcall;

{$IFNDEF StaticModel}
// must be Dim>=1, no nil-parameters for all function subset
function  AND_str(Input: pChar; Dim: integer):char; overload; stdcall; assembler;
function  OR_str (Input: pChar; Dim: integer):char; overload; stdcall; assembler;
function  XOR_str(Input: pChar; Dim: integer):char; overload; stdcall; assembler;

procedure XOR_str(In1: pChar; In2: char; Output: pChar; dim: integer); overload; stdcall; assembler;
procedure AND_str(In1: pChar; In2: char; Output: pChar; dim: integer); overload; stdcall; assembler;
procedure OR_str (In1: pChar; In2: char; Output: pChar; dim: integer); overload; stdcall; assembler;

// must be InCount>=2
procedure AND_str(Inputs: pointer; InCount: integer; Output: pChar; dim: integer); overload; stdcall; assembler;
procedure OR_str (Inputs: pointer; InCount: integer; Output: pChar; dim: integer); overload; stdcall; assembler;
procedure XOR_str(Inputs: pointer; InCount: integer; Output: pChar; dim: integer); overload; stdcall; assembler;

procedure AND_str(Input, Output: pChar; dim: integer); overload; stdcall; assembler;
procedure OR_str (Input, Output: pChar; dim: integer); overload; stdcall; assembler;
procedure XOR_str(Input, Output: pChar; dim: integer); overload; stdcall; assembler;

function  AND_str(c1,c2: char):char; overload; assembler;
function  OR_str(c1,c2: char):char; overload; assembler;
function  XOR_str(c1,c2: char):char; overload; assembler;
{$ENDIF}

//procedure OR_str(c1,c2: char):char; overload; stdcall; assembler;
//procedure XOR_str(c1,c2: char):char; overload; stdcall; assembler;
// структура, описывающая метод класса (2 указателя -  на обьект и на метод)
type
  TClassMethod = record
	Method : pointer;
    Obj    : TObject;
  end;
{ Из метода класса выдергивает указатель на обьект, которому
  принадлежит этот метод. AClassMethod должен ОБЯЗАТЕЛЬНО быть
  методом класса (компилятор этого НЕ СМОЖЕТ ПРОВЕРИТЬ) !!!       }
function  CutObjectPtr(var AClassMethod):TObject;
function  CutMethodPtr(var AClassMethod):pointer;
function  ListCompare(a,b: pointer):integer; // сравнивает два TList

function  CalcFileSize(AName : string):integer;
function  GetKernelTime:TDateTime;
function  GetUserTime:TDateTime;
function  DecodeTimeToMS(T : TDateTime):integer;
function  DecodeTimeToS(T : TDateTime):integer;
function  DecodeTimeToStr(T : TDateTime):string;
function  UPint(n, numcount: integer):string;   // UPINT(15,4) = '0015'
function  GetRegKey(Root : dword; AKey : string): string;
procedure FreeObj(var Obj);
function  ClearStr(s : string; Dirt : TCharSet):string;
function StrToBoolean(s : string):boolean; // 1-0 Да-Нет Yes-No True-False
function BooleanToStr(b : boolean):string; // 1,0
function BoolToStr(C : boolean):string;   // true,false
function FindSubMenuWithTag(AParrent: TMenuItem; AGroup, ATag: integer):TMenuItem;
function NOD(a,b : integer):integer;
function NOK(a,b : integer):integer;
function HaveMetasymbols(const s: string):boolean;
function EqualStr(AMetaStr, AStr: string):boolean; // with metasymbols *,?
function EqualValueStr(AMetaStr, AStr: string):boolean; // with metasymbols *,?
function StrToTime(s : string):TTime; // Comp-8 byte
function TimeToStr(v : TTime):string; // Comp-8 byte
Function  TimePrefixToTime(S : string) : TTime;
procedure ForEachNode(ANode: TTreeNode; AEvent: TNotifyEvent);
procedure ForEachNodes(ANodes: TTreeNodes; AEvent: TNotifyEvent);
procedure CompToInteger(a: comp; var al,ah: integer);
function CompToInt(a: comp):integer;
Function CompToStr(V : comp) : string;
Function StrToComp(S : string) : comp;
function SetValidValue(AValue: string):string; // оставить только 1,0
function PValidValue(AValue: PChar):boolean; stdcall; // только 1,0 ?
procedure CopyPCharValue(Src, Dst: pChar; Count: integer); stdcall; // 0,1,Z, else -> 0
function ValidValue(AValue: string):boolean; // только 1,0 ?
(*function ExtractTime(ATime: TTime):TTime;
function ExtractTimeLevel(ATime: TTime; var Level: integer):TTime;*)
function HexCharToInt(c: char):integer;
function HexToInt(s: string):integer;
Function ListToStr(List : TList) : string;
Function StrToList(Path : string) : TList;
Function StrICompare(S1,S2 : string) : boolean;
Function StrToPChar(S : string) : PChar;
procedure SaveString(var s: string); // копирует в буфер, что бы не удалилась при приведении к PChar
function  CompareMem(var Src,Dst; Size: integer):integer; stdcall; // возвращает длину совпадающей части
function  ChangeLength(s: string; NewLength: integer; ChangeTail: boolean):string;
function  ChangeLengthC(s: string; NewLength: integer; ChangeTail: boolean; NewC: char):string;
procedure Log(s: string);   // add to log list (save to file on exit)
procedure RTLog(s: string); // add to log list (add to file immediately)
{$IFNDEF DInfo}
function  Touch(o: TPublic):pointer; // подключается к TPublic.
procedure DeTouch(var o);
{$ELSE}
function  Touch(o,owner: TPublic):pointer; // подключается к TPublic.
procedure DeTouch(var o,owner); 
{$ENDIF}
// (c) Арт
procedure SetTreeViewItemBold(TreeView: TTreeView; Item: TTreeNode; Bold: Boolean);
function  GetTreeViewItemBold(TreeView: TTreeView; Item: TTreeNode): Boolean;
procedure SetBi(s: PChar; count: integer); stdcall; // '0'-'0', '1'-'1', another- '0?1'
function  SetBiChar(c: char):char; // 0->0, 1->1, another -> (0 or 1)
function  ValidBiStr2(aStr: pChar; aCount: integer):boolean; // 0,1 only ?
function  ValidBiStr3(aStr: pChar; aCount: integer):boolean; // 0,1,Z only ?

function SetBtB(const Value,NoBit,NewVal:byte):byte; // Set bit in byte
function GetBtB(const Value,NoBit:byte):byte; // Get bit in byte
function SetBtW(const Value:word; NoBit,NewVal:byte):word; // Set bit in word
function GetBtW(const Value:word; NoBit:byte):byte; // Get bit in word
function SetBtI(const Value : integer; NoBit,NewVal:byte):byte; // Set bit in int
function GetBtI(const Value : integer; const NoBit:byte):byte; // Get bit in int

Function  SystemExchange(s : string; Src,Dst : word):string;
Function  SystemExchangeSilence(s : string; Src,Dst : word):string;

function  ValueToBinValue(const S : string) : string; // System#Value# -> BinValue
function  ValueToInt(const S : string) : integer; // System#Value# -> Integer

{$IFDEF Debug} function CreateObjectID:integer; {$ENDIF}
{$IFDEF InHLCCAD}
procedure RegClass(c: TClass);
function  GetClass(AName: string): TClass;
{$ENDIF}

implementation

{$IFDEF HLCCAD}
Uses
  Modeling, ModelingSession, Dialogs, ClassRegister, uStrs;
{$ELSE}
uses
  uStrs;
{$ENDIF}

{$IFDEF Debug}
Const
  InternalObjectID : integer = 0;
{$ENDIF}

{$IFDEF InHLCCAD}
constructor TSharedModel.create;
var p: pointer;
begin
  inherited;
  p := Self;
  //SharedN :=Session.Shared.Add(Self);
  SharedN :=Session.Shared.Add(p);
end;

destructor  TSharedModel.destroy;
begin
  if SharedN<0 then RE('Dastructing fail');
  Session.Shared[SharedN] := nil;
  SharedN := -1;
  inherited;
end;
{$ENDIF}

{$IFDEF Debug}
function CreateObjectID:integer;
begin
  inc(InternalObjectID);
  Result:=InternalObjectID;
end;
{$ENDIF}

procedure SetTreeViewItemBold(TreeView: TTreeView; Item: TTreeNode; Bold: Boolean);
var
  TVItem: TTVItem;
begin
  SendMessage(TreeView.Handle,TVM_GETITEM,0,Integer(@TVItem));
  TVItem.mask:=TVIF_STATE;
  if Bold then
    begin
      TVItem.state:=TVItem.state or TVIS_BOLD;
      TVItem.stateMask:=TVItem.stateMask or TVIS_BOLD;
    end;
  TVItem.hItem:=Item.ItemId;
  SendMessage(TreeView.Handle,TVM_SETITEM,0,Integer(@TVItem));
  Item.SelectedIndex:=Ord(Bold);
end;

function GetTreeViewItemBold(TreeView: TTreeView; Item: TTreeNode): Boolean;
var
  TVItem: TTVItem;
  P: Pointer;
begin
  TVItem.hItem:=Item.ItemId;
  P:=@TVItem;
  SendMessage(TreeView.Handle,TVM_GETITEM,0,Integer(P));
  GetTreeViewItemBold:=((TVItem.state and TVIS_BOLD) = TVIS_BOLD);
end;

// Must be: ax1<=ax2, bx1<=bx2
function  CommonPart(ax1,ax2,bx1,bx2: integer; var l,r: integer):boolean;
begin
  Result := (bx1<=ax2) and (bx2>=ax1);
  if not Result then exit;
  if ax1>bx1 then l:=ax1 else l:=bx1; // bx1:=max(ax1,bx1);
  if ax2<bx2 then r:=ax2 else r:=bx2; // bx2:=min(ax2,bx2);
end;

//=============================================================================
constructor TRestrictedList.Create(var aBuffer; aBufSize : integer);
begin
  List      := @aBuffer;
  fItemSize := aBufSize div SizeOf(pointer);
end;

function    TRestrictedList.Add(aItem : pointer):integer;
begin
  if Count>=fItemSize then
    begin
      result   := -1;
      overflow := true;
      exit;
    end;
  List[Count] := aItem;
  result      := Count;
  inc(Count);
end;

// ========================== TStaticMemorial =================================
constructor TStaticMemorial.Create(aBuffer : pointer; aBufSize : integer);
begin
  inherited create;
  fBuffer    := aBuffer;
  fBufSize   := aBufSize;
  FreeMemory;
end;

function  TStaticMemorial.GetMemory(Size: integer):pointer;
begin
  if fLeft<Size then RE_DEMO;
  result := fCurrent;
  inc(fCurrent, Size);
  dec(fLeft, Size);
end;
              
function  TStaticMemorial.CreateObj(c: TClass):pointer; // у таких обьектов нельзя вызывать деструктор!
begin
  Result := c.InitInstance(GetMemory(c.InstanceSize));
end;

procedure TStaticMemorial.FreeMemory;
begin
  fCurrent   := fBuffer; // first free byte pointer
  fLeft      := fBufSize;
end;

// ========================== TMemorial =======================================
{$IFDEF Debug}
procedure   TMemorial.AboutMyself(D : TStrings);
begin
  inherited AboutMyself(D);
  D.Add('Total memory used: '+IntToStr(TotalSize));
end;
{$ENDIF}

constructor TMemorial.Create;
begin
  inherited Create;
  List := TList.Create;
  FreeNum := 1;
end;

destructor  TMemorial.Destroy;
begin
  FreeMemory;
  List.Free;
  inherited destroy;
end;

function    TMemorial.CreateObj(c: TClass):pointer;
begin
  Result := c.InitInstance(GetMemory(c.InstanceSize));
end;

function    TMemorial.GetMemory(Size: integer):pointer;
var
  n: integer;
  p: pointer;
begin
  if PageSize-FreeNum>Size then
    begin
      Result := @LastPage[FreeNum];
      inc(FreeNum, Size);
      exit;
    end;
  n := Max(tmBlockSize, Size);
{$IFDEF HLCCAD} CheckLowMemory; {$ENDIF}
  GetMem(p, n);
  try
    List.Add(p);
  except
    FreeMem(p);
    raise;
  end;
  inc(TotalSize, n);
  LastPage := p;
  PageSize := n;
  FreeNum  := Size;
  Result   := @LastPage[0];
end;

procedure   TMemorial.FreeMemory;
var i: integer;
begin
  if Assigned(List) then
    begin
      for i:=0 to List.Count-1 do
        FreeMem(List.List[i]);
      List.Clear;
    end;
  TotalSize := 0;
end;

{====================== TPublic ==================================}
function TPublic.QueryInterface(const IID: TGUID; out Obj): Integer; stdcall;
const
  E_NOINTERFACE = HResult($80004002);
begin
  if GetInterface(IID, Obj) then Result := 0 else Result := E_NOINTERFACE;
end;

function TPublic._AddRef: Integer; stdcall;
begin
  Attach{$IFDEF DInfo}(self){$ENDIF};
  Result:=FLinks;
end;

function TPublic._Release: Integer; stdcall;
begin
  Result:=FLinks-1;
  Detach{$IFDEF DInfo}(Self){$ENDIF};
end;

//{$IFDEF InHLCCAD}
procedure TPublic.Save(S: TSaver);
begin
  s.Stream.Write(FLinks, SizeOf(FLinks));
end;

procedure TPublic.Load(S: TLoader);
begin
  s.Stream.Read(FLinks, SizeOf(FLinks));
end;
//{$ENDIF}

procedure   TPublic.CorrectPtr(ACorrector: TPtrCorrector);
begin
end;

constructor TPublic.Create;
begin
  inherited Create;
  FLinks:=0;
end;

destructor  TPublic.Destroy;
begin
  {$IFDEF DInfo} FDebugLinks.Free; {$ENDIF}
  try
    if FLinks>0 then
      begin
        flinks := 0;
//        Raise EInvalidDestruction.Create('Попытка уничтожить используемый обьект! (SystemPlus.pas (TPublic.destroy))');
      end;
  finally
    inherited Destroy;
  end;
end;

procedure   TPublic.DetachAll;
begin
  if not Assigned(Self) then exit;
  {$IFDEF InHLCCAD}
  if fLinks<=0 then
    begin
      RTLog('Internal failure '+TimeToStr(Now)+' SystemPlus.TPublic.detachAll');
      exit;
    end;
  {$ENDIF}
  FLinks:=0;
  Free;
end;

procedure   TPublic.DetachP(var WhereIAm);
var p: pointer absolute WhereIAm;
begin
  if not Assigned(Self) then exit;
  {$IFDEF InHLCCAD}
  if fLinks<=0 then
    begin
      RTLog('Internal failure '+TimeToStr(Now)+' SystemPlus.TPublic.detachP');
      exit;
    end;
  {$ENDIF}
  dec(FLinks);
  if FLinks>0 then exit;
  Free;
  p:=nil;
end;

//============================================================================
{$IFNDEF DInfo}
procedure   TPublic.Attach;
begin
  if not Assigned(Self) then exit;
  inc(FLinks);
end;

procedure   TPublic.Detach;
begin
  if not Assigned(Self) then exit;
  {$IFDEF InHLCCAD}
  if fLinks<=0 then
    begin
      RTLog('Internal failure '+TimeToStr(Now)+' SystemPlus.TPublic.detach');
      exit;
    end;
  {$ENDIF}
  dec(FLinks);
  if FLinks<=0 then Free;
end;
{$ENDIF}

{$IFDEF DInfo}
procedure   TPublic.Attach(P : TObject);
begin
  if self=nil then exit;
  inc(FLinks);
  if P=nil then exit;
  if FDebugLinks=nil then FDebugLinks:=TStringList.Create;
  FDebugLinks.AddObject(P.ClassName,P);
  if P.ClassName='TNotContactModel' then
    P:=nil else
  if (P.ClassName='TInOutContactModel') and (ClassName='TGroupHistory') then
    P:=nil;
end;

procedure   TPublic.Detach(P : TObject);
var I : integer;
begin
  if not Assigned(Self) then exit;
  if (FDebugLinks<>nil) and (P<>nil) then
    begin
      I:=FDebugLinks.IndexOfObject(P);
      if I>=0 then FDebugLinks.Delete(I)
        else raise Exception.Create('Incorrect erasing object');
      if (FLinks<2) and (FDebugLinks.Count>0) then
        raise Exception.Create('Incorrect erasing object');
    end;
//  else raise Exception.Create('Incorrect erasing object');
  {$IFDEF InHLCCAD}
  if fLinks<=0 then
    begin
      RTLog('Internal failure '+TimeToStr(Now)+' SystemPlus.TPublic.detach');
      exit;
    end;
  {$ENDIF}
  dec(FLinks);
  if FLinks<=0 then Free;
end;
{$ENDIF}

//============================================================================

procedure   TPublic.DetachN(n : integer);
begin
  if not Assigned(Self) then exit;
  dec(FLinks,n);
  if FLinks<=0 then Free;
end;

procedure   TPublic.AttachN(n : integer);
begin
  if not Assigned(Self) then exit;
  inc(FLinks,n);
  if FLinks<=0 then Free;
end;

{$IFDEF Debug}
procedure   TPublic.AboutMyself(D : TStrings);
{$IFDEF DInfo}
var
  I : integer;
  S : string;
{$ENDIF}
begin
  inherited AboutMyself(D);
  D.Add('Public links: '+IntToStr(FLinks));
  {$IFDEF DInfo}
  if FDebugLinks<>nil then
    begin
      D.Add('Linked owner:');
      For I:=0 to FDebugLinks.Count-1 do
        begin
          try
            TObject(FDebugLinks.Objects[I]).ClassName;
          except
            on e : Exception do S:='ERROR';
          end;
          D.Add(IntToStr(I)+'. '+FDebugLinks[I]+'   '+S);
        end;
    end;
  {$ENDIF}
end;
{$ENDIF}

{======================================================================}

constructor TSemafor.Create;
{ Для постоянного владельца }
begin
  inherited Create;
  FRequered:=false;
  FFree:=false;
end;

procedure TSemafor.GiveResource; { Предоставить ресурс другим }
begin
  if not ResourceRequered then exit;
  ResourceFree:=true;
  while ResourceRequered do;
  ResourceFree:=False;
end;

{ Для временных пользователей ресурса }
procedure TSemafor.GetResource;
begin
  while ResourceRequered do;
  ResourceRequered:=true;    { Запрос на ресурс к владельцу }
  repeat until ResourceFree; { Ждать разрешение на работу с ресурсом }
end;

procedure TSemafor.FreeResource;
begin
  ResourceRequered:=false;       { Освободить ресурс }
  repeat until not ResourceFree; { Подождать пока хозяин его займет }
end;

{======================================================================}

procedure TBitArray.SetBitSize(ASize : integer);
begin
  FBitSize:=ASize;
  FBufSize:=((ASize div 32)+Sign(ASize mod 32))*4;
  ReallocMem(FMem,FBufSize);
end;

constructor TBitArray.Create(ABitSize : integer);
begin
  inherited Create;
  Capacity:=ABitSize;
end;

constructor TBitArray.CreateAt(aBuf: pointer; aBitSize: integer);
begin
  inherited Create;
  FBitSize := aBitSize;
  FBufSize := (aBitSize div 8) + Sign(aBitSize mod 8);
  FMem     := aBuf;
end;

constructor TBitArray.Copy(Pattern : TBitArray);
begin
  if not Assigned(Pattern) then fail;
  Create(Pattern.Capacity);
  Move(Pattern.Buffer^, Buffer^, Pattern.Size);
end;

destructor  TBitArray.Destroy;
begin
  ReallocMem(FMem,0);
  FMem:=nil;
  inherited Destroy;
end;

{$IFNDEF NoAsm}
Procedure   TBitArray.WriteBit(AAddr : integer; ABit : byte);
begin
  Inc(ABit, byte('0'));
  StrToBit(@ABit, FMem^, AAddr, 1); // WriteStr(AAddr, 1, @ABit);
end;
{$ELSE}
Procedure   TBitArray.WriteBit(AAddr : integer; ABit : byte);
var
  P : PBytes;
  b : byte;
  a : integer;
begin
  P:=FMem;
  A:=AAddr div 8;
  B:=1 shl (AAddr mod 8);
  if ABit=1 then
    P^[a]:=P^[a] or b
  else
    P^[a]:=P^[a] and not b;
end;
{$ENDIF}

Procedure   TBitArray.WriteCharBit(AAddr : integer; ABit : char);
Begin
  WriteBit(AAddr,byte(ABit)-byte('0'));
End;

class  procedure TBitArray.BitToStr(var Src; Dst: PChar; Addr,Count: integer); assembler; stdcall;
Asm
    pushad
    push esi
    push edi

    mov esi,Src //Self.FMem
    mov edi,Dst //S
    mov ecx,Count
    cmp ecx,0
    jle @3
    add edi,ecx
    dec edi

    mov eax,Addr
    mov edx,eax
    shr eax,3
    and edx,7
    add esi,eax
{ esi-FMem   edi-end of S   edx-AAddr mod 8   ecx-count  }

    lodsb

    mov ebx,ecx
    mov ecx,edx
    shr al,cl //shl al,cl
    mov ecx,ebx

    sub edx,8
    neg edx
{ AL-(B shr (AAddr mod 8))    ECX-Count     DL-(8-AAddr mod 8)
  EBX,DH - free                                                }
    mov bl,1 //128
    mov bh,'0'
    mov dh,8
@1:
    mov ah,al
    and al,bl { 1 }
//    rol al,1
    add al,bh {'0'}

    mov [edi],al
    dec edi
//    stosb

    mov al,ah
    shr al,1 //shl al,1
    dec dl
    jne @2

    lodsb
    mov dl,dh { 8 }

@2:
    loop @1

@3:
    pop edi
    pop esi
    popad
End;

procedure TBitArray.MoveBits(SrcAddr, DstAddr, Count : integer; Var DstBuf);
begin
  BitToBit(FMem^, DstBuf, SrcAddr, DstAddr, Count);
end;

class  procedure TBitArray.BitToBit(var Src, Dst; SrcAddr, DstAddr, Count: integer);
var
  ByteSrcAddr, LSize, RSize: integer;
  b: byte;
begin
  ByteSrcAddr := SrcAddr div 8;
  RSize := SrcAddr mod 8;
  LSize := 8-RSize;
  if RSize>0 then // если есть "голова"
    begin
      b := PBytes(@Src)[ByteSrcAddr] shr RSize;
      BufToBit(b, Dst, DstAddr, LSize);
      inc(ByteSrcAddr);
      inc(DstAddr, LSize);
      dec(Count, LSize);
    end;
  BufToBit(PBytes(@Src)[ByteSrcAddr], Dst, DstAddr, Count);
end;

class  function  TBitArray.BitSize (StrSize: integer):integer;
begin
  Result := StrSize div 8 + Sign(StrSize mod 8);
end;

class  procedure TBitArray.StrToBit(Src: PChar; var Dst; Addr,Count: integer); assembler; stdcall;
Asm
    pushad
    push esi
    push edi
//    mov edi,FMem
//    mov edi,Self[edi]
    mov edi,Dst //Self.FMEm
    mov esi,Src
    mov ecx,Count
    cmp ecx,0
    jle @3
    add esi,ecx
    dec esi

    mov eax,Addr
    mov edx,eax
    shr eax,3
    and edx,7
    add edi,eax
{ edi-FMem esi-end of S   edx-AAddr mod 8   ecx-count  }
    mov ah,1 //128
    mov ebx,ecx
    mov ecx,edx
    shl ah,cl //shr ah,cl
    mov ecx,ebx

    sub edx,8
    neg edx
{ AH-(1 shl (AAddr mod 8))    ECX-Count     DL-(8-AAddr mod 8)
  EBX,DH - free                                                }
@1:
    mov al,[esi]
    dec esi
    //lodsb
    cmp al,'0'
    jne @4
{ Пишем 0 }
    not ah
    and [edi],ah
    not ah
    jmp @5

@4:
{ ПИшем 1 }
    or [edi],ah
@5:
    shl ah,1 // shr ah,1
    dec dl
    jne @2

    inc edi
    mov dl,8
    mov ah,1 //128

@2:
    loop @1

@3:
    pop edi
    pop esi
    popad
End;

{$IFNDEF NoAsm}
Function TBitArray.ReadBit(AAddr : integer):byte;
begin
  BitToStr(FMem^, @Result, AAddr, 1); // ReadStr(AAddr,1,@Result);
  Dec(Result,byte('0'));
end;
{$ELSE}
Function TBitArray.ReadBit(AAddr : integer):byte;
var
  P : PBytes;
  b : byte;
  a : integer;
begin
  P:=FMem;
  A:=AAddr div 8;
  B:=1 shl (AAddr mod 8);
  if (P^[a] and b)<>0 then
    ReadBit:=1
  else
    ReadBit:=0;
End;
{$ENDIF}

Function TBitArray.ReadCharBit(AAddr : integer):char;
Begin
  ReadCharBit:=char(ReadBit(AAddr)+byte('0'));
End;

{$IFDEF NoAsm}
function TBitArray.Read(Addr,Count : integer):string;
Var
  i : integer;
begin
  if Addr+Count>Capacity then Count:=Capacity-Addr;
  SetLength(Result,Count);
  for i:=Addr to Addr+Count-1 do
    Result[Count-(i-Addr)]:=CharBits[i];
end;
{$ELSE}

function TBitArray.Read(Addr,Count : integer):string;
begin
  if Addr+Count>Capacity then Count:=Capacity-Addr;
  SetLength(Result,Count);
  BitToStr(FMem^, PChar(Result), Addr, Count); // ReadStr(Addr,Count,@Result[1]);
end;
{$ENDIF}

{$IFDEF NoAsm}
procedure   TBitArray.WritePChar(Addr : integer; Value : PChar);
begin
  inc(addr, length(Value)-1);
  while value^<>#0 do
    begin
      CharBits[Addr]:=Value^;
      inc(Value);
      dec(addr);
    end;
end;
{$ELSE}

procedure   TBitArray.WritePChar(Addr : integer; Value : PChar);
var
  i : integer;
begin
  i:=Length(Value);
  {$IFDEF Debug} if Addr+i>Capacity then RE('range check error'); {$ENDIF}
  if i>0 then
    StrToBit(Value, FMem^, Addr, length(value)); // WriteStr(Addr,i,@Value[1]);
end;
{$ENDIF}

procedure   TBitArray.Write(Addr : integer; Value : string);
begin
  WritePChar(Addr, PChar(value));
end;

{$IFDEF NoAsm}
procedure TBitArray.ReadToPChar(Addr,Count : integer; Dst : PChar);
Var
  i : integer;
begin
  if Addr+Count>Capacity then Count:=Capacity-Addr;
  Dst[Count]:=#0;
  for i:=Addr to Addr+Count-1 do
    Dst[Count-(i-Addr+1)]:=CharBits[i];
end;
{$ELSE}

procedure TBitArray.ReadToPChar(Addr,Count : integer; Dst : PChar);
begin
  if Addr+Count>Capacity then Count:=Capacity-Addr;
  Dst[Count]:=#0;
  BitToStr(FMem^, Dst, Addr, Count);// ReadStr(Addr,Count,@Dst[0]);
end;
{$ENDIF}

constructor TBitArray.LoadFromStream(S : TStream);
begin
  inherited Create;
  S.Read(FBitSize,SizeOf(FBitSize));
  SetBitSize(FBitSize);
  S.Read(FMem^,FBufSize);
end;

procedure   TBitArray.Store(S : TStream);
begin
  S.Write(FBitSize,SizeOf(FBitSize));
  S.Write(FMem^,FBufSize);
end;

procedure   TBitArray.Fill(C : char);
begin
  if c='0' then c:=#0 else c:=#255;
  FillChar(FMem^,FBufSize,C);
end;

procedure   TBitArray.FillByte(C : byte);
begin
  FillChar(FMem^,FBufSize,C);
end;

procedure   TBitArray.WriteBytes(Addr,Count : integer; Var Buf);
Begin
  Move(Buf,FMem^[Addr],Count);
End;

procedure   TBitArray.ReadBytes(Addr,Count : integer; Var Buf);
Begin
  Move(FMem^[Addr],Buf,Count);
End;

procedure   TBitArray.Past(aPattern: TBitArray); // сколько можно - пишет в себя из Pattern
begin
  Move(aPattern.fMem[0], fMem[0], Min(Size, aPattern.Size));
end;

procedure   TBitArray.ReadBits(Addr,Count : integer; Var DstBuf);
begin
  BitToBuf(FMem^, DstBuf, Addr, Count);
end;

class  procedure TBitArray.BitToBuf(var aSrc,DstBuf; Addr,Count: integer);
Var
  v, Rest, LSize, RSize: byte;
  SrcAddr, DstAddr, DstSize: integer;
  Src, Dst: PBytes;
Begin
  // -----------------------------------------------------------------------
  // Если возможно - просто копируем байты
  // -----------------------------------------------------------------------
  if Count<1 then exit;// else Dst:=@DstBuf;
  if (Addr mod 8>0) or (Count mod 8>0) then Dst:=@DstBuf else
    begin
      Move(PBytes(@aSrc)[Addr div 8], DstBuf, Count div 8);
      exit;
    end;

  // -----------------------------------------------------------------------
  // Адреса и размеры
  // -----------------------------------------------------------------------
  DstSize  := Count div 8; // целых 8-слов на выходе
  SrcAddr  := Addr div 8;  // адрес источника (номер
  RSize    := Addr mod 8;
  LSize    := 8 - RSize;
  Src      := @aSrc;
  Rest     := Src[SrcAddr];
  // -----------------------------------------------------------------------
  // Записываем целые слова
  // -----------------------------------------------------------------------
  if DstSize>0 then
  if LSize=0 then
    begin
      Move(Src[SrcAddr], Dst[0], DstSize);
      inc(SrcAddr, DstSize);
      Rest:=Src[SrcAddr];
    end
  else
{$IFDEF NoAsm}
   for DstAddr:=0 to DstSize-1 do
      begin
        Inc(SrcAddr);
        Dst[DstAddr] := (Rest shr RSize) or (Src[SrcAddr] shl LSize);
        Rest := Src[SrcAddr];
      end;
{$ELSE}
    Asm
      pushad
      push esi
      push edi
      mov edx,DstSize

      mov esi,Src
      add esi,SrcAddr
      inc esi
      mov edi,Dst
      add SrcAddr, edx

      mov ah,Rest
      mov bl,RSize
      mov bh,LSize

// =========== Основной цикл ===============
@1:   lodsb
      mov ch,al // al,ch := Src[SrcAddr]
      mov cl,bh
      shl al,cl
      mov cl,bl
      shr ah,cl
      or  al,ah
      stosb
      mov ah,ch

      dec edx
      jnz @1
// =========================================

@en:  mov Rest,ah
      pop edi
      pop esi
      popad
    End;
{$ENDIF}

  // -----------------------------------------------------------------------
  // Записываем остаток (последнее слово - неполное)
  // -----------------------------------------------------------------------
  if Count mod 8=0 then exit;
  DstAddr      := DstSize;
  Rest         := byte(Rest shr RSize);
// Нужна проверка, что еще не все биты выбраны - вдруг след. байта нет ?
  if Count>LSize+DstSize*8 then
    Rest       := byte(Rest or (Src[SrcAddr+1] shl LSize));
  V            := byte($FF shl (Count mod 8));
  Dst[DstAddr] := (Dst[DstAddr] AND V) or (Rest and not V);
End;

procedure   TBitArray.WriteBits(Addr,Count : integer; Var SrcBuf);
begin
  BufToBit(SrcBuf, FMem^, Addr, Count);
end;

class  procedure TBitArray.BufToBit(var SrcBuf, aDst; Addr,Count: integer);
Var
  Rest, LSize, RSize: byte;
  SrcSize, RestSize, {$IFDEF NoAsm} SrcAddr, {$ENDIF} DstAddr: integer;
  Src, Dst: PBytes;
Begin
  // -------------------------------------------------------------------------
  // Если возможно - просто пересылаем байты
  // -------------------------------------------------------------------------
  if Count<1 then exit;// else Src:=@SrcBuf;
  if (Addr mod 8>0) or (Count mod 8>0) then Src:=@SrcBuf else
    begin
      Move(SrcBuf, PBytes(@aDst)[Addr div 8], Count div 8);
      exit;
    end;

  // -------------------------------------------------------------------------
  // Записываем сначала все целые слова (т.е. все, кроме неполного последнего)
  // -------------------------------------------------------------------------
  SrcSize  := Count div 8; // целых 8-слов на входе
  DstAddr  := Addr div 8;
  RSize    := Addr mod 8;
  LSize    := 8 - RSize;
  Dst      := @aDst;
  Rest     := Dst[DstAddr] and ($FF shr LSize); //($FF shl RSize); // Первый остаток!
  if SrcSize>0 then
  if LSize=0 then
    begin
      Move(Src[0], Dst[DstAddr], SrcSize);
      inc(DstAddr, SrcSize);
      Rest:=Src[SrcSize-1] shr LSize;
    end
  else
{$IFDEF NoAsm}
    for SrcAddr:=0 to SrcSize-1 do
      begin
        Dst[DstAddr] := Rest or (Src[SrcAddr] shl RSize);
        Rest := Src[SrcAddr] shr LSize; //byte(Src[SrcAddr] shl RSize);
        inc(DstAddr);
      end;
{$ELSE}
    Asm
      pushad
      push esi
      push edi
      mov edx,SrcSize
      mov esi,Src
      mov edi,Dst
      add edi,DstAddr
      add DstAddr,edx

      mov bl,LSize
      mov bh,RSize
      mov ah,Rest


@1:   lodsb
      mov ch,al // ch,al := Src[SrcAddr]
      mov cl,bh
      shl al,cl
      or  al,ah
      mov ah,ch
      mov cl,bl
      shr ah,cl
      stosb

      dec edx
      jnz @1

      mov Rest,ah
      pop edi
      pop esi
      popad
    End;
{$ENDIF}

  // -------------------------------------------------------------------------
  // Дописываем остаток в последнее слово
  // -------------------------------------------------------------------------
  Dst[DstAddr]:=(Dst[DstAddr] and ($FF shl RSize)) or Rest;

  // ---------------------------------------------------------------------
  // Теперь запишем последнее (НЕПОЛНОЕ!) слово из Dst (если такое есть).
  // ---------------------------------------------------------------------
  if Count mod 8=0 then exit;
  // Сначала пишем то, что влазит в текущее
  RestSize := Count mod 8;
  Rest     := Src[SrcSize] and byte($FF shr (8 - RestSize));
  DstAddr  := (Addr + Count - RestSize) div 8;
  RSize    := (Addr + Count - RestSize) mod 8;
  LSize    := 8 - RSize;
  Dst[DstAddr] := byte(Dst[DstAddr] and
                  (($FF shr LSize) or ($FF shl (RSize + RestSize))) or
                  (Rest shl RSize));
  // Допишем часть в новое слово (если цепляем и его)
  if (RSize + RestSize)<=8 then exit else inc(DstAddr);
  Count:=byte($FF shl ((RSize + RestSize) mod 8)); // Это уже не счетчик, а маска!!!
  Dst[DstAddr] := Dst[DstAddr] and Count
                            or
                  (Rest shr LSize) and not Count;
End;

procedure   TBitArray.FillWord(C : word); assembler;
Asm
  pushad
  push edi
  mov edi,Self.FMem
  mov ecx,Self.FBufSize
  shr ecx,1
  mov ax,c
  xchg al,ah
  rep stosw
  pop edi
  popad
End;

procedure   TBitArray.FillInt(n : integer); assembler;
Asm
  pushad
  push edi
  mov edi,Self.FMem
  mov ecx,Self.FBufSize
  shr ecx,2
  mov eax,n
  xchg al,ah
  ror  eax,16
  xchg al,ah
  rep stosd
  pop edi
  popad
End;

{$IFDEF HLCCAD}
procedure   TBitArray.FillBy(const aFillType: TMemorySet);
begin
  case aFillType.SType of
    mtRandom : fillrnd;
    mtByte   : fillbyte (aFillType.Constant);
    mtWord   : fillword (aFillType.Constant);
    mtDWord  : fillint  (aFillType.Constant);
  end;
end;
{$ENDIF}

procedure   TBitArray.FillRnd;
begin
  FillRandom(FMem^,FBufSize);
end;

function    TBitArray.Equal(aPattern: TBitArray):boolean; // equal contents ?
begin
  if Capacity = aPattern.Capacity then
    Result:=CompareMem(Buffer^, Buffer^, bitSize(Capacity))=bitSize(Capacity)
  else
    Result := false;
end;

{$IFDEF Debug}
procedure   TBitArray.AboutMyself(D : TStrings);
begin
  inherited AboutMyself(D);
  D.Add('');
  D.Add('Size : '+IntToStr(Capacity));
  D.Add(Read(0,Min(2048,Capacity)));
  D.Add('');
end;

{$ENDIF}

{======================================================================}
(*
{$IFNDEF NoAsm}
Procedure   TLRBitArray.WriteBit(AAddr : integer; ABit : byte);
begin
  Inc(ABit, byte('0'));
  WriteStr(AAddr, 1, @ABit);
end;
{$ELSE}
Procedure   TLRBitArray.WriteBit(AAddr : integer; ABit : byte);
var
  P : PBytes;
  b : byte;
  a : integer;
begin
  P:=FMem;
  A:=AAddr div 8;
  B:=128 shr (AAddr mod 8);
  if ABit=1 then
    P^[a]:=P^[a] or b
  else
    P^[a]:=P^[a] and not b;
end;
{$ENDIF}

Procedure   TLRBitArray.WriteCharBit(AAddr : integer; ABit : char);
Begin
  WriteBit(AAddr,byte(ABit)-byte('0'));
End;

procedure TLRBitArray.ReadStr(AAddr,Count : integer; s : pointer); assembler;
Asm
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    mov esi,Self.FMem
    mov edi,S
    mov ecx,Count
    cmp ecx,0
    jle @3
    mov eax,AAddr
    mov edx,eax
    shr eax,3
    and edx,7
    add esi,eax
{ esi-FMem edi-S   edx-AAddr mod 8   ecx-count  }
    lodsb
    mov ebx,ecx
    mov ecx,edx
    shl al,cl //! shr
    mov ecx,ebx

    sub edx,8
    neg edx
{ AL-(B shr (AAddr mod 8))    ECX-Count     DL-(8-AAddr mod 8)
  EBX,DH - free                                                }
    mov bl,128
    mov bh,'0'
    mov dh,8
@1:
    mov ah,al
    and al,bl { 1 }
    rol al,1
    add al,bh {'0'}
    stosb
    mov al,ah
    shl al,1
    dec dl
    jne @2

    lodsb
    mov dl,dh { 8 }

@2:
    loop @1

@3:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
End;

procedure TLRBitArray.WriteStr(AAddr,Count : integer; s : pointer); assembler;
Asm
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
//    mov edi,FMem
//    mov edi,Self[edi]
    mov edi,Self.FMEm
    mov esi,S
    mov ecx,Count
    cmp ecx,0
    jle @3
    mov eax,AAddr
    mov edx,eax
    shr eax,3
    and edx,7
    add edi,eax
{ edi-FMem esi-S   edx-AAddr mod 8   ecx-count  }
    mov ah,128
    mov ebx,ecx
    mov ecx,edx
    shr ah,cl
    mov ecx,ebx

    sub edx,8
    neg edx
{ AH-(1 shr (AAddr mod 8))    ECX-Count     DL-(8-AAddr mod 8)
  EBX,DH - free                                                }
@1:
    lodsb
    cmp al,'0'
    jne @4
{ Пишем 0 }
    not ah
    and [edi],ah
    not ah
    jmp @5

@4:
{ ПИшем 1 }
    or [edi],ah
@5:
    shr ah,1
    dec dl
    jne @2

    inc edi
    mov dl,8
    mov ah,128

@2:
    loop @1

@3:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
End;

{$IFNDEF NoAsm}
Function TLRBitArray.ReadBit(AAddr : integer):byte;
begin
  ReadStr(AAddr,1,@Result);
  Dec(Result,byte('0'));
end;
{$ELSE}
Function TLRBitArray.ReadBit(AAddr : integer):byte;
var
  P : PBytes;
  b : byte;
  a : integer;
begin
  P:=FMem;
  A:=AAddr div 8;
  B:=1 shl (AAddr mod 8);
  if (P^[a] and b)<>0 then
    ReadBit:=1
  else
    ReadBit:=0;
End;
{$ENDIF}

Function TLRBitArray.ReadCharBit(AAddr : integer):char;
Begin
  ReadCharBit:=char(ReadBit(AAddr)+byte('0'));
End;

function TLRBitArray.Read(Addr,Count : integer):string;
{$IFDEF NoAsm}
Var
  i : integer;
{$ENDIF}
begin
  if Addr+Count>Capacity then Count:=Capacity-Addr;
  SetLength(Result,Count);
{$IFDEF NoAsm}
  for i:=Addr to Addr+Count-1 do
    Result[i-Addr+1]:=CharBits[i];
{$ELSE}
  ReadStr(Addr,Count,@Result[1]);
{$ENDIF}
end;

procedure   TLRBitArray.Write(Addr : integer; Value : string);
var
  i : integer;
begin
{$IFDEF NoAsm}
  for i:=1 to Length(Value) do
    CharBits[Addr+i-1]:=Value[i];
{$ELSE}
  i:=Length(Value);
  if Addr+i>Capacity then i:=Capacity-Addr;
  if i>0 then
    WriteStr(Addr,i,@Value[1]);
{$ENDIF}
end;

procedure TLRBitArray.ReadToPChar(Addr,Count : integer; Dst : PChar);
{$IFDEF NoAsm}
Var
  i : integer;
{$ENDIF}
begin
  if Addr+Count>Capacity then Count:=Capacity-Addr;
  Dst[Count]:=#0;
{$IFDEF NoAsm}
  for i:=Addr to Addr+Count-1 do
    Dst[i-Addr]:=CharBits[i];
{$ELSE}
  ReadStr(Addr,Count,@Dst[0]);
{$ENDIF}
end;

procedure   TLRBitArray.WriteBytes(Addr,Count : integer; Var Buf);
Begin
  Move(Buf,FMem^[Addr],Count);
End;

procedure   TLRBitArray.ReadBytes(Addr,Count : integer; Var Buf);
Begin
  Move(FMem^[Addr],Buf,Count);
End;

procedure   TLRBitArray.ReadBits32(Addr,Count : integer; Var DstBuf);
Var
  v, Rest: integer; //byte;
  SrcAddr, DstAddr, DstSize, LSize, RSize: integer;
  Src, Dst: PInts; //PBytes;
Begin
  // -----------------------------------------------------------------------
  // Если возможно - просто копируем байты
  // -----------------------------------------------------------------------
  if Count<1 then exit else Dst:=@DstBuf;

  // -----------------------------------------------------------------------
  // Адреса и размеры
  // -----------------------------------------------------------------------
  DstSize  := Count div 32; // целых 32-слов на выходе
  SrcAddr  := Addr div 32;  // адрес источника (номер
  LSize    := Addr mod 32;
  RSize    := 32 - LSize;
  Src      := PInts(FMem);
  Rest     := Src[SrcAddr];
  // -----------------------------------------------------------------------
  // Записываем целые слова
  // -----------------------------------------------------------------------
  if DstSize>0 then
  if LSize=0 then
    begin
      Move(Src[SrcAddr], Dst[0], DstSize*4);
      inc(SrcAddr, DstSize);
      Rest:=Src[SrcAddr];
    end
  else
    for DstAddr:=0 to DstSize-1 do
      begin
        v:=(Rest shl LSize);
        Inc(SrcAddr);
        Rest:=Src[SrcAddr];
        Dst[DstAddr] := V or (Rest shr RSize);
      end;

  // -----------------------------------------------------------------------
  // Записываем остаток (последнее слово - неполное)
  // -----------------------------------------------------------------------
  if Count mod 32=0 then exit;
  DstAddr := DstSize;
  v       := (Rest shl LSize);
  // Если LSize=0, значит в V уже все биты
  if LSize<>0 then
    begin
      Inc(SrcAddr);
      Rest := Src[SrcAddr];
      V    := V or (Rest shr RSize);
    end;
  Rest         := $FFFFFFFF shr (Count mod 32);
  Dst[DstAddr] := (Dst[DstAddr] AND Rest) or (V and not Rest);
End;

procedure   TLRBitArray.WriteBits32(Addr,Count : integer; Var SrcBuf);
Var
  Rest: integer; //byte;
  SrcSize, RestSize, LSize, RSize, SrcAddr, DstAddr: integer;
  Src, Dst: PInts; //PBytes;
Begin
  // -------------------------------------------------------------------------
  // Если возможно - просто пересылаем байты
  // -------------------------------------------------------------------------
  if Count<1 then exit else Src:=@SrcBuf;

  // -------------------------------------------------------------------------
  // Записываем сначала все целые слова (т.е. все, кроме неполного последнего)
  // -------------------------------------------------------------------------
  SrcSize  := Count div 32; // целых 32-слов на входе
  DstAddr  := Addr div 32;
  LSize    := Addr mod 32;
  RSize    := 32 - LSize;
  Dst      := PInts(FMem);
  if LSize=0 then Rest:=0 else
    Rest     := Dst[DstAddr] and ($FFFFFFFF shl RSize); // Первый остаток!
  if SrcSize>0 then
    if LSize=0 then
      begin
        Move(Src[0], Dst[DstAddr], SrcSize*4);
        inc(DstAddr, SrcSize);
      end
    else
      for SrcAddr:=0 to SrcSize-1 do
        begin
          Dst[DstAddr] := Rest or (Src[SrcAddr] shr LSize);
          Rest := (Src[SrcAddr] shl RSize);
          inc(DstAddr);
        end;

  // -------------------------------------------------------------------------
  // Дописываем остаток в последнее слово
  // -------------------------------------------------------------------------
  Dst[DstAddr]:=(Dst[DstAddr] and ($FFFFFFFF shr LSize)) or Rest;

  // ---------------------------------------------------------------------
  // Теперь запишем последнее (НЕПОЛНОЕ!) слово из Dst (если такое есть).
  // ---------------------------------------------------------------------
  if Count mod 32=0 then exit;
  // Сначала пишем то, что влазит в текущее
  RestSize := Count mod 32;
  Rest     := Src[SrcSize] and ($FFFFFFFF shl (32 - RestSize));
  DstAddr  := (Addr + Count - RestSize) div 32;
  LSize    := (Addr + Count - RestSize) mod 32;
  RSize    := 32 - LSize;

  if LSize=0 then Count:=0 else Count:=$FFFFFFFF shl RSize;
  if LSize + RestSize<32 then Count:=Count or ($FFFFFFFF shr (LSize + RestSize));
  Dst[DstAddr] := Dst[DstAddr] and Count
                      or
                  (Rest shr LSize);
  // Допишем часть в новое слово (если цепляем и его)
  if (LSize + RestSize)<=32 then exit else inc(DstAddr);
  Count:=($FFFFFFFF shr ((LSize + RestSize) mod 32)); // Это уже не счетчик, а маска!!!
  if LSize=0 then Rest:=0 else Rest:=Rest shl RSize;
  Dst[DstAddr] := Dst[DstAddr] and Count
                            or
                  (Rest and not Count);
End;

procedure   TLRBitArray.ReadBits(Addr,Count : integer; Var DstBuf);
Var
  v, Rest: byte;
  SrcAddr, DstAddr, DstSize, LSize, RSize: integer;
  Src, Dst: PBytes;
Begin
  // -----------------------------------------------------------------------
  // Если возможно - просто копируем байты
  // -----------------------------------------------------------------------
  if Count<1 then exit;// else Dst:=@DstBuf;
  if (Addr mod 8>0) or (Count mod 8>0) then Dst:=@DstBuf else
    begin
      Move(FMem[Addr div 8], DstBuf, Count div 8);
      exit;
    end;

  // -----------------------------------------------------------------------
  // Адреса и размеры
  // -----------------------------------------------------------------------
  DstSize  := Count div 8; // целых 8-слов на выходе
  SrcAddr  := Addr div 8;  // адрес источника (номер
  LSize    := Addr mod 8;
  RSize    := 8 - LSize;
  Src      := FMem;
  Rest     := Src[SrcAddr];
  // -----------------------------------------------------------------------
  // Записываем целые слова
  // -----------------------------------------------------------------------
  if DstSize>0 then
  if LSize=0 then
    begin
      Move(Src[SrcAddr], Dst[0], DstSize);
      inc(SrcAddr, DstSize);
      Rest:=Src[SrcAddr];
    end
  else
    for DstAddr:=0 to DstSize-1 do
      begin
        v:=byte(Rest shl LSize);
        Inc(SrcAddr);
        Rest:=Src[SrcAddr];
        Dst[DstAddr] := V or (Rest shr RSize);
      end;

  // -----------------------------------------------------------------------
  // Записываем остаток (последнее слово - неполное)
  // -----------------------------------------------------------------------
  if Count mod 8=0 then exit;
  DstAddr := DstSize;
  v       := byte(Rest shl LSize);
  // Если LSize=0, значит в V уже все биты
  if LSize<>0 then
    begin
      Inc(SrcAddr);
      Rest := Src[SrcAddr];
      V    := V or (Rest shr RSize);
    end;
  Rest         := $FF shr (Count mod 8);
  Dst[DstAddr] := (Dst[DstAddr] AND Rest) or (V and not Rest);
End;

procedure   TLRBitArray.WriteBits(Addr,Count : integer; Var SrcBuf);
Var
  Rest: byte;
  SrcSize, RestSize, LSize, RSize, SrcAddr, DstAddr: integer;
  Src, Dst: PBytes;
Begin
  // -------------------------------------------------------------------------
  // Если возможно - просто пересылаем байты
  // -------------------------------------------------------------------------
  if Count<1 then exit;// else Src:=@SrcBuf;
  if (Addr mod 8>0) or (Count mod 8>0) then Src:=@SrcBuf else
    begin
      Move(SrcBuf, FMem^[Addr div 8], Count div 8);
      exit;
    end;

  // -------------------------------------------------------------------------
  // Записываем сначала все целые слова (т.е. все, кроме неполного последнего)
  // -------------------------------------------------------------------------
  SrcSize  := Count div 8; // целых 8-слов на входе
  DstAddr  := Addr div 8;
  LSize    := Addr mod 8;
  RSize    := 8 - LSize;
  Dst      := FMem;
  Rest     := Dst[DstAddr] and ($FF shl RSize); // Первый остаток!
  for SrcAddr:=0 to SrcSize-1 do
    begin
      Dst[DstAddr] := Rest or (Src[SrcAddr] shr LSize);
      Rest := byte(Src[SrcAddr] shl RSize);
      inc(DstAddr);
    end;

  // -------------------------------------------------------------------------
  // Дописываем остаток в последнее слово
  // -------------------------------------------------------------------------
  Dst[DstAddr]:=(Dst[DstAddr] and ($FF shr LSize)) or Rest;

  // ---------------------------------------------------------------------
  // Теперь запишем последнее (НЕПОЛНОЕ!) слово из Dst (если такое есть).
  // ---------------------------------------------------------------------
  if Count mod 8=0 then exit;
  // Сначала пишем то, что влазит в текущее
  RestSize := Count mod 8;
  Rest     := Src[SrcSize] and byte($FF shl (8 - RestSize));
  DstAddr  := (Addr + Count - RestSize) div 8;
  LSize    := (Addr + Count - RestSize) mod 8;
  RSize    := 8 - LSize;
  Dst[DstAddr] := Dst[DstAddr] and
                  byte(byte($FF shl RSize) or ($FF shr (LSize + RestSize))) or
                  (Rest shr LSize);
  // Допишем часть в новое слово (если цепляем и его)
  if (LSize + RestSize)<=8 then exit else inc(DstAddr);
  Count:=byte($FF shr ((LSize + RestSize) mod 8)); // Это уже не счетчик, а маска!!!
  Dst[DstAddr] := Dst[DstAddr] and Count
                            or
                  byte((Rest shl RSize) and not Count);
End;
  *)
function  ReadString(S : TStream):string;
Var
  T : string;
  i : longint;
begin
  S.Read(i,SizeOf(i));
  SetLength(T,i);
  S.Read(T[1],Length(T));
  ReadString:=T;
end;

procedure WriteString(S : TStream; const T : string);
var
  i : longint;
begin
  i:=Length(T);
  S.Write(i,SizeOf(i));
  S.Write(T[1],Length(T));
end;

procedure WriteListContents(S : TStream; L: TList);
var
  i: integer;
  p: pointer;
begin
  i:=L.Count;
  S.Write(i,SizeOf(i));
  for i:=0 to L.Count-1 do
    begin
      p:=L[i];
      S.Write(p, SizeOf(p));
    end;
end;

procedure ReadListContents(S : TStream; L: TList);
var
  i, j: integer;
  p: pointer;
begin
  S.Read(j,SizeOf(j));
  L.Clear;
  L.Capacity:=j;
  for i:=0 to j-1 do
    begin
      S.Read(p, SizeOf(p));
      L.Add(p);
    end;
end;

{$IFDEF NOASM}
function  OnlyChar(Sym : char; Map : PChar; Len : integer):boolean;
var
  i : integer;
begin
  OnlyChar:=false;
  for i:=0 to len-1 do
    if Map[i]<>Sym then exit;
  OnlyChar:=true;
end;
{$ELSE}
function  OnlyChar(Sym : char; Map : PChar; Len : integer):boolean; stdcall; assembler;
asm
    pushad
    push edi
    mov edi,Map
    mov ah,Sym
    mov Result,1
    mov ecx,Len
    cmp ecx,0
    jle @1
    cld
    mov al,ah
    repe scasb
    je @2
    mov Result,0
    jmp @1
@2:
    mov Result,1
@1:
    pop edi
    popad
end;
{$ENDIF}

function  ContainSetOnly(const SetA: TCharSet; A: string):boolean; // A содержит только символы из SetA ?
begin
  Result := PContainSetOnly(SetA, PChar(A));
end;

function  PContainSetOnly(const SetA: TCharSet; A: PChar):boolean; // A содержит только символы из SetA ?
begin
  while true do
    if a[0] in SetA then inc(A) else break;
  Result := a[0]=#0;
end;

{$IFDEF NOASM}
procedure MirrorStr(S : PChar; Len : integer);
var
  i : integer;
  c : char;
begin
  for i:=0 to (len div 2)-1 do
    begin
      c:=s[i];
      s[i]:=s[Len-i-1];
      s[len-i-1]:=c;
    end;
end;
{$ELSE}
procedure MirrorStr(S : PChar; Len : integer); stdcall; assembler;
asm
    pushad
    push esi
    push edi
    mov esi,S
    mov edi,S
    mov ecx,Len
    cmp ecx,1
    jle @1
    add edi,ecx
    dec edi
    shr ecx,1
@2:
    mov al,[esi]
    xchg [edi],al
    xchg [esi],al
    inc esi
    dec edi
    loop @2
@1:
    pop edi
    pop esi
    popad
end;
{$ENDIF}

{$IFDEF NOASM}
function MaxByteStr(S : PChar; Len : integer):char;
var
  i : integer;
begin
  Result:=#0;
  for i:=0 to len-1 do
    if S[i]>Result then Result:=s[i];
end;
{$ELSE}
function MaxByteStr(S : PChar; Len : integer):char; stdcall; assembler;
asm
    push esi
    push ecx
    push eax
    mov esi,S
    xor eax,eax { eax,s -> eax,eax  23.09.97 }
    mov ecx,Len
    cmp ecx,0
    jle @1
    cld
@2:
    lodsb
    cmp al,ah
    jbe @3
    mov ah,al
@3:
    loop @2
    mov al,ah
@1:
    mov Result,al
    pop eax
    pop ecx
    pop esi
end;
{$ENDIF}

{$IFDEF NOASM}
function MinByteStr(S : PChar; Len : integer):char;
var
  i : integer;
begin
  Result:=#255;
  for i:=0 to len-1 do
    if S[i]<Result then Result:=s[i];
end;
{$ELSE}
function MinByteStr(S : PChar; Len : integer):char; stdcall; assembler;
asm
    push esi
    push ecx
    push eax
    mov esi,S
    mov eax,$0000FF00 { xor eax,eax   mov ah,255 }
    mov ecx,Len
    cmp ecx,0
    jle @1
    cld
@2:
    lodsb
    cmp ah,al
    jbe @3
    mov ah,al
@3:
    loop @2
    mov al,ah
@1:
    mov result,al
    pop eax
    pop ecx
    pop esi
end;
{$ENDIF}

{$IFDEF NOASM}
function BitsCount(N : integer):integer;
begin
  Result:=0;
  while (N<>0) do
    begin
      Result:=Result+(N and 1);
      N:=N shr 1;
    end;
end;
{$ELSE}
function BitsCount(N : integer):integer; stdcall; assembler;
Asm
    push eax
    push ebx
    push edx
    mov ebx,N
    xor eax,eax
    xor edx,edx
    shr ebx,1
@1:
    adc eax,edx
    shr ebx,1
    jnz @1
    adc eax,edx
    mov result,eax
    pop edx
    pop ebx
    pop eax
end;
{$ENDIF}

{$IFDEF NOASM}
function Pos1Backward(N : integer):integer;
begin
  Result:=0;
  while (N<>0) do
    begin
      Result:=Result+1;
      if (N and 1)<>0 then exit;
      N:=N shr 1;
    end;
end;
{$ELSE}
function Pos1Backward(N : integer):integer; stdcall; assembler;
Asm
    push eax
    bsf eax,N
    jz @1
    inc eax
@1:
    mov result,eax
    pop eax
end;
{$ENDIF}

{$IFDEF NOASM}
function Pos1Forward(N : integer):integer;
begin
  Result:=0;
  while (N<>0) do
    begin
      Result:=Result+1;
      if (N and $80000000)<>0 then exit;
      N:=N shl 1;
    end;
end;
{$ELSE}
function Pos1Forward(N : integer):integer; stdcall; assembler;
Asm
    push eax
    bsr eax,N
    jz @1
    inc eax
@1:
    mov result,eax
    pop eax
end;
{$ENDIF}

Function SystemExchange(s : string; Src,Dst : word):string;
var
  i,j,PreSize,GroupSize : integer;
  N                     : byte;

  Function StrDiv(var s : string):char;
  var
    p : word;
    i : integer;
    R : string;
  Begin
    P:=0; R:='';
    for i:=1 to Length(s) do
      Begin
        P:=P*Src+byte(s[i]);
        if P>=Dst then
          Begin
            R:=R+char(P div Dst);
            P:=P mod Dst;
          End
        else
          if R<>'' then R:=R+#0;
      End;
    if R='' then S:=#0 else S:=R;
    StrDiv:=char(byte(P));
  End;

  Procedure CharToCode(var s : string);
  var
    i : integer;
    c : char;
  Begin
    for i:=1 to Length(s) do
      begin
        c:=UpCase(s[i]);
        if (c>='0') and (c<='9') then s[i]:=char(byte(c)-byte('0')) else
          if (c>='A') and (c<='Z') then s[i]:=char(byte(c)-byte('A')+10) else
            Begin
              s:=''; exit;
            End;
      end;
  End;

  Procedure CodeToChar(var s : string);
  var i : integer;
  Begin
    for i:=1 to Length(s) do
      if s[i]<#10 then s[i]:=char(byte(s[i])+byte('0'))
        else  s[i]:=char((byte(s[i])-10)+byte('A'));
  End;

Begin
  SystemExchange:='';
  if s='' then exit;
  if (Src<2) or (Src>256) or (Dst<2) or (Dst>256) then
    Raise ESystemExchange.Create('Invalid system range');
  if Src=Dst then
    begin
      SystemExchange:=S;
      exit;
    end;
  if Src<=36 then CharToCode(s);
  if s='' then 
    Raise ESystemExchange.Create('Invalid value');
  if byte(MaxByteStr(@S[1],Length(S)))>=Src then Abort;
//S      Raise ESystemExchangeFault.Create('Invalid value');
  Result:=''; { Result }
  if (Src=2) and (BitsCount(Dst)=1) then
    begin { ----------- 2->2^n - Quick exchange --------------------}
      GroupSize:=Pos1Backward(Dst)-1;
      N:=0;
      PreSize:=Length(S) mod GroupSize;
      if PreSize>0 then
        begin
          for i:=1 to PreSize do
            N:=N*2+byte(S[i]);
          if (Result<>'') or (N<>0) then Result:=Result+Char(N);
          N:=0;
        end;
      j:=0;
      for i:=PreSize+1 to Length(S) do
        begin
          j:=j+1;
          N:=N*2+byte(S[i]);
          if j=GroupSize then
            begin
              if (Result<>'') or (N<>0) then Result:=Result+Char(N);
              N:=0;
              j:=0;
            end;
        end;
      if Length(Result)=0 then Result:=#0;
    end
  else
    begin { Universal }
      repeat
        Result:=Result+StrDiv(s);
      until S=#0;
      MirrorStr(PChar(Result),Length(Result));
    end;
  if Dst<=36 then CodeToChar(Result);
End;

Function  SystemExchangeSilence(s : string; Src,Dst : word):string;
Begin
  try Result:=SystemExchange(s,Src,Dst);
  except Result:=S;
  End;
End;
function  RndStr(Len : integer; Min,Max : char):string;
var
  f,d : byte;
  i   : integer;
begin
  f:=byte(Min);
  d:=byte(Max)-byte(Min)+1;
  SetLength(Result,Len);
  for i:=1 to Len do
    Result[i]:=char(f+random(d));
end;

function  CurrencyToStr(C : Currency; a,b : integer):string;
begin
  Str(C:a:b,Result);
end;

function  BoolToStr(C : boolean):string;
begin
  if c then Result:='True' else Result:='False';
end;

function  Min(a,b : integer):integer;
begin
  if a<b then Min:=a else Min:=b;
end;

function  Max(a,b : integer):integer;
begin
  if a>b then Max:=a else Max:=b;
end;

function  Sign(a : integer):integer;
begin
  if a>0 then Sign:=1 else
    if a<0 then Sign:=-1 else Sign:=0;
end;

procedure PackBinStr(var S : string);
{ 00011010 101 -> #26#5#3  В конец строки - Char(Length(Source) mod 8) }
var
  i,l,j : integer;
  b     : byte;
begin
  L:=Length(s);
  b:=0;
  j:=0;
  for i:=1 to L do
    begin
      b:=b shl 1;
      if S[i]='1' then b:=b or 1;
      if i mod 8=0 then
        begin
          inc(j);
          s[j]:=char(b);
          b:=0;
        end;
    end;
  if L mod 8<>0 then
    begin
      inc(j);
      s[j]:=char(b);
    end;
  inc(j);
  SetLength(S,j);
  s[j]:=char(L mod 8);
end;

procedure UnpackBinStr(var S : string);
var
  i,j,l,n : integer;
  b       : byte;
begin
  l:=Length(s);
  if l<1 then exit;
  j:=byte(s[l]); { бит в последнем байте }
  if j>0 then n:=(l-2)*8+j else n:=(l-1)*8;
  SetLength(s,n);
  if j>0 then
    begin { Распакуем последний (неполный) байт }
      b:=byte(s[l-1]);
      for i:=n downto n-j+1 do
        begin
          s[i]:=char(byte('0')+(b and 1));
          b:=b shr 1;
        end;
      dec(l);
    end;
  dec(l);
  b:=0; { Исключительно что бы Warning заткнулся и здох, гад!}
  for i:=n-j downto 1 do
    begin { Распакуем остальные биты }
      if i mod 8=0 then
        begin
          b:=byte(s[l]);
          dec(l);
        end;
      s[i]:=char(byte('0')+(b and 1));
      b:=b shr 1;
    end;
end;

function  AllocPChar(l: integer; c:char):PChar;
begin
  result := strAlloc(l);
  fillchar(result[0], l, c);
end;

function  PCharCount(c: char; s: PChar):integer;
begin
  Result:=0;
  while s[0]<>#0 do
    begin
      if s[0]=c then inc(Result);
      inc(s);
    end;
end;

function  CharCount(c: char; s: string):integer;
begin
  Result:=PCharCount(c, PChar(s));
end;

function RepChar(C : char; Count : integer):string;
begin
  SetLength(Result,Count);
  if Count>0 then FillChar(Result[1],Count,C);
end;

procedure FillRandom(var Map; Size : integer);
var
  Bytes : array[1..High(Size)] of byte absolute Map;
  Words : array[1..(High(Size) div 2)] of word absolute Map;
  i     : integer;
begin
  if Size<=0 then exit;
  for i:=1 to Size div 2 do
    Words[i]:=Random(65536);
  if Size mod 2<>0 then
    Bytes[Size]:=Random(256);
end;

{$IFDEF NOASM}
procedure BackCode(S : PChar; Len : integer);
var
  i : integer;
begin
  for i:=0 to len-1 do
    if S[i]='1' then S[i]:='0' else S[i]:='1';
end;
{$ELSE}
procedure BackCode(S : PChar; Len : integer); stdcall; assembler;
asm
    push eax
    push ecx
    push edi
    mov edi,S
    mov ecx,Len
    cmp ecx,0
    jle @2
    cld
    mov ah,'1'
    mov al,'0'
@1:
    cmp al,[edi]
    jne @3
    xchg al,ah
@3:
    stosb
    loop @1
@2:
    pop edi
    pop ecx
    pop eax
end;
{$ENDIF}

{$IFDEF NOASM}
function IncStr(S : PChar; Len : integer):char;
var
  i : integer;
begin
  for i:=Len-1 downto 0 do
    if s[i]='1' then s[i]:='0' else
      begin
        s[i]:='1';
        Result:='0';
        exit;
      end;
  Result:='1';
end;
{$ELSE}
function IncStr(S : PChar; Len : integer):char; stdcall; assembler;
asm
    push eax
    push ecx
    push edi
    mov ecx,Len
    cmp ecx,0
    jle @1
    mov edi,s
    add edi,ecx
    dec edi
    mov al,'0'
    mov ah,'1'
    std
@2:
    cmp ah,[edi]
    jne @3
    stosb
    loop @2
    mov Result,'1'
    jmp @1
@3:
    mov [edi],ah
    mov Result,'0'
@1:
    cld
    pop edi
    pop ecx
    pop eax
end;
{$ENDIF}

{$IFDEF NOASM}
function DecStr(S : PChar; Len : integer):char;
var
  i : integer;
begin
  for i:=Len-1 downto 0 do
    if s[i]='0' then s[i]:='1' else
      begin
        s[i]:='0';
        Result:='0';
        exit;
      end;
  Result:='1';
end;
{$ELSE}
function DecStr(S : PChar; Len : integer):char; stdcall; assembler;
asm
    push eax
    push ecx
    push edi
    mov ecx,Len
    cmp ecx,0
    jle @1
    mov edi,s
    add edi,ecx
    dec edi
    mov al,'1'
    mov ah,'0'
    std
@2:
    cmp ah,[edi]
    jne @3
    stosb
    loop @2
    mov Result,'1'
    jmp @1
@3:
    mov [edi],ah
    mov Result,'0'
@1:
    cld
    pop edi
    pop ecx
    pop eax
end;
{$ENDIF}

Procedure NegBinStr(var S : string);
Var
  I : integer;
Begin
  For I:=1 to Length(S) do
    if S[I]='0' then S[I]:='1' else S[I]:='0';
  IncBinStr(S);
End;

function  IncBinStr(var S : string):char;
begin
  Result:=IncStr(PChar(s), Length(s));
end;

function  DecBinStr(var S : string):char;
begin
  Result:=DecStr(PChar(s), Length(s));
end;

function BinToSignedDec(s : string; BitPerWord : integer):string;
begin
  if Length(s)<1 then
    begin
      Result:='';
      exit;
    end;
  if (s[1]='1') and (Length(s)=BitPerWord) then { Признак отрицательности }
    begin
      Result:=StrAssign(s);
      BackCode(PChar(Result),Length(Result));
      IncStr(PChar(Result),Length(Result));
      Result:='-'+SystemExchange(Result,2,10);
    end
  else Result:=SystemExchange(s,2,10);
end;

function SignedDecToBin(s : string; BitPerWord : integer):string;
begin
  if (Length(s)<1) then
    begin
      Result:='';
      exit;
    end;
  if (s[1]='-') then { Признак отрицательности }
    begin
      Result:=Copy(s,2,high(integer));
      Result:=SystemExchange(Result,10,2);
      Result:=RepChar('0',BitPerWord-length(Result))+Result;
      BackCode(PChar(Result),Length(Result));
      IncStr(PChar(Result),Length(Result));
    end
  else Result:=SystemExchange(s,10,2);
end;

function  PBinStrToInt(s: PChar):integer; stdcall; assembler;
asm
    push ax
    push ebx
    push cx
    push esi

    mov esi,s
    xor ebx,ebx
    mov cx,1*256+byte('0')

@1:
    lodsb
    test al,al
    jz   @end

    sub  al,cl  // '0'
    jz   @2
//1
    shl  ebx,1
    or   bl,ch // 1
    jmp @1
//0
@2:
    shl ebx,1
    jmp @1

@end:
    mov Result, ebx

    pop esi                                                      
    pop cx
    pop ebx
    pop ax
end;

function  BinStrToInt64(s: string):int64;
begin
  Result:=( BinStrToInt(Copy(S,1,Length(S)-32)) shl 32 ) or BinStrToInt(Copy(S,Length(S)-32,32));
end;

function BinStrToInt(s: string):integer;
var i: integer;
begin
  Result:=0;
  for i:=1 to length(s) do
    begin
      Result:=Result shl 1;
      if s[i]='1' then Result:=Result or 1;
    end;
end;

// 16
function RotateBinStr(s: string):string;
var i: integer;
begin
  if length(s) mod 8<>0 then RE('RotateBinStr - length can be 8,16,24 and so on...') else
    begin
      Result:='';
      for i:=(length(s) div 8)-1 downto 0 do
        Result:=Result+Copy(s,i*8+1,8);
    end;
end;

function  IntToBinStr(n,dim: integer):string;
var i: integer;
begin
  SetLength(Result,dim);
  i:=Dim;
  while i>0 do
    begin
      Result[i]:=char(byte('0') + (n and 1));
      dec(i);
      n:=n shr 1;
    end;
end;

(*function IntToPBinStr(n,dim: integer; Res: PChar):PChar; stdcall; assembler;
Asm
    pushad

    mov  ecx,dim
    test ecx,ecx
    jz   @end

    mov  edi,Res
    mov  Result,edi
    add  edi,ecx
    std
    xor al,al
    stosb

    mov  ebx,n
    mov  dx,byte('0')*256+1

@1:
    rol  ebx,1
    xor  al,al
    adc  al,'0'
{    mov  al,bl
    and  al,dl //1
    shr  bl,1
    add  al,dh //'0'}
    stosb
    loop @1

@end:
    cld
    popad
End;*)

function IntToPBinStr(n,dim: integer; Res: PChar):PChar; stdcall; assembler;
Asm
    pushad

    mov  ecx,dim
    test ecx,ecx
    jz   @end

    mov  edi,Res
    mov  Result,edi
    add  edi,ecx
    std
    xor al,al
    stosb

    mov  ebx,n
    mov  dx,48*256+1

@1:
    mov  al,bl
    and  al,dl //1
    shr  bl,1
    add  al,dh //'0'
    stosb
    loop @1

@end:
    cld
    popad
End;

{function  IntToBin(n: integer):string;
begin
  Result:=IntToBinStr(n,32);
  Result:=Copy(Result,25,8) + Copy(Result,17,8) + Copy(Result,9,8) + Copy(Result,1,8);
end;

function  WordToBin(n: integer):string;
begin
  Result:=IntToBinStr(n,16);
  Result:=Copy(Result,9,8) + Copy(Result,1,8);
end;
 }
function  StrAssign(S : string):string;
begin
  SetLength(Result,Length(s));
  Move(S[1],Result[1],Length(Result));
end;

function  StrAssignByPChar(S : PChar):string;
begin
  SetLength(Result,Length(s));
  Move(S[0],Result[1],Length(Result));
end;

procedure FreeTreeObjects(Tree : TTreeNodes);
var
  T : TTreeNode;
begin
  T:=Tree.GetFirstNode;
  while Assigned(T) do
    begin
      TObject(T.Data).Free;
      T.Data:=nil;
      T:=T.GetNext;
    end;
end;

function  SetBiChar(c: char):char; assembler; // 0->0, 1->1, another -> (0 or 1)
asm
    and al,1
    add al,'0'
end;

procedure SetBi(s: PChar; count: integer); stdcall; assembler;// '0'-'0', '1'-'1', another - ?
asm
    pushad
    push edi
    mov ecx,count
    mov edx,$01010101
    shr ecx,2
    mov ebx,$30303030
    mov edi,s
    jz  @2

@1: mov  eax,[edi]
    and  eax,edx
    add  eax,ebx
    stosd
    loop @1

@2: mov  ecx,count
    and  ecx,3
    jz   @4

@3: mov  al,[edi]
    and  al,dl
    add  al,bl
    stosb
    loop @3

@4: pop edi
    popad
end;

function  BackCharSet(const Src : TCharSet):TCharSet;
var c : char;
begin
  FillChar(Result, SizeOf(Result), #0);
  for c:=#0 to #255 do
    if not (c in Src) then include(Result, c);
end;

function  CutFirstSubStrExt(var S : string; DSet : TCharSet):string;
var
  i,j,l : integer;
begin
  i:=1;
  l:=length(s);
  while (i<=l) do
    if s[i] in DSet then inc(i) else break;
  j:=i;
  while (j<=l) do
    if not (s[j] in DSet) then inc(j) else break;
  Result:=Copy(s,i,j-i);
  s:=Copy(s,j,l);
end;

function  CutFirstSubStr(var S : string):string;
var
  i,j,l : integer;
begin
  i:=1;
  l:=length(s);
  while (i<=l) do
    if s[i]=' ' then inc(i) else break;
  j:=i;
  while (j<=l) do
    if s[j]<>' ' then inc(j) else break;
  Result:=Copy(s,i,j-i);
  s:=Copy(s,j,l);
end;

{$IFDEF NoASm}
function  SameLen(s1,s2 : string):integer; { 0..max(length(s1),length(s2)) }
var
 i,l : integer;
begin
  l:=length(s1);
  if length(s2)<l then l:=length(s2);
  i:=1;
  while (i<=l) do
    if s1[i]=s2[i] then inc(i) else break;
  Result:=i-1;
end;

{$ELSE}

function  AsmSameLen(s1,s2 : string; Len : integer):integer; stdcall; Assembler;
Asm
    push esi
    push edi
    push ecx
    mov esi,s1
    mov edi,s2
    mov ecx,len
    push ecx
    cld
    repe cmpsb
    je @1
    inc ecx
@1:
    pop Result
    sub Result,ecx
    pop ecx
    pop edi
    pop esi
End;

function  SameLen(s1,s2 : string):integer; { 0..max(length(s1),length(s2)) }
var
 l : integer;
begin
  l:=length(s1);
  if length(s2)<l then l:=length(s2);
  SameLen:=AsmSameLen(s1,s2,l);
end;
{$ENDIF}

{function IsBinStr(s : string):boolean;
var
  l : integer;
  a,b : char;
begin
  l:=Length(s);
  if l>0 then
    begin
      a:=MinByteStr(PChar(s),L);
      b:=MaxByteStr(PChar(s),L);
      IsBinStr:=((a='0') or (a='1')) and ((b='0') or (b='1'));
    end;
  else
    IsBinStr:=false;
end;}

function  IsBinValue(s : string):boolean;
var i: integer;
begin
  Result:=false;
  for i:=1 to length(s) do
  {$IFDEF InHLCCAD}
    if not (s[i] in LineStates) then exit;
  {$ELSE}
    if not (s[i] in ['0','1']) then exit;
  {$ENDIF}
  Result:=true;
end;

{$IFDEF NoAsm}
function IsBinStr(s : string):boolean;
var
  i : integer;
begin
  IsBinStr:=false;
  for i:=1 to length(s) do
    if not (s[i] in ['0','1']) then exit;
  IsBinStr:=true;
end;

{$ELSE}

function IsBinStrAsm(s : PChar):boolean; stdcall; Assembler;
Asm
    push esi
    push ebx
    mov esi,s
    cld
    xor eax,eax
    mov bl,'0'
    mov bh,'1'
@m1:
    lodsb
    cmp al,bl
    je @m1
    cmp al,bh
    je @m1
    cmp al,ah
    je @m_true

@m_false:
    xor eax,eax
    jmp @End

@m_true:
    mov eax,1

@End:
    mov result,al
    pop ebx
    pop esi
End;

function IsBinStr(s : string):boolean;
begin
  Result:=IsBinStrAsm(PChar(s));
end;
{$ENDIF}

procedure ComBinStr(S : PChar);
begin
  while s[0]<>#0 do
    begin
      if s[0]='1' then s[0]:='0' else
        if s[0]='0' then s[0]:='1';
      inc(s);
    end;
end;

procedure ComStr(var S : string);
var i: integer;
begin
  for i:=1 to Length(s) do
    if s[i]='1' then s[i]:='0' else
      if s[i]='0' then s[i]:='1';
end;

procedure ClearPublicList(List : TList{$IFDEF DInfo}; Owner : TObject{$ENDIF});
var
  i : integer;
  p : TPublic;
begin
  if not Assigned(List) then exit;
  for i:=0 to List.Count-1 do
    begin
      p:=List[i];
      if Assigned(p) then
        p.Detach{$IFDEF DInfo}(Owner){$ENDIF};
    end;
  List.Clear;
end;

procedure FreeObjectList(List : TList);  // Clear... , List.Free
var i: integer;
begin
  if Assigned(List) then
    for i:=0 to List.count-1 do
      TObject(List.list[i]).Free;
  List.Free;    
end;

procedure FreePublicList(List : TList{$IFDEF DInfo}; Owner : TObject{$ENDIF});
begin
  if not Assigned(List) then exit;
  try
  ClearPublicList(List{$IFDEF DInfo},Owner{$ENDIF});
  List.Free;
  except
    List.ClassName;
  end;
end;

procedure ClearList(List : TList);
var
  i : integer;
begin
	exit; // !!!
  if not Assigned(List) then exit;
  for i:=0 to List.Count-1 do
    TObject(List[i]).Free;
end;

procedure ClearIList(List : TList);
var
  i : integer;
  u : IUnknown;
begin
try
  if not Assigned(List) then exit;
  for i:=List.Count-1 downto 0 do
    if TObject(List[i]).GetInterface(IUnknown,U) then
      U._Release;
  List.Clear;
except
list.classname;
end;
end;

procedure FreeList(var List : TList);
begin
  if not Assigned(List) then exit;
  ClearList(List);
  List.Clear;
  List.Free;
  List:=nil;
end;

function cmp_ptr(a, b: Pointer): Integer;
begin
  if integer(a)>integer(b) then result := 1 else
    if integer(a)<integer(b) then result := -1 else result := 0;
end;

procedure DeleteDuplicates(l: TList);    // удаляет РЯДОМ СТОЯЩИЕ дупликаты!
var
  p: PPointerList;
  i: integer;
  c: pointer;
begin
  if l.Count<1 then exit;
  p := l.List;
  c := p[0];
  for i:=1 to l.Count-1 do
    if p[i]=c then p[i]:=nil else c:=p[i];
  l.Pack;
end;

{ Сравнивает двоичные числа A и B. True - если A=not B. }
function AInvB(A,B : PChar):boolean;{ TODO : Need to be optimized }
var
  i,j : integer;
begin
  Result:=false;
  j:=Length(A); if j<>Length(B) then exit;
  for i:=0 to j-1 do
    Case A[i] of
      '0' : if B[i]<>'1' then exit;
      '1' : if B[i]<>'0' then exit;
       else if A[i]<>B[i] then exit;
    end;
  Result:=true;
end;

(*function AInvB(A,B : PChar):boolean; Assembler; Неверно!!! - переделать...
Asm
       push esi
       push edi
       push A
       push B
       pop edi
       pop esi
       cld
@m1:
       lodsb
       mov ah,[edi]
       inc edi

       cmp al,0
       je @End_S
       cmp ah,0
       je @End_S
       cmp al,ah
       jne @m1
       jmp @False

@End_S:
       cmp al,ah
       je @True

@False:
       xor eax,eax
       jmp @End
@True:
       mov eax,1
@End:
       pop edi
       pop esi
end;*)

function  CutObjectPtr(var AClassMethod):TObject;
var A : TClassMethod absolute AClassMethod;
begin
  Result:=A.Obj;
end;

function  CutMethodPtr(var AClassMethod):pointer;
var A : TClassMethod absolute AClassMethod;
begin
  Result:=A.Method;
end;

function ListCompare(a,b: pointer):integer; // сравнивает два TList
var
  al    : TList absolute a;
  bl    : TList absolute b;
  l1,l2 : PPointerList;
  i     : integer;
begin
  if al.Count<bl.Count then Result := -1 else
    if al.Count>bl.Count then Result := 1 else
      begin
        l1 := al.List;
        l2 := bl.List;
        for i := al.Count-1 downto 0 do
          if integer(l1[i])<>integer(l2[i]) then
            begin
              if integer(l1[i])<integer(l2[i]) then result := -1 else result := 1;
              exit;
            end;
        Result := 0;
      end;
end;

function  IntCSStr(s : string):integer; { Считает контрольную сумму для строки }
var
  i,j,k : integer;
  b     : byte;
begin
  j:=0; { Сумма байтов }
  k:=0; { XOR          }
  for i:=1 to Length(s) do
    begin
      b:=byte(s[i]);
{      if j<=High(integer)-b then}
      j:=j+b;
      k:=k xor b;
    end;
  Result:=(j shl 8)+ k;
end;

function  WordCSStr(s : string):word; { Считает контрольную сумму для строки }
var
  i,j,k : integer;
  b     : byte;
begin
  j:=0; { Сумма байтов }
  k:=0; { XOR          }
  for i:=1 to Length(s) do
    begin
      b:=byte(s[i]);
{      if j<=High(integer)-b then}
      j:=j+b;
      k:=k xor b;
    end;
  j:=j and High(word); { Погасим лишние разряды }
  Result:=Swap(j) xor k;
end;

function  RolCSStr(s : string):integer; { Считает контрольную сумму для строки }

  function Sum(Map : pointer; Count : integer):integer; stdcall; Assembler;
  Asm
          push esi
          pushad
          mov esi,Map
          mov ecx,Count
          xor eax,eax
          xor ebx,ebx
          test ecx,ecx
          jz @End
          cld
    @m1:
          lodsb
          rol ebx,1
          rol ebx,1
          add ebx,eax
          loop @m1
    @End:
          mov result,ebx
          popad
          pop esi
  End;

begin
  Result:=Sum(@S[1], Length(s));
end;

function CalcFileSize(AName: string): integer;
var
  SearchRec: TSearchRec;
begin
  if FindFirst(ExpandFileName(AName), faAnyFile, SearchRec) = 0 then
    Result := SearchRec.Size
  else Result := -1;
  SysUtils.FindClose(SearchRec);
end;

function  GetKernelTime:TDateTime;
var
  CreateTime, ExitTime, KernelTime, UserTime: TFileTime;
  SystemTime: TSystemTime;
begin
  GetProcessTimes(CPID, CreateTime, ExitTime, KernelTime, UserTime);
  FileTimeToSystemTime(KernelTime, SystemTime);
  Result := EncodeTime(SystemTime.wHour, SystemTime.wMinute, SystemTime.wSecond, SystemTime.wMilliseconds);
end;

function  GetUserTime:TDateTime;
var
  CreateTime, ExitTime, KernelTime, UserTime: TFileTime;
  SystemTime: TSystemTime;
begin
  GetProcessTimes(GetCurrentProcess, CreateTime, ExitTime, KernelTime, UserTime);
  FileTimeToSystemTime(UserTime, SystemTime);
  Result := EncodeTime(SystemTime.wHour, SystemTime.wMinute, SystemTime.wSecond, SystemTime.wMilliseconds);
end;

function DecodeTimeToMS(T : TDateTime):integer;
var
  h,m,s,s1000 : word;
begin
  DecodeTime(T,H,M,S,S1000);
  Result:=((integer(h)*60+integer(m))*60+integer(s))*1000+integer(s1000);
end;

function UPint(n, numcount: integer):string;
begin
  result := IntToStr(n);
  if length(result)<numCount then result := repChar('0', numCount-length(result)) + result;
end;

function DecodeTimeToStr(T : TDateTime):string;
var
  h,m,s,s1000 : word;
begin
  DecodeTime(T,H,M,S,S1000);
  result := upint(h,2)+':'+upint(m,2)+':'+upint(s,2)+'.'+upint(s1000,3);
end;

function DecodeTimeToS(T : TDateTime):integer;
var
  h,m,s,s100 : word;
begin
  DecodeTime(T,H,M,S,S100);
  Result:=(integer(h)*60+integer(m))*60+integer(s);
  if S100>=50 then inc(Result);
end;

{======================= TStringStack =============================}
function TStringStack.GetCurrent: string;
begin
  if FCurIndex>0 then
    Result:=FList[FCurIndex];
end;

function TStringStack.GetCount: integer;
begin
  Result:=FList.Count;
end;

function TStringStack.GetItem(n : integer):string;
begin
  Result:=FList[n];
end;

procedure TStringStack.SetItem(n : integer; s : string);
begin
  FList[n]:=s;
end;

function  TStringStack.GetForwardEnabled: boolean;
begin
  Result:=FCurIndex<FList.Count;
end;

function  TStringStack.GetBackEnabled: boolean;
begin
  Result:=FCurIndex>1;
end;

procedure TStringStack.Push(s : string); { Forward }
var
  i : integer;
begin
  for i:=FList.Count-1 downto FCurIndex do
    FList.Delete(i);
  FList.Add(s);
  inc(FCurIndex);
end;

function  TStringStack.Back:string;       { Back }
begin
  dec(FCurIndex);
  Result:=FList[FCurIndex-1];
end;

function  TStringStack.Frwrd:string;       { Forward }
begin
  Result:=FList[FCurIndex];
  inc(FCurIndex);
end;

constructor TStringStack.Create;
begin
  inherited Create;
  FList:=TStringList.Create; { Count<=Limit+1             }
  FCurIndex:=0;              { CurIndex  1..FList.Count+1 }
  FMaxLen:=1024;             { Максимум строк в структуре }
  FSubLen:=128;              { Сколько убрать при переполнении 1..MaxLen }
end;

destructor  TStringStack.Destroy;
begin
  FList.Free;
  inherited Destroy;
end;

{=========================}
(*
function TStringStack.GetTop: string;
begin
  if FList.Count>0 then
    Result:=FList[FList.Count-1]
  else Result:='';
end;

function TStringStack.GetCount: integer;
begin
  Result:=FList.Count;
end;

function TStringStack.GetItem(n : integer):string;
begin
  Result:=FList[n];
end;

procedure TStringStack.SetItem(n : integer; s : string);
begin
  FList[n]:=s;
end;

procedure TStringStack.Push(s : string);
begin
  FList.Add(s);
end;

function  TStringStack.Pop: string;
begin
  if FList.Count>0 then
    begin
      Result:=FList[FList.Count-1];
      FList.Delete(FList.Count-1);
    end
  else Result:='';
end;

constructor TStringStack.Create;
begin
  inherited Create;
  FList:=TStringList.Create;
end;

destructor  TStringStack.Destroy;
begin
  FList.Free;
  inherited Destroy;
end;*)

function GetRegKey(Root : dword; AKey : string): string;
var
  Reg : TRegistry;
  V   : TRegDataInfo;
begin
  if not Assigned(SysReg) then SysReg:=TRegistry.Create;
  Reg:=SysReg;
{  Reg:=TRegistry.Create;}
  try
    Result:='';
    Reg.RootKey:=Root; {HKEY_LOCAL_MACHINE, HKEY_USERS }
    if not Reg.OpenKey(AKey, false) then exit;
    if not Reg.GetDataInfo('', V) then exit;
    if not (V.RegData in [rdString, rdExpandString]) then exit;
    Result:=Reg.ReadString('');
  finally
{    Reg.Free;}
  end;
end;

procedure FreeObj(var Obj);
var o : TObject absolute Obj;
begin
  o.Free;
  o:=nil;
end;

function  ClearStr(s : string; Dirt : TCharSet):string;
var
  i,j : integer;
begin
  SetLength(Result,length(s));
  j:=0;
  for i:=1 to length(s) do
    if not (s[i] in Dirt) then
      begin
        inc(j);
        Result[j]:=s[i];
      end;
  SetLength(Result,j);
end;

function  RCharPos(c : char; s : string):integer;
var p1,p2 : PChar;
begin
  if length(s)<1 then begin Result:=0; exit; end;
  p1:=PChar(s);
  p2:=StrRScan(p1, c);
  if Assigned(p2) then
    Result:=integer(p2-p1+1)
  else
    Result:=0;
end;

{$IFNDEF StaticModel}
function  Int64tostr(const n: int64):string;
begin
  Str(n,result);
end;
{$ENDIF}

function  RealToStr(const n: double; l1,l2: integer):string;
begin
  Str(n:l1:l2,result);
end;

function  IOS(n: integer):string;
begin
  Result:=IntToStr(n);
end;

function  IOSL(n,len: integer):string; // IntToStr...
begin
  result := ChangeLengthC(IOS(n), len, false, '0');
end;

{======================= TRectangle ============================}
procedure TRectangle.Assign(x1,y1,x2,y2 : integer);
begin
  with R do
    begin
      Left:=x1;
      Top:=y1;
      Right:=x2;
      Bottom:=y2;
    end;
end;

procedure TRectangle.Move(dx,dy : integer);
begin
  with R do
    begin
      inc(Left,dx);
      inc(Top,dy);
      inc(Right,dx);
      inc(Right,dy);
    end;
end;

procedure TRectangle.MoveTo(x,y : integer);
begin
  with R do
    Self.Move(x-Left, y-Bottom);
end;

function  TRectangle.Area: integer;
begin
  with R do
    result:=(Right-Left+1)*(Bottom-Top+1);
end;

{================================================================}
// 1-0 Да-Нет Yes-No True-False
function StrToBoolean(s : string):boolean;
begin
  if length(s)>0 then
    if s[1] in ['0','1','f','F','t','T','y','Y','n','N','д','Д','н','Н'] then
      begin
        Result:=s[1] in ['1','t','T','y','Y','д','Д'];
        exit;
      end;
  raise exception.create('StrToBoolean: illegal value');
end;

function BooleanToStr(b : boolean):string;
begin
  if b then Result:='1' else Result:='0';
end;

{===================== TMutex ===============================}

constructor TMutex.Create;
begin
  inherited;
  Self.CreateMutex(nil, false, '');
end;

constructor TMutex.OpenMutex(AAccess: integer; AInherit: boolean; AName: string);
begin
  inherited;
  FTimeExceed:=2000;
  FID:=windows.OpenMutex(AAccess, AInherit, PChar(AName));
end;

constructor TMutex.CreateMutex(PSecurity: pointer; AInitialOwner: boolean; AName: string);
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  inherited;
  FTimeExceed:=2000;
  FID:=windows.CreateMutex(PSecurity, AInitialOwner, PChar(AName));
end;

destructor TMutex.Destroy;
begin
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
  if MutexOpened then CloseHandle(FID); { Free mutex ID }
  inherited;
end;

function TMutex.MutexWasOpened:boolean;
begin
  Result:=FID>0;
end;

procedure TMutex.Get;     { Получить ресурс в свое пользование         }
begin
  if WaitForSingleObject(FID, FTimeExceed)<>WAIT_OBJECT_0 then
    raise exception.create('Resource locked...');
end;

procedure TMutex.Release; { Освободить ресурс для пользования другими  }
begin
  ReleaseMutex(FID);
end;

{===================== TSemaphore ===============================}

constructor TSemaphore.Create;
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  inherited;
  Self.CreateSemaphore(nil, 0, High(integer), '');
end;

constructor TSemaphore.OpenSemaphore(AAccess: integer; AInherit: boolean; AName: string);
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  inherited;
  FTimeExceed:=1000;
  FID:=windows.OpenSemaphore(AAccess, AInherit, PChar(AName));
end;

constructor TSemaphore.CreateSemaphore(PSecurity: pointer; AInitialCount, AMaximumCount: integer; AName: string);
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  inherited;
  FTimeExceed:=1000;
  FID:=windows.CreateSemaphore(PSecurity, AInitialCount, AMaximumCount, PChar(AName));
end;

destructor TSemaphore.Destroy;
begin
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
  if SemaphoreOpened then CloseHandle(FID); { Free Semaphore ID }
  inherited;
end;

function TSemaphore.SemaphoreWasOpened:boolean;
begin
  Result:=FID<>0;
end;

(*procedure TSemaphore.Get;     { Получить ресурс в свое пользование         }
begin
  if WaitForSingleObject(FID, FTimeExceed)<>WAIT_OBJECT_0 then
    raise exception.create('Resource locked...');
end;

procedure TSemaphore.Release; { Освободить ресурс для пользования другими  }
begin
  ReleaseSemaphore(FID);
end;*)

{=============================================================}

function FindSubMenuWithTag(AParrent: TMenuItem; AGroup, ATag: integer):TMenuItem;
var i: integer;
begin
  for i:=0 to AParrent.Count-1 do
    with TMenuItem(AParrent.Items[i]) do
      if ((GroupIndex=AGroup) or (AGroup<0)) and (Tag=ATag) then
        begin
          Result:=TMenuItem(AParrent.Items[i]);
          exit;
        end;
  Result:=nil;      
end;

// Наименьший общий делитель
function NOD(a,b : integer):integer;
begin
  repeat
    if a=0 then
      begin
        Result:=b;
        exit;
      end;
    if (a=b) or (b=0) then
      begin
        Result:=a;
        exit;
      end;
    if a>b then a:=a mod b
      else b:=b mod a;
  until false;
end;

// Наименьшее общее кратное 
function NOK(a,b : integer):integer;
begin
  Result:=NOD(a,b);
  if Result<>0 then Result:=a*b div Result;
end;

//========================= TControlArranger ======================
constructor TControlArranger.Create;
begin
  inherited create;
  FControls:=TList.Create;
end;

destructor TControlArranger.Destroy;
begin
  FControls.Free;
  inherited destroy;
end;

function TControlArranger.MinWidth:integer;
var i: integer;
begin
  Result:=0;
  for i:=0 to FControls.Count-1 do
    Result:=Result+TControl(FControls[i]).Width;
  if FControls.Count>0 then
    Result:=Result+FControls.Count+1;
end;

function TControlArranger.MinHeight:integer;
var i,j: integer;
begin
  Result:=0;
  for i:=0 to FControls.Count-1 do
    begin
      j:=TControl(FControls[i]).Height;
      if j>Result then Result:=j;
    end;
  if Result>0 then Result:=Result+2;
end;

procedure TControlArranger.Arrange;
var
  i, w, h, m, n: integer;
  c: TControl;
begin
  if not Assigned(Main) then exit;
  w:=Main.ClientWidth;
  h:=Main.ClientHeight;
  n:=w;
  for i:=0 to FControls.Count-1 do
    begin
      c:=TControl(FControls[i]);
      n:=n-c.Width;
    end;
// поделим свободное пространство на равные куски
  n:=n div (FControls.Count+1);
  m:=n;
  for i:=0 to FControls.Count-1 do
    begin
      c:=TControl(FControls[i]);
      c.Left:=m;
      c.Top:=(h-c.Height) div 2;
      m:=m+C.Width+n;
    end;
end;

function HaveMetasymbols(const s: string):boolean;
var i: integer;
begin
  Result:=true;
  for i:=1 to length(s) do
    if s[i] in ['?','*'] then exit;
  Result:=False;
end;

// Metasymbols: "*" - any string, "!" - any char
function Accepted(AMask, AValue: string; n1,n2: integer):boolean;
begin
  Result:=false;
  if (Length(AMask)-n1>Length(AValue)-n2) and (Pos('*',AMask)=0) then exit;
  for n1:=n1 to length(AMask) do
    case AMask[n1] of
      '!' : if n2>length(AValue) then exit else inc(n2);
      '*' : begin
              Result:=n1=length(AMask);
              if Result then exit;
              for n2:=n2 to length(AValue) do
                if Accepted(AMask, AValue, n1+1, n2) then
                  begin Result:=true; exit; end;
              exit;
            end;
      else  if n2>length(AValue) then exit else
              if AMask[n1]<>AValue[n2] then exit else inc(n2);
    end;
  if n2-1<>Length(aValue) then Exit;
  Result:=true;
end;

function EqualStr(AMetaStr, AStr: string):boolean;
begin
  Result:=Accepted(AMetaStr, AStr, 1,1);
end;

function EqualValueStr(AMetaStr, AStr: string):boolean;
Var
  I,J : integer;
Begin
  J:=1;
  For I:=1 to Length(aStr)-1 do
    if aStr[I]='0' then Inc(J) else Break;
  Result:=EqualStr(aMetaStr,Copy(aStr,J,Length(aStr)));
End;

function StrToTime(s : string):TTime; // Comp-8 byte
begin
  Result:=StrToComp(s);
end;

function TimeToStr(v : TTime):string; // Comp-8 byte
begin
  Result:=CompToStr(v);
end;

Function  TimePrefixToTime(S : string) : TTime;
Begin
  S:=UpperCase(S);
  if S='PS' then Result:=1
    else
  if S='NS' then Result:=1000
    else
  if S='US' then Result:=1000000
    else
  if S='MS' then Result:=1000000000
    else
  if S='SEC' then
    Begin
      Result:=1000000;
      Result:=Result*1000000;
    End
  else Raise Exception.Create('Format error');
End;

{====================== TPtrCorrector ==============================}
type
  TPtrCorrectorRec = class
    Src, Dst: TObject;
  end;

function PtrCorrectorCmp(Item1, Item2: Pointer): Integer;
var n1,n2: integer;
begin
  n1:=integer(TPtrCorrectorRec(Item1).Src);
  n2:=integer(TPtrCorrectorRec(Item2).Src);
  if n1<n2 then Result:=-1 else
    if n1>n2 then Result:=1 else Result:=0;
end;

function TPtrCorrector.GetSource(n: integer):TObject;
begin
  Result:=TPtrCorrectorRec(FList[n]).Src;
end;

function TPtrCorrector.GetDests(n: integer):TObject;
begin
  Result:=TPtrCorrectorRec(FList[n]).Dst;
end;

procedure TPtrCorrector.Sort;
begin
  if not ForceSort then exit;
  FList.Sort(PtrCorrectorCmp);
  FSorted:=true;
end;

constructor TPtrCorrector.Create;
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  inherited;
  FList:=TList.Create;
  ForceSort:=true;
end;

destructor  TPtrCorrector.Destroy;
var i: integer;
begin
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
  if Assigned(FList) then
    for i:=0 to FList.Count-1 do
      TObject(FList[i]).Free;
  FList.Free;
  inherited;
end;

procedure   TPtrCorrector.RegObject(ASource, ADest: TObject);
var T: TPtrCorrectorRec;
begin
  T:=TPtrCorrectorRec.Create;
  T.Src:=ASource;
  T.Dst:=ADest;
  FList.Add(T);
  FSorted:=false;
end;

function    TPtrCorrector.GetDest(ASource: TObject):TObject;
var i: integer;
begin
  i:=FindObject(ASource);
  if i>=0 then Result:=Dests[i] else Result:=nil;
  if not Assigned(Result) then raise exception.create('SystemPlus.TPtrCorrector.GetDest object not found');
end;

function TPtrCorrector.Present(ASource, ADest: TObject):boolean;
var i: integer;
begin
  Result:=false;
  if Assigned(ASource) then Result:=FindObject(ASource)>=0 else
    for i:=0 to FList.Count-1 do
      if Dests[i]=ADest then
        begin
          Result:=true;
          exit;
        end;
end;

function TPtrCorrector.FindObject(ASource: TObject):integer;
var i, l1, l2: integer;
begin
  Result:=-1;
  if not FSorted then Sort;
  if FSorted then
    begin
      l1:=0; l2:=FList.Count-1;
      if l2<0 then exit;
      while l2-l1>1 do
        begin
          i:=(l2+l1) div 2;
          if integer(Sources[i])<integer(ASource) then l1:=i else l2:=i;
        end;
      if Sources[l1]=ASource then Result:=l1 else
        if Sources[l2]=ASource then Result:=l2;
      exit;
    end;
  for i:=0 to FList.Count-1 do
    if Sources[i]=ASource then
      begin
        Result:=i;
        exit;
      end;
end;

procedure   TPtrCorrector.CorrectPtr(var O: TObject);
begin
  o:=GetDest(o);
end;

procedure   TPtrCorrector.CorrectList(L: TList);
var i: integer;
begin
  for i:=0 to L.Count-1 do
    L[i]:=GetDest(L[i]);
end;

procedure UpStr(var s: string);
begin
  s:=UpperCase(s);
end;

procedure ForEachNode(ANode: TTreeNode; AEvent: TNotifyEvent);
var n: TTreeNode;
begin
  if Not Assigned(aNode) then Exit;
  AEvent(ANode);
  n:=ANode.GetFirstChild;
  while Assigned(n) do
    begin
      ForEachNode(n, AEvent);
      n:=ANode.GetNextChild(n);
    end;
end;

procedure ForEachNodes(ANodes: TTreeNodes; AEvent: TNotifyEvent);
var n: TTreeNode;
begin
  if Not Assigned(aNodes) then Exit;
  n:=ANodes.GetFirstNode;
  if Not Assigned(N) then Exit;
  while Assigned(n) do
    begin
      ForEachNode(n,AEvent);
      n:=n.GetNextSibling;
    end;
end;

procedure CompToInteger(a: comp; var al,ah: integer);
type TComp = record l,h: integer; end;
begin
  al:=TComp(a).l;
  ah:=TComp(a).h;
end;

function CompToInt(a: comp):integer;
type TComp = record l,h: integer; end;
begin
  if a<0 then a:=-a;
  Result:=TComp(a).l;
end;

Function CompToStr(V : comp) : string;
Var
  I,J : comp;
Begin
  Result:='';
  While V>0 do
    Begin
      if V<10 then
        Begin
          Result:=IntToStr(CompToInt(V))+Result;
          Break;
        End;
      I:=V/10;
      J:=V-I*10;
      if J<0 then Begin I:=I-1; J:=10+J; End;
      Result:=IntToStr(CompToInt(J))+Result;
      V:=I;
    End;
  if Length(Result)=0 then Result:='0';
End;

Function StrToComp(S : string) : comp;
Var
  I : integer;
Begin
  Result:=0;
  For i:=1 to Length(S) do
    Result:=Result*10+StrToInt(S[I]);
End;

function SetValidValue(AValue: string):string; // оставить только 1,0
var i: integer;
begin
  for i:=1 to length(AValue) do
    if not (AValue[i] in ['0','1']) then
      if Random(30000)<15000 then AValue[i]:='0' else AValue[i]:='1';
  Result:=AValue;    
end;

function ValidValue(AValue: string):boolean; // только 1,0 ?
{var i: integer;}
begin
  Result:=PValidValue(PChar(AValue));
{  for i:=1 to length(AValue) do
    if not (AValue[i] in ['0','1']) then
      begin
        Result:=false;
        exit;
      end;
  Result:=true;}
end;

{$IFDEF NoAsm}
function PValidValue(AValue: PChar):boolean; // только 1,0 ?
begin
  Result:=false;
  while AValue[0]<>#0 do
    if (AValue[0]='0') or (AValue[0]='1') then inc(AValue) else exit;
  Result:=true;
end;
{$ELSE}
{ TODO : Need to be optimized }
function PValidValue(AValue: PChar):boolean; stdcall; assembler;// только 1,0 ?
Asm
    push esi
    pushad
    mov esi,AValue
    cld
    mov bl,'0'
    mov bh,'1'
@1: lodsb
    test al,al
    jz @2
    cmp al,bl
    je @1
    cmp al,bh
    je @1
    mov Result,0 // Not valid
    jmp @3
@2:
    mov Result,1
@3:
    popad
    pop esi
end;
{$ENDIF}

{function TListPlus.Compare(Item1, Item2: pointer): integer;
begin
  if Assigned(CompareProc) then Result:=CompareProc(Item1, Item2) else
    begin
      if integer(Item1)<integer(Item2) then Result:=-1 else
        if integer(Item1)>integer(Item2) then Result:=1 else Result:=0;
    end;
end;}

procedure TListPlus.Sort;
begin
  inherited Sort(Compare);
end;

function TListPlus.FindInSorted(Pattern: pointer):integer;
var
  i,n,n1,n2: integer;
  f: PPointerList;
begin
  Result:=-1;
  if Count<1 then exit;
  n1:=0;
  n2:=Count-1;
  f:=List;
  while (n2-n1>1) do
    begin
      n:=(n2+n1) div 2;
      i:=Compare(f^[n],Pattern);
      if i<0 then n1:=n else
        if i>0 then n2:=n else
          begin
            Result:=n;
            exit;
          end;
    end;
  if Compare(f^[n1],Pattern)=0 then Result:=n1 else
    if Compare(f^[n2],Pattern)=0 then Result:=n2;
end;

(*function ExtractTime(ATime: TTime):TTime;
var i: integer;
begin
  Result:=ExtractTimeLevel(ATime, i);
end;

function ExtractTimeLevel(ATime: TTime; var Level: integer):TTime;
begin
  Result:=ATime/100.0;
  Level:=Trunc(ATime-Result*100);
  Level:=Level div 10;
  if Level<0 then
    begin
      Level:=Level+10;
      Result:=Result-1;
    end;
end;*)

function HexCharToInt(c: char):integer;
begin
  c:=UpCase(c);
  case c of
    '0'..'9': Result:=byte(c)-byte('0');
    'A'..'F': Result:=byte(c)-byte('A')+10;
    else raise Exception.Create('Invalid format');
  end;
end;

function HexToInt(s: string):integer;
var i: integer;
begin
  Result:=0;
  for i:=1 to length(s) do
    begin
      Result:=Result shl 4;
      Result:=Result or HexCharToInt(s[i]);
    end;
end;

function  AddSignBinStr(var a: string; b: string):char;
  Procedure aCheck(Var S : string; Dim : integer);
  Var
    I : integer;
    C : char;
  Begin
    I:=Length(S);
    if I>=Dim then Exit;
    C:=S[1];
    if C='1' then S[1]:='0';
    S:=RepChar(C,Dim-I)+S;
  End;
Begin
  aCheck(A,Length(B));
  aCheck(B,Length(A));
  Result:=AddBinStr(A,B,0);
End;

function AddBinStr(var a: string; b: string; offs: integer):char;
var
  i,j,n: integer;
begin
  j:=0;
  n:=Length(a)-offs;
  for i:=length(b) downto 1 do
    begin
      j:=j+byte(a[n])+byte(b[i])-2*byte('0');
      a[n]:=char(byte('0')+j and 1);
      dec(n);
      j:=j div 2;
    end;
  if j>0 then
    while (n>0) do
      begin
        if a[n]='1' then a[n]:='0' else a[n]:='1';
        if a[n]='1' then break else dec(n);
      end;
  if n>0 then Result:='0' else Result:='1';
end;

function SubBinStr(Var a: string; b: string):char;
var
  i,n,k,p,pos : integer;
begin
  if Length(a)<length(b) then a:=RepChar('0',Length(b)-length(a))+a;
//  While Length(a)<Length(b) do a:='0'+a;
  n:=0; pos:=Length(b);
  For i:=Length(a) downto 1 do
    Begin
      if Pos<1 then k:=0 else k:=Byte(b[Pos])-Byte('0');
      if ((n=1) and (a[i]='0') and (k=0)) or
        ((k=1) and Not ((n=0) and (a[i]='1'))) then p:=1
        else p:=0;
      n:=Byte(a[I])+n+k-Byte('0');
      if n in [1,3] then a[i]:='1' else a[i]:='0';
      n:=p;
      Dec(Pos);
    End;
  if n=1 then Result:='1' else Result:='0';
end;

function MulBinStr(a,b: string):string;
var
  i,n: integer;
begin
  if length(a)<length(b) then
    begin
      Result:=a; a:=b; b:=Result;
    end;
  n:=length(a)*2;
  SetLength(Result,n);
  FillChar(Result[1], n, '0');
  n:=length(b);
  for i:=n downto 1 do
    if b[i]='1' then
      AddBinStr(Result, a, n-i);
end;

// Result: 0-normal, 1-division by zero
// c - a div b
// o - a mod b
function DivBinStr(a,b: string; Var C,O : string):char;
  Function aComp(Var S1,S2 : string) : integer;
  Begin
    Result:=Length(S1)-Length(S2);
    if Result<>0 then Exit;
    if S1<S2 then Result:=-1 else Result:=1;
  End;
var
  i: integer;
begin
  C:='';
  O:='0';
  While Length(b)>1 do
    if b[1]='0' then b:=Copy(b,2,Length(b))
      else Break;
  if b='0' then
    Begin
      Result:='1';
      Exit;
    End;
  Result:='0';
  For I:=1 to Length(a) do
    Begin
      O:=O+a[i];
      While Length(o)>1 do
        if o[1]='0' then o:=Copy(o,2,Length(o))
          else Break;
      if aComp(O,b)<0 then C:=C+'0'
        else
          Begin
            SubBinStr(O,b);
            C:=C+'1';
          End;
    End;
end;

function Eval(s: string):string;
var
  OutList, OperStack : TStringList;
  i                  : integer;
  Number,o1,o2,ost   : string;
  c                  : char;
  Unar               : boolean;

  procedure OperToOut;
  begin
    OutList.Add(OperStack[OperStack.Count-1]);
    OperStack.Delete(OperStack.Count-1);
  end;

  function TopC:char;
  begin
    if OperStack.Count>0 then Result:=OperStack[OperStack.Count-1][1] else Result:='?';
  end;

  function Pop:string;
  begin
    Result:=OperStack[OperStack.Count-1];
    OperStack.Delete(OperStack.Count-1);
  end;

  function to2(s: string):string;
  var m: boolean;
  begin
    m:=s[1]='-';
    if m then s:=Copy(s,2,high(integer));
    s:=SystemExchange(s,10,2);
    if m then NegBinStr(s);
    Result:=s;
  end;

  procedure PutNumber;
  begin
    if (c in ['0'..'9']) or (length(Number)<1) then exit;
    OutList.Add(Number);
    Number:='';
  end;

begin
  s:=ClearStr(s,[' ']);
  if s<>ClearStr(s, BackCharSet(['+','-','*','/','(',')','0'..'9'])) then raise exception.create('invalid format');
  if CharCount('(',s)<>CharCount(')',s) then raise exception.Create('BinEval');
  OperStack:=TStringList.Create;
  OutList:=TStringList.Create;
  Unar:=true;
  Result:='';
  Number:='';

  // translate to Poland notation
  for i:=1 to length(s) do
    begin
      c:=s[i];
      if Unar and (c='+') then continue;
      if Unar and (c='-') then c:='=';
      PutNumber;
      Case c of
        '0'..'9'    : Number:=Number+c;
        '+','-'     : while TopC in ['*','/','+','-','='] do OperToOut;
        '*','/'     : while TopC in ['*','/','='] do OperToOut;
        '='         : while TopC in ['='] do OperToOut;
        '('         : OperStack.Add('(');
        ')'         : begin
                        while TopC<>'(' do OperToOut;
                        OperStack.Delete(OperStack.Count-1); // Delete '('
                        while TopC in ['*','/','='] do OperToOut;
                      end;
        else raise exception.create('Error.');
      end;
      if c in ['+','-','*','/','='] then OperStack.Add(c);
      Unar:=C in ['+','-','*','/','('];
    end;

  if Number<>'' then OutList.Add(Number);
  for i:=OperStack.Count-1 downto 0 do
    OutList.Add(OperStack[i]);

// translate result
  Result:='';
  for i:=0 to OutList.Count-1 do
    Result:=Result+' '+OutList[i];

// calculate (stack-machine) 
  OperStack.Clear;
  for i:=0 to OutList.Count-1 do
    case OutList[i][1] of
      '0'..'9': OperStack.Add(OutList[i]);
      '=': begin
             s:=Pop;
             if s[1]='-' then s:=Copy(s,2,high(integer)) else s:='-'+s;
             OperStack.Add(s);
           end;
      '+','-':
           begin
             o2:=to2(Pop);
             o1:=to2(Pop);
             case OutList[i][1] of
               '+': begin
                      c:=AddBinStr(o1, o2, 0);
                      s:=c+o1;
                    end;
               '-': begin
                       c:=SubBinStr(o1, o2);
                       s:=c+o1;
                    end;
             end;
             c:=s[1];
             if c='1' then NegBinStr(s);
             s:=SystemExchange(s,2,10);
             if c='1' then s:='-'+s;
             OperStack.Add(s);
           end;
      '*','/','%':
           begin
             o2:=Pop;
             o1:=Pop;
             Unar:=((o1[1]='-') and (o2[1]<>'-')) or ((o2[1]='-') and (o1[1]<>'-'));
             if o1[1]='-' then o1:=Copy(o1,2,high(integer));
             if o2[1]='-' then o2:=Copy(o2,2,high(integer));
             o1:=SystemExchange(o1,10,2);
             o2:=SystemExchange(o2,10,2);
             case OutList[i][1] of
               '*': s:=MulBinStr(o1,o2);
               '/': if DivBinStr(o1,o2, s,ost)='1' then raise exception.create('Division by zero');
               '%': if DivBinStr(o1,o2, ost,s)='1' then raise exception.create('Division by zero');
             end;
             s:=SystemExchange(s,2,10);
             if Unar and (s<>'0') then s:='-'+s;
             OperStack.Add(s);
           end;
    end;

  Result:=OperStack[0];  
  OutList.Free;
  OperStack.Free;

end;

procedure Log(s: string);
begin
  if assigned(LogList) then LogList.Add(s);
end;

{$IFNDEF DInfo}
procedure DeTouch(var o);
var p: TPublic absolute o;
begin
  p.Detach;
  p:=nil;
end;

function  Touch(o: TPublic):pointer; // подключается к TPublic.
begin
  o.Attach;
  result := o;
end;
{$ENDIF}

{$IFDEF DInfo}
procedure DeTouch(var o,owner);
var
  p: TPublic absolute o;
  op : TPublic absolute owner;
begin
  p.Detach(op);
  p:=nil;
end;

function  Touch(o,owner: TPublic):pointer; // подключается к TPublic.
begin
  o.Attach(owner);
  result := o;
end;
{$ENDIF}

{$IFDEF InHLCCAD}
procedure RTLog(s: string);
var f: text;
begin
  Log(s);
  IOResult;
  {$i-} assign(f,ProgramPath + LogName);
  if fileExists(ProgramPath + LogName) then append(f) else rewrite(f); {$i+}
  if IOResult<>0 then exit;
  try
    writeln(f,s);
  finally
    close(f);
  end;
end;
{$ELSE}
procedure RTLog(s: string);
begin
  Log(s);
end;
{$ENDIF}

procedure SaveLog;
begin
  LogList.SaveToFile(LogName);
end;

function  ChangeLengthC(s: string; NewLength: integer; ChangeTail: boolean; NewC: char):string;
begin
  if length(s)=NewLength then result := s else
    if length(s)<NewLength then
      if ChangeTail then Result := s+RepChar(NewC,NewLength-length(s)) else Result := RepChar(NewC,NewLength-length(s))+s
    else
      if ChangeTail then Result := copy(s,1,NewLength) else Result := Copy(s, length(s)-NewLength+1, High(integer));
end;

function  ChangeLength(s: string; NewLength: integer; ChangeTail: boolean):string;
begin
  result := ChangeLengthC(s, newLength, ChangeTail, ' ');
end;

Function    ListToStr(List : TList) : string;
Var
  I    : integer;
Begin
  if Not Assigned(List) then raise Exception.Create('Error format');
  Result:='08';
  For I:=0 to List.Count-1 do
    Result:=Result+IntToHex(Integer(List[I]),8);
End;

Function StrToList(Path : string) : TList;
Var
  Size,I : integer;
Begin
  Result:=TList.Create;
  try
    Size:=HexToint(Copy(Path,1,2));
    I:=3;
    While I<Length(Path) do
      Begin
        Result.Add(Pointer(HexToInt(Copy(Path,I,Size))));
        Inc(I,Size);
      End;
  except
    Result.Free; raise;
  End;
End;

// Support of bits
function SetBtB(const Value,NoBit,NewVal:byte):byte; // Set bit in byte
begin
 Result:=(Value and not (1 shl NoBit));
 if NewVal<>0 then Result:=Result or (1 shl NoBit);
end;

function GetBtB(const Value,NoBit:byte):byte; // Get bit in byte
begin
 Result:=(Value and (1 shl NoBit)) shr NoBit;
end;

function SetBtI(const Value : integer; NoBit,NewVal:byte):byte; // Set bit in int
begin
 Result:=(Value and not (1 shl NoBit));
 if NewVal<>0 then Result:=Result or (1 shl NoBit);
end;

function GetBtI(const Value : integer; const NoBit:byte):byte; // Get bit in int
begin
 Result:=(Value and (1 shl NoBit)) shr NoBit;
end;

function SetBtW(const Value:word; NoBit,NewVal:byte):word; // Set bit in word
begin
 Result:=(Value and not (1 shl NoBit));
 if NewVal<>0 then Result:=Result or (1 shl NoBit);
end;

function GetBtW(const Value:word; NoBit:byte):byte; // Get bit in word
begin
 Result:=(Value and (1 shl NoBit)) shr NoBit;
end;

Function StrICompare(S1,S2 : string) : boolean;
Begin
  Result:=StrIComp(PChar(S1),PChar(S2))=0;
End;

Function StrToPChar(S : string) : PChar;
Var I : integer;
Begin
  Result:=nil;
  I:=Length(S);
  if I=0 then Exit;
  GetMem(Result,I+1);
  Move(S[1],Result^,I);
  PBytes(Result)^[I]:=0;
End;

//=========================== TSaver =======================================
const
  intSSID   : TSSID = 0;

procedure   TSaver.SaveObjectMethod(var AClassMethod);
var
  cm: TClassMethod absolute AClassMethod;
  m,c: string;
begin
  m:=cm.Obj.MethodName(cm.Method);  // Method name
  c:=cm.Obj.ClassName;              // Class name
  stream.Write(cm.Obj, SizeOf(cm.Obj));
  stream.WriteStr(c);
  stream.WriteStr(m);
end;

procedure   TSaver.SaveObject(c: TPublic);
begin
  if SSesID=c.SSID then exit else c.SSID:=SSesID;  // досохранялись уже...
  Stream.WriteStr(c.ClassName); // что б создать его потом автоматически!
  Stream.Write(c, SizeOf(c));   // Ptr
  c.Save(Self);
end;

constructor TSaver.Create(AStream: TNStream);
begin
  inherited Create;
  Stream:=AStream;
  if intSSID=high(TSSID) then intSSID:=low(TSSID) else inc(intSSID);
  SSesID:=intSSID;
end;

destructor  TSaver.Destroy;
begin
  Stream.Free;
  inherited Destroy;
end;

// ============================== TLoader =====================================

procedure   TLoader.LoadObjectMethod(var AClassMethod);
var
  cm: TClassMethod absolute AClassMethod;
  c,m: string;
  o: TClass;
begin
  stream.Read(cm.Obj, SizeOf(cm.Obj)); // Object ptr
  CorrectList.Add(@cm.Obj);            // этот Obj надо будет менять!
  c:=stream.ReadStr; // Class name
  m:=stream.ReadStr; // Method name
  o:=GetClass(c);    // Ищем нужный класс
  cm.Method:=o.MethodAddress(m);
end;

procedure   TLoader.LoadObject(var c: TPublic);
var
  n: string;
  o: TPublic;
  t: TClass;
begin
  n:=Stream.ReadStr; // ClassName
  Stream.Read(o, SizeOf(o));   // Ptr
  t:=GetClass(n);
  if not Assigned(t) then raise exception.create('Filers.pas TLoader.LoadObject: Класс "'+n+'" не зарегистрирован');
  c:=TPublic(t.Create);
  Corrector.RegObject(o,c);
  c.Load(Self);
end;

procedure   TLoader.Correct;
var
  i: integer;
begin
  for i:=0 to ObjectList.Count-1 do
    TPublic(ObjectList.List^[i]).CorrectPtr(Corrector);
  ObjectList.Clear;
  for i:=0 to CorrectList.Count-1 do
    Corrector.CorrectPtr(TObject(CorrectList.List^[i]^));
  CorrectList.Clear;
end;

constructor TLoader.Create(AStream: TNStream);
begin
  inherited Create;
  Corrector:=TPtrCorrector.Create;
  Stream:=AStream;
  ObjectList:=TList.Create;
  CorrectList:=TList.Create;
end;

destructor  TLoader.Destroy;
begin
  Correct;
  ObjectList.Free;
  CorrectList.Free;
  Stream.Free;
  Corrector.Free;
  inherited Destroy;
end;

//=========================== TFileSaver, TFileLoader ==========================

constructor TFileLoader.Create(AFileName: string);
begin
  inherited Create(TNStream.Create(AFileName, fmOpenRead));
end;

constructor TFileSaver.Create(AFileName: string);
begin
  inherited Create(TNStream.Create(AFileName, fmCreate));
end;

var
  BufString: string;

procedure SaveString(var s: string);
begin
  BufString:=s;
end;

function CompareMem(var Src,Dst; Size: integer):integer; assembler; stdcall;
asm
  pushad
  push esi
  push edi
  mov esi,Src
  mov edi,Dst
  mov ecx,Size
  cld
  rep cmpsb
  sub ecx,Size
  neg ecx
  mov Result, ecx

  pop edi
  pop esi
  popad
end;

//////////////////// TNStream ////////////////////
Constructor TNStream.Create(const FileName : string; Mode : word);
Begin
  {$IFNDEF NoAndrew} {$IFDEF Debug} RegObj(Self); {$ENDIF} {$ENDIF}
  Inherited Create(FileName,Mode);
End;

Destructor  TNStream.Destroy;
Begin
  {$IFNDEF NoAndrew}
  {$IFDEF Debug}
  UnRegObj(Self);
  {$ENDIF}
  {$ENDIF}
  Inherited;
End;

Procedure TNStream.WriteStrOnly(const S : string);
Begin
  Write(S[1],Length(S));
End;

Function  TNStream.ReadStrOnly(Len : integer) : string;
Begin
  SetLength(Result,Len);
  Read(Result[1],Len);
End;

Procedure TNStream.WriteBinStr(S : string);
begin
  {$IFNDEF NoAndrew}
  PackBinStr(s);
  {$ENDIF}
  WriteStr(s);
end;

Function  TNStream.ReadBinStr:string;
begin
  Result:=ReadStr;
  {$IFNDEF NoAndrew}
  UnpackBinStr(Result);
  {$ENDIF}
end;

Procedure TNStream.WriteBoolean(C : boolean);
begin
  write(C,SizeOf(C));
end;

Function  TNStream.ReadBoolean: boolean;
begin
  Read(Result,SizeOf(Result));
end;

Procedure TNStream.SeekFromBegin(Pos : longint);
Begin
  Seek(Pos,soFromBeginning);
End;

Procedure   TNStream.PutInt(Pos,Value : integer);
Var I : integer;
Begin
  I:=Position;
  Position:=Pos;
  WriteInt(Value);
  Position:=I;
End;

Procedure TNStream.WriteStr(const S : string);
Var i : longint;
Begin
  I:=Length(S); Write(I,SizeOf(I));
  if I>0 then Write(s[1],I);
End;

Function  TNStream.ReadStr : string;
Var
  B : longint;
  S : string;
Begin
  Read(B,SizeOf(B));
  if B>0 then
    Begin
      System.SetLength(S,B);
      Read(S[1],B);
      ReadStr:=S;
    End
  else Result:='';
End;

Procedure TNStream.WriteStrZero(const S : string);
Var
  i : longint;
  B : byte;
Begin
  I:=Length(S); Write(I,SizeOf(I));
  if I>0 then Write(s[1],I+1)
    else begin B:=0; Write(B,1); end;
End;

Function  TNStream.ReadStrZero : string;
Var
  B : longint;
  S : string;
Begin
  Read(B,SizeOf(B));
  if B>0 then
    Begin
      System.SetLength(S,B);
      Read(S[1],B);
      Result:=S;
    End
  else Result:='';
  Read(B,1);
End;

Procedure TNStream.WriteString(const S : string);
begin
  WriteStr(S);
end;

Function  TNStream.ReadString : string;
begin
  ReadString:=ReadStr;
end;

Procedure TNStream.WriteCurrency(C : Currency);
Begin
  Write(C,SizeOf(C));
End;

Function  TNStream.ReadCurrency: Currency;
Begin
  Read(Result,SizeOf(Result));
End;

Procedure TNStream.WriteByte(B : byte);
Begin
  Write(B,SizeOf(Byte));
End;

Function  TNStream.ReadByte : Byte;
Begin
  Read(Result,SizeOf(Byte));
End;

Procedure TNStream.WriteWord(B : Word);
Begin
  Write(B,SizeOf(Word));
End;

Function  TNStream.ReadWord : Word;
Begin
  Read(Result,SizeOf(Word));
End;

Procedure TNStream.WriteInt(I : longint);
Begin
  Write(I,SizeOf(longint));
End;

Function  TNStream.ReadInt : longint;
Begin
  Read(Result,SizeOf(longint));
End;

Procedure TNStream.WriteLongInt(I : longint);
Begin
  Write(I,SizeOf(longint));
End;

Function  TNStream.ReadLongInt : longint;
Begin
  Read(Result,SizeOf(longInt));
End;

Procedure TNStream.WriteComp(I : comp);
Begin
  Write(I,SizeOf(comp));
End;

Function  TNStream.ReadComp : comp;
Begin
  Read(Result,SizeOf(comp));
End;

Procedure TNStream.WritePoint(P : TPoint);
Begin
  Write(P,SizeOf(TPoint));
End;

Function  TNStream.ReadPoint : TPoint;
Begin
  Read(Result,SizeOf(TPoint));
End;

Procedure TNStream.WriteRect(P : TRect);
Begin
  Write(P,SizeOf(TRect));
End;

Function  TNStream.ReadRect : TRect;
Begin
  Read(Result,SizeOf(TRect));
End;

Procedure TNStream.WriteTime(T : comp);
Begin
  Write(T,SizeOF(T));
End;

Function  TNStream.ReadTime : comp;
Begin
  Read(Result,SizeOf(Result));
End;

Procedure TNStream.WriteDateTime(T : TDateTime);
Begin
  Write(T,SizeOF(T));
End;

Function  TNStream.ReadDateTime : TDateTime;
Begin
  Read(Result,SizeOf(Result));
End;

{$IFNDEF NoAndrew}
procedure TNStream.WriteBORF;
begin
  write(BORF,sizeof(BORF));
end;

procedure TNStream.CheckBORF(const MSG : string);
var
  i : TBORF;
begin
  read(i,SizeOf(i));
  if i<>BORF then
    raise Exception.Create('BORF not found ('+MSG+')');
end;
{$ENDIF}

procedure SaveObjectContents(o: TObject; s: TStream);
begin
  s.Write(pointer(integer(o)+4)^, o.InstanceSize-4);
end;

procedure LoadObjectContents(o: TObject; s: TStream);
begin
  s.Read(pointer(integer(o)+4)^, o.InstanceSize-4);
end;

procedure CopyObjectContents(src,dst: TObject);
begin
  Move(pointer(integer(Src)+4)^, pointer(integer(Dst)+4)^, Src.InstanceSize-4);
end;

procedure RE(s: string);
begin
  raise exception.create(s);
end;

procedure RE_CALL;
begin
  RE('Invalid call');
end;

procedure RE_Demo;
begin
{$IFDEF HLCCAD}
  MessageDLG(DemoRestrictMessage,Dialogs.mtError, [mbOk], -1);
{$ENDIF}
  RE(DemoRestrictMessage);
end;

{$IFDEF HLCCAD}
procedure RegClass(c: TClass);
begin
  ClassRegister.RegClass(Pointer(c));
end;

function  GetClass(AName: string): TClass;
begin
  Result:=ClassRegister.GetClass(AName);
end;
{$ENDIF}

function Add(o1,o2: string):string;
var
  p1,p2,i,j,p: integer;
begin
  p1:=pos('.',o1); if p1<1 then p1:=length(o1)+1;
  p2:=pos('.',o2); if p2<1 then p2:=length(o2)+1;
  if p2<p1 then o2:=RepChar('0',p1-p2)+o2 else
    if p1<p2 then o1:=RepChar('0',p2-p1)+o1;
  p1:=length(o1);
  p2:=length(o2);
  if p1<p2 then o1:=o1+repchar('0',p2-p1) else
    if p2<p1 then o2:=o2+repchar('0',p1-p2);

  p:=0;
  for i:=length(o2) downto 1 do
    begin
      if o1[i]='.' then continue;
      p:=p+(byte(o1[i])-byte('0'))+(byte(o2[i])-byte('0'));
      o1[i]:=char((p mod 10)+byte('0'));
      p:=p div 10;
    end;
  if p>0 then o1:=char(p+byte('0'))+o1;

  i:=1;
  j:=length(o1);
  while (i<j) do
    if o1[i]='0' then inc(i) else break;
  if i>1 then o1:=copy(o1,i,high(integer));

  i:=pos('.',o1);
  if i>0 then
    begin
      j:=length(o1);
      while j>i do
        if o1[j]='0' then dec(j) else break;
      o1:=copy(o1,1,j);
    end;
  Result:=o1;  
end;

{$IFDEF InHLCCAD}
function CompToInt64(c: comp):int64;
var n: int64 absolute c;
begin
  result := n;
end;

function Int64toComp(c: int64):comp;
var n: comp absolute c;
begin
  result := n;
end;
{$ENDIF}

{$IFNDEF StaticModel}
function AND_str(Input: pChar; Dim: integer):char; overload; stdcall; assembler;
asm
    push  eax
    push  ecx
    push  edi

    mov   edi,Input
    mov   eax,$31313131
    
    mov   ecx,Dim
    shr   ecx,2  // if Zero, then Z-flag will be setted here
    repe  scasd  // set Z-flag
    jne   @1
    mov   ecx,Dim
    and   ecx,3
    repe  scasb
    je    @2

@1: dec   al
@2: mov   result,al

    pop   edi
    pop   ecx
    pop   eax
end;

function OR_str(Input: pChar; Dim: integer):char; overload; stdcall; assembler;
asm
    push eax
    push ecx
    push edi

    mov   edi,Input
    mov   eax,$30303030

    mov   ecx,Dim
    shr   ecx,2  // if Zero, then Z-flag will be setted here
    repe  scasd  // set Z-flag
    jne   @1
    mov   ecx,Dim
    and   ecx,3
    repe  scasb
    je    @2

@1: inc   al
@2: mov   result,al

    pop edi
    pop ecx
    pop eax
end;

function XOR_str(Input: pChar; Dim: integer):char; overload; stdcall; assembler;
asm
    push eax
    push ebx
    push ecx
    push esi

    mov   esi,Input
    mov   ecx,Dim
    xor   eax,eax
    shr   ecx,2
    jz    @1
    lodsd
    dec   ecx
    jz    @2
    mov   ebx,4
@3: xor   eax,[esi]
    add   esi,ebx
    loop  @3
@2: xor   ah,al
    shr   eax,8
    xor   ah,al
    shr   eax,8
    xor   al,ah

@1:
    mov   ecx,Dim
    and   ecx,3
    jz    @4
@5: xor   al,[esi]
    inc   esi
    loop  @5

@4: and   al,1
    add   al,'0'
    mov   result,al

    pop esi
    pop ecx
    pop ebx
    pop eax
end;

procedure AND_str(In1: pChar; In2: char; Output: pChar; dim: integer); overload; stdcall; assembler;
asm
    pushad
    push esi
    push edi

    mov   bl,In2
    mov   bh,bl
    mov   dx,bx
    shl   ebx,16
    mov   bx,dx

    mov   edx,$01010101

    mov   esi,In1
    mov   ecx,dim
    mov   edi,Output
    shr   ecx,2
    je    @1

    push   ebp
    mov    ebp,$30303030
@2:
    lodsd
    and   eax,ebx
    and   eax,edx
    add   eax,ebp
    stosd
    loop  @2
    pop   ebp

@1: mov   ecx,dim
    and   ecx,3
    je    @end
    mov   bh,'0'
@3:
    lodsb
    and   al,bl
    and   al,dl
    add   al,bh
    stosb
    loop @3

@end:
    pop edi
    pop esi
    popad
end;

procedure OR_str(In1: pChar; In2: char; Output: pChar; dim: integer); overload; stdcall; assembler;
asm
    pushad
    push esi
    push edi

    mov   bl,In2
    mov   bh,bl
    mov   dx,bx
    shl   ebx,16
    mov   bx,dx

    mov   edx,$01010101

    mov   esi,In1
    mov   ecx,dim
    mov   edi,Output
    shr   ecx,2
    je    @1

    push   ebp
    mov    ebp,$30303030
@2:
    lodsd
    or    eax,ebx
    and   eax,edx
    add   eax,ebp
    stosd
    loop  @2
    pop   ebp

@1: mov   ecx,dim
    and   ecx,3
    je    @end
    mov   bh,'0'
@3:
    lodsb
    or    al,bl
    and   al,dl
    add   al,bh
    stosb
    loop @3

@end:
    pop edi
    pop esi
    popad
end;

procedure XOR_str(In1: pChar; In2: char; Output: pChar; dim: integer); overload; stdcall; assembler;
asm
    pushad
    push esi
    push edi

    mov   bl,In2
    mov   bh,bl
    mov   dx,bx
    shl   ebx,16
    mov   bx,dx

    mov   edx,$01010101

    mov   esi,In1
    mov   ecx,dim
    mov   edi,Output
    shr   ecx,2
    je    @1

    push   ebp
    mov    ebp,$30303030
@2:
    lodsd
    xor   eax,ebx
    and   eax,edx
    add   eax,ebp
    stosd
    loop  @2
    pop   ebp

@1: mov   ecx,dim
    and   ecx,3
    je    @end
    mov   bh,'0'
@3:
    lodsb
    xor   al,bl
    and   al,dl
    add   al,bh
    stosb
    loop @3

@end:
    pop edi
    pop esi
    popad
end;

procedure AND_str(Inputs: pointer;   // array
                 InCount: integer; // >1
                 Output: pChar;
                 dim: integer); overload; stdcall; assembler;
asm
    cmp   dim,0
    je    @end
    dec   InCount
    jle   @end

    pushad
    push esi
    push edi
    // move first In to Out
    mov   esi,Inputs
    mov   esi,[esi]
    mov   edi,Output
    mov   ecx,dim
    shr   ecx,2
    rep   movsd
    mov   ecx,dim
    and   ecx,3
    rep   movsb
    mov   ebx,$01010101
    mov   edx,$30303030

@1:
    add   Inputs,4
    mov   esi,Inputs
    mov   esi,[esi]
    mov   edi,Output
    mov   ecx,Dim
    shr   ecx,2
    jz    @2
@3:
    lodsd
    and   eax,[edi]
    and   eax,ebx
    add   eax,edx
    stosd
    loop @3

@2: mov   ecx,Dim
    and   ecx,3
    jz    @4
@5:
    lodsb
    and   al,[edi]
    and   al,bl
    add   al,dl
    stosb
    loop @5

@4:
    dec   InCount
    jnz   @1

    pop edi
    pop esi
    popad
@end:
end;

procedure OR_str(Inputs: pointer;   // array
                 InCount: integer; // >1
                 Output: pChar;
                 dim: integer); overload; stdcall; assembler;
asm
    cmp   dim,0
    je    @end
    dec   InCount
    jle   @end

    pushad
    push esi
    push edi
    // move first In to Out
    mov   esi,Inputs
    mov   esi,[esi]
    mov   edi,Output
    mov   ecx,dim
    shr   ecx,2
    rep   movsd
    mov   ecx,dim
    and   ecx,3
    rep   movsb
    mov   ebx,$01010101
    mov   edx,$30303030

@1:
    add   Inputs,4
    mov   esi,Inputs
    mov   esi,[esi]
    mov   edi,Output
    mov   ecx,Dim
    shr   ecx,2
    jz    @2
@3:
    lodsd
    or    eax,[edi]
    and   eax,ebx
    add   eax,edx
    stosd
    loop @3

@2: mov   ecx,Dim
    and   ecx,3
    jz    @4
@5:
    lodsb
    or    al,[edi]
    and   al,bl
    add   al,dl
    stosb
    loop @5

@4:
    dec   InCount
    jnz   @1

    pop edi
    pop esi
    popad
@end:
end;

procedure XOR_str(Inputs: pointer;   // array
                 InCount: integer; // >1
                 Output: pChar;
                 dim: integer); overload; stdcall; assembler;
asm
    cmp   dim,0
    je    @end
    dec   InCount
    jle   @end

    pushad
    push esi
    push edi
    // move first In to Out
    mov   esi,Inputs
    mov   esi,[esi]
    mov   edi,Output
    mov   ecx,dim
    shr   ecx,2
    rep   movsd
    mov   ecx,dim
    and   ecx,3
    rep   movsb
    mov   ebx,$01010101
    mov   edx,$30303030

@1:
    add   Inputs,4
    mov   esi,Inputs
    mov   esi,[esi]
    mov   edi,Output
    mov   ecx,Dim
    shr   ecx,2
    jz    @2
@3:
    lodsd
    xor   eax,[edi]
    and   eax,ebx
    add   eax,edx
    stosd
    loop @3

@2: mov   ecx,Dim
    and   ecx,3
    jz    @4
@5:
    lodsb
    xor   al,[edi]
    and   al,bl
    add   al,dl
    stosb
    loop @5

@4:
    dec   InCount
    jnz   @1

    pop edi
    pop esi
    popad
@end:
end;

procedure AND_str(Input, Output: pChar; dim: integer); overload; stdcall; assembler;
asm
    pushad
    push  esi
    push  edi
    mov   esi,Input
    mov   ecx,Dim
    mov   edi,Output
    mov   ebx,$01010101
    mov   edx,$30303030
    shr   ecx,2
    jz @1

@2:
    lodsd
    and   eax,[edi]
    and   eax,ebx
    add   eax,edx
    stosd
    loop  @2

@1:
    mov   ecx,Dim
    and   ecx,3
    jz    @end

@3: lodsb
    and   al,[edi]
    and   al,bh // 1
    add   al,dl // '0'
    stosb
    loop @3

@End:
    pop   edi
    pop   esi
    popad
end;

procedure OR_str(Input, Output: pChar; dim: integer); overload; stdcall; assembler;
asm
    pushad
    push esi
    push edi
    mov   esi,Input
    mov   ecx,Dim
    mov   edi,Output
    mov   ebx,$01010101
    mov   edx,$30303030
    shr   ecx,2
    jz @1

@2:
    lodsd
    or    eax,[edi]
    and   eax,ebx
    add   eax,edx
    stosd
    loop  @2

@1:
    mov   ecx,Dim
    and   ecx,3
    jz    @end

@3: lodsb
    or    al,[edi]
    and   al,bh // 1
    add   al,dl // '0'
    stosb
    loop  @3

@End:
    pop edi
    pop esi
    popad
end;

procedure XOR_str(Input, Output: pChar; dim: integer); overload; stdcall; assembler;
asm
    pushad
    push  esi
    push  edi
    mov   esi,Input
    mov   ecx,Dim
    mov   edi,Output
    mov   ebx,$01010101
    mov   edx,$30303030
    shr   ecx,2
    jz @1

@2:
    lodsd
    xor   eax,[edi]
    and   eax,ebx
    add   eax,edx
    stosd
    loop  @2

@1:
    mov   ecx,Dim
    and   ecx,3
    jz    @end

@3: lodsb
    xor   al,[edi]
    and   al,bh // 1
    add   al,dl // '0'
    stosb
    loop @3

@End:
    pop   edi
    pop   esi
    popad
end;

function AND_str(c1,c2: char):char; overload; assembler;
Asm
   and al,c2
   and al,1
   add al,'0'
end;

function OR_str(c1,c2: char):char; overload; assembler;
Asm
   or  al,c2
   and al,1
   add al,'0'
end;

function XOR_str(c1,c2: char):char; overload; assembler;
Asm
   xor al,c2
   and al,1
   add al,'0'
end;
{$ENDIF}

procedure FillPCharList(aPointerList: pointer; aCount: integer; aC: char); stdcall; assembler;
asm
	push eax
	push ebx
	push esi

    mov  esi,aPointerList
    mov  ecx,aCount
    test ecx,ecx
    jz   @2
    mov  bl,aC

@1: lodsd
    mov  [eax],bl
    loop @1

@2:
    pop esi
    pop ebx
    pop eax
end;

// 1->1, z->z, another->0
procedure CopyPCharValue(Src, Dst: pChar; Count: integer); stdcall;
asm
      push eax
      push ebx
      push esi
      push edi

      mov    ecx,Count
      test   ecx,ecx
      jz     @end
      mov    ebx,'--1Z'
      mov    esi,Src
      mov    edi,Dst
      mov    ah,'0'
@1:
      lodsb
      cmp al,bl
      je  @2
      cmp al,bh
      je  @2
      mov al,ah
@2:
      stosb
      loop @1
@end:
      pop edi
      pop esi
      pop ebx
      pop eax
end;

procedure StringListToFile(aList: TStringList; aFile: string; aOpenMode: TOpenMode);
var
  i: integer;
  f: TextFile;
begin
  assign(f, aFile);
  case aOpenMode of
    omAppend  : if FileExists(aFile) then append(f) else rewrite(f);
    omRewrite : rewrite(f);
    else RE('Unknown open mode');
  end;
  Try
    for i:=0 to aList.Count-1 do writeln(f,aList[i]);
  finally
    close(f);
  end;
end;

// ----------------- TBufManager ---------------------------------------------
constructor TBufManager.Create(aItemSize, aGrowSize: integer);
begin
  ItemSize := aItemSize + SizeOf(TBufManagerInfo);
  GrowSize := aGrowSize;
end;

destructor  TBufManager.Destroy;
var p: PBufManagerItem;
begin
  while Assigned(MainList) do
    begin
      p        := MainList;
      MainList := MainList.Info.NextMain;
      FreeMem(p);
    end;
end;

function    TBufManager.Get:pointer;
begin
  if Assigned(FreeList) then
    begin
      Result   := pChar(FreeList)+SizeOf(TBufManagerInfo);
      FreeList := FreeList.Info.Next;
      exit;
    end;
  if Count<=0 then
    begin
      Count      := GrowSize;
      CurrentBuf := AllocMem(GrowSize*ItemSize);
      PBufManagerItem(CurrentBuf).Info.NextMain := MainList;
      MainList                                  := pointer(CurrentBuf);
      inc(CurrentBuf, SizeOf(TBufManagerInfo));
    end;
  result := CurrentBuf;
  inc(CurrentBuf, ItemSize);
  dec(Count);
end;

procedure   TBufManager.Release(aItem: pointer);
begin
  dec(pChar(aItem), SizeOf(TBufManagerInfo));
  PBufManagerItem(aItem).Info.Next := FreeList;
  FreeList                         := aItem;
end;

// для определения корректности (наличие только 0,1,Z) двоичных строк
var Sums : array[#0..#255] of integer;

procedure SumChars(aStr: pChar; aCount: integer); assembler; stdcall;
Asm
    pushad
    push   esi
    mov    ecx,aCount
    xor    eax,eax
    mov    esi,aStr
    test   ecx,ecx
    lea    ebx,Sums
    jz @2
@1: lodsb
    inc    dword ptr [ebx+eax*4]
    loop   @1
@2:
    pop    esi
    popad
End;

function ValidBiStr2(aStr: pChar; aCount: integer):boolean; // 0,1 only ?
begin
  Sums['0'] := 0;
  Sums['1'] := 0;
  SumChars(aStr, aCount);
  result    := Sums['0'] + Sums['1'] = aCount;
end;

function ValidBiStr3(aStr: pChar; aCount: integer):boolean; // 0,1,Z only ?
begin
  Sums['0'] := 0;
  Sums['1'] := 0;
  Sums['Z'] := 0;
  SumChars(aStr, aCount);
  result    := Sums['0'] + Sums['1'] + Sums['Z'] = aCount;
end;

{$IFNDEF StaticModel}
class procedure TMenuDisabler._Disable(var aDisabler : TMenuDisabler; aMenu : TMenu; aExcludes : array of TMenuItem);
begin
  if Assigned(aDisabler) then RE_CALL else aDisabler := TMenuDisabler.Create;
  aDisabler.Disable(aMenu, aExcludes);
end;

class procedure TMenuDisabler._Disable(var aDisabler : TMenuDisabler; aMenu : TMenu);
begin
  _Disable(aDisabler, aMenu, []);
end;

class procedure TMenuDisabler._Enable(var aDisabler : TMenuDisabler);
begin
  if not Assigned(aDisabler) then RE_CALL else aDisabler.Enable;
  FreeObj(aDisabler);
end;

destructor TMenuDisabler.Destroy;
begin
  fItems.Free;
  fExcludes.Free;
end;

procedure  TMenuDisabler.DisableMenu(aMenu: TMenuItem);
var i: integer;
begin
  if not aMenu.Enabled or (fExcludes.IndexOf(aMenu)>=0) then exit else fItems.Add(aMenu);
  aMenu.Enabled := aMenu.Count>0;
  for i:=0 to aMenu.Count-1 do DisableMenu(aMenu.Items[i]);
end;

procedure  TMenuDisabler.EnableMenu(aMenu: TMenuItem);
var i: integer;
begin
  if fItems.IndexOf(aMenu)<0 then exit else aMenu.Enabled := true;
  for i:=0 to aMenu.Count-1 do EnableMenu(aMenu.Items[i]);
end;

procedure  TMenuDisabler.Disable(aMenu: TMenu; aExcludes : array of TMenuItem);
var i: integer;
begin
  if Assigned(fMenu) then raise exception.create('Invalid call');
  fItems    := TList.Create;
  fExcludes := TList.Create;
  fMenu     := aMEnu;
  for i:=Low(aExcludes) to High(aExcludes) do fExcludes.Add(aExcludes[i]);
  for i:=0 to aMenu.Items.Count-1 do DisableMenu(aMenu.Items[i]);
end;

procedure  TMenuDisabler.Disable(aMenu: TMenu);
begin
  Disable(aMenu,[]);
end;

procedure  TMenuDisabler.Enable;
var i: integer;
begin
  if not Assigned(fMenu) then raise exception.create('Invalid call');
  for i:=0 to fMenu.Items.Count-1 do EnableMenu(fMenu.Items[i]);
  fItems.Free;    fItems    := nil;
  fExcludes.Free; fExcludes := nil;
  fMenu := nil;
end;
{$ENDIF}

procedure MoveBack(var aSrc, aDst; aCount : integer); assembler;
Asm
    push esi
    push edi
    push ecx

    mov  esi, aSrc
    mov  edi, aDst
    mov  ecx, aCount
    std
    shr  ecx, 4
    jz   @2
@1:
    rep  movsd
@2:
    mov  ecx, aCount
    and  ecx,3
    jz   @end

    rep  movsb

@End:
    cld
    pop  ecx
    pop  edi
    pop  esi
End;

{$IFDEF HLCCAD} procedure TBaseInterfaced.BeforeDestruction; begin end; {$ENDIF}

function  ValueToBinValue(const S : string) : string; // System#Value# -> BinValue
var
  I,P : integer;
  SS : string;
begin
  Result:=S;
  P:=Pos('#',Result);
  if P<1 then exit;
  SS:=Copy(Result,1,P-1);
  FrameStr(SS);
  if SS='' then exit;
  try
    I:=0;
    if Length(SS)=1 then
      case SS[1] of
        'O','o' : I:=8;
        'D','d' : I:=10;
        'H','h' : I:=16;
      end;
    if I=0 then
      I:=StrToInt(SS);
  except Result:=S; exit; end;
  Delete(Result,1,P);
  P:=LastPos('#',Result);
  if P<1 then
    begin Result:=S; exit; end;
  Delete(Result,P,MaxInt);
  try
    Result:=SystemExchange(Result,I,2);
  except Result:=S; exit; end;
end;

function  ValueToInt(const S : string) : integer; // System#Value# -> Integer
begin
  if Pos('#',S)>0 then
    Result:=BinStrToInt(ValueToBinValue(S))
  else
    Result:=StrToInt(S);
end;

initialization
  CPID := GetCurrentProcess;

  if not Assigned(SysReg) then SysReg:=TRegistry.Create;
{  MaxTime:=9223372036854775807}
  MaxTime:=922337203;
  MaxTime:=MaxTime*1000000000+685477580;
{  MaxTime:=MaxTime*10+7; }

  LogList := TStringList.Create;

finalization
  try
    SysReg.Free;
  {$IFDEF InHLCCAD} if Assigned(LogList) then LogList.SaveToFile(ProgramPath + LogName); {$ENDIF}
    if Assigned(LogList) then LogList.Free;
    LogList := nil;
  except
  end;
end.
