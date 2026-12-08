unit UCPUForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  USystem, CorpusModel, USections, StdCtrls, ExtCtrls,
  UHelp,
  UCPU;

type
  TFormCPU = class(TForm)
    PanelButton: TPanel;
    PanelGlobal: TPanel;
    ListBox: TListBox;
    ButtonEdit: TButton;
    ButtonNew: TButton;
    ButtonClose: TButton;
    procedure ButtonNewClick(Sender: TObject);
    procedure ButtonEditClick(Sender: TObject);
    procedure ButtonDeleteClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    Function  HandleEvent(var Message: TMessage) : boolean;
    procedure FormDestroy(Sender: TObject);
    procedure ListBoxKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ButtonCloseClick(Sender: TObject);
  private
    { Private declarations }
    Function  GetActive : TCPU;
  public
    { Public declarations }
    property Active : TCPU read GetActive;
    Procedure LoadPhrase;
  end;

var
  FormCPU: TFormCPU;

implementation

{$R *.DFM}
Uses
  UCPUEditForm, 
  ULanguage, Phrase, UMain;

/////////////////////// TForm ////////////////////////
Function    TFormCPU.GetActive : TCPU;
Var I : integer;
Begin
  Result:=nil;
  I:=ListBox.ItemIndex;
  if I<0 then
    if ListBox.Items.Count>0 then
      Begin
        I:=0;
        ListBox.ItemIndex:=I;
      End
    else Exit;
  Result:=Pointer(ListBox.Items.Objects[I]);
End;

Procedure TFormCPU.LoadPhrase;
Begin
               Caption:=Ph(phcpuTitle);
  ButtonNew   .Caption:=Ph(phNew     );
  ButtonEdit  .Caption:=Ph(phEdit_   );
  ButtonClose .Caption:=Ph(phClose   );
End;

procedure TFormCPU.ButtonNewClick(Sender: TObject);
Var
  C : TCPU;
  FileName : string; 
begin
  FileName:='';
  if not ChooseFile(Ph(phSelect),Ph(phINIExtension),'ini',FileName,True) then exit;
  C:=TCPU.Create('');
  try
    C.FileName:=FileName;
    TFormCPUEdit.Create_(C).Release;
    CPUList.Add(C);
    ListBox.Items.AddObject(C.Caption,C);
  except
    C.Free;
  End;
end;

procedure TFormCPU.ButtonEditClick(Sender: TObject);
Var
  I : integer;
  C : TCPU;
begin
  I:=ListBox.ItemIndex;
  if I<0 then Exit;
  C:=Pointer(ListBox.Items.Objects[I]);
  if Not Assigned(C) then Exit;
  TFormCPUEdit.Create_(C).Release;
end;

procedure TFormCPU.ButtonDeleteClick(Sender: TObject);
Var I : integer;
begin
  I:=ListBox.ItemIndex;
  if I<0 then Exit;
  CPUList.FreeItem(ListBox.Items.Objects[I]);
  ListBox.Items.Delete(I);
end;

procedure TFormCPU.FormActivate(Sender: TObject);
begin
  CPUList.UpdateEditor(ListBox);
end;

procedure TFormCPU.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
end;

procedure TFormCPU.FormDestroy(Sender: TObject);
begin
  Application.UnhookMainWindow(HandleEvent);
end;

Function  TFormCPU.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

procedure TFormCPU.ListBoxKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  Case Key of
    vk_Delete : ButtonDeleteClick(Sender);
    vk_Return : ButtonEditClick(Sender);
    vk_Insert : ButtonNewClick(Sender);
    else Exit;
  End;
  Key:=0;
end;

function TFormCPU.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TFormCPU.ButtonCloseClick(Sender: TObject);
begin
  WriteINIFile;
  Close;
end;

end.
