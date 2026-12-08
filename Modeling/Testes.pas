unit Testes;

(*  SET, CHECK, DIFF, END, REM, LOAD, CMPE, CMPNE LOAD

set, check, diff:
  Command Value[,notation]  on  [DeviceName.]PinName  at  Time

load:
  load FileName on DeviceName at Time
  load $FileName on DeviceName at Time

cmpe,cmpne:
  cmpe Value[,system] on DeviceName,Addr,Count at Time

 Set   - устанавливает значение в момент времени
 Check - проверяет и при совпадении выдает сообщение
 Diff  - проверяет и при НЕ совпадении выдает сообщение
 End   - завершить анализ файла тестов
 Rem   - комментарий
 Load  - загрузить память (из текстового файла)
 Cmpe  - сравнить со значением в памяти (сообщение если равно)
 Cmpne - сравнить со значением в памяти (сообщение если не равно)
_____________________________________________________________________

  После того, как схема проанализирована и построена ее модель - можно
вызвать построение тестовых команд (InstallTestFile).

  В момент вызова должны существовать и схема (TScheme) и
модель схемы (TSchemeModel)!!!.

======================================================================*)

interface

Uses
  Classes, Modeling, UScheme, UCorpus, SchemeModel, UMessageWindow,
  SysUtils, SystemPlus, ContactModel, CorpusModel, Windows, IntTypes,
  CompileProcessForm, EditDelay;

type
  TTestCommand = (tcSet, tcCheck, tcDiff, tcEnd, tcRem, tcLoad, tcCMPE, tcCMPNE);
  TTestEvent = procedure(ACommand: TTestCommand; AName, AValue: string; ATime: TTime) of object;
  TError =(teUnknownCommand, teValueNotationBug, teWantedON, teWantedAT,
           teTimeFormatBug, teValueFormatBug, teCorpusNotFound, teContactNotFound,
           teDisabledForContact, teInvalidParams);
  TTestError = procedure(ALine: string; ALineNumber: integer; ACode: TError) of object;
// генерить сообщения об ошибках ? Какие команды обрабатывать ?
  TTestOption = (toErrorMessages, toSet, toCheck, toSchemeContacts, toDeviceContacts);
  TTestOptions = set of TTestOption;
Const
  StandardOptions = [toErrorMessages, toSet, toCheck, toSchemeContacts, toDeviceContacts];
Type
// обьект для анализа файла тестовых последовательностей
  TAnalyseTestFile = class(TPublic)
  private
    EndOfFile: boolean;
    Mul: comp;
    Project, SchemeFile, Title: string;

    FBreak: boolean;
    FOptions: TTestOptions;
    FCodeError: TError;
    FFileName: string;
    FTestEvent: TTestEvent;
    FTestError: TTestError;
    FStart, FFinish: TNotifyEvent;
    FLine: integer;
    FNot: integer; // текущая система счисления данных
    function  StrToCommand(const s : string):TTestCommand;

  protected
    property CodeError: TError read FCodeError write FCodeError;
    procedure Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime); virtual;
    procedure Error(ALine: string; ALineNumber: integer; ACode: TError); virtual;
    Procedure AnalyseStr(s: string);
    // вызываются при начале и окончании анализа файла из Analyse
    procedure StartAnalyse; virtual;
    procedure FinishAnalyse; virtual;
    Procedure RaiseAbort(ACode: TError);

  public
    property RaiseBreak: boolean read FBreak write FBreak;
    property Line: integer read FLine write FLine;
    property Options: TTestOptions read FOptions write FOptions;
    property FileName: string read FFileName;
    property OnTestEvent: TTestEvent read FTestEvent write FTestEvent;
    property OnTestError: TTestError read FTestError write FTestError;
    property OnStart: TNotifyEvent read FStart write FStart;
    property OnFinish: TNotifyEvent read FFinish write FFinish;
    Procedure Analyse;
    Constructor Create(TestFile, AProject, AScheme, ATitle : string);
  End;

