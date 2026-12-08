Library Systems;

uses
  SysUtils,
  Classes,
  Forms, Windows,
  Messages,
  BaseExtModel,
  IntTypes in '..\Units\IntTypes.pas',
  SystemPlus,
  ModelLibrary,
  UShowDemo in 'UShowDemo.pas' {FormShowDemo},
  InputForm in 'InputForm.pas' {FormInputs},
  UModelPatterns in '..\Units\UModelPatterns.pas',
  IntTypesExt in '..\Units\IntTypesExt.pas',
  UButtons in 'UButtons.pas' {FormButtons},
  UButtonsEditor in 'UButtonsEditor.pas' {FormButtonsEditor};
             
Type
  // Имитатор клавиатуры IBM PC
  // Simulator of keyboard IBM PC
  TKeyboardInput = class(TBaseFormModel)
    // Указатель на модели контактов
    // Pointer on contact models
    K,S   : pointer;
    // Задержка устройства
    // Delay of device
    Delay : TTime;
    // Окно для ввода
    // Window for input
    Form  : TFormInputs;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    // Создание окна
    // Making a window
    Procedure   AfterCreate;                                                         override;
    // Обновление состояний контактов
    // Refresh state of contacts
    Function    ExecAfter:comp;                                                      override;
  End;

  // Имитатор кнопочной панели
  // Simulator button panels
  TButtonsInput = class(TBaseFormModel)
    // Указатель на модели контактов
    // Pointer on contact models
    B     : pointer;
    // Указатель на значения контактов
    // Pointer on contact values
    VB    : PChar;
    // Задержка устройства
    // Delay of device
    Delay : TTime;
    // Окно для вывода
    // Window for output
    Form  : TFormButtons;
    // Информация о состояниях кнопок
    // Information on state of buttons
    BI    : RButtonsInfo;
    // Разрядность Output
    // Dimension of Output
    Dim   : integer;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    // Создание окна
    // Making a window
    Procedure   AfterCreate;                                                         override;
    // Инициализация контактов
    // Initializing the contacts
    Procedure   AutoStart;                                                           override;
    // Обновление состояний контактов
    // Refresh state of contacts
    Function    ExecAfter:comp;                                                      override;
    procedure   OnChanged;                                                           override;
  End;

  // Имитатор дисплея
  // Simulator a display
  TOutBin = class(TBaseFormModel)
    // Указатель на модели контактов
    // Pointer on contact models
    I     : pointer;
    // Указатель на значения контактов
    // Pointer on contact values
    VI    : PChar;
    // Указатель на интерфейс истории контактов
    // Pointer on interface of contacts history  
    HI    : IHistory;
    // Окно для вывода
    // Window for output
    Form  : TFormShowDemo;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    // Инициализация контактов
    // Initializing the contacts
    Procedure   AutoStart;                                                           override;
    // Создание окна
    // Making a window
    Procedure   AfterCreate;                                                         override;
    // Обработчик удаления модели
    // Handler of removing models
    Procedure   OnDestroy;                                                           override;
    // Обработчик изменения анализируемого времени
    // Handler of changing an analysing time
    Procedure   OnChangedTime(T : TTime);                                            override;
    // Обновление состояний контактов
    // Refresh state of contacts
    Procedure   OnChanged;                                                           override;
  End;

/////////////////////////// TKeyboardInput //////////////////////////////////
Constructor TKeyboardInput.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  // Инициализация полей объекта
  // Initializing the fields of object
  inherited Create(aHLCCAD, 0, flOnTime);
  // Найти контакты на корпусе
  // Find contacts on package
  if Not FindContacts([@K,@S],['Key','Shift'],mtOut) then Exit;
  // Проверить размерность контактов
  // Check dimensionality of contacts
  if Not CheckDimensions([K,S],[255,3]) then Exit;
  // Взять величину задержки устройства
  // Take value of delay of device
  Delay:=HLCCAD.GetDeviceDelay;
  // Установить имя устройства
  // Install name of device
  Name:='Keyboard';
End;

Procedure   TKeyboardInput.AfterCreate;
Begin
  // Если это первое окно -> установить Handle
  // If this first window -> install Handle
  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;
  // Создать окно
  // Create window
  Form:=TFormInputs.Create(nil);
  // Отобразить окно
  // Display window
  Form.Show; Form.Update;
  // Занести указатель окно в спецпеременную
  // Set pointer a window in variable
  FForm:=Form;
  // Вызвать метод предка для регистрации окна
  // Call method of ancestor for registrations of window
  Inherited;
End;

Function    TKeyboardInput.ExecAfter:comp;
Begin
  // Задержка -1 = больше не вызывать это метод
  // Delay -1 = don't call this method
  Result:=-1;
  // Если нет окна - выход
  // If no window - output
  if Not Assigned(Form) then Exit;
  // Если была нажата клавиша
  // If it was pressed key
  if Form.Modified then
    Begin
      // Установить значения состояний клавиш на контакты
      // Set values of conditions of keys on contacts
      HLCCAD.SetContactValue(K,PChar(Form.Keys));
      HLCCAD.SetContactValue(S,PChar(Form.Shifts));
      // Сбросить признак нажатой клавиши
      // Reset sign of pressed key
      Form.Modified:=False;
    End;
  // Вернуть задержку устройства для повторного вызова
  // Return delay of device for recurrent calling
  Result:=Delay;
End;

Function KeyboardInput_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  // Создание объекта модели
  // Making an object models
  Result:=TKeyboardInput.Create(HLCCAD^,Action).PSelf;
End;

