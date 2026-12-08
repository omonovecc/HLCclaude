unit UEnumeratesTypesEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, ExtCtrls, UMath,
  USystem, USections, UsecConsts, UCMConsts,
  UEnumerateType, UHelp, ComCtrls, Grids;

type
  TEnumeratesTypesForm = class(TForm)
    PageControl: TPageControl;
    PageMain: TTabSheet;
    List: TListBox;
    PanelButtons: TPanel;
    ButtonClose: TBitBtn;
    ButtonInsert: TBitBtn;
    ButtonDelete: TBitBtn;
    ButtonClear: TBitBtn;
    ButtonEdit: TBitBtn;
    ButtonChangeName: TBitBtn;
    ButtonSave: TBitBtn;
    ButtonLoad: TBitBtn;
    ButtonCopy: TBitBtn;
    PageEditor: TTabSheet;
    Grid: TStringGrid;
    PanelEButton: TPanel;
    ButtonESave: TBitBtn;
    ButtonEInsert: TBitBtn;
    ButtonEDelete: TBitBtn;
    ButtonEClear: TBitBtn;
    procedure ButtonInsertClick(Sender: TObject);
    procedure ButtonDeleteClick(Sender: TObject);
    procedure ButtonClearClick(Sender: TObject);
    procedure ButtonEditClick(Sender: TObject);
    procedure ListKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ListDblClick(Sender: TObject);
    procedure ButtonChangeNameClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ButtonLoadClick(Sender: TObject);
    procedure ButtonSaveClick(Sender: TObject);
    procedure ButtonCopyClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure ButtonCloseClick(Sender: TObject);
    procedure ButtonEInsertClick(Sender: TObject);
    procedure ButtonEDeleteClick(Sender: TObject);
    procedure ButtonEClearClick(Sender: TObject);
    procedure ButtonESaveClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure GridKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure PageControlChanging(Sender: TObject;
      var AllowChange: Boolean);
    procedure GridSetEditText(Sender: TObject; ACol, ARow: Integer;
      const Value: String);
  private
    { Private declarations }
    Procedure ChangeMode;
  public
    { Public declarations }
    Modified  : boolean; // For main
    ModifiedE : boolean; // For editor
    EditType  : TEnumType; // Editing type

    Procedure LoadPhrase;
    Procedure Rebuild;
    Function  HandleEvent(var Message: TMessage) : boolean;
    Procedure SaveDesktop(DSK : TSectionStrings);
    Procedure LoadDesktop(DSK : TSectionStrings);
  end;

var
  EnumeratesTypesForm: TEnumeratesTypesForm;

implementation

{$R *.DFM}
Uses
  Phrase, ULanguage, Math,
  UKBConsts, UDialog, UMain, UConsts;

Const
  clInput  = 1;
  clSystem = 2;
  clOutput = 3;

Procedure   TEnumeratesTypesForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phEnumeratesTypesForm);

  PageMain        .Caption:=Ph(phetList      );
  PageEditor      .Caption:=Ph(phetEditor    );

  ButtonClose     .Caption:=Ph(phetClose     );
  ButtonChangeName.Caption:=Ph(phetChangeName);
  ButtonEdit      .Caption:=Ph(phetEdit      );
  ButtonInsert    .Caption:=Ph(phetInsert    );
  ButtonDelete    .Caption:=Ph(phetDelete    );
  ButtonCopy      .Caption:=Ph(phetCopy      );
  ButtonClear     .Caption:=Ph(phetClear     );
  ButtonLoad      .Caption:=Ph(phLoad_       );
  ButtonSave      .Caption:=Ph(phSave_       );

  Grid.Cells[clInput ,0]:=Ph(pheiInput);
  Grid.Cells[clSystem,0]:='';
  Grid.Cells[clOutput,0]:=Ph(pheiOutput);

  ButtonESave  .Caption:=Ph(phSave  );
  ButtonEInsert.Caption:=Ph(phInsert);
  ButtonEDelete.Caption:=Ph(phDelete);
  ButtonEClear .Caption:=Ph(phClear );
End;

Procedure   TEnumeratesTypesForm.Rebuild;
Var I : integer;
Begin
  EditType := nil;
  List.Clear;
  With EnumeratesTypes do
    For I:=0 to Count-1 do
      List.Items.Add(Enumerates[I].Name);
End;

procedure TEnumeratesTypesForm.FormCreate(Sender: TObject);
begin
  // Прочитаем перечисляемые типы
  try InitEnumeratesTypes;
  except End;
  LoadPhrase;
  ChangeMode;
  Rebuild;
  Application.HookMainWindow(HandleEvent);
end;

Procedure TEnumeratesTypesForm.ChangeMode;
Begin
  ButtonDelete    .Enabled:=(ViewMode=vmEdit);
  ButtonClear     .Enabled:=ButtonDelete.Enabled;
  ButtonChangeName.Enabled:=ButtonDelete.Enabled;
End;

