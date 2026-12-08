unit UCMConsts;

interface

Uses
  Windows, Messages;

Const
  cmSaveAll_Editor      = wm_USER+ 1;// Сохранить все изменения в редакторах
  cmSaveAll_Project     = wm_USER+ 2;// Сохранить все изменения в проекте
  cmIsAllSave           = wm_USER+ 3;// Всё ли сохранено
  cmCloseProjectEditors = wm_USER+ 4;// Закрывает редакторы устройств из проекта
                                     // Param: ProjectName
  cmIsOpenEditor        = wm_USER+ 5;// Поиск открытого окна редактора
                                     // Param : ProjectName,FileName
  cmRefreshTitle        = wm_USER+ 6;// Обновить названия окон
  cmIsOpenEditorForDel  = wm_USER+ 7;
  cmPrepareClose        = wm_USER+ 8;// Подготовиться к выходу
  cmIsOpenProjectEditor = wm_USER+ 9;// Открыт ли редактор для проекта
  cmReloadPhrase        = wm_USER+10;// Перезрузить фразы
  cmPrepareToClose      = wm_USER+11;// Подготовиться к выходу
  cmChangeCorpusName    = wm_USER+12;// Сообщить об измене имени корпуса
  cmModeChange          = wm_USER+13;// Изменился режим системы
  cmReDraw              = wm_USER+14;// Перерисовать содержимое
  cmSaveDesktop         = wm_USER+15;// Сохранение Desktop(Dsk-параметр)
  cmLoadDesktop         = wm_USER+16;// Загрузка   Desktop(Dsk-параметр)
  cmCloseAll            = wm_USER+17;// Закрыть все окна
  cmResave              = wm_USER+18;// Сообщить о сохранении схемы
  cmIsOpenEditors       = wm_USER+19;// Открыт ли хотя бы один редактор

  cmIsOpenDebug		= wm_USER+20;//
  cmChangeNone          = wm_USER+21;// Пометить все изменения как сохран.
  cmReloadCorpus        = wm_USER+22;// Перегрузить корпус
                                     // Project,FileName
  cmSaveModelingDesktop = wm_USER+23;// Сохранить состояние моделирования
  cmLoadModelingDesktop = wm_USER+24;// Загрузить состояние моделирования
  cmCloseModelingWindows= wm_USER+25;// Закрытие окон моделирования
  cmTimeChanging        = wm_USER+26;// Перед сменой времени в TimeNavigator
  cmRereadOptions       = wm_USER+27;// Для всех окон команда перечитать установки
  cmFindWindow          = wm_USER+28;// Поиск окна
    wiDisAsm            = 0;
  cmMaxTimeChanging     = wm_USER+29;// Смена MaxTime
  cmCloseModeling       = wm_USER+30;

  cmShowHelp            = wm_USER+100; // Отобразить помощь
  cmIsOpenScheme        = wm_USER+101;

  cmRun                 = wm_USER+102;
  cmStop                = wm_USER+103;
  cmTraceCPU            = wm_USER+104;

  cmTest                = wm_USER+200;

implementation

end.



