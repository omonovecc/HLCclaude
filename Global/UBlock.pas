unit UBlock;

interface

Uses
  Classes, SysUtils, Windows, USystem, UBaseClass, UExtDesigner, UScheme,
  uStrs;

Const
  cbBlock           = 'HLCCAD block';
  cbBlockParameters = 'HLCCAD block parameters';
  cbBlockSection    = 'HLCCAD block section';

Type
  TBlock = class(TBaseClass)
  private
    FItems : TNList;
    FBounds : TRect;
    Function    GetItem(Index : integer) : TBaseClass;
    Function    GetCount : integer;
    Function    GetWidth : integer;
    Function    GetHeight: integer;
    Procedure   SetBounds(R : TRect);
  public
             Scheme : TScheme;
    property Bounds : TRect read FBounds write SetBounds;
    property Items[Index : integer] : TBaseClass read GetItem; Default;
    property Count  : integer read GetCount;
    property Width  : integer read GetWidth;
    property Height : integer read GetHeight;


    Constructor Create(aBounds : TRect; aScheme : TScheme);
    Destructor  Destroy; Override;

    Procedure   Assign(Elastic : boolean);
    Procedure   Add(aItem : TBaseClass);
    Function    Move(dx,dy : integer) : boolean;
    Procedure   Delete;
    Procedure   Fixed;

    Procedure CopyToString(S : TINIStrings);          Override;
    Procedure CopyFromString(S : TINIStrings);        Override;
  End;

implementation

Uses
   UCorpus, UNet, UMath, UConsts;

{-------------------- TBlock -----------------------}
Procedure   TBlock.SetBounds(R : TRect);
Begin
  FBounds:=NormalRect(R);
End;

Function    TBlock.GetWidth : integer;
Begin
  Result:=Bounds.Right-Bounds.Left;
End;

Function    TBlock.GetHeight: integer;
Begin
  Result:=Bounds.Bottom-Bounds.Top;
End;

Function    TBlock.GetItem(Index : integer) : TBaseClass;
Begin
  Result:=FItems[Index];
End;

Function    TBlock.GetCount : integer;
Begin
  Result:=FItems.Count;
End;

Constructor TBlock.Create;
Begin
  Inherited Create;
  FItems:=TNList.Create;
  Bounds:=aBounds;
  Scheme:=aScheme;
  ClipName:=cbBlock;
End;

Destructor  TBlock.Destroy;
Begin
  FItems.Clear;
  FItems.Free;
  Inherited;
End;

Procedure   TBlock.Add(aItem : TBaseClass);
Begin
  FItems.Add(aItem);
End;

Procedure   TBlock.Assign(Elastic : boolean);
Var
  aBounds : TRect;
  Procedure aFindIO;
  Var
    C : TIOContact;
    I : integer;
    R : TRect;
  Begin
    With Scheme do
      For I:=0 to CountContact-1 do
        Begin
          C:=Contact[I];
          R:=C.Bounds;
          if C.Side=drRight then Dec(R.Left,Step2) else Inc(R.Right,Step2);
          if IntersectBounds(R,aBounds) then
            begin
              C.OldBounds:=C.Bounds;
              Self.Add(C);
            end;
        End;
  End;
  Procedure aFindCorpus;
  Var
    C : TCorpus;
    I : integer;
  Begin
    With Scheme do
      For I:=0 to CountCorpus-1 do
        Begin
          C:=Corpus[I];
          if IntersectBounds(C.Bounds,aBounds) then
            begin
              C.OldPos:=C.Bounds.TopLeft;
              Self.Add(C);
            end;
        End;
  End;
  Procedure aFindNet;
  Var
    I : integer;
    H : THub;
    P : TPoint;
  Begin
    With Scheme do
      With TNet(Net) do
        For I:=0 to Count-1 do
          Begin
            H:=Hub[I];
            P:=H.Position;
            P:=MovePoint(P,Step2,Step2);
            if PointInRect(P,aBounds) then Self.Add(H);
          End;
  End;
  procedure aFindItems;
  var
    I : integer;
    Itm : TSchemeItem;
  begin
    for I := 0 to Scheme.fItems.Count-1 do
      begin
        Itm := Scheme.fItems.List[I];
        if IntersectBounds(Itm.Bounds,aBounds) and not RectInRect(aBounds,Itm.Bounds) then
          begin
            Itm.OldBounds := Itm.Bounds;     
            Add(Itm);
          end;
      end;
  end;
Begin
  aBounds:=Bounds;
//  GrowRect(aBounds,-2,-2);
  aFindIO;
  aFindCorpus;
  aFindItems;
  if Elastic then aFindNet;
End;

Function    TBlock.Move(dx,dy : integer) : boolean;
Var
  I : integer;
  O : TObject;
