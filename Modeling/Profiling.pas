unit Profiling;

interface

procedure BeginProc(n: word);
procedure EndProc  (n: word);
procedure SaveLog(aFileName: string);
//procedure TransmitCalls;

implementation

uses
  Windows, SystemPlus;

type
  PFileTime = ^TFileTime;
  PProcInfo = ^TProcInfo;
  TProcInfo = record
    Calls: integer;
    Times: int64;
    Ints : int64;
  end;

  TStackItem = record
    Num    : integer;
    Remove : int64;
    Start  : int64;
  end;

var
  Procs: array[0..65535] of TProcInfo;
  Stack: array[0..100000] of TStackItem;

Const
  SP: integer = -1;

procedure BeginProc(n: word);
var
  t          : TFileTime;
  KernelTime : int64;
begin
  inc(Procs[n].Calls);
  if SP>=High(Stack) then RE('Profiling system overflow.') else inc(SP);
  with Stack[SP] do
    begin
      Num    := n;
      Remove := 0;
      GetProcessTimes(CPID, t, t, PFileTime(@KernelTime)^, PFileTime(@Start)^);
      inc(Start, KernelTime);
    end;
end;

procedure EndProc(n: word);
var
  t                : TFileTime;
  KernelTime, Work : int64;
begin
  GetProcessTimes(CPID, t, t, PFileTime(@KernelTime)^, PFileTime(@Work)^);
  with Stack[SP] do
    begin
      inc(Work, KernelTime - Start - Remove);
      Inc(Procs[Num].Times, Work);
      Inc(Procs[Num].Ints, Remove);
      Dec(SP);
      if SP>=0 then Inc(Stack[SP].Remove, Work + Remove); // FullTime = work + remove
    end;
end;

procedure SaveLog(aFileName: string);
begin
end;

(*procedure TransmitCalls;
var
  f: int64;
  i: integer;
begin
  QueryPerformanceFrequency(f);
  for i:=Low(procs)+1 to High(procs) do
    with procs[i] do
      begin
        if calls<1 then continue;
        SendCallInfo(i, Times*f div 10000000);
      end;
end;*)

initialization
  FillChar(Procs, sizeof(procs), #0);

end.
