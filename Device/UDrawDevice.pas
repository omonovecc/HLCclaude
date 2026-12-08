unit UDrawDevice;

interface

Uses
  Windows, Graphics, Classes, Math, Menus, SysUtils,
  UCorpus, UScheme, UNet, UTextParameters,
  ULayers, USystem, UExtDesigner, UConsts, UMath;

Type
  TDrawCorpus = class(TDrawFrame)
  private
    FCorpus : TCorpus;
  public
    property Corpus : TCorpus read FCorpus;
    Constructor Create(aLayer : TLayer; aCorpus : TCorpus);
    Function    OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;         override;
    Procedure   Popup;                                                               override;
    Procedure   OnDelete;                                                            override;
    Function    CanDeleting(aItem : TDrawBase) : boolean;                            override;
    Function    OnMouseDown : boolean;                                               override;
  End;

  TDrawCorpusContact = class(TDrawBase)
  private
    FContact   : TContact;
    FCaption,FBusName : TDrawString;
    FHotdot           : TPoint;
  public
    property Hotdot : TPoint read FHotdot;
    Constructor Create(aLayer : TLayer; aContact : TContact);
    Procedure   AfterInsert;                                                         override;
    Procedure   Draw;                                                                override;
    Function    OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;         override;
    Procedure   Popup;                                                               override;
    Procedure   OnTextChanged(Sender : TObject);
    Procedure   OnDelete;                                                            override;
    Procedure   CalcBounds;                                                          virtual;

    Procedure   OnFindDragAccept(P : TObject);                                       override;

    Function    GetDeltaName(const S : string) : TPoint;                             virtual;
    Function    GetDeltaBusName(const S : string) : TPoint;                          virtual;

    Procedure   AddLink(aPos : TPoint; aItem : TDrawBase);                           override;
    Procedure   DelLink(Sender : pointer);                                           override;
    Function    CanDeleting(aItem : TDrawBase) : boolean;                            override;
  End;

  TDrawSchemeContact = class(TDrawCorpusContact)
  private
    Pts : array[0..4] of TPoint;
  public
    Constructor Create(aLayer : TLayer; aContact : TContact);
    Procedure   Draw;                                                                override;
    Function    OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;         override;
    Procedure   CalcBounds;                                                          override;

    Function    GetDeltaName(const S : string) : TPoint;                             override;
    Function    GetDeltaBusName(const S : string) : TPoint;                          override;
    Procedure   OnDelete;                                                            override;
  End;

  TDrawScheme = class(TDrawBase)
  private
    FScheme  : TScheme;
    FCreated : boolean;
  public
    Constructor Create(aLayer : TLayer; aScheme : TScheme);
    Procedure   AfterInsert;                                                         override;
    Function    CanDeleting(aItem : TDrawBase) : boolean;                            override;
  End;

  TDrawString2 = class(TDrawString)
    Procedure   Popup;                                                               override;
  end;


implementation

Uses
  UDeviceEditor, UCorpusParameters, UContactParameters, WindowsPlus;

Procedure SelectMenuItem(MI : TMenuItem; aTag : integer);
Var
  I : integer;
  M : TMenuItem;
Begin
  M:=nil;
  For I:=MI.Count-1 downto 0 do
    Begin
      M:=MI.Items[I];
      if M.Tag=aTag then Break
        else
      if M.Tag=-1 then Break;
      M:=nil;
    End;
  if M<>nil then M.Checked:=True;
End;

//////////////////// TDrawCorpus ////////////////////
Constructor TDrawCorpus.Create(aLayer : TLayer; aCorpus : TCorpus);
var R : TRect;
Begin
  R:=PosOldToNew(aCorpus.Bounds);
  MoveRect(R,0,-cGrid);
  Inherited CreateFillFrame(aLayer,$5AD7D7{clGray},R,{ $02D7D75A}clSilver,clWhite,clGray);
  FCorpus:=aCorpus;
End;

