unit UEnterPassword;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls;

type
  TEnterPasswordForm = class(TForm)
    EditPassword: TEdit;
    LabelPassword: TLabel;
    EditRePassword: TEdit;
    LabelRePassword: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    procedure EditPasswordKeyPress(Sender: TObject; var Key: Char);
    procedure ButtonOkClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Var S : string);
  end;

var
  EnterPasswordForm: TEnterPasswordForm;

implementation

{$R *.DFM}
Uses
  USystem, ULanguage, Phrase;

Constructor TEnterPasswordForm.Create_(Var S : string);
Begin
  Create(nil);
  Caption:=Ph(phEnterPasswordForm);
  LabelPassword          .Caption:=Ph(phepPassword        );
  LabelRePassword        .Caption:=Ph(phepRePassword      );
  ButtonOk    .Caption:=Ph(phOk    );
  ButtonCancel.Caption:=Ph(phCancel);

  EditPassword.Text:='';
  EditRePassword.Text:='';
  ActiveControl:=EditPassword;

  if ShowModal<>mrOk then Abort;
  S:=UpperCase(EditPassword.Text);
End;

procedure TEnterPasswordForm.EditPasswordKeyPress(Sender: TObject;
  var Key: Char);
begin
  if Key=#13 then Next;
end;

procedure TEnterPasswordForm.ButtonOkClick(Sender: TObject);
begin
  if EditPassword.Text<>EditRePassword.Text then
    Begin
      ErrorBox(Ph(phepIncorectPassword),0);
      ModalResult:=mrNone;
    End;
end;

end.
