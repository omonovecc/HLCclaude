unit UNet;

interface

Uses
  ExtCtrls, Graphics, Controls, Classes, Windows, SysUtils,
  UImageWithScroll, UBaseClass, USystem, UMath, UCLConsts, 
  UFontName, UBus, UConsts, SystemPlus, UExtDesigner, 
  {$IFNDEF NoAndrew}
  PreModeling,
  {$ENDIF}
  UMessageWindow, UPalette, uStrs;

Type
  THub = class;

  TConnect = class(TBaseClass)
  private
    Function  GetDirect : byte;
    Function  GetLength : integer;
    Function  GetValid : boolean;
  public
    LName,RName : string;
    H1,H2       : THub;
    LType       : byte;
    property Direct : byte read GetDirect;
    property Length : integer read GetLength;
    property Valid  : boolean read GetValid;

    Constructor Create(A,B : THub; ALType : byte; AName1,AName2 : string);
    Function    ReadData(Stream : TNStream) : boolean;  Override;
    Function    WriteData(Stream : TNStream) : boolean; Override;
    { Возращает указатель на связанный с данным узел }
    Function    NextHub(H : THub) : THub;
    { Удаляет связь между точками и удаляет себя }
    Procedure   Disconnect;
    Function    GetHub(Dir : byte) : THub;
    Function    GetName(H : THub) : string;
    Function    Divide(Pos : TPoint; H : THub) : THub;
    Function    IsInOutOne(H : THub; Var S : string) : boolean;
    Function    IsSetNames : boolean;
  End;

  THub = class(TBaseClass)
  private
    FPosition : TPoint;
    FNumber   : Longint;
    FValid    : boolean;
    Function  GetCount : integer;
    Function  GetEnabled : boolean;
    Procedure SetEnabled(F : boolean);
    Function  GetHub(Index : integer) : THub;
    Procedure SetHub(Index : integer; H : THub);
    Function  GetOwner : TBaseClass;
    Procedure SetNumber(N : longint);
  public
             Connect  : TBaseList;
             Bus      : TBus;
             Contact  : TBaseClass;
             Zoom : double;
             Step : integer;
             Step2 : integer;
    property Owner    : TBaseClass read GetOwner;
    property Position : TPoint read FPosition write FPosition;
    property Count    : integer read GetCount;
    property Enabled  : boolean read GetEnabled write SetEnabled;
    property Hub[Index : integer] : THub read GetHub write SetHub;
    property Number   : integer read FNumber write SetNumber;
    property Valid    : boolean read FValid write FValid;

    Constructor Create(Pos : TPoint);
    Destructor  Destroy;                                Override;
    Function    ReadData(Stream : TNStream) : boolean;  Override;
    Function    WriteData(Stream : TNStream) : boolean; Override;
    Function    WriteDataConnect(Stream : TNStream) : integer;

    Procedure   MoveTo(dx,dy : integer);
    Function    AtConnect(Dir : byte) : TConnect;
    Procedure   AtDeleteConnect(Index : integer);
    Procedure   DeleteConnect(C : TConnect);
    Function    IndexOf(P : TConnect) : integer;
    Function    FindLine(P : TPoint; Var H : THub; Var C : TConnect) : boolean;
    Function    GetConnect(H : THub) : TConnect;
    Function    AddConnect(H : THub; LType : byte; AName1,AName2 : string) : TConnect;
  End;

  TNet = class(TBaseClass)
    Dir : byte;
    FD  : boolean;
    TMPHub : THub;
    Function    GetHub(Index : integer) : THub;
    Procedure   SetHub(Index : integer; A : THub);
    Function    GetCount : integer;
    Function    GetBounds : TRect;
  public
    BlockRect  : TRect;
    Elastic    : boolean;
    FHub,Buses : TBaseList;
    InvBus     : TBus;
    PremodelingList : TNList;
    Zoom : double;
    Step : integer;
    Step2 : integer;
    property    Hub[Index : integer] : THub read GetHub write SetHub;
    property    Count : integer read GetCount;
    property    Bounds : TRect read GetBounds;

    Constructor Create;
    Destructor  Destroy;                                Override;
    Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);Override;
    Function    ReadData(Stream : TNStream) : boolean;  Override;
    Function    WriteData(Stream : TNStream) : boolean; Override;
    procedure   ReHub(FZoomScale, OldFZoomScale : Double); Override;
    Procedure   Clear;

    Function    FindHubFrom(Var R : TRect; Var H : THub) : boolean;
    Procedure   Line(X1,Y1,X2,Y2 : integer; LType : byte; LName,RName : string);

    Function    HubAt(P : TPoint) : THub;

    // Вместо ломанных линий добавляет верт. и гор.
    Procedure   CheckLine;
    Procedure   CheckHub(H : THub);

    Procedure   SetBuses;
    Procedure   PrepareModeling;
    Procedure   PostPrepareModeling;
    Function    CreateBus : TBus;
    {$IFNDEF NoAndrew}
    Procedure   SetSource(aOwner : TObject; Dimension : integer;
                  Hub : THub; GoLine : boolean;
                  Var PreModelingInfo : TContactPreModeling;
                  aBusName : string; 
                  Oper : byte);
    {$ENDIF}

    Function    CopyTo : TNet;
    Procedure   SetLine(R : TRect; LType : byte; Name1,Name2 : string);
    Procedure   EnabledAll;
    Function    FindLine(P : TPoint; Var H : THub; Var C : TConnect) : boolean;
    Function    ResetPoint(Pos : TPoint) : boolean;
    Procedure   PackPoints;
    Procedure   CopyToString(S : TINIStrings);          Override;
    Procedure   CopyFromString(S : TINIStrings);        Override;
  End;

Procedure   DrawBusName(Image : TImageWithScroll; P : TPoint; Direct : byte; S : string; CN : TColor);

Function    aGetFirstName(Var FullName,Name,Param : string) : boolean;
Function    aGetLastName(Var FullName,Name,Param : string) : boolean;
Function    aGetRange(Var Param : string; Var P1,P2 : integer) : boolean;
Function    aGetLastRange(Var Param : string; Var P1,P2 : integer) : boolean;

implementation

Uses
  UCorpus, UMain, ULineParameters, Phrase, ULanguage,
  {$IFNDEF NoEditor}
  UDeviceEditor,
  {$ENDIF}
  UDrag;

Procedure   DrawBusName(Image : TImageWithScroll; P : TPoint; Direct : byte; S : string; CN : TColor);
Var
  DrawS : string;
  I,CI,J,K,L  : integer;
  DPos,NPos : TPoint;
  FHor : boolean;
Begin
  CI:=0; // Количество надчёркиваний
  DrawS:=''; // Видимая часть текста
  For I:=1 to Length(S) do
    if S[I]<>'^' then DrawS:=DrawS+S[I] else Inc(CI);
  FHor:=(Direct in [drLeft,drRight]);
  Case Direct Of
    drLeft :
      Begin
        DPos.X:=P.X-BusWidth-Image.Canvas.TextWidth(DrawS);
        DPos.Y:=P.Y-Image.Canvas.TextHeight(DrawS)-1;
      End;
    drRight :
      Begin
        DPos.X:=P.X+BusWidth;
        DPos.Y:=P.Y-Image.Canvas.TextHeight(DrawS)-1;
      End;
    drUp :
      Begin
        DPos.X:=P.X-Image.Canvas.TextHeight(DrawS)-1;
        DPos.Y:=P.Y-BusWidth;
      End;
    drDown :
      Begin
        DPos.X:=P.X-Image.Canvas.TextHeight(DrawS)-BusWidth-1;
        DPos.Y:=P.Y+BusWidth+Image.Canvas.TextWidth(DrawS);
      End;
    else Exit;
  End;
  if FHor then
    Image.TextOut(DPos.X,DPos.Y,DrawS,CN,CN)
  else
    Image.VTextOut(DPos.X,DPos.Y,DrawS,CN,CN);
  if CI=0 then Exit;
  // Draw underline
//  if FHor then Dec(DPos.Y) else Dec(DPos.X);
  While CI>0 do
    Begin
      J:=Pos('^',S);
      K:=Image.Canvas.TextWidth(Copy(S,1,J-1));
      Delete(S,1,J);
      if FHor then Inc(DPos.X,K) else Dec(DPos.Y,K);

      L:=Length(S);
      J:=Pos(',',S); K:=Pos(']',S);
      if K<>0 then
        Begin
          I:=Pos('[',S);
          if J<I then Dec(J)
            else J:=K
        End
      else
        if J=0 then J:=L else Dec(J);
      K:=Image.Canvas.TextWidth(Copy(S,1,J));
      Delete(S,1,J);
      NPos:=DPos;
      if FHor then Inc(DPos.X,K) else Dec(DPos.Y,K);
      Image.Line(NPos.X,NPos.Y,DPos.X,DPos.Y,CN);
      Dec(CI);
    End;
