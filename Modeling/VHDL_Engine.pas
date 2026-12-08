{
  - флаги не накладываются на регистр флагов (регистр пока вообще не используется)
  - нужно в дизассемблере операнда
     искать переменную, если нет - искать сигнал, если нет - только тогда смещение

  + проблема с массивами сигналов - сигнал это же массив указателей на обьекты,
    нужно их где то создать!
}
unit VHDL_Engine;

interface

uses
  Classes, SystemPlus, SysUtils,
  UVHDLBase, UVHDLCompilerBase;

type
  PLogicState = ^TLogicState;
  TLogicState = (lsU, lsX, ls0, ls1, lsZ, lsW, lsL, lsH, lsN);
  PLogicStateArray = ^TLogicStateArray;
  TLogicStateArray = array[0..high(integer) div SizeOf(TLogicState)-8] of TLogicState;
  TLogicTable = array[lsU..lsN, lsU..lsN] of TLogicState;
  TProcessState = (psSuspended, psActive, psExecuted);

  TVHDLCommand = (
    cmADD, cmSUB, cmMUL, cmDIV, cmMOD, cmNEG,
    cmAND, cmOR, cmXOR, cmNOT,  cmLAND, cmLOR, cmLXOR, cmLNOT,
    cmCMP, cmCMPS, cmLCMP,
    cmLMOV, cmMOV,
    cmREP,
    cmJMP, cmJE, cmJNE, cmJL, cmJLE, cmJG, cmJGE, cmCALL, cmRET, cmSTOP,
    cmIn, cmOut);
  TVHDLCommands = array[Low(TVHDLCommand)..High(TVHDLCommand)] of TVHDLCommand;
  TVHDLCommandMnemonics = array[Low(TVHDLCommand)..High(TVHDLCommand)] of string;
  TVHDLCommandOpCount   = array[Low(TVHDLCommand)..High(TVHDLCommand)] of byte;

  TVHDLRegister          = (vrMP, vrIP, vrBP, vrSP, vrFR);
  TVHDLRegisterMnemonics = array[Low(TVHDLRegister)..High(TVHDLRegister)] of string;

  TVHDLAddressType          = (atDir, atReg, atRel, atRelReg, atDblRelReg);
  TVHDLAddressTypeMnemonics = array[Low(TVHDLAddressType)..High(TVHDLAddressType)] of string;

  PVHDLCommandMem = ^TVHDLCommandMem;
  TVHDLCommandMem = packed record
    Code     : word;    // TVHDLCommand
    Ad1, Ad2 : byte;    // TVHDLAddressType
    Op1,Op2  : pointer;
  end;

  TVHDLVariableLocation  = (vlGlobal, vlLocal);
  TVHDLVariableType      = (vtULogic, vtInteger, vtSignal);
  TVHDLVariableSizeTable = array[Low(TVHDLVariableType)..High(TVHDLVariableType)] of integer;

  TVHDLVariable = class
    Value       : pointer;
    VarType     : TVHDLVariableType;
    VarLocation : TVHDLVariableLocation;
    ByteSize    : integer;
    NotReuse    : boolean; // false for constant...
    Name        : string;
    constructor Create(aVarType : TVHDLVariableType; aPattern: TVHVariable);
    destructor Destroy; override;
  end;

  TVHDLArrayDimension = class
    LowIndex, HighIndex, Range, Weight : integer;
    constructor Create(aLow, aHi, aRange, aWeight: integer);
  end;

  TVHDLArray = class(TVHDLVariable)
    Dimensions : TList; //TVHDLArrayDimension
    function    Count:integer;
    constructor Create(aVarType : TVHDLVariableType; aPattern: TVHVariable);
    destructor  Destroy; override;
  end;

  TVHDLVariableManager = class
    Accessed      : TList; // доступные для повторного использования
    Variables     : TList; // все
    function    MakeVariable(aVarType : TVHDLVariableType; aPattern: TVHVariable):TVHDLVariable;
    function    MakeArray   (aVarType : TVHDLVariableType; aPattern: TVHVariable):TVHDLArray;
    function    MakeConst   (aVarType : TVHDLVariableType; aPattern: TVHConstant):TVHDLVariable;
    function    MakeConstArray(aVarType : TVHDLVariableType; aPattern: TVHConstant):TVHDLArray;
    procedure   FreeVariable(aVar : TVHDLVariable);
    function    GetName(aVarValue : pointer):string;
    constructor Create;
    destructor  Destroy; override;
  end;

  TVHDLHandler = procedure of object; // исполнение инструкции
  TVHDLEngine  = class
    Name           : string;
    // регистры, фдаги
    IP             : PVHDLCommandMem;
    MP, BP, SP, R0 : pointer;
    FR             : integer;
    E,G,L          : boolean;
    Stack,Code     : pointer;
    StackSize, CodeSize : integer;
    Vars           : TVHDLVariableManager;
    Op1,Op2        : pointer; // указатели на данные после декодирования операндов
    CodeTable      : array[Low(TVHDLCommand)..High(TVHDLCommand)] of TVHDLHandler;
    Registers      : array[Low(TVHDLRegister)..High(TVHDLRegister)] of PPointer; // указатели на регистры

    procedure   Init; // настраивает таблицы и т.п.
    constructor Create(aVars : TVHDLVariableManager; aName: string);
    destructor  Destroy; override;

    procedure _ADD;
    procedure _SUB;
    procedure _MUL;
    procedure _DIV;
    procedure _MOD;
    procedure _NEG;

    procedure _AND;
    procedure _OR;
    procedure _XOR;
    procedure _NOT;
    procedure _LAND;
    procedure _LOR;
    procedure _LXOR;
    procedure _LNOT;

    procedure _CMP;
    procedure _CMPS;
    procedure _LCMP;

    procedure _MOV;
    procedure _LMOV;

    procedure _REP;

    procedure _JMP;
    procedure _JE;
    procedure _JNE;
    procedure _JL;
    procedure _JLE;
    procedure _JG;
    procedure _JGE;
    procedure _CALL;
    procedure _RET;
    procedure _STOP;

    procedure _In;
    procedure _Out;


    function    Add(aCommand : TVHDLCommand;
                    aAt1     : TVHDLAddressType; aReg1 : TVHDLRegister; aOp1 : pointer;
                    aAt2     : TVHDLAddressType; aReg2 : TVHDLRegister; aOp2 : pointer
                    ):pointer; overload; // возвращает адрес (текущий) команды
    function    Add(aCommand: TVHDLCommand; aOp1, aOp2: pointer):pointer; overload; // отн. адр. относительно 0 (R0)
    procedure   DecodeOperands;
    procedure   Execute;

    function    DecodeOperand(aAddr: byte; aOp: pointer):string;
    function    DecodeInstruction(aInstrPtr: PVHDLCommandMem):string;
    procedure   DecodeVariables(aList: TStringList);
    procedure   DecodeInstructions(aList: TStringList);
    function    Decode:TStringList;
    procedure   DecodeToFile(aFileName: string; aAdd: boolean);
  end;

