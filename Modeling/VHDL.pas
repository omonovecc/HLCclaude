{
  - иерархия
   + Очередь активных прпоцессов надо глобальную, а не лок. в архитектуре
   + дизассемблер - очищать файл нужно только при старте системы!
   - заглушка - менять местами операнды в процессах связи если надо (пока Слава не исправит)
   - команда пересылки сигнал-сигнал
   - оптимизировать вывод в массив констант
   - если массив индексируется только константами - раздельный список активностей
     (код должен быть таким же, как если бы это были переменные)

   - Слава возвращает пустой список активностей для процессов
     связи схемы с компонентами
   - Слава пересылает всегда со схемы на компонент, а надо с выхода на вход
   - TVHSignal.DirType  неверно устанавливается (3 для входов и для выходов)

  - IF
  - нормальные (импортированные) имена переменных и сигналов
  - доступ к элементам массива - оптимизировать (неэффективный код)

  + const (n)
  + многоразрядные контакты VHDL-корпуса
  + SINGLE var declarastion section in DizAsm
  + variable reuse tehnology

  + на схеме TSchemeModel вызывается Exec
  + const (1)
  + InternalSignal (1)
  + Автозапуск всех прпоцессов в момент инициализации

  + array
  + InternalSignal(n)
  ???- операции логики с векторами (LAND, LOR, LXOR, LNOT)

 Сигнал и переменная могут быть размером >1 - тогда связываются и пересылаются
 только одной размерности ?}

unit VHDL;

interface

uses
  VHDL_Engine, VHDLConst, IntTypes, LineModel, CorpusModel, ContactModel, SystemPlus,
  UVHDLCompilerBase, UVHDLBase, Classes, SysUtils, uMessageWindow;

const
  DebugFileName = 'E:\VHDL_CODE.TXT';
  InitialESS    = 'U'; // initial value for external signal state

