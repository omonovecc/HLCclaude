// Модуль содержит описания элементов для реализации отката в редакторе
// схемы
unit UEHItems;

interface

Uses
  Windows, Classes, UCorpus, UScheme, UNet, UEditHistory;

Type
  // Позиции полос скроллинга в окне редактора
  TEHScroll = class(TEHItem)
    OPos,NPos : TPoint;
    OBounds,NBounds : TRect;
    Constructor Create(aOPos,aNPos : TPoint);
    Constructor CreateBlock(aOPos,aNPos : TPoint; aOBounds,aNBounds : TRect);
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // При добавлении, удалении и редактировании входа
  TEHIOEdit = class(TEHItem)
    Number : integer;
    OIO,NIO : TIOContact;
    Constructor Create(aNumber : integer; aOIO,aNIO : TIOContact);
    Destructor  Destroy; Override;
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // При перемещении входа
  TEHIOMove = class(TEHItem)
    Number : integer;
    OPos,NPos : TRect;
    Constructor Create(aNumber : integer; aOPos,aNPos : TRect);
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // При изменении имени линии входа
  TEHIOName = class(TEHItem)
    Number : integer;
    OName,NName : string;
    Constructor Create(aNumber : integer; aOName,aNName : string);
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // Работа с сетью
  TEHNet = class(TEHItem)
    ONet,NNet : TNet;
    Constructor Create(aONet,aNNet : TNet);
    Destructor  Destroy; Override;
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  TEHCorpusEdit = class(TEHItem)
    Number : integer;
    OCorpus,NCorpus : TCorpus;
    Constructor Create(aNumber : integer; aOCorpus,aNCorpus : TCorpus);
    Destructor  Destroy; Override;
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // При перемещении корпуса
  TEHCorpusMove = class(TEHItem)
    Number : integer;
    OPos,NPos : TPoint;
    Constructor Create(aNumber : integer; aOPos,aNPos : TPoint);
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // При изменении имени линии контакта корпуса
  TEHCorpusName = class(TEHItem)
    Number,CNumber : integer;
    OName,NName : string;
    Constructor Create(aNumber,aCNumber : integer; aOName,aNName : string);
    Procedure   Activate(S : TScheme; Forward : boolean); Override;
  End;

  // При изменении элемента на схеме
  TEHSchemeItemName = class(TEHItem)
    fIndex : integer;
    fOBounds,fBounds : TRect;
    constructor Create(Index : integer; const OBounds,Bounds : TRect);
    procedure   Activate(S : TScheme; Forward : boolean); Override;
  end;

  // При изменении элемента на схеме
  TEHSchemeItemChange = class(TEHItem)
    fIndex : integer;
    fOItem,fItem : TSchemeItem;
    constructor Create(Index : integer; const OItem,Item : TSchemeItem);
    procedure   Activate(S : TScheme; Forward : boolean); Override;
  end;


  TEHSchemeZoomChange = class(TEHItem)
    fOZoom,fZoom : double;
    constructor Create(const OZoom,Zoom : double);
    procedure   Activate(S : TScheme; Forward : boolean); Override;
  end;

implementation

Uses
  {$IFNDEF NoEditor}
  UDeviceEditor,
  {$ENDIF}
  UProjectInspector;

//////////////////// TEHScroll /////////////////
Constructor TEHScroll.CreateBlock;
Begin
  Inherited Create;
  OPos:=aOPos; NPos:=aNPos;
  OBounds:=aOBounds; NBounds:=aNBounds;
End;

Constructor TEHScroll.Create(aOPos,aNPos : TPoint);
Begin
  Inherited Create;
  OPos:=aOPos; NPos:=aNPos;
  OBounds.Left:=-1; NBounds.Left:=-1;
End;

Procedure   TEHScroll.Activate(S : TScheme; Forward : boolean);
{$IFNDEF NoEditor}
Var
  P : TPoint;
  R : TRect;
{$ENDIF}
Begin
  {$IFNDEF NoEditor}
  if Forward then
    Begin P:=NPos; R:=NBounds; End
  else
    Begin P:=OPos; R:=OBounds; End;
  DeviceEditor.SImage.Delta:=P;
  {$ENDIF}
End;

/////////////////// TEHIOEdit ///////////////
Constructor TEHIOEdit.Create(aNumber : integer; aOIO,aNIO : TIOContact);
Begin
  Inherited Create;
  OIO:=aOIO; NIO:=aNIO;
  Number:=aNumber;
End;

Destructor  TEHIOEdit.Destroy;
Begin
  OIO.Free;
  NIO.Free;
  Inherited;
End;

Procedure   TEHIOEdit.Activate(S : TScheme; Forward : boolean);
  Procedure aWork(P1,P2 : TIOContact);
  Begin
    if Assigned(P1) then
      Begin
        if Assigned(P2) then S.DeleteIO(Number);
        S.InsertIO(Number,Pointer(P1.CopyTo))
      End
    else S.DeleteIO(Number);
  End;
Begin
  if Forward then aWork(NIO,OIO) else aWork(OIO,NIO);
End;

//////////////////// TEHIOMove ////////////////
Constructor TEHIOMove.Create(aNumber : integer; aOPos,aNPos : TRect);
Begin
  Inherited Create;
  OPos:=aOPos; NPos:=aNPos;
  Number:=aNumber;
End;

Procedure   TEHIOMove.Activate(S : TScheme; Forward : boolean);
Var P : TIOContact;
Begin
  P:=S.Contact[Number];
  if Forward then P.Bounds:=NPos else P.Bounds:=OPos;
End;

///////////////////// TEHIOName //////////////////
Constructor TEHIOName.Create(aNumber : integer; aOName,aNName : string);
Begin
  Inherited Create;
  OName:=aOName; NName:=aNName;
  Number:=aNumber;
