unit uHideSeparator;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons;

type
  THideSeparator = class(TSpeedButton)
  private
    { Private declarations }
  protected
    { Protected declarations }
  public
    { Public declarations }
  published
    { Published declarations }
    
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('HLCCAD', [THideSeparator]);
end;

end.
