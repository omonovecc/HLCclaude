unit UCorpusParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  UHelp, IntTypes,
  UExtDesigner,
  Mask, Spin, StdCtrls, FileCtrl, UConsts, UCorpus, Buttons, UMemorySet, 
  ExtCtrls, uHIComps;

type
  TCorpusParametersForm = class(TForm)
    GroupBoxModelType: TGroupBox;
    EditDLLProc: TEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    GroupBoxFileName: TGroupBox;
    GroupBoxModeling: TGroupBox;
    CheckHideCorpusValue: TCheckBox;
    CheckHideSchemeValue: TCheckBox;
    ButtonMemory: TButton;
    GroupVHDL: TGroupBox;
    CheckVHDL: TCheckBox;
    RadioButtonScheme: TRadioButton;
    RadioButtonDll: TRadioButton;
    CheckNotModeling: TCheckBox;
    ButtonBlackBox: TRadioButton;
    EditBlackBoxName: TComboBox;
    ButtonVHDL: TRadioButton;
    EditDLLName: TEditFileName;
    EditVHDLName: TEditFileName;
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ButtonMemoryClick(Sender: TObject);
    procedure EditDLLNameAfterDialog(Sender: TObject; var Name: String; var Action: Boolean);
  private
    { Private declarations }
  public
    { Public declarations }
    Corpus : TCorpus;
    MS     : TMemorySet;
    Procedure SetData(D : TCorpus);
    Procedure GetData(D : TCorpus);
    Function  Exec(D : TCorpus) : boolean;
    Constructor Create_(C : TCorpus);
  end;

var
  CorpusParametersForm: TCorpusParametersForm;

implementation

Uses
  UMain, ULanguage, Phrase, UScheme, USystem, UCPU;

{$R *.DFM}
Constructor TCorpusParametersForm.Create_(C : TCorpus);
Begin
  Create(nil);
//  ButtonOk.Enabled:=(ViewMode=vmEdit);
  if Exec(C) then C.Modified:=True
    else Abort;
End;

Procedure TCorpusParametersForm.SetData;
Begin
  { Model type group }
  RadioButtonDll      .Checked:=D.ModelType[dmDll];
  RadioButtonScheme   .Checked:=D.ModelType[dmScheme];
  ButtonBlackBox      .Checked:=D.ModelType[dmBlackBox];
  ButtonVHDL          .Checked:=D.ModelType[dmVHDL];
  EditBlackBoxName    .Text   :=D.Parameters[dpBlackBoxName];
  EditDLLName         .Text   :=D.Parameters[dpDLLFileName];
  EditDLLProc         .Text   :=D.Parameters[dpDLLProcName];
  EditVHDLName        .Text   :=D.Parameters[dpVHDLName];
  CheckHideCorpusValue.Checked:=D.HideCorpusValue;
  CheckHideSchemeValue.Checked:=D.HideSchemeValue;
  CheckNotModeling    .Checked:=D.Flags[cfNotModeling];
  CheckVHDL           .Checked:=Not D.VHDLAbsent ;
  MS:=D.MemorySet;
  EditDLLName.InitialDir:=ExtractFilePath(Corpus.Project.FileName);

  EditBlackBoxName.Items.Text:=GetCPUNameListStr;
End;

Procedure TCorpusParametersForm.GetData;
Begin
  { Model type group }
  D.ModelType[dmScheme  ]:=RadioButtonScheme.Checked;
  D.ModelType[dmDLL     ]:=RadioButtonDll   .Checked;
  D.ModelType[dmBlackBox]:=ButtonBlackBox   .Checked;
  D.ModelType[dmVHDL    ]:=ButtonVHDL       .Checked;
  D.Parameters[dpDLLFileName  ]:=EditDLLName.Text;
  D.Parameters[dpDLLProcName  ]:=EditDLLProc.Text;
  D.Parameters[dpBlackBoxName ]:=EditBlackBoxName.Text;
  D.Parameters[dpVHDLName     ]:=EditVHDLName.Text;
  D.HideCorpusValue:=CheckHideCorpusValue.Checked;
  D.HideSchemeValue:=CheckHideSchemeValue.Checked;
  D.VHDLAbsent     :=Not CheckVHDL.Checked;
  D.Flags[cfNotModeling]:=CheckNotModeling.Checked;

  D.MemorySet:=MS;
End;

Function  TCorpusParametersForm.Exec(D : TCorpus) : boolean;
Begin
  Corpus:=D;
  SetData(D);
  Result:=(ShowModal=mrOk);
  if Result then GetData(D);
End;

procedure TCorpusParametersForm.FormCreate(Sender: TObject);
begin
  if Not IsLanguageLoaded then Exit;
                               Caption:=Ph(phdpTitle                   );
  GroupBoxModelType           .Caption:=Ph(phdpModelType               );
  RadioButtonScheme           .Caption:=Ph(phdpScheme                  );
  RadioButtonDLL              .Caption:=Ph(phdpDLLModel                );
  ButtonBlackBox              .Caption:=Ph(phdpStandAlloneDevice       );
  GroupBoxModeling            .Caption:=Ph(phdpModeling                );
  CheckHideCorpusValue        .Caption:=Ph(phdpHideCorpusValue         );
  CheckHideSchemeValue        .Caption:=Ph(phdpHideSchemeValue         );
  ButtonMemory                .Caption:=Ph(phdpMemoryParameters        );
  GroupVHDL                   .Caption:=Ph(phdpVHDL                    );
  CheckVHDL                   .Caption:=Ph(phdpGenerateVHDL            );
  CheckNotModeling            .Caption:=Ph(phdpNotModeling             );

  ButtonOk    .Caption:=Ph(phOk    );
  ButtonCancel.Caption:=Ph(phCancel);

  EditDLLName .Filter:=Ph(phDLLExtension);
end;

function TCorpusParametersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TCorpusParametersForm .ButtonMemoryClick(Sender: TObject);
begin
  TFormMemorySetEdit.Create_(MS).Release;
end;

procedure TCorpusParametersForm.EditDLLNameAfterDialog(Sender: TObject;
  var Name: String; var Action: Boolean);
begin
  Name:=ExtractRelativePath(ExtractFilePath(Corpus.Project.FileName),Name);
end;

end.