End;


{-------------------- TConnect ----------------------}
Constructor TConnect.Create;
Begin
  Inherited Create;
  LName:=AName1;
  RName:=AName2;
  LType:=ALType;
  H1:=A; H2:=B;
  if GetDirect in [drUp,drLeft] then
    Begin
      SwapPtr(Pointer(H1),Pointer(H2));
      SwapStr(LName,RName);
    End;
End;

Function    TConnect.ReadData(Stream : TNStream) : boolean;
Var V : word;
Begin
  With Stream do
    Begin
      V:=ReadWord;
      if V>0 then InvalidNumberVersion(1);
      Inherited ReadData(Stream);
      LName:=ReadStr;
      RName:=ReadStr;
      LType:=ReadByte;
    End;
  Result:=True;
End;

Function    TConnect.WriteData(Stream : TNStream) : boolean;
Begin
  With Stream do
    Begin
      WriteInt(H1.Number);
      WriteInt(H2.Number);
      WriteWord(0);
      Inherited WriteData(Stream);
      WriteStr(LName);
      WriteStr(RName);
      WriteByte(LType);
    End;
  Result:=True;
End;

Function  TConnect.Divide(Pos : TPoint; H : THub) : THub;
Var N : string;
Begin
  Result:=nil;
  if Not Assigned(Self) then Exit;

  Result:=THub.Create(Pos);
  if Not Assigned(Result) then Exit;
//  if H=H1 then N:=RName else N:='';
  Result.AddConnect(H1,LType,LName,N);
//  if H=H2 then N:=LName else N:='';
  Result.AddConnect(H2,LType,N,RName);
  Disconnect;
End;

Function  TConnect.GetName(H : THub) : string;
Begin
  if H=H1 then Result:=LName else
    if H=H2 then Result:=RName else Result:='';
End;

Function    TConnect.GetDirect : byte;
Begin
  Result:=UMath.GetDirect(H1.Position,H2.Position);
End;

Function    TConnect.GetLength : integer;
Begin
  Result:=0;
  if Assigned(H1) then
    if Assigned(H2) then
      Result:=Trunc(Distance(H1.Position,H2.Position));
End;

Function    TConnect.GetValid : boolean;
Begin
  Result:=(H1.Position.X=H2.Position.X) or (H1.Position.Y=H2.Position.Y);
End;

Function    TConnect.NextHub(H : THub) : THub;
Begin
  if H1=H then Result:=H2
    else
  if H2=H then Result:=H1
    else Result:=nil;
End;

Procedure   TConnect.Disconnect;
Begin
  if Not Assigned(Self) then Exit;
  if Assigned(H1) then H1.DeleteConnect(Self);
  if Assigned(H2) then H2.DeleteConnect(Self);
  Free;
End;

Function    TConnect.GetHub(Dir : byte) : THub;
Begin
  if Dir in [drUp,drLeft] then Result:=H2 else Result:=H1;
End;

Function    TConnect.IsInOutOne(H : THub; Var S : string) : boolean;
Var SS : string;
Begin
  Result:=False;
  S:='';
  SS:=GetName(H);
  if Pos(',',SS)>0 then Exit;
  if Pos('[',SS)>0 then Exit;
  if SS='' then Exit;
  S:=SS;
  Result:=True;
End;

Function    TConnect.IsSetNames : boolean;
Begin
  Result:=Not ((LName='') and (RName=''));
End;
{--------------------- THub -------------------------}
Constructor THub.Create(Pos : TPoint);
Begin
  Inherited Create;
  Position:=Pos;
  Connect:=TBaseList.Create;
  Number:=-1;
End;

Destructor  THub.Destroy;
Var
  C : TConnect;
  I : integer;
Begin
  if Assigned(Contact) then TContact(Contact).Hub:=nil;
  For I:=Count-1 downto 0 do
    Begin
      C:=Connect[I];
      C.Disconnect;
    End;
  Connect.Clear;
  Connect.Free;
  Inherited Destroy;
End;

Function    THub.GetEnabled : boolean;
Begin
  GetEnabled:=Flags[hfEnabled];
End;

Procedure   THub.SetEnabled(F : boolean);
Var I : integer;
Begin
  Flags[hfEnabled]:=F;
  For I:=0 to Count-1 do TConnect(Connect[I]).Enabled:=F;
End;

Function  THub.GetOwner : TBaseClass;
Begin
  Result:=Contact;
End;

Function  THub.GetHub(Index : integer) : THub;
Var C : TConnect;
Begin
  C:=AtConnect(Index);
  if Assigned(C) then Result:=C.NextHub(Self)
    else Result:=nil;
End;

Procedure THub.SetHub(Index : integer; H : THub);
Begin
End;

Procedure   THub.MoveTo(dx,dy : integer);
Begin
  Position:=Point(Position.X+dx,Position.Y+dy);
End;

Function    THub.AtConnect(Dir : byte) : TConnect;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=Connect[I];
      if GetDirect(Self.Position,Result.NextHub(Self).Position)=Dir then Exit;
    End;
  Result:=nil;
End;

Procedure   THub.AtDeleteConnect(Index : integer);
Begin
  if ValidIndexList(Index,Connect) then Connect.Delete(Index);
End;

Procedure   THub.DeleteConnect(C : TConnect);
Begin
  Connect.Delete(IndexOf(C));
End;

Function    THub.IndexOf(P : TConnect) : integer;
Begin
  Result:=Connect.IndexOf(P);
End;

Function    THub.ReadData(Stream : TNStream) : boolean;
Var V : word;
Begin
  V:=Stream.ReadWord;
  if V>0 then InvalidNumberVersion(1);
  Inherited ReadData(Stream);
  Position:=Stream.ReadPoint;

  ReadData:=True;
End;

Function    THub.WriteData(Stream : TNStream) : boolean;
Begin
  Stream.WriteWord(0);
  Inherited WriteData(Stream);
  Stream.WritePoint(Position);
  WriteData:=True;
End;

Function    THub.WriteDataConnect(Stream : TNStream) : integer;
Var
  I : integer;
  C : TConnect;
Begin
  Result:=0;
  For I:=0 to Count-1 do
    Begin
      C:=Connect[I];
      if C.Enabled then
        Begin
          Inc(Result);
          C.WriteData(Stream);
          C.Enabled:=False;
        End;
    End;
End;

Function    THub.GetCount : integer;
Begin
  Result:=Connect.Count;
End;

Function    THub.FindLine(P : TPoint; Var H : THub; Var C : TConnect) : boolean;
Var I : integer;
Begin
  Result:=False;
  if Not Enabled then Exit;
  H:=Self;
  C:=nil;
  if (P.X=Position.X) and (P.Y=Position.Y) then
    Begin Result:=True; Exit; End;
  For I:=0 to Count-1 do
    Begin
      C:=Connect[I];
      if Not C.Enabled then Continue;
      C.Enabled:=False;
      Result:=PointBetweenPoints(P,Position,C.NextHub(Self).Position);
      if Result then
        if (C.NextHub(Self).Position.X<>P.X) or
           (C.NextHub(Self).Position.Y<>P.Y) then Exit;
    End;
  Enabled:=False;
  Result:=False;
End;

Function    THub.GetConnect(H : THub) : TConnect;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=Connect[I];
      if Result.NextHub(H)=Self then Exit;
    End;
  Result:=nil;
End;

Function    THub.AddConnect(H : THub; LType : byte; AName1,AName2 : string) : TConnect;
Begin
  Result:=nil;
  if Self=H then Exit;
  Result:=TConnect.Create(Self,H,LType,AName1,AName2);
  if Not Assigned(Result) then Exit;
  Connect.Add(Result);
  H.Connect.Add(Result);
End;

Procedure THub.SetNumber(N : longint);
Begin
  FNumber:=N;
End;

{------------------ TNet ---------------------}
Constructor TNet.Create;
Begin
  Zoom:=1;
  Step:=18;
  Step2:=9;
  Inherited Create;
  FHub  :=TBaseList.Create;
  Buses:=TBaseList.Create;
  FD:=True;
End;

Destructor  TNet.Destroy;
Begin
  FHub.Free;
  Buses.Free;
  PremodelingList.Free;
  Inherited Destroy;
End;

