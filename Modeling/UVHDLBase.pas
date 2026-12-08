unit UVHDLBase;

interface

Uses
  SysUtils, Classes, 
  UVHDLConsts, USystem, MemoryExt, SystemPlus;

Type
  TVHOper = (
    voGroup,
    voNOT,            // Variable source                     -> Variable
    voAND,voOR,voXOR, // Variable source, Variable source    -> Variable
    voArrayItem,      // Array variable, Integer variable    -> Variable
    voMOV,            // Variable                            -> Variable
    voCE,voCNE,voCG,voCGE,voCL,voCLE, // Variable1,Variable2 -> Boolean type
    voIF,             // Conditional variable, Then expression, else expression
    voFallingEdge,
    voRisingEdge,     // Variable source                     -> Boolean type
    voADD,
    voSUB,
    voMUL,
    voDIV,
    voMOD,
    voABS,
    voSCALE,
    voNEG,
    voNAND,
    voNOR,
    voXNOR,
    voSLL,
    voSRL,
    voSLA,
    voSRA,
    voROL,
    voROR,
    voIndex,
    voAssert,
    voWait,
    voMovAfter
  );
  TVHOperSet = set of TVHOper;
Const
  TVHOperInternal : TVHOperSet = [voArrayItem,voMOV,voCE,voCNE,voCG,voCGE,voCL,voCLE];
  TVHOperCompare  : TVHOperSet = [voCE,voCNE,voCG,voCGE,voCL,voCLE];

Type
  TVHBaseType = (vbInteger,vbReal,vbULogic,vbEnum,vbArray);
  TVHBaseTypeSet = set of TVHBaseType;

Type
  TVHSignal = class;
  TVHArch   = class;

  TVHEntity = class
    Name           : string;
    Signals        : TList;     // External contacts
    Arch           : TVHArch;

    Owner          : TVHEntity;
    Processes      : TList;
    Constructor Create;
    Destructor  Destroy;                                                             override;
  End;

  TVHArch = class
    Name           : string;
    Signals        : TList;
    Components     : TList;     // TVHEntity
    Links          : TList;
    Processes      : TList;
    Code           : TList;
    Constructor Create;
    Destructor  Destroy;                                                             override;
  End;

  TVHComponent = class
    Entity         : TVHEntity;
    FullEntity     : TVHEntity;
    Processes      : TList;
    Constructor Create;
  End;

  TVHLink = class
    Src,Dst        : TVHSignal;
  End;

  TVHProcess = class
    Name           : string;
    Activities     : TList; // TVHSignal
    Commands       : TList; // TCommand
    Variables      : TList;
    Constructor Create;
    Destructor  Destroy;                                                             override;
  End;

  TArrayIndex = record
    SubType : pointer; //TVHCTypeInteger;
    Range,cLow,cHigh : integer;
  End;
  
  TArrayIndexes = array of TArrayIndex;

  TVHVariable = class
  protected
  public
    Owner          : pointer;
    Name           : string;
    VarType        : pointer; //TVHCType;
    BitSize        : integer;

     // BaseType : TVHBaseType;   переменная или массив
     // if BaseType=vbARRAY then
     //   TVHCTypeArray = class(TVHCType)
     //     Indexes  : TArrayIndexes;
     //     Item     : TVHCType;

//    Function    GetValue : pointer; virtual;
  End;

  TVHSignal = class(TVHVariable)
    DirType        : byte;     // in, out, bi
    SignalModel    : pointer;
    ForwardSignal  : TVHSignal; // for signal of Component map -> signal of Architecture
  End;

  TVHConstant = class(TVHVariable)
    Value          : pointer;
    Procedure Init;
  End;

  TVHCommand = class
    Code           : TVHOper;
    Operands       : TList;// TVHCommand with resurn, TVHVariable
    Constructor Create(aCode : TVHOper);
    Destructor  Destroy; override;
  End;

  {
  TVHOper = (
    voNone,
    voADD,voSUB,
    voMUL,voDIV,voMOD,
    voNot,voABS,voSCALE,voNEG,
    voAND,voOR,voXOR,voNAND,voNOR,voXNOR,
    voSLL,voSRL,voSLA,voSRA,voROL,voROR,
    voCE,voCNE,voCG,voCGE,voCL,voCLE,
    voIndex,voMOV
  );
  TVHOperSet = set of TVHOper;
  TVHOperand  = pointer;

Const
  VHTwiceOper : TVHOperSet = [
    voADD,voSUB,
    voMUL,voDIV,voMOD,
    voSCALE,
    voAND,voOR,voXOR,voNAND,voNOR,voXNOR,
    voSLL,voSRL,voSLA,voSRA,voROL,voROR,
    voCE,voCNE,voCG,voCGE,voCL,voCLE,
    voIndex,voMOV];
  VHOperResult : TVHOperSet = [
    voADD,voSUB,
    voMUL,voDIV,voMOD,
    voSCALE,
    voAND,voOR,voXOR,voNAND,voNOR,voXNOR,
    voSLL,voSRL,voSLA,voSRA,voROL,voROR,
    voCE,voCNE,voCG,voCGE,voCL,voCLE,
    voIndex];
}
Function IntToOper(C : integer) : TVHOper;
Function OperToStr(O : TVHOper) : string;

