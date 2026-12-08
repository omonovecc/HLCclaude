unit UFormCascade;

interface

Uses
  USystem, SysUtils, Classes, Forms, Windows, wiTypes, ComObj,
  WindowsPlus, IntTypesExt, Math;

Type
  TFormControlSelf = class(TInterfacedObject, IFormControl)
  private
    FForm : TForm;
  public
    constructor Create(F : TForm);

    Function    _GetCaption : PChar;                                      stdcall;
    Procedure   _GetBounds(var R : TRect);                                stdcall;
    Procedure   _SetBounds(var B : TRect);                                stdcall;
    Function    _GetType : integer;                                       stdcall;
    Procedure   _BringToFront;                                            stdcall;
    Function    _GetActive : boolean;                                     stdcall;
    Function    _GetVisible : boolean;                                    stdcall;
    Procedure   _SetVisible(F : boolean);                                 stdcall;
  end;

{  TFormControlWInter = class(TInterfacedObject,IFormControl)
  private
    FForm : IWinterWindow;
  public
    property Form : IWinterWindow read FForm;
    Constructor Create(var F : IWinterWindow);
    Destructor  Destroy;                                                             override;

    Function    _GetCaption : PChar;                                      stdcall;
    Procedure   _GetBounds(var R : TRect);                                stdcall;
    Procedure   _SetBounds(B : TRect);                                    stdcall;
    Function    _GetType : integer;                                       stdcall;
    Procedure   _BringToFront;                                            stdcall;
    Function    _GetActive : boolean;                                     stdcall;
    Function    _GetVisible : boolean;                                    stdcall;
    Procedure   _SetVisible(F : boolean);                                 stdcall;
  end;}

Procedure RegisterForm(F : TForm; var FI : IFormControl);
//Function  RegisterWInterForm  (F : IWInterWindow; var FI : IFormControl) : TFormControlWInter;
Procedure RegisterIForm(var FI : IFormControl);
Procedure UnRegisterForm(FI : IFormControl);
Procedure TileForm(FavorY : boolean);
procedure NextForm;
procedure PrevForm;

Const
  FormList : TInterfaceList = nil;

implementation

Uses
  uDesktop,
  UDebug, UValueViewer, UMain, TimeNavigatorForm;

Var
  TempString : string = '';

procedure NextForm;
var
  I,J : integer;
begin
  for I := 0 to FormList.Count-1 do
    if IFormControl(FormList[I])._GetActive then
      begin
        if I=FormList.Count-1 then J := 0 else J := I+1;
        IFormControl(FormList[J])._BringToFront;
        break;
      end;
end;

procedure PrevForm;
var
  I,J : integer;
begin
  for I := 0 to FormList.Count-1 do
    if IFormControl(FormList[I])._GetActive then
      begin
        if I>1 then J := I-1 else J := FormList.Count-1;
        IFormControl(FormList[J])._BringToFront;
        break;
      end;
end;

function ISqr(X: Integer): Integer; assembler;
asm
  PUSH EBX
  PUSH ECX
        MOV  ECX,X
        MOV  EBX,0
@@1:    INC  EBX
        MOV  EAX,EBX
        IMUL EAX
        CMP  EAX,ECX
        JLE  @@1
        MOV  EAX,EBX
        DEC  EAX
  POP ECX
  POP EBX
end;

procedure MostEqualDivisors(N: Integer; var X, Y: Integer; FavorY: Boolean);
var
  I: Integer;
begin
  I := ISqr(N);
  if ((N mod I) <> 0) then
    if (N mod (I+1)) = 0 then Inc(I);
  if I < (N div I) then I := N div I;
  if FavorY then
  begin
    X := N div I;
    Y := I;
  end
  else
  begin
    Y := N div I;
    X := I;
  end;
end;

procedure Tile(var R: TRect; var Forms : TInterfaceList; FavorY : boolean);
var
  I, NumCols, NumRows, NumTileable, LeftOver, TileNum: Integer;

  function DividerLoc(Lo, Hi, Num, Pos: Integer): Integer;
  begin
    DividerLoc := (((Hi - Lo)*Pos) div Num) + Lo;
  end;

  procedure CalcTileRect(Pos: Integer; var NR: TRect);
  var
    X,Y,D: Integer;
  begin
    D := (NumCols - LeftOver) * NumRows;
    if Pos < D then
    begin
      X := Pos div NumRows;
      Y := Pos mod NumRows;
    end else
    begin
      X := (Pos - D) div (NumRows + 1) + (NumCols - LeftOver);
      Y := (Pos - D) mod (NumRows + 1);
    end;
    NR.Left := DividerLoc(R.Left, R.Right, NumCols, X);
    NR.Right := DividerLoc(R.Left, R.Right, NumCols, X+1);
    if Pos >= D then
    begin
      NR.Top := DividerLoc(R.Top, R.Bottom, NumRows+1, Y);
      NR.Bottom := DividerLoc(R.Top, R.Bottom, NumRows+1, Y+1);
    end else
    begin
      NR.Top := DividerLoc(R.Top, R.Bottom, NumRows, Y);
      NR.Bottom := DividerLoc(R.Top, R.Bottom, NumRows, Y+1);
    end;
  end;

  procedure DoTile(P: IFormControl);
  var
    R: TRect;
  begin
    CalcTileRect(TileNum, R);
    P._SetBounds(R);
    Dec(TileNum);
  end;

