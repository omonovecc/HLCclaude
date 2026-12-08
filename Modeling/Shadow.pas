unit Shadow;

interface

Uses
  Windows, Dialogs, VHDLTest, Classes, Forms, SysUtils,
  USystem, UDebug, UScheme, UDialog,
  {$IFDEF EKey}EKey2_unr,{$ENDIF}
  TimeNavigatorForm, Broadcasting, Constants, UConsts,
  {$IFDEF NewWInter}WinterSupport2{$ELSE}WinterSupport{$ENDIF},
  Modeling, EnvOptionsForm, SystemPlus, uWInterEditor,
  {$IFNDEF OldMDesktop} uDesktopManager, {$ENDIF}
  uLanguage, Phrase, uModelingOptionsForm;

procedure SetAnalyseProperty(f : boolean);
procedure SetModelingProperty(f : boolean);

{ Выполнить моделирование }
procedure Run(AProjectName, AFileName, ATitle : string);
{$IFDEF EKey}
procedure Run_(AProjectName, AFileName, ATitle : string);
{$ENDIF}

{ Выполнить шаг }
procedure Trace(AProjectName, AFileName, ATitle : string);
{$IFDEF EKey}
procedure Trace_(aProjectName,aFileName,aTitle : string);
{$ENDIF}

// Проверит схему
procedure Check(AProjectName, AFileName, ATitle : string);
{$IFDEF EKey}
procedure Check_(AProjectName, AFileName, ATitle : string);
{$ENDIF}

function  ContinueRun : boolean;

// Сбросить моделирование
function  ResetModeling:boolean;
procedure StopModeling;
Procedure FreeLibraries;

procedure ViewModelingTree;
procedure ModelingTreeClicked;
procedure TimeNavigatorClicked;
procedure ContactsBrowserClicked;
procedure MemoryBrowserClicked;
procedure TerminateModeling; { Снимает задачу, в которой идет моделирование }
procedure ShowInfoWindow;
procedure SetMenuHelp;
Procedure SaveModeling(FileName : string);
Procedure LoadModeling(FileName : string);
Procedure ShowComment;

Type
  TCompilingThread = class(TThread)
  private
    Scheme : TScheme;
    Name   : string;
    procedure   SynSetCompilingScheme;
{      procedure   SynAddWarning;
    procedure   SynAddError;}
  public
    procedure   SetCompilingScheme(AName : string);
    procedure   AddWarning;
    procedure   AddError;
    procedure   Execute; override;
    constructor Create(AScheme : TScheme);
  end;

Const
  CompilingThread     : TCompilingThread = nil;
  CompilingDeviceName : string = '';
{ TODO -oЛитвинов : Для выгрузки DLL и освобождения памяти TMemory }
Const
  HeapList : TNList = nil;

implementation

uses
  uDesktop, 
  ModelingSession, SessionTreeForm, CompileProcessForm, UMain,
  UCMConsts, UProjectInspector, UProject, UCorpus,
  UModelingStop, GiveService, UValueViewer, UCPUDesigner,
  FormPerformanceView, UVHDLCompilerBase, IntTypes, UMessageWindow;

{$IFDEF Andrew}
procedure SetModeID(s : string);
begin
  MainForm.InfoLabel.Caption:=S;
  MainForm.InfoLabel.Update;
end;
{$ENDIF}

Type
  TModelingThread = class(TThread)
    private
      Session : TModelingSession;
    public
      procedure   Execute; override;
      constructor Create(ASession : TModelingSession);
  end;

procedure ViewModelingTree;
begin
  ShowWindow(SessionTree);
end;

{========================= TModelingThread ===========================}
procedure   TModelingThread.Execute;
begin
  try
    Session.Process;
  except
  end;
end;

constructor TModelingThread.Create(ASession : TModelingSession);
begin
  inherited Create(True);
  Session:=ASession;
  Resume;
end;

{========================= TCompilingThread ===========================}
procedure   TCompilingThread.Execute;
begin
(*  Try
    TModelingSession.Create(Scheme);
  except
  end;*)
