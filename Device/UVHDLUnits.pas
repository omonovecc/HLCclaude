unit UVHDLUnits;

interface

Uses
  Classes, SysUtils,
  USystem, SystemPlus;

Type
  TVType    = (vtNumeric,vtExtended,vtEnumerate,vtArray);
  TRVType   = (rvtInteger,rvtComp,rvtExtended,rvtBoolean,rvtBit,rvtUser);
  TVAttr    = (vaNone,vaHigh,vaLow,vaLength);
  TVTypeSet = set of TVType;
  TIOType   = (iotIN,iotOUT,iotINOUT,iotLinkage,iotBuffer);
  TVarType  = (varSignal,varVariable,varConstant);

  TVHTCType = (ctModule,ctDevice,ctEntity,ctArch,ctPackage);

  ////////////////////  Хранение значений ////////////////////
  TVHVariable   = class;
  TVHType       = class;
  TVHModule     = class;
  TVHEntity     = class;
  TVHPackage    = class;
  TVHArch       = class;

  TVHValue = class
  private
    FVType    : TVHType;          // Информация о типе
    FSize     : integer;          // Выделенный размер данных
    FTemp     : boolean;          // Временная ли
    Procedure   SetVHType(V : TVHType);
    Function    GetSize : integer;
    Procedure   SetSize(I : integer);
    Function    GetRealType : TRVType;
  public
    Data  : Pointer;             // Значение
    property VType : TVHType read FVType write SetVHType;
    property Size : integer read GetSize write SetSize;
    property RealType : TRVType read GetRealType;
    property Temp : boolean read FTemp;
    Constructor Create(aVType : TVHType; aTemp : boolean);
    Destructor  Destroy; override;
    Procedure   MoveData(V : TVHValue);
  End;

  TVHVariable = class
  private
    FValue        : TVHValue;    // Значение
    FActivities   : TList;       // Список подпрограмм обработки
    FLinks        : TList;       // Список присоединённых контактов
    Procedure   SetValue(V : TVHValue);
  public
    Name          : string;      // Название переменной
    IOType        : TIOType;     // Тип пина
    VarType       : TVarType;    // Тип переменной
    property Value : TVHValue read FValue write SetValue;
    Constructor Create(aName : string; aIOType : TIOType; aVarType : TVarType; aType : TVHType);
    Constructor CreateSignal  (aName : string; aIOType : TIOType; aType : TVHType);
    Constructor CreateVariable(aName : string; aType : TVHType);
    Constructor CreateConstant(aName : string; aType : TVHType; aValue : TVHValue);
    Destructor  Destroy; override;

    Procedure   AddActivity(Pos : integer);
    Procedure   LinkVariable(V : TVHVariable);
    Procedure   OnChange;
  End;

  // Базовый тип типа
  TVHType = class
  private
    Function    GetAsText(Item : TVHValue) : string; virtual; abstract;
    Procedure   SetAsText(Item : TVHValue; Value : string); virtual; abstract;
    Procedure   SetAsAttr(Item : TVHValue; Attr : TVAttr); virtual; abstract;
    Function    GetCompare(Item1,Item2 : TVHValue) : integer; virtual; abstract;
    Function    GetIsValid(Item : TVHValue) : boolean; virtual;
  public
    Name          : string;      // Название
    Size          : integer;     // Требуемый размер данных
    BaseType      : TVType;      // Тип данных
    RealType      : TRVType;     // Стандартный тип (для операций)
    Parent        : TVHType;     // Предок
    RootParent    : TVHType;     // Основной предок
    Dir           : integer;
    property AsText[Item : TVHValue] : string read GetAsText write SetAsText;
    property AsAttr[Item : TVHValue] : TVAttr write SetAsAttr;
    property Compare[Item1,Item2 : TVHValue] : integer read GetCompare;
    property IsValid[Item : TVHValue] : boolean read GetIsValid;
    Constructor Create(aName : string; aSize : integer; aBaseType : TVType; aRealType : TRVType; aParent : TVHType; aDir : integer);
    Function    CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType; virtual; abstract;
    Procedure   CheckRange(Item : TVHValue); virtual;
    Function    IsCompatibility(Item : TVHType) : boolean;
  End;

  // Базовый для индексации массивов
  TVHTypeArrayIndex = class(TVHType)
  private
  public
    Min,Max : integer;
    Constructor Create(aName : string; aSize : integer; aBaseType : TVType; aRealType : TRVType; aParent : TVHType; aDir : integer);
  End;

  // Целочисленный тип
  TVHTypeInteger = class(TVHTypeArrayIndex)
  private
    Function    GetAsText(Item : TVHValue) : string; override;
    Procedure   SetAsText(Item : TVHValue; Value : string); override;
    Procedure   SetAsAttr(Item : TVHValue; Attr : TVAttr); override;
    Function    GetCompare(Item1,Item2 : TVHValue) : integer; override;
    Function    GetIsValid(Item : TVHValue) : boolean; override;
  public
    Constructor Create(aName : string; aParent : TVHType; aMin,aMax,aDir : integer);
    Function    CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType; override;
    Procedure   CheckRange(Item : TVHValue); override;
  End;

  // Перечисляемый тип
  TVHTypeEnumerate = class(TVHTypeArrayIndex)
  private
    FNames : TStringList;
    Function    GetAsText(Item : TVHValue) : string; override;
    Procedure   SetAsText(Item : TVHValue; Value : string); override;
    Procedure   SetAsAttr(Item : TVHValue; Attr : TVAttr); override;
    Function    GetNames : TStringList;
    Function    GetCompare(Item1,Item2 : TVHValue) : integer; override;
    Function    GetIsValid(Item : TVHValue) : boolean; override;
  public
    Constructor Create(aName : string; aParent : TVHType; aNames : TStringList; aMin,aMax,aDir : integer);
    Constructor CreateFromArray(aName : string; aNames : array of string);
    Destructor  Destroy; override;
    Function    CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType; override;
  End;

  // Тип Comp
  TVHTypeComp = class(TVHType)
  private
    Function    GetAsText(Item : TVHValue) : string; override;
    Procedure   SetAsText(Item : TVHValue; Value : string); override;
    Procedure   SetAsAttr(Item : TVHValue; Attr : TVAttr); override;
    Function    GetCompare(Item1,Item2 : TVHValue) : integer; override;
    Function    GetIsValid(Item : TVHValue) : boolean; override;
  public
    Min,Max : comp;
    Constructor Create(aName : string; aParent : TVHType; aMin,aMax : comp; aDir : integer);
    Function    CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType; override;
  End;

  // Вещественный тип
  TVHTypeExtended = class(TVHType)
  private
    Function    GetAsText(Item : TVHValue) : string; override;
    Procedure   SetAsText(Item : TVHValue; Value : string); override;
    Procedure   SetAsAttr(Item : TVHValue; Attr : TVAttr); override;
    Function    GetCompare(Item1,Item2 : TVHValue) : integer; override;
    Function    GetIsValid(Item : TVHValue) : boolean; override;
  public
    Min,Max : Extended;
    Constructor Create(aName : string; aParent : TVHType; aMin,aMax : Extended; aDir : integer);
    Function    CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType; override;
  End;

  // Массив
  TVHTypeArray = class(TVHType)
  private
    Function    GetAsText(Item : TVHValue) : string; override;
    Procedure   SetAsText(Item : TVHValue; Value : string); override;
    Procedure   SetAsAttr(Item : TVHValue; Attr : TVAttr); override;
    Function    GetCompare(Item1,Item2 : TVHValue) : integer; override;
    Function    GetIsValid(Item : TVHValue) : boolean; override;
  public
    // Для массивов
    ItemType      : TVHType;      // Элемент массива
    RangeType     : TVHType;      // Тип диапазона
    Min,Max       : integer;      // Границы диапазона
    Constructor Create(aName : string; aParent : TVHType; aItemType,aRangeType : TVHType; aMin,aMax : integer);
    Function    CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType; override;
  End;

  ////////////////////  Хранение структуры ////////////////////
  // Базовый класс с хранением типов
  TVHTypesClass = class
  private
    FName         : string;        // Название
    FTypes        : TNList;        // Список типов
    FVariables    : TNList;        // Список переменных
    FOwner        : TVHTypesClass; // Владелец
    FLock         : boolean;

    FPackages     : TNList;        // Списов подключенных описаний
    FModules      : TNList;        // Список подключенных модулей

    BaseType      : TVHTCType;     // Тип объекта

    // Для поиска
    FTempStr      : string;
    FTempPtr      : Pointer;
    Function    GetCountPins : integer;
    Function    GetPinsByName(Name : string) : TVHVariable;
  public
    property Name : string read FName;
    property CountPins : integer read GetCountPins;
    property PinsByName[Name : string] : TVHVariable read GetPinsByName;

    Constructor Create(aOwner : TVHTypesClass; aName : string; aBaseType : TVHTCType);
    Destructor  Destroy; Override;

    Function    FindFirstType(P : TJudge) : Pointer; virtual;

    Function    OnFindTypeByName(P : Pointer) : boolean;
    Function    OnFindTypeByValue(P : Pointer) : boolean;

    Function    FindType(TypeName : string) : TVHType;
    Procedure   AddType(T : TVHType);
    Function    FindVariable(VariableName : string) : TVHVariable; virtual;
    Procedure   AddVariable(T : TVHVariable);
    Function    CreateSignal(SignalName : string; Mode : TIOType; T : TVHType) : TVHVariable;
    Function    CreateConstant(Name,ConstantValue : string) : TVHVariable; virtual;
    Function    CreateConstantOnly(ConstantValue : string) : TVHValue;

    Procedure   AddPackage(P : TVHPackage);
    Procedure   AddModule(P : TVHModule);
  End;

  // Описание типов и операций над ними
  TVHPackage = class(TVHTypesClass)
  private
  public
  End;

  // Файл с описаниями типов и устройств
  TVHModule = class(TVHTypesClass)
  private
    FEntities     : TNList;        // Список устройств
    FArchs        : TNList;        // Спсиок тел устройств
  public
    Function    FindEntityByName(EntityName : string) : TVHEntity;
    Procedure   AddEntity(P : TVHEntity);
    Procedure   AddArch(P : TVHArch);
  End;

  // Описание устройства
  TVHEntity = class(TVHTypesClass)
  private
  public
    Function    FindArchByName(ArchName : string) : TVHArch;
  End;

  // Описание функцианальной части устройства
  TVHArch = class(TVHTypesClass)
  private
  public
  End;

  TVHProcess = class(TVHTypesClass)
  private
  public
    Name          : string;      // Название
    VProgram      : Pointer;     // Программа
    Arch          : TVHArch;     // Описание владелец
    VarFrom,VarTo : integer;     // Локальные переменные
  End;

