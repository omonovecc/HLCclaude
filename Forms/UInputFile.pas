unit UInputFile;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Mask, ExtCtrls, uHIComps;

type
  TFormInputFile = class(TForm)
    LabelValue: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    EditValue: TEditFileName;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(aCaption,aLabel : string; Var Value : string);
  end;

var
  FormInputFile: TFormInputFile;

Function  InputFile(const S : string) : string;

implementation

{$R *.DFM}
Uses
  SystemPlus, Phrase, ULanguage, Keys;

Constructor TFormInputFile.Create_(aCaption,aLabel : string; Var Value : string);
Begin
  Create(nil);
               Caption:=aCaption;
  LabelValue  .Caption:=aLabel;
  ButtonOk    .Caption:=Ph(phOk);
  ButtonCancel.Caption:=Ph(phCancel);
  EditValue.Text:=Value;
  if ShowModal<>mrOk then Abort;
  Value:=EditValue.Text;
End;

Function  InputFile(const S : string) : string;
Begin
  Result:=S;
  TFormInputFile.Create_(Ph(phivInput),Ph(phivValue),Result).Release;
End;

End.
