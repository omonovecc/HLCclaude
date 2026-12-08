unit UCLBase;

interface

Uses
  Controls, Windows,
  Dialogs, Forms, Classes, SysUtils, ExtSoft, ModelingSession, UCorpus, UDeviceParameter, UResourceFile, UExtDesigner,
  UProject, UAnalysator, ParserInterface, UProgressForm, IntTypes, USystem,
  UScheme, EnvOptionsForm, uCPU, uStrs;

Type
  TCLManager = class(TTextSystem)
  private
	FirstError     : string;
    CLFile         : string;
    Progress       : TProgressForm;
    SCD            : string;           // Old current dir
    SubExecute     : boolean;
    Aborted        : boolean;          // Execute aborted
    CloseOnFinish  : boolean;          // Close after finish

    FText          : TStringList;      // Анализируемый файл
    FLine          : integer;          // Текущая строка
    FLabel         : TStringList;      // Найденные метки
	FParamIndex    : integer;
	FValues        : TStringList;      // Переменные
	FDefaultDesktop: string;

    FExit          : boolean;
    FLog           : TStrings;         // Log файл
	FEcho          : boolean;          // Признак вывода исполнения
	FProject       : TProject;         // Текущий проект
    FPath          : TStringList;      // Текущий путь
    FLogFile       : string;           // Имя LOG файла
    FFlushLog : TextFile;

    FOldOptions : ROptions;
	FOnExceptionEventOld : TExceptionEvent; // Старый обработчик

    FCorpus              : TCorpus;
    FScheme              : TScheme;

    FLinkedProjects      : TStringList;  // Список подключенных во время сеанса проектов
    FParams              : TStrings;

    FFunctionsOpers      : TNList;
    FFunctionsNames      : TStrings;

    Procedure WriteToLog(const S: string);
    Procedure   MessageToLog;
    Procedure   Echo(const S : string);
    Procedure   EchoReal(const S : string);
    Procedure   EchoFmt(const S : string);
    Function    Execute(Sender : TObject) : boolean;

    Procedure   OnExceptionEvent(Sender: TObject; E: Exception);
    Procedure   Waits(Sender : TObject);
  public
    Procedure   AddCommand(Command : integer);                                         override;
    Procedure   AddString(StrWord : PChar);                                            override;
    Procedure   Error(Code, Line, Column : Integer; FileName, Param : PChar; ErrID : Integer); override;
  public
	// Выбранные текущие элементы
    CScheme : TScheme;
    CCorpus : TCorpus;

    property Values : TStringList read FValues;

    Constructor Create;
    Destructor  Destroy; override;

    Procedure   Run(FileName : string; const Params : string = ''; aClear : boolean = true);
    Procedure   RunFrom(Text : string; const Params : string = '');
    Procedure   RunFromParam(Index : integer; FileName,Desktop : string);
  End;

Const
  CLManager : TCLManager = nil;

implementation

Uses
  uDesktop,
  UCLcommands, SystemPlus, ULanguage, Phrase,
  UMain, UConsts, Shadow, UMessageWindow, UVHDLBuilder, UProjectInspector;

Const
  fnNone            = $00;
  fnStrToID         = $01;
  fnFindFirst       = $02;
  fnFindNext        = $03;
  fnFindClose       = $04;
  fnChr             = $05;
  fnGet             = $06;
  fnProjectFileName = $07;
  fnExtractFilePath = $08;
  fnShiftStrs       = $09;
  fnSaveToFile      = $0A;
  fnGetBBoxParam    = $0B;
  fnDeviceParam     = $0C;
  fnChangeFileExt   = $0D;
  fnSetRelativePath = $0E;
  fnFileExists      = $0F;

Constructor TCLManager.Create;
Begin
  Inherited Create(ExtractFilePath(ParamStr(0))+'clp.arr',True);
  FFunctionsOpers:=TNList.Create;
  FFunctionsNames:=TStringList.Create;
  FFunctionsNames.AddObject(''           ,Pointer($0000));
  FFunctionsNames.AddObject('STRTOID'    ,Pointer($0101));
  FFunctionsNames.AddObject('FINDFIRST'  ,Pointer($0202));
  FFunctionsNames.AddObject('FINDNEXT'   ,Pointer($0302));
  FFunctionsNames.AddObject('FINDCLOSE'  ,Pointer($0401));
  FFunctionsNames.AddObject('CHR'        ,Pointer($0501));
  FFunctionsNames.AddObject('GET'        ,Pointer($0601));
  FFunctionsNames.AddObject('PROJECTFILENAME',Pointer($0701));
  FFunctionsNames.AddObject('EXTRACTFILEPATH',Pointer($0801));
  FFunctionsNames.AddObject('SHIFTSTRS'      ,Pointer($0902));
  FFunctionsNames.AddObject('SAVETOFILE'     ,Pointer($0A02));
  FFunctionsNames.AddObject('GETBBOXPARAM'   ,Pointer($0B02));
  FFunctionsNames.AddObject('GETDEVICEPARAM' ,Pointer($0C01));
  FFunctionsNames.AddObject('CHANGEFILEEXT'  ,Pointer($0D02));
  FFunctionsNames.AddObject('SETRELATIVEPATH',Pointer($0E02));
  FFunctionsNames.AddObject('FILEEXISTS'     ,Pointer($0F01));

  FirstError := '';
  FLog :=TStringList.Create;
  FPath:=TStringList.Create;
  FEcho:=True;
  CloseOnFinish:=True;
  FText:=TStringList.Create;
  FLabel:=TStringList.Create;
  FValues:=TStringList.Create;
  FValues.Values['ON']:='ON';
  FValues.Values['OFF']:='OFF';
End;

Destructor  TCLManager.Destroy;
Begin
// !!! падает
//  try CloseFile(FFlushLog); except end;
  FFunctionsNames.Free;
  FFunctionsOpers.Free;
  FLinkedProjects.Free;
  FPath.Free;
  FLog .Free;
  FValues.Free;
  if FScheme=nil then
    begin
      if FCorpus<>CCorpus then FCorpus.Free
    end
  else
    if FScheme<>CScheme then FScheme.Free;
  Inherited;
End;