begin
  NumTileable := Forms.Count;
  if NumTileable > 0 then
  begin
    MostEqualDivisors(NumTileable, NumCols, NumRows, ShiftState);
    if Not (((R.Right - R.Left) div NumCols = 0) or
       ((R.Bottom - R.Top) div NumRows = 0)) then
      begin
        LeftOver := NumTileable mod NumCols;
        TileNum := NumTileable-1;
        For I:=0 to Forms.Count-1 do
          DoTile(IFormControl(Forms[I]));
      end;
  end;
end;

Function  TileFixed(R: TRect; Forms : TInterfaceList; FavorY : boolean) : integer;
Type
  PRects = ^TRects;
  TRects = array[0..100000] of TPoint;
var
  LR  : PRects;
  L   : TList;
  MaxRight : integer;
  Procedure aInit;
  var
    I  : integer;
    aR : TRect;
  begin
    For I:=0 to Forms.Count-1 do
      begin
        L.Add(Pointer(I));
        IFormControl(Forms[I])._GetBounds(aR);
        Dec(aR.Bottom,aR.Top); Dec(aR.Right,aR.Left);
        aR.Right := Min(aR.Right, R.Right - R.Left); 
        LR^[I]:=aR.BottomRight;
      end;
  end;
  Function  aFindMax(Width,Height: integer; L : TList; FTop,FLeft : boolean) : integer;
  var I,J : integer;
  begin
    if FTop then
      begin
        Result:=0;
        For I:=1 to L.Count-1 do
          if LR[Result].Y<=LR[Integer(L[I])].Y then Result:=I
      end
    else
      begin
        Result:=-1;
        For I:=0 to L.Count-1 do
          begin
            J:=Integer(L[I]);
            if ((LR[J].X<=Width) and (LR[J].Y<=Height)) or FLeft then
              if Result<0 then Result:=I
                else
              if LR[Result].Y<LR[J].Y then Result:=I;
          end;
      end;
  end;
  Procedure aTile(aR : TRect; FTop,FLeft : boolean);
  var
    aRR : TRect;
    I,Max : integer;
  begin
    if (aR.Left>=aR.Right) or (aR.Top>=aR.Bottom) or (L.Count=0) then Exit;
    Max:=aFindMax(aR.Right-aR.Left,aR.Bottom-aR.Top,L,FTop,FLeft);
    if Max<0 then Exit;

    I:=Integer(L[Max]);
    IFormControl(Forms[I])._GetBounds(aRR);
    MoveRectTo(aRR,aR.Left,aR.Top);
    MaxRight:=Math.Max(MaxRight,aRR.Right);
    IFormControl(Forms[I])._SetBounds(aRR);
    IFormControl(Forms[I])._BringToFront;
    L.Delete(Max);

    aRR:=aR;
    Inc(aRR.Left,LR[I].X);
    aRR.Bottom:=aRR.Top+LR[I].Y;
    aTile(aRR,False,False);

    aRR:=aR;
    Inc(aRR.Top,LR[I].Y);
    aTile(aRR,False,FTop and FLeft);
  end;
begin
  MaxRight:=0;
  GetMem(LR,SizeOf(TRect)*Forms.Count); L:=nil;
  try
    L:=TList.Create;
    aInit;
    While L.Count>0 do
      aTile(R,True,True);
  finally
    FreeMem(LR);
    L.Free;
  end;
  Result:=MaxRight;
end;

Procedure TileForm(FavorY : boolean);
var
  I,N : integer;
  Forms : array[0..4] of TInterfaceList;
  P     : pointer;
  PFC : IFormControl;
  Bounds,B1,B2,B3 : TRect;