Function    TDrawCorpus.OnMouseDown : boolean;
begin
  Result:=FLayer.Shift=[ssLeft,ssDouble];
  if Result then
    OpenDeviceEditor(FCorpus.ProjectName,'',ChangeFileExt(FCorpus.FileName,SchemeExt),FCorpus.Name,0).Show
  else
    Result:=inherited OnMouseDown;
end;

Function    TDrawCorpus.OnMoving;
Begin
  Result:=True;
End;

Procedure   TDrawCorpus.Popup;
Begin
  {$IFDEF NewEditor}
  TCorpusParametersForm.Create_(FCorpus,Layer.ScreenPos).Release;
  {$ENDIF}
  Layer.Update;
End;

Procedure   TDrawCorpus.OnDelete;
begin
  TScheme(Corpus.Owner).Delete(Corpus);
  Inherited OnDelete;
end;

Function    TDrawCorpus.CanDeleting(aItem : TDrawBase) : boolean;
begin
  Result:=True;
end;

//////////////////// TDrawCorpusContact ////////////////////
Constructor TDrawCorpusContact.Create;
Begin
  Inherited Create(aLayer,clGray,Rect(0,0,0,0));
  Visible:=True;
  DrawMoveOwner:=False;
  Level:=dlPoint-1;
  CanResize:=False;

  FContact:=aContact;
  FContact.ADraw:=Self;

//  if FContact.Y=0 then FContact.Y:=1 else
End;

Function    TDrawCorpusContact.GetDeltaName(const S : string) : TPoint;
begin
  Result:=GetTextSize(S,cFontSize);
  Case FContact.Side of
    drLeft  : begin Result.X:=Trunc(cGrid*1.8); Result.Y:=Trunc((cGrid-Result.Y) div 2); end;
    drRight : begin Result.X:=Trunc(-Result.X+3); Result.Y:=Trunc((cGrid-Result.Y) div 2); end;
    drUp    : begin Result.X:=0; Result.Y:=Trunc(cGrid*1.5); end;
    drDown  : begin Result.X:=0; Result.Y:=-cFontSize+(cGrid div 2); end;
  end;
end;

Function    TDrawCorpusContact.GetDeltaBusName(const S : string) : TPoint;
begin
  Result:=GetTextSize(S,cFontSize);
  Case FContact.Side of
    drLeft  : begin Result.X:=-Trunc(Result.X+cGrid*0.5); Result.Y:=Trunc((cGrid-Result.Y) div 2); end;
    drRight : begin Result.X:=Trunc(cGrid*2.5); Result.Y:=Trunc((cGrid-Result.Y) div 2); end;
    drUp    : begin Result.X:=0; Result.Y:=-cFontSize-cGrid; end;
    drDown  : begin Result.X:=0; Result.Y:=cFontSize+cGrid; end;
  end;
end;

Procedure   TDrawCorpusContact.AfterInsert;
Begin
  FCaption:=TDrawString.Create(FLayer,clBlack,Rect(0,0,50,20));
  AddItem(FCaption);
  FCaption.OwnerRelation:=True;
  FCaption.Delta:=GetDeltaName(FContact.Caption);
  FCaption.Gridable:=False;
  FCaption.OnChanged:=OnTextChanged;
  FCaption.Text:=FContact.Caption;
  FCaption.DrawMoveOwner:=True;

//  FContact.BusName:='Bus1';
  FBusName:=TDrawString.Create(FLayer,clGreen,Rect(0,0,50,20));
  AddItem(FBusName);
  FBusName.OwnerRelation:=True;
  FBusName.Delta:=GetDeltaBusName(FContact.BusName);
  FBusName.Gridable:=False;
  FBusName.OnChanged:=OnTextChanged;
  FBusName.Text:=FContact.BusName;
  FBusName.DrawMoveOwner:=True;

  CalcBounds;
End;

Procedure   TDrawCorpusContact.CalcBounds;
Var
  I,G,G2 : integer;
  R   : TRect;