End;

Procedure   TEHIOName.Activate(S : TScheme; Forward : boolean);
Var P : TIOContact;
Begin
  P:=S.Contact[Number];
  if Forward then P.BusName:=NName else P.BusName:=OName;
End;

//////////////////// TEHNet ///////////////////
Constructor TEHNet.Create(aONet,aNNet : TNet);
Begin
  Inherited Create;
  ONet:=aONet; NNet:=aNNet;
End;

Destructor  TEHNet.Destroy;
Begin
  ONet.Free; NNet.Free;
  Inherited;
End;

Procedure   TEHNet.Activate(S : TScheme; Forward : boolean);
Var
  N : TNet;
Begin
  if Forward then N:=NNet.CopyTo else N:=ONet.CopyTo;
  try
    S.Net.Free;
  except
    N.Free; raise;
  End;
  S.Net:=N;
End;

///////////////////// TEHCorpusEdit ////////////////
Constructor TEHCorpusEdit.Create(aNumber : integer; aOCorpus,aNCorpus : TCorpus);
Begin
  Inherited Create;
  Number:=aNumber;
  OCorpus:=aOCorpus; NCorpus:=aNCorpus;
End;

Destructor  TEHCorpusEdit.Destroy;
Begin
  OCorpus.Free;
  NCorpus.Free;
  Inherited;
End;

Procedure   TEHCorpusEdit.Activate(S : TScheme; Forward : boolean);
  Procedure aWork(P1,P2 : TCorpus);
  Begin
    if Assigned(P1) then
      Begin
        if Assigned(P2) then S.DeleteCorpus(Number);
        P1:=P1.CopyTo;
        S.InsertCorpus(Number,P1);
        if P1.Reference then S.UpdateReference(P1);
      End
    else S.DeleteCorpus(Number);
  End;
  Procedure aUpdateCorpus(Var C : TCorpus);
  Var CC : TCorpus;
  Begin
    if Not Assigned(C) then Exit;
    if Not C.Reference then Exit;
    CC:=ProjectInspector.LoadCorpus(C.Project,C.FileName);
    try
      CC.Move(C.Bounds.Left,C.Bounds.Top);
      CC.Reference:=True;
      CC.Net:=TNet(S.Net);
      CC.MakeHubs(S.Net);
      C:=CC;
      CC:=nil;
    finally
      CC.Free;
    End;
  End;
Begin
//  aUpdateCorpus(NCorpus);
//  aUpdateCorpus(OCorpus);
  if Forward then aWork(NCorpus,OCorpus) else aWork(OCorpus,NCorpus);
End;

//////////////////// TEHCorpusMove /////////////////////
Constructor TEHCorpusMove.Create(aNumber : integer; aOPos,aNPos : TPoint);
Begin
  Inherited Create;
  Number:=aNumber;
  OPos:=aOPos; NPos:=aNPos;
End;

Procedure   TEHCorpusMove.Activate(S : TScheme; Forward : boolean);
Var P : TCorpus;
Begin
  P:=S.Corpus[Number];
  if Forward then P.Move(NPos.X,NPos.Y) else P.Move(OPos.X,OPos.Y);
End;

//////////////////// TEHCorpusName ////////////////////////
Constructor TEHCorpusName.Create(aNumber,aCNumber : integer; aOName,aNName : string);
Begin
  Inherited Create;
  Number:=aNumber; CNumber:=aCNumber;
  OName:=aOName; NName:=aNName;
End;

Procedure   TEHCorpusName.Activate(S : TScheme; Forward : boolean);
Var
  P : TContact;
Begin
  P:=S.Corpus[Number].Contact[CNumber];
  if Forward then P.BusName:=NName else P.BusName:=OName;
End;

{ TEHSchemeItemName }

procedure TEHSchemeItemName.Activate(S: TScheme; Forward: boolean);
var
  Itm : TSchemeItem;
begin
  Itm:=S.fItems[fIndex];
  if Forward then Itm.Bounds:=fBounds
    else Itm.Bounds:=fOBounds;
end;

constructor TEHSchemeItemName.Create(Index: integer; const OBounds,
  Bounds: TRect);
begin
  inherited Create;
  fIndex:=Index; fOBounds:=OBounds; fBounds:=Bounds;
end;

{ TEHSchemeItemChange }

procedure TEHSchemeItemChange.Activate(S: TScheme; Forward: boolean);
var
  P1,P2 : TSchemeItem;
Begin
  if Forward then
    begin P1:=fOItem; P2:=fItem; end
  else
    begin P1:=fItem; P2:=fOItem; end;

  if P1=nil then
    S.fItems.Insert(fIndex,P2.CopyTo)
  else
    begin
      if P2=nil then
        S.fItems.AtFree(fIndex)
      else
        begin
          TObject(S.fItems[fIndex]).Free;
          S.fItems[fIndex]:=P2.CopyTo
        end;
    end;
end;

constructor TEHSchemeItemChange.Create(Index: integer; const OItem,
  Item: TSchemeItem);
begin
  inherited create;
  fIndex:=Index; fOItem:=OItem; fItem:=Item;
end;

///////////////// TEHSchemeZoomChange /////////////////////

procedure TEHSchemeZoomChange.Activate(S: TScheme; Forward: boolean);

Begin
  if(Forward)then
    S.ReSizeToN(Round((fZoom-fOZoom)))
  else
    S.ReSizeToN(-Round((fZoom-fOZoom)));
end;

constructor TEHSchemeZoomChange.Create(const OZoom,Zoom: double);
begin
  inherited create;
  fZoom:=Zoom; fOZoom:=OZoom;
end;

end.