Begin
  Result:=False;
  IntToGrid(dx,Scheme.Step);
  IntToGrid(dy,Scheme.Step);
  if (dx=0) and (dy=0) then Exit;
  Result:=True;
  For I:=0 to Count-1 do
    Begin
      O:=Items[I];
      if O is TIOContact then TIOContact(O).MoveTo(dx,dy,False)
        else
      if O is TCorpus then TCorpus(O).MoveTo(dx,dy,False)
        else
      if O is THub then THub(O).MoveTo(dx,dy)
        else
      if O is TSchemeItem then
        with TSchemeItem(O) do
          Move(Bounds.TopLeft,Point(-dx,-dy),crMove);
    End;
  MoveRect(FBounds,dx,dy);
End;

Procedure   TBlock.Fixed;
Var
  I : integer;
  O : TObject;
Begin
  For I:=0 to Count-1 do
    Begin
      O:=Items[I];
      if O is THub then THub(O).Number:=-2;
    End;
  For I:=0 to Count-1 do
    Begin
      O:=Items[I];
      if O is THub then
        TNet(TScheme(Scheme).Net).CheckHub(THub(O));
    End;
  For I:=0 to Count-1 do
    Begin
      O:=Items[I];
      if O is THub then THub(O).Number:=0;
    End;
  TNet(TScheme(Scheme).Net).PackPoints;
  TScheme(Scheme).MakeHubs;
End;

Procedure   TBlock.Delete;
Var
  I : integer;
  O : TBaseClass;
Begin
  For I:=0 to Count-1 do
    Begin
      O:=Items[I];
      if O is TIOContact then Scheme.FContact.FreeItem(O)
        else
      if O is TCorpus then Scheme.FCorpus.FreeItem(O)
        else
      if O is THub then TNet(Scheme.Net).FHub.FreeItem(O)
        else
      if O is TSchemeItem then Scheme.fItems.FreeItem(O);
    End;
End;

Procedure TBlock.CopyToString(S : TINIStrings);
Var I : integer;
Begin
  S.Add(ClipName);
  S.InitWriteSections;
  Inherited CopyToString(S);
  S.Values['Count' ]:=IntToStr(Count);
  S.Values['Bounds']:=RectToStr(Bounds);
  S.WriteSection(cbBlockParameters);

  For I:=0 to Count-1 do
    Begin
      S.Values['Item']:=Items[I].ClipName;
      S.WriteSection(cbBlockSection);
      Items[I].CopyToString(S);
      S.WriteSection(cbBlockSection);
    End;
  TNet(TScheme(Scheme).Net).BlockRect:=Bounds;
  TNet(TScheme(Scheme).Net).CopyToString(S);
  S.WriteSection(cbBlockSection);
  S.DoneWriteSections;
End;

Procedure TBlock.CopyFromString(S : TINIStrings);
Var
  I,J : integer;
  St  : string;
  IO  : TIOContact;
  C   : TCorpus;
  R   : TRect;
  D   : TPoint;
Begin
  if S[0]<>ClipName then Abort;
  S.Delete(0);
  S.InitReadSections;
  try
    S.ReadSection(cbBlockParameters);
    Inherited CopyFromString(S);
    J:=StrToInt (S.Values['Count' ]);
    R:=StrToRect(S.Values['Bounds']);
    RectToGrid(R,Step);
    D:=Point( Bounds.Left-R.Left,Bounds.Top-R.Top );
    FBounds.Right :=FBounds.Left+(R.Right -R.Left);
    FBounds.Bottom:=FBounds.Top +(R.Bottom-R.Top );
    PointToGrid(D,Step);
    For I:=1 to J do
      Begin
        S.ReadSection(cbBlockSection);
        St:=S.Values['Item'];
        if St=cbIOContact then
          Begin
            S.ReadSection(cbBlockSection);
            IO:=TIOContact.CreateFirst(Rect(0,0,0,0),Scheme);
            try
              IO.CopyFromString(S);
              IO.MoveTo(D.X,D.Y,False);
              TScheme(Scheme).FContact.Add(IO);
              FItems.Add(IO);
            except
              IO.Free; raise;
            End;
          End else
        if St=cbCorpus then
          Begin
            C:=TCorpus.CreateFirst(TScheme(Scheme).ProjectName,'',Scheme);
            try
              C.CopyFromString(S);
              if Not Assigned(C.Project) then
                Begin
                  C.Free; C:=nil;
                End
              else
                Begin
                  C.MoveTo(D.X,D.Y,False);
                  TScheme(Scheme).FCorpus.Add(C);
                  FItems.Add(C);
                End;
            except
              C.Free; raise;
            End;
            S.ReadSection(cbBlockSection);
          End
        else Abort;
      End;
    TNet(TScheme(Scheme).Net).BlockRect:=Bounds;
    S.ReadSection(cbBlockSection);
    S.Delete(0);
    TNet(TScheme(Scheme).Net).CopyFromString(S);
  finally
    S.DoneReadSections;
  End;
End;

end.
