unit USystemParametersForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls;

type
  TSystemParametersForm = class(TForm)
    Panel: TPanel;
    GroupBox1: TGroupBox;
    CheckBoxFileName: TCheckBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    procedure CheckBoxFileNameClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  SystemParametersForm : TSystemParametersForm;

implementation

{$R *.DFM}

Uses
  UConsts;

procedure TSystemParametersForm.CheckBoxFileNameClick(Sender: TObject);
begin
  FUserSetFileName:=CheckBoxFileName.Checked;
end;

end.