// установка в систему тестов из файла
  TTestFileInstaller = class(TAnalyseTestFile)
    SchemeModel : TSchemeModel;
    Scheme      : TScheme;
    Manager     : TModelManager;
    procedure   Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime); override;
    constructor Create(AFileName    : string;
                       AManager     : TModelManager;
                       ASchemeModel : TSchemeModel;
                       AScheme      : TScheme);
    class procedure Install(AFileName    : string;
                            AManager     : TModelManager;
                            ASchemeModel : TSchemeModel;
                            AScheme      : TScheme);
  end;

implementation

uses
  Dialogs, ModelingSession, Phrase, ULanguage;

Type
  THandleCommand = class(TPublic)
    private
      addr, count: integer;
      Value                 : string;
      Contact               : TContactModel;
      ProjectName, FileName, Title : string; { Для загрузки схемы }
      Position              : TPoint;
      Corpus                : TCorpusModel;
    published
      procedure ExecSet;
      procedure ExecCheck;
      procedure ExecDiff;
      procedure LoadMemory;
      procedure CMPE;
      procedure CMPNE;
      function  Convert(const s : string):string;
      function  GetFileName(AName: string):string;
    public
      Destructor  Destroy; override;
      constructor Create(ACommand : TTestCommand;
                         AValue   : string;
                         ATime    : TTime;
                         AContact : TContactModel;
                         ACorpus  : TCorpusModel;
                         AManager : TModelManager;
                         AScheme  : TScheme;
                         APosition: TPoint);
  end;

{======================== THandleCommand =============================}
function  THandleCommand.Convert(const s : string):string;
begin
  if ValidValue(s) then
    try
      Result:=SystemExchange(s,2,10);
    except
      Result:=s;
    end
  else
    Result:='$B'+s;
end;

procedure THandleCommand.ExecSet;
begin
  Contact.SetValueBy(PChar(Value));
  Free;
end;

procedure THandleCommand.ExecCheck;
Var
  P : TObject;
begin
  P:=Contact.Master;
  if P is TCorpusModel then P:=TCorpusModel(P).Master;
  if Contact.Value=Value then
    MessageWindow.AddDebugMessage(erError,
      Format(Ph(pherEqualValue),
       [Contact.Name,Convert(Contact.Value),Convert(Value), DelayToStrDelayPoint(Session.ModelManager.Time,False)]),
       ProjectName, FileName, Title, Position,
       Contact.Manager.Time,P, 14);
  Free;
end;

procedure THandleCommand.ExecDiff;
Var
  P : TObject;
begin
  P:=Contact.Master;
  if P is TCorpusModel then P:=TCorpusModel(P).Master;
  if Contact.Value<>Value then
    MessageWindow.AddDebugMessage(erError,
      Format(Ph(pherNotEqualValue),
       [Contact.Name,Convert(Contact.Value),Convert(Value), DelayToStrDelayPoint(Session.ModelManager.Time,False)]),
       ProjectName, FileName, Title, Position,
       Contact.Manager.Time, P, 15);
  Free;
end;

procedure THandleCommand.LoadMemory;
begin
  if Corpus is TDLLLinker then TDLLLinker(Corpus).LoadMemoryFromFile('', GetFileName(Value))
    else Corpus.Error(erError, 'Устройство не имеет памяти, невозможно загрузить '+GetFileName(Value), -1, nil);
  Free;
end;

procedure THandleCommand.CMPE;
var v: string;
begin
  if length(Value)>Count then Value:=Copy(value,length(value)-count+1,high(integer)) else
    if length(Value)<Count then Value:=RepChar('0',Count-length(Value))+Value;
  v:=Corpus.Read(Addr,Count);;
  if StrIComp(PChar(Value),PChar(v))=0 then
    begin
      v:=Format(Ph(pherEqualMemory),
       [Addr, Count, Convert(V), Convert(Value), DelayToStrDelayPoint(Session.ModelManager.Time,False){Round(Corpus.Manager.Time), Session.ModelManager.Time}]);
      MessageWindow.AddDebugMessage(erError, V, ProjectName, FileName, Title,
      Position,
      Corpus.Manager.Time, Corpus.Owner, 16);
    end;
  Free;
