unit USelectLine;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, ComCtrls, ImgList;

type
  TSelectLineForm = class(TForm)
    PanelButton: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    StaticHelp: TStaticText;
    ListView: TListView;
    ImageList1: TImageList;
    procedure ListBoxDblClick(Sender: TObject);
  private
    { Private declarations }
    FPos,dx : integer;
    Function GetFirstSelect : integer;
    Function GetLastSelect : integer;
    Function GetNextSelect : integer;
  public
    { Public declarations }
    property FirstSelected : integer read GetFirstSelect;
    property LastSelected : integer read GetLastSelect;
    property NextSelected : integer read GetNextSelect;
    Constructor Create_(const Title : string; List : TStrings; MultiSelect, Files : boolean);
    Procedure LoadPhrase;
  end;

var
  SelectLineForm: TSelectLineForm;

function SelectStrings(const Title : string; List : TStrings; Clear,MultiSelect : boolean; Files : boolean = False) : boolean;

implementation

{$R *.DFM}
Uses
  Phrase, ULanguage;

function SelectStrings(const Title : string; List : TStrings; Clear,MultiSelect : boolean; Files : boolean = False) : boolean;
var I : integer;
begin
  Result:=True;
  try
    With TSelectLineForm.Create_(Title,List,MultiSelect,Files) do
      try
        for I:=0 to List.Count-1 do
          List.Objects[I] := Pointer(ListView.Items.Item[i].Selected)
      finally
        Free;
      end;
    if Clear then
      For I:=List.Count-1 downto 0 do
        if List.Objects[I]=nil then List.Delete(I);
  except
    Result:=False;
  end;
end;

Constructor TSelectLineForm.Create_(const Title : string; List : TStrings; MultiSelect, Files : boolean);
var
  i : integer;
Begin
  Create(nil);
  StaticHelp.Caption := Ph(phNoticeSelect);
  ListView.MultiSelect := MultiSelect;
               Caption := Title;
  ButtonOk    .Caption := Ph(phOk);
  ButtonCancel.Caption := Ph(phCancel);
  if Files then ListView.ViewStyle := vsReport
    else
      begin ListView.Columns.Delete(1); ListView.ViewStyle := vsReport; end; 
  for i := 0 to List.Count-1 do
    with ListView.Items.Add do
      begin
        if Files then
          begin
            Caption := ChangeFileExt(ExtractFileName(List[i]),'');
            SubItems.Add(List[i]);
         end
        else
          Caption := List[i];
      end;
  LoadPhrase;
  if ShowModal = mrCancel then Abort;
End;

Procedure   TSelectLineForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  ButtonOk.Caption    :=Ph(phOk);
  ButtonCancel.Caption:=Ph(phCancel);
End;

Function TSelectLineForm.GetFirstSelect : integer;
Begin
  dx:=1; FPos:=-1;
  Result:=GetNextSelect;
End;

Function TSelectLineForm.GetLastSelect : integer;
Begin
  dx:=-1; FPos:=ListView.Items.Count;
  Result:=GetNextSelect;
End;

Function TSelectLineForm.GetNextSelect : integer;
Begin
  Repeat
    Inc(FPos,dx);
    if (FPos<0) or (FPos>=ListView.Items.Count) then
      Begin FPos:=-1; Break; End;
    if ListView.Items.Item[FPos].Selected then Break;
  Until False;
  Result:=FPos;
End;

procedure TSelectLineForm.ListBoxDblClick(Sender: TObject);
begin
  ModalResult:=mrOk;
end;

end.
