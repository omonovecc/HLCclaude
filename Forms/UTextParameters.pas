unit UTextParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin, ExtCtrls, UImageWithScroll, UFontName, Buttons,
  Keys,
  UHelp,
  UCorpus, uHIComps, ComCtrls;

type
  TTextParametersForm = class(TForm)
    PanelText: TPanel;
    Image: TImageWithScroll;
    GroupBoxStyle: TGroupBox;
    CheckBoxBold: TCheckBox;
    CheckBoxItalic: TCheckBox;
    CheckBoxStrikeout: TCheckBox;
    CheckBoxUnderline: TCheckBox;
    LabelText: TLabel;
    EditText: TEdit;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    EditSize_: TEdit;
    EditSize: TUpDown;
    ColorBox: TEditColor;
    Procedure Draw(Sender : TObject);
    procedure FormCreate(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ColorBoxChange(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    CT    : TCorpusText;
    FColor : TColor;

    Procedure   LoadPhrase;
    Constructor Create_(aCT : TCorpusText);
  end;

var
  TextParametersForm: TTextParametersForm;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase, UColorDialog;

Constructor TTextParametersForm.Create_(aCT : TCorpusText);
Begin
  Create(nil);
  CT:=aCT;
  With CT do
    Begin
      EditText.Text :=Text;
      EditSize.Position:=Round(Size/1.8);
      CheckBoxBold     .Checked:=(fsBold      in Style);
      CheckBoxItalic   .Checked:=(fsItalic    in Style);
      CheckBoxUnderline.Checked:=(fsUnderline in Style);
      CheckBoxStrikeout.Checked:=(fsStrikeout in Style);
    End;
  FColor:=CT.DrawColor;
  ColorBox.ColorValue:=FColor;
  Draw(nil);

  if ShowModal<>mrOk then Abort;

  CT.Text :=EditText.Text;
  if CT.Text='' then CT.Text:='?';
  CT.Size :=Round(EditSize.Position*1.8);
  CT.DrawColor:=ColorBox.ColorValue;
  CT.Style:=[];
  if CheckBoxBold     .Checked then CT.Style:=CT.Style+[fsBold];
  if CheckBoxItalic   .Checked then CT.Style:=CT.Style+[fsItalic];
  if CheckBoxUnderline.Checked then CT.Style:=CT.Style+[fsUnderline];
  if CheckBoxStrikeout.Checked then CT.Style:=CT.Style+[fsStrikeout];

  SetRegInt('History\TextSize',CT.Size);
  SetRegInt('History\TextColor',CT.DrawColor);
  SetRegInt('History\TextStyle',Byte(CT.Style));
End;

Procedure TTextParametersForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  Caption:=Ph(phTextParametersForm);

  LabelText         .Caption:=Ph(phtpText           );
  GroupBoxStyle     .Caption:=Ph(phtpStyle          );
  CheckBoxBold      .Caption:=Ph(phtpBold           );
  CheckBoxItalic    .Caption:=Ph(phtpItalic         );
  CheckBoxUnderline .Caption:=Ph(phtpUnderline      );
  CheckBoxStrikeout .Caption:=Ph(phtpStrikeout      );

  ColorBox          .Hint   :=Ph(phtpColor          );

  ButtonOk          .Caption:=Ph(phOk               );
  ButtonCancel      .Caption:=Ph(phCancel           );
End;

Procedure TTextParametersForm.Draw(Sender : TObject);
Var S : string;
Begin
  With Image do
    Begin
      if FColor=clWhite then Clear(clBlack) else Clear(clWhite);
      With Canvas.Font do
        Begin
          Name:=fnCorpusText;
          Color:=Self.FColor;
          Height:=Round(EditSize.Position*1.8);
          Style:=[];
          if CheckBoxBold     .Checked then Style:=Style+[fsBold];
          if CheckBoxItalic   .Checked then Style:=Style+[fsItalic];
          if CheckBoxUnderline.Checked then Style:=Style+[fsUnderline];
          if CheckBoxStrikeout.Checked then Style:=Style+[fsStrikeout];
        End;
      S:=EditText.Text;
      Canvas.TextOut((Width-Canvas.TextWidth(S)) div 2,
        (Height-Canvas.TextHeight(S)) div 2,S);
      UpDate;
    End;
End;

procedure TTextParametersForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
end;

function TTextParametersForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TTextParametersForm.ColorBoxChange(Sender: TObject);
begin
  FColor:=ColorBox.ColorValue;
  Draw(nil);
end;

end.
