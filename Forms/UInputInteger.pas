unit UInputInteger;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin;

type
  TFormInputInteger = class(TForm)
    LabelValue: TLabel;
    EditValue: TSpinEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Var I : integer);
  end;

var
  FormInputInteger: TFormInputInteger;

Function InputInteger(I : integer) : integer;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase;

Function InputInteger(I : integer) : integer;
Begin
  TFormInputInteger.Create_(I).Release;
  Result:=I;
End;

Constructor TFormInputInteger.Create_(Var I : integer);
Begin
  Create(nil);
  EditValue.Value:=I;

  // Load phrase
  if IsLanguageLoaded then
    Begin
                   Caption:=Ph(phifInputValue);
      LabelValue  .Caption:=Ph(phifValue);
      ButtonOk    .Caption:=Ph(phOk);
      ButtonCancel.Caption:=Ph(phCancel);
    End;

  if ShowModal<>mrOk then Exit;

  try I:=EditValue.Value;
  except
  End;
End;

end.