Type
  TProcess      = class;
  TArchitecture = class;

  TSignal  = class(TPublic)
    Name      : string;
    Processes : TList;         // список процессов, которые нужно активизировать
    procedure   _Out(const aValue: TLogicState); virtual; abstract;
    function    _In:TLogicState; virtual; abstract;
    procedure   AboutMyself(D : TStrings); {$IFDEF Debug} override; {$ELSE} virtual; {$ENDIF}
  end;

  TExtSignalArray = class;
  TExtSignal    = class(TSignal) // внешний контакт - связывает HLCCAD и переменную VHDL
    SignalType  : TOutType;      // otNormal, otZ, otOE, otOC
    Value       : char;          // что читается с линии
    SettedValue : char;          // что уже подано на линию (при иниц. - '-')
    Line        : TLine;         // для транспортировки сигналов наружу и обратно
    Owner       : TArchitecture; // TArchitecture
    Master      : TExtSignalArray;

    constructor Create (aOwner : TArchitecture; aPattern: TVHSignal; aLine: TLine);
    constructor CreateAsArrayItem(aMaster : TExtSignalArray; aLine: TLine);
    procedure   Changed(aNewValue: char);
    procedure   _Out(const aValue: TLogicState); override;
    function    _In:TLogicState;                 override;
  end;

  TIntSignalArray = class;
  TIntSignal = class(TSignal)
    Owner       : TArchitecture; // TArchitecture
    Master      : TIntSignalArray;
    Value       : TLogicState;

    constructor Create (aOwner : TArchitecture; aPattern: TVHSignal);
    constructor CreateAsArrayItem(aMaster : TIntSignalArray);
    procedure   _Out(const aValue: TLogicState); override;
    function    _In:TLogicState;                 override;
  end;

  TIntSignalArray = class(TSignal) // array of TIntSignal
    Items : TVHDLArray; // массив элементов TIntSignal
    Owner : TArchitecture; // TArchitecture
    constructor Create (aOwner : TArchitecture; aPattern: TVHSignal);
    destructor  destroy; override;
    procedure   _Out(const aValue: TLogicState); override;
    function    _In:TLogicState;                 override;
    procedure   AboutMyself(D : TStrings); override; 
  end;

  TExtSignalArray = class(TIntSignalArray)
    constructor Create (aOwner : TArchitecture; aPattern: TVHSignal; aContact: TContactModel);
    destructor  destroy; override;
  end;

  TEntity = class(TPublic)
    Arch             : TArchitecture;
    Name             : string;
    constructor Create(const aVHDLFile,aName : string; aCorpus: TVHDLLinker);
    constructor CreateAsComponent(const CE : TVHEntity; var QUE: pointer);
    {$IFDEF Debug}
    procedure   AboutMyself(D : TStrings); override;
    {$ENDIF}
  end;

  PProcess = ^TProcess;
  TArchitecture = class(TPublic)
    Owner              : TEntity;
    Vars               : TVHDLVariableManager;
    Name               : string;
    ExtSignals,Signals : TList; // TExtSignal
    LMem, GMem         : TMemoryManager; // память под локальные (Process) и глобальные (Entity) переменные
    Processes          : TList;
    ActiveQUE          : PProcess;
    Components         : TList; // TEntity
    constructor create(aOwner: TEntity; aEntity: TVHEntity; aCorpus: TVHDLLinker; var aQUE: pointer);
    constructor CreateAsComponent(aOwner: TEntity; aEntity: TVHEntity; var aQUE: pointer);
    procedure   Decode;
    procedure   ExecActiveProcesses;
    {$IFDEF Debug}
    procedure   AboutMyself(D : TStrings); {$IFDEF Debug} override; {$ENDIF}
    {$ENDIF}
  end;

  TProcess = class(TPublic)
    Name        : string;
    Owner       : TArchitecture;
    State       : TProcessState;
    Next        : TProcess;      // for que
    Code        : TVHDLEngine;

    constructor Create(aOwner: TArchitecture; aPattern: TVHProcess);
    procedure   Activate; // bring to ActiveQUE
    procedure   Execute;
    // compiling
    procedure   _MainCommand(aCommand: TVHCommand);

    function    _ResultCommand(aCommand: TVHCommand):TVHDLVariable;
    function    _AddrCommand(aCommand: TVHCommand):TVHDLVariable;

    function    _in(aCommand: TVHSignal):TVHDLVariable;
    procedure   _out(aDest: TVHSignal; aSrc: TVHDLVariable);
    procedure   out_array(aDest: TIntSignalArray; aSrc: TVHDLArray);
    {$IFDEF Debug}
    procedure   AboutMyself(D : TStrings); override;
    {$ENDIF}
  end;

implementation

Uses
  UVHDLViewer;

procedure   TSignal.AboutMyself(D : TStrings);
begin
  try
    d.Add(ClassName+Name+'='+LogicStateSymbols[_in]);
  except
    d.Add(ClassName+Name+'=???');
  end;
end;
//==========================================================================

{$IFDEF Debug}
procedure   TEntity.AboutMyself(D : TStrings);
begin
  d.Add('');
  d.Add(ClassName+Name);
  Arch.AboutMyself(D);
end;
{$ENDIF}

constructor TEntity.Create(const aVHDLFile,aName : string; aCorpus: TVHDLLinker);
var
  CE  : TVHEntity;
begin
  TVHCManager.Create(aVHDLFile);
  try
    TVHDLViewerForm.Create_(VHDLManager);

    CE   := VHDLManager.Work.GetEntity(aName);
//________________________________________________________________________

    Name := CE.Name;
    Arch := TArchitecture.Create(Self, CE, aCorpus, aCorpus.QUE);
//________________________________________________________________________
  finally
    VHDLManager.Free;
  end;
  CE.Free;
end;

constructor TEntity.CreateAsComponent(const CE : TVHEntity; var QUE: pointer);
begin
  Name := CE.Name;
  Arch := TArchitecture.CreateAsComponent(Self, CE, QUE);
end;
//________________________________________________________________________

