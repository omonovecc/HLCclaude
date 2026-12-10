unit ULog;
{ Error logging (compatible with Delphi 5 and Delphi 7).
  Writes to <exe>_errors.log next to the exe; if that location is not
  writable (e.g. read-only network drive) falls back to
  %TEMP%\hlccad_errors.log.
  - thread safe
  - one entry = one line
  - when the log exceeds 1 MB it is renamed to *.old and started anew
  - never raises exceptions }

interface

procedure LogError(const Where, Msg: string);
{ one line: time [Where] Msg | exe=path }
procedure LogLine(const Where, Msg: string);
{ same, but without the exe path (used for the action trail) }
procedure LogLastError(const Where: string);   // logs GetLastError + its text
procedure LogPathInfo(const Where, Path: string);
{ logs whether Path exists, the Windows error code if not,
  and the type of the drive (fixed / NETWORK / ...) - useful for
  problems with files opened from a network drive }

implementation

uses
  Windows, SysUtils;

{$I+}

const
  MaxLogSize = 1024 * 1024; // 1 MB

var
  Lock: TRTLCriticalSection;

function OneLine(const S: string): string;
begin
  Result := StringReplace(S, #13, ' ', [rfReplaceAll]);
  Result := StringReplace(Result, #10, ' ', [rfReplaceAll]);
end;

function WithSlash(const Dir: string): string;
begin
{$IFDEF VER130}
  Result := IncludeTrailingBackslash(Dir);        // Delphi 5
{$ELSE}
  Result := IncludeTrailingPathDelimiter(Dir);    // Delphi 6 and newer
{$ENDIF}
end;

function FileSizeOf(const AFile: string): Int64;
var
  sr: TSearchRec;
begin
  Result := 0;
  if FindFirst(AFile, faAnyFile, sr) = 0 then
  begin
    Result := sr.Size;
    FindClose(sr);
  end;
end;

function TryWrite(const AFile, Line: string): Boolean;
var
  f: TextFile;
begin
  Result := False;
  try
    if FileExists(AFile) and (FileSizeOf(AFile) > MaxLogSize) then
    begin
      Windows.DeleteFile(PChar(AFile + '.old'));
      MoveFile(PChar(AFile), PChar(AFile + '.old'));
    end;
    AssignFile(f, AFile);
    if FileExists(AFile) then Append(f) else Rewrite(f);
    try
      Writeln(f, Line);
    finally
      CloseFile(f);
    end;
    Result := True;
  except
  end;
end;

procedure WriteLogLine(const Line: string);
var
  TempDir: string;
  n: DWORD;
begin
  EnterCriticalSection(Lock);
  try
    if not TryWrite(ChangeFileExt(ParamStr(0), '_errors.log'), Line) then
    begin
      SetLength(TempDir, MAX_PATH);
      n := GetTempPath(MAX_PATH, PChar(TempDir));
      SetLength(TempDir, n);
      if n > 0 then
        TryWrite(WithSlash(TempDir) + 'hlccad_errors.log', Line);
    end;
  finally
    LeaveCriticalSection(Lock);
  end;
end;

procedure LogError(const Where, Msg: string);
begin
  try
    WriteLogLine(FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) +
      ' [' + OneLine(Where) + '] ' + OneLine(Msg) +
      ' | exe=' + ParamStr(0));
  except
  end;
end;

procedure LogLine(const Where, Msg: string);
begin
  try
    WriteLogLine(FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) +
      ' [' + OneLine(Where) + '] ' + OneLine(Msg));
  except
  end;
end;

procedure LogLastError(const Where: string);
var
  Code: DWORD;
begin
  Code := GetLastError;
  LogError(Where, 'Windows error ' + IntToStr(Code) + ': ' + SysErrorMessage(Code));
end;

function DriveKind(const Path: string): string;
var
  Root: string;
begin
  Root := ExtractFileDrive(Path);
  if Root = '' then
  begin
    Result := 'relative path';
    Exit;
  end;
  case GetDriveType(PChar(Root + '\')) of
    DRIVE_REMOVABLE: Result := 'removable';
    DRIVE_FIXED:     Result := 'fixed';
    DRIVE_REMOTE:    Result := 'NETWORK';
    DRIVE_CDROM:     Result := 'cdrom';
    DRIVE_RAMDISK:   Result := 'ramdisk';
  else
    Result := 'unknown';
  end;
end;

procedure LogPathInfo(const Where, Path: string);
var
  Attr, Code: DWORD;
  State: string;
begin
  try
    Attr := GetFileAttributes(PChar(Path));
    if Attr = $FFFFFFFF then
    begin
      Code := GetLastError;
      State := 'NOT FOUND (error ' + IntToStr(Code) + ': ' + SysErrorMessage(Code) + ')';
    end
    else
      State := 'exists';
    LogError(Where, 'path=' + Path + ' | ' + State + ' | drive=' + DriveKind(Path));
  except
  end;
end;

initialization
  InitializeCriticalSection(Lock);

finalization
  DeleteCriticalSection(Lock);

end.
