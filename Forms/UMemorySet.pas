unit UMemorySet;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, UExtDesigner, IntTypes;

Type
  TMemorySet = record
    SType    : TMemoryInitType;
    Constant : integer;
  End;

  TFormMemorySetEdit = class(TForm)
    GroupSetType: TGroupBox;
    CheckRandom: TRadioButton;
    CheckByte: TRadioButton;
    CheckWord: TRadioButton;
    CheckDWord: TRadioButton;
    LabelValue: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    EditSystem: TComboBox;
    EditValue: TEdit;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Var MS : TMemorySet);
    Procedure   SetData(MS : TMemorySet);
    Procedure   GetData(Var MS : TMemorySet);
    Procedure   LoadPhrase;
  end;

var
  FormMemorySetEdit: TFormMemorySetEdit;

Const
  msSystem : integer = 2;

implementation

{$R *.DFM}
Uses
  UMain,Phrase, ULanguage, SystemPlus;

Constructor TFormMemorySetEdit.Create_(Var MS : TMemorySet);
Begin
  Create(nil);
  SetData(MS);
//  ButtonOk.Enabled:=(ViewMode=vmEdit); 
  if ShowModal<>mrOk then Abort;
  GetData(MS);
End;

procedure TFormMemorySetEdit.FormCreate(Sender: TObject);
begin
  LoadPhrase;
end;

Procedure   TFormMemorySetEdit.SetData(MS : TMemorySet);
Begin
  CheckRandom.Checked:=(MS.SType=mtRandom);
  CheckByte  .Checked:=(MS.SType=mtByte  );
  CheckWord  .Checked:=(MS.SType=mtWord  );
  CheckDWord .Checked:=(MS.SType=mtDWord );
  EditSystem .Text   :=IntToStr(msSystem);
  EditValue.Text   :=SystemExchangeSilence(IntToStr(MS.Constant),10,msSystem);
End;

Procedure   TFormMemorySetEdit.GetData(Var MS : TMemorySet);
Begin
  if CheckRandom.Checked then MS.SType:=mtRandom
    else
  if CheckByte  .Checked then MS.SType:=mtByte
    else
  if CheckWord  .Checked then MS.SType:=mtWord
    else MS.SType:=mtDWord;
  try
    msSystem:=StrToInt(EditSystem.Text);
  except End;
  try
    MS.Constant:=StrToInt(SystemExchange(EditValue.Text,msSystem,10));
  except
    MessageDlg(Ph(phmsInvalidConstant),Dialogs.mtError,[mbOk],0);
    MS.Constant:=0;
  End;
End;

Procedure   TFormMemorySetEdit.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phmsTitle);
  GroupSetType.Caption:=Ph(phmsGroupSetType);
  CheckRandom .Caption:=Ph(phmsRandom      );
  LabelValue  .Caption:=Ph(phmsValue       );
  ButtonOk    .Caption:=Ph(phOk            );
  ButtonCancel.Caption:=Ph(phCancel        );
End;

end.
