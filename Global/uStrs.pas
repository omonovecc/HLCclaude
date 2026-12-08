unit uStrs;

interface

uses
  Forms, Graphics, Windows, Classes, zlib,
  uInterfaces;

type
  TCharSet = set of char;
  PBytes = ^TBytes;
  TBytes = array[0..(MaxInt div 2)] of byte;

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

function  RectFromStrs(Strs : TStrings; const Prefix : string = '') : TRect;

function  PtrToHex(Ptr : pointer; Size : integer) : string;
function  StrToHex(const Str : string) : string;
function  HexToStr(const Str : string) : string;
procedure HexToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
function  PtrToStr(Ptr : pointer; Size : integer) : string;
procedure StrToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
function  StrsToStr(const s : string) : string;
procedure StrToStrings(s : string; Strs : TStrings);
function  StringsToStr(Strs : TStrings) : string;
function  StrToStrs(S : string) : string;
function  PasStrToStr(const S : string) : string;
function  PackStr(const s : string) : string;
function  UnPackStr(const s : string) : string;
function  GlobalToStr(h : integer; bFree : boolean = false) : string;
function  StrToGlobal(const s : string) : integer;
Function  FileToStr(FileName : string; OnlyFirst : boolean = False) : string;
function  StrToFile(const Str, FileName : string) : boolean;

function FontStyleToStr(S : TFontStyles) : string;
function StrToFontStyle(S : string) : TFontStyles;
function RectToStr(R : TRect) : string;
function StrToRect(S : string) : TRect;
function PointToStr(P : TPoint) : string;
function StrToPoint(S : string) : TPoint;
function WindowStateToStr(State : TWindowState) : string;
function StrToWindowState(S : string) : TWindowState;
function SetBinStrLength(S : string; Len : integer) : string;
procedure EraseSpaceAround(var S : string);
function GetStrs(const S : string; Index : integer; const Default : string) : string;
function GetValues(const Text, ValueName : string) : string;

function  GetCountSymbolsBySet(const S : string; CS : TCharSet) : integer;

function HexCharToInt(c: char):integer;
function HexToInt(s: string):integer;

function  TextToStr(S : string) : string;
function  StrToText(S : string) : string;
function HTMLToStr(const s : string) : string;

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

function HexCharToInt(c: char):integer;
begin
  c:=UpCase(c);
  case c of
    '0'..'9': Result:=byte(c)-byte('0');
    'A'..'F': Result:=byte(c)-byte('A')+10;
    else raise Exception.Create('Invalid format');
  end;
end;

function HexToInt(s: string):integer;
var i: integer;
begin
  Result:=0;
  for i:=1 to length(s) do
    begin
      Result:=Result shl 4;
      Result:=Result or HexCharToInt(s[i]);
    end;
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

function  RectFromStrs(Strs : TStrings; const Prefix : string) : TRect;
begin
  Result.Left  :=StrToIntDef(Strs.Values[Prefix+'Left'],0);
  Result.Top   :=StrToIntDef(Strs.Values[Prefix+'Top'],0);
  Result.Right :=StrToIntDef(Strs.Values[Prefix+'Right'],0);
  Result.Bottom:=StrToIntDef(Strs.Values[Prefix+'Bottom'],0);
end;

Function PtrToHex(Ptr : pointer; Size : integer) : string;
Var
  P : PBytes absolute Ptr;
  I,J : integer;
  S : string;
Begin
  SetLength(Result,Size*2);
  J:=1;
  For I:=0 to Size-1 do
    Begin
      S:=IntToHex(P[I],2);
      Result[J]:=S[1]; Inc(J);
      Result[J]:=S[2]; Inc(J);
    End;
End;

Procedure HexToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
Var
  P : PBytes absolute Ptr;
  I,J : integer;
Begin
  if Assigned(Ptr) then
    Begin FreeMem(Ptr); Ptr:=nil; End;
  Size:=Length(Str) div 2;
  if Size=0 then Exit;
  GetMem(P,Size);
  try
    J:=1;
    For I:=0 to Size-1 do
      Begin
        P[I]:=HexToInt(Copy(Str,J,2)); Inc(J,2);
      End;
  except
    FreeMem(P); raise;
  End;
End;

Function  PtrToStr(Ptr : pointer; Size : integer) : string;
Begin
  SetLength(Result,Size);
  Move(Ptr^,Result[1],Size);
End;

Procedure StrToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
Begin
  Size:=Length(Str);
  if Size=0 then
    Begin Ptr:=nil; Exit; End;
  GetMem(Ptr,Size+1);
  try
    Move(Str[1],Ptr^,Size);
    PChar(Ptr)[Size]:=#0;
  except
    FreeMem(Ptr); raise;
  End;
End;

function  StrToHex(const Str : string) : string;
begin
  result := PtrToHex(PChar(Str), Length(Str));