function  EncodeAddressing(aAT: TVHDLAddressType; aRG : TVHDLRegister):byte;
procedure DecodeAddressing(aAdr: byte; var aAT: TVHDLAddressType; var aRG : TVHDLRegister);

implementation

uses
  VHDL, VHDLConst;

const
  VariableTypeSize : TVHDLVariableSizeTable = (SizeOf(TLogicState), SizeOf(Integer), SizeOf(pointer));
  CommandMnemonics : TVHDLCommandMnemonics = (
   'ADD','SUB','MUL','DIV','MOD', 'NEG',
   'AND','OR','XOR','NOT', 'LAND','LOR','LXOR','LNOT',
   'CMP','CMPS','LCMP',
   'LMOV', 'MOV',
   'REP',
   'JMP','JE','JNE','JL','JLE','JG','JGE','CALL','RET','STOP',
   'In','Out');
  CommandOpCount       : TVHDLCommandOpCount = (
    2,2,2,2,2,2,
    2,2,2,2,2,2,2,2,
    2,2,2,
    2,2,
    2,
    1,1,1,1,1,1,1,2,1,0,
    2,2);
  RegisterMnemonics    : TVHDLRegisterMnemonics = ('MP','IP','BP','SP','FR');
  AddressTypeMnemonics : TVHDLAddressTypeMnemonics  = ('V','R', '@V', '(V+R)','@(V+R)');
  VariableTypeMnemonics     : array[Low(TVHDLVariableType)..High(TVHDLVariableType)] of string = ('STD_LOGIC','INTEGER','SIGNAL');
  VariableLocationMnemonics : array[Low(TVHDLVariableLocation)..High(TVHDLVariableLocation)] of string = ('Global','Local');

