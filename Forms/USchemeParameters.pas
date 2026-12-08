unit USchemeParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, Buttons, UConsts, UScheme, ExtCtrls,
  UHelp,
  USystem, Mask, uHIComps;

type
  TSchemeParametersForm = class(TForm)
    GroupBoxName: TGroupBox;
    LabelProjectName: TLabel;
    LabelModified: TLabel;
    LabelTime: TLabel;
    EditProjectName: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    EditName: TLabel;
    LabelTestFile: TLabel;
    LabelName: TLabel;
    EditTestFile: TEditFileName;
    LabelCountPackages_: TLabel;
    LabelCountPackages: TLabel;
    procedure FormCreate(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(aScheme : TScheme; aReadOnly : boolean);
  end;

var
  SchemeParametersForm: TSchemeParametersForm;

implementation

{$R *.DFM}
Uses
  UMain, ULanguage, Phrase;

Constructor TSchemeParametersForm.Create_(aScheme : TScheme; aReadOnly : boolean);
Var S : string;
Begin
  Create(nil);

  EditName.Caption       :=aScheme.Name;
  EditProjectName.Caption:=aScheme.Project.Caption;
  DateTimeToString(S,'mmmm d,yyyy    tt',aScheme.Time); LabelTime.Caption:=S;
  EditTestFile.Text:=aScheme.TestFile;
  LabelCountPackages  .Caption:=IntToStr(aScheme.FCorpus.Count);
  EditTestFile.InitialDir:=ExtractFilePath(aScheme.Project.FileName);

  if ShowModal<>mrOk then Abort;

  aScheme.TestFile:=EditTestFile.Text;
End;

procedure TSchemeParametersForm.FormCreate(Sender: TObject);
begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phSchemeParametersForm);

  LabelName           .Caption:=Ph(phspName              );
  LabelProjectName    .Caption:=Ph(phspProjectName       );
  LabelModified       .Caption:=Ph(phspModified          );
  LabelTestFile       .Caption:=Ph(phspTestFile          );
  LabelCountPackages_ .Caption:=Ph(phspCountPackages     );

  ButtonOk           .Caption:=Ph(phOk    );
  ButtonCancel       .Caption:=Ph(phCancel);

  EditTestFile       .Filter:=Ph(phTestFileExtension     );
end;

function TSchemeParametersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

end.