implementation

Uses UVHDLCompilerBase;

Function IntToOper(C : integer) : TVHOper;
Begin
  Result:=voNOT;
  Case C of
{    cmvhADD   : Result:=voADD;
    cmvhSUB   : Result:=voSUB;
    cmvhMUL   : Result:=voMUL;
    cmvhDIV   : Result:=voDIV;
    cmvhMOD   : Result:=voMOD;}
    cmvhNot   : Result:=voNOT;
{    cmvhABS   : Result:=voABS;
    cmvhSCALE : Result:=voSCALE;
    cmvhNEG   : Result:=voNEG;}
    cmvhAND   : Result:=voAND;
    cmvhOR    : Result:=voOR;
    cmvhXOR   : Result:=voXOR;
{    cmvhNAND  : Result:=voNAND;
    cmvhNOR   : Result:=voNOT;
    cmvhXNOR  : Result:=voXNOR;
    cmvhSLL   : Result:=voSLL;
    cmvhSRL   : Result:=voSRL;
    cmvhSLA   : Result:=voSLA;
    cmvhSRA   : Result:=voSRA;
    cmvhROL   : Result:=voROL;
    cmvhROR   : Result:=voROR;}
    cmvhCE    : Result:=voCE;
    cmvhCNE   : Result:=voCNE;
    cmvhCG    : Result:=voCG;
    cmvhCGE   : Result:=voCGE;
    cmvhCL    : Result:=voCL;
    cmvhCLE   : Result:=voCLE;
    cmvhIndex : Result:=voArrayItem;
    cmvhMOV   : Result:=voMOV;
    cmvhIF    : Result:=voIF;
    else Abort;
  End;
End;

Function OperToStr(O : TVHOper) : string;
Begin
  Case O of
    voNOT       : Result:='NOT';
    voAND       : Result:='AND';
    voOR        : Result:='OR';
    voXOR       : Result:='XOR';
    voArrayItem : Result:='Index';
    voMOV       : Result:='MOV';
    voCE        : Result:='CE';
    voCNE       : Result:='CNE';
    voCG        : Result:='CG';
    voCGE       : Result:='CGE';
    voCL        : Result:='CL';
    voCLE       : Result:='CLE';
    voIF        : Result:='IF';
    else Result:='Error operation type';
  End;
End;

//////////////////// TVHEntity ////////////////////
Constructor TVHEntity.Create;
Begin
  Signals:=TNList.Create;
End;

Destructor  TVHEntity.Destroy;
Begin
  Signals.Free;
  Inherited;
End;

//////////////////// TVHArch ////////////////////
Constructor TVHArch.Create;
Begin
  Signals:=TNList.Create;
  Components:=TNList.Create;
  Links:=TNList.Create;
  Processes:=TNList.Create;
End;

Destructor  TVHArch.Destroy;
Begin
  Signals.Free;
  Components.Free;
  Links.Free;
  Processes.Free;
  Inherited;
End;

//////////////////// TVHComponent ////////////////////
Constructor TVHComponent.Create;
Begin
  Processes:=TList.Create;
End;

//////////////////// TVHProcess ////////////////////
Constructor TVHProcess.Create;
Begin
  Activities  :=TNList.Create;
  Commands    :=TNList.Create;
  Variables   := TList.create;
End;

Destructor  TVHProcess.Destroy;
Begin
  Activities.Free;
  Commands.Free;
  Variables.Free;
  Inherited;
End;

Procedure TVHConstant.Init;
Begin
  GetMem(Value,TVHCType(VarType).ByteSize);
End;
//////////////////// TVHCommand ////////////////////
Constructor TVHCommand.Create;
Begin
  Operands:=TNList.Create;
End;

Destructor  TVHCommand.Destroy;
Begin
  Operands.Free;
  Inherited;
End;

end.
