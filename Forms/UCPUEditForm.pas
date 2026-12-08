unit UCPUEditForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons,
  UHelp, 
  UCPU, USystem, UConsts, Mask, ExtCtrls, uHIComps;

type
  TFormCPUEdit = class(TForm)
    LabelCaption: TLabel;
    EditCaption: TEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    LabelAsmFile: TLabel;
    EditAsmProc: TEdit;
    LabelModel: TLabel;
    EditBlackBoxDLLName: TEdit;
    EditAsmFile: TEditFileName;
    EditBlackBoxModelDLL: TEditFileName;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure EditDASMFileAfterDialog(Sender: TObject; var Name: String;
      var Action: Boolean);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure EditDASMFileChange(Sender: TObject);
  private
    { Private declarations }
    FCPU : TCPU;
    Function  HandleEvent(var Message: TMessage) : boolean;
  public
    { Public declarations }
    Constructor Create_(CPU : TCPU);
    Procedure   LoadPhrase;
  end;

var
  FormCPUEdit: TFormCPUEdit;

implementation

{$R *.DFM}
Uses
  UMain, ULanguage, Phrase, UCMConsts;

Constructor TFormCPUEdit.Create_(CPU : TCPU);
Begin
  Create(nil);
  FCPU:=CPU;
  // Set data
  EditCaption   .Text:=CPU.Caption;
  EditASMFile   .Text:=CPU.ASMFile;
  EditASMProc   .Text:=CPU.ASMProc;
  EditBlackBoxModelDLL.Text:=CPU.ModelDLLFile;
  EditBlackBoxDLLName .Text:=CPU.ModelDLLProc;
  // Execute
  if ShowModal<>mrOk then Abort;
  // Get data
  CPU.Caption   :=EditCaption  .Text;
  CPU.ASMFile   :=EditASMFile  .Text;
  CPU.ASMProc   :=EditASMProc  .Text;
  CPU.ModelDLLFile:=EditBlackBoxModelDLL.Text;
  CPU.ModelDLLProc:=EditBlackBoxDLLName .Text;
End;

Procedure   TFormCPUEdit.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
                  Caption:=Ph(phcpueTitle         );
  LabelCaption   .Caption:=Ph(phcpueCaption       );
  LabelASMFile   .Caption:=Ph(phcpueASM           );
  LabelModel     .Caption:=Ph(phcpueStandAloneModel);
  ButtonOk       .Caption:=Ph(phOk                );
  ButtonCancel   .Caption:=Ph(phCancel            );

  EditBlackBoxModelDLL.Filter:=Ph(phDLLExtension);
  EditAsmFile.Filter:=Ph(phDLLExtension);

  EditAsmFile    .Filter:=Ph(phDLLExtension       );
End;

procedure TFormCPUEdit.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
end;

procedure TFormCPUEdit.FormDestroy(Sender: TObject);
begin
  Application.UnHookMainWindow(HandleEvent);
end;

Function  TFormCPUEdit.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

procedure TFormCPUEdit.EditDASMFileAfterDialog(Sender: TObject;
  var Name: String; var Action: Boolean);
begin
  Name:=ExtractRelativePath(ProgramPath,Name);
end;

function TFormCPUEdit.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TFormCPUEdit.EditDASMFileChange(Sender: TObject);
begin
  With TEditFileName(Sender) do
    Text:=ExtractRelativePath(ExtractFilePath(FCPU.FileName),Text);
end;

end.
