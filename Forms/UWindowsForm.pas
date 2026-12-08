unit UWindowsForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, WInterSupport, wiTypes;

type
  TFormWindows = class(TForm)
    PanelButton: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    PanelMain: TPanel;
    ListBox: TListBox;
    procedure FormCreate(Sender: TObject);
    procedure ListBoxDblClick(Sender: TObject);
  private
    { Private declarations }
    Procedure DoActive;
  public
    { Public declarations }
    Procedure LoadPhrase;
    Procedure UpdateList;
    Constructor Create_;
  end;

var
  FormWindows: TFormWindows;

implementation

{$R *.DFM}
Uses
  UMain, ULanguage, Phrase, UCMConsts, UFormCascade, IntTypesExt;

Constructor TFormWindows.Create_;
Begin
  Create(nil);
  if ShowModal<>mrOk then Abort;
  DoActive;
End;

Procedure TFormWindows.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  ButtonOk    .Caption:=Ph(phOk);
  ButtonCancel.Caption:=Ph(phCancel);
End;

procedure TFormWindows.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  UpdateList;
end;

Procedure TFormWindows.UpdateList;
var I,J : integer;
Begin
  ListBox.Items.Clear;
  J:=-1;
  if Assigned(FormList) then
    For I:=0 to FormList.Count-1 do
      begin
        ListBox.Items.Add(IFormControl(FormList[I])._GetCaption);
        if IFormControl(FormList[I])._GetActive then
          J:=I;
      end;
  if J>=0 then ListBox.ItemIndex:=J;
End;

Procedure TFormWindows.DoActive;
Var I : integer;
Begin
  I:=ListBox.ItemIndex;
  if I<0 then Exit;                       
  IFormControl(FormList[I])._BringToFront;
End;

procedure TFormWindows.ListBoxDblClick(Sender: TObject);
begin
  ModalResult:=mrOk;
end;

end.
