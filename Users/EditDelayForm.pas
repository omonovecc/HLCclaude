unit EditDelayForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin, SpinLongEdit, EditDelay, ExtCtrls;

type
  TInputDelayForm = class(TForm)
    LabelTitle: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    Panel: TPanel;
    EditDelay: TEditDelay;
    procedure EditDelayKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

Function  InputDelayQuery(Title,Caption : string; Var Delay : TTime) : boolean;

implementation

{$R *.DFM}
Function  InputDelayQuery(Title,Caption : string; Var Delay : TTime) : boolean;
Var
  F : TInputDelayForm;
Begin
  F:=TInputDelayForm.Create(nil);
  try
    F.Caption:=Title;
    F.LabelTitle.Caption:=Caption+':';
    F.Panel.Left:=F.LabelTitle.Left+F.LabelTitle.Width+20;
    F.Panel.Width:=F.Width-F.Panel.Left-5;
    F.EditDelay.Align:=alClient;
    F.EditDelay.Delay:=Delay;
    Result:=(F.ShowModal=mrOk);
    if Not Result then Exit;
    Delay:=F.EditDelay.Delay;
  finally
    F.Release;
  End;
End;

procedure TInputDelayForm.EditDelayKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=13 then ModalResult:=mrOk;
end;

end.
