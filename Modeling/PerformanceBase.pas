unit PerformanceBase;

interface

uses
  SystemPlus;
  
type
  TTimeFormat = int64;

  TPerformanceInformedObject = class(TPublic)
    CallCount : int64;
    CallTime  : TTimeFormat; // int64
    PIOName   : string; // имя - кто считает

    function  CallPercent(aHostCall: int64):double;
    function  TimePercent(aHostTime: TTimeFormat):double;
    function  Performance:double; // call per sec
    class function  cmp_call   (const aCallCount, bCallCount: int64):integer;
    class function  cmp_time   (const aTime, bTime: TTimeFormat):integer;
    class function  cmp_percent(const aPercent, bPercent: double):integer;

    procedure MakePerformanceInfo; virtual;
  end;

const  
  TimeFrequency : TTimeFormat = 0; // число знач.счетчика в секунду

implementation

class function  TPerformanceInformedObject.cmp_call   (const aCallCount, bCallCount: int64):integer;
begin
  if aCallCount<bCallCount then result := 1 else
    if aCallCount>bCallCount then result := -1 else result := 0;
end;

class function  TPerformanceInformedObject.cmp_time   (const aTime, bTime: TTimeFormat):integer;
begin
  if aTime<bTime then result := 1 else
    if aTime>bTime then result := -1 else result := 0;
end;

class function  TPerformanceInformedObject.cmp_percent(const aPercent, bPercent: double):integer;
begin
  if aPercent<bPercent then result := 1 else
    if aPercent>bPercent then result := -1 else result := 0;
end;

function  TPerformanceInformedObject.CallPercent(aHostCall: int64):double;
begin
  if aHostCall<=0 then result := -1 else result := CallCount*100/aHostCall;
end;

function  TPerformanceInformedObject.TimePercent(aHostTime: TTimeFormat):double;
begin
  if aHostTime<=0 then result := -1 else result := CallTime*100/aHostTime;
end;

function  TPerformanceInformedObject.Performance:double; // call per sec
begin
  if CallTime=0 then result := -1 else result := CallCount*TimeFrequency/CallTime;
end;

procedure TPerformanceInformedObject.MakePerformanceInfo;
begin
end;

end.
