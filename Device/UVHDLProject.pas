// При генерации VHDL описания TProjectVHDLItem и TProjectsVHDL собирают
//  текст описаний устройств и тестов

unit UVHDLProject;

interface

Uses
  SysUtils, USystem, Classes, UProject, IntTypes;

Type
  TDeviceVHDescribe = class
    FName,FFileName : string;
    FMemSize : integer;
    Constructor Create(Name,FileName : string; aMemSize : integer);
  End;

  TProjectVHDLItem = class
    FProject       : TProject;
    FFileName,FName: string;
    FNames,FTexts  : TStringList;
    FFlexible      : boolean;
    Constructor Create(Project : TProject);
    Constructor CreateTest(const FileName : string; Flexible : boolean);
    Destructor  Destroy;                                                             override;
    Function    HaveDescribe(const Name : string) : integer;
    Procedure   AddDescribe(const Name,FName : string; aMemSize : integer; Desc : TStringList);
    Procedure   AddItem(P : TProjectVHDLItem);
    Function    Save(Path : string; IsPath : boolean) : string;
  End;

  TProjectsVHDL = class(TNList)
  private
  public
    Function    HaveDescribe(Project : TProject; const Name,FileName : string) : integer;
    Function    FindItem(Project : TProject) : TProjectVHDLItem;
    Procedure   AddDescribe(Project : TProject; Name,FName : string; aMemSize : integer; Desc : TStringList);
    Procedure   AddTestDescribe(const FileName,Name : string; Desc : TStringList; Flexible : boolean);

    Function    Save(ProjectName,Path : string) : TStringList;
  End;

implementation

Uses
  UConsts, SystemPlus, Phrase, ULanguage;

Constructor TDeviceVHDescribe.Create(Name,FileName : string; aMemSize : integer);
begin
  inherited create;
  Name:=Name;
  FFileName:=FileName;
  FMemSize:=aMemSize;
end;

////////////////////// TProjectVHDLItems ///////////////////////
Constructor TProjectVHDLItem.Create(Project : TProject);
Begin
  Inherited Create;
  FProject:=Project;
  FNames:=TStringList.Create; //FNames.Sorted:=True;
  FTexts:=TStringList.Create;
  FFlexible:=True;
End;

Constructor TProjectVHDLItem.CreateTest(const FileName : string; Flexible : boolean);
Begin
  Create(nil);
  FFileName:=FileName;
  FFlexible:=Flexible;
End;

Destructor  TProjectVHDLItem.Destroy;
var I : integer;
Begin
  For I:=0 to FNames.Count-1 do TObject(FNames.Objects[I]).Free;
  FNames.Free;
  FTexts.Free;
  Inherited;
End;

Function    TProjectVHDLItem.HaveDescribe(const Name : string) : integer;
Begin
  Result:=FNames.IndexOf(Name);
End;

Procedure   TProjectVHDLItem.AddDescribe;
var
  I : integer;
  P : TDeviceVHDescribe;
  PD : TDeviceVHDescribe;
Begin
  I:=HaveDescribe(Name);
  // if was create
  if I>=0 then
    // Is equal
    begin
      PD:=Pointer(FNames.Objects[I]);
      if (CompareText(PD.FName,Name)=0) and  (PD.FFileName<>FName) then
        raise Exception.CreateFmt(Ph(pherTwoDifferentDevice),[Name]);
    end;
  P:=TDeviceVHDescribe.Create(Name,FName,aMemSize);
  FNames.AddObject(Name,P);
  FTexts.Add('');
  FTexts.AddStrings(Desc);
End;

Procedure   TProjectVHDLItem.AddItem(P : TProjectVHDLItem);
Begin
  FNames.AddStrings(P.FNames);
  P.FNames.Clear;
  FTexts.Add('');
  FTexts.AddStrings(P.FTexts);
End;

Function    TProjectVHDLItem.Save(Path : string; IsPath : boolean) : string;
Var
  L : TStringList;
  I : integer;
  S : string;
