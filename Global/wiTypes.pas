unit wiTypes;

interface

Uses
  Controls, Classes, Windows,
  IntTypesExt;

Type
  TTraceType = (ttTrace,ttTraceOver,ttTraceUntilReturn,ttRun,ttNone,ttEmpty);

Const
  wvtReg  =   0;
  wvtBit  =   1;
  wvtFlag =   2;
  wvtPin  =   3;

  wvtMem  = 100;

Const
  IID_IMemory        = '{ECDEB68F-FFD4-450D-9784-977B83C11E5C}';
  GID_IMemory        : TGUID = IID_IMemory;
  IID_IValue         = '{C30C5B4A-BD34-4439-86EC-8F22E640DB7B}';
  GID_IValue         : TGUID = IID_IValue;
  IID_IMemoryInfo    = '{7E4B3FAC-23C6-47F7-92BA-3158D9D0B51A}';
  GID_IMemoryInfo    : TGUID = IID_IMemoryInfo;
  IID_IValueInfo     = '{372BCC5D-F7B0-4AD3-8C35-699AD8CAE472}';
  GID_IValueInfo     : TGUID = IID_IValueInfo;
  IID_IProcessorInfo = '{946D6715-19B7-4DD9-BFEA-F161F3AA7B20}';
  GID_IProcessorInfo : TGUID = IID_IProcessorInfo;
  IID_ISimulatorInfo = '{20E937B8-5945-45F3-B757-34F4148A0C53}';
  GID_ISimulatorInfo : TGUID = IID_ISimulatorInfo;

