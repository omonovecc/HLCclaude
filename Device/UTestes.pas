unit UTestes;

interface

Uses
  Windows, Dialogs, SysUtils, Classes,
  SchemeModel, ContactModel, CorpusModel, UConsts, SystemPlus, UScheme,
  Modeling, UMessageWindow, MemoryExt, MemoryWizard,
  Phrase, ULanguage, EditDelay, UMath, UCorpus,
  UTestCommands, USystem, OrderedTree, IntTypes, EnvOptionsForm,
  ParserInterface, UAnalysator, ModelingSession;

Procedure LoadTestFile(aFileName    : string;
                       aManager     : TModelManager;
                       aSchemeModel : TSchemeModel;
                       aScheme      : TScheme);
Function  GetMaxTimeFromTestFile(aFileName : string; aScheme : TScheme) : TTime;
Function  GetVecTestFile        (aFileName : string; aScheme : TScheme; Var aMaxTime : TTime) : string;
Function  GetVHDLTestFile       (aFileName : string; aScheme : TScheme; Var aMaxTime : TTime) : string;

implementation

Uses
  Forms, UDeviceParameter;

Const
  ertstInvalidValue = 10000;

  cmtstNotSupport   = $110000;
  cmtstSET          = $10000;
  cmtstDIFF         = $20000;
  cmtstCHECK        = $30000;
  cmtstLOAD         = $40000;
  cmtstCMPE         = $50000;
  cmtstCMPNE        = $60000;

Type
  TItemType       = (itNone,itPin,itReg,itMem,itParam);
  TAnalyseType    = (atModeling,atVHDL,atCheck);
  TTestCompareRes = (crLess,crEqual,crGrow);
  TTestCompareSet = set of TTestCompareRes;
  TGenProc        = procedure of object;
  THandleCommand  = class;
  TTestAnalysator = class;
  TGenContainer   = class;

  PProjectInfo = ^TProjectInfo;
  TProjectInfo = record
    ProjectName,
    FileName,
    Caption        : string; // Для загрузки схемы
    Link           : integer;
  end;

  TGenContainer = class(TBase)
  protected
    Procedure   LetError(T : TMessageType; aText : string);
    procedure   Initilize;                                                           virtual;
    Procedure   OnFreeItem(Item: pointer);                                           virtual;
    Function    OnCompare(Item1, Item2: pointer):integer;                            virtual;  abstract;
  private
    Strs           : TStringList;
    OT             : TOrderedTree;
    FTA            : TTestAnalysator;
    FMaxTime       : TTime;
  public
    property Analysator : TTestAnalysator read FTA;
    property MaxTime    : TTime read FMaxTime;
    Constructor Create(TA : TTestAnalysator);
    Destructor  Destroy;                                                             override;
    Procedure   Build;                                                               virtual;  abstract;
  end;

  TVHDLContainer = class(TGenContainer)
  protected
    Function    OnCompare(Item1, Item2: pointer):integer;                            override;
  private
    LastTime : TTime;
  public
    Procedure   Build;                                                               override;
  end;

  TVECContainer = class(TGenContainer)
  protected
    Function    OnCompare(Item1, Item2: pointer):integer;                            override;
  private
    CurrentName : string;
    CurrentType : boolean;
  public
    Procedure   Build;                                                               override;
  end;

  TTestCommandInfo = record
    Name           : string;
    Command        : integer; // Номер команды
    Position       : TPoint;  // Позиция в исходном тексте
    PI             : PProjectInfo;
    Manager        : TModelManager;
    GenContainer   : TGenContainer;
    Time           : TTime;
    Severity       : TMessageType;
    Compare        : TTestCompareSet;
    Tag            : integer;
    Message        : string;
    Proc           : TGenProc;
    ProcLevel      : integer;
    ItemLevel      : integer;
    Dim            : integer;
  end;

  TTestGenerator = record
    Values           : string;
    TFrom,TTo,TPhase : TTime;
    IsFile           : boolean;
    Delays           : TCompList;
    Count            : integer;
  end;

  TTestAnalysator = class(TTextSystem)
  private
    FMaxTime       : TTime;
    FManager       : TModelManager;
    FSchemeModel   : TSchemeModel;
    FScheme        : TScheme;

    Info           : TTestCommandInfo;
    OldValue,Value : string;
    Sys            : integer;
    Item           : TObject;
    LastTime       : TTime;
    ItemType       : TItemType;
    ItemFrom,ItemTo: integer;
    Pos            : TPoint;

    GenInfo        : TTestGenerator;

    GenContainer   : TGenContainer;
    AnalyseType    : TAnalyseType;
    VHDLType       : TVHDLTestType;
  public
    property MaxTime : TTime read FMaxTime;

    Procedure   AddCommand(C : integer);                                             override;
    Procedure   AddString(StrWord : PChar);                                            override;
    Procedure   Error(Code, Line, Column : Integer; FileName, Param : PChar; ErrID : Integer); override;
    Procedure   LetError(Code,PHIndex : integer; IsStop : boolean);                  overload;
    Procedure   LetError(Code : integer; const Phrase : string; IsStop : boolean);   overload;

    Function    GetGenText : string;

    Constructor Create(aFileName    : string;
                       aManager     : TModelManager;
                       aSchemeModel : TSchemeModel;
                       aScheme      : TScheme;
                       aAType       : TAnalyseType;
                       aVHDLType    : TVHDLTestType);
    Destructor  Destroy;                                                             override;
  End;

  THandleCommand = class(TBase)
    Info           : TTestCommandInfo;

    Procedure   GetVEC(C : TVECContainer);                                           virtual;
    Procedure   GetVHDL(C : TVHDLContainer);                                         virtual;

    Constructor Create(const aInfo : TTestCommandInfo);
    Destructor  Destroy; override;
  end;

  TStopCommand = class(THandleCommand)
  protected
  private
    Procedure   OnStop;
  public
    Constructor Create(const aInfo : TTestCommandInfo);
    Destructor  Destroy; override;
  end;

  TItemCommand = class(THandleCommand)
  protected
    Item           : TObject;
    IFrom,ITo      : integer;
    Dim            : integer;
  public
    Constructor Create(const aInfo : TTestCommandInfo; aFrom,aTo : integer; aItem : TObject);
  end;

  TItemSetCommand = class(TItemCommand)
  protected
    BinValue,
    Value          : string;
    System         : integer;
    Procedure   GetVEC(C : TVECContainer);                                           override;
    Procedure   GetVHDL(C : TVHDLContainer);                                         override;
    Procedure   SetPin;
    Procedure   SetPinBit;
    Procedure   SetParam;
    Procedure   SetMem;
    Procedure   SetMemBit;
    Procedure   Error(const Text : string);
    Procedure   CheckPin;
    Procedure   CheckPinBit;
    Procedure   CheckMem;
    Procedure   CheckMemBit;
    Procedure   CheckParam;
  public
    Constructor Create(const aInfo : TTestCommandInfo; const aOldValue,aValue : string; aSystem,aFrom,aTo : integer; aItem : TObject);
    Constructor CreateVHDL(Owner : TTestAnalysator; const aInfo : TTestCommandInfo; const aOldValue : string; aSystem,aFrom,aTo : integer; aScheme : TScheme);
  end;

  TGenCommand = class(TItemCommand)
  private
    GenInfo        : TTestGenerator;
    IDelay         : integer;
    IValue         : integer;
    Delays         : TCompList;
    Sys            : integer;
    PhaseTime      : TTime;

    FileName       : string;
    Values         : TStringList;
    ValuesFile     : TextFile;

    Value          : string;
    OnNextValue    : TGenProc;

    OnStart        : TGenProc;
    Procedure   GetVEC(C : TVECContainer);                                           override;
    Procedure   GetVHDL(C : TVHDLContainer);                                         override;

    Procedure   Error(const S : string);
    Procedure   Start(aProc : TGenProc);
    Procedure   SetNext(aProc : TGenProc);
    Procedure   NextValueInc;
    Procedure   NextValueData;
    Procedure   NextValueFile;
    Procedure   SetPin;
    Procedure   SetPinBit;
    Procedure   SetMem;
    Procedure   SetMemBit;
    Procedure   RunWait;
    Function    GetNextTime : TTime;
  public
    Constructor Create(const aInfo : TTestCommandInfo; var aGenInfo : TTestGenerator; aFrom,aTo,aSys : integer; aItem : TObject);
    Constructor CreateVHDL(Owner : TTestAnalysator; const aInfo : TTestCommandInfo; var aGenInfo : TTestGenerator; aFrom,aTo,aSys : integer; aScheme : TScheme);
    Destructor  Destroy;                                                              override;
  end;

  TMemoryCommand = class(THandleCommand)
  private
    BinValue,
    Value          : string;
    System,
    Addr,
    Size           : integer;
    Corpus         : TCorpusModel;
    Memory         : TMemory;
    Procedure LoadMemory;
    Procedure CMPE;
    Procedure CMPNE;
  public
    Constructor Create(const aInfo : TTestCommandInfo; const aValue : string; aSystem : integer; aCorpus : TCorpusModel);
  end;

