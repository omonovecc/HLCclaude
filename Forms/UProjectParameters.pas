unit UProjectParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, UProject, UCMConsts, Buttons, Mask, WindowsPlus,
  uHIComps;

type
  TProjectParameters = class(TForm)
    EditName: TEdit;
    LabelName: TLabel;
    EditFileName: TEdit;
    LabelFileName: TLabel;
    GroupBoxParamters: TGroupBox;
    CheckBoxReadOnly: TCheckBox;
    CheckBoxProtect: TCheckBox;
    CheckBoxHideScheme: TCheckBox;
    ButtonPassword: TButton;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    ButtonDeviceParams: TButton;
    ButtonConvertDemo: TButton;
    LabelHelpFile: TLabel;
    EditHelpFile: TEditFileName;
    procedure ButtonPasswordClick(Sender: TObject);
    procedure ButtonDeviceParamsClick(Sender: TObject);
    procedure ButtonConvertDemoClick(Sender: TObject);
    procedure EditHelpFileAfterButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Password : string;
    Project  : TProject;
    Constructor Create_(P : TProject; Var Reload : boolean);
  end;

var
  ProjectParameters: TProjectParameters;

implementation

{$R *.DFM}
Uses
  UPassword, UMain, UProjectInspector, UEnterPassword,
  ULanguage, Phrase, UDeviceParameters;

Constructor TProjectParameters.Create_(P : TProject; Var Reload : boolean);
Begin
  Create(nil);
  
  {$IFDEF LoadDEMOProjects}
  {$IFNDEF SaveDEMOProjects}
  ButtonConvertDemo.Visible:=True;
  {$ENDIF}
  {$ENDIF}

  Project:=P;
  Reload:=False;
  if P.Protect then
    if P.Password<>'' then
      TPasswordForm.Create_(P.Password).Release;

  // Load phrase 
  Caption:=Ph(phProjectParametersForm);
  LabelName              .Caption:=Ph(phppName               );
  LabelFileName          .Caption:=Ph(phppFileName           );
  LabelHelpFile          .Caption:=Ph(phHelpFile             );
  CheckBoxReadOnly       .Caption:=Ph(phppReadOnly           );
  CheckBoxHideScheme     .Caption:=Ph(phppHideScheme         );
  CheckBoxProtect        .Caption:=Ph(phppPasswordProtect    );
  ButtonPassword         .Caption:=Ph(phppPassword           );
  ButtonDeviceParams     .Caption:=Ph(phParameters_          );
  ButtonOk    .Caption:=Ph(phOk    );
  ButtonCancel.Caption:=Ph(phCancel);

  // Set data
  Password                 :=P.Password;
  EditName          .Text  :=P.Name;
  EditFileName      .Text  :=P.FileName;
  EditHelpFile      .Text  :=P.HelpFile;
  CheckBoxReadOnly  .Checked:=P.ReadOnly;
  CheckBoxHideScheme.Checked:=P.HideScheme;
  CheckBoxProtect   .Checked:=P.Protect;

  CheckBoxReadOnly  .Enabled:=
    (SendAppMessage(cmIsOpenProjectEditor,Longint(P))=0);
  EditName          .Enabled:=Not P.ResFile.ReadOnly;
  CheckBoxHideScheme.Enabled:=Not P.ResFile.ReadOnly;
  CheckBoxProtect   .Enabled:=Not P.ResFile.ReadOnly;
  ButtonPassword    .Enabled:=Not P.ResFile.ReadOnly;

  if ShowModal<>mrOk then Abort;

  P.Name      :=EditName.Text;
  P.HelpFile  :=EditHelpFile.Text;
  P.Password  :=Password;
  Reload      :=(P.ReadOnly<>CheckBoxReadOnly.Checked);
  P.ReadOnly  :=CheckBoxReadOnly.Checked;
  P.HideScheme:=CheckBoxHideScheme.Checked;
  P.Protect   :=CheckBoxProtect.Checked;
  P.Modified  :=True;
End;

procedure TProjectParameters.ButtonPasswordClick(Sender: TObject);
begin
  TEnterPasswordForm.Create_(Password).Release;
end;

procedure TProjectParameters.ButtonDeviceParamsClick(Sender: TObject);
begin
  TFormDeviceParameters.Create_(Project.Params,nil).Release;
end;

procedure TProjectParameters.ButtonConvertDemoClick(Sender: TObject);
begin
  Project.ConvertDEMO;
end;

procedure TProjectParameters.EditHelpFileAfterButtonClick(Sender: TObject);
begin
  if not ShiftKeyDown then
    EditHelpFile.Text := ExtractRelativePath(ExtractFilePath(Project.FileName), EditHelpFile.Text); 
end;

End.
