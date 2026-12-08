unit UPrintImage;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  {RxGIF, }QuickRpt, Qrctrls, ExtCtrls, StdCtrls, QRPrntr;

type
  TForm2 = class(TForm)
    QuickRep1: TQuickRep;
    PanelTop: TPanel;
    GroupBox1: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    QRImage1: TQRImage;
    Panel1: TPanel;
    procedure Image1MouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Form2: TForm2;

implementation

{$R *.DFM}

procedure TForm2.Image1MouseMove(Sender: TObject; Shift: TShiftState; X,
  Y: Integer);
begin
  Caption:=IntToStr(X)+' '+IntToStr(Y);
end;

procedure TForm2.FormCreate(Sender: TObject);
begin
  abort;
end;

end.
