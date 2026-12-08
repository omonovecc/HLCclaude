unit USections;

interface

uses
  Forms, Windows, Classes, SpinLongEdit, SystemPlus, USystem, Graphics, uStrs;

type
  TSectionStrings = class
  private
    FStrings,FSection : TStrings;
    Function    SectionPos(Section : string) : integer;
    Function    SectionLen(SectionPos : integer) : integer;
    Function    GetText : string;
    Procedure   SetText(S : string);
    Function    GetMagicText : string;
    Procedure   SetMagicText(S : string);
  public
    property Section : TStrings read FSection;
    property Text : string read GetText write SetText;
    property MagicText : string read GetMagicText write SetMagicText;
    Constructor Create;
    Constructor CreateFromFile(aFileName : string);
    Function    ReadString   (Ident, Default: string): string;
    Procedure   WriteString  (Ident, Value: String);
    Function    ReadInteger  (Ident: string; Default: Longint): Longint;
    Procedure   WriteInteger (Ident: string; Value: Longint);
    Function    ReadBool     (Ident: string; Default: Boolean): Boolean;
    Procedure   WriteBool    (Ident: string; Value: Boolean);
    Function    ReadBoolean  (Ident: string; Default: Boolean): Boolean;
    Procedure   WriteBoolean (Ident: string; Value: Boolean);
    Function    ReadTime     (Ident: string; Default: TTime): TTime;
    Procedure   WriteTime    (Ident: string; Value: TTime);
    Function    ReadColor    (Ident: string; Default: TColor) : TColor;
    Procedure   WriteColor   (Ident: string; Value: TColor);

    Function    ReadStrings : TStrings;
    Procedure   WriteStrings(S : TStrings);

    Function    ReadWindowState(Ident : string; Default : TWindowState) : TWindowState;
    Procedure   WriteWindowState(Ident : string; Value : TWindowState);

    Procedure   ReadSection  (Section: string; Strings: TStrings);
    Procedure   WriteSection (Section: string; Strings: TStrings);
    Procedure   EraseSection (Section: string);
    Procedure   DeleteKey    (Ident: String);
    Procedure   Clear;

    Procedure   LoadFromFile(FileName : string);
    Procedure   SaveToFile (FileName : string);
  end;

implementation

Uses
  SysUtils;

Function    TSectionStrings.GetText : string;
Begin
  Result:=FStrings.Text;
End;

Procedure   TSectionStrings.SetText(S : string);
Begin
  FStrings.Text:=S;
End;

Function    TSectionStrings.GetMagicText : string;
Var I : integer;
  Function aCheck(S : string):string;
  Var I : integer;
  Begin
    Result:=S;
    For I:=1 to Length(Result) do
      Case Result[I] of
        '[' : Result[I]:='{';
        ']' : Result[I]:='}';
      End;
  End;
Begin
  Result:='';
  FStrings.Text:=FStrings.Text;
  For I:=0 to FStrings.Count-1 do
    Result:=Result+'°'+aCheck(FStrings[I]);
End;

Procedure   TSectionStrings.SetMagicText(S : string);
Var I : integer;
  Function aCheck(S : string):string;
  Var I : integer;
  Begin
    Result:=S;
    For I:=1 to Length(Result) do
      Case Result[I] of
        '{' : Result[I]:='[';
        '}' : Result[I]:=']';
      End;
  End;
Begin
  FStrings.Text:='';
  Repeat
    I:=Pos('°',S);
    if I<1 then Break;
    FStrings.Add(aCheck(Copy(S,1,I-1)));
    S:=Copy(S,I+1,Length(S));
  Until False;
  FStrings.Add(aCheck(S));
End;
            
Constructor TSectionStrings.Create;
Begin
  Inherited;
  FStrings:=TStringList.Create;
  FSection:=TStringList.Create;
End;

Constructor TSectionStrings.CreateFromFile(aFileName : string);
Begin
  Create;
  LoadFromFile(aFileName);
End;

Function    TSectionStrings.ReadString(Ident, Default: string): string;
Begin
  Result:=FSection.Values[Ident];
  if Result='' then Result:=Default;
End;

Procedure   TSectionStrings.WriteString(Ident, Value: String);
Begin
  FSection.Values[Ident]:=Value;
End;

Function    TSectionStrings.ReadInteger(Ident: string; Default: Longint): Longint;
Begin
  Result:=Default;
  Ident:=FSection.Values[Ident];
  if Ident>'' then
    try Result:=StrToInt(Ident);
    except
    End;
End;

Procedure   TSectionStrings.WriteInteger(Ident: string; Value: Longint);
Begin
  FSection.Values[Ident]:=IntToStr(Value);
End;

