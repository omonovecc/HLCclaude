unit UErrorLog;
{ Catches every unhandled exception of the application and writes it to the
  error log (see ULog): exception class and message (for an access violation
  the message contains the address), name of the component that raised it
  (and its owner form), the currently active form and - if a detailed map file
  (Hlccad.map next to the exe, from the SAME build) is present - the unit name
  and source line where the exception occurred.

  To enable: add  UErrorLog  to the "uses" clause of Hlccad.dpr.
  For source lines also set Project -> Options -> Linker -> Map file: Detailed
  and rebuild (Build All).
  The standard error dialog is still shown. }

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
  MapLines: TStringList;
  MapTried: Boolean;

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

{ Finds unit and source line for a code address using Hlccad.map }
function MapLookup(Addr: Pointer): string;
var
  fn, S, Tok, CurUnit, BestUnit: string;
  i, j, k, L, p, LastNum, BestLine, Off, BestOff, Target: Integer;
begin
  Result := 'address unknown';
  try
    if Addr = nil then Exit;
    Target := Integer(Cardinal(Addr)) - Integer(Cardinal(HInstance)) - $1000;
    if (Target < 0) or (Target > $7FFFFFF) then
    begin
      Result := 'address is outside Hlccad.exe';
      Exit;
    end;
    if not MapTried then
    begin
      MapTried := True;
      fn := ChangeFileExt(ParamStr(0), '.map');
      if FileExists(fn) then
      begin
        MapLines := TStringList.Create;
        MapLines.LoadFromFile(fn);
      end;
    end;
    if MapLines = nil then
    begin
      Result := 'no .map file next to exe (Project Options - Linker - Map file: Detailed)';
      Exit;
    end;

    BestOff := -1;
    BestLine := 0;
    BestUnit := '';
    CurUnit := '';
    for i := 0 to MapLines.Count - 1 do
    begin
      S := MapLines[i];
      if Copy(S, 1, 17) = 'Line numbers for ' then
      begin
        CurUnit := Copy(S, 18, MaxInt);
        p := Pos(' segment ', CurUnit);
        if p > 0 then CurUnit := Copy(CurUnit, 1, p - 1);
        Continue;
      end;
      if CurUnit = '' then Continue;
      LastNum := -1;
      L := Length(S);
      j := 1;
      while j <= L do
      begin
        while (j <= L) and ((S[j] = ' ') or (S[j] = #9)) do Inc(j);
        k := j;
        while (k <= L) and (S[k] <> ' ') and (S[k] <> #9) do Inc(k);
        if k > j then
        begin
          Tok := Copy(S, j, k - j);
          if Pos(':', Tok) > 0 then
          begin
            if (LastNum >= 0) and (Copy(Tok, 1, 4) = '0001') then
            begin
              Off := StrToIntDef('$' + Copy(Tok, 6, 8), -1);
              if (Off >= 0) and (Off <= Target) and (Off > BestOff) then
              begin
                BestOff := Off;
                BestLine := LastNum;
                BestUnit := CurUnit;
              end;
            end;
          end
          else
            LastNum := StrToIntDef(Tok, -1);
        end;
        j := k;
      end;
    end;

    if BestOff < 0 then
      Result := 'not found in .map'
    else
    begin
      Result := BestUnit + ' line ' + IntToStr(BestLine);
      if Target - BestOff > 1024 then
        Result := Result + ' (approx, probably not project code or .map from another build)';
    end;
  except
    Result := 'map lookup failed';
  end;
end;

procedure TErrorHook.HandleException(Sender: TObject; E: Exception);
begin
  LogError('Unhandled', E.ClassName + ': ' + E.Message +
    ' | sender=' + Describe(Sender) +
    ' | activeform=' + ActiveFormName +
    ' | at ' + MapLookup(ExceptAddr));
  Application.ShowException(E);
end;

initialization
  Hook := TErrorHook.Create;
  Application.OnException := Hook.HandleException;

finalization
  Application.OnException := nil;
  Hook.Free;
  MapLines.Free;

end.
