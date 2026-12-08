unit UVHDLCompilerBase;

interface

Uses
  Windows, Classes, SysUtils,
  SystemPlus, USystem, UVHDLBase, MemoryExt, UVHDLConsts;

Type
  TVHCClass = (vcManager,vcLibrary,vcPackage,vcFile,vcEntity,vcArch,vcComponent,vcComponentMap,
               vcSignal,vcVariable,vcConstant,vcProcess,vcType,vcFunction,vcExpression);
  TVHCClassSet = set of TVHCClass;

Const
  TVHOperInternal : TVHOperSet = [voArrayItem,voMOV,voMOVAfter,voCE,voCNE,voCG,voCGE,voCL,voCLE];
  TVHOperCompare  : TVHOperSet = [voCE,voCNE,voCG,voCGE,voCL,voCLE];

Type
  TVHCType = class;
  TVHCLibrary = class;
  TVHCConstant = class;
  TVHCFunction = class;
  TVHCTypeInteger = class;
  TVHCProcess = class;

  TCallParam = record
    SubType : TVHCType;
  End;
  TCallParams = array of TCallParam;

  TArrayIndex = record
    SubType : TVHCTypeInteger;
    Range,cLow,cHigh : integer;
  End;
  TArrayIndexes = array of TArrayIndex;

  TVHCBase = class(TPublic)
  private
    FPos       : TPoint;
    FName      : string;
    FCType     : TVHCClass;
    FOwner     : TVHCBase;
    FItems     : TList;
    FHideItems : TList;
    FLock      : boolean;
    FInfo      : pointer;
  public
    property Name  : string    read FName  write FName;
    property Owner : TVHCBase  read FOwner write FOwner;
    property CType : TVHCClass read FCType write FCType;
    property Items : TList    read FItems;
    property Pos   : TPoint read FPos;
    property HideItems : TList read FHideItems;

    Constructor Create(aCType : TVHCClass; aName : string; aOwner : TVHCBase; aVisible : boolean);
    Destructor  Destroy;                                                             override;
    Function    IsEqual(C : TVHCBase) : boolean;                                     virtual;
    Function    FindByName(const aName : string; CTypes : TVHCClassSet; Local : boolean) : pointer;
    Function    FindItemByName(const aName : string; CType : TVHCClass; Local,Hides : boolean) : pointer;
    Function    FindTypeByValue(const aValue : string; VType : TVHBaseTypeSet; Local : boolean) : TVHCType;
    Function    FindItemsByType(CType : TVHCClass) : TList;
    Function    FindItemsByTypes(CTypes : TVHCClassSet) : TList;
    procedure   CheckItemsByType(CType : TVHCClass; CheckProc : TNotifyEvent);
    procedure   CheckItemsByTypes(CTypes : TVHCClassSet; CheckProc : TNotifyEvent);
    Procedure   IncludeItem(P : TVHCBase);
    Procedure   AddItem(P : pointer);                                                overload;
    Procedure   AddItem(Index : integer; P : pointer);                               overload;

    Function    CheckAfter : boolean;                                                virtual;
//    Procedure   Save(S : TNStream);                                                  virtual;
    Function    TextInfo : string;                                                   virtual;
    Function    GetInfo : pointer;                                                   virtual;

    Procedure   Error(Code : integer; const Param : string);
  End;

  TVHCManager = class(TVHCBase)
    Work : TVHCLibrary;
    Heap : TNList;
    Constructor Create(FileName : string);
    Destructor  Destroy;                                                             override;
  End;

  TVHCLibrary = class(TVHCBase)
    FileName       : string;
    Constructor Create(aName,aFileName : string; NeedCompile : boolean);
    Constructor CreateStandard;
    Constructor CreateIEEE;
    Constructor CreateLPM;
    Procedure   Compile;

    Function    GetEntity(const aCorpusName : string) : TVHEntity;
  End;

  TVHCFile = class(TVHCBase)
  private
    FFileName      : string;
    FConstants     : TStringList;
  public
    property FileName : string read FFileName;
    property Constants : TStringList read FConstants;
    Constructor Create(const aFileName : string; aOwner : TVHCBase);
    Destructor  Destroy;                                                             override;
    Function    FindConstants(const S : string) : TVHCConstant;
  End;

  TVHCEntity = class(TVHCBase)
    Function    IsEqual(C : TVHCBase) : boolean;                                     override;
    Function    GetInfo : pointer;                                                   override;
//    Function    CheckAfter : boolean;                                                override;
  End;

  TVHCArch = class(TVHCBase)
    Constructor Create(const aName : string; aOwner : TVHCBase);
    Function    GetInfo : pointer;                                                   override;
  End;

  TVHCComponent = class(TVHCEntity)
    Function    CheckAfter : boolean;                                                override;
  End;

  TVHCComponentMap = class(TVHCBase)
    Constructor Create(const aName : string; aOwner : TVHCBase);
    Function    GetInfo : pointer;                                                   override;
  End;

  TVHCVariable = class(TVHCBase)
  private
  public
    SubType : TVHCType;
    PresetValue : string;
    Constructor Create(const aName : string; aOwner : TVHCBase; aSubType : TVHCType);
    Function    FindOperation(O : TVHOper) : TVHCFunction;
    Procedure   MakeCompatibility(aType : TVHCType);                                 virtual;
    Function    GetInfo : pointer;                                                   override;
    Procedure   AddActivities(L : TList);                                            virtual;
    Function    TextInfo : string;                                                   override;
  End;

  TVHCFunction = class(TVHCVariable)
    Params : TCallParams;
    Count  : integer;
    Oper   : TVHOper;
    Constructor Create(const aName : string; aOper : TVHOper; aOwner : TVHCBase; aSubType : TVHCType);
    Destructor  Destroy;                                                             override;
    Function    Copy(aOwner : TVHCBase) : TVHCFunction;
    Function    MakeCall(L : TList) : TVHCFunction;                                  virtual;
    Procedure   AddParams(aSubType : TVHCType);
    Function    GetInfo : pointer;                                                   override;
    Procedure   CorrectLinkMove(Process : TVHCProcess);
  End;

  TVHCFunctionSTD = class(TVHCFunction)
    Constructor Create(aOper : TVHOper; aSubType : TVHCType);
  End;

  TVHCFunctionOnes = class(TVHCFunction)
    Constructor Create(const aName : string; aOper : TVHOper; aOwner : TVHCBase; aParamType,aRetType : TVHCType);
  End;

  TVHCFunctionCMP = class(TVHCFunction)
    Constructor Create(aOper : TVHOper);
    Function    MakeCall(L : TList) : TVHCFunction;                                  override;
  End;

  TVHCFunctionMOV = class(TVHCFunction)
    Constructor Create(aOper : TVHOper);
    Function    MakeCall(L : TList) : TVHCFunction;                                  override;
    Procedure   AddActivities(L : TList);                                            override;
  End;

  TVHCFunctionINDEX = class(TVHCFunction)
    Constructor Create(aCountParams : integer);
    Function    MakeCall(L : TList) : TVHCFunction;                                  override;
  End;

  TVHCFunctionIF = class(TVHCFunction)
    Constructor Create;
    Function    MakeCall(L : TList) : TVHCFunction;                                  override;
  End;

  TVHCSignal = class(TVHCVariable)
    MType : byte;
    Constructor Create(const aName : string; aOwner : TVHCBase; aSubType : TVHCType; aMType : byte);
    Function    GetInfo : pointer;                                                   override;
  End;

  TVHCConstant = class(TVHCVariable)
    StrValue : string;
    Constructor Create(const aName : string; aOwner : TVHCBase; aSubType : TVHCType);
    Constructor CreateEnumItem(const aName : string; aOwner : TVHCType);
    Function    SetValue(const S : string) : boolean;
    Function    TextInfo : string;                                                   override;
    Procedure   MakeCompatibility(aType : TVHCType);                                 override;
    Function    GetInfo : pointer;                                                   override;
  End;

  TVHCProcess = class(TVHCBase)
    Activities : TStringList;
    Constructor Create(const aName : string; aOwner : TVHCBase);
    Function    GetInfo : pointer;                                                   override;
    Procedure   AddActivity(aName : string);
    Procedure   BuildActivities(aNeed : boolean);
  End;

  TVHCExpression = class(TVHCVariable)
    Constructor Create(const aName : string; aOwner : TVHCBase);
    Procedure   PushVar(P : TVHCVariable);
    Procedure   PushCom(Command,CountOperands : integer);
    Function    GetLastVar : TVHCVariable;
    Function    SeeLastVar : TVHCVariable;
    Function    GetInfo : pointer;                                                   override;
  End;

  //////////////////// Types ////////////////////
  TVHCType = class(TVHCBase)
  protected
    Procedure   CheckCompatibility(aType : TVHCType);
  public
    Parent   : TVHCType;
    RealType : TVHCType;
    BaseType : TVHBaseType;
    BitSize  : integer;
    ByteSize : integer;
    Constructor Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
    Function    Copy(const aName : string; aOwner : TVHCBase) : TVHCType;            virtual; abstract;
    Function    CheckCorrect : boolean;                                              virtual; abstract;
    Function    StrToValue(const S : string; V : pointer) : boolean;                 virtual; abstract;
    Function    ValueToStr(V : pointer; Var S : string) : boolean;                   virtual; abstract;
    Function    IsValid(V : pointer) : boolean;                                      virtual; abstract;
    Function    FindOperation(O : TVHOper) : TVHCFunction;
  End;

  TVHCTypeInteger = class(TVHCType)
    Min,Max,Dir,Range : integer;
    Constructor Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
    Function    Copy(const aName : string; aOwner : TVHCBase) : TVHCType;            override;
    Function    CheckCorrect : boolean;                                              override;
    Function    StrToValue(const S : string; V : pointer) : boolean;                 override;
    Function    ValueToStr(V : pointer; Var S : string) : boolean;                   override;
    Function    IsValid(V : pointer) : boolean;                                      override;
  End;

  TVHCTypeEnum = class(TVHCTypeInteger)
  private
    FEnum : TStringList;
    FIsChar : boolean;
  public
    property Enum : TStringList read FEnum;
    property IsChar : boolean read FISChar;
    Constructor Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
    Destructor  Destroy;                                                             override;
    Function    Copy(const aName : string; aOwner : TVHCBase) : TVHCType;            override;
    Function    CheckCorrect : boolean;                                              override;
    Procedure   AddValue(S : string);
    Function    StrToValue(const S : string; V : pointer) : boolean;                 override;
    Function    ValueToStr(V : pointer; Var S : string) : boolean;                   override;
  End;

  TVHCTypeArray = class(TVHCType)
  private
  public
    Indexes  : TArrayIndexes;
    Item     : TVHCType;
    IsDefine : boolean;
    Constructor Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
    Destructor  Destroy;                                                             override;
    Procedure   AddIndex(aIndex : integer; T : TVHCTypeInteger; aLow,aHigh : integer);

    Function    InitFromValue(const S : string) : TVHCType;                          virtual;
    Function    Copy(const aName : string; aOwner : TVHCBase) : TVHCType;            override;
    Function    CheckCorrect : boolean;                                              override;
    Function    StrToValue(const S : string; V : pointer) : boolean;                 override;
    Function    ValueToStr(V : pointer; Var S : string) : boolean;                   override;
    Function    IsValid(V : pointer) : boolean;                                      override;
  End;

  TVHCPhisType = class(TVHCTypeInteger)
  private
    FItems : TStringList;
  public
    Min,Max,Dir : int64;
    Constructor Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
    Destructor  Destroy;                                                             override;
    Procedure   AddScale(const aDstName,aSrcName : string; aScale : int64);
    Function    GetScale(const aScale : string) : int64;

    Function    Copy(const aName : string; aOwner : TVHCBase) : TVHCType;            override;
    Function    CheckCorrect : boolean;                                              override;
    Function    StrToValue(const S : string; V : pointer) : boolean;                 override;
    Function    ValueToStr(V : pointer; Var S : string) : boolean;                   override;
    Function    IsValid(V : pointer) : boolean;                                      override;
  End;

