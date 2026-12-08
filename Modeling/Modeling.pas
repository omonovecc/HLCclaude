unit Modeling;
// Механизм моделирования временных событий

interface

uses
  Classes, OrderedTree, ExtCtrls, SysUtils, MemoryWizard, SystemPlus,
  CompileProcessForm, Broadcasting, Constants,
  Phrase, uLanguage, EnvOptionsForm, Windows, USystem, IntTypes;

const
  SendTimeFrequency = 65536; // через сколько событий сообщать об изменении мод. времени
  // стартовые значения APMmax для различных режимов моделирования
  apmAnimationMode  = 16;
  apmNormalMode     = 1024;
// Указывает через сколько обработанных событий вызывать ProcessMessages.
  APMmax            : integer = apmNormalMode;
  APM               : integer = apmNormalMode;
// требуемое число вызовов ProcessMEssages в секунду
  apmCallPS  = 5;
// время, которое должно проходить между двумя вызовами ProcessMEssages
  apmPSTime  : TDateTime = 0;
// время последнего PRocessMesages
  apmPSStart : TDateTime = 0;


  StopModeling   : boolean      = false; // запрос на останов моделирования
  DoStopModeling : TNotifyEvent = nil;   // Обработчик завершения моделирования

(* ______________________________________________________________________

   Модель представляет собой метод обьекта - TModel.
   Модель и время ее срабатывания хранятся в контейнере - TMC.
   Контейнеры (пустые) хранятся в специальной очереди (ее обьем оговорен
     и лишние контейнеры уничтожаются) - TModelContainerList.
   Контейнеры (полные) с моделью размещаются в частично упорядоченном
     дереве - TModelTree.
   Размещение моделей в контейнерах, а затем в дереве и моделирование
     обеспечивает управляющий моделей - TModelManager.
   ______________________________________________________________________
*)
type

  TModel = procedure of object;

  TMC = ^ModelContainer;
  ModelContainer  = packed record
    ActivateTime : int64;
// True - модель бесхозная, требует ручного удаления, если не была
// исполнена за сеанс (если исполнялась - то это ее проблема).
    Ownerless    : boolean;
    Level        : integer;
    Model        : TModel;
    Next         : TMC;     // Для организации цепочки свободных 
    Data         : pointer; 
  end;

Const
  ActiveModel : TMC = nil;

Type
  TModelTree = class(TPublic)
    private
      FItems     : TList;
      FMaxCount  : integer;

    public
      Best       : TMC;
      Count      : integer;
      Width      : integer;
      Procedure Add(A : TMC); stdcall; // добавить
      Function  Get:TMC;      // взять лучший и убрать

      Constructor Create;
      Destructor  Destroy; Override;
  end;

  TExecute = procedure of object;
  TModelManager = class(TBase)
    private
      HeapedCount       : integer; // сколько событий размещалось по времени
      HashFailedCount   : integer; // сколько промахов в хэш
      HashedCount       : integer; // сколько элементов хэшировалось
      HT                : array[Low(word)..High(word)] of TMC; // Hash-Table

      // для замеров времени моделирования (в чистом виде - без простоев)
      fModeledTime      : TDateTime; // сколько уже смоделировано
      fStartedTime      : TDateTime; // когда начался очередной бол мод. (Run, Trace)
      fStarted          : boolean;   // сеанс в процессе ? (нет-значит ModeledTime - полное время)

      fFirstContainer   : TMC;       // цепочка свободных

      FTime             : int64;     // Текущее (смоделированное) время \(*100+Level!!!)
      fSendedTime       : int64;
      FLimitTime        : int64;
      FModels           : TModelTree;
      FExecuted         : integer;   //  Выполнено моделей всего
      FMaxTime          : int64;     // Время когда сработает последняя известная модель.
      fLocalTails       : array[lvLowest..lvHighest] of TMC;
      fLocalModels      : array[lvLowest..lvHighest] of TMC;
      fHaveLocalModels  : boolean;

      procedure   RedrawAll;
      function    GetTime : TTime; { Средство удаления элементов из дерева }
      function    GetContainer : TMC;
      procedure   ReleaseContainer(c : TMC);
      procedure   ReleaseChain(Head, Tail : TMC);

    protected

      procedure   ShowOptions;// отобразить число моделей и т.п. в окне

    public
      ExecuteProc : TExecute;         // До следующего времени

      property Executed : integer read FExecuted;
      property Time     : TTime read GetTime;
      property iTime    : int64 read fTime;
      property TimeLimit: int64 read FLimitTime write FLimitTime;
      property Models   : TModelTree read FModels write FModels;

      procedure   SendTimeChanges;
      Function    GetSizeModelsList : integer;
      constructor Create;
      destructor  Destroy; override;

      function    Add(AModel : TModel; AActivateTime : TTime; aLevel: integer):TMC;
      function    AddOwnerless(AModel : TModel; AActivateTime : TTime; aLevel: integer):TMC;
      function    AddSub(AModel : TModel; ALevel: integer):TMC;

      procedure   RedirectToLocal(C : TMC);

      procedure   Execute_Quick; // No time, No log
      procedure   Execute_SaveTime; // No time, No log
      procedure   Execute_SaveLog; // No time, No log

      procedure   ExecuteAll;      // До LimitTime
      procedure   Execute;

      function    Empty       : boolean;
      function    BestTime    : int64;
      function    ModeledTime : TDateTime;
      procedure   Draw(AImage : TImage);
      procedure   ExecuteLocalModels;

      procedure   AddHashed(c : TMC);
  end;

  procedure CheckLowMemory;

