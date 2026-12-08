unit URenameProject;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, StdCtrls;

type
  TRenameProjectForm = class(TForm)
    EditCurrent: TEdit;
    EditNew: TEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    LabelCurrent: TLabel;
    LabelNew: TLabel;
    Comments: TStaticText;
    procedure FormCreate(Sender: TObject);
    procedure EditCurrentDblClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(FileName : string);
  end;

var
  RenameProjectForm: TRenameProjectForm;

implementation

{$R *.DFM}
Uses
  UMain, ULanguage, Phrase, UProject, UCMConsts;

Constructor TRenameProjectForm.Create_;
Begin
  if SendAppMessage(cmIsOpenEditors,0)<>0 then
    raise Exception.Create(Ph(phppCloseAllEditors));
  Create(nil);
  EditCurrent.Text:=FileName;
  if ShowModal=mrCancel then Abort;
  if (EditCurrent.Text='') or (EditNew.Text='') then Abort;
  RenameProject(EditCurrent.Text,EditNew.Text);
  MessageDlg(Ph(phrpProjectWasRenamed),mtInformation,[mbOk],0);
End;

procedure TRenameProjectForm.FormCreate(Sender: TObject);
begin
               Caption:=Ph(phRenameProjectForm);
  LabelCurrent.Caption:=Ph(phrpCurrentName    );
  LabelNew    .Caption:=Ph(phrpNewName        );
  ButtonOk    .Caption:=Ph(phOk               );
  ButtonCancel.Caption:=Ph(phCancel           );
  Comments.Caption := Ph(phNoticeRenameProject);
end;

procedure TRenameProjectForm.EditCurrentDblClick(Sender: TObject);
Var FileName : string;
begin
  if Not ChooseFile(Ph(phmfAddProject),Ph(phProjectFileExtension),'.PRJ',FileName,True) then Exit;
  if Sender=EditCurrent then EditCurrent.Text:=FileName
    else EditNew.Text:=FileName;
end;

end.
