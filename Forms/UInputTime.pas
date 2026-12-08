unit UInputTime;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin, SpinLongEdit, EditDelay, USystem, SystemPlus;

type
  TFormInputTime = class(TForm)
    EditDelay: TEditDelay;
    LabelName: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    procedure EditDelayKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(aCaption,aLabel : string; Var Value : TTime);
  end;

var
  FormInputTime: TFormInputTime;

Function InputTime(Name : string; T : TTime) : TTime;

implementation

Uses
  ULanguage, Phrase;

{$R *.DFM}
Constructor TFormInputTime.Create_(aCaption,aLabel : string; Var Value : TTime);
Begin
  Create(nil);
               Caption:=aCaption;
  LabelName   .Caption:=aLabel;
  ButtonOk    .Caption:=Ph(phOk);
  ButtonCancel.Caption:=Ph(phCancel);
  EditDelay.DelayFull:=Value;

  if ShowModal<>mrOk then Abort;

  Value:=EditDelay.Delay;
End;

Function InputTime(Name : string; T : TTime) : TTime;
Begin
  TFormInputTime.Create_(Ph(phivInput),Name,T).Release;
  Result:=T;
End;

procedure TFormInputTime.EditDelayKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  Case Key of
    13 : Begin ModalResult:=mrOk; Key:=35; End;
    27 : Begin ModalResult:=mrCancel; Key:=35; End;
  End;
end;

end.
