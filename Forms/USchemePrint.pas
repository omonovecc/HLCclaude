unit USchemePrint;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, ExtCtrls, UImageWithScroll, UScheme, StdCtrls, Math
  , UHelp;

type
  TSchemePrintForm = class(TForm)
    PanelButtons: TPanel;
    PanelUp: TPanel;
    PanelCorner: TPanel;
    PanelHor: TPanel;
    ButtonPrint: TSpeedButton;
    LabelPage_: TLabel;
    LabelPage: TLabel;
    PanelWidth: TPanel;
    PanelLeft: TPanel;
    SplitterLeft: TSplitter;
    PanelRight: TPanel;
    SplitterRight: TSplitter;
    PanelVer: TPanel;
    PanelHeight: TPanel;
    SplitterTop: TSplitter;
    SplitterBottom: TSplitter;
    PanelTop: TPanel;
    PanelBottom: TPanel;
    PanelImage: TPanel;
    Image: TImage;
    PanelScroll: TPanel;
    Scroll: TScrollBar;
    CheckLandscape: TRadioButton;
    CheckPortrait: TRadioButton;
    LabelOrientation: TLabel;
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure FormReBounds(Sender: TObject);
    procedure CheckLandscapeClick(Sender: TObject);
    procedure CheckPortraitClick(Sender: TObject);
    procedure ButtonPrintClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    Bounds    : TRect;   { Отступы на листе принтера          }
    PrnSize   : TPoint;  { Размеры страницы принтера          }
    ImageSize : TPoint;  { Размер отображаемой страницы       }
    PageSize  : TPoint;  { Размер страницы в окне             }
    PicRect   : TRect;
    PicSize   : TPoint;  { Размер картинки в окне с отступами }
    Size      : TPoint;  { Размеры окна                       }
    FImage    : TImageWithScroll;
    FPage     : integer; { Текущая страница }
    FCount    : integer; { Кол-во страниц   }
    SrcSize,DstSize : TPoint;
    Function  HandleEvent(var Message: TMessage) : boolean;
  public
    { Public declarations }
    Constructor Create_(aScheme : TScheme);
    Procedure   Print;
    Procedure   LoadPhrase;
  end;

var
  SchemePrintForm: TSchemePrintForm;

implementation

{$R *.DFM}
Uses
  uDesktop,
  UMain, Printers, USystem, UMath, Phrase, ULanguage, UCMConsts;

Constructor TSchemePrintForm.Create_(aScheme : TScheme);
Var R : TRect;
Begin
  Create(nil);
  LoadPhrase;
  { Draw all picture }
  FImage:=TImageWithScroll.Create(nil);
  R:=aScheme.Bounds;
  FImage.Picture:=nil;
  FImage.Width :=R.Right;
  FImage.Height:=R.Bottom;
  aScheme.Draw(FImage,Palette);
  Bounds:=Rect(30,30,30,30);
  Printer.Orientation:=poLandscape;
  PrnSize:=Point(Printer.PageWidth,Printer.PageHeight);
  FormResize(nil);
  ShowWindow(Self);
  Application.HookMainWindow(HandleEvent);
End;

Procedure   TSchemePrintForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phPrintViewForm);
  LabelPage_      .Caption:=Ph(phpvPage       )+' :';
  LabelOrientation.Caption:=Ph(phpvOrientation)+' :';
  CheckLandscape  .Caption:=Ph(phpvLandscape  );
  CheckPortrait   .Caption:=Ph(phpvPortrait   );
  ButtonPrint     .Hint   :=Ph(phpvPrint      );
  LabelPage       .Left:=
    LabelPage_.Left+LabelPage_.Canvas.TextWidth(LabelPage_.Caption)+5;
  LabelOrientation.Left:=
    CheckLandScape.Left-LabelOrientation.Canvas.TextWidth(
      LabelOrientation.Caption)-5;
End;

Procedure   TSchemePrintForm.Print;
Begin
  if CheckLandscape.Checked then Printer.Orientation:=poLandscape
    else Printer.Orientation:=poPortrait;
  Printer.BeginDoc;
  try
    Printer.NewPage;
    StretchBlt(Printer.Canvas.Handle,
      CalcRate(Bounds.Left,PageSize.X,PrnSize.X),
      CalcRate(Bounds.Top,PageSize.Y,PrnSize.Y),
      CalcRate(DstSize.X,PageSize.X,PrnSize.X),
      CalcRate(DstSize.Y,PageSize.Y,PrnSize.Y),
      FImage.Canvas.Handle,0,ImageSize.Y*(FPage-1),
      SrcSize.X,SrcSize.Y,
      SRCCOPY);
    Printer.EndDoc;
  except
    Printer.Abort; raise;
  End;
End;

procedure TSchemePrintForm.FormDestroy(Sender: TObject);
begin
  Application.UnhookMainWindow(HandleEvent);
  FImage.Free;
end;

Function  TSchemePrintForm.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

procedure TSchemePrintForm.FormResize(Sender: TObject);
begin
  try
    PrnSize:=Point(Printer.PageWidth,Printer.PageHeight);
    Size:=Point(Image.Width,Image.Height);
    PageSize:=Point(Size.X-15,Size.Y-15);
    PageSize.X:=CalcRate(PrnSize.X,PrnSize.Y,PageSize.Y);
    { Set hor parameters }
    PanelWidth.Width:=PageSize.X;
    PanelWidth.Left :=(PanelHor.Width-PanelWidth.Width-Scroll.Width) div 2;
    PanelLeft .Width:=Bounds.Left;
    PanelRight.Width:=Bounds.Right;

    { Set ver parameters }
    PanelHeight.Height:=PageSize.Y;
    PanelHeight.Top   :=(PanelVer.Height-PanelHeight.Height) div 2;
    PanelTop   .Height:=Bounds.Top;
    PanelBottom.Height:=Bounds.Bottom;

    Scroll.Width :=PanelScroll.Width;
    Scroll.Height:=PanelScroll.Height;

    Image.Picture:=nil;
    Paint;
  except
  End;
