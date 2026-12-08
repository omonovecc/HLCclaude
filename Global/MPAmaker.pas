unit MPAmaker;

interface

Uses Windows, Forms, Dialogs,
    UProject, UDevice, UCorpus, UScheme, UDeviceParameter,
	UExtDesigner, UProjectInspector, USystem, UConsts, UMain,
	classes,
	SysUtils, UDeviceEditor, UMessageWindow;

//Procedure MakeMpa(ProjectName, DeviceName, SourceName: string);
Procedure BuildMpa(Corpus : TCorpus; Scheme: TScheme; SourceName: string);


implementation

Function CreateProject(name: string): TProject;
Begin
    UProject.CreateProject(name);
	LoadProject(name);
    Result := GetProject(name);
End;

Function CreateDevice(prj: TProject; name: string; ProjectName: string): string;
Begin
	Result := prj.NewDevice('', name);
{
    device := TDevice.Create;
    device.IsMain := true;
	device.MCorpus:=ProjectInspector.LoadCorpus(prj, SetExt(ProjectName,CorpusExt));
    device.MCorpus.Name := name;
    device.Scheme := ProjectInspector.LoadScheme(prj, device.MCorpus.Name,
        SetExt(ProjectName,SchemeExt));
    device.ActivePage := 0;
    device.MCorpus.Project := prj;
}
End;

Procedure PutMPA(scheme: TScheme; prj_name: string; var mpa: TCorpus; FileName: string);
Var
    rect: TRect;
Begin
    rect.left := 0;
    rect.Top := 0;
    rect.right := 60;
    rect.bottom := 60;
    mpa:= TCorpus.Create('MPA', FileName, prj_name, rect, scheme);
    mpa.Parameters[dpBlackBoxName] := 'MPA';
	scheme.AddCorpusTo(100, 100, mpa, true);

//    DeviceEditor.CallCorpusExtEditor(corpus,'Creator');
	CallDeviceEditor(mpa, scheme, 'Creator');
	mpa.ModelTypeInt:=dmScheme;
	mpa.SetModelType(dmScheme);

	scheme.Save();
	mpa.Save();
End;

Procedure SetMPAParameters(mpa: TCorpus; src: string);
Var
	cp: ICorpusParameter;
	i: integer;
	debug: string;
Begin
	// устанавливаем имя исходника
	mpa.FindParameter('File,src', cp);
	cp.SetValue(PChar(src), Length(src) + 1);


	// удаление ненужных для схемы параметров
	exit; // не работает :-(
	i := 0;
	while i < mpa.GetParameterCount() - 1 do
		begin
			mpa.GetParameter(i, cp);
			debug := cp.GetCaption();
			if (cp.GetCaption() = 'Project') or (cp.GetCaption() = 'Project ID') or (cp.GetCaption() = 'CPU Type') then
				begin
					mpa.DelParameter(i);
//                    cp.Release();
					cp := nil;
					mpa.Save();
					i := -1;
				end;
			inc(i);
		end
End;

Procedure Compile(mpa: TCorpus);
Begin
	mpa.FParameters.ParamsByName['Compiler'].EditValue(mpa, nil, nil);
End;

Procedure SetCreationFlag(c: TCorpus);
var
	i: integer;
	s: TScheme;
	proc: string;
begin
	proc := c.GetDllProc;
	if (proc <> '') then exit;
	c.CreationFlag := cfGen;
	s := TScheme.CreateFromProject(c.Project,c.Name,SetExt(c.FileName,SchemeExt));
	if not Assigned(s) then exit;
	c.Modified := true;
	c.Save;
	for i := 0 to s.GetCorpusCount - 1 do
	begin
		SetCreationFlag(s.Corpus[i]);
	end;
	s.Free;
end;

Procedure MakeScheme(mpa: TCorpus);
Begin
	mpa.FParameters.ParamsByName['Make Scheme'].EditValue(mpa, nil, nil);
End;

Procedure CopyContacts(main, mpa: TCorpus);
Begin

	main.Assign(mpa);

//	main.FindContact('CLK', c);
//	main.DelContact(c.GetIndex());

	main.Save();

	DeviceEditor.ButtonContact2IOClick(nil);
End;

Procedure PutGen(scheme: TScheme; var gen: ICorpus);
Var
	i: integer;
	cp: ICorpusParameter;
	delay_value: int64;
	delay_index: integer;
Begin
	delay_index := 1; // GenType - 'Delay'
	delay_value := 4;

	scheme.AddCorpus('Standard.prj', 'Constants\GEN', gen);
	for i := 0 to gen.GetParameterCount - 1 do
		begin
			gen.GetParameter(i, cp);
			if cp.GetCaption = 'GenType' then cp.SetValue(@delay_index, Sizeof(delay_index))
			else if cp.GetCaption = 'Delay for high' then cp.SetValue(@delay_value, SizeOf(delay_value))
			else if cp.GetCaption = 'Delay for low' then cp.SetValue(@delay_value, SizeOf(delay_value));
		end
End;

Procedure LinkContacts(scheme: TScheme; mpa: TCorpus; gen: ICorpus);
Var
	i: integer;
	c: IContact;
Begin

	c := nil;

	for i := 0 to mpa.CountContact - 1 do
		begin
			mpa.Contact[i].SetLinkName(PChar(IntToStr(i)));
			if mpa.Contact[i].GetCaption = 'CLK' then
				begin
					gen.GetContact(0, c);
					c.SetLinkName(PChar(IntToStr(i)));
				end
			else
				begin
					scheme.Contact[i].SetLinkName(PChar(IntToStr(i)));
				end
//			scheme.GetContact(i, c);
//			c.SetLinkName(PChar(IntToStr(i)));
		end;

	scheme.Save();
