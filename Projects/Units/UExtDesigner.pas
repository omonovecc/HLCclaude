/////////////////////////////////////
// Modified: 02.02.2000            //
// Owner   : Litvinov              //
/////////////////////////////////////

unit UExtDesigner;

interface

Uses
  Windows, Graphics;

// Memory parameters
Type
  TMemoryInitType = (mtRandom,mtByte,mtWord,mtDWord);

// Connect parameters
Const
  ltLine     = 0;
  ltBus      = 1;

// Direction
Const
  drUp    = 0;
  drDown  = 1;
  drLeft  = 2;
  drRight = 3;

// Contact types
Const
  // Model types
  mtIn     = 0;
  mtOut    = 1;
  mtBi     = 2;

  // Phisical types
  ptNone   = 0; // Normal
  ptZ      = 1; // Z state
  ptOC     = 2; // Open collector
  ptOE     = 3; // Open emmiter

  // Contact types
  ctLine   = 0; // Normal
  ctDOT    = 1; // Inverse
  ctClk    = 2; // Falling edge
  ctDOTClk = 3; // Risinge edge
  ctBus    = 4; // Bus
  ctDOTBus = 5; // Inverse bus

// Corpus parameters (Flags)
Const
  cfReference    =  1; // Reference on corpus
  cfVHDLAbsent   =  2; // Is have VHDL description
  cfNotModeling  =  4; // Not modeling

// Corpus model type
Const
  dmScheme   =  1; // Scheme model
  dmDLL      =  2; // DLL model
  dmBlackBox =  4; // Black box
  dmVHDL     =  8; // VHDL model

Const
  // Device properties
  dpDllFileName       =  1;
  dpDLLProcName       =  2;
  dpEvent             =  3;
  dpFileName          =  4;
  dpCorpusModeling    =  5;
  dpHelpFile          =  6;
  dpModelingStateFile =  7;
  dpBlackBoxName      =  8;
  dpVHDLName          =  9;
  dpMemsLinks         = 10;                            
  dpMaxIndex          = 10;

// Corpus parameter types and options
Const
  cptString     =  0;
  cptNumber     =  1;
  cptTime       =  2;
  cptValue      =  3;
  cptEnumerate  =  4;
  cptText       =  5;
  cptFileName   =  6;
  cptAssembler  =  7;
  cptLogical    =  8;
  cptExternal   =  9;
  cptPlatform   = 10;
  cptPlatformID = 11;

  dpoOnMenu     = 1;

Const
  // Size of grid in pixels
  Step = 18;

