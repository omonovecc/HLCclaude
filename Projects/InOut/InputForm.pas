unit InputForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TFormInputs = class(TForm)
    Label1: TLabel;
    procedure FormKeyDown(Sender: TObject; var aKey: Word;
      Shift: TShiftState);
    procedure FormCreate(Sender: TObject);
    procedure FormKeyUp(Sender: TObject; var aKey: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
    Keys     : string;
    Shifts   : string;
    Modified : boolean;
  end;

var
  FormInputs: TFormInputs;

implementation

{$R *.DFM}

procedure TFormInputs.FormCreate(Sender: TObject);
begin
  SetLength(Keys,255);
  SetLength(Shifts,3);
  FillChar(Keys[1],255,'0');
  FillChar(Shifts[1],3,'0');
  Modified:=False;
end;

procedure TFormInputs.FormKeyDown(Sender: TObject; var aKey: Word;
  Shift: TShiftState);
begin
  Modified:=True;
  if (aKey>0) and (aKey<256) then Keys[256-aKey]:='1';
  if ssShift in Shift then Shifts[3]:='1'
    else Shifts[3]:='0';
  if ssAlt   in Shift then Shifts[2]:='1'
    else Shifts[2]:='0';
  if ssCtrl  in Shift then Shifts[1]:='1'
    else Shifts[1]:='0';
end;

procedure TFormInputs.FormKeyUp(Sender: TObject; var aKey: Word;
  Shift: TShiftState);
begin
  Modified:=True;
  if (aKey>0) and (aKey<256) then Keys[256-aKey]:='0';
  if ssShift in Shift then Shifts[3]:='1'
    else Shifts[3]:='0';
  if ssAlt   in Shift then Shifts[2]:='1'
    else Shifts[2]:='0';
  if ssCtrl  in Shift then Shifts[1]:='1'
    else Shifts[1]:='0';
end;

end.