Function CompareToStr(const S : TTestCompareSet) : string;
begin
  if crLess in S then Result:='<' else Result:='';
  if crGrow in S then
    begin
      if Result='' then Result:='>'
        else Result:='/=';
    end
  else Result:='';
  if crEqual in S then Result:=Result+'=';
end;

Function SeverityToStr(const T : TMessageType) : string;
begin
  Case T of
    erWarning  : Result:='warning';
    erError    : Result:='error';
    erRTError  : Result:='error';
    else         Result:='message';
  end;
end;

//////////////////// TGenContainer ////////////////////
Procedure   TGenContainer.LetError(T : TMessageType; aText : string);
begin
  MessageWindow.AddStrMessage(T,aText,0);
end;

Procedure   TGenContainer.Initilize;
begin
end;

Procedure   TGenContainer.OnFreeItem(Item: pointer);
begin
  TObject(Item).Free;
end;

Constructor TGenContainer.Create;
begin
  Inherited Create;
  Strs:=TStringList.Create;
  FTA:=TA;
  FMaxTime:=TA.FMaxTime;
  OT:=TOrderedTree.Create;
  OT.OnCompare:=OnCompare;
  OT.OnFreeItem:=OnFreeItem;
end;

Destructor  TGenContainer.Destroy;
begin
  Strs.Free;
  OT.Free;
  Inherited;
end;

//////////////////// TVHDLContainer ////////////////////
Function    TVHDLContainer.OnCompare(Item1, Item2: pointer):integer;
var
  I1 : THandleCommand absolute Item1;
  I2 : THandleCommand absolute Item2;
begin
  Result:=Sign(I2.Info.Time-I1.Info.Time);
end;

Procedure   TVHDLContainer.Build;
Var P : THandleCommand;
begin
  While Not OT.Empty do
    begin
      P:=OT.Get;
      P.GetVHDL(Self);
    end;
end;

//////////////////// TVECContainer ////////////////////
Function    TVECContainer.OnCompare(Item1, Item2: pointer):integer;
var
  I1 : THandleCommand absolute Item1;
  I2 : THandleCommand absolute Item2;
begin
  Result:=CompareText(I2.Info.Name,I1.Info.Name);
  if Result<>0 then exit;

  Result:=I1.Info.Command-I2.Info.Command;
  if Result<>0 then exit;

  if Result=0 then
    Result:=Sign(I2.Info.Time-I1.Info.Time);
end;

Procedure   TVECContainer.Build;
Var P : THandleCommand;
begin
  While Not OT.Empty do
    begin
      P:=OT.Get;
      P.GetVEC(Self);
    end;
end;

/////////////////// THandleCommand //////////////////////////
Constructor THandleCommand.Create(const aInfo : TTestCommandInfo);
begin
  Inherited Create;
  Info:=aInfo;
  Inc(Info.PI.Link);
end;

Destructor  THandleCommand.Destroy;
begin
  Dec(Info.PI.Link);
  if Info.PI.Link=0 then FreeMem(Info.PI);
  inherited;
end;

Procedure   THandleCommand.GetVEC(C : TVECContainer);
begin
end;

Procedure   THandleCommand.GetVHDL(C : TVHDLContainer);
begin
end;

//////////////////// TStopCommand ////////////////////
Procedure   TStopCommand.OnStop;
begin
  StopModeling:=True;
  Free;
end;

Constructor TStopCommand.Create(const aInfo : TTestCommandInfo);
begin
  inherited Create(aInfo);
  aInfo.Manager.AddOwnerless(OnStop,aInfo.Time,lvCheckTest);
end;

Destructor  TStopCommand.Destroy;
begin
  inherited;
end;
//////////////////// TItemCommand ////////////////////
Constructor TItemCommand.Create;
begin
  Inherited Create(aInfo);
  IFrom :=aFrom;
  ITo   :=aTo;
  Item  :=aItem;
end;

//////////////////// TItemSetCommand ////////////////////
Procedure   TItemSetCommand.GetVEC(C : TVECContainer);
var
  S : string;
  F : boolean;
begin
  try
    if ((@Info.Proc<>@TItemSetCommand.SetPin) and (@Info.Proc<>@TItemSetCommand.CheckPin)) then
      C.LetError(erWarning,Ph(pherIgnoreCommand));

    F:=@Info.Proc=@TItemSetCommand.SetPin;
    if (CompareText(C.CurrentName,Info.Name)<>0) or (C.CurrentType<>F) then
      begin
        C.CurrentName:=Info.Name; C.CurrentType:=F;
        if C.Strs.Count>0 then C.Strs.Add(';');
        if F then S:='INPUTS ' else S:='OUTPUTS ';
        S:=S+StrToID(Info.Name);
        if flVHDLVECType=tvtScheme then
          if Info.Dim>1 then S:=S+'['+IntToStr(Info.Dim-1)+'..0]';
        C.Strs.Add(S+'\Bin;');
        C.Strs.Add('PATTERN');
      end;
    if F then
      C.Strs.Add(SetLenStr(CompToStr(Info.Time)+'>',25,False)+BinValue)
    else
      C.Strs.Add(SetLenStr(CompToStr(Info.Time)+'>=',25,False)+BinValue);
  finally Free; end;
