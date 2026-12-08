unit SelectDirForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, FileCtrl, ExtCtrls;

type
  TSelectDir = class(TForm)
    Panel1: TPanel;
    Panel2: TPanel;
    DriveComboBox1: TDriveComboBox;
    Panel3: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    Panel4: TPanel;
    FileListPanel: TPanel;
    Splitter1: TSplitter;
    DirectoryListBox1: TDirectoryListBox;
    FileListBox1: TFileListBox;
    procedure DriveComboBox1Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

function GetSelected(FileVis : boolean; var Dir : boolean):string;

implementation

{$R *.DFM}
Uses
  Phrase, ULanguage;

procedure TSelectDir.DriveComboBox1Change(Sender: TObject);
begin
  DirectoryListBox1.Drive:=DriveComboBox1.Drive;
end;

function GetSelected(FileVis : boolean; var Dir : boolean): string;
var
  SD: TSelectDir;
begin
  Application.CreateForm(TSelectDir, SD);
  SD.FileListPanel.Visible:=FileVis;
  if SD.ShowModal=mrOk then
    begin
      Dir:=SD.FileListBox1.FileName='';
      if Dir then
        Result:=SD.DirectoryListBox1.Directory
      else
        Result:=SD.FileListBox1.FileName;
    end
  else
    Result:='';
  SD.Release;
end;

procedure TSelectDir.FormCreate(Sender: TObject);
begin
  ButtonOk    .Caption:=Ph(phOk    );
  ButtonCancel.Caption:=Ph(phCancel);
end;

end.