//    Items : TVHDLArray; // массив элементов TIntSignal
//    Owner : TArchitecture; // TArchitecture
procedure   TIntSignalArray.AboutMyself(D : TStrings);
var
  i: integer;
  s: string;
begin
  s := '';
  for i:=0 to Items.Count-1 do
    s := s + LogicStateSymbols[TSignal(PPointerList(Items.Value)^[i])._In];
  D.Add(classname+'.'+Name+ '='+s);  
end;

constructor TIntSignalArray.Create (aOwner : TArchitecture; aPattern: TVHSignal);
var i: integer;
begin
  aPattern.SignalModel := Self;
  Name                 := aPattern.Name;
  Owner                := aOwner;
  Items                := aOwner.vars.MakeArray(vtSignal, aPattern);
  Processes            := TList.Create;
  for i:=0 to Items.Count-1 do
    PPointerList(Items.Value)[i] := TIntSignal.CreateAsArrayItem(Self);
end;

destructor  TIntSignalArray.destroy;
var i: integer;
begin
  for i:=0 to Items.Count-1 do
    TObject(PPointerList(Items.Value)[i]).Free;
  Items.Free;
  inherited;
end;

procedure   TIntSignalArray._Out(const aValue: TLogicState);
begin
  raise exception.create('Invalid call');
end;

function    TIntSignalArray._In:TLogicState;
begin
  raise exception.create('Invalid call');
end;

// -------------------- TExtSignalArray ---------------------------------------
constructor TExtSignalArray.Create (aOwner : TArchitecture; aPattern: TVHSignal; aContact: TContactModel);
var
  i: integer;
  s: TExtSignal;
begin
  aPattern.SignalModel := Self;
  Name                 := aPattern.Name;
  Owner                := aOwner;
  Items                := aOwner.vars.MakeArray(vtSignal, aPattern);
  Processes            := TList.Create;
  if Items.Count<>aContact.Lines.Count then RE('Несовпадение размерности контакта схемы и VHDL-модели ');
  for i:=0 to Items.Count-1 do
    begin
      s := TExtSignal.CreateAsArrayItem(Self, aContact.Lines.Lines[i]);
      s.Name := aContact.Name + '[' + inttostr(i) + ']';
      PPointerList(Items.Value)[i] := s;
    end;
end;

destructor  TExtSignalArray.destroy;
begin
  inherited;
end;

// ----------------------------------------------------------------------------

constructor TIntSignal.Create (aOwner : TArchitecture; aPattern: TVHSignal);
begin
  aPattern.SignalModel := Self;
  Owner                := aOwner;
  Name                 := aPattern.Name;
  Processes            := TList.create;
end;

constructor TIntSignal.CreateAsArrayItem(aMaster : TIntSignalArray);
begin
  Master    := aMaster;
  Owner     := aMaster.Owner;
  Processes := aMaster.Processes;
end;

procedure   TIntSignal._Out(const aValue: TLogicState);
var i: integer;
begin
  if Value=aValue then exit else Value:=aValue;
  for i:=0 to Processes.Count-1 do
    TProcess(Processes.list[i]).Activate;
end;

function    TIntSignal._In:TLogicState;
begin
  result := Value;
end;
//________________________________________________________________________

constructor TExtSignal.CreateAsArrayItem(aMaster : TExtSignalArray; aLine: TLine);
begin
  Master    := aMaster;
  Owner     := aMaster.Owner;
  Processes := aMaster.Processes;
  Line      := aLine;
  Line.SetVHDLsignal(Self);
end;

constructor TExtSignal.Create (aOwner : TArchitecture; aPattern: TVHSignal; aLine: TLine);
begin
  Owner                := aOwner;
  Processes            := TList.Create;
  SettedValue          := '-';
  Line                 := aLine;
  Value                := InitialESS;
  Name                 := aPattern.Name;
  aPattern.SignalModel := self;
  Line.SetVHDLsignal(Self);
end;

procedure   TExtSignal._Out(const aValue: TLogicState);
begin
  Line.ChangeR(signalType, SettedValue, LogicStateSymbols[aValue]);
  SettedValue := LogicStateSymbols[aValue];
