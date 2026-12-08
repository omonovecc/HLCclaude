unit UIndicators;

interface

Uses
  Windows, Classes, Graphics, Controls;

Const
  // Number of bits
  iopForAll      = 0; // Цвета для всех одинаковые
  iopEnabledLine = 1; // Разрешить управляющие сигналы
  iopPalette     = 2; // Использовать палитру 

Type
  PColors = ^TColors;
  TColors = array[0..1024*1024*1024] of TColor;

  PBytes  = ^TBytes;
  TBytes  = array[0..1024*1024*1024] of byte;

  TIDataType = (dtSegments,dtScale,dtMatrix);

  PIData = ^TIData;
  TIData = record
    Signature                 : integer;
    Version                   : integer;
    Light,Dark,Back           : TColor;  // Цвет гор, темного и фона
    Width,Height              : integer; // Размер индикатора
    HW,VW,HH,VH               : integer; // Параметры ячеек
    Distance                  : integer; // Расстояние между индикаторами
    Cols,Rows                 : integer; // Количество индикаторов
    Shape                     : integer; // Форма индикаторов
    Align                     : TAlign;  // Выравнивание
    Options                   : integer; // Опции
    Reserved                  : array[0..16] of byte;
    CountColors               : integer;
    Colors                    : TList;
  end;

  TIndicatorImage = class
  private
    FInfo  : TList;
    FPath  : string;
  public
    IData : TIData;
    Constructor Create(const aPath : string; aType : TIDataType; aData : PIData);
    Destructor  Destroy;                                                             override;
    Procedure   OnResize(C : TCanvas);                                               virtual;
    Function    GetName : string;                                                    virtual;
    Procedure   Draw(C : TCanvas);                                                   virtual; abstract;
    Procedure   SetCount(I : integer);                                               virtual;
    Procedure   SetInfo(Index : integer; Value : integer);                           virtual;
    Function    GetWidth : integer;                                                  virtual;
    Function    GetHeight : integer;                                                 virtual;
    Procedure   OnEdit(FreshEvent : TNotifyEvent);                                   virtual;
  end;

  TSSIRect = array[1..8] of TRect;

  TSSIImage = class(TIndicatorImage)
  private
    FR : TSSIRect;
    X,Y : integer;
  public
    Procedure   OnResize(C : TCanvas);                                               override;
    Function    GetName : string;                                                    override;
    Procedure   Draw(C : TCanvas);                                                   override;
    Procedure   OnEdit(FreshEvent : TNotifyEvent);                                   override;
  end;

  TScaleImage = class(TIndicatorImage)
    Function    GetName : string;                                                    override;
    Procedure   Draw(C : TCanvas);                                                   override;
    Procedure   OnEdit(FreshEvent : TNotifyEvent);                                   override;
  end;

  TMatrixImage = class(TIndicatorImage)
    Function    GetWidth : integer;                                                  override;
    Function    GetHeight : integer;                                                 override;
    Function    GetName : string;                                                    override;
    Procedure   Draw(C : TCanvas);                                                   override;
    Procedure   OnEdit(FreshEvent : TNotifyEvent);                                   override;
  end;

Procedure  InitIData(aType : TIDataType; var IData : TIData);
function   InitIDataFrom(aType : TIDataType; var IData : TIData; Size : integer; P : pointer) : boolean;
Procedure  SetIDataCountColors(var IData : TIData; aCount : integer);
Procedure  FreeIData(Var IData : TIData);
Procedure  IDataToLine(Var IData : TIData; Var P : pointer; var S : integer);

implementation

Uses
  USSIDesigner, UScaleDesigner, UMatrixDesigner, SystemPlus;

Const
  IDataSignature = $ABCDEF;
  IDataVersion   = 1;

