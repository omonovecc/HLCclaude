unit IntTypesExt;

interface

Uses
  Windows;

Const
  fnNone      = 0;
  ftDebugger  = 1;
  ftViewer    = 2;
  ftVariable  = 3;
  ftIndicator = 4;

Const
  IID_IFormControl    = '{418AB318-D4FF-11D4-A961-00C0DFF15E2D}';
  GID_IFormControl    : TGUID = IID_IFormControl;
  IID_IGeneralControl  = '{912B45C0-D71B-11D4-A965-00C0DFF15E2D}';
  GID_IGeneralControl : TGUID = IID_IGeneralControl;
  IID_ISystemControl  = '{E1564064-D722-11D4-A965-00C0DFF15E2D}';
  GID_ISystemControl  : TGUID = IID_ISystemControl;

Type                       
  IFormControl = interface(IUnknown)
    [IID_IFormControl]
    Function    _GetCaption : PChar;                                       stdcall;
    Procedure   _GetBounds(var R : TRect);                                 stdcall;
    Procedure   _SetBounds(var B : TRect);                                 stdcall;
    Function    _GetType : integer;                                        stdcall;
    Procedure   _BringToFront;                                             stdcall;
    Function    _GetActive : boolean;                                      stdcall;
    Function    _GetVisible : boolean;                                     stdcall;
    Procedure   _SetVisible(F : boolean);                                  stdcall;
  end;

  IGeneralControl = interface(IUnknown)
    [IID_IGeneralControl]
    Function    _SaveDesktop : PChar;                                      stdcall;
    Procedure   _LoadDesktop(S : PChar);                                   stdcall;
  end;

  ISystemControl = interface(IUnknown)
    [IID_ISystemControl]
    procedure   sysctrlRegisterWindow(var FI : IFormControl); stdcall;
    procedure   sysctrlUnRegisterWindow(var FI : IFormControl); stdcall;
  end;

  IVHDLParams = interface(IUnknown)
    ['{90905315-E769-4B2C-B668-470D33D7601B}']
    function  GetValue(ValueName : PChar) : PChar; stdcall;
    procedure SetValue(ValueName,Value : PChar); stdcall;

    procedure AddVHDLFile(FileName : PChar); stdcall;
  end;

implementation

end.