implementation

Uses
  ExtSoft, Dialogs, Controls, ModelingSession, TimeNavigatorForm, Forms,
  UMain, UCMConsts, WinterSupport, CorpusModel;

{=====================================================================}
const LowMemShow : boolean = true;

procedure CheckLowMemory;
var  MS: _MemoryStatus;
begin
  if not LowMemShow then exit;
  GlobalMemoryStatus(MS); // ms.dwMemoryLoad - memory usage (percent)
  if ms.dwAvailPageFile>Cardinal(Options.SafeMemoryPool)*1024*1024 then exit else LowMemShow := false;;
  if MessageDlg('Not enough free memory, break modeling?', mtWarning, [mbYes,mbNo],-1)=mrYes  then
    StopModeling := true;
end;

procedure DelModelContainer(c : TMC);
begin
{ Часть из обьектов-моделей далеко не бесхозные (удаляются своим чередом!) }
  with C^ do
    if Assigned(Model) and Ownerless then CutObjectPtr(Model).Free;
end;

{=====================================================================}
function    TModelManager.GetContainer:TMC;
begin
  if Assigned(fFirstContainer) then
    begin
      result          := fFirstContainer;
      fFirstContainer := fFirstContainer.Next;
    end
  else
      result          := Memorial.GetMemory(SizeOf(ModelContainer));
end;

procedure   TModelManager.ReleaseContainer(c : TMC);
begin
  c.Next          := fFirstContainer;
  fFirstContainer := c;
end;

procedure   TModelManager.ReleaseChain(Head, Tail : TMC);
begin
  Tail.Next       := fFirstContainer;
  fFirstContainer := Head;
end;

procedure   TModelManager.ExecuteLocalModels;
var
  i: integer;
begin
  for i:=lvLowest to lvHighest do
    if Assigned(fLocalModels[i]) then
      begin
        ActiveModel := fLocalModels[i];
        while assigned(ActiveModel) do
          begin
            try { TODO : For debug only! }
              ActiveModel.Model;
            except
              ActiveModel.Model;
            end;
            ActiveModel := ActiveModel.next;
          end;
        ReleaseChain(fLocalModels[i],fLocalTails[i]);
        fLocalModels[i] := nil;
      end;
  fHaveLocalModels := false;
end;

function  TModelManager.GetTime: systemplus.TTime;
begin
  Result:=FTime;
end;

constructor TModelManager.Create;
begin
  inherited Create;
  LowMemShow := true;
  TimeLimit  := round(Options.TimeLimit);
  Models     := TModelTree.Create;
  if Options.SaveTime then  ExecuteProc := Execute_SaveTime else ExecuteProc := Execute_Quick;
