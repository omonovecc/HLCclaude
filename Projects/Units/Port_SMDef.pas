Unit Port_SMDef;

interface

uses
  SysUtils, Windows, IPCTHRD;

type
  TTime = comp;
  PSMem = ^TSMem;
  TSMem = packed record // shared memory structure
    Command : byte;    // 0 - read, 1 - write, 2 - delay, 3 - disable
    Regn    : byte;    // Register number (0 - PD, 1 - PS, 2 - PC)
    Value   : byte;
    Result  : byte;
    Delay   : TTime;   // Delay
  end;

const
  DefaultPortName   = 'Port1';
  PortVersionPrefix = 'SMPort_v1_1_';
// reg constants - for Command field
  cmRead    = 0;
  cmWrite   = 1;
  cmDelay   = 2;

// reg constants - for Regn field
  regPD    = 0;
  regPS    = 1;
  regPC    = 2;

// imported for 8051 port (for inp, outp Addr field)
  StdDelay : integer = 1;
  BaseAddr = $378;
  rPD = baseAddr;
  rPS = baseAddr + 1;
  rPC = baseAddr + 2;
  TimeScale : comp = 1000000;

{$IFDEF D3}
Function    InitDefaultPort : boolean;
Function    InitPort(aPortName: string): boolean; 
{$ELSE}
Function    InitPort : boolean; overload;
Function    InitPort(aPortName: string): boolean; overload;
{$ENDIF}
Function    ClosePort : boolean;

procedure outp (Addr : word; Value:byte);
function  inp  (Addr : word): byte;
procedure delay(MicroSeconds : longint);
procedure disable;

function CreatePortEvents(const aPortName: string;
                          var   Program_enabled, HLCCAD_enabled : THandle;
                          var   aSharedMem: TSharedMem):boolean;

implementation

var
  SM                 : TSharedMem; // TSMem
  Mem                : ^TSMem;
  Program_enabled    : THandle;
  HLCCAD_enabled     : THandle;

function GetEvent(name: string):THandle;
begin
  result := OpenEvent(EVENT_ALL_ACCESS or SYNCHRONIZE, false, PChar(name));
  if result = 0 then result := CreateEvent(nil, false, false, PChar(name));
end;

function CreatePortEvents(const aPortName: string;
                          var   Program_enabled, HLCCAD_enabled : THandle;
                          var   aSharedMem: TSharedMem):boolean;
begin
  Program_enabled := GetEvent(aPortName + PortVersionPrefix + 'Program_enabled');
  HLCCAD_enabled  := GetEvent(aPortName + PortVersionPrefix + 'HLCCAD_enabled');
  aSharedMEm      := TSharedMem.create(aPortName + PortVersionPrefix + 'SharedMemory', sizeof(TSMEM));
  result          := (HLCCAD_enabled<>0) and (Program_enabled<>0) and Assigned(aSharedMem);
end;

Function    InitPort(aPortName: string):boolean;
begin
  result := CreatePortEvents(aPortName, Program_enabled, HLCCAD_enabled, SM);
  if result then Mem := SM.Buffer else writeln('Could not to create events...');
end;

{$IFDEF D3}
Function    InitDefaultPort : boolean;
Begin
  result := InitPort(DefaultPortName);
End;
{$ELSE}
Function    InitPort : boolean;
Begin
  result := InitPort(DefaultPortName);
End;
{$ENDIF}

Function    ClosePort : boolean;
Begin
  result := true;
  CloseHandle(Program_enabled);
  SM.free;
  MEm := nil;
End;

procedure Delay(MicroSeconds: longint);
begin
  Mem.Command := cmDelay;
  Mem.Delay   := MicroSeconds*TimeScale;
  SetEvent(HLCCAD_enabled);
  WaitForSingleObject(Program_enabled, 1000000000);
end;

procedure Disable;
begin
  Delay(-1);
end;

procedure outp(Addr:word; Value:byte);
begin
  mem.Command := cmWrite;
  mem.Value   := Value;
  mem.Regn    := Addr-BaseAddr;
  if mem.Regn>2 then exception.create('Unknown port address :(((');
  Mem.Delay   := StdDelay*TimeScale;
  SetEvent(HLCCAD_enabled);
  WaitForSingleObject(Program_enabled, 1000000000);
end;

function  inp(Addr:word): byte;
Begin
  mem.Command := cmRead;
  mem.Regn    := Addr-BaseAddr;
  if mem.Regn>2 then exception.create('Unknown port address :(((');
  Mem.Delay   := StdDelay*TimeScale;
  SetEvent(HLCCAD_enabled);
  WaitForSingleObject(Program_enabled, 1000000000);
  result := Mem.result;
End;

end.