Function    TNet.ReadData(Stream : TNStream) : boolean;

  Function aReadConnect : boolean;
  Var
    I1,I2 : integer;
    C     : TConnect;
  Begin
    Result:=False;
    I1:=Stream.ReadInt;
    I2:=Stream.ReadInt;
    if Not ValidIndexList(I1,FHub) or Not ValidIndexList(I2,FHub) then Exit;
    C:=THub(Hub[I1]).AddConnect(Hub[I2],0,'','');
    if Not Assigned(C) then Exit;
    C.ReadData(Stream);
    Result:=True;
  End;

Var
  I,C,J : integer;
  H   : THub;
  V   : word;
  P   : TPoint;
  Step2 : Integer;
Begin
  Result:=False;
  V:=Stream.ReadWord;
  if V>0 then InvalidNumberVersion(1);
  Inherited ReadData(Stream);
  C:=Stream.ReadInt;
  For I:=1 to C do
    Begin
      H:=THub.Create(Point(0,0));
      if Not Assigned(H) then Exit;
      H.ReadData(Stream);
      FHub.Add(H);
    End;
  C:=Stream.ReadInt;
  For I:=1 to C do aReadConnect;
  PackPoints;
  ReadData:=True;
  {$IFDEF DrawHubInfo}
  For I:=0 to Count-1 do THub(Hub[I]).Number:=I;
  {$ENDIF}
End;

Function    TNet.WriteData(Stream : TNStream) : boolean;
Var
  I,C : integer;
  P1,P2 : longint;
Begin
  Stream.WriteWord(0);
  Inherited WriteData(Stream);
  EnabledAll;
  Stream.WriteInt(Count);
  For I:=0 to Count-1 do THub(Hub[I]).Number:=I;
  For I:=0 to Count-1 do THub(Hub[I]).WriteData(Stream);
  C:=0; P1:=Stream.Position; Stream.WriteInt(C);
  For I:=0 to Count-1 do C:=C+THub(Hub[I]).WriteDataConnect(Stream);
  With Stream do
    Begin
      P2:=Stream.Position;
      SeekFromBegin(P1);
      WriteInt(C);
      SeekFromBegin(P2);
    End;
  WriteData:=True;
End;

Function aSortHub(Item1, Item2: Pointer): Integer;
Var
  H1,H2 : THub;
Begin
  H1:=Item1; H2:=Item2;
  if H1.Position.X<H2.Position.X then Result:=-1
    else
  if H1.Position.X>H2.Position.X then Result:=1
    else
  if H1.Position.Y<H2.Position.Y then Result:=-1
    else
  if H1.Position.Y>H2.Position.Y then Result:=1
    else Result:=0;
End;

Procedure   TNet.Line(X1,Y1,X2,Y2 : integer; LType : byte; LName,RName : string);
Var
  R          : TRect;
  LDir       : byte;
  I,J        : integer;
  LS,RS      : string;
  Connects   : TNList;
  C,LC,RC    : TConnect;
  H,NH,LP,RP : THub;

  Function aBuildPoint(P : TPoint; aInit : boolean) : THub;
  Var
    I,J : integer;
    PP : TPoint;
  Begin
    For I:=0 to Count-1 do
      Begin
        H:=Hub[I];
        PP:=H.Position;
        if (PP.X=P.X) or (PP.Y=P.Y) then
          For J:=0 to H.Count-1 do
            With TConnect(H.Connect[J]) do
              if Valid then
                if PointInRect(P,Rect(H1.Position.X,H1.Position.Y,
                  H2.Position.X,H2.Position.Y)) then
                  Begin
                    if EqualPoint(P,H1.Position) or
                      EqualPoint(P,H2.Position) then Continue;
                    Result:=Divide(P,H); FHub.Insert(0,Result); 
                    Exit;
                  End;
      End;
    if aInit then
      Begin
        Result:=THub.Create(P);
        FHub.Insert(0,Result);
      End
    else Result:=nil;
  End;

Begin
  Connects:=TNList.Create;
  try
    if Y1=Y2 then LDir:=drRight else LDir:=drDown;
    R:=NormalRect(Rect(X1,Y1,X2,Y2));
    if (R.Left=R.Right) and (R.Top=R.Bottom) then Exit;
    LC:=nil; RC:=nil;
    LP:=nil; RP:=nil;
    // По всем точкам
    For I:=0 to Count-1 do
      Begin
        H:=Hub[I];
        if Not Assigned(H) then Continue;
        // Если не в области то к следующей
        if Not PointInRect(H.Position,R) then Continue;
        if EqualPoint(R.TopLeft,H.Position) then
          if Not Assigned(LP) then LP:=H
            else if LP.Number=-2 then LP:=H;
        if EqualPoint(R.BottomRight,H.Position) then
          if Not Assigned(RP) then RP:=H
            else if RP.Number=-2 then RP:=H;
        // По всем линиям из точки
        For J:=H.Count-1 downto 0 do
          Begin
            C:=H.Connect[J];
            if Not Assigned(C) then Continue;
            if C.Length=0 then Continue;
            // Если линия накладывается
            if Not C.Valid then Continue;
            if Connects.IndexOf(H)<0 then Connects.Add(H);
            if C.Direct=LDir then
              Begin
                // Если второй край не выходит за границу линии
                NH:=C.NextHub(H);
                if NH.Number=-2 then Continue;
                if PointInRect(NH.Position,R) then
                  Begin
                    if Connects.IndexOf(NH)<0 then Connects.Add(NH);
                    C.Disconnect;
                  End
                else
                // Если край уходит за линию
                  Begin
                    // Если это крайняя точка то к следующей
                    if EqualPoint(R.TopLeft,H.Position) or
                      EqualPoint(R.BottomRight,H.Position) then Continue;
                    // Выясним с какой стороны выходит за край
                    if LDir=drRight then
                      Begin
                        if NH.Position.X<X1 then
                          Begin LC:=C; LP:=H; End
                        else
                          Begin RC:=C; RP:=H; End
                      End
                    else
                      if NH.Position.Y<Y1 then
                        Begin LC:=C; LP:=H; End
                      else
                        Begin RC:=C; RP:=H; End;
                  End;
              End;
          End;
      End;
    // Если левая точка лежит на линии
    if Assigned(LC) then
      Begin
        H:=LP;
        LP:=LC.Divide(R.TopLeft,LP); FHub.Insert(0,LP);
        LP.GetConnect(H).Disconnect;
      End;
    // Если это мнимая точка
    if Assigned(LP) then
    if LP.Number=-2 then
      Begin
        H:=aBuildPoint(R.TopLeft,False);
        if Assigned(H) then
          Begin
            For I:=H.Count-1 downto 0 do
              Begin
                C:=H.Connect[I];
                NH:=C.NextHub(H);
                if H=C.H1 then
                  Begin
                    LS:=C.LName;
                    RS:=C.RName;
                  End
                else
                  Begin
                    LS:=C.RName;
                    RS:=C.LName;
                  End;
                LP.AddConnect(NH,C.LType,LS,RS);
                C.Disconnect;
              End;
            FHub.FreeItem(H);
          End;
      End;
    // Если левая точка не существует
    if Not Assigned(LP) then LP:=aBuildPoint(R.TopLeft,True);
    // Если правая точка лежит на линии
    if Assigned(RC) then
      Begin
        H:=RP;
        RP:=RC.Divide(R.BottomRight,RP); FHub.Insert(0,RP);
        RP.GetConnect(H).Disconnect;
      End;
    // Если это мнимая точка
    if Assigned(RP) then
    if RP.Number=-2 then
      Begin
        H:=aBuildPoint(R.BottomRight,False);
        // Если точка на линии то копируем её связи
        if Assigned(H) then
          Begin
            For I:=H.Count-1 downto 0 do
              Begin
                C:=H.Connect[I];
                NH:=C.NextHub(H);
                if H=C.H1 then
                  Begin
                    LS:=C.LName;
                    RS:=C.RName;
                  End
                else
                  Begin
                    LS:=C.RName;
                    RS:=C.LName;
                  End;
                RP.AddConnect(NH,C.LType,LS,RS);
                C.Disconnect;
              End;
            FHub.FreeItem(H);
          End;
      End;
    // Если правая точка не существует
    if Not Assigned(RP) then RP:=aBuildPoint(R.BottomRight,True);
    // Рисуем линию
    Connects.Sort(aSortHub);
    NH:=LP;
    For I:=0 to Connects.Count-1 do
      Begin
        H:=Connects[I];
        if (H.Count=0) or (H=LP) or (H=RP) or (H.Number=-2) then Continue;
        if NH=LP then LS:=LName else LS:='';
        C:=NH.GetConnect(H);
        if Assigned(C) then C.Disconnect;
        NH.AddConnect(H,LType,LS,'');
        NH:=H;
      End;
    C:=NH.GetConnect(RP);
    if Assigned(C) then C.Disconnect;
    if NH=LP then LS:=LName else LS:='';
    NH.AddConnect(RP,LType,LS,RName);
  finally
    Connects.Clear; Connects.Free;
  End;
