unit ClassRegister;

interface

uses
  SysUtils, Classes, SystemPlus;

procedure RegClass(c: TClass);
function  GetClass(AName: string): TClass;

implementation

Type
  TClasses = class(TListPlus)
    Sorted: boolean;
    function   Cmp(s1,s2: string):integer;
    function   Find(AName: string):integer;
    procedure  Sort;
  end;

const
  Classes: TClasses = nil;

{===================================== TClasses ============================}
procedure TClasses.Sort;
begin
  inherited Sort;
  Sorted:=true;
end;

function TClasses.Cmp(s1,s2: string):integer;
begin
  Result:=StrIComp(PChar(s1),PChar(s2));
end;

function TClasses.Find(AName: string):integer;
var
  i,n,n1,n2: integer;
  f: PPointerList;
begin
  Result:=-1;
  if Count<1 then exit;
  if not Sorted then Sort;
  n1:=0;
  n2:=Count-1;
  f:=List;
  while (n2-n1>1) do
    begin
      n:=(n2+n1) div 2;
      i:=Cmp(TClass(f^[n]).ClassName,AName);
      if i<0 then n1:=n else
        if i>0 then n2:=n else
          begin
            Result:=n;
            exit;
          end;
    end;
  if Cmp(TClass(f^[n1]).ClassName,AName)=0 then Result:=n1 else
    if Cmp(TClass(f^[n2]).ClassName,AName)=0 then Result:=n2;
end;

function Compare(Item1, Item2: Pointer): Integer;
var
  s1,s2: string;
begin
  s1:=TClass(Item1).ClassName;
  s2:=TClass(Item2).ClassName;
  Result:=StrIComp(PChar(s1),PChar(s2));
end;

{==========================================================================}
procedure Init;
begin
  if Assigned(Classes) then exit;
  Classes:=TClasses.Create;
  Classes.Capacity:=4096;
  Classes.Compare := Compare;
end;

procedure RegClass(c: TClass);
begin
  if not Assigned(Classes) then Init;
  Classes.Add(c);
  Classes.Sorted := false;
end;

function  GetClass(AName: string): TClass;
var n: integer;
begin
  n:=Classes.Find(AName);
  if n>=0 then Result:=Classes.List^[n] else Result:=nil;
end;

end.
