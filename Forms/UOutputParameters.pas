unit UOutputParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, UCorpus, Spin, UConsts, Buttons, UEnumerateType, UHelp, ComCtrls;

type
  TOutputParametersForm = class(TForm)
    GroupBoxSystem: TGroupBox;
    RadioButtonBinary: TRadioButton;
    RadioButtonOctal: TRadioButton;
    RadioButtonUnsigned: TRadioButton;
    RadioButtonDecimal: TRadioButton;
    RadioButtonHexdecimal: TRadioButton;
    RadioButtonChar: TRadioButton;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    RadioButtonAny: TRadioButton;
    GroupBoxParameters: TGroupBox;
    LabelTransferType: TLabel;
    CheckBoxTransfer: TCheckBox;
    EditTransferType: TComboBox;
    ButtonAll: TButton;
    CheckLeadingZero: TCheckBox;
    SpinEditSystem_: TEdit;
    SpinEditSystem: TUpDown;
    procedure RadioButtonAnyClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    Function    GetSystem : integer;
    Procedure   SetSystem(S : integer);
  public
    { Public declarations }
    property    System : integer read GetSystem write SetSystem;  
    Procedure   SetList;
    Procedure   SetData(C : TOutputType);
    Procedure   GetData(C : TOutputType);
    Procedure   LoadPhrase;
    Constructor Create_ (aOptions : TOutputType);
    Constructor Create__(Var aSystem : integer;
                         Var aTransferName : string;
                         Var aEnable,aLeadingZero : boolean;
                         aEnableAll : boolean;
                         Var aResult : word);
    Constructor CreateFromOptions(aOptions : TOutputType; Var aResult : word);
  end;

var
  OutputParametersForm: TOutputParametersForm;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase;

Function    TOutputParametersForm.GetSystem : integer;
Begin
  if RadioButtonBinary    .Checked then Result:=2
    else
  if RadioButtonOctal     .Checked then Result:=8
    else
  if RadioButtonUnsigned  .Checked then Result:=10
    else
  if RadioButtonDecimal   .Checked then Result:=1
    else
  if RadioButtonHexdecimal.Checked then Result:=16
    else
  if RadioButtonChar      .Checked then Result:=255
    else
  if RadioButtonAny       .Checked then Result:=Trunc(SpinEditSystem.Position)
    else Result:=1;
End;

Procedure   TOutputParametersForm.SetSystem(S : integer);
Begin
  Case S of
    2   : RadioButtonBinary    .Checked:=True;
    8   : RadioButtonOctal     .Checked:=True;
    10  : RadioButtonUnsigned  .Checked:=True;
    1   : RadioButtonDecimal   .Checked:=True;
    16  : RadioButtonHexdecimal.Checked:=True;
    255 : RadioButtonChar      .Checked:=True;
    else RadioButtonAny.Checked:=True;
  End;
  RadioButtonAnyClick(nil);
End;

Procedure   TOutputParametersForm.SetList;
Var I : integer;
Begin
  EditTransferType.Items.Clear;
  With EnumeratesTypes do
    For I:=0 to Count-1 do
      EditTransferType.Items.Add(Enumerates[I].Name);
End;

Constructor TOutputParametersForm.Create_ (aOptions : TOutputType);
Begin
  Create(nil);
  SetData(aOptions);
  if ShowModal=mrOk then GetData(aOptions) else Abort;
End;

Constructor TOutputParametersForm.CreateFromOptions(aOptions : TOutputType; Var aResult : word);
Begin
  Create(nil);
  EditTransferType.Text:=aOptions.EnumName;
  CheckBoxTransfer.Checked:=aOptions.EnumEnable;
  ButtonAll.Visible:=aResult<>0;
  CheckLeadingZero.Checked:=aOptions.LeadingZero;
  System:=aOptions.System;

  aResult:=ShowModal;
  if aResult=mrCancel then Abort;

  aOptions.EnumName:=EditTransferType.Text;
  aOptions.EnumEnable:=CheckBoxTransfer.Checked;
  aOptions.System:=System;
  aOptions.LeadingZero:=CheckLeadingZero.Checked;
End;

Constructor TOutputParametersForm.Create__(Var aSystem : integer;
                                           Var aTransferName : string;
                                           Var aEnable,aLeadingZero : boolean;
                                           aEnableAll : boolean;
                                           Var aResult : word);
