unit UPassword;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TPasswordForm = class(TForm)
    EditPassword: TEdit;
    LabelPassword: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
  private
    { Private declarations }
  public
    Constructor Create_(Password : string);
  end;

var
  PasswordForm: TPasswordForm;

implementation

{$R *.DFM}
Uses
  USystem, ULanguage, Phrase;

Constructor TPasswordForm.Create_;
Begin
  Create(nil);
  Caption:=Ph(phPasswordForm);
  LabelPassword.Caption:=Ph(phpfPassword);
  ButtonOk     .Caption:=Ph(phOk    );
  ButtonCancel .Caption:=Ph(phCancel);

  EditPassword.Text:='';
  if ShowModal<>mrOk then Abort;
  if (UpperCase(EditPassword.Text)<>UpperCase(Password)) then
    Begin
      ErrorBox(Ph(phpfPasswordIncorrect),0); Abort;
    End;
End;

end.
