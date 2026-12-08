unit UMemoEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ExtCtrls;

type
  TMemoEditorForm = class(TForm)
    Panel: TPanel;
    ButtonPanel: TPanel;
    Memo: TMemo;
    ButtonOk: TBitBtn;
    ButtonCancel: TBitBtn;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Var aText : string);
    Procedure LoadPhrase;
  end;

var
  MemoEditorForm: TMemoEditorForm;

Function InputMemo(S : string) : string;

implementation

{$R *.DFM}
Uses
  Phrase, ULanguage;

Function InputMemo(S : string) : string;
Begin
  TMemoEditorForm.Create_(S).Release;
  Result:=S;
End;

Constructor TMemoEditorForm.Create_(Var aText : string);
Begin
  Create(nil);
  Memo.Lines.Text:=aText;
  if ShowModal=mrCancel then Abort;
  aText:=Memo.Lines.Text;
End;

procedure TMemoEditorForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
end;

Procedure TMemoEditorForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phMemoEditorForm);
  ButtonOk    .Caption:=Ph(phOk    );
  ButtonCancel.Caption:=Ph(phCancel);
End;

end.