end;

Procedure   TItemSetCommand.GetVHDL(C : TVHDLContainer);
var
  S : string;
  CC : char;
begin
  try
    if C.LastTime<>Info.Time then
      begin
        C.Strs.Add('    wait for '+DelayToStr(Info.Time-C.LastTime)+';');
        C.Strs.Add('    -- Time is '+DelayToStr(Info.Time));
        C.LastTime:=Info.Time;
      end;
    if Length(BinValue)=1 then CC:='''' else CC:='"';
    if @Info.Proc=@TItemSetCommand.SetPin then
      C.Strs.Add('    '+Info.Name+'<='+CC+BinValue+CC+';')
    else
      begin
        S:=Info.Name+CompareToStr(Info.Compare);
        C.Strs.Add('    assert '+'('+S+CC+BinValue+CC+')');
        if Info.Message='' then
          S:=Ph(pherNotEqual)+' '+S+''''+BinValue+''''
        else
          S:=Info.Message;
        C.Strs.Add('      report "'+S+'"');
        C.Strs.Add('      severity '+UpperCase(SeverityToStr(Info.Severity))+';');
      end;
  finally Free; end;
end;

Constructor TItemSetCommand.Create;
begin
  Inherited Create(aInfo,aFrom,aTo,aItem);
  Value :=aOldValue;
  System:=aSystem;
  if Item is TContactModel then
    begin
      if IFrom=-1 then
        begin
          BinValue:=Copy(RepChar('0',TContactModel(Item).Dimension-Length(aValue))+aValue,1,TContactModel(Item).Dimension);
          if Info.Command=0 then Info.Proc:=SetPin
            else Info.Proc:=CheckPin;
        end
      else
        begin
          if aValue='' then BinValue:='0'
            else BinValue:=aValue[1];
          if Info.Command=0 then Info.Proc:=SetPinBit
            else Info.Proc:=CheckPinBit;
        end;
    end else
  if Item is TDeviceParameter then
    begin
      if Info.Command=0 then Info.Proc:=SetParam
        else Info.Proc:=CheckParam;
    end
  else
    begin
      if ITo=-1 then
        begin
          BinValue:=Copy(RepChar('0',TMemory(Item).BitPerWord-Length(aValue))+aValue,1,TMemory(Item).BitPerWord);
          if Info.Command=0 then Info.Proc:=SetMem
            else Info.Proc:=CheckMem;
        end
      else
        begin
          if aValue='' then BinValue:='0' else BinValue:=aValue[1];
          if Info.Command=0 then Info.Proc:=SetMemBit
            else Info.Proc:=CheckMemBit;
        end;
    end;
  if Info.Command=0 then Info.ProcLevel:=lvSetTest
    else Info.ProcLevel:=lvCheckTest;
  if Assigned(Info.Manager) then Info.Manager.AddOwnerless(Info.Proc,Info.Time,Info.ProcLevel);
  if Info.Command>0 then Info.Tag:=Info.Command-2;
end;

Constructor TItemSetCommand.CreateVHDL;
var P : TContact;
begin
  Inherited Create(aInfo,0,0,nil);
  Value :=aOldValue;
  System:=aSystem;

  if (Info.ItemLevel<>1) or (aFrom>=0) or (aTo>=0) or ((Owner.VHDLType=tftVEC) and  (Info.Command=1)and(Info.Compare<>[crEqual])) then
    Owner.Error(ertsUser,Info.Position.y,Info.Position.x,'',PChar(Ph(pherIgnoreCommand)),0);
  aScheme.GetContactByName(Info.Name,P);
  if Not Assigned(P) then
    Owner.Error(ertsUser,Info.Position.y,Info.Position.x,'',PChar(Ph(pherIgnoreCommand)),0);
  if P<>nil then Info.Dim:=P.Dimension;

  BinValue:=Copy(RepChar('0',Info.Dim-Length(Value))+Value,1,Info.Dim);
  if Info.Command=0 then Info.Proc:=SetPin
    else Info.Proc:=CheckPin;
  if Info.Command=0 then Info.ProcLevel:=lvSetTest
    else Info.ProcLevel:=lvCheckTest;
  if Info.Command>0 then Info.Tag:=Info.Command-2;
end;

Procedure   TItemSetCommand.SetPin;
begin
  TContactModel(Item).SetValueBy(PChar(BinValue));
  Free;
end;

Procedure   TItemSetCommand.SetPinBit;
begin
  TContactModel(Item).SetBitValueBy(IFrom,BinValue[1]);
  Free;
end;

Procedure   TItemSetCommand.SetParam;
begin
  TDeviceParameter(Item).SetParamAsText(Value,BinValue);
  Free;
end;

Procedure   TItemSetCommand.SetMem;
begin
  TMemory(Item).WriteStr(Max(IFrom,0)*TMemory(Item).BitPerWord,1,PChar(Value));
  Free;
end;

Procedure   TItemSetCommand.SetMemBit;
begin
  TMemory(Item).WriteStr(Max(IFrom,0)*TMemory(Item).BitPerWord+ITo,TMemory(Item).BitPerWord,PChar(BinValue));
  Free;
end;

Procedure   TItemSetCommand.Error(const Text : string);
var
  P : TObject;
  S : string;
begin
  if Item is TContactModel then
    begin
      P:=TContactModel(Item).Master;
      if P is TCorpusModel then P:=TCorpusModel(P).Master;
    end else P:=Item;
  if Info.Message='' then
    S:=Ph(pherNotEqual)+' '+Format(Text+' ['+DelayToStrDelayPoint(Session.ModelManager.Time,True)+']',[CompareToStr(Info.Compare)])
  else
    S:=Info.Message;
  MessageWindow.AddDebugMessage(Info.Severity,
    S,Info.PI.ProjectName, Info.PI.FileName, Info.PI.Caption, Info.Position,
    Session.ModelManager.Time, P, 14);
//  if Info.Severity in [erError,erRTError] then StopModeling:=True;
end;

Procedure   TItemSetCommand.CheckPin;
begin
  if not (TTestCompareRes(StrIComp(TContactModel(Item).Value,PChar(BinValue))+1) in Info.Compare) then
    Error(TContactModel(Item).Name+':'+SystemExchangeSilence(TContactModel(Item).Value,2,System)+'%s'+Value);
  Free;
end;

Procedure   TItemSetCommand.CheckPinBit;
var S : string;
begin
  With TContactModel(Item) do
    S:=Value[Dimension-Max(IFrom,0)+1];
  if not (TTestCompareRes(CompareText( S,BinValue)+1) in Info.Compare) then
    Error(TContactModel(Item).Name+'['+IntToStr(Max(IFrom,0))+']:'+SystemExchangeSilence(TContactModel(Item).Value,2,System)+'%s'+Value);
  Free;
end;

Procedure   TItemSetCommand.CheckParam;
var S : string;
begin
  S:=TDeviceParameter(Item).GetParamAsText;
  if CompareText(S,BinValue)<>0 then
    Error(TDeviceParameter(Item).Caption+'='+S+'%s'+Value);
  Free;
end;

Procedure   TItemSetCommand.CheckMem;
var
  I : integer;
  S : string;
begin
  I:=TMemory(Item).BitPerWord; SetLength(S,I);
  TMemory(Item).ReadStr(Max(IFrom,0)*TMemory(Item).BitPerWord,I,PChar(S));
  if not (TTestCompareRes(CompareText(S,BinValue)+1) in Info.Compare) then
    Error(TMemory(Item).Name+'['+IntToStr(Max(IFrom,0))+']='+
      SystemExchange(S,2,System)+'%s'+Value);
  Free;
end;

Procedure   TItemSetCommand.CheckMemBit;
var
  S : string;
begin
  SetLength(S,1);
  TMemory(Item).ReadStr(Max(IFrom,0)*TMemory(Item).BitPerWord+iTo,1,PChar(S));
  if not (TTestCompareRes(CompareText(S,BinValue)+1) in Info.Compare) then
    Error(TMemory(Item).Name+'['+IntToStr(Max(IFrom,0))+':'+IntToStr(ITo)+']='+
      SystemExchange(S,2,System)+'%s'+Value);
  Free;
end;

{Procedure TItemSetCommand.CheckValue;
Var S : string;
Begin
  S:='';
  While Contact.Value<>S do
    if Not InputQuery('Input value '+Contact.Value,'Value',S) then Exit;
End;
}

//////////////////// TGenCommand ////////////////////
Constructor TGenCommand.Create;
var
  I : integer;
  S : string;
begin
  Inherited Create(aInfo,aFrom,aTo,aItem);
  GenInfo:=aGenInfo;
  PhaseTime:=GenInfo.TPhase;
  Delays:=GenInfo.Delays;
  aGenInfo.Delays:=nil;
  IDelay:=-1;
  Sys:=aSys;
  if Item is TContactModel then
    begin
      if IFrom=-1 then
        begin
          Dim:=TContactModel(Item).Dimension;
          Start(SetPin);
        end
      else
        begin
          Dim:=1;
          Start(SetPinBit);
        end;
    end
  else
    begin
      if ITo=-1 then
        begin
          Dim:=TMemory(Item).BitPerWord;
          Start(SetMem);
        end
      else
        begin
          Dim:=1;
          Start(SetMem);
        end;
    end;
  if GenInfo.IsFile then
    begin
      FileName:=GenInfo.Values;
      OnNextValue:=NextValueFile;
      try
        IOResult;
        AssignFile(ValuesFile,FileName);
        if IOResult<>0 then Abort;
        {$I-} Reset(ValuesFile);
        if IOResult<>0 then Abort;
      except
        IOResult;
        Error(Format(Ph(pherFileNotRead),[FileName]));
        FileName:='';
        Abort;
      end;
    end
  else
    begin
      OnNextValue:=NextValueData;
      IValue:=-1;
      Values:=TStringList.Create;
      Values.Text:=GenInfo.Values;

      For I:=0 to Values.Count-1 do
        begin
          S:=Values[I];
          Values[I]:=Copy(RepChar('0',Dim-Length(S))+S,1,Dim);
        end;
      if Values.Count=0 then
        begin
          Value:=RepChar('1',Dim);
          OnNextValue:=NextValueInc;
        end;
    end;
  GenInfo.Values:='';
end;

Constructor TGenCommand.CreateVHDL;
var
  I : integer;
  S : string;
  P : TContact;
begin
  Inherited Create(aInfo,aFrom,aTo,nil);
  GenInfo:=aGenInfo;
  Delays:=GenInfo.Delays;
  aGenInfo.Delays:=nil;
  Info.GenContainer:=Owner.GenContainer;
  IDelay:=-1;
  Sys:=aSys;

  if (Info.ItemLevel<>1) or (aFrom>=0) or (aTo>=0) then
    Owner.Error(ertsUser,Info.Position.y,Info.Position.x,'',PChar(Ph(pherIgnoreCommand)),0);

  aScheme.GetContactByName(Info.Name,P);
  if Not Assigned(P) then
    Owner.Error(ertsUser,Info.Position.y,Info.Position.x,'',PChar(Ph(pherIgnoreCommand)),0);
  if P<>nil then
    begin
      Dim:=P.Dimension;
      Info.Dim:=Dim;
    end
  else Dim:=Info.Dim;

  if GenInfo.IsFile then
    begin
      FileName:=GenInfo.Values;
      OnNextValue:=NextValueFile;
      try
        IOResult;
        AssignFile(ValuesFile,FileName);
        if IOResult<>0 then Abort;
        {$I-} Reset(ValuesFile);
        if IOResult<>0 then Abort;
      except
        IOResult;
        Error(Format(Ph(pherFileNotRead),[FileName]));
        FileName:='';
        Fail;
      end;
    end
  else
    begin
      OnNextValue:=NextValueData;
      IValue:=-1;
      Values:=TStringList.Create;
      Values.Text:=GenInfo.Values;

      For I:=0 to Values.Count-1 do
        begin
          S:=Values[I];
          Values[I]:=Copy(RepChar('0',Dim-Length(S))+S,1,Dim);
        end;
      if Values.Count=0 then
        begin
          Value:=RepChar('1',Dim);
          OnNextValue:=NextValueInc;
        end;
    end;
  GenInfo.Values:='';
  Info.Time:=GenInfo.TFrom;
end;

Destructor  TGenCommand.Destroy;
begin
  if GenInfo.IsFile and (FileName<>'') then
    try CloseFile(ValuesFile);
    except end
  else
    Values.Free;
  GenInfo.Delays.Free;
  Inherited;
end;

Procedure   TGenCommand.Start(aProc : TGenProc);
begin
  OnStart:=aProc;
  Info.Manager.AddOwnerless(RunWait,GenInfo.TFrom,lvSetTest);
end;

Procedure   TGenCommand.RunWait;
var T : TTime;
begin
  try T:=GetNextTime;
  except exit; end;
  if T<PhaseTime then
    begin
      PhaseTime:=PhaseTime-T;
      Info.Manager.AddOwnerless(RunWait,PhaseTime,lvSetTest);
    end
  else
    begin
      T:=T-PhaseTime;
      Info.Manager.AddOwnerless(OnStart,T,lvSetTest);
    end;
end;

Procedure   TGenCommand.GetVEC(C : TVECContainer);
var S : string;
begin
  if (@Info.Proc<>@TItemSetCommand.SetPin) then
    C.LetError(erWarning,Ph(pherIgnoreCommand));

  if CompareText(C.CurrentName,Info.Name)<>0 then
    begin
      C.CurrentName:=Info.Name;
      C.Strs.Add(';');
      S:='INPUTS ';
      S:=S+StrToID(Info.Name);
      if flVHDLVECType=tvtScheme then
        if Dim>1 then S:=S+'['+IntToStr(Dim-1)+'..0]';
      C.Strs.Add(S+'\Bin;');
      C.Strs.Add('PATTERN');
    end;
  OnNextValue;
  C.Strs.Add(SetLenStr(CompToStr(Info.Time)+'>',25,False)+Value);
  SetNext(nil);
end;

Procedure   TGenCommand.GetVHDL(C : TVHDLContainer);
var CC : char;
begin
  if C.LastTime<>Info.Time then
    begin
      C.Strs.Add('    wait for '+DelayToStr(Info.Time-C.LastTime)+';');
      C.Strs.Add('    -- Time is '+DelayToStr(Info.Time));
      C.LastTime:=Info.Time;
    end;
  OnNextValue;
  if Length(Value)=1 then CC:='''' else CC:='"';
  C.Strs.Add('    '+Info.Name+'<='+CC+Value+CC+';');
  SetNext(nil);