Procedure NotSupport;

implementation

Procedure NotSupport;
Begin
  raise Exception.Create('Not support');
End;

//////////////////// TVHValue ////////////////////
Constructor TVHValue.Create(aVType : TVHType; aTemp : boolean);
Begin
  Inherited Create;
  VType:=aVType; FTemp:=aTemp;
  FSize:=0;
End;

Procedure   TVHValue.SetVHType(V : TVHType);
Begin
  FVType:=V;
  if Assigned(FVType) then Size:=FVType.Size;
End;

Function    TVHValue.GetSize : integer;
Begin
  if Assigned(FVType) then Result:=FVType.Size
    else Result:=0;
End;

Procedure   TVHValue.SetSize(I : integer);
Begin
  if I<=FSize then Exit;
  FSize:=I; ReallocMem(Data,FSize);
End;

Function    TVHValue.GetRealType : TRVType;
Begin
  if Assigned(FVType) then Result:=FVType.RealType
    else Result:=rvtUser;
End;

Destructor  TVHValue.Destroy;
Begin
  FreeMem(Data);
  Inherited;
End;

Procedure   TVHValue.MoveData(V : TVHValue);
Begin
  if Size<>V.Size then
    raise Exception.Create('Range check');
  Move(V.Data^,Data^,Size);