Procedure  InitIData(aType : TIDataType; var IData : TIData);
begin
  With IData do
    begin
      Signature   :=IDataSignature;
      Version     :=IDataVersion;
      Light       :=clLime;
      Dark        :=clGreen;
      Back        :=clBlack;
      Width       :=15;
      if aType=dtSegments then Height:=30
        else Height:=15;
      if aType=dtMatrix then HW:=3 else HW:=8;
      HH          :=2;
      VW          :=2;
      VH          :=11;
      Distance    :=10;
      if aType=dtMatrix then
        begin Cols:=5; Rows:=5; end
      else
        begin Cols:=1; Rows:=1; end;
      if aType=dtMatrix then Align:=alClient
        else Align:=alLeft;
      Options     :=1;
      CountColors :=0;
      Colors      :=TList.Create;
    end;
end;

function  InitIDataFrom(aType : TIDataType; var IData : TIData; Size : integer; P : pointer) : boolean;
var
  I  : integer;
  PI : ^integer;
begin
  if Size<SizeOf(IData) then
    begin InitIData(aType,IData); Result:=False; exit; end;

  Result := False;

  IData := PIData(P)^;
  I := IData.CountColors;
  IData.CountColors := 0;
  IData.Colors := TList.Create;
  if IData.Signature <> IDataSignature then exit;
  if IData.Version <> IDataVersion then exit;
  if Size <> SizeOf(IData) + SizeOf(Integer) * I then Exit;
  if I > 0 then
    begin
      IData.Colors.Capacity := I;
      IData.CountColors := I;
      PI := @PBytes(P)^[SizeOf(TIData)];
      While I > 0 do
        begin
          IData.Colors.Add(Pointer(PI^));
          Inc(PI);
          Dec(I);
        end;
    end;
  Result := True;
end;

Procedure  SetIDataCountColors(var IData : TIData; aCount : integer);
begin
  if aCount<0 then aCount:=0;
  if IData.Colors.Count=aCount then Exit;
  if IData.Colors.Count>aCount then
    While IData.Colors.Count>aCount do
      IData.Colors.Delete(IData.Colors.Count-1)
  else
    While IData.Colors.Count<aCount do
      IData.Colors.Add(Pointer(clLime));
  IData.CountColors:=IData.Colors.Count;
end;

Procedure  FreeIData(Var IData : TIData);
begin
  if Assigned(IData.Colors) then IData.Colors.Free;
end;

Procedure  IDataToLine(Var IData : TIData; Var P : pointer; var S : integer);
begin
  S:=SizeOf(IData)+SizeOf(Integer)*IData.Colors.Count;
  GetMem(P,S);
  PIData(P)^:=IData;
  if IData.Colors.Count>0 then
    Move(IData.Colors.List^,PBytes(P)^[SizeOf(IData)],IData.Colors.Count*SizeOf(Integer));
end;

//////////////////// TIndicatorImage ////////////////////
Constructor TIndicatorImage.Create;
begin
  Inherited Create;
  FPath:=aPath;
  if Assigned(aData) then IData:=aData^
    else InitIData(aType,IData);
  FInfo:=TList.Create;
end;

Destructor  TIndicatorImage.Destroy;
begin
  FInfo.Free;
  inherited;
end;

Procedure   TIndicatorImage.OnResize;
begin
end;

Procedure   TIndicatorImage.SetCount(I : integer);
begin
  FInfo.Clear;
  While I>0 do begin FInfo.Add(nil); Dec(I); end;
end;

Procedure   TIndicatorImage.SetInfo(Index : integer; Value : integer);
begin
  if (Index>=0) and (Index<FInfo.Count) then
    FInfo{.List}[Index]:=Pointer(Value);
end;

Function    TIndicatorImage.GetWidth : integer;
begin
  Result:=20+IData.Cols*(IData.Width+IData.Distance)-IData.Distance;
end;

Function    TIndicatorImage.GetHeight : integer;
begin
  Result:=20+IData.Rows*(IData.Height+IData.Distance)-IData.Distance;
end;

Procedure   TIndicatorImage.OnEdit(FreshEvent : TNotifyEvent);
begin
end;