Begin
  R:=Owner.Bounds;
  G:=Layer.Grid;
  G2:=G div 2;
  I:=G*FContact.Y-G2;
  Case FContact.Side of
    drLeft :
      Begin
        R.Top:=R.Top+I;
        R.Bottom:=R.Top+G;
        R.Right:=R.Left+G;
        R.Left:=R.Left-G;
        FHotdot.X:=R.Left; FHotdot.Y:=R.Top+G2;
      End;
    drRight :
      Begin
        R.Top:=R.Top+I;
        R.Bottom:=R.Top+G;
        R.Left:=R.Right-G;
        R.Right:=R.Right+G;
        FHotdot.X:=R.Right; FHotdot.Y:=R.Top+G2;
      End;
    drUp :
      Begin
        R.Left:=R.Left+I;
        R.Right:=R.Left+G;
        R.Bottom:=R.Top+G;
        R.Top:=R.Top-G;
        FHotdot.X:=R.Left+G2; FHotdot.Y:=R.Top;
      End;
    drDown :
      Begin
        R.Left:=R.Left+I;
        R.Right:=R.Left+G;
        R.Top:=R.Bottom-G;
        R.Bottom:=R.Bottom+G;
        FHotdot.X:=R.Left+G2; FHotdot.Y:=R.Bottom;
      End;
  End;
  if Assigned(FLink) then
    if Not EqualPoint(TDrawPoint(FLink).Position,FHotdot) then
      begin
        FLock:=True;
        TDrawPoint(FLink).Position:=FHotdot;
        FLock:=False;
      end;
  Bounds:=R;
End;

Procedure   TDrawCorpusContact.Draw;
Var
  G,G2,G4 : integer;
  FFit    : boolean;
  C       : TCanvas;
  HD      : TPoint;
Begin
  C:=Layer.Canvas;
  CalcBounds;
  CheckBounds;
  Layer.Pen.Color:=clBlack;
  FFit:=FContact.Dimension<>1;
  if FFit then Layer.Pen.Width:=2;
  Layer.Brush.Color:=clGray;
  G:=Round(Layer.SGrid);
  G2:=G div 2;
  G4:=G div 4;
  HD:=FHotdot; Layer.OriginToScale(HD);
  Case FContact.Side of
    drLeft :
      Begin
        C.MoveTo(SBounds.Left,HD.Y);
        if FContact.CType in [ctDOT,ctDOTCLK,ctDOTBUS] then
          Begin
            C.LineTo (SBounds.Left+G2,HD.Y);
            if FFit then Layer.Pen.Width:=1;
            C.Ellipse(SBounds.Left+G2,SBounds.Top+G4,
                      SBounds.Left+G ,SBounds.Bottom-G4);
          End
        else
          C.LineTo(SBounds.Left+G,HD.Y);
        if FContact.CType in [ctClk,ctDOTClk] then
          Begin
            C.MoveTo(SBounds.Right-G ,SBounds.Top   +G4);
            C.LineTo(SBounds.Right-G2,SBounds.Top   +G2);
            C.LineTo(SBounds.Right-G ,SBounds.Bottom-G4);
          End;
      End;
    drRight :
      Begin
        C.MoveTo(SBounds.Right,HD.Y);
        if FContact.CType in [ctDOT,ctDOTCLK,ctDOTBUS] then
          Begin
            C.LineTo (SBounds.Right-G2,HD.Y);
            if FFit then Layer.Pen.Width:=1;
            C.Ellipse(SBounds.Right-G ,SBounds.Top   +G4,
                      SBounds.Right-G2,SBounds.Bottom-G4);
          End
        else
          C.LineTo  (SBounds.Right-G,HD.Y);
        if FContact.CType in [ctClk,ctDOTClk] then
          Begin
            C.MoveTo(SBounds.Left+G ,SBounds.Top   +G4);
            C.LineTo(SBounds.Left+G2,SBounds.Top   +G2);
            C.LineTo(SBounds.Left+G ,SBounds.Bottom-G4);
          End;
      End;
    drUp :
      Begin
        C.MoveTo(HD.X,SBounds.Top);
        if FContact.CType in [ctDOT,ctDOTCLK,ctDOTBUS] then
          Begin
            C.LineTo (HD.X,SBounds.Top+G2);
            if FFit then Layer.Pen.Width:=1;
            C.Ellipse(SBounds.Left +G4,SBounds.Top+G2,
                      SBounds.Right-G4,SBounds.Top+G);
          End
        else
          C.LineTo  (HD.X,SBounds.Top+G);
        if FContact.CType in [ctClk,ctDOTClk] then
          Begin
            C.MoveTo(SBounds.Left +G4,SBounds.Bottom-G );
            C.LineTo(SBounds.Left +G2,SBounds.Bottom-G2);
            C.LineTo(SBounds.Right-G4,SBounds.Bottom-G );
          End;
      End;
   drDown :
      Begin
        C.MoveTo(HD.X,SBounds.Bottom);
        if FContact.CType in [ctDOT,ctDOTCLK,ctDOTBUS] then
          Begin
            C.LineTo (HD.X,SBounds.Bottom-G2);
            if FFit then Layer.Pen.Width:=1;
            C.Ellipse(SBounds.Left +G4,SBounds.Bottom-G2,
                      SBounds.Right-G4,SBounds.Bottom-G);
          End
        else
          C.LineTo  (HD.X,SBounds.Bottom-G);
        if FContact.CType in [ctClk,ctDOTClk] then
          Begin
            C.MoveTo(SBounds.Left +G4,SBounds.Top+G );
            C.LineTo(SBounds.Left +G2,SBounds.Top+G2);
            C.LineTo(SBounds.Right-G4,SBounds.Top+G );
          End;
      End;
  End;
  if FFit then Layer.Pen.Width:=1;
  if Selected then DrawSelectedFrame;
  DrawItems;