Begin
  if FFlexible then
    Begin
      L:=TStringList.Create;
      try
        S:=DateToStr(Now)+' ('+SysUtils.TimeToStr(Now)+')';
        S:=S+RepChar(' ',59-Length(S))+'--';
        L.Add('-----------------------------------------------------------------------------');
        L.Add('--                                                                         --');
        L.Add('-- This source file was create automatically from HLCCAD                   --');
        L.Add('--   Creating : '+S);
        L.Add('--                                                                         --');
        S:=IntToStr(FNames.Count); S:=S+RepChar(' ',55-Length(S))+'--';
        L.Add('--   Device count : '+S);
        if FNames.Count>0 then
          L.Add('--   Devices list :                                                        --');
        For I:=0 to FNames.Count-1 do
          Begin
            S:=StrToID(FNames[I]);
            if Length(S)>68 then S:=S+'--'
              else S:=S+RepChar(' ',68-Length(S))+'--';
            L.Add('--     '+S);
          End;
        L.Add('-----------------------------------------------------------------------------');
        L.AddStrings(FTexts);
        if IsPath then
          Begin
            if Assigned(FProject) and IsPath then Result:=ExtractFileName(FProject.FileName)
              else Result:=FFileName;
            Result:=Path+SetExt(Result,'.VHD');
          End else Result:=Path;
        L.SaveToFile(Result);
      finally
        L.Free;
      End;
    End
  else
    Begin
      L:=TStringList.Create;
      try
        L.AddStrings(FTexts);
        Result:=FFileName;
        Result:=Path+FFileName;
        L.SaveToFile(Result);
      finally
        L.Free;
      End;
    End;
End;

/////////////////////// TProjectsVHDL //////////////////////////
Function    TProjectsVHDL.HaveDescribe(Project : TProject; const Name,FileName : string) : integer;
Var P : TProjectVHDLItem;
Begin
  Result:=-1;
  P:=FindItem(Project);
  if Not Assigned(P) then Exit;
  Result:=P.HaveDescribe(Name);
  if Result>=0 then
    if TDeviceVHDescribe(P.FNames.Objects[Result]).FFileName<>FileName then Result:=-2;
End;

Function    TProjectsVHDL.FindItem(Project : TProject) : TProjectVHDLItem;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=TProjectVHDLItem(List[I]);
      if Result.FProject=Project then Exit;
    End;
  Result:=nil;
End;

Procedure   TProjectsVHDL.AddDescribe;
Var P : TProjectVHDLItem;
Begin
  P:=FindItem(Project);
  if Not Assigned(P) then
    Begin
      P:=TProjectVHDLItem.Create(Project);
      if Project=nil then Insert(0,P)
        else Add(P);
    End;
  P.AddDescribe(Name,FName,aMemSize,Desc);
End;

Procedure   TProjectsVHDL.AddTestDescribe(const FileName,Name : string; Desc : TStringList; Flexible : boolean);
Var P : TProjectVHDLItem;
Begin
  P:=TProjectVHDLItem.CreateTest(FileName,Flexible);
  Add(P);
  P.AddDescribe(Name,'TestDevice',0,Desc);
End;

Function TProjectsVHDL.Save(ProjectName,Path : string) : TStringList;
Var
  I : integer;
  P : TProject;
  PMain,PI,PIVec : TProjectVHDLItem;
Begin
  Result:=TStringList.Create;
  if Count=0 then Exit;
  PIVec:=nil; PMain:=nil;
  try
    if VHDLOptions and flVHDLByDevice<>0 then
      Begin
        For I:=0 to Count-1 do
          Begin
            P:=TProjectVHDLItem(List[I]).FProject;
            if Assigned(P) then
              if CompareText(ProjectName,P.FileName)=0
                then Begin PMain:=List[I]; Break; End;
          End;
        if Not Assigned(PMain) then PMain:=TProjectVHDLItem(List[0]);
        ProjectName:=PMain.FNames[PMain.FNames.Count-1];
        For I:=0 to Count-1 do
          Begin
            PI:=List[I];
            if PI=PMain then Continue;
            if PI.FFlexible then
              PMain.AddItem(TProjectVHDLItem(List[I]))
            else
              PIVec:=PI;
          End;
        With PMain do
          Result.Add(Save(Path+SetExt(StrToID(ProjectName),'.VHD'),False));
      End
    else
      For I:=0 to Count-1 do
        Result.Add(TProjectVHDLItem(List[I]).Save(Path,True));
    if Assigned(PIVec) then Result.Add(PIVec.Save(Path,True));
  except
    Result.Free; raise;
  End;
End;

end.