//------------------------ TVHDLVariable ---------------------------------------

constructor TVHDLVariable.Create(aVarType : TVHDLVariableType; aPattern: TVHVariable);
begin
  if Assigned(aPattern) then Name := aPattern.Name;
  varType  := aVarType;
  byteSize := VariableTypeSize[aVarType];
  Value    := AllocMem(byteSize);
end;

destructor TVHDLVariable.destroy;
begin
  ReallocMem(Value,0);
end;

//------------------------ TVHDLArrayDimension ------------------------------------

constructor TVHDLArrayDimension.Create(aLow, aHi, aRange, aWeight: integer);
begin
  LowIndex  := aLow;
  HighIndex := aHi;
  Range     := aRange;
  Weight    := aWeight;
end;

//------------------------ TVHDLArray ---------------------------------------

constructor TVHDLArray.Create(aVarType : TVHDLVariableType; aPattern: TVHVariable);
var
  Indexes  : TArrayIndexes;
  a        : TArrayIndex;
  i        : integer;
begin
  Dimensions := TList.create;
  VarType    := aVarType;
  Indexes    := TVHCTypeArray(aPattern.varType).Indexes;
  ByteSize   := VariableTypeSize[VarType];
  for i:=High(Indexes) downto Low(Indexes) do
    begin
      a := Indexes[i];
      Dimensions.Add(TVHDLArrayDimension.Create(a.cLow, a.cHigh, a.Range, ByteSize));
      ByteSize := ByteSize*a.Range;
    end;
  Indexes := nil;
  Value   := AllocMem(ByteSize);
end;

function TVHDLArray.Count:integer;
begin
  result := byteSize div VariableTypeSize[varType];
end;

destructor  TVHDLArray.Destroy;
begin
  FreeObjectList(Dimensions);
end;

//------------------------ TVHDLVariableManager -------------------------------------

function TVHDLVariableManager.MakeArray(aVarType : TVHDLVariableType; aPattern: TVHVariable):TVHDLArray;
begin
  result := TVHDLArray.Create(aVarType, aPattern);
  Variables.Add(result);
end;

function TVHDLVariableManager.MakeVariable(aVarType : TVHDLVariableType; aPattern: TVHVariable):TVHDLVariable;
var i: integer;
begin
  for i:=0 to Accessed.Count-1 do
    with TVHDLVariable(Accessed.list[i]) do
      if VarType=aVarType then
        begin
           result := Accessed.list[i];
           Accessed.Delete(i);
           exit;
        end;
  result := TVHDLVariable.Create(aVarType, aPattern);
  Variables.Add(result);
end;

{ TODO : Критично зависит от тогоа в каком виде Слава дает константы! }
function VHToLogicState(VHValue: pointer):TLogicState;
begin
  Result:=TLogicState(PInteger(VHValue)^);
end;

function TVHDLVariableManager.MakeConst(aVarType : TVHDLVariableType; aPattern: TVHConstant):TVHDLVariable;
begin
  if TVHCType(aPattern.VarType).BaseType=vbARRAY then
    begin
      result := MakeConstArray(aVarType, aPattern);
      exit;
    end;
  result          := TVHDLVariable.Create(aVarType, aPattern);
  Result.NotReuse := true;
  Variables.Add(result);
  case aVarType of
    vtULogic  : PLogicState(result.Value)^ := VHToLogicState(aPattern.Value);
    vtInteger : PInteger(result.Value)^    := PInteger(aPattern.Value)^;
    else RE('Unknown const type');
  end;
end;

