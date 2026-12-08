unit UColorEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, ColorGrd, StdCtrls, Checklst, UImageWithScroll, UPalette, Spin,
  Buttons, SystemPlus, UHelp;

type
  TDrawProcedure = Procedure (Image : TImageWithScroll; Palette : TPalette);
  TDefaultPalette = Function : TPalette;

  TColorEditorForm = class(TForm)
    PanelList: TPanel;
    LabelElements_: TLabel;
    List: TListBox;
    PanelEditor: TPanel;
    PanelColors: TPanel;
    Color: TColorGrid;
    GroupText: TGroupBox;
    CheckBold: TCheckBox;
    CheckItalic: TCheckBox;
    CheckUnderline: TCheckBox;
    FontName: TComboBox;
    Size: TSpinEdit;
    PanelImage: TPanel;
    Image: TImageWithScroll;
    PanelBottom: TPanel;
    Bevel1: TBevel;
    ButtonOk: TBitBtn;
    ButtonCancel: TBitBtn;
    ButtonLoad: TSpeedButton;
    ButtonSave: TSpeedButton;
    ButtonDefault: TSpeedButton;
    LabelColor: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ListClick(Sender: TObject);
    procedure ColorChange(Sender: TObject);
    procedure ButtonLoadClick(Sender: TObject);
    procedure ButtonSaveClick(Sender: TObject);
    procedure ButtonDefaultClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    FDrawProc : TDrawProcedure;
    FDefProc  : TDefaultPalette;
    FSelect   : integer;
    FLock     : boolean;
    Procedure SetColors(aEnabled : boolean;
                eColor : boolean; aColor : TColor;
                eBkColor : boolean; aBkColor : TColor);
    Procedure SetText(aEnabled : boolean;
                aName : string; aSize : integer;
                aStyles : TFontStyles);
    Procedure GetData;
    Procedure SetData;
    Procedure Build(P : TPalette);
  public
    FPalette  : TPalette;
    { Public declarations }
    Constructor Create_(Palette   : TPalette;
                        aDrawProc : TDrawProcedure;
                        aDefProc  : TDefaultPalette);
    Procedure   LoadPhrase;
    Procedure   Draw;
  end;

{$IFNDEF NoColor}
var
  ColorEditorForm: TColorEditorForm;
{$ENDIF}

implementation

{$R *.DFM}
Uses
  UConsts, USystem, UMain, Phrase, ULanguage;

procedure   TColorEditorForm.Build(P : TPalette);
var
  S : string;
  I : integer;
begin
  List.Items.Clear;
  for I:=0 to Palette.Count-1 do
    begin
      S:=Palette[I].Name;
      if S<>'' then
        List.Items.AddObject(S,Pointer(I));
    end;
  if List.Items.Count=0 then Abort;
  FSelect:=-1;
  SetColors(False,False,0,False,0);
  SetText  (False,'',0,[]);
end;

Constructor TColorEditorForm.Create_;
Var
  I : integer;
Begin
  Create(nil);
  FDrawProc:=aDrawProc;
  FDefProc :=aDefProc;
  ButtonDefault.Enabled:=Assigned(FDefProc);
  FPalette:=TPalette.Create;
  For I:=0 to Palette.Count-1 do
    FPalette.NewColor(I,Palette[I].CopyTo);
  Build(FPalette); Draw;
  if ShowModal=mrCancel then Abort;
End;

Procedure   TColorEditorForm.Draw;
Begin
  if Assigned(FDrawProc) then
    FDrawProc(Image,FPalette);
End;

Procedure   TColorEditorForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phColorEditorForm);
  ButtonLoad    .Hint   :=Ph(phceHLoad         );
  ButtonSave    .Hint   :=Ph(phceHSave         );
  ButtonDefault .Hint   :=Ph(phceHDefault      );
  LabelElements_.Caption:=Ph(phceElements      )+' :';
  LabelColor    .Caption:=Ph(phceColor         )+' :';
  GroupText     .Caption:=Ph(phceTextAttributes);
  CheckBold     .Caption:=Ph(phtpBold          );
  CheckItalic   .Caption:=Ph(phtpItalic        );
  CheckUnderLine.Caption:=Ph(phtpUnderLine     );
  ButtonOk      .Caption:=Ph(phOk              );
  ButtonCancel  .Caption:=Ph(phCancel          );
End;

function EnumFontsProc(var LogFont: TLogFont; var TextMetric: TTextMetric;
  FontType: Integer; Data: Pointer): Integer; stdcall;
begin
  TStrings(Data).Add(LogFont.lfFaceName);
  Result := 1;
end;

procedure   TColorEditorForm.FormCreate(Sender: TObject);
var
  DC: HDC;
begin
  LoadPhrase;
  FSelect:=-1;
  DC := GetDC(0);
  EnumFonts(DC, nil, @EnumFontsProc, Pointer(FontName.Items));
  ReleaseDC(0, DC);
  FontName.Sorted := True;
  SetColors(False,False,0,False,0);
  SetText(False,'',0,[]);
end;

procedure TColorEditorForm.FormDestroy(Sender: TObject);
begin
  FPalette.Free;
end;

Procedure TColorEditorForm.SetColors(aEnabled : boolean; eColor : boolean;
            aColor : TColor; eBkColor : boolean; aBkColor : TColor);