End;

Procedure   TNet.CheckHub(H : THub);
Var
  J : integer;
  C : TConnect;
  P1,P2,PP1,PP2 : TPoint;
  LType         : byte;
  LName,RName   : string;
  H2,H3         : THub;
Begin
  For J:=H.Count-1 downto 0 do
    Begin
      if FHub.IndexOf(H)<0 then Exit;
      // Запомним параметры линии и удалим её
      if J>H.Count-1 then Continue;
      C:=H.Connect[J];
      LType:=C.LType; LName:=C.LName; RName:=C.RName;
      H2:=C.NextHub(H);
      P1:=H2.Position; P2:=H.Position;
      C.Disconnect;
      // Если линия не ломалась
      if (P1.X=P2.X) or (P1.Y=P2.Y) then
        Begin
          if H2.Count=1 then
            Begin
              H3:=TConnect(H2.Connect[0]).NextHub(H2);
              if PointInRect(H3.Position,NormalRect(Rect(P1.X,P1.Y,P2.X,P2.Y))) then
                Begin
                  TConnect(H2.Connect[0]).Disconnect;
                  P1:=H3.Position;
                End;
            End;
          Line(P1.X,P1.Y,P2.X,P2.Y,LType,LName,RName);
          Continue;
        End;
      // Если линия ломалась
      PP1:=Point((P1.X+P2.X) div 2,(P1.Y+P2.Y) div 2);
      PP2:=PP1;
      if C.Direct in [drLeft,drRight] then
        Begin PP1.Y:=P1.Y; PP2.Y:=P2.Y; End
      else
        Begin PP1.X:=P1.X; PP2.X:=P2.X; End;
      IntToGrid(PP1.X,Step); IntToGrid(PP1.Y,Step2);
      IntToGrid(PP2.X,Step); IntToGrid(PP2.Y,Step2);
      // Set new lines
      if H2.Count=1 then
        Begin
          H3:=TConnect(H2.Connect[0]).NextHub(H2);
          if PointInRect(H3.Position,NormalRect(Rect(PP1.X,PP1.Y,PP2.X,PP2.Y))) then
            Begin
              TConnect(H2.Connect[0]).Disconnect;
              P1:=H3.Position;
              PP1:=P1;
            End;
        End;
      Line(P1.X,P1.Y,PP1.X,PP1.Y,LType,LName,'');
      Line(PP1.X,PP1.Y,PP2.X,PP2.Y,LType,'','');
      Line(PP2.X,PP2.Y,P2.X,P2.Y,LType,'',RName);
    End;
  H.Connect.Pack;
End;

Procedure   TNet.CheckLine;
Var
  I,J : integer;
  H   : THub;
  C   : TConnect;
  P1,P2,PP1,PP2 : TPoint;
  LType         : byte;
  LName,RName   : string;
Begin
  EnabledAll;
  For I:=0 to Count-1 do
    Begin
      H:=Hub[I];
      if Not H.Enabled then Exit;
      For J:=H.Count-1 downto 0 do
        Begin
          C:=H.Connect[J];
          if Not C.Enabled then Exit;
          C.Enabled:=False;
          P1:=C.H1.Position; P2:=C.H2.Position;
          if (P1.X=P2.X) or (P1.Y=P2.Y) then Continue;
          // Calc points
          PP1:=Point((P1.X+P2.X) div 2,(P1.Y+P2.Y) div 2);
          PP2:=PP1;
          if C.Direct in [drLeft,drRight] then
            Begin PP1.Y:=P1.Y; PP2.Y:=P2.Y; End
          else
            Begin PP1.X:=P1.X; PP2.X:=P2.X; End;
          IntToGrid(PP1.X,Step); IntToGrid(PP1.Y,Step2);
          IntToGrid(PP2.X,Step); IntToGrid(PP2.Y,Step2);
          // Set new lines
          LType:=C.LType; LName:=C.LName; RName:=C.RName;
          C.H1.Connect.DeleteItem(C);
          C.H2.Connect.DeleteItem(C);
          C.Free;
          Line(P1.X,P1.Y,PP1.X,PP1.Y,LType,LName,'');
          Line(PP1.X,PP1.Y,PP2.X,PP2.Y,LType,'','');
          Line(PP2.X,PP2.Y,P2.X,P2.Y,LType,'',RName);
        End;
      H.Connect.Pack;
      H.Enabled:=False;
    End;
End;

Procedure   TNet.Draw(Image : TImageWithScroll; Palette : TPalette);
Var
  I,Gap : integer;
  CN,CIP,COP,CIL,CIB,CUL,CDL,CUB,CDB : TColor;
  RR            : TRect;
  D : THub;
  Procedure   bDrawLine(P1,P2 : TPoint; FLine,FHor,FSharp1,FSharp2 : boolean; CI,CU,CD : TColor);
  Var D1,D2 : integer;
  Begin
    MovePoint(P1,Step2,Step2);
    MovePoint(P2,Step2,Step2);
    // Inner
    if FLine then Image.Line(P1.X,P1.Y,P2.X,P2.Y,CI)
    else
      Begin
        Image.Line(P1.X,P1.Y,P2.X,P2.Y,CI);
        if FHor then Image.Line(P1.X,P1.Y+1*Gap,P2.X,P2.Y+1*Gap,CI)
          else Image.Line(P1.X+1*Gap,P1.Y,P2.X+1*Gap,P2.Y,CI);
      End;
    // Bounds
    if FLine then
      Begin
        if FSharp1 then D1:=1*Gap else D1:=0;
        if FSharp2 then D2:=1*Gap else D2:=0;
        if FHor then
          Begin
            Image.Line(P1.X+D1,P1.Y-1*Gap,P2.X-D2,P2.Y-1*Gap,CU);
            Image.Line(P1.X+D1,P1.Y+1*Gap,P2.X-D2,P2.Y+1*Gap,CD);
          End
        else
          Begin
            Image.Line(P1.X-1*Gap,P1.Y+D1,P2.X-1*Gap,P2.Y-D2,CU);
            Image.Line(P1.X+1*Gap,P1.Y+D1,P2.X+1*Gap,P2.Y-D2,CD);
          End;
      End
    else
      Begin
        if FSharp1 then D1:=2*Gap else D1:=0;
        if FSharp2 then D2:=2*Gap else D2:=0;
        if FHor then
          Begin
            Image.Line(P1.X+D1,P1.Y-1*Gap,P2.X-D2,P2.Y-1*Gap,CU);
            Image.Line(P1.X+D1,P1.Y+2*Gap,P2.X-D2,P2.Y+2*Gap,CD);
          End
        else
          Begin
            Image.Line(P1.X-1*Gap,P1.Y+D1,P2.X-1*Gap,P2.Y-D2,CU);
            Image.Line(P1.X+2*Gap,P1.Y+D1,P2.X+2*Gap,P2.Y-D2,CD);
          End;
      End;
  End;

  Procedure   DrawLine(P1,P2 : TPoint; FLine,FHor,FSharp1,FSharp2 : boolean; CI,CU,CD : TColor);
  Var
    PP1,PP2 : TPoint;
  Begin
    if (P1.X<>P2.X) and (P1.Y<>P2.Y) then
      Begin
        PP1:=Point((P1.X+P2.X) div 2,(P1.Y+P2.Y) div 2);
        PP2:=PP1;
        if FHor then
          Begin PP1.Y:=P1.Y; PP2.Y:=P2.Y; End
        else
          Begin PP1.X:=P1.X; PP2.X:=P2.X; End;
        Inc(PP1.X,Step2); Inc(PP2.X,Step2);
        IntToGrid(PP1.X,Step); IntToGrid(PP1.Y,Step2);
        IntToGrid(PP2.X,Step); IntToGrid(PP2.Y,Step2);
        Dec(PP1.X,Step2); Dec(PP2.X,Step2);
        bDrawLine(P1 ,PP1,FLine,FHor,FSharp1,FSharp2,CI,CU,CD);
        bDrawLine(PP1,PP2,FLine,Not FHor,FSharp1,FSharp2,CI,CU,CD);
        bDrawLine(PP2,P2 ,FLine,FHor,FSharp1,FSharp2,CI,CU,CD);
      End
    else bDrawLine(P1,P2,FLine,FHor,FSharp1,FSharp2,CI,CU,CD);
  End;

  Procedure   DrawLines(Hub : THub);
  Var
    C          : TConnect;
    I          : integer;
    P1,P2      : TPoint;
    FHor,FLine : boolean;
    D          : byte;
  Begin
    if Not Hub.Enabled then Exit;
    {$IFDEF DrawHubInfo}
    Image.TextOut(Hub.Position.X-Random(10),Hub.Position.Y-10,
      IntToStr(Hub.Count)+'('+IntToStr(Hub.Position.X)+','+
      IntToStr(Hub.Position.Y)+') #'+IntToStr(Hub.Number),clBlack,clWhite);
    {$ENDIF}
    For I:=0 to Hub.Count-1 do
      Begin
        // Get information
        C:=Hub.Connect[I];
        P1:=C.H1.Position; P2:=C.H2.Position;
        P1:=MovePoint(P1,Step2,Step2); P2:=MovePoint(P2,Step2,Step2);
        FLine:=(C.LType=ltLine);
        if (Not C.Enabled) or (Not LineInRect(P1,P2,RR)) then Continue;
        FHor :=(C.Direct in [drLeft,drRight]);
        // Draw frame
        if FLine then
          DrawLine(P1,P2,FLine,FHor,C.H1.Count>2,C.H2.Count>2,CIL,CUL,CDL)
        else
          DrawLine(P1,P2,FLine,FHor,C.H1.Count>2,C.H2.Count>2,CIB,CUB,CDB);
        // Draw names
        D:=C.Direct;
        if Length(C.LName)<>0 then DrawBusName(Image,P1,D,C.LName,CN);
        if Length(C.RName)<>0 then DrawBusName(Image,P2,AntiDir(D),C.RName,CN);
{        if FHor then
          Begin
            if C.LName<>'' then
              Image.TextOut(P1.X+BusWidth,
                P1.Y-Image.Canvas.TextHeight(C.LName)-1,C.LName,CN,CN);
            if C.RName<>'' then
              Image.TextOut(P2.X-Image.Canvas.TextWidth(C.RName)-BusWidth,
                P2.Y-Image.Canvas.TextHeight(C.RName)-1,C.RName,CN,CN);
          End
        else
          Begin
            if C.LName<>'' then
              Image.VTextOut(P1.X-Image.Canvas.TextHeight(C.LName)-1,
                P1.Y+BusWidth+Image.Canvas.TextWidth(C.LName),C.LName,CN,CN);
            if C.RName<>'' then
              Image.VTextOut(P1.X-Image.Canvas.TextHeight(C.RName)-1,
                P2.Y-1,C.RName,CN,CN);
          End;}
        C.Enabled:=False;
      End;
    if (Hub.Count>2) then
      Image.Circle(Hub.Position.X+Step2+1*Gap,Hub.Position.Y+Step2+1*Gap,3*Gap,CIP,COP);
    Hub.Enabled:=False;
  End;

