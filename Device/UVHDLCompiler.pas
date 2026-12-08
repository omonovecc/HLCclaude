unit UVHDLCompiler;

interface

Uses
  Windows, Classes, SysUtils, Forms, ExtSoft, UVHDLBase,
  UVHDLCompilerBase, USystem, SystemPlus, UVHDLConsts,
  UAnalysator, ParserInterface, IntTypes;

Type
  TVHDLAnalyzer = class(TTextSystem)
  private
    FFile          : TVHCFile;
    FCurrent       : TVHCBase;
    FExpression    : TVHCExpression;
    FLastVariable  : TVHCVariable;
    FIndex         : integer;
    FType          : TVHCType;
    FLabel         : string;
    FParamCount    : integer;
    FErrors        : boolean;
    FPopValue      : TVHCVariable; 
  public
    property MainFile : TVHCFile read FFile;
    Procedure   AddCommand(Command : integer);                                       override;
    Procedure   AddString(StrWord : PChar);                                          override;
    Procedure   Error(Code, Line, Column : Integer; FileName, Param : PChar; ErrID : Integer); override;
    Procedure   ErrorOnException(E : Exception);
    Constructor Create;
    Destructor  Destroy; override;
    Procedure   Compile(aFile : TVHCFile);
  End;

Const
  VHDLAnalyzer : TVHDLAnalyzer = nil;
  VHDLWords    : TStringList = nil;

Const
  ertsNotSupport           = UAnalysator.ertsNotSupport;
  ertsUndeclaredIdentifier = 100000;
  ertsIdentifierRedeclared = 100001;
  ertsIncorrectType        = 100002;
  ertsInvalidArgument      = 100003;
  ertsInvalidOperation     = 100004;
  ertsCompatibilityType    = 100005;
  ertsInvalidArgumentCount = 100006;

Function  IsValidID(const S : string) : boolean;

Procedure EAnalyse(Code : integer);
Procedure EAnalyseParams(Code : integer; Params : array of string);
Procedure EAnalyseFrom(Code : integer; Pos : TPoint);

implementation

Uses
  UMessageWindow;

Function  IsValidID(const S : string) : boolean;
var
  I : integer;
  F : boolean;
begin
  Result:=False;
  if S='' then Exit;
  if VHDLWords.IndexOf(UpperCase(S))>=0 then Exit;
  if Not (S[1] in ['A'..'Z','a'..'z']) then Exit;
  F:=False;
  For I:=1 to Length(S) do
    begin
      if S[I]='_' then
        begin
          if F then Exit;
          F:=True;
          Continue;
        end;
      F:=False;
      if Not (S[I] in ['A'..'Z','a'..'z','0'..'9']) then Exit;
    end;
  Result:=True;
end;

Type
  EAnalyseError = class(Exception)
    Code   : integer;
    Params : string;
    Pos    : TPoint;
    Constructor Create(aCode : integer);
    Constructor CreateParams(aCode : integer; aParams : string);
    Constructor CreateFrom(aCode : integer; aPos : TPoint);
  End;

Constructor EAnalyseError.Create(aCode : integer);
Begin
  Code:=aCode;
  Pos.X:=-1;
End;

Constructor EAnalyseError.CreateParams(aCode : integer; aParams : string);
Begin
  Code:=aCode;
  Params:=aParams;
  Pos.X:=-1;
End;

Constructor EAnalyseError.CreateFrom(aCode : integer; aPos : TPoint);
Begin
  Code:=aCode;
  Pos:=aPos;
End;

Procedure EAnalyse(Code : integer);
Begin
  raise EAnalyseError.Create(Code);
End;

Procedure EAnalyseParams(Code : integer; Params : array of string);
Var
  I : integer;
  S : string;
Begin
  S:='';
  For I:=0 to High(Params) do
    Begin
      if S<>'' then S:=S+#13#10;
      S:=S+Params[I];
    End;
  raise EAnalyseError.CreateParams(Code,S);
End;

Procedure EAnalyseFrom(Code : integer; Pos : TPoint);
Begin
  raise EAnalyseError.CreateFrom(Code,Pos);
End;

