unit IntTypes;
{=======================================================================
========================================================================}

interface

uses Messages, Windows, UExtDesigner;

Const
  cmSaveAll_Editor      = wm_USER+ 1;// To save all changes in the editors
  cmIsAllSave           = wm_USER+ 3;// All is saved?
  cmPepareClose         = wm_USER+ 8;// To be prepared for an output
  cmReloadPhrase        = wm_USER+10;// To reload phrases
  cmReDraw              = wm_USER+14;// Redraw contents
  cmTimeChanging        = wm_USER+26;// Before change of time in TimeNavigator
  cmMaxTimeChanging     = wm_USER+29;// Change MaxTime
  cmShowHelp            = wm_USER+100;

// Event level (from SystemPlus)
(*
  lvSetContact    = 0;
  lvSetTest       = 1;
  lvDefineIn      = 2;
  lvExecAutostart = 3;
  lvExecDevice    = 4;
  lvCheckTest     = 5; *)

// Stream origin
  soFromBeginning = 0;
  soFromCurrent   = 1;
  soFromEnd       = 2;

// Команды передаваемые в BuildVHDL
  vhdlGetDescribe = 1;
  vhdlGetName     = 2;

  // VHDL options vhdlXXXX
  vhdlTest        =  1;
  vhdlDelay       =  2;
  vhdlByDevice    =  8;
  vhdlExtractZ    = 16;
  vhdlUseSignal   = 32;

  // erXXXXX
  // Codes of mistakes caused from model
  erContactsCount = 1; // Incorrect number of contacts
  erContactType   = 2; // an Incorrect type of contact (Param - TContactModel)
  erContactDim    = 3; // Incorrect dimension of contact (Param - TContactModel)
  erContactFind   = 4; // a Mistake of search of contact (there is no contact to a name). (Param - PChar)
  erContactAccess = 5; // a Mistake of access to contact (inadmissible reference(manipulation)) Param - TContactModel
  erVHDLAbsent    = 6; // has no VHDL of the description
  erParameters    = 7; // Not a correct line of parameters
  erDebugError    = 8; // the User mistake (Param - PChar)
  erSynthesPinType= 9; // Incorrect pin type (Param - TContactModel)

  // msgXXXXX
  // Type of message
  msgWarning      = 0;
  msgError        = 1;
  msgRTError      = 2;
  msgMessage      = 3;

  // Memory options
  flRead      = $01;
  flWrite     = $02;
  flReadWrite = $03;

  flOnChange  = $04; // To cause at change of meanings(importance)
  flOnTime    = $08; // In real time
  flCPU       = $10;
  flFullVHDL  = $20; // if set then system not generate VHDL entity class for package

  // ContactOptions
  mtIn  = 0;
  mtOut = 1;
  mtBi  = 2;
  //
  // Type of contact
  ptNormal = 0; // Usual
  ptZ      = 1; // With Z by a condition
  ptOC     = 2; // an Open collector
  ptOE     = 3; // the Open emitter

  // ContactOptions
  ctLine   = 0;
  ctDOT    = 1;
  ctClk    = 2;
  ctDOTClk = 3;
  ctBus    = 4;
  ctDOTBus = 5;

  ContactTypes : array[0..5] of string = (
    'Line', 'DOT', 'Clk', 'DOTClk', 'Bus', 'DOTBus'
  );

  // Value type  (vtXXXX)
  vtRegister = 1;
  vtFlag     = 2;
  vtBit      = 4;
  vtMemory   = 8;

Type
  TInstrType    = (itSimple,itCall,itICall,itRet,itIRet);
  TInstrSet     = set of TInstrType;