End;

Function    TDrawCorpusContact.OnMoving;
Var
  R : TRect;
  P,PL,PR,PT,PB : TPoint;
Begin
  R:=Owner.Bounds;
  P:=TDrawDrag(Sender).MPos;

  if P.X<R.Left then FContact.Side:=drLeft
    else
  if P.X>R.Right then FContact.Side:=drRight
    else
  if P.Y<R.Top then FContact.Side:=drUp
    else
  if P.Y>R.Bottom then FContact.Side:=drDown
    else
  Begin
    PL.X:=R.Left; PL.Y:=(R.Top+R.Bottom) div 2;
    PR.X:=R.Right; PR.Y:=PL.Y;
    PT.X:=(R.Left+R.Right) div 2; PT.Y:=R.Top;
    PB.X:=PT.X; PB.Y:=R.Bottom;

    PL.X:=aDistance(PL,P);
    PR.X:=aDistance(PR,P);
    PT.X:=aDistance(PT,P);
    PB.X:=aDistance(PB,P);
    if PT.X<PB.X then FContact.Side:=drUp
      else Begin FContact.Side:=drDown; PT.X:=PB.X; End;
    if PR.X<PT.X then
      Begin FContact.Side:=drRight; PT.X:=PR.X; End;
    if PL.X<PT.X then FContact.Side:=drLeft;
  End;

  if FContact.Side in [drLeft,drRight] then
    Begin
      FContact.Y:=(Min(P.Y,R.Bottom)-R.Top) div Layer.Grid;
      if FContact.Y<0 then FContact.Y:=0;
    End
  else
    Begin
      FContact.Y:=(Min(P.X,R.Right)-R.Left) div Layer.Grid;
      if FContact.Y<0 then FContact.Y:=0;
    End;

  CalcBounds;
  NewBounds:=Bounds;
  CheckBounds;

  if Assigned(FLink) then
    begin
      FLock:=True;
      TDrawPoint(FLink).Position:=FHotdot;
      FLock:=False;
    end;
  Result:=True;
