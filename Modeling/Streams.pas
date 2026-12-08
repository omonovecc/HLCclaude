unit Streams;

interface

procedure RegClass(C: TClass);
procedure UnRegClass(C: TClass);
function  GetRegClass(Name: string):TClass;

implementation

uses
  Classes;

const
  RegClasses: TList = nil;

procedure Init;
begin
  if not Assigned(RegClasses) then RegClasses:=TList.Create;
end;

procedure RegClass(C: TClass);
begin
  Init;
  if RegClasses.IndexOf(C)<0 then
    RegClasses.Add(c);
end;

procedure UnRegClass(C: TClass);
var n: integer;
begin
  Init;
  n:=RegClasses.IndexOf(C);
  if n>=0 then
    RegClasses.Delete(n);
end;

function  GetRegClass(Name: string):TClass;
var i: integer;
begin
  Init;
  for i:=0 to RegClasses.Count-1 do
    if TClass(RegClasses[i]).ClassNameIs(Name) then
      begin
        Result:=RegClasses[i];
        exit;
      end;
  Result:=nil;
end;

initialization
finalization
  RegClasses.Free;

end.