begin
  if Not Assigned(FormList) then Exit;
  try
    if Assigned(TimeCommander) then
      begin
        B1:=TimeCommander.BoundsRect;
        B1.Right:=B1.Right-B1.Left; B1.Bottom:=B1.Bottom-B1.Top;
        B1.Top:=MainForm.Height-B1.Bottom; Inc(B1.Bottom,B1.Top);
        B1.Left:=Screen.Width-B1.Right; Inc(B1.Right,B1.Left);
        TimeCommander.BoundsRect:=B1;
        ShowWindow(TimeCommander);
      end;

    For I:=0 to 4 do
      Forms[I]:=TInterfaceList.Create;

    For I:=0 to FormList.Count-1 do
      begin
        PFC:=IFormControl(FormList[I]);
        try
          if PFC._GetVisible then
            begin
              N:=PFC._GetType;
              if N=ftIndicator then N:=ftVariable;
              Forms[N].Add(PFC);
            end;
        finally
          PFC:=nil;
        end;
      end;

    N:=0;
    For I:=0 to 3 do
      if Forms[I]=nil then
        begin
          Forms[I]:=Forms[I+1];
          Forms[I+1]:=nil;
        end
      else Inc(N);

    if N=0 then Exit;

    if not SystemParametersInfo(SPI_GETWORKAREA, 0, @Bounds, 0) then exit;

    Bounds.Top := MainForm.Height;
{    Bounds.Left := Screen.DesktopTop; Bounds.Top := MainForm.Height;
    Bounds.Right := Screen.DesktopTop + Screen.DesktopWidth;
    Bounds.Bottom := Screen.Height;}

    B2:=Bounds;
    B2.Top:=Bounds.Bottom-(Bounds.Bottom-Bounds.Top) div 3;

    B1:=Bounds;
    B1.Left:=Bounds.Left+(Bounds.Right-Bounds.Left) div 4;
    B1.Bottom:=B2.Top;

    B3:=Bounds;
    B3.Bottom:=B2.Top;
    B3.Right:=B1.Left;

    if Forms[3].Count=0 then
      begin P:=Forms[2]; Forms[2]:=Forms[3]; Forms[3]:=P; end;
    if Forms[1].Count=0 then
      begin P:=Forms[2]; Forms[2]:=Forms[1]; Forms[1]:=P; end;

    if Forms[2].Count=0 then
      begin
        B1.Bottom:=B2.Bottom;
        B3.Bottom:=B2.Bottom;
      end;
    if Forms[1].Count=0 then
      B3.Right:=B1.Right;
    if Forms[3].Count=0 then
      B1.Left:=B3.Left;

    I:=TileFixed(B3,Forms[3],FavorY);
    B1.Left:=Min(B1.Left,I);
    Tile(B1,Forms[1],FavorY);
    Tile(B2,Forms[2],FavorY);
  finally
    For I:=0 to 4 do Forms[I].Free;
  end;
end;

Procedure RegisterForm;
begin
  if not Assigned(FormList) then FormList:=TInterfaceList.Create;
  FI:=TFormControlSelf.Create(F);
  FormList.Add(FI);
end;

{Function  RegisterWInterForm  (F : IWInterWindow; var FI : IFormControl) : TFormControlWInter;
begin
  if not Assigned(FormList) then FormList:=TInterfaceList.Create;
  Result:=TFormControlWInter.Create(F);
  FI:=Result;
  FormList.Add(FI);
end;
}
Procedure RegisterIForm       (var FI : IFormControl);
begin
  if not Assigned(FormList) then FormList:=TInterfaceList.Create;
  FormList.Add(FI);
end;

Procedure UnRegisterForm;
begin
  if not Assigned(FormList) then Exit;
  FormList.Remove(FI);
end;

{ TFormControlSelf }

Constructor TFormControlSelf.Create(F : TForm);
begin
  Inherited Create;
  FForm:=F;
end;

Function    TFormControlSelf._GetCaption : PChar;
begin
  TempString:=FForm.Caption;
  Result:=PChar(TempString);
end;

Procedure   TFormControlSelf._GetBounds(var R : TRect);
begin
  R:=FForm.BoundsRect;
end;

Procedure   TFormControlSelf._SetBounds(var B : TRect);
var BB : TRect;
begin
  BB:=B;
  if FForm.WindowState=wsMaximized then FForm.WindowState:=wsNormal;
  if BB.Right-BB.Left<FForm.Constraints.MinWidth then
    BB.Right:=BB.Left+FForm.Constraints.MinWidth;
  if BB.Bottom-BB.Top<FForm.Constraints.MinHeight then
    BB.Bottom:=BB.Top+FForm.Constraints.MinHeight;
  FForm.BoundsRect:=BB;
  FForm.BringToFront;
end;

Function    TFormControlSelf._GetType : integer;
begin
  if FForm is TDebugForm then Result:=ftDebugger
    else
  if FForm is TFormValueViewer then Result:=ftViewer
    else Result:=0;
end;

Procedure   TFormControlSelf._BringToFront;
begin
  ShowWindow(FForm);
  FForm.BringToFront;
end;

Function    TFormControlSelf._GetActive : boolean;
begin
  Result:=FForm.Active;
end;

Function    TFormControlSelf._GetVisible : boolean;
begin
  Result:=FForm.Visible and (FForm.WindowState<>wsMinimized);
end;

Procedure   TFormControlSelf._SetVisible(F : boolean);
begin
  FForm.Visible:=F;
end;

end.
