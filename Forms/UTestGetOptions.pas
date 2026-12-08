unit UTestGetOptions;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, Mask, UProgressForm, EnvOptionsForm,
  ExtCtrls, uHIComps, CheckLst;

type
  TFormTestOptions = class(TForm)
    CheckDLInfo: TCheckBox;
    CheckModeling: TCheckBox;
    CheckVHDL: TCheckBox;
    LabelProject: TLabel;
    LabelDirectory: TLabel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    CheckAutoStart: TCheckBox;
    LabelVHDLTester: TLabel;
    CheckStatist: TCheckBox;
    LabelStatist: TLabel;
    CheckVHDLExt: TCheckBox;
    CheckFullOutputTesting: TCheckBox;
    EditVHDLTester: TEditFileName;
    EditStatist: TEditFileName;
    CheckProjects: TCheckListBox;
    CheckUniICS: TCheckBox;
    EditFile: TEditFileName;
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    Procedure   LoadPhrase;
  public
    { Public declarations }
    Constructor Create_;
    Function    Generate(Sender : TObject) : boolean;
  end;

var
  FormTestOptions: TFormTestOptions;

implementation

uses
  UMessageWindow, UProject, UScheme, UProjectInspector, IntTypes,
  ULanguage, Phrase, UConsts, USystem, UCorpus, EditDelay, SystemPlus, UTestes,
  UHelp,
  UCLBase, teTextEditor, UMain;

{$R *.DFM}
Procedure   TFormTestOptions.LoadPhrase;
Begin
                         Caption:=Ph(phtgoCaption             );
  LabelProject          .Caption:=Ph(phtgoProjects            );
  LabelDirectory        .Caption:=Ph(phtgoDirectory           );
  CheckDLInfo           .Caption:=Ph(phtgoDLInfo              );
  CheckModeling         .Caption:=Ph(phtgoModeling            );
  CheckVHDL             .Caption:=Ph(phtgoVHDL                );
  CheckVHDLExt          .Caption:=Ph(phtgoVHDLExt             );
  CheckAutoStart        .Caption:=Ph(phtgoAutoStart           );
  CheckStatist          .Caption:=Ph(phtgoBuildStatistics     );
  CheckFullOutputTesting.Caption:=Ph(phtgoCheckFullOutputTesting);
  LabelVHDLTester       .Caption:=Ph(phtgoVHDLTester          );
  LabelStatist          .Caption:=Ph(phtgoStatist             );
  CheckUniICS           .Caption:=Ph(phtgoUniICS              );
  ButtonCancel          .Caption:=Ph(phCancel                 );
End;

Constructor TFormTestOptions.Create_;
Var I : integer;
Begin
  Create(nil);
  LoadPhrase;
  EditFile.Text:=Options.tgoOutput;
  if Options.tgoVHDLTester='' then Options.tgoVHDLTester:=ProgramPath+'BIN\VHDLTester.bat';
  if Options.tgoStatist   ='' then Options.tgoStatist   :=ProgramPath+'BIN\Statist.exe';
  EditFile.Filter:=Ph(phScriptExtension);
  EditFile.DefaultExt:='cld';
  For I:=0 to ListProject.Count-1 do
    Begin
      CheckProjects.Items.AddObject(TProject(ListProject[I]).Caption,ListProject[I]);
      CheckProjects.Checked[I]:=False;
    End;
  EditVHDLTester.Text:=Options.tgoVHDLTester;
  EditStatist.Text:=Options.tgoStatist;
  CheckDLInfo           .Checked:=Options.tgoFlags and tgoDLInfo<>0;
  CheckModeling         .Checked:=Options.tgoFlags and tgoModeling<>0;
  CheckVHDL             .Checked:=Options.tgoFlags and tgoVHDL<>0;
  CheckVHDLExt          .Checked:=Options.tgoFlags and tgoVHDLExt<>0;
  CheckAutoStart        .Checked:=Options.tgoFlags and tgoAutoStart<>0;
  CheckStatist          .Checked:=Options.tgoFlags and tgoBuildStatist<>0;
  CheckUniICS           .Checked:=Options.tgoFlags and tgoUniICS<>0;
  CheckFullOutputTesting.Checked:=Options.tgoFlags and tgoFullOutputTesting<>0;
  if ShowModal<>mrOk then Abort;
  SetMask(Options.Data.tgoFlags,tgoDLInfo,CheckDLInfo.Checked);
  SetMask(Options.Data.tgoFlags,tgoModeling,CheckModeling.Checked);
  SetMask(Options.Data.tgoFlags,tgoVHDL,CheckVHDL.Checked);
  SetMask(Options.Data.tgoFlags,tgoVHDLExt,CheckVHDLExt.Checked);
  SetMask(Options.Data.tgoFlags,tgoAutoStart,CheckAutoStart.Checked);
  SetMask(Options.Data.tgoFlags,tgoBuildStatist,CheckStatist.Checked);
  SetMask(Options.Data.tgoFlags,tgoUniICS,CheckUniICS.Checked);
  SetMask(Options.Data.tgoFlags,tgoFullOutputTesting,CheckFullOutputTesting.Checked);
  Options.tgoVHDLTester:=EditVHDLTester.Text;
  Options.tgoOutput:=EditFile.Text;
  Options.tgoStatist:=EditStatist.Text;

  MessageWindow.Clear;
  ShowProgress(Ph(phtgoAnalyseProject)+' ',Generate);

  if CheckAutoStart.Checked then
    Begin
      CLManager.Run(EditFile.Text);
      TextManager.OpenFromFile(ChangeFileExt(EditFile.Text,'.log'));
    End;