end;

function  HexToStr(const Str : string) : string;
var
  i : integer;
  s : string;
  P : PChar;
begin
  SetLength(s, 2);
  p := PChar(Str);
  SetLength(result, Length(Str) div 2);
  for i := 1 to Length(Result) do
    begin
      s[1] := p^; inc(p);
      s[2] := p^; inc(p);
      result[i] := Char(HexToInt(s));
    end;
end;

procedure StrToStrings(s : string; Strs : TStrings);
var
  i : integer;
begin
  Strs.Clear;
  while Length(S)>0 do
    begin
      i := HexToInt(Copy(s,1,8)); Delete(s, 1, 8);
      Strs.Add(Copy(s, 1, i)); Delete(s, 1, i);
    end;
end;

function StringsToStr(Strs : TStrings) : string;
var
  i : integer;
  s : string;
begin
  result := '';
  for i := 0 to Strs.Count-1 do
    begin
      s := strs[I];
      result := result + IntToHex(Length(s),8)+s;
    end;
end;

function StrsToStr(const s : string) : string;
var
  P, Start: PChar;
  ss : string;
begin
  Result:='';
  try
    p := PChar(s);
    if p <> nil then
      while p^ <> #0 do
        begin
          Start := p;
          while not (p^ in [#0, #10, #13]) do Inc(p);
          SetString(ss, Start, P - Start);
          result := result + IntToHex(Length(ss), 8) + ss;
          if P^ = #13 then Inc(P);
          if P^ = #10 then Inc(P);
        end;
  except end;
end;

Function  PasStrToStr(const S : string) : string;
Begin
  Result:=IntToHex(Length(S),4)+S;
End;

function  PackStr(const s : string) : string;
var
  i : integer;
  p : pointer;
begin
  zlib.CompressBuf(PChar(s), Length(s), p, i);
  SetLength(result, i);
  Move(p^, result[1], i);
  FreeMem(p);
end;

function  UnPackStr(const s : string) : string;
var
  i : integer;
  p : pointer;
begin
  try
    zlib.DecompressBuf(PChar(s), Length(s), 0, p, i);
    SetLength(result, i);
    Move(p^, result[1], i);
    FreeMem(p);
  except
    result := '';
  end;
end;

function  GlobalToStr(h : integer; bFree : boolean = false) : string;
begin
  result := PChar(GlobalLock(h));
  GlobalUnlock(h);
  if bFree then
    GlobalFree(h);
end;

function  StrToGlobal(const s : string) : integer;
begin
  result := GlobalAlloc(GMEM_MOVEABLE, length(s)+1);
  Move(S[1], GlobalLock(result)^, length(s)+1);
  GlobalUnlock(result);
end;

Function  FileToStr(FileName : string; OnlyFirst : boolean = False) : string;
var
  stm : TFileStream;
  i : integer;
begin
  result := '';
  try
    stm := TFileStream.Create(FileName, fmOpenRead);
    try
      SetLength(Result, stm.Size);
      stm.Read(Result[1], Length(result));
      if OnlyFirst then
        for i := 1 to length(result) do
          if result[i] in [#10, #13] then
            begin
              Delete(result, i, MaxInt);
              break;
            end;
    finally
      stm.Free;
    end;
  except
    result := '';
  end;
end;

function  StrToFile(const Str, FileName : string) : boolean;
var
  stm : TFileStream;
  F : File;
begin
  result := False;
  try
    if Str = '' then
      begin
        AssignFile(F,FileName);
        {$I-} Erase(F);
        exit;
      end;
    stm := TFileStream.Create(FileName, fmCreate);
    try
      stm.Write(Str[1], Length(Str));
    finally
      stm.Free;
    end;
    result := True;
  except
  end;
end;

Function StrToStrs(S : string) : string;
Var I : integer;
Begin
  Result:='';
  try
    While Length(S)>0 do
      begin
        I:=HexToInt(Copy(S,1,8)); Delete(S,1,8);
        Result:=Result+Copy(S,1,I); Delete(S,1,I);
        if Length(S)>0 then Result:=Result+#13#10;
      end;
  except end;
End;

Function WindowStateToStr(State : TWindowState) : string;
Begin
  Case State of
    wsMinimized : Result:='Min';
    wsMaximized : Result:='Max';
    else Result:='Normal';
  End;
End;

Function StrToWindowState(S : string) : TWindowState;
Begin
  if S='Min' then Result:=wsMinimized
    else
  if S='Max' then Result:=wsMaximized
    else Result:=wsNormal;
End;

Function StrToBoolean(S : string) : boolean;
Begin
  Result:=S<>'0';
End;
Function  RectToStr(R : TRect) : string;
Begin
  Result:=IntToStr(R.Left)+' '+IntToStr(R.Top)+' '+
    IntToStr(R.Right)+' '+IntToStr(R.Bottom);
End;

Function  StrToRect(S : string) : TRect;
  Function aGet : integer;
  Var I : integer;
  Begin
    Result:=0;
    I:=Pos(' ',S);
    if I<0 then Exit;
    Result:=StrToInt(Copy(S,1,I-1));
    S:=Copy(S,I+1,Length(S));
  End;
Begin
  S:=S+' ';
  Result.Left  :=aGet;
  Result.Top   :=aGet;
  Result.Right :=aGet;
  Result.Bottom:=aGet;
End;

Function FontStyleToStr(S : TFontStyles) : string;
Begin
  Result:='';
  if (fsBold      in S) then Result:=Result+'Bold,';
  if (fsItalic    in S) then Result:=Result+'Italic,';
  if (fsUnderline in S) then Result:=Result+'Underline,';
  if (fsStrikeOut in S) then Result:=Result+'StrikeOut,';
  Result:='['+Copy(Result,1,Length(Result)-1)+']';
End;

Function StrToFontStyle(S : string) : TFontStyles;
Begin
  Result:=[];
  if Pos('Bold'     ,S)>0 then Result:=Result+[fsBold];
  if Pos('Italic'   ,S)>0 then Result:=Result+[fsItalic];
  if Pos('Underline',S)>0 then Result:=Result+[fsUnderline];
  if Pos('StrikeOut',S)>0 then Result:=Result+[fsStrikeOut];
End;

Function PointToStr(P : TPoint) : string;
Begin
  Result:=IntToStr(P.X)+' '+IntToStr(P.Y);
End;

Function StrToPoint(S : string) : TPoint;
Var I : integer;
Begin
  I:=Pos(' ',S);
  Result.X:=StrToInt(Copy(S,1,I-1));
  Result.Y:=StrToInt(Copy(S,I+1,Length(S)));
End;

Function SetBinStrLength(S : string; Len : integer) : string;
Begin
  if Len<Length(S) then
    Result:=Copy(S,1,Len)
  else
    Result:=StringOfChar('0',Len-Length(S))+S;
End;

Procedure EraseSpaceAround(var S : string);
var I : integer;
begin
  For I:=1 to Length(S) do
    if S[I]<>' ' then
      begin Delete(S,1,I-1); Break; end;
  For I:=Length(S) downto 1 do
    if S[I]<>' ' then
      begin Delete(S,I+1,MaxInt); Break; end;
end;

function GetStrs(const S : string; Index : integer; const Default : string) : string;
var
  SS : TStringList;
begin
  try
    SS:=TStringList.Create;
    try
      SS.Text:=S;
      Result:=SS[Index];
    finally
      SS.Free;
    end;
  except
    Result:=Default;
  end;
end;

function GetValues(const Text, ValueName : string) : string;
var
  Strs : TStringList;
begin
  Strs := TStringList.Create;
  Strs.Text := Text;
  result := Strs.Values[ValueName];
  Strs.Free;   
end;

Function  GetCountSymbolsBySet(const S : string; CS : TCharSet) : integer;
var P : PChar;
begin
  Result:=0;
  if S='' then exit;
  P:=@S[1];
  While P^<>#0 do
    begin
      if P^ in CS then Inc(Result);
      Inc(P);
    end;
end;

function  TextToStr(S : string) : string;
var I : integer;
begin
  Result:='';
  while S<>'' do
    begin
      I:=Pos('/',S);
      if I<1 then
        begin
          Result:=Result+S;
          S:='';
        end
      else
        begin
          Result:=Result+Copy(S,1,I-1)+'//';
          Delete(S,1,I);
        end;
    end;
  S:=Result; Result:='';
  while S<>'' do
    begin
      I:=Pos(#13#10,S);
      if I<1 then
        begin
          Result:=Result+S;
          S:='';
        end
      else
        begin
          Result:=Result+Copy(S,1,I-1)+'/';
          Delete(S,1,I+1);
        end;
    end;
end;

function  StrToText(S : string) : string;
var I : integer;
begin
  Result:='';
  while S<>'' do
    begin
      I:=Pos('/',S);
      if I<1 then
        begin
          Result:=Result+S;
          S:='';
        end
      else
        begin
          Result:=Result+Copy(S,1,I-1);
          Delete(S,1,I);
          if (S<>'') and (S[1]='/') then
            begin
              Result:=Result+'/';
              Delete(S,1,1);
            end
          else
            begin
              Result:=Result+#13#10;
            end;
        end;
    end;
end;

function HTMLToStr(const s : string) : string;
var
  i : integer;
begin
  result := s;
  repeat
    i := Pos('%20', result);
    if i < 1 then break;
    Delete(result, i, 2);
    result[i] := ' ';
  until False;
end;

end.
