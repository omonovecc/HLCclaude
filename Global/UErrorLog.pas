unit UErrorLog;
{ Catches every unhandled exception of the application and writes it to the
  error log (see ULog): exception class and message (for an access violation
  the message contains the address), name of the component that raised it
  (and its owner form), and the currently active form.
  To enable: add  UErrorLog  to the "uses" clause of Hlccad.dpr.
  Nothing else is needed. The standard error dialog is still shown. }

interface

implementation

uses
  SysUtils, Classes, Forms, ULog;

type
  TErrorHook = class
    procedure HandleException(Sender: TObject; E: Exception);
  end;

var
  Hook: TErrorHook;

function Describe(Sender: TObject): string;
var
  C: TComponent;
begin
  if Sender = nil then
  begin
    Result := 'nil';
    Exit;
  end;
  try
    Result := Sender.ClassName;
    if Sender is TComponent then
    begin
      C := TComponent(Sender);
      if C.Name <> '' then
        Result := Result + ' ' + C.Name;
      if (C.Owner <> nil) and (C.Owner.Name <> '') then
        Result := Result + ' in ' + C.Owner.ClassName + ' ' + C.Owner.Name;
    end;
  except
    Result := '?';
  end;
end;

function ActiveFormName: string;
begin
  Result := '-';
  try
    if Screen.ActiveForm <> nil then
      Result := Screen.ActiveForm.ClassName + ' ' + Screen.ActiveForm.Name;
  except
  end;
end;

procedure TErrorHook.HandleException(Sender: TObject; E: Exception);
begin
  LogError('Unhandled', E.ClassName + ': ' + E.Message +
    ' | sender=' + Describe(Sender) +
    ' | activeform=' + ActiveFormName);
  Application.ShowException(E);
end;

initialization
  Hook := TErrorHook.Create;
  Application.OnException := Hook.HandleException;

finalization
  Application.OnException := nil;
  Hook.Free;

end.