End;

Function TFormTestOptions.Generate;
Const
  Path : string = '';
Var
  Progress : TProgressForm;
  ProjectName : string;
  Number  : integer;
  Project : TProject;
  Strs    : TStringList;
  FIgnore : boolean;
  TestStrs,TreePath : TStringList;
  Function aGetPath : string;
  Var
    I : integer;
    S : string;
  Begin
    Result:='';
    For I:=0 to TreePath.Count-1 do
      Begin
        S:=TreePath[I];
        if Result<>'' then Result:=Result+'\';
        Result:=Result+S;
      End;
    if Result<>'' then Result:=Result+'\';
  End;
  // Create task
  Procedure CreateTask(Scheme : TScheme; TestName,AnnName,CorpusName : string);
  Var
    MaxTime : string;
    I,CountContact : integer;
    TestShortName,TestCaption,PathTask,PathCondition : string;
    Function aTypeToStr(B : byte) : string;
    Begin
      Case B of
        mtIn  : Result:='вход';
        mtOut : Result:='выход';
        else    Result:='вход/выход';
      End;
    End;
  Begin
    try
      PathTask:=aGetPath+CorpusName;
      TestStrs.Add('');
      TestStrs.Add('echo "Testing '+ExtractFileName(Project.FileName)+' '+PathTask+'"; SaveLog');
      TestStrs.Add('ClearErrors');
      try MaxTime:=CompToStr(GetMaxTimeFromTestFile(TestName,Scheme));
      except MaxTime:='1';
      End;

      if CheckModeling.Checked or CheckVHDL.Checked then
        TestStrs.Add('MLimit="'+MaxTime+'"; MTest="'+Scheme.FullName(TestName)+'"');

      if CheckModeling.Checked then
        TestStrs.Add('Echo "Modeling"; SaveLog; Run "'+PathTask+'"; Reset;');

      if CheckVHDL.Checked or CheckVHDLExt.Checked then
        TestStrs.Add('if ErrorCount = 0 then VOutput=CurDir "\VHDL\'+ChangeFileExt(ExtractFileName(Project.FileName),'')+'\'+StrToID(CorpusName)+'"; BuildVHDL "'+PathTask+
        '", Dir=VOutput, Test=True, TestType=VEC, Delays=False, ZEmul=True, FileName=Device;');

      if CheckVHDL.Checked then
        TestStrs.Add('if ErrorCount = 0 then echo "VHDL modeling"; SaveLog; RunVHDL "'+PathTask+'",VOutput "\'+StrToID(CorpusName)+'.vhd"; Reset;');

      if CheckVHDLExt.Checked then
        TestStrs.Add('if ErrorCount = 0 then echo "External VHDL modeling"; SaveLog; '+
                     'ExecSoft glTestBat, VOutput "\ '+StrToID(CorpusName)+' " glTestBATPath;'+
                     'VResult=File(VOutput "\'+StrToID(CorpusName)+'.crs");'+
                     'if VResult<>"Ok" then echo VResult;');

      if CheckUniICS.Checked then
        TestStrs.Add('if ErrorCount = 0 then echo "Testing through UniICS"; SaveLog; '+
                     'Call uXPath "uX.cld","'+ExtractFileName(Project.FileName)+'" Chr(13) "'
                     +CorpusName+'" Chr(13) "'
                     +Scheme.FullName(TestName)+'" Chr(13) "'
                     +MaxTime+'"; VResult=File(uXPath "ux.res");'+
                     'if VResult<>"" then echo "!" VResult[&0] Chr(13) ShiftStrs(VResult,2);');

      if Not CheckDLInfo.Checked then Exit;
      // Check dirs
      PathTask:=IntToStr(Number);
      Inc(Number);
      PathCondition:=Path+'\Condition\'+PathTask;
      PathTask:=Path+'\Tasks\'+PathTask;
      if Not MakeDirs(PathCondition) then raise Exception.Create('Not create dir '+PathCondition);
      if Not MakeDirs(PathTask) then raise Exception.Create('Not create dir '+PathTask);
      TestShortName:=ExtractFileName(TestName);
      TestCaption:=ChangeFileExt(TestShortName,'');
      CountContact:=Scheme.CountContact;
      // Create condition
      Strs.Clear;
      Strs.Add('<html>');
      Strs.Add('<head>');
      Strs.Add('<meta http-equiv="Content-Type" content="text/html; charset=windows-1251">');
      Strs.Add('<title>'+TestCaption+'</title>');
      Strs.Add('</head>');
      Strs.Add('<body bgcolor="#ffffff" text="#000000">');
      Strs.Add('<font face="Tahoma,Arial,Helvetica" size="-1">');
      Strs.Add('<p align="right"><b>Имя HLCCAD проекта:</b> '+TestShortName+'<br>');
      Strs.Add('<b>Входное устройство:</b> '+TestCaption+'</p>');

      if CountContact>0 then
        Begin
          Strs.Add('<table border="1" cellspacing="0" cellpadding="0" bordercolor="#BBBBBB" width="211">');
          Strs.Add('  <tr>');
          Strs.Add('    <td align="center" width="65"><font face="Tahoma,Arial,Helvetica" size="-1"><b>Название</b></font></td>');
          Strs.Add('    <td align="center" width="88"><font face="Tahoma,Arial,Helvetica" size="-1"><b>Размерность</b></font></td>');
          Strs.Add('    <td align="center" width="52"><font face="Tahoma,Arial,Helvetica" size="-1"><b>Тип</b></font></td>');
          Strs.Add('  </tr>');
          Strs.Add('  <tr>');
          Strs.Add('    <td align="center" width="65"><font face="Tahoma,Arial,Helvetica" size="-1">');
          For I:=0 to CountContact-2 do
            Strs.Add('      '+Scheme.Contact[I].Name+'<br>');
          Strs.Add('      '+Scheme.Contact[CountContact-1].Name+'</font></td>');

          Strs.Add('    <td align="center" width="88"><font face="Tahoma,Arial,Helvetica" size="-1">');
          For I:=0 to CountContact-2 do
            Strs.Add('      '+IntToStr(Scheme.Contact[I].Dimension)+'<br>');
          Strs.Add('      '+IntToStr(Scheme.Contact[CountContact-1].Dimension)+'</font></td>');

          Strs.Add('    <td align="center" width="52"><font face="Tahoma,Arial,Helvetica" size="-1">');
          For I:=0 to CountContact-2 do
            Strs.Add('      '+aTypeToStr(Scheme.Contact[I].MType)+'<br>');
          Strs.Add('      '+aTypeToStr(Scheme.Contact[CountContact-1].MType)+'</font></td>');

          Strs.Add('  </tr>');
          Strs.Add('</table>');
          Strs.Add('');

        End;
      Strs.Add('</body>');
      Strs.Add('</html>');
      Strs.SaveToFile(PathCondition+'\rules_top.htm');
      AnnotateToFile(Project,AnnName,PathCondition+'\condition.rtf');
      // Create test
      if Not FileExists(TestName) then
        Begin
          MessageWindow.AddEditorMessage(erError,Format(Ph(phTestNotFound),[TestName]),
            Scheme.Project.FileName,Scheme.FileName,Scheme.Name,Point(Step*2,Step*2),0);
          raise Exception.CreateFmt(Ph(phTestNotFound),[TestName]);
        End;
      Strs.Clear;
      Strs.Add('TYPE = USERS');
      Strs.Add('LANGUAGE = {PAS,CPP}');
      Strs.Add('CHECKER = ''d:\Program Files\hlccad\bin\hlccad.exe -Tester '+TestCaption+' '+MaxTime+' '+ProjectName+' $MAXPOINT$''');
      Strs.Add('CHECKFILES = {*.TST}');
      Strs.Add('CHECKSUBJECT = FILE');
      Strs.Add('EXTTYPE = ''Пользовательская''');
      Strs.SaveToFile(PathTask+'\task.cfg');
      CopyFile(TestName,PathTask+'\'+TestShortName);
    except
      on E : Exception do
        Begin
          if Not FIgnore then
            Case MessageDlg(E.Message+#13#10+Ph(phContinue),Dialogs.mtError,[mbYes,mbNo,mbYesToAll],0) of
              mrNo  : Abort;
              mrYesToAll : FIgnore:=True;
            End;
        End;
    End;
  End;
  Procedure AnalyseSub(PI : TProjectItem); forward;
  // Analyse point
  Procedure Analyse(PI : TProjectItem);
  Var
    TName,FName : string;
    S           : TScheme;
  Begin
    FName:=ChangeFileExt(PI.FileName,'');
    if PI.IsFolder then
      Begin
        TreePath.Add(PI.Name);
        AnalyseSub(PI);
        TreePath.Delete(TreePath.Count-1);
      End
    else
      // corpus -> build task
      Begin
        S:=ProjectInspector.LoadScheme(Project,PI.Name,FName+SchemeExt);
        try
          TName:=S.TestFile;
          if TName<>'' then
            CreateTask(S,S.FullName(TName),ChangeFileExt(PI.FileName,AnnExt),PI.Name);
        finally
          S.Free;
        End;
      End;
  End;
  Procedure AnalyseSub(PI : TProjectItem);
  Var
    P           : TProjectItem;
    I           : integer;
  Begin
    For I:=0 to PI.Count-1 do
      Begin
        P:=PI.Item[I];
        if P=nil then Continue;
        try
          if Not Progress.Continue then Abort;
          Analyse(P);
        finally
          Progress.Progress;
          P.Free;
        End;
      End;
  End;

  ////////////////////  Tests ////////////////////
  Procedure atAddHead;
  Var S : string;
  Begin
    if CheckFullOutputTesting.Checked then S:='on' else S:='off';
    TestStrs.Add('Set "echo"=off;');
    TestStrs.Add('LoadDesktop "'+MainForm.DSKName+'";');
    TestStrs.Add('Set "NeedLoadModelingDesktop"=off;');
    TestStrs.Add('Set "FullOutputTesting"='+S+';');
    TestStrs.Add('Language="English";');
    TestStrs.Add('ExcludeProjects;');
    TestStrs.Add('Log="'+Path+ChangeFileExt(ExtractFileName(EditFile.Text),'.log')+'";');
    TestStrs.Add('MLimit="None";');
    TestStrs.Add('glTestBAT="'+EditVHDLTester.Text+'";');
    TestStrs.Add('glTestBATPath=ExtractFilePath(glTestBAT);');
    TestStrs.Add('');
  End;

  Procedure atAddTail;
  Begin
    TestStrs.Add('');
    if CheckStatist.Checked then
      Begin
        TestStrs.Add('SaveLog');
        TestStrs.Add('ExecSoft "'+EditStatist.Text+'", Get("Log")');
      End;
    TestStrs.Add(':LEnd');
    TestStrs.Add('Exit');
  End;

  Procedure aForAll;
  Var
    I,J : integer;
    PI : TProjectItem;
  Begin
    J:=0;
    For I:=0 to CheckProjects.Items.Count-1 do
      Begin
        Project:=Pointer(CheckProjects.Items.Objects[I]);
        if not (TObject(Project) is TProject) then continue;
        if CheckProjects.Checked[I] then Inc(J,Project.CountOfItems(PointExt));
        TestStrs.Add('IncludeProject "'+Project.FileName+'"');
      End;
    TestStrs.Add('');
    if CheckUniICS.Checked then
      begin
        TestStrs.Add('uXPath=ExtractFilePath(ProjectFileName("uX.prj")) "Testing\"');
        TestStrs.Add('');
      end;
    Progress.MaxPos:=J;
    For I:=0 to CheckProjects.Items.Count-1 do
      Begin
        if Not CheckProjects.Checked[I] then Continue;
        Project:=Pointer(CheckProjects.Items.Objects[I]);
        if not (TObject(Project) is TProject) then continue;
        Progress.ItemName:=Project.Caption;
        TestStrs.Add('Project "'+Project.FileName+'"');
        PI:=Project.GetItem(ProjectRootName);
        try AnalyseSub(PI);
        finally PI.Free;
        End;
        if Not Progress.Continue then Abort;
      End;
    Progress.ItemName:='';
  End;

begin
  Progress:=Pointer(Sender);

  Path:=ExtractFilePath(EditFile.Text);
  MakeDirs(Path);
  FIgnore:=False;
  Number:=0;
  Strs:=nil; TestStrs:=nil; TreePath:=nil;
  try
    Strs:=TStringList.Create; TestStrs:=TStringList.Create; TreePath:=TStringList.Create;
    atAddHead;
    aForAll;
    atAddTail;
    uSystem.MakeDirs(Path);
    TestStrs.SaveToFile(EditFile.Text);
  finally
    Strs.Free; TestStrs.Free; TreePath.Free;
  End;
  Result:=True;
End;

function TFormTestOptions.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  StartHelp(Self);
  Result:=True;
end;

end.
