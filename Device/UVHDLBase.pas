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
    voMOV,            // Variable dest, Variable source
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
    voWait
  );          
  TVHOperSet = set of TVHOper;
Const
  TVHOperInternal : TVHOperSet = [voArrayItem,voMOV,voCE,voCNE,voCG,voCGE,voCL,voCLE];
  TVHOperCompare  : TVHOperSet = [voCE,voCNE,voCG,voCGE,voCL,voCLE];

Type
  TVHSignal = class;
  TVHArch   = class;

  TVHEntity = class
    Name           : string;
    Signals        : TList;     // External contacts
    Arch           : TVHArch;
    Constructor Create;
    Destructor  Destroy;                                                             override;
  End;

  TVHArch = class
    Name           : string;
    Signals        : TList;
    Components     : TList;     // TVHEntity
    Links          : TList;
    Processes      : TList;
    Constructor Create;
    Destructor  Destroy;                                                             override;
  End;

  TVHLink = class
    Src,Dst        : TVHSignal;
  End;

  TVHProcess = class
    Name           : string;
    Activities     : TList;   // TVHSignal
    Commands       : TList;   // TCommand
    Variables      : TList;
    Constructor Create;
    Destructor  Destroy;                                                             override;
  End;

  TVHVariable = class
    Owner          : pointer;
    Name           : string;
    BitSize        : integer;
//    Type_          : TVHCType;
//    BaseType       : TVHBaseType;
    IsArray        : boolean;
//    Function    GetValue : pointer; virtual;
  End;

  TVHSignal = class(TVHVariable)
    DirType        : byte;     // in, out, bi
    SignalModel    : TObject;
  End;

  TVHConstant = class(TVHVariable)
    Value          : pointer;
  End;

  TVHCommand = class
    Code           : TVHOper;
    Operands       : TList;// TVHCommand with resurn, TVHVariable
    Constructor Create(aCode : TVHOper);
    Destructor  Destroy; override;
  End;

implementation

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

//////////////////// TVHArch ////////////////////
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