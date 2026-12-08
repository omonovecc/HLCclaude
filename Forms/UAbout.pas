unit UAbout;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, Buttons, UHelp;

type
  TAboutForm = class(TForm)
    Image1: TImage;
    Bevel1: TBevel;
    LabelName: TLabel;
    LabelNameFull: TLabel;
    ButtonOk: TBitBtn;
    LabelVersion: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    LabelURL: TLabel;
    LabelEMail: TLabel;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure LabelURLClick(Sender: TObject);
    procedure LabelEMailClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  AboutForm: TAboutForm;

implementation

{$R *.DFM}
Uses
  UMain, ULanguage, Phrase, UConsts;

procedure TAboutForm.FormCreate(Sender: TObject);
begin
  LabelName.Caption:=cProduct;
  {$IFDEF IEESD2000}
  LabelNameFull.Caption:='Integrated Environment for Embedded System Design';
  LabelURL     .Caption:='http://NewIT.gsu.unibel.by/IEESD-2000';
  LabelEMail.Caption:='IEESD2000@gsu.unibel.by';
  {$ELSE}
  LabelNameFull.Caption:='High Level Chip Computer-Aided Design';
  LabelURL     .Caption:='http://NewIT.gsu.unibel.by/HLCCAD';
  LabelEMail.Caption:='HLCCAD@gsu.unibel.by';
  {$ENDIF}
  LabelVersion.Caption:=LabelVersion.Caption+cVersion;
  Caption:=Ph(phabAbout);
  ButtonOk.Caption:=Ph(phOk);
  LabelVersion.Caption:=LabelVersion.Caption+' ('+
    DateToStr(FileDateToDateTime(FileAge(Application.ExeName)))+')';
  ShowModal;
end;

procedure TAboutForm.LabelURLClick(Sender: TObject);
begin
  StartHelp(TLabel(Sender).Caption);
end;

procedure TAboutForm.LabelEMailClick(Sender: TObject);
begin
  StartHelp('mailto:'+TLabel(Sender).Caption);
end;

end.
