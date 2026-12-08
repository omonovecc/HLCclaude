unit VHDLtest;

interface

procedure RebuildTestFile(aTestFile : string);

implementation

uses
  Classes, SystemPlus, SysUtils, Testes, SchemeModel, ModelingSession,
  ContactModel, DataSources, Constants;

Type
  TParseTestFile = class(TAnalyseTestFile)
    Test : TextFile;             // file for TEST SEQUENCE output
    procedure   Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime); override;
    Constructor Create(TestFile, NewTestFile : string);
    destructor  Destroy; override;
    procedure   MakeWaveForms;   // for all contacts of main scheme
    procedure   MakeWaveForm(aH : TBaseHistory; aName: string); // for history of single contact
  end;

function MN(n: string; l: integer):string; // grow length (if < L)
begin
  if length(n)>=l then result := n else result := repchar(' ',l-length(n))+n;
end;

procedure   TParseTestFile.Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime);
begin
  if aCommand=tcSet then writeln(Test, 'SET  ', MN(aValue,10), ',2 ON ', MN(aName,5),' AT ', MN(SystemPlus.TimeToStr(aTime),10));
end;

Constructor TParseTestFile.Create(TestFile, NewTestFile: string);
begin
  inherited Create(TestFile, '','','');
  Assign(Test, NewTestFile); rewrite(Test);
  writeln(Test,'; ----------------------------------------------------------');
  writeln(Test,'; -- Date   : '+DateTimeToStr(Now));
  writeln(Test,'; -- Source : '+TestFile);
  writeln(Test,'; -- Dest   : '+NewTestFile);
  writeln(Test,'; -- Author : HLCCAD');
  writeln(Test,'; ----------------------------------------------------------');
end;

destructor  TParseTestFile.Destroy;
begin
  close(Test);
  inherited;
end;

procedure   TParseTestFile.MakeWaveForm(aH : TBaseHistory; aName: string);
var
  ct : TTime;
  cv : string;
begin
  writeln(Test,'; ------- waveform for ',aName);
  aH.Go(hdFirst);
  while aH.Go(hdNext) do
    begin
      cv := aH.GetCurrent(ct);
      writeln(Test, 'DIFF ', MN(cv,10), ',2 ON ', MN(aName,5),' AT ', MN(SystemPlus.TimeToStr(ct),10));
    end;
end;

procedure   TParseTestFile.MakeWaveForms;
var
  i : integer;
  s : TList;
begin
  writeln(Test);
  s := Session.Model.InOutItems;
  for i:=0 to s.count-1 do
    with TContactModel(s.list[i]) do MakeWaveForm(LineStateHistory, Name);
end;

procedure RebuildTestFile(aTestFile : string);
var Parser : TParseTestFile;
begin
  Parser   := TParseTestFile.Create(aTestFile, ChangeFileExt(aTestFile, VHDLTestExtension));
  Parser.Analyse;
  Parser.MakeWaveForms;
  Parser.Free;
end;

end.