Begin
  Gap:=Round(LineWidth*Zoom);
  Image.Canvas.Pen.Width:=Gap;
  With Image.Canvas.Font do
    Begin
      Size :=Round(Palette[clLineName].Size*Zoom);
//      Name :=Palette[clLineName].FontName;
      Style:=Palette[clLineName].FontStyles;
    End;
  CN :=Palette[clLineName ].Color;
  CIP:=Palette[clPoint    ].Color;
  COP:=Palette[clPoint    ].BkColor;
  CIL:=Palette[clLine     ].Color;
  CUL:=Palette[clLineFrame].Color;
  CDL:=Palette[clLineFrame].BkColor;
  CIB:=Palette[clBus      ].Color;
  CUB:=Palette[clBusFrame ].Color;
  CDB:=Palette[clBusFrame ].BkColor;
  RR:=Image.DrawBounds;
  EnabledAll;
  For I:=0 to Count-1 do DrawLines(THub(Hub[I]));
End;

Procedure TNet.ReHub(FZoomScale, OldFZoomScale : Double);
 procedure ReSize(Hub : THub ;FZoomScale, OldFZoomScale : Double);
 var
  I     : integer;
  P     : TPoint;
  C     : TConnect;
 begin
 Hub.Zoom:=Zoom ;
 Hub.Step:=Step ;
 Hub.Step2:=Step  ;
 P:=Hub.FPosition;
 P.x:=Round(P.x/OldFZoomScale*FZoomScale);
 P.y:=Round(P.y/OldFZoomScale*FZoomScale);
 Hub.Position:=P;
 end;
var I : integer;
D: THub;
begin
 Zoom:=Zoom+Round(FZoomScale-OldFZoomScale);
 Step:=Step+18*Round(FZoomScale-OldFZoomScale);
 Step2:=Step2+9*Round(FZoomScale-OldFZoomScale);
 EnabledAll;
  For I:=0 to Count-1 do
    ReSize(THub(Hub[I]),FZoomScale, OldFZoomScale);
end;

Procedure   TNet.EnabledAll;
Var I : integer;
Begin
  For I:=0 to Count-1 do THub(Hub[I]).Enabled:=True;
End;

Procedure   TNet.Clear;
Begin
  FHub.FreeAll;
End;

Function    TNet.FindHubFrom(Var R : TRect; Var H : THub) : boolean;
Var I : integer;
Begin
  For I:=0 to FHub.Count-1 do
    Begin
      H:=Hub[I];
      if Not H.Enabled then Continue;
      if PointInRect(H.Position,R) then Break;
      H:=nil;
    End;
  Result:=Assigned(H);
End;

Function    TNet.HubAt(P : TPoint) : THub;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=Hub[I];
      if (Result.Position.X=P.X) and (Result.Position.Y=P.Y) then Exit;
    End;
  Result:=nil;
End;

Function    TNet.GetHub(Index : integer) : THub;
Begin
  if ValidIndexList(Index,FHub) then Result:=FHub[Index]
    else Result:=nil;
End;

Procedure   TNet.SetHub(Index : integer; A : THub);
Var H : THub;
Begin
  H:=Hub[Index];
  if Assigned(H) then FHub.FreeItem(H) else Index:=Count;
  if Assigned(A) then FHub.Insert(Index,A);
End;

Function    TNet.GetCount : integer;
Begin
  GetCount:=FHub.Count;
End;

Function    TNet.GetBounds : TRect;
Var
  I : integer;
  P : TPoint;
Begin
  Result:=Rect(0,0,0,0);
  EnabledAll;
  For I:=0 to Count-1 do
    Begin
      P:=Hub[I].Position;
      Result.Right :=Max(Result.Right ,P.X+Step);
      Result.Bottom:=Max(Result.Bottom,P.Y+Step);
    End;
End;

Function    TNet.FindLine(P : TPoint; Var H : THub; Var C : TConnect) : boolean;
Var I : integer;
Begin
  Result:=True;
  For I:=0 to Count-1 do
    if THub(Hub[I]).FindLine(P,H,C) then Exit;
  Result:=False;
End;

Procedure   TNet.PackPoints;

    Procedure aCheckHub(H : THub);
    Var C1,C2 : TConnect;
    Begin
      {$IFNDEF NoEditor}
      if Assigned(DeviceEditor) then
        {$IFDEF NewEditor}
        if (H.Position.X<0) or (H.Position.X>DeviceEditor.HSBar.Max) or
          (H.Position.Y<0) or (H.Position.Y>DeviceEditor.VSBar.Max) then
        {$ELSE}
        if (H.Position.X<0) or (H.Position.X>DeviceEditor.SHScrollBar.Max) or
          (H.Position.Y<0) or (H.Position.Y>DeviceEditor.SVScrollBar.Max) then
        {$ENDIF}
          Begin FHub.FreeItem(H); Exit; End;
      {$ENDIF}
      Case H.Count of
        0 : FHub.FreeItem(H);
        2 : Begin
              C1:=H.Connect[0];
              C2:=H.Connect[1];
              if (C1.Valid) and (C2.Valid) and
                 (C1.Direct=C2.Direct) and (C1.LType=C2.LType){ and
                 (C1.GetName(H)='') and (C2.GetName(H)='')} then
                Begin
                  C1.NextHub(H).AddConnect(C2.NextHub(H),C1.LType,
                    C1.GetName(C1.NextHub(H)),C2.GetName(C2.NextHub(H)));
                  FHub.FreeItem(H);
                End;
            End;
      End;
    End;