Type
{$IFNDEF NewWInter}
  IValuesInfo = interface;

  // Элемент Память (HLCCAD)
  IMemoryInfo = interface(IUnknown)
    ['{7E4B3FAC-23C6-47F7-92BA-3158D9D0B51A}']

    // Получить имя элемента памяти и имя памяти
    Function  GetName : PChar;                                                      stdcall;
    // Получить объём памяти
    Function  GetSize : integer;                                                    stdcall;
    // Читать данные
    //   Addr   - адрес первого бита (в битах)
    //   Count  - количество в битах
    //   Result - битовая строка '01001001'
    Function  Read (Addr, Count : integer) : PChar;                                 stdcall;
    // Писать данные (как OnRead)
    Procedure Write(Addr : integer; Value: PChar);                                  stdcall;

    // Получить размер инструкции в байтах
    //   Addr - адрес в байтах
    Function  GetInstrSize(Addr : integer) : integer;                               stdcall;
    // Дизассемблировать
    //   Addr      - адрес в байтах
    //   AsmLine   - дизассемблированная команда
    Procedure DisAsm(Addr : integer; var AsmLine:PChar);                            stdcall;
    // Указатель команд
    //   PC = -1 - указатель отсутствует
    Function  GetPC : integer;                                                      stdcall;
    Procedure SetPC(i : integer);                                                   stdcall;
    // Указатель команд
    //   SP = -1 - указатель отсутствует
    Function  GetSP : integer;                                                      stdcall;
    Procedure SetSP(i : integer);                                                   stdcall;

    Function  GetSrcFileName : PChar;                                               stdcall;
    Function  GetScriptFileName : PChar;                                            stdcall;

    // Обновить
    //   Вызывать из окна при вызове метода IWinterWinow.Update;
    Procedure Update;                                                               stdcall;

    // Получить размер слова памяти в битах
    Function  GetMemoryWordSize : integer;                                          stdcall;
    // Получить максимальный размер инструкции в битах
    Function  GetMaxInstructionSize : integer;                                      stdcall;

    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer);                                               stdcall;

    // Пересобрать проект
    Procedure Make;                                                                 stdcall;

    // Доступ по битам
    // Addr - битовый адрес
    // Size - размер в битах
    Function  WriteBytes(Addr : integer; Data: pointer; Size : integer): boolean;   stdcall;
    Function  ReadBytes (Addr : integer; Data: pointer; Size : integer): boolean;   stdcall;

    Function  GetSelf : pointer;                                                    stdcall;

    Procedure OnHelp;                                                               stdcall;
    Procedure OnTraceOver;                                                          stdcall;

    Procedure GetValuesInfo(var VI : IValuesInfo);                                  stdcall;
    Procedure OnMessage(FileName,Text : PChar; PosY : integer);                     stdcall;
    Function  GetMemoriesCount : integer;                                           stdcall;
    Procedure GetMemory(Index : integer; Var MI : IMemoryInfo);                     stdcall;
    Function  GetAttributes : integer;                                              stdcall;
  End;

  // Элемент Переменная (HLCCAD)
  IValue = interface(IUnknown)
    ['{372BCC5D-F7B0-4AD3-8C35-699AD8CAE472}']
    // Получить имя
    Function GetName : PChar; stdcall;
    // Получить адрес (в битах)
    Function GetAddr : integer; stdcall;
    // Получить размер (в битах)
    Function GetSize : integer; stdcall;
    // Получить текущее значение (битовая строка)
    Function GetValue : PChar; stdcall;
    // Установить значение
    Procedure SetValue(S : PChar); stdcall;
    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer); stdcall;

    // Доступ по байтам
    Function  WriteBytes(Data: pointer): boolean; stdcall;
    Function  ReadBytes (Data: pointer): boolean; stdcall;

    Function  GetSelf : pointer;                                                    stdcall;

    Function  GetType : integer;                                                    stdcall;
  End;

  IValueInfo = IValue;

  // Элемент Список переменных (HLCCAD)
  IValuesInfo = interface(IUnknown)
    // Получить количество переменных
    Function  GetCount : integer;                                                   stdcall;
    // Получить переменную
    //   Index  - номер переменной
    Procedure GetValue(Index : integer; Var P : IValue);                            stdcall;
    // Обновить
    //   Вызывать из окна при вызове метода IWinterWinow.Update;
    Procedure Update;                                                               stdcall;
    // Обработка событий от мыши
    Procedure OnPopUp(X,Y : integer);                                               stdcall;

    Function  GetSelf : pointer;                                                    stdcall;

    Procedure OnHelp;                                                               stdcall;
  End;

  // Окно Winter (Winter)
  IWInterWindow = interface(IUnknown)
    // Обновить окно
    Procedure Update;                                                               stdcall;
    // Зыкрыть окно
    Procedure Close;                                                                stdcall;
    // Методы сохранения текущего состояния и восстановления
    // Формат состояния
    //   Текстовые строки разделённые "#13#10"
    //   Каждая строка:  "Имя переменной=Значение"
    Procedure LoadDesktop(State : PChar);                                           stdcall;
    Function  SaveDesktop : PChar;                                                  stdcall;
    // Сохранить всё
    Procedure Save;                                                                 stdcall;
    // Были ли изменения
    //   Result=0 - не было
    Function Modified : byte;                                                       stdcall;
    // Нужно ли остановить моделирование
    //   Result=0 - нет
    Function  IsStoping : integer;                                                  stdcall;

    Procedure GetMemoryInfo(Var P : IMemoryInfo);                                   stdcall;
    Procedure GetValuesInfo(Var P : IValuesInfo);                                   stdcall;

    // Изменение настроек
    Procedure OnChangeProperties;                                                   stdcall;
    Procedure ShowDizAsm;                                                           stdcall;

    Procedure Trace;                                                                stdcall;
    Procedure Run;                                                                  stdcall;
    Procedure RunTo;                                                                stdcall;

    Procedure Reload;                                                               stdcall;
  End;

  // Системные установки (HLCCAD)
  ISystemSettings = interface(IUnknown)
    // Enable edit
    //   Result=0 - нельзя редактировать
    Function  GetEnableEdit : byte;                                                 stdcall;
    // Window type
    //  Result=0 - внутри одного окна, иначе отдельное
    Function  GetWindowType : byte;                                                 stdcall;
    // Application Handle
    Function  GetAppHandle : HWND;                                                  stdcall;
    // Closing window
    Procedure ClosingWindow(P : IWinterWindow);                                     stdcall;

    // Set handlers
    Procedure SetOnDeactivate(E : TNotifyEvent);                                    stdcall;
    Procedure SetOnActiveControlChange(E : TNotifyEvent);                           stdcall;
    Function  GetActiveControl : integer;                                           stdcall;

    Procedure FreePChar(P : PChar);                                                 stdcall;
    Function  Trace(P : IWinterWindow) : integer;                                   stdcall;
    // Update windows
    Procedure UpdateFromWinter;                                                     stdcall;

    Procedure OpenHelp(FileName : PChar);                                           stdcall;
    Function  TraceExt(P : IWinterWindow; aTraceType : integer) : integer;          stdcall;
  End;
{$ELSE}
  CSimulationType = 0..1000;

  // Элемент Переменная (адресация и размеры в битах!!!)
  IValue = interface(IUnknown)
    ['{C30C5B4A-BD34-4439-86EC-8F22E640DB7B}']
    // Получить имя
    function    ivalGetName : PChar; stdcall;
    // Тип wvtXXX
    function    ivalGetType : integer; stdcall;
    // Получить адрес
    function    ivalGetAddr : integer; stdcall;
    // Получить размер
    function    ivalGetSize : integer; stdcall;
    // Доступ к содержимому
    function    ivalWrite(Data: pointer): HResult; stdcall;
    function    ivalRead (Data: pointer): HResult; stdcall;
    // Получить путь к элементу
    function    ivalGetPath : PChar; stdcall;
  end;

  // Элемент Память (адресация и размеры в битах!!!)
  IMemory = interface(IUnknown)
    ['{ECDEB68F-FFD4-450D-9784-977B83C11E5C}']
    // Получить имя элемента памяти и имя памяти
    function    imemGetName : PChar; stdcall;
    // Получить объём памяти
    function    imemGetSize : integer; stdcall;
    // Обновить
    procedure   imemUpdate; stdcall;
    // Атрибуты памяти
    function    imemGetAttributes : integer; stdcall;
    // Получить размер слова памяти
    function    imemGetWordSize : integer; stdcall;
    // Доступ к содержимому
    function    imemWrite(Addr,Size : integer; Data: pointer): HResult; stdcall;
    function    imemRead(Addr,Size : integer; Data: pointer): HResult; stdcall;
    // Получить указатель памяти
    function    imemGetPointer : PChar; stdcall;
    // Получить путь к элементу
    function    imemGetPath : PChar; stdcall;
  end;

