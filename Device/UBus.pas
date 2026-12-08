unit UBus;

interface

Uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  USystem;

Type
  TBusSource = class{$IFDEF Debug}(TBase){$ENDIF}
    Hub,Connect : TObject;
    Constructor Create(aHub,aConnect : TObject);
    Function    Equal(P : TBusSource) : boolean;
  End;

  TBusItem = class{$IFDEF Debug}(TBase){$ENDIF}
  private
    FSource : TNList;
    Function  GetSource(Index : integer) : TBusSource;
    Procedure SetSource(Index : integer; P : TBusSource);
    Function  GetCount : integer;
  public
    Name      : string;
    Dimension : longint;
    property Source[Index : integer] : TBusSource read GetSource write SetSource;
    property Count : integer read GetCount;

    Constructor Create(aName : string; aDimension : longint);
    Destructor  Destroy; Override;
    Procedure   AddSource(P : TBusSource);
  End;

  TBus = class{$IFDEF Debug}(TBase){$ENDIF}
  private
    FItem : TNList;
    Function  GetItem(Index : integer) : TBusItem;
    Procedure SetItem(Index : integer; P : TBusItem);
    Function  GetCount : integer;
  public
    property Item[Index : integer] : TBusItem read GetItem write SetItem;
    property Count : integer read GetCount;

    Constructor Create;
    Destructor  Destroy; Override;
    Function    AddItem(Name : string; Dimension : longint; Source : TBusSource) : TBusItem;

    Function    ExistItem(Name : string) : TBusItem;
  End;

implementation

{------------------- TBusSource --------------------}
Constructor TBusSource.Create(aHub,aConnect : TObject);
Begin
  Inherited Create;
  Hub:=aHub; Connect:=aConnect;
End;

Function    TBusSource.Equal(P : TBusSource) : boolean;
Begin
  Result:=(Hub=P.Hub) and (Connect=P.Connect);
End;
{-------------------- TBusItem ---------------------}
Constructor TBusItem.Create(aName : string; aDimension : longint);
Begin
  inherited Create;
  FSource:=nil;
  Name:=aName; Dimension:=aDimension;
  FSource:=TNList.Create;
End;

Destructor  TBusItem.Destroy;
Begin
  FSource.Free;
  Inherited;
End;

Procedure   TBusItem.AddSource(P : TBusSource);
Var I : integer;
Begin
  For I:=0 to Count-1 do
    if Source[I].Equal(P) then
      Begin P.Free; Exit; End;
  if FSource.IndexOf(P)<0 then FSource.Add(P);
End;

Function    TBusItem.GetSource(Index : integer) : TBusSource;
Begin
  if ValidIndexList(Index,FSource) then Result:=FSource[Index]
    else Result:=nil;
End;

Procedure   TBusItem.SetSource(Index : integer; P : TBusSource);
Var PP : pointer;
Begin
  PP:=Source[Index];
  if Assigned(PP) then FSource.FreeItem(P);
  if Assigned(P)  then FSource.Add(P);
End;

Function  TBusItem.GetCount : integer;
Begin
  Result:=FSource.Count;
End;
{------------------ TBus ------------------------}
Constructor TBus.Create;
Begin
  inherited;
  FItem:=nil;
  FItem:=TNList.Create;
End;

Destructor  TBus.Destroy;
Begin
  FItem.Free; //Clear;
  inherited;
End;

Function    TBus.GetItem(Index : integer) : TBusItem;
Begin
  if ValidIndexList(Index,FItem) then Result:=FItem[Index]
    else Result:=nil;
End;

Procedure   TBus.SetItem(Index : integer; P : TBusItem);
Var PP : TBusItem;
Begin
  PP:=Item[Index];
  if Assigned(PP) then FItem.FreeItem(PP);
  if Assigned(P)  then FItem.Add(P);
End;

Function  TBus.GetCount : integer;
Begin
  Result:=FItem.Count;
End;

Function    TBus.AddItem(Name : string; Dimension : longint; Source : TBusSource) : TBusItem;
Begin
  { Может уже создан }
  Result:=ExistItem(Name);
  if Assigned(Result) then
    Begin
      Result.AddSource(Source);
      Exit;
    End;
  { Создадам сами }
  Result:=TBusItem.Create(Name,Dimension);
  Result.AddSource(Source);
  FItem.Add(Result);
End;

Function    TBus.ExistItem(Name : string) : TBusItem;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=Item[I];
      if Result.Name=Name then Exit;
    End;
  Result:=nil;
End;

end.