Procedure   TCLManager.RunFromParam(Index : integer; FileName,Desktop : string);
Begin

  AssignFile(FFlushLog, ProgramPath+'LOGS\'+FormatDateTime('yyyy_mm_dd__hh_mm_ss',Now)+'.log');
  try Rewrite(FFlushLog); except end;

  FDefaultDesktop:=Desktop;
  FParamIndex:=Index;
  Options.CMDMode:=True;
  Run(FileName);
End;

Procedure   TCLManager.Run;
Var
  S : TStringList;
Begin
  if Not Assigned(Self) then Exit;
  if Not FileExists(FileName) then Exit;
//  if CompareText(ExtractFileExt(FileName), '.prd') <> 0 then Exit;

//  FreeAndNil(FLinkedProjects);
  SCD:=GetCurrentDir;
  try
    CLFile:=FileName;
    if FLogFile='' then
      begin
        FLog.Clear;
        FLogFile:=ChangeFileExt(FileName,'.log');
        try EraseFile(FLogFile); except end;
      end;

	SetCurrentDir(ExtractFileDir(FileName));
    S:=TStringList.Create;
    try
      S.LoadFromFile(ExtractFileName(FileName));
      RunFrom(S.Text,Params);
    finally
      S.Free;
    End;
  finally
    CLFile:='';
    SetCurrentDir(SCD);
  End;
  if not FExit then
    try FLog.SaveToFile(FLogFile);
    except end;
  if aClear then FLog.Clear;
End;

Procedure   TCLManager.RunFrom;
Var
  I,J : integer;
  S   : string;
  F   : boolean;
  originUO : boolean;
Begin
  if Not Assigned(Self) then Exit;

  FFunctionsOpers.FreeAll;
  FOnExceptionEventOld:=Application.OnException;

  originUO:=Options.Data.UnitedOptions;
  if not originUO then
    FOldOptions:=Options.Data;
  try
    if Params<>'' then
      begin
        FParams:=TStringList.Create;
        FParams.Text:=Params;
        FParams.Insert(0,ParamStr(0));
        FParamIndex:=0;
      end;
    Application.OnException:=OnExceptionEvent;

    Options.CLMode:=True;
    if FParams=nil then
      With Options do
        Begin
          CLMode:=True;
          TimeLimit:=1;
          UseTest:=True;
          NoneStopModeling:=False;
          CheckReceiver:=False;
          CheckSource:=False;
          CheckCanFired:=False;
          ModelProtectLevel:=2;
          flVHDLShowVHDLText:=False;
          FullOutputTesting:=False;
          SaveTrace := false;
        End;

    if Length(FDefaultDesktop)>0 then MainForm.LoadGlobalDesktop(FDefaultDesktop);

    FText.Text:=Text;
    // Find labels
    For I:=0 to FText.Count-1 do
      Begin
        S:=FText[I];
        if Length(S)<2 then Continue;
		if S[1]<>':' then Continue;
        F:=True; J:=2;
        While J<Length(S) do
          Begin
            Case S[J] of
              'A'..'Z','a'..'z','0'..'9' : ;
              ' ' : Begin Dec(J); Break; End;
              else Begin F:=False; Break; End;
            End;
            Inc(J);
          End;
        if F then
          FLabel.AddObject(UpperCase(Copy(S,2,J-1)),Pointer(I));
      End;

	ShowProgress(ChangeFileExt(ExtractFileName(CLFile),''),Execute,FLog);
  finally
    if not originUO then Options.Data:=FOldOptions;
    Options.Data.UnitedOptions:=originUO;
    Application.OnException:=FOnExceptionEventOld;
    FreeAndNil(FParams)
  End;
End;

Function TCLManager.Execute(Sender : TObject) : boolean;
var
  FPI      : boolean;
begin
  try
    if FParams=nil then Application.MainForm.Hide;
    Progress:=Pointer(Sender);
    Progress.MaxPos:=FText.Count;
  //  Progress.OnTop:=True;
	FPI:=ProjectInspector.Visible;
    if FPI and (FParams=nil) then ProjectInspector.Hide;
    FLine:=0; Aborted:=False;
    While FLine<FText.Count do
      Begin
        try AnalyseFromStr(FText[FLine],'NULLFILE');
        except
          on E : Exception do
            Begin
              EchoReal('!'+E.Message);
              Break;
            End;
        End;
        Inc(FLine);
//        if MessageWindow.Errors > 0 then
//          if Options.Data.StopOnError then break;
        Aborted:=Aborted or not Progress.Continue;
        if Aborted then break;
        Progress.Position:=FLine;
        Progress.Log.Update;
      End;
    if FPI and (FParams=nil) then ShowWindow(ProjectInspector);
  finally
    if FParams=nil then ShowWindow(Application.MainForm);
  End;
  Result := MessageWindow.Errors = 0;
end;

Procedure   TCLManager.MessageToLog;
var
  i: integer;
Begin
  for i:=0 to MessageWindow.MessageList.Items.Count - 1 do
    WriteToLog(MessageWindow.MessageList.Items.Strings[i]);

  FLog.AddStrings(MessageWindow.MessageList.Items);
  if MessageWindow.Errors=0 then Exit;
  if Progress<>nil then Progress.Status:=psError;
  FirstError := MessageWindow.FirstErrorMessage;
  EchoReal('!Errors='+IntToStr(MessageWindow.Errors));
End;

Procedure   TCLManager.Echo(const S : string);
Begin
  if FEcho then EchoReal(S);
End;

Procedure   TCLManager.EchoReal(const S : string);
Begin
	//if Progress<>nil then Progress.Status:=psError;
	if (S[1] = '!') and (FirstError = '') then
		begin
			FirstError := S;
			Delete(FirstError, 1, 1);
		end;
	FLog.Add(S);
	WriteToLog(S);
End;

Procedure TCLManager.WriteToLog(const S: string);
begin
  try
    Writeln(FFlushLog, S);
    Flush(FFlushLog);
  except end;
end;


Procedure   TCLManager.EchoFmt(const S : string);
Begin
  if FEcho then EchoReal(Format(S,[SeeLastStr]));
End;

Procedure   TCLManager.OnExceptionEvent(Sender: TObject; E: Exception);
Begin
//  if CompareText(E.Message,'Достигнут указанный предел моделирования')=0 then Exit;
//  if CompareText(E.Message, Ph(phReachedLimitModeling))=0 then Exit;
  if CompareText(E.Message,Ph(pherAnalysError))=0 then Exit;
  if Progress<>nil then Progress.Status:=psError;
  EchoReal('!'+E.Message);
End;

Procedure   TCLManager.Error(Code, Line, Column : Integer; FileName, Param : PChar; ErrID : Integer);
Begin
  if Progress<>nil then Progress.Status:=psError;
  Case Code of
    erInvalidSymbol : EchoReal('!Invalid symbol "'+Param+'"('+IntToStr(Column)+','+IntToStr(Line)+') in command line "'+FText[FLine]+'"');
	else EchoReal('!Invalid command line format "'+FText[FLine]+'" ('+IntToStr(Column)+','+IntToStr(Line)+')');
  End;
  Terminate;
End;

Procedure  TCLManager.Waits(Sender : TObject);
begin
  Application.ProcessMessages;
  if Progress.ModalResult=integer(mrCancel) then Abort;
end;

Procedure  TCLManager.AddCommand(Command : integer);

Type
  aRunType = (acmCheck,acmRun,acmTrace,acmReset,acmStop);

Type
  TLimitContacts = record
    proc: string; {устройство}
    cont: string; {контакт}
    lim: integer; {ограничение размерности}
  end;
Var

  {ограниченные контакты}
  aLimitContacts: array of TLimitContacts;
  aLimitCnt: integer;

  {запрещенные устройства}
  aForbidDevices: TStringList;

  {разрешенные устройства}
  aPermitDevices: TStringList;

  aName,aFileName,aProjectName  : string;
  Function  aGetDeviceFileName(S : string) : TProjectItem;
  Begin
    Result:=nil;
    if Not Assigned(FProject) then Exit;
	Result:=FProject.FindFirst(S);
  End;
  Procedure aFindDevice(const S : string; aEdit : boolean);
  Var
	PI : TProjectItem;
	dbl: boolean;
  Begin
	if Not aEdit then
	  Begin aFileName:=''; aName:=''; aProjectName:=''; Exit; End;
	// Find device
	try
	  PI:=aGetDeviceFileName(S);
	  if Not Assigned(PI) then raise Exception.Create('');
	except
	  //raise Exception.Create('Device "'+S+'" not found');
	  raise Exception.Create('Устройство "'+S+'" не найдено');
	End;
	dbl := FProject.ChkDbl(S);
	if (dbl) then raise Exception.Create('В проекте обнаружено более одного устройства ' + S);
	// Run
	aFileName:=ChangeFileExt(PI.FileName,SchemeExt);
	aName:=PI.Name;
	aProjectName:=PI.Project.FileName;
  End;
  Procedure aRun(T : aRunType; const S : string);
  Var
    FOk : boolean;
  Begin
    FOk:=True;
    Case T of
      acmCheck :
        if ViewMode=vmEdit then
          Begin
            aFindDevice(S,True);
            MainForm.ModelingCheck(aProjectName,aFileName,aName);
            MessageToLog;
          End else FOk:=False;
      acmRun,acmTrace :
        if ViewMode in [vmEdit,vmViewMode] then
		  Begin
            aFindDevice(S,ViewMode=vmEdit);
            try
			  if T=acmRun then MainForm.ModelingRun  (aProjectName,aFileName,aName)
				else MainForm.ModelingTrace(aProjectName,aFileName,aName);
            finally
              MessageToLog;
            End;
          End else FOk:=False;
      acmStop :
        if ViewMode=vmViewMode then Shadow.StopModeling
          else FOk:=False;
      acmReset :
        Begin
          FOk:=Shadow.ResetModeling;
		  Application.ProcessMessages;
        End;
    End;
    if Not FOk then
      raise Exception.Create('Incorrect command in current regime');
  End;
  Function  aFileToLog(S : string; aLog : boolean) : string;
  Var SS : TStringLIst;
  Begin
    Result:='';
    if Not FileExists(S) then Exit;
    SS:=TStringList.Create;
    try
      SS.LoadFromFile(S);
      if aLog then
        Strs.AddStrings(SS);
      if SS.Count>0 then Result:=SS.Text; //SS[0];
    finally
      SS.Free;
    End;
  End;

  procedure aExecFunction;
  Var
    SS  : TStrings;
    I   : integer;
    S,S1: string;
    PW  : TWProject;
    DP : TDeviceParameter;
    lpFindFileData: TWIN32FindData;
	CPU             : TCPU;
  begin
    SS:=FFunctionsOpers.List[FFunctionsOpers.Count-1];
    I:=Integer(SS.Objects[0]);
    if SS.Count-1<>(I and $0F) then raise Exception.Create('Invalid count parameters');
    Case (I shr 8) and $0F of
      fnNone : ;
      fnStrToID : Strs.Add(StrToID(SS[1]));
      fnFindFirst :
        begin
          I:=FindFirstFile(PChar(SS[1]),lpFindFileData);
          if I<>-1 then S:=lpFindFileData.cFileName
            else S:='';
          FValues.Values[SS[2]]:=S;
          Strs.Add(IntToStr(I+1));
		end;
      fnFindNext :
        begin
          I:=StrToIntDef(SS[1],0)-1;
          if FindNextFile(I,lpFindFileData) then S:=lpFindFileData.cFileName
            else
              begin
                Windows.FindClose(I);
                I:=-1;
                S:='';
              end;
          FValues.Values[SS[2]]:=S;
          Strs.Add(IntToStr(I+1));
        end;
      fnFindClose :
        begin
		  I:=StrToIntDef(SS[1],0)-1;
          if I<>-1 then Windows.FindClose(I);
          Strs.Add('0');
        end;
	  fnChr :
        begin
          I:=StrToIntDef(SS[1],0);
          Strs.Add(Char(I));
        end;
      fnGet :
        begin
		  if CompareText(SS[1],'FirstErrorMessage')=0 then Strs.Add(FirstError)
		  //if CompareText(SS[1],'FirstErrorMessage')=0 then Strs.Add(MessageWindow.FirstErrorMessage)
			else
          if CompareText(SS[1],'TempPath')=0 then Strs.Add(TMPPath)
            else
          if CompareText(SS[1],'WorkPath')=0 then Strs.Add(WorkPath)
            else
          if CompareText(SS[1],'MainPath')=0 then Strs.Add(ProgramPath)
            else
          if CompareText(SS[1],'CurrentDir')=0 then Strs.Add(GetCurrentDir+'\')
            else
          if CompareText(SS[1],'CurrentDesktop')=0 then Strs.Add(MainForm.DskName)
            else
          if CompareText(SS[1],'Log')=0 then Strs.Add(FLogFile)
            else
          if CompareText(SS[1],'DeviceName')=0 then
            begin
              if FCorpus<>nil then Strs.Add(FCorpus.Name)
                else
              if FScheme<>nil then Strs.Add(FScheme.Name)
                else Strs.Add('');
            end
            else
          Strs.Add('');
        end;
      fnProjectFileName :
        begin
          PW:=GetAnyProject(SS[1]);
		  if PW=nil then Strs.Add('') else Strs.Add(PW.FileName);
        end;
      fnExtractFilePath :
        Strs.Add(ExtractFilePath(SS[1]));
      fnShiftStrs :
        begin
          S:=SS[1];
          S1:=RepChar(' ',StrToIntDef(SS[2],0));
          SS.Text:=S;
          if S1<>'' then
            for I:=0 to SS.Count-1 do
              SS[I]:=S1+SS[I];
          Strs.Add(SS.Text);
          SS.Clear;
        end;
      fnSaveToFile :
        begin
          S:=SS[1];
          SS.Text:=SS[2];
          MakeDirs(ExtractFilePath(S));
          SS.SaveToFile(S);
          SS.Clear;
        end;
      fnGetBBoxParam :
        begin
          CPU:=CPUList.FindCPUByName(SS[1]);
          S:='';
          if CPU<>nil then
            if CompareText(SS[2],'ModelDLL')=0 then S:=SetRelativePath(ProgramPath,CPU.ModelDLLFile);
          Strs.Add(S);
        end;
      fnDeviceParam :
        begin
          S:='';
          if FCorpus<>nil then
			begin
              DP:=FCorpus.FParameters.ParamsByName[SS[1]];
              if DP<>nil then
                S:=DP.ValueAsString;
            end;
          Strs.Add(S);
        end;
      fnChangeFileExt :
        Strs.Add(ChangeFileExt(SS[1],SS[2]));
      fnSetRelativePath :
        Strs.Add(SetRelativePath(SS[1],SS[2]));
      fnFileExists :
		if FileExists(SS[1]) then Strs.Add('1') else Strs.Add('0');
	  else raise Exception.Create('Function not execute');
	end;
	FFunctionsOpers.AtFree(FFunctionsOpers.Count-1);
  end;

  Procedure CheckCorpus(corpus: ICorpus);
  var
	i, j: integer;
	scheme: IScheme;
	c: ICorpus;
	lib: string;
	proc: string;
	good: boolean;
	cont: UExtDesigner.IContact;

        name: pchar;
  begin

 	scheme := nil;
	corpus.GetScheme(scheme);
	lib := corpus.GetDllName;
	proc := corpus.GetDllProc;
        name := corpus.GetName;

	if (proc <> '') then
	  begin

		{проверка среди разрешенных}
		if (aPermitDevices.Count > 0) then
		  begin
			good := false;
			for i := 0 to aPermitDevices.Count - 1 do
			  if (AnsiCompareText(aPermitDevices.Strings[i], proc)=0) then
				begin
				  good := true;
				  break;
				end;
			if (not good) then raise Exception.Create('В этой задаче нельзя использовать устройство ' + proc);
		  end;

		{проверка среди запрещенных}
		for i := 0 to aForbidDevices.Count - 1 do
		  if (AnsiCompareText(aForbidDevices.Strings[i], proc)=0) then
			raise Exception.Create('В этой задаче нельзя использовать устройство ' + proc);

		{проверка среди ограниченных}
		cont := nil;
		for i := 0 to aLimitCnt - 1 do
		  if (AnsiCompareText(aLimitContacts[i].proc, proc)=0) then
			begin
			  for j := 0 to corpus.GetContactCount - 1 do
				begin
				  corpus.GetContact(j, cont);
				  if not Assigned(cont) then continue;
				  if (AnsiCompareText(cont.GetName, aLimitContacts[i].cont)=0) and (cont.GetDimension > aLimitContacts[i].lim) then
					raise Exception.Create('В этой задаче размерность контакта ' + aLimitContacts[i].cont + ' устройства ' + aLimitContacts[i].proc + ' ограничена');
				end;
			end;

	  end;

	{рекурсивно проверяем все корпуса на схеме}
	if scheme = nil then exit;
	for i := 0 to scheme.GetCorpusCount()-1 do
	  begin
		c := nil;
		scheme.GetCorpus(i, c);
		if c = nil then continue;
		CheckCorpus(c);
	  end;
  end;

  Procedure ReadWord(var f: TextFile; var s: string);
  var
	c: char;
  begin
	s := '';
	while (true) do
	begin
	  read(f, c);
	  if (c = ' ') or (c = #9) then
		begin
		  if s = '' then continue;
		  exit;
		end;
	  s := s + c;
	  if (eoln(f)) then exit;
	end;
  end;

  {проверка допустимости использования устройств}
  Procedure CheckAllowedDevices;
  var
	limits_file: string;
	i: integer;
	s: string;
	corpus: TCorpus;
	f: TextFile;
	cont: string;
	size: integer;
	lim_cont: TLimitContacts;
	mpa_only: boolean;
	mpa_forbidden: boolean;

        P: TProjectItem;
  begin
	if FileExists('hlccad_hsettings.tst') then limits_file := 'hlccad_hsettings.tst'
	else if FileExists('hlccad_settings.tst') then limits_file := 'hlccad_settings.tst'
	else if FileExists('limits.txt') then limits_file := 'limits.txt'
	else exit;
	aPermitDevices := TStringList.Create();
	aForbidDevices := TStringList.Create();
	SetLength(aLimitContacts, 255);
	aLimitCnt := 0;
	mpa_only := false;
	mpa_forbidden := false;
	AssignFile(f, limits_file);
	Reset(f);
	s := '';
	while (not eof(f)) do
	  begin

		{строка может быть уже считана из файла}
		if (s = '') then readln(f, s);

		if (s = '[forbid]') then
		  begin
			s := '';
			while (not eof(f)) do
			  begin
				readln(f, s);
				if s = '' then continue;
				if s[1] = '[' then break;
				aForbidDevices.Add(s);
			  end;
		  end
		else if (s = '[permit]') then
		  begin
			s := '';
			while (not eof(f)) do
			  begin
				readln(f, s);
				if s = '' then continue;
				if s[1] = '[' then break;
				aPermitDevices.Add(s);
			  end;
		  end
		else if (s = '[limitation]') then
		  begin
			s := '';
			while (not eof(f)) do
			  begin
				ReadWord(f, s);
				if s = '' then continue;
				if s[1] = '[' then break;
				ReadWord(f, cont);
				readln(f, size);

				lim_cont.proc := s;
				lim_cont.cont := cont;
				lim_cont.lim  := size;
				aLimitContacts[aLimitCnt] := lim_cont;
				inc(aLimitCnt);
			  end;
		  end
		else if (s = '[MPAonly]') then
                begin
                        s := '';
		        mpa_only := true
                end
		  {
		  begin
			//if (FProject.CreationFlags = 0) then
			  //raise Exception.Create('Проект создан в старой версии HLCCAD');
			if (FProject.CreationFlags and 2 = 2) then
			  raise Exception.Create('В этой задаче можно сдавать только сгенерированные МПА-проекты');
		  end}
		else if (s = '[MPAforbidden]') then
                begin
                        s := '';
                        mpa_forbidden := true;
                end
		  {
		  begin
			//if (FProject.CreationFlags = 0) then
			  //raise Exception.Create('Проект создан в старой версии HLCCAD');
			if (FProject.CreationFlags and 1 = 1) then
			  raise Exception.Create('В этой задаче нельзя использовать генератор МПА');
		  end}
		else raise Exception.Create('Неверный формат файла ограничений');
	  end;

	if mpa_only and mpa_forbidden then raise Exception.Create('Неверные ограничения на задачу. Установлены и MPAonly и MPAforbidden');

	{ищем все корпуса в корне проекта}

        // при таком способе находятся уже удаленные корпуса
	{for i:= 0 to FProject.ResFile.Index.Count-1 do
	  begin
		s := TResourceItem(FProject.ResFile.Index[I]).key;
		if ExtractFileExt(TResourceItem(FProject.ResFile.Index[I]).Key)=CorpusExt then
		  begin
			corpus := TCorpus.CreateFromProject(FProject, s, nil);
			if (corpus.CreationFlag = 0) and (mpa_only or mpa_forbidden) then
				raise Exception.Create('Проект создан в старой версии HLCCAD');
			if mpa_only and (corpus.CreationFlag = cfManual) then
				raise Exception.Create('В этой задаче можно сдавать только сгенерированные МПА-проекты');
			if mpa_forbidden and (corpus.CreationFlag = cfGen) then
				raise Exception.Create('В этой задаче нельзя использовать генератор МПА');
			CheckCorpus(corpus);
			corpus.Free;
		  end;
	  end;}

          //if mpa_only and (FProject.CreationFlags <> cfGen) then
                //raise Exception.Create('В этой задаче можно сдавать только сгенерированные МПА-проекты');

          P := FProject.GetItem('ProjectRoot48621327');
          for i := 0 to P.count - 1 do
          begin
                s := P.Connect[i].Name;
                corpus := TCorpus.CreateFromProject(FProject, P.Connect[i].FileName, nil);
		if (corpus.CreationFlag = 0) and (mpa_only or mpa_forbidden) then
			raise Exception.Create('Проект создан в старой версии HLCCAD');
		if mpa_only and (corpus.CreationFlag = cfManual) then
			raise Exception.Create('В этой задаче можно сдавать только сгенерированные МПА-проекты');
		if mpa_forbidden and (corpus.CreationFlag = cfGen) then
			raise Exception.Create('В этой задаче нельзя использовать генератор МПА');
		CheckCorpus(corpus);
		corpus.Free;
          end;

	CloseFile(f);

  end;

Var
  I : integer;
  S,S1,S2 : string;
  aClear  : boolean;
  DP      : TDeviceParameter;
  SS      : TStrings;
Begin
  aClear:=False;
  try
	Case Command of
	  clcmFile :
		Begin
          EchoFmt('>File "%s"');
          Strs.Add(aFileToLog(LastStr,False));
          aClear:=False;
        End;
      clcmStrToID :
        begin
          aClear:=False;
          Strs.Add(StrToID(LastStr));
        end;
      clcmMainPath :
        begin
          Strs.Add(ProgramPath);
          aClear:=False;
        end;
      clcmFileToLog :
        Begin
          EchoFmt('>FileToLog "%s"');
          aFileToLog(LastStr,True);
        End;
      clcmExecSoft :
        Begin
          S:=LastStr; S1:=LastStr;
          if S1='' then Begin S1:=S; S:=''; End;
          Echo('>ExecSoft "'+S1+'" '+S);
          if Not ExecApp(S1,S1+' '+S,GetCurrentDir,swShowMinNoActive,pcNormalPriority,True,nil,Waits) then
            Echo('!Error: '+SysErrorMessage(GetLastError));
        End;
      clcmLoaddesktop :
        Begin
          EchoFmt('>Load desktop "%s"');
          MainForm.LoadGlobalDesktop(LastStr);
        End;
      clcmIncludeProject :
        Begin
          EchoFmt('>Include project "%s"');
		  S:=LastStr;
		  if (CompareText(ExtractFileExt(S), '.prd') <> 0) and (CompareText(ExtractFileExt(S), '.prj') <> 0) then raise Exception.Create('Неизвестное расширение файла');
		  I:=CompareText(Copy(S,1,Length('WInter:')),'WInter:');
          if I=0 then Delete(S,1,Length('WInter:'));
          if GetAnyProject(S)=nil then
            begin
              if FLinkedProjects=nil then FLinkedProjects:=TStringList.Create;
              FLinkedProjects.Add(ExtractFileName(S));
              if I=0 then LoadWProject(S,'')
                else LoadProject(S);
            end;
        End;
      clcmExcludeProject :
        Begin
          if FLinkedProjects<>nil then FLinkedProjects.Delete(FLinkedProjects.IndexOf(SeeLastStr));
          EchoFmt('>Exclude project "%s"');
          FProject:=GetProject(LastStr);
          if Assigned(FProject) then FProject.PrepareClose;
          FProject:=nil;
        End;
      clcmExcludeProjects :
        Begin
          if FLinkedProjects<>nil then FLinkedProjects.Clear;
          Echo('>Exclude projects');
          For I:=ListProject.Count-1 downto 0 do
            TProject(ListProject.List[I]).PrepareClose;
        End;
      clcmExcludeLinkedProjects :
        Begin
          Echo('>Exclude linked projects');
          if FLinkedProjects<>nil then
            begin
              For I:=FLinkedProjects.Count-1 downto 0 do
                begin
                  FProject:=GetProject(FLinkedProjects[I]);
                  if FProject<>nil then FProject.PrepareClose;
                end;
              FProject:=nil;
              FLinkedProjects.Clear;
            end;
        End;
      clcmSelectProject :
        Begin
          EchoFmt('>Select project "%s"');
          FProject:=GetProject(LastStr);
        End;
      clcmSelectFolder :
        Begin
          EchoFmt('>Select folder "%s"');
          S:=LastStr;
          if S='.' then FPath.Clear
            else
          if S<>'..' then FPath.Add(S)
            else
          if FPath.Count>0 then FPath.Delete(FPath.Count-1);
        End;
      clcmSelectLanguage :
        Begin
          EchoFmt('>Select language "%s"');
          MainForm.LNGName:=AnsiUpperCase(LastStr);
          MainForm.ReloadPhrase;
        End;
      clcmEcho : EchoReal(LastStr);
      clcmSetIntValue : // Set internal variable
        begin
          S1:=LastStr;
          S:=LastStr;
          if CompareText(S,'Echo')=0 then FEcho:=CompareText(S1,'ON')=0
            else
          if CompareText(S,'FullOutputTesting')=0 then Options.FullOutputTesting:=CompareText(S1,'ON')=0
            else
          if CompareText(S,'NeedLoadModelingDesktop')=0 then Options.NeedLoadModelingDesktop:=CompareText(S1,'ON')=0
            else
          if CompareText(S,'CurrentDir')=0 then SetCurrentDir(S1)
            else
          if CompareText(S,'UnitedScriptsOptions')=0 then Options.Data.UnitedOptions:=CompareText(S1,'ON')=0
            else
          if CompareText(S,'StopOnError')=0 then Options.Data.StopOnError := CompareText(S1,'ON')=0
            else
          if CompareText(S,'CloseOnFinish')=0 then
            if Progress<>nil then Progress.CloseOnFinish:=CompareText(S1,'ON')=0;
        end;
      clcmSelectLog :
        Begin
          EchoFmt('>Select log "%s"');
          if FLog.Count>0 then
            try FLog.SaveToFile(FLogFile);
            except End;
          FLog.Clear;
          FLogFile:=LastStr;
        End;
      clcmGoto :
        Begin
          EchoFmt('>Goto "%s"');
          I:=FLabel.IndexOf(UpperCase(SeeLastStr));
          if I<0 then raise Exception.CreateFmt('Label "%s" not found',[SeeLastStr]);
          FLine:=Integer(FLabel.Objects[I])-1;
          Clear; Terminate;
        End;
      clcmMTest :
        Begin
          EchoFmt('>Select test file "%s"');
          Options.DefaultTestFile:=LastStr;
        End;
      clcmMLimit :
        Begin
          EchoFmt('>Limit time "%s"');
          S:=LastStr;
          if CompareText(S,'None')=0 then
            Options.NoneStopModeling:=True
          else
            Begin
              Options.NoneStopModeling:=False;
              Options.TimeLimit:=StrToComp(S);
            End;
        End;
      clcmCheck :
        Begin
          EchoFmt('>Check device "%s"');
		  aRun(acmCheck,LastStr);
        End;
      clcmRun :
        Begin
		  EchoFmt('>Run "%s"');
		  MessageWindow.Clear;
		  FirstError := '';
		  CheckAllowedDevices;
          aRun(acmRun,LastStr);
        End;
      clcmTrace :
        Begin
          EchoFmt('>Trace "%s"');
          aRun(acmTrace,LastStr);
        End;
      clcmRunVHDL :
        Begin
          Options.DefaultVHDLFile:=LastStr;
          EchoFmt('>RunVHDL "%s","'+Options.DefaultVHDLFile+'"');
		  MessageWindow.Clear;
		  FirstError := '';
		  Options.FlagVHDLTest:=True;
          try aRun(acmRun,LastStr);
          finally Options.FlagVHDLTest:=False; End;
        End;
      clcmStop :
        Begin
          Echo('>Stop');
          aRun(acmStop,'');
        End;
      clcmReset :
        Begin
          S:='>Reset';
          if Assigned(Session) then S:=S+' '+CompToStr(Session.ModelManager.Time);
          Echo(S);
          aRun(acmReset,'');
        End;
      clcmSaveLog :
        Begin
          Echo('>Save log');
          try FLog.SaveToFile(FLogFile);
          except End;
        End;
      clcmExit :
        Begin
          Echo('>Exit');
          Application.ProcessMessages;
          Application.Terminate;
          FExit:=True;
          Terminate;
        End;
      clcmParam :
        Begin
          I:=StrToIntDef(LastStr,-1);
          if I<0 then S:=''
            else
              Begin
                if I<>0 then Inc(I,FParamIndex);
                if FParams=nil then S:=ParamStr(I)
                  else
                    if (I<FParams.Count) and (I>=0) then S:=FParams[I]
                      else S:=''; 
              End;
          Strs.Add(S); aClear:=False;
        End;
      clcmGetValue :
        Begin
          Strs.Add(FValues.Values[LastStr]);
          aClear:=False;
        End;
      clcmLinkEcho :
        Begin
          S:=LastStr;
          Strs.Add(LastStr+S);
          aClear:=False;
        End;
      clcmSetValue :
        Begin
          S:=LastStr;
          Echo('>Set '+SeeLastStr+'='+S);
          FValues.Values[LastStr]:=S;
        End;
      clcmNot :
        begin
          S:=LastStr;
          if (S='') or (S='0') then Strs.Add('1')
            else Strs.Add('0');
        end;
      clcmCheckOper :
        Begin
          S:=LastStr;
          Case LastConst of
             0 : // Add
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0)+StrToIntDef(S,0)));
             1 : // Sub
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0)-StrToIntDef(S,0)));
             2 : // Mul
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0)*StrToIntDef(S,0)));
             3 : // Div
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0) div StrToIntDef(S,1)));
             4 : // Concate
                 Strs.Add(LastStr+S);
             5 : // =
                 if CompareText(LastStr,S)=0 then Strs.Add('1') else Strs.Add('0');
             6 : // <
                 if CompareText(LastStr,S)<0 then Strs.Add('1') else Strs.Add('0');
             7 : // >
                 if CompareText(LastStr,S)>0 then Strs.Add('1') else Strs.Add('0');
             8 : // <=
                 if CompareText(LastStr,S)<=0 then Strs.Add('1') else Strs.Add('0');
             9 : // >=
                 if CompareText(LastStr,S)>=0 then Strs.Add('1') else Strs.Add('0');
            10 : // and
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0) and StrToIntDef(S,0)));
            11 : // or
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0) or  StrToIntDef(S,0)));
            12 : // xor
                 Strs.Add(IntToStr(StrToIntDef(LastStr,0) xor StrToIntDef(S,0)));
            13 : // <>
                 if CompareText(LastStr,S)<>0 then Strs.Add('1') else Strs.Add('0');
          End;
          aClear:=False;
        End;
      clcmErrorToLog :
        begin
          Strs.Add(IntToStr(MessageWindow.Errors));
		  MessageToLog;
		  //MessageWindow.Clear;
		end;
	  clcmErrorCount :
		Begin
		  if (FirstError <> '') then I := 1
		  else I := 0;
		  if MessageWindow.Errors > 0 then I := 0;
		  Strs.Add(IntToStr(MessageWindow.Errors + I));
          aClear:=False;
        End;
      clcmStoreLog :
        begin
          S:='';
          try CopyFile(ProgramPath+'BIN\$Result$.log',ProgramPath+'BIN\'+FormatDateTime('yyyy_mm_dd__hh_mm_ss',Now)+'.log');
          except on E : exception do S:=E.Message; end;
          try CopyFile(LastStr,ProgramPath+'BIN\$Result$.log');
          except on E : exception do S:=S+E.Message; end;
          Echo('>StoreLog '+S);
        end;
      clcmCurrentDir :
        Begin
          Strs.Add(GetCurrentDir);
          aClear:=False;
        End;
      clcmSlash :
        Begin
          Strs.Add('\');
          aClear:=False;
		End;
      clcmQuote :
        Begin
          Strs.Add('"');
          aClear:=False;
        End;
      clcmIfCondition :
        Begin
          if StrToIntDef(LastStr,1)=0 then
            Begin
              Clear;
              Terminate;
            End;
        End;
      clcmRem :
		Begin Clear; Terminate; End;
      clcmBuildVHDL :
        Begin
          Echo('>BuildVHDL '+SeeLastStr);
          aFindDevice(LastStr,True);
          TVHDLBuilderForm.Create_(aProjectName,'',aFileName,aName).Release;
        End;
      clcmvhDir : Options.VHDLOutputDir:=LastStr;
      clcmvhTest :
        if LastConst=0 then VHDLOptions:=VHDLOptions and not flVHDLTest
          else VHDLOptions:=VHDLOptions or flVHDLTest;
      clcmvhTestType :
        if LastConst=0 then flVHDLTestFileType:=tftVHDL
          else flVHDLTestFileType:=tftVEC;
      clcmvhDelays :
        if LastConst=0 then VHDLOptions:=VHDLOptions and not flVHDLDelay
          else VHDLOptions:=VHDLOptions or flVHDLDelay;
      clcmvhZEmul :
        if LastConst=0 then VHDLOptions:=VHDLOptions and not flVHDLExtractZ
          else VHDLOptions:=VHDLOptions or flVHDLExtractZ;
      clcmvhFileName :
        if LastConst=0 then VHDLOptions:=VHDLOptions and not flVHDLByDevice
          else VHDLOptions:=VHDLOptions or flVHDLByDevice;
      clcmvhUseSignal :
        if LastConst=0 then VHDLOptions:=VHDLOptions and not flVHDLUseLocal
          else VHDLOptions:=VHDLOptions or flVHDLUseLocal;
      clcmvhTarget : VHDLOptions:=SetVendorOptions(LastStr);

      clcmDeviceGet :
        begin
          FCorpus:=nil; FScheme:=nil;
          try
            EchoFmt('>Get device "%s"');
            S:=LastStr;
            aFindDevice(S,True);
            FCorpus:=ProjectInspector.LoadCorpus(FProject,aFileName);
          except
            FCorpus.Free; FCorpus:=nil;
          end;
          if FCorpus=nil then
            begin
              EchoReal('!Error: can''t load device "'+S+'"');
              Terminate;
            end;
        end;
      clcmCurrentDevice :
        begin
          Echo('>Select current device');
          FScheme:=CScheme;
          FCorpus:=CCorpus;
        end;
      clcmDeviceGetFrom :
        begin
          FCorpus:=nil; FScheme:=nil;
          try
            S:=LastStr;
            S1:=LastStr;
            EchoFmt('>Get device "'+S1+' -> '+S+'"');
            aFindDevice(S1,True);
            FScheme:=ProjectInspector.LoadScheme(FProject,'',aFileName);
            if FScheme<>nil then
              FCorpus:=FScheme.GetCorpusByName(S)
            else
              EchoReal('!Not found scheme "'+S1+'"');
            if FCorpus<>nil then
              if FCorpus.Reference then EchoReal('!Corpus parameters read only');
          except
            FreeAndNil(FScheme); FCorpus:=nil;
          end;
          if FCorpus=nil then
            begin
              EchoReal('!Error: can''t find device "'+S1+'->'+S+'"');
              Terminate;
            end;
        end;
      clcmDeviceSave :
        begin
          if FScheme<>nil then
            begin
              FCorpus:=nil;
              FScheme.Save;
              if FScheme<>CScheme then FreeAndNil(FScheme) else FScheme:=nil;
            end
          else
            if FCorpus<>nil then
              begin
                FCorpus.Save;
                if FCorpus<>CCorpus then FreeAndNil(FCorpus) else FCorpus:=nil;
              end;
        end;
      clcmDeviceSubDevice :
        begin
          if FCorpus<>CCorpus then FreeAndNil(FCorpus) else FCorpus:=nil;
          S:=LastStr;
          EchoFmt('>Select device '+S);
          if CScheme<>nil then
            begin
              FCorpus:=CScheme.GetCorpusByName(S);
              CCorpus:=FCorpus;
            end;
          if FCorpus=nil then
            EchoReal('!Error: can''t find subdevice '+S);
        end;
      clcmDeviceSetParam :
        begin
          if FCorpus=nil then
            begin
              EchoReal('!Error: not found device');
              Terminate;
              exit;
            end;
          S1:=LastStr;
          S:=LastStr;
          Echo('>Set param: '+S+'='+S1);
          DP:=FCorpus.FParameters.ParamsByName[S];
          if DP=nil then
            begin
              EchoReal('!Error: not found device parameter "'+S+'"');
              Exit;
            end;
          DP.ValueAsString:=S1;
          if FScheme=nil then FCorpus.Modified:=True
            else FScheme.Modified:=True;
        end;
      clcmDeviceSetParamTextParam :
        begin
          if FCorpus=nil then
            begin
              EchoReal('!Error: not found device');
              Terminate;
              exit;
            end;
          S2:=LastStr;
          S1:=LastStr;
          S:=LastStr;
          Echo('>Set text param: '+S+'['+S1+']='+S2);
          DP:=FCorpus.FParameters.ParamsByName[S];
          if DP=nil then
            begin
			  EchoReal('!Error: not found device parameter "'+S+'"');
              Exit;
            end;
          try
            DP.Params[StrToIntDef(S1,0)]:=S2;
          except
            EchoReal('!Error: can''t set value');
            exit;
          end;
          if FScheme=nil then FCorpus.Modified:=True
            else FScheme.Modified:=True;
        end;
      clcmDeviceExecParam :
        begin
          S:=LastStr;
          DP:=FCorpus.FParameters.ParamsByName[S];
          Echo('>Exec param: '+S);
          if DP=nil then
            begin
			  EchoReal('!Error: not found device parameter "'+S+'"');
              Exit;
            end;
          if FScheme=nil then FCorpus.Modified:=True
            else FScheme.Modified:=True;
          try
            if DP.Type_=dptExternal then DP.EditValue(FCorpus,nil,nil)
              else Abort;
          except
            EchoReal('!Error: can not execute parameter "'+S+'"');
          end;
        end;
      clcmDeviceExec:
        begin
          S2:=LastStr;
		  S:=LastStr;
          S1:=LastStr;
          Echo('>Exec '+S1+','+S+','+S2);
          if not CallDeviceParam(FCorpus,FScheme,S1,S,S2) then
            EchoReal('!Error: error on execute parameter "'+S1+','+S+'"');
        end;
      clcmAddMessage:
        begin
          Echo('>Message');
          Echo(MessageToStr(TMessageType(SeeLastConst))+': '+SeeLastStr);
          MessageWindow.AddStrMessage(TMessageType(LastConst),LastStr,0);
          if MessageWindow.Errors>0 then
            if Progress<>nil then Progress.Status:=psError;
        end;
      //////////////////// Function ////////////////////
      clcmFunctionInit :
        begin
          S:=LastStr;
          I:=FFunctionsNames.IndexOf(S);
		  if I<0 then begin Terminate; raise Exception.Create('Undefined function:"'+S+'"'); end;
          I:=Integer(FFunctionsNames.Objects[I]);
          SS:=TStringList.Create;
		  try
            SS.AddObject('',Pointer(I));;
            FFunctionsOpers.Add(SS);
          except Terminate; SS.Free; raise; end;
          aClear:=False;
        end;
      clcmOper :
        begin
          SS:=FFunctionsOpers.List[FFunctionsOpers.Count-1];
          I:=Integer(SS.Objects[0]);
          if I and $0F > SS.Count-1 then SS.Add(LastStr)
			else begin Terminate; raise Exception.Create('Incorrect count of parameters'); end;
          aClear:=False;
        end;
	  clcmFunctionDone :
        begin
          aExecFunction;
          aClear:=False;
        end;
      clcmPause :
        begin
          MessageDlg('Pause',mtInformation,[mbOk],0);
        end;
      clcmEmptyString : Strs.Add('');
      clcmCall :
        begin
          S:=LastStr;
          EchoFmt('Call "%s","'+S+'"');
          if S='' then S:=' ';
          if not FileExists(SeeLastStr) then
            EchoReal('!Error: file not found "'+SeeLastStr+'"');
          CLManager:=TCLManager.Create;
          With CLManager do
            try
              SubExecute:=True;
              if Options.Data.UnitedOptions then
                begin
                  FValues.Text:=Self.FValues.Text;
                  FLogFile:=Self.FLogFile;
                  FLog.Text:=Self.FLog.Text;
                  FEcho:=Self.FEcho;
                  FProject:=Self.FProject;
                  FPath.Text:=Self.FPath.Text;
                  FLinkedProjects:=Self.FLinkedProjects;
                  Self.FLinkedProjects:=nil;
                end;
              Run(Self.LastStr,S,False);
              if Aborted then
                Aborted:=True;
              if Options.Data.UnitedOptions then
                begin
                  Self.FValues.Text:=FValues.Text;
                  Self.FLogFile:=FLogFile;
                  Self.FLog.Text:=FLog.Text;
                  Self.FEcho:=FEcho;
                  Self.FProject:=FProject;
                  Self.FPath.Text:=FPath.Text;
				  Self.FLinkedProjects:=FLinkedProjects;
                  FLinkedProjects:=nil;
                end;
            finally
              Free;
              CLManager:=Self;
            end;
        end;
      clcmRestoreCurrentDir : SetCurrentDir(SCD);
	  clcmClearErrors :
		begin
		  MessageWindow.Clear;
		  FirstError := '';
		end;
	  clcmStrIndex :
		begin
		  aClear:=False;
		  I:=StrToIntDef(LastStr,0);
		  S:=LastStr;
		  if LastConst=1 then
			begin
			  if (I>0) and (I<=Length(S)) then Strs.Add(S[I]) else Strs.Add('');
			end
		  else
			Strs.Add(GetStrs(S,I,''));
		end;
	  else aClear:=False;
    End;
  except
    on E : Exception do OnExceptionEvent(Self,E);
  End;
  if Not (Command in [clcmvhDir,clcmvhTest,clcmvhTestType,clcmvhDelays,clcmvhZEmul,clcmvhFileName,clcmvhUseSignal]) then
    if aClear then Clear;
End;

Procedure TCLManager.AddString(StrWord : PChar);
Var
  I : integer;
  S : string;
Begin
  S:=StrWord;
  I:=Length(S);
  if I>1 then
    if (S[1]='"') and (S[I]='"') then S:=Copy(S,2,I-2);
  Strs.Add(S);
End;

{$IFNDEF NoCommandLine}
Initialization
  CLManager:=TCLManager.Create;
Finalization
  CLManager.Free;
{$ENDIF}
end.
