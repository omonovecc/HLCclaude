unit UConsts;

interface

Uses
  Windows, SysUtils, Controls, Graphics; 

const
  HT_Head = '<html><head><meta http-equiv="Content-Type" content="text/html; charset=windows-1251"></head><body';
  HT_Tail = '</body></html>';

Const
  cVersion = '4.4.3';
  {$IFDEF IEESD2000}
  cProduct = 'IEESD-2000';
  {$ELSE}
  cProduct = 'HLCCAD';
  {$ENDIF}

  FGSU : boolean = False;

  FUserSetFileName      : boolean = False;
  FAddCorpusQuest       : boolean = True;
  FAddCorpusCopy        : boolean = True;
  FAutoSave             : boolean = True;
  FAutoSetContactName   : boolean = True;
  FFixedCorpusText      : boolean = False;
  FFixedCorpusTextColor : TColor  = clWhite;

  FEditorShowButtons    : boolean = True;

  FTraceBufferIndex     : integer = 6;
  FTraceBufferSize      : integer = 64;

  WindowsGrid           : integer = 16;

  MagicSign : longint = 123454321;

  CountContactModel : integer = 0;
  CountCorpusModel  : integer = 0;
  CountSchemeModel  : integer = 0;

Type
  TID = longint;

Type
  TVHDLTestType = (tftVHDL,tftVEC);
  TVHDLVECType  = (tvtVHDL,tvtScheme);

Const
  // Флаги VHDL
  VHDLOptions : integer = 0;
  flVHDLTest        =  1;
  flVHDLDelay       =  2;
  flVHDLBus         =  4;
  flVHDLByDevice    =  8;
  flVHDLExtractZ    = 16;
  flVHDLUseLocal    = 32;
  flVHDLProjectFile = 64;

  VHDLType : integer = 0;
  flVHDLPeakVHDL  = 1;
  flVHDLAltera    = 2;
  flVHDLTriscend  = 3;
  flVHDLAtmel     = 4;

  flVHDLShowVHDLText : boolean = True;
  flVHDLTestFileType : TVHDLTestType = tftVHDL;
  flVHDLVECType      : TVHDLVECType = tvtScheme;

Const
  // Режим редактора схемы
  rgNone     = 0;
  rgLine     = 1;
  rgBus      = 2;
  rgErase    = 3;
  rgBlock    = 4;
  rgLines    = 5;
  rgBuses    = 6;
  rgDrawLines = [rgLine,rgBus,rgLines,rgBuses];

Const
  ProjectExt         = '.prd';
  EnvironmentExt     = '.evd';
  PaletteExt         = '.ptd';
  ModelingDesktopExt = '.mdd';
  EnumExt            = '.etd';
  ClipExt            = '.cld';
  FilterExt          = '.fld';

Const
  { Курсоры }
  crArrow     =  0;
  crIntersect =  1;
  crTarget    =  2;
  crMove      =  3;
  crStop      =  4;
{  crDrawLine  =  5;
  crDrawBus   =  6;
  crLineName  =  7;
  crIO        =  8;}
  crEmpty     =  9;
//  crResize    = 10;
  crDevice          = 11;
  crEraser          = 12;
  crFolder          = 13;

  crSizeLeft        = 14;
  crSizeRight       = 15;
  crSizeTop         = 16;
  crSizeBottom      = 17;
  crSizeTopLeft     = 18;
  crSizeTopRight    = 19;
  crSizeBottomLeft  = 20;
  crSizeBottomRight = 21;

  DebugDragCursor : TCursor = crHandPoint;

Const
  // For EditHistory  (Undo and Redo)
  hnScroll           = 0;
  hnIO               = 1;
  hnCorpus           = 2;
  hnNet              = 3;
  hnItemMove         = 4;
  hnSchemeItemChange = 5;
  hnSchemeZoomChange = 6;