function  TVHDLVariableManager.MakeConstArray(aVarType : TVHDLVariableType; aPattern: TVHConstant):TVHDLArray;
var
  i: integer;
begin
  result          := MakeArray(aVarType, aPattern);
  Result.NotReuse := true;
  case aVarType of
    vtULogic  :
      for i:=0 to result.Count-1 do
        PLogicStateArray(result.Value)[i] := TLogicState(PPointerList(aPattern.Value)[i]);
    vtInteger :
      for i:=0 to result.Count-1 do
        integer(PPointerList(result.Value)[i]) := integer(PPointerList(aPattern.Value)[i]);
    else RE('Unknown const (of array) type');
  end;
end;

procedure TVHDLVariableManager.FreeVariable(aVar : TVHDLVariable);
begin
  if not aVar.NotReuse then Accessed.Add(aVar);
end;

function TVHDLVariableManager.GetName(aVarValue : pointer):string;
var i: integer;
begin
  for i:=0 to Variables.count-1 do
    if TVHDLVariable(Variables.list[i]).Value=aVarValue then
      begin
        result := TVHDLVariable(Variables.list[i]).Name;
        if result='' then result := 'A' + inttostr(i+1);
        exit;
      end;
  result := '$' + IntToHex(integer(aVarValue), 8);// 'unknown';
end;

constructor TVHDLVariableManager.Create;
begin
  Variables     := TList.create;
  Accessed      := TList.create;
end;

destructor TVHDLVariableManager.Destroy;
begin
  FreeObjectList(Variables);
  FreeObjectList(Accessed);
end;

//------------------------- TVHDLEngine --------------------------------------
procedure   TVHDLEngine.Init; // настраивает таблицы и т.п.
var
  i: TVHDLCommand;
  j: TVHDLRegister;
begin
  IP                := Code;
  SP                := pChar(Stack)+StackSize;
  CodeTable[cmADD]  := _ADD;
  CodeTable[cmSUB]  := _SUB;
  CodeTable[cmMUL]  := _MUL;
  CodeTable[cmDIV]  := _DIV;
  CodeTable[cmMOD]  := _MOD;
  CodeTable[cmNEG]  := _NEG;
  CodeTable[cmAND]  := _AND;
  CodeTable[cmOR]   := _OR;
  CodeTable[cmXOR]  := _XOR;
  CodeTable[cmNOT]  := _NOT;
  CodeTable[cmLAND] := _LAND;
  CodeTable[cmLOR]  := _LOR;
  CodeTable[cmLXOR] := _LXOR;
  CodeTable[cmLNOT] := _LNOT;
  CodeTable[cmCMP]  := _CMP;
  CodeTable[cmCMPS] := _CMPS;
  CodeTable[cmLCMP] := _LCMP;
  CodeTable[cmMOV]  := _MOV;
  CodeTable[cmLMOV] := _LMOV;
  CodeTable[cmREP]  := _REP;
  CodeTable[cmJMP]  := _JMP;
  CodeTable[cmJE]   := _JE;
  CodeTable[cmJNE]  := _JNE;
  CodeTable[cmJL]   := _JL;
  CodeTable[cmJLE]  := _JLE;
  CodeTable[cmJG]   := _JG;
  CodeTable[cmJGE]  := _JGE;
  CodeTable[cmCALL] := _CALL;
  CodeTable[cmRET]  := _RET;
  CodeTable[cmSTOP] := _STOP;
  CodeTable[cmIn]   := _IN;
  CodeTable[cmOut]  := _OUT;
  for i:=low(CodeTable) to High(CodeTable) do
    if not assigned(CodeTable[i]) then raise exception.create('Command not found');

  Registers[vrMP]   := @MP;
  Registers[vrIP]   := @IP;
  Registers[vrBP]   := @BP;
  Registers[vrSP]   := @SP;
  Registers[vrFR]   := @FR;
  for j:=low(Registers) to High(Registers) do
    if not assigned(Registers[j]) then raise exception.create('Command not found');
end;

constructor TVHDLEngine.Create(aVars : TVHDLVariableManager; aName: string);
begin
  CodeSize  := 64*1024; { TODO : 64k code memory - hard! }
  Code      := AllocMem(CodeSize);
  StackSize := 16*1024;
  Stack     := AllocMem(StackSize);
  Vars := aVars;
  Name := aName;
  Init;