end;

procedure THandleCommand.CMPNE;
var v: string;
begin
  if length(Value)>Count then Value:=Copy(value,length(value)-count+1,high(integer)) else
    if length(Value)<Count then Value:=RepChar('0',Count-length(Value))+Value;
  v:=Corpus.Read(Addr,Count);;
  if StrIComp(PChar(Value),PChar(v))<>0 then
    begin
      v:=Format(Ph(pherNotEqualMemory),
       [Addr, Count, Convert(V), Convert(Value), DelayToStrDelayPoint(Session.ModelManager.Time,False){Round(Corpus.Manager.Time), Session.ModelManager.Time}]);
      MessageWindow.AddDebugMessage(erError, V, ProjectName, FileName, Title,
      Position,
      Corpus.Manager.Time,Corpus.Owner,  17);
    end;
  Free;
end;

function THandleCommand.GetFileName(AName: string):string;
begin
  Result:=AName;
  if length(AName)>0 then
    if AName[1]='$' then
      Result:=ExtractFilePath(ProjectName)+Copy(AName,2,length(AName)-1);
end;

constructor THandleCommand.Create(ACommand : TTestCommand;
                                  AValue   : string;
                                  ATime    : TTime;
                                  AContact : TContactModel;
                                  ACorpus  : TCorpusModel;
                                  AManager : TModelManager;
                                  AScheme  : TScheme;
                                  APosition: TPoint);
var n: integer;
begin
  inherited Create;
  Case ACommand of
    tcLoad, tcCMPE, tcCMPNE: Value:=AValue;
    else
      begin
        n     := AContact.Dimension-Length(AValue);
        Value := RepChar('0',n)+AValue;
      end;
  end;
  if Assigned(aScheme) then
    begin
      ProjectName := AScheme.ProjectName;
      FileName    := AScheme.FileName;
      Title       := AScheme.Name;
    end;
  Contact  := AContact;
  Position := APosition;
  Corpus   := ACorpus;
  case ACommand of
    tcSet   : AManager.AddOwnerless(ExecSet,ATime, lvSetTest);
    tcCheck : AManager.AddOwnerless(ExecCheck,ATime, lvCheckTest);
    tcDiff  : AManager.AddOwnerless(ExecDiff,ATime, lvCheckTest);
    tcLoad  : AManager.AddOwnerless(LoadMEmory,ATime, lvSetTest);
    tcCMPE  : AManager.AddOwnerless(CMPE,ATime, lvCheckTest);
    tcCMPNE : AManager.AddOwnerless(CMPNE,ATime, lvCheckTest);
    else Free;
  end;
end;

Destructor THandleCommand.Destroy;
Begin
  Inherited;
End;

{=====================================================================}

procedure InstallTestFile(AFileName    : string;
                          AManager     : TModelManager;
                          ASchemeModel : TSchemeModel;
                          AScheme      : TScheme);
Var
  t: TTestFileInstaller;
begin
  if not FileExists(AFileName) then exit;
  CompileProcess.PushAction(Format(Ph(phmcpLoadTestFrom),[AFileName]));
  try
    t := TTestFileInstaller.Create(AFileName, AManager, ASchemeModel, AScheme);
    t.free;
  finally
    CompileProcess.PopAction;
  end;
end;

{========================= TAnalyseTestFile =====================}

procedure TAnalyseTestFile.StartAnalyse;
begin
  if Assigned(OnStart) then OnStart(Self);
end;

procedure TAnalyseTestFile.FinishAnalyse;
begin
  if Assigned(OnFinish) then OnFinish(Self);
end;