end;

function    TExtSignal._In:TLogicState;
begin
  result := SymbolsLogicState[Value];
end;

procedure   TExtSignal.Changed(aNewValue: char);
var i : integer;
begin
  if Value = aNewValue then exit else Value := aNewValue;
  for i:=0 to Processes.count-1 do
    TProcess(Processes.list[i]).Activate;
end;
// ___________________________________________________________________________________

function FindSignal(aList: TList; aName: string):TSignal;
var i: integer;
begin
  for i:=0 to aList.count-1 do
    if TSignal(aList.list[i]).Name = aName then
      begin
        result := aList.list[i];
        exit;
      end;
  result := nil;
end;

procedure BAL(p : TVHProcess);
var
  c: TVHCommand;
  o,q: TVHSignal;
begin
  c := p.Commands[0]; // Group
  c := TObject(C.Operands[0]) as TVHCommand; // MOV
  o := TObject(C.Operands[0]) as TVHSignal;
  q := TObject(C.Operands[1]) as TVHSignal;
  case q.DirType of
    1: begin
         C.Operands[0] := O; C.Operands[1] := Q;
         if p.Activities.IndexOf(O)<0 then
           p.Activities.Add(O);
       end;
    2: begin
         C.Operands[0] := Q; C.Operands[1] := O;
         if p.Activities.IndexOf(Q)<0 then
           p.Activities.Add(Q);
       end;
    3: case o.DirType of
         1: begin
              C.Operands[0] := Q; C.Operands[1] := O;
              if p.Activities.IndexOf(Q)<0 then
                p.Activities.Add(Q);
            end;
         2: begin
              C.Operands[0] := O; C.Operands[1] := Q;
              if p.Activities.IndexOf(O)<0 then
                p.Activities.Add(O);
            end;
         else re('Unknown DirType')
       end;
    else re('Unknown DirType')
  end;
end;

{$IFDEF Debug}
procedure   TArchitecture.AboutMyself(D : TStrings);
var i: integer;
begin
  for i:=0 to ExtSignals.count-1 do TSignal(ExtSignals.list[i]).AboutMyself(D);
  for i:=0 to Signals.count-1 do TSignal(Signals.list[i]).AboutMyself(D);
  d.Add('Processes count: '+ios(Processes.Count));
  for i:=0 to Processes.count-1 do TProcess(Processes.list[i]).AboutMyself(D);
  d.Add('Components count: '+ios(Components.Count));
  for i:=0 to Components.count-1 do TEntity(Components.list[i]).AboutMyself(D);
end;
{$ENDIF}

constructor TArchitecture.create(aOwner: TEntity; aEntity: TVHEntity; aCorpus: TVHDLLinker; var aQUE: pointer);
var
  i,j : integer;
  c : TContactModel;
  s : TVHSignal;
  t : TSignal;
  com : TVHComponent;
  en: TEntity;