Const
  VHDLManager     : TVHCManager = nil;
  StandardPackage : TVHCBase = nil;

  IntegerType     : TVHCTypeInteger = nil;
  PositiveType    : TVHCTypeInteger = nil;
  BooleanType     : TVHCTypeEnum    = nil;
  CharType        : TVHCTypeEnum    = nil;
  StringType      : TVHCTypeArray   = nil;
  SeverityType    : TVHCTypeEnum    = nil;
  TimeType        : TVHCPhisType    = nil;
  VHClassSetAll   : TVHCClassSet    = [vcPackage,vcEntity,vcArch,vcSignal,vcVariable,vcProcess,vcType,vcFunction,vcConstant];
  VHClassGroup    : TVHCClassSet    = [vcPackage,vcFile,vcType];
  VHClassOperand  : TVHCClassSet    = [vcSignal,vcVariable,vcConstant,vcFunction];
  VHTypeIndexes   : TVHBaseTypeSet  = [vbInteger,vbULogic,vbEnum];
  VHTypeRange     : TVHBaseTypeSet  = [vbInteger,vbReal,vbULogic,vbEnum];

Function    VHDLEntityToText(E : TVHEntity) : TStringList;

implementation

Uses
  UVHDLCompiler, UMessageWindow, UVHDLViewer;

Function IntToOper(C : integer) : TVHOper;
Begin
  Result:=voNOT;
  Case C of
    cmvhADD   : Result:=voADD;
    cmvhSUB   : Result:=voSUB;
    cmvhMUL   : Result:=voMUL;
    cmvhDIV   : Result:=voDIV;
    cmvhMOD   : Result:=voMOD;
    cmvhNot   : Result:=voNOT;
    cmvhABS   : Result:=voABS;
//    cmvhSCALE : Result:=voSCALE;
    cmvhNEG   : Result:=voNEG;
    cmvhAND   : Result:=voAND;
    cmvhOR    : Result:=voOR;
    cmvhXOR   : Result:=voXOR;
    cmvhNAND  : Result:=voNAND;
    cmvhNOR   : Result:=voNOT;
    cmvhXNOR  : Result:=voXNOR;
    cmvhSLL   : Result:=voSLL;
    cmvhSRL   : Result:=voSRL;
    cmvhSLA   : Result:=voSLA;
    cmvhSRA   : Result:=voSRA;
    cmvhROL   : Result:=voROL;
    cmvhROR   : Result:=voROR;
    cmvhCE    : Result:=voCE;
    cmvhCNE   : Result:=voCNE;
    cmvhCG    : Result:=voCG;
    cmvhCGE   : Result:=voCGE;
    cmvhCL    : Result:=voCL;
    cmvhCLE   : Result:=voCLE;
    cmvhIndex : Result:=voArrayItem;
    cmvhMOV   : Result:=voMOV;
    cmvhMOVAfter: Result:=voMOVAfter;
    cmvhIF    : Result:=voIF;
    cmvhAssert: Result:=voAssert;
    else Abort;
  End;
End;

Function OperToStr(O : TVHOper) : string;
Begin
  Case O of
    voGroup : Result:='Group';
    voADD   : Result:='ADD';
    voSUB   : Result:='SUB';
    voMUL   : Result:='MUL';
    voDIV   : Result:='DIV';
    voMOD   : Result:='MOD';
    voNot   : Result:='NOT';
    voABS   : Result:='ABS';
    voSCALE : Result:='SCALE';
    voNEG   : Result:='NEG';
    voAND   : Result:='AND';
    voOR    : Result:='OR';
    voXOR   : Result:='XOR';
    voNAND  : Result:='NAND';
    voNOR   : Result:='NOT';
    voXNOR  : Result:='XNOR';
    voSLL   : Result:='SLL';
    voSRL   : Result:='SRL';
    voSLA   : Result:='SLA';
    voSRA   : Result:='SRA';
    voROL   : Result:='ROL';
    voROR   : Result:='ROR';
    voCE    : Result:='CE';
    voCNE   : Result:='CNE';
    voCG    : Result:='CG';
    voCGE   : Result:='CGE';
    voCL    : Result:='CL';
    voCLE   : Result:='CLE';
    voIndex : Result:='ArrayItem';
    voMOV   : Result:='MOV';
    voMOVAfter: Result:='MOVAfter';
    voIF    : Result:='IF';
    voAssert: Result:='Assert';
    voArrayItem : Result:='Array item';
    voWait      : Result:='WAIT';
    else Result:='Error operation type';
  End;
End;

//////////////////// TVHCBase ////////////////////
Function    TVHCBase.IsEqual(C : TVHCBase) : boolean;
Begin
  Result:=False;
End;

Function    TVHCBase.FindByName(const aName : string; CTypes : TVHCClassSet; Local : boolean) : pointer;
Var I : integer;
Begin
  Result:=nil;
  if FLock then Exit;
  FLock:=True;
  try
    For I:=Items.Count-1 downto 0 do
      Begin
        Result:=Items.List[I];
        if TVHCBase(Result).CType in CTypes then
          if Length(aName)=0 then Exit
        else
          if CompareText(TVHCBase(Result).Name,aName)=0 then Exit;
        if TVHCBase(Result).CType in VHClassGroup then
          Result:=TVHCBase(Result).FindByName(aName,CTypes,Local)
        else Result:=nil;
        if Result<>nil then Exit;
      End;
    Result:=nil;
    if Local then Exit;
    if FOwner<>nil then
      Result:=FOwner.FindByName(aName,CTypes,Local);
  finally
    FLock:=False;
  End;
End;

Function    TVHCBase.FindItemByName(const aName : string; CType : TVHCClass; Local,Hides : boolean) : pointer;
Var
  I : integer;
  L : TList;
Begin
  Result:=nil;
  if FLock then Exit;
  FLock:=True;
  try
    if Hides then L:=FHideItems else L:=FItems;
    For I:=L.Count-1 downto 0 do
      Begin
        Result:=L.List[I];
        if TVHCBase(Result).CType=CType then
          if Length(aName)=0 then Exit
        else
          if CompareText(TVHCBase(Result).Name,aName)=0 then Exit;
        if TVHCBase(Result).CType in VHClassGroup then
          Result:=TVHCBase(Result).FindItemByName(aName,CType,Local,Hides)
        else Result:=nil;
        if Result<>nil then Exit;
      End;
    Result:=nil;
    if Local then Exit;
    if FOwner<>nil then
      Result:=FOwner.FindItemByName(aName,CType,Local,Hides);
  finally
    FLock:=False;
  End;