end;

destructor  TVHDLEngine.Destroy;
begin
  ReallocMem(Code,0);
  Vars.Free;
end;

{ TODO : For searching source of error }
function GetLogicState(p:pointer):PLogicState;
begin
  result := p;
  if result^=lsU then
    result^:=lsU;
end;

//-------------------- арифметические -------
procedure TVHDLEngine._ADD;
begin
  PInteger(op1)^ := PInteger(op1)^ + PInteger(op2)^;
end;

procedure TVHDLEngine._SUB;
begin
  PInteger(op1)^ := PInteger(op1)^ - PInteger(op2)^;
end;

procedure TVHDLEngine._MUL;
begin
  PInteger(op1)^ := PInteger(op1)^ * PInteger(op2)^;
end;

procedure TVHDLEngine._DIV;
begin
  PInteger(op1)^ := PInteger(op1)^ div PInteger(op2)^;
end;

procedure TVHDLEngine._MOD;
begin
  PInteger(op1)^ := PInteger(op1)^ mod PInteger(op2)^;
end;

procedure TVHDLEngine._NEG;
begin
  PInteger(op1)^ := -PInteger(op2)^;
end;

//------------------- логические --------

procedure TVHDLEngine._AND;
begin
  PInteger(op1)^ := PInteger(op1)^ and PInteger(op2)^;
end;

procedure TVHDLEngine._OR;
begin
  PInteger(op1)^ := PInteger(op1)^ or PInteger(op2)^;
end;

procedure TVHDLEngine._XOR;
begin
  PInteger(op1)^ := PInteger(op1)^ xor PInteger(op2)^;
end;

procedure TVHDLEngine._NOT;
begin
  PInteger(op1)^ := not PInteger(op2)^;
end;

procedure TVHDLEngine._LAND;
begin
  GetLogicState(op1)^ := And_table[GetLogicState(op1)^, GetLogicState(op2)^];
end;

procedure TVHDLEngine._LOR;
begin
  GetLogicState(op1)^ := Or_table[GetLogicState(op1)^, GetLogicState(op2)^];
end;

procedure TVHDLEngine._LXOR;
begin
  GetLogicState(op1)^ := Xor_table[GetLogicState(op1)^, GetLogicState(op2)^];
end;

procedure TVHDLEngine._LNOT;
begin
  GetLogicState(op1)^ := Not_table[GetLogicState(op2)^];
end;

//---------------- сравнения -----------------------

procedure TVHDLEngine._CMP;
begin
  E := PCardinal(op1)^=PCardinal(op2)^;
  L := PCardinal(op1)^<PCardinal(op2)^;
  G := not E and not L;
end;

procedure TVHDLEngine._CMPS;
begin
  E := PInteger(op1)^=PInteger(op2)^;
  L := PInteger(op1)^<PInteger(op2)^;
  G := not E and not L;
end;

procedure TVHDLEngine._MOV;
begin
  PInteger(Op1)^ := PInteger(Op2)^;
end;

procedure TVHDLEngine._LMOV;
begin
  GetLogicState(OP1)^ := GetLogicState(OP2)^;
end;

// REP Count, Size
// Size состоит из вдух 16-пазрядных слов: Size1, Size2
// вычисляет операнды следующей команды и выполняет ее Count раз,
// каждый раз увеличивая OP1, OP2 операнды на Size1, Size2.
procedure TVHDLEngine._REP;
var i,n,s1,s2: integer;
begin
  n  := PInteger(OP1)^;
  s1 := PInteger(OP2)^ shr 16;
  s2 := PInteger(OP2)^ and $FFFF;
  DecodeOperands;
  for i:=1 to n do
    begin
      CodeTable[TVHDLCommand(IP.Code)];
      inc(pChar(OP1), s1);
      inc(pChar(OP2), s2);
    end;
  inc(pChar(IP), SizeOf(TVHDLCommandMem));
end;

procedure TVHDLEngine._LCMP;
begin
  E := GetLogicState(OP1)^ = GetLogicState(OP2)^;
  L := false;
  G := false;
