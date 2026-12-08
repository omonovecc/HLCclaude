unit Ports;

interface

Const
{Ports}
 BaseAddr: integer = $378;
 StdDelay  : integer  = 1;
Var
 P_Dat,P_Stt,P_Con : longint;
 State: array[0..2]of byte;

procedure outp(Addr:word; Value:byte);
function  inp(Addr:word): byte;
procedure poutp(Addr:word; Value:byte);
function  pinp(Addr:word): byte;
procedure SetLine(Line,Value: longint);
function  GetLine(Line: longint) : longint;
function  Wait(Line,State: longint) : boolean;
procedure SetWaitTime(Time: longint);
procedure Delay(MicroSeconds: longint);

implementation

{$IFDEF WInter}
uses
  windows;
type
  PGetPortID    = function (name: pChar): integer; stdcall;
  PReleasePort  = function (id: integer): boolean; stdcall;
  PPutPortInt32 = function (id: integer; val: integer): boolean; stdcall;
  PGetPortInt32 = function (id: integer): integer; stdcall;
var
  HInstance   : integer;
  GetPortID   : PGetPortID;
  ReleasePort : PReleasePort;
  PutPortInt32: PPutPortInt32;
  GetPortInt32: PGetPortInt32;
  P_DatID     : integer;
  P_ConID     : integer;
  P_SttID     : integer;
{$ENDIF}
{$IFDEF ForHLCCAD}
uses
  SysUtils, Port_SMDef;
{$ENDIF}

Var
 WaitTime: longint;

{$IFNDEF ForHLCCAD}
{$IFNDEF WInter}
procedure outp(Addr:word; Value:byte);
begin
 asm
  mov dx,Addr
  mov al,Value
  out dx,al
 end;
end;

function  inp(Addr:word): byte;
begin
 asm
  mov dx,Addr
  in  al,dx
  mov Result,al
 end;
end;

procedure Delay(MicroSeconds: longint);
begin
  if (MicroSeconds shl (StdDelay+4))>MicroSeconds
   then MicroSeconds:=MicroSeconds shl (StdDelay+4)
   else MicroSeconds:=$7FFFFFFF;
  while MicroSeconds>0 do MicroSeconds:=MicroSeconds-1;
end;
{$ENDIF}
{$ENDIF}

{$IFDEF ForHLCCAD}

Function    InitPort : boolean;
Begin
  result := Port_SMDef.InitPort;
End;

Function    ClosePort : boolean;
Begin
  result := Port_SMDef.ClosePort;
End;

procedure Delay(MicroSeconds: longint);
begin
  Port_SMDef.Delay(MicroSeconds);
end;

procedure outp(Addr:word; Value:byte);
begin
  Port_SMDef.Outp(Addr, Value);
end;

function  inp(Addr:word): byte;
Begin
  result := Port_SMDef.inp(Addr);
End;
{$ENDIF}

{$IFDEF WInter}
procedure InitPort;
begin
  Write('Search port - ');
  repeat
    Sleep(500);
    P_DatID := GetPortID('P_Dat');
  until P_DatID <> 0;
  repeat
    Sleep(500);
    P_ConID := GetPortID('P_Con');
  until P_ConID <> 0;
  repeat
    Sleep(500);
    P_SttID := GetPortID('P_Stt');
  until P_SttID <> 0;
  Writeln('Ok');
end;

procedure outp(Addr:word; Value:byte);
begin
  case Addr - BaseAddr of
    0: PutPortInt32(P_DatID, Value);
    1: PutPortInt32(P_SttID, (Value xor $88) shr 3);
    2: PutPortInt32(P_ConID, Value xor $0B);
  end
end;

function  inp(Addr:word): byte;
Begin
  case Addr - BaseAddr of
    0: begin
      if GetPortInt32(P_ConID) and $20 = $20 then
        result := GetPortInt32(P_DatID)
      else
        result := $ff;
    end;
    1: result := GetPortInt32(P_SttID) shl 3;
    2: result := GetPortInt32(P_ConID);
  else
    result := 0;
  end
end;

procedure Delay(MicroSeconds: longint);
begin
end;
{$ENDIF}

procedure poutp(Addr:word; Value:byte);
begin
  State[Addr-BaseAddr]:=Value;
  if Addr=P_Con then Value:=Value xor $B;
  outp(Addr,Value);
end;

function  pinp(Addr:word): byte;
begin
 if Addr=P_Dat
  then begin
   outp(P_Con,State[P_Con-BaseAddr] xor $2B);
   pinp:=inp(P_Dat);
   outp(P_Con,State[P_Con-BaseAddr] xor $0B);
  end
  else pinp:=inp(Addr) xor $88;
end;

procedure SetLine(Line,Value: longint);
var Reg,Bit: longint;
begin
  Reg:=Line shr 3;
  Bit:=Line and 7;
  if Value=0
   then poutp(Reg,State[Reg-BaseAddr] and not(1 shl Bit))
   else poutp(Reg,State[Reg-BaseAddr] or     (1 shl Bit));
end;

function GetLine(Line: longint): longint;
var Reg,Bit: longint;
begin
  Reg:=Line shr 3;
  Bit:=Line and 7;
  GetLine:=((pinp(Reg) shr Bit) and 1);
end;

function  Wait(Line,State: longint): boolean;
var del:longint;
begin
  del:=WaitTime;
  repeat
   Dec(del);
   Delay(1);
  until (GetLine(Line)=State) or (del=0);
  Result:=(del<>0);
end;

procedure SetWaitTime(Time: longint);
begin
  WaitTime:=Time;
end;

initialization
  FillChar(State,SizeOf(State),0);
  P_Dat:=BaseAddr;
  P_Stt:=BaseAddr+1;
  P_Con:=BaseAddr+2;
{$IFDEF ForHLCCAD}
  InitPort;
{$ELSE}
{$IFDEF WInter}
   HInstance    := LoadLibrary(ParamStr(1){'..\..\..\ermolaev\Devices\Devices.Dll'});
   GetPortID    := GetProcAddress(HInstance, 'GetPortID');
   ReleasePort  := GetProcAddress(HInstance, 'ReleasePort');
   PutPortInt32 := GetProcAddress(HInstance, 'PutPortInt32');
   GetPortInt32 := GetProcAddress(HInstance, 'GetPortInt32');
   InitPort;
{$ELSE}
  outp(BaseAddr+$402,$20);       {Set ECP bi-directional Mode}
{$ENDIF}
{$ENDIF}
finalization
{$IFDEF ForHLCCAD}
   ClosePort;
{$ENDIF}   
{$IFDEF WInter}
   if P_DatID <> 0 then
     ReleasePort(P_DatID);
   if P_ConID <> 0 then
     ReleasePort(P_ConID);
   if P_SttID <> 0 then
     ReleasePort(P_SttID);
   FreeLibrary(HInstance);
{$ENDIF}
end.
