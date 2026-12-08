library Port_SM;

uses
  windows, sysutils, ModelLibrary,
  BaseExtModel,
  IntTypes in '..\Units\IntTypes.pas',
  SystemPlus,
  ExtSoft in '..\UnitsPlus\ExtSoft.pas',
  ipcthrd in '..\UnitsPlus\ipcthrd.pas',
  Port_SMDef in '..\Units\Port_SMDef.pas';

Type
{================================================
           D       PS      PC      Delay   Time
  HLCCAD | RW      W       R       RW0     R
     Ext | RW      R       W       RW1     W

 В модели можно указать внешний исполняемый файл и она будет автоматически
 запускать и снимать его в зависимости от флагов. Если указан относительный
 путь к исп. файл, то считается что это путь относительно каталога, в котором
 находится проект, использующий модель.
 ================================================}
  TExecuteTime = (etNever, etOnCreate, etOnDestroy);
  TAppOptions = record
    ExecuteTime     : TExecuteTime; // 'Execute application'
    Path            : string;       // 'Application path'
    StartupDir      : string;       // 'App startup dir'
    Priority        : TPriority;    // 'App priority'
    ShowMode        : TShowWindow;  // 'App show mode'
    WaitForDone     : boolean;      // 'Wait for app done'
    KillOnDestroy   : boolean;      // 'Kill app on destroy'
    ProcessInfo     : TProcessInformation;
  end;

  TPort = class(TBaseModelExt)
    DZ                  : boolean; // d in Z state ?
    D                   : byte;    // buffer of D value
    PD,PS,PC            : pointer;
    valPD, valPS        : PChar;     // for Read optimization
    PDvalue,PSvalue     : byte;      // for Write optimization
    SM                  : TSharedMem;
    Mem                 : ^TSMem;    // for Shared memory access optimization
    HLCCAD_enabled,
    Program_enabled     : THandle;   // for external program Synchronize
    NeedPulse           : boolean;
    strS                : string[9]; // 9 char string
    S                   : PChar;     // PChar ptr to S
    ExternalApplication : TAppOptions;
    Constructor Create(aHLCCAD: IHLCCAD);
    destructor  Destroy; override;
    procedure   Autostart; override;
    function    ExecAfter:comp; override; stdcall;
    procedure   ExecApplication;
  end;

//==============================================================================

destructor TPort.Destroy;
begin
  if ExternalApplication.ExecuteTime = etOnDestroy then ExecApplication;
  if ExternalApplication.KillOnDestroy and (ExternalApplication.ProcessInfo.hProcess <> 0) then
    TerminateProcess(ExternalApplication.ProcessInfo.hProcess,0);
  CloseHandle(HLCCAD_enabled);
  CloseHandle(Program_enabled);
  SM.Free;
  inherited;
end;

Constructor TPort.Create(aHLCCAD: IHLCCAD);
begin
  inherited Create(aHLCCAD, 0, flOnTime);
  if Not FindContacts([@PD],['PD'],mtBi) or
     Not FindContacts([@PS],['PS'],mtIn) or
     Not FindContacts([@PC],['PC'],mtOut) then Exit;

  if Not CheckDimensions([PD,PS,PC],[8,5,4]) then Exit;
  if Not HLCCAD.GetContactPType(PD) in [ptZ] then ErrorMessage(erContactType,PD);

  PD    := HLCCAD.GetContact('PD');
  PS    := HLCCAD.GetContact('PS');
  PC    := HLCCAD.GetContact('PC');

  valPD := HLCCAD.GetContactValue(PD);
  valPS := HLCCAD.GetContactValue(PS);

  if CreatePortEvents(GetParamStr('Name',DefaultPortName), Program_enabled, HLCCAD_enabled, SM) then
    Mem   := SM.Buffer
  else
    HLCCAD.ErrorMsg(erDebugError,PChar('Could not to create events.'));

  S     := PChar(@strS);
  if not GetParamBoolean('Enabled',true) then Option:=0;
  ExternalApplication.ExecuteTime   := TExecuteTime(GetParamInt('Execute app time' ,0));

  ExternalApplication.Path          := GetParamStr('Application' ,'');
  if ExternalApplication.Path='' then
  ExternalApplication.Path          := GetParamStr('Application path' ,'');

  ExternalApplication.StartupDir    := GetParamStr('App startup dir' ,'');
  ExternalApplication.Priority      := TPriority(GetParamInt('App priority',1));
  ExternalApplication.ShowMode      := TShowWindow(GetParamInt('App show mode',1));
  ExternalApplication.WaitForDone   := GetParamInt('Wait for app done'   ,1)=0;
  ExternalApplication.KillOnDestroy := GetParamInt('Kill app on destroy' ,1)=0;
end;

procedure   TPort.Autostart;
begin
  DZ := true;
  HLCCAD.SetZ(PD);
  HLCCAD.SetContactValue(PC,'0000');
  if GetParamBoolean('Enabled',true) then
    begin
      if ExternalApplication.ExecuteTime = etOnCreate then ExecApplication;
      exit;
    end;
end;

function    TPort.ExecAfter:comp;
const DZflag = $20;
begin
  if WaitForSingleObject(HLCCAD_enabled,100)<>WAIT_OBJECT_0 then // 10 enter per sec.
    begin
      result := 0;
      HLCCAD.Idle; // Update HLCCAD forms
      exit;
    end;
  if Mem.command = cmRead then
    if Mem.Regn=regPD then Mem.Result := PBinStrToInt(valPD) else Mem.Result := (PBinStrToInt(valPS) shl 3) xor $88
  else
    if Mem.command = cmWrite then // else wait command
      if Mem.regn=regPD then
        begin
          D := mem.Value;
          if not DZ then HLCCAD.SetContactValue(PD, IntToPBinStr(D, 8, S))
        end
      else
        begin
          if (Mem.Value and DZflag<>0)<>DZ then // 16
            begin
              DZ := Mem.Value and DZflag<>0;
              if DZ then HLCCAD.SetZ(PD) else HLCCAD.SetContactValue(PD, IntToPBinStr(D, 8, S));
            end;
          HLCCAD.SetContactValue(PC, IntToPBinStr(Mem.Value xor $B,4,S));
        end;
  Result    := Mem.Delay;
  SetEvent(Program_enabled); //PulseEvent(Delay_event);
end;

procedure TPort.ExecApplication;
begin
  with ExternalApplication do
    begin
      if Path='' then exit;
      if (Path[1]<>'\') and (ExpandFileName(Path)<>Path) then
        Path := HLCCAD.GetProjectPath + Path;
      if StartupDir='' then StartupDir := ExtractFileDir(path);
      if not ExecApp(Path, Path, StartupDir, ShowMode, Priority, WaitForDone, @ProcessInfo) then
        HLCCAD.ErrorMsg(erDebugError,PChar('Error of starting a program "'+Path+'" ('+IntToStr(GetLastError)+')'));
    end;
end;

Function PORT_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TPort.Create(HLCCAD^).PSelf;
End;

Exports
  PORT_Init;

End.