end;

constructor TCompilingThread.Create(AScheme : TScheme);
begin
  inherited Create(true);
  Scheme:=AScheme;
  Resume;
end;

procedure   TCompilingThread.SynSetCompilingScheme;
begin
  CompileProcess.CompilingSchemeLabel.Caption:=Name;
end;

procedure   TCompilingThread.SetCompilingScheme(AName : string);
begin
  Name:=AName;
  Synchronize(SynSetCompilingScheme);
end;

procedure   TCompilingThread.AddWarning;
begin
{  Synchronize(SysAddWarning);}
end;

procedure   TCompilingThread.AddError;
begin
{  Synchronize(SysAddError);}
end;

{======================================================================}
procedure SetAnalyseProperty(f : boolean);
begin
end;

procedure SetModelingProperty(f : boolean);
begin
end;

Procedure FreeLibraries;
var I : integer;
begin
  if HeapList=nil then exit;
  For I:=0 to HeapList.Count-1 do
    TObject(HeapList.Items[I]).Free;
  HeapList.Clear;
end;

function CompileScheme(AProject, AFile, ATitle : string; ACheckOnly : boolean):boolean;
begin
  CompilingDeviceName:=ATitle;
{  Result:=false;
  if not ACheckOnly and Options.ShowStartupOptions then
    if not EditOptionsComplete then exit;}

{  try}
    Session:=TModelingSession.Create(AProject, AFile, ATitle, ACheckOnly);
//    Session.ModelManager.AddOwnerless(OnStop, round(Options.TimeLimit), lvCheckTest);
//    Session.ModelManager.TimeLimit := round(Options.TimeLimit);
{  except
    Application.MessageBox('Ошибка компиляции','Error',0);
    exit;
  end;}
  Result:=true;
end;

procedure ViewResult; { Анализ результатов моделирования }
var t: TTime;
begin
{ Активизировать средства анализа результатов }
  t:=Session.ModelManager.Time;
  Dispatcher.SendMessage(nil, cmMaxTimeChanged, @t, nil, nil);

  if not Options.CLMode then
    begin
      ShowWindow(SessionTree);
      ShowWindow(TimeCommander);
    end;
  if not Options.CLMode or Options.NeedLoadModelingDesktop then
    {$IFDEF OldMDesktop}
    if (Length(Session.Model.ModelingState)>0) then
      LoadModelingDesktop(Session.Model.ModelingState)
    else
      OpenDebugWindow(SessionTree.TopScheme);
    {$ELSE}
    {$IFDEF DesktopManager}
    FormDesktopManager := TFormDesktopManager.Create(Application);
    {$ENDIF}
    {$ENDIF}
end;

procedure ModelingTreeClicked;
begin
  ViewModelingTree;
end;

procedure TimeNavigatorClicked;
begin
  ShowWindow(TimeCommander);
end;

procedure ContactsBrowserClicked;
begin
end;

procedure MemoryBrowserClicked;
begin
end;

{ Выполнить моделирование }
procedure SessionProcess;
begin
  Session.Process;
//  if Not Assigned(TimeCommander) then
//    Application.CreateForm(TTimeCommander,TimeCommander);
//  ViewResult;
//  OpenDebugWindow(SessionTree.TopScheme);
end;

Procedure InitPremodeling;
Begin
  {$IFDEF WithWInter}
  EraseWInter;
  {$ENDIF}  
  MyMessageDlg(Ph(phShowTileInfo), mtInformation, [mbOk], 'ShowTileInfo');
  CountContactModel:=0;
  CountCorpusModel :=0;
  CountSchemeModel :=0;
  MessageWindow.Clear;
End;

Procedure  ShowComment;
var
  C : TCorpus;
  S : TStringList;
  T : string;