//////////////////// TVHDLAnalyzer ////////////////////
Procedure TVHDLAnalyzer.AddCommand(Command : integer);
Var
  S : string;
  Procedure aError(C : integer);
  Begin
    Error(C,Line,Column,'',PChar(S),0);
    Abort;
  End;
  Procedure aCheckID;
  var P : TVHCBase;
  Begin
    P:=FCurrent.FindByName(S,VHClassSetAll,True);
    if P<>nil then
      if P.FindByName(S,VHClassSetAll,True)<>nil then
        aError(ertsIdentifierRedeclared);
  End;
  Procedure aLibrary;
  Var P : TVHCBase;
  Begin
    S:=LastStr;
    // Уже подключен?
    P:=FFile.FindItemByName(S,vcLibrary,True,True);
    if P<>nil then Exit;
    // Найти
    P:=VHDLManager.FindItemByName(S,vcLibrary,True,True);
    if P=nil then aError(ertsUndeclaredIdentifier);
    // Подключить
    FFile.AddItem(P);
  End;
  Procedure aUse;
  Var
    SP : string;
    P : TVHCBase;
  Begin
    if CompareText(LastStr,'all')<>0 then aError(ertsNotSupport);
    SP:=LastStr;
    S:=LastStr;
    // Найти библиотеку в подключенных
    P:=FFile.FindItemByName(S,vcLibrary,True,True);
    if P=nil then aError(ertsUndeclaredIdentifier);
    // Найти объект в библиотеке
    S:=SP;
    P:=P.FindByName(S,VHClassSetAll,True);
    if P=nil then aError(ertsUndeclaredIdentifier);
    // Поключить
    if FFile.FindByName(S,VHClassSetAll,False)<>nil then Exit;
    FFile.IncludeItem(P);
  End;
  Procedure aEntity;
  Begin
    S:=LastStr; FCurrent:=FFile;
    aCheckID;
    FCurrent:=TVHCEntity.Create(vcEntity,S,FFile,True);
  End;
  // Get suptype
  Procedure aGetSubType;
  Begin
    if FCurrent=nil then exit;
    S:=LastStr;
    FType:=FCurrent.FindByName(S,[vcType],False); if FType=nil then aError(ertsUndeclaredIdentifier);
  End;
  // New subtype
  Procedure aNewSubType;
  Begin
    if FCurrent=nil then exit;
    FType:=FType.Copy('',nil);
    FIndex:=0;
  End;
  // Update subtype parameters
  Procedure aSubTypeIndex;
  Var
    A : TVHCTypeArray;
    I : integer;
  Begin
    if FCurrent=nil then exit;
    if FType.BaseType<>vbArray then aError(ertsInvalidArgument);
    A:=Pointer(FType);
    if FIndex>High(A.Indexes)-Low(A.Indexes) then aError(ertsInvalidArgument);
    I:=StrToInt(LastStr);
    A.AddIndex(FIndex,A.Indexes[FIndex].SubType,StrToInt(LastStr),I);
    LastConst; // Dir
    Inc(FIndex);
    if Not A.CheckCorrect then aError(ertsInvalidArgument);
  End;
  Procedure aPortSignal;
  Var
    MT : byte;
  Begin
    MT:=LastConst;
    Repeat
      S:=LastStr;
      if S='' then Break;
      TVHCSignal.Create(S,FCurrent,FType,MT);
    Until False;
  End;
  Procedure aAcritecture;
  Begin
    S:=LastStr;
    FCurrent:=FFile.FindByName(S,[vcEntity],True);
    if FCurrent=nil then aError(ertsUndeclaredIdentifier);
    S:=LastStr; aCheckID;
    FCurrent:=TVHCArch.Create(S,FCurrent);
  End;
  Procedure aComponent;
  Begin
    S:=LastStr; aCheckID;
    FCurrent:=TVHCComponent.Create(vcComponent,S,FCurrent,False);
  End;
  Procedure aSignal;
  Begin
    Repeat
      S:=LastStr;
      if S='' then Break;
      aCheckID;
      FLastVariable:=TVHCSignal.Create(S,FCurrent,FType,3);
    Until False;
  End;
  Procedure aVariable;
  Begin
    Repeat
      S:=LastStr;
      if S='' then Break;
      aCheckID;
      FLastVariable:=TVHCVariable.Create(S,FCurrent,FType);
    Until False;
  End;
  Procedure aCheckComponent;
  Var
    P : TVHCBase;
  Begin
    P:=FFile.FindByName(FCurrent.Name,[vcEntity],True);
    if P=nil then aError(ertsUndeclaredIdentifier);
    // Check pins
    if not P.IsEqual(FCurrent) then aError(ertsIncorrectType);
  End;
  Procedure aComponent_link;
  Var P : TVHCBase;
  Begin
    S:=LastStr;
    P:=FCurrent.FindItemByName(S,vcComponent,True,True);
    if P=nil then aError(ertsUndeclaredIdentifier);
    FCurrent:=TVHCComponentMap.Create(FLabel,P);
  End;
  //////////////////// Expression ////////////////////
  Procedure aProcess;
  Var
    P : TVHCBase;
  Begin
    FCurrent:=TVHCProcess.Create('',FCurrent);
    TVHCProcess(FCurrent).AddActivity('');
    Repeat
      S:=LastStr;
      if S='' then Break;
      P:=FCurrent.FindItemByName(S,vcSignal,False,False);
      if P=nil then aError(ertsUndeclaredIdentifier);
      TVHCProcess(FCurrent).AddActivity(S);
    Until False;
  End;
  Procedure aProcessActivities;
  Begin
    TVHCProcess(FCurrent).BuildActivities(True);
  End;
  Procedure aExpression;
  Begin
    FExpression:=TVHCExpression.Create('',FCurrent);
    FCurrent:=FExpression;
  End;
  Procedure aExpressionBegin;
  Var E : TVHCExpression;
  Begin
    E:=TVHCExpression.Create('',nil);
    FExpression.PushVar(Pointer(E));
    E.Owner:=FCurrent;
    FExpression:=E;
    FCurrent:=FExpression;
  End;
  Procedure aPopExpression;
  Begin
    FExpression:=Pointer(FExpression.Owner);
    FCurrent:=FExpression;
    FExpression.PushCom(cmvhPushOper,0);
  End;
  Procedure aPushConst;
  Var
    T : TVHCType;
    V : TVHBaseTypeSet;
    P : TVHCConstant;
  Begin
    S:=LastStr;
    if S='' then aError(ertsInvalidArgument);
    P:=FFile.FindConstants(S);
    if P=nil then
      Begin
        if S[1]='"' then V:=[vbArray]
          else
        if S[1]='''' then V:=[vbEnum,vbArray]
          else V:=[vbEnum,vbInteger,vbReal];
        T:=FCurrent.FindTypeByValue(S,V,False);
        if T=nil then aError(ertsUndeclaredIdentifier);
        P:=TVHCConstant.Create('',nil,T);
        if Not P.SetValue(S) then aError(ertsIncorrectType);
        FFile.Constants.AddObject(S,P);
      End;
    FExpression.PushVar(P);
  End;
  Function  aPushValue : boolean;
  Var P : TVHCVariable;
  Begin
    Result:=False;
    S:=LastStr;
    if S='' then Exit;
    P:=Pointer(FCurrent.FindByName(S,VHClassOperand,False));
    if P=nil then aError(ertsUndeclaredIdentifier);
    FExpression.PushVar(P);
    Result:=True;
  End;
  Procedure aPushPhisParam;
  var I : int64;
  begin
    S:=LastStr;
    I:=TimeType.GetScale(S);
    if I=0 then aError(ertsUndeclaredIdentifier);
    AddString(PChar(IntToStr(I)));
    aPushConst;
  end;
  Procedure aWaitList;
  var I : integer;
  begin
    I:=0;
    While aPushValue do Inc(I);
    FExpression.PushCom(Command,I);
  end;
  ////////////////////  ////////////////////
  Procedure aCheckType;
  Begin
    if Not FType.CheckCorrect then aError(ertsIncorrectType);
  End;
  Procedure aTypeRange;
  Var S1,S2 : string;
  Begin
    S1:=LastStr; S2:=LastStr;
    S:=LastStr; aCheckID;
    FType:=TVHCTypeInteger.Create(S,FCurrent,nil);
    With TVHCTypeInteger(FType) do
      Begin
        Min:=StrToInt(S1);
        Max:=StrToInt(S2);
        Dir:=LastConst;
      End;
  End;
Begin
  try
    Case Command of
      cmvhClear   : Clear;
      cmvhClearCurrent : Begin FType:=nil; FCurrent:=nil; End;
      cmvhPopCurrent :
        Begin
          FLabel:='';
          if FCurrent<>nil then FCurrent:=FCurrent.Owner;
        End;
      cmvhLabel : FLabel:=LastStr;
      cmvhCheckCurrentName :
        Begin
          S:=LastStr;
          if CompareText(FCurrent.Name,S)<>0 then aError(ertsUndeclaredIdentifier);
        End;
      cmvhNotSupport : aError(ertsNotSupport);

      cmvhTypeIndexItem : aSubTypeIndex;
      cmvhGetSubType : aGetSubType;
      cmvhNewSubType : aNewSubType;

      cmvhLibrary : aLibrary;
      cmvhUse     : aUse;
      cmvhEntity  : aEntity;
      cmvhPortSignal : aPortSignal;
      cmvhArchitecture : aAcritecture;
      cmvhComponent : aComponent;
      cmvhSignal : aSignal;
      cmvhVariable : aVariable;

      cmvhComponent_map : aComponent_link;
      cmvhProcess       : aProcess;
      cmvhProcessActivities : aProcessActivities;
      cmvhExpression    : aExpression;
      cmvhPushConst     : aPushConst;
      cmvhPushValue     : aPushValue;
      cmvhIF,cmvhAssert,
      cmvhNEG,cmvhADD,cmvhSUB,cmvhMUL,cmvhDIV,cmvhMOD,
      cmvhSLL,cmvhSRL,cmvhSLA,cmvhSRA,cmvhROL,cmvhROR,
      cmvhCE,cmvhCNE,cmvhCG,cmvhCGE,cmvhCL,cmvhCLE,
      cmvhMOV,cmvhAND,cmvhXOR,cmvhOR : Begin AddConstant(Command); FParamCount:=2; End;
      cmvhNOT           : Begin AddConstant(Command); FParamCount:=1; End;
      cmvhIndex         : AddConstant(Command);
      cmvhOper          : FExpression.PushCom(LastConst,FParamCount);
      cmvhInitParamCount: FParamCount:=0;
      cmvhIncParam      : Inc(FParamCount);

      cmvhPushPhisParam : aPushPhisParam;
      cmvhWaitList      : aWaitList;
      cmvhMOVAfter,cmvhWait,cmvhPhisScale : FExpression.PushCom(Command,1);

      cmvhExpressionBegin : aExpressionBegin;
      cmvhPopExpression   : aPopExpression;
      cmvhWaveform        : FExpression.PushCom(cmvhWaveform,0);
      cmvhPushTarget      : FPopValue:=FExpression.GetLastVar;
      cmvhPopTarget       : FExpression.PushVar(FPopValue);

      cmvhPortMapLinkCheck: FExpression.PushCom(cmvhPortMapLinkCheck,0);

      cmvhCheckType       : aCheckType;
      cmvhTypeRange       : aTypeRange;
      cmvhTypeEnum        :
        Begin
          S:=LastStr; aCheckID;
          FType:=TVHCTypeEnum.Create(S,FCurrent,nil);
        End;
      cmvhAddEnumItem     :
        TVHCTypeEnum(FType).AddValue(LastStr);
     { TODO -oЛитвинов : Нужна проверка совместимости значения и переменной }
      cmvhPresetValue     : FLastVariable.PresetValue:=LastStr;
{      cmvhTypeArray       :
        Begin
          S:=LastStr; aCheckID;
          FType:=TVHCTypeArray.Create(S,FCurrent,nil);
        End;
      cmvhTypeIndexItem   :
        Begin
//          TVHCTypeArray(FType).AddIndex(

        End;}
      cmvhPushOper : S:=''   
    End;
  except
    on E : Exception do ErrorOnException(E);
  End;
End;

Procedure TVHDLAnalyzer.AddString(StrWord : PChar);
Var S : string;
Begin
  S:=StrWord;
  Strs.Add(S);
End;

Procedure   TVHDLAnalyzer.Error(Code, Line, Column : Integer; FileName, Param : PChar; ErrID : Integer);
Var S : string;
Begin
  if FErrors then Exit;
  Terminate;
  FErrors:=True;
  if Length(FileName)=0 then
    if Assigned(Self) then FileName:=PChar(CurrentFileName);
  if Column<0 then
    Begin Line:=Self.Line; Column:=Self.Column; End;
  Case Code of
    erTokenMismatch          : S:='Incorrect format';
    erInvalidSymbol          : S:='Incorrect format';
    erInvalidArrFile         : S:='Internal error';
    erPreprocessorError      : S:='File not found';
    ertsNotSupport           : S:='Not support';
    ertsUndeclaredIdentifier : S:='Undeclared identifier: '+Param;
    ertsIdentifierRedeclared : S:='Identifier redeclared: '+Param;
    ertsIncorrectType        : S:='Incorrect type: '+Param;
    ertsInvalidArgument      : S:='Invalid argument';
    ertsInvalidOperation     : S:='Invalid operation';
    ertsCompatibilityType    : S:=Param;
    ertsInvalidArgumentCount : S:='Invalid arguments count';
    else S:=Param;
  End;
  MessageWindow.AddEditorMessage(erError,
    S+' ('+FileName+' ['+IntToStr(Line)+','+IntToStr(Column)+'])',
    '',FileName,'',Point(-Column,Line),0);
End;

Procedure   TVHDLAnalyzer.ErrorOnException(E : Exception);
Begin
  Terminate;
  if E is EAbort then Error(ertsUser,Line,Column,'','Process aborted',-1)
    else
  if E is EAnalyseError then
    With E as EAnalyseError do Error(Code,Pos.Y,Pos.X,'',PChar(Params),-1)
  else Error(10,0,0,'',PChar(E.Message),-1);
End;

Constructor TVHDLAnalyzer.Create;
Begin
  Inherited Create(ExtractFilePath(ParamStr(0))+'vhdl.arr',True);
  VHDLAnalyzer:=Self;
End;

Destructor  TVHDLAnalyzer.Destroy;
Begin
  Inherited;
  VHDLAnalyzer:=nil;
End;

Procedure   TVHDLAnalyzer.Compile(aFile : TVHCFile);
Begin
  FFile:=aFile;
  FCurrent:=nil;
  FExpression:=nil;
  FIndex:=0;
  FType:=nil;
  FLabel:='';
  FParamCount:=0;
  FErrors:=False;
  FPopValue:=nil;
  AnalyseFromFile(FFile.FileName);
//  if Not FErrors then FFile.SaveToFile;
End;

Initialization
  VHDLWords:=TStringList.Create;
  VHDLWords.Sorted:=True;
  VHDLWords.Add('LIBRARY');
  VHDLWords.Add('USE');
  VHDLWords.Add('ARCHITECTURE');
  VHDLWords.Add('OF');
  VHDLWords.Add('IS');
  VHDLWords.Add('BEGIN');
  VHDLWords.Add('END');
  VHDLWords.Add('CONFIGURATION');
  VHDLWords.Add('ENTITY');
  VHDLWords.Add('PACKAGE');
  VHDLWords.Add('BODY');
  VHDLWords.Add('BLOCK');
  VHDLWords.Add('COMPONENT');
  VHDLWords.Add('GENERIC');
  VHDLWords.Add('MAP');
  VHDLWords.Add('PORT');
  VHDLWords.Add('POSTPONDED');
  VHDLWords.Add('PROCESS');
  VHDLWords.Add('CASE');
  VHDLWords.Add('IF');
  VHDLWords.Add('FOR');
  VHDLWords.Add('TO');
  VHDLWords.Add('DO');
  VHDLWords.Add('ELSE');
  VHDLWords.Add('LOOP');
  VHDLWords.Add('EXIT');
  VHDLWords.Add('WHEN');
  VHDLWords.Add('ELSIF');
  VHDLWords.Add('NEXT');
  VHDLWords.Add('NULL');
  VHDLWords.Add('RETURN');
  VHDLWords.Add('SIGNAL');
  VHDLWords.Add('VARIABLE');
  VHDLWords.Add('CONSTANT');
  VHDLWords.Add('ARRAY');
  VHDLWords.Add('RANGE');
  VHDLWords.Add('UNAFFECTED');
  VHDLWords.Add('AFTER');
  VHDLWords.Add('AND');
  VHDLWords.Add('OR');
  VHDLWords.Add('XOR');
  VHDLWords.Add('NOT');
  VHDLWords.Add('NAND');
  VHDLWords.Add('NOR');
  VHDLWords.Add('XNOR');
  VHDLWords.Add('WAIT');
  VHDLWords.Add('ON');
  VHDLWords.Add('OPEN');
  VHDLWords.Add('UNTIL');
Finalization
  VHDLWords.Free;

end.
