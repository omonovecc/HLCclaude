unit UCPU;

interface

Uses
  Windows, StdCtrls, Classes, SysUtils, USystem, CorpusModel, USections,
  IntTypes, UConsts, UCorpus, MemoryWizard;

Type
  TOnErrorProc = procedure (Code : integer; Line,Column : integer; Text : PChar); stdcall;
  TOnNewFileProc = procedure (FileName : PChar); stdcall;
  TOnNewLineProc = procedure (Line : integer); stdcall;
  // DLLPath = DLL path
  // AsmFile = Assembler file
  // LangName  {English Russian...}
  TAsmProc = procedure(DLLPath,AsmFile,Args : PChar; OnError : TOnErrorProc; OnNewFile : TOnNewFileProc; OnNewLine : TOnNewLineProc; LangName : PChar); stdcall;

  TCPU = class(TBase)
  public
    Caption                   : string; // Название
    ASMFile,AsmProc           : string; // Assembler
    ModelDLLFile,ModelDLLProc : string; // Black box model
    FileName                  : string; // INI file
    Tag : integer;

    Constructor Create(aCaption : string);
    Function    Assembler(FileName,aArgs : string; C : TCorpus) : boolean;
    procedure   Save(DSK : TSectionStrings; Index : integer);
    procedure   Load(FileName : string; DSK : TSectionStrings; Index : integer);
  End;

  TCPUList = class(TNList)
  private
    Function GetCPU(Index : integer) : TCPU;
  public
    property CPU[Index : integer] : TCPU read GetCPU;

    Function    FindCPUByName(Caption : string) : TCPU;
    Procedure   UpdateEditor(ListBox : TListBox);

    Procedure   Load;
    Procedure   Save;
  end;

Const
  CPUList : TCPUList = nil;

Function GetCPUNameList : TStringList;
Function GetCPUNameListStr : string;

implementation

Uses
  SystemPlus, UMessageWindow, Phrase, ULanguage, UScheme, UMain;

Const
  SourceFile : string = '';

Function GetCPUNameList : TStringList;
Var I : integer;
Begin
  Result:=nil;
  if Not Assigned(CPUList) then Exit;
  if CPUList.Count=0 then Exit;
  Result:=TStringList.Create;
  try
    For I:=0 to CPUList.Count-1 do
      Result.Add(CPUList.CPU[I].Caption);
  except
    Result.Free; raise;
  End;
End;

Function GetCPUNameListStr : string;
Var I : integer;
Begin
  Result:='';
  if Not Assigned(CPUList) then Exit;
  if CPUList.Count=0 then Exit;
  For I:=0 to CPUList.Count-1 do
    Begin
      if I>0 then Result:=Result+#13#10;
      Result:=Result+CPUList.CPU[I].Caption;
    End;
End;

/////////////////////////// TCPU ///////////////////////////
procedure   TCPU.Save(DSK : TSectionStrings; Index : integer);
var
  FilePath,SI : string;
begin
  SI:=IntToStr(Index);
  FilePath:=ExtractFilePath(FileName);
  DSK.WriteString ('Name'+SI,Caption);
  DSK.WriteString ('ASMFile'  +SI,ExtractRelativePath(FilePath,ASMFile));
  DSK.WriteString ('ASMProc'  +SI,AsmProc);
  DSK.WriteString ('ModelDLLFile'+SI,ExtractRelativePath(FilePath,ModelDLLFile));
  DSK.WriteString ('ModelDLLProc'+SI,ModelDLLProc);
end;

procedure   TCPU.Load(FileName : string; DSK : TSectionStrings; Index : integer);
var
  FilePath,SI : string;
begin
  SI:=IntToStr(Index);
  FilePath:=ExtractFilePath(FileName);
  Self.FileName:=FileName;
  Caption      :=DSK.ReadString ('Name'     +SI,'');
  ASMFile      :=SetRelativePath(FilePath,DSK.ReadString ('ASMFile'  +SI,''));
  AsmProc      :=DSK.ReadString ('ASMProc'  +SI,'');
  ModelDLLFile :=SetRelativePath(FilePath,DSK.ReadString ('ModelDLLFile'+SI,''));
  ModelDLLProc :=DSK.ReadString ('ModelDLLProc'+SI,'');
end;

Constructor TCPU.Create(aCaption : string);
Begin
  Inherited Create;
  Caption:=aCaption;
End;

Procedure OnAsmError(Code : integer; Line,Column : integer; Text : PChar); stdcall;
Begin
  MessageWindow.AddEditorMessage(TMessageType(Code), Text, '', SourceFile, '',
    Point(-Column,Line), 0);
End;

Procedure OnAsmNewFile(FileName : PChar); stdcall;
Begin
  SourceFile:=FileName;
End;

Procedure OnAsmNewLine(Line : integer); stdcall;
Begin
End;

Function    TCPU.Assembler(FileName,aArgs : string; C : TCorpus) : boolean;
var
  I : integer;
  FP : string;
  AH : integer;
  AP : TAsmProc;
  Args : string;