end;

Procedure   TGenCommand.Error(const S : string);
var
  P : TObject;
begin
  if Item is TContactModel then
    begin
      P:=TContactModel(Item).Master;
      if P is TCorpusModel then P:=TCorpusModel(P).Master;
    end else P:=Item;
  MessageWindow.AddDebugMessage(Info.Severity,
    S,Info.PI.ProjectName, Info.PI.FileName, Info.PI.Caption, Info.Position,
    Session.ModelManager.Time, P, 14);
  StopModeling:=True;
end;

Function    TGenCommand.GetNextTime : TTime;
begin
  if GenInfo.Count>=0 then
    begin
      if GenInfo.Count>0 then Dec(GenInfo.Count)
        else begin Free; abort; end;
    end;
  if Delays.Count>0 then
    begin
      Inc(IDelay);
      if IDelay>=Delays.Count then IDelay:=0;
      Result:=Delays.Comps[IDelay];
    end
  else Result:=1;
  if Assigned(Info.Manager) then
    begin
      if GenInfo.TTo>=0 then
        if Result+Info.Manager.Time>GenInfo.TTo then begin Free; abort; end;
    end
  else
    begin
      Info.Time:=Info.Time+Result;
      if GenInfo.TTo>=0 then
        begin
          if Info.Time>GenInfo.TTo then begin Free; abort; end;
        end
      else
        if Info.Time>Info.GenContainer.MaxTime then begin Free; abort; end;
    end;
