unit UShowDemo;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TFormShowDemo = class(TForm)
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    Procedure SetValue(C : char);
  public
    { Public declarations }
    property Value : char write SetValue;
  end;

var
  FormShowDemo: TFormShowDemo;

implementation

{$R *.DFM}
Procedure TFormShowDemo.SetValue(C : char);
Begin
  Label1.Caption:=C;
  Label1.Update;
End;

procedure TFormShowDemo.FormCreate(Sender: TObject);
begin
  Width:=40;
end;

end.
