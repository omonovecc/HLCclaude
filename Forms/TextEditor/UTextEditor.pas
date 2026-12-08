unit UTextEditor;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, Menus, ComCtrls, ClipBrd,
  ToolWin, ImgList, UColorDialog;

type
  TTextEditorForm = class(TForm)
    TextEditorMenu: TMainMenu;
    FileNewItem: TMenuItem;
    FileOpenItem: TMenuItem;
    FileSaveItem: TMenuItem;
    FileSaveAsItem: TMenuItem;
    FilePrintItem: TMenuItem;
    FileCloseItem: TMenuItem;
    EditUndoItem: TMenuItem;
    EditCutItem: TMenuItem;
    EditCopyItem: TMenuItem;
    EditPasteItem: TMenuItem;
    OpenDialog: TOpenDialog;
    SaveDialog: TSaveDialog;
    PrintDialog: TPrintDialog;
    Ruler: TPanel;
    FontDialog1: TFontDialog;
    FirstInd: TLabel;
    LeftInd: TLabel;
    RulerLine: TBevel;
    RightInd: TLabel;
    N5: TMenuItem;
    EditFontItem: TMenuItem;
    Editor: TRichEdit;
    StatusBar: TStatusBar;
    ToolbarImages: TImageList;
    FileMenu: TMenuItem;
    EditMenu: TMenuItem;
    Panel1: TPanel;
    ToolBarGlobal: TToolBar;
    NewButton: TToolButton;
    OpenButton: TToolButton;
    SaveButton: TToolButton;
    ToolButton1: TToolButton;
    PrintButton: TToolButton;
    ToolButton5: TToolButton;
    UndoButton: TToolButton;
    CutButton: TToolButton;
    CopyButton: TToolButton;
    PasteButton: TToolButton;
    ToolButton3: TToolButton;
    FindButton: TToolButton;
    ReplaceButton: TToolButton;
    Panel2: TPanel;
    ToolBarText: TToolBar;
    FontName: TComboBox;
    ToolButton2: TToolButton;
    FontSize: TComboBox;
    ToolButton14: TToolButton;
    BoldButton: TToolButton;
    ItalicButton: TToolButton;
    UnderlineButton: TToolButton;
    ColorButton: TToolButton;
    ToolButton21: TToolButton;
    LeftAlign: TToolButton;
    CenterAlign: TToolButton;
    RightAlign: TToolButton;
    ToolButton25: TToolButton;
    BulletsButton: TToolButton;
    ToolButton6: TToolButton;
    SearchMenu: TMenuItem;
    SearchFindItem: TMenuItem;
    SearchReplaceItem: TMenuItem;
    SearchAgainItem: TMenuItem;
    ButtonSaveAndClose: TToolButton;
    ButtonWarp: TToolButton;
    FileSaveAndClose: TMenuItem;

    procedure SelectionChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure ShowHint(Sender: TObject);
    procedure FileNew(Sender: TObject);
    procedure FileOpen(Sender: TObject);
    procedure FileSave(Sender: TObject);
    procedure FileSaveAs(Sender: TObject);
    procedure FilePrint(Sender: TObject);
    procedure FileExit(Sender: TObject);
    procedure EditUndo(Sender: TObject);
    procedure EditCut(Sender: TObject);
    procedure EditCopy(Sender: TObject);
    procedure EditPaste(Sender: TObject);
    procedure RulerResize(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure BoldButtonClick(Sender: TObject);
    procedure ItalicButtonClick(Sender: TObject);
    procedure AlignButtonClick(Sender: TObject);
    procedure FontNameChange(Sender: TObject);
    procedure UnderlineButtonClick(Sender: TObject);
    procedure BulletsButtonClick(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure RulerItemMouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure RulerItemMouseMove(Sender: TObject; Shift: TShiftState; X,
      Y: Integer);
    procedure FirstIndMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure LeftIndMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure RightIndMouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure FormShow(Sender: TObject);
    procedure RichEditChange(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FontSizeChange(Sender: TObject);
    procedure EditFontItemClick(Sender: TObject);
    procedure ColorButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure EditorKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure SearchFindItemClick(Sender: TObject);
    procedure SearchReplaceItemClick(Sender: TObject);
    procedure SearchAgainItemClick(Sender: TObject);
    procedure ButtonSaveAndCloseClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ButtonWarpClick(Sender: TObject);
  private
    FFileName: string;
    FUpdating: Boolean;
    FDragOfs: Integer;
    FDragging: Boolean;
    FClipboardOwner: HWnd;
    function CurrText: TTextAttributes;
    procedure GetFontNames;
    procedure SetFileName(const FileName: String);
    procedure CheckFileSave;
    procedure SetupRuler;
    procedure SetEditRect;
    procedure UpdateCursorPos;
    procedure ClipboardChanged;
    procedure WMDropFiles(var Msg: TWMDropFiles); message WM_DROPFILES;
    procedure WMChangeCBChain(var Msg: TWMChangeCBChain); message WM_CHANGECBCHAIN;
    procedure WMDrawClipboard(var Msg: TWMDrawClipboard); message WM_DRAWCLIPBOARD;
    procedure PerformFileOpen(const AFileName: string);
    procedure SetModified(Value: Boolean);
    Function  HandleEvent(var Message: TMessage) : boolean;
  private
    SearchRec : record
      FindRepl    : boolean;
      TextA,TextB : string;
      Options     : TSearchTypes;
      Forw        : boolean;
    End;
    Title : string;
  public
    WasModified : boolean;
    Constructor CreateFromFile(aTitle,aFileName : string; aReadOnly : boolean);
    Procedure   LoadPhrase;
    Procedure   Search(aFindRepl : boolean);
    Procedure   SetCursor(X,Y : integer);
  end;

var
  TextEditorForm: TTextEditorForm;

implementation

uses
  RichEdit, ShellAPI, USystem,
  UCMConsts, Phrase, ULanguage, UMain, UFindDialog, UAnnotateForm;

const
  RulerAdj = 4/3;
  GutterWid = 6;

{$R *.DFM}

Constructor TTextEditorForm.CreateFromFile;
Begin
  Create(nil);
  With SearchRec do
    Begin
      FindRepl:=True;
      TextA   :='';
      TextB   :='';
      Options :=[];
      Forw    :=True;
    End;
  Title:=aTitle;
  if Title<>'' then
    Begin
      NewButton   .Enabled:=False;
      OpenButton  .Enabled:=False;
      FileNewItem .Enabled:=False;
      FileOpenItem.Enabled:=False;
      if aReadOnly then
        Begin
          Editor.ReadOnly:=True;
          SaveButton    .Enabled:=False;
          FileSaveItem  .Enabled:=False;
        End;
    End;
  SetFileName(aFileName);
End;

procedure TTextEditorForm.SelectionChange(Sender: TObject);
begin
  with Editor.Paragraph do
  try
    FUpdating := True;
    FirstInd.Left := Trunc(FirstIndent*RulerAdj)-4+GutterWid;
    LeftInd.Left := Trunc((LeftIndent+FirstIndent)*RulerAdj)-4+GutterWid;
    RightInd.Left := Ruler.ClientWidth-6-Trunc((RightIndent+GutterWid)*RulerAdj);
    BoldButton.Down := fsBold in Editor.SelAttributes.Style;
    ItalicButton.Down := fsItalic in Editor.SelAttributes.Style;
    UnderlineButton.Down := fsUnderline in Editor.SelAttributes.Style;
    BulletsButton.Down := Boolean(Numbering);
    FontSize.Text := IntToStr(Editor.SelAttributes.Size);
    FontName.Text := Editor.SelAttributes.Name;
    case Ord(Alignment) of
      0: LeftAlign.Down := True;
      1: RightAlign.Down := True;
      2: CenterAlign.Down := True;
    end;
    UpdateCursorPos;
  finally
    FUpdating := False;
  end;
end;

function TTextEditorForm.CurrText: TTextAttributes;
begin
  if Editor.SelLength > 0 then Result := Editor.SelAttributes
    else Result := Editor.DefAttributes;
end;

function EnumFontsProc(var LogFont: TLogFont; var TextMetric: TTextMetric;
  FontType: Integer; Data: Pointer): Integer; stdcall;
begin
  TStrings(Data).Add(LogFont.lfFaceName);
  Result := 1;
end;

procedure TTextEditorForm.GetFontNames;
var
  DC: HDC;
begin
  DC := GetDC(0);
  EnumFonts(DC, nil, @EnumFontsProc, Pointer(FontName.Items));
  ReleaseDC(0, DC);
  FontName.Sorted := True;
end;

procedure TTextEditorForm.SetFileName(const FileName: String);
Var
  S : string;
begin
  FFileName := FileName;
  if Title='' then S:=ExtractFileName(FileName)
    else S:=Title;
//  Caption := Format('%s - %s', [Ph(phTextEditorForm),S]);
  Caption:=S;
end;

procedure TTextEditorForm.CheckFileSave;
var
  SaveResp : Integer;
  S        : string;
begin
  if Title='' then S:=FFileName else S:=Title;
  if not Editor.Modified then Exit;
  SaveResp := MessageDlg(Format(Ph(phteQSaveChange), [S]),
    mtConfirmation, mbYesNoCancel, 0);
  case SaveResp of
    idYes    : FileSave(Self);
    idNo     : WasModified:=False;
    idCancel : Abort;
  end;
end;

procedure TTextEditorForm.SetupRuler;
var
  I: Integer;
  S: String;
begin
  SetLength(S, 201);
  I := 1;
  while I < 200 do
  begin
    S[I] := #9;
    S[I+1] := '|';
    Inc(I, 2);
  end;
  Ruler.Caption := S;
end;

procedure TTextEditorForm.SetEditRect;
var
  R: TRect;
begin
  with Editor do
  begin
    R := Rect(GutterWid, 0, ClientWidth-GutterWid, ClientHeight);
    SendMessage(Handle, EM_SETRECT, 0, Longint(@R));
  end;
end;

{ Event Handlers }

procedure TTextEditorForm.FormCreate(Sender: TObject);
begin
  WasModified:=False;
  LoadPhrase;
  Application.OnHint := ShowHint;
//  Editor.WordWrap:=AnnotateForm.Editor.WordWrap;
  OpenDialog.InitialDir := ExtractFilePath(ParamStr(0));
  SaveDialog.InitialDir := OpenDialog.InitialDir;
  SetFileName('Untitled');
  GetFontNames;
  SetupRuler;
  SelectionChange(Self);
  FClipboardOwner := SetClipboardViewer(Handle);
  Application.HookMainWindow(HandleEvent);
end;

procedure TTextEditorForm.ShowHint(Sender: TObject);
begin
  if Length(Application.Hint) > 0 then
  begin
    StatusBar.SimplePanel := True;
    StatusBar.SimpleText := Application.Hint;
  end
  else StatusBar.SimplePanel := False;
end;

procedure TTextEditorForm.FileNew(Sender: TObject);
begin
  SetFileName('Untitled');
  Editor.Lines.Clear;
  Editor.Modified := False;
  SetModified(False);
end;

procedure TTextEditorForm.PerformFileOpen(const AFileName: string);
begin
  if ExistFile(aFileName) then
    try
      Editor.Lines.LoadFromFile(AFileName);
    except
    end;
  SetFileName(AFileName);
  Editor.SetFocus;
  Editor.Modified := False;
  SetModified(False);
end;

procedure TTextEditorForm.FileOpen(Sender: TObject);
begin
  CheckFileSave;
  if OpenDialog.Execute then
  begin
    PerformFileOpen(OpenDialog.FileName);
    Editor.ReadOnly := ofReadOnly in OpenDialog.Options;
  end;
end;

procedure TTextEditorForm.FileSave(Sender: TObject);
begin
  if FFileName = '' then FileSaveAs(Sender)
    else
      Begin
        Editor.PlainText:=UpperCase(ExtractFileExt(FFileName))<>'.RTF';
        Editor.Lines.SaveToFile(FFileName);
        Editor.Modified:=False;
        SetModified(False);
      End;
end;

procedure TTextEditorForm.FileSaveAs(Sender: TObject);
begin
  if SaveDialog.Execute then
  begin
    if FileExists(SaveDialog.FileName) then
      if MessageDlg(Format(Ph(phteQOverwrite), [SaveDialog.FileName]),
        mtConfirmation, mbYesNoCancel, 0) <> idYes then Exit;
    Editor.PlainText:=UpperCase(ExtractFileExt(SaveDialog.FileName))<>'.RTF';
    Editor.Lines.SaveToFile(SaveDialog.FileName);
    if Title='' then
      Begin
        SetFileName(SaveDialog.FileName);
        Editor.Modified := False;
        SetModified(False);
      End;
  end;
end;

procedure TTextEditorForm.FilePrint(Sender: TObject);
begin
  if PrintDialog.Execute then
    Editor.Print(FFileName);
end;

procedure TTextEditorForm.FileExit(Sender: TObject);
begin
  Close;
end;

procedure TTextEditorForm.EditUndo(Sender: TObject);
begin
  with Editor do
    if HandleAllocated then SendMessage(Handle, EM_UNDO, 0, 0);
end;

procedure TTextEditorForm.EditCut(Sender: TObject);
begin
  Editor.CutToClipboard;
end;

procedure TTextEditorForm.EditCopy(Sender: TObject);
begin
  Editor.CopyToClipboard;
end;

procedure TTextEditorForm.EditPaste(Sender: TObject);
begin
  Editor.PasteFromClipboard;
end;

procedure TTextEditorForm.RulerResize(Sender: TObject);
begin
  RulerLine.Width := Ruler.ClientWidth - (RulerLine.Left*2);
end;

procedure TTextEditorForm.FormResize(Sender: TObject);
begin
  SetEditRect;
  SelectionChange(Sender);
end;

procedure TTextEditorForm.FormPaint(Sender: TObject);
begin
  SetEditRect;
end;

procedure TTextEditorForm.BoldButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  if BoldButton.Down then
    CurrText.Style := CurrText.Style + [fsBold]
  else
    CurrText.Style := CurrText.Style - [fsBold];
end;

procedure TTextEditorForm.ItalicButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  if ItalicButton.Down then
    CurrText.Style := CurrText.Style + [fsItalic]
  else
    CurrText.Style := CurrText.Style - [fsItalic];
end;

procedure TTextEditorForm.AlignButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  Editor.Paragraph.Alignment := TAlignment(TControl(Sender).Tag);
end;

procedure TTextEditorForm.FontNameChange(Sender: TObject);
begin
  if FUpdating then Exit;
  CurrText.Name := FontName.Items[FontName.ItemIndex];
end;

procedure TTextEditorForm.UnderlineButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  if UnderlineButton.Down then
    CurrText.Style := CurrText.Style + [fsUnderline]
  else
    CurrText.Style := CurrText.Style - [fsUnderline];
end;

procedure TTextEditorForm.BulletsButtonClick(Sender: TObject);
begin
  if FUpdating then Exit;
  Editor.Paragraph.Numbering := TNumberingStyle(BulletsButton.Down);
end;

procedure TTextEditorForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  try
    CheckFileSave;
  except
    CanClose := False;
  end;
end;

{ Ruler Indent Dragging }

procedure TTextEditorForm.RulerItemMouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FDragOfs := (TLabel(Sender).Width div 2);
  TLabel(Sender).Left := TLabel(Sender).Left+X-FDragOfs;
  FDragging := True;
end;

procedure TTextEditorForm.RulerItemMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if FDragging then
    TLabel(Sender).Left :=  TLabel(Sender).Left+X-FDragOfs
end;

procedure TTextEditorForm.FirstIndMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FDragging := False;
  Editor.Paragraph.FirstIndent := Trunc((FirstInd.Left+FDragOfs-GutterWid) / RulerAdj);
  LeftIndMouseUp(Sender, Button, Shift, X, Y);
end;

procedure TTextEditorForm.LeftIndMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FDragging := False;
  Editor.Paragraph.LeftIndent := Trunc((LeftInd.Left+FDragOfs-GutterWid) / RulerAdj)-Editor.Paragraph.FirstIndent;
  SelectionChange(Sender);
end;

procedure TTextEditorForm.RightIndMouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  FDragging := False;
  Editor.Paragraph.RightIndent := Trunc((Ruler.ClientWidth-RightInd.Left+FDragOfs-2) / RulerAdj)-2*GutterWid;
  SelectionChange(Sender);
end;

procedure TTextEditorForm.UpdateCursorPos;
var
  CharPos: TPoint;
begin
  CharPos.Y := SendMessage(Editor.Handle, EM_EXLINEFROMCHAR, 0,
    Editor.SelStart);
  CharPos.X := (Editor.SelStart -
    SendMessage(Editor.Handle, EM_LINEINDEX, CharPos.Y, 0));
  Inc(CharPos.Y);
  Inc(CharPos.X);
  StatusBar.Panels[0].Text :=
    Format('%s: %3d   %s: %3d', [Ph(phteLine),CharPos.Y,Ph(phteCol),CharPos.X]);

  // update the status of the cut and copy command
  CopyButton.Enabled := Editor.SelLength > 0;
  EditCopyItem.Enabled := CopyButton.Enabled;
  CutButton.Enabled := CopyButton.Enabled;
  EditCutItem.Enabled := CopyButton.Enabled;
end;

procedure TTextEditorForm.FormShow(Sender: TObject);
begin
  UpdateCursorPos;
  DragAcceptFiles(Handle, True);
  RichEditChange(nil);
  Editor.SetFocus;
  ClipboardChanged;
  PerformFileOpen(FFileName);
end;

procedure TTextEditorForm.WMDropFiles(var Msg: TWMDropFiles);
var
  CFileName: array[0..MAX_PATH] of Char;
begin
  try
    if DragQueryFile(Msg.Drop, 0, CFileName, MAX_PATH) > 0 then
    begin
      CheckFileSave;
      PerformFileOpen(CFileName);
      Msg.Result := 0;
    end;
  finally
    DragFinish(Msg.Drop);
  end;
end;

procedure TTextEditorForm.RichEditChange(Sender: TObject);
begin
  SetModified(Editor.Modified);
  UndoButton.Enabled := SendMessage(Editor.Handle, EM_CANUNDO, 0, 0) <> 0;
  EditUndoItem.Enabled := UndoButton.Enabled;
end;

procedure TTextEditorForm.SetModified(Value: Boolean);
begin
  if Value then
    WasModified:=True;
  if Value then StatusBar.Panels[1].Text := Ph(phteModified)
    else StatusBar.Panels[1].Text := '';
  MainForm.Modified:=Value;
end;

procedure TTextEditorForm.WMChangeCBChain(var Msg: TWMChangeCBChain);
begin
  if Msg.Remove = FClipboardOwner then FClipboardOwner := Msg.Next
  else SendMessage(FClipboardOwner, WM_CHANGECBCHAIN, Msg.Remove, Msg.Next);
  Msg.Result := 0;
end;

procedure TTextEditorForm.ClipboardChanged;
var
  I: Integer;
  Format: Word;
  E: Boolean;
begin
  // check to see if we can paste what's on the clipboard
  E := False;
  for I := 0 to Clipboard.FormatCount - 1 do
  begin
    Format := Clipboard.Formats[I];
    if SendMessage(Editor.Handle, EM_CANPASTE, Format, 0) <> 0 then
    begin
      E := True;
      Break;
    end;
  end;
  PasteButton.Enabled := E;
  EditPasteItem.Enabled := E;
end;

procedure TTextEditorForm.WMDrawClipboard(var Msg: TWMDrawClipboard);
begin
  SendMessage(FClipboardOwner, WM_DRAWCLIPBOARD, 0, 0);
  Msg.Result := 0;
  ClipboardChanged;
end;

procedure TTextEditorForm.FormDestroy(Sender: TObject);
begin
  // remove ourselves from the viewer chain
  Application.OnHint:=nil; 
  Application.UnhookMainWindow(HandleEvent);
  ChangeClipboardChain(Handle, FClipboardOwner);
end;

procedure TTextEditorForm.FontSizeChange(Sender: TObject);
begin
  if FUpdating then Exit;
  CurrText.Size := StrToInt(FontSize.Text);
end;

procedure TTextEditorForm.EditFontItemClick(Sender: TObject);
begin
  FontDialog1.Font.Assign(Editor.SelAttributes);
  if FontDialog1.Execute then
    CurrText.Assign(FontDialog1.Font);
  Editor.SetFocus;
end;

procedure TTextEditorForm.ColorButtonClick(Sender: TObject);
begin
  With TColorDialogForm.Create(nil) do
    try
      Left:=ColorButton.ClientOrigin.X;
      Top :=ColorButton.ClientOrigin.Y+ColorButton.Height+2;
      if ShowModal=mrOk then
        CurrText.Color:=Color;
    finally
      Free;
    End;
end;

Function  TTextEditorForm.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase   : LoadPhrase;
    cmSaveAll_Editor : FileSave(nil);
    cmIsAllSave      : Result:=Editor.Modified;
    cmPrepareToClose :
      Begin CheckFileSave; Result:=Editor.Modified; End;
  End;
End;

Procedure TTextEditorForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  SetFileName(FFileName);

  FileMenu         .Caption:=Ph(phteMFile                );
  FileNewItem      .Caption:=Ph(phteMFileNew             );
  FileOpenItem     .Caption:=Ph(phteMFileOpen            );
  FileSaveItem     .Caption:=Ph(phteMFileSave            );
  FileSaveAsItem   .Caption:=Ph(phteMFileSaveAs          );
  FileSaveAndClose .Caption:=Ph(phteMFileSaveAndClose    );
  FilePrintItem    .Caption:=Ph(phteMFilePrint           );
  FileCloseItem    .Caption:=Ph(phteMFileClose           );
  EditMenu         .Caption:=Ph(phteMEdit                );
  EditUndoItem     .Caption:=Ph(phteMEditUndo            );
  EditCutItem      .Caption:=Ph(phteMEditCut             );
  EditCopyItem     .Caption:=Ph(phteMEditCopy            );
  EditPasteItem    .Caption:=Ph(phteMEditPaste           );
  EditFontItem     .Caption:=Ph(phteMEditFont            );
  SearchMenu       .Caption:=Ph(phteMSearch              );
  SearchFindItem   .Caption:=Ph(phteMSearchFind          );
  SearchReplaceItem.Caption:=Ph(phteMSearchReplace       );
  SearchAgainItem  .Caption:=Ph(phteMSearchAgain         );

  FileNewItem      .Hint:=Ph(phteMHNew             );
  FileOpenItem     .Hint:=Ph(phteMHOpen            );
  FileSaveItem     .Hint:=Ph(phteMHSave            );
  FileSaveAsItem   .Hint:=Ph(phteMHSaveAs          );
  FilePrintItem    .Hint:=Ph(phteMHPrint           );
  FileCloseItem    .Hint:=Ph(phteMHClose           );
  EditUndoItem     .Hint:=Ph(phteMHUndo            );
  EditCutItem      .Hint:=Ph(phteMHCut             );
  EditCopyItem     .Hint:=Ph(phteMHCopy            );
  EditPasteItem    .Hint:=Ph(phteMHPaste           );
  EditFontItem     .Hint:=Ph(phteMHFont            );
  SearchFindItem   .Hint:=Ph(phteMHFind            );
  SearchReplaceItem.Hint:=Ph(phteMHReplace         );
  SearchAgainItem  .Hint:=Ph(phteMHAgain           );
  NewButton         .Hint:=Ph(phteHNew              );
  OpenButton        .Hint:=Ph(phteHOpen             );
  SaveButton        .Hint:=Ph(phteHSave             );
  ButtonSaveAndClose.Hint:=Ph(phteHSaveAndClose     );
  PrintButton       .Hint:=Ph(phteHPrint            );
  UndoButton        .Hint:=Ph(phteHUndo             );
  CutButton         .Hint:=Ph(phteHCut              );
  CopyButton        .Hint:=Ph(phteHCopy             );
  PasteButton       .Hint:=Ph(phteHPaste            );
  FindButton        .Hint:=Ph(phteHFind             );
  ReplaceButton     .Hint:=Ph(phteHReplace          );

  FontName         .Hint:=Ph(phteHFontName         );
  FontSize         .Hint:=Ph(phteHFontSize         );
  BoldButton       .Hint:=Ph(phteHBold             );
  ItalicButton     .Hint:=Ph(phteHItalic           );
  UnderlineButton  .Hint:=Ph(phteHUnderline        );
  ColorButton      .Hint:=Ph(phteHColor            );
  LeftAlign        .Hint:=Ph(phteHLeftAlign        );
  CenterAlign      .Hint:=Ph(phteHCenterAlign      );
  RightAlign       .Hint:=Ph(phteHRightAlign       );
  BulletsButton    .Hint:=Ph(phteHBullets          );
  ButtonWarp       .Hint:=Ph(phteHWrap             );
End;

procedure TTextEditorForm.FormActivate(Sender: TObject);
begin
  Application.OnHint := ShowHint;
end;

procedure TTextEditorForm.EditorKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key>31) and (Key=Byte('Q')) and (Shift=[ssCtrl]) then
    Begin
      SearchFindItem   .ShortCut:=ShortCut(Word('F'),[ssCtrl]);
      SearchReplaceItem.ShortCut:=ShortCut(Word('A'),[ssCtrl]);
    End
  else
    Begin
      SearchFindItem   .ShortCut:=ShortCut(Word('F'),[ssCtrl]);;
      SearchReplaceItem.ShortCut:=ShortCut(Word('H'),[ssCtrl]);
    End;
end;

Function FindPos(const SubStr,Str : string; Options : TSearchTypes; Forw : boolean) : integer;
Begin
  if Forw then
    Begin
      Result:=Pos(SubStr,Str);
    End
  else raise Exception.Create('');
End;

Procedure TTextEditorForm.Search(aFindRepl : boolean);
Var
  S : string;
  P1,P2,Len : integer;
Begin
  SearchFindItem   .ShortCut:=ShortCut(Word('F'),[ssCtrl]);;
  SearchReplaceItem.ShortCut:=ShortCut(Word('H'),[ssCtrl]);
  { Get word to find }
  S:=Editor.Text;
  P1:=Editor.SelStart; P2:=P1; Len:=Length(S);
  While Not (S[P1] in [' ',#10,#13]) do
    if P1=0 then Break else Dec(P1);
  Inc(P1);
  While Not (S[P2] in [' ',#10,#13]) do
    if P1=Len then Break else Inc(P2);
  S:=Copy(S,P1,P2-P1);
  { Dialog }
  FindDialogForm:=TFindDialogForm.Create(nil);
  try
    if FindDialogForm.Execute(S,aFindRepl)=mrOk then
      Begin
        With SearchRec do
          Begin
            FindRepl:=aFindRepl;
            TextA   :=FindDialogForm.Text .Text;
            TextB   :=FindDialogForm.TextR.Text;
            Options :=[];
            if FindDialogForm.CheckCase .Checked then Options:=[stMatchCase];
            if FindDialogForm.CheckWhole.Checked then Options:=[stWholeWord];
            Forw    :=FindDialogForm.CheckForward.Checked;
            if FindDialogForm.CheckEntire.Checked then Editor.SelStart:=0;
          End;
        SearchAgainItemClick(nil);
      End;
  finally
    FindDialogForm.Release;
    FindDialogForm:=nil;
  End;
  ActiveControl:=Editor;
  Editor.SetFocus;
End;

procedure TTextEditorForm.SearchFindItemClick(Sender: TObject);
begin
  Search(True);
end;

procedure TTextEditorForm.SearchReplaceItemClick(Sender: TObject);
begin
  Search(False);
end;

procedure TTextEditorForm.SearchAgainItemClick(Sender: TObject);

  Procedure AFindReplace;
  Var
    Pos   : integer;
    S     : string;
    Quest : boolean;
    N     : integer;
  Begin
    N:=0;
    FindDialogForm:=TFindDialogForm.Create(nil);
    try
      Quest:=FindDialogForm.CheckPromt.Checked;
      ActiveControl:=Editor;
      With SearchRec do
      While True do
        Begin
          Pos:=FindPos(TextA,
            Copy(Editor.Text,Editor.SelStart+Editor.SelLength+1,High(Integer)),
            Options,Forw);
          if Pos>0 then
            Begin
              Inc(N);
              Editor.SelStart :=Pos+Editor.SelLength+Editor.SelStart-1;
              Editor.SelLength:=Length(TextA);
              Editor.SetFocus;
              if Not FindRepl then   { Find }
                Begin
                  if Quest then
                    Case MessageDlg(Format(Ph(phteReplace),[TextA]),
                      mtConfirmation,mbYesNoCancel+[mbAll],0) of
                      mrYes    : ;
                      mrNo     : Continue;
                      mrCancel : Exit;
                      mrAll    :
                        Begin FindDialogForm.FAll:=True; Quest:=False; End;
                    End;
                  S:=Editor.Text;
                  Editor.Text:=Copy(S,1,Pos-1)+TextB+
                    Copy(S,Pos+Length(TextB),High(Integer));
                  Editor.SelStart:=Editor.SelStart+Editor.SelLength;
                  Editor.SelLength:=0;
                  Editor.SetFocus;
                  if Not FindDialogForm.FAll then Exit;
                End
              else Exit;
            End
          else
            Begin
              if N>0 then Exit;
              MessageDlg(Format(Ph(phteNotFound),[TextA]),mtInformation,[mbOk],0);
              Editor.SelStart:=Editor.SelStart+Editor.SelLength;
              Editor.SelLength:=0;
              Editor.SetFocus;
              Exit;
            End;
        End;
    finally
      FindDialogForm.Release;
      FindDialogForm:=nil;
    End;
  End;

begin
  AFindReplace;
  With Editor do
    Begin
      SelStart:=SelStart+SelLength;
      SelLength:=0;
      Focused;
    End;
end;

Procedure   TTextEditorForm.SetCursor(X,Y : integer);
Begin
  With Editor do
    Begin
      SelStart:=SendMessage(Handle, EM_LINEINDEX, Y-1, 0)+X-1;
      SelLength:=0;
      Focused;
    End;
End;

procedure TTextEditorForm.ButtonSaveAndCloseClick(Sender: TObject);
begin
  FileSave(Sender);
  FileExit(Sender);
end;

procedure TTextEditorForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Action:=caFree;
end;

procedure TTextEditorForm.ButtonWarpClick(Sender: TObject);
begin
//  AnnotateForm.Editor.WordWrap:=Not AnnotateForm.Editor.WordWrap;
//  Editor.WordWrap:=AnnotateForm.Editor.WordWrap;
end;

end.