Const
  stTrace            =    0;
  stTraceOver        =    1;
  stTraceUntilReturn =    2;
  stRun              =    3;
  stNone             =    4;
  stEmpty            =    5;
  stRunTo            = 1000;

Type
  IProcessorInfo = interface(IUnknown)
    ['{946D6715-19B7-4DD9-BFEA-F161F3AA7B20}']
    // Возвращает количество памятей.
    function    GetMemoriesCount : HResult; stdcall;
    // Возвращает интерфейс с памятью.
    function    GetMemoryInfo(idx : integer; var MI : IMemory) : HResult; stdcall;
    // Возвращает количество переменных.
    function    GetValuesCount : HResult; stdcall;
    // Возвращает интерфейс с переменной.
    function    GetValueInfo(idx : integer; var VI : IValue) : HResult; stdcall;
    // Установить данные ассоцированные с этим процессором.
    // Надо будет передовать в IWInterDesktop::BeforeExecute().
    function    SetData(Data : pointer) : HResult; stdcall;
    // Начать моделирование. Отсюда над выйти только после останова.
    // Этот метод будет вызван из параллельного потока, т.е. можешь послать
    // себе сообщение о начале моделирования и ждать его окончания.
    function    Simulate(st : CSimulationType) : HResult; stdcall;
    function    GetLocalDesktop : PChar; stdcall;
    function    GetLocalName : PChar; stdcall;
    function    GetModelInterface(var I : IUnknown) : HResult; stdcall;
    function    cpuGetProcessorName : PChar; stdcall;
    function    cpuGetID : PChar; stdcall;
  end;

  ISimulatorInfo = interface(ISystemControl)
    ['{20E937B8-5945-45F3-B757-34F4148A0C53}']
    // Возвращает количество процессоров.
    function    GetProcessorsCount : HResult; stdcall;
    // Возвращает в pBuffer имя процессора с индексом idx. bufferSize размер буфера.
    function    GetProcessorType(idx : integer; Buffer : PChar; bufferSize : integer) : HResult; stdcall;
    // Возвращает в pBuffer имя процессора с индексом idx. bufferSize размер буфера.
    function    GetProcessorName(idx : integer; Buffer : PChar; bufferSize : integer) : HResult; stdcall;
    // Возвращает интерфейс с процессором.
    function    GetProcessor(idx : integer; var PI : IProcessorInfo) : HResult; stdcall;

    // Обновить только окна IEESD (окна WInter не трогать).
    function    Update : HResult; stdcall;

    // Result = 0 - нельзя редактировать
    function    GetEnableEdit : HResult; stdcall;
    // Хэндл приложения
    function    GetAppHandle : HWND; stdcall;
    // Установка обработчиков
    function    SetOnDeactivate(O : TNotifyEvent) : HResult; stdcall;
    function    SetOnActiveControlChange(O : TNotifyEvent) : HResult; stdcall;
    function    GetActiveControl : TWinControl; stdcall;

    // Освободить память заказанную в IEESD.
    function    FreePChar(S : PChar) : HResult; stdcall;

    // MessageType - IntTypes.pas msgXXX
    function    AddMsg(MessageType : integer; Code : integer; Text,Param,HelpFile : PChar) : HResult; stdcall;

    // Get items by Path
    function    GetMemoryFromPath(Path : PChar; var P : IMemory) : HResult; stdcall;
    function    GetValueFromPath(Path : PChar; var P : IValue) : HResult; stdcall;

    function    IsCPUModified(ID : PChar) : HResult; stdcall;
    function    GetLocalPath : PChar; stdcall;
    function    GetAutoModeStatus : HResult; stdcall;
    function    GetScriptValue(Name : PChar) : PChar; stdcall;
    function    GetCPUNameList : PChar; stdcall;

    function    CloseWInter : HResult; stdcall; 
  end;

  IWInterWindow = interface(IFormControl)
    // Тебе они еще нужны?