begin
  if Options.CLMode then exit;
  C:=ProjectInspector.LoadCorpus(GetProject(Session.SessionTree.TopScheme.ProjectName),Session.SessionTree.TopScheme.FileName);
  if C<>nil then
    try
      if C.Comment<>'' then
        begin
          S:=TStringList.Create;
          try
            S.Text:=C.Comment;
            T:=S.Values[MainForm.LNGName];
            if T<>'' then
              MyMessageDlg(T +#13,mtInformation,[mbOk],0,Options.Data.ShowComment);
          finally
            S.Free;
          end;
        end;
    finally
      C.Free;
    end;
end;

Procedure InitModeling(C : TCorpus);
begin
  SetViewMode(vmViewMode);
  if TimeCommander=nil then
    Application.CreateForm(TTimeCommander,TimeCommander);
  {$IFDEF WithWinter}
  InitWinter{$IFDEF NewWInter}(C){$ENDIF};
  {$ENDIF}
  ViewResult;

  if Options.ShowComment then ShowComment;
end;

Function  ContinueRun : boolean;
Begin
  Result:=False;
  {$IFDEF WithWInter}
  if WInterCompileProjects<>s_Ok then exit;
  if WInterBeforeStart<>s_Ok then exit;
  {$ENDIF}

  Modeling.StopModeling:=False;
{  if Not Options.NoneStopModeling then
    if Options.TimeLimit<=Session.ModelManager.Time then
      begin
        if Options.TimeLimit<Session.ModelManager.Time then
          Options.TimeLimit:=Session.ModelManager.Time;
      end;}
  Result:=True;
  Application.ProcessMessages;
{ Выполнить моделирование устройства }
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  BeforeSimulateWInter;
  {$ENDIF}
  {$ENDIF}
  SessionProcess;
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  UpdateWInter;
  {$ENDIF}
  {$ENDIF}
End;

procedure testVHDL(AProjectName, AFileName, ATitle : string);
var CE : TObject;
begin
  TVHCManager.Create(Options.DefaultVHDLFile);
  try
    CE := VHDLManager.Work.GetEntity(StrToID(aTitle));
    if Assigned(CE) then CE.Free else
      MessageWindow.AddEditorMessage(erError, 'Entity not found',aProjectName, Options.DefaultVHDLFile, aTitle, Point(-1,0),0);
  finally
    VHDLManager.Free;
  end;
end;

{$IFDEF EKey}
Procedure Run(AProjectName, AFileName, ATitle : string);
var Ptr : pointer;
begin
  try
    if not RollExt(@Run_,@Trace,5,2,2,@Ptr) then
      raise Exception.Create('EKey not plugged/correct or port not valid');
    Run_(AProjectName, AFileName, ATitle);
  finally
    if Ptr<>nil then
      RollBack(@Run_,@Trace,Ptr);
  end;
end;
{$ENDIF}

procedure {$IFDEF EKey}Run_{$ELSE}Run{$ENDIF}(AProjectName, AFileName, ATitle : string);
var C : TCorpus;
begin
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if CloseWProjects<>s_Ok then exit;
  {$ENDIF}
  {$ENDIF}
  CompileMode := cmModeling;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
{  if Options.CLMode and Options.FlagVHDLTest then begin
    testVHDL(AProjectName, AFileName, ATitle); exit;
  end;}

  Modeling.StopModeling:=false;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}

  {$IFDEF Andrew} SetModeID('Running'); {$ENDIF}
  if not Assigned(Session) then // Если еще не в режиме мод-я - анализ
    begin
      if (AProjectName='') or (AFileName='') then exit else CompilingDeviceName:=ATitle;
      InitPremodeling;
      if not CompileScheme(AProjectName, AFileName, ATitle, false) then exit;
      {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}

      C:=ProjectInspector.LoadCorpus(GetProject(aProjectName),aFileName);
      try
        InitModeling(C);
      finally
        C.Free;
      end;
      CompileProcess.Hide;
    end
  else
    // если достигли предела моделирования, то выдаем окошко, чтобы юзер поменял предел
    if not(Options.NoneStopModeling) and (Options.TimeLimit<=Session.ModelManager.Time) then
      begin