Function  TEnumeratesTypesForm.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmSaveDesktop  : SaveDesktop(TSectionStrings(Message.WParam));
    cmLoadDesktop  : LoadDesktop(TSectionStrings(Message.WParam));
    cmModeChange   : ChangeMode;
  End;
End;

Procedure TEnumeratesTypesForm.SaveDesktop(DSK : TSectionStrings);
Begin
  DSK.Clear;
  DSK.WriteInteger('Top'   ,Top   );
  DSK.WriteInteger('Left'  ,Left  );
  DSK.WriteInteger('Width' ,Width );
  DSK.WriteInteger('Height',Height);
  DSK.WriteInteger('ClientWidth' ,ClientWidth );
  DSK.WriteInteger('ClientHeight',ClientHeight);
  DSK.WriteBool   ('Show',Visible);

  DSK.WriteSection(secEnumeratesTypeWindow,nil);
end;

Procedure TEnumeratesTypesForm.LoadDesktop(DSK : TSectionStrings);
Begin
  DSK.ReadSection(secEnumeratesTypeWindow,nil);
  ClientWidth :=DSK.ReadInteger('ClientWidth' ,ClientWidth);
  ClientHeight:=DSK.ReadInteger('ClientHeight',ClientHeight);

  Top    :=DSK.ReadInteger('Top'   ,0);
  Left   :=DSK.ReadInteger('Left'  ,0);
  Width  :=DSK.ReadInteger('Width' ,Width);
  Height :=DSK.ReadInteger('Height',Height);
  Visible:=DSK.ReadBool   ('Show'  ,False);

  PageControl.ActivePage:=PageMain;
  Rebuild;
End;

procedure TEnumeratesTypesForm.ButtonInsertClick(Sender: TObject);
Var
  I : integer;
  S : string;
begin
  I:=List.ItemIndex; Inc(I);
  S:=InputBox(CStrToStr(Ph(phetDName)),Ph(phetDName),'');
  if S='' then Exit;
  if Assigned(EnumeratesTypes.GetEnumType(S)) then
    raise Exception.Create(Format(Ph(phetEnumeratesWasCreated),[S]));
  EnumeratesTypes[I]:=TEnumType.Create(S);
  List.Items.Insert(I,S);
  Modified:=True;
end;

procedure TEnumeratesTypesForm.ButtonDeleteClick(Sender: TObject);
Var I : integer;
begin
  I:=List.ItemIndex;
  if I<0 then Exit;
  With EnumeratesTypes do
    DelEnumType(GetEnumType(List.Items[I]));
  List.Items.Delete(I);
  Modified:=True;
end;

procedure TEnumeratesTypesForm.ButtonClearClick(Sender: TObject);
begin
  EnumeratesTypes.Clear;
  List.Items.Clear;
end;

procedure TEnumeratesTypesForm.ButtonEditClick(Sender: TObject);
Var
  I,J : integer;
  S   : string;
begin
  I:=List.ItemIndex;
  if I<0 then Exit;
  EditType:=EnumeratesTypes[I];
  Grid.RowCount:=Max(2,EditType.Count+1);
  For I:=1 to EditType.Count do
    Begin
      S:=EditType[I-1].Input;
      J:=Pos(',',S);
      if J>0 then
        Begin
          Grid.Cells[clSystem,I]:=Copy(S,J+1,Length(S));
          S:=Copy(S,1,J-1);
        End;
      Grid.Cells[clInput ,I]:=S;
      Grid.Cells[clOutput,I]:=EditType[I-1].Output;
    End;
  ModifiedE:=False;
  PageControl.ActivePage:=PageEditor;
  FormResize(Self);
end;

procedure TEnumeratesTypesForm.ListKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift=[] then
    Case Key of
      kbEnter : ButtonEditClick(Sender);
      kbIns   : ButtonInsertClick(Sender);
      kbDel   : ButtonDeleteClick(Sender);
    End;
end;

procedure TEnumeratesTypesForm.ListDblClick(Sender: TObject);
begin
  ButtonEditClick(Sender);
end;

procedure TEnumeratesTypesForm.ButtonChangeNameClick(Sender: TObject);
Var
  I : integer;
  S : string;
begin
  I:=List.ItemIndex;
  if I<0 then Exit;
  S:=InputBox(CStrToStr(Ph(phetDName)),Ph(phetDName),EnumeratesTypes[I].Name);
  if S=EnumeratesTypes[I].Name then Exit;
  if S='' then Exit;
  if Assigned(EnumeratesTypes.GetEnumType(S)) then
    raise Exception.Create(Format(Ph(phetEnumeratesWasCreated),[S]));
  EnumeratesTypes[I].Name:=S;
  List.Items[I]:=S;
  Modified:=True;
end;

function TEnumeratesTypesForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TEnumeratesTypesForm.ButtonLoadClick(Sender: TObject);
Var
  ET : TEnumeratesTypes;
  FileName : string;
  DSK : TSectionStrings;
begin
  if Not ChooseFile(Ph(phmfDesktop),Ph(phDesktopFileExtension),EnvironmentExt,FileName,True) then Exit;
