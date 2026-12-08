unit UExtParameterTypes;

interface

Uses
  Windows, UExtDesigner;

Type
  IExtParameter = interface(IUnknown)
    // Get current language
    Function    GetLanguage : PChar;                                                stdcall;
    // Get data caption
    Function    GetCaption : PChar;                                                 stdcall;
    // Set new value caption
    Procedure   SetCaption(S : PChar);                                              stdcall;
    // Get data size
    Function    GetDataSize : integer;                                              stdcall;
    // Get data pointer (ReadOnly)
    Function    GetData : pointer;                                                  stdcall;
    // Set new data
    Procedure   SetData(Ptr : pointer; Size : integer);                             stdcall;
    // Get value size
    Function    GetValueSize : integer;                                             stdcall;
    // Get value pointer (ReadOnly)
    Function    GetValue : pointer;                                                 stdcall;
    // Set new value
    Procedure   SetValue(Ptr : pointer; Size : integer);                            stdcall;
    // Get text parameters
    Function    GetTextParameters : PChar;                                          stdcall;
    // Set text parameters
    Procedure   SetTextParameters(S : PChar);                                       stdcall;
    // Get DLL path
    Function    GetDLLPath : PChar;                                                 stdcall;
    // Get scheme project path
    Function    GetSchemeProjectPath : PChar;                                       stdcall;

    // Get corpus for designer
    Procedure   GetCorpus(Var P : ICorpus);                                         stdcall;
    // Start Help
    Procedure   StartHelp(FileName : PChar);                                        stdcall;
    // Get main application handle
    Function    GetMainHandle : integer;                                            stdcall;
    // Add error message
    Procedure   AddMessage(MT : integer; Text : PChar);                            stdcall;
    // Get owner scheme
    function    GetOwnerScheme(var S : IScheme) : HResult; stdcall;
  End;

  TInitExtParameterDesigner = procedure (EP : IExtParameter); stdcall;

implementation

end.