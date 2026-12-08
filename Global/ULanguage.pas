unit ULanguage;

interface

Uses
  Windows, Messages, Classes;

Const
  cmReloadPhrase        = wm_USER+10;

Function  Ph(Index : integer) : string;
Procedure LoadLanguage(aFileName,aSignature : string);
Procedure FreeLanguage;
Function  IsLanguageLoaded : boolean;

Const
  Phrases : TStringList = nil;

implementation

Uses
  USystem, SystemPlus, SysUtils;

Function  IsLanguageLoaded : boolean;
Begin
  Result:=Assigned(Phrases);
End;

Function  Ph(Index : integer) : string;
Begin
  Result:='';
  if Assigned(Phrases) then
    if (Index>=0) and (Index<Phrases.Count) then Result:=Phrases[Index];
End;

Procedure LoadLanguage(aFileName,aSignature : string);
Var
  Stm : TNStream;
  S   : string;
  N,I : integer;
  List : TStringList;
  P    : pointer;
Begin
  Stm:=TNStream.Create(aFileName,fmOpenRead+fmShareDenyWrite);
  List:=nil;
  try
    List:=TStringList.Create;
    SetLength(S,Length(aSignature));
    Stm.Read(S[1],Length(aSignature));
    if S<>aSignature then
      raise Exception.CreateFmt('Invalid file format %s',[aFileName]);
    N:=Stm.ReadInt;
    For I:=1 to N do List.Add(Stm.ReadStr);

    P:=List;
    List:=Phrases;
    Phrases:=P;
  finally
    Stm.Free; List.Free;
  End;
End;

Procedure FreeLanguage;
Begin
End;

end.