//    function    GetMemoryInfo(MI : IMemoryInfo) : integer; stdcall;
    // У меня уже не будет IValuesInfo
//    function    GetValuesInfo(MI : IValuesInfo) : integer; stdcall;
  end;

  IWInterDesktop = interface(IUnknown)
    // Вызывается перед выполнением инструкции процессором.
    // Передается указатель установленный IProcessorInfo::SetData
    // Если вернул 0, то продолжить симуляцию иначе остановить. ??
    function    BeforeExecute(Data : pointer; T : integer) : HResult; stdcall;

    // Вызывается перед началом симуляции если симуляция была запущенна
    // из IEESD. То есть не с помощью ISimulatorInfo::Simulate
    function    BeforeSimulate : HResult; stdcall;
    // Вызывается после окончания симуляции если симуляция была запущенна
    // из IEESD. То есть не с помощью ISimulatorInfo::Simulate
    function    Update : HResult; stdcall;

    // Открыть окно памяти. Передается имя процессора.
    function    OpenMemory(Processor,Name : PChar) : HResult; stdcall;
    // Открыть окно регистров и флагов. Передается имя процессора.
    function    OpenRegisters(Processor : PChar) : HResult; stdcall;
    // Открыть окно бит. Передается имя процессора.
    function    OpenBits(Processor : PChar) : HResult; stdcall;
    // Открыть окно стека. Передается имя процессора.
    function    OpenStack(Processor,Name : PChar) : HResult; stdcall;
    // Открыть окно дизассемблера. Передается имя процессора.
    function    OpenDisAssembler(Processor,Name : PChar) : HResult; stdcall;
    // Открыть окно с исходным текстом. Передается имя процессора, имя файла.
    function    OpenSource(Processor,_File : PChar) : HResult; stdcall;

    // Открыть окно проектов
    function    OpenProjects : HResult; stdcall;

    // Сохранить текст в текущем окне.
    function    Save : HResult; stdcall;
    // Сохранить текст во всех окнах.
    function    SaveAll : HResult; stdcall;
    // Установить язык.
    function    SetLanguage(Lng : PChar) : HResult; stdcall;

    function    LoadDebugInfo : HResult; stdcall;
    // Пользователь хочет остановить моделирование
    // 0 - можно остановиться
    function    StopSimulate : HResult; stdcall;

    // Отдельные независимые элементы (в дереве не видны)
    // Открыть окно памяти.
    function    SeparateOpenMemory(P : IMemory) : HResult; stdcall;
    // Открыть окно регистров и флагов.
    function    SeparateOpenRegisters(P : IInterfaceList) : HResult; stdcall;
    // Открыть окно бит.
    function    SeparateOpenBits(P : IInterfaceList) : HResult; stdcall;
    // Открыть окно стека. Передается память и указатель
    function    SeparateOpenStack(P : IMemory; Pnt : IValue) : HResult; stdcall;
    // Открыть окно дизассемблера. Передается имя процессора.
    function    SeparateOpenDisAssembler(DizName : PChar; P : IMemory; Pnt : IValue) : HResult; stdcall;
    // Открыть окно с исходным текстом. Передается имя процессора, имя файла.
