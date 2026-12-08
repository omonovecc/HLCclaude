{
  Объект "Дизассемблер"

 В компоненте дизассемблера представлена следующая информация:

 flags address symbol code    mnemonic
       0030:          75813D  mov sp,#3d
              mov SP,#_startvalue
       0033:          751E01  mov 1E,#01
       ...

 Поле Flags    - выводятся признаки: точки останова, указатель PC
                 (см. OnGetState).
 Поле Address  - выводится адрес (по умолчанию в 16 с/с)(см. PCHex).
 Поле Code     - выводится код инструкции (В 16 с/с).
 Поле Mnemonic - выводится мнемоника инструкции
                 Мнемоника может быть расположена не на одной строке,
                 а на нескольких (см. OnDisAsm).
 Поле Symbol   - выводится символ,ассоциированный с данным адресом(метка)

  Поля объекта:
    PC           - счётчик команд
    PCHex        - система счисления для PC (True - 16, False - 10)
    DataSize     - объём данных в байтах
    FieldPC      - ширина поля Address (в символах)
    FieldSymbol  - ширина поля Symbol  (в символах)
    FieldData    - ширина поля Code    (в символах)
    Current      - адрес текущей строки (курсором)
    OnGetColor   - получение цвета фона строки по коду:
                     cldaNormal - обычный
                     cldaSelect - выбранный
                     cldaStop   - точка останова
    OnGetData    - получение байта данных по адресу
    OnGetState   - получение информации о точках останова по адресу
                     lsNormal - обычный
                     lsStop   - точка останова
    OnDisAsm     - дизассемблирование по адресу
                     Addr      - адрес, с которого дизассемблировать
                     DebugText - отладочная информация
                     LabelText - строка меток
                     AsmText   - мнемоника команды
                     Size      - размер команды
                    Если не возможно дизасс. то Size = 0
                    Если DebugText или(и) AsmText занимают несколько
                      строк, то строки разделяются символами #13#10
}

unit DisAsm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, BitArray;

Type
  TLineState = (lsNormal,lsStop);
  TGetColor    = Function (Sender : TObject; Index : integer) : TColor of object;
  TGetData     = Function (Sender : TObject; Addr : Cardinal) : byte of object;
  TGetState    = Function (Sender : TObject; Addr : Cardinal) : TLineState of object;
  TGetInstrSize= Function (Sender : TObject; Addr : Cardinal) : integer of object;
  TGetDisAsm   = Procedure(Sender : TObject; Addr : Cardinal; Var DebugText,LabelText,AsmText : string; Var Size : integer) of object;

