unit UWellcomeHLCCAD;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, ImgList;

type
  TWellcomeHLCCADForm = class(TForm)
    Panel: TPanel;
    Label_: TLabel;
    Label1: TLabel;
    Image1: TImage;
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  WellcomeHLCCADForm: TWellcomeHLCCADForm;

implementation

{$R *.DFM}
Uses
  UConsts;

procedure TWellcomeHLCCADForm.FormCreate(Sender: TObject);
begin
  Label_.Caption:=cVersion;
  Show;
  Update;
  Sleep(500);
end;

end.
