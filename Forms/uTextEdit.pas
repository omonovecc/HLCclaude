unit uTextEdit;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, uHIComps, ExtCtrls, ComCtrls,
  uScheme;

type
  TFormEditText = class(TForm)
    Panel1: TPanel;
    LabelColor: TLabel;
    EditColor: TEditColor;
    LabelSize: TLabel;
    EditSize_: TEdit;
    EditSize: TUpDown;
    EditText: TMemo;
    GroupBoxStyle: TGroupBox;
    EditBold: TCheckBox;
    EditItalic: TCheckBox;
    EditStrikeOut: TCheckBox;
    EditUnderline: TCheckBox;
    EditWordBreak: TCheckBox;
    LabelHorizontal: TLabel;
    EditHorAlign: TComboBox;
    LabelBkColor: TLabel;
    EditBkColor: TEditColor;
    Panel2: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    EditTransparent: TCheckBox;
  private
    { Private declarations }
  public
    { Public declarations }
    constructor Create_(Item : TSchemeText);
  end;

var
  FormEditText: TFormEditText;

implementation

{$R *.DFM}

uses
  Phrase, uLanguage;

{ TFormEditText }

constructor TFormEditText.Create_(Item: TSchemeText);
  procedure SetBit(var I : integer; BitMask : integer; fSet : boolean);
  begin
    if fSet then I:=I or BitMask
      else I:=I and not BitMask;
  end;
begin
  Create(Application);

  LabelColor.Caption:=Ph(phColor);
  LabelBkColor.Caption:=Ph(phBkColor);
  LabelSize.Caption:=Ph(phSize);
  LabelHorizontal.Caption:=Ph(phHorizontal);
  EditBold.Caption:=Ph(phBold);
  EditItalic.Caption:=Ph(phItalic);
  EditUnderline.Caption:=Ph(phUnderline);
  EditStrikeOut.Caption:=Ph(phStrikeOut);
  EditWordbreak.Caption:=Ph(phWordBreak);
  EditTransparent.Caption:=Ph(phTransparent);
  ButtonOk.Caption:=Ph(phOk);
  ButtonCancel.Caption:=Ph(phCancel);

  EditColor.ColorValue:=Item.Color;
  EditBkColor.ColorValue:=Item.BkColor;

  EditSize.Position:=Item.Size;
  if Item.TextAttr and DT_Right<> 0 then EditHorAlign.ItemIndex:=1
    else
  if Item.TextAttr and DT_Center <> 0 then EditHorAlign.ItemIndex:=2
    else EditHorAlign.ItemIndex:=0;

  EditBold.Checked:=fsBold in Item.Style;
  EditItalic.Checked:=fsItalic in Item.Style;
  EditUnderline.Checked:=fsUnderline in Item.Style;
  EditStrikeout.Checked:=fsStrikeOut in Item.Style;
  EditWordBreak.Checked:=Item.TextAttr and DT_WordBreak <> 0;

  EditTransparent.Checked := Item.Transparent;

  EditText.Lines.Text:=Item.Text;

  if ShowModal<>mrOk then Abort;

  Item.Color:=EditColor.ColorValue;
  Item.BkColor:=EditBkColor.ColorValue;
  Item.Size:=EditSize.Position;

  SetBit(Item.TextAttr,DT_Left,EditHorAlign.ItemIndex=0);
  SetBit(Item.TextAttr,DT_Right,EditHorAlign.ItemIndex=1);
  SetBit(Item.TextAttr,DT_Center,EditHorAlign.ItemIndex=2);
  SetBit(Item.TextAttr,DT_WordBreak,EditWordBreak.Checked);

  if EditBold.Checked then Include(Item.Style,fsBold) else Exclude(Item.Style,fsBold);
  if EditItalic.Checked then Include(Item.Style,fsItalic) else Exclude(Item.Style,fsItalic);
  if EditUnderline.Checked then Include(Item.Style,fsUnderline) else Exclude(Item.Style,fsUnderline);
  if EditStrikeout.Checked then Include(Item.Style,fsStrikeout) else Exclude(Item.Style,fsStrikeout);

  Item.Transparent := EditTransparent.Checked;

  Item.Text:=EditText.Lines.Text;
end;

end.