//    function    SeparateOpenSource(P : IProcessorInfo; _File : PChar) : HResult; stdcall;
    // Получить список всех файлов в проекте:
    // Файл1
    // Папка1
    //   Файл2
    //   Файл3
    // Файл4
    // Result: $Файл1 #Папка1 $Файл2 $Файл2  $Файл4
    //         Вместо пробелов код 13. Два "пробела" - на уровень вверх
    function    GetSourceTree(P : IProcessorInfo) : PChar; stdcall;

    // Скомпилировать проекты
    function    CompileProjects : HResult; stdcall;
    // Подготовиться к выключению моделирования
    function    PrepareClose : HResult; stdcall;
    // Редактирование параметров WID файла
    function    EditParameters : HResult; stdcall;
    // Update CPU info
    function    UpdateCPUInfo(ID : PChar) : HResult; stdcall;

    // MesType
	//  0 - error
	//  1 - warning
	//  2 - message
        //  3 - all
    function    GetMessageList(MesType : integer) : PChar; stdcall;

    function    PopupActionMenu(const R : TRect) : HResult; stdcall;
  end;

  // Будет экспортированна функция CreateWInterDesktop.
  // Передаются: имя файл где будет сохраняться десктоп, текущий язык,
  // информация о симуляторе.
  TOnCreateWInterDesktop = function  (_File,Lng : PChar; HLCCAD : ISimulatorInfo; var WD : IWInterDesktop; TypesFile : PChar) : HResult; stdcall;

Const
  WIDesktop : IWInterDesktop = nil;
{$ENDIF}

{$IFNDEF NewWInter}
Type
  // Перед вызовом первого окна Winter'a (может и не вызываться)   "InitWinter"
  TInitWinter         = Procedure(Settings : ISystemSettings); stdcall;
  // Закрыть все окна Winter'a   "DoneWinter"
  TDoneWinter         = Procedure; stdcall;
  // Открытие окон
  TCreateMemoryWindow = Procedure(Info : IMemoryInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TCreateValuesWindow = Procedure(Info : IValuesInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TCreateDebugWindow  = Procedure(Info : IMemoryInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TCreateStackWindow  = Procedure(Info : IMemoryInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TCreateBitsWindow   = Procedure(Info : IValuesInfo; State : PChar; Var P : IWinterWindow); stdcall;
  TCreateSrcWindow    = Procedure(Info : IMemoryInfo; State : PChar; Var P : IWinterWindow); stdcall;
{$ENDIF}

implementation

end.