Type
  TDisAsm = class(TCustomPanel)
  private
    { Private declarations }
    FTop        : integer;  // Адрес верхней команды
    FPC         : integer;  // Счётчик команд
    FPCCheck    : boolean;  // Отслеживание позиций PC
    FViewStop   : TBitArray;// Расположение дизасс-ых команд при просмотре
    FPCStop     : TBitArray;// Расположение старых позиций PC
    FPCHex      : boolean;  // Тип отображения PC

    FWidths     : array[1..3] of integer; // Ширина полей

    FHorScroll  : TScrollBar; // Горизонтальная
    FVerScroll  : TScrollBar; //  и вертикальная полосы скроллинга
    FViewer     : TListBox;   // Объект отображения текста
    FInfo       : TPanel;     // Информационная панель (поле State)
    FImage      : TImage;     // Объект для прорисовки точек останова и PC
    FOnGetColor : TGetColor;  // Метод получения цвета
    FOnGetData  : TGetData;   // Метод получения данных
    FOnDisAsm   : TGetDisAsm; // Метод получения отладочной информации
    FOnGetState : TGetState;  // Метод получения состояний строк
    FOnGetInstrSize : TGetInstrSize; // Метод получения размера инструкции

    Procedure SetPCCheck(F : boolean); 
    procedure ViewerDrawItem(Control: TWinControl; Index: Integer;
      aRect: TRect; State: TOwnerDrawState);
    Function  GetColor(Index : integer) : TColor;
    Function  GetData(Address : Cardinal) : byte;
    Function  GetDataSize : integer;
    Procedure SetDataSize(C : integer);
    Procedure SetPC(C : integer);
    Procedure SetPCHex(F : boolean);
    Procedure SetTop(C : integer);
    Function  GetCurrent : integer;
    Procedure SetCurrent(C : integer);
    Function  GetCurrentLine : integer;
    Procedure SetCurrentLine(C : integer);
    Function  GetWidth(Index : integer) : integer;
    Procedure SetWidth(Index : integer; I : integer);

    Procedure SetLine(Index : integer; S : string; Ptr : integer);
    Procedure doResize(Sender: TObject);
    Procedure GoUp;
    Procedure GoDown;
    Procedure ViewerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    Procedure ViewerMouseDown(Sender : TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    Function  GetState(Address : Cardinal) : TLineState;
    Procedure HorScrollChange(Sender : TObject);
    Procedure VerScrollChange(Sender : TObject);
  protected
    { Protected declarations }
    property ViewStop : TBitArray read FViewStop;
    property PCStop : TBitArray read FPCStop;
    property CurrentLine : integer read GetCurrentLine write SetCurrentLine;
    property Viewer : TListBox read FViewer;
  public
    { Public declarations }
    property TopAddr : integer read FTop write SetTop;
    property Color[Index : integer] : TColor read GetColor;
    property Data[Address : Cardinal] : byte read GetData;
    property Current : integer read GetCurrent write SetCurrent;
    property State[Address : Cardinal] : TLineState read GetState;

    Constructor Create(aOwner : TComponent); Override;
    Destructor  Destroy;                     Override;
    Procedure   DisAsm(Addr : Cardinal; Var DebugText,LabelText,AsmText : string; Var Size : integer);
    Function    GetInstrSize(Address : integer) : integer;
    Procedure   Rebuild;
    Procedure   NewUpdate;
  published
    { Published declarations }
    property PC          : integer read FPC write SetPC;
    property PCHex       : boolean read FPCHex write SetPCHex;
    property PCCheck     : boolean read FPCCheck write SetPCCheck;
    property DataSize    : integer read GetDataSize write SetDataSize;
    property FieldPC     : integer index 1 read GetWidth write SetWidth;
    property FieldSymbol : integer index 2 read GetWidth write SetWidth;
    property FieldData   : integer index 3 read GetWidth write SetWidth;
    property OnGetColor  : TGetColor  read FOnGetColor write FOnGetColor;
    property OnGetData   : TGetData   read FOnGetData  write FOnGetData;
    property OnGetState  : TGetState  read FOnGetState write FOnGetState;
    property OnDisAsm    : TGetDisAsm read FOnDisAsm   write FOnDisAsm;
    property OnGetInstrSize : TGetInstrSize read FOnGetInstrSize write FOnGetInstrSize;

    property Align;
//    property Alignment;
//    property BevelInner;
//    property BevelOuter;
//    property BevelWidth;
//    property BorderWidth;
//    property BorderStyle;
    property DragCursor;
    property DragMode;
    property Enabled;
//    property FullRepaint;
//    property Caption;
//    property Color;
    property Ctl3D;
    property Font;
    property Locked;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDrag;
  end;

Const
  cldaNormal = 0;
  cldaSelect = 1;
  cldaStop   = 2;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('HLCCAD', [TDisAsm]);
end;

///////////////////////// TDisAsm /////////////////////////
Function  Max(A,B : integer) : integer;
Begin
  if A>B then Max:=A else Max:=B;
End;

Procedure TDisAsm.SetPCCheck(F : boolean);
Begin
  if PCCheck=F then Exit;
  FPCCheck:=F;
  if FPCCheck then
    Begin
      PCStop.Capacity:=FViewStop.Capacity;
      PCStop.Clear;
    End
  else PCStop.Capacity:=1;
End;

Procedure TDisAsm.SetPCHex(F : boolean);
Begin
  FPCHex:=F;
  Rebuild;
End;

Function  TDisAsm.GetColor(Index : integer) : TColor;
Begin
  if Assigned(FOnGetColor) then Result:=FOnGetColor(Self,Index)
    else
  Case Index of
    cldaNormal : Result:=clSilver;
    cldaSelect : Result:=clBlue;
    cldaStop   : Result:=clRed;
    else Result:=clBlack;
  End;
End;

Function  TDisAsm.GetData(Address : Cardinal) : byte;
Begin
  if Assigned(FOnGetData) then Result:=FOnGetData(Self,Address)
    else Result:=0;
End;

Function  TDisAsm.GetState(Address : Cardinal) : TLineState;
Begin
  if Assigned(FOnGetState) then Result:=FOnGetState(Self,Address)
    else Result:=lsNormal;
End;

Function  TDisAsm.GetDataSize : integer;
Begin
  Result:=ViewStop.Capacity;
End;

Procedure TDisAsm.SetDataSize(C : integer);
Begin
  if C<0 then Exit;
  ViewStop.Capacity:=C; ViewStop.Clear;
  if FPCCheck then
    Begin
      PCStop.Capacity:=C;   PCStop.Clear;
    End;
  FVerScroll.Max:=DataSize-1;
  PC:=PC;
End;

Function  TDisAsm.GetInstrSize(Address : integer) : integer;
Begin
  if Assigned(FOnGetInstrSize) then Result:=FOnGetInstrSize(Self,Address)
    else Result:=1;
End;

Procedure TDisAsm.SetPC(C : integer);
Begin
  if C<0 then C:=0;
  if C>DataSize-1 then C:=DataSize-1;
  FPC:=C;
  if FPCCheck then PCStop.Add(C,GetInstrSize(C));
  Current:=C;
End;

Procedure TDisAsm.SetTop(C : integer);
Begin
  if FTop=C then Exit;
  FTop:=C;
  FVerScroll.Position:=C;
  Rebuild;
End;

Function  TDisAsm.GetCurrentLine : integer;
Begin
  Result:=Viewer.ItemIndex;
End;

Procedure TDisAsm.SetCurrentLine(C : integer);
Begin
  Viewer.ItemIndex:=C;
End;

Function  TDisAsm.GetCurrent : integer;
Begin
  if CurrentLine<0 then Result:=-1
    else Result:=Integer(Viewer.Items.Objects[CurrentLine]);
End;

Procedure TDisAsm.SetCurrent(C : integer);
Var
  Ptr,I,H,Size : integer;
Begin
  if C>=DataSize then C:=DataSize-1;
  if C<0 then C:=0;
  // Если этот адрес корректен
  if ViewStop.Checked(C) then
    For I:=0 to Viewer.Items.Count-1 do
      Begin
        Ptr:=Integer(Viewer.Items.Objects[I]);
        if (Ptr<>High(Integer)) and (Ptr=C) {and ViewStop.Checked(C)} then
          Begin CurrentLine:=I; Exit; End;
      End;
  // Если нет - очистим все точки останова
  ViewStop.Clear;
  I:=0; H:=Viewer.Height div Viewer.ItemHeight; Ptr:=C;
  While I<=H do
    Begin
      if Ptr>=DataSize then Break;
      Size:=GetInstrSize(Ptr);
      if Size<>0 then
        ViewStop.Add(Ptr,Size);
      if Size=0 then Size:=1;
      Inc(Ptr,Size);
      Inc(I);
    End;
  TopAddr:=C;
  For I:=0 to Viewer.Items.Count-1 do
    Begin
      Ptr:=Integer(Viewer.Items.Objects[I]);
      if Ptr<>High(Integer) then
        Begin CurrentLine:=I; Exit; End;
    End;
End;

Function  TDisAsm.GetWidth(Index : integer) : integer;
Begin
  Result:=FWidths[Index];
End;

Procedure TDisAsm.SetWidth(Index : integer; I : integer);
Begin
  if I<0 then I:=0;
  FWidths[Index]:=I;
  Rebuild;
End;

Procedure   TDisAsm.DisAsm(Addr : Cardinal; Var DebugText,LabelText,AsmText : string; Var Size : integer);
Begin
  if Assigned(FOnDisAsm) then
    FOnDisAsm(Self,Addr,DebugText,LabelText,AsmText,Size)
    else
      Begin
        DebugText:='';
        LabelText:='';
        AsmText  :='';
        Size:=1;
      End;
End;

Constructor TDisAsm.Create(aOwner : TComponent);
Begin
  Inherited;
  FTop:=-1;
  BevelInner:=bvNone;
  BevelInner:=bvNone;
  BorderStyle:=bsNone;
  FWidths[1]:=8;
  FWidths[2]:=5;
  FWidths[3]:=12;
  FPCHex:=False;
  FViewStop:=TBitArray.Create(1); ViewStop.Clear;
  FPCStop:=TBitArray.Create(1);   PCStop.Clear;
  OnResize:=doResize;
  FInfo:=TPanel.Create(Self);
  With FInfo do
    Begin
      Parent:=Self;
      Align:=alLeft; Width:=30;
      BevelOuter:=bvNone;
    End;
  FImage:=TImage.Create(FInfo);
  With FImage do
    Begin
      Transparent:=True;
      Parent:=FInfo;
      Align:=alClient;
    End;
  FViewer:=TListBox.Create(Self);
  With FViewer do
    Begin
      Parent:=Self;
      Color:=Self.Color[cldaNormal];
      Font:=Self.Font;
      Ctl3D:=True;
      BorderStyle:=bsSingle;
      Style:=lbOwnerDrawFixed;
      OnDrawItem:=ViewerDrawItem;
      OnKeyDown:=ViewerKeyDown;
      OnMouseDown:=ViewerMouseDown;
      IntegralHeight:=False;

      Left:=FInfo.Width+1;
      Top:=1;
    End;
  FHorScroll:=TScrollBar.Create(Self);
  With FHorScroll do
    Begin
      Parent:=Self;
      Max:=255;
      Ctl3D:=False;
      OnChange:=HorScrollChange;
      TabStop:=False;
      Kind:=sbHorizontal;

      Left:=2;
      Height:=20;
      Width:=Self.Width-Height-4;
      Top:=Self.Height-Height-2;
    End;
  FVerScroll:=TScrollBar.Create(Self);
  With FVerScroll do
    Begin
      Parent:=Self;
      Max:=DataSize;
      Ctl3D:=False;
      OnChange:=VerScrollChange;
      TabStop:=False;
      Kind:=sbVertical;

      Width:=20;
      Left:=Self.Width-Width-3;
      Top:=2;
      Height:=Self.Height-Width-3;
    End;
End;

Destructor TDisAsm.Destroy;
Begin
  FViewStop.Free;
  FPCStop.Free;
  Inherited;
End;

Procedure TDisAsm.doResize(Sender: TObject);
Begin
  FImage.Picture:=nil;
  With FHorScroll do
    Begin
      Left:=FImage.Left+FImage.Width+3;
      Width:=Self.Width-Height-Left-1;
      Top:=Self.Height-Height-3;
    End;
  With FVerScroll do
    Begin
      Left:=Self.Width-Width-2;
      Top:=3;
      Height:=Self.Height-Width-5;
    End;
  With FViewer do
    Begin
      Width:=FVerScroll.Left-(FInfo.Left+FInfo.Width);
      Height:=Self.ClientHeight-FVerScroll.Top;
    End;
  ViewStop.Clear;
  Current:=TopAddr;
  Rebuild;
End;

Procedure TDisAsm.HorScrollChange(Sender : TObject);
Begin
  Viewer.Repaint;
End;

Procedure TDisAsm.VerScrollChange(Sender : TObject);
Begin
  if FVerScroll.Position<TopAddr then GoUp
    else
  if FVerScroll.Position>TopAddr then GoDown;
  FVerScroll.Position:=TopAddr;
End;

procedure TDisAsm.ViewerDrawItem(Control: TWinControl; Index: Integer;
  aRect: TRect; State: TOwnerDrawState);
Var
  Canv  : TCanvas;
  Text  : string;
  Addr  : integer;
  Procedure SetColor;
  Begin
    if Addr<>High(Integer) then
      if Self.State[Addr]=lsStop then
        Begin
          Canv.Brush.Color:=Color[cldaStop];
          Exit;
        End;
    if odSelected in State then
      Canv.Brush.Color:=Color[cldaSelect]
    else
      Canv.Brush.Color:=Color[cldaNormal];
  End;
Begin
  Canv:=Viewer.Canvas;
  Text:=Viewer.Items[Index];
  Addr:=Integer(Viewer.Items.Objects[Index]);
  SetColor;
  if FHorScroll.Position>0 then
    Text:=Copy(Text,FHorScroll.Position+1,High(Integer));
  ExtTextOut(Canv.Handle,aRect.Left+2,aRect.Top+2,
    ETO_CLIPPED or ETO_OPAQUE,@aRect,PChar(Text),Length(Text),nil);
end;

Procedure TDisAsm.GoUp;
Var
  I,Ptr,Pos : integer;
  Function aDisMore(Ptr,NPtr : integer) : integer; // От Ptr до NPtr
  Begin
    Result:=Ptr;
    Repeat
      Ptr:=Result+GetInstrSize(Ptr);
      if Ptr>NPtr then Exit;
      if Ptr=NPtr then
        Begin
          ViewStop.Add(Result,0);
          Exit;
        End;
      Result:=Ptr;
    Until False;
  End;
  Function aGetPrev : integer;
  Var PP,P_ : integer;
  Begin
    Ptr:=TopAddr;
    P_:=Ptr-50; if P_<0 then P_:=0;
    PP:=ViewStop.FindPrevRange(Ptr,P_);  // Если уже скроллировали
    if PP<0 then            // Если нет
      Begin
        if FPCCheck then
          Begin
            PP:=PCStop.FindPrevRange(Ptr,P_); // Ближайшая сверху старая позиция PC
            if (PP<0) or (Ptr-PP>256) then PP:=Ptr-1
              else PP:=aDisMore(PP,Ptr);
          End
        else PP:=aDisMore(P_,Ptr);
      End;
    if PP<0 then Result:=0
      else Result:=PP;
  End;
Begin
  Pos:=CurrentLine;
  if Pos<0 then
    Begin CurrentLine:=0; Exit; End;
  // Go up
  For I:=Pos-1 downto 0 do
    Begin
      Ptr:=Integer(Viewer.Items.Objects[I]);
      if Ptr<>High(Integer) then
        Begin CurrentLine:=I; Exit; End;
    End;
  // Scroll up
  if TopAddr=0 then Exit;  // On TopAddr memory
  TopAddr:=aGetPrev;       // Select prev pos
  Ptr:=TopAddr;
  For I:=0 to Viewer.Items.Count-1 do // Find first data line (not debug)
    Begin
      Ptr:=Integer(Viewer.Items.Objects[I]);
      if Ptr<>High(Integer) then
        Begin CurrentLine:=I; Exit; End;
    End;
End;

Procedure TDisAsm.GoDown;
Var
  I,Ptr,Pos,Size : integer;
  Function  aCheckStop : integer;
  Var J : integer;
  Begin
    For J:=1 to Size do
      if ViewStop.Checked(Ptr+J) then
        Begin
          Result:=Ptr+J;
          Exit;
        End;
    ViewStop.Add(Ptr,Size);
    Result:=Ptr+Size;
  End;
Begin
  Pos:=CurrentLine;
  if Pos<0 then
    Begin CurrentLine:=0; Exit; End;
  // Go down
  For I:=Pos+1 to Viewer.Items.Count-1 do
    Begin
      Ptr:=Integer(Viewer.Items.Objects[I]);
      if Ptr<>High(Integer) then
        Begin CurrentLine:=I; Exit; End;
    End;
  // Scroll down
  if TopAddr=Current then Exit;  // On bottom memory
  if ViewStop.Checked(TopAddr) then TopAddr:=TopAddr+GetInstrSize(TopAddr) // Change TopAddr
    else TopAddr:=TopAddr+1;
  Ptr:=TopAddr; // Check ViewStop
  For I:=0 to Viewer.Items.Count-1 do
    Begin
      Size:=GetInstrSize(Ptr);
      if Ptr>PC then Ptr:=aCheckStop
       else
         if ViewStop.Checked(Ptr) then Ptr:=Ptr+Size else Inc(Ptr);
    End;
  For I:=Viewer.Items.Count-1 downto 0 do// Find last data line(not debug)
    Begin
      Ptr:=Integer(Viewer.Items.Objects[I]);
      if Ptr<>High(Integer) then
        Begin CurrentLine:=I; Exit; End;
    End;
End;

Procedure TDisAsm.ViewerKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  Case Key of
    vk_Up     : GoUp;
    vk_Down   : GoDown;
    vk_Left   : FHorScroll.Position:=FHorScroll.Position-1;
    vk_Right  : FHorScroll.Position:=FHorScroll.Position+1;
    else Exit;
  End;
  Key:=0;
end;

Procedure  TDisAsm.ViewerMouseDown(Sender : TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
Begin

End;

Procedure TDisAsm.SetLine(Index : integer; S : string; Ptr : integer);
Begin
  With Viewer.Items do
    Begin
      While Count<Index do Add('');
      Delete(Index); InsertObject(Index,S,Pointer(Ptr));
    End;
End;

Procedure TDisAsm.Rebuild;
Var
  H,I,Ptr,Size : integer;
  DebugText,LabelText,AsmText : string;
  Function SetStrLen(S : string; Len : integer) : string;
  Begin
    While Length(S)<Len do S:=S+' ';
    Result:=Copy(S,1,Len);
  End;
  Function GetCodeStr : string;
  Var I : integer;
  Begin
    Result:='';
    For I:=0 to Size-1 do Result:=Result+IntToHex(Data[Ptr+I],2);
  End;
  Function  AddDebugLine(Limit,Index : integer; DebugText : string) : integer;
  Var I : integer;
  Begin
    Result:=0;
    if Length(DebugText)=0 then Exit;
    Repeat
      Inc(Result);
      I:=Pos(#13,DebugText);
      if I>0 then
        if Length(DebugText)>I then
          if DebugText[I+1]=#10 then
            Begin
              if Index<Limit then
                SetLine(Index,' '+Copy(DebugText,1,I-1),High(Integer));
              Inc(Index);
              DebugText:=Copy(DebugText,I+2,High(Integer));
              Continue;
            End;
      if Index<Limit then
        SetLine(Index,' '+DebugText,High(Integer));
      Break;
    Until Length(DebugText)=0;
  End;
  Function  AddAsmLine(Limit,Index : integer; Ptr : integer; LabelText,AsmText : string; Size : integer) : integer;
  Var
    I : integer;
    F : boolean;
    Procedure OutText(S : string);
    Var
      SS  : string[2];
      SPC : string;
    Begin
      if FieldPC=0 then SS:='' else SS:=': ';
      if Index<Limit then
        if F then
          Begin
            if PCHex then SPC:=IntToHex(Ptr,FieldPC)
              else
                Begin
                  SPC:=IntToStr(Ptr);
                  While Length(SPC)<FieldPC do SPC:='0'+SPC;
                  SPC:=SetStrLen(SPC,FieldPC);
                End;
            SetLine(Index,
              SPC+SS+
              SetStrLen(LabelText,FieldSymbol)+
              SetStrLen(GetCodeStr,FieldData)+S,Ptr)
          End
        else
          SetLine(Index,SetStrLen('',FieldPC+FieldSymbol+FieldData)+S,High(Integer));
      F:=False;
    End;
  Begin
    Result:=0; F:=True;
    Repeat
      Inc(Result);
      I:=Pos(#13,AsmText);
      if I>0 then
        if Length(AsmText)>I then
          if AsmText[I+1]=#10 then
            Begin
              OutText(Copy(AsmText,1,I-1));
              Inc(Index);
              AsmText:=Copy(AsmText,I+2,High(Integer));
              Continue;
            End;
      OutText(AsmText);
      Break;
    Until Length(AsmText)=0;
  End;
  Procedure DrawLinePoint(Pos : integer; S : TLineState);
  Var
    W,H : integer;
  Begin
    if S=lsNormal then Exit;
    Pos:=Pos*Viewer.ItemHeight;
    H:=Viewer.ItemHeight div 2+Pos;
    W:=FImage.Width div 4;
    With FImage.Canvas do
      Begin
        Pen.Color:=clBlack;
        Brush.Color:=clRed;
        Ellipse(W-2,H-2,W+4,H+4);
      End;
  End;
  Procedure DrawArrow(Pos : integer);
  Var
    W,H : integer;
  Begin
    Pos:=Pos*Viewer.ItemHeight;
    H:=Viewer.ItemHeight div 2+Pos;
    W:=FImage.Width div 2 +2;
    With FImage.Canvas do
      Begin
        Pen.Color:=clBlack;
        Brush.Color:=clLime;
        Polygon([
          Point(W,H-2),Point(W+3,H-2),Point(W+3,H-5),
          Point(W+8,H),
          Point(W+3,H+5),Point(W+3,H+2),Point(W,H+2)]);
        Pen.Color:=clYellow;
        PolyLine([Point(W+1,H+1),Point(W+1,H-1),Point(W+4,H-1),
          Point(W+4,H-3),Point(W+7,H)]);
      End;
  End;
Begin
{  if Not FFirstShow and Assigned(FOnGetInstrSize)then
    Begin
      ViewStop.Clear;
      Current:=Current;
      FFirstShow:=True;
    End;}
  FImage.Canvas.Brush.Color:=clBtnFace;
  FImage.Canvas.FillRect(FImage.Canvas.ClipRect);

  I:=0;
  H:=(Viewer.Height div Viewer.ItemHeight)-1;
  Ptr:=TopAddr;
  Viewer.Items.Clear;
  SetLength(DebugText,255);
  SetLength(LabelText,255);
  SetLength(AsmText,255);
  While I<H do
    Begin
      if Ptr>=DataSize then Break;
      if ViewStop.Checked(Ptr) then
        DisAsm(Ptr,DebugText,LabelText,AsmText,Size)
      else
        Begin
          AsmText:=''; LabelText:=''; DebugText:='';
        End;
      Size:=GetInstrSize(Ptr);
      if Size=0 then Size:=1;
      I:=I+AddDebugLine(H,I,DebugText);
      if Ptr=PC then DrawArrow(I);
      DrawLinePoint(I,State[Ptr]);
      I:=I+AddAsmLine(H,I,Ptr,LabelText,AsmText,Size);
      Inc(Ptr,Size);
    End;
End;

Procedure   TDisAsm.NewUpdate;
Begin
  ViewStop.Clear;
  Current:=Current;
  Rebuild;
End;

end.
