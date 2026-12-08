unit uTest1;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ImgList, ComCtrls, ToolWin;

type
  TForm3 = class(TForm)
    ToolBar1: TToolBar;
    ToolButton1: TToolButton;
    ToolButton2: TToolButton;
    ToolButton3: TToolButton;
    ToolButton4: TToolButton;
    ToolButton5: TToolButton;
    ToolButton6: TToolButton;
    ToolButton7: TToolButton;
    ToolButton8: TToolButton;
    ToolButton9: TToolButton;
    ToolButton10: TToolButton;
    ToolButton11: TToolButton;
    ToolButton12: TToolButton;
    ToolButton13: TToolButton;
    ToolButton14: TToolButton;
    ToolButton15: TToolButton;
    ToolButton16: TToolButton;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form3: TForm3;

implementation

{$R *.DFM}
uses
  uVCLExt;

procedure TForm3.FormCreate(Sender: TObject);
var
  Img : TImageListNamed;
begin
  Img := TImageListNamed.Create(17,17);
  ToolBar1.Images:=Img.Images;

  Img.AddImage('MEMORY','DISABLE',  cmBlackness);
  Img.AddImage('MEMORY','DISABLE',  cmDstInvert);
  Img.AddImage('MEMORY','DISABLE',  cmMergeCopy);
  Img.AddImage('MEMORY','DISABLE',  cmMergePaint);
  Img.AddImage('MEMORY','DISABLE',  cmNotSrcCopy);
  Img.AddImage('MEMORY','DISABLE',  cmNotSrcErase);
  Img.AddImage('MEMORY','DISABLE',  cmPatCopy);
  Img.AddImage('MEMORY','DISABLE',  cmPatInvert);
  Img.AddImage('MEMORY','DISABLE',  cmPatPaint);
  Img.AddImage('MEMORY','DISABLE',  cmSrcAnd);
  Img.AddImage('MEMORY','DISABLE',  cmSrcCopy);
  Img.AddImage('MEMORY','DISABLE',  cmSrcErase);
  Img.AddImage('MEMORY','DISABLE',  cmSrcInvert);
  Img.AddImage('MEMORY','DISABLE',  cmSrcPaint);
  Img.AddImage('MEMORY','DISABLE',  cmWhiteness);

  Show;
end;

end.
