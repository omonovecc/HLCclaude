unit TestTypes;

interface

Type
  ICommand = interface(IUnknown)
      // Добавление параметров
      // Если функция возвращает "-1" - ошибка
    Function  Add(S : PChar; PosX,PosY : integer) : integer; stdcall;
      // Ошибка в разборе
    Procedure Error(Index : integer; PosX,PosY : integer); stdcall;
  End;

  ISystem = interface(IUnknown)
      // Количество строк
    Function  CountLine : integer; stdcall;
      // Строка текста
    Function  Lines(Index : integer) : PChar; stdcall;
      // Создать команду
    Function  CreateCommand(Index : integer) : ICommand; stdcall;
      // Добавить команду
    Procedure AddCommand(C : ICommand); stdcall;
  End;

implementation

end.
 