Function    TIndicatorImage.GetName : string;
begin
  Result:='Indicator';
end;

//////////////////// TSSIImage ////////////////////
Procedure   TSSIImage.OnResize(C : TCanvas);
var
  I,J  : integer;
  Brush : TBrush;
begin
  if FInfo=nil then exit;
  X:=10; Y:=10;
  Brush:=C.Brush;

  Brush.Color:=IData.Back;
  C.FillRect(C.ClipRect);

  I:=Abs(IData.Width-IData.HW) div 2;
  J:=Trunc(Abs(IData.Height-IData.VH*2)/3);
  FR[1].Left  :=X+I;
  FR[1].Right :=X+IData.Width-I;
  FR[1].Top   :=Y;
  FR[1].Bottom:=Y+IData.HH;

  FR[7].Left  :=FR[1].Left;
  FR[7].Right :=FR[1].Right;
  FR[7].Top   :=Y+IData.VH+J+(J div 2);
  FR[7].Bottom:=FR[7].Top+IData.HH;

  FR[4].Left  :=FR[1].Left;
  FR[4].Right :=FR[1].Right;
  FR[4].Bottom:=Y+IData.Height;
  FR[4].Top   :=FR[4].Bottom-IData.HH;

  FR[6].Left  :=X;
  FR[6].Right :=X+IData.VW;
  FR[6].Top   :=Y+J;
  FR[6].Bottom:=FR[6].Top+IData.VH;

  FR[2].Right :=X+IData.Width;
  FR[2].Left  :=FR[2].Right-IData.VW;
  FR[2].Top   :=FR[6].Top;
  FR[2].Bottom:=FR[6].Bottom;

  FR[5].Left  :=FR[6].Left;
  FR[5].Right :=FR[6].Right;
  FR[5].Bottom:=Y+IData.Height-J;
  FR[5].Top   :=FR[5].Bottom-IData.VH;

  FR[3].Left  :=FR[2].Left;
  FR[3].Right :=FR[2].Right;
  FR[3].Bottom:=FR[5].Bottom;
  FR[3].Top   :=FR[5].Top;

  FR[8].Left  :=FR[2].Right+I;
  FR[8].Right :=FR[8].Left+IData.VW;
  FR[8].Bottom:=FR[4].Bottom;
  FR[8].Top   :=FR[8].Bottom-IData.HH;;

  Y:=IData.Width+IData.Distance;
end;

Procedure   TSSIImage.Draw(C : TCanvas);
var
  I,J,M : integer;
  Mask  : integer;
  Brush : TBrush;
  R    : TSSIRect;
begin
  if X=0 then exit;
  Brush:=C.Brush;
  R:=FR;
  // For each
  For I:=0 to FInfo.Count-1 do
    begin
      Mask:=Integer(FInfo.List[I]);
      M:=1;
      For J:=1 to 8 do
        begin
          if (R[J].Left>=R[J].Right) or (R[J].Top>=R[J].Bottom) then Continue;
          if Mask and M <> 0 then Brush.Color:=IData.Light else Brush.Color:=IData.Dark;
          C.FillRect(R[J]);
          M:=M*2;
          Inc(R[J].Left,Y);
          Inc(R[J].Right,Y);
        end;
    end;
end;

Procedure   TSSIImage.OnEdit(FreshEvent : TNotifyEvent);
begin
  TFormSIIDesigner.Create_(FPath,'russian',IData,False,FreshEvent).Release;
  if Assigned(FreshEvent) then FreshEvent(nil);
end;

Function    TSSIImage.GetName : string;
begin
  Result:='SSI';
end;

//////////////////// TScaleImage ////////////////////
Procedure   TScaleImage.Draw(C : TCanvas);
var
  I,J,X,Y : integer;
  Brush : TBrush;
  R : TRect;
  Procedure aDraw(Index : integer);
  var M : integer;
  begin
    M:=Integer(FInfo.List[Index]);
    if M=0 then Brush.Color:=IData.Dark
      else
    if (GetBtI(IData.Options,iopForAll)<>0) or (IData.Colors.Count<=Index) then Brush.Color:=IData.Light
      else Brush.Color:=TColor(IData.Colors.List[Index]);
    if IData.Shape=1 then C.Ellipse(R) else C.FillRect(R);
  end;
