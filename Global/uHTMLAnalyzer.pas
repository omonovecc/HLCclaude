unit uHTMLAnalyzer;

interface

uses
  Windows, uComExt, SysUtils, Classes, uStrs, uSystem;

const
  s_Skip = -1023;

type
  THTMLAnalyzer = class
    pdlg : IProgressDialog;
    strs : TStringList;

    constructor Create;
    destructor  Destroy; override;

    function  TagParamEvent(const TagName, TagParam, TagParamValue : string) : HResult; virtual;
    function  TagNameEvent(const s : string) : HResult; virtual;
    function  TagEvent(const s : string) : HResult; virtual;
    function  TextEvent(const s : string) : HResult; virtual;

    function  Analyse(const FileName : string) : HResult;
    function  GetHeader(const FileName : string) : string;
    function  GetBody(const FileName : string) : string;
  end;

  THTMLContent = class(THTMLAnalyzer)
    sTextLast : string;
    procedure Process(const FileFrom, FileTo : string);
    function  TagParamEvent(const TagName, TagParam, TagParamValue : string) : HResult; override;
    function  TagNameEvent(const s : string) : HResult; override;
  end;

implementation

{ THTMLAnalyzer }

function  THTMLAnalyzer.Analyse(const FileName : string) : HResult;
var
  i, ir : integer;
  sTag, sTitle , s, sr : string;
  c : char;
begin
  if pdlg <> nil then
    begin
      pdlg.SetLine(1, FileName, True, nil);
      if pdlg.HasUserCancelled then abort;
    end;

  try
    if Strs = nil then strs := TStringList.Create;

    Strs.LoadFromFile(FileName);
    // Delete tags
    s := strs.Text;
    strs.Clear;

    SetLength(sr, Length(s));
    sr := '';
    FillChar(sr[1], Length(sr), 0);
    ir := 1; sTag := ''; sTitle := '';
    for i := 1 to length(s) do
      begin
        c := s[i];
        if c in [#10,#13] then s[i] := ' '
          else
        if c = '<' then
          begin
            if i - 1 > ir then
              begin
                sr := Copy(s, ir, (i - ir));
                FrameStr(sr);
                if sr <> '' then
                  begin
                    if sTitle = '' then
                      if CompareText(sTag, 'title') = 0 then
                        sTitle := sr;
                    result := TextEvent(sr);
                    if Result <> s_Ok then exit;
                  end;
              end;
            ir := i + 1;
            continue;
          end
          else
        if c = '>' then
          begin
            sTag := Copy(s, ir, i - ir);
            FrameStr(sTag);
            result := TagEvent(sTag);
            if result <> s_Ok then exit;
            ir := i + 1;
            continue;
          end;
      end;
    i := length(s);
    if i - 1 > ir then
      Strs.Add(Copy(s, ir, (i - ir)));
  except
    result := s_False; exit;
  end;
  result := s_Ok;
end;

constructor THTMLAnalyzer.Create;
begin
  inherited Create;
end;

destructor THTMLAnalyzer.Destroy;
begin
  Strs.Free;
  inherited;
end;

function THTMLAnalyzer.GetBody(const FileName: string): string;
var
  i : integer;
  s : TStringList;
  ss : string;
begin
  s := TStringList.Create;
  try
    s.LoadFromFile(FileName);
    result := s.Text;
  finally
    s.Free;
  end;
  ss := UpperCase(result);
  i := Pos('</BODY>', ss);
  if i > 0 then
    Delete(result, i, MaxInt);
  i := Pos('<BODY', ss);
  if i > 0 then
    begin
      inc(i);
      while i < Length(ss) do
        if ss[i] = '>' then break else inc(i);
      Delete(result, 1, i);
    end;
end;

function THTMLAnalyzer.GetHeader(const FileName: string): string;
var
  i : integer;
  s : TStringList;
  ss : string;
begin
  s := TStringList.Create;
  try
    s.LoadFromFile(FileName);
    result := s.Text;
  finally
    s.Free;
  end;
  ss := UpperCase(result);
  i := Pos('<BODY', ss);
  if i > 0 then
    Delete(result, i, MaxInt);
end;

function THTMLAnalyzer.TagEvent(const s: string): HResult;
var
  i : integer;
  sName, sCopy, sParam : string;
begin
  sCopy := s;
  sName := CutFirstSubStr(sCopy);
  result := TagNameEvent(sName);
  if result = s_Skip then
    begin result := s_Ok; exit; end;
  if result <> s_Ok then exit;
  while sCopy <> '' do
    begin
      sParam := CutFirstSubStr(sCopy);
      i := Pos('=', sParam);
      if i < 1 then
        result := TagParamEvent(sName, sParam, '')
      else
        result := TagParamEvent(sName, Copy(sParam, 1, i-1), WOQuot(Copy(sParam, i+1, MaxInt)));
      if result = s_Skip then
        begin result := s_Ok; exit; end;
      if result <> s_Ok then exit;
    end;
  result := s_Ok;
end;

function THTMLAnalyzer.TagNameEvent(const s: string): HResult;
begin
  result := s_Ok;
end;

function THTMLAnalyzer.TagParamEvent(const TagName, TagParam,
  TagParamValue: string): HResult;
begin
  result := s_Ok;
end;

function THTMLAnalyzer.TextEvent(const s: string): HResult;
begin
  result := s_Ok;
end;

{ THTMLContent }

procedure THTMLContent.Process(const FileFrom, FileTo: string);
var
  i,j : integer;
  s : TStringList;
  ss, sPath : string;

  procedure aLog(const S : string);
  var
    f : text;
  begin
    try
      AssignFile(f, ChangeFileExt(FileTo,'.log'));
      if FileExists(ChangeFileExt(FileTo,'.log')) then Append(f) else Rewrite(f);
      Writeln(f, s);
      Close(f);
    except
    end;
  end;

begin
  Analyse(FileFrom);

  s := TStringList.Create;
  try
    s.Add(GetHeader(FileFrom));
    s.Add('<body>');
    s.Add(GetBody(FileFrom));
    sPath := ExtractFilePath(FileFrom);
    for i := 0 to Strs.Count-1 do
      try
        ss := GetBody(SetRelativePath(sPath, Strs[i]));
        repeat
          j := Pos('..\Picture', ss);
          if j < 1 then
            begin
              j := Pos('../Picture', ss);
              if j < 1 then break;
            end;
          Delete(ss, j, 3);
        until false;
        s.Add(ss);
      except
        on E : exception do aLog(E.Message);
      end;
    s.SaveToFile(FileTo);
  finally
    s.Free;
  end;
end;

function THTMLContent.TagNameEvent(const s: string): HResult;
begin
  if CompareText(s, 'a') = 0 then result := s_Ok
    else result := s_Skip;
end;

function THTMLContent.TagParamEvent(const TagName, TagParam,
  TagParamValue: string): HResult;
begin
  if CompareText(TagName, 'a') = 0 then
    if CompareText(TagParam, 'href') = 0 then
      Strs.Add(HTMLToStr(TagParamValue));
  result := s_Ok;
end;

procedure Test;
begin
  with THTMLContent.Create do
    try
      Process('W:\HLCCAD\Help\Russian\Content.htm', 'W:\HLCCAD\Help\Russian\Doc.htm');
    finally
      Free;
    end;
end;

initialization
//  Test;
end.