end;

destructor  TModelManager.Destroy;
begin
{$IFDEF Andrew}
  RTLog('Hashed        :'+ios(HashedCount));
  RTLog('HashFailed    :'+ios(HashFailedCount));
  RTLog('Heaped        :'+ios(HeapedCount));
{$ENDIF}
  Models.Free;
  inherited Destroy;
end;

{$IFDEF ModelTypes}
const
  StrModels: TStringList = nil;
{$ENDIF}

const
  zeroevs: integer = 0;
  anotherevs : integer = 0;

function  HashKey(var aTime: int64):word; assembler; // AX - result
asm
   push ebx
   mov  ebx,aTime
   mov  eax,[ebx]
   xor  eax,[ebx+4]
   mov  ebx,eax
   shr  ebx,16
   xor  eax,ebx
   pop  ebx
end;

procedure TModelManager.AddHashed(c: TMC);
var
  i : word;
  n : TMC;
begin
  i := HashKey(c.ActivateTime);
  n := HT[i];
  if Assigned(n) then
    if n.ActivateTime=c.ActivateTime then // попадание в Hash-таблицу
      begin                      {$IFDEF Andrew} inc(HashedCount); {$ENDIF}
        c.Next := n.next;
        n.next := c;
        exit;
      end {$IFDEF Andrew} else inc(HashFailedCount) {$ENDIF} ;
  c.Next := nil;
  HT [i] := c;
  Models.Add(c);                 {$IFDEF Andrew} inc(HeapedCount);     {$ENDIF}
end;

function TModelManager.Add(AModel : TModel; AActivateTime : systemPlus.TTime; aLevel: integer):TMC;
var AT : int64 absolute aActivateTime;
begin
  inc(anotherevs);
  Result := GetContainer;
  with Result^ do
    begin
      if fTime >= High(int64) - AT then RE('Переполнение времени.');
      Model        := AModel;
      Level        := aLevel;
      ActivateTime := fTime + AT;
      Ownerless    := false;
      if ActivateTime>fMaxTime then fMaxTime:=ActivateTime;
    end;
  AddHashed(Result);
end;

function TModelManager.AddOwnerless(AModel : TModel; AActivateTime : systemPlus.TTime; aLevel: integer):TMC;
var AT : int64 absolute aActivateTime;
begin
  inc(anotherevs);
  Result := GetContainer;
  with Result^ do
    begin
      if fTime >= High(int64) - AT then RE('Переполнение времени.');
      Model        := AModel;
      Level        := aLevel;
      ActivateTime := fTime + AT;
      Ownerless    := true;
      if ActivateTime>fMaxTime then fMaxTime := ActivateTime;
    end;
  AddHashed(Result);
end;

function TModelManager.AddSub(AModel : TModel; ALevel: integer):TMC;
begin
  inc(zeroevs);
  fHaveLocalModels := true;
  result           := GetContainer;
  with result^ do
    begin
      Next                 := fLocalModels[aLevel];
      if not Assigned(Next) then fLocalTails[aLevel] := result;
      fLocalModels[aLevel] := result;
      Model                := aModel;
      ActivateTime         := fTime;
      Ownerless            := false;
      if ActivateTime>fMaxTime then fMaxTime := ActivateTime;
    end;
end;

(*function TModelManager.AddTest(aModel: TModel; aActivateTime: TTime):TMC;
begin
  result := fContainers.GetItem;
  with result do
    begin
      if fTime >= High(int64) - round(aActivateTime) then RE('Переполнение времени.');
      Model        := AModel;
      Level        := lvSetTest;
      ActivateTime := fTime + Round(aActivateTime);
      Ownerless    := true;
    end;
  fTest.Add(result);
  if fCurrentTest<0 then fCurrentTest := 0;
end;

function cmp_container(a,b: pointer):integer;
begin
  if TMC(a).ActivateTime>TMC(b).ActivateTime then result := 1 else
    if TMC(a).ActivateTime<TMC(b).ActivateTime then result := -11 else
      result := 0;
end;

procedure   TModelManager.SortTest;
begin
  fTest.Sort(cmp_container);
end;*)