begin
  ActiveQUE   := @aQUE;
  Owner       := aOwner;
  Signals     := TList.create;
  ExtSignals  := TList.create;
  Processes   := TList.create;
  Name        := aOwner.Name;
  Vars        := TVHDLVariableManager.Create;
  // переменные архитектуры
{  for i:=0 to aEntity.Variables.Count-1 do
    begin
      v := aPattern.Variables.list[i];
    end;}
  // создаем внешние сигналы (контакты на корпусе)
  for i:=0 to aEntity.Signals.count-1 do
    begin
      s := TVHSignal(aEntity.Signals.list[i]);
      c := aCorpus.FindContactPerName(pChar(S.Name));
      if not assigned(c) then aCorpus.Error(erError,'Не найден контакт '+S.Name,-1,nil) else
        if TVHCType(s.VarType).BaseType=vbARRAY then
          ExtSignals.Add(TExtSignalArray.Create(Self, s, c))
        else
          ExtSignals.Add(TExtSignal.create(Self, S, c.Lines.Lines[0]));
    end;

  if MessageWindow.Errors>0 then Abort;

  // внутренние контакты (на схеме)
  if aEntity.Arch=nil then
    begin
      aCorpus.Error(erError,'Not found architecture '+aEntity.Name,-1,nil);
      Abort;
    end;
  for i:=0 to aEntity.Arch.Signals.count-1 do
    begin
      s := TVHSignal(aEntity.Arch.Signals.list[i]);
      if TVHCType(s.VarType).BaseType=vbARRAY then
        Signals.Add(TIntSignalArray.Create(self, s))
      else
        Signals.Add(TIntSignal.Create(self, s));
    end;

  if MessageWindow.Errors>0 then Abort;

  for i:=0 to aEntity.Arch.Processes.Count-1 do
    Processes.Add(TProcess.Create(Self, aEntity.Arch.Processes.List[i]));

  if MessageWindow.Errors>0 then Abort;

  // компоненты
  Components := TList.Create;
  for i:=0 to aEntity.Arch.Components.count-1 do
    begin
      com            := aEntity.Arch.Components.list[i];
      com.FullEntity := VHDLManager.Work.GetEntity(Com.Entity.Name);
      en             := TEntity.CreateAsComponent(com.FullEntity, aCorpus.QUE);
      components.Add(en);
      for j:=0 to com.Entity.Signals.count-1 do
        begin
          s := com.Entity.Signals.list[j];
          t := FindSignal(en.Arch.ExtSignals, s.Name);
          if Assigned(t) then s.SignalModel:=t else
            raise exception.create('signal '+s.name+' not found in '+Name);
        end;
      { TODO : Build actibity list - ПОКА сЛАВКА НЕ ИСПРАВИТ СВОИ БАГИ }
      for j:=0 to com.Processes.count-1 do
        BAL(com.Processes.list[j]);
      // нужно построить процессы, связывающие компонент и схему
      // там есть сигналы из com.Entity (s.ForwardSignal - на реальном
      for j:=0 to com.Processes.count-1 do
        Processes.Add(TProcess.create(self, com.Processes.list[j]));
    end;

  if MessageWindow.Errors>0 then Abort;

  Decode;
end;

constructor TArchitecture.CreateAsComponent(aOwner: TEntity; aEntity: TVHEntity; var aQUE: pointer);
var
  i,j : integer;
  s : TVHSignal;
  t : TSignal;
  com : TVHComponent;
  en: TEntity;
begin
  ActiveQUE   := @aQUE;
  Owner       := aOwner;
  Signals     := TList.create;
  ExtSignals  := TList.create;
  Processes   := TList.create;
  Name        := aOwner.Name;
  Vars        := TVHDLVariableManager.Create;
  // переменные архитектуры
{  for i:=0 to aEntity.Variables.Count-1 do
    begin
      v := aPattern.Variables.list[i];
    end;}
  // создаем внешние сигналы (контакты на корпусе)
  for i:=0 to aEntity.Signals.count-1 do
    begin
      s := TVHSignal(aEntity.Signals.list[i]);
      if TVHCType(s.VarType).BaseType=vbARRAY then
        ExtSignals.Add(TIntSignalArray.Create(self, s))
      else
        ExtSignals.Add(TIntSignal.Create(self, s));
    end;

  // внутренние контакты (на схеме)
  for i:=0 to aEntity.Arch.Signals.count-1 do
    begin
      s := TVHSignal(aEntity.Arch.Signals.list[i]);
      if TVHCType(s.VarType).BaseType=vbARRAY then
        Signals.Add(TIntSignalArray.Create(self, s))
      else
        Signals.Add(TIntSignal.Create(self, s));
    end;

  for i:=0 to aEntity.Arch.Processes.Count-1 do
    Processes.Add(TProcess.Create(Self, aEntity.Arch.Processes.List[i]));

  // компоненты
  Components := TList.Create;
  for i:=0 to aEntity.Arch.Components.count-1 do
    begin
      com            := aEntity.Arch.Components.list[i];
      com.FullEntity := VHDLManager.Work.GetEntity(Com.Entity.Name);
      en             := TEntity.CreateAsComponent(com.FullEntity, aQUE);
      components.Add(en);
      for j:=0 to com.Entity.Signals.count-1 do
        begin
          s := com.Entity.Signals.list[j];
          t := FindSignal(en.Arch.ExtSignals, s.Name);
          if Assigned(t) then s.SignalModel:=t else
            raise exception.create('signal '+s.name+' not found in '+Name);
        end;
      { TODO : Build actibity list - ПОКА сЛАВКА НЕ ИСПРАВИТ СВОИ БАГИ }
      for j:=0 to com.Processes.count-1 do
        BAL(com.Processes.list[j]);
      // нужно построить процессы, связывающие компонент и схему
      // там есть сигналы из com.Entity (s.ForwardSignal - на реальном
      for j:=0 to com.Processes.count-1 do
        Processes.Add(TProcess.create(self, com.Processes.list[j]));
    end;
  // decode architecture
  Decode;