Begin
  LabelColor.Enabled :=aEnabled;
  Color.Enabled      :=aEnabled;
  if Not Enabled then Exit;
//  LabelColor.eColor;
  Color.ForegroundEnabled:=eColor;
  Color.ForegroundIndex  :=ColorToIndex(aColor);
  Color.BackgroundEnabled:=eBkColor;
  Color.BackgroundIndex  :=ColorToIndex(aBkColor);
End;

Procedure TColorEditorForm.SetText(aEnabled : boolean; aName : string;
            aSize : integer; aStyles : TFontStyles);
Begin
  GroupText     .Enabled:=aEnabled;
  FontName      .Enabled:=aEnabled;
  Size          .Enabled:=aEnabled;
  CheckBold     .Enabled:=aEnabled;
  CheckItalic   .Enabled:=aEnabled;
  CheckUnderline.Enabled:=aEnabled;
  if Not aEnabled then Exit;
  FontName.ItemIndex:=FontName.Items.IndexOf(aName);
  Size.Value    :=aSize;
  CheckBold     .Checked:=fsBold      in aStyles;
  CheckItalic   .Checked:=fsItalic    in aStyles;
  CheckUnderline.Checked:=fsUnderline in aStyles;
End;

Procedure TColorEditorForm.GetData;
  Function aGetSize : integer;
  Begin
    try
      Result:=Size.Value;
    except
      Result:=8;
    End;
  End;
  Function aGetStyle : TFontStyles;
  Begin
    Result:=[];
    if CheckBold     .Checked then Result:=Result+[fsBold];
    if CheckItalic   .Checked then Result:=Result+[fsItalic];
    if CheckUnderline.Checked then Result:=Result+[fsUnderline];
  End;
Begin
  if FSelect<0 then Exit;
  With FPalette.Items[FSelect] do
    Case IType of
      pitLine  :
        FPalette.NewColor(FSelect,TPaletteItem.CreateLine(
          Name,IndexToColor(Self.Color.ForegroundIndex)));
      pitShape :
        FPalette.NewColor(FSelect,TPaletteItem.CreateShape(
          Name,IndexToColor(Self.Color.ForegroundIndex),
          IndexToColor(Self.Color.BackgroundIndex)));
      pitText  :
        FPalette.NewColor(FSelect,TPaletteItem.CreateText(
          Name,IndexToColor(Self.Color.ForegroundIndex),
          aGetSize,Self.FontName.Text,aGetStyle));
      pitAll :
        FPalette.NewColor(FSelect,TPaletteItem.CreateAll(
          Name,IndexToColor(Self.Color.ForegroundIndex),
          IndexToColor(Self.Color.BackgroundIndex),
          aGetSize,Self.FontName.Text,aGetStyle));
    End;
End;

Procedure TColorEditorForm.SetData;
Begin
  if FSelect<0 then Exit;
  FLock:=True;
  With FPalette.Items[FSelect] do
    Case IType of
      pitLine  :
        Begin
          SetColors(True,True,Color,False,0);
          SetText(False,'',0,[]);
        End;
      pitShape :
        Begin
          SetColors(True,True,Color,True,BkColor);
          SetText(False,'',0,[]);
        End;
      pitText  :
        Begin
          SetColors(True,True,Color,False,BkColor);
          SetText(True,FontName,Size,FontStyles);
        End;
      pitAll :
        Begin
          SetColors(True,True,Color,True,BkColor);
          SetText(True,FontName,Size,FontStyles);
        End;
    End;
  FLock:=False;
End;

procedure TColorEditorForm.ListClick(Sender: TObject);
begin
  if FSelect=List.ItemIndex then Exit;
  GetData;
  FSelect:=Longint(List.Items.Objects[List.ItemIndex]);
  SetData;
end;

procedure TColorEditorForm.ColorChange(Sender: TObject);
begin
  if FLock then Exit;
  GetData;
  Draw;
end;

procedure TColorEditorForm.ButtonLoadClick(Sender: TObject);
Var
  S : string;
  P : TPalette;
  Stream : TNStream;
begin
  S:='';
  if Not ChooseFile(Ph(phChoosePaletteFile),Ph(phPaletteFileExtension),
    '.pld',S,True) then Exit;
  P:=nil;
  Stream:=TNStream.Create(S,fmOpenRead+fmShareDenyWrite);
  try
    P:=TPalette.Load(Stream,sgPalette);
    Build(P);
    FPalette.Free; FPalette:=P; P:=nil; Draw;
  finally
    Stream.Free; P.Free;
  End;
end;

procedure TColorEditorForm.ButtonSaveClick(Sender: TObject);
Var
  Stream : TNStream;
  S      : string;
begin
  S:='';
  if Not ChooseFile(Ph(phChoosePaletteFile),Ph(phPaletteFileExtension),
    '.pal',S,False) then Exit;
  Stream:=TNStream.Create(S,fmCreate);
  try
    FPalette.Store(Stream,sgPalette);
  finally
    Stream.Free;
  End;
end;

procedure TColorEditorForm.ButtonDefaultClick(Sender: TObject);
Var
  P : TPalette;
begin
  P:=FDefProc;
  try
    Build(P);
    FPalette.Free; FPalette:=P; P:=nil; Draw;
  finally
    P.Free;
  End;
end;

function TColorEditorForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

end.