Begin
  Create(nil);
  EditTransferType.Text:=aTransferName;
  CheckBoxTransfer.Checked:=aEnable;
  ButtonAll.Visible:=aEnableAll;

  SpinEditSystem.Position:=aSystem;
  Case aSystem of
    2   : RadioButtonBinary    .Checked:=True;
    8   : RadioButtonOctal     .Checked:=True;
    10  : RadioButtonUnsigned  .Checked:=True;
    1   : RadioButtonDecimal   .Checked:=True;
    16  : RadioButtonHexdecimal.Checked:=True;
    255 : RadioButtonChar      .Checked:=True;
    else RadioButtonAny.Checked:=True;
  End;
  RadioButtonAnyClick(nil);

  aResult:=ShowModal;
  if aResult=mrCancel then Abort;

  aTransferName:=EditTransferType.Text;
  aEnable:=CheckBoxTransfer.Checked;
  aTransferName:=EditTransferType.Text;
  if RadioButtonBinary    .Checked then aSystem:=2;
  if RadioButtonOctal     .Checked then aSystem:=8;
  if RadioButtonUnsigned  .Checked then aSystem:=10;
  if RadioButtonDecimal   .Checked then aSystem:=1;
  if RadioButtonHexdecimal.Checked then aSystem:=16;
  if RadioButtonChar      .Checked then aSystem:=255;
  if RadioButtonAny       .Checked then aSystem:=Trunc(SpinEditSystem.Position);
End;

Procedure TOutputParametersForm.SetData(C : TOutputType);
Begin
  { Result group }
  EditTransferType.Text:=C.EnumName;
  CheckBoxTransfer.Checked:=C.EnumEnable;

  SpinEditSystem.Position:=C.System;
  { System group }
  Case C.System of
    2   : RadioButtonBinary    .Checked:=True;
    8   : RadioButtonOctal     .Checked:=True;
    10  : RadioButtonUnsigned  .Checked:=True;
    1   : RadioButtonDecimal   .Checked:=True;
    16  : RadioButtonHexdecimal.Checked:=True;
    255 : RadioButtonChar      .Checked:=True;
    else RadioButtonAny.Checked:=True;
  End;
  RadioButtonAnyClick(nil);
End;

Procedure TOutputParametersForm.GetData(C : TOutputType);
Begin
  { Result group }
  C.EnumName:=EditTransferType.Text;
  C.EnumEnable:=CheckBoxTransfer.Checked;

  { System group }
  if RadioButtonBinary    .Checked then C.System:=2;
  if RadioButtonOctal     .Checked then C.System:=8;
  if RadioButtonUnsigned  .Checked then C.System:=10;
  if RadioButtonDecimal   .Checked then C.System:=1;
  if RadioButtonHexdecimal.Checked then C.System:=16;
  if RadioButtonChar      .Checked then C.System:=255;
  if RadioButtonAny       .Checked then C.System:=Trunc(SpinEditSystem.Position);
End;

Procedure TOutputParametersForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phOutputParametersForm);

  GroupBoxSystem          .Caption:=Ph(phopViewSystem         );
  RadioButtonBinary       .Caption:=Ph(phopBinary             );
  RadioButtonOctal        .Caption:=Ph(phopOctal              );
  RadioButtonUnsigned     .Caption:=Ph(phopUnsigned           );
  RadioButtonDecimal      .Caption:=Ph(phopDecimal            );
  RadioButtonHexdecimal   .Caption:=Ph(phopHexdecimal         );
  RadioButtonChar         .Caption:=Ph(phopChar               );
  RadioButtonAny          .Caption:=Ph(phopAny                );
  CheckLeadingZero        .Caption:=Ph(phopLeadingZero        );

  GroupBoxParameters      .Caption:=Ph(phopParameters         );
  LabelTransferType       .Caption:=Ph(phopTransferType       );
  CheckBoxTransfer        .Caption:=Ph(phopEnabledTransferType);

  ButtonOk                .Caption:=Ph(phOk                   );
  ButtonCancel            .Caption:=Ph(phCancel               );
  ButtonAll               .Caption:=Ph(phopForAll             );
End;

procedure TOutputParametersForm.RadioButtonAnyClick(Sender: TObject);
begin
  SpinEditSystem.Enabled:=RadioButtonAny.Checked;
end;

function TOutputParametersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TOutputParametersForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  SetList;
  SpinEditSystem.Enabled:=False;
end;


end.
