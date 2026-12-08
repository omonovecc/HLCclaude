unit Viewer;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ImgList, Buttons;

type
  TCards = array[0..51] of byte;

  TFormViewer = class(TForm)
    Image: TImage;
    PanelButton: TPanel;
    ImageList: TImageList;
    ImageListMast: TImageList;
    LabelBonus_: TLabel;
    LabelBonus: TLabel;
    LabelRate_: TLabel;
    LabelRate: TLabel;
    ButtonInc: TSpeedButton;
    ButtonDec: TSpeedButton;
    ButtonGet: TSpeedButton;
    ButtonPass: TSpeedButton;
    ButtonStart: TSpeedButton;
    ButtonInsert: TSpeedButton;
    procedure FormCreate(Sender: TObject);
    procedure ButtonGetClick(Sender: TObject);
  private
    { Private declarations }
    FCCount,FPCount : integer;
    FCCards,FPCards : TCards;
    FShowAll        : boolean;
    Procedure SetShowAll(F : boolean);
  public
    { Public declarations }
    Buttons        : array[0..5] of char;
    Bonus,Rate     : integer;
    Lock           : boolean;
    Finish         : boolean;
    PSum,CSum      : integer;
    PWin,CWin      : boolean;

    property    ShowAll : boolean read FShowAll write SetShowAll;
    Procedure   Reset;
    Function    PushCard(CP : boolean; Card : byte) : boolean;

    Procedure   Draw;
  end;

var
  FormViewer: TFormViewer;

implementation

{$R *.DFM}
Var
  cMastPos : array[0..14] of TPoint;
  cMastMask : array[0..10] of integer;

Procedure   TFormViewer.SetShowAll(F : boolean);
begin
  if F then FShowAll:=True;
end;

Procedure   TFormViewer.Reset;
begin
  FCCount:=0;
  FPCount:=0;
  Finish:=False;
  PWin:=False;
  CWin:=False;
  FShowAll:=True;
  Draw;
end;

Function    TFormViewer.PushCard(CP : boolean; Card : byte) : boolean;
var I : integer;
begin
  Result:=False;
  For I:=0 to FPCount-1 do
    Result:=Result or (FPCards[I]=Card);
  For I:=0 to FCCount-1 do
    Result:=Result or (FCCards[I]=Card);
  if CP then
    begin FPCards[FPCount]:=Card; Inc(FPCount); end
  else
    begin FCCards[FCCount]:=Card; Inc(FCCount); end;
  Draw;
end;

Procedure   TFormViewer.Draw;
var
  C,CC : TCanvas;
  BM,BMM : TBitmap;
  Procedure aDraw(Var Cs : TCards; Count,From : integer; View : boolean);
  var
    X,Y,I,M,V,J,JJ : integer;
  begin
    X:=20; Y:=From;
    For I:=0 to Count-1 do
      begin
        M:=Cs[I];
        V:=M and $F;
        M:=M shr 4;
        if (M=0) or (M=1) then CC.Pen.Color:=clRed else CC.Pen.Color:=clBlack;
        CC.Font.Color:=CC.Pen.Color;
        if (V>1) and (V<11) then
          begin
            ImageList.GetBitmap(16,BM);
            if V=10 then
              begin
                CC.TextOut(1,3,IntToStr(V));
                CC.TextOut(58,80,IntToStr(V));
              end
            else
              begin
                CC.TextOut(3,3,IntToStr(V));
                CC.TextOut(61,80,IntToStr(V));
              end;

            BMM.Height:=0; BMM.Width:=0;
            ImageListMast.GetBitmap(M,BMM);

            JJ:=1;
            For J:=0 to 14 do
              begin
                if cMastMask[V-2] and JJ <> 0 then
                  BitBlt(BM.Canvas.Handle,cMastPos[J].X,cMastPos[J].Y,15,15,BMM.Canvas.Handle,0,0,SRCCOPY);
                JJ:=JJ shl 1;
              end;

            BMM.Height:=0; BMM.Width:=0;
            ImageList.GetBitmap(M*4,BMM);
            BitBlt(BM.Canvas.Handle, 2,18,10,10,BMM.Canvas.Handle, 2,18,SRCCOPY);
            BitBlt(BM.Canvas.Handle,59,68,10,10,BMM.Canvas.Handle,59,68,SRCCOPY);
          end else
        if (V>11) and (V<16) then
          begin
            BM.FreeImage;
            ImageList.GetBitmap((V-12)+M*4,BM);
          end
        else V:=0;
        if V>0 then
          BitBlt(C.Handle,X,Y,71,96,CC.Handle,0,0,SRCCOPY);
        Inc(X,20);
      end;
  end;