Function    TSectionStrings.ReadBool(Ident: string; Default: Boolean): Boolean;
Begin
  Ident:=FSection.Values[Ident];
  if Ident<>'' then Result:=(UpperCase(Ident)='TRUE')
    else Result:=Default;
End;

Procedure   TSectionStrings.WriteBool(Ident: string; Value: Boolean);
Begin
  if Value then
    FSection.Values[Ident]:='True'
  else
    FSection.Values[Ident]:='False';
End;

Function    TSectionStrings.ReadBoolean(Ident: string; Default: Boolean): Boolean;
Begin
  Ident:=FSection.Values[Ident];
  if Ident<>'' then Result:=(UpperCase(Ident)='TRUE')
    else Result:=Default;
End;

Procedure   TSectionStrings.WriteBoolean(Ident: string; Value: Boolean);
Begin
  if Value then
    FSection.Values[Ident]:='True'
  else
    FSection.Values[Ident]:='False';
End;

Function    TSectionStrings.ReadTime(Ident: string; Default: TTime): TTime;
Begin
  Ident:=FSection.Values[Ident];
  if Ident<>'' then Result:=StrToComp(Ident)
    else Result:=Default;
End;

Procedure   TSectionStrings.WriteTime(Ident: string; Value: TTime);
Begin
  FSection.Values[Ident]:=CompToStr(Value);
End;

Function    TSectionStrings.ReadColor    (Ident: string; Default: TColor) : TColor;
Begin
  Result:=ReadInteger(Ident,Default);
End;

Procedure   TSectionStrings.WriteColor   (Ident: string; Value: TColor);
Begin
  WriteInteger(Ident,Value);
End;

Function    TSectionStrings.ReadStrings : TStrings;
Begin
  Result:=FSection;
End;

Procedure   TSectionStrings.WriteStrings(S : TStrings);
Begin
  FSection.Text:=S.Text;
End;

Function    TSectionStrings.ReadWindowState(Ident : string; Default : TWindowState) : TWindowState;
Begin
  Ident:=FSection.Values[Ident];
  if Ident<>'' then Result:=StrToWindowState(Ident)
    else Result:=Default;
End;

Procedure   TSectionStrings.WriteWindowState(Ident : string; Value : TWindowState);
Begin
  FSection.Values[Ident]:=WindowStateToStr(Value);
End;

Function    TSectionStrings.SectionPos(Section : string) : integer;
Begin
  Result:=Pos('['+Section+']',FStrings.Text);
End;

Function    TSectionStrings.SectionLen(SectionPos : integer) : integer;
Var S : string;
Begin
  if SectionPos<1 then
    begin Result:=0; exit; end;
  S:=Copy(FStrings.Text,SectionPos+1,High(Integer));
  Result:=Pos('[',S);
  if Result<1 then Result:=Length(S);
End;

Procedure   TSectionStrings.ReadSection(Section: string; Strings: TStrings);
Var I : integer;
Begin
  I:=SectionPos(Section);
  FSection.Text:=Copy(FStrings.Text,I,SectionLen(I));
  if Assigned(Strings) then
    begin
      Strings.Assign(FSection);
      if Strings.Count>0 then Strings.Delete(0); 
    end;
End;

Procedure   TSectionStrings.WriteSection(Section: string; Strings: TStrings);
var
  i : integer;
  s : string;
Begin
  EraseSection(Section);
  FStrings.Add('['+Section+']');
  if Assigned(Strings) then
    for i := 0 to Strings.Count-1 do
      begin
        s := Strings[i];
        if s <> '' then fStrings.Add(s);
      end
  else
    FStrings.Append(FSection.Text);
End;

Procedure   TSectionStrings.EraseSection(Section: string);
  Function  aErase : boolean;
  Var
    S : string;
    I : integer;
  Begin
    I:=SectionPos(Section);
    Result:=I>0;
    if Not Result then Exit;
    S:=FStrings.Text;
    FStrings.Text:=Copy(S,1,I-1)+Copy(S,I+SectionLen(I)+1,High(Integer));
  End;
Begin
  While aErase do;
End;

Procedure   TSectionStrings.DeleteKey(Ident: String);
Var I : integer;
Begin
  For I:=0 to FSection.Count-1 do
    if Copy(FSection[I],1,Length(Ident))=Ident then
     Begin
       FSection.Delete(I);
       Exit;
     End;
End;

Procedure   TSectionStrings.LoadFromFile(FileName : string);
Begin
  FStrings.LoadFromFile(FileName);
End;

Procedure   TSectionStrings.SaveToFile (FileName : string);
Begin
  FStrings.SaveToFile(FileName);
End;

Procedure   TSectionStrings.Clear;
Begin
  FSection.Clear;
End;

end.