Type
  IScheme = interface;

  // Text on the corpus
  PCorpusText = ^ICorpusText;
  ICorpusText = interface(IUnknown)
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Text
    Function    GetText : PChar;                                    stdcall;
    Procedure   SetText(S : PChar);                                 stdcall;
    // Position of text by top-left corner of corpus
    Function    GetPosition : TPoint;                               stdcall;
    Procedure   SetPosition(P : TPoint);                            stdcall;
    // Size of text
    Function    GetSize : integer                                   stdcall;
    Procedure   SetSize(S : integer);                               stdcall;
    // Color of text (TColor)
    Function    GetColor : integer;                                 stdcall;
    Procedure   SetColor(S : integer);                              stdcall;
    // Style of text (TFontStyles)
    Function    GetStyle : TFontStyles;                             stdcall;
    Procedure   SetStyle(S : TFontStyles);                          stdcall;
    // Get Index (for ICorpus.DelText)
    Function    GetIndex : integer;                                 stdcall;
  End;

  // Corpus (scheme) contact
  PContact = ^IContact;
  IContact = interface(IUnknown)
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Caption of contact (visible name)
    Function    GetCaption : PChar;                                 stdcall;
    Procedure   SetCaption(S : PChar);                              stdcall;
    // Name of contact (modeling name)
    Function    GetName : PChar;                                    stdcall;
    Procedure   SetName(S : PChar);                                 stdcall;
    // Link name of contact
    Function    GetLinkName : PChar;                                stdcall;
    Procedure   SetLinkName(S : PChar);                             stdcall;
    // Contacts types (ctXXXX,mtXXXX,ptXXXX)
    Function    GetCType : byte;                                    stdcall;
    Procedure   SetCType(S : byte);                                 stdcall;
    Function    GetMType : byte;                                    stdcall;
    Procedure   SetMType(S : byte);                                 stdcall;
    Function    GetPType : byte;                                    stdcall;
    Procedure   SetPType(S : byte);                                 stdcall;
    // Position of contact
      // if contact on corpus
        //   X  - side of corpus (drXXXX)
        //   Y  - number of position on corpus
      // if contact on scheme
        //   X,Y - position on scheme
    Function    GetPosition : TPoint;                               stdcall;
    Procedure   SetPosition(S : TPoint);                            stdcall;
    // Side
    //   For corpus - side of corpus (drXXXX)
    //   For scheme - direction of contact (drLeft,drRight)
    Function    GetSide : integer;                                  stdcall;
    Procedure   SetSide(S : integer);                               stdcall;
    //   Width - width of scheme contact
    Function    GetWidth : integer;                                 stdcall;
    Procedure   SetWidth(S : integer);                              stdcall;
    // Contacts dimension
    Function    GetDimension : integer;                             stdcall;
    Procedure   SetDimension(S : integer);                          stdcall;
    // Contacts output value parameters
    // Notation
    Function    GetNotation : integer                               stdcall;
    Procedure   SetNotation(S : integer);                           stdcall;
    // Flags to use enumerate types
    Function    GetEnumEnable : boolean;                            stdcall;
    Procedure   SetEnumEnable(S : boolean);                         stdcall;
    // Name of enumerates type
    Function    GetEnumName : PChar;                                stdcall;
    Procedure   SetEnumName(S : PChar);                             stdcall;
    // Position
    Function    GetValuePosition : TPoint;                          stdcall;
    Procedure   SetValuePosition(S : TPoint);                       stdcall;
    // Get Index (for ICorpus.DelContact)
    Function    GetIndex : integer;                                 stdcall;

    // Edit parameters
    Function    DoEdit : boolean;                                   stdcall;

    Procedure   SetParams(aCaption,aName : PChar; aDimension,aCType,aMType,aPType : integer); stdcall;
  End;

  // Corpus parameter
  PCorpusParameter = ^ICorpusParameter;
  ICorpusParameter = interface(IUnknown)
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Caption
    Function    GetCaption : PChar;                                 stdcall;
    Procedure   SetCaption(S : PChar);                              stdcall;
    // Caption for button (external type)
    Function    GetInfo : PChar;                                    stdcall;
    Procedure   SetInfo(S : PChar);                                 stdcall;
    // Type of parameter
    Function    GetType : integer;                                  stdcall;
    Procedure   SetType(S : integer);                               stdcall;
    // Data (not visible)
    Function    GetData : pointer;                                  stdcall;
    Function    GetDataSize : integer;                              stdcall;
    Procedure   SetData(P : pointer; S : integer);                  stdcall;
    // Value
    Function    GetValue : pointer;                                 stdcall;
    Function    GetValueSize : integer;                             stdcall;
    Procedure   SetValue(P : pointer; S : integer);                 stdcall;
    // Text (string with #13#10)
    Function    GetParams : PChar;                                  stdcall;
    Procedure   SetParams(S : PChar);                               stdcall;
    // Options (dptXXXX)
    Function    GetOptions : integer;                               stdcall;
    Procedure   SetOptions(S : integer);                            stdcall;
    // Flag of default parameter
    Function    GetDefault : boolean;                               stdcall;
    Procedure   SetDefault(S : boolean);                            stdcall;
    // "Before execute" name list
    Function    GetBeforeList : PChar;                              stdcall;
    Procedure   SetBeforeList(S : PChar);                           stdcall;
    // "After execute" name list
    Function    GetAfterList : PChar;                               stdcall;
    Procedure   SetAfterList(S : PChar);                            stdcall;
  End;

  PCorpus = ^ICorpus;
  ICorpus = interface(IUnknown)
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Corpus name
    Function    GetName : PChar;                                    stdcall;
    Procedure   SetName(S : PChar);                                 stdcall;
    // Help file
    Function    GetHelpFile : PChar;                                stdcall;
    Procedure   SetHelpFile(S : PChar);                             stdcall;
    // Comments
    Function    GetComments : PChar;                                stdcall;
    Procedure   SetComments(S : PChar);                             stdcall;
    // Model type (mtXXX)
    Function    GetModelType : integer;                             stdcall;
    Procedure   SetModelType(S : integer);                          stdcall;
    // DLL model parameters
    Function    GetDLLName : PChar;                                 stdcall;
    Procedure   SetDLLName(S : PChar);                              stdcall;
    Function    GetDLLProc : PChar;                                 stdcall;
    Procedure   SetDLLProc(S : PChar);                              stdcall;
    // Bounds of corpus
    Function    GetBounds : TRect;                                  stdcall;
    Procedure   SetBounds(S : TRect);                               stdcall;
    // Left and right divider position (x - left, y - right)
    Function    GetSides : TPoint;                                  stdcall;
    Procedure   SetSides(P : TPoint);                               stdcall;
    // Horizontal dividers
    //   Side - drLeft,drUp(long),drRight
    //   Pos  - position
    Function    GetBlocks(Side,Pos : integer) : boolean;            stdcall;
    Procedure   SetBlocks(Side,Pos : integer; S : boolean);         stdcall;
    Procedure   ClearBlocks;                                        stdcall;
    // Flags of corpus (cfXXXX)
    Function    GetFlags : integer;                                 stdcall;
    Procedure   SetFlags(S : integer);                              stdcall;
    // Delay of corpus
    Function    GetDelay : comp;                                    stdcall;
    Procedure   SetDelay(S : comp);                                 stdcall;
    // Memory parameters
    //   T - memory init parameter (mtXXXX)
    //   V - value
    Procedure   GetMemoryParams(Var T,V : integer);                 stdcall;
    Procedure   SetMemoryParams(T,V : integer);                     stdcall;

    // Parameters
    Function    GetParameterCount : integer;                        stdcall;
    Procedure   GetParameter(S : integer; Var P : ICorpusParameter);stdcall;
    Procedure   NewParameter(Var P : ICorpusParameter);             stdcall;
    Procedure   DelParameter(S : integer);                          stdcall;
    Procedure   ClearParameters;                                    stdcall;

    // Contacts
    Function    GetContactCount : integer;                          stdcall;
    function    GetContact(S : integer; Var P : IContact) : HResult;stdcall;
    function    FindContact(S : PChar; Var P : IContact) : HResult; stdcall;
    function    NewContact(Var P : IContact) : HResult;             stdcall;
    function    DelContact(S : integer) : HResult;                  stdcall;
    Procedure   ClearContacts;                                      stdcall;

    // Texts
    Function    GetTextCount : integer;                             stdcall;
    Procedure   GetText(S : integer; Var P : ICorpusText);          stdcall;
    Procedure   NewText(Var P : ICorpusText);                       stdcall;
    Procedure   DelText(S : integer);                               stdcall;
    Procedure   ClearTexts;                                         stdcall;

    // Scheme
    Procedure   GetScheme(Var P : IScheme);                         stdcall;
    Procedure   EraseScheme;                                        stdcall;

    // Find parameters by name
    Function    FindParameter(aName : PChar; Var P : ICorpusParameter) : boolean; stdcall;
    // Make copy of corpus
    Procedure   Assign(Corpus : ICorpus);                           stdcall;
    // Get project file name
    Function    GetProjectFileName : PChar;                         stdcall;
    // Get device properties
    Function    GetDeviceProperties(Index : integer) : PChar;       stdcall;
    // Set device properties
    Procedure   SetDeviceProperties(Index : integer; S : PChar);    stdcall;

    Function    GetSelf : pointer;                                  stdcall;
    function    Save : boolean;                                     stdcall;

    // Get additional info about parameter
    // Index = 1 - if type is cptPlatform then return ESI file from Platform
    function    GetParameterInfo(Param : ICorpusParameter; Index : integer) : Pointer; stdcall;
  end;

  PSchemeConnect = ^ISchemeConnect;
  ISchemeConnect = interface(IUnknown)
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Left and right or top and bottom position (only horizontal or vertical)
    Function    GetPosition : TRect;                                stdcall;
    Procedure   SetPosition(R : TRect);                             stdcall;
    // Names
    Function    GetLName : PChar;                                   stdcall;
    Procedure   SetLName(S : PChar);                                stdcall;
    Function    GetRName : PChar;                                   stdcall;
    Procedure   SetRName(S : PChar);                                stdcall;
    // Line type (ltXXXX)
    Function    GetLineType : byte;                                 stdcall;
    Procedure   SetLineType(S : byte);                              stdcall;
    // Linked contacts
    Function    GetLeftContact : PContact;                          stdcall;
    Function    GetRightContact : PContact;                         stdcall;
  End;

  PScheme = ^IScheme;
  IScheme = interface(IUnknown)
    // Interface version
    Function    GetVersion : integer;                               stdcall;
    // Test file
    Function    GetTestFile : PChar;                                stdcall;
    Procedure   SetTestFile(S : PChar);                             stdcall;

    // Delete contacts, corpuses and connects
    Procedure   ClearAll;                                           stdcall;

    // Contacts
    Function    GetContactCount : integer;                          stdcall;
    Procedure   GetContact(S : integer; Var P : IContact);          stdcall;
    Procedure   FindContact(S : PChar; Var P : IContact);           stdcall;
    Procedure   NewContact(Var P : IContact);                       stdcall;
    Procedure   DelContact(S : integer);                            stdcall;
    Procedure   ClearContacts;                                      stdcall;

    // Connects
    Function    GetConnectCount : integer;                          stdcall;
    Procedure   GetConnect(S : integer; Var P : ISchemeConnect);    stdcall;
    Procedure   NewConnect(Var P  : ISchemeConnect);                stdcall;
    Procedure   DelConnect(S : integer);                            stdcall;
    Procedure   ClearConnects;                                      stdcall;

    // Corpuses
    Function    GetCorpusCount : integer;                          stdcall;
    Procedure   GetCorpus(S : integer; Var P : ICorpus);           stdcall;
    // Create new corpus
    // Note: before call GetScheme for new corpus you must call Save for current scheme
    Procedure   NewCorpus(Var P : ICorpus);                        stdcall;
    // ProjectName - filename of project file (Standard.prj)
    // Name - name of corpus with folders (Logic\AND\AND8)
    Procedure   AddCorpus(ProjectName,Name : PChar; Var P : ICorpus);stdcall;
    Procedure   DelCorpus(S : integer);                            stdcall;
    Procedure   ClearCorpuses;                                     stdcall;

    // Save scheme
    Procedure   Save;                                              stdcall;

    // Copy contacts from corpus to scheme
    Procedure   AssignCorpusPins(Corpus : ICorpus);                stdcall;
    function    GetSelfCorpus(var Corpus : ICorpus) : HResult;         stdcall;
  End;

procedure SetMagicText(var S : string);

implementation

Const
  StrDivSep = '°';

procedure SetMagicText(var S : string);
var I : integer;
begin
  For I:=1 to Length(S) do
    if S[I]=StrDivSep then S[I]:=#13;
end;

end.
