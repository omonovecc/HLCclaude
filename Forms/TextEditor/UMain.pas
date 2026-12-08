unit UMain;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls;

type
  TMainForm = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    ButtonLines: TButton;
    ButtonFile: TButton;
    procedure ButtonLinesClick(Sender: TObject);
    procedure ButtonFileClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Modified : boolean;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.DFM}
Uses
  UTextEditor;

procedure TMainForm.ButtonLinesClick(Sender: TObject);
begin
  With TTextEditorForm.CreateFromFile('Memo lines','mastapp.rtf',true) do
    try
      ShowModal;
    finally
      Free;
    End;
end;

procedure TMainForm.ButtonFileClick(Sender: TObject);
begin
  With TTextEditorForm.CreateFromFile('','mastapp.rtf',False) do
    try
      ShowModal;
    finally
      Free;
    End;
end;

end.