end;

//-------------- управления -------------
procedure TVHDLEngine._JMP;
begin
  IP := PPointer(op1)^;
end;

procedure TVHDLEngine._JE;
begin
  if E then IP := PPointer(op1)^;
end;

procedure TVHDLEngine._JNE;
begin
  if not E then IP := PPointer(op1)^;
end;

procedure TVHDLEngine._JL;
begin
  if L then IP := PPointer(op1)^;
end;

procedure TVHDLEngine._JLE;
begin
  if L or E then IP := PPointer(op1)^;
end;

procedure TVHDLEngine._JG;
begin
  if G then IP := PPointer(op1)^;
end;

procedure TVHDLEngine._JGE;
begin
  if G or E then IP := PPointer(op1)^;
end;

{ OP1=Addr, OP2=LocalSize
  ********* >SP old
  * BP old*
  *********
  *       *
  * Local *
  *       *
  ********* >BP new
  * Ret   *
  *********
  * LSize *
  ********* >SP new  }
procedure TVHDLEngine._CALL;
begin
  dec(pChar(SP), 4);
  PPointer(SP)^ := BP;
  dec(pChar(SP), integer(Op2)); // for Local variables
  BP := SP;
  dec(pChar(SP), 4);
  PPointer(SP)^ := IP;
  dec(pChar(SP), 4);
  PPointer(SP)^ := Op2;
  IP            := Op1;
end;

procedure TVHDLEngine._RET;
begin
  IP := ppointer(pChar(BP)-4)^;
  SP := pChar(BP) + pInteger(pChar(BP)-8)^;
  BP := pPointer(SP)^;
  inc(pChar(SP),4);
end;

procedure TVHDLEngine._STOP;
begin
  raise exception.create('STOP command');
end;

// ----------------- ввода-вывода ----------------------------

procedure TVHDLEngine._In;
begin
  GetLogicState(op1)^ := TSignal(PPointer(Op2)^)._In;
end;

procedure TVHDLEngine._Out;
begin
  TSignal(PPointer(Op1)^)._Out(GetLogicState(op2)^);
end;

function EncodeAddressing(aAT: TVHDLAddressType; aRG : TVHDLRegister):byte;
begin
  result := (Ord(aRG) shl 4) or Ord(aAT);
end;

procedure DecodeAddressing(aAdr: byte; var aAT: TVHDLAddressType; var aRG : TVHDLRegister);
begin
  aAT := TVHDLAddressType(aAdr and $F);
  aRG := TVHDLRegister(aAdr shr 4);
end;

function TVHDLEngine.Add(aCommand: TVHDLCommand; aOp1, aOp2: pointer):pointer; // возвращает адрес (текущий) команды
begin
  result := Add(aCommand, atRel, vrMP, aOp1, atRel, vrMP, aOp2);
end;

function TVHDLEngine.Add(aCommand : TVHDLCommand;
  aAt1 : TVHDLAddressType; aReg1 : TVHDLRegister; aOp1 : pointer;
  aAt2 : TVHDLAddressType; aReg2 : TVHDLRegister; aOp2 : pointer):pointer;
begin
  result := IP;
  with IP^ do
    begin
      Code := Ord(aCommand);
      Ad1  := EncodeAddressing(aAt1, aReg1);
      Ad2  := EncodeAddressing(aAt2, aReg2);
      Op1  := aOp1;
      Op2  := aOp2;
    end;
  inc(pChar(IP), SizeOf(TVHDLCommandMem));
end;