Var I : integer;
Begin
  For I:=Count-1 downto 0 do aCheckHub(Hub[I]);
End;

Procedure   TNet.SetLine(R : TRect; LType : byte; Name1,Name2 : string);

  Procedure AFree(P : THub);
  Begin
    if P.Count=0 then FHub.FreeItem(P);
  End;

  Procedure SetPoint(P : TPoint; Dir : byte; Var H : THub; Var C : TConnect);
  Begin
    EnabledAll;
    if FindLine(P,H,C) then
      Begin
        if Assigned(C) then
          Begin
            { Если линию делим перпендикуляром }
            if (C.GetDirect<>Dir) and (C.GetDirect<>AntiDir(Dir)) then
              Begin
                H:=THub.Create(P);
                FHub.Add(H);
                H.AddConnect(C.H1,C.LType,C.LName,'');
                H.AddConnect(C.H2,C.LType,'',C.RName);
                C.Disconnect;
                C:=nil;
              End else H:=C.GetHub(Dir)
          End
        else C:=H.AtConnect(Dir);
      End
    else
      Begin
        H:=THub.Create(P);
        FHub.Add(H);
        C:=nil;
      End;
  End;

  Function  AGo(Var H1,H2 : THub; C1,C2 : TConnect; Dir : byte) : boolean;
  Begin
    Result:=False;
    if GetDirect(H1.Position,H2.Position)=Dir then
      Repeat
        if H1=H2 then Exit;
        if C1=C2 then
          if Not Assigned(C1) then Break else Exit;
        if GetDirect(H1.Position,H2.Position) in [drUp,drLeft] then Exit;
        if Assigned(C1) then
          Begin
            H1:=C1.NextHub(H1);
            C1:=H1.AtConnect(Dir);
          End else
        if Assigned(C2) then
          Begin
            H2:=C2.NextHub(H2);
            C2:=H2.AtConnect(AntiDir(Dir));
          End else Break;
      Until False;
    Result:=True;
  End;

Var
//  SH,FH : THub;
//  SC,FC : TConnect;
  Dir   : byte;
Begin
  RectToGrid(R,Step2);
  Dir:=GetDirect(R.TopLeft,R.BottomRight);
  if Dir in [drLeft,drUp] then
    Begin
      SwapInt(R.Left,R.Right);
      SwapInt(R.Top,R.Bottom);
//      Dir:=GetDirect(R.TopLeft,R.BottomRight);
    End;
  Line(R.Left,R.Top,R.Right,R.Bottom,LType,Name1,Name2);
  Exit;
  { Поиск линий на которые возможно попали точки если нет то создадим }
{  SH:=nil; FH:=nil; SC:=nil; FC:=nil;
  SetPoint(R.TopLeft,Dir,SH,SC);
  SetPoint(R.BottomRight,AntiDir(Dir),FH,FC);
  if Not AGo(SH,FH,SC,FC,Dir) then Begin AFree(SH); AFree(FH); Exit; End;
  SH.AddConnect(FH,LType,Name1,Name2);
  PackPoints;
}End;

Function    TNet.ResetPoint(Pos : TPoint) : boolean;
Var
  H,H1,H2 : THub;
  C1,C2 : TConnect;
Begin
  Result:=False;
  EnabledAll;
  if Not FindLine(Pos,H1,C1) then Exit;
  if Assigned(C1) then
    Begin
      { Find second line }
      if Not FindLine(Pos,H2,C2) then Exit;
      { Connect two intersect line }
      { C1 - horiz, C2 vertic      }
      H:=THub.Create(Pos);
      FHub.Add(H);
      H.AddConnect(C1.H1,C1.LType,C1.LName,'');
      H.AddConnect(C1.H2,C1.LType,'',C1.RName);
      H.AddConnect(C2.H1,C2.LType,C1.LName,'');
      H.AddConnect(C2.H2,C2.LType,'',C1.RName);
      C1.Disconnect; C2.Disconnect;
      Result:=True;
    End else
  if Assigned(H1) then
    if H1.Count=4 then
      Begin
        { Divide four line }
        C1:=H1.AtConnect(drUp);    if Not Assigned(C1) then Exit;
        C2:=H1.AtConnect(drDown);  if Not Assigned(C2) then Exit;
        C1.NextHub(H1).AddConnect(C2.NextHub(H1),C1.LType,C1.LName,C2.RName);
        C1:=H1.AtConnect(drLeft);  if Not Assigned(C1) then Exit;
        C2:=H1.AtConnect(drRight); if Not Assigned(C2) then Exit;
        C1.NextHub(H1).AddConnect(C2.NextHub(H1),C1.LType,C1.LName,C2.RName);
        FHub.FreeItem(H1);
        Result:=True;
      End;
End;

Function    TNet.CreateBus : TBus;
Begin
  Result:=TBus.Create;
  Buses.Add(Result);
End;

Procedure   TNet.SetBuses;

  Procedure AFind(H : THub);
  Var
    Name    : string;
    Hub     : THub;
    Bus     : TBus;
    BusItem : TBusItem;
    I       : integer;
    C       : TConnect;
    // Установка шины Bus начиная с узла Hub
    Procedure ASetBus(Hub : THub);
    Var
      I : integer;
      C : TConnect;
    Begin
      // Укажем точке шину
      Hub.Bus:=Bus;
      For I:=0 to Hub.Count-1 do
        Begin
          C:=Hub.Connect[I];
          { Если мы здесь не были }
          if C.Enabled then
            Begin
              { Если заданы имена }
              if C.IsSetNames then
                Begin
                  { Если совпадают имена - добавим источник }
                  if BusItem.Name=C.GetName(Hub) then
                    BusItem.AddSource(TBusSource.Create(C.NextHub(Hub),C));
                  Continue;
                End
              else
                { Если имена не заданы сканируем дальше }
                Begin
                  C.Enabled:=False;
                  ASetBus(C.NextHub(Hub));
                  C.Enabled:=True;
                End;
            End;
        End;
    End;

  Begin
    // По всем связям
    For I:=0 to H.Count-1 do
      Begin
        C:=H.Connect[I];
        if Not C.Enabled then Continue;
        // Если с этого края задано имя значит дальше идти нельзя
        if (C.GetName(H)<>'') and Not Assigned(H.Bus) then Continue;
        // Работаем вторым узлом
        Hub:=C.NextHub(H);
        // Если нет имени или их много значит это не вход в шину 
        if Not C.IsInOutOne(Hub,Name) then Continue;
        // Укажем что узел принадлежит шине 
        if Not Assigned(Hub.Bus) then Hub.Bus:=CreateBus;
        Bus:=Hub.Bus;
        BusItem:=Bus.ExistItem(Name);
        if Assigned(BusItem) then Continue;
        // Отметим линию как рассмотренную 
        C.Enabled:=False;
        BusItem:=Bus.AddItem(Name,-1,TBusSource.Create(H,C));
        ASetBus(Hub);
      End;
  End;

  Procedure ASetInvBus(H : THub);
  Var
    Name    : string;
    BusItem : TBusItem;
    C       : TConnect;
  Begin
    if (H.Count=1) and Not Assigned(H.Bus) then
      Begin
        C:=H.Connect[0];
        H.Bus:=InvBus;
        Name:=C.GetName(H);
        if Length(Name)=0 then Exit;
        if (Pos('[',Name)>0) or (Pos(',',Name)>0) then Exit;
        // Укажем что узел принадлежит шине
        BusItem:=InvBus.ExistItem(Name);
        if Not Assigned(BusItem) then
          InvBus.AddItem(Name,-1,TBusSource.Create(C.NextHub(H),C))
        else
          BusItem.AddSource(TBusSource.Create(C.NextHub(H),C));
      End;
  End;

Var
  I : integer;
Begin
  EnabledAll;
  // Невидимая шина
  InvBus.Free;
  InvBus:=CreateBus;
  For I:=0 to Count-1 do ASetInvBus(Hub[I]);
  // Поиск шин
  For I:=0 to Count-1 do AFind(Hub[I]);
End;

Procedure   TNet.PrepareModeling;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Hub[I].Bus:=nil; Hub[I].Number:=I; Hub[I].Contact:=nil;
    End;
  Buses.FreeAll;
  SetBuses;
  EnabledAll;
End;