Const
  CCallInstrs   : TInstrSet = [itCall,itICall];
  CRetInstrs    : TInstrSet = [itRet,itIRet];

  wbeContinue =   0; // Продолжить выполнение.
  wbeStop     =   1; // Остановить выполнение.
  witSimple   =   0; // Простая инструкция.
  witCall     =   1; // Вызов подпрограммы.
  witICall    =   2; // Вызов прерывания.
  witRet      =   3; // Возврат из подпрограммы.
  witIRet     =   4; // Возврат из прерывания.
  witJump     =   5; // Инструкция перехода.
  witNone     = 255; // Нет инструкции.

type
  TDeviceParameterType = (dptString,dptNumber,dptTime,dptValue,
                          dptEnumerate,dptText,dptFileName,dptAssembler,
                          dptLogical,dptExternal,dptProject,dptProjectID);


Type
  TContactType  = (ctIn, ctOut, ctBi);
  TContactTypes = set of TContactType;
//  TOutType = (otIn, otOut, otBi, otZ, otOE, otOC, otError);
  TOutType = (otNormal, otZ, otOE, otOC);
  TOutTypes = set of TOutType;
  TOutOptions = (ooLine, ooDOT, ooClk, ooDOTClk, ooBus, ooDOTBus,ooError);
  TContactOptions = set of TOutOptions;
  TOutOwnerType = (otOnScheme, otOnCorpus, otOnPrincipical);
  TOutOwnerTypes = set of TOutOwnerType;

  TFrequencyUnit = (fuHz, fuKHz, fuMHz, fuGHz, fuTHz);
  TTimeUnit      = (tuPS, tuNS, tuUS, tuMS, tuSEC);
Const
  FrequencyUnitToHz : array[Low(TFrequencyUnit)..High(TFrequencyUnit)] of int64 = (1,1000,1000000,1000000000,1000000000000);
  TimeUnitToPS      : array[Low(TTimeUnit)..High(TTimeUnit)] of int64           = (1,1000,1000000,1000000000,1000000000000);

  TContactTypeReadable = [ctIn, ctBi]; // [otIn, otBi]
  TContactTypeWriteable = [ctOut, ctBi];
  ContactTypesAll = [ctIn, ctOut, ctBi];
  OutTypesAll = [otNormal, otZ, otOE, otOC];
  OutOptionsAll = [ooLine, ooDOT, ooClk, ooDOTClk, ooBus, ooDOTBus];
  OutOwnerTypesAll = [otOnScheme, otOnCorpus, otOnPrincipical];

Type
  TModelEvent  = pointer; // the identifier of event transferred(handed) to system.
  THLCCADEvent = pointer; // the identifier, on which by this event is possible to operate.
Const
// The line of contact consists of two histories:
// - meaning(importance), which the model submitted on contact (WriteValue)
// - meaning(importance), which were on lines of contact (ReadValue)
  ahReadValue = 1;
  ahWriteValue = 2;
Type
// Interface of processing of changes on contact.
// Is passed by model in contact. Is caused by contact.
// The contact supports ONLY ONE interface of reaction on change!
// At installation the model passes ID and procedure of processing.
// At change the procedure обработчика is caused and to her is passed ID
// And the index of contact, on which has taken place change.
  PCOntactChangeHandler = ^TContactChangeHandler;
  TContactChangeHandler = procedure(aContact, aP1,aP2: pointer); stdcall;

// Interface of access to a history of contact.
const
  hgdPrevious = 0;
  hgdCurrent  = 1;
  hgdNext     = 2;
  hgdFirst    = 3;

type
//  PHistory = ^IHistory;
  TTime    = comp;
  IHistory = interface(IUnknown)
    function  HGetDimension:integer;  stdcall;
    function  HGetCurrent(var aTime, aSubTime: TTime):pChar; stdcall;
    procedure HGoToTime(aTime, aSubTime: TTime); stdcall;
    function  HGo(aDir: integer):boolean; stdcall;