end;

Procedure   TGenCommand.SetNext(aProc : TGenProc);
var T : TTime;
begin
  try T:=GetNextTime;
  except exit; end;
  if Assigned(Info.Manager) then
    Info.Manager.AddOwnerless(aProc,T,lvSetTest)
  else
    Info.GenContainer.OT.Add(Self);
end;

Procedure   TGenCommand.NextValueInc;
begin
  IncStr(PChar(Value),Dim);
end;

Procedure   TGenCommand.NextValueData;
begin
  Inc(IValue);
  if IValue>=Values.Count then IValue:=0;
  Value:=Values[IValue];
end;

Procedure   TGenCommand.NextValueFile;
begin
  try
    if EOF(ValuesFile) then
      begin
        CloseFile(ValuesFile);
        Reset(ValuesFile);
      end;
    Readln(ValuesFile,Value);
  except
    Error(Format(Ph(pherFileNotRead),[FileName]));
    Free; exit;
  end;
  try
    // Convert value
    if Sys<>2 then
      Value:=SystemExchange(Value,Sys,2);
    if Not ValidValue(Value) then Abort;
    Value:=Copy(RepChar('0',Dim-Length(Value))+Value,1,Dim);
  except
    Error(Format(Ph(pherInvalidValue),[Value]));
//    Error(Format(Ph(pherContactNotFound),[Value]));
    Free; exit;
  end;
end;

Procedure   TGenCommand.SetPin;
begin
  OnNextValue;
  TContactModel(Item).SetValueBy(PChar(Value));
  SetNext(Self.SetPin);
end;

Procedure   TGenCommand.SetPinBit;
begin
  OnNextValue;
  TContactModel(Item).SetBitValueBy(Max(IFrom,0),Value[1]);
  SetNext(Self.SetPinBit);
end;

Procedure   TGenCommand.SetMem;
begin
  OnNextValue;
  TMemory(Item).WriteStr(Max(IFrom,0)*TMemory(Item).BitPerWord,1,PChar(Value));
  SetNext(Self.SetMem);
end;

Procedure   TGenCommand.SetMemBit;
begin
  OnNextValue;
  TMemory(Item).WriteStr(Max(IFrom,0)*TMemory(Item).BitPerWord+ITo,TMemory(Item).BitPerWord,PChar(Value));
  SetNext(Self.SetMemBit);
end;

//////////////////// TMemoryCommand ////////////////////
procedure TMemoryCommand.LoadMemory;
begin
  try
    try Memory.LoadFromFile(PChar(Value));
    finally
      Free;
    end;
  except end;
end;

procedure TMemoryCommand.CMPE;
var V: string;
begin
  SetLength(V,Size);
  FillChar(V[1],Size,0);
  Memory.ReadStr(Addr,Size,PChar(V));
  if CompareText(BinValue,V)=0 then
    begin
      V:=Format(Ph(pherEqualMemory),
        [Addr, Size, SystemExchangeSilence(V,2,System), BinValue, Round(Corpus.Manager.Time)]);
      MessageWindow.AddDebugMessage(erWarning, V, Info.PI.ProjectName, Info.PI.FileName, Info.PI.Caption,
        Info.Position, Corpus.Manager.Time, Corpus.Owner, 16);
    end;
  Free;
end;

procedure TMemoryCommand.CMPNE;
var v: string;
begin
  SetLength(V,Size);
  FillChar(V[1],Size,0);
  Memory.ReadStr(Addr,Size,PChar(V));
  if CompareText(BinValue,V)=0 then
    begin
      V:=Format(Ph(pherNotEqualMemory),
        [Addr, Size, SystemExchangeSilence(V,2,System), BinValue, Round(Corpus.Manager.Time)]);
      MessageWindow.AddDebugMessage(erWarning, V, Info.PI.ProjectName, Info.PI.FileName, Info.PI.Caption,
        Info.Position,Corpus.Manager.Time, Corpus.Owner, 17);
    end;
  Free;
end;

Constructor TMemoryCommand.Create(const aInfo : TTestCommandInfo; const aValue : string; aSystem : integer; aCorpus : TCorpusModel);
  Procedure aError;
  begin
    Corpus.Error(erError, Ph(pherDeviceHasNoMemory)+' '+Value, -1, nil);
    Abort;
  end;