End;
//////////////////// TVHVariable ////////////////////
Procedure   TVHVariable.SetValue(V : TVHValue);
Begin
  FValue.Free;
  FValue:=V;
End;

Constructor TVHVariable.Create(aName : string; aIOType : TIOType; aVarType : TVarType; aType : TVHType);
Begin
  Inherited Create;
  Name:=aName; IOType:=aIOType; VarType:=aVarType;
  Value:=TVHValue.Create(aType,False);
End;

Constructor TVHVariable.CreateSignal  (aName : string; aIOType : TIOType; aType : TVHType);
Begin
  Create(aName,aIOType,varSignal,aType);
End;

Constructor TVHVariable.CreateVariable(aName : string; aType : TVHType);
Begin
  Create(aName,iotIN,varVariable,aType);
End;

Constructor TVHVariable.CreateConstant(aName : string; aType : TVHType; aValue : TVHValue);
Begin
  Create(aName,iotIN,varConstant,aType);
  Value:=aValue;
End;

Destructor  TVHVariable.Destroy;
Begin
  Value.Free;
  FActivities.Free;
  FLinks.Free;
  Inherited;
End;

Procedure   TVHVariable.AddActivity(Pos : integer);
Begin
  if Not Assigned(FActivities) then FActivities:=TList.Create;
  FActivities.Add(Pointer(Pos));