//    function  HGetChangeTime(aDir: THistoryDirection; var aTime,aSubTime: TTime):boolean; stdcall;
  end;

  PContact = ^IContact;
  IContact = interface(IUnknown)
  // Type of an active history - condition of lines or written down of values
    function  GetActiveHistoryType: integer; stdcall; // ahReadValue, ...
    procedure GetHistory(AHistoryType: integer; Var H : IHistory); stdcall;

    function GetHistoryLength       (aHistory: pointer):integer; stdcall;
    function GetHistoryValue        (aHistory: pointer; AIndex: integer; var ATime: comp):PChar; stdcall;
    function GetHistoryValueIndex   (aHistory: pointer; ATime: comp):integer; stdcall;

    function GetCurrentHistoryValue (aHistory: pointer):PChar; stdcall;
    function GetHistoryValueAtTime  (aHistory: pointer; ATime: comp):PChar; stdcall;

    procedure SetChangeHandler      (aHandler: PContactChangeHandler; aP1,aP2: pointer); stdcall;
  end;

const
  // CheckFlag constants
  cfSaveTrace = 0;
  // memory options
  // memory type
  atRegister = 0;
  atFlag     = 1;
  atBit      = 2;
  atMemory   = 3;
  
  // memory access
  atRead     = $0100;
  atWrite    = $0200;
  atHide     = $0400;
  // memory class
  atData     = $0800;
  atCode     = $1000;
  atStack    = $2000;
  atClassMask= $3800;

  mmUnknown   = 0;
  mmCheck     = 1;
  mmModeling  = 2;
  mmVHDLBuild = 3;

