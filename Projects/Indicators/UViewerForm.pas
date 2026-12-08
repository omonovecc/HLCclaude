unit UViewerForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, UIndicators;

type
  TFormViewer = class(TForm)
    Image: TImage;
    procedure ImageDblClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    IImage : TIndicatorImage;
    Constructor Create_(aIImage : TIndicatorImage);
    Procedure   Fresh(Sender : TObject);
  end;

var
  FormViewer: TFormViewer;

implementation

{$R *.DFM}

//////////////////// TFormSSI ////////////////////
Constructor TFormViewer.Create_(aIImage : TIndicatorImage);
begin
  Create(nil);
  IImage:=aIImage;
  Caption:=IImage.GetName;
  ClientWidth:=IImage.GetWidth;
  ClientHeight:=IImage.GetHeight;
  IImage.OnResize(Image.Canvas);
  Fresh(Self);
end;

Procedure TFormViewer.Fresh(Sender : TObject);
begin
  IImage.Draw(Image.Canvas);
end;

procedure TFormViewer.ImageDblClick(Sender: TObject);
begin
  IImage.OnEdit(Fresh);
end;

procedure TFormViewer.FormResize(Sender: TObject);
begin
  Image.Picture:=nil;
  ClientWidth:=IImage.GetWidth;
  ClientHeight:=IImage.GetHeight;
  IImage.OnResize(Image.Canvas);
  Fresh(Self);
end;

end.