End;

Procedure   TVHVariable.LinkVariable(V : TVHVariable);
Begin
  if Not Assigned(FLinks) then FLinks:=TList.Create;
  FLinks.Add(V);
End;

Procedure   TVHVariable.OnChange;
Var I : integer;
Begin
  // Start activity
  if Assigned(FLinks) then
    For I:=0 to FLinks.Count-1 do
      TVHVariable(FLinks.List[I]).OnChange;
  if Assigned(FActivities) then
    For I:=0 to FActivities.Count-1 do
      
End;
//////////////////// TVHType ////////////////////
Constructor TVHType.Create(aName : string; aSize : integer; aBaseType : TVType; aRealType : TRVType;aParent : TVHType; aDir : integer);
Begin
  Inherited Create;
  Name:=aName; Size:=aSize; BaseType:=aBaseType; Parent:=aParent;
  RealType:=aRealType;
  if Assigned(Parent) then RootParent:=Parent.RootParent
    else RootParent:=Self;
  Dir:=aDir;
End;

Function    TVHType.GetIsValid(Item : TVHValue) : boolean;
Begin
  Result:=(Item.VType=Self);
End;

Procedure   TVHType.CheckRange(Item : TVHValue);
Begin
End;

Function    TVHType.IsCompatibility(Item : TVHType) : boolean;
Begin
  Result:=False;
  if Item.BaseType<>BaseType then Exit;
  if Item.RootParent<>RootParent then Exit;
  Result:=True;
End;
//////////////////// TVHTypeArrayIndex ////////////////////
Constructor TVHTypeArrayIndex.Create(aName : string; aSize : integer; aBaseType : TVType; aRealType : TRVType; aParent : TVHType; aDir : integer);
Begin
  Inherited Create(aName,aSize,aBaseType,aRealType,aParent,aDir);
  Dir:=aDir;
End;

//////////////////// TVHTypeInteger ////////////////////
Function    TVHTypeInteger.GetAsText(Item : TVHValue) : string;
Var I : integer;
Begin
  I:=PInteger(Item.Data)^;
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Result:=IntToStr(I);
End;

Procedure   TVHTypeInteger.SetAsText(Item : TVHValue; Value : string);
Var I : integer;
Begin
  I:=StrToInt(Value);
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Item.VType:=Self;
  PInteger(Item.Data)^:=I;
End;

Procedure   TVHTypeInteger.SetAsAttr(Item : TVHValue; Attr : TVAttr);
Begin
  Item.VType:=Self;
  Case Attr of
    vaLow    : PInteger(Item.Data)^:=Min;
    vaHigh   : PInteger(Item.Data)^:=Max;
    vaLength : PInteger(Item.Data)^:=Max-Min;
  End;
End;

Function    TVHTypeInteger.GetCompare(Item1,Item2 : TVHValue) : integer;
Begin
  Result:=PInteger(Item2.Data)^-PInteger(Item1.Data)^;
  if Result<0 then Result:=-1
    else
  if Result>0 then Result:=1;
End;

Function    TVHTypeInteger.GetIsValid(Item : TVHValue) : boolean;
Var I : integer;
Begin
  Result:=Inherited GetIsValid(Item);
  if Not Result then Exit;
  I:=PInteger(Item.Data)^;
  Result:=(I>=Min) and (I<=Max);