procedure TModelManager.RedirectToLocal(C : TMC);
begin
  inc(zeroevs);
  fHaveLocalModels := true;
  with c^ do
    begin
      Next                := fLocalModels[Level];
      if not Assigned(Next) then fLocalTails[Level] := c;
      fLocalModels[Level] := c;
    end;
end;

function    TModelManager.ModeledTime:TDateTime;
begin
  if fStarted then result := fModeledTime + sysutils.Time - fStartedTime else result := fModeledTime;
end;

procedure   TModelManager.Execute;
begin
  fStartedTime := sysutils.Time;
  fStarted     := true;
  try
    ExecuteProc;
  finally
    fModeledTime := fModeledTime + sysutils.Time - fStartedTime;
    fStarted     := false;
  end;
end;

procedure   TModelManager.ExecuteAll;
var
  t, mt: int64;
begin
  if Options.UpdateAlways then APMmax := apmAnimationMode else APMmax := apmNormalMode;
  APM := APMmax;
  fStartedTime := sysutils.Time;
  fStarted     := true;
  try
    StopModeling    := false;
    mt              := fTime;
    if Options.RealTime then
      while not Empty and ((BestTime <= TimeLimit) or Options.NoneStopModeling) and not StopModeling do
        begin
          t := DecodeTimeToMS(sysutils.Time - fStartedTime);
          t := t*1000000000; // ms->ps
          if t >= BestTime - mt then
            begin
              ExecuteProc;
              SendTimeChanges;
            end;
        end
    else
      begin
        //if not Options.SaveTime and not Options.SaveTrace then
        SetPriorityClass(CPID, APIPriorityClass(Options.ModelingPriority));
        try
          if Options.NoneStopModeling then
            while ((Models.fItems.Count>0) or fHaveLocalModels) and not StopModeling do ExecuteProc
          else
            while ((Models.fItems.Count>0) or fHaveLocalModels) and not StopModeling do
              if fTime<TimeLimit then ExecuteProc else RE(Ph(phReachedLimitModeling));
        finally
          SetPriorityClass(CPID, NORMAL_PRIORITY_CLASS);
        end;
      end;
  finally
    fModeledTime := fModeledTime + sysutils.Time - fStartedTime;
    fStarted     := false;
  end;
  ShowOptions;
end;

procedure   TModelManager.Execute_Quick; // No time, No log
{ Выполнить все модели шага моделирования (до следующего времени) }
var      { 700000 -> 30 sec }
  n : TMC;
  CurTime, StartTime: int64;
begin
  if Models.fItems.Count>0 then
    begin
      fTime     := TMC(Models.Best).ActivateTime;
      StartTime := fTime;
      CurTime   := 0; // for kill warning only...
      repeat
        if APM>0 then dec(APM) else
          begin
            Application.ProcessMessages;
            APM := APMmax;
          end;

        n := Models.Best;
        if Assigned(n.Next) then
          begin
            ActiveModel := n.Next;
            n.Next      := ActiveModel.next;
          end
        else
          begin
            ActiveModel                           := Models.Get;
            HT[HashKey(ActiveModel.ActivateTime)] := nil;
          end;

        if ActiveModel.Level > 0 then RedirectToLocal(ActiveModel) else
          begin
            ActiveModel.Model;
            ReleaseContainer(ActiveModel);
          end;

        inc(FExecuted);
        if FExecuted mod SendTimeFrequency=0 then SendTimeChanges;

        ActiveModel := Models.Best;
        if not Assigned(ActiveModel) then break;
        CurTime := ActiveModel.ActivateTime;
      until CurTime<>StartTime;
    end;

  ExecuteLocalModels;

  try if Options.UpdateAlways then RedrawAll; except End;
end;

procedure   TModelManager.Execute_SaveTime;  // TIME only (No LOG!)
{ Выполнить все модели шага моделирования (до следующего времени) }
var      { 700000 -> 30 sec }
  n : TMC;
  CurTime, StartTime: TTime;