//        Application.HandleException(Exception.Create(Ph(phReachedLimitModeling)));
        Application.MessageBox(PChar(Ph(phReachedLimitModeling)), 'HLCCAD', 0);
        if not EditOptionsComplete then Exit;
        Session.ModelManager.TimeLimit := Round(Options.TimeLimit);
      end;

  // Выполнить моделирование устройства
  if Options.CLMode and (length(Options.DefaultTestFile)>0) then // batch mode
    try
      ContinueRun;
    finally
      if options.FullOutputTesting then SaveModelingResultAsTest(ChangeFileExt(Options.DefaultTestFile,'')+'_m.tst');
    end
  else ContinueRun;
{$IFDEF Andrew}  SetModeID('Stoped'); {$ENDIF}
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
end;

// Выполнить шаг
{$IFDEF EKey}
procedure Trace(aProjectName,aFileName,aTitle : string);
var Ptr : pointer;
begin
  try
    if not RollExt(@Trace_,@Check,5,2,2,@Ptr) then
      raise Exception.Create('EKey not plugged/correct or port not valid');
    Trace_(AProjectName, AFileName, ATitle);
  finally
    if Ptr<>nil then
      RollBack(@Trace_,@Check,Ptr);
  end;
end;
{$ENDIF}

procedure {$IFDEF EKey}Trace_{$ELSE}Trace{$ENDIF}(aProjectName,aFileName,aTitle : string);
var C : TCorpus;
begin
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if CloseWProjects<>s_Ok then exit;
  {$ENDIF}
  {$ENDIF}
  CompileMode := cmModeling;
  Modeling.StopModeling:=false;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  if not Assigned(Session) then // Если еще не в режиме мод-я - анализ
    begin
      InitPremodeling;
      {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
      if not CompileScheme(AProjectName, AFileName, ATitle, false) then exit;
      C:=ProjectInspector.LoadCorpus(GetProject(aProjectName),aFileName);
      try
        InitModeling(C);
      finally
        C.Free;
      end;
    end;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  {$IFDEF WithWInter}
  if WInterCompileProjects<>s_Ok then exit;
  if WInterBeforeStart<>s_Ok then exit;
  {$ENDIF}
  Session.Trace;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
end;

{ Проверит схему }
{$IFDEF EKey}
Procedure SaveScheme(S : TScheme); forward;

Procedure Check(AProjectName, AFileName, ATitle : string);
var Ptr : pointer;
begin
  try
    if not RollExt(@Check_,@SaveScheme,5,2,2,@Ptr) then
      raise Exception.Create('EKey not plugged/correct or port not valid');
    Check_(AProjectName, AFileName, ATitle);
  finally
    if Ptr<>nil then
      RollBack(@Check_,@SaveScheme,Ptr);
  end;
end;
{$ENDIF}

procedure {$IFDEF EKey}Check_{$ELSE}Check{$ENDIF}(AProjectName, AFileName, ATitle : string);
begin
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  CompileMode := cmCheck;
  if Assigned(Session) then exit;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  InitPremodeling;
  CompilingDeviceName:=ATitle;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  CompileScheme(AProjectName, AFileName, ATitle, true);
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  Session.Free;
  Session:=nil;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
end;

Procedure SaveScheme(S : TScheme);
Begin
  try
    S.Modified:=True;
    if Assigned(S) then S.Save;
  finally
    S.Free;
  End;
End;

function ResetModeling:boolean;
Var S : TScheme;
begin
  Result:=False;
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  WInterSynMessages;
  if WinterPrepareClose<>s_Ok then exit;
  if FormCPUDesigner<>nil then
    begin
      FormCPUDesigner.Release;
      FormCPUDesigner:=nil;
    end;
  {$ENDIF}
  {$ENDIF}
  Result:=true;
  if not Assigned(Session) then Exit;
//  Session.Model.ModelingState := SaveModelingDesktop;
  try
    if not Options.CLMode and not Options.FlagVHDLTest then
      begin
        S:=ProjectInspector.LoadScheme(GetProject(Session.Model.ProjectName),Session.Model.Name,Session.Model.FileName);
        try
          S.ModelingStateFile := {$IFNDEF DesktopManager}SaveModelingDesktop{$ELSE}FormDesktopManager.GetModelingState{$ENDIF};
          S.Modified:=True; S.Save;
        finally
          S.Free;
        end;
      end;
  except
  end;
  Dispatcher.SendMessage(nil, cmCanCloseModelingSession, Session, @Result,nil);

  {$IFDEF WithWinter}
  {$IFNDEF NewWInter}
  WISupport.Free;
  {$ELSE}
  DoneWInter;
  {$ENDIF}
  {$ENDIF}

  CloseModelingWindows;
//  SendAppMessage(cmCloseModeling,0);
  Application.ProcessMessages;
//  if not Result then exit;

{  if Not Options.CLMode then
    SaveScheme(Session.TreeModel.GetScheme); !!!!!!!!!!!!!!}

{$IFDEF Debug}  OnReset:=true; {$ENDIF}

  {$IFNDEF NoValue}
  ValueAsPC:=nil;
  ValueAsSP:=nil;
  {$ENDIF}
  if assigned(FormModelPerformanceInfo) then FormModelPerformanceInfo.Release;

  {$IFDEF Andrew}  SetModeID('Reseting'); {$ENDIF}

  Dispatcher.SendMessage(nil, cmCloseModelingSession, Session, @Result,nil);
  SessionTree.CloseSession;

  {$IFDEF Andrew}  SetModeID('Done'); {$ENDIF}
  CompileProcess.Hide;
  TimeCommander.Release;
  TimeCommander:=nil;

//  FormDesktopManager.Release;
// !!! похоже был баг
  if (FormDesktopManager <> nil) then FormDesktopManager.Release;
  FormDesktopManager := nil;

{  SessionTree.Release;
  SessionTree := nil;}

  Session.Free; // нужно удалять после SessionTree!
  Session:=nil;
end;

procedure SetMenuHelp;
begin
{  with MainForm.MModelingRun do Begin
    HelpFile:=ProgramPath+'HELP\model.hlp';
    HelpContext:=hlRun;
  end;
  with MainForm.MModelingCheck do begin
    HelpFile:=ProgramPath+'HELP\model.hlp';
    HelpContext:=hlCheck;
  end;
  with MainForm.MModelingTrace do begin
    HelpFile:=ProgramPath+'HELP\model.hlp';
    HelpContext:=hlTrace;
  end;
  with MainForm.MModelingReset do begin
    HelpFile:=ProgramPath+'HELP\model.hlp';
    HelpContext:=hlResetModeling;
  end;
  with MainForm.MModelingTree do begin
    HelpFile:=ProgramPath+'HELP\model.hlp';
    HelpContext:=hlModelingTree;
  end;
  with MainForm.MModelingTime do begin
    HelpFile:=ProgramPath+'HELP\model.hlp';
    HelpContext:=hlTimeNavigator;
  end;}
end;

procedure StopModeling;
begin
  Modeling.StopModeling:=true;
end;

procedure TerminateModeling;
{ Снимает задачу, в которой идет моделирование - на случай если
 модель зациклилась или повисла, например }
begin
end;

procedure ShowInfoWindow;
begin
  CompileProcess.HideDisabled:=True;
  ShowWindow(CompileProcess);
end;

Procedure SaveModeling(FileName : string);
Var S : TFileSaver;
Begin
  s:=TFileSaver.Create('e:\hlccad.mss');
  try
    Session.Save(s);
  finally
    s.Free;
  end;
End;

Procedure LoadModeling(FileName : string);
Var S : TFileLoader;
Begin
  s:=TFileLoader.Create('e:\hlccad.mss');
  try
    Session.Load(s);
  finally
    s.Free;
  end;
End;

end.