Constructor TAnalyseTestFile.Create(TestFile, AProject, AScheme, ATitle: string);
Begin
  inherited Create;
  Mul:=1;
  Options:=StandardOptions;
  FFileName:=TestFile;
  Project:=AProject;
  SchemeFile:=AScheme;
  Title:=ATitle;
  FNot:=10;
End;

procedure TAnalyseTestFile.Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime);
begin
  if Assigned(OnTestEvent) then OnTestEvent(ACommand, AName, AValue, ATime);
end;

procedure TAnalyseTestFile.Error(ALine: string; ALineNumber: integer; ACode: TError);
var
  s: string;
  t: TPoint;
  P : pointer;
begin
  RaiseBreak:=true;
  if Assigned(OnTestError) then OnTestError(ALine, ALineNumber, ACode);
  if not (toErrorMessages in Options) then exit;
  P:=nil;
  if Assigned(Session) then
    if Assigned(Session.Model) then P:=Session.Model;
  Case ACode of
    teUnknownCommand: s:='неизвестная команда';
    teValueNotationBug: s:='неверный формат системы счисления значения';
    teWantedON: s:='не найдено ключевое слово ON';
    teWantedAT: s:='не найдено ключевое слово AT';
    teTimeFormatBug: s:='неверный формат времени';
    teValueFormatBug: s:='неверный формат значения';
    teCorpusNotFound: s:='не удается найти корпус '+ALine+' на схеме';
    teContactNotFound: s:='не удается найти контакт '+ALine+' на схеме';
    teDisabledForContact: s:='невозможно выполнить команду для контакта '+ALine;
    teInvalidParams: s:='неверный формат параметров';
  end;
  t.x:=-1;
  t.y:=-ALineNumber;
  MessageWindow.AddDebugMessage(erError, s, Project, SchemeFile, Title, T,
    0, P, 0);
end;

Procedure TAnalyseTestFile.Analyse;
var
  F: TextFile;
  s: string;
  P : Pointer;
Begin
  P:=nil;
  if Assigned(Session) then
    if Assigned(Session.Model) then P:=Session.Model;
  try
    IOResult;
    Assign(f, FileName);
    Try
      Reset(f);
      StartAnalyse;
      Line:=0;
      RaiseBreak:=false;
      while (not eof(f)) and (not RaiseBreak) do
        begin
          Readln(f,s);
          inc(FLine);
          if length(s)<1 then Continue else
            if s[1]=';' then continue;
          try
            AnalyseStr(s);
            if EndOfFile then break;
          except
            on EAbort do Error('',Line, CodeError);
            else raise;
          end;
        end;
    finally
      Close(f);
      FinishAnalyse;
    end;
  except
    on E:Exception do
      MessageWindow.AddDebugMessage(erError, E.Message+'-'+Format(Ph(pherReadFile),[FileName]),
        Project, SchemeFile, Title, Point(0,0), 0, P, 0);
  end;
End;

function  TAnalyseTestFile.StrToCommand(const s : string):TTestCommand;
const
  TextCommands : array[1..8] of string = (
  'SET', 'CHECK', 'DIFF', 'END', 'REM', 'LOAD', 'CMPE', 'CMPNE');

  IntCommands : array[1..8] of TTestCommand = (
   tcSet, tcCheck, tcDiff, tcEnd, tcRem, tcLoad, tcCMPE, tcCMPNE);
var
  i : integer;
begin
  Result:=tcEnd; // for hide warning.
  for i:=Low(TextCommands) to High(TextCommands) do
    if TextCommands[i]=s then
      begin
        Result:=IntCommands[i];
        exit;
      end;
  RaiseAbort(teUnknownCommand);
end;

// Command Value[,system]  on  [DeviceName.]PinName  at  Time
Procedure TAnalyseTestFile.AnalyseStr(s: string);
var
  Name, Value, t, CopyS : string;
  Cmd: TTestCommand;
  i, j: integer;
  Time: TTime;
