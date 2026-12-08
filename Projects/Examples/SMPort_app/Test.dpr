{$APPTYPE CONSOLE}
program Test;

uses
  sysutils,
  Port_SMDef in '..\..\Units\Port_SMDef.pas',
  SystemPlus in '..\..\Units\SystemPlus.pas',
  IPCThrd in '..\..\UnitsPlus\Ipcthrd.pas';

const len = 100000;

procedure Main;
var
  i     : integer;
  t1,t2 : TDateTime;
begin
  if not InitPort then
    begin
      writeln('Could not init port...');
      readln;
      halt;
    end;
  writeln('Init');

  writeln('Testing PC write ...');
  t1 := now;
  for i:=1 to Len do
    begin
      if i mod 2048=0 then write(i,' of ',Len,#13);
      outp(rPC,i);
    end;
  t2 := now;
  writeln(Len/DecodeTimeToS(t2-t1):10:4,' CPS   ');

  writeln('Testing PD write ...');
  t1 := now;
  for i:=1 to Len do
    begin
      if i mod 2048=0 then write(i,' of ',Len,#13);
      outp(rPD, i);
    end;
  t2 := now;
  writeln(Len/DecodeTimeToS(t2-t1):10:4,' CPS   ');

  writeln('Testing PD read ...');
  t1 := now;
  for i:=1 to Len do
    begin
      if i mod 2048=0 then write(i,' of ',Len,#13);
      inp(rPD);
    end;
  t2 := now;
  writeln(Len/DecodeTimeToS(t2-t1):10:4,' CPS   ');

  writeln('Testing all ...');
  t1 := now;
  for i:=1 to Len do
    begin
      if i mod 2048=0 then write(i,' of ',Len,#13);
      outp(rPC, i);
      outp(rPD, i);
      inp(rPD);
    end;
  t2 := now;
  writeln(Len/DecodeTimeToS(t2-t1)/3:10:4,' CPS   ');

  ClosePort;
  writeln('Close');
  readln;
end;

begin
  Main;
end.