Procedure   TNet.PostPrepareModeling;

  Procedure aSetInvBus(H : THub);
  Var
    Name  : string;
    Info1,Info2,In1 : TContactPreModeling;
    C     : TConnect;
  Begin
    // Если несколько связей или уже добавлено в невидимую шину
    if (H.Count<>1) then Exit;
    C:=TConnect(H.Connect[0]);
    Name:=C.GetName(H);
    if Length(Name)=0 then Exit;
    if (Pos('[',Name)=0) and (Pos(',',Name)=0) then Exit;
    Info1:=nil; Info2:=nil; In1:=nil;
    try
      SetSource(nil,1,H,False,Info1,Name,1);
      if Assigned(Info1) then
        Begin PremodelingList.Add(Info1); In1:=Info1; Info1:=nil; End;
      C.Enabled:=False; H:=C.NextHub(H); Name:=C.GetName(H);
      if H.Count=1 then SetSource(nil,1,H,False,Info2,Name,1)
        else SetSource(nil,1,H,False,Info2,Name,2);
      if Assigned(Info2) then
        if Assigned(In1) then
          Begin
            Info2.SplitTarget(In1);
            PremodelingList.Add(Info2);
            Info2:=nil;
          End;
    finally
      Info1.Free; Info2.Free;
    End;
  End;

Var
  I,J,II,JJ : integer;
  H : THub;
  S : string;
  CPI,CPI2 : TContactPremodeling;
  LPI,LPI2 : TLinePremodeling; 
Begin
//  PremodelingList:=TNList.Create;
  // Поиск связей 1,1,1    CON[2-0]
  //              -----------------
//  For I:=0 to Count-1 do aSetInvBus(Hub[I]);
  EnabledAll;
  For I:=0 to Count-1 do
    begin
      H:=Hub[I];
      if H.Count=1 then
        begin
          S:=TConnect(H.Connect[0]).GetName(H);
          if S<>'' then
            begin
              CPI:=nil; CPI2:=nil;
              try
                SetSource(nil,0,H,True,CPI ,S,1);
                SetSource(nil,0,H,True,CPI2,S,2);
                if (CPI<>CPI2) and (CPI<>nil) and (CPI2<>nil) then
                  if CPI.Count=CPI2.Count then
                    begin
                      For J:=0 to CPI.Count-1 do
                        begin
                          LPI:=CPI.Lines[J]; LPI2:=CPI2.Lines[J];
                          For II:=LPI.Count-1 downto 0 do
                            For JJ:=LPI2.Count-1 downto 0 do
                              LPI .Links[II].Add(LPI2.Links[JJ]);
                          For II:=LPI.Count-1 downto 0 do
                            LPI .Delete(LPI .Links[II]);
                          For JJ:=LPI2.Count-1 downto 0 do
                            LPI2.Delete(LPI2.Links[JJ]);
                        end;
                    end
                  else
                    raise Exception.Create('Line count error');
              finally
                CPI.Free; CPI2.Free;
              end;
            end;
        end;
    end;
End;

{ Выделение имени }
Function  aGetFirstName(Var FullName,Name,Param : string) : boolean;
Var
  I,J : integer;
Begin
  Result:=False;
  Name:=''; Param:='';
  if FullName='' then Exit;

  // Выделение имени с параметрами в Param 
  I:=Pos(',',FullName);
  J:=Pos(']',FullName);
  if I<J then I:=J+1;
  if I<1 then I:=Length(FullName)+1;
  Param:=Copy(FullName,1,I-1);
  FullName:=Copy(FullName,I+1,Length(FullName));

  I:=Pos('[',Param);
  if I<1 then I:=Length(Param)+1;
  Name:=Copy(Param,1,I-1);
  Param:=Copy(Param,I+1,Length(Param)-I-1);
  Result:=True;
End;

Function  aGetLastName(Var FullName,Name,Param : string) : boolean;
Var
  I,II : integer;
Begin
  Result:=False;
  Name:=''; Param:='';
  if FullName='' then Exit;

  // Выделение имени с параметрами в Param 
  I:=LastPos(',',FullName);
  II:=LastPos(']',FullName);
  if II>I then
    Begin
      I:=LastPos('[',FullName);
      Param:=Copy(FullName,I+1,Length(FullName)-I-1);
      FullName:=Copy(FullName,1,I-1);

      I:=LastPos(',',FullName);
    End
  else
    Param:='';
  Name:=Copy(FullName,I+1,High(Integer));
  FullName:=CopY(FullName,1,I-1);
  Result:=True;
End;

// Разбор параметров   ( "2-3,256,5-3" )
Function aGetRange(Var Param : string; Var P1,P2 : integer) : boolean;
Var
  I : integer;
  S : string;
Begin
  Result:=False;
  if Param='' then Exit;

  I:=Pos(',',Param);
  if I<1 then I:=Length(Param)+1;
  S:=Copy(Param,1,I-1);
  Param:=Copy(Param,I+1,Length(Param));
  I:=Pos('-',S);
  if I=0 then
    Begin
      P1:=ValueToInt(S);
      P2:=P1;
    End
  else
    Begin
      P1:=ValueToInt(Copy(S,1,I-1));
      P2:=ValueToInt(Copy(S,I+1,Length(S)));
    End;
  Result:=True;
End;

Function    aGetLastRange(var Param : string; var P1,P2 : integer) : boolean;
Var
  I : integer;
  S : string;
begin
  Result:=False;
  if Param='' then Exit;

  I:=LastPos(',',Param);
  if I<1 then I:=0;
  S:=Copy(Param,I+1,MaxInt);
  Param:=Copy(Param,1,I-1);
  I:=Pos('-',S);
  if I=0 then
    begin
      P1:=StrToIntDef(S,0);
      P2:=P1;
    end
  else
    begin
      P1:=StrToInt(Copy(S,1,I-1));
      P2:=StrToInt(Copy(S,I+1,Length(S)));
    end;
  Result:=True;
end;

