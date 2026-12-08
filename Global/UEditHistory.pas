unit UEditHistory;

interface

Uses
  Classes, USystem, UScheme, MemoryWizard;

Type
  TEHItems = class;

  // Событие
  // Объект умеет восстанавливать состояние редактора в 2 направлениях
  TEHItem = class(TBase)
  private
    FOwner : TEHItems;
    FTime  : integer;
    Function    GetPrev : TEHItem;
  public
    property Time  : integer  read FTime  write FTime;
    property Owner : TEHItems read FOwner write FOwner;
    property Prev  : TEHItem  read GetPrev;

    Constructor Create;  // Не забудем установить FOwner и FTime
    Procedure   Activate(S : TScheme; Forward : boolean); Virtual; Abstract;
  End;

  // Объект содержит описания изменениий какого-либо из редактируемых
  // параметров
  TEHItems = class(TBase)
  private
    FScheme : TScheme;
    FItems  : TNList;
    Function    GetItems(Index : integer) : TEHItem;
    Function    GetPrev(Time : integer) : TEHItem;
    Function    GetCount : integer;
  public
    property Scheme : TScheme read FScheme write FScheme;
    property Items[Index : integer] : TEHItem read GetItems;
    property Count : integer read GetCount;
    property Prev[Time : integer] : TEHItem read GetPrev;

    Constructor Create(S : TScheme);
    Destructor  Destroy; Override;
    Procedure   Go(Time : integer; Forward : boolean);
    Procedure   Insert(Time : integer; Itm : TEHItem);
    Procedure   Add(Time : integer; Itm : TEHItem);
    Procedure   Clear;
  End;

  TEditHistory = class(TBase)
  private
    FScheme : TScheme;
    FItems  : TNList;
    FTime,FSaveTime,FMaxTime : integer;
    Function    GetItems(Index : integer) : TEHItems;
    Function    GetCount : integer;
    Function    GetRedo : boolean;
    Function    GetUndo : boolean;
    Procedure   SetScheme(S : TScheme);
  public
    property Time : integer read FTime;
    property SaveTime : integer read FSaveTime;
    property MaxTime : integer read FMaxTime;
    property Items[Index : integer] : TEHItems read GetItems;
    property Count : integer read GetCount;
    property Scheme : TScheme read FScheme write SetScheme;

    property EnabledRedo : boolean read GetRedo;
    property EnabledUndo : boolean read GetUndo;

    Constructor Create(aScheme : TScheme);
    Destructor  Destroy; Override;
    Procedure   Insert(Index : integer; Itm : TEHItem);
    Procedure   Add(Index : integer; Itm : TEHItem);
    Procedure   Go(Forward : boolean);
    Procedure   Clear;
  End;

implementation

//////////////////////// TEHItem ///////////////////////
Function    TEHItem.GetPrev : TEHItem;
Begin
  Result:=Owner.Prev[Time];
End;

Constructor TEHItem.Create;
Begin
  Inherited Create;
End;

///////////////////// TEHItems ////////////////////
Function    TEHItems.GetItems(Index : integer) : TEHItem;
Begin
  Result:=FItems[Index];
End;

Function    TEHItems.GetCount : integer;
Begin
  Result:=FItems.Count;
End;

Function    TEHItems.GetPrev(Time : integer) : TEHItem;
Var
  I : integer;
  P : TEHItem;
Begin
  Result:=nil;
  For I:=0 to Count-1 do
    Begin
      P:=Items[I];
      if P.Time<Time then Result:=P
        else Exit;
    End;
End;

Constructor TEHItems.Create(S : TScheme);
Begin
  Inherited Create;
  FScheme:=S;
  FItems :=TNList.Create;
End;

Destructor  TEHItems.Destroy;
Begin
  FItems.Free;
  Inherited;
End;

Procedure   TEHItems.Go(Time : integer; Forward : boolean);
Var
  I : integer;
  P : TEHItem;
Begin
  For I:=Count-1 downto 0 do
    Begin
      P:=Items[I];
      if P.Time=Time then P.Activate(Scheme,Forward);
    End;
End;

Procedure   TEHItems.Insert(Time : integer; Itm : TEHItem);
Var
  I : integer;
  P : TEHItem;
Begin
  if Assigned(Itm) then
    Begin
      Itm.Time:=Time; Itm.Owner:=Self;
    End;
  For I:=Count-1 downto 0 do
    Begin
      P:=Items[I];
      if P.Time>=Time then FItems.FreeItem(P)
        else Break;
    End;
  if Not Assigned(Itm) then Exit;
  FItems.Add(Itm);
End;

Procedure   TEHItems.Add(Time : integer; Itm : TEHItem);
Begin
  if Assigned(Itm) then
    Begin
      Itm.Time:=Time; Itm.Owner:=Self;
    End;
  if Not Assigned(Itm) then Exit;
  FItems.Add(Itm);
End;

Procedure   TEHItems.Clear;
Begin
  FItems.FreeAll;
End;
///////////////// TEditHistory ////////////////
Function    TEditHistory.GetItems(Index : integer) : TEHItems;
Begin
  if ValidIndexList(Index,FItems) then Result:=FItems[Index]
    else Result:=nil;
End;

Function    TEditHistory.GetCount : integer;
Begin
  Result:=FItems.Count;
End;

Function    TEditHistory.GetRedo : boolean;
Begin
  Result:=Time<MaxTime;
End;

Function    TEditHistory.GetUndo : boolean;
Begin
  Result:=Time>=0;
End;

Constructor TEditHistory.Create;
Begin
  Inherited Create;
  FItems:=TNList.Create;
  FTime    :=-1;
  FSaveTime:=-1;
  FMaxTime :=-1;
End;

Destructor  TEditHistory.Destroy;
Begin
  FItems.Free;
  Inherited;
End;

Procedure   TEditHistory.Insert(Index : integer; Itm : TEHItem);
Var I : integer;
Begin
  While Index>Count-1 do FItems.Add(TEHItems.Create(Scheme));
  Inc(FTime);
//  if FTime>0 then FTime:=0;
  For I:=0 to Count-1 do Items[I].Insert(Time,nil);
  Items[Index].Insert(Time,Itm);
  FMaxTime:=Time;
End;

Procedure   TEditHistory.Add(Index : integer; Itm : TEHItem);
Begin
  While Index>Count-1 do FItems.Add(TEHItems.Create(Scheme));
  Items[Index].Add(Time,Itm);
End;

Procedure   TEditHistory.Go(Forward : boolean);
Var
  I : integer;
  P : TEHItems;
Begin
  if Forward then Inc(FTime);
  For I:=0 to Count-1 do
    Begin
      P:=Items[I];
      P.Go(Time,Forward);
    End;
  if Not Forward then Dec(FTime);
End;

Procedure   TEditHistory.Clear;
Var I : integer;
Begin
  For I:=0 to Count-1 do Items[I].Clear;
  FTime:=-1; FMaxTime:=Time;
End;

Procedure   TEditHistory.SetScheme(S : TScheme);
Var I : integer;
Begin
  FScheme:=S;
  For I:=0 to Count-1 do Items[I].Scheme:=S;
End;

end.
