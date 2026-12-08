unit UModelingInfo;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls;

type
  TFormModelingInfo = class(TForm)
    ButtonOk: TButton;
    PanelMain: TPanel;
    LabelContactModel: TLabel;
    LabelCorpusModel: TLabel;
    LabelCountContactModel: TLabel;
    LabelCountCorpusModel: TLabel;
    LabelModelingListSize: TLabel;
    LabelCountModel: TLabel;
    LabelLastName: TLabel;
    LabelLastExtModelName: TLabel;
    Timer: TTimer;
    LabelDeviceName: TLabel;
    procedure TimerTimer(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_;
    Procedure   LoadPhrase;
  end;

var
  FormModelingInfo: TFormModelingInfo;

Procedure ShowModelingInfo;

implementation

{$R *.DFM}
Uses
  UConsts, ModelingSession, Phrase, ULanguage, GiveService, Shadow;

Procedure ShowModelingInfo;
Begin
  TFormModelingInfo.Create_.Release;
End;

Constructor TFormModelingInfo.Create_;
Begin
  Inherited Create(nil);
  LabelDeviceName       .Caption:=CompilingDeviceName;
  LabelCountContactModel.Caption:=IntToStr(CountContactModel);
  LabelCountCorpusModel .Caption:=IntToStr(CountCorpusModel);
  if Assigned(Session) then
    LabelCountModel.Caption:=IntToStr(Session.ModelManager.GetSizeModelsList)
  else
    LabelCountModel.Caption:='0';
  LabelLastExtModelName .Caption:='';
  if Assigned(HLCCADInterfaceObj) then
    if Assigned(HLCCADInterfaceObj.Corpus) then
      try LabelLastExtModelName.Caption:=HLCCADInterfaceObj.Corpus.Name;
      except End;
  LabelLastName.Visible:=Length(LabelLastExtModelName .Caption)>0;
  LoadPhrase;
  ShowModal;
End;

Procedure   TFormModelingInfo.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
                            Caption:=Ph(phmiCaption                );
  LabelContactModel        .Caption:=Ph(phmiContactModel           );
  LabelCorpusModel         .Caption:=Ph(phmiCorpusModel            );
  LabelModelingListSize    .Caption:=Ph(phmiModelingListSize       );
  LabelLastName            .Caption:=Ph(phmiLastModelName          );
  ButtonOk                 .Caption:=Ph(phOk                       );
End;

procedure TFormModelingInfo.TimerTimer(Sender: TObject);
begin
  if Assigned(Session) then
    LabelCountModel.Caption:=IntToStr(Session.ModelManager.GetSizeModelsList)
  else
    LabelCountModel.Caption:='0';
  if Assigned(HLCCADInterfaceObj) then
    if Assigned(HLCCADInterfaceObj.Corpus) then
      try LabelLastExtModelName.Caption:=HLCCADInterfaceObj.Corpus.Name;
      except End;
  LabelLastName.Visible:=Length(LabelLastExtModelName .Caption)>0;
end;

end.