begin
  if Lock then Exit;

  LabelBonus.Caption:=IntToStr(Bonus);
  LabelRate .Caption:=IntToStr(Rate);

  C:=Image.Canvas;
  C.Brush.Color:=clGreen; C.Brush.Style:=bsSolid;
  C.FillRect(C.ClipRect);

  BM:=nil; BMM:=nil;
  try
    BM:=TBitmap.Create; BMM:=TBitmap.Create;
    CC:=BM.Canvas;
    CC.Font.Name:='Small Fonts';
    CC.Font.Height:=11;
    CC.Font.Style:=[fsBold];

    C.Font.Name:='Arial';
    C.Font.Style:=[fsBold];
    C.Font.Height:=21;
    C.Font.Color:=clYellow;

    if (FCCount>0) then
      begin
        if PWin then C.TextOut(120,0,'Win')
          else
        if CWin then C.TextOut(120,130,'Win');
        C.TextOut(50,260,'Press Start button'); 
      end else
    if FPCount=0 then
      C.TextOut(50,260,'Press Start button');

    if FPCount>0 then
      begin
        C.TextOut(20,0,IntToStr(PSum));
        aDraw(FPCards,FPCount,20 ,True);
      end;
    if FCCount>0 then
      begin
        C.TextOut(20,130,IntToStr(CSum));
        aDraw(FCCards,FCCount,150,ShowAll);
      end;
  finally
    BM.Free; BMM.Free;
  end;
end;

procedure TFormViewer.FormCreate(Sender: TObject);
begin
  FillChar(Buttons,SizeOf(Buttons),'0');
  Draw;
end;

Procedure Init;
begin
  cMastPos[ 0].X:=14;            cMastPos[ 0].Y:=6;
  cMastPos[ 1].X:=29;            cMastPos[ 1].Y:=cMastPos[0].Y;
  cMastPos[ 2].X:=43;            cMastPos[ 2].Y:=cMastPos[0].Y;
  cMastPos[ 3].X:=cMastPos[1].X; cMastPos[ 3].Y:=cMastPos[0].Y+11;
  cMastPos[ 4].X:=cMastPos[0].X; cMastPos[ 4].Y:=cMastPos[0].Y+22;
  cMastPos[ 6].X:=cMastPos[0].X; cMastPos[ 6].Y:=cMastPos[4].Y+11;
  cMastPos[ 9].X:=cMastPos[0].X; cMastPos[ 9].Y:=cMastPos[4].Y+22;
  cMastPos[11].X:=cMastPos[1].X; cMastPos[11].Y:=cMastPos[9].Y+11;
  cMastPos[12].X:=cMastPos[0].X; cMastPos[12].Y:=cMastPos[9].Y+22;

  cMastPos[ 5].X:=cMastPos[2].X; cMastPos[ 5].Y:=cMastPos[4].Y;
  cMastPos[ 7].X:=cMastPos[1].X; cMastPos[ 7].Y:=cMastPos[6].Y;
  cMastPos[ 8].X:=cMastPos[2].X; cMastPos[ 8].Y:=cMastPos[6].Y;
  cMastPos[10].X:=cMastPos[2].X; cMastPos[10].Y:=cMastPos[9].Y;
  cMastPos[13].X:=cMastPos[1].X; cMastPos[13].Y:=cMastPos[12].Y;
  cMastPos[14].X:=cMastPos[2].X; cMastPos[14].Y:=cMastPos[12].Y;

  cMastMask[0]:=$2 + $2000;                                               // 2
  cMastMask[1]:=$2 + $80 + $2000;                                         // 3
  cMastMask[2]:=$1 + $4 + $1000 + $4000;                                  // 4
  cMastMask[3]:=$1 + $4 + $1000 + $4000 + $80;                            // 5
  cMastMask[4]:=$1 + $4 + $40 + $100 + $1000 + $4000;                     // 6
  cMastMask[5]:=$1 + $4 + $40 + $100 + $1000 + $4000 + $8;                // 7
  cMastMask[6]:=$1 + $4 + $10 + $20 + $200 + $400 + $1000 + $4000;        // 8
  cMastMask[7]:=$1 + $4 + $10 + $20 + $200 + $400 + $1000 + $4000 + $80;  // 9
  cMastMask[8]:=$1 + $4 + $10 + $20 + $200 + $400 + $1000 + $4000 + $8+$800; // 10
end;

procedure TFormViewer.ButtonGetClick(Sender: TObject);
begin
  Buttons[TSpeedButton(Sender).Tag]:='1';
end;

Initialization
  Init;
end.
