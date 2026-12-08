unit OrderedTree;

interface
// В методе Destroy для всех элементов из структуры вызывается
//   OnFreeItem (по умолчанию это удаление TObject через Free).
// Для сравнения используется виртуальный метод Compare (по умолчанию
//   он сравнивает через OnCompare), т.е. нужно для работы или перекрыть
//   Compare или установить OnCompare.
// Пример: см. TIntTree
// Сравнение в Compare(A,B):
//   1 - если A такой же или лучше B,
//  -1 - A хуже B.
//   Или можно реализовать обычно (1 => A>B, 0 => A=B, -1 => A<B).
//***********************************************************************
// Ключи компиляции:
// Demo: будет использовать для хранения элементов TDemoList
//       фиксированного обьема (из модуля DemoList).
uses
  Classes;

Type
  TTreeList = TList; 
  TOnFreeItem  = procedure(Item: pointer) of object;
  TOnCompare   = function (Item1, Item2: pointer):integer of object;
  PItems       = ^TItems;
  TItems       = array[1..High(integer) div sizeof(pointer)] of pointer;
  TOrderedTree = Class
    protected
      FOnFreeItem : TOnFreeItem;
      FOnCompare  : TOnCompare;
      function  Compare(A,B : pointer):integer; Virtual;
      procedure DefaultFreeItem(Item: pointer);

    public
      Items    : PItems;
      Count    : integer;
      Capacity : integer;
      property  OnFreeItem: TOnFreeItem read FOnFreeItem write FOnFreeItem;
      property  OnCompare: TOnCompare read FOnCompare write FOnCompare;

      Function  Empty:boolean;
      function  Best: pointer;    // взять лучший, но не убирать
      Procedure Add(A : pointer); // добавить
// поднимается лучший из сыновей (т.о. опускаем дырку)
// последний элемент в дырку - и поднимаем
      Function  Get:pointer;      // взять лучший и убрать
//______________________________________________________________________________
// ТОЛЬКО ДЛЯ ТЕСТИРОВАНИЯ!!!
// последний ложим в дырку (самая вершина)
// пока лучший сын лучше текущего - меняемся с ним и переход на его место
// сравнение - прямое приведением к integer
      Function  Get2:pointer;// standard
      function  Get3:pointer; // Get - original

      Constructor Create;
      Destructor  Destroy; Override;
      procedure   FreeTree; // Удаляет дерево без вызова OnFreeItem!
  End;

  { Пример дерева - с целочисленными узлами, лучший-который меньше }
  TIntTree = Class(TOrderedTree)
    protected
      function  Compare(A,B : pointer):integer; override;
    public
      Procedure Add(A : integer);
      Function  Get:integer;
      function  Best: integer;
  End;

Implementation

procedure TOrderedTree.DefaultFreeItem(Item: pointer);
Begin
  TObject(Item).Free;
End;

function  TOrderedTree.Best: pointer;
begin
  if Count>0 then Result:=Items[1] else Result := nil;
end;

function  TOrderedTree.Compare(A,B : pointer):integer;
begin
  Result := OnCompare(A,B);
end;

Procedure TOrderedTree.Add(A : pointer);
var
  i,j : integer;
begin
  inc(Count);
  if Count>Capacity then
    begin
      Capacity := Capacity + Capacity shr 1; // +50%
      ReallocMem(Items, Capacity*sizeof(pointer));
    end;
  i := Count;
  while i>1 do
    begin
      j := i shr 1;
      if Compare(Items[j], A)>=0 then break;
      Items[i] := Items[j];
      i        := j;
    end;
  Items[i] := A;
end;

Function  TOrderedTree.Get:pointer;
var
  n : integer;
  p : pointer;
begin
  if Count<1 then begin Result:=nil; exit; end else Result := Items[1];

  n := 1;
  while n*2<Count do
    begin
      n := n*2;
      if compare(Items[n+1], Items[n])>0 then inc(n);
      Items[n shr 1] := Items[n];
    end;
  if n*2<=Count then
    begin
      n              := n*2;
      Items[n shr 1] := Items[n];
    end;

  p := Items[Count];
  while n>1 do
    if compare(Items[n shr 1],p)>=0 then break else
      begin
        Items[n] := Items[n shr 1];
        n        := n shr 1;
      end;
  Items[n] := p;
  dec(Count);
end;

Function  TOrderedTree.Get3:pointer;
var
  c,n,nn,n1,n2: integer;
  p: pointer;
  f: PPointerList;
begin
  c:=Count;
  if C<1 then
    begin
      Result:=nil;
      exit;
    end;
  f:=PPointerList(Items); n:=0;
  Result:=F^[0];
  repeat
    n1:=n*2+1;
    if n1>=c then break;
    n2:=n1+1;
    if n2>=c then nn:=n1 else
      if compare(F^[n1],F^[n2])>=0 then nn:=n1 else // >=0
        nn:=n2;
    F^[n]:=F^[nn];
    n:=nn;
  until false;

  dec(c);
  p:=F^[c];
  Count:=c;
  if n>=Count then exit;

  while n>0 do
    begin
      nn:=((n+1) shr 1)-1;
      if compare(p,F^[nn])<=0 then break; // <=0
      F^[n]:=F^[nn];
      n:=nn;
    end;
  F^[n]:=p;
end;

Function  TOrderedTree.Get2:pointer;
var
  n : integer;
  p : pointer;
begin
  if Count<1 then begin Result := nil; exit; end;
  Result       := Items[1];
  dec(Count);
  if Count<=0 then exit else p := Items[Count+1];
  n            := 1;

  while n*2<Count do // пока есть оба сына
    begin
      // вычисляем в N лучшего из сыновей
      n := n*2;
      if compare(Items[n], Items[n+1])<0 then inc(n);
      if compare(Items[n],p)<=0 then
        begin
          Items[n shr 1]   := p;
          exit;
        end;
      Items[n shr 1] := Items[n];
    end;

  if n*2<=Count then // есть один сын
    if compare(Items[n*2],p)<=0 then Items[n] := p else
      begin
        Items[n]   := Items[n*2];
        Items[n*2] := p;
      end
  else Items[n] := p;
end;

Function  TOrderedTree.Empty:boolean;
begin
  Result := Count<1;
end;

Constructor TOrderedTree.Create;
begin
  inherited;
  OnFreeItem :=DefaultFreeItem;
  Capacity   := 10;
  ReallocMem(Items, Capacity*sizeof(pointer));
end;

Destructor  TOrderedTree.Destroy;
var i: integer;
begin
  if Assigned(Items) and Assigned(OnFreeItem) then
    for i:=1 to Count do
      OnFreeItem(Items[i]);
  ReallocMem(Items,0);
  inherited;
end;

procedure   TOrderedTree.FreeTree; // Удаляет дерево без вызова OnFreeItem!
begin
  OnFreeItem := nil;
  Free;
end;
{=======================================================================}

function  TIntTree.Compare(A,B : pointer):integer;
Begin
  if integer(A)<=integer(B) then Result:=1 else Result:=-1;
End;

Procedure TIntTree.Add(A : integer);
Begin
  inherited Add(pointer(A));
End;

Function  TIntTree.Get:integer;
Begin
  Result:=integer(inherited Get);
End;

Function  TIntTree.Best:integer;
Begin
  Result:=integer(inherited Best);
End;

end.
