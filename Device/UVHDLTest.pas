unit UVHDLTest;

interface

Uses
  Classes, EnvOptionsForm,
  VHDLSupport, SystemPlus, EditDelay, IntTypes,
  SysUtils, UCorpus, UScheme, USystem, UConsts;

Type
  TVHDLTest = class(TVHDLTestSupport)
  private
    FLine   : TStringList;
    FCorpus : TCorpus;
    FTime   : TTime;
  public
    Constructor Create(C : TCorpus; Line : TStringList; TestFile : string);
    Procedure   SetValue(Name : string; dTime : TTime; Value : string);            override;
    Procedure   TestValue(Name : string; dTime : TTime; Value : string);           override;
  End;

  TVHDLTestVec = class(TVHDLTestSupportByName)
  private
    FLine     : TStringList;
    FCorpus   : TCorpus;
    LastName  : string;
    NeedClose : boolean;
    FTime     : TTime;
    FLastTime : TTime;
    FIO       : boolean;
    FIgnore   : boolean;
  public
    property MaxTime : TTime read FTime;
    Constructor Create(C : TCorpus; Line : TStringList; TestFile : string);
    Destructor  Destroy;                                                           override;
    Procedure   SetValue(Name : string; dTime : TTime; Value : string);            override;
    Procedure   TestValue(Name : string; dTime : TTime; Value : string);           override;
  End;

implementation

Function aValidValue(const S : string) : boolean;
var I : integer;
begin
  Result:=False;
  For I:=1 to Length(S) do
    if Not (S[I] in ['0','1','Z']) then Exit;
  Result:=True;
end;

//////////////////// TVHDLTest ////////////////////
Constructor TVHDLTest.Create;
Begin
  Inherited Create(TestFile);
  FCorpus:=C;
  FLine:=Line;
End;

Procedure TVHDLTest.SetValue(Name : string; dTime : TTime; Value : string);
Var
  C : TContact;
  J : integer;
Begin
  FTime:=FTime+DTime;
  if dTime>0 then FLine.Add('    wait for '+DelayToStrDelay(dTime)+';');
  if Length(Value)=0 then Exit;
  C:=nil;
  if FCorpus.FindContactByName(Name,C) then
    Begin
      J:=C.Dimension;
      Value:=Copy(Value,1,J);
      While Length(Value)<J do Value:='0'+Value;
    End;
  if Length(Value)>1 then Value:='"'+Value+'";'
    else Value:=''''+Value+''';';
  FLine.Add('    '+StrToID(Name)+'<='+Value);
End;

Procedure TVHDLTest.TestValue(Name : string; dTime : TTime; Value : string);
Var
  C : TContact;
  J : integer;
Begin
  if dTime<>0 then dTime:=dTime+100;
  FTime:=FTime+DTime;
  if dTime>0 then FLine.Add('    wait for '+DelayToStrDelay(dTime)+';');
  if Length(Value)=0 then Exit;
  C:=nil;
  if FCorpus.FindContactByName(Name,C) then
    Begin
      J:=C.Dimension;
      Value:=Copy(Value,1,J);
      While Length(Value)<J do Value:='0'+Value;
    End;
  if Length(Value)>1 then Value:='"'+Value+'"'
    else Value:=''''+Value+'''';
  FLine.Add('    assert ('+StrToID(Name)+'='+Value+')');
  FLine.Add('      report "Test failed on '+StrToID(Name)+' at '+DelayToStr(FTime)+'" severity ERROR;');
End;

//////////////////// TVHDLTestVec ////////////////////
Constructor TVHDLTestVec.Create(C : TCorpus; Line : TStringList; TestFile : string);
Begin
  if EnvOptionsForm.Options.FullOutputTesting then
    Inherited create_VHDLtest(TestFile)
  else
    Inherited Create(TestFile);
  FCorpus:=C;
  FLine:=Line;
End;

Destructor TVHDLTestVec.Destroy;
Begin
  if NeedClose then FLine.Add(';');
  Inherited;
End;

Procedure TVHDLTestVec.SetValue(Name : string; dTime : TTime; Value : string);
Var
  C : TContact;
  S : string;
Begin
  // if new contact
  if (CompareText(LastName,Name)<>0) or Not FIO then
    Begin
      if NeedClose then FLine.Add(';');
      NeedClose:=False;
      FIgnore:=True;
      FLastTime:=-1;

      C:=nil; FCorpus.FindContactByName(Name,C);
      if Not Assigned(C) then Exit;
      if Not C.IsCanReciveValue then Exit;

      LastName:=Name;

      S:=StrToID(Name);
      if flVHDLVECType=tvtScheme then
        if C.Dimension>1 then S:=S+'['+IntToStr(C.Dimension-1)+'..0]';
      FLine.Add('INPUTS '+S+'\Bin;');
      FLine.Add('PATTERN');
      FIO:=True;
      NeedClose:=True;
      FIgnore:=False;
    End;
  if FIgnore then Exit;
  if Not aValidValue(Value) then Exit;
  if FLastTime=dTime then Exit;
  FLastTime:=dTime;
  if dTime>FTime then FTime:=dTime;
  // Add settings
  FLine.Add(SetLenStr(CompToStr(dTime)+'>',25,False)+Value);
End;

Procedure TVHDLTestVec.TestValue(Name : string; dTime : TTime; Value : string);
Var
  C : TContact;
  S : string;
Begin
  // if new contact
  if (CompareText(LastName,Name)<>0) or FIO then
    Begin
      if NeedClose then FLine.Add(';');
      NeedClose:=False;
      FIgnore:=True;
      FLastTime:=-1;

      C:=nil; FCorpus.FindContactByName(Name,C);
      if Not Assigned(C) then Exit;
      if Not C.IsCanSendValue then Exit;

      LastName:=Name;
      S:=StrToID(Name);
      if flVHDLVECType=tvtScheme then
        if C.Dimension>1 then S:=S+'['+IntToStr(C.Dimension-1)+'..0]';
      FLine.Add('OUTPUTS '+S+'\Bin;');
      FLine.Add('PATTERN');
      FIO:=False;
      NeedClose:=True;
      FIgnore:=False;
    End;
  if FIgnore then Exit;
  if Not aValidValue(Value) then Exit;
  if FLastTime=dTime then Exit;
  FLastTime:=dTime;
  if dTime>FTime then FTime:=dTime;
  // Add settings
  FLine.Add(SetLenStr(CompToStr(dTime)+'> = ',25,False)+Value);
End;

end.
