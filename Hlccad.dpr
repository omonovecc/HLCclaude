program HLCCAD;

uses
  windows,
  UMakePicture,
  UErrorlog,
  MPAmaker,
  Forms,
  SysUtils,
  Math,
  ComObj,
  FileCtrl,
  Classes,
  UMain in 'Forms\UMain.pas' {MainForm},
  UProject in 'Device\UProject.pas',
  USystem in 'Global\USystem.pas',
  UConsts in 'Global\UConsts.pas',
  UBaseClass in 'Device\UBaseClass.pas',
  UCorpus in 'DEVICE\UCorpus.pas',
  UProjectInspector in 'Forms\UProjectInspector.pas' {ProjectInspector},
  UScheme in 'Device\UScheme.pas',
  UNet in 'DEVICE\UNet.pas',
  UBus in 'DEVICE\UBus.pas',
  UCMConsts in 'GLOBAL\UCMConsts.pas',
  UBlock in 'GLOBAL\UBlock.pas',
  UDeviceEditor in 'Forms\UDeviceEditor.pas' {DeviceEditorForm},
  UDevice in 'DEVICE\UDevice.pas',
  UKBConsts in 'GLOBAL\UKBConsts.pas',
  UWellcomeIEESD2000 in 'Forms\UWellcomeIEESD2000.pas' {WellcomeIEESDForm},
  UMasterCorpus in 'Forms\UMasterCorpus.pas' {MasterCorpusForm},
  UMasterContact in 'Forms\UMasterContact.pas' {MasterContactForm},
  URenameProject in 'Forms\URenameProject.pas' {RenameProjectForm},
  ULog2Pas in 'DEVICE\ULog2Pas.pas',
  UsecConsts in 'GLOBAL\UsecConsts.pas',
  UDelayEdit in 'Forms\UDelayEdit.pas' {DelayEditForm},
  UCopyDevice in 'Forms\UCopyDevice.pas' {FormCopyDevice},
  UMemorySet in 'Forms\UMemorySet.pas' {FormMemorySetEdit},
  UEnumeratesTypesEditor in 'Forms\UEnumeratesTypesEditor.pas' {EnumeratesTypesForm},
  SystemPlus in 'Modeling\SystemPlus.pas',
  SessionTreeForm in 'Modeling\SessionTreeForm.pas' {SessionTree},
  SchemeModel in 'Modeling\SchemeModel.pas',
  CorpusModel in 'Modeling\CorpusModel.pas',
  UWindowsForm in 'Forms\UWindowsForm.pas' {FormWindows},
  Shadow in 'Modeling\Shadow.pas',
  USchemeParameters in 'Forms\USchemeParameters.pas' {SchemeParametersForm},
  UDebug in 'Forms\UDebug.pas' {DebugForm},
  ModelingSession in 'Modeling\ModelingSession.pas',
  UProjectParameters in 'Forms\UProjectParameters.pas' {ProjectParameters},
  Testes in 'Modeling\Testes.pas',
  LineModel in 'Modeling\LineModel.pas',
  UAnnotateForm in 'Forms\UAnnotateForm.pas' {AnnotateForm},
  USections in 'GLOBAL\USections.pas',
  TestFile in 'Modeling\TestFile.pas',
  UMessageView in 'Forms\UMessageView.pas',
  TestTypes in 'Modeling\TestTypes.pas',
  ContactModel in 'Modeling\ContactModel.pas',
  UCPU in 'DEVICE\UCPU.pas',
  UCPUForm in 'Forms\UCPUForm.pas' {FormCPU},
  UCPUEditForm in 'Forms\UCPUEditForm.pas' {FormCPUEdit},
  GiveService in 'Modeling\GiveService.pas',
  UInputFile in 'Forms\UInputFile.pas' {FormInputFile},
  UMath in 'GLOBAL\UMath.pas',
  DataSources in 'Modeling\DataSources.pas',
  UCLConsts in 'GLOBAL\UCLConsts.pas',
  UContactParameters in 'Forms\UContactParameters.pas' {FormContactParameters},
  UEnumerateType in 'Global\UEnumerateType.pas',
  CompileProcessForm in 'Modeling\CompileProcessForm.pas' {CompileProcess},
  Help in 'Modeling\Help.pas',
  UMessageWindow in 'Forms\UMessageWindow.pas' {MessageWindow},
  USchemePrint in 'Forms\USchemePrint.pas' {SchemePrintForm},
  ULineParameters in 'Forms\ULineParameters.pas' {LineParametersForm},
  UEHItems in 'DEVICE\UEHItems.pas',
  UEditHistory in 'Global\UEditHistory.pas',
  UVHDLBuilder in 'Forms\UVHDLBuilder.pas' {VHDLBuilderForm},
  UTestes in 'DEVICE\UTestes.pas',
  UAnalysator in 'GLOBAL\UAnalysator.pas',
  UAbout in 'Forms\UAbout.pas' {AboutForm},
  UTextParameters in 'Forms\UTextParameters.pas' {TextParametersForm},
  UInputTime in 'Forms\UInputTime.pas' {FormInputTime},
  UCalculator in 'GLOBAL\UCalculator.pas',
  UDeviceParameters in 'Forms\UDeviceParameters.pas' {FormDeviceParameters},
  UDeviceParameter in 'Forms\UDeviceParameter.pas' {FormDeviceParameter},
  UInputInteger in 'Forms\UInputInteger.pas' {FormInputInteger},
  UInputEnumerate in 'Forms\UInputEnumerate.pas' {FormInputEnumerate},
  WinterSupport in 'GLOBAL\WinterSupport.pas',
  wiTypes in 'Global\wiTypes.pas',
  ULanguage in 'GLOBAL\ULanguage.pas',
  UModelingStop in 'GLOBAL\UModelingStop.pas',
  Modeling in 'Modeling\Modeling.pas',
  UDesktop in 'GLOBAL\UDesktop.pas',
  UVHDLProject in 'DEVICE\UVHDLProject.pas',
  PreModeling in 'Modeling\PreModeling.pas',
  UDialog in 'Forms\UDialog.pas' {DialogForm},
  UModelingInfo in 'Forms\UModelingInfo.pas' {FormModelingInfo},
  UExtParameterTypes in 'GLOBAL\UExtParameterTypes.pas',
  UNews in 'Forms\UNews.pas' {FormNews},
  UMemoEditor in 'Forms\UMemoEditor.pas' {MemoEditorForm},
  USelectDeviceParameter in 'Forms\USelectDeviceParameter.pas' {FormSelectDeviceParameter},
  EnvOptionsForm in 'Forms\EnvOptionsForm.pas' {EnvOptions},
  UColorEditor in 'Forms\UColorEditor.pas' {ColorEditorForm},
  UEnterPassword in 'Forms\UEnterPassword.pas' {EnterPasswordForm},
  UOutputParameters in 'Forms\UOutputParameters.pas' {OutputParametersForm},
  UPassword in 'Forms\UPassword.pas' {PasswordForm},
  USelectLine in 'Forms\USelectLine.pas' {SelectLineForm},
  UValueEditor in 'Forms\UValueEditor.pas' {ValueEditorForm},
  UProjectInfo in 'Forms\UProjectInfo.pas' {ProjectInfoForm},
  UCopyForm in 'Forms\UCopyForm.pas' {FormCopy},
  ParserInterface in 'Global\ParserInterface.pas',
  UExtDesigner in 'DEVICE\UExtDesigner.pas',
  BaseFilters in 'Modeling\BaseFilters.pas',
  UVHDLTest in 'Device\UVHDLTest.pas',
  UValueViewer in 'Forms\UValueViewer.pas' {FormValueViewer},
  UValueViewPage in 'GLOBAL\UValueViewPage.pas',
  Keys in 'Modeling\Keys.pas',
  UGroupItems in 'GLOBAL\UGroupItems.pas',
  WindowsPlus in 'Global\WindowsPlus.pas',
  UCLBase in 'GLOBAL\UCLBase.pas',
  Resources in 'Modeling\Resources.pas',
  teTypes in 'Forms\LexicEditor\teTypes.pas',
  teTextEditor in 'Forms\LexicEditor\teTextEditor.pas',
  UTextEditor in 'Forms\TextEditor\UTextEditor.pas' {TextEditorForm},
  UColorDialog in 'Forms\TextEditor\UColorDialog.pas' {ColorDialogForm},
  ULayers in 'GLOBAL\ULayers.pas',
  UDrawDevice in 'DEVICE\UDrawDevice.pas',
  UPalette in 'GLOBAL\UPalette.pas',
  UResourceFile in 'Global\UResourceFile.pas',
  HistoryGrid in 'GLOBAL\HistoryGrid.pas',
  DumpBrowser in 'Global\DumpBrowser.pas',
  UTestGetOptions in 'Forms\UTestGetOptions.pas' {FormTestOptions},
  MemoryExt in 'Modeling\MemoryExt.pas',
  UVHDLCompilerBase in 'DEVICE\UVHDLCompilerBase.pas',
  UVHDLCompiler in 'DEVICE\UVHDLCompiler.pas',
  UVHDLViewer in 'DEVICE\UVHDLViewer.pas' {VHDLViewerForm},
  UVHDLExpression in 'DEVICE\UVHDLExpression.pas',
  UVHDLConsts in 'Global\UVHDLConsts.pas',
  UCorpusParameters in 'Forms\UCorpusParameters.pas' {CorpusParametersForm},
  UVHDLBase in 'modeling\UVHDLBase.pas',
  UProgressForm in 'Forms\UProgressForm.pas' {ProgressForm},
  UMemConverter in 'GLOBAL\UMemConverter.pas',
  UModelingOptionsForm in 'Forms\UModelingOptionsForm.pas' {ModelingOptions},
  FormPerformanceView in 'Modeling\FormPerformanceView.pas' {FormModelPerformanceInfo},
  DemoConstants in 'Modeling\democonstants.pas',
  UHelp in 'Forms\UHelp.pas' {HelpViewer},
  ExtSoft in 'modeling\ExtSoft.pas',
  TimeNavigatorForm in 'Forms\TimeNavigatorForm.pas' {TimeCommander},
  FormFilters in 'Forms\FormFilters.pas' {EditFiltersForm},
  FormFltContact in 'Forms\FormFLTContact.pas' {FormContactFilter},
  UFormCascade in 'GLOBAL\UFormCascade.pas',
  IntTypesExt in 'GLOBAL\IntTypesExt.pas',
  UGiveServiceExt in 'GLOBAL\UGiveServiceExt.pas',
  UTeach in 'Forms\UTeach.pas' {FormTeach},
  UTechHistory in 'GLOBAL\UTechHistory.pas',
  UInputRange in 'Forms\UInputRange.pas' {FormInputTimeRange},
  UWellcomeHLCCAD in 'Forms\UWellcomeHLCCAD.pas' {WellcomeHLCCADForm},
  UFirst in 'Forms\UFirst.pas' {FormFirst},
  ClassRegister in 'modeling\ClassRegister.pas',
  UDlgForm in 'Forms\UDlgForm.pas' {Form1},
  UTestBuilder in 'Forms\UTestBuilder.pas' {FormTestBuilder},
  VHDL in 'modeling\VHDL.pas',
  UPrintImage in 'Forms\UPrintImage.pas' {Form2},
  MemoryWizard in 'modeling\MemoryWizard.pas',
  UValueView in 'Global\UValueView.pas',
  UDrag in 'Device\UDrag.pas',
  uVHDLModel in 'Device\uVHDLModel.pas',
  uVHDLLinker in 'Device\uVHDLLinker.pas',
  UCPUDesigner in 'Forms\UCPUDesigner.pas' {FormCPUDesigner},
  UPacker in 'Global\UPacker.pas',
  uStrs in 'Global\uStrs.pas',
  uTree in 'Global\uTree.pas',
  uTreeAdd in 'Global\uTreeAdd.pas',
  WinterSupport2 in 'Global\WinterSupport2.pas',
  uInterfaces in 'Global\uInterfaces.pas',
  Constants in 'Modeling\Constants.pas',
  uTreeView in 'Users\uTreeView.pas',
  uWInterEditor in 'Global\uWInterEditor.pas',
  uProjectRef in 'Global\uProjectRef.pas',
  UProject2 in 'Device\UProject2.pas',
  uPackerAdd in 'Global\uPackerAdd.pas',
  UFPSLICEditor in 'Forms\UFPSLICEditor.pas' {FormFPSLICEditor},
  uFastChip in 'Global\uFastChip.pas',
  uScriptEditor in 'Forms\uScriptEditor.pas' {FormScriptEditor},
  uViewItem in 'Global\uViewItem.pas',
  uViewItems_TLB in 'Global\uViewItems_TLB.pas',
  Hlccad_TLB in 'Hlccad_TLB.pas',
  uViewPlug in 'Forms\uViewPlug.pas' {FormViewPlug},
  uVCLExt in 'Global\uVCLExt.pas',
  uTest1 in 'Forms\uTest1.pas' {Form3},
  uTextEdit in 'Forms\uTextEdit.pas' {FormEditText},
  uHTMLAnalyzer in 'Global\uHTMLAnalyzer.pas',
  uWizardEnvironment in 'Forms\uWizardEnvironment.pas' {FormWizardEnvironment},
  uComExt in 'Global\uComExt.pas',
  Phrase in 'Global\phrase.pas',
  IntTypes in 'Projects\Units\IntTypes.pas',
  uSectionEditor in 'Forms\uSectionEditor.pas' {FormSectionEditor},
  uDesktopManager in 'Forms\uDesktopManager.pas' {FormDesktopManager};


