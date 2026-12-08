unit UDelayEdit;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin;

type
  TDelayEditForm = class(TForm)
    LabelDelay: TLabel;
    EditDelay: TSpinEdit;
    EditDelaySys: TComboBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(Var Delay : Comp);
    Procedure   LoadPhrase;
  end;

var
  DelayEditForm: TDelayEditForm;

Procedure UnpackDelay(Delay : comp; Var D,S : integer);
Procedure PackDelay(Var Delay : comp; D,S : integer);

implementation

{$R *.DFM}
Uses
  SystemPlus, ULanguage, Phrase;

Procedure UnpackDelay(Delay : comp; Var D,S : integer);
Var
  CZero : integer;
  I,J   : comp;
Begin
  CZero:=0;
  While Delay<>0 do
    Begin
      I:=Delay/10;
      J:=Delay-I*10;
      if J=0 then Inc(CZero)
        else Break;
      Delay:=I;
    End;
  D:=CompToInt(Delay);
  S:=CZero div 3; CZero:=CZero-S*3;
  While CZero>0 do Begin D:=D*10; Dec(CZero); End;
End;

Procedure PackDelay(Var Delay : comp; D,S : integer);
Begin
  Delay:=D;
  While S>0 do Begin Delay:=Delay*1000; Dec(S); End;
End;

Constructor TDelayEditForm.Create_(Var Delay : Comp);
Var I,J : integer;
Begin
  Create(nil);
  UnpackDelay(Delay,I,J);
  EditDelay.Value:=I;
  EditDelaySys.ItemIndex:=J;
  if ShowModal<>mrOk then Abort;
  try I:=EditDelay.Value; except I:=1; End;
  if I<1 then I:=1;
  PackDelay(Delay,I,EditDelaySys.ItemIndex);
End;

Procedure TDelayEditForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
             Caption:=Ph(phedTitle);
  LabelDelay.Caption:=Ph(phedDelay);
End;

procedure TDelayEditForm.FormCreate(Sender: TObject);
begin
  LoadPhrase;
end;

end.
