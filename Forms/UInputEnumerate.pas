unit UInputEnumerate;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TFormInputEnumerate = class(TForm)
    LabelValue: TLabel;
    EditValue: TComboBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Var I : integer; Var S : string; List : string);
  end;

var
  FormInputEnumerate: TFormInputEnumerate;

Function InputEnumerateList(I : integer; List : TStringList) : integer;
Function InputEnumerate(I : integer; List : string) : integer;
Function InputStrFromList(S,List : string) : string;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase;

Function InputEnumerate(I : integer; List : string) : integer;
Begin
  TFormInputEnumerate.Create_(I,List,List).Release;
  Result:=I;
End;

Function InputEnumerateList(I : integer; List : TStringList) : integer;
Var S : string;
Begin
  TFormInputEnumerate.Create_(I,S,List.Text).Release;
  Result:=I;
End;

Function InputStrFromList(S,List : string) : string;
Var I : integer;
Begin
  I:=-2;
  TFormInputEnumerate.Create_(I,S,List).Release;
  Result:=S;
End;

Constructor TFormInputEnumerate.Create_(Var I : integer; Var S : string; List : string);
Begin
  Create(nil);
  if I=-2 then EditValue.Style:=csDropDown else EditValue.Style:=csDropDownList;
  EditValue.Items.Text:=List;
  if I=-2 then EditValue.Text:=S else EditValue.ItemIndex:=I;

  // Load phrase
  if IsLanguageLoaded then
    Begin
                   Caption:=Ph(phifInputValue);
      LabelValue  .Caption:=Ph(phifValue);
      ButtonOk    .Caption:=Ph(phOk);
      ButtonCancel.Caption:=Ph(phCancel);
    End;

  if ShowModal<>mrOk then Abort;

  I:=EditValue.ItemIndex;
  S:=EditValue.Text;
End;

end.