begin
  Inherited Create(aInfo);
  Corpus:=aCorpus;
  if not (Corpus is TDLLLinker) then aError;
  With TDLLLinker(Corpus) do
    begin
      if not Assigned(Mems) then aError;
      if Mems.Count=0 then aError;
      Self.Memory:=Mems[0];
    end;

  Value:=aValue; System:=aSystem;
  if Info.Command<>cmtstLOAD then
    begin
      BinValue:=SystemExchange(aValue,System,2);

      if Length(Value)>Memory.BitSize then
        Value:=Copy(value,length(value)-Memory.BitSize+1,high(integer))
      else
        if Length(Value)<Memory.BitSize then
          Value:=RepChar('0',Memory.BitSize-length(Value))+Value;
    end
  else
    Value:=SetRelativePath(ExtractFilePath(Corpus.OwnerProjectName),Value);

  Case Info.Command of
    cmtstLOAD  : Info.Manager.AddOwnerless(LoadMemory,Info.Time,lvSetTest);
    cmtstCMPE  : Info.Manager.AddOwnerless(CMPE      ,Info.Time,lvCheckTest);
    cmtstCMPNE : Info.Manager.AddOwnerless(CMPNE     ,Info.Time,lvCheckTest);
  end;
end;

///////////////// TTestAnalysator ///////////////////
Function  FindMemoryFromDLL(DL : TDLLLinker; const Name : string; MC : TMemoryClassSet) : TMemory;
var I : integer;
begin
  For I:=0 to DL.Mems.Count-1 do
    begin
      Result:=DL.Mems[I];
      if Result.Options.MemClass in MC then 
        if CompareText(Result.Name,Name)=0 then Exit;
    end;
  Result:=nil;
end;

Procedure TTestAnalysator.AddString(StrWord : PChar);
var I : integer;
begin
  I:=Length(StrWord);
  if I>1 then
    if (StrWord[0]='"') and (StrWord[I-1]='"') then
      begin
        Strs.Add(Copy(StrWord,2,I-2));
        Exit;
      end;
  Strs.Add(StrWord);
end;

Procedure   TTestAnalysator.AddCommand(C : integer);
Var
  I : integer;
  T,TT : int64;
  P : pointer;
  S : string;
  Function aFindItem : TObject;
  var
    I : integer;
    S : string;
    Corpus : TCorpusModel;
  begin
    Info.ItemLevel:=Strs.Count;
    Info.Name:='';
    For I:=0 to Strs.Count-1 do
      Info.Name:=Info.Name+'.'+Strs[I];
    if Info.Name<>'' then Delete(Info.Name,1,1);

    Result:=nil;
{    Case AnalyseType of
      atVHDL :
        begin
          S:=Strs[0];
          if Strs.Count=1 then
            begin
              if Not (ItemType in [itNone,itPIN]) then
                LetError(ertsUser,Format(Ph(pherInvalidValue),[S]),True);
              Result:=FScheme.FindContactByName(S);
            end
          else
            LetError(ertsUser,Format(Ph(pherIncorrectName),[S]),True);
        end;
      atModeling :}
      if AnalyseType=atModeling then
        begin
          S:=Strs[0];
          if Strs.Count=1 then
            begin
              if Not (ItemType in [itNone,itPIN]) then
                LetError(ertsUser,Format(Ph(pherInvalidValue),[S]),True);
              Result:=FSchemeModel.FindInOutByName(S);
              if Result=nil then
                Result:=FSchemeModel.FindCorpusByName(S);
              if (Result = nil) then
                LetError(ertsUser,Format(Ph(pherContactNotFound),[S]),True);
            end
          else
            begin
              Corpus:=FSchemeModel.FindCorpusByName(S);
              if not Assigned(Corpus) then
                LetError(ertsUser,Format(Ph(pherInvalidValue),[S]),True);
              For I:=1 to Strs.Count-2 do
                begin
                  if Corpus.Principical then
                    LetError(ertsUser,Format(Ph(pherInvalidValue),[Strs[I-1]]),True);
                  Corpus := Corpus.Owner.FindCorpusByID(Corpus.ID);
                  if Not Assigned(Corpus) then
                    LetError(ertsUser,Format(Ph(pherInvalidValue),[Strs[I]]),True);
                end;
              S:=Strs[Strs.Count-1];
              Case ItemType of
                itNone :
                  begin
                    Result:=Corpus.FindContactPerName(PChar(S));
                    if Assigned(Result) then Exit;
                    if not (TObject(Corpus) is TDLLLinker) then
                      LetError(ertsUser,Format(Ph(pherInvalidValue),[S]),True);

                    Result:=FindMemoryFromDLL(Pointer(Corpus),S,[mcRegister, mcFlag, mcBit]);
                    if Assigned(Result) then Exit;
                    Result:=FindMemoryFromDLL(Pointer(Corpus),S,[mcMemory]);
                    if Assigned(Result) then Exit;
                    Result:=Corpus.Parameters.ParamsByName[S];
                  end;
                itPIN : Result:=Corpus.FindContactPerName(PChar(S));
                itREG : Result:=FindMemoryFromDLL(Pointer(Corpus),S,[mcRegister, mcFlag, mcBit]);
                itMEM : Result:=FindMemoryFromDLL(Pointer(Corpus),S,[mcMemory]);
                itParam : Result:=Corpus.Parameters.ParamsByName[S];
              end;
            end;
        end
      else
      if AnalyseType=atVHDL then
        begin
          if (Strs.Count=1) and (ItemType in [itNone,itPIN]) and (FScheme<>nil) then
            begin
              S:=Strs[0];
              Result:=FScheme.FindContactByName(S);
              if Result<>nil then
                begin
                  Info.Dim:=TContact(Result).Dimension;
                  Result:=nil; exit;
                end;
            end;
        end
      else exit;
//    end;
    if Not Assigned(Result) then
      LetError(ertsUser,Format(Ph(pherInvalidValue)+' ('+Info.Name+')',[S]),True);
  end;
  Procedure aCheckFrom;
  var S : string;
  begin
    try
//      S:=LastStr;
      ItemFrom:=BinStrToInt(Value);
      if ItemFrom<0 then Abort;
      if Assigned(Item) then
        if Item is TContactModel then
          begin
             if ItemFrom>=TContactModel(Item).Dimension then Abort;
          end else
        if Item is TMemory then
          begin
            if ItemFrom>=TMemory(Item).BitSize div TMemory(Item).BitPerWord then Abort;
          end else Abort;
    except LetError(ertsUser,Format(Ph(pherInvalidValue),[S]),True); end;
  end;
  Procedure aCheckTo;
  var S : string;
  begin
    try
//      S:=LastStr;
      ItemTo:=StrToInt(Value);
      if ItemTo<0 then Abort;
      if Item is TMemory then
        begin
          if ItemFrom>=TMemory(Item).BitPerWord then Abort;
        end else Abort;
    except LetError(ertsUser,Format(Ph(pherInvalidValue),[S]),True); end;
  end;
  Function aValidValue(var S : string) : boolean;
  var I : integer;
  begin
    Result:=False;
    S:=UpperCase(S);
    For I:=1 to Length(S) do
      if Not (S[I] in ['0','1','Z','z']) then Exit;
    Result:=True;
  end;