End;

Procedure   TDrawCorpusContact.Popup;
Begin
  {$IFDEF NewEditor}
  EditContactParameters(FContact,Layer.ScreenPos);
  {$ENDIF}
  FCaption.Text:=FContact.Caption;
  FBusName.Text:=FContact.BusName;
  Layer.Update;
End;

Procedure   TDrawCorpusContact.OnTextChanged(Sender : TObject);
begin
  if Sender=FCaption then FContact.Caption:=FCaption.Text
    else
  if Sender=FBusName then FContact.BusName:=FBusName.Text;
end;

Procedure   TDrawCorpusContact.AddLink(aPos : TPoint; aItem : TDrawBase);
begin
  if FLock then Exit;
  if Not (aItem is TDrawPoint) then Exit;
  FLink:=aItem;
  TDrawPoint(FLink).ShowLinked:=False;
  TDrawPoint(aItem).OnLinking(Self);
  CalcBounds;
  FBusName.Visible:=Assigned(FLink);
end;

Procedure   TDrawCorpusContact.DelLink(Sender : pointer);
begin
  if FLock then Exit;
  if Not Assigned(FLink) then Exit;
  TDrawPoint(FLink).ShowLinked:=True;
  FLink.OnUnlinking(Self);
  FLink:=nil;
  if Sender=FBusName then FBusName.Visible:=True;
end;

Procedure   TDrawCorpusContact.OnFindDragAccept(P : TObject);
Var
  Pos : TPoint;
  T   : TDrawDragType;
begin
  Inherited OnFindDragAccept(P);
  if P is TDrawPoint then
    if GetSelectedInfo(FLayer.MPos,Pos,T) then Layer.FindResult:=Self;
end;

Procedure   TDrawCorpusContact.OnDelete;
begin
  if Assigned(FContact) then
    FContact.Owner.DeleteContact(FContact);
  DelLink(Self);
  Inherited OnDelete;
end;

Function    TDrawCorpusContact.CanDeleting(aItem : TDrawBase) : boolean;
begin
  if aItem=FCaption then
    begin
      FContact.Caption:='';
      FCaption:=nil;
    end else
  if aItem=FBusName then
    begin
      FContact.BusName:='';
      FBusName:=nil;
    end;
  Result:=True;
end;

//////////////////// TDrawSchemeContact ////////////////////
Constructor TDrawSchemeContact.Create(aLayer : TLayer; aContact : TContact);
Var
  I : integer;
  R : TRect;
begin
  Inherited Create(aLayer,aContact);
  if aContact.Version<4 then
    begin
      R:=PosOldToNew(TIOContact(FContact).Bounds);
      I:=aLayer.Grid;
      Case FContact.Side of
        drLeft  : begin R.Left :=R.Right -I*3; R.Bottom:=R.Top+I*2; end;
        drRight : begin Dec(R.Left,I*2); R.Right:=R.Left  +I*3; R.Bottom:=R.Top+I*2; end;
        drUp    : begin R.Right:=R.Left  +I*2; R.Top   :=R.Bottom-I*3; end;
        drDown  : begin R.Right:=R.Left  +I*2; R.Bottom:=R.Top+I*3; end;
      End;
      MoveRect(R,I,-I);
    end
  else R:=TIOContact(FContact).Bounds;
  FBounds:=R;
end;

Procedure   TDrawSchemeContact.Draw;
Var
  C    : TCanvas;
  G,G2 : integer;
  FFit    : boolean;
  HD      : TPoint;
