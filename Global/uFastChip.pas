unit uFastChip;

interface

uses
  Classes, SysUtils,
  IntTypes,
  uCorpus;

procedure MakeFastChipProject(const FileName : string; Corpus : TCorpus);

implementation

procedure MakeFastChipProject(const FileName : string; Corpus : TCorpus);
var
  I,J : integer;
  Strs,Names : TStringList;
  S,SS,SLink,SPin : string;
  Pin : TContact;
  P   : integer;
  function aFind(const S: string) : boolean;
  begin
    Result:=False;
    While P<Strs.Count do
      begin
        Inc(P);
        if Pos(S,Strs[P-1])>0 then begin Result:=True; exit; end;
      end;
  end;
begin
  Strs:=nil; Names:=nil;
  try
    Strs:=TStringList.Create;
    Names:=TStringList.Create;

    if FileExists(FileName) then Strs.LoadFromFile(FileName);
    P:=0;

    // Find NETS section
    if not aFind('_Nets_') then exit;
    // Find main names
    while P<Strs.Count do
      begin
        S:=Strs[P]; Inc(P);
        if Pos('_Nets_user_',S)>0 then break;
        I:=Pos('net ',S);
        if I<1 then continue;
        Delete(S,1,I+3);
        I:=Pos('[',S);
        if I<1 then
          begin
            I:=Pos(';',S);
            if I<1 then exit;
          end;
        Delete(S,I,MaxInt);
        Names.Add(UpperCase(S));
      end;
    // Delete user names
    While P<Strs.Count do
      begin
        if Pos('_Nets_end_',Strs[P])>0 then break
          else Strs.Delete(P);
      end;
    if P>Strs.Count then exit;

    // Prepare data
    SLink:=StrToID(Corpus.Name);
    SLink:='    '+SLink+' '+SLink+'_A (';
    SPin:=''; J:=0;

    for I:=0 to Corpus.FContact.Count-1 do
      begin
        Pin:=Corpus.FContact[I];
        if Pin.Dimension>1 then SS:='['+IntToStr(Pin.Dimension-1)+':0]' else SS:='';
        S:=StrToID(Pin.Name);
        if Names.IndexOf(UpperCase(S))<0 then
          begin
            if SPin<>'' then SPin:=SPin+#13;
            SPin:=SPin+'    net '+S+SS+';';
            Inc(J);
          end;
        SLink:=SLink+'.'+S+'='+S+SS+', ';
      end;
    SLink:=SLink+':family="E5");';

    // Add nets
    Strs.Insert(P,SPin);
    Inc(P,J+1);

    if not aFind('_Links_user_') then exit;
    While P<Strs.Count do
      begin
        if Pos('_Links_end_',Strs[P])>0 then break
          else Strs.Delete(P);
      end;
    Strs.Insert(P,SLink);
    Strs.SaveToFile(FileName);
  finally
    Strs.Free; Names.Free;
  end;
end;

end.