End;

Function    TVHCBase.FindItemsByType(CType : TVHCClass) : TList;
Var
  I : integer;
  P : TVHCBase;
Begin
  Result:=TList.Create;
  try
    For I:=0 to FItems.Count-1 do
      Begin
        P:=FItems.List[I];
        if P.CType=CType then Result.Add(P);
      End;
    For I:=0 to FHideItems.Count-1 do
      Begin
        P:=FHideItems.List[I];
        if P.CType=CType then Result.Add(P);
      End;
  except
    Result.Free; raise;
  End;
End;

Function    TVHCBase.FindItemsByTypes(CTypes : TVHCClassSet) : TList;
Var
  I : integer;
  P : TVHCBase;
Begin
  Result:=TList.Create;
  try
    For I:=0 to FItems.Count-1 do
      Begin
        P:=FItems.List[I];
        if P.CType in CTypes then Result.Add(P);
      End;
    For I:=0 to FHideItems.Count-1 do
      Begin
        P:=FHideItems.List[I];
        if P.CType in CTypes then Result.Add(P);
      End;
  except
    Result.Free; raise;
  End;
End;

procedure   TVHCBase.CheckItemsByType(CType : TVHCClass; CheckProc : TNotifyEvent);
Var
  I : integer;
  P : TVHCBase;
Begin
  For I:=0 to FItems.Count-1 do
    Begin
      P:=FItems.List[I];
      if P.CType=CType then CheckProc(P);
    End;
  For I:=0 to FHideItems.Count-1 do
    Begin
      P:=FHideItems.List[I];
      if P.CType=CType then CheckProc(P);
    End;
end;

procedure   TVHCBase.CheckItemsByTypes(CTypes : TVHCClassSet; CheckProc : TNotifyEvent);
Var
  I : integer;
  P : TVHCBase;
Begin
  For I:=0 to FItems.Count-1 do
    Begin
      P:=FItems.List[I];
      if P.CType in CTypes then CheckProc(P);
    End;
  For I:=0 to FHideItems.Count-1 do
    Begin
      P:=FHideItems.List[I];
      if P.CType in CTypes then CheckProc(P);
    End;
end;

Function    TVHCBase.FindTypeByValue(const aValue : string; VType : TVHBaseTypeSet; Local : boolean) : TVHCType;
Var I : integer;
Begin
  Result:=nil;
  if FLock then Exit;
  FLock:=True;
  try
    For I:=Items.Count-1 downto 0 do
      Begin
        Result:=Items.List[I];
        if Result.CType=vcType then
          if Result.BaseType in VType then
            if Result.Name<>'' then
              if Result.StrToValue(aValue,nil) then Exit;
        Result:=Result.FindTypeByValue(aValue,VType,Local);
        if Result<>nil then Exit;
      End;
    Result:=nil;
    if Local then Exit;
    if FOwner<>nil then
      Result:=FOwner.FindTypeByValue(aValue,VType,Local);
  finally
    FLock:=False;
  End;
End;

Constructor TVHCBase.Create;
Begin
  Inherited Create;
  if Assigned(VHDLAnalyzer) then FPos:=VHDLAnalyzer.Position;
  if Assigned(VHDLManager) then VHDLManager.Heap.Add(Self);
  FName:=aName;
  FCType:=aCType;
  FOwner:=aOwner;
  FItems:=TList.Create;
  FHideItems:=TList.Create;
  if FOwner<>nil then
    if aVisible then 
      FOwner.FItems.Add(Self)
    else
      FOwner.FHideItems.Add(Self);
End;

Destructor  TVHCBase.Destroy;
Begin
  FItems.Free;
  FHideItems.Free;
  Inherited;
End;

Procedure   TVHCBase.IncludeItem(P : TVHCBase);
Begin
  FItems.Add(P);
End;

Procedure   TVHCBase.AddItem(P : pointer);
Begin
  FHideItems.Add(P);
End;

Procedure   TVHCBase.AddItem(Index : integer; P : pointer);
Begin
  FHideItems.Insert(Index,P);
End;

Function    TVHCBase.CheckAfter : boolean;
Var I : integer;
Begin
  Result:=True;
  For I:=0 to FItems.Count-1 do
    Begin
      Result:=Result and TVHCBase(FItems.List[I]).CheckAfter;
      if Not Result then Exit;
    End;
  For I:=0 to FHideItems.Count-1 do
    Begin
      Result:=Result and TVHCBase(FHideItems.List[I]).CheckAfter;
      if Not Result then Exit;
    End;
End;

{Procedure   TVHCBase.Save(S : TNStream);
Begin
  S.WritePoint(FPos);
  S.WriteString(FName);
  S.WriteInteger(Inteegr(FCType));
    FOwner     : TVHCBase;
    FItems     : TNList;
    FHideItems : TList;
End;}

Procedure   TVHCBase.Error(Code : integer; const Param : string);
Var
  F : TVHCFile;
  S : string;
Begin
  F:=FindItemByName('',vcFile,False,False);
  if Assigned(F) then S:=F.FileName else S:='';
  if (FPos.X=0) and (FPos.Y=0) then
    if Assigned(VHDLAnalyzer) then FPos:=VHDLAnalyzer.Position;
  VHDLAnalyzer.Error(Code,FPos.Y,FPos.X,PChar(S),PChar(Param),-1);
End;

Function    TVHCBase.GetInfo : pointer;
Begin
  Result:=nil;
  Abort;
End;

Function    TVHCBase.TextInfo : string;
Begin
  Case CType of
    vcManager         : Result:='Manager';
    vcLibrary         : Result:='Library';
    vcPackage         : Result:='Package';
    vcFile            : Result:='File';
    vcEntity          : Result:='Entity';
    vcArch            : Result:='Arch';
    vcComponent       : Result:='Component';
    vcComponentMap    : Result:='ComponentMap';
    vcSignal          : Result:='Signal';
    vcVariable        : Result:='Variable';
    vcConstant        : Result:='Constant';
    vcProcess         : Result:='Process';
    vcType            : Result:='Type';
    vcFunction        : Result:='Function';
    vcExpression      : Result:='Expression';
    else Result:='?';
  End;
  Result:=Result+':'+Name;
End;

//////////////////// TVHCManager ////////////////////
Constructor TVHCManager.Create(FileName : string);
Begin
  Inherited Create(vcManager,FileName,nil,True);
  Heap:=TNList.Create;
  VHDLManager:=Self;
  TVHDLAnalyzer.Create;
  try
    try
      AddItem(TVHCLibrary.CreateStandard);
      AddItem(TVHCLibrary.CreateIEEE);
      AddItem(TVHCLibrary.CreateLPM);
      Work:=TVHCLibrary.Create('WORK',FileName,True);
      AddItem(Work);
    except
      on E : Exception do VHDLAnalyzer.ErrorOnException(E);
    End;
  finally
    VHDLAnalyzer.Free;
  End;
End;

Destructor  TVHCManager.Destroy;
Begin
  VHDLManager:=nil;
  Heap.Free;
  Inherited;
End;

//////////////////// TVHCLibrary ////////////////////
Constructor TVHCLibrary.Create(aName,aFileName : string; NeedCompile : boolean);
Begin
  Inherited Create(vcLibrary,aName,nil,True);
  FileName:=aFileName;
  if StandardPackage<>nil then IncludeItem(StandardPackage);
  if NeedCompile then Compile;
End;

Procedure TVHCLibrary.Compile;
Var
  I  : integer;
  S  : string;
  SL : TStringList;
  Procedure aCompile(const FileName : string);
  Var F : TVHCFile;
  Begin
    F:=TVHCFile.Create(FileName,Self);
    VHDLAnalyzer.Compile(F);
  End;
Begin
  S:=ExtractFileExt(FileName);
  if (CompareText(S,'.VHD')=0) or (CompareText(S,'.VHDL')=0) then aCompile(FileName)
    else
      Begin
        SL:=TStringList.Create;
        try
          SL.LoadFromFile(FileName);
          For I:=0 to SL.Count-1 do aCompile(SL[I]);
        finally
          SL.Free;
        End;
      End;
End;