//  if Not ChooseFile(Ph(phetLoadEnumeratesTypes),Ph(phEnumeratesExtension),EnumExt,FileName,True) then Exit;
  ET:=TEnumeratesTypes.Create;
  try
    DSK := TSectionStrings.Create;
    try
      DSK.LoadFromFile(FileName);
      ET.Load(DSK);
    finally
      DSK.Free;
    end;
    EnumeratesTypes.AddFrom(ET);
    Modified:=True;
    Rebuild;
  finally
    ET.Free;
  End;
end;

procedure TEnumeratesTypesForm.ButtonSaveClick(Sender: TObject);
Var
  FileName : string;
  DSK : TSectionStrings;
begin
  if Not ChooseFile(Ph(phmfDesktop),Ph(phDesktopFileExtension),EnvironmentExt,FileName,False) then Exit;
//  if Not ChooseFile(Ph(phetSaveEnumeratesTypes),Ph(phEnumeratesExtension),EnumExt,FileName,False) then Exit;
  DSK := TSectionStrings.Create;
  try
    DSK.LoadFromFile(FileName);
    EnumeratesTypes.Store(DSK);
    DSK.SaveToFile(FileName);
  finally
    DSK.Free;
  end;
end;

procedure TEnumeratesTypesForm.ButtonCopyClick(Sender: TObject);
Var
  S  : string;
  I  : integer;
  ET : TEnumType;
begin
  I:=List.ItemIndex;
  if I<0 then Exit;
  ET:=EnumeratesTypes.GetEnumType(List.Items[I]);
  Inc(I);
  S:=InputBox(CStrToStr(Ph(phetDName)),Ph(phetDName),'');
  if S='' then Exit;
  if Assigned(EnumeratesTypes.GetEnumType(S)) then
    raise Exception.Create(Format(Ph(phetEnumeratesWasCreated),[S]));
  ET:=ET.CopyTo;
  try
    ET.Name:=S;
    EnumeratesTypes[I]:=ET;
  except
    ET.Free;
  End;
  List.Items.Insert(I,S);
  Modified:=True;
end;

procedure TEnumeratesTypesForm.ButtonCloseClick(Sender: TObject);
begin
  Hide;
end;

procedure TEnumeratesTypesForm.ButtonEInsertClick(Sender: TObject);
Var I : integer;
begin
  With Grid do
    Begin
      RowCount:=RowCount+1;
      For I:=RowCount-1 downto Row+2 do Rows[I]:=Rows[I-1];
      Rows[Row+1].Clear;
      Row:=Row+1;
    End;
end;

procedure TEnumeratesTypesForm.ButtonEDeleteClick(Sender: TObject);
Var I : integer;
begin
  With Grid do
    Begin
      For I:=Row to RowCount-1 do Rows[I]:=Rows[I+1];
      if RowCount>2 then RowCount:=RowCount-1
        else Rows[Row].Clear;
    End;
end;

procedure TEnumeratesTypesForm.ButtonEClearClick(Sender: TObject);
begin
  With Grid do
    Begin
      RowCount:=2;
      Rows[1].Clear;
    End;
end;

procedure TEnumeratesTypesForm.ButtonESaveClick(Sender: TObject);
Var
  I : integer;
  S : string;
begin
  if EditType = nil then exit;
  EditType.Clear;
  With Grid do
    For I:=1 to RowCount-1 do
      Begin
        S:=Cells[clSystem,I];
        if Length(S)>0 then S:=','+S;
        EditType.AddType(Cells[clInput,I]+S,Cells[clOutput,I]);
      End;
  ModifiedE:=False;
end;

procedure TEnumeratesTypesForm.FormResize(Sender: TObject);
begin
  Grid.ColWidths[clSystem]:=30;
  Grid.ColWidths[clInput]:=(Grid.Width-Grid.ColWidths[0]-8-Grid.ColWidths[clSystem]) div 2;
  Grid.ColWidths[clOutput]:=Grid.ColWidths[1];
end;

procedure TEnumeratesTypesForm.GridKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  Case Key of
    vk_Insert : if Shift=[] then ButtonEInsertClick(Sender);
    68        : if ssCtrl in Shift then ButtonEDeleteClick(Sender);
  End;
end;

procedure TEnumeratesTypesForm.PageControlChanging(Sender: TObject;
  var AllowChange: Boolean);
begin
  if PageControl.ActivePage=PageEditor then
    Begin
      if ModifiedE then
        Case MessageDlg(Ph(phetSaveEnumerateType),mtConfirmation,mbYesNoCancel,0) of
          mrYes : ButtonESaveClick(Self);
          mrNo  : ModifiedE:=False;
          else Begin AllowChange:=False; Exit; End;
        End;
    End
  else
    if AllowChange then
      Begin
        ButtonEditClick(Self);
        AllowChange:=False;
      End;
end;

procedure TEnumeratesTypesForm.GridSetEditText(Sender: TObject; ACol,
  ARow: Integer; const Value: String);
begin
  ModifiedE:=True;
end;

end.