end;

procedure   TArchitecture.Decode;
var
  l: TStringList;
  i: integer;
begin
  L := TStringList.Create;
  L.Add('______________ Architecture of '+name+' ____________________');
  if Processes.Count>0 then TProcess(Processes.list[0]).Code.DecodeVariables(L);
  for i:=0 to Processes.Count-1 do TProcess(Processes.list[i]).Code.DecodeInstructions(L);
  StringListToFile(L,DebugFileName, omAppend);
  L.Free;
end;

procedure   TArchitecture.ExecActiveProcesses;
var p: TProcess;
begin
  while assigned(ActiveQUE^) do
    begin
      p          := ActiveQUE^;
      ActiveQUE^ := p.next;
      p.Execute;
    end;
end;
// ____________________________________ TProcess _______________________________________

procedure   TProcess.Activate;
begin
  if State<>psSuspended then exit else State := psActive;
  Next             := Owner.ActiveQUE^;
  Owner.ActiveQUE^ := Self;
end;

procedure   TProcess.Execute;
begin
  if State<>psActive then exit else State := psExecuted;
  Code.Execute;
  State   := psSuspended;
end;

function ProcessStateToStr(aState: TProcessState):string;
begin
  case aState of
    psSuspended : result :='Suspended';
    psActive    : result :='Active';
    psExecuted  : result :='Executed';
    else re('Unknown process state');
  end;
end;

{$IFDEF Debug}
procedure   TProcess.AboutMyself(D : TStrings);
begin
//  D.Add(className+ ' ' +Name + ' '+ProcessStateToStr(State));
end;
{$ENDIF}

constructor TProcess.Create(aOwner: TArchitecture; aPattern: TVHProcess);
var
  i : integer;
  s : TVHSignal;
//  v : TVHVariable;
  m : TSignal;
begin
  Code         := TVHDLEngine.create(aOwner.Vars, aOwner.Name+'.'+aPattern.name);
  Name         := aPattern.name;
  Owner        := aOwner;
  // make variables for process
{  for i:=0 to aPattern.Variables.Count-1 do
    begin
      v := aPattern.Variables.list[i];
    end;}
  for i:=0 to aPattern.Activities.count-1 do
    begin
      s := TObject(aPattern.Activities.List[i]) as TVHSignal;
      m := TObject(s.SignalModel) as TSignal;
      m.Processes.Add(Self);
    end;
  for i:=0 to aPattern.Commands.count-1 do
    _MainCommand(aPattern.Commands.list[i]);
  Code.Add(cmStop, nil, nil);
  Activate; // initial section!
end;

// Возвращает элемент
function TProcess._ResultCommand(aCommand: TVHCommand):TVHDLVariable;
var
  op1,op2 : pointer;
  o1,o2   : TVHDLVariable;
  a       : TVHDLArray;
  d       : TVHDLArrayDimension;
  ad      : integer;
