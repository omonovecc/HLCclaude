unit UModelValuesForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ExtCtrls, Menus, USystem, Grids, checklst,
  CheckMoveListBoxes, USections,
  SystemPlus, UEnumerateType, CorpusModel, MemoryWizard;

type
  TDrawModelValue = class;
  TFormModelValues = class;

  TModelValueGrid = class(TStringGrid)
  private
    FFormOwner : TFormModelValues;
  protected
    procedure DrawCell(ACol, ARow: Longint; ARect: TRect;
      AState: TGridDrawState); override;
  public
    Constructor Create_(aFormOwner : TFormModelValues; AOwner: TComponent);
    procedure DeleteRow(ARow: Longint); override; 
    Procedure SaveDesktop(DSK : TSectionStrings; Pr : string);
    Procedure LoadDesktop(DSK : TSectionStrings; Pr : string);
  End;

  TFormModelValues = class(TForm)
    PopupMenu: TPopupMenu;
    MBuildFrame: TMenuItem;
    MFrameDelete: TMenuItem;
    MNotation: TMenuItem;
    MSetAsPC: TMenuItem;
    MMake: TMenuItem;
    MMakeLeft: TMenuItem;
    MMakeRight: TMenuItem;
    MMakeUp: TMenuItem;
    MMakeDown: TMenuItem;
    MAdd: TMenuItem;
    MDelete: TMenuItem;
    MSelectAll: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    MFixedType: TMenuItem;
    MSetAsSP: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure MMakeListBoxClick(Sender: TObject);
    Procedure ViewerMouseUp(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure MFrameDeleteClick(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure MNotationClick(Sender: TObject);
    procedure MSelectAllClick(Sender: TObject);
    procedure MSetAsPCClick(Sender: TObject);
    procedure MDeleteClick(Sender: TObject);
    procedure MFixedTypeClick(Sender: TObject);
    procedure MSetAsSPClick(Sender: TObject);
  protected
  private
    { Private declarations }
    FSelectGrid : TModelValueGrid;
    FSelectValue : TDrawModelValue;
    FCorpus   : TCorpusModel;
    Procedure SetCorpus(C : TCorpusModel);
    Procedure AddViewer(Sender : TModelValueGrid; A : TAlign);
    Procedure DelViewer(Sender : TModelValueGrid);
    Function  HandleEvent(var Message: TMessage) : boolean;
    Function  FindParentPanel(C : TControl; Var P1,P2 : TPanel) : TModelValueGrid;
    Function  GetCorpusModel : TCorpusModel;
    Procedure OnAddClick(Sender : TObject);
    Procedure RefreshGrid(G : TModelValueGrid);
  public
    { Public declarations }
    property Corpus : TCorpusModel read FCorpus write SetCorpus;
    property CorpusModel : TCorpusModel read GetCorpusModel;
    Procedure LoadPhrase;
    Procedure SaveDesktop(DSK : TSectionStrings; Index : integer);
    Procedure LoadDesktop(DSK : TSectionStrings; Index : integer);
    Procedure Refresh;
  end;

  TDrawModelValue = class(TBase)
  private
    FValue : TModelValue;
    FOwner : TFormModelValues;
    FEnumName : string;
    FEnumType : TEnumType;
    Function GetValue : string;
    Procedure SetEnumName(S : string);
  public
    System : integer;
    EnumEnabled : boolean;
    property EnumName : string read FEnumName write SetEnumName;
    property EnumType : TEnumType read FEnumType;
    property Value : string read GetValue;
    Constructor Create(aValue : TModelValue; aOwner : TFormModelValues);
  End;

var
  FormModelValues: TFormModelValues;

Function OpenModelValuesForm(Corpus : TCorpusModel) : TFormModelValues;

implementation

{$R *.DFM}
Uses
  UMain, UCMConsts, Phrase, ULanguage, Broadcasting,
  Constants, ModelingSession, UOutputParameters, WinterSupport,
  EnvOptionsForm;

Function OpenModelValuesForm(Corpus : TCorpusModel) : TFormModelValues;
Begin
  Result:=nil;
  if Not Assigned(Corpus) then Exit;
  Result:=TFormModelValues.Create(Application);
  try
    Result.Corpus:=Corpus;
    Result.AddViewer(nil,alClient);
  except
    Result.Free; raise;
  End;
End;

//////////////////// TModelValueGrid //////////////
Constructor TModelValueGrid.Create_(aFormOwner : TFormModelValues; AOwner: TComponent);
Begin
  Create(aOwner);
  FFormOwner:=aFormOwner;
  Color:=FixedColor;
End;

procedure TModelValueGrid.DeleteRow(ARow: Longint);
Begin
  Objects[1,aRow].Free;
  Inherited DeleteRow(aRow);
End;

procedure   TModelValueGrid.DrawCell(ACol, ARow: Longint; ARect: TRect;
  AState: TGridDrawState);
  procedure DrawCellText;
  var
    S: string;
    FFill,FFrame : boolean;
  begin
    S := Cells[ACol, ARow];
    FFrame:=(gdFocused in aState) and Focused;
    FFill:=(gdSelected in aState) and (Selection.Bottom-Selection.Top>0);
    if FFill then Canvas.Brush.Color:=clBlue
      else Canvas.Brush.Color:=FixedColor;
//     gdSelected  gdFocused, gdFixed
    ExtTextOut(Canvas.Handle, ARect.Left + 2, ARect.Top + 2, ETO_CLIPPED or
      ETO_OPAQUE, @ARect, PChar(S), Length(S), nil);
    if FFrame then
      Begin
        Canvas.Pen.Color:=clBlue;
        Canvas.Pen.Mode:=pmMask;
        Canvas.DrawFocusRect(aRect);
        Canvas.Pen.Color:=FixedColor;
      End;
  end;
begin
  DrawCellText;
end;

Procedure   TModelValueGrid.SaveDesktop(DSK : TSectionStrings; Pr : string);
Var
  I : integer;
  P : TDrawModelValue;
  ResS : string;
  Procedure aAddInteger(I : integer);
  Begin
    ResS:=ResS+IntToHex(I,4);
  End;
  Procedure aAddString(S : string);
  Begin
    aAddInteger(Length(S));
    ResS:=ResS+S;
  End;
Begin
  // if empty then exit
  if RowCount=0 then Exit;
  if Not Assigned(Objects[1,0]) then Exit;
  // Save items info
  Pr:=Pr+'Itms';
  DSK.WriteInteger(Pr+'Count',RowCount);
  ResS:='';
  For I:=0 to RowCount-1 do
    Begin
      P:=Pointer(Objects[1,I]);
      if Not Assigned(P) then Continue;
      aAddString (P.FValue.Name );
      aAddInteger(P.FValue.Addr );
      aAddInteger(P.FValue.Size );
      aAddInteger(P.FValue.Index);
      aAddString (P.EnumName    );
      aAddInteger(P.System      );
      aAddInteger(Integer(P.EnumEnabled));
{      S:=Pr+IntToStr(I);
      DSK.WriteString (S+'Name'       ,P.FValue.Name );
      DSK.WriteInteger(S+'Addr'       ,P.FValue.Addr );
      DSK.WriteInteger(S+'Size'       ,P.FValue.Size );
      DSK.WriteInteger(S+'Index'      ,P.FValue.Index);
      DSK.WriteString (S+'EnumName'   ,P.EnumName    );
      DSK.WriteInteger(S+'System'     ,P.System      );
      DSK.WriteBoolean(S+'EnumEnabled',P.EnumEnabled );}
    End;
  DSK.WriteString(Pr+'Itms',ResS);
End;

Procedure   TModelValueGrid.LoadDesktop(DSK : TSectionStrings; Pr : string);
Var
  I,J : integer;
  P   : TDrawModelValue;
  PV  : TModelValue;
  S   : string;
  N_  : string;
  A_,S_,I_ : integer;
  L        : TList;

  ResPos : integer;
  ResS : string;
  Function  aGetInteger : integer;
  Begin
    Result:=HexToInt(Copy(ResS,ResPos,4));
    Inc(ResPos,4);
  End;
  Function  aGetString : string;
  Var I : integer;
  Begin
    I:=aGetInteger;
    Result:=Copy(ResS,ResPos,I);
    Inc(ResPos,I);
  End;
Begin
  // if empty then exit
  if RowCount=0 then Exit;
  // Save items info
  Pr:=Pr+'Itms';
  J:=DSK.ReadInteger(Pr+'Count',RowCount);
  L:=TNList.Create;
  try
    ResPos:=1; ResS:=DSK.ReadString(Pr+'Itms','');
    For I:=0 to J-1 do
      Begin
        S:=Pr+IntToStr(I);
        N_:=aGetString;
        A_:=aGetInteger;
        S_:=aGetInteger;
        I_:=aGetInteger;
        PV:=FFormOwner.FCorpus.FindValue(I_,N_,A_,S_);
        if Not Assigned(PV) then
          Begin
            aGetString;  aGetInteger;  aGetInteger;
            Continue;
          End;
        P:=TDrawModelValue.Create(PV,FFormOwner);
        L.Add(P);
        P.EnumName   :=aGetString;
        P.System     :=aGetInteger;
        P.EnumEnabled:=Boolean(aGetInteger);
      End;
    RowCount:=L.Count;
    For I:=0 to L.Count-1 do
      Begin
        Cells[0,I]:=TDrawModelValue(L[I]).FValue.Name;
        Objects[1,I]:=L[I];
      End;
    L.Clear;
  finally
    L.Free;
  End;
End;

///////////////////// TDrawModelValue ///////////////////////
Function    TDrawModelValue.GetValue : string;
Var S : string;
Begin
  Result:=FValue.Value;
  if Assigned(FEnumType) and EnumEnabled then
    Begin
      S:=FEnumType.Change(Result);
      if S<>'' then Begin Result:=S; Exit; End;
    End;
  try
    Case System of
      1 : Result:=BinToSignedDec(Result,FValue.Size);
      else Result:=SystemExchange(Result,2,System);
    End;
  except 
  End;
End;

Constructor TDrawModelValue.Create(aValue : TModelValue; aOwner : TFormModelValues);
Begin
  Inherited Create;
  FValue:=aValue; FOwner:=aOwner;
  System:=16; EnumName:=''; EnumEnabled:=False; 
End;

Procedure   TDrawModelValue.SetEnumName(S : string);
Begin
  FEnumName:=S;
  FEnumType:=EnumeratesTypes.GetEnumType(FEnumName);
End;

/////////////////////// TFormModelValues ////////////////////////
Function  TFormModelValues.FindParentPanel(C : TControl; Var P1,P2 : TPanel) : TModelValueGrid;
Var
  I : integer;
  CC : TControl;
  CCC : TComponent;
Begin
  P1:=nil; P2:=nil; Result:=nil;
  For I:=0 to Self.ComponentCount-1 do
    Begin
      CCC:=Self.Components[I];
      if Not (CCC is TControl) then Continue;
      CC:=Pointer(CCC);
      if CC.Parent=C then
        if CC is TPanel then
          Begin
            if Assigned(P1) then P2:=Pointer(CC) else P1:=Pointer(CC);
          End else
        if CC is TModelValueGrid then Result:=Pointer(CC);
    End;
End;

Procedure TFormModelValues.SaveDesktop(DSK : TSectionStrings; Index : integer);
  Procedure aSavePanel(P : TPanel; S : string);
  Var
    P1,P2 : TPanel;
    B     : TModelValueGrid;
    Pr    : string;
    I     : integer;
  Begin
    Pr:=S+'Panel';
    DSK.WriteBool(Pr,Assigned(P));
    if Not Assigned(P) then Exit;
    // Save self
    DSK.WriteInteger(Pr+'Top'   ,P.Top);
    DSK.WriteInteger(Pr+'Left'  ,P.Left);
    DSK.WriteInteger(Pr+'Height',P.Height);
    DSK.WriteInteger(Pr+'Width' ,P.Width);
    DSK.WriteInteger(Pr+'Align' ,Ord(P.Align));
    // Save items
    B:=FindParentPanel(P,P1,P2);
    if Assigned(B) then I:=1
      else I:=3;
    DSK.WriteInteger(Pr+'Count',I);
    if Assigned(P1) and Assigned(P2) then
      Begin
        if P2.Align=alClient then SwapPtr(Pointer(P1),Pointer(P2));
        aSavePanel(P1,Pr+'0');
        aSavePanel(P2,Pr+'1');
      End
    else
      if Assigned(B) then
        B.SaveDesktop(DSK,Pr);
  End;
Var
  P : TPanel;
Begin
  DSK.Clear;
  if Index>0 then DSK.WriteString('Type','ValuesWindow');
  DSK.WriteWindowState('State',WindowState);
  WindowState:=wsNormal;
  DSK.WriteBoolean('Visible',Visible);
  DSK.WriteInteger('Top'   ,Top   );
  DSK.WriteInteger('Left'  ,Left  );
  DSK.WriteInteger('Width' ,Width );
  DSK.WriteInteger('Height',Height);
  DSK.WriteInteger('ClientWidth' ,ClientWidth );
  DSK.WriteInteger('ClientHeight',ClientHeight);
  if Index>0 then
    DSK.WriteString ('Corpus',Corpus.GetPathAsString);

  FindParentPanel(Self,P,P);
  aSavePanel(P,'');
  if Index>0 then
    DSK.WriteSection('Window'+IntToStr(Index),nil)
  else
    DSK.WriteSection('ValuesWindow',nil);
End;

Procedure TFormModelValues.LoadDesktop(DSK : TSectionStrings; Index : integer);
  Procedure aReadPanel(P : TPanel; S : string);
  Var
    P1,P2 : TPanel;
    B     : TModelValueGrid;
    Pr    : string;
    C     : integer;
  Begin
    Pr:=S+'Panel';
    if Not DSK.ReadBool(Pr,False) then Exit;
    // Load self
    P.Top   :=DSK.ReadInteger(Pr+'Top'   ,P.Top);
    P.Left  :=DSK.ReadInteger(Pr+'Left'  ,P.Left);
    P.Height:=DSK.ReadInteger(Pr+'Height',P.Height);
    P.Width :=DSK.ReadInteger(Pr+'Width' ,P.Width);
    // Save items
    C:=DSK.ReadInteger(Pr+'Count',0);
    if C=0 then Begin Release; Abort; End;
    B:=FindParentPanel(P,P1,P2);
    if C>1 then
      Begin
        AddViewer(B,TAlign(DSK.ReadInteger(Pr+'1PanelAlign',Ord(alLeft))));
        FindParentPanel(P,P1,P2);
        if P2.Align=alClient then SwapPtr(Pointer(P1),Pointer(P2));
        aReadPanel(P1,Pr+'0');
        aReadPanel(P2,Pr+'1');
      End
    else
      B.LoadDesktop(DSK,Pr);
  End;
Var
  P : TPanel;
Begin
  if Not Assigned(Self) then Exit;
  if Index=0 then DSK.ReadSection('ValuesWindow',nil);
  Visible:=DSK.ReadBoolean('Visible',False);
  Top         :=DSK.ReadInteger('Top'   ,Top   );
  Left        :=DSK.ReadInteger('Left'  ,Left  );
  Width       :=DSK.ReadInteger('Width' ,Width );
  Height      :=DSK.ReadInteger('Height',Height);
  ClientWidth :=DSK.ReadInteger('ClientWidth' ,ClientWidth );
  ClientHeight:=DSK.ReadInteger('ClientHeight',ClientHeight);
  if Index>0 then
    WindowState :=DSK.ReadWindowState('State',WindowState);
  FindParentPanel(Self,P,P);
  aReadPanel(P,'');
  Refresh;
  ShowWindow(Self);
End;

Function  TFormModelValues.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReDraw       : Begin Refresh; Update; Repaint; End;
    cmReloadPhrase : LoadPhrase;
    cmCloseModelingWindows: Release;
    cmTimeChanging :
      Begin CorpusModel.ClearMemSrcView; Refresh; End;
    cmSaveModelingDesktop :
      Begin
        Inc(Message.Result);
        SaveDesktop(TSectionStrings(Message.WParam),Message.Result);
      End;
  End;
End;

Procedure TFormModelValues.RefreshGrid(G : TModelValueGrid);
Var
  I,W1,W2,J : integer;
  P : TDrawModelValue;
Begin
  // Update names and values
  W1:=0; W2:=0;
  For I:=0 to G.RowCount-1 do
    Begin
      P:=Pointer(G.Objects[1,I]);
      if Not Assigned(P) then G.Cells[1,I]:=''
        else
          Begin
            // Check names length
            J:=G.Canvas.TextWidth(G.Cells[0,I]);
            if J>W1 then W1:=J;
            // Update value
            G.Cells[1,I]:=P.Value;
            // Check values length
            J:=G.Canvas.TextWidth(G.Cells[1,I]);
            if J>W2 then W2:=J;
          End;
    End;
  G.ColWidths[0]:=W1+10;
  G.ColWidths[1]:=W2+10;
End;

Procedure TFormModelValues.Refresh;
Var
  I : integer;
  C : TComponent;
Begin
  For I:=0 to ComponentCount-1 do
    Begin
      C:=Components[I];
      if Not (C is TModelValueGrid) then Continue;
      RefreshGrid(Pointer(C));
    End;
End;

procedure TFormModelValues.FormCreate(Sender: TObject);
begin
  FormModelValues:=Self;
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
end;

procedure TFormModelValues.FormDestroy(Sender: TObject);
begin
  FormModelValues:=nil;
  Application.UnHookMainWindow(HandleEvent);
end;

Procedure TFormModelValues.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  MBuildFrame .Caption:=Ph(phmvFrameDesign  );
  MMake       .Caption:=Ph(phmvAddPanel     );
  MMakeLeft   .Caption:=Ph(phmvMakeLeft     );
  MMakeRight  .Caption:=Ph(phmvMakeRight    );
  MMakeUp     .Caption:=Ph(phmvMakeUp       );
  MMakeDown   .Caption:=Ph(phmvMakeDown     );
  MSelectAll  .Caption:=Ph(phmvSelectAll    );
  MDelete     .Caption:=Ph(phmvDelete       );
  MFrameDelete.Caption:=Ph(phmvDelete       );
  MNotation   .Caption:=Ph(phdfMSetNotation );
  MSetAsPC    .Caption:=Ph(phmvSetAsPC      );
  MSetAsSP    .Caption:=Ph(phmvSetAsSP      );
  MAdd        .Caption:=Ph(phmvAdd          );
  MFixedType  .Caption:=Ph(phmfMFixedType   );
End;

procedure TFormModelValues.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Corpus.Modified:=True;
  SaveDesktop(Corpus.ModelingStates,0);
  Action:=caFree;
end;

Function aListSortCompare(Item1, Item2: Pointer): Integer;
Begin
  Result:=Integer(Item1)-Integer(Item2);
End;

Procedure TFormModelValues.ViewerMouseUp(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
Var
  P,PP : TPoint;
  R : TGridRect;
  Function aCreateMenuItem(I : integer) : TMenuItem;
  Begin
    Result:=TMenuItem.Create(MAdd);
    Result.Caption:=IntToStr(I);
    Result.Tag:=I;
    Result.OnClick:=OnAddClick;
  End;
  Procedure aCheckDim;
  Var
    I,J : integer;
    L   : TList;
  Begin
    MAdd.Visible:=False;
    if Not Assigned(FSelectGrid) then Exit;
    if Not Assigned(FCorpus.Values) then Exit;
    While MAdd.Count>0 do MAdd.Delete(0);
    L:=TList.Create;
    try
      For I:=0 to FCorpus.Values.Count-1 do
        Begin
          J:=FCorpus.Values[I].Size;
          if L.IndexOf(Pointer(J))<0 then L.Add(Pointer(J));
        End;
      L.Sort(aListSortCompare);
      For I:=0 to L.Count-1 do
        MAdd.Add(aCreateMenuItem(Integer(L[I])));
    finally
      L.Free;
    End;
    MAdd.Visible:=(MAdd.Count>=0);
  End;
Begin
  // Check sender component
  if Button<>mbRight then Exit;
  P:=TControl(Sender).ClientToScreen(Point(X,Y));
  if Sender=Self then FSelectGrid:=nil
    else FSelectGrid:=Pointer(Sender);
  // Init variables
  FSelectValue:=nil;
  // Check grid
  if Assigned(FSelectGrid) then
    Begin
      // Check selection
      R:=FSelectGrid.Selection;
      // If cell no selected
      if R.Left<0 then
        Begin
          FSelectGrid.MouseToCell(P.X,P.Y,R.Left,R.Top);
          R.BottomRight:=R.TopLeft;
          FSelectGrid.Selection:=R;
        End
      else
        Begin
          R.Top:=FSelectGrid.Selection.Top;
          // If Click out of selected
          FSelectGrid.MouseToCell(X,Y,PP.X,PP.Y);
          if (PP.Y<R.Top) or (PP.Y>R.Bottom) then
            Begin
              R.Top:=PP.Y; R.Bottom:=R.Top;
              FSelectGrid.Selection:=R;
            End;
        End;
      if R.Top<0 then FSelectValue:=nil
        else FSelectValue:=Pointer(FSelectGrid.Objects[1,R.Top]);
    End
  else R.Top:=-1;
  MFrameDelete.Visible:=Assigned(FSelectGrid);
  MNotation   .Visible:=Assigned(FSelectValue);
  MDelete     .Visible:=Assigned(FSelectValue);
  MSetAsPC    .Visible:=Assigned(FSelectValue);
  MNotation   .Visible:=Assigned(FSelectValue);
  MSelectAll  .Visible:=Assigned(FSelectValue);
  N1          .Visible:=MDelete.Visible;
  aCheckDim;
  PopupMenu.Popup(P.X,P.Y);
End;

procedure TFormModelValues.MMakeListBoxClick(Sender: TObject);
Var A : TAlign;
begin
  if Sender=MMakeLeft then A:=alLeft
    else
  if Sender=MMakeRight then A:=alRight
    else
  if Sender=MMakeUp then A:=alTop
    else A:=alBottom;
  AddViewer(FSelectGrid,A);
end;

procedure TFormModelValues.MFrameDeleteClick(Sender: TObject);
begin
  if Not Assigned(FSelectGrid) then Exit;
  DelViewer(FSelectGrid);
end;

Procedure TFormModelValues.AddViewer(Sender : TModelValueGrid; A : TAlign);
Var
  P   : Pointer;
  PP  : TPanel;
  SP  : TSplitter;
  Pos : TPoint;
  Function aCreateGrid(aOwner,aParent : pointer) : TModelValueGrid;
  Begin
    Result:=TModelValueGrid.Create_(Self,aOwner);
    Result.Parent:=aParent;
    Result.Align:=alClient;
    Result.FixedCols:=1;
    Result.FixedRows:=0;
    Result.ColCount:=2;
    Result.RowCount:=0;
    Result.GridLineWidth:=1;
    Result.DefaultRowHeight:=Round(Font.Size*2.5);
    Result.DefaultDrawing:=False;
    Result.Options:=[goRangeSelect, goRowMoving, goThumbTracking];
    Result.OnMouseUp:=ViewerMouseUp;
  End;
Begin
  if Not Assigned(Sender) then
    Begin
      A:=alClient;
      P:=Self;
    End
  else
    Begin
      P:=Sender.Parent;
      Pos:=Point(Sender.Left+Sender.Width div 2,
                 Sender.Top+Sender.Height div 2);
    End;
  PP:=TPanel.Create(Self);
  PP.BevelInner:=bvNone; PP.BevelOuter:=bvNone; PP.BorderStyle:=bsNone;
  if Assigned(Sender) then
    Begin
      PP.Width :=Max(5,Sender.Width  div 2);
      PP.Height:=Max(5,Sender.Height div 2);
    End;
  PP.Parent:=P; PP.Align:=A;
  aCreateGrid(Self,PP);
  if Assigned(Sender) then
    Begin
      PP:=TPanel.Create(Self);
      PP.BevelInner:=bvNone; PP.BevelOuter:=bvNone; PP.BorderStyle:=bsNone;
      PP.Parent:=P;
      if Assigned(Sender) then
        Begin
          PP.Width :=Max(5,Sender.Width  div 2);
          PP.Height:=Max(5,Sender.Height div 2);
        End;
      PP.Align:=alClient;
      SP:=TSplitter.Create(Self);
      SP.Left:=Pos.X; SP.Top:=Pos.Y;
      SP.Parent:=P; SP.Align:=A;
      SP.Height:=2; SP.Width:=2;
      if A in [alLeft,alRight] then
        SP.Cursor:=crHSplit else SP.Cursor:=crVSplit;
      Sender.Parent:=PP;
    End;
End;

Procedure TFormModelValues.DelViewer(Sender : TModelValueGrid);
Var
  P,P1,P2 : TWinControl;
Begin
  P:=Sender.Parent;
  if P.Parent<>Self then
    Begin
      P:=P.Parent;
      Sender.Parent.Free;
      P1:=TWinControl(P.Controls[0]);
      P2:=TWinControl(P.Controls[1]);
      if TObject(P1) is TSplitter then SwapPtr(Pointer(P1),Pointer(P2));
      P2.Free;
      While P1.ControlCount>0 do
        P1.Controls[0].Parent:=P;
      P1.Free;
    End
  else
    P.Free;
End;

Procedure TFormModelValues.SetCorpus(C : TCorpusModel);
Begin
  FCorpus:=C;
  if Assigned(FCorpus) then
    Caption:=FCorpus.Name
  else
    Caption:='';
End;

procedure TFormModelValues.MNotationClick(Sender: TObject);
Var
  F : boolean;
  R : word;
  I,S : integer;
  EE : boolean;
  EN : string;
  Procedure aSetParam(P : TDrawModelValue);
  Begin
    if Not Assigned(P) then Exit;
    P.System     :=S;
    P.EnumEnabled:=EE;
    P.EnumName   :=EN;
  End;
begin
  if Not Assigned(FSelectGrid) then Exit;
  if Not Assigned(FSelectValue) then Exit;
  // Get parameters
  EN:=FSelectValue.EnumName;
  EE:=FSelectValue.EnumEnabled;
  S :=FSelectValue.System; F:=True;
  // Exec form
  TOutputParametersForm.Create__(S,EN,EE,F,R).Release;
  // Set parameters
  if R=mrAll then
    Begin
      For I:=0 to FSelectGrid.RowCount-1 do
        aSetParam(Pointer(FSelectGrid.Objects[1,I]));
    End
  else aSetParam(FSelectValue);
  RefreshGrid(FSelectGrid);
end;

Function  TFormModelValues.GetCorpusModel : TCorpusModel;
Begin
  Result:=Corpus;
End;

procedure TFormModelValues.MSelectAllClick(Sender: TObject);
Var R : TGridRect;
begin
  if Not Assigned(FSelectGrid) then Exit;
  R.Left:=1; R.Right:=1; R.Top:=0; R.Bottom:=FSelectGrid.RowCount;
  FSelectGrid.Selection:=R;
end;

procedure TFormModelValues.MSetAsPCClick(Sender: TObject);
begin
  if Not Assigned(FSelectValue) then Exit;
  ValueAsPC:=FSelectValue.FValue;
end;

Procedure TFormModelValues.OnAddClick(Sender : TObject);
Var
  I,J : integer;
  V   : TModelValue;
  F   : boolean;
Begin
  if Not Assigned(FSelectGrid) then Exit;
  J:=TMenuItem(Sender).Tag;
  F:=False;
  if FSelectGrid.RowCount=1 then
    F:=Not Assigned(FSelectGrid.Objects[1,0]);
  For I:=0 to FCorpus.Values.Count-1 do
    Begin
      V:=FCorpus.Values[I];
      if V.Size=J then
        With FSelectGrid do
          Begin
            RowCount:=RowCount+1;
            Cells[0,RowCount-1]:=V.Name;
            Objects[1,RowCount-1]:=TDrawModelValue.Create(V,Self);
          End;
    End;
  if F then FSelectGrid.DeleteRow(0);
  RefreshGrid(FSelectGrid);
End;

procedure TFormModelValues.MDeleteClick(Sender: TObject);
Var
  I,J : integer;
  R   : TGridRect;
begin
  if Not Assigned(FSelectGrid) then Exit;
  R:=FSelectGrid.Selection; J:=FSelectGrid.TopRow;
  For I:=R.Bottom downto R.Top do
    FSelectGrid.DeleteRow(I);
  if R.Top>=FSelectGrid.RowCount then R.Top:=FSelectGrid.RowCount-1;
  R.BottomRight:=R.TopLeft;
  if J>=FSelectGrid.RowCount then J:=FSelectGrid.RowCount-1;
  FSelectGrid.TopRow:=J;
  FSelectGrid.Selection:=R;
end;

procedure TFormModelValues.MFixedTypeClick(Sender: TObject);
begin
  {$IFDEF WithWinter}
  Options.EnableWinterWindows:=True;
  WISupport.OpenWinterValuesWindow(nil,0,TDLLLinker(FCorpus));
  {$ENDIF}
end;

procedure TFormModelValues.MSetAsSPClick(Sender: TObject);
begin
  if Not Assigned(FSelectValue) then Exit;
  ValueAsSP:=FSelectValue.FValue;
end;

end.