End;

Constructor TVHTypeInteger.Create(aName : string; aParent : TVHType; aMin,aMax,aDir : integer);
Begin
  Inherited Create(aName,4,vtNumeric,rvtInteger,aParent,aDir);
  Min:=aMin; Max:=aMax;
End;

Function    TVHTypeInteger.CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType;
Begin
  Result:=TVHTypeInteger.Create('',Self,PInteger(SValue.Data)^,PInteger(FValue.Data)^,Dir);
End;

Procedure   TVHTypeInteger.CheckRange(Item : TVHValue);
Var I : integer;
Begin
  I:=PInteger(Item.Data)^;
  if (I>Max) or (I<Min) then I:=(I mod (Max-Min))+Min;
  PInteger(Item.Data)^:=I;
End;
//////////////////// TVHTypeEnumerate ////////////////////
Function    TVHTypeEnumerate.GetNames : TStringList;
Var
  I : TVHTypeEnumerate;
Begin
  I:=Self;
  Repeat
    Result:=I.FNames;
    I:=Pointer(I.Parent);
  Until Assigned(Result);
End;

Function    TVHTypeEnumerate.GetAsText(Item : TVHValue) : string;
Var I : integer;
Begin
  I:=PInteger(Item.Data)^;
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Result:=GetNames[I];
End;

Procedure   TVHTypeEnumerate.SetAsText(Item : TVHValue; Value : string);
Var I : integer;
Begin
  I:=GetNames.IndexOf(Value);
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Item.VType:=Self;
  PInteger(Item.Data)^:=I;
End;

Procedure   TVHTypeEnumerate.SetAsAttr(Item : TVHValue; Attr : TVAttr);
Begin
  Item.VType:=Self;
  Case Attr of
    vaLow    : PInteger(Item.Data)^:=Min;
    vaHigh   : PInteger(Item.Data)^:=Max;
    vaLength : PInteger(Item.Data)^:=Max-Min;
  End;
End;

Function    TVHTypeEnumerate.GetCompare(Item1,Item2 : TVHValue) : integer;
Begin
  Result:=PInteger(Item2.Data)^-PInteger(Item1.Data)^;
  if Result<0 then Result:=-1
    else
  if Result>0 then Result:=1;
End;

Function    TVHTypeEnumerate.GetIsValid(Item : TVHValue) : boolean;
Var I : integer;
Begin
  Result:=Inherited GetIsValid(Item);
  if Not Result then Exit;
  I:=PInteger(Item.Data)^;
  Result:=(I>=Min) and (I<=Max);
End;

Constructor TVHTypeEnumerate.Create(aName : string; aParent : TVHType; aNames : TStringList; aMin,aMax,aDir : integer);
Begin
  Inherited Create(aName,4,vtEnumerate,rvtUser,aParent,aDir);
  FNames:=aNames;
  if Assigned(FNames) then
    Begin Min:=0; Max:=FNames.Count-1; End
  else
    Begin Min:=aMin; Max:=aMax; End;
End;

Constructor TVHTypeEnumerate.CreateFromArray(aName : string; aNames : array of string);
Var
  S : TStringList;
  I : integer;
Begin
  S:=TStringLIst.Create;
  try
    For I:=Low(aNames) to High(aNames) do S.Add(aNames[I]);
    Create(aName,nil,S,0,0,1);
  except
    S.Free;
  End;
End;

Destructor  TVHTypeEnumerate.Destroy;
Begin
  FNames.Free;
  Inherited;
End;

Function    TVHTypeEnumerate.CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType;
Begin
  Result:=TVHTypeEnumerate.Create('',Self,nil,PInteger(SValue.Data)^,PInteger(FValue.Data)^,Dir);
End;

//////////////////// TVHTypeComp ////////////////////
Function    TVHTypeComp.GetAsText(Item : TVHValue) : string;
Var I : comp;
Begin
  I:=PComp(Item.Data)^;
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Result:=CompToStr(I);
End;

Procedure   TVHTypeComp.SetAsText(Item : TVHValue; Value : string);
Var I : comp;
Begin
  I:=StrToFloat(Value);
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Item.VType:=Self;
  PComp(Item.Data)^:=I;