type
  IMemory = interface(IUnknown)
    procedure Map(aName: PChar; aBitAddr, aBitSize, aBitOffset, aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
    function  GetPtr:pointer; stdcall;// Return first byte ptr for direct access

    procedure ReadBits  (aBitAddr, aBitSize: integer; aDst: pointer);    stdcall;
    procedure WriteBits (aBitAddr, aBitSize: integer; aSrc: pointer);    stdcall;
    procedure WriteBytes(aByteAddr, aByteSize: integer; aSrc: pointer);    stdcall;

//    procedure BRead (aByteAddr, aByteSize: integer; aDst: pointer); stdcall;
//    procedure BWrite(aByteAddr, aByteSize: integer; aSrc: pointer); stdcall;

    procedure ReadStr(aBitAddr, aBitCount: integer; aDst: PChar);  stdcall;
    procedure WriteStr(aBitAddr, aBitCount: integer; aSrc: PChar);  stdcall;

    procedure Readln(aDst: pointer);  stdcall; // write all!
    procedure Writeln(aSrc: pointer); stdcall; // write all - Optimized!

    function  LoadFromFile(aFileName: PChar):boolean; stdcall;

    // Select/Unselect trace regime
    Procedure SetTraced(F : boolean); //stdcall;
    function  GetTraced : boolean; stdcall;

    procedure SetPointerName(P : PChar); stdcall;
  end;

  PModel = ^IModel;
  IModel = interface;
  PHLCCAD = ^IHLCCAD;

  IHLCCAD = interface(IUnknown)
    ['{DA84D70C-34F6-439D-87DE-93CB4853853F}']
    // Parameters

    // Returns True, if after last call though one call GetContact has called a mistake
    function LinkFault:boolean; stdcall;
    // To give out the message on a mistake.
    procedure ErrorMsg (Code: integer; Param: pointer); stdcall;
    // An attribute that the model should interrupt performance
    function TerminationOn:boolean; stdcall;
    function MainHandle: HWND; stdcall;
    // To receive the current modelling time.
    function GetTime:comp; stdcall;
    // To receive parameter of the device with a name S
    Procedure GetDeviceParamValue (S: PChar; Var Data: Pointer; Var Size: integer); stdcall;

    function GetContactName (Contact: pointer):PChar; stdcall;
    // Parameters of contact
    function GetContactCType (Contact: pointer):word; stdcall; // ctXXXX
    function GetContactMType (Contact: pointer):word; stdcall; // mtXXXX
    function GetContactPType (Contact: pointer):word; stdcall; // ptXXXX
    // To receive a delay of the device in picoseconds (time of operation)
    function GetDeviceDelay:comp; stdcall;
    // Returns dimension of contact.
    function GetContactDim (Contact: pointer):longint; stdcall;
    // Returns number of contacts in the device
    function GetContactCount:longint; stdcall;
    // Returns the index on contact to the specified name.
    function GetContact (Name: PChar):pointer; stdcall;
    // Returns the index on contact on an index (since 0)
    function GetContactAt (i: integer):pointer; stdcall;
    // To receive meaning(importance) of contact.
    function GetContactValue (Contact: pointer):PChar; stdcall;
    // To receive meaning(importance) of contact as a binary line (ONLY symbols '0' and '1')
    function GetValidContactValue (Contact: pointer):PChar; stdcall;
    // To establish meaning(importance) on contact (binary line - 0,1, Z)
    procedure SetContactValue (Contact: pointer; Value: PChar); stdcall;
    // To establish a Z-condition on contact
    procedure SetZ (Contact: pointer); stdcall;

    // To read the block given from memory from the address Addr (in bytes)
    // Size Count byte in the buffer Buf.
    Procedure ReadBytes (Addr, Count: integer; Var Buf); stdcall;
    // To write down the block of the data in memory from the address Addr (in bytes)
    // Size Count byte from buffers Buf.
    Procedure WriteBytes (Addr, Count: integer; Var Buf); stdcall;
    // To read in memory no more ACapacity byte from a text file
    // AName in a format of a file прошивки ROM.
    function LoadMemoryFromTextFile (ACapacity: integer; AName: PChar):integer; stdcall;

    // To create model of memory by the size Size bit with a name Name.
    // The function returns number(room) of model of memory, on which will be
    // The access is made. The basic memory in this case is not accessible.
    Function CreateMemory (Size: integer; Name: PChar): integer; stdcall;
    // To read in memory with number(room) Index no more ACapacity byte from
    // Text file AName in a format of a file прошивки ROM.
    Function mLoadMemoryFromTextFile (Index: integer; ACapacity: integer; AName: PChar):integer; stdcall;
    Function mReadValue (Index, Addr, Count: integer):PChar; stdcall; // bit
    Procedure mWriteValue (Index, Addr: integer; Value: PChar); stdcall; // bit
    Procedure mReadBytes (Index, Addr, Count: integer; Var Buf); stdcall; // byte
    Procedure mWriteBytes (Index, Addr, Count: integer; Var Buf); stdcall; // byte

    // To create variable models with a name AName,
    // Located to the address AAddr (in bits), size ASize bit and
    // Type vtXXXX
    function CreateValue (AName: PChar; AAddr, ASize, AType: integer): Pointer; stdcall;
    // To create variable models with a name AName,
    // Located to the address AAddr (in bits), size ASize bit and
    // Type vtXXXX in memory with number(room) Index
    function mCreateValue (Index: integer; AName: PChar; AAddr, ASize, AType: integer): Pointer; stdcall;
    // To read from the address Addr (number(room) of bit) Count bit.
    // Returns a line containing '0' and '1'.
    function ReadValue (Addr, Count: longint):PChar; stdcall;
    // To write down binary meaning(importance) Value (line contains '0' and '1')
    // In memory to the address Addr (number(room) of bit)
    procedure WriteValue (Addr: longint; Value: PChar); stdcall;

    // To insert the next text line of the description of job of the device on VHDL.
    Procedure InsertVHDLString (S: PChar); stdcall;
    // To receive parameters of generation VHDL (vhdlXXXX)
    Function GetVHDLOptions: longint; stdcall;

    // To receive a path to a design file
    Function GetProjectPath: PChar; stdcall;
    // To translate a file прошивки of memory from one format in another.
    // The type is defined(determined) порасширению.
    Procedure SaveMemFileAsHex (SourceFileName, DestFileName: PChar);

    // Stream (save and load state)
    function  GetPosition:integer; stdcall;
    procedure SetPosition(APos: integer); stdcall;
{ Origin:
soFromBeginning  - Offset is from the beginning of the resource. Seek moves to the position Offset. Offset must be >= 0.
soFromCurrent    - Offset is from the current position in the resource. Seek moves to Position + Offset.
soFromEnd        - Offset is from the end of the resource. Offset must be <= 0 to indicate a number of bytes before the end of the file.}
    function  Seek(Offset: Longint; Origin: Word): Longint; // Origin: soFromBeginning, soFromCurrent,

    procedure ReadBuffer(Dest: pointer; Count: integer); stdcall;    // Stream -> Dest
    procedure WriteBuffer(Source: pointer; Count: integer); stdcall; // Source->Stream

    procedure SetModelOptions(AOptions: integer); stdcall; // flOnTime,flOnChange,flCPU
    function  AddEvent(ME : TModelEvent; ALevel: integer; Time : comp) : THLCCADEvent; stdcall;
    procedure DelEvent(HE : THLCCADEvent); stdcall;

    procedure SetSubTime(ASubTime: comp); stdcall;
// To receive the interface of access to a history of contact
    procedure GetContactInterface (AContact: pointer; Var P:IContact); stdcall;
// Management of displayed time
    function GetViewTime:comp; stdcall;
    procedure SetViewTime (ATime: comp); stdcall;
// To receive a path to DLL of model
    function GetModelPath:PChar; stdcall;
// To receive a name of the file - project, from which the case was transferred on the circuit.
    function GetSourceProjectName: PChar; stdcall;
// Mechanism of preservation and restoration of parameters by model

   Procedure SetDeviceParamValue(S : PChar; Value : Pointer; Size : integer); stdcall;
   Procedure SetDeviceParamData(S : PChar; Data : Pointer; Size : integer); stdcall;
//  Procedure GetDeviceParam(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
   Procedure GetDeviceParamData(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;

   procedure Log(aMsg: PChar; aImmediately: boolean); stdcall;
   function  GetHInstance:cardinal; stdcall;
   procedure Idle; stdcall;

   // Memory access subset
   // Options: atRead = 256, atWrite = 512, atHide = 1024, - atRegister=1, atFlag=2, atBit=3, atMemory=4
   // NewMem memory with acRead access can be writed in OnCreate method only!
   //
   // Bit numeration for MemRead/MemWrite:
   //                    High   bit  Low    High     bit      Low    High bit
   //                   [7,6,5,4,3,2,1,0], [15,14,13,12,11,10,9,8], [23,22,...
   procedure MemNew (aName: PChar; aBitSize, aBitOffset, aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;
   procedure MemReg (aName: PChar; aBuffer: pointer; aBitSize,aBitOffset,aBPW: integer; aOptions: word; Var IMem : IMemory); stdcall;

   function  CheckFlag(cfFlag: integer):integer; stdcall; // return 1-true, 0-false, -1-unknown flag
   procedure SetDeviceDelay(const aDelay: comp); stdcall;
   function  GetVHDLoutputDir:pchar; stdcall;
   function  GetLanguage:pChar; stdcall; // get current language
   function  GetCompileMode:integer; stdcall; // mmUnknown, mmCheck,mmModeling,mmVHDLBuild

   function  GetMTime : integer; stdcall;

   // True - need stop
   function  RunInstruction(aInstrType : TInstrType) : boolean;                       stdcall;

   procedure AddMsg(MSGType : integer; Text : PChar);                                 stdcall;

   function  CompileWProject(FileName : PChar) : HResult; stdcall;
   function  GetCorpusName : PChar; stdcall;
   function  StopSimulateProcess : HResult; stdcall;

   // Result = TDeviceParameterType
   function  GetDeviceParamValueType(S: PChar; var data: pointer; var size: integer) : integer; stdcall;
  end;

// Интерфейс модели (Вызывается или Init+прочее+Done или VHDL###+Done)
  IModel = interface(IUnknown)
    ['{6C50690D-485D-4B19-8613-319635FCE73E}']
    Function Version:integer; stdcall; // the Version of the interface
    // Returns True, if the model was created successfully and case
    // Devices corresponds(meets) to model.
    Function Correct:boolean; stdcall;
    // See flXXXX of a constant
    Function Options:longint; stdcall;
    // Returns volume of required memory in bits - OUT-OF-DATE, to not use!
    Function MemorySize:longint; stdcall;

    // Performance
    // Is caused during 0 for initialization.
    // In this procedure the memory, variable and outputs(exits) is initialized.
    Procedure AutoStart; stdcall;
    // Is caused at change of meanings(importance) on contacts,
    // If the type flOnChange in Options is specified
    procedure OnChanged; stdcall;
    // Is caused through the certain intervals of time, if the type flOnTime in Options is specified.
    // First time is caused at the moment of time 0.
    // The model returns meaning(importance)
    // > =0 - it is required her(it) to call time in picoseconds, through which again
    // -1 - if it is more her(it) to cause does not follow
    Function ExecAfter:comp; stdcall;

    // Analysis
    // The method is caused after creation of means of the analysis
    Procedure AfterCreate; stdcall;
    // To show windows created by model.
    Procedure ShowForms; stdcall;
    // The method is caused before removal(distance) of model.
    Procedure OnDestroy; stdcall;
    // Passes the index to a chain byte
    Function DizAssembler (Data: Pointer; Var AsmLine: PChar): integer; stdcall;
    // To receive the size of the instruction in bytes
    Function GetInstrSize (Data: Pointer):integer; stdcall;
    // To receive the size by longest иструкции in bytes
    Function GetMaxInstrLength: integer; stdcall;
    // 1 after performance of the instruction, differently 0 (only for processors)
    Function IsInstructionRun: integer; stdcall;
    // To receive the size of a word of code memory in bits
    Function GetCodeMemoryWordSize: integer; stdcall;

    Procedure Save; stdcall;
    Procedure Load; stdcall;
    // VHDL
    // To return a name of the device for the generated device on VHDL
    Function VHDLGetName: PChar; stdcall;
    // To construct VHDL the description of job of the device, using a method IHLCCAD.InsertVHDLString
    Procedure VHDLBuildDescribe; stdcall;
    // To construct VHDL the description with connection of libraries
    Procedure VHDLLibraryDescribe; stdcall;

    Procedure SaveEvent (ME: TModelEvent); stdcall;
    Function LoadEvent (HE: THLCCADEvent): TModelEvent; stdcall;
    procedure ExecEvent (ME: TModelEvent); stdcall;
    function GetExecutedInstructionCount:integer; stdcall;
  end;

  IEventsHandler = interface(IUnknown)
    // Вызывается перед выполнением инструкции и передается pData
    // устанволенный IProcessorModel::SetData. Передается тип интсрукции.
    // Если вернул beStop, то надо остановить выполнение.
    function BeforeExecute(pData : pointer; type_ : integer) : integer; stdcall;
  end;

  IProcessorModel = interface(IUnknown)
    ['{5B2460A6-0AFE-4164-ACB6-EBA17A96A421}']
    function SetData(pData : pointer) : HResult; stdcall;
    function SetEventsHandler(pEsH : IEventsHandler) : HResult; stdcall;
    function PowerOn : HResult; stdcall;
  end;

// Function - constructor of models
  TInit = function(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;

Const
  acModel  = 1;
  acVHDL   = 2;
  acDizAsm = 3;

// Вспомогательные процедуры и функции.
  function mtToContactType(mType : byte):TContactType;
  function ptToOutType(pType : byte):TOutType;
  function ctToOutOptions(cType: byte):TOutOptions;

  function ContactOptionsToWord(cOptions: TOutOptions):word;
  function ContactTypeToWord(cType: TContactType):word;
  function OutTypeToWord(oType: TOutType):word;

  function OutTypesToStr(ATypes: TOutTYpes):string;
  function OutOptionsToStr(ATypes: TContactOptions):string;
  function OutOwnerTypesToStr(ATypes: TOutOwnerTypes):string;

  Function StrToID(S : string) : string;
  function CorrectBinValue(const S : string) : string;

implementation

Uses
  SysUtils;

function ContactOptionsToWord(cOptions: TOutOptions):word;
begin
  Case cOptions of
    ooLine   : Result := ctLine;
    ooDOT    : Result := ctDOT;
    ooClk    : Result := ctClk;
    ooDOTClk : Result := ctDOTClk;
    ooBus    : Result := ctBus;
    ooDOTBus : Result := ctDOTBus;
    else Result:=$FFFF;
  end;
end;

function ContactTypeToWord(cType: TContactType):word;
begin
  case cType of
    ctIn  : Result:=mtIn;
    ctOut : Result:=mtOut;
    ctBi  : Result:=mtBi;
    else Result:=$FFFF;
  end;
end;

function OutTypeToWord(oType: TOutType):word;
begin
  case oType of
    otNormal : Result := ptNormal; // Usual
    otZ      : Result := ptZ;      // With a Z-State
    otOC     : Result := ptOC;     // Open collector
    otOE     : Result := ptOE;     // Open emitter
    else Result:=$FFFF;
  end;
end;

function mtToContactType(mType : byte):TContactType;
begin
  Case mType of
    mtIn  : Result:=ctIn;
    mtOut : Result:=ctOut;
    mtBi  : Result:=ctBi;
    else FillChar(Result,SizeOf(Result),$FF);
  end;
end;

function ptToOutType(pType : byte):TOutType;
begin
  Case pType of
    ptNormal : Result:=otNormal;
    ptZ      : Result:=otZ;
    ptOC     : Result:=otOC;
    ptOE     : Result:=otOE;
    else FillChar(Result,SizeOf(Result),$FF);
  end;
end;

function ctToOutOptions(cType : byte):TOutOptions;
begin
  case cType of
    ctLine   : Result:=ooLine;
    ctDOT    : Result:=ooDOT;
    ctClk    : Result:=ooClk;
    ctDOTClk : Result:=ooDOTClk;
    ctBus    : Result:=ooBus;
    ctDOTBus : Result:=ooDOTBus;
    else Result:=ooError;
  end;
end;

function OutTypesToStr(ATypes: TOutTYpes):string;
begin
//  otNormal, otZ, otOE, otOC
  Result:='[';
  if otNormal in ATypes then Result:=Result+'Normal,';
  if otZ in ATypes then Result:=Result+'Z,';
  if otOE in ATypes then Result:=Result+'OE,';
  if otOC in ATypes then Result:=Result+'OC,';
  if length(Result)>1 then SetLength(Result,Length(Result)-1);
  Result:=Result+']';
end;

function OutOptionsToStr(ATypes: TContactOptions):string;
begin
// ooLine, ooDOT, ooClk, ooDOTClk, ooBus, ooDOTBus
  Result:='[';
  if ooLine in ATypes then Result:=Result+'Line,';
  if ooDot in ATypes then Result:=Result+'Dot,';
  if ooClk in ATypes then Result:=Result+'Clk,';
  if ooDotClk in ATypes then Result:=Result+'DotClk,';
  if ooBus in ATypes then Result:=Result+'Bus,';
  if ooDotBus in ATypes then Result:=Result+'DotBus,';
  if length(Result)>1 then SetLength(Result,Length(Result)-1);
  Result:=Result+']';
end;

function OutOwnerTYpesToStr(ATypes: TOutOwnerTypes):string;
begin
// otOnScheme, otOnCorpus, otOnPrincipical
  Result:='[';
  if otOnScheme in ATypes then Result:=Result+'Scheme,';
  if otOnCorpus in ATypes then Result:=Result+'Corpus,';
  if otOnPrincipical in ATypes then Result:=Result+'Principical,';
  if length(Result)>1 then SetLength(Result,Length(Result)-1);
  Result:=Result+']';
end;

Function MyUpCase(C : char) : char;
Const
  CUpChar : array['а'..'я'] of char =
    ('А','Б','В','Г','Д','Е','Ж','З','И','Й','К','Л','М','Н','О','П','Р',
     'С','Т','У','Ф','Х','Ц','Ч','Ш','Щ','Ъ','Ы','Ь','Э','Ю','Я');
Begin
  if C in ['а'..'я'] then Result:=CUpChar[C]
    else
  if C='ё' then Result:='Ё'
    else Result:=UpCase(C);
End;

Function MyUpperCase(S : string) : string;
Var I : integer;
Begin
  For I:=1 to Length(S) do
    S[I]:=MyUpCase(S[I]);
  Result:=S;
End;

Function MyLowCase(C : char) : char;
Const
  CLowChar : array['А'..'Я'] of char =
    ('а','б','в','г','д','е','ж','з','и','й','к','л','м','н','о','п','р',
     'с','т','у','ф','х','ц','ч','ш','щ','ъ','ы','ь','э','ю','я');
Begin
  if C in ['А'..'Я'] then Result:=CLowChar[C]
    else
  if C='Ё' then Result:='ё'
    else Result:=UpCase(C);
End;

Function MyLowerCase(S : string) : string;
Var I : integer;
Begin
  For I:=1 to Length(S) do
    S[I]:=MyLowCase(S[I]);
  Result:=S;
End;

Function StrToID(S : string) : string;
const
  RusChars : array['А'..'Я'] of string =
    ( 'A','B','V','G','D','E','G','Z','I','Y','K','L','M','N','O',
      'P','R','S','T','U','F','H','TS','CH','SH','SCH','t','A','m','E','YU','YA');
  Function aLow(C : char) : string;
  Begin
    Result:=MyUpCase(C);
    if Length(Result)>0 then
      Result:=RusChars[Result[1]];
    if Length(Result)>0 then Result:=LowerCase(Result);
  End;
  Function aUp(C : char) : string;
  Begin
    Result:=aLow(C);
    if Length(Result)>0 then;
  End;
Var
  I : integer;
  J : integer;
  SS : string;
Begin
  Result:='';
  if Length(S)=0 then
    Begin Result:='C'; Exit; End;
  For I:=1 to Length(S) do
    Case S[I] of
      'а'..'я' : Result:=Result+aLow(S[I]);
      'А'..'Я' : Result:=Result+aUp (S[I]);
      '0'..'9','a'..'z','A'..'Z','_' : Result:=Result+S[I];
      '^','&' : Result:=Result+'_';
    End;
  if Length(Result)>0 then
    Begin
      if Result[1] in ['0'..'9'] then Result:='a'+Result;
      if Result[Length(Result)]='_' then Result:=Result+'c';
    End;
  SS:=UpperCase(Result);
  if SS='IN' then Result:='o'+Result
    else
  if SS='OUT' then Result:='o'+Result
    else
  if SS='X01' then Result:='o'+Result;
  if Length(Result)<28 then Exit;

  // Pack length
  J:=Length(Result);
  For I:=1 to Length(Result) do
    Inc(J,Integer(Result[I])*I);
  Result:='o'+IntToHex(J,8)+Copy(Result,Length(Result)-15,16);
End;

function CorrectBinValue(const S : string) : string;
var
  P : PChar;
begin
  Result:=S;
  P:=PChar(Result);
  while P<>nil do
    begin
      if P^=#0 then exit;
      if not (P^ in ['0','1']) then P^:='0';
      Inc(P);
    end;
end;

end.