Begin
  try
    Case C of
      cmtstClear      : Clear;
      cmtstNotSupport : LetError(ertsNotSupport,-1,True);
      cmtstGetValue   : begin Value:=LastStr; OldValue:=Value; end;
      cmtstSetSys     :
        try
          S:=LastStr;
          if Length(S)=1 then
            Case LowerCase(S)[1] of
              'c','s' : Sys:=256;
              'd'     : Sys:=10;
              'h','x' : Sys:=16;
              else Sys:=StrToInt(S);
            end
          else Sys:=StrToInt(S);
        except LetError(ertstInvalidValue,S,True); end;
      cmtstCheckValue :
        begin
          // Convert value
          if Sys<>2 then
            try Value:=SystemExchange(Value,Sys,2);
            except
              LetError(ertstInvalidValue,Value, True);
            End;
          if Not aValidValue(Value) then
          begin
            LetError(ertsUser,Format(Ph(pherInvalidValue),[Value]), True);
          end;
        end;
      cmtstSetItemType:
        begin
          S:=UpperCase(LastStr);
          if S='PIN' then ItemType:=itPin
            else
          if S='REG' then ItemType:=itReg
            else
          if S='MEM' then ItemType:=itMem
            else
          if S='PARAM' then ItemType:=itParam
            else LetError(ertstInvalidValue,S,True);
        end;
      cmtstGetItem    : begin Item:=aFindItem; ItemFrom:=-1; end;
      cmtstGetItemFrom : aCheckFrom;
      cmtstGetItemTo   : aCheckTo;
      cmtstMessageType :
        begin
          S:=LastStr; I:=0;
          if CompareText(S,'ERROR')=0 then I:=1
            else
          if CompareText(S,'FATAL')=0 then I:=1
            else
          if CompareText(S,'MESSAGE')=0 then I:=3
            else
          if CompareText(S,'WARNING')=0 then I:=0
            else LetError(ertstInvalidValue,S,True);
          AddConstant(I);
        end;
      cmtstCompare     :
        Case LastConst of
           1 : Include(Info.Compare,crLess);
           2 : Include(Info.Compare,crEqual);
           3 : Include(Info.Compare,crGrow);
           4 : begin Include(Info.Compare,crLess);  Include(Info.Compare,crGrow);  end;
           5 : begin Include(Info.Compare,crLess);  Include(Info.Compare,crEqual); end;
           6 : begin Include(Info.Compare,crEqual); Include(Info.Compare,crGrow);  end;
           else LetError(ertsNotSupport,-1,True);
        end;
      cmtstLetTime :
        Begin
          I:=LastConst;
          if I>0 then LastConst;
          T:=1;
          While I>1 do
            Begin T:=T*1000; Dec(I); End;
          try
            S:=LastStr;
            T:=Trunc(StrToComp(S)*T);
          except LetError(ertstInvalidValue,S,True); End;
          LastTime:=Info.Time;
          Info.Time:=T;
          if T>FMaxTime then FMaxTime:=T;
//          if FMaxTime > Options.TimeLimit then Options.TimeLimit := FMaxTime;
        End;
      // Contact command
      cmtstSavePos : begin Pos:=Position; Pos.X:=-Pos.X; end;
      cmtstAddTestContact :
        begin
          Info.Command:=LastConst;
          Info.Position:=Pos;
          if AnalyseType=atModeling then
            if not ( (Item is TContactModel) or (Item is TMemory) or (Item is TDeviceParameter) ) then
              LetError(ertstInvalidValue,Info.Name,True);
          if AnalyseType<>atCheck then
            begin
              if AnalyseType=atVHDL then
                P:=TItemSetCommand.CreateVHDL(Self,Info,Value,Sys,ItemFrom,ItemTo,FScheme)
              else
                P:=TItemSetCommand.Create(Info,OldValue,Value,Sys,ItemFrom,ItemTo,Item);
              if P<>nil then
                if AnalyseType=atVHDL then GenContainer.OT.Add(P);
            end;

          Info.Command:=0; Info.Severity:=erError; Info.Message:=''; Info.Compare:=[];
          ItemFrom:=-1; ItemTo:=-1; ItemType:=itNone;
        end;
      cmtstEnd : {MessageBox(0, 'END', 'Test Analysator', 0);} Terminate;

      cmtstAddTime :
        begin
          Info.Time := Info.Time + LastTime;
          if Info.Time > FMaxTime then FMaxTime := Info.Time;
        end;
      cmtstSeverity: Info.Severity:=TMessageType(LastConst);
      cmtstMessage : Info.Message:=LastStr;

      cmtstGenInit    :
        begin
          GenInfo.IsFile:=False;
          GenInfo.Values:='';
          GenInfo.TFrom:=Info.Time;
          GenInfo.TTo:=-1;
          GenInfo.TPhase:=-1;
          GenInfo.Delays:=TCompList.Create;
          GenInfo.Count:=-1;
          Info.Command:=0;
        end;
      cmtstGenCount     : GenInfo.Count:=BinStrToInt(Value);
      cmtstGenFrom      :
        begin
          GenInfo.TFrom:=Info.Time;
          if Info.Time>MaxTime then FMaxTime:=Info.Time;
        end;
      cmtstGenTo        :
        begin
          GenInfo.TTo:=Info.Time;
          if Info.Time>MaxTime then FMaxTime:=Info.Time;
        end;
      cmtstGenRange     :
        begin
          GenInfo.TTo:=GenInfo.TFrom+Info.Time;
          if GenInfo.TTo>MaxTime then FMaxTime:=GenInfo.TTo;
        end;
      cmtstGenDelay     : GenInfo.Delays.Add(Info.Time);
      cmtstGenInterval  : begin GenInfo.Delays.Clear; GenInfo.Delays.Add(Info.Time); end;
      cmtstGenFrequency :
        begin
          try
            S:=LastStr;
            T:=StrToInt(S);
            I:=LastConst;
            if I=0 then LastConst;
            While I>0 do
              begin
                try T:=T*1000; except end;
                Dec(I);
              end;
            TT:=Trunc(1E12/T);
            T:=TT div 2;
            GenInfo.Delays.Add(T);
            GenInfo.Delays.Add(TT-T);
          except LetError(ertstInvalidValue,S,True); end;
        end;
      cmtstGenDataItem : Strs.Add(Value);
      cmtstGenData : begin GenInfo.Values:=Strs.Text; Strs.Clear; end;
      cmtstGenPhase : GenInfo.TPhase:=Info.Time;
      cmtstGenItem : if AnalyseType=atModeling then
                       if Not (Item is TContactModel) then
                         LetError(ertstInvalidValue,Info.Name,True);
      cmtstGenFile  : begin GenInfo.Values:=FScheme.FullName(LastStr); GenInfo.IsFile:=True; end;
      cmtstStop     :
        if AnalyseType=atModeling then
          begin
            Info.Command:=cmtstStop;
            Info.Position:=Pos;
            TStopCommand.Create(Info);
          end;
      cmtstGenerator :
        if AnalyseType<>atCheck then
          begin
            if AnalyseType=atVHDL then
              P:=TGenCommand.CreateVHDL(Self,Info,GenInfo,ItemFrom,ItemTo,Sys,FScheme)
            else
              P:=TGenCommand.Create(Info,GenInfo,ItemFrom,ItemTo,Sys,Item);
            if P=nil then Terminate;
            if AnalyseType=atVHDL then GenContainer.OT.Add(P);
          end;
      cmtstFileName :
        begin

        end;
      cmtstAddTestMemory :
        begin
          if Not (Item is TDLLLinker) then
            LetError(ertstInvalidValue,Info.Name,True);
          Case LastConst of
            0 : Info.Command:=cmtstLOAD;
            1 : Info.Command:=cmtstCMPE;
            2 : Info.Command:=cmtstCMPNE;
            else LetError(ertstInvalidValue,Info.Name,True);
          end;
          TMemoryCommand.Create(Info,Value,Sys,Pointer(Item));
        end;
    end;
  except
  end;
