unit UWellcomeIEESD2000;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, ImgList;

type
  TWellcomeIEESDForm = class(TForm)
    Panel: TPanel;
    Image: TImage;
    Label_: TLabel;
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  WellcomeIEESDForm: TWellcomeIEESDForm;

implementation

{$R *.DFM}
Uses
  UConsts;

procedure TWellcomeIEESDForm.FormCreate(Sender: TObject);
begin
  Label_.Caption:=cVersion;
  Show;
  Update;
  Sleep(500);
end;

end.