{$IFNDEF NoAndrew}
Procedure   TNet.SetSource(aOwner : TObject; Dimension : integer; Hub : THub; GoLine : boolean;
              Var PreModelingInfo : TContactPreModeling; aBusName : string; Oper : byte);

  // Перенос по параметрам
  Procedure AAddConnect(Dest,Source : TContactPreModeling; Param : string;
              StartPos : integer; aPosition : TPoint);
  Var I,P1,P2,C : integer;
  Begin
    C:=Source.Count;
    { Если нет параметров - копирование }
    if Param='' then
      Begin
        I:=StartPos+Source.Count;
        if Dest.Count>I then
          //raise ECompileError.Create(erWarning,Ph(pherErrorAccount)+
          raise ECompileError.Create(erError,Ph(pherErrorAccount)+
            ' ('+IntToStr(Dest.Count)+'='+IntToStr(I)+')'
            ,'','','',aPosition,9);
        Dest.Count:=I;
        For I:=0 to Source.Count-1 do
          Dest.Lines[StartPos+I].SplitTarget(Source.Lines[{Source.Count-1-}I]);
        Exit;
      End;
    try
      While AGetRange(Param,P1,P2) do
        if P1<=P2 then
          Begin
            For I:=P2 downto P1 do
              if I<C then
                Begin
                  While StartPos>=Dest.Count do Dest.Count:=Dest.Count+1;
                  Dest.Lines[StartPos].SplitTarget(Source.Lines[I]);
                  Inc(StartPos);
                End
              else raise ECompileError.Create(erError,Ph(pherErrorAccount),
                           '','','',aPosition,9);
          End
        else
          For I:=P2 to P1 do
            if I<C then
              Begin
                While StartPos>=Dest.Count do Dest.Count:=Dest.Count+1;
                Dest.Lines[StartPos].SplitTarget(Source.Lines[I]);
                Inc(StartPos);
              End
            else raise ECompileError.Create(erError,Ph(pherErrorAccount),
                         '','','',aPosition,9);
    except

      raise ECompileError.Create(erError,Ph(pherErrorAccount),'','','',aPosition,9);
    End;
  end;

  Function AHubSource(aDim : integer; aHub : THub) : TContactPreModeling; Forward;
  // Поиск связей в шине
  Function aBusSource(aDim : integer; Bus : TBus; Pos : TPoint; Name : string) : TContactPreModeling;
  Var
    Info          : TContactPreModeling;
    LName,Param,S : string;
    BusItem       : TBusItem;
    I             : integer;
    Source        : TBusSource;
    H             : THub;
    StartPos      : integer;
  Begin
    // Если точка не принадлежит шине
    if Not Assigned(Bus) then
      raise ECompileError.Create(erWarning,Ph(pherErrorNotFoundConnect),
              '','','',Pos,8);
    Result:=TContactPreModeling.Create(nil,0);
    Info:=nil;
    try
      // Разбор по именам
      While AGetLastName(Name,LName,Param) do
        Begin
          // Найдем в шине линию с именем LName
          BusItem:=Bus.ExistItem(LName);
          // Если в шине нет такой линии - ошибка 
          if Not Assigned(BusItem) then
            raise ECompileError.Create(erError,
              Format(Ph(pherErrorNotFoundBusName),[LName]),'','','',Pos,11);
          // Стартовая позиция для добавления источников 
          StartPos:=Result.Count;
          // Двигаемся по всем источникам шины
          For I:=0 to BusItem.Count-1 do
            Begin
              Source:=BusItem.Source[I];
              // Если сразу не попадаем на контакт
              if Assigned(Source.Connect) then
                Begin
                  H:=THub(Source.Hub);
                  // Задано ли имя при выходе из шины ?
                  With TConnect(Source.Connect) do
                    Begin
                      if Not Enabled then Continue;
                      Enabled:=False;
                      S:=GetName(H);
                    End;
                  if S='' then Info:=AHubSource(0,H)
                    else Info:=ABusSource(0,H.Bus,H.Position,S);
                  TConnect(Source.Connect).Enabled:=True;
                  { Если источник найден }
                  if Assigned(Info) then
                    { Перенос по параметрам }
                    AAddConnect(Result,Info,Param,StartPos,Pos);
                  Info.Free; Info:=nil;
                End
              else
                Begin
                  Info:=TContactPreModeling.Create(nil,
                    TContact(Source.Hub).Dimension);
                  try
                    Info.AddTarget(TContact(Source.Hub).PreModelingInfo);
                    AAddConnect(Result,Info,Param,StartPos,Pos);
                  finally
                    Info.Free; Info:=nil;
                  End;
                End;
            End;
        End;                     
      if aDim<>0 then
        if Result.Count<>0 then
          if Result.Count<>aDim then
            raise ECompileError.Create(erError,Ph(pherErrorAccount)+
              ' ('+IntToStr(Result.Count)+'='+IntToStr(aDim)+')',
              '','','',Pos,9);
    except
      Result.Free; Info.Free; raise;
    End;
    if Result.Count=0 then Begin Result.Free; Result:=nil; End;
  End;

  { Поиск связей без имени }
  Function aHubSource(aDim : integer; aHub : THub) : TContactPreModeling;
  Var
    I       : integer;
    C       : TConnect;
    H2      : THub;
    Info    : TContactPreModeling;
    Name    : string;
    Contact : TContact;
  Begin
    Info:=nil; Result:=nil;
    { Если узел прикреплен к контакту - скопировать ссылки в Result }
    if Not Assigned(aHub) then Exit;
    Contact:=TContact(aHub.Contact);
    if Assigned(Contact) then
      Begin
        if aDim<>0 then
          if Contact.Dimension<>aDim then
            raise ECompileError.Create(erError,Ph(pherErrorAccount)+
              ' ('+IntToStr(Contact.Dimension)+'='+IntToStr(aDim)+')',
              '','','',aHub.Position,9);
        Result:=TContactPreModeling.Create(nil,Contact.Dimension);
        Result.AddTarget(Contact.PreModelingInfo);
      End;
    try
      For I:=0 to aHub.Count-1 do
        Begin
          { Возмем соединение }
          C:=aHub.Connect[I];
          { Если оно занято - перейдем к следующему }
          if Not C.Enabled then Continue;
          { Входящее имя должно быть пустым  }
          if C.GetName(aHub)<>'' then
            if (Hub<>aHub) or (aOwner<>nil) then
              raise ECompileError.Create(erWarning,Ph(pherErrorContactIsShina),
                         '','','',aHub.Position,10);
          { Возьмем второй узел }
          H2:=C.NextHub(aHub);
          {  Проверим задано ли имя }
          Name:=C.GetName(H2);
          { Пометим его как занятое }
          C.Enabled:=False;
          { Если имя не задано продолжим поиск - продолжим поиск }
          if Name='' then Info:=AHubSource(aDim,H2)
            else Info:=ABusSource(aDim,H2.Bus,H2.Position,Name);
          { Пометим его как свободное }
          C.Enabled:=True;
          { Если источник найден }
          if Assigned(Info) then
            Begin
             { Если это первый источник }
             if Not Assigned(Result) then
               Result:=TContactPreModeling.Create(nil,Info.Count);
             Result.SplitTarget(Info);
           End;
          Info.Free; Info:=nil;
        End;
    except
      Result.Free; Info.Free; raise;
    End;
  End;

Var
  Info : TContactPreModeling;
Begin
  Info:=nil;
  // Сбор источников данных
  Case Oper of
    0 :
      Begin
        if Assigned(Hub) then Info:=aHubSource(Dimension,Hub)
          else
            if Assigned(aOwner) then
              With TContact(aOwner) do
                if Length(BusName)>0 then
                  Info:=aBusSource(Dimension,InvBus,Position,BusName);
      End;
    1 : Info:=aBusSource(Dimension,InvBus,Hub.Position,aBusName);
    2 : Info:=aHubSource(Dimension,Hub);
  End;
  if Assigned(Info) then
    if Assigned(PreModelingInfo) then PreModelingInfo.Split(Info)
      else Begin PremodelingInfo:=Info; Info:=nil; End;
  Info.Free;
End;
{$ENDIF}

Function    TNet.CopyTo : TNet;
Var
  I,J,N1,N2 : integer;
  H,HH : THub;
  C    : TConnect;
Begin
  Result:=TNet.Create;
  Result.Zoom:=Zoom;
  Result.Step:=Step;
  Result.Step2:=Step2;
  try
    EnabledAll;
    Result.FHub:=TBaseList.Create;
    For I:=0 to Count-1 do
      Begin
        H:=Hub[I]; H.Number:=I;
        H:=THub.Create(H.Position);
        H.Number:=I;
        Result.FHub.Add(H);
      End;
    For I:=0 to Count-1 do
      Begin
        H:=Hub[I];
        if Not H.Enabled then Continue;
        For J:=0 to H.Count-1 do
          Begin
            C:=H.Connect[J];
            HH:=C.NextHub(H);
            if Not HH.Enabled then Continue;
            N1:=H.Number; N2:=HH.Number;
            if (H.Position.X>HH.Position.X) or
              (H.Position.Y>HH.Position.Y) then SwapInt(N1,N2);
            Result.Hub[N1].AddConnect(Result.Hub[N2],
              C.LType,C.LName,C.RName);
          End;
        H.Enabled:=False;
      End;
  except
    Result.Free; raise;
  End;
End;

Procedure   TNet.CopyToString(S : TINIStrings);
Var
  I,J : integer;
  H   : THub;
  C   : TConnect;
  Pos,Cnt : integer;
  R       : TRect;
Begin
  EnabledAll;
  Cnt:=0; R:=BlockRect; RectToGrid(R,Step);
  S.Add('0'); Pos:=S.Count-1;
  For I:=0 to Count-1 do
    Begin
      H:=Hub[I];
      if PointInRect(Point(H.Position.X+Step2,H.Position.Y+Step2),BlockRect) then
        For J:=0 to H.Count-1 do
          Begin
            C:=TConnect(H.Connect[J]);
            if Not C.Enabled then Continue;
            C.Enabled:=False;
            S.Add(IntToStr(C.H1.Position.X-R.Left));
            S.Add(IntToStr(C.H1.Position.Y-R.Top));
            S.Add(IntToStr(C.H2.Position.X-R.Left));
            S.Add(IntToStr(C.H2.Position.Y-R.Top));
            S.Add(C.LName);
            S.Add(C.RName);
            S.Add(IntToStr(C.LType));
            Inc(Cnt);
          End;
    End;
  S[Pos]:=IntToStr(Cnt);
End;

Procedure   TNet.CopyFromString(S : TINIStrings);
Var
  I,J,Pos     : integer;
  R,B         : TRect;
  LType       : byte;
  LName,RName : string;
Begin
  J:=StrToInt(S[0]); Pos:=1;
  B:=BlockRect; RectToGrid(B,Step);
  For I:=1 to J do
    Begin
      R.Left  :=StrToInt(S[Pos]); Inc(Pos);
      R.Top   :=StrToInt(S[Pos]); Inc(Pos);
      R.Right :=StrToInt(S[Pos]); Inc(Pos);
      R.Bottom:=StrToInt(S[Pos]); Inc(Pos);
      LName   :=S[Pos];           Inc(Pos);
      RName   :=S[Pos];           Inc(Pos);
      LType   :=StrToInt(S[Pos]); Inc(Pos);
      MoveRect(R,B.Left,B.Top);
      SetLine(R,LType,LName,RName);
    End;
End;

end.