begin
  X:=10; Y:=10;
  Brush:=C.Brush;

  Brush.Color:=IData.Back;
  C.FillRect(C.ClipRect);
  R.Left:=X; R.Right:=X+IData.Width; R.Top:=Y; R.Bottom:=Y+IData.Height;
  Case IData.Align of
    alLeft,alRight :
      begin
        J:=IData.Width+IData.Distance;
        if IData.Align=alLeft then
          For I:=0 to FInfo.Count-1 do
            begin aDraw(I); Inc(R.Left,J); Inc(R.Right,J); end
        else
          For I:=FInfo.Count-1 downto 0 do
            begin aDraw(I); Inc(R.Left,J); Inc(R.Right,J); end
      end;
    alTop,alBottom:
      begin
        J:=IData.Height+IData.Distance;
        if IData.Align=alTop then
          For I:=0 to FInfo.Count-1 do
            begin aDraw(I); Inc(R.Top,J); Inc(R.Bottom,J); end
        else
          For I:=FInfo.Count-1 downto 0 do
            begin aDraw(I); Inc(R.Top,J); Inc(R.Bottom,J); end
      end;
  end;
end;

Procedure   TScaleImage.OnEdit(FreshEvent : TNotifyEvent);
begin
  TFormScaleDesigner.Create_(FPath,'russian',IData,False,FreshEvent).Release;
  if Assigned(FreshEvent) then FreshEvent(nil);
end;

Function    TScaleImage.GetName : string;
begin
  Result:='Scale';
end;

//////////////////// TMatrixImage ////////////////////
Procedure   TMatrixImage.Draw(C : TCanvas);
var
  DX,DY,M,From,X,Y : integer;
  Brush : TBrush;
  RR,R : TRect;
  FG   : boolean;
begin
  X:=10; Y:=10;
  Brush:=C.Brush;

  Brush.Color:=IData.Back;
  C.FillRect(C.ClipRect);
  if FInfo.Count<>IData.Cols*IData.Rows then Exit;
  RR.Left:=X; RR.Right:=X+IData.Width; RR.Top:=Y; RR.Bottom:=Y+IData.Height; From:=0;
  DX:=IData.Width+IData.VW; DY:=IData.Height+IData.VH;

  FG:=GetBtI(IData.Options,iopPalette)=1;
  
  For Y:=0 to IData.Rows-1 do
    begin
      R:=RR;
      For X:=0 to IData.Cols-1 do
        begin
          M:=Integer(FInfo.List[From+X]);
          if FG then
            Brush.Color:=TColor(IData.Colors.List[M])
            else
          if M=0 then Brush.Color:=IData.Dark
            else Brush.Color:=IData.Light;
          if IData.Shape=1 then C.Ellipse(R) else C.FillRect(R);

          Inc(R.Left,DX); Inc(R.Right,DX);
        end;
      Inc(RR.Top,DY); Inc(RR.Bottom,DY); Inc(From,IData.Cols);
  end;
end;

Procedure   TMatrixImage.OnEdit(FreshEvent : TNotifyEvent);
begin
  TFormMatrixDesigner.Create_(FPath,'russian',IData,False,FreshEvent).Release;
  if Assigned(FreshEvent) then FreshEvent(nil);
end;

Function    TMatrixImage.GetName : string;
begin
  Result:='Matrix';
end;

Function    TMatrixImage.GetWidth : integer;
begin
  Result:=20+IData.Cols*(IData.Width+IData.VW)-IData.VW;
end;

Function    TMatrixImage.GetHeight : integer;
begin
  Result:=20+IData.Rows*(IData.Height+IData.VH)-IData.VH;
end;

end.
