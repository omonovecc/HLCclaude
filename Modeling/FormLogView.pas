unit FormLogView;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, SystemPlus, ExtCtrls, Menus;

type
  TLogViewForm = class(TForm)
    ListBox: TListBox;
    MainMenu1: TMainMenu;
    N1: TMenuItem;
    N2: TMenuItem;
    N3: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure N2Click(Sender: TObject);
    procedure N3Click(Sender: TObject);
  private
  public
    procedure LogOnChange(Sender: TObject);
  end;

  procedure ShowLog;

const
  LogViewForm: TLogViewForm = nil;

implementation

{$R *.DFM}

procedure TLogViewForm.FormCreate(Sender: TObject);
begin
  ListBox.Items.Clear;
  ListBox.Items.AddStrings(LogList);
  LogList.OnChanging := LogOnChange;
end;

procedure TLogViewForm.LogOnChange(Sender: TObject);
begin
  if ListBox.Items.Count+1=LogList.Count then
    ListBox.Items.Add(LogList[LogList.Count-1])
  else
    begin
      ListBox.Items.Clear;
      ListBox.Items.AddStrings(LogList);
    end;
end;

procedure TLogViewForm.FormDestroy(Sender: TObject);
begin
  LogList.OnChanging := nil;
  LogViewForm := nil;
end;

procedure TLogViewForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure ShowLog;
begin
  if not Assigned(LogViewForm) then Application.CreateForm(TLogViewForm,LogViewForm);
  ShowWindow(LogViewForm);
end;

procedure TLogViewForm.N2Click(Sender: TObject);
begin
  with Sender as TMenuItem do
    begin
      Checked := not Checked;
      if Checked then FormStyle := fsStayOnTop else FormStyle := fsNormal;
    end;
end;

procedure TLogViewForm.N3Click(Sender: TObject);
begin
  ListBox.Items.Clear;
end;

end.
