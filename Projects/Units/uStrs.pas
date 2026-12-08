unit uStrs;

interface

Uses
  uInterfaces;

type
  TCharSet = set of char;

function  CutFirstSubStrExt(var S : string; DSet : TCharSet; First : boolean = true):string;
function  CutFirstSubStr(var S : string):string;
procedure FrameStr(var S : string);
function  FrameStrFrom(const S : string) : string;
function  StoreString(const S : string) : PChar;
function  StoreString2(const S : string) : PChar;
function  NewString(S : string; var I : IString) : HResult;
function  LastPos(C : char; S : string) : integer;
function  CharPosFrom(I : integer; C : char; const S : string) : integer;
function  BooleanToStr(const F : boolean) : string;
function  FirstChars(const Str,Word : string) : boolean;
function  WOQuot(const S : string) : string;
function  ChangeWord(const S,SearchWord,ReplaceWord : string) : string;

implementation

Uses
  SysUtils;

Const
  SpaceChars : set of char = [' ',#9];

type
  TString = class(TInterfacedObject, IString)
  private
    Value : string;
    function  GetLength : integer; stdcall;
    function  IsEmpty : boolean; stdcall;
    function  GetValue : PChar; stdcall;
    procedure SetValue(P : PChar); stdcall;
  end;

function  TString.GetLength : integer; stdcall;
begin
  Result:=Length(Value);
end;

function  TString.IsEmpty : boolean; stdcall;
begin
  Result:=Value='';
end;

function  TString.GetValue : PChar; stdcall;
begin
  Result:=PChar(Value);
end;

procedure TString.SetValue(P : PChar); stdcall;
begin
  Value:=P;
end;

function  NewString(S : string; var I : IString) : HResult;
begin
  try
    I:=TString.Create;
    I.SetValue(PChar(S));
    Result:=0;
  except
    Result:=1;
  end;
end;

function  StoreString(const S : string) : PChar;
Const
  cSaveString : string = '';
begin
  cSaveString:=S;
  Result:=PChar(cSaveString);
end;

function  StoreString2(const S : string) : PChar;
Const
  cSaveString : string = '';
begin
  cSaveString:=S;
  Result:=PChar(cSaveString);
end;

procedure FrameStr(var S : string);
var
  i,j,l : integer;
begin
  i:=1;
  l:=length(s);
  while (i<=l) do
    if s[i] in SpaceChars then inc(i) else break;
  j:=l;
  while (j>0) do
    if s[j] in SpaceChars then dec(j) else break;
  s:=Copy(s,i,j-i+1);
end;

function  FrameStrFrom(const S : string) : string;
begin
  Result:=S;
  FrameStr(Result);
end;

function  CutFirstSubStrExt(var S : string; DSet : TCharSet; First : boolean = true):string;
var
  i,j,l : integer;
  quot : boolean;
begin
  l:=length(s);
  if l=0 then begin result:=''; exit; end;
  i:=1;
  if First then
    while (i<=l) do
      if (s[i] in DSet) then inc(i) else break;
  j:=i; quot:=true;
  while (j<=l) do
    begin
      if (s[j] in DSet) and quot then break;
      if s[j]='"' then quot:=not quot;
      inc(j);
    end;
  Result:=Copy(s,i,j-i);
  Delete(S,1,j-1);
end;

function  CutFirstSubStr(var S : string):string;
begin
  result:=CutFirstSubStrExt(S,SpaceChars);
end;

function LastPos(C : char; S : string) : integer;
begin
  Result:=Length(S);
  while (Result>0) do
    if S[Result]=C then Break else Dec(Result);
end;

function  CharPosFrom(I : integer; C : char; const S : string) : integer;
begin
  Result:=I;
  I:=Length(S);
  while Result<=I do
    if S[Result]=C then exit
      else Inc(Result);
  Result:=-1;
end;

function  BooleanToStr(const F : boolean) : string;
begin
  if F then Result:='True'
    else Result:='False';
end;

function  FirstChars(const Str,Word : string) : boolean;
begin
  Result:=CompareText(Copy(Str,1,Length(Word)),Word)=0;
end;

function  WOQuot(const S : string) : string;
begin
  Result:=S;
  if Result='' then exit;
  if (Result[1]='"') and (Result[Length(Result)]='"') then
    begin
      Delete(Result,1,1);
      Delete(Result,Length(Result),1);
    end;
end;

function  ChangeWord(const S,SearchWord,ReplaceWord : string) : string;
var I,J : integer;
begin
  Result:=S;
  if Pos(ReplaceWord,S)>0 then exit;
  J:=Length(SearchWord);
  repeat
    I:=Pos(UpperCase(SearchWord),UpperCase(Result));
    if I<1 then exit;
    Result:=Copy(Result,1,I-1)+ReplaceWord+Copy(Result,I+J,MaxInt);
  until False;
end;

end.