begin
  case aCommand.Code of
    voNOT:
      begin
        op1    := aCommand.Operands.list[0];
        if TObject(op1) is TVHCommand then o1 := _ResultCommand(op1) else o1 := _In(op1);
        code.Add(cmLNOT, atREL, vrMP, o1.Value,    atREL, vrMP, o1.Value);
        result := o1;
      end;
    voAND, voOR, voXOR :
      begin
        op1 := aCommand.Operands.list[0];
        op2 := aCommand.Operands.list[1];
        if TObject(op1) is TVHCommand then o1 := _ResultCommand(op1) else o1 := _In(op1);
        if TObject(op2) is TVHCommand then o2 := _ResultCommand(op2) else o2 := _In(op2);
        case aCommand.Code of
          voAND : Code.Add(cmLAnd, o1.Value, o2.Value); // MakeCommand(cAnd, o1.Value, o2.Value);
          voOR  : Code.Add(cmLOr, o1.Value, o2.Value); // MakeCommand(cOr, o1.Value, o2.Value);
          voXOR : Code.Add(cmLXor, o1.Value, o2.Value); // MakeCommand(cOr, o1.Value, o2.Value);
          else RE('VHDL compiling internal error #137');
        end;
        result := o1;
        Code.Vars.FreeVariable(o2);
      end;
    voArrayItem: // Dest array variable, index1, index2,...
      begin { TODO : For IntSugnal array only }
        o2 := Code.vars.MakeVariable(vtULogic, nil);

        // for check const dim.
        op1 := aCommand.Operands.list[0];
        a   := TVHDLArray(TIntSignalArray(TVHSignal(Op1).SignalModel).Items);
        op1 := aCommand.Operands.list[1];
        d   := a.Dimensions.list[0];
        if TObject(op1) is TVHConstant then // constant indexes!
          begin
            ad := PInteger(TVHConstant(op1).Value)^; // start index
            ad := ad - d.LowIndex;
            if d.LowIndex>d.HighIndex then ad := -ad;
            ad := ad*D.Weight + integer(a.Value);
            code.Add(cmIn, atRel, vrMP, o2.Value,  atDir, vrMP, ppointer(ad)^);
          end
        else
          begin // common alg.
            o1 := _AddrCommand(aCommand);
            code.Add(cmIn, atRel, vrMP, o2.Value,  atDblRelReg, vrMP, o1.Value);
            code.Vars.FreeVariable(o1);
          end;
        result := o2;
      end;
    else raise exception.create('Unknown command');
  end;
end;

// возвращает адрес элемента (для левых частей выражений) (integer!!!)
function TProcess._AddrCommand(aCommand: TVHCommand):TVHDLVariable;
var
  op1 : pointer;
  o1  : TVHDLVariable;
  a   : TVHDLArray;
  d   : TVHDLArrayDimension;
  ad  : integer;
begin
  case aCommand.Code of
    voArrayItem: // Dest array variable, index1, index2,...
      begin { TODO : For IntSugnal array only }
        op1 := aCommand.Operands.list[0];
        a   := TVHDLArray(TIntSignalArray(TVHSignal(Op1).SignalModel).Items);

        op1 := aCommand.Operands.list[1];
        d   := a.Dimensions.list[0];
        if TObject(op1) is TVHConstant then
          begin
            o1 := Code.vars.MakeVariable(vtInteger, nil);
            ad := PInteger(TVHConstant(op1).Value)^; // start index
            ad := ad - d.LowIndex;
            if d.LowIndex>d.HighIndex then ad := -ad;
            ad := ad*D.Weight + integer(a.Value);
            Code.Add(cmMOV, atREL, vrMP, o1.Value,   atDIR, vrMP, pointer(ad));
          end
        else
          begin
            if TObject(op1) is TVHCommand then o1 := _ResultCommand(op1) else
              if TObject(op1) is TVHSignal then o1 := _In(op1)
                else raise exception.create('Unknown operand type');

            if d.LowIndex<>0 then Code.Add(cmSUB, atRel, vrMP, o1.Value,   atDir, vrMP, pointer(D.LowIndex));
            if d.LowIndex>d.HighIndex then Code.Add(cmNEG, atRel, vrMP, o1.Value,   atRel, vrMP, o1.Value);
            if D.Weight<>1 then Code.Add(cmMUL, atRel, vrMP, o1.Value,   atDir, vrMP, pointer(D.Weight));

            // надо заполнить для остальных измерений!

            Code.Add(cmADD, atREL, vrMP, o1.Value,   atDIR, vrMP, a.Value);
          end;

        result := o1;
      end;
    else raise exception.create('Unknown command');
  end;
