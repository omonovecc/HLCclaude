unit UValueEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, Buttons, StdCtrls,
  UCorpus, UEnumerateType;

type
  TValueEditorForm = class(TForm)
    ButtonOk: TButton;
    ButtonCancel: TButton;
    LabelValue_: TLabel;
    ButtonParameters: TButton;
    EditList: TComboBox;
    EditValue: TEdit;
    procedure ButtonParameterClick(Sender: TObject);
    procedure EditValueChange(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    OT : TOutputType;
    Contact : TContact;
    Constructor Create_(aContact : TContact);
    Procedure   CheckData(Sender : TObject);
    Procedure   LoadPhrase;
    Procedure   CheckList;
  end;

var
  ValueEditorForm: TValueEditorForm;

implementation

{$R *.DFM}
Uses
  {$IFNDEF NoAndrew}
  ContactModel,
  {$ENDIF}
  SystemPlus, UOutputParameters, ULanguage, Phrase, UConsts;

Procedure   TValueEditorForm.LoadPhrase;
Begin
  { Load phrase }
  if Not IsLanguageLoaded then Exit;

  Caption:=Contact.Name+' - '+SystemToStr(OT.System)+' - '+IntToStr(Contact.Dimension)+' bit';
  LabelValue_      .Caption:=Ph(phveValue     );
  ButtonOK         .Caption:=Ph(phOk          );
  ButtonCancel     .Caption:=Ph(phCancel      );
  ButtonParameters .Caption:=Ph(phveParameters);
End;

Procedure   TValueEditorForm.CheckData(Sender : TObject);
Var
  S : string;
Begin
  // Если изменился элемент списка
  if Sender=EditList then
    Begin
      S:=OT.EnumType.ChangeBack(EditList.Text);
      S:=SystemExchange(S,2,OT.System);
      if S<>EditValue.Text then EditValue.Text:=S;
    End
  else
    // Если набрали новый символ
    if EditList.Enabled then
      Begin
        S:=SystemExchange(GetNormalValue(EditValue.Text),OT.System,2);
        S:=OT.EnumType.Change(S);
        if S<>EditList.Text then
          EditList.ItemIndex:=EditList.Items.IndexOf(S);
      End;
End;

Procedure   TValueEditorForm.CheckList;
Var
  SL : TStringList;
Begin
  EditList.Enabled:=Assigned(OT.EnumType);
  if Not EditList.Enabled then Exit;
  EditList.Clear;
  SL:=EnumTypeToStrList(OT.EnumType);
  try
    EditList.Items.AddStrings(SL);
  finally
    SL.Free;
  End;
End;

Constructor TValueEditorForm.Create_(aContact : TContact);
Var
  S  : string;
Begin
  Create(nil);
  Contact:=aContact;
  Contact.OutputType.Dimension:=Contact.Dimension;
  OT.Assign(Contact.OutputType);
  LoadPhrase;

  // Set data
  CheckList;
  if Length(Contact.NewValue)>0 then S:=Contact.NewValue
    else S:=Contact.Value;
  EditValue.Text:=OT.ConvertValue(S);
  EditList.Visible:=OT.EnumEnable;

  // Run window
  if ShowModal<>mrOk then Abort;

  // Read data
  S:=EditValue.Text;
  S:=OT.BackConvertValue(S);
  {$IFNDEF NoAndrew}
  if TContactModel(Contact.ContactModel).ValidValue(S) then
  {$ENDIF}
    Contact.NewValue:=S;
  Contact.OutputType.Assign(OT);
End;

procedure TValueEditorForm.ButtonParameterClick(Sender: TObject);
Var
  S : string;
begin
  S:=EditValue.Text;
  S:=OT.BackConvertValue(S);
  TOutputParametersForm.Create_(OT).Release;
  CheckList;
  EditValue.Text:=OT.Convert(S);
  LoadPhrase;
end;

procedure TValueEditorForm.EditValueChange(Sender: TObject);
begin
  CheckData(Sender);
end;

procedure TValueEditorForm.FormDestroy(Sender: TObject);
begin
  OT.Free;
end;

procedure TValueEditorForm.FormCreate(Sender: TObject);
begin
  OT:=TOutputType.Create;
end;

end.