Begin
  CopyS:=s;  s:=UpperCase(s);
{--------- Handle command -----------------------------}
  T:=CutFirstSubStr(S);
  Cmd:=StrToCommand(T);
  if Cmd=tcEnd then
    begin
      Event(Cmd, '', '', -1);
      exit;
    end;
//  if not (Cmd in [tcSet, tcCheck]) then exit;
{--------- Handle value -------------------------------}
  T:=CutFirstSubStr(S);
  if not (Cmd in [tcLoad]) then
    begin
{      i:=Pos(':',t);
      if i>0 then
        begin
          j:=i;
          while (j<length(t)) do
            if t[j+1] in ['a'..'z','A'..'Z','_','0'..'9'] then inc(j) else break;
          try
            Mul:=TimePrefixToTime(copy(t,i+1,j-i));
          except
            RaiseAbort(teValueNotationBug);
          end;
          t:=Copy(t,1,i-1)+Copy(t,j+1,length(t));
        end;}
      i:=Pos(',',T);
      if i>0 then
        begin { Число в НЕ десятичной системе счисления }
          try j:=StrToInt(copy(t,i+1,high(integer))); except j:=0; end;
          if (j<2) or (j>256) then RaiseAbort(teValueNotationBug) else FNot:=j;
          t:=Copy(t,1,i-1);
        end
      else j:=FNot; { Default - 10 }
      if j=2 then
        Value:=t
      else
        try Value:=SystemExchange(t,j,2);
        except RaiseAbort(teValueFormatBug); end;
      if not IsBinValue(Value) then RaiseAbort(teValueFormatBug);
    end
  else
    Value:=T;
{--------- Handle 'on' --------------------------------}
  t:=CutFirstSubStr(s);
  if t<>'ON' then RaiseAbort(teWantedON);
{--------- Handle Pin ---------------------------------}
  Name:=CutFirstSubStr(s);
{--------- Handle 'at' --------------------------------}
  t:=CutFirstSubStr(s);
  if t<>'AT' then RaiseAbort(teWantedAT);
{--------- Handle Time --------------------------------}
  t:=CutFirstSubStr(s);
  i:=Pos(':',t);
  if i>0 then
    begin
      j:=i;
      while (j<length(t)) do
        if t[j+1] in ['a'..'z','A'..'Z','_','0'..'9'] then inc(j) else break;
      try
        Mul:=TimePrefixToTime(copy(t,i+1,j-i));
      except
        RaiseAbort(teValueNotationBug);
      end;
      t:=Copy(t,1,i-1)+Copy(t,j+1,length(t));
    end;
  Val(t,Time,i);
  if i<>0 then RaiseAbort(teTimeFormatBug);
  Time:=Time*Mul;
{------------- Handle report object -------------------}
  Event(Cmd, Name, Value, Time);
End;

Procedure TAnalyseTestFile.RaiseAbort(ACode: TError);
Begin
  CodeError:=ACode;
  abort;
End;

{======================================================================}
constructor TTestFileInstaller.Create(AFileName   : string;
                                      AManager    : TModelManager;
                                      ASchemeModel: TSchemeModel;
                                      AScheme     : TScheme);
var pn,fn,sn : string;
begin
  if Assigned(aScheme) then begin pn := AScheme.ProjectName; fn := AScheme.FileName; sn := AScheme.Name; end else begin pn := ''; fn := ''; sn:=''; end;
  inherited Create(AFileName, pn, fn, sn);
  SchemeModel := ASchemeModel;
  Scheme      := AScheme;
  Manager     := AManager;
  Analyse;
end;

class procedure TTestFileInstaller.Install(AFileName    : string;
                                           AManager     : TModelManager;
                                           ASchemeModel : TSchemeModel;
                                           AScheme      : TScheme);
Var t: TTestFileInstaller;
begin
  if aFileName='' then exit;
  if not FileExists(AFileName) then
    begin
      MessageWindow.AddDebugMessage(erError,
         Format('Test file "%s" not found',[aFileName]),
         aScheme.ProjectName, aScheme.FileName, aScheme.Name, Point(50,50),
         0, aSchemeModel, 0);
      exit;
    end;
  t:=TTestFileInstaller.Create(AFileName, AManager, ASchemeModel, AScheme);
  t.free;