/////////////////////////// TButtonsInput //////////////////////////////////
Constructor TButtonsInput.Create(aHLCCAD: IHLCCAD; aAction : integer);
var
  I : integer;
  P : pointer;
Begin
  // Инициализация полей объекта
  // Initializing the fields of object
  inherited Create(aHLCCAD, 0, flOnTime or flOnChange);
  // Найти контакты на корпусе
  // Find contacts on package
  if Not FindContacts([@B],['B'],mtBI) then Exit;
  VB:=HLCCAD.GetContactValue(B);
  // Прочитать параметры о кнопочной панели
  // Read parameters on button panels
  HLCCAD.GetDeviceParamValue('Designer',P,I);
  SetButtonsInfoFrom(BI,P,I);

  // Проверить размерность контактов
  // Check dimensionality of contacts
  Dim:=BI.Size.X+BI.Size.Y;
  if Not CheckDimensions([B],[Dim]) then Exit;
  // Взять величину задержки устройства
  // Take value of delay of device
  Delay:=HLCCAD.GetDeviceDelay;
  // Установить имя устройства
  // Set name of device
  Name:='Buttons';
End;

Procedure   TButtonsInput.AfterCreate;
Begin
  // Если это первое окно -> установить Handle
  // If this first window -> install Handle
  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;
  // Создать окно
  // Create window
  Form:=CreateKeyForm(BI);
  // Отобразить окно
  // Display window
  Form.Show; Form.Update;
  // Занести указатель окно в спецпеременную
  // Set pointer a window in variable
  FForm:=Form;
  // Вызвать метод предка для регистрации окна
  // Call method of ancestor for registrations of window
  Inherited;
End;

Procedure   TButtonsInput.AutoStart;
begin
  // Установить значения выходов
  // Set values of output
  Inherited;
  HLCCAD.SetContactValue(B,PChar(RepChar('1',Dim)));
end;

procedure   TButtonsInput.OnChanged;
var
  S : string;
  I,X,Y : integer;
begin
  // Обновить значения состояний кнопок
  // Update values of state of buttons
  S:=RepChar('1',Dim); I:=0;
  For Y:=0 to BI.Size.Y-1 do
    For X:=0 to BI.Size.X-1 do
      begin
        if Form.Counts[I]<>0 then
          begin
            S[X+1]:=VB[BI.Size.X+Y];
            S[BI.Size.X+Y+1]:=VB[X];
          end;
        Inc(I);
      end;
  // Обновить значение на выходе
  // Update value on output
  HLCCAD.SetContactValue(B,PChar(S));
  // Сбросить флаг изменений
  // Reset flag of change
  Form.Modified:=False;
end;

Function    TButtonsInput.ExecAfter:comp;
Begin
  // Задержка -1 = больше не вызывать это метод
  // Delay -1 = don't call this method
  Result:=-1;
  // Если нет окна - выход
  // If no window - output
  if Not Assigned(Form) then Exit;
  // Если были изменения - обновить
  // If were change - will update
  if Form.Modified then OnChanged;
  // Вернуть задержку устройства для повторного вызова
  // Return delay of device for recurrent calling
  Result:=Delay;
End;

Function ButtonsInput_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  // Создание объекта модели
  // Making an object models
  Result:=TButtonsInput.Create(HLCCAD^,Action).PSelf;
End;

/////////////////////////// TOutBin //////////////////////////////////
Constructor TOutBin.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  // Инициализация полей объекта
  // Initializing the fields of object
  inherited Create(aHLCCAD, 0, flOnChange);
  // Найти контакты на корпусе
  // Find contacts on package
  if Not FindContacts([@I],['I'],mtIN) then Exit;
  VI:=HLCCAD.GetContactValue(I);
  // Проверить размерность контактов
  // Check dimensionality of contacts
  if Not CheckDimensions([I],[1]) then Exit;
  // Установить имя устройства
  // Set name of device
  Name:='OutBin';
End;

Procedure   TOutBin.AutoStart;
begin
  // Установить значения выходов
  // Set values of output
  inherited;
  GetHistory(I,HI);
end;

Procedure   TOutBin.AfterCreate;
Begin
  // Если это первое окно -> установить Handle
  // If this first window -> install Handle
  if CountForm=0 then Application.Handle:=HLCCAD.MainHandle;
  // Создать окно
  // Create window
  Form:=TFormShowDemo.Create(Application);
  // Отобразить окно
  // Display window
  Form.Show; Form.Update;
  // Занести указатель окно в спецпеременную
  // Set pointer a window in variable
  FForm:=Form;
  // Вызвать метод предка для регистрации окна
  // Call method of ancestor for registrations of window
  Inherited;
End;

Procedure   TOutBin.OnDestroy;
Begin
  // Перед удалением освободим интерфейсы
  // Interfaces will free before removing
  HI:=nil;
  Inherited;
End;

Procedure   TOutBin.OnChanged;
Begin
  // Обновить значение на выходе
  // Update value on output
  if Assigned(Form) then Form.Value:=VI^;
End;

Procedure   TOutBin.OnChangedTime(T : TTime);
begin
  if Not Assigned(Form) then Exit;
  if Not Assigned(HI) then Exit;
  // Если изменилось анализируемое время - установим значение из трасы
  // If it is changed analysed time - will ыуе value from history
  HI.HGoToTime(T,0);
  Form.Value:=HI.HGetCurrent(T,T)^;
end;

Function OutBin_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  // Создание объекта модели
  // Making an object models
  Result:=TOutBin.Create(HLCCAD^,Action).PSelf;
End;

Exports
  KeyboardInput_Init,
  ButtonsInput_Init,
  OutBin_Init;

End.