{$R *.RES}
{$R HLCCAD_resources.res}

procedure ThisProgramCompiledInGSU;begin end;exports ThisProgramCompiledInGSU;

Procedure PrepareFolders(prd: string);
var
	i: integer;
	name: string;
	dest: string;
begin
	i := 0;
	while (true) do
	  begin
		Name := IntToStr(i) + '.prd';
		if (not FileExists(Name)) then break;
		CreateDir(IntToStr(i));
		dest := IntToStr(i) + '\' + prd;
		CopyFile(name, dest);
		inc(i);
	  end;
end;

{$IFNDEF NoCommandLine}
Procedure ExecuteLineCommands;
Var
  I : integer;
  S,SS : string;
Begin
  Application.ProcessMessages;
  For I:=1 to ParamCount do
	Begin
	  S:=ParamStr(I);
	  if CompareText('-nosplash',S)=0 then Continue
		else
	  if (CompareText(S,'-TESTER')=0) or (CompareText(S,'-TTESTER')=0) then
		Begin
		  ClearProjects();
		  LoadProject(ProgramPath + 'Projects\Standard\standard.prj');
		  LoadProject(ProgramPath + 'Projects\SignedArifm\SignedArifm.prd');
		  try CopyFile(ProgramPath+'BIN\$Result$.log',ProgramPath+'LOGS\'+FormatDateTime('yyyy_mm_dd__hh_mm_ss',Now)+'.log');
		  except end;
		  if CompareText(S,'-TTESTER')=0 then
			begin
			  PrepareFolders(ParamStr(I + 1)); // нужно из-за того, что Дельта не копирует папки
			  CLManager.RunFromParam(I,ProgramPath+'BIN\TTester.hcl',ProgramPath+'BIN\Tester.env')
			end
		  else if FileExists('_secret.tst')
			then CLManager.RunFromParam(I,ProgramPath+'BIN\STester.hcl',ProgramPath+'BIN\Tester.env')
			else CLManager.RunFromParam(I,ProgramPath+'BIN\Tester.hcl',ProgramPath+'BIN\Tester.env');
		  try CopyFile('$Result$.log',ProgramPath+'BIN\$Result$.log');
		  except end;
		  MainForm.NeedTerminate:=True;
		  Exit;
		End
		else
	  if CompareText(S, '-makempa')=0 then
		Begin
		  Application.MessageBox('-makempa isn''t supported yet', 'Error', 0);
//          MakeMpa(ParamStr(I + 1), ParamStr(I + 2), ParamStr(I + 3));
		  MainForm.NeedTerminate:=True;
		  Exit;
		End
		else
	  if CompareText(S, '-picture')=0 then
		begin
		  try
		  Options.CLMode := true;
		  LoadProject(ProgramPath + 'Projects\Standard\standard.prj');
		  LoadProject(ProgramPath + 'Projects\SignedArifm\SignedArifm.prd');
		  if (ParamCount < I + 3) then Application.MessageBox('Для создания рисунка схемы недостаточно параметров (Проект, Устройство, Файл)', 'Error', 0)
		  else MakePicture(ParamStr(I + 1), ParamStr(I + 2), ParamStr(I + 3));
		  MainForm.NeedTerminate:=True;
		  Exit;
		  except
			ExitCode := 1;
			MainForm.NeedTerminate:=True;
			Exit;
		  end;
		end;


	  SS:=ExtractFileExt(S);
	  if (CompareText(SS,'.ENV')=0) or (CompareText(SS,EnvironmentExt)=0) then MainForm.LoadGlobalDesktop(S)
		else
	  if (CompareText(SS,ClipExt)=0) or (CompareText(SS,'.HCL')=0) then
		Begin
		  CLManager.RunFromParam(I,S,'');
		  MainForm.NeedTerminate:=True;
		  Exit;
		End
		else
	  if (AnsiCompareText(SS,'.PRJ')=0) or (AnsiCompareText(SS,ProjectExt)=0) then LoadProject(S)
		else TextManager.OpenFromFile(S);
	End;
End;
{$ENDIF}

{Создаем временную папку и blank.htm в ней, если необходимо}
Procedure InitEnv;

begin
  if not DirectoryExists(GetTempDir) then MkDir(GetTempDir);
  TMPPath    :=GetTempDir+'$'+CProduct+'\';
  BlankHTML:=TMPPath+'blank.htm';
  if FileExists(BlankHTML) then exit;
  if not DirectoryExists(TMPPath) then
	try MkDir(TMPPath); except MessageBox(0, 'Для нормальной работы приложению требуется временная директория', PChar(GetTempDir), 0); end;
  try
	With TStringList.Create do
	  try
		Add('<html>');
		Add('<head>');
		Add('</head>');
		Add('<body>');
		Add('</body>');
		Add('</html>');
		SaveToFile(BlankHTML);
	  finally
		Free;
	  end;
  except end;
end;

Procedure DoneEnv;
var SR : TSearchRec;
begin
  if FindFirst(TMPPATH+'*.*',faAnyFile,SR)=0 then
	While FindNext(SR)=0 do
	  try EraseFile(TMPPATH+SR.Name);
	  except end;
  {$IFNDEF Slava}
  try
//    IOResult;
//    RmDir(TMPPath);
  except end;
  {$ENDIF}
end;

Procedure Main;
var
  WellcomeForm : TForm;
  s : string;
begin

  Randomize;
  Application.Initialize;

  {$IFNDEF Slava}
  if (CompareText('-nosplash',ParamStr(1))<>0) and (CompareText('-tester', ParamStr(1))<>0) and (CompareText('-picture',ParamStr(1))<>0) then
	begin
	  {$IFDEF IEESD2000}
	  WellcomeForm:=TWellcomeIEESDForm.Create(Application);
	  {$ELSE}
	  WellcomeForm:=TWellcomeHLCCADForm.Create(Application);
	  {$ENDIF}
	end else WellcomeForm:=nil;
  {$ELSE}
  WellcomeForm := nil;
  {$ENDIF}
  ProgramPath:=ExtractFilePath(ExpandFileName(ParamStr(0)));
  WorkPath   :=GetCurrentDir;
  if WorkPath<>'' then
	if WorkPath[Length(WorkPath)]<>'\' then WorkPath:=WorkPath+'\';


  InitEnv;

  if CompareText(Copy(ProgramPath,Length(ProgramPath)-4,255),'\BIN\')=0 then
	begin
	  if CompareText(ProgramPath,GetCurrentDir+'\')=0 then
		try ChDir('..'); except end;
	  ProgramPath:=Copy(ProgramPath,1,Length(ProgramPath)-4);
	end;

  TempDir := TMPPath;
  Application.CreateForm(TMainForm, MainForm);
  CreateAllForm;
{
	  s := ParamStr(1);
	  if CompareText(S, '-picture')=0 then
		begin
		  try
		  Options.CLMode := true;
		  LoadProject(ProgramPath + 'Projects\Standard\standard.prj');
		  LoadProject(ProgramPath + 'Projects\SignedArifm\SignedArifm.prd');
		  if (ParamCount < 4) then Application.MessageBox('Для создания рисунка схемы недостаточно параметров (Проект, Устройство, Файл)', 'Error', 0)
		  else MakePicture(ParamStr(2), ParamStr(3), ParamStr(4));
		  MainForm.NeedTerminate:=True;
		  Application.Run;
		  Exit;
		  except ExitCode := 1; end;
		end;
}
  MainForm.ReloadPhrase;

  {$IFNDEF Andrew}
  {$IFNDEF Slava}
  if WellcomeForm<>nil then WellcomeForm.Release;
  {$ENDIF}
  {$ENDIF}
  {$IFNDEF NoCommandLine}

//    MainForm.NeedTerminate := true;
//	Application.Run;
//	exit;

  ExecuteLineCommands;
  {$ENDIF}

  // завершаем выполнение
  if MainForm.NeedTerminate then
  begin
	Application.Run;
	exit;
  end;

  if not Options.CLMode then
	begin
	  if not ShowWelcome and (GetRegBoolean('ShowEnvironmentWizard', False, True)) then
		s := ChooseEnvironment
	  else
		s := '';
	  if s <> '' then
		try
		  MainForm.LoadGlobalDesktop(s);
		except end
	  else
		try MainForm.LoadGlobalDesktop(MainForm.DskName);
		except end;
	end;
    FAddCorpusQuest := false;

	// если вдруг мы загрузили окружение без стандартных
	LoadProject(ProgramPath + 'Projects\Standard\standard.prj');
	LoadProject(ProgramPath + 'Projects\SignedArifm\SignedArifm.prd');

  try
	Application.Run;
  finally
	DoneEnv;
  end;
end;

begin
  try
	Main;
  except
  end;
end.