begin
  if Models.fItems.Count>0 then
    begin
      fTime     := TMC(Models.Best).ActivateTime;
      StartTime := fTime;

      CurTime   := 0; // for kill warning only...
      repeat

        if APM>0 then dec(APM) else
          begin
            Application.ProcessMessages;
            APM := APMmax;
          end;

        n := Models.Best;
        if Assigned(n.Next) then
          begin
            ActiveModel := n.Next;
            n.Next      := ActiveModel.next;
          end
        else
          begin
            ActiveModel                           := Models.Get;
            HT[HashKey(ActiveModel.ActivateTime)] := nil;
          end;

        if ActiveModel.Level > 0 then
          RedirectToLocal(ActiveModel)
        else
          begin
            ActiveModel.Model; // где надо - вызовет GetResource и ReleaseResource.
            ReleaseContainer(ActiveModel);
          end;

        inc(FExecuted);
        if FExecuted mod SendTimeFrequency=0 then SendTimeChanges;

        ActiveModel:=Models.Best;
        if not Assigned(ActiveModel) then break else CurTime:=ActiveModel.ActivateTime;
        //if StopModeling then Break;

      until CurTime<>StartTime;
    end;

  ExecuteLocalModels;

  try if Options.UpdateAlways then RedrawAll; except End;
end;

procedure   TModelManager.Execute_SaveLog; // LOG & TIME
(*var      { 700000 -> 30 sec }
  p : TMC;
  CurTime, StartTime: TTime;
  s: string;
  o: TObject;*)
begin
(*  fTime := TMC(Models.Best).ActivateTime;
  StartTime := ExtractTime(PTime);

  PerformanceEvent(peStartEvent);
  repeat

    if APM>0 then dec(APM) else
      begin
        Application.ProcessMessages;
        APM := APMmax;
      end;

    P:=Models.Get;

    o := CutObjectPtr(P.fModel);
    s := '($'+SystemExchange(IntToStr(integer(o)),10,16) + ' as ' + o.ClassName + ').' +o.MethodName(CutMethodPtr(P.fModel));
    if o is TDLLLinker then s:=ChangeLength(s,50,true)+' '+TDLLLinker(o).LibName+'->'+TDLLLinker(o).ProcName;
    Log(ChangeLength(systemplus.TimeToStr(Time),10,true)+': '+s);

    P.Model;
    Containers.FreeItem(P);
    IncExecuted;

    P:=Models.Best;
    if not Assigned(P) then break else CurTime:=ExtractTime(P.ActivateTime);
    if Modeling.StopModeling then Break;

  until CurTime<>StartTime;
  PerformanceEvent(peStopEvent);

  try if Options.UpdateAlways then RedrawAll; except End;*)
end;

function    TModelManager.Empty:boolean;
begin
  Empty:=(Models.fItems.Count=0) and not fHaveLocalModels {and (fCurrentTest<0)};
end;

function    TModelManager.BestTime:int64;
begin
  with Models do
    if Assigned(Best) then result := TMC(Best).ActivateTime else result := 0;
end;

procedure   TModelManager.Draw(AImage : TImage);
begin
//  Models.DrawAt(AImage);
end;

procedure   TModelManager.RedrawAll;
Begin
  TimeCommander.SendedTime:=Time;
End;

procedure   TModelManager.SendTimeChanges;
Var
  e: TTime;
begin
  if fSendedTime=fTime then exit else fSendedTime := fTime;
  e:=Time;
  Dispatcher.SendMessage(Self, cmMaxTimeChanged, @E, nil, nil);
end;

function    TModelManager.GetSizeModelsList : integer;
Begin
  Result:=FModels.FItems.Capacity;
End;

procedure   TModelManager.ShowOptions;
begin
  SendTimeChanges;
End;

{$IFDEF ModelTypes}
procedure SaveModels;
var
  n: integer;
  f: TextFile;
begin
  StrModels.Sort;
  AssignFile(f,'e:\modeling.txt'); Rewrite(f);
  try
    for n:=0 to StrModels.Count-1 do
      Writeln(f,StrModels[n]);
  finally
    close(f);
  end;
end;
{$ENDIF}

