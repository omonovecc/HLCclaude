unit TestFile;

interface

Uses
  Forms, Windows, TestTypes, Classes, SysUtils, USystem, SystemPlus;

Type
  TTestAnalysator = procedure(TestSystem : ISystem);

  TTestCommand = class(TBaseInterfaced, ICommand)
    PosX,PosY : integer;
    // Interface...
      // Добавление параметров
      // Если функция возвращает "-1" - ошибка
    Function  Add(S : PChar; PosX,PosY : integer) : integer; virtual; stdcall;
      // Ошибка в разборе
    Procedure Error(Index : integer; PosX,PosY : integer); virtual; stdcall;
    // Others...
    Function  Valid : boolean; virtual;
    Procedure Run; virtual;
  End;

  TTestSystem = class(TBaseInterfaced, ISystem)
    FDLL   : integer;
    FLines : TStringList;
    TestAnalysator : TTestAnalysator;
    // Interface...
      // Количество строк
    Function  CountLine : integer; virtual; stdcall;
      // Строка текста
    Function  Lines(Index : integer) : PChar; virtual; stdcall;
      // Создать команду
    Function  CreateCommand(Index : integer) : ICommand; virtual; stdcall;
      // Добавить команду
    Procedure AddCommand(C : ICommand); virtual; stdcall;
    // Other...
    Constructor Create(Lines : TStringList; DLLName : string);
    Constructor CreateFromFile(aFileName : string; DLLName : string);
    Destructor  Destroy; override;
    Procedure   Run;     virtual;
    Procedure   Error(Index : integer; PosX,PosY : integer); virtual; stdcall;
  End;

implementation

Uses
  EditDelay;

Var
  TestSystem : TTestSystem;

Type
  {
    0 - начало команды
    1 - значение
    2 - система счисления
    3 - имя корпуса
    4 - имя контакта
    5 - время
  }
  TTestCommand_Set = class(TTestCommand)
    Pos : integer;
    Value,DeviceName,ContactName : string;
    Time : TTime;
    Function  Add(S : PChar; PosX,PosY : integer) : integer; override; stdcall;
    Procedure Run; override;
  End;

  {
    0 - начало команды
    1 - значение
    2 - система счисления
    3 - имя корпуса
    4 - имя контакта
    5 - время
  }
{  TTestCommand_Diff = class(TTestCommand)
    Pos : integer;
    Value,DeviceName,ContactName : string;
    Time : TTime;
    Function  Add(S : PChar; PosX,PosY : integer) : integer; override; stdcall;
    Function  Valid : boolean; override;
    Procedure Run; override;
  End;
}
Function ValidBINValue(S : string) : boolean;
Var I : integer;
Begin
  Result:=False;
  For I:=1 to Length(S) do
    if Not (S[I] in ['0','1','Z','P','U']) then Exit;
  Result:=True;
End;

////////////////////// TTestCommand_Set /////////////////////////////
Function  TTestCommand_Set.Add(S : PChar; PosX,PosY : integer) : integer;
Begin
  Result:=-1;
  Case Pos of
    0 :
      Begin
        Self.PosX:=PosX; Self.PosX:=PosY;
      End;
    1 : Value:=S;
    2 : // Notation
      if S<>'2' then
        Begin
          if Not ValidBINValue(Value) then
            Begin
              Error(0,PosX,PosY);
              Exit;
            End;
        End
      else
        try Value:=SystemExchange(Value,StrToInt(S),2);
        except
          Error(0,PosX,PosY);
          Exit;
        End;
    3 : DeviceName:=S;
    4 : ContactName:=S;
    5 :
      try Time:=StrToDelay(S);
      except
        Error(0,PosX,PosY);
        Exit;
      End;
    else Exit;
  End;
  Result:=0;
End;

Procedure TTestCommand_Set.Run;
Begin
End;

//////////////////////// TTestCommand ///////////////////////////////
Function  TTestCommand.Add(S : PChar; PosX,PosY : integer) : integer;
Begin
  Result:=0;
End;

Procedure TTestCommand.Error(Index : integer; PosX,PosY : integer);
Begin
  TestSystem.Error(Index,PosX,PosY);
End;

Function  TTestCommand.Valid : boolean;
Begin
  Result:=True;
End;

Procedure TTestCommand.Run;
Begin
End;

//////////////////////// TTestSystem ////////////////////////////////
Function  TTestSystem.CountLine : integer;            // Количество строк
Begin
  Result:=FLines.Count;
End;

Function  TTestSystem.Lines(Index : integer) : PChar; // Строка текста
Begin
  Result:=PChar(FLines[Index]);
End;

Function  TTestSystem.CreateCommand(Index : integer) : ICommand;
Begin
  Case Index of
    0 : Result:=TTestCommand.Create;
    1 : Result:=TTestCommand.Create;
    3 : Result:=TTestCommand.Create;
    4 : Result:=TTestCommand.Create;
    else Result:=nil;
  End;
End;

Procedure TTestSystem.AddCommand(C : ICommand); 
Begin
  With TTestCommand(C) do
    if Valid then Run;
End;

Constructor TTestSystem.Create(Lines : TStringList; DLLName : string);
Begin
  Inherited Create;
  FDLL:=LoadLibrary(PChar(DLLName));
  if FDLL=0 then
    raise Exception.Create('Error load library "'+DLLName+'"');
  @TestAnalysator:=GetProcAddress(FDLL,'TestAnalysator');
  if @TestAnalysator=nil then
    raise Exception.Create('Not found procedure "TestAnalysator"');

  FLines:=TStringList.Create;
  if Assigned(Lines) then FLines.AddStrings(Lines);
  _AddRef;
  TestSystem:=Self;
End;

Constructor TTestSystem.CreateFromFile(aFileName : string; DLLName : string);
Begin
  Create(nil,DLLName);
  try
    FLines.LoadFromFile(aFileName);
  except
    on E : Exception do
      Begin
        E.Message:='Error read file "'+aFileName+'"';
        Application.HandleException(E);
      End;
  End;
End;

Destructor  TTestSystem.Destroy;
Begin
  try
    if FDLL>0 then FreeLibrary(FDLL);
  except End;
  TestSystem:=nil;
  FLines.Free;
  Inherited;
End;

Procedure   TTestSystem.Run;
Begin
  TestAnalysator(Self);
End;

Procedure   TTestSystem.Error(Index : integer; PosX,PosY : integer);
Begin
End;

end.
