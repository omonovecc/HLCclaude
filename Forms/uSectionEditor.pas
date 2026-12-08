unit uSectionEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, uHidablePanel, uHelp;

type
  TFormSectionEditor = class(TForm)
    Splitter1: TSplitter;
    Panel1: TPanel;
    List: TListBox;
    btnOk: TButton;
    btnCancel: TButton;
    btnNew: TButton;
    btnDelete: TButton;
    Panel2: TPanel;
    Memo: TMemo;
    HidablePanel1: THidablePanel;
    MemoPreview: TMemo;
    procedure ListClick(Sender: TObject);
    procedure btnNewClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
    Strs : TStrings;
    constructor Create_(aStrs : TStrings);
    destructor Destroy; override;
  end;

var
  FormSectionEditor: TFormSectionEditor;

implementation

{$R *.DFM}

uses uLanguage, Phrase;

{ TForm5 }

constructor TFormSectionEditor.Create_(aStrs: TStrings);
var
  i : integer;
  s : string;
begin
  if aStrs = nil then abort;
  Create(nil);
  Strs := TStringList.Create;
  for i := 0 to aStrs.Count-1 do
    begin
      s := aStrs.Names[i];
      if s <> '' then
        begin
          List.Items.Add(s);
          Strs.Add(aStrs[i]);
        end;
    end;

  Caption := Ph(phSectionEditor);
  btnNew.Caption := Ph(phNew);
  btnDelete.Caption := Ph(phDelete);
  btnOk.Caption := Ph(phOk);
  btnCancel.Caption := Ph(phCancel);
  MemoPreview.Lines.Text := Strs.Text;

  if ShowModal <> mrOk then abort;
  ListClick(nil);
  
  aStrs.Assign(Strs);
end;

destructor TFormSectionEditor.Destroy;
begin
  inherited;
  Strs.Free;
end;

procedure TFormSectionEditor.ListClick(Sender: TObject);
var
  i : integer;
begin
  // if data was load
  if Memo.Hint <> '' then
    begin
      Strs.Values[Memo.Hint] := Memo.Text;
      MemoPreview.Lines.Assign(Strs);
    end;
  // if needed then change data
  i := List.ItemIndex;
  if i < 0 then exit;
  Memo.Hint := List.Items[i];
  Memo.Lines.Text := Strs.Values[Memo.Hint];
end;

procedure TFormSectionEditor.btnNewClick(Sender: TObject);
var
  i : integer;
  s : string;
begin
  s := InputBox('Input name', 'Name', '');
  if s = '' then exit;
  if Strs.IndexOf(s) >= 0 then raise Exception.Create('Parameter with same name already created');

  i := List.ItemIndex;
  if i < 0 then i := 0;

  Strs.Insert(i, s+'=');
  List.Items.Insert(i, s);
  List.ItemIndex := i;
  ListClick(nil);
end;

procedure TFormSectionEditor.btnDeleteClick(Sender: TObject);
var
  i : integer;
begin
  i := List.ItemIndex;
  if i < 0 then exit;
  Memo.Hint := '';
  Memo.Lines.Clear;
  Strs.Delete(i);
  List.Items.Delete(i);
end;

function TFormSectionEditor.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  StartHelp(Self);
  Result:=True;
end;

end.
