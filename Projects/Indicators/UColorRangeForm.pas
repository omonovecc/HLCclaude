unit UColorRangeForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, UIndicators, uHIComps;

type
  TFormColorRange = class(TForm)
    EditFrom_: TEdit;
    EditFrom: TUpDown;
    LabelColor: TLabel;
    ButtonCancel: TButton;
    ButtonOk: TButton;
    LabelFrom: TLabel;
    EditTo_: TEdit;
    EditTo: TUpDown;
    LabelTo: TLabel;
    Color: TEditColor;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Language : string; Data : TIData);
  end;

var
  FormColorRange: TFormColorRange;

implementation

{$R *.DFM}
Constructor TFormColorRange.Create_(Language : string; Data : TIData);
var I,I1,I2 : integer;
begin
  Create(nil);
  if CompareText(Language,'russian')=0 then
    begin
                       Caption:='Цвет диапазона';
      LabelTo         .Caption:='От';
      LabelFrom       .Caption:='До';
      LabelColor      .Caption:='Цвет';
      ButtonCancel    .Caption:='Отмена';
    end;
  if ShowModal=mrOk then
    begin
      I1:=EditFrom.Position; if I1>Data.CountColors then I1:=Data.CountColors;
      I2:=EditTo  .Position; if I2>Data.CountColors then I2:=Data.CountColors;
      For I:=I1 to I2 do
        TColor(Data.Colors.List[I-1]):=Color.ColorValue;
    end;
end;

end.
