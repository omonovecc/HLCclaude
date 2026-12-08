unit UModelPatterns;

interface

Uses
  Forms, Windows, Messages, Classes,
  IntTypes, IntTypesExt, BaseExtModel, SystemPlus;

Type
  // Объект поддерживает модель с одним окном визуализации состояния.
  // При необходимости создания нескольких окон нужно создать
  //   для каждого окна объект с поддержкой интерфейса IFormControl
  //   или поддержать методы в самом объекте окно
  // Object supports model with one window of visualizations of condition.
  // If need to create more windows then needed to create an object
  //   for each window with support of IFormControl interface
  //   or support methods in the object a window
  TBaseFormModel = class(TBaseModel, IGeneralControl, IFormControl)
  protected
    // Обработчик событий
    // Event handler
    Function    HandleEvent(var Message: TMessage) : boolean;

    // Методы интерфейса IGeneralControl для сохранения и восстановления состояний окон
    // Methods of interface IGeneralControl for store and restore states of windows
    Function    _SaveDesktop : PChar;                                                virtual; stdcall;
    Procedure   _LoadDesktop(S : PChar);                                             virtual; stdcall;

    Function    _GetCaption : PChar;                                                 virtual; stdcall;
    Procedure   _GetBounds(var R : TRect);                                           virtual; stdcall;
    Procedure   _SetBounds(var B : TRect);                                           virtual; stdcall;
    Function    _GetType : integer;                                                  virtual; stdcall;
    Procedure   _BringToFront;                                                       virtual; stdcall;
    Function    _GetActive : boolean;                                                virtual; stdcall;
    Function    _GetVisible : boolean;                                               virtual; stdcall;
    Procedure   _SetVisible(F : boolean);                                            virtual; stdcall;
  public
    // Указатель на окно
    // Window pointer
    FForm : TForm;
    // Интерфейс системы для регистрации окон модели
    // System interface for registrations of windows models
    ISC   : ISystemControl;
    // Показать окна модели
    // Show windows models
    Procedure   ShowForms;                                                           override;
    // Обработчик удаления
    // Removing Handler
    Procedure   OnDestroy;                                                           override;
    // Метод инициализации окон
    // Method of initializing the windows
    Procedure   AfterCreate;                                                         override;
    // Обработчик изменения анализируемого времени
    // Handler of changing an analysing time
    Procedure   OnChangedTime(T : TTime);                                            virtual;
  end;

Const
  CountForm : integer = 0;

implementation

Uses
  SysUtils,
  USystem;

//////////////////// TBaseFormModel ////////////////////
Function    TBaseFormModel._GetCaption : PChar;
begin
  if FForm<>nil then Result:=StrToPChar(FForm.Caption)
    else Result:='';
end;

Procedure   TBaseFormModel._GetBounds(var R : TRect);
begin
  if FForm<>nil then R:=FForm.BoundsRect
    else FillChar(R,SizeOf(R),0);
end;

Procedure   TBaseFormModel._SetBounds(var B : TRect);
begin
  if FForm=nil then exit;
  FForm.Left:=B.Left;
  FForm.Top:=B.Top;
end;

Function    TBaseFormModel._GetType : integer;
begin
  Result:=ftIndicator;
end;

Procedure   TBaseFormModel._BringToFront;
begin
  if FForm=nil then exit;
  FForm.Show;
  FForm.BringToFront;
end;

Function    TBaseFormModel._GetActive : boolean;
begin
  if FForm<>nil then Result:=FForm.Active
    else Result:=False;
end;

Function    TBaseFormModel._GetVisible : boolean;
begin
  if FForm<>nil then Result:=FForm.Visible
    else Result:=False;
end;

Procedure   TBaseFormModel._SetVisible(F : boolean);
begin
  if FForm=nil then exit;
  FForm.Visible:=F;
end;

Function    TBaseFormModel._SaveDesktop : PChar;
var S : string;
begin
  if FForm<>nil then
    begin
      S:=
        'Left='   +IntToStr(FForm.Left)+#13#10+
        'Top='    +IntToStr(FForm.Top )+#13#10+
        'Visible='+IntToStr(Byte(FForm.Visible))+#13#10;
      Result:=StrToPChar(S);
    end
  else Result:=nil;
end;

Procedure   TBaseFormModel._LoadDesktop(S : PChar);
var SL : TStringList;
begin
  if FForm=nil then exit;
  SL:=TStringList.Create;
  try
    SL.Text:=S;
    FForm.Left   :=StrToIntDef(SL.Values['Left'],FForm.Left);
    FForm.Top    :=StrToIntDef(SL.Values['Top'],FForm.Top);
    FForm.Visible:=StrToIntDef(SL.Values['Visible'],Byte(FForm.Visible))<>0;
  finally
    SL.Free;
  end;
end;

Function    TBaseFormModel.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  case Message.MSG of
    cmTimeChanging : OnChangedTime(PTime(Message.WParam)^);
  end;
end;

Procedure   TBaseFormModel.ShowForms;
begin
  if FForm<>nil then FForm.Show;
end;

Procedure   TBaseFormModel.OnDestroy;
var IFC : IFormControl;
begin
  if Assigned(ISC) then
    begin
      IFC:=Self;
      ISC.sysctrlUnRegisterWindow(IFC);
    end;
  Application.UnHookMainWindow(HandleEvent);
  if FForm<>nil then
    begin
      FForm.Release;
      FForm:=nil;
      Application.ProcessMessages;
    end;
  Dec(CountForm);
  if CountForm=0 then Application.Handle:=0;
  Inherited;
end;

Procedure   TBaseFormModel.AfterCreate;
var IFC : IFormControl;
begin
  Inc(CountForm);
  Application.HookMainWindow(HandleEvent);
  HLCCAD.QueryInterface(GID_ISystemControl,ISC);
  if Assigned(ISC) then
    begin
      IFC:=Self;
      ISC.sysctrlRegisterWindow(IFC);
    end;
end;

Procedure   TBaseFormModel.OnChangedTime(T : TTime);
begin
end;

end.