begin
  Result:=False;
  try
    FP:=SetRelativePath(ProgramPath,ASMFile);
    AH:=LoadLibrary(PChar(FP));
    if AH=0 then raise Exception.CreateFmt(Ph(pherAssembler)+Ph(pherFileNotFound),[FP]);
    try
      @AP:=GetProcAddress(AH,PChar(AsmProc));
      if Not Assigned(AP) then raise Exception.CreateFmt(Ph(pherAssembler)+Ph(pherProcNotFound),[ASMProc,FP]);
      SourceFile:=FileName;
      if Assigned(C) then
        if Assigned(C.Owner) then
          SourceFile:=SetRelativePath(ExtractFilePath(TScheme(C.Owner).ProjectName),SourceFile);
      // Make parameters
      Args:='-DdvcName="'+C.Name+'"';
      for I:=0 to C.CountContact-1 do
        with C.Contact[I] do Args:=Args+',pin'+StrToID(Name)+'_dim='+IntToStr(Dimension);
      for I:=0 to C.fParameters.Count-1 do
        with C.fParameters.Params[I] do Args:=Args+',prm'+StrToID(Caption)+'_value="'+ValueAsString+'"';
      if aArgs<>'' then Args:=Args+','+aArgs;

      AP(PChar(ExtractFilePath(FP)),PChar(SourceFile),PChar(Args),OnAsmError,OnAsmNewFile,OnAsmNewLine,PChar(MainForm.LNGName));
      Result:=True;
    finally
      FreeLibrary(AH);
    End;
  except
    on E : exception do
      MessageWindow.AddEditorMessage(erError,E.Message,
        TScheme(C.Owner).ProjectName,TScheme(C.Owner).FileName,
        C.Name,C.Bounds.TopLeft,0);
  end;
end;

///////////////////////////// TCPUList //////////////////////
Function    TCPUList.GetCPU(Index : integer) : TCPU;
Begin
  Result:=List[Index];
End;

Procedure TCPUList.Load;
var
  DSK : TSectionStrings;
  SL : TStringList;
  I : integer;

  procedure   aLoadDesktop(FileName : string; DSK : TSectionStrings);
  var
    I,II : integer;
    C : TCPU;
    FilePath : string;
  begin
    DSK.ReadSection('CPUList',nil);
    FilePath:=ExtractFilePath(FileName);
  //  FreeAll;
    II:=DSK.ReadInteger('Count',0);
    for I:=0 to II-1 do
      begin
        C:=TCPU.Create('');
        try
          C.Load(FileName,DSK,I);
          Add(C);
        except
          C.Free;
        end;
      end;
  end;

begin
  DSK:=TSectionStrings.Create;
  try
    SL := FindFiles('.ini', ProgramPath+'CPU\', True, True, nil, False);
    if SL<>nil then 
    try
      for I:=0 to SL.Count-1 do
        begin
          try
            DSK.LoadFromFile(SL[I]);
          except
          end;
          aLoadDesktop(SL[I],DSK);
        end;
    finally
      SL.Free;
    end;
  finally
    DSK.Free;
  end;
end;

Procedure   TCPUList.Save;
var
  I,J,K : integer;
  CPU,CPU2 : TCPU;
  DSK : TSectionStrings;
begin
  DSK:=TSectionStrings.Create;
  try
    for I:=0 to Count-1 do
      GetCPU(I).Tag:=0;
    for I:=0 to Count-1 do
      begin
        CPU:=GetCPU(I);
        if CPU.Tag<>0 then continue;

        if ReadOnlyFile(CPU.FileName,False) then continue;

        if FileExists(CPU.FileName) then
          DSK.LoadFromFile(CPU.FileName);

        DSK.Clear;
        DSK.WriteInteger('Count',0);
        K:=0;
        for J:=I to Count-1 do
          begin
            CPU2:=GetCPU(J);
            if CPU2.Tag<>0 then continue;
            if CompareText(CPU.FileName,CPU2.FileName)<>0 then continue;
            CPU2.Tag:=1;
            CPU2.Save(DSK,K);
            Inc(K);
          end;
        DSK.WriteInteger('Count',K);
        DSK.WriteSection('CPUList',nil);
        DSK.SaveToFile(CPU.FileName);
      end;
  finally
    DSK.Free;
  end;
end;

Function    TCPUList.FindCPUByName(Caption : string) : TCPU;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Begin
      Result:=List[I];
      if CompareText(Caption,Result.Caption)=0 then Exit;
    End;
  Result:=nil;
End;

Procedure   TCPUList.UpdateEditor(ListBox : TListBox);
Var I : integer;
Begin
  ListBox.Items.Clear;
  For I:=0 to Count-1 do
    ListBox.Items.AddObject(CPU[I].Caption,CPU[I]);
End;

Initialization
  CPUList:=TCPUList.Create;
Finalization
  CPUList.Free;

end.
