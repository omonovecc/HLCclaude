unit WinterSupport;

interface

{$IFDEF WithWInter}
{$IFNDEF NewWInter}
Uses
  Forms, Classes, Windows, Messages, Broadcasting, Constants, Menus, Dialogs, Controls,
  USections, IntTypes, SystemPlus, MemoryExt, UHelp, UFormCascade, IntTypesExt, USystem,
  wiTypes, CorpusModel, SchemeModel, EnvOptionsForm, UCPU, Modeling, WindowsPlus,
  UMessageWindow, ContactModel, DataSources,
  uPacker, uTree, uTreeAdd;

Type
  TValueType = (vtReg,vtBit,vtPin);
  TValueTypeSet = set of TValueType;

  // Элемент Память (HLCCAD)
  TMemoryInfoType = (mtMem,mtAsm,mtSrc,mtStack,mtVars);
  PPMemoryInfo = ^TMemoryInfo;
  TMemoryInfo = class(TInterfacedObject, IMemoryInfo)
    // Получить имя элемента памяти и имя памяти
    Function  GetName : PChar;                                              virtual;  stdcall;
    // Получить объём памяти
    Function  GetSize : integer;                                            virtual;  stdcall;
    // Читать данные
    //   Addr   - адрес первого бита (в битах)
    //   Count  - количество в битах
    //   Result - битовая строка '01001001'
    Function  Read (Addr, Count : integer) : PChar;                         virtual;  stdcall;
    // Писать данные (как OnRead)
    Procedure Write(Addr : integer; Value: PChar);                          virtual;  stdcall;

    // Получить размер инструкции в байтах
    //   Addr - адрес в байтах
    Function  GetInstrSize(Addr : integer) : integer;                                 stdcall;
    // Дизассемблировать
    //   Addr      - адрес в байтах
    //   AsmLine   - дизассемблированная команда
    Procedure DisAsm(Addr : integer; var AsmLine:PChar);                              stdcall;
    // Указатель команд
    //   PC = -1 - указатель отсутствует
    Function  GetPC : integer;                                                        stdcall;
    Procedure SetPC(V : integer);                                                     stdcall;
    // Указатель команд
    //   PC = -1 - указатель отсутствует
    Function  GetSP : integer;                                                        stdcall;
    Procedure SetSP(V : integer);                                                     stdcall;

    Function  GetSrcFileName : PChar;                                                 stdcall;
    Function  GetScriptFileName : PChar;                                              stdcall;
    // Обновить
    Procedure Update;                                                                 virtual;  stdcall;

    // Получить размер слова памяти в битах
    Function  GetMemoryWordSize : integer;                                            virtual;  stdcall;
    // Получить максимальный размер инструкции
    Function  GetMaxInstructionSize : integer;                                        stdcall;

    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer); stdcall;

    // Пересобрать проект
    Procedure Make; stdcall;

    // Доступ по битам
    // Addr - битовый адрес
    // Size - размер в битах
    Function  WriteBytes(Addr : integer; Data: pointer; Size : integer): boolean;   virtual;  stdcall;
    Function  ReadBytes (Addr : integer; Data: pointer; Size : integer): boolean;   virtual;  stdcall;

    Function  GetSelf : pointer;                                                    stdcall;

    Procedure OnHelp;                                                               stdcall;

    Procedure OnTraceOver;                                                          stdcall;

    Procedure GetValuesInfo(var VI : IValuesInfo);                                  stdcall;
    Procedure OnMessage(FileName,Text : PChar; PosY : integer);                     stdcall;
    Function  GetMemoriesCount : integer;                                           stdcall;
    Procedure GetMemory(Index : integer; Var MI : IMemoryInfo);                     stdcall;
    Function  GetAttributes : integer;                                              stdcall;
    ///// My methods //////
  private
    FMemory : TMemory;
    FViewer : TMemoryInfoType;
    FCorpus : TDLLLinker;
    FCPU    : TCPU;
    FDelta  : integer;
    FWordSizeInByte : integer;  // Размер слова в байтах (если =0 то в битах)
    FWordSize       : integer;  // Размер слова в битах
    FBuffer         : pointer;  // Буфер для дизассемблера
    FMaxInstrSize   : integer;  // Максимальный размер инструкции
    FWindow         : IWinterWindow;
    FIndex          : integer;
    Function    GetCPUFromParam : TCPU;
    Procedure   SetCPU(C : TCPU);
    Procedure   SetWordSize(I : integer);
    Procedure   UpdateValue(P : TMemory);
    Function    ViewerAsStr : string;
    Procedure   SetWindow(I : IWInterWindow);
    Function    FindPC : TMemory;
    Function    FindSP : TMemory;
  public
    FPC,FSP         : TMemory;
    FForward        : boolean;
    property WordSize : integer read FWordSize write SetWordSize;
    property Corpus : TDLLLinker read FCorpus;
    property Index : integer read FIndex;
    property Window : IWinterWindow read FWindow write SetWindow;
    Constructor CreateViewer(aViewerType : TMemoryInfoType; aCorpus : TDLLLinker; aIndex,aWordSize : integer);
    Destructor  Destroy; override;
    Procedure   ReadMemoryData(Addr : integer);                                       virtual;
    Procedure   ChangeCPU;
    Procedure   SetPointerValue(Var Src,Dst : TMemory);
    Procedure   ChangeDelta;
    Procedure   Trace;
    Procedure   Run;
    Procedure   RunTo;
    Procedure   MakeFile;
    Procedure   ChangeProperties;
    Procedure   ShowDisasm;
    Procedure   LoadDesktop(DSK : TSectionStrings; Index : integer);                 virtual;
    Procedure   SaveDesktop(DSK : TSectionStrings; Index : integer);                 virtual;

    Procedure   TraceExt(aTraceType : integer);
  End;

  // Элемент Переменная (HLCCAD)
  TValue = class(TPublic, IValue)
    // Получить имя
    Function GetName : PChar;                                                        stdcall;
    // Получить адрес (в битах)
    Function GetAddr : integer;                                                      stdcall;
    // Получить размер (в битах)
    Function GetSize : integer;                                                      stdcall;
    // Получить текущее значение (битовая строка)
    Function GetValue : PChar;                                                       stdcall;
    // Установить значение
    Procedure SetValue(S : PChar);                                                   stdcall;
    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer);                                                stdcall;
    // Доступ по байтам
    Function  WriteBytes(Data: pointer): boolean;                                    stdcall;
    Function  ReadBytes (Data: pointer): boolean;                                    stdcall;
    Function  GetSelf : pointer;                                                     stdcall;

    Function  GetType : integer;                                                     stdcall;
    ///// My methods //////
  private
    FMemory : TMemory;
    FValue  : string;
    Function GetCorpus : TDLLLinker;
  public
    property Corpus : TDLLLinker read GetCorpus;
    property Memory : TMemory read FMemory;
    Constructor Create(aMemory : TMemory);
    Destructor  Destroy;                                                             override;
  End;

  // Элемент Переменная (HLCCAD)
  TPinValue = class(TPublic, IValue)
    // Получить имя
    Function GetName : PChar;                                                        stdcall;
    // Получить адрес (в битах)
    Function GetAddr : integer;                                                      stdcall;
    // Получить размер (в битах)
    Function GetSize : integer;                                                      stdcall;
    // Получить текущее значение (битовая строка)
    Function GetValue : PChar;                                                       stdcall;
    // Установить значение
    Procedure SetValue(S : PChar);                                                   stdcall;
    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer);                                                stdcall;
    // Доступ по байтам
    Function  WriteBytes(Data: pointer): boolean;                                    stdcall;
    Function  ReadBytes (Data: pointer): boolean;                                    stdcall;
    Function  GetSelf : pointer;                                                     stdcall;

    Function  GetType : integer;                                                     stdcall;
    ///// My methods //////
  private
    FPin : TContactModel;
    Function GetCorpus : TDLLLinker;
  public
    property Corpus : TDLLLinker read GetCorpus;
    Constructor Create(aPin : TContactModel);
  End;

  // Элемент Список переменных (HLCCAD)
  TValuesInfo = class(TInterfacedObject, IValuesInfo)
    // Получить количество переменных
    Function  GetCount : integer;                                                    stdcall;
    // Получить переменую
    //   Index  - номер переменной
    Procedure GetValue(Index : integer; Var P : IValue);                             stdcall;
    // Обновить
    //   Вызывать из окна при вызове метода IWinterWinow.Update;
    Procedure Update;                                                                stdcall;
    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer);                                                stdcall;
    Function  GetSelf : pointer;                                                     stdcall;

    Procedure OnHelp;                                                                stdcall;
    ///// My methods //////
  private
    FCorpus : TDLLLinker;
    FList   : TInterfaceList;
    FType   : TValueType;
    FWIndow : IWInterWindow;
    Function    ViewerAsStr : string;
  public
    property Corpus : TDLLLinker read FCorpus;
    Constructor Create(aCorpus : TDLLLinker; aType : TValueType);
    Destructor  Destroy; override;
    Procedure   LoadDesktop(DSK : TSectionStrings; Index : integer);
    Procedure   SaveDesktop(DSK : TSectionStrings; Index : integer);
    Procedure   ChangeProperties;
    Procedure   CreateList(Clear : boolean; aType : TValueType);
  End;

  // Системные установки (HLCCAD)
  TDebugWindowInfo = class
  private
    FWindow : IWInterWindow;
    FTraceMode : TTraceType;
  public
    property Window : IWInterWindow read FWindow;
    property TraceMode : TTraceType read FTraceMode write FTRaceMode;
    Constructor Create(Var aWindow : IWInterWindow; aTraceMode : TTraceType);
    Destructor  Destroy;                                                             override;
  end;

  TWinterSupport = class(TInterfacedObject, ISystemSettings)
  public
    // Enable edit
    //   Result=0 - нельзя редактировать
    Function  GetEnableEdit : byte; stdcall;
    // Window type
    //  Result=0 - внутри одного окна, иначе отдельное
    Function  GetWindowType : byte; stdcall;
    // Application Handle
    Function  GetAppHandle : HWND; stdcall;
    // Closing window
    Procedure ClosingWindow(P : IWinterWindow); stdcall;

    // Set handlers
    Procedure SetOnDeactivate(E : TNotifyEvent); stdcall;
    Procedure SetOnActiveControlChange(E : TNotifyEvent); stdcall;
    Function  GetActiveControl : integer; stdcall;

    Procedure FreePChar(P : PChar); stdcall;
    Function  Trace(P : IWinterWindow) : integer; stdcall;
    Procedure UpdateFromWinter; stdcall;

    Procedure OpenHelp(FileName : PChar);                                           stdcall;
    Function  TraceExt(P : IWinterWindow; aTraceType : integer) : integer; stdcall;
    ///// My methods //////
  private
    FWindows   : TInterfaceList;
    FDebugInfo : TNList;
    FTime      : TTime;
    FTraced    : boolean;
    FLock      : boolean;
    Function  HandleEvent(var Message: TMessage) : boolean;
    Function  TimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
    Procedure OpenWinterWindowWithMemory(aType : TMemoryInfoType; DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index,WordSize : integer);
    Procedure OpenWinterWindowWithValue(aType : integer; DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; VType : TValueType);
  public
    property  Traced : boolean read fTraced; 
    property  Windows : TInterfaceList read FWindows;

    Constructor Create;
    Destructor  Destroy; override;
    Procedure   LoadPhrase;
    Procedure   AddWindow(P : IWinterWindow);
    Procedure   Update;
    Procedure   OpenWinterMemoryWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index,WordSize : integer);
    Procedure   OpenWinterStackWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
    Procedure   OpenWinterSrcWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
    Procedure   OpenWinterValuesWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker);
    Procedure   OpenWinterBitsWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker);
    Procedure   OpenWinterDebugWindow (DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
    Procedure   OpenWinterVariablesWindow (DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
    Procedure   LoadDesktop(P : IWinterWindow; DSK : TSectionStrings; Index : integer);
    Procedure   SaveDesktop(P : IWinterWindow; DSK : TSectionStrings; Index : integer);
    Procedure   ClearMemSrcView(P : IWinterWindow);

    Function    GetCorpus(P : IWinterWindow) : TDLLLinker;
    Function    GetMemoryInfo(P : IWinterWindow) : TMemoryInfo;
    // Изменение настроек
    Procedure   OnChangeProperties(Values : IValuesInfo);

    Function    AddDebugInfo(Var aWindow : IWInterWindow; aTraceMode : TTraceType) : TDebugWindowInfo;
    Function    FindDebugInfo(Var aWindow : IWInterWindow) : TDebugWindowInfo;
  End;

Const
  WISupport : TWinterSupport = nil;

Procedure InitWinter;
Procedure DoneWinter;
Function  WindowRefCount(P : IWInterWindow) : integer;
{$ENDIF}
{$ENDIF}

implementation

{$IFDEF WithWInter}
{$IFNDEF NewWInter}
Uses
  SysUtils, UMain, ULanguage, Phrase,
  UCPUForm, UDebug, GiveService,
  ModelingSession, UCMConsts, UModelingStop, Shadow, UConsts,
  TimeNavigatorForm, UDesktop, UInputValue, UDeviceParameter;

Type
  TInitWinterProc     = Procedure (Settings : ISystemSettings);                        stdcall;
  TDoneWinterProc     = Procedure;                                                     stdcall;
  TCreateMemoryWindow = Procedure (Info : IMemoryInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TCreateValuesWindow = Procedure (Info : IValuesInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TSetLanguageProc    = Procedure (S : PChar);                                         stdcall;

Const
  EInitWinter            : TInitWinterProc     = nil;
  EDoneWinter            : TDoneWinterProc     = nil;
  ECreateMemoryWindow    : TCreateMemoryWindow = nil;
  ECreateStackWindow     : TCreateMemoryWindow = nil;
  ECreateSrcWindow       : TCreateMemoryWindow = nil;
  ECreateDebugWindow     : TCreateMemoryWindow = nil;
  ECreateVariablesWindow : TCreateMemoryWindow = nil;
  ECreateValuesWindow    : TCreateValuesWindow = nil;
  ECreateBitsWindow      : TCreateValuesWindow = nil;
  ESetLanguageProc       : TSetLanguageProc    = nil;

procedure ClearCorpusMemView(Corpus : TDLLLinker);
var I : integer;
begin
  if Corpus.Mems=nil then exit;
  For I:=0 to Corpus.Mems.Count-1 do
    TMemory(Corpus.Mems[I]).ClearViewTime;
end;

Function  WindowRefCount(P : IWInterWindow) : integer;
begin
  P._AddRef;
  Result:=P._Release;
end;

Procedure InitWinter;
Begin
  try
    if Not Assigned(WISupport) then
      WISupport:=TWinterSupport.Create;
  except
  end;
End;

Procedure DoneWinter;
Begin
  WISupport.Free;
  WISupport:=nil;
End;

///////////////////// TMemoryInfo ///////////////////////
// Получить имя элемента памяти и имя памяти
Function  TMemoryInfo.GetName : PChar;
Begin
  Result:=PChar(FMemory.Name);
End;

// Получить объём памяти
Function  TMemoryInfo.GetSize : integer;
Begin
  Result:=FMemory.BitSize;
End;

// Дизассемблировать
//   Addr      - адрес в байтах
//   AsmLine   - дизассемблированная команда
Function  TMemoryInfo.GetInstrSize(Addr : integer) : integer;
begin
  Result:=1;
  if Not Assigned(FCorpus) then Exit;
  if Not Assigned(FCPU) then Exit;
  ReadMemoryData(Addr);
  Result:=FCPU.GetInstrSize(FBuffer);
End;

// Читать данные
//   Addr   - адрес первого бита (в битах)
//   Count  - количество в битах
//   Result - битовая строка '01001001'
Function  TMemoryInfo.Read (Addr, Count : integer) : PChar;
Begin
  Result:=PChar(RepChar('0',Count));
  if Not Assigned(FMemory) then Exit;

  if WISupport.Traced then fMemory.SetViewTime(WISupport.fTime,0)
    else
  if ViewMode=vmModeling then
    FMemory.SetViewTime(Session.ModelManager.Time,1)
  else
    FMemory.SetViewTime(TimeCommander.SendedTime,0);
  FMemory.ReadBitsStrTraced(Addr,Count,Result);
End;

// Писать данные (как OnRead)
Procedure   TMemoryInfo.Write(Addr : integer; Value: PChar);
Begin
  FMemory.WriteStr(Addr,Length(Value),Value);
//  FMemory.ClearViewTime;
  ClearCorpusMemView(FCorpus);
End;

// Доступ по битам
// Addr - битовый адрес
// Size - размер в битах
Function    TMemoryInfo.WriteBytes(Addr : integer; Data: pointer; Size : integer): boolean;
Begin
  Result:=True;
  FMemory.WriteBits(Addr*8{FWordSize},Size*8{FWordSize},Data);
  ClearCorpusMemView(FCorpus);
//  FMemory.ClearViewTime;
//  SendAppMessage(cmReDraw,0);
End;

Function    TMemoryInfo.ReadBytes (Addr : integer; Data: pointer; Size : integer): boolean;
Begin
  Result:=True;
  if Not Assigned(FMemory) then Exit;
  if WISupport.Traced then fMemory.SetViewTime(WISupport.fTime,0)
    else
  if (ViewMode=vmModeling) and not WISupport.Traced then
    FMemory.SetViewTime(Session.ModelManager.Time,1)
  else
    FMemory.SetViewTime(TimeCommander.SendedTime,0);
  FMemory.ReadBitsTraced(Addr*8,Size*8,Data);
End;

Procedure   TMemoryInfo.ReadMemoryData(Addr : integer);
Begin
  if Not Assigned(FMemory) then Exit;
  if WISupport.Traced then fMemory.SetViewTime(WISupport.fTime,0)
    else
  if ViewMode=vmModeling then
    FMemory.SetViewTime(Session.ModelManager.Time,1)
  else
    FMemory.SetViewTime(TimeCommander.SendedTime,0);
  if FWordSizeInByte=0 then
    FMemory.ReadBitsTraced(Addr*FWordSize,FMaxInstrSize*8,FBuffer)
  else
    FMemory.ReadBitsTraced(Addr*FWordSizeInByte*8,FMaxInstrSize*FWordSizeInByte*8,FBuffer);
End;

Procedure TMemoryInfo.DisAsm(Addr : integer; var AsmLine:PChar);
Var SA : string;
begin
  AsmLine:=#0;
  try
    if Not Assigned(FCPU) then Exit;
    if Not Assigned(FCorpus) then Exit;
    ReadmemoryData(Addr);
    FCPU.DizAssembler(FBuffer,SA);
  finally
    if Length(SA)=0 then SA:=' ';
    AsmLine  :=StrNew(PChar(SA));
  End;
End;

Function    TMemoryInfo.GetPC : integer;
Var
  I : integer;
Begin
  Result:=0;
  if Not Assigned(FPC) then Result:=-1
    else
      Begin
        Result:=0;
        I:=Min(31,FPC.BitSize);
        if WISupport.Traced then
          begin
            fPC.SetViewTime(WISupport.fTime,0);
            fPC.ReadBitsTraced(0,I,@Result);
          end else
        if ViewMode=vmViewMode then
          Begin
            FPC.SetViewTime(TimeCommander.SendedTime,0);
            FPC.ReadBitsTraced(0,I,@Result);
          End
        else
          FPC.ReadBits(0,I,@Result);
        Inc(Result,FDelta);
      End;
End;

Procedure TMemoryInfo.SetPC(V : integer);
Var I : integer;
begin
  if Not Assigned(FPC) then Exit;
  if ViewMode<>vmViewMode then Exit;
  Dec(V,FDelta);
  I:=Min(31,FPC.BitSize);
  FPC.WriteBits(0,I,@V);
end;

// Указатель команд
//   SP = -1 - указатель отсутствует
Function  TMemoryInfo.GetSP : integer;
Var I : integer;
Begin
  if Not Assigned(FSP) then Result:=-1
    else
      Begin
        Result:=0;
        I:=Min(31,FSP.BitSize);
        FSP.SetViewTime(TimeCommander.SendedTime,0);
        if ViewMode=vmViewMode then
          FSP.ReadBitsTraced(0,I,@Result)
        else
          FSP.ReadBits(0,I,@Result);
        Inc(Result,FDelta);
      End;
End;

Procedure TMemoryInfo.SetSP(V : integer);
Var I : integer;
begin
  if Not Assigned(FSP) then Exit;
  if ViewMode<>vmViewMode then Exit;
  Dec(V,FDelta);
  I:=Min(31,FSP.BitSize);
  FSP.WriteBits(0,I,@V);
end;

Procedure TMemoryInfo.ChangeCPU;
Begin
  SetCPU(SelectCPU);
  WISupport.Update;
End;

Procedure TMemoryInfo.UpdateValue(P : TMemory);
Begin
  if FViewer in [mtAsm,mtSrc,mtStack] then
    if (P=FPC) and Assigned(P) and Assigned(FWindow) then
      TWinterModelingStopItem.Create(P.Corpus,FWindow,ttNone);
End;

Procedure TMemoryInfo.SetPointerValue(Var Src,Dst : TMemory);
Begin
  if (FWindow<>nil) and (Dst<>nil) then
    DST.Corpus.DelWindow(Pointer(Window));
  Dst:=Src;
  UpdateValue(Dst);
  if Assigned(FWindow) then FWindow.Update;
End;

Procedure   TMemoryInfo.ChangeDelta;
Const
  Value    : string = '0';
  ValueSys : string = '16';
Var
  S        : string;
Begin
  try
    S:=InputBinStrParam(Value,ValueSys);
    FDelta:=BinStrToInt(S);
    WISupport.Update;
  except;
  End;
End;

Procedure   TMemoryInfo.Trace;
Begin
  if ViewMode=vmViewMode then FWindow.Trace;
End;

Procedure   TMemoryInfo.Run;
Begin
  if ViewMode=vmViewMode then FWindow.Run;
End;

Procedure   TMemoryInfo.RunTo;
Begin
  if ViewMode=vmViewMode then FWindow.RunTo;
End;

Function  TMemoryInfo.GetSrcFileName : PChar;
Var
  P : TDeviceParameter;
  S : string;
Begin
  Result:=nil;
  S:=GetName; if Length(S)=0 then S:='Memory';
  P:=FCorpus.Parameters.ParamsByName[S+',SRC'];
  if Not Assigned(P) then Exit;
  S:=P.ValueAsString;
  if Assigned(FCorpus.Owner) then
    S:=SetRelativePath(ExtractFilePath(FCorpus.Owner.ProjectName),S);
  Result:=StrNew(PChar(S));
End;

Function  TMemoryInfo.GetScriptFileName : PChar;
Begin
  Result:=nil;
  if Not Assigned(FCPU) then Exit;
  Result:=StrNew(PChar(SetRelativePath(ProgramPath,FCPU.AsmScript)));
End;

Procedure   TMemoryInfo.Update;
Begin
  FMemory.SetViewTime(TimeCommander.SendedTime,0);
End;

// Получить размер слова памяти
Function  TMemoryInfo.GetMemoryWordSize : integer;
Begin
  Result:=FWordSize;
  if Result=0 then Result:=8;
End;

// Получить максимальный размер инструкции в битах
Function  TMemoryInfo.GetMaxInstructionSize : integer;
Begin
  Result:=8;
  if Not Assigned(FCPU) then Exit;
  if Not Assigned(FCorpus) then Exit;
  Result:=FCPU.GetMaxInstrLength;
  if Result=0 then Result:=8;
End;

Procedure TMemoryInfo.OnPopUp(X,Y : integer);
Var
  M : TPopupMenu;
Begin
  Case FViewer of
    mtMem       : M:=MainForm.PopupMenuWinterMemory;
    mtSrc,mtAsm :
      Begin
        M:=MainForm.PopupMenuWinterDizAsm;
        MainForm.MShowDisasm.Visible:=(FViewer=mtSrc);
      End;
    mtStack     : M:=MainForm.PopupMenuWinterStack;
    else Exit;
  End;
  With M do
    Begin
      PopupComponent:=Pointer(Integer(Self));
      Popup(X,Y);
    End;
End;

Procedure TMemoryInfo.Make;
Begin
  MainForm.Modified:=False;
End;

Function  TMemoryInfo.GetSelf : pointer;
Begin
  Result:=Self;
End;

Procedure TMemoryInfo.OnHelp;
var S : string;
begin
  Case FViewer of
    mtMem   : S:='#Memory';
    mtSrc   : S:='#Source';
    mtAsm   : S:='#Dizassembler';
    mtStack : S:='#Stack';
    mtVars  : S:='#Variables';
    else      S:='';
  end;
  StartHelp(ProgramPath+HelpPath+'Windows\WInterDescribe.htm'+S);
end;

Procedure TMemoryInfo.SetCPU(C : TCPU);
Begin
  if Assigned(C) then
    Begin
      C.Link;
      if Not C.Enabled then Exit;
      try
        if Assigned(FCPU) then FCPU.Unlink;
      except End;
      FCPU:=C;
    End;

  if Not Assigned(FCPU) then Exit;
  if FViewer in [mtAsm,mtSrc] then
    FWordSize:=Max(FCPU.GetCodeMemoryWordSize,1);
  FreeMem(FBuffer);
  if FWordSize and 7 <> 0 then
    Begin
      FWordSizeInByte:=0;
      FMaxInstrSize:=GetMaxInstructionSize;
      GetMem(FBuffer,(FMaxInstrSize div 8)+1);
    End
  else
    Begin
      FWordSizeInByte:=FWordSize div 8;
      FMaxInstrSize:=GetMaxInstructionSize div FWordSize;
      GetMem(FBuffer,FMaxInstrSize+1);
    End;
End;

Procedure   TMemoryInfo.SetWordSize(I : integer);
Begin
  FWordSize:=I;
  WISupport.Update;
End;

Function  TMemoryInfo.GetCPUFromParam : TCPU;
Var P : TDeviceParameter;
Begin
  Result:=nil;
  P:=FCorpus.Parameters.ParamsByType[dptAssembler];
  if Not Assigned(P) then Exit;
  Result:=CPUList.FindCPUByName(P.ValueAsString);
End;

Constructor TMemoryInfo.CreateViewer(aViewerType : TMemoryInfoType; aCorpus : TDLLLinker; aIndex,aWordSize : integer);
Var P : TMemory;
Begin
  Inherited Create;
  FCorpus:=aCorpus; FIndex:=aIndex; FForward:=True;
  FWordSize:=8;

  FViewer:=aViewerType; FWordSize:=aWordSize;

  SetCPU(GetCPUFromParam);
  if FCPU=nil then SetCPU(CPUList.DefaultCPU);
  P:=ValueAsPC; SetPointerValue(P,FPC);
  P:=ValueAsSP; SetPointerValue(P,FSP);

  FMemory:=TDLLLinker(aCorpus).Mems[aIndex];
  if Not Assigned(FMemory) then Abort;
  FMemory.SetViewTime(TimeCommander.SendedTime,0);
End;

Destructor  TMemoryInfo.Destroy;
Var P : TMemory;
Begin
  P:=nil; SetPointerValue(P,FPC);
  P:=nil; SetPointerValue(P,FSP);
  FPC:=nil; FSP:=nil;
//  WindowRefCount(Window);
  FWindow:=nil;
  FMemory:=nil;

//  FreeMem(FBuffer);
  Inherited;
End;

Function    TMemoryInfo.ViewerAsStr : string;
begin
  Case FViewer of
    mtMem   : Result:='Memory';
    mtSrc   : Result:='Source';
    mtAsm   : Result:='Dizassembler';
    mtStack : Result:='Stack';
    mtVars  : Result:='Variables';
    else      Result:='';
  end;
end;

Procedure   TMemoryInfo.SetWindow(I : IWInterWindow);
begin
  FWindow:=I;
  UpdateValue(FPC);
  UpdateValue(FSP);
end;

Function    TMemoryInfo.FindPC : TMemory;
begin
  Result:=TDLLLinker(FCorpus).FindMemory('PC');
  if Result=nil then Result:=FCorpus.FindMemory('IP');
end;

Function    TMemoryInfo.FindSP : TMemory;
begin
  Result:=FCorpus.FindMemory('SP');
end;

Procedure   TMemoryInfo.LoadDesktop(DSK : TSectionStrings; Index : integer);
Var
  P : TMemory;
  CPU : TCPU;
Begin
  if Not Assigned(Self) then Exit;
  if Index=0 then
    DSK.ReadSection('Winter'+ViewerAsStr+IntToStr(FIndex),nil);

  FMemory:=TDLLLinker(FCorpus).Mems[FIndex];
  if Index>0 then
    FViewer  :=TMemoryInfoType(DSK.ReadInteger('MemoryInfoType',Integer(FViewer)));
  FWordSize:=DSK.ReadInteger('WordSize',FWordSize);
  FDelta   :=DSK.ReadInteger('Delta'   ,FDelta);
  if not ShiftKeyDown then P:=FindPC else P:=nil;
  if P=nil then P:=ValueReadDesktop(DSK,'PC');
  if P<>nil then SetPointerValue(P,FPC);
  if not ShiftKeyDown then P:=FindSP else P:=nil;
  if P=nil then P:=ValueReadDesktop(DSK,'SP');
  if P<>nil then SetPointerValue(P,FSP);
  CPU:=CPUReadDesktop(DSK,'CPU',True);
  if CPU<>nil then SetCPU(CPU);
End;

Procedure   TMemoryInfo.SaveDesktop(DSK : TSectionStrings; Index : integer);
Begin
  if Index>0 then
    DSK.WriteString ('Type'             ,'WinterMemoryWindow');

  DSK.WriteInteger('MemoryInfoType',Integer(FViewer));
  DSK.WriteInteger('WordSize',FWordSize);
  DSK.WriteInteger('Delta',FDelta);
  ValueSaveDesktop(FPC,DSK,'PC');
  ValueSaveDesktop(FSP,DSK,'SP');
  CPUSaveDesktop(FCPU,DSK,'CPU');
  if Index>0 then
    Begin
      DSK.WriteString ('Corpus'           ,FCorpus.GetPathAsString);
      DSK.WriteInteger('Index'            ,FIndex);
      DSK.WriteSection('Window'+IntToStr(Index),nil); // Записать секцию под именем
    End
  else
    DSK.WriteSection('Winter'+ViewerAsStr+IntToStr(FIndex),nil); // Записать секцию под именем
End;

Procedure   TMemoryInfo.OnTraceOver;
begin
end;

Procedure TMemoryInfo.GetValuesInfo(var VI : IValuesInfo);
var V : TValuesInfo;
begin
  if not Assigned(FPC) then exit;
  V:=TValuesInfo.Create(FPC.Corpus,vtReg);
  V.CreateList(False,vtBit);
  V.CreateList(False,vtPin);
  VI:=V;
end;

Procedure TMemoryInfo.OnMessage(FileName,Text : PChar; PosY : integer);
begin
  if FViewer=mtSrc then
    MessageWindow.AddTextFileMessage(erError,GetSrcFileName,Text,Point(1,PosY),Session.ModelManager.Time,0)
  else
    MessageWindow.AddEditorMessage(erError,Text,FCorpus.OwnerProjectName,FCorpus.OwnerFileName,FCorpus.OwnerTitle,FCorpus.Bounds.TopLeft,0);
end;

Function    TMemoryInfo.GetMemoriesCount : integer;
var I : integer;
begin
  Result:=0;
  For I:=0 to FCorpus.Mems.Count-1 do
    if TMemory(FCorpus.Mems.List[I]).Options.MemClass=mcMemory then Inc(Result);
end;

Procedure   TMemoryInfo.GetMemory(Index : integer; Var MI : IMemoryInfo);
var I : integer;
begin
  For I:=0 to FCorpus.Mems.Count-1 do
    if TMemory(FCorpus.Mems.List[I]).Options.MemClass=mcMemory then
      begin
        if Index=0 then
          begin
            MI:=TMemoryInfo.CreateViewer(mtMem,FCorpus,I,8);
            exit;
          end;
        Dec(Index);
      end;
  MI:=nil;
end;

Function    TMemoryInfo.GetAttributes : integer;
begin
  Result:=FMemory.MOptions;
end;

Procedure   TMemoryInfo.TraceExt(aTraceType : integer);
begin
  WISupport.TraceExt(Window,aTraceType);
end;

Procedure   TMemoryInfo.MakeFile;
Var
  P,PA : TDeviceParameter;
  CPU  : TCPU;
  S    : string;
Begin
  // Find assembler
  PA:=FCorpus.Parameters.ParamsByType[dptAssembler];
  if Not Assigned(PA) then Exit;
  if PA.Default then Exit;
  S:=PA.ValueAsString;
  CPU:=CPUList.FindCPUByName(S);
  if Not Assigned(CPU) then
    Begin
      MessageDlg(Format(Ph(pherAssemblerNotFound),[S]),Dialogs.mtError,[mbOK],0);
      Exit;
    End;
  // Find sourcse file
  S:=GetName; if Length(S)=0 then S:='Memory';
  P:=FCorpus.Parameters.ParamsByName[S+',SRC'];
  if Not Assigned(P) then Exit;
  if P.Default then Exit;
  S:=P.ValueAsString;
  if Assigned(FCorpus.Owner) then
    S:=SetRelativePath(ExtractFilePath(TSchemeModel(FCorpus.Owner).ProjectName),S);

  // Check modified
  if Window.Modified<>0 then
    Case MessageDlg(Ph(phmfWasModifiedSave),mtConfirmation,mbYesNoCancel,0) of
      mrCancel : exit;
      mrYes :
        begin
          Window.Save;
          if Window.Modified<>0 then
            begin
              MessageDlg(Format(Ph(pherWriteFile),[S]),Dialogs.mtError,[mbOk],0);
              Exit;
            end;
        end;
    end;
  CPU.Assembler(S,nil);

  FCorpus.LoadMemoryFromFile(GetName,ChangeFileExt(S,'.hex'));

  Window.Reload;
  Window.Update;
end;

Procedure   TMemoryInfo.ChangeProperties;
Begin
  FWindow.OnChangeProperties;
End;

Procedure   TMemoryInfo.ShowDisasm;
Begin
  FWindow.ShowDizAsm;
End;

// Элемент Переменная (HLCCAD)
//////////////////////////// TValue ///////////////////////////
// Получить имя
Function TValue.GetName : PChar;
Begin
  Result:=PChar(FMemory.Name);
End;

// Получить адрес (в битах)
Function TValue.GetAddr : integer;
Begin
  Result:=FMemory.BitAddr;
End;

// Получить размер (в битах)
Function TValue.GetSize : integer;
Begin
  Result:=FMemory.BitSize;
End;

// Получить текущее значение (битовая строка)
Function TValue.GetValue : PChar;
Begin
  Result:='0';
{  FMemory.SetViewTime(TimeCommander.SendedTime,0);
  FMemory.ReadBitsStrTraced(0,FMemory.BitSize,PChar(FValue));
  Result:=PChar(FValue);}
End;

// Установить значение
Procedure TValue.SetValue(S : PChar);
Begin
  FMemory.WriteStr(0,FMemory.BitSize,PChar(FValue));
  ClearCorpusMemView(Corpus);
//  FMemory.ClearViewTime;
//  SendAppMessage(cmReDraw,0);
End;

Procedure   TValue.OnPopUp(X,Y : integer);
Begin
  With MainForm.PopupMenuWinterValue do
    Begin
      MainForm.MSetAsPC.Visible:=True;
      MainForm.MSetAsSP.Visible:=True;
      MainForm.MProperties.Visible:=False;
      PopupComponent:=Pointer(Integer(Self));
      Popup(X,Y);
    End;
End;

Function  TValue.GetSelf : pointer;
Begin
  Result:=Self;
End;

Function  TValue.GetType : integer;
begin
  if mcFlag=FMemory.Options.MemClass then Result:=wvtFlag
    else
  if mcBit=FMemory.Options.MemClass then Result:=wvtBit
    else Result:=wvtReg
end;

Function  TValue.WriteBytes(Data: pointer): boolean;
Begin
  FMemory.WriteBits(0,FMemory.BitSize,Data);
  ClearCorpusMemView(Corpus);
//  FMemory.ClearViewTime;
  Result:=True;
End;

Function  TValue.ReadBytes (Data: pointer): boolean;
Begin
  Result:=True;
  FillChar(Data^,(FMemory.BitSize+7) div 8,0);
  if WISupport.Traced then fMemory.SetViewTime(WISupport.fTime,0)
    else
  if ViewMode=vmModeling then
    FMemory.SetViewTime(Session.ModelManager.Time,1)
  else
    FMemory.SetViewTime(TimeCommander.SendedTime,1);
  FMemory.ReadBitsTraced(0,FMemory.BitSize,Data);
End;

Constructor TValue.Create(aMemory : TMemory);
Begin
  Inherited Create;
  FMemory:=aMemory;
  if aMemory.Corpus=nil then
    FMemory:=nil;
  SetLength(FValue,FMemory.BitSize);
End;

Destructor TValue.Destroy;
Begin
  FMemory:=nil;
  inherited;
End;

Function    TValue.GetCorpus : TDLLLinker;
Begin
  Result:=FMemory.Corpus;
End;

// Элемент Переменная Контакт(HLCCAD)
//////////////////////////// TPinValue ///////////////////////////
// Получить имя
Function TPinValue.GetName : PChar;
Begin
  Result:=PChar(FPin.Name);
End;

// Получить адрес (в битах)
Function TPinValue.GetAddr : integer;
Begin
  Result:=0;
End;

// Получить размер (в битах)
Function TPinValue.GetSize : integer;
Begin
  Result:=FPin.Dimension;
End;

Function TPinValue.GetValue : PChar;
Begin
  if ViewMode=vmModeling then
    Result:=(FPin.DirectValue)
  else
    begin
      FPin.OutputStateHistory.GoToTime(Session.ModelManager.Time);
      Result:=PChar(FPin.OutputStateHistory.GetCurrentValue);
    end;
End;

// Установить значение
Procedure TPinValue.SetValue(S : PChar);
Begin
  HLCCADInterfaceObj.SetContactValue(FPin,S);
End;

Procedure   TPinValue.OnPopUp(X,Y : integer);
Begin
End;

Function  TPinValue.GetSelf : pointer;
Begin
  Result:=Self;
End;

Function  TPinValue.GetType : integer;
begin
  Result:=wvtPin;
end;

Function  TPinValue.WriteBytes(Data: pointer): boolean;
var
  S : string;
  I : integer;
Begin
  Result:=FPin.ContactType in [ctOut,ctBI];
  if not Result then exit; 
  I:=(FPin.Dimension+7) div 8;
  SetLength(S,I+1);
  Move(Data^,S[1],I);
  S[I+1]:=Char(FPin.Dimension mod 8);
  UnpackBinStr(S);
  HLCCADInterfaceObj.SetContactValue(FPin,PChar(S));
  Result:=True;
End;

Function  TPinValue.ReadBytes (Data: pointer): boolean;
var
  S : string;
  H : TBaseHistory;
Begin
  Result:=True;
  if WISupport.Traced then
    begin
      H:=FPin.OutputStateHistory;
      if H=nil then H:=FPin.LineStateHistory;
      H.GoToTime(WISupport.Time);
      S:=H.GetCurrentValue;
    end else
  if ViewMode=vmModeling then
    S:=FPin.DirectValue
  else
    begin
      H:=FPin.OutputStateHistory;
      if H=nil then H:=FPin.LineStateHistory;
      H.GoToTime(TimeCommander.SendedTime);
      S:=H.GetCurrentValue;
    end;
  PackBinStr(S);
  Delete(S,Length(S),1);
  Move(S[1],Data^,Length(S));
End;

Constructor TPinValue.Create(aPin : TContactModel);
Begin
  Inherited Create;
  FPin:=aPin;
End;

Function    TPinValue.GetCorpus : TDLLLinker;
Begin
  Result:=Pointer(FPin.CorpusModel);
End;

// Элемент Список переменных (HLCCAD)
//////////////////////// TValuesInfo ///////////////////////
// Получить количество переменных
Function  TValuesInfo.GetCount : integer;
Begin
  Result:=FList.Count;
End;
// Получить переменую
//   Index  - номер переменной
Procedure TValuesInfo.GetValue(Index : integer; Var P : IValue);
Begin
  P:=IValue(FList.Items[Index]);
End;
// Обновить
//   Вызывать из окна при вызове метода IWinterWinow.Update;
Procedure TValuesInfo.Update;
Begin
End;

Procedure TValuesInfo.OnPopUp(X,Y : integer); stdcall;
Begin
  With MainForm.PopupMenuWinterValue do
    Begin
      MainForm.MSetAsPC.Visible:=False;
      MainForm.MSetAsSP.Visible:=False;
      MainForm.MProperties.Visible:=True;
      MainForm.MValueOpenscheme.Visible:=False;
      PopupComponent:=Pointer(Integer(Self));
      Popup(X,Y);
    End;
End;

Function  TValuesInfo.GetSelf : pointer;
Begin
  Result:=Self;
End;

Procedure TValuesInfo.OnHelp;
var S : string;
begin
  Case FType of
    vtBit : S:='#Bits';
    vtPin : S:='#Pins';
    else S:='#Registers';
  end;
  StartHelp(ProgramPath+HelpPath+'Windows\WInterDescribe.htm'+S);
end;

///// My methods //////
Constructor TValuesInfo.Create(aCorpus : TDLLLinker; aType : TValueType);
Begin
  Inherited Create;
  FCorpus:=aCorpus;
  FList:=TInterfaceList.Create;
  FType:=aType;
  CreateList(True,FType);
End;

Destructor TValuesInfo.Destroy;
var
  I : integer;
//  P : TObject;
Begin
  For I:=0 to FList.Count-1 do
    begin
//      P:=IValue(FList.Items[I]).GetSelf;
        FList.Items[I]:=nil;
    end;
  FList.Free;
//  FreePublicList(FList{$IFDEF DInfo},Self{$ENDIF});
  FWindow:=nil;
  inherited;
End;

Procedure   TValuesInfo.CreateList;
Var
  I : integer;
  V : TMemory;
  VI : TValue;
  PI : TPinValue;
  IV : IValue;
Begin
  if Clear then FList.Clear;
  if aType in [vtReg,vtBit] then
    For I:=0 to FCorpus.Mems.Count-1 do
      begin
        V:=FCorpus.Mems.List[I];
        Case aType of
          vtReg : if not (V.Options.MemClass in [mcRegister,mcFlag]) then Continue;
          vtBit : if mcBit<>V.Options.MemClass then Continue;
        end;

        VI:=Touch(TValue.Create(V){$IFDEF DInfo},nil{$ENDIF});
        IV:=VI;
        FList.Add(IV);
        IV:=nil;
      End;
  if aType in [vtReg,vtBit] then
    For I:=0 to FCorpus.Contacts.Count-1 do
      begin
        PI:=Touch(TPinValue.Create(FCorpus.Contacts.List[I]));
        IV:=PI;
        FList.Add(IV);
        IV:=nil;
      end;
End;

Function    TValuesInfo.ViewerAsStr : string;
begin
  Case FType of
    vtBit : Result:='Bit';
    vtPin : Result:='Pin';
    else Result:='Reg';
  end;
end;

Procedure   TValuesInfo.LoadDesktop(DSK : TSectionStrings; Index : integer);
var I : integer;
Begin
  if Not Assigned(Self) then Exit;
  if Index=0 then DSK.ReadSection('Winter'+ViewerAsStr,nil)
    else
      begin
        // Old version
        if DSK.Section.IndexOfName('RegBit')>=0 then
          begin
            if DSK.ReadBoolean('RegBit',True) then FType:=vtReg else FType:=vtBit;
          end
        else
          FType:=TValueType(DSK.ReadInteger('Type',Integer(FType)));
      end;
  CreateList(True,FType);
End;

Procedure   TValuesInfo.SaveDesktop(DSK : TSectionStrings; Index : integer);
Begin
  if Index>0 then
    DSK.WriteString ('Type'             ,'WinterValuesWindow');

  if Index>0 then
    Begin
      DSK.WriteString ('Corpus',FCorpus.GetPathAsString);
      DSK.WriteInteger('Type',Integer(FType));
      DSK.WriteSection('Window'+IntToStr(Index),nil); // Записать секцию под именем
    End
  else
    DSK.WriteSection('Winter'+ViewerAsStr,nil); // Записать секцию под именем
End;

Procedure   TValuesInfo.ChangeProperties;
Begin
  WISupport.OnChangeProperties(Self);
End;

//////////////////// TDebugWindowInfo ////////////////////
Constructor TDebugWindowInfo.Create(Var aWindow : IWInterWindow; aTraceMode : TTraceType);
begin
  inherited Create;
  FWindow:=aWindow;
  FTraceMode:=aTraceMode;
end;

Destructor  TDebugWindowInfo.Destroy;
begin
  FWindow:=nil;
  inherited;
end;

//////////////////////// TWinterSupport ///////////////////////
Function    TWinterSupport.AddDebugInfo(Var aWindow : IWInterWindow; aTraceMode : TTraceType) : TDebugWindowInfo;
begin
  Result:=FindDebugInfo(aWindow);
  if Result=nil then Result:=TDebugWindowInfo.Create(aWindow,aTraceMode)
    else Result.TraceMode:=aTraceMode;
end;

Function    TWinterSupport.FindDebugInfo(Var aWindow : IWInterWindow) : TDebugWindowInfo;
var I : integer;
begin
  For I:=0 to FDebugInfo.Count-1 do
    begin
      Result:=FDebugInfo.List[I];
      if Result.Window=aWindow then exit;
    end;
  Result:=nil;
end;

// Enable edit
//   Result=0 - нельзя редактировать
Function  TWinterSupport.GetEnableEdit : byte;
Begin
  if Session.EnableEdit then Result:=1
    else Result:=0;
End;
// Window type
//  Result=0 - внутри одного окна, иначе отдельное
Function  TWinterSupport.GetWindowType : byte;
Begin
  Result:=Byte(Options.CompactWindowType);
End;
// Application Handle
Function  TWinterSupport.GetAppHandle : HWND;
Begin
  Result:=Application.Handle;
End;

// Set handlers
Procedure TWinterSupport.SetOnDeactivate(E : TNotifyEvent);
Begin
  Application.OnDeactivate:=E;
End;

Procedure TWinterSupport.SetOnActiveControlChange(E : TNotifyEvent);
Begin
  Screen.OnActiveControlChange:=E;
End;

Function  TWinterSupport.GetActiveControl : integer;
Begin
  Result:=Integer(Screen.ActiveControl);
End;

Procedure TWinterSupport.FreePChar(P : PChar);
Begin
  StrDispose(P);
End;

Function  TWinterSupport.Trace(P : IWinterWindow) : integer; stdcall;
Var
  C     : TDLLLinker;
  T,TT  : comp;
  M     : TMemoryInfo;
  I     : integer;
Begin
  TraceExt(P,Integer(ttTrace)); Result:=1;
  exit;
  
  Result:=0;
  if FLock then exit;
  FLock:=True;
  try
    if ViewMode<>vmViewMode then exit;
    M:=GetMemoryInfo(P);
    if Not Assigned(M) then Exit;
    if Not Assigned(M.FPC) then Exit;
    C:=M.FPC.Corpus;
    if Not (C is TDLLLinker) then Exit;
    T:=TimeCommander.SendedTime;
    FTraced:=True;
    try
      Modeling.StopModeling:=False;
      SetViewMode(vmModeling);

      I:=0;
      While T<TimeCommander.TN.MaxTime do
        Begin
          if I>0 then Dec(I)
            else
              begin
                I:=256;
                TimeCommander.SendedTime:=T;
                Application.ProcessMessages;
                if Modeling.StopModeling then exit;
              end;
          TT:=C.NextStoping(T);
          if TT>T then
            begin
              FTime:=TT;
              if Options.UpdateAlways then
                TimeCommander.SendedTime:=TT;
              if P.IsStoping<>0 then
                begin
                  TimeCommander.SendedTime:=TT;
                  Exit;
                end;
            end else break;
          T:=TT;
        End;
    finally
      FTraced:=False;
      Modeling.StopModeling:=False;
      SetViewMode(vmViewMode);
    end;
    if ContinueRun then Result:=1;
  finally
    FLock:=False;
  end;
End;

Function  TWinterSupport.TraceExt(P : IWinterWindow; aTraceType : integer) : integer;
var
  aCounter,aIndex,I  : integer;
  C       : TDLLLinker;
  M       : TMemoryInfo;
  T       : TTime;
  aTrace  : TTraceType;
  IT      : TInstrType;
  ISO,ISU : TInstrSet;
  aFirst  : boolean;
begin
  Result:=0;
  if FLock then exit;
  FLock:=True;
  try
    if ViewMode<>vmViewMode then exit;
    M:=GetMemoryInfo(P);
    if Not Assigned(M) then Exit;
    if Not Assigned(M.FPC) then Exit;
    C:=M.FPC.Corpus;
    if Not (C is TDLLLinker) then Exit;
    T:=TimeCommander.SendedTime;
    FTraced:=True;
    try
      Modeling.StopModeling:=False;
      SetViewMode(vmModeling);

      if M.FForward then begin ISO:=CCallInstrs; ISU:=CRetInstrs; end
        else begin ISO:=CRetInstrs; ISU:=CCallInstrs; end;

      I:=256; aTrace:=TTraceType(aTraceType);
      aIndex:=C.FindStoping(T);
      if M.FForward then
        if aIndex>=0 then Inc(aIndex);
      if (aIndex>=0) and (aIndex<=C.FStopList.Count-1) then
        begin
          if aTrace=ttTraceUntilReturn then aCounter:=1 else aCounter:=0;
          aFirst:=not M.FForward;
          While aIndex>=0 do
            begin
              FTime:=C.FStopList.Comps[aIndex];
              if Options.UpdateAlways then TimeCommander.SendedTime:=FTime
                else
                  if I>0 then Dec(I) else begin I:=1024; TimeCommander.SendedTime:=T; Application.ProcessMessages; if Modeling.StopModeling then exit; end;
              Case aTrace of
                ttTrace : Break;
                ttTraceOver :
                  if TInstrType(C.FInstrList[aIndex]) in ISO then
                    begin
                      if M.FForward then Dec(aIndex) else Inc(aIndex);
                      aTrace:=ttTraceUntilReturn;
                    end
                  else break;
                ttTraceUntilReturn :
                  begin
                    IT:=TInstrType(C.FInstrList[aIndex]);
                    if IT in ISO then Inc(aCounter);
                    if IT in ISU then
                      begin
                        Dec(aCounter);
                        if aCounter<1 then Break;
                      end;
                  end;
                else
                  if not aFirst then
                    if P.IsStoping=1 then
                      begin
                        if not M.FForward then Inc(aIndex);
                        Break;
                      end;
              end;
              if not aFirst then
                if P.IsStoping=1 then
                  begin
                    if not M.FForward then Inc(aIndex);
                    Break;
                  end;
              aFirst:=False;
              if M.FForward then Inc(aIndex)
                else Dec(aIndex);
              if aIndex>C.FStopList.Count-1 then aIndex:=-1;
            end;
          if not M.FForward then Dec(aIndex);
          if aIndex<0 then aIndex:=0;
          if (aIndex>=0) and (aIndex<C.FStopList.Count) then
            begin
              FTime:=C.FStopList.Comps[aIndex];
              TimeCommander.SendedTime:=FTime;
              Exit;
            end;
        end;
    finally
      FTraced:=False;
      Modeling.StopModeling:=False;
      SetViewMode(vmViewMode);
    end;
    if Not M.FForward then exit;
    TWinterModelingStopItem.Create(GetCorpus(P),P,TTraceType(aTraceType));
    if ContinueRun then Result:=1;
  finally
    FLock:=False;
  end;
end;

Procedure TWinterSupport.UpdateFromWinter;
Begin
  SendAppMessage(cmRedraw,0);
End;

Procedure TWinterSupport.OpenHelp(FileName : PChar);
Begin
End;

Procedure TWinterSupport.Update;
Var I : integer;
Begin
  For I:=0 to FWindows.Count-1 do IWinterWindow(FWindows[I]).Update;
End;

Procedure TWinterSupport.OpenWinterWindowWithMemory(aType : TMemoryInfoType; DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index,WordSize : integer);
{$IFNDEF NoMemory}
Var
  M : TMemoryInfo;
  S : string;
  P : IWinterWindow;
{$ENDIF}
Begin
  {$IFNDEF NoMemory}
  if Not Assigned(Corpus) then Exit;
  M:=TMemoryInfo.CreateViewer(aType,Corpus,Index,WordSize);
  M._AddRef;
  try
    if DSK=nil then DSK:=Corpus.ModelingStates;
    if Assigned(DSK) then
      try M.LoadDesktop(DSK,NIndex); S:=DSK.ReadStrings.Text; except End
    else
      Begin M.FViewer:=aType; S:=''; End;
    M.UpdateValue(M.FPC); M.UpdateValue(M.FSP);

    Case aType of
      mtMem   : if Assigned(ECreateMemoryWindow   ) then ECreateMemoryWindow(M,PChar(S),P);
      mtStack : if Assigned(ECreateStackWindow    ) then ECreateStackWindow(M,PChar(S),P);
      mtSrc   : if Assigned(ECreateSrcWindow      ) then ECreateSrcWindow(M,PChar(S),P);
      mtAsm   : if Assigned(ECreateDebugWindow    ) then ECreateDebugWindow(M,PChar(S),P);
      mtVars  : if Assigned(ECreateVariablesWindow) then ECreateVariablesWindow(M,PChar(S),P);
      else Exit;
    End;
    if P=nil then Abort;
    P._AddRef;
    M.Window:=P;
    AddWindow(P);
    P.Update;
  finally
    M._Release;
  End;
  {$ENDIF}
End;

Procedure TWinterSupport.OpenWinterMemoryWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index,WordSize : integer);
Begin
  {$IFNDEF NoMemory}
  OpenWinterWindowWithMemory(mtMem,DSK,NIndex,Corpus,Index,WordSize);
  {$ENDIF}
End;

Procedure TWinterSupport.OpenWinterStackWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
Begin
  {$IFDEF IEESD2000}
  OpenWinterWindowWithMemory(mtStack,DSK,NIndex,Corpus,Index,8);
  {$ENDIF}
End;

Procedure TWinterSupport.OpenWinterSrcWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
Begin
  {$IFDEF IEESD2000}
  OpenWinterWindowWithMemory(mtSrc,DSK,NIndex,Corpus,Index,8);
  {$ENDIF}
End;

Procedure TWinterSupport.OpenWinterDebugWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
Begin
  {$IFDEF IEESD2000}
  OpenWinterWindowWithMemory(mtAsm,DSK,NIndex,Corpus,Index,8);
  {$ENDIF}
End;

Procedure TWinterSupport.OpenWinterVariablesWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; Index : integer);
Begin
  OpenWinterWindowWithMemory(mtVars,DSK,NIndex,Corpus,Index,8);
End;

Procedure TWinterSupport.OpenWinterWindowWithValue(aType : integer; DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker; VType : TValueType);
{$IFNDEF NoValues}
Var
  V : TValuesInfo;
  S : string;
  P : IWinterWindow;
{$ENDIF}
Begin
  {$IFNDEF NoValues}
  if Not Assigned(Corpus) then Exit;
  V:=TValuesInfo.Create(Corpus,VType);
  V._AddRef;
  try
    if V.GetCount=0 then raise Exception.Create(Ph(pherListIsEpty));
    if DSK=nil then DSK:=Corpus.ModelingStates;
    if Assigned(DSK) then
      try V.LoadDesktop(DSK,NIndex); S:=DSK.ReadStrings.Text; except End
    else S:='';
    Case aType of
      0 : if Assigned(ECreateValuesWindow) then ECreateValuesWindow(V,PChar(S),P);
      1 : if Assigned(ECreateBitsWindow  ) then ECreateBitsWindow(V,PChar(S),P);
      else Exit;
    End;
    if Not Assigned(P) then Abort;
    P._AddRef;
    V.FWIndow:=P;
    AddWindow(P);
  finally
    V._Release; 
  End;
  {$ENDIF}
End;

Procedure TWinterSupport.OpenWinterValuesWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker);
Begin
  OpenWinterWindowWithValue(0,DSK,NIndex,Corpus,vtReg);
End;

Procedure TWinterSupport.OpenWinterBitsWindow(DSK : TSectionStrings; NIndex : integer; Corpus : TDLLLinker);
Begin
  OpenWinterWindowWithValue(1,DSK,NIndex,Corpus,vtBit);
End;

Procedure TWinterSupport.AddWindow(P : IWinterWindow);
var
//  W : TFormControlWInter;
  FCI      : IFormControl;
Begin
  if Not Assigned(P) then Exit;
  P.QueryInterface(GID_IFormControl,FCI);
  if Assigned(FCI) then RegisterIForm(FCI);

  FWindows.Add(P);
  P.Update;
End;

// Closing window
Procedure TWinterSupport.ClosingWindow(P : IWinterWindow);
Var
  C   : TDLLLinker;
  FCI : IFormControl;
Begin
  if Not Assigned(P) then Exit;

  P.QueryInterface(GID_IFormControl,FCI);
  UnRegisterForm(FCI);

  C:=TDLLLinker(GetCorpus(P));

  if Assigned(C) then
    begin
      SaveDesktop(P,C.ModelingStates,0);
      C.DelWindow(Pointer(P));
    end;

  FWindows.Remove(P);
End;

Constructor TWinterSupport.Create;
Begin
  Inherited Create;
  if Not Assigned(EInitWinter) then Abort;
  FWindows:=TInterfaceList.Create;
  EInitWinter(Self);
  Application.HookMainWindow(HandleEvent);
  WISupport:=Self;
  Dispatcher.AddMessageHandler(TimeChanged, cmDrawTime);
  LoadPhrase;
End;

Destructor TWinterSupport.Destroy;
Begin
  if Assigned(EDoneWinter) then EDoneWinter;
  Dispatcher.DelHandler(TimeChanged);
  Application.UnHookMainWindow(HandleEvent);
  FWindows.Free;
  WISupport:=nil;
  Inherited;
End;

Function    TWinterSupport.GetMemoryInfo(P : IWinterWindow) : TMemoryInfo;
Var
  IM : IMemoryInfo;
Begin
  P.GetMemoryInfo(IM);
  if Assigned(IM) then Begin IM._AddRef; Result:=IM.GetSelf; End
    else Result:=nil;
End;

Procedure   TWinterSupport.OnChangeProperties(Values : IValuesInfo);
Var
  I : integer;
  P : IWinterWindow;
  IV : IValuesInfo;
Begin
  For I:=0 to FWindows.Count-1 do
    Begin
      P:=IWinterWindow(FWindows[I]);
      P.GetValuesInfo(IV); if Assigned(IV) then IV._AddRef;
      if IV=Values then
        Begin
          P.OnChangeProperties;
          Exit;
        End;
      IV:=nil;
    End;
  P:=nil;
End;

Procedure   TWinterSupport.ClearMemSrcView(P : IWinterWindow);
Var
  IM : IMemoryInfo;
  M  : TMemoryInfo;
  IV : IValuesInfo;
Begin
  if Not Assigned(P) then Exit;
  P.GetMemoryInfo(IM); if Assigned(IM) then IM._AddRef;
  if Assigned(IM) then
    Begin
      M:=IM.GetSelf;
      M.FCorpus.ClearMemSrcView;
      if Assigned(M.FPC) then
        M.FPC.Corpus.ClearMemSrcView;
      Exit;
    End;
  P.GetValuesInfo(IV); if Assigned(IV) then IV._AddRef;
  if Assigned(IV) then
    Begin
      TValuesInfo(IV.GetSelf).FCorpus.ClearMemSrcView;
    End;
End;

Procedure   TWinterSupport.LoadDesktop(P : IWinterWindow; DSK : TSectionStrings; Index : integer);
Var
  IM : IMemoryInfo;
  IV : IValuesInfo;
Begin
  if Not Assigned(P) then Exit;
  P.GetMemoryInfo(IM); if Assigned(IM) then IM._AddRef;
  if Assigned(IM) then TMemoryInfo(IM.GetSelf).LoadDesktop(DSK,Index)
    else
      Begin
        P.GetValuesInfo(IV); if Assigned(IV) then IV._AddRef;
        if Assigned(IV) then TValuesInfo(IV.GetSelf).LoadDesktop(DSK,Index)
          else Exit;
      End;
  P.LoadDesktop(PChar(DSK.ReadStrings.Text));
End;                                   

Procedure   TWinterSupport.SaveDesktop(P : IWinterWindow; DSK : TSectionStrings; Index : integer);
Var
  IM : IMemoryInfo;
  IV : IValuesInfo;
  S  : TStringList;
Begin
  if Not Assigned(P) then Exit;
  DSK.Clear;
  S:=TStringList.Create;
  try
    S.Text:=P.SaveDesktop;
    DSK.WriteStrings(S);
  finally
    S.Free;
  End;
  P.GetMemoryInfo(IM); if Assigned(IM) then IM._AddRef;
  if Assigned(IM) then TMemoryInfo(IM.GetSelf).SaveDesktop(DSK,Index)
    else
      Begin
        P.GetValuesInfo(IV); if Assigned(IV) then IV._AddRef;
        if Assigned(IV) then TValuesInfo(IV.GetSelf).SaveDesktop(DSK,Index);
      End;
End;

Function  TWinterSupport.TimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
Begin
  Result:=False;
//  Update;
End;

Procedure   TWinterSupport.LoadPhrase;
begin
  if Assigned(ESetLanguageProc) then ESetLanguageProc(PChar(MainForm.LNGName));
end;

Function    TWinterSupport.HandleEvent(var Message: TMessage) : boolean;
Var I : integer;
  Procedure aSaveDesktop;
  Var I : integer;
  Begin
    For I:=0 to FWindows.Count-1 do
      Begin
        Message.Result:=Message.Result+1;
        SaveDesktop(IWinterWindow(FWindows[I]),TSectionStrings(Message.WParam),Message.Result);
      End;
  End;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReDraw         : Update;
    cmReloadPhrase   : LoadPhrase;
    cmSaveAll_Editor :
      For I:=0 to FWindows.Count-1 do IWinterWindow(FWindows[I]).Save;
    cmIsAllSave :
      For I:=0 to FWindows.Count-1 do
        Begin
          Result:=IWinterWindow(FWindows[I]).Modified<>0;
          if Result then Message.Result:=1;
          if Result then Exit;
        End;
    cmSaveModelingDesktop : aSaveDesktop;
    cmTimeChanging : Update;
    cmCloseModelingWindows:
      For I:=FWindows.Count-1 downto 0 do IWinterWindow(FWindows[I]).Close;
//    cmCloseModeling : Free;
  end;
end;

Function    TWinterSupport.GetCorpus(P : IWinterWindow) : TDLLLinker;
Var
  IV : IValuesInfo;
  IM : IMemoryInfo;
Begin
  Result:=nil;
  if Not Assigned(P) then Exit;
  P.GetMemoryInfo(IM); if Assigned(IM) then IM._AddRef;
  if Assigned(IM) then Result:=TMemoryInfo(IM.GetSelf).FCorpus
    else
      Begin
        P.GetValuesInfo(IV); if Assigned(IV) then IV._AddRef;
        if Assigned(IV) then Result:=TValuesInfo(IV.GetSelf).FCorpus;
      End;
End;

////////////////////  ////////////////////
Const
  WinterDLL : integer = 0;

Procedure _InitWinter;
Begin
  try
//    WinterDLL:=LoadLibrary(PChar(ExtractFilePath(ParamStr(0))+'\Winter.dll'));
    WinterDLL:=LoadLibrary('WInter.dll');
    if WinterDLL=0 then Exit;
    @EInitWinter           :=GetProcAddress(WinterDLL,'InitWinter');
    @EDoneWinter           :=GetProcAddress(WinterDLL,'DoneWinter');
    @ECreateMemoryWindow   :=GetProcAddress(WinterDLL,'CreateMemoryWindow');
    @ECreateStackWindow    :=GetProcAddress(WinterDLL,'CreateStackWindow');
    @ECreateSrcWindow      :=GetProcAddress(WinterDLL,'CreateSrcWindow');
    @ECreateDebugWindow    :=GetProcAddress(WinterDLL,'CreateDebugWindow');
    @ECreateVariablesWindow:=GetProcAddress(WinterDLL,'CreateVariablesWindow');
    @ECreateValuesWindow   :=GetProcAddress(WinterDLL,'CreateValuesWindow');
    @ECreateBitsWindow     :=GetProcAddress(WinterDLL,'CreateBitsWindow');
    @ESetLanguageProc      :=GetProcAddress(WinterDLL,'SetLanguage');
  except
  End;
End;

Procedure _DoneWinter;
Begin
  try if WinterDLL<>0 then FreeLibrary(WinterDLL);
  except
  End;
End;

Initialization
  _InitWinter;
Finalization
  _DoneWinter;
{$ENDIF}
{$ENDIF}
end.