End;

Procedure   TVHTypeComp.SetAsAttr(Item : TVHValue; Attr : TVAttr);
Begin
  Item.VType:=Self;
  Case Attr of
    vaLow    : PComp(Item.Data)^:=Min;
    vaHigh   : PComp(Item.Data)^:=Max;
    vaLength : PComp(Item.Data)^:=Max-Min;
  End;
End;

Function    TVHTypeComp.GetCompare(Item1,Item2 : TVHValue) : integer;
Var C : Comp;
Begin
  C:=PComp(Item2.Data)^-PComp(Item1.Data)^;
  if C<0 then Result:=-1
    else
  if C>0 then Result:=1
    else Result:=0;
End;

Function    TVHTypeComp.GetIsValid(Item : TVHValue) : boolean;
Var I : Comp;
Begin
  Result:=Inherited GetIsValid(Item);
  if Not Result then Exit;
  I:=PComp(Item.Data)^;
  Result:=(I>=Min) and (I<=Max);
End;

Constructor TVHTypeComp.Create(aName : string; aParent : TVHType; aMin,aMax : comp; aDir : integer);
Begin
  Inherited Create(aName,8,vtNumeric,rvtComp,aParent,aDir);
  Min:=aMin; Max:=aMax;
End;

Function    TVHTypeComp.CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType;
Begin
  Result:=TVHTypeComp.Create('',Self,PComp(SValue.Data)^,PComp(FValue.Data)^,Dir);
End;

//////////////////// TVHTypeExtended ////////////////////
Function    TVHTypeExtended.GetAsText(Item : TVHValue) : string;
Var I : extended;
Begin
  I:=PExtended(Item.Data)^;
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Result:=FloatToStr(I);
End;

Procedure   TVHTypeExtended.SetAsText(Item : TVHValue; Value : string);
Var I : extended;
Begin
  I:=StrToFloat(Value);
  if (I<Min) or (I>Max) then
    raise Exception.Create('Invalid value');
  Item.VType:=Self;
  PExtended(Item.Data)^:=I;
End;

Procedure   TVHTypeExtended.SetAsAttr(Item : TVHValue; Attr : TVAttr);
Begin
  Item.VType:=Self;
  Case Attr of
    vaLow    : PExtended(Item.Data)^:=Min;
    vaHigh   : PExtended(Item.Data)^:=Max;
    vaLength : PExtended(Item.Data)^:=Max-Min;
  End;
End;

Function    TVHTypeExtended.GetCompare(Item1,Item2 : TVHValue) : integer;
Var C : Extended;
Begin
  C:=PExtended(Item2.Data)^-PExtended(Item1.Data)^;
  if C<0 then Result:=-1
    else
  if C>0 then Result:=1
    else Result:=0;
End;

Function    TVHTypeExtended.GetIsValid(Item : TVHValue) : boolean;
Var I : Extended;
Begin
  Result:=Inherited GetIsValid(Item);
  if Not Result then Exit;
  I:=PExtended(Item.Data)^;
  Result:=(I>=Min) and (I<=Max);
End;

Constructor TVHTypeExtended.Create(aName : string; aParent : TVHType; aMin,aMax : Extended; aDir : integer);
Begin
  Inherited Create(aName,SizeOf(Extended),vtExtended,rvtExtended,aParent,aDir);
  Min:=aMin; Max:=aMax;
End;

Function    TVHTypeExtended.CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType;
Begin
  Result:=TVHTypeExtended.Create('',Self,PExtended(SValue.Data)^,PExtended(FValue.Data)^,Dir);
End;

//////////////////// TVHTypeArray ////////////////////
Function    TVHTypeArray.GetAsText(Item : TVHValue) : string;
Var
  I,C,A,S : integer;
Begin
  C:=Max-Min;
  S:=ItemType.Size;
  Result:='('; A:=0;
  For I:=0 to C do
    Begin
      Result:=Result+ItemType.AsText[@PBytes(Item)[A]];
      if I<>C then Result:=Result+',';
      Inc(A,S);
    End;
  Result:=Result+')';
End;