procedure   TVHDLEngine.DecodeOperands;
begin
  with PVHDLCommandMem(IP)^ do
    begin
      case TVHDLAddressType(ad1 and $F) of // decode address of Operand - 1 (dest)
        atDir       : self.op1 := @op1;
        atReg       : self.op1 := Registers[TVHDLRegister(Ad1 shr 4)];
        atRel       : self.op1 := op1;
        atRelReg    : self.op1 := pChar(Registers[TVHDLRegister(Ad1 shr 4)]^) + cardinal(Op1);
        atDblRelReg : self.op1 := ppointer(pChar(Registers[TVHDLRegister(Ad1 shr 4)]^) + cardinal(Op1))^;
      end;
      case TVHDLAddressType(ad2 and $F) of // decode address of Operand - 2 (dest)
        atDir       : self.op2 := @op2;
        atReg       : self.op2 := Registers[TVHDLRegister(Ad2 shr 4)];
        atRel       : self.op2 := op2;
        atRelReg    : self.op2 := pChar(Registers[TVHDLRegister(Ad2 shr 4)]^) + cardinal(Op2);
        atDblRelReg : self.op2 := ppointer(pChar(Registers[TVHDLRegister(Ad2 shr 4)]^) + cardinal(Op2))^;
      end;
    end;
end;

procedure   TVHDLEngine.Execute;
var C: TVHDLCommand;
begin
  IP := Code;
  SP := pChar(Stack) + StackSize;
  while TVHDLCommand(IP.Code)<>cmStop do
    begin
      DecodeOperands;
      C := TVHDLCommand(IP.Code);
      inc(pChar(IP), SizeOf(TVHDLCommandMem));
      CodeTable[C];
    end;
end;

//-------------------------- Decoding ---------

function TVHDLEngine.DecodeOperand(aAddr: byte; aOp: pointer):string;
var
  s: string;
  i: integer;
begin
  s      := AddressTypeMnemonics[TVHDLAddressType(aAddr and $F)];
  result := '';
  for i:=1 to length(s) do
    case s[i] of
      'V' : result := result + Vars.GetName(aOp);
      'R' : result := result + RegisterMnemonics[TVHDLRegister(aAddr shr 16)];
      else result := result + s[i];
    end;
end;

function TVHDLEngine.DecodeInstruction(aInstrPtr: PVHDLCommandMem):string;
var n: integer;
begin
  with aInstrPtr^ do
    begin
      result := CommandMnemonics[TVHDLCommand(Code)];
      result := result + repchar(' ',8-length(result));
      n      := CommandOpCount[TVHDLCommand(Code)];
      if n>0 then result := result + DecodeOperand(ad1,op1);
      if n>1 then result := result + ',' + DecodeOperand(ad2,op2);
    end;
end;

function TVHDLEngine.Decode:TStringList;
begin
  result := TStringList.Create;
  DecodeVariables(result);
  DecodeInstructions(result);
end;

procedure TVHDLEngine.DecodeVariables(aList: TStringList);
var
  i : integer;
  v : TVHDLVariable;
  s : string;
begin
  // decode variables
  if vars.Variables.Count>0 then aList.add(';--- Variable declaration section ---');
  for i:=0 to vars.Variables.Count-1 do
    begin
      v := vars.Variables.list[i];
      s := VariableLocationMnemonics[v.VarLocation];
      s := s + repchar(' ',8-length(s));
      s := s + VariableTypeMnemonics[v.VarType];
      s := s + repchar(' ',20-length(s));
      if v.Name='' then s := s + 'A' + IntToStr(i+1) else s := s+v.Name;
      s := s + repchar(' ',24-length(s));
      s := s + inttostr(v.byteSize);
      aList.Add(s);
    end;
end;

procedure TVHDLEngine.DecodeInstructions(aList: TStringList);
var p : PVHDLCommandMem;
begin
  P      := Code;
  aList.add(';--- Code definition section ---');
  repeat
    aList.Add(DecodeInstruction(P));
    if TVHDLCommand(P.Code)=cmStop then break else inc(pChar(P), SizeOf(TVHDLCommandMem));
  until false;
end;

procedure TVHDLEngine.DecodeToFile(aFileName: string; aAdd: boolean);
var
  i: integer;
  s: TStringList;
  f: TextFile;
begin
  assign(f,aFileName);
  if aAdd and FileExists(aFileName) then Append(f) else rewrite(f);
  try
    writeln(f,'____________ ',Name,' ____________');
    s := TStringList.Create;
    if not aAdd then DecodeVariables(s);
    DecodeInstructions(s);
    for i:=0 to s.Count-1 do
      writeln(f,s[i]);
    s.Free;
  finally
    Close(f);
  end;
end;

end.
