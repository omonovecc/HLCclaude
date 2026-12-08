unit QTree;

interface

Const
  ClusterLength = 1024;

Type
  PPointer = ^Pointer;
  PCluster = ^TCluster;
  TCluster = record
    Count  : integer;
    Items  : array[0..ClusterLength-1] of pointer;
    Parent : PCluster;
  end;

  TQTree = class
    Count: integer; // всего элементов в структуре
    Capacity: integer;
    Tree : PCluster;
    procedure Add(p: pointer);
    function  GetPtr(n: integer):PPointer;
    function  Get(n: integer):pointer;
  end;

implementation

function  TQTree.GetPtr(n: integer):PPointer;
begin
end;

procedure TQTree.Add(p: pointer);
begin
  inc(Count);
  if Count<=Capacity then
    begin
      GetPtr(Count)^ := p;
      exit;
    end;
  with Tree do
    if Count<ClusterLength then
      begin
        Items[Count] := p;
        inc(Count);
        exit;
      end;
      
end;

function  TQTree.Get(n: integer):pointer;
begin
  result := GetPtr(n)^;
end;

end.
