unit MemoryWizard;
{$IFNDEF Debug}
interface

Uses
  SystemPlus;

type
  TBase = class{(TInterfacedObject)} end;
  TBaseInterfaced = class(SystemPlus.TBaseInterfaced) end;

implementation
{$ELSE}

interface

Uses
  ObjectViewerForm,
  Comctrls, SysUtils, Forms, Classes, UDialog, Dialogs;

Const
  Viewer : TObjectsViewer = nil;

type
  IBase = interface(IUnknown)
    function GetInfo : PChar; stdcall;
  end;

Type
  TBase = class(TInterfacedObject)
  private
    PrevObject, NextObject : TBase; // Для связи всех обьектов в глобальный список
    NextObjectName : string;
  public
    ObjectID               : integer;
    Node                   : TTreeNode;   // позиция обьекта в отображаемом дереве
    procedure   AfterConstruction; override;
    procedure   BeforeDestruction; override;
    function    VClassName:string; virtual; // строка ИЗ вьювера (SClassName+Number)
    procedure   SetVClassName(s: string);
    // то что как правило заполняется потомками
    procedure   AboutMyself(D : TStrings); virtual;
    procedure   ActivateEditor; virtual;
  end;
  TBaseInterfaced = class(TBase);

procedure GetHierarchy(O : TObject; D : TStrings);
procedure ShowObjectsViewer;
procedure MakeTree(Nodes : TTreeNodes);

procedure RegObj(A : TObject);
procedure UnRegObj(A : TObject);

Const InfoCount : integer = 0;

implementation

uses
  SystemPlus, Hooks;

const
  IntObjectID     : integer = 0;
  First           : TBase = nil;
  FirstName       : string = '';
  IntObjectsCount : integer = 0;

  RegObjList : TStringList = nil;
//  III        : integer = 0;

Type
  TBaseFrom = class(TBase)
  private
    Obj : TObject;
  public
  end;

procedure RegObj(A : TObject);
begin
  if RegObjList=nil then exit;
  if RegObjList.IndexOfObject(A)>=0 then
    raise Exception.Create('Twice registration');
  RegObjList.AddObject(A.ClassName,A);
end;

procedure UnRegObj(A : TObject);
var I : integer;
begin
  if RegObjList=nil then exit;
  I:=RegObjList.IndexOfObject(A);
  if I>=0 then
    begin
      RegObjList[I]:='';
      RegObjList.Objects[I]:=nil;
    end
  else
    try
      raise Exception.Create('Object not register');
    except
      A.ClassName;
    end;
end;

procedure ActivateObjectsViewer;
begin
  if not Assigned(Viewer) then Application.CreateForm(TObjectsViewer,Viewer);
end;

procedure AddObject(Nodes: TTreeNodes; b : TBase; l : TStringList);
var
  n,nn  : TTreeNode;
  i     : integer;
begin
  n := nil;
  for i:=l.Count-1 downto 1 do
    begin
      if Assigned(n) then nn := N.GetFirstChild else nn := Nodes.GetFirstNode;
      while Assigned(nn) do
        begin
          if nn.Text=l[i] then break;
          nn := nn.GetNextSibling;
        end;
      if Assigned(nn) then n:=nn else n:=Nodes.AddChildObject(n, l[i], nil);
      if i=1 then b.Node:=Nodes.AddChildObject(n, IntToStr(n.Count+1), b);
    end;
end;

procedure MakeTree(Nodes : TTreeNodes);
var
  b     : TBase;
  l     : TStringList;
begin
  Nodes.BeginUpdate;
  try
    Nodes.Clear;
    l := TStringList.Create;
    b := First;
    while assigned(b) do
      begin
        l.Clear;
        GetHierarchy(b,l);
        AddObject(Nodes, b, l);
        b := b.NextObject;
      end;
    l.free;
  finally
    Nodes.EndUpdate;
  end;
end;

procedure ShowObjectsViewer;
begin
  if not Assigned(Viewer) then Application.CreateForm(TObjectsViewer, Viewer);
  ShowWindow(Viewer);
end;

procedure GetHierarchy(O : TObject; D : TStrings);
Var C : TClass;
begin
  if not Assigned(O) then exit;
  D.Add('Hierarchy');
  D.Add(O.ClassName);
  C := O.ClassParent;
  while Assigned(C) do
    begin
      D.Add(C.ClassName);
      C := C.ClassParent;
    end;
end;

//=============================== TBase =======================================
const
  AfterConstructionCount : integer = 0;

procedure Scan;
var b: TBase;
begin
  b := First;
  while assigned(b) do
    begin
      b := b.NextObject;
    end;
end;

procedure   CheckObjs;
var C,L : TBase;
begin
  L:=nil;
  try
    C:=First;
    While C<>nil do
      begin
        if C.ClassName='' then
          raise Exception.Create('Invalid class');
        L:=C;
        C:=C.NextObject;
      end;
  except
    L.ClassName;
  end;
end;

procedure   TBase.AfterConstruction;
begin
  CheckObjs;
  inc(AfterConstructionCount);
  inc(IntObjectID);
  ObjectID   := IntObjectID;
  NextObject := First;
  if NextObject<>nil then NextObjectName:=NextObject.ClassName;
  if Assigned(First) then First.PrevObject:=Self;
  PrevObject := nil;
  First      := Self;
  if First<>nil then FirstName:=First.ClassName;
  inc(IntObjectsCount);
  CheckObjs;
  RegObj(Self);
  CheckObjs;
  if (NextObject<>nil) and (NextObjectName='') then
    ClassName; 
end;

const
  BeforeDestructionCount : integer = 0;

procedure   TBase.BeforeDestruction;
begin
  CheckObjs;
  inc(BeforeDestructionCount);
  dec(IntObjectsCount);
  if Assigned(Node) then
    begin
      if Assigned(Viewer) then Viewer.TreeView1.Items.Delete(Node);
      Node := nil;
    end;
  if Assigned(PrevObject) then PrevObject.NextObject:=NextObject;
  if PrevObject<>nil then
    if PrevObject.NextObject<>nil then
      PrevObject.NextObjectName:=PrevObject.NextObject.ClassName;
  if Assigned(NextObject) then NextObject.PrevObject:=PrevObject;
  if First=Self then First := NextObject;
  if First<>nil then FirstName:=First.ClassName;
  CheckObjs;
  UnRegObj(Self);
  CheckObjs;
end;

// то что как правило заполняется потомками
procedure   TBase.AboutMyself(D : TStrings);
begin
  D.Add('');
  D.Add(ClassName+' ObjectID='+inttostr(ObjectID));
end;

procedure   TBase.ActivateEditor;
begin
end;

function    TBase.VClassName:string; // строка ИЗ вьювера (SClassName+Number)
begin
  if Assigned(Node) then Result := Node.Text else Result:='';
end;

procedure   TBase.SetVClassName(s: string);
begin
  if Assigned(Node) then Node.Text := s;
end;

Procedure Done;
var
  I : integer;
  S : TStringList;
begin
  try
    S := TStringList.Create;
    try
      RegObjList.Sort;
      For I:=0 to RegObjList.Count-1 do
        if RegObjList[I]<>'' then
          try
            S.Add('$'+IntToHex(Integer(RegObjList.Objects[I]),8)+' - '+RegObjList[I]);
          except
            raise;
          end;
      S.SaveToFile(ExtractFilePath(ParamStr(0))+'..\objects.log');
    finally
      S.Free;
    end;
  except
  end;
end;

initialization
  RegObjList:=TStringList.Create;
finalization
  Done;
  FreeAndNil(RegObjList);

{$ENDIF}
end.