Procedure   TVHTypeArray.SetAsText(Item : TVHValue; Value : string);
Begin
  raise Exception.Create('Invalid value');
End;

Procedure   TVHTypeArray.SetAsAttr(Item : TVHValue; Attr : TVAttr);
Begin
  raise Exception.Create('Invalid value');
End;

Function    TVHTypeArray.GetCompare(Item1,Item2 : TVHValue) : integer;
Begin
  raise Exception.Create('Invalid value');
End;

Function    TVHTypeArray.GetIsValid(Item : TVHValue) : boolean;
Begin
  raise Exception.Create('Invalid value');
End;

Constructor TVHTypeArray.Create(aName : string; aParent : TVHType; aItemType,aRangeType : TVHType; aMin,aMax : integer);
Var I : integer;
Begin
  // Calc size
  I:=aItemType.Size*(aMax-aMin);
  // Create
  Inherited Create(aName,I,vtArray,rvtUser, aParent,0);
  Min:=aMin; Max:=aMax;
  ItemType:=aItemType;
  RangeType:=aRangeType;
End;

Function    TVHTypeArray.CreateSubType(SValue,FValue : TVHValue; Dir : integer) : TVHType;
Begin
  Result:=TVHTypeArray.Create('',Self,ItemType,RangeType,PInteger(SValue.Data)^,PInteger(FValue.Data)^);
End;

//////////////////// TVHTypesClass ////////////////////
Function    TVHTypesClass.GetCountPins : integer;
Var I : integer;
Begin
  Result:=0;
  if Assigned(FVariables) then
    For I:=0 to FVariables.Count-1 do
      if TVHVariable(FVariables.List[I]).VarType=varSignal then Inc(Result);
End;

Function    TVHTypesClass.GetPinsByName(Name : string) : TVHVariable;
Var I : integer;
Begin
  if Assigned(FVariables) then
    For I:=0 to FVariables.Count-1 do
      Begin
        Result:=FVariables.List[I];
        if (Result.VarType=varSignal) and (CompareText(Result.Name,Name)=0) then Exit;
      End;
  Result:=nil;
End;

Constructor TVHTypesClass.Create(aOwner : TVHTypesClass; aName : string; aBaseType : TVHTCType);
Begin
  Inherited Create;
  FOwner:=aOwner;
  FName:=aName;
  BaseType:=aBaseType;
End;

Destructor  TVHTypesClass.Destroy;
Begin
  if Assigned(FTypes) then
    Begin FTypes.Clear; FTypes.Free; End;
  if Assigned(FModules) then
    Begin FModules.Clear; FModules.Free; End;
  if Assigned(FPackages) then
    Begin FPackages.Clear; FPackages.Free; End;
  FVariables.Free;
End;

Function    TVHTypesClass.FindFirstType(P : TJudge) : Pointer;
  Function aFindFromList(List : TNList) : Pointer;
  Var I : integer;
  Begin
    if Assigned(List) then
      For I:=0 to List.Count-1 do
        Begin
          Result:=TVHTypesClass(List.List[I]).FindType(FTempStr);
          if Assigned(Result) then Exit;
        End;
    Result:=nil;
  End;
Begin
  Result:=nil;
  if FLock then Exit;
  FLock:=True;
  try
    if Assigned(FTypes) then
      Begin
        Result:=FTypes.LastPtrThat(P);
        if Assigned(Result) then Exit;
      End;
    Result:=aFindFromList(FPackages);
    if Assigned(Result) then Exit;
    Result:=aFindFromList(FModules);
    if Assigned(Result) then Exit;
    if Assigned(FOwner) then Result:=FOwner.FindType(FTempStr)
      else Result:=nil;
  finally
    FLock:=False;
  End;
End;

Function    TVHTypesClass.OnFindTypeByName(P : Pointer) : boolean;
Begin
  Result:=CompareText(FTempStr,TVHType(P).Name)=0;
  if Result then Exit;
End;

Function    TVHTypesClass.OnFindTypeByValue(P : Pointer) : boolean;
Begin
  try
    TVHType(P).AsText[TVHValue(FTempPtr)]:=FTempStr;
    Result:=True;
  except
    Result:=False;
  End;
End;

