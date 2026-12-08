unit UInputRange;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Spin, SpinLongEdit, EditDelay, SystemPlus, USystem, Phrase, ULanguage;

type
  TFormInputTimeRange = class(TForm)
    EditFrom: TEditDelay;
    EditTo: TEditDelay;
    ButtonOK: TButton;
    ButtonCancel: TButton;
    LabelFrom: TLabel;
    LabelTo: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormInputTimeRange: TFormInputTimeRange;

Function InputTimeRange(var TFrom,TTo : TTime) : boolean;

implementation

{$R *.DFM}
Uses
  UMain;

Function InputTimeRange(var TFrom,TTo : TTime) : boolean;
begin
  Result:=False;
  try
    With TFormInputTimeRange.Create(nil) do
      try
        EditFrom.DelayFull:=TFrom;
        EditTo.DelayFull:=TTo;
        Result:=ShowModal=mrOk;
        if not Result then exit;
        TFrom:=EditFrom.Delay;
        TTo  :=EditTo  .Delay;
      finally
        Release;
      end;
  except
  end;
end;

procedure TFormInputTimeRange.FormCreate(Sender: TObject);
begin
               Caption:=Ph(phvvDelayRange    );
  LabelFrom   .Caption:=Ph(phvvFrom          );
  LabelTo     .Caption:=Ph(phvvTo            );
  ButtonCancel.Caption:=Ph(phCancel          );
end;

procedure TFormInputTimeRange.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=13 then ModalResult:=mrOk;
end;

end.
