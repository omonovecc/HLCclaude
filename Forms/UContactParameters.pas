unit UContactParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, Spin, ExtCtrls, UCorpus, UExtDesigner, UHelp;

type
  TContactParametersForm = class(TForm)
    LabelName: TLabel;
    LabelDimension: TLabel;
    EditDimension: TSpinEdit;
    ComboBoxMType: TComboBox;
    ComboBoxCType: TComboBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    ButtonOutParameters: TButton;
	LabelCaption: TLabel;
    EditCaption: TEdit;
    CheckHideValue: TCheckBox;
    ComboBoxPType: TComboBox;
    EditName: TEdit;
    LabelModelType: TLabel;
    LabelInputType: TLabel;
    LabelPhysicalType: TLabel;
    CheckBox1: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure ButtonOutParametersClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure EditDimensionKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure EditCaptionChange(Sender: TObject);
    procedure LabelNameClick(Sender: TObject);
    procedure CheckBox1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    C : TContact;
    Scheme : boolean;
    Procedure LoadPhrase;
    Constructor Create_(aC : TContact; aRead,aScheme : boolean);
  end;

var
  ContactParametersForm: TContactParametersForm;

implementation

{$R *.DFM}
Uses
  UMain, ULanguage, Phrase, UOutputParameters, UConsts;

Const
  aData : record
    Caption,Name      : string;
    Dimension         : integer;
    MType,CType,PType : integer;
    HideValue         : boolean;
  End = (Caption:'PIN'; Name:'PIN'; MType:0; CType:0; PType:0; HideValue:False);

Constructor TContactParametersForm.Create_(aC : TContact; aRead,aScheme : boolean);
  Function aInvertMType(M : byte) : byte;
  Begin
    Result:=M;
	if aScheme then
	  if M=mtIn then Result:=mtOut
        else
	  if M=mtOut then Result:=mtIn;
  End;
Begin
  if Not Assigned(aC) then Abort;
  Create(nil);
  Scheme:=aScheme;
  EditName.Enabled := false;
//  ButtonOk.Enabled:=(ViewMode=vmEdit);

  C:=aC;
  if aRead then
    With C do
      Begin
        EditDimension.Value       :=Dimension;
        EditCaption.Text          :=Caption;
        EditName.Text             :=Name;
        ComboBoxMType.ItemIndex   :=aInvertMType(MType);
        ComboBoxCType.ItemIndex   :=CType;
        ComboBoxPType.ItemIndex   :=PType;
        CheckHideValue.Checked    :=SelfHideValue;
      End
  else
    With aData do
      Begin
        EditDimension.Value       :=Dimension;
        EditCaption.Text          :=Caption;
        if FAutoSetContactName then EditName.Text:=''
          else EditName.Text:=Name;
        ComboBoxMType.ItemIndex   :=aInvertMType(MType);
        ComboBoxCType.ItemIndex   :=CType;
        ComboBoxPType.ItemIndex   :=PType;
        CheckHideValue.Checked    :=HideValue;
      End;
  if ShowModal<>mrOk then Abort;
  if FAutoSetContactName then
    if Length(EditName.Text)=0 then EditName.Text:=EditCaption.Text;
  With aData do
    Begin
      Dimension:=EditDimension.Value;
      Name     :=EditName.Text;
      Caption  :=EditCaption.Text;
      MType    :=aInvertMType(ComboBoxMType.ItemIndex);
      CType    :=ComboBoxCType.ItemIndex;
      PType    :=ComboBoxPType.ItemIndex;
      HideValue:=CheckHideValue.Checked;
    End;
  With C do
    Begin
      Dimension:=EditDimension.Value;
      Name     :=EditName.Text;
      Caption  :=EditCaption.Text;
      MType    :=aInvertMType(ComboBoxMType.ItemIndex);
      CType    :=ComboBoxCType.ItemIndex;
      PType    :=ComboBoxPType.ItemIndex;
      HideValue:=CheckHideValue.Checked;
      if Dimension>1 then
        Begin
          if Not (CType in [ctBus,ctDOTBus]) then CType:=ctBus;
        End
      else
        if CType in [ctBus,ctDOTBus] then CType:=ctLine;
    End;
End;

Procedure TContactParametersForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  if Scheme then Caption:=Ph(phIOParametersForm)
    else Caption:=Ph(phContactParametersForm);

  LabelCaption        .Caption:=Ph(phcpCaption       );
  LabelName           .Caption:=Ph(phcpName          );
  LabelDimension      .Caption:=Ph(phcpDimension     );
  ButtonOutParameters .Caption:=Ph(phcpOutParameters );
  CheckHideValue      .Caption:=Ph(phcpHideValue     );
  LabelModelType      .Caption:=Ph(phcpModelType     );
  LabelPhysicalType   .Caption:=Ph(phcpPhisicalType  );
  LabelInputType      .Caption:=Ph(phcpInputType     );

  ButtonOk           .Caption:=Ph(phOk    );
  ButtonCancel       .Caption:=Ph(phCancel);
End;

procedure TContactParametersForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  ComboBoxMType.ItemIndex:=0;
  ComboBoxCType.ItemIndex:=0;
end;

procedure TContactParametersForm.ButtonOutParametersClick(Sender: TObject);
begin
  TOutputParametersForm.Create_(C.OutputType).Release;
end;

function TContactParametersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TContactParametersForm.EditDimensionKeyUp(Sender: TObject;
  var Key: Word; Shift: TShiftState);
begin
  if Key=13 then
	Begin
	  ModalResult:=mrOk;
	  Key:=0;
	End;
end;

procedure TContactParametersForm.EditCaptionChange(Sender: TObject);
begin
	if not EditName.Enabled then EditName.Text := EditCaption.Text;
end;

procedure TContactParametersForm.LabelNameClick(Sender: TObject);
begin
	EditName.Enabled := not EditName.Enabled;
end;

procedure TContactParametersForm.CheckBox1Click(Sender: TObject);
begin
	EditName.Enabled := CheckBox1.Checked;
end;

end.