Constructor TVHCLibrary.CreateStandard;
  Procedure aCreateStd;
  Var
    P    : TVHCBase;
    R,RR : TVHCTypeInteger;
    T    : TVHCTypeEnum;
    I    : integer;
  Begin
    P:=TVHCBase.Create(vcPackage,'STANDARD',Self,True);
    StandardPackage:=P;
    T:=TVHCTypeEnum.Create('BOOLEAN',P,nil);
      T.AddValue('FALSE'); T.AddValue('TRUE');
      if Not T.CheckCorrect then Exit;
      BooleanType:=T;
    T:=TVHCTypeEnum.Create('BIT',P,nil);
      T.Enum.Add('0'); T.Enum.Add('1');
      if Not T.CheckCorrect then Exit;
    T:=TVHCTypeEnum.Create('SEVERITY_LEVEL',P,nil);
      T.AddValue('NOTE');  T.AddValue('WARNING');
      T.AddValue('ERROR'); T.AddValue('FAILURE');
      if Not T.CheckCorrect then Exit;
    R:=TVHCTypeInteger.Create('INTEGER',P,nil);
      R.Min:=-2147483647;
      R.Max:=2147483647;
      R.Dir:=1;
      if Not R.CheckCorrect then Exit;
      // Logics
      TVHCFunctionSTD.Create(voNOT  ,R);
      TVHCFunctionSTD.Create(voAND  ,R);
      TVHCFunctionSTD.Create(voOR   ,R);
      TVHCFunctionSTD.Create(voXOR  ,R);
      TVHCFunctionSTD.Create(voNAND ,R);
      TVHCFunctionSTD.Create(voNOR  ,R);
      TVHCFunctionSTD.Create(voXNOR ,R);
      // Arithmetics
      TVHCFunctionSTD.Create(voNEG  ,R);
      TVHCFunctionSTD.Create(voADD  ,R);
      TVHCFunctionSTD.Create(voSUB  ,R);
      TVHCFunctionSTD.Create(voMUL  ,R);
      TVHCFunctionSTD.Create(voDIV  ,R);
      TVHCFunctionSTD.Create(voMOD  ,R);
      TVHCFunctionSTD.Create(voSLL  ,R);
      TVHCFunctionSTD.Create(voSRL  ,R);
      TVHCFunctionSTD.Create(voSLA  ,R);
      TVHCFunctionSTD.Create(voSRA  ,R);
      TVHCFunctionSTD.Create(voROL  ,R);
      TVHCFunctionSTD.Create(voROR  ,R);
      TVHCFunctionSTD.Create(voABS  ,R);
      TVHCFunctionSTD.Create(voScale,R);
      IntegerType:=R;
    RR:=Pointer(R.Copy('NATURAL',P));
      RR.Min:=0;
      if Not RR.CheckCorrect then Exit;
    RR:=Pointer(R.Copy('POSITIVE',P));
      RR.Min:=1;
      if Not RR.CheckCorrect then Exit;
    PositiveType:=RR;
    CharType:=TVHCTypeEnum.Create('CHARACTER',P,nil);
      For I:=0 to 255 do
        CharType.Enum.Add(''''+Char(I)+'''');
      if Not CharType.CheckCorrect then Exit;
    StringType:=TVHCTypeArray.Create('STRING',P,nil);
      StringType.AddIndex(-1,RR,-1,0);
      StringType.Item:=CharType;
      if Not StringType.CheckCorrect then Exit;
    SeverityType:=TVHCTypeEnum.Create('SEVERITY_LEVEL',P,nil);
      SeverityType.Enum.Add('NOTE');
      SeverityType.Enum.Add('WARNING');
      SeverityType.Enum.Add('ERROR');
      SeverityType.Enum.Add('FAILURE');
      if Not SeverityType.CheckCorrect then Exit;
    TimeType:=TVHCPhisType.Create('TIME',P,nil);
      TimeType.AddScale('fs' ,''   ,1);
      TimeType.AddScale('ps' ,'fs' ,1000);
      TimeType.AddScale('ns' ,'ps' ,1000);
      TimeType.AddScale('us' ,'ns' ,1000);
      TimeType.AddScale('ms' ,'us' ,1000);
      TimeType.AddScale('sec','ms' ,1000);
      TimeType.AddScale('min','sec',60);
      TimeType.AddScale('hr' ,'min',60);
  End;
Begin
  Create('Standard','',False);
  aCreateStd;
End;

Constructor TVHCLibrary.CreateIEEE;
  Procedure aCreateIEEE;
  Var
    P : TVHCBase;
    T : TVHCTypeEnum;
    A : TVHCTypeArray;
    R : TVHCTypeInteger;
    Function aEnumToText(const S : string) : string;
    Var I : integer;
    Begin
      Result:='';
      For I:= 1 to Length(S) do
        Begin
          if Result<>'' then Result:=Result+#13#10;
          Result:=Result+''''+S[I]+'''';
        End;
    End;
  Begin
    P:=TVHCBase.Create(vcPackage,'std_logic_1164',Self,True);
    T:=TVHCTypeEnum.Create('std_ulogic',P,nil);
      T.Enum.Text:=aEnumToText('UX01ZWLH-');
      if Not T.CheckCorrect then Exit;
      TVHCFunctionSTD.Create(voNOT,T);
      TVHCFunctionSTD.Create(voAND,T);
      TVHCFunctionSTD.Create(voOR ,T);
      TVHCFunctionSTD.Create(voXOR,T);
    TVHCFunctionOnes.Create('falling_edge',voFallingEdge,P,T,BooleanType);
    TVHCFunctionOnes.Create('rising_edge' ,voRisingEdge ,P,T,BooleanType);
    R:=Pointer(P.FindByName('NATURAL',[vcType],False));
    if R=nil then Exit;
    A:=TVHCTypeArray.Create('std_ulogic_vector',P,nil);
      A.AddIndex(-1,R,-1,0);
      A.Item:=T;
      if Not A.CheckCorrect then Exit;
    T:=Pointer(T.Copy('std_logic',P));
    A:=TVHCTypeArray.Create('std_logic_vector',P,nil);
      A.AddIndex(-1,R,-1,0);
      A.Item:=T;
      if Not A.CheckCorrect then Exit;
      TVHCFunctionSTD.Create(voNOT,A);
      TVHCFunctionSTD.Create(voAND,A);
      TVHCFunctionSTD.Create(voOR ,A);
      TVHCFunctionSTD.Create(voXOR,A);
  End;
Begin
  Create('IEEE','',False);
  aCreateIEEE;
End;

Constructor TVHCLibrary.CreateLPM;
  Procedure aCreateLPM;
  Var
    P : TVHCBase;
    C : TVHCComponent;
  Begin
    P:=TVHCBase.Create(vcPackage,'lpm_components',Self,True);
    C:=TVHCComponent.Create(vcComponent,'LPM_ROM',P,True);
      C.AddItem(TVHCVariable.Create('LPM_TYPE',C,StringType));
      C.AddItem(TVHCVariable.Create('LPM_ADDRESS_CONTROL',C,StringType));
      C.AddItem(TVHCVariable.Create('LPM_OUTDATA',C,StringType));
      C.AddItem(TVHCVariable.Create('LPM_WIDTH',C,PositiveType));
      C.AddItem(TVHCVariable.Create('LPM_WIDTHAD',C,PositiveType));
      C.AddItem(TVHCVariable.Create('LPM_FILE',C,StringType));

      C.AddItem(TVHCSignal.Create('ADDRESS',C,nil,1));
      C.AddItem(TVHCSignal.Create('Q',C,nil,2));
  End;
Begin
  Create('LPM','',False);
  aCreateLPM;
End;

Function    TVHCLibrary.GetEntity(const aCorpusName : string) : TVHEntity;
Var P : TVHCEntity;
Begin
  P:=FindItemByName(aCorpusName,vcEntity,False,False);
  if P=nil then Result:=nil
    else Result:=P.GetInfo;
End;

//////////////////// TVHFile ////////////////////
Constructor TVHCFile.Create;
Begin
  Inherited Create(vcFile,ChangeFileExt(ExtractFileName(aFileName),''),aOwner,True);
  FFileName:=aFileName;
  FConstants:=TStringList.Create; FConstants.Sorted:=True;
End;

Destructor  TVHCFile.Destroy;
Begin
  FConstants.Clear; FConstants.Free;
  Inherited;
End;

Function    TVHCFile.FindConstants(const S : string) : TVHCConstant;
Var I : integer;
Begin
  I:=FConstants.IndexOf(S);
  if I>=0 then Result:=Pointer(FConstants.Objects[I]) else Result:=nil;
End;

//////////////////// TVHEntity ////////////////////
Function    TVHCEntity.GetInfo : pointer;
Var
  I : integer;
  L : TList;
  E : TVHEntity;
  A : TVHCArch;
Begin
  if Assigned(FInfo) then Begin Result:=FInfo; Exit; End;
  E:=TVHEntity.Create; FInfo:=E; Result:=E;
  try
    E.Name:=Name;
    // Signals
    L:=FindItemsByType(vcSignal);
    try
      For I:=0 to L.Count-1 do TVHEntity(Result).Signals.Add(TVHCBase(L.List[I]).GetInfo);
    finally
      L.Free;
    End;
    // Architecture
    A:=FindItemByName('',vcArch,True,True);
    if A<>nil then TVHEntity(Result).Arch:=A.GetInfo;
  except
    TObject(Result).Free; raise;
  End;
End;

Function    TVHCEntity.IsEqual(C : TVHCBase) : boolean;
Var
  I : integer;
//  P : TVHCBase;
Begin
  Result:=False;
  if CType<>C.CType then Exit;
  if CompareText(Name,C.Name)<>0 then Exit;
  For I:=0 to  Items.Count-1 do
    Begin
//      P:=Items.List[I];
    End;
  Result:=True;
End;

//////////////////// TVHCArch ////////////////////
Constructor TVHCArch.Create(const aName : string; aOwner : TVHCBase);
Begin
  Inherited Create(vcArch,aName,aOwner,False);
End;

Function    TVHCArch.GetInfo : pointer;
Var
  I,II : integer;
  L,LL : TList;
  P : TVHCProcess;
  A : TVHArch;
Begin
  if Assigned(FInfo) then Begin Result:=FInfo; Exit; End;
  A:=TVHArch.Create; FInfo:=A; Result:=A;
  try
    A.Name:=Name;

    L:=FindItemsByType(vcSignal);
    try
      For I:=0 to L.Count-1 do
        A.Signals.Add(TVHCBase(L.List[I]).GetInfo);
    finally L.Free; End;

    L:=FindItemsByType(vcComponent);
    try
      For I:=0 to L.Count-1 do
        Begin
          LL:=TVHCBase(L.List[I]).FindItemsByType(vcComponentMap);
          try
            For II:=0 to LL.Count-1 do
              A.Components.Add(TVHCComponentMap(LL.List[II]).GetInfo);
          finally LL.Free; End;
        End;
    finally L.Free; End;

    L:=FindItemsByType(vcProcess);
    try
      For I:=0 to L.Count-1 do
        Begin
          P:=L.List[I];
          A.Processes.Add(P.GetInfo);
        End;
    finally L.Free; End;
  except
    A.Free; raise;
  End;
End;

//////////////////// TVHCComponent ////////////////////
Function    TVHCComponent.CheckAfter : boolean;
Begin
  Result:=Inherited CheckAfter;
{  Entity:=VHDLManager.Work.GetEntity(Name);
  if Entity=nil then Error(ertsUndeclaredIdentifier,Name);}
End;

//////////////////// TVHCComponentLink ////////////////////
Constructor TVHCComponentMap.Create(const aName : string; aOwner : TVHCBase);
Begin
  Inherited Create(vcComponentMap,aName,aOwner,True);
End;

Function    TVHCComponentMap.GetInfo : pointer;
Var
  R : TVHComponent;
  I : integer;
  L : TList;
Begin
  R:=TVHComponent.Create; Result:=R;
  R.Entity:=Owner.GetInfo;
  L:=FindItemsByType(vcProcess);
  try
    For I:=0 to L.Count-1 do
      R.Processes.Add(TVHCBase(L.List[I]).GetInfo);
  finally L.Free; End;
End;
//////////////////// TVHCVariable ////////////////////
Constructor TVHCVariable.Create(const aName : string; aOwner : TVHCBase; aSubType : TVHCType);
Var F : boolean;
Begin
  if aOwner=nil then F:=True else F:=aOwner.CType<>vcExpression;
  Inherited Create(vcVariable,aName,aOwner,F);
  SubType:=aSubType;
End;

Function    TVHCVariable.FindOperation(O : TVHOper) : TVHCFunction;
Begin
  Result:=SubType.FindOperation(O);
End;

Procedure   TVHCVariable.MakeCompatibility(aType : TVHCType);
Begin
  aType.CheckCompatibility(SubType);
End;

Function    TVHCVariable.GetInfo : pointer;
Var P : TVHVariable;
Begin
  if FInfo<>nil then Begin Result:=FInfo; Exit; End;
  P:=TVHVariable.Create; Result:=P; FInfo:=P;
  if Assigned(Owner) then P.Owner:=Owner.GetInfo;
  P.Name:=Name;
  P.VarType:=SubType;
  if Assigned(SubType) then P.BitSize:=SubType.BitSize;
End;

Procedure   TVHCVariable.AddActivities(L : TList);
Var I : integer;
Begin
  if CType=vcSignal then
    if L.IndexOf(Self)<0 then L.Add(Self);
  For I:=0 to FItems.Count-1 do
    TVHCVariable(Items.List[I]).AddActivities(L);
  if Not (Self is TVHCFunctionSTD) then
    For I:=0 to FHideItems.Count-1 do
      TVHCVariable(FHideItems.List[I]).AddActivities(L);
End;

Function    TVHCVariable.TextInfo : string;
begin
  Result:=Inherited TextInfo+' . ';
  if Assigned(SubType) then
    if Assigned(SubType.Parent) then Result:=Result+SubType.Parent.Name
      else Result:=Result+SubType.Name;
end;

//////////////////// TVHCFunction ////////////////////
Constructor TVHCFunction.Create(const aName : string; aOper : TVHOper; aOwner : TVHCBase; aSubType : TVHCType);
Begin
  Inherited Create(aName,aOwner,aSubType);
  FCType:=vcFunction;
  Oper:=aOper;
End;

Destructor  TVHCFunction.Destroy;
Begin
  Params:=nil;
  Inherited;
End;

Function    TVHCFunction.MakeCall(L : TList) : TVHCFunction;
Var
  I,J,K : integer;
  V     : TVHCVariable;
Begin
  if Assigned(Owner) then
    Begin
      Result:=TVHCFunction.Create(Name,Oper,Self,SubType);
      K:=0;
    End
  else
    Begin Result:=Self; K:=1; End;
  try
    J:=L.Count-1;
    if J+K<Count then Error(ertsInvalidArgumentCount,'');
    For I:=0 to Count-1 do
      Begin
        V:=L.List[J];
        V.MakeCompatibility(Params[I].SubType);
        L.Delete(J); Result.AddItem(V);
        Dec(J);
      End;
    if Oper in [voFallingEdge,voRisingEdge] then L.Delete(J); 
  except
    Result.Free; raise;
  End;
End;

Procedure   TVHCFunction.AddParams(aSubType : TVHCType);
Begin
  Count:=High(Params)+2;
  SetLength(Params,Count);
  Params[Count-1].SubType:=aSubType;
End;

Function    TVHCFunction.GetInfo : pointer;
Var
  P : TVHCommand;
  I : integer;
Begin
  if FInfo<>nil then Begin Result:=FInfo; Exit; End;
  P:=TVHCommand.Create(Oper); Result:=P; FInfo:=P;
  P.Code:=Oper;
  For I:=0 to FHideItems.Count-1 do
    P.Operands.Add(TVHCBase(FHideItems.List[I]).GetInfo);
End;

Function    TVHCFunction.Copy(aOwner : TVHCBase) : TVHCFunction;
Var I : integer;
Begin
  Result:=TVHCFunction.Create(Name,Oper,aOwner,SubType);
  SetLength(Result.Params,High(Params)+1);
  For I:=0 to High(Params) do Result.Params[I]:=Params[I];
End;

Procedure   TVHCFunction.CorrectLinkMove(Process : TVHCProcess);
Var
  PS : TVHCVariable;
  PD : TVHCSignal;
  P  : TVHCProcess;
  E  : TVHCExpression;
  F  : TVHCFunction;
Begin
  Process.BuildActivities(False);
  PS:=FHideItems.List[0]; PD:=FHideItems.List[1];
  if PD.MType=1 then // in
    Exit;
  // допустима только операция "элемент массива"
  if PS is TVHCFunction then
    if TVHCFunction(PS).Oper<>voArrayItem then
      Error(ertsIncorrectType,'');
  if PD.MType=2 then // out
    FHideItems.Exchange(0,1)
    else
  if PD.MType=3 then
    Begin
      P:=TVHCProcess.Create('',Process.Owner);
      E:=TVHCExpression.Create('',P);
      E.PushVar(PS); E.PushVar(PD);
      F:=TVHCFunctionMOV.Create(voMOV);
      F.MakeCall(E.FHideItems);
      E.PushVar(F);
      P.BuildActivities(False);
    End;
End;

//////////////////// TVHCFunctionSTD ////////////////////
Constructor TVHCFunctionSTD.Create(aOper : TVHOper; aSubType : TVHCType);
Begin
  Inherited Create(OperToStr(aOper),aOper,nil,aSubType);
  aSubType.AddItem(Self);
  AddParams(aSubType);
  if Not (aOper in [voNOT,voNEG,voABS]) then AddParams(aSubType);
End;

//////////////////// TVHCFunctionSTD ////////////////////
Constructor TVHCFunctionOnes.Create(const aName : string; aOper : TVHOper; aOwner : TVHCBase; aParamType,aRetType : TVHCType);
Begin
  Inherited Create(aName,aOper,aOwner,aRetType);
  AddParams(aParamType);
End;

//////////////////// TVHCFunctionCMP ////////////////////
Constructor TVHCFunctionCMP.Create(aOper : TVHOper);
Begin
  Inherited Create(OperToStr(aOper),aOper,nil,BooleanType);
End;

Function    TVHCFunctionCMP.MakeCall(L : TList) : TVHCFunction;
Var
  I : integer;
  VS,VD : TVHCVariable;
Begin
  Result:=Self;
  I:=L.Count-1;
  VS:=L.List[I]; L.Delete(I); Result.AddItem(VS); Dec(I);
  VD:=L.List[I]; L.Delete(I); Result.AddItem(VD);
  VS.MakeCompatibility(VD.SubType);
End;

//////////////////// TVHCFunctionMOV ////////////////////
Constructor TVHCFunctionMOV.Create(aOper : TVHOper);
Begin
  Inherited Create('MOV',aOper,nil,nil);
End;

Function    TVHCFunctionMOV.MakeCall(L : TList) : TVHCFunction;
Var
  I : integer;
  VT,VS,VD : TVHCVariable;
Begin
  Result:=Self;
  I:=L.Count-1;
  if Oper=voMOVAfter then
    Begin
      VT:=L.List[I]; L.Delete(I); Result.AddItem(VT); Dec(I);
      VT.MakeCompatibility(TimeType);
    End;
  VS:=L.List[I]; L.Delete(I); Result.AddItem(VS); Dec(I);
  VD:=L.List[I]; L.Delete(I); Result.AddItem(VD);
  SubType:=VD.SubType;
  VS.MakeCompatibility(VD.SubType);
End;

Procedure   TVHCFunctionMOV.AddActivities(L : TList);
Var I : integer;
Begin
  For I:=0 to FHideItems.Count-2 do
    TVHCVariable(FHideItems.List[I]).AddActivities(L);
End;

//////////////////// TVHCFunctionINDEX ////////////////////
Constructor TVHCFunctionINDEX.Create(aCountParams : integer);
Begin
  Inherited Create('Index',voArrayItem,nil,nil);
  Count:=aCountParams;
End;

Function    TVHCFunctionINDEX.MakeCall(L : TList) : TVHCFunction;
Var
  I,J   : integer;
  VA,VI : TVHCVariable;
  TA    : TVHCTypeArray;
Begin
  Result:=Self;
  J:=L.Count-1-Count;
  VA:=L.List[J]; Inc(J);
  AddItem(VA);
  TA:=Pointer(VA.SubType);
  if TA.BaseType<>vbArray then eAnalyseParams(ertsIncorrectType,[TA.RealType.Name]);
  For I:=0 to Count-1 do
    Begin
      VI:=L.List[J]; Inc(J);
      AddItem(VI);
      VI.MakeCompatibility(TA.Indexes[I].SubType);
    End;
  SubType:=TA.Item;
  J:=L.Count-1;
  For I:=0 to Count do
    Begin L.Delete(J); Dec(J); End;
End;

//////////////////// TVHCFunctionIF ////////////////////
Constructor TVHCFunctionIF.Create;
Begin
  Inherited Create('IF',voIF,nil,BooleanType);
End;

Function    TVHCFunctionIF.MakeCall(L : TList) : TVHCFunction;
Var I : integer;
Begin
  I:=L.Count-1;
  AddItem(L.List[I]); L.Delete(I); 
  Result:=Self;
End;

//////////////////// TVHCSignal ////////////////////
Constructor TVHCSignal.Create(const aName : string; aOwner : TVHCBase; aSubType : TVHCType; aMType : byte);
Begin
  Inherited Create(aName,aOwner,aSubType);
  MType:=aMType;
  FCType:=vcSignal;
End;

Function    TVHCSignal.GetInfo : pointer;
Var P : TVHSignal;
Begin
  if Assigned(FInfo) then Begin Result:=FInfo; Exit; End;
  P:=TVHSignal.Create; Result:=P; FInfo:=P;
  P.Name:=Name;
  P.BitSize:=SubType.BitSize;
  P.DirType:=MType;
  P.Owner:=Owner.GetInfo;
  P.VarType:=SubType;
End;

//////////////////// TVHCConst ////////////////////
Constructor TVHCConstant.Create(const aName : string; aOwner : TVHCBase; aSubType : TVHCType);
Begin
  Inherited Create(aName,aOwner,aSubType);
  FCType:=vcConstant;
End;

Constructor TVHCConstant.CreateEnumItem(const aName : string; aOwner : TVHCType);
Begin
  Create(aName,aOwner,aOwner);
  StrValue:=aName;
End;

Function    TVHCConstant.SetValue(const S : string) : boolean;
Begin
  StrValue:=S;
  if SubType.BaseType=vbArray then
    Begin
      SubType:=TVHCTypeArray(SubType).InitFromValue(S);
      Result:=SubType<>nil;
      if Not Result then Exit;
    End;
  Result:=SubType.StrToValue(S,nil);
End;

Function    TVHCConstant.TextInfo : string;
Begin
  Result:=Inherited TextInfo+':'+StrValue;
End;

Procedure    TVHCConstant.MakeCompatibility(aType : TVHCType);
Var
  ST : TVHCType;
  F  : boolean;
Begin
  try aType.CheckCompatibility(SubType); Exit;
  except End;
  ST:=SubType;
  SubType:=aType;
  F:=aType.StrToValue(StrValue,nil);
  if Not F then Begin SubType:=ST; SubType.StrToValue(StrValue,nil); End;
  aType.CheckCompatibility(SubType);
End;

Function    TVHCConstant.GetInfo : pointer;
Var P : TVHConstant;
Begin
  if Assigned(FInfo) then Begin Result:=FInfo; Exit; End;
  P:=TVHConstant.Create; Result:=P; FInfo:=P;
  P.Name:=Name;
  P.VarType:=SubType;
  if Assigned(Owner) then P.Owner:=Owner.GetInfo;
  if Assigned(SubType) then P.BitSize:=SubType.BitSize;
  P.Init;
  SubType.StrToValue(StrValue,P.Value);
End;

//////////////////// TVHCProcess ////////////////////
Constructor TVHCProcess.Create(const aName : string; aOwner : TVHCBase);
Begin
  Inherited Create(vcProcess,aName,aOwner,True);
End;

Function    TVHCProcess.GetInfo : pointer;
Var
  I : integer;
  L : TList;
  P : TVHProcess;
  V : TVHCVariable;
Begin
  if Assigned(FInfo) then Begin Result:=FInfo; Exit; End;
  P:=TVHProcess.Create; FInfo:=P; Result:=P;
  try
    P.Name:=Name;

    L:=FindItemsByType(vcVariable);
    try
      For I:=0 to L.Count-1 do
        P.Variables.Add(TVHCBase(L.List[I]).GetInfo);
    finally L.Free; End;
    L:=FindItemsByType(vcExpression);
    try
      For I:=0 to L.Count-1 do
        P.Commands.Add(TVHCBase(L.List[I]).GetInfo);
    finally L.Free; End;
    if Activities<>nil then
      Begin
        For I:=0 to Activities.Count-1 do
          Begin
            V:=FindByName(Activities[I],VHClassOperand,False);
            P.Activities.Add(V.GetInfo);
          End;
      End;
  except
    P.Free; raise;
  End;
End;

Procedure   TVHCProcess.AddActivity(aName : string);
Begin
  if Activities=nil then Activities:=TStringList.Create;
  if aName<>'' then Activities.Add(aName);
End;

Procedure   TVHCProcess.BuildActivities(aNeed : boolean);
Var
  L,LL : TList;
  I,II : integer;
Begin
  if Assigned(Activities) then
    if aNeed then Activities.Clear
      else Exit;
  L:=FindItemsByType(vcExpression); LL:=nil;
  try
    LL:=TList.Create;
    For I:=0 to L.Count-1 do
      Begin
        TVHCVariable(L.List[I]).AddActivities(LL);
        For II:=0 to LL.Count-1 do
          AddActivity(TVHCVariable(LL.List[II]).Name);
        LL.Clear;
      End;
  finally
    L.Free; LL.Free;
  End;
End;

//////////////////// TVHCExpression ////////////////////
Constructor TVHCExpression.Create(const aName : string; aOwner : TVHCBase);
Begin
  Inherited Create(aName,aOwner,nil);
  CType:=vcExpression;
End;

Procedure   TVHCExpression.PushVar(P : TVHCVariable);
Begin
  FHideItems.Add(P);
End;

Procedure   TVHCExpression.PushCom(Command,CountOperands : integer);
Var
  TC   : TVHOper;
  P,PP : TVHCVariable;
  V    : TVHCFunction;
  E    : TVHCExpression;
  I    : integer;
  F    : boolean;
Begin
  F:=True;
  Case Command of
    cmvhPhisScale :
      begin
        V:=TVHCFunctionSTD.Create(voMUL,TimeType);
        try
          AddItem(V.MakeCall(FHideItems));
        except V.Free; raise; End;
      end;
    cmvhPortMapLinkCheck :
      Begin
        V:=TVHCFunction(SeeLastVar);
        V.CorrectLinkMove(Pointer(Owner));
      End;
    cmvhWait :
      Begin
        AddItem(TVHCFunction.Create('WAIT',voWait,nil,nil));
      End;
    cmvhWaitList :
      Begin
        V:=FHideItems[FHideItems.Count-CountOperands-1];
        While CountOperands>0 do
          begin
            V.AddItem(GetLastVar);
            Dec(CountOperands);
          end;
      End;
    cmvhAssert :
      Begin
        V:=TVHCFunction.Create('ASSERT',voAssert,nil,nil);
        try
          V.AddItem(GetLastVar);
          AddItem(V);
        except V.Free; raise; End;
      End;
    cmvhIF :
      Begin                
        V:=TVHCFunctionIF.Create;
        try
          AddItem(V.MakeCall(FHideItems));
        except V.Free; raise; End;
      End;
    cmvhPushOper :
      Begin
        TVHCBase(SeeLastVar).AddItem(GetLastVar);
      End;
    cmvhWaveform :
      Begin
        PP:=nil;
        Repeat
          P:=GetLastVar;
          if P=nil then Break;
          if (P.CType=vcFunction) then
            if TVHCFunction(P).Oper=voIF then
              Begin
                E:=TVHCExpression.Create('',nil);
                E.AddItem(P);
                P.AddItem(GetLastVar);
                if Assigned(PP) then P.AddItem(PP);
                PP:=E;
                Continue;
              End;
          PP:=P;
        Until False;
        if PP<>nil then PushVar(PP);
      End;
    else F:=False;
  End;
  if F then Exit;
  TC:=IntToOper(Command);
  // Если это не стандартная операция
  if Not (TC in TVHOperInternal) then
    Begin
      P:=nil;
      For I:=CountOperands downto 1 do
        Begin
          P:=FHideItems.List[FHideItems.Count-I];
          if P.CType in [vcSignal,vcVariable] then Break;
        End;
      if P=nil then EAnalyse(ertsInvalidOperation);
      V:=P.FindOperation(TC);
      if V=nil then VHDLAnalyzer.Error(ertsInvalidOperation,-1,-1,nil,nil,-1)
        else AddItem(V.MakeCall(FHideItems));
    End
  else
    if TC in TVHOperCompare then
      Begin
        V:=TVHCFunctionCMP.Create(TC);
        try
          AddItem(V.MakeCall(FHideItems));
        except V.Free; raise; End;
      End else    
    if TC in [voMOV,voMOVAfter] then
      Begin
        V:=TVHCFunctionMOV.Create(TC);
        try
          AddItem(V.MakeCall(FHideItems));
        except V.Free; raise; End;
      End else
    if TC=voArrayItem then
      Begin
        P:=FHideItems.List[FHideItems.Count-CountOperands-1];
        if P.CType=vcFunction then
          Begin
            AddItem(TVHCFunction(P).MakeCall(FHideItems));
          End
        else
          Begin
            V:=TVHCFunctionINDEX.Create(CountOperands);
            try
              AddItem(V.MakeCall(FHideItems));
            except V.Free; raise; End;
          End;
      End else EAnalyse(ertsNotSupport);
End;

Function    TVHCExpression.SeeLastVar : TVHCVariable;
Begin
  if FHideItems.Count>0 then
    Result:=FHideItems.List[FHideItems.Count-1]
  else
    Result:=nil;
End;

Function    TVHCExpression.GetLastVar : TVHCVariable;
Begin
  if FHideItems.Count>0 then
    Begin
      Result:=FHideItems.List[FHideItems.Count-1];
      FHideItems.Delete(FHideItems.Count-1);
    End
  else
    Result:=nil;
End;

Function    TVHCExpression.GetInfo : pointer;
Var
  E : TVHCommand;
  I : integer;
Begin
  if Assigned(FInfo) then Begin Result:=FInfo; Exit; End;
  E:=TVHCommand.Create(voGroup); FInfo:=E; Result:=E;
  try
    For I:=0 to FHideItems.Count-1 do
      E.Operands.Add(TVHCBase(FHideItems.List[I]).GetInfo);
  except
    E.Free; raise;
  End;
End;

//////////////////// TVHCType ////////////////////
Constructor TVHCType.Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
Begin
  Inherited Create(vcType,aName,aOwner,True);
  Parent:=aParent;
  BaseType:=vbInteger;
  if Parent=nil then RealType:=Self
    else RealType:=Parent.RealType;
End;

Function    TVHCType.FindOperation(O : TVHOper) : TVHCFunction;
Var I : integer;
Begin
  For I:=0 to HideItems.Count-1 do
    Begin
      Result:=HideItems.List[I];
      if Result.CType<>vcFunction then Continue;
      if Result.Oper=O then Exit;
    End;
  if Assigned(Parent) then
    Result:=Parent.FindOperation(O)
  else
    Result:=nil;
End;

Procedure   TVHCType.CheckCompatibility(aType : TVHCType);
Var R : TVHCType;
Begin
  R:=aType.RealType;
  While R<>RealType do
    Begin
      R:=R.Parent;
      if R=nil then
        EAnalyseParams(ertsCompatibilityType,[RealType.Name+'='+aType.RealType.Name]);
      R:=R.RealType;
    End;
End;

//////////////////// TVHCTypeInteger ////////////////////
Constructor TVHCTypeInteger.Create;
Begin
  Inherited Create(aName,aOwner,aParent);
  BaseType:=vbInteger;
  BitSize:=32;
  ByteSize:=4;
End;

Function    TVHCTypeInteger.Copy(const aName : string; aOwner : TVHCBase) : TVHCType;
Var R : TVHCTypeInteger;
Begin
  Result:=TVHCTypeInteger.Create(aName,aOwner,Self);
  R:=Pointer(Result);
  R.Dir:=Dir; R.Min:=Min; R.Max:=Max;
End;

Function    TVHCTypeInteger.CheckCorrect : boolean;
Begin
  Result:=(Min*Dir<=Max*Dir);
  try
    if Range=0 then Range:=Abs(Max-Min)+1;
  except Range:=0; End;
End;

Function    TVHCTypeInteger.StrToValue(const S : string; V : pointer) : boolean;
Var I : integer;
Begin
  try
    if V=nil then V:=@I;
    PInteger(V)^:=StrToInt(S);
    Result:=IsValid(V);
  except
    Result:=False;
  End;
End;

Function    TVHCTypeInteger.ValueToStr(V : pointer; Var S : string) : boolean;
Begin
  Result:=IsValid(V);
  if Result then S:=IntToStr(PInteger(V)^);
End;

Function    TVHCTypeInteger.IsValid(V : pointer) : boolean;
Begin
  Result:=(Min*Dir<=PInteger(V)^) and (PInteger(V)^<=Max*Dir);
End;

//////////////////// TVHCTypeEnum ////////////////////
Function    TVHCTypeEnum.StrToValue(const S : string; V : pointer) : boolean;
Var I : integer;
Begin
  if V=nil then V:=@I;
  PInteger(V)^:=Enum.IndexOf(S);
  Result:=PInteger(V)^>=0;
End;

Function    TVHCTypeEnum.ValueToStr(V : pointer; Var S : string) : boolean;
Begin
  Result:=IsValid(V);
  if Result then S:=Enum[PInteger(V)^];
End;

Function    TVHCTypeEnum.CheckCorrect : boolean;
Var
  I : integer;
  S : string;
Begin
  Min:=0; Max:=Enum.Count-1; Dir:=1;
  Result:=Min<=Max;
  FIsChar:=False;
  For I:=0 to Enum.Count-1 do
    Begin
      S:=Enum[I];
      if Length(S)<>3 then Exit;
      if (S[1]<>'''') or (S[3]<>'''') then Exit;
    End;
  FIsChar:=True;
End;

Procedure   TVHCTypeEnum.AddValue(S : string);
Begin
  if S='' then Exit;
  if (S[1]<>'''') and (S[1]<>'"') then AddItem(TVHCConstant.CreateEnumItem(S,Self));
  Enum.Add(S);
End;

Constructor TVHCTypeEnum.Create;
Begin
  Inherited Create(aName,aOwner,aParent);
  BaseType:=vbEnum;
  FEnum:=TStringList.Create;
End;

Destructor  TVHCTypeEnum.Destroy;
Begin
  if Parent=nil then FEnum.Free;
  Inherited;
End;

Function    TVHCTypeEnum.Copy(const aName : string; aOwner : TVHCBase) : TVHCType;
Var R : TVHCTypeEnum;
Begin
  R:=TVHCTypeEnum.Create(aName,aOwner,Self); Result:=R;
  R.Min  :=Min;
  R.Max  :=Max;
  R.Dir  :=Dir;
  R.Enum.Free; R.FEnum:=FEnum;
End;

//////////////////// TVHCTypeArray ////////////////////
Constructor TVHCTypeArray.Create;
Begin
  Inherited Create(aName,aOwner,aParent);
  BaseType:=vbArray;
End;

Destructor  TVHCTypeArray.Destroy;
Begin
  Indexes:=nil;
  Inherited;
End;

Procedure   TVHCTypeArray.AddIndex(aIndex : integer; T : TVHCTypeInteger; aLow,aHigh : integer);
Var A : TArrayIndex;
Begin
  if aIndex<0 then
    Begin
      SetLength(Indexes,High(Indexes)-Low(Indexes)+2);
      aIndex:=High(Indexes);
    End;
  A.SubType:=T;
  A.cLow:=aLow; A.cHigh:=aHigh;
  if aLow<0 then A.Range:=-1 else A.Range:=Abs(aHigh-aLow)+1;
  Indexes[aIndex]:=A;
End;

Function    TVHCTypeArray.CheckCorrect : boolean;
Var
  I : integer;
  T : TArrayIndex;
Begin
  Result:=(Item<>nil) and (High(Indexes)-Low(Indexes)>=0);
  if Not Result then Exit;
  IsDefine:=True;
  ByteSize:=0;
  Result:=True;
  For I:=Low(Indexes) to High(Indexes) do
    Begin
      T:=Indexes[I];
      IsDefine:=IsDefine and (T.Range>=0);
      if IsDefine then Inc(ByteSize,T.Range);
      Result:=Result and T.SubType.CheckCorrect;
      if IsDefine then Result:=Result and
        T.SubType.IsValid(@T.cLow) and T.SubType.IsValid(@T.cHigh);
    End;
  if IsDefine then
    Begin BitSize:=ByteSize*Item.BitSize; ByteSize:=ByteSize*Item.ByteSize; End
  else
    Begin ByteSize:=0; BitSize:=0; End;
End;

Function    TVHCTypeArray.InitFromValue(const S : string) : TVHCType;
Var P : TVHCTypeArray;
Begin
  Result:=nil;
  if Indexes[0].Range>=0 then
    if Indexes[0].Range<Length(S)-2 then Abort;
  if ByteSize>0 then
    Begin Result:=Self; Exit; End;
  P:=Pointer(Self.Copy('',nil));
  try
    P.AddIndex(0,Indexes[0].SubType,P.Indexes[0].SubType.Min,P.Indexes[0].SubType.Min+Length(S)-3);
    if Not P.CheckCorrect then Exit;
    Result:=P; P:=nil;
  finally
    P.Free;
  End;
End;

Function    TVHCTypeArray.Copy(const aName : string; aOwner : TVHCBase) : TVHCType;
Var
  I : integer;
  R : TVHCTypeArray;
Begin
  R:=TVHCTypeArray.Create(aName,aOwner,Self); Result:=R;
  R.Item:=Item;
  SetLength(R.Indexes,High(Indexes)+1);
  For I:=0 to High(Indexes) do R.Indexes[I]:=Indexes[I];
End;

Function    TVHCTypeArray.StrToValue(const S : string; V : pointer) : boolean;
Var
  I,II : integer;
  C : Char;
  PI : PInteger;
Begin
  Result:=False;
  if S='' then Exit;
  I:=Length(S);
  C:=S[I];
  if (C<>'''') and (C<>'"') then Exit;
  if S[1]<>C then Exit;
  II:=I-2;
  if IsDefine then
    Begin
      if Indexes[0].Range<>I-2 then Exit;
    End
  else
    if Not Indexes[0].SubType.IsValid(@II) then Exit;
  PI:=V; if PI=nil then PI:=@II;
  For I:=2 to I-1 do
    Begin
      if Not Item.StrToValue(''''+S[I]+'''',PI) then Exit;
      if V<>nil then Inc(PI);
    End;
  Result:=True;
End;

Function    TVHCTypeArray.ValueToStr(V : pointer; Var S : string) : boolean;
Var
  I  : integer;
  SS : string;
  PI : PInteger;
Begin
  Result:=False;
  if (V=nil) or (ByteSize=0) then Exit;
  SetLength(S,Indexes[0].Range);
  PI:=V;
  For I:=1 to Indexes[0].Range do
    Begin
      if Not Item.ValueToStr(PI,SS) then Exit;
      if SS='' then Exit;
      S[I]:=SS[2];
      Inc(PI);
    End;
  if Indexes[0].Range=1 then S:=''''+S+'''' else S:='"'+S+'"';
  Result:=True;
End;

Function    TVHCTypeArray.IsValid(V : pointer) : boolean;
Begin
  Result:=False;
End;

//////////////////// TVHCPhisType ////////////////////
Constructor TVHCPhisType.Create(const aName : string; aOwner : TVHCBase; aParent : TVHCType);
begin
  Inherited Create(aName,aOwner,aParent);
  FItems:=TStringList.Create;
end;

Destructor  TVHCPhisType.Destroy;
var I : integer;
begin
  For I:=0 to FItems.Count-1 do FreeMem(Pointer(FItems.Objects[I]));
  FItems.Free;
  inherited;
end;

Procedure   TVHCPhisType.AddScale(const aDstName,aSrcName : string; aScale : int64);
var
  I : int64;
  P : pointer;
begin
  if FItems.IndexOf(aDstName)>=0 then Error(ertsIdentifierRedeclared,aDstName);
  if aScale<1 then Error(ertsInvalidArgument,IntToStr(aScale));
  if aSrcName='' then
    begin
      if FItems.Count>0 then Error(ertsIdentifierRedeclared,'BASE ITEM');
      I:=1;
    end
  else
    begin
      I:=FItems.IndexOf(aSrcName);
      if I<0 then Error(ertsUndeclaredIdentifier,aSrcName);
      I:=PInt64(FItems.Objects[I])^;
    end;
  GetMem(P,SizeOf(int64));
  PInt64(P)^:=I*aScale;
  FItems.AddObject(aDstName,P);
end;

Function    TVHCPhisType.GetScale(const aScale : string) : int64;
var I : integer;
begin
  { TODO -oЛитвинов : Scale в списке должен быть типа int64 }
  I:=FItems.IndexOf(aScale);
  if I>=0 then Result:=PInt64(FItems.Objects[I])^ else Result:=0;
end;

Function    TVHCPhisType.CheckCorrect : boolean;
begin
  Result:=(Min*Dir<=Max*Dir);
end;

Function    TVHCPhisType.Copy(const aName : string; aOwner : TVHCBase) : TVHCType;
var R : TVHCPhisType;
begin
  R:=TVHCPhisType.Create(aName,aOwner,Self);
  Result:=R;
  R:=Pointer(Result);
  R.Dir:=Dir; R.Min:=Min; R.Max:=Max;
  R.FItems.AddStrings(FItems);
end;

Function    TVHCPhisType.StrToValue(const S : string; V : pointer) : boolean;
var
  I  : integer;
  J  : int64;
begin
  try
    I:=System.Pos(#13,S);
    if I<1 then I:=Length(S)+1;
    J:=StrToInt64(System.Copy(S,1,I-1));
    if I<Length(S) then
      Begin
        I:=FItems.IndexOf(System.Copy(S,I+1,High(Integer)));
        if I<1 then Abort;
        J:=J*Integer(FItems.Objects[I]);
      End;
    if Assigned(V) then PInt64(V)^:=J;
    Result:=True;
  except
    Result:=False;
  End;
end;

Function    TVHCPhisType.ValueToStr(V : pointer; Var S : string) : boolean;
begin
  Result:=IsValid(V);
  if Result then
    begin
      S:=IntToStr(PInt64(V)^);
      S:=S+'#13'+FItems[0];
    end;
end;

Function    TVHCPhisType.IsValid(V : pointer) : boolean;
begin
  Result:=(Min*Dir<=PInt64(V)^) and (PInt64(V)^<=Max*Dir);
end;

Function    VHDLEntityToText(E : TVHEntity) : TStringList;
Var
  cTab : integer;

  Procedure aAdd(const S : string);
  begin
    if cTab>0 then Result.Add(RepChar(' ',cTab)+S)
      else Result.Add(S);
  end;

  Procedure aError(const S : string);
  begin
    Result.Add('!'+S);
    Abort;
  end;

  Procedure aAddEntity(E : TVHEntity); forward;

  Function DirTypeToStr(B : byte) : string;
  begin
    Case B of
      0 :  Result:='inter';
      1 :  Result:='in   ';
      2 :  Result:='out  ';
      3 :  Result:='inout';
      else Result:='Error';
    End;
  end;

  Procedure aAddVars(L : TList);
  var
    I : integer;
    V : TVHVariable;
    S : string;
  begin
    if L.Count=0 then Exit;
    aAdd('signals');
      Inc(cTab);
      For I:=0 to L.Count-1 do
        begin
          V:=L[I];
          S:=SetLenStr(V.Name,32,False)+' ';
          if V is TVHSignal then S:=S+DirTypeToStr(TVHSignal(V).DirType);
          aAdd(S+' BitSize:'+IntToStr(V.BitSize));
//    VarType        : pointer; //TVHCType;
        end;
      Dec(cTab);
  end;

  Procedure aAddProcess(P : TVHProcess);
  var
    I : integer;
    S : string;
    Procedure aAddCommand(C : TVHCommand);
    var
      I : integer;
      P : TVHVariable;
      SS : string;
    begin
      aAdd(OperToStr(C.Code));
      Inc(cTab);
        For I:=0 to C.Operands.Count-1 do
          begin
            P:=C.Operands[I];
            if TObject(P) is TVHCommand then aAddCommand(Pointer(P))
              else
            if TObject(P) is TVHConstant then
              begin
                S:='';
                TVHCType(P.VarType).ValueToStr(TVHConstant(P).Value,SS);
                aAdd(SS);
              end
            else
              aAdd(P.Name);
          end;
      Dec(cTab);
    end;
  begin
    S:='';
    for I:=0 to P.Activities.Count-1 do
      begin
        if S<>'' then S:=S+',';
        S:=S+TVHVariable(P.Activities[I]).Name;
      end;
    aAdd('process '+P.Name+'('+S+')');
      Inc(cTab);
      For I:=0 to P.Commands.Count-1 do
        aAddCommand(P.Commands[I]);
//    Variables      : TList;
      Dec(cTab);
  end;

  Procedure aAddComponents(L : TList);
  var I : integer;
  begin
    if L.Count=0 then Exit;
    aAdd('components');
      Inc(cTab);
      For I:=0 to L.Count-1 do aAddEntity(TVHComponent(L[I]).Entity);
      Dec(cTab);
  end;

  Procedure aAddArch(A : TVHArch);
  var I : integer;
  begin
    if Not Assigned(A) then Exit;
    aAdd('architecture '+A.Name); Inc(cTab);
    aAddVars(A.Signals);
    aAddComponents(A.Components);
//    Links          : TList;
//    Processes      : TList;
    For I:=0 to A.Processes.Count-1 do aAddProcess(A.Processes[I]);
    Dec(cTab);
  end;

  Procedure aAddEntity(E : TVHEntity);
  begin
    if Not Assigned(E) then aError('Entity not found');
    aAdd('entity '+E.Name); Inc(cTab);
    aAddVars(E.Signals);
    aAddArch(E.Arch);
//?    Processes      : TList;
    Dec(cTab);
  end;
begin
  cTab:=0;
  Result:=TStringList.Create;
  try
    aAddEntity(E);
  except
  end;
end;

end.