End;

Procedure TTestAnalysator.LetError(Code,PHIndex : integer; IsStop : boolean);
begin
  Error(Code,Line,Column,PChar(CurrentFileName),PChar(Ph(PHIndex)),0);
  if IsStop then
    begin Terminate; Abort; end;
end;

Procedure TTestAnalysator.LetError(Code : integer; const Phrase : string; IsStop : boolean);
begin
  Error(Code,Line,Column,PChar(CurrentFileName),PChar(Phrase),0);
  if IsStop then
    begin Terminate; Abort; end;
end;

Procedure TTestAnalysator.Error;
Var
  S : string;
  P : pointer;
  Pos : TPoint;
Begin
  P:=nil;
  if Assigned(Session) then
    if Assigned(Session.Model) then P:=Session.Model;
  Case Code of
    erTokenMismatch : S:=Ph(pherSyntaxError);
    erInvalidSymbol : S:=Ph(pherIncorrectSymbol)+' '+Param+'(#'+IntToHex(Byte(Param^),2)+')';
    ertsUser        : S:=Param;
    ertstInvalidValue : S:=Format(Ph(pherInvalidValue),[Param]);
    else S:=Ph(pherAnalyseError);
  End;
  Pos.X:=-Column-1; Pos.Y:=Line;
  if Assigned(Session) then
    MessageWindow.AddDebugMessage(erError, S,
      FScheme.ProjectName, FScheme.FileName, FScheme.Name, Pos, 0, P, 0)
  else
    if Assigned(FScheme) then
      MessageWindow.AddEditorMessage(erError,S,FScheme.Project.FileName,FScheme.FileName,FScheme.Name,Pos,0)
    else
      raise Exception.Create(FileName+': '+S);
End;

Constructor TTestAnalysator.Create;
var PI : PProjectInfo;
Begin
  Inherited Create(ProgramPath+'BIN\tests.arr',True);

  GetMem(PI,SizeOf(TProjectInfo));
  FillChar(PI^,SizeOf(TProjectInfo),0);
  if Assigned(aScheme) then
    begin
      PI.ProjectName:=aScheme.ProjectName;
      PI.FileName:=aScheme.FileName;
      PI.Caption:=aScheme.Name;
    end
  else
    begin
      PI.ProjectName:=aSchemeModel.ProjectName;
      PI.FileName:=aSchemeModel.FileName;
      PI.Caption:=aSchemeModel.Name;
    end;
  PI.Link:=1;
  Info.PI:=PI;
  Info.Severity:=erError;
  Info.Manager:=aManager;
  Sys:=16;

  VHDLType:=aVHDLType;
  ItemFrom:=-1; ItemTo:=-1; ItemType:=itNone;

  FManager:=aManager;
  FSchemeModel:=aSchemeModel;
  FScheme:=aScheme;

  AddCommand(cmtstClear);

  if not FileExists(aFileName) then
    begin
      MessageWindow.AddEditorMessage(erError,
         Format(Ph(pherFileNotRead),[aFileName]),
         aScheme.ProjectName, aScheme.FileName, aScheme.Name, Point(50,50),
         0);
      Abort;
    end;

  AnalyseType:=aAType;
  if aAType=atVHDL then
    if VHDLType=tftVHDL then  GenContainer:=TVHDLContainer.Create(Self)
      else GenContainer:=TVECContainer.Create(Self);

  AnalyseFromFile(aFileName);

// Добавление команды STOP_ после всех тестов
  Info.Command:=cmtstStop;
  Info.Position:=Pos;
  Info.Time := FMaxTime;
  TStopCommand.Create(Info);
End;

Destructor TTestAnalysator.Destroy;
Begin
  GenContainer.Free;
  Dec(Info.PI.Link);
  GenInfo.Delays.Free;
  if Info.PI.Link=0 then FreeMem(Info.PI);
//  FreeMem(Info.PI);
  Inherited;
End;

Function   TTestAnalysator.GetGenText : string;
begin
  GenContainer.Build;
  Result:=GenContainer.Strs.Text;
end;

///////////////////////////////////////////////////////////
procedure AnalizeTestFile(aFileName    : string;
                       aManager     : TModelManager;
                       aSchemeModel : TSchemeModel;
                       aScheme      : TScheme;
                       aAType       : TAnalyseType;
                       aVHDLType    : TVHDLTestType);
begin
  if aFileName='' then exit;
  TTestAnalysator.Create(aFileName,aManager,aSchemeModel,aScheme,aAType,aVHDLType).Free;
end;

Procedure LoadTestFile(aFileName    : string;
                       aManager     : TModelManager;
                       aSchemeModel : TSchemeModel;
                       aScheme      : TScheme);
begin
  if aFileName='' then exit;
  TTestAnalysator.Create(aFileName,aManager,aSchemeModel,aScheme,atModeling,tftVEC).Free;
  Application.ProcessMessages;
end;

Function  GetVecTestFile        (aFileName : string; aScheme : TScheme; Var aMaxTime : TTime) : string;
begin
  if aFileName='' then
    begin result:=''; exit; end;
  With TTestAnalysator.Create(aFileName,nil,nil,aScheme,atVHDL,tftVEC) do
    try
      Result:=GetGenText+';';
      aMaxTime:=MaxTime;
    finally Free;
    End;
  Application.ProcessMessages;
end;

Function  GetVHDLTestFile      (aFileName : string; aScheme : TScheme; Var aMaxTime : TTime) : string;
begin
  if aFileName='' then
    begin result:=''; exit; end;
  With TTestAnalysator.Create(aFileName,nil,nil,aScheme,atVHDL,tftVHDL) do
    try
      Result:=GetGenText;
      aMaxTime:=MaxTime;
    finally Free;
    End;
  Application.ProcessMessages;
end;

Function  GetMaxTimeFromTestFile(aFileName : string; aScheme : TScheme) : TTime;
Begin
  if aFileName='' then
    begin result:=1; exit; end;
  With TTestAnalysator.Create(aFileName,nil,nil,aScheme,atCheck,tftVEC) do
    try Result:=MaxTime;
    finally Free;
    End;
  Application.ProcessMessages;
End;

end.
