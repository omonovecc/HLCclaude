unit UColorDialog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ColorGrd, ExtCtrls;

type
  TColorDialogForm = class(TForm)
    Panel: TPanel;
    ColorGrid: TColorGrid;
    procedure ColorGridMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
  private
    { Private declarations }
    Function GetColor : TColor;
  public
    { Public declarations }
    property Color : TColor read GetColor;
    Constructor Create_(X,Y : integer; Var C : TColor);
  end;

var
  ColorDialogForm: TColorDialogForm;

implementation

{$R *.DFM}
Uses
  USystem;

procedure TColorDialogForm.ColorGridMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then ModalResult:=mrOk
    else ModalResult:=mrCancel;
end;

procedure TColorDialogForm.FormCreate(Sender: TObject);
begin
  Width:=ColorGrid.Width+3; Height:=ColorGrid.Height+3;
end;

procedure TColorDialogForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=27 then ModalResult:=mrCancel;
end;

Function TColorDialogForm.GetColor : TColor;
Begin
  Result:=IndexToColor(ColorGrid.ForegroundIndex);
End;

Constructor TColorDialogForm.Create_(X,Y : integer; Var C : TColor);
Begin
  Create(nil);
  Left:=X; Top:=Y;
  if ShowModal<>mrOk then Abort;
  C:=Color;
End;

end.
