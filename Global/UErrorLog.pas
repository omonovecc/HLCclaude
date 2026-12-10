unit UErrorLog;
{ Catches every unhandled exception of the application and writes it to the
  error log (see ULog).
  To enable: add  UErrorLog  to the "uses" clause of Hlccad.dpr.
  Nothing else is needed. The standard error dialog is still shown. }

interface

implementation

uses
  SysUtils, Forms, ULog;

type
  TErrorHook = class
    procedure HandleException(Sender: TObject; E: Exception);
  end;

var
  Hook: TErrorHook;

procedure TErrorHook.HandleException(Sender: TObject; E: Exception);
var
  Who: string;
begin
  if Sender <> nil then
    Who := Sender.ClassName
  else
    Who := 'nil';
  LogError('Unhandled', E.ClassName + ': ' + E.Message + ' (sender=' + Who + ')');
  Application.ShowException(E);
end;

initialization
  Hook := TErrorHook.Create;
  Application.OnException := Hook.HandleException;

finalization
  Application.OnException := nil;
  Hook.Free;

end.