begin
  C:=Layer.Canvas;
  CalcBounds;
  CheckBounds;
  C.Pen.Color:=clBlack;
  C.Brush.Color:=clBlack;
  G:=Trunc(Layer.SGrid);
  G2:=Trunc(Layer.SGrid*0.7);
  FFit:=FContact.Dimension<>1;
  if FFit then Layer.Pen.Width:=2; //Max(1,Trunc(Layer.Grid/10))+1;
  HD:=FHotdot; Layer.OriginToScale(HD);
  Case FContact.Side of
    drLeft :
      begin
        //         1      2
        //          ------\
        //          |      >3
        //          ------/
        //         0      4
        Pts[1].X:=SBounds.Left +G2; Pts[1].Y:=SBounds.Top+G2;
        Pts[4].X:=SBounds.Right-G;  Pts[4].Y:=SBounds.Bottom-G2;
        Pts[0].X:=Pts[1].X;    Pts[0].Y:=Pts[4].Y;
        Pts[2].X:=Pts[4].X;    Pts[2].Y:=Pts[1].Y;
        G2:=Trunc(Layer.Grid*0.5);
        Pts[3].X:=Pts[2].X+G2; Pts[3].Y:=HD.Y;
        Layer.Canvas.MoveTo(Pts[3].X,Pts[3].Y);
        Layer.Canvas.LineTo(SBounds.Right,Pts[3].Y);
      end;
    drRight :
      begin
        //        1     2
        //        /------
        //      0<      |
        //        \------
        //        4     3
        Pts[1].X:=SBounds.Left +G;  Pts[1].Y:=SBounds.Top+G2;
        Pts[3].X:=SBounds.Right-G2; Pts[3].Y:=SBounds.Bottom-G2;
        Pts[2].X:=Pts[3].X;    Pts[2].Y:=Pts[1].Y;
        Pts[4].X:=Pts[1].X;    Pts[4].Y:=Pts[3].Y;
        Pts[0].X:=Pts[1].X-Trunc(Layer.Grid*0.5); Pts[0].Y:=HD.Y;
        Layer.Canvas.MoveTo(Pts[0].X,Pts[0].Y);
        Layer.Canvas.LineTo(SBounds.Left,Pts[0].Y);
      end;
    drUp :
      begin
        //            /\1
        //          0/  \2
        //           |  |
        //          4----3
        Pts[0].X:=SBounds.Left +G2; Pts[0].Y:=SBounds.Top+G;
        Pts[3].X:=SBounds.Right-G2; Pts[3].Y:=SBounds.Bottom-G2;
        Pts[2].X:=Pts[3].X; Pts[2].Y:=Pts[0].Y;
        Pts[4].X:=Pts[0].X; Pts[4].Y:=Pts[3].Y;
        Pts[1].X:=HD.X; Pts[1].Y:=SBounds.Top+Trunc(Layer.Grid*0.5);
        Layer.Canvas.MoveTo(Pts[1].X,Pts[1].Y);
        Layer.Canvas.LineTo(Pts[1].X,SBounds.Top);
      end;
    drDown :
      begin
        //          1----2
        //           |  |
        //          0\  /3
        //            \/4
        Pts[1].X:=SBounds.Left +G2; Pts[1].Y:=SBounds.Top+G2;
        Pts[3].X:=SBounds.Right-G2; Pts[3].Y:=SBounds.Bottom-G;
        Pts[2].X:=Pts[3].X; Pts[2].Y:=Pts[1].Y;
        Pts[0].X:=Pts[1].X; Pts[0].Y:=Pts[3].Y;
        Pts[4].X:=SBounds.Left+G; Pts[4].Y:=SBounds.Bottom-Trunc(Layer.Grid*0.5);
        Layer.Canvas.MoveTo(Pts[4].X,Pts[4].Y);
        Layer.Canvas.LineTo(Pts[4].X,SBounds.Bottom);
      end;
  end;
  if FFit then Layer.Pen.Width:=1;
  C.Polygon(Pts);
  if Selected then DrawSelectedFrame;
  DrawItems;
end;

Function    TDrawSchemeContact.OnMoving(Sender : TObject; Var NewBounds : TRect) : boolean;
begin
  if Assigned(FLink) then
    begin
      FLock:=True;
      TDrawPoint(FLink).Position:=FHotdot;
      FLock:=False;
    end;
  Result:=True;
end;

