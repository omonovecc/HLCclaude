unit UFindDialog;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, DBLookup, Mask;

type
  TFindDialogForm = class(TForm)
    PanelFind: TPanel;
    LabelText_: TLabel;
    Text: TEdit;
    PanelReplace: TPanel;
    TextR: TEdit;
    LabelTextR_: TLabel;
    PanelOptions: TPanel;
    GroupOptions: TGroupBox;
    CheckCase: TCheckBox;
    CheckWhole: TCheckBox;
    GroupDirection: TGroupBox;
    CheckForward: TRadioButton;
    CheckBackward: TRadioButton;
    GroupOrigin: TGroupBox;
    CheckFrom: TRadioButton;
    CheckEntire: TRadioButton;
    PanelButtons: TPanel;
    CheckPromt: TCheckBox;
    PanelCancel: TPanel;
    CancelButton: TButton;
    PanelAll: TPanel;
    ButtonAll: TButton;
    PanelOk: TPanel;
    OkButton: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure OkButtonClick(Sender: TObject);
    procedure ButtonAllClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    FAll : boolean;
    Procedure   LoadPhrase;
    Function    HandleEvent(var Message: TMessage) : boolean;
    Function    Execute(aText : string; FindRepl : boolean) : word;
  end;

var
  FindDialogForm: TFindDialogForm;

implementation

{$R *.DFM}
Uses
  UMain, UCMConsts, ULanguage, Phrase;

Procedure   TFindDialogForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phFindDialogForm);
  LabelText_     .Caption:=Ph(phfdTextToFind      );
  LabelTextR_    .Caption:=Ph(phfdReplaceWith     );
  GroupOptions   .Caption:=Ph(phfdOptions         );
  CheckCase      .Caption:=Ph(phfdCase            );
  CheckWhole     .Caption:=Ph(phfdWhole           );
  CheckPromt     .Caption:=Ph(phfdPromt           );
  GroupDirection .Caption:=Ph(phfdDirection       );
  CheckForward   .Caption:=Ph(phfdForward         );
  CheckBackward  .Caption:=Ph(phfdBackward        );
  GroupOrigin    .Caption:=Ph(phfdOrigin          );
  CheckFrom      .Caption:=Ph(phfdFrom            );
  CheckEntire    .Caption:=Ph(phfdEntire          );

  OkButton       .Caption:=Ph(phOk                );
  CancelButton   .Caption:=Ph(phCancel            );
  ButtonAll      .Caption:=Ph(phAll               );
End;

Function  TFindDialogForm.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

procedure TFindDialogForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  FAll:=False;
  Application.HookMainWindow(HandleEvent);
end;

procedure TFindDialogForm.FormDestroy(Sender: TObject);
begin
  Application.UnhookMainWindow(HandleEvent);
end;

Function  TFindDialogForm.Execute(aText : string; FindRepl : boolean) : word;
Begin
  Text.Text:=aText;
  ActiveControl:=Text;
  PanelReplace.Visible:=Not FindRepl;
  PanelAll    .Visible:=Not FindRepl;
  Height:=320;
  if FindRepl then Height:=Height-PanelReplace.Height;
  FAll:=False;
  Result:=ShowModal;
End;

procedure TFindDialogForm.OkButtonClick(Sender: TObject);
begin
  if Length(Text.Text)=0 then
    raise Exception.Create(Ph(phfdTextBlank))
  else ModalResult:=mrOk;
end;

procedure TFindDialogForm.ButtonAllClick(Sender: TObject);
begin
  if Length(Text.Text)=0 then
    raise Exception.Create(Ph(phfdTextBlank))
  else Begin FAll:=True; ModalResult:=mrOk; End;
end;

end.