end;

procedure TSchemePrintForm.FormPaint(Sender: TObject);
Var
  R        : TRect;
begin
  if FImage=nil then exit;
  With Image.Canvas do
    Begin
      { Рисуем фон }
      Brush.Color:=clGray;
      FillRect(ClipRect);
      { Рисуем страницу }
      Pen.Color:=clBlack;
      Brush.Color:=clWhite;
      R.TopLeft:=Point(
        (Size.X-PageSize.X) div 2,(Size.Y-PageSize.Y) div 2);
      R.BottomRight:=Point(R.Left+PageSize.X,R.Top+PageSize.Y);
      MoveRect(R,4,4);
      Brush.Color:=clBlack;
      FillRect(R);
      MoveRect(R,-4,-4);
      PicRect.TopLeft:=R.TopLeft;
      GrowRect(R,1,1);
      Pen.Color:=clBlack;
      Brush.Color:=clWhite;
      Rectangle(R.Left,R.Top,R.Right,R.Bottom);

      { Подсчёт размеров картинки в окне }
      PicRect.Right :=PicRect.Left  +PageSize.X;
      PicRect.Bottom:=PicRect.Top   +PageSize.Y;
      PicRect.Left  :=PicRect.Left  +Bounds.Left;
      PicRect.Right :=PicRect.Right -Bounds.Right;
      PicRect.Top   :=PicRect.Top   +Bounds.Top;
      PicRect.Bottom:=PicRect.Bottom-Bounds.Bottom;
      PicSize:=Point(PicRect.Right-PicRect.Left,PicRect.Bottom-PicRect.Top);
      { Размер печатаемой области }
      ImageSize:=Point(
        FImage.Width,
        CalcRate(FImage.Width,PicSize.X,PicSize.Y));
      { Установим параметры страницы }
      FCount:=(FImage.Height div ImageSize.Y)+1;
      FPage:=Max(1,Min(FPage,FCount));
      LabelPage.Caption:=IntToStr(FPage)+'/'+IntToStr(FCount);
      Scroll.Max:=FCount;
      Scroll.Position:=FPage;
      { Реальный размер откуда печатаем }
      SrcSize:=Point(
        Min(FImage.Width,ImageSize.X),
        Min(FImage.Height-ImageSize.Y*(FPage-1),ImageSize.Y));
      { Реальный размер куда печатаем }
      DstSize:=Point(
        CalcRate(SrcSize.X,ImageSize.X,PicSize.X),
        CalcRate(SrcSize.Y,ImageSize.Y,PicSize.Y));
      { Вывод }
      StretchBlt(Image.Canvas.Handle,PicRect.Left,PicRect.Top,
        DstSize.X,DstSize.Y,
        FImage.Canvas.Handle,0,ImageSize.Y*(FPage-1),
        SrcSize.X,SrcSize.Y,
        SRCCOPY);
    End;
end;

procedure TSchemePrintForm.FormReBounds(Sender: TObject);
Begin
  if Sender=PanelLeft then
     if PanelLeft.Width+PanelRight.Width+10>PanelWidth.Width then
       PanelLeft.Height:=PanelWidth.Width-PanelRight.Width-10;
  if Sender=PanelRight then
     if PanelLeft.Width+PanelRight.Width+10>PanelWidth.Width then
       PanelRight.Height:=PanelWidth.Width-PanelLeft.Width-10;
  if Sender=PanelTop then
     if PanelTop.Height+PanelBottom.Height+10>PanelHeight.Height then
       PanelTop.Height:=PanelHeight.Height-PanelBottom.Height-10;
  if Sender=PanelBottom then
     if PanelTop.Height+PanelBottom.Height+10>PanelHeight.Height then
       PanelBottom.Height:=PanelHeight.Height-PanelTop.Height-10;
  Bounds.Left  :=PanelLeft  .Width;
  Bounds.Right :=PanelRight .Width;
  Bounds.Top   :=PanelTop   .Height;
  Bounds.Bottom:=PanelBottom.Height;
  FormPaint(nil);
End;

procedure TSchemePrintForm.CheckLandscapeClick(Sender: TObject);
Var I : integer;
begin
  I:=Bounds.Top;
  Bounds.Top:=Bounds.Right;
  Bounds.Right:=Bounds.Bottom;
  Bounds.Bottom:=Bounds.Left;
  Bounds.Left:=I;
  Printer.Orientation:=poLandscape;
  FormResize(nil);
end;

procedure TSchemePrintForm.CheckPortraitClick(Sender: TObject);
Var I : integer;
begin
  I:=Bounds.Top;
  Bounds.Top:=Bounds.Left;
  Bounds.Left:=Bounds.Bottom;
  Bounds.Bottom:=Bounds.Right;
  Bounds.Right:=I;
  Printer.Orientation:=poPortrait;
  FormResize(nil);
end;

procedure TSchemePrintForm.ButtonPrintClick(Sender: TObject);
begin
  Print;
end;

function TSchemePrintForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

end.