Function    TVHTypesClass.FindType(TypeName : string) : TVHType;
Begin
  FTempStr:=TypeName;
  Result:=FindFirstType(OnFindTypeByName);
End;

Procedure   TVHTypesClass.AddType(T : TVHType);
Begin
  if Not Assigned(FTypes) then FTypes:=TNList.Create;
  FTypes.Add(T);
End;

Function    TVHTypesClass.FindVariable(VariableName : string) : TVHVariable;
Var I : integer;
Begin
  Result:=nil;
  if FLock then Exit;
  FLock:=True;
  try
    if Assigned(FVariables) then
      For I:=0 to FVariables.Count-1 do
        Begin
          Result:=FVariables[I];
          if CompareText(VariableName,Result.Name)=0 then Exit;
        End;
    if Assigned(FOwner) then Result:=FOwner.FindVariable(VariableName)
      else Result:=nil;
  finally
    FLock:=False;
  End;
End;

Procedure   TVHTypesClass.AddVariable(T : TVHVariable);
Begin
  if Not Assigned(FVariables) then FVariables:=TNList.Create;
  FVariables.Add(T);
End;

Function    TVHTypesClass.CreateSignal(SignalName : string; Mode : TIOType; T : TVHType) : TVHVariable;
Begin
  Result:=TVHVariable.CreateSignal(SignalName,Mode,T);
  AddVariable(Result);
End;

Function    TVHTypesClass.CreateConstant(Name,ConstantValue : string) : TVHVariable;
Var V : TVHValue;
Begin
  V:=TVHValue.Create(nil,False);
  try
    FTempPtr:=V;
    FTempPtr:=FindFirstType(OnFindTypeByValue);
    Result:=TVHVariable.CreateConstant(Name,FTempPtr,V);
  except
    V.Free; Result:=nil; Exit;
  End;
  FVariables.Add(Result);
End;

Function    TVHTypesClass.CreateConstantOnly(ConstantValue : string) : TVHValue;
Begin
  Result:=TVHValue.Create(nil,False);
  try
    FTempPtr:=Result;
    FTempStr:=ConstantValue;
    FTempPtr:=FindFirstType(OnFindTypeByValue);
    if Assigned(FTempPtr) then Exit;
    Result.Free;
    Result:=nil;
  except
    Result.Free;
  End;
End;

Procedure   TVHTypesClass.AddPackage(P : TVHPackage);
Begin
  if Not Assigned(FPackages) then FPackages:=TNList.Create;
  FPackages.Add(P);
End;

Procedure   TVHTypesClass.AddModule(P : TVHModule);
Begin
  if Not Assigned(FModules) then FModules:=TNList.Create;
  FModules.Add(P);
End;

//////////////////// TVHPackage////////////////////
//////////////////// TVHModule ////////////////////
Function    TVHModule.FindEntityByName(EntityName : string) : TVHEntity;
Var I : integer;
Begin
  if Assigned(FEntities) then
    For I:=0 to FEntities.Count-1 do
      Begin
        Result:=FEntities.List[I];
        if CompareText(Result.Name,EntityName)=0 then Exit;
      End;
  Result:=nil;
End;

Procedure   TVHModule.AddEntity(P : TVHEntity);
Begin
  if Not Assigned(FEntities) then FEntities:=TNList.Create;
  FEntities.Add(P);
End;
Procedure   TVHModule.AddArch(P : TVHArch);
Begin
  if Not Assigned(FArchs) then FArchs:=TNList.Create;
  FArchs.Add(P);
End;

//////////////////// TVHEntity ////////////////////
Function    TVHEntity.FindArchByName(ArchName : string) : TVHArch;
Var
  I : integer;
  L : TList;
  F : boolean;
Begin
  L:=Pointer(FOwner);
  if Assigned(L) then
    Begin
      L:=TVHModule(L).FArchs;
      F:=Length(ArchName)=0;
      if Assigned(L) then
        For I:=0 to L.Count-1 do
          Begin
            Result:=L.List[I];
            if Result.FOwner<>Self then Continue; // Another entity
            if F then Exit; // Need first arch
            if CompareText(Result.Name,ArchName)=0 then Exit;
          End;
    End;
  Result:=nil;
End;

end.
