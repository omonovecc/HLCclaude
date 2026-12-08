unit teTypes;

interface

uses
  Windows, Classes, Controls, Forms, IntTypesExt;

const
  // For Action
  aoCurrentWindow  = 0;
  aoNewWindow      = 1;
  aoModalWindow    = 2;
  aoReadOnly       = 4;
  aoReadOnlyChange = 8;

type
  ILexEditor = interface;
  ILexEditorPage = interface;

  TSaveProc      = procedure (Sender : ILexEditorPage) of object; stdcall;
  TLoadProc      = procedure (Sender : ILexEditor) of object; stdcall;
  TPhraseProc    = function  (Sender : TObject; Index : Integer) : PChar of object; stdcall;
  TCloseProc     = function  (Sender : ILexEditorPage) : boolean of object; stdcall;
  TErrorProc     = procedure (Sender : ILexEditor; Code : integer; Msg : Pointer) of object; stdcall;
  TDestroyProc   = procedure (Sender : ILexEditorPage) of object; stdcall;
  TAfterOpenProc = procedure (Sender : ILexEditorPage) of object; stdcall;

  TBreakpointChangedProc = procedure(IndID : Integer; NewLine : Integer) of object; stdcall;
  TGutterClickProc = procedure(LineNo : Integer; Button : TMouseButton) of object; stdcall;

  THintProc = procedure(Sender : ILexEditorPage; var r : TRect; HintStr : PChar) of object; stdcall;
  TTitleChangeProc = procedure(Title : PChar) of object; stdcall;

  ILexEditorPage = interface(IUnknown)
    // Установить позицию курсора [с (1,1) X - столбец]
    procedure SetCaretPos(Pos : TPoint); stdcall;
    // Получить позицию курсора [с (1,1) X - столбец]
    procedure GetCaretPos(var Pos : TPoint); stdcall;

    // Получить текущее слово (под курсором)
    function GetWordAtCaretPos : PChar; stdcall;
    // Получить текущую лексему (под курсором)
    function GetTokenAtCaretPos : PChar; stdcall;

    // Слово или выд. текст (под курсором)
    function GetTextAtCaretPos : PChar; stdcall;
    // Слово или выд. текст (под мышью)
    function GetTextAtMousePos : PChar; stdcall;

    // Начать изменение точек останова
    procedure BeginBreakpointsUpdate; stdcall;
    // Окончить изменение точек останова
    procedure EndBreakpointsUpdate; stdcall;

    // Установить точку останова типа TypeInd в строку номер Line
    function SetBreakpoint(Line, IndID, TypeInd : Integer) : Boolean; stdcall;
    // Изменить тип точки останова
    function ChangeBreakpointType(IndID, NewTypeInd : Integer) : Boolean; stdcall;

    // Получить текущую строку точки останова
    // Result = 0 если ошибка
    function GetBreakpointLine(IndID : Integer) : Integer; stdcall;
    // Получить текущий тип точки останова
    // Result = 0 если ошибка
    function GetBreakpointType(IndID : Integer) : Integer; stdcall;

    // Установить реакцию на Hint
    procedure SetOnHintProc(HintProc : THintProc); stdcall;

    // Сделать активной страницу
    procedure Select; stdcall;

    // Запрашивает у пользователя подтверждение закрытия страницы
    function  CanClose : boolean; stdcall;
    // Закрытие страницы (о сохранении необходимых изменений уже позаботились)
    procedure Close; stdcall;

    // Изменена ли страница (с момента последней записи) ?
    function IsModified : boolean; stdcall;

    // Установить метод сохранения файла
    procedure SetSaveProc(SaveProc : TSaveProc); stdcall;
    // Установить метод обработки закрытия страницы
    procedure SetCloseProc(CloseProc : TCloseProc); stdcall;

    // Установить реакцию на изменение положения точки останова
    procedure SetBreakpointChangeProc(ChangeProc : TBreakpointChangedProc); stdcall;
    // Установить реакцию на щелчок по желобу
    procedure SetGutterClickProc(GutterProc : TGutterClickProc); stdcall;
  end;

  ILexEditor = interface(IUnknown)
    // Получить версию редактора
    function GetVersion : integer; stdcall;
    // Загрузить из файла
    function LoadFromFile(FileName : PChar; Action: integer) : ILexEditorPage; stdcall;
    // Создать новый файл
    function CreateNewFile(Action: integer) : ILexEditorPage; stdcall;
    // Установить опции
    procedure SetOptions(Opt : DWORD); stdcall;
    // Установить язык
    procedure SetLanguageName(LngName : PChar);

    // Установить оповещение при открытии новой страницы пользователем
    procedure SetAfterOpenProc(AfterOpenProc : TAfterOpenProc); stdcall;
    // Установить метод уведомления пользователя об уничтожении страницы
    procedure SetDestroyProc(DestroyProc : TDestroyProc); stdcall;

    // Установить метод получения фраз
    procedure SetPhraseProc(PhraseProc : TPhraseProc); stdcall;
    // Установить метод выбора и загрузки файла
    procedure SetLoadProc(LoadProc : TLoadProc); stdcall;
    // Установить метод обработки ошибок
    procedure SetErrorProc(ErrorProc : TErrorProc); stdcall;

    // Инициализация редактора из реестра
    procedure InitSyntaxes; stdcall;
    // Закрытие редактора (предполагается, что все необходимые изменения сохранены)
    procedure Close; stdcall;

    // Проверить открытые файлы на изменения из вне редактора
    procedure MonitorForExtChanges; stdcall;
    // Реакция на изменение текущей страницы
    procedure SetTitleChangeProc(TitleChangeProc : TTitleChangeProc); stdcall;
  end;

  // TextEditorInit
  TLexEditorInit = function(oHandle : THandle; SC : ISystemControl) : ILexEditor; stdcall;

implementation
end.