Const
  GlobalV : word = 0;

  // Параметры
  ProgramPath : string = '';
  WorkPath    : string = '';
  TMPPath     : string = '';
  flHelpFile            = 'Help\HLCCAD.hlp';
  flLanguageFile        = 'Language\Russian.lng';
  flAnnViewFile         = 'AnnView.rtf';
  flAnnEditFile         = 'AnnEdit.rtf';

  sgEnumerates     = 'HLCCAD Enumerates types file';
  sgPalette        = 'HLCCAD Palette file';

  PointExt    = '.pnt';
  CorpusExt   = '.cor';
  SchemeExt   = '.sch';
  AnnExt      = '.ann';
  TempExt     = '.tmp';
  WIDExt      = '.wid';

  DefaultDeviceSize : TRect = (Left:60; Top:60; Right:120; Bottom:120);
  CharSize          : integer = 8;
  MaxCorpusSize     : TPoint = (X:10000; Y:10000);
  LineWidth         : integer = 1;
  BusWidth          : integer = 3;

  NameChar          : set of char = ['A'..'Z','a'..'z','0'..'9','_'];
  SymbolChar        : set of char = ['A'..'Z','a'..'z','_'];
  NumberChar        : set of char = ['0'..'9'];
  ZoomFactor        : double = 1.0;
  BaseZoom          : double = 1.0;
  Step              : integer = 18;
  Step2             : integer = 9;
  Step4             : integer = 4;
Const
  // Приорететы прорисовки и получения событий
  epDevice   = '5';
  epInOut    = '4';
  epLine     = '3';
  epLineName = '2';
  epValue    = '1';

  // Old types
  mtZ   = 3;
  mtOC  = 4;
  mtOE  = 5;

  NewContactStyle : boolean = True;

  // Флаги "Контакта" (Flags)
  cfLeft         =  1;
  cfDoubleDirect =  2;
//  cfTransfer     =  4;
  cfDrawLeft     =  8;

  // Цвет устройства и контакта
  dcNormal        = 1;
  dcDrag          = 2;
  dcError         = 3;
  dcSelect	  = 4;

  // TConnect.What
  cnNothing  = 0;
  cnHub      = 1;
  cnLContact = 2;
  cnRContact = 3;
  cnIContact = 4;
  cnOContact = 5;

  // Флаги THub0
  hfShina    = 1; { Узел шины                }
  hfEnabled  = 2; { Работа с узлом разрешена }

Const
  ContactCTypeStr : array[0..5] of string =
    ('LINE','DOT','CLK','DOT/CLK','BUS','DOT/BUS');
  ContactMTypeStr : array[0..5] of string =
    ('IN','OUT','BI','Z','OC','OE');

  // Имена для перемещения между окнами
  dnProject     = 'HLCCAD project';
  dnFolder      = 'HLCCAD folder';
  dnCorpus      = 'HLCCAD corpus';
  dnCorpusMove  = 'HLCCAD corpus move';
  dnCorpusSize  = 'HLCCAD corpus size';
  dnCorpusLSide = 'HLCCAD corpus left side';
  dnCorpusRSide = 'HLCCAD corpus right side';
  dnCorpusBlock = 'HLCCAD corpus block';
  dnContact     = 'HLCCAD contact';
  dnText        = 'HLCCAD text';
  dnIO          = 'HLCCAD io';
  dnIOSize      = 'HLCCAD io size';
  dnValueMove   = 'HLCCAD value move';
  dnLineDraw    = 'HLCCAD line draw';
  dnEraser      = 'HLCCAD line eraser';
  dnBlockSelect = 'HLCCAD block select';
  dnBlockMove   = 'HLCCAD block move';
  dnLineMove    = 'HLCCAD line move';
  dnPointMove   = 'HLCCAD point move';
  dnItemMove    = 'HLCCAD item move';

Function MTypeToStr(T : byte) : string;
Function CTypeToStr(T : byte) : string;

implementation

Uses
  UExtDesigner;

Function MTypeToStr(T : byte) : string;
Begin
  Case T of
    mtIn  : Result:='IN';
    mtOut : Result:='OUT';
    mtBi  : Result:='BI';
    else Result:='?';
  End;
End;

Function CTypeToStr(T : byte) : string;
Begin
  Case T of
    ctLine   : Result:='LINE';
    ctDOT    : Result:='DOT';
    ctClk    : Result:='CLK';
    ctDOTClk : Result:='DOTCLK';
    ctBus    : Result:='BUS';
    ctDOTBus : Result:='DOTBUS';
  End;
End;

initialization
  FGSU:=Pos('SPRL\HLCCAD\BIN\HLCCAD.EXE',UpperCase(ParamStr(0)))>0;
end.