end;

function TProcess._in(aCommand: TVHSignal):TVHDLVariable;
begin
  if TVHCType(aCommand.VarType).BaseType<>vbARRAY then
    begin
      Result := Code.Vars.MakeVariable(vtULogic, aCommand);
      Code.Add(cmIn, atRel, vrMP, result.Value,    atDir, vrMP, aCommand.SignalModel);
      exit;
    end;
  Result := Code.Vars.MakeArray(vtULogic, aCommand);
  Code.Add(cmRep, atDIR, vrMP, pointer(TVHDLArray(result).Count),  atDIR, vrMP, pointer((SizeOf(TLogicState) shl 16) or SizeOf(TSignal)));
  Code.Add(cmIn,  atREL, vrMP, TVHDLArray(result).Value,    atRel, vrMP, TIntSignalArray(ACommand.SignalModel).Items.Value);

//  result    := Vars.MakeInVariable(vtLogicState, aCommand);
//  if Assigned(result) then exit; // этот сигнал уже загружен в своб. переменную!
//  Vars.RegInVariable(result, aCommand);
end;

procedure TProcess._out(aDest: TVHSignal; aSrc: TVHDLVariable);
begin
  if TVHCType(aDest.VarType).BaseType=vbARRAY then
    begin
      Out_Array(aDest.SignalModel, TVHDLArray(aSrc));
      exit;
    end;
  Code.Add(cmOut, atDir, vrMP, aDest.SignalModel, atRel, vrMP, aSrc.Value);
end;

procedure TProcess.out_array(aDest: TIntSignalArray; aSrc: TVHDLArray);
begin
  Code.Add(cmRep, atDIR, vrMP, pointer(aSrc.Count),  atDIR, vrMP, pointer((SizeOf(TSignal) shl 16) or SizeOf(TLogicState)));
  Code.Add(cmOut, atREL, vrMP, aDest.Items.Value,    atRel, vrMP, aSrc.Value);
end;

procedure   TProcess._MainCommand(aCommand: TVHCommand);
var
  i       : integer;
  op1,op2 : pointer;
  src,dst : TVHDLVariable;
begin
  case aCommand.Code of
    voGroup:
      for i:=0 to aCommand.Operands.count-1 do
        _MainCommand(aCommand.Operands.list[i]);
    voMov: // Source, Dest.    (TVHSignal, TVHCommand)
      begin
        op1 := aCommand.Operands.list[0];
        op2 := aCommand.Operands.list[1];
        // Get SOURCE variable VALUE
        if TObject(op1) is TVHCommand then src := _ResultCommand(op1) else
          if TObject(op1) is TVHSignal then src := _In(op1) else
            if TObject(op1) is TVHConstant then src := Code.Vars.MakeConst(vtULogic,op1) else
              raise exception.create('Unknown operand type');

        if TObject(op2) is TVHCommand then
          begin
            dst := _AddrCommand(op2);
            Code.Add(cmOut, atDblRelReg, vrMP, Dst.Value,   atRel, vrMP, src.Value);
            Code.Vars.FreeVariable(Dst);
          end
        else
          if TObject(op2) is TVHSignal then _Out(TVHSignal(op2), src)
            else raise exception.create('Unknown operand type');
        Code.Vars.FreeVariable(Src);
        
      end;
    else RE('Unknown command');
  end;
end;

initialization
//  if FileExists(DebugFileName) then DeleteFile(DebugFileName);

end.