end;

procedure TTestFileInstaller.Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime);
type
  TCommandType = (ctContact, ctInOut);
var
  addr,count,i: integer;
  d,t: string;
  Corpus: TCorpusModel;
  Contact: TContactModel;
  Corp: TCorpus;
  Cont: TContact;
  CmdType: TCommandType;
  Position: TPoint;
  hc: THandleCommand;
begin
  EndOfFile := aCommand=tcEnd;
  if not (ACommand in [tcSet, tcCheck, tcDiff, tcLoad, tcCMPE, tcCMPNE]) then exit;
  if aTime<=0 then
    begin
      Error('Время должно быть больше 0', Line, teTimeFormatBug);
      exit;
    end;
  Corpus:=nil;
  Case ACommand of
    tcLoad:
      begin
        Corpus:=SchemeModel.FindCorpusByName(AName);
        if not Assigned(Corpus) then Error(d,Line,teCorpusNotFound) else
          THandleCommand.Create(ACommand, AValue, ATime, nil, Corpus, Manager, Scheme, Corpus.Bounds.TopLeft);
      end;
    tcCMPE, tcCMPNE:
      begin
        try
          i:=pos(',',AName); if i<1 then abort;
          t:=copy(AName,i+1,high(integer)); AName:=Copy(AName,1,i-1);
          i:=pos(',',t); if i<1 then abort;
          addr:=StrToInt(Copy(t,1,i-1));
          count:=StrToInt(Copy(t,i+1,High(integer)));
        except
          Error(d,Line,teInvalidParams);
          exit;
        end;
        Corpus:=SchemeModel.FindCorpusByName(Copy(AName,1,i-1));
        if not Assigned(Corpus) then Error(d,Line,teCorpusNotFound) else
          begin
            hc       := THandleCommand.Create(ACommand, AValue+Copy(AName,i,high(integer)), ATime, nil, Corpus, Manager, Scheme, Corpus.Bounds.TopLeft);
            hc.addr  := Addr;
            hc.count := Count;
          end;
      end;
    tcSet, tcCheck, tcDiff:
      begin
        i:=Pos('.',AName);
        if i>0 then
          begin { Контакт на корпусе }
            d      := Copy(AName,1,i-1); { Имя устройства }
            t      := Copy(AName,i+1,High(integer)); { Имя контакта }
            Corpus := SchemeModel.FindCorpusByName(d);
            if Assigned(Corpus) then Contact := Corpus.FindContactPerName(PChar(t)) else Contact := nil;
            if Assigned(Scheme) then Corp    := Scheme.GetCorpusByName(d) else Corp := nil;
            Cont:=nil;
            if Assigned(Corp) then Corp.FindContactByName(t,Cont);
            if not Assigned(Corpus) or not Assigned(Corp) then
              begin
                Error(d,Line,teCorpusNotFound);
                exit;
              end;
            CmdType:=ctContact;
          end
        else
          begin { Вход или выход схемы }
            Contact := SchemeModel.FindInOutByName(AName);
            Cont    := nil;
            if Assigned(Scheme) then Scheme.GetContactByName(AName,Cont);
            CmdType:=ctInOut;
          end;
        if not Assigned(Contact) or (Assigned(Scheme) and not Assigned(Cont)) then
          begin
            Error(t,Line,teContactNotFound);
            exit;
          end;
        if Assigned(Cont) then Position:=Cont.Position else Position := Point(0,0);
        if (CmdType=ctContact) and (ACommand in [tcSet]) then
          Error(AName,Line,teDisabledForContact)
        else
          THandleCommand.Create(ACommand, AValue, ATime, Contact, Corpus, Manager, Scheme, Position);
      end
    end;
end;

end.