//============================================================================
TYpe
  TItems = array[0..(High(integer) div 4) - 4] of TMC;
  PItems = ^TItems;
  TItems2 = array[1..(High(integer) div 4) - 4] of TMC;
  PItems2 = ^TItems2;

{function  TModelTree.Best: pointer;
begin
  if FItems.Count>0 then Result:=FItems.List[0] else Result:=nil;
end;}

{$IFNDEF NoAsm}
Procedure TModelTree.Add(A : TMC); stdcall;
var
  i  : integer;
  f  : PItems2; // indexing from 1
begin
  inc(Count);
  if Count>Width then Width := Count;
  i  := FItems.Add(a) + 1;
  f  := PItems2(FItems.List);
  if i > FMaxCount then FMaxCount := i;
  if i>1 then 
  Asm
    pushad
    push  esi
    push  edi

    mov  edx,i
    mov  edi,A
    mov  ecx,f
    mov  esi,[edi]    // Low  part of int64
    mov  eax,edx
    mov  edi,[edi+4]  // High part of int64
    sub  ecx,4

@while:
    shr  eax,1
    mov  ebx,[ecx+eax*4]  // B := F[i div 2]

    cmp  [ebx+4],edi
    jb   @break           // B.Time<=Time ?
    jne  @1
    cmp  [ebx],esi
    jbe  @break

@1:
    mov  [ecx+edx*4],ebx
    mov  edx,eax
    cmp  edx,1
    jnle @while

@break:
    mov  eax,a
    mov  [ecx+edx*4],eax

    pop  edi
    pop  esi
    popad
  End;
  Best := F[1];
end;

{$ELSE}
Procedure TModelTree.Add(A : TMC); stdcall;
var
  i  : integer;
  f  : PItems2; // indexing from 1
  at : TTime;
begin
  inc(Count);
  if Count>Width then Width := Count;
  i  := FItems.Add(a) + 1;
  f  := PItems2(FItems.List);
  if i > FMaxCount then FMaxCount := i;
  if i<=1 then exit;
  at := a.ActivateTime;
  while i>1 do
    if F[i div 2].ActivateTime<=at then break else
      begin
        F[i] := F[i div 2];
        i    := i div 2;
      end;
  F[i] := a;
end;
{$ENDIF}

Function  TModelTree.Get:TMC;
var
  c,n,nn,n1,n2: integer;
  p: TMC;
  f: PItems;
  at: TTime;
begin
  c:=FItems.Count;
  if C<1 then
    begin
      Result:=nil;
      exit;
    end;
  dec(Count);  
  f      := PItems(FItems.List); n:=0;
  Result := F[0];
  repeat
    n1 := n*2+1;
    if n1>=c then break;
    n2 := n1+1;
    if n2>=c then nn:=n1 else
      if TMC(F[n1]).ActivateTime<=TMC(F[n2]).ActivateTime then nn:=n1 else nn:=n2;
    F[n] := F[nn];
    n    := nn;
  until false;

  dec(c);
  FItems.Count := c;
  if c>0 then Best := F[0] else Best := nil;
  if n>=FItems.Count then exit;
  p            := F[c];
  at           := p.ActivateTime;

  while n>0 do
    begin
      nn   := ((n+1) div 2)-1;
      if at>=F[nn].ActivateTime then break;
      F[n] := F[nn];
      n    := nn;
    end;
  F[n] := p;
  if c>0 then Best := F[0] else Best := nil;
end;

Constructor TModelTree.Create;
begin
  inherited;
  fItems          := TTreeList.Create;
  {$IFNDEF DemoList} fItems.Capacity := 65535; {$ENDIF}
end;

Destructor  TModelTree.Destroy;
var i: integer;
begin
  if assigned(fItems) then
    for i:=0 to fItems.count-1 do
      DelModelContainer(TMC(fItems.list[i]));
  fItems.Free;
  inherited;
end;

initialization
//  StrModels:=TStringList.Create;

finalization
//  SaveModels;
//  RTLog('Events 0: '+ios(zeroevs));
//  RTLog('Another : '+ios(anotherevs));

end.