End;
{
Procedure MakeMpa(ProjectName, DeviceName, SourceName: string);
Var
	cur_dir: string;
	Prj: TProject;
	FileName: string;
	corpus: TCorpus;
	scheme: TScheme;
	mpa: TCorpus;
	gen: ICorpus;

	d: TDevice;
Begin

//    Application.MessageBox('MakeMpa started', 'MakeMpa', 0);

	cur_dir := GetCurrentDir;

	Prj := CreateProject(ProjectName);

	SetCurrentDir(ProgramPath);
	LoadProject('Projects\Standard\standard.prj');
	SetCurrentDir(cur_dir);

//    DeviceStr := CreateDevice(Prj, DeviceName, ProjectName);

	FileName := Prj.NewDevice('', DeviceName);

	corpus := ProjectInspector.LoadCorpus(Prj, FileName);
	corpus.Name := 'new_name';
	corpus.Save();
	corpus := ProjectInspector.LoadCorpus(Prj, FileName);


	Prj.Save();
	Exit;

//    Prj.Save(); Exit;
	d := TDevice.Create();
	d.IsMain := true;
	d.MCorpus:=ProjectInspector.LoadCorpus(Prj, FileName);
	d.MCorpus.Name:='new_name';
	D.Scheme := ProjectInspector.LoadScheme(Prj, d.MCorpus.Name, FileName);

    d.MCorpus.Save();

	Prj.Save;
    Exit;

    corpus := ProjectInspector.LoadCorpus(Prj, FileName);
    scheme := ProjectInspector.LoadScheme(Prj, '', FileName);

	ProjectInspector.ChangeDeviceName(FileName, 'qwerty', Prj);
	Prj.NewDevice('', 'NewDevice');

    FileName := corpus.GetName;
	corpus.SetName('aaa');
	FileName := corpus.GetName;

	ProjectInspector.InsertDevice('', 'aaa', FileName, '', Prj, Prj, 0);

	corpus.save;
	scheme.save;

//    Prj.Save; Exit;

	PutGen(scheme, gen);
	Prj.Save(); exit;

	PutMPA(scheme, ProjectName, mpa, FileName);

	SetMpaParameters(mpa, SourceName);

	Prj.Save(); exit;

//    Compile(); not needed

	MakeScheme(mpa);

	Prj.Save(); exit;

	CopyContacts(corpus, mpa); // с МПА на главное устройство
//    CopyContacts(Device.Corpus, mpa);

	PutGen(scheme, gen);

	LinkContacts(Scheme, mpa, gen);

	Prj.Save();

	Application.MessageBox('MakeMpa finished', 'MakeMpa', 0);

End;
}
Procedure BuildMpa(Corpus: TCorpus; Scheme: TScheme; SourceName: string);
Var
	gen: ICorpus;
	mpa: TCorpus;
	prj: TProject;
	src_text: TStringList;
	src_string: string;
	cp: ICorpusParameter;
	sr: TSearchRec;
	open: TOpenDialog;
	opt : TOpenOptions;
Begin

    MessageWindow.Clear();
//	MessageBox(0, 'Генерация схем отключена до конца семестра', 'HLCCAD', 0);
//	exit;

	LoadProject(ProgramPath + 'Projects\Standard\standard.prj');

	prj := GetProject(Corpus.ProjectName);

	Scheme.ClearAll();

	// ищем исходный файл
	// если таких несколько, то выводим запрос

	SetCurrentDir(ExtractFilePath(Corpus.ProjectName));
	if (FindFirst('*.mpc', faAnyFile, sr) <> 0) then
		begin
			FindClose(sr);
			//MessageWindow.AddStrMessage(erError, 'Не найден исходный файл *.mpc', 1);
			MessageBox(0, 'Не найден исходный файл *.mpc', 'HLCCAD', 0);
			exit;
		end;
	SourceName := sr.Name;
	if (FindNext(sr) = 0) then
		begin
			open := MainForm.OpenDialog;
            open.FileName := '';
            open.InitialDir := ExtractFilePath(Corpus.ProjectName);
        	open.Title := 'Выберите исходник для МПА';
            open.DefaultExt := 'mpc';
            open.Filter := 'microprogram source files (*.mpc)|*.mpc';
            opt := open.Options;
			Exclude(opt, ofAllowMultiSelect);
			open.Options := opt;
			if (open.Execute) then
				SourceName := ExtractFileName(open.FileName)
			else exit;
		end;
	FindClose(sr);

	if (not FileExists(SourceName)) then
		begin
			MessageBox(0, PChar('Не найден исходный файл ' + SourceName), 'HLCCAD', 0);
			exit;
		end;

	PutMPA(Scheme, Corpus.ProjectName, mpa, prj.NewFileName);
	SetMpaParameters(mpa, SourceName);

	Compile(mpa);
	if MessageWindow.Errors > 0 then begin Scheme.ClearAll(); exit; end;

	MakeScheme(mpa);
	Scheme.Save();
	SetCreationFlag(Corpus);

	CopyContacts(corpus, mpa); // с МПА на главное устройство

	PutGen(scheme, gen);

	LinkContacts(Scheme, mpa, gen);

	src_text := TStringList.Create();
	src_text.LoadFromFile(ExtractFilePath(Corpus.ProjectName) + SourceName);
	//mpa.SetComments(src_text.GetText());
	mpa.FindParameter('Source', cp);
	src_string := src_text.Text;
	cp.SetValue(PChar(src_string), Length(src_string) + 1);
	Scheme.Modified := true;
	Scheme.SaveTo();

	//mpa.Save();
	//Scheme.Project.Save();
	prj.CreationFlags := 1;
	prj.Save();
End;

end.