Procedure   TDrawSchemeContact.CalcBounds;
begin
  Case FContact.Side of
    drRight : begin FHotdot.X:=FBounds.Left; FHotdot.Y:=FBounds.Top+Layer.Grid; end;
    drLeft  : begin FHotdot.X:=FBounds.Right; FHotdot.Y:=FBounds.Top+Layer.Grid; end;
    drUp    : begin FHotdot.X:=FBounds.Left+Layer.Grid; FHotdot.Y:=FBounds.Top; end;
    drDown  : begin FHotdot.X:=FBounds.Left+Layer.Grid; FHotdot.Y:=FBounds.Bottom; end;
  end;
  if Assigned(FLink) then
    begin
      FLock:=True;
      if Not EqualPoint(TDrawPoint(FLink).Position,FHotdot) then TDrawPoint(FLink).Position:=FHotdot;
      FLock:=False;
    end;
end;

Function    TDrawSchemeContact.GetDeltaName(const S : string) : TPoint;
begin
  Result:=GetTextSize(S,cFontSize);
  Case FContact.Side of
    drRight : begin Result.X:=cGrid div 2; Result.Y:=Trunc(-Result.Y+cGrid*0.7); end;
    drLeft  : begin Result.X:=cGrid div 2; Result.Y:=Trunc(-Result.Y+cGrid*0.7); end;
    drUp    : begin Result.X:=cGrid*2; Result.Y:=cGrid; end;
    drDown  : begin Result.X:=cGrid*2; Result.Y:=cGrid; end;
  end;
end;

Function    TDrawSchemeContact.GetDeltaBusName(const S : string) : TPoint;
begin
  Result:=GetTextSize(S,cFontSize);
  Case FContact.Side of
    drRight : begin Result.X:=-Result.X-2; Result.Y:=-Trunc(Result.Y div 2)+cGrid; end;
    drLeft  : begin Result.X:=cGrid*3+2; Result.Y:=-Trunc(Result.Y div 2)+cGrid; end;
    drUp    : begin Result.X:=cGrid; Result.Y:=-cFontSize; end;
    drDown  : begin Result.X:=cGrid; Result.Y:=cGrid*3; end;
  end;
end;

Procedure   TDrawSchemeContact.OnDelete;
begin
  TScheme(TIOContact(FContact).Scheme).DeleteContact(FContact);
  FContact:=nil;
  Inherited OnDelete;
end;

//////////////////// TDrawCorpusLine ////////////////////


//////////////////// TDrawScheme ////////////////////
Constructor TDrawScheme.Create(aLayer : TLayer; aScheme : TScheme);
Begin
  Inherited Create(aLayer,clWhite,Rect(0,0,0,0));
  FScheme:=aScheme;
End;

Procedure   TDrawScheme.AfterInsert;
begin
  if FCreated then Exit;
  FCreated:=True;
  FScheme.CreatePicture(Layer);

{
  P:=TDrawPolyLine.Create(aLayer,clBlue,False,1);
  AddItem(P);
  P.AddPoint(-1,Point(10,100));
  P.AddPoint(-1,Point(100,100));
  P.AddPoint(-1,Point(100,10));
  P.AddPoint(-1,Point(150,10));
  P.AddPoint(-1,Point(150,100));
  P.FPoint.Name:='AH';
  P.LPoint.Name:='AL';

  P:=TDrawPolyLine.Create(aLayer,clBlue,False,1);
  AddItem(P);
  P.AddPoint(-1,Point(10,130));
  P.AddPoint(-1,Point(100,130));
  P.FPoint.Name:='BH';
  P.LPoint.Name:='BL';
}
end;

Function    TDrawScheme.CanDeleting(aItem : TDrawBase) : boolean;
begin
  Result:=True;
end;

Procedure   TDrawString2.Popup;
Begin
  {$IFDEF NewEditor}
  EditTextParameters(Layer.ScreenPos,Self);
  SetText(FText);
  {$ENDIF}
  Layer.Update;
End;

end.
