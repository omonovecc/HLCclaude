unit UTestBuilder;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin, SpinLongEdit, EditDelay;

type
  TTestBuilderOptions = record
    TimeFrom,TimeTo : TTime;
    CorrectBIState  : boolean;
    TimeBefore,TimeAfter : TTime;
  end;

  TFormTestBuilder = class(TForm)
    EditTimeFrom: TEditDelay;
    LabelTimeFrom: TLabel;
    EditTimeTo: TEditDelay;
    LabelTimeTo: TLabel;
    Group1: TGroupBox;
    CheckCorrectBIStates: TCheckBox;
    LabelTimeBefore: TLabel;
    EditTimeBefore: TEditDelay;
    LabelTimeAfter: TLabel;
    EditTimeAfter: TEditDelay;
    ButtonOk: TButton;
    ButtonCancel: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(var D : TTestBuilderOptions);
  end;

var
  FormTestBuilder: TFormTestBuilder;

implementation

{$R *.DFM}
Uses
  Phrase, ULanguage;

Constructor TFormTestBuilder.Create_(var D : TTestBuilderOptions);
begin
  Create(nil);
  EditTimeFrom.DelayFull:=D.TimeFrom;
  EditTimeTo  .DelayFull:=D.TimeTo;
  CheckCorrectBIStates.Checked:=D.CorrectBIState;
  EditTimeBefore.DelayFull:=D.TimeBefore;
  EditTimeAfter .DelayFull:=D.TimeAfter;
  if IsLanguageLoaded then
    begin
      Caption:=Ph(phtbfCaption);
      LabelTimeFrom.Caption:=Ph(phtbfTimeFrom);
      LabelTimeTo  .Caption:=Ph(phtbfTimeTo);
      CheckCorrectBIStates.Caption:=Ph(phtbfCorrectBIState);
      LabelTimeBefore.Caption:=Ph(phtbfTimeBefore);
      LabelTimeAfter .Caption:=Ph(phtbfTimeAfter);
    end;
  if ShowModal<>mrOk then Abort;
  D.TimeFrom:=EditTimeFrom.Delay;
  D.TimeTo  :=EditTimeTo  .Delay;
  D.CorrectBIState:=CheckCorrectBIStates.Checked;
  D.TimeBefore:=EditTimeBefore.Delay;
  D.TimeAfter :=EditTimeAfter .Delay;
end;

end.
