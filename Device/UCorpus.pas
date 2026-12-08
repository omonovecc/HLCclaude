unit UCorpus;

interface

Uses
  MemoryWizard, IntTypes, uStrs,
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, UMessageWindow, SystemPlus,
  USystem, UProject, UPicture, UConsts, UBaseClass, Menus, UMath,
  UImageWithScroll, UPalette, UNet, UFontName, UDeviceParameter, UExtDesigner,
  ULayers, WindowsPlus, UHelp,
  {$IFNDEF NoAndrew}
  BaseClasses, PreModeling,
  {$ENDIF}
  Keys, UEnumerateType, UDelayEdit, Phrase, ULanguage, UMemorySet;

Const
  cbText                 = 'HLCCAD Corpus';
  cbContact              = 'HLCCAD Contact';
  cbCorpus               = 'HLCCAD Corpus';
  cbCorpusParameters_    = 'HLCCAD Corpus parameters_';
  cbCorpusParameters     = 'HLCCAD Corpus parameters';
  cbCorpusParametersName = 'HLCCAD Corpus parameters name';
  cbCorpusContact        = 'HLCCAD Corpus contacts';
  cbCorpusText           = 'HLCCAD Corpus text';
  cbCorpusBlock          = 'HLCCAD Corpus block';
  cfManual = 1;
  cfGen    = 2;

Type
  TCorpus  = class;
  TContact = class;

  TCorpusText = class(TBaseClass, ICorpusText)
  public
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
	// Color of text
	Function    GetColor : integer;                                 stdcall;
	Procedure   SetColor(S : integer);                              stdcall;
	// Style of text (TFontStyles)
	Function    GetStyle : TFontStyles;                             stdcall;
	Procedure   SetStyle(S : TFontStyles);                          stdcall;
	// Get Index (for ICorpus.DelText)
	Function    GetIndex : integer;                                 stdcall;
  public
	Text   : string;
	Size   : integer;
	Style  : TFontStyles;
	DX,DY  : integer;
	Owner  : TCorpus;
	Color  : byte;
	ISelf  : PCorpusText;
	DrawColor : TColor;

	Height,Width : integer;
	FDraw        : pointer;

	Constructor Create(AText : string; AX,AY : integer; AOwner : TCorpus);
	Constructor CreateFirst(aOwner : TCorpus);
	Destructor  Destroy; override;
	Function    ReadData(Stream : TNStream) : boolean;  override;
	Function    WriteData(Stream : TNStream) : boolean; override;
	Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);override;
	Function    CursorIn(X,Y : integer) : boolean;      override;
	Procedure   CreatePicture(Layer : TLayer);

	Procedure   MoveTo(X,Y : integer);

	Procedure   CopyToString(S : TINIStrings);          Override;
	Procedure   CopyFromString(S : TINIStrings);        Override;
	Function    CopyTo : TCorpusText;
  End;

  TContact = class(TBaseContact,IContact)
  public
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
	Function    GetMType : byte;                       virtual;     stdcall;
	Procedure   SetMType(S : byte);                    virtual;     stdcall;
	Function    GetPType : byte;                                    stdcall;
	Procedure   SetPType(S : byte);                                 stdcall;
	// Position of contact
	  // if contact on corpus
		//   X  - side of corpus (drXXXX)
		//   Y  - number of position on corpus
	  // if contact on scheme
		//   X,Y - position on scheme
	Function    GetPosition : TPoint;                  virtual;     stdcall;
	Procedure   SetPosition(S : TPoint);               virtual;     stdcall;
	// Side
	//   For corpus - side of corpus (drXXXX)
	//   For scheme - direction of contact (drLeft,drRight)
    Function    GetSide : integer;                     virtual;     stdcall;
    Procedure   SetSide(S : integer);                  virtual;     stdcall;
    //   Width - width of scheme contact
    Function    GetWidth : integer;                    virtual;     stdcall;
    Procedure   SetWidth(S : integer);                 virtual;     stdcall;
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
    // Get Index (for ICorpus.DelText)
    Function    GetIndex : integer;                    virtual;     stdcall;
    // Edit parameters
    Function    DoEdit : boolean;                                   stdcall;
    Procedure   SetParams(aCaption,aName : PChar; aDimension,aCType,aMType,aPType : integer); stdcall;
  protected
    FY                 : integer;
    FCType             : byte;
    FMType             : byte;
    FPType             : byte;
    FDimension         : integer;
    FColor             : byte;
	FSide              : byte;
//    FTransferType      : TEnumType;
//    FSystem            : byte;
    FModelType         : byte;
    FValue,FNewValue   : string;
    FDraw              : pointer;
    Procedure   SetValue(aValue : string); virtual;
    Function    GetValue : string;         virtual;
    Procedure   SetNewValue(S : string);
    Procedure   SetColor(C : byte);        virtual;
    Function    GetRealPosition : TPoint;      virtual;
    Function    GetHideValue : boolean;
    Function    GetSelfHideValue : boolean;
    Procedure   SetHideValue(F : boolean);
    Function    GetIsCanSendValue : boolean;
    Function    GetIsCanReciveValue : boolean;
    Function    GetIsCanZ : boolean;
    Function    GetIsCanIO : boolean;
    Function    GetMTypeR : byte;
  public
    Version        : integer;
    ISelf          : PContact;
    MagicWord      : integer;
    Caption,Name,outValue,{EnumName,}BusName,LName : string;
    FValueRect      : TRect;
    Hub             : TBaseClass;
    Owner           : TCorpus;
    Delay           : longint;
    OutValueChanged : boolean; // Output value was changed
    {$IFNDEF NoAndrew}
    PreModelingInfo : TContactPreModeling;
    {$ENDIF}
    LocalPos        : TPoint;
    OutputType      : TOutputType;

    property ADraw     : pointer read FDraw       write FDraw;
	property Side      : byte    read FSide       write FSide;
    property Y         : integer read FY          write FY;
	property CType     : byte    read FCType      write FCType;
    property MType     : byte    read FMType      write FMType;
    property MTypeR    : byte    read GetMTypeR;
    property PType     : byte    read FPType      write FPType;
    property Dimension : integer read FDimension  write SetDimension;
    property Position  : TPoint  read GetRealPosition;
    property Color     : byte    read FColor      write SetColor;
    property ValueRect : TRect   read FValueRect  write FValueRect;
    property Value     : string  read GetValue    write SetValue;
    property NewValue  : string  read FNewValue   write SetNewValue;
    property HideValue        : boolean read GetHideValue write SetHideValue;
    property SelfHideValue    : boolean read GetSelfHideValue;
    property IsCanSendValue   : boolean read GetIsCanSendValue;
    property IsCanReciveValue : boolean read GetIsCanReciveValue;
    property IsCanZ           : boolean read GetIsCanZ;
    property IsCanIO          : boolean read GetIsCanIO;
    Constructor Create(AName : string;
                       ASide : byte;
                       AY    : integer;
                       ACType,AMType : byte;
                       ADim   : integer;
                       AOwner : TCorpus);
    Constructor CreateFirst(aOwner : TCorpus);
    Destructor  Destroy; Override;
    Function    ReadData(Stream : TNStream) : boolean;  Override;
    Function    WriteData(Stream : TNStream) : boolean; Override;
    Procedure   DrawValue(Image : TImageWithScroll; Palette : TPalette);             virtual;
    Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);                  override;
    Procedure   Draw_(Image : TImageWithScroll; Palette : TPalette);
    Procedure   CreatePicture(Layer : TLayer);                                       virtual;

    Function    CursorIn(X,Y : integer) : boolean;                                   override;
	Function    CopyTo : pointer;                                                    virtual;

    Function    Compare(C : TContact) : boolean;

    Procedure   PrepareModeling;
	Procedure   MakeHub(Net : TBaseClass);

    Procedure   CopyToString(S : TINIStrings);          Override;
	Procedure   CopyFromString(S : TINIStrings);        Override;
  End;

  //////////////////// TCorpus ////////////////////
  TErrorParams = record
	aError   : TMessageType;
	aMsg     : string;
	aContact : TContact;
  End;

  TCorpus = class({$IFNDEF NoAndrew}TBaseCorpus{$ELSE}TBaseClass{$ENDIF},ICorpus)
  public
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
	Function    FindParameter(aName : PChar; Var P : ICorpusParameter) : boolean; stdcall;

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

	// Make copy of corpus
	Procedure   Assign(Corpus : ICorpus);                           stdcall;
    // Get project file name
    Function    GetProjectFileName : PChar;                         stdcall;
    // Get device properties
    Function    GetDeviceProperties(Index : integer) : PChar;       stdcall;
    // Set device properties
    Procedure   SetDeviceProperties(Index : integer; S : PChar);    stdcall;

    // Get additional info about parameter
    // Index = 1 - if type is cptProject then return ESI file from Project
    function    GetParameterInfo(Param : ICorpusParameter; Index : integer) : Pointer; stdcall;

    Function    GetSelf : pointer;                                  stdcall;
  private
    Function  GetProjectName : string;
    Procedure SetProjectName(S : string);
    Function  GetBounds_ : TRect;
    Procedure SetBounds_(B : TRect);
    Function  TextCount : integer;
    Function  GetContact_(Index : integer) : TContact;
    Procedure SetContact(Index : integer; C : TContact);
    Procedure SetColor(C : byte);
    Function  GetParam(Index : integer) : string;
    Procedure SetParam(Index : integer; S : string);
    Function  GetTok(Index : integer) : real;
    Procedure SetTok(Index : integer; T : real);
    Function  GetText_(Index : integer) : TCorpusText;
    Function  GetCountContact : integer;
	Function  GetCountText : integer;
    Function  GetParamName : string;
    Procedure SetParamName(S : string);
    Function  GetHeight : integer;
    Function  GetWidth : integer;
    Function  GetBlock(Index : integer) : integer;
    Function  GetCountBlock : integer;
	Function  GetIndex : integer;
	Function  GetHideCValue : boolean;
	Procedure SetHideCValue(F : boolean);
	Function  GetHideSValue : boolean;
	Procedure SetHideSValue(F : boolean);
	Function  GetRef : boolean;
	Procedure SetRef(F : boolean);
	Function  GetVHDLAbsent : boolean;
	Procedure SetVHDLAbsent(F : boolean);
	Function  GetModelingEnabled : boolean;
  public
	Function    GetModelType_(Model : word) : boolean;
	Procedure   SetModelType_(Model : word; Enable : boolean);
  private
	FDrawBounds                        : TRect;
	FModelType                         : integer;
	FInternalScheme                    : pointer;
	FDraw                              : pointer;
  public
//    ISelf                              : PCorpus;
        OldZoomScale                       : Double;
        Zoom                               : double;
        Step,Step2,Step4                   : integer;
	FParameters                        : TDeviceParameters;
	MagicWord                          : integer;
	FBlocks                            : TList;
	Name,FileName,Comment,LName,MName  : string;
	FBounds                            : TRect;
	FContact,FText                     : TNList;
	FParam                             : TStringList;
	FColor                             : byte;
	FTok                               : array[0..3] of real;
	Delay                              : TTime;
	Project                            : TProject;
	CreationFlag                       : word;
	Time                               : TDateTime;
	Owner                              : Pointer;
	NotSave,Modified                   : boolean;
	OldPos                             : TPoint;
    Net                                : TNet;
    PicBlack,PicWhite                  : TPic;
    LSide,RSide                        : integer;
    MemorySet                          : TMemorySet; // Тип памяти

    Enabled         : boolean;
    ErrorParams     : TErrorParams;

    Ptr                                : Pointer;

    // Имя проекта
    property ADraw                       : pointer     read FDraw            write FDraw;
    property ProjectName                 : string      read GetProjectName   write SetProjectName;
    property ParamName                   : string      read GetParamName     write SetParamName;
    property Bounds                      : TRect       read GetBounds_       write SetBounds_;
    property Contact[Index : integer]    : TContact    read GetContact_      write SetContact; default;
    property Contacts                    : TNList      read FContact;
    property Color                       : byte        read FColor           write SetColor;
    property Parameters[Index : integer] : string      read GetParam         write SetParam;
    property Tok[Index : integer]        : real        read GetTok           write SetTok;
    property Text[Index : integer]       : TCorpusText read GetText_;
    property CountContact                : integer     read GetCountContact;
    property CountText                   : integer     read GetCountText;
    property Height                      : integer     read GetHeight;
    property Width                       : integer     read GetWidth;
    property IndexOf                     : integer     read GetIndex;
    property ModelType[Index : word]     : boolean     read GetModelType_     write SetModelType_;
    property ModelTypeInt                : integer     read FModelType write FModelType;
    property ModelingEnabled             : boolean     read GetModelingEnabled;

    property DParameters                 : TDeviceParameters read FParameters;

    property HideCorpusValue             : boolean     read GetHideCValue write SetHideCValue;
    property HideSchemeValue             : boolean     read GetHideSValue write SetHideSValue;
    property Reference                   : boolean     read GetRef        write SetRef;
    property VHDLAbsent                  : boolean     read GetVHDLAbsent write SetVHDLAbsent;
    property DrawBounds                  : TRect       read FDrawBounds;

    {
      Blocks[1] получить смещение для 1 разделителя

      Blocks[-1]:=5 добавить новый разделитель
      Blocks[ 1]:=-1 удалить 1 разделитель
    }
    property Blocks[Index : integer]     : integer     read GetBlock;
    property CountBlock                  : integer     read GetCountBlock;
    Procedure SetBlock(Side : byte; Index : integer);
    Function  IndexOfBlock(Side : byte; y : integer) : integer;
    Procedure CopyBlockFrom(List : TList);

    Function    FindDLLParams(var aFileName,aProcName : string) : boolean;
    Procedure   CheckMagic;
    { Методы }
    Constructor Create_;
    Constructor Create(AName,AFileName,AProjectName : string; ABounds : TRect; AOwner : pointer);
    Constructor CreateFirst(AProject,AFile : string; AOwner : Pointer);
    Constructor CreateFromProject(P : TProject; AFileName : string; AOwner : Pointer);
    Destructor  Destroy;                                                             override;
    Function    ReadData(Stream : TNStream) : boolean;                               override;
    Function    WriteData(Stream : TNStream) : boolean;                              override;

    // Draw
    Procedure   CreatePicture(Layer : TLayer);
    Procedure   UpdatePalette;
    Procedure   UpdatePicture;

    Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);                  override;
    Procedure   ReSize(FZoomScale : Double; OldFZoomScale : Double);                 override;
    Procedure   Update(Image : TImageWithScroll; Palette : TPalette);
    Function    CursorIn(X,Y : integer) : boolean;                                   override;
    Function    Save : boolean; stdcall;
    Function    FullName(FileName : string) : string;
    function    GetRelativePath(const FileName : string) : string;
    function    SetRelativePath(const FileName : string) : string;

	//Procedure   SetState(AState : word; F : boolean);
	//Function    GetState(AState : word) : boolean;

    Procedure   ShowHelp;

    Function    NewPin : TContact;

    Procedure   DirError;
    Procedure   Error(aError : TMessageType; aMsg : string; aContact : TContact);
    Procedure   MoveTo(dx,dy : integer; Elastic : boolean);
    Procedure   Move(X,Y : integer);
    Procedure   CheckLine;
    Procedure   TruncateItems;
    Procedure   MakeHubs(Net : TBaseClass);
    Function    MakeLocal(Var X,Y : integer) : boolean;
    Function    FindContactAtPos(X,Y : integer) : TContact;
    Function    FindTextAtPos(X,Y : integer) : TCorpusText;
    Function    GetContactAt(Side : byte; Y : integer) : TContact;
    Function    GetFreePlaceForContact(MType : byte; Var Side : byte; Var Y : integer) : boolean;
    Function    GetSideWidth(aSide : integer) : integer;

    Function    Compare(C : TCorpus) : boolean;

    Procedure   AddContact(C : TContact);
    Procedure   DeleteContact(C : TContact);

    Function    FindContactByName(aName : string; Var aContact : TContact) : boolean;
    Procedure   PrepareModeling;

    Function    GetContactByID(ID : TID) : TContact;
    Function    GetIDByContact(Contact : TContact) : TID;

    Procedure   MakeImage(Image : TImageWithScroll; Palette : TPalette);
    Procedure   ClearImage;

    Procedure   CopyParameters(C : TCorpus);
    Procedure   CopyToString(S : TINIStrings);                                       override;
    Procedure   CopyFromString(S : TINIStrings);                                     override;
    Function    CopyTo : TCorpus;
  End;

Procedure AnnotateToFile(Project : TProject; AnnName,TMPFileName : string);
Procedure FileToAnnotate(Project : TProject; AnnName,TMPFileName : string);
Procedure StringToAnnotate(Project : TProject; Const AnnName,Text : string);

implementation

Uses
  UBus, UCLConsts, UScheme, UProjectInspector, UCPU, UContactParameters,
  UDrawDevice, uWInterEditor,
  {$IFNDEF NoEditor}
  UDeviceEditor,
  {$ENDIF}
  UMain;

Const
  cBufStr : string = '';

{ TCorpusText }
//////////////////// TCorpusText ////////////////////
Function    TCorpusText.GetVersion : integer;
Begin
  Result:=0;
End;
Function    TCorpusText.GetText : PChar;
Begin
  Result:=PChar(Text);
End;
Procedure   TCorpusText.SetText(S : PChar);
Begin
  Text:=S;
End;
Function    TCorpusText.GetPosition : TPoint;
Begin
  Result:=Point(DX,DY);
End;
Procedure   TCorpusText.SetPosition(P : TPoint);
Begin
  DX:=P.X; DY:=P.Y;
End;
Function    TCorpusText.GetSize : integer;
Begin
  Result:=Size;
End;
Procedure   TCorpusText.SetSize(S : integer);
Begin
  Size:=S;
End;
Function    TCorpusText.GetColor : integer;
Begin
  Result:=Integer(DrawColor);
End;
Procedure   TCorpusText.SetColor(S : integer);
Begin
  DrawColor:=TColor(S);
End;
Function    TCorpusText.GetStyle : TFontStyles;
Begin
  Result:=Style;
End;
Procedure   TCorpusText.SetStyle(S : TFontStyles);
Begin
  Style:=S;
End;
// Get Index (for ICorpus.DelText)
Function    TCorpusText.GetIndex : integer;
Begin
  Result:=Owner.FText.IndexOf(Self);
End;

Constructor TCorpusText.Create(AText : string; AX,AY : integer; AOwner : TCorpus);
Begin
  Inherited Create;
  _AddRef;
  ClipName:=cbText;
  Text:=aText;
  DX:=aX; DY:=aY; Owner:=aOwner;
  Size:=GetRegInt('History\TextSize',8,True);
  DrawColor:=GetRegInt('History\TextColor',clBlack,True);
  Style:=TFontStyles(Byte(GetRegInt('History\TextStyle',0,True)));
  Height:=0; Width:=0;
  Color:=dcNormal;
  GetMem(ISelf,SizeOf(ICorpusText)); FillChar(ISelf^,SizeOf(ICorpusText),0);
  ISelf^:=Self;
End;

Destructor  TCorpusText.Destroy;
Begin
  FreeMem(ISelf);
  Inherited;
End;

Constructor TCorpusText.CreateFirst(aOwner : TCorpus);
Begin
  Create('',0,0,aOwner);
End;

Function    TCorpusText.ReadData(Stream : TNStream) : boolean;
Var V : word;
Begin
  With Stream do
    Begin
      V:=ReadWord;
      if V>2 then InvalidNumberVersion(2);
      GlobalV:=V;
      Text:=ReadStr;
      Self.Size:=ReadInt;
      if V<2 then
        Self.Size:=Round(Self.Size*1.8);
      if V>0 then Read(DrawColor,SizeOf(DrawColor))
        else DrawColor:=clBlack;
      Read(Style,SizeOf(Style));
      DX:=ReadInt;
      DY:=ReadInt;
    End;
  Result:=True;
End;

Function    TCorpusText.WriteData(Stream : TNStream) : boolean;
Begin
  With Stream do
    Begin
      WriteWord(2);
      WriteStr(Text);
      WriteInt(Self.Size);
      Write   (DrawColor,SizeOf(DrawColor));
      Write   (Style,SizeOf(Style));
      WriteInt(DX);
      WriteInt(DY);
    End;
  Result:=True;
End;

Procedure   TCorpusText.Draw;
Var
  B : TRect;
  C : longint;
  Zoom : double;
Begin
//  Image.Canvas.Font.Size:=CharSize;
  Zoom:=1;
  if (Owner<>nil)  then
    Zoom:=TCorpus(Owner).Zoom;
  B:=Owner.Bounds;
  With Image do
    Begin
      if Color=dcNormal then
        Begin
          if FFixedCorpusText then C:=FFixedCorpusTextColor
            else C:=DrawColor;
        End
      else C:=Palette[clCorpusDrag].Color;
      if Palette.IsBlack then C:=clBlack;
      With Canvas do
        Begin
          Font.Height:=Round(Zoom*Size);      //TScheme(Owner)
          Font.Style:=Style;
          //!Font.Name:=fnCorpusText;
          Self.Height:=TextHeight(Text);
          Self.Width:=TextWidth(Text);
        End;
      TextOut(B.Left+Round(Zoom*DX),B.Top+Round(Zoom*DY),Text,C,C);     //TScheme(Owner)
      Canvas.Font.Style:=[];
    End;
End;

Function    TCorpusText.CursorIn(X,Y : integer) : boolean;
Var B : TRect;
Begin
  B:=Owner.Bounds;
  MoveRect(B,DX,DY);
  B.Right:=B.Left+Width;
  B.Bottom:=B.Top+Height;
  Result:=PointInRect(Point(X,Y),B);
End;

Procedure   TCorpusText.CreatePicture(Layer : TLayer);
begin
  if Assigned(FDraw) then Exit;
  FDraw:=TDrawString2.Create(Layer,clBlue,NilRect);
  With TDrawString(FDraw) do
    begin
      Delta:=Point(Self.dx,Self.dy);
      Text:=Self.Text;
      Visible:=True;
      OwnerRelation:=True;
      DrawMoveOwner:=True;
      Gridable:=False;
    end;
  TDrawBase(Owner.FDraw).AddItem(FDraw);
end;

Procedure   TCorpusText.MoveTo(X,Y : integer);
Var B : TRect;
Begin
  B:=Owner.Bounds;
  DX:=X-B.Left; DY:=Y-B.Left;
  DX:=Max(0,Min(DX,B.Right-B.Left-Width));
  DY:=Max(0,Min(DY,B.Bottom-B.Top-Height));
End;

Procedure   TCorpusText.CopyToString(S : TINIStrings);
Begin
  Inherited CopyToString(S);
  S.Values['Text' ]:=Text;
  S.Values['Size' ]:=IntToStr      (Size     );
  S.Values['Style']:=FontStyleToStr(Style    );
  S.Values['Color']:=IntToStr      (DrawColor);
  S.Values['DX'   ]:=IntToStr      (DX       );
  S.Values['DY'   ]:=IntToStr      (DY       );
End;

Procedure   TCorpusText.CopyFromString(S : TINIStrings);
Begin
  Inherited CopyFromString(S);
  Text     :=               S.Values['Text'];
  Size     :=StrToInt      (S.Values['Size' ]);
  Style    :=StrToFontStyle(S.Values['Style']);
  DrawColor:=StrToInt      (S.Values['Color']);
  DX       :=StrToInt      (S.Values['DX'   ]);
  DY       :=StrToInt      (S.Values['DY'   ]);
End;

Function    TCorpusText.CopyTo : TCorpusText;
Begin
  Result:=TCorpusText.Create(Text,DX,DY,Owner);
  try
    Result.FFlags   :=FFlags;
    Result.Size     :=Size;
    Result.Style    :=Style;
    Result.DrawColor:=DrawColor;
  except
    Result.Free; raise;
  End;
End;

{ TContact }
//////////////////// TContact ////////////////////
// Interface version
Function    TContact.GetVersion : integer;
Begin
  Result:=0;
End;
// Caption of contact (visible name)
Function    TContact.GetCaption : PChar;
Begin
  Result:=PChar(Caption);
End;
Procedure   TContact.SetCaption(S : PChar);
Begin
  Caption:=S;
End;
// Name of contact (modeling name)
Function    TContact.GetName : PChar;
Begin
  Result:=PChar(Name);
End;
Procedure   TContact.SetName(S : PChar);
Begin
  Name:=S;
End;
// Link name of contact
Function    TContact.GetLinkName : PChar;
Begin
  Result:=PChar(BusName);
End;
Procedure   TContact.SetLinkName(S : PChar);
Begin
  BusName:=S;
End;
// Contacts types (ctXXXX,mtXXXX,ptXXXX)
Function    TContact.GetCType : byte;
Begin
  Result:=FCType;
End;
Procedure   TContact.SetCType(S : byte);
Begin
  FCType:=S;
End;
Function    TContact.GetMType : byte;
Begin
  Result:=FMType;
End;
Procedure   TContact.SetMType(S : byte);
Begin
  FMType:=S;
End;
Function    TContact.GetPType : byte;
Begin
  Result:=FPType;
End;
Procedure   TContact.SetPType(S : byte);
Begin
  FPType:=S;
End;
// Position of contact
  // if contact on corpus
    //   X  - side of corpus (drXXXX)
    //   Y  - number of position on corpus
  // if contact on scheme
    //   X,Y - position on scheme
Function    TContact.GetPosition : TPoint;
Begin
  Result:=Point(Side,FY);
End;
Procedure   TContact.SetPosition(S : TPoint);
Begin
  Side:=S.X;  FY:=S.Y;
End;
// Side
//   For corpus - side of corpus (drXXXX)
//   For scheme - direction of contact (drLeft,drRight)
Function    TContact.GetSide : integer;
Begin
  Result:=FSide;
End;
Procedure   TContact.SetSide(S : integer);
Begin
  FSide:=S;
End;
//   Width - width of scheme contact
Function    TContact.GetWidth : integer;
Begin
  Result:=0;
End;
Procedure   TContact.SetWidth(S : integer);
Begin
End;
// Contacts dimension
Function    TContact.GetDimension : integer;
Begin
  Result:=FDimension;
End;
Procedure   TContact.SetDimension(S : integer);
Begin
  FDimension:=S;
  OutputType.Dimension:=S;
End;
// Contacts output value parameters
// Notation
Function    TContact.GetNotation : integer;
Begin
  Result:=OutputType.System;
End;
Procedure   TContact.SetNotation(S : integer);
Begin
  OutputType.System:=S;
End;
// Flags to use enumerate types
Function    TContact.GetEnumEnable : boolean;
Begin
  Result:=OutputType.EnumEnable;
End;
Procedure   TContact.SetEnumEnable(S : boolean);
Begin
  OutputType.EnumEnable:=S;
End;
// Name of enumerates type
Function    TContact.GetEnumName : PChar;
Begin
  Result:=PChar(OutputType.EnumName);
End;
Procedure   TContact.SetEnumName(S : PChar);
Begin
  OutputType.EnumName:=S;
End;
// Position
Function    TContact.GetValuePosition : TPoint;
Begin
  Result:=ValueRect.TopLeft;
End;
Procedure   TContact.SetValuePosition(S : TPoint);
Begin
  FValueRect.TopLeft:=S;
  FValueRect.BottomRight:=POint(-1,-1);
End;
// Get Index (for ICorpus.DelText)
Function    TContact.GetIndex : integer;
Begin
  Result:=Owner.FContact.IndexOf(Self);
End;

Function    TContact.DoEdit : boolean;
Begin
  try
    {$IFDEF NewEditor}
    EditContactParameters(Self,Point(0,0));
    {$ELSE}
    TContactParametersForm.Create_(Self,True,Owner=nil).Release;
    {$ENDIF}
    Result:=True;
  except
    Result:=False;
  End;
End;

Procedure   TContact.SetParams(aCaption,aName : PChar; aDimension,aCType,aMType,aPType : integer);
begin
  Caption:=aCaption;
  Name:=aName;
  Dimension:=aDimension;
  CType:=aCType;
  MType:=aMType;
  PType:=aPType;
end;

Constructor TContact.Create(
                       AName : string;
                       ASide : byte;
                       AY    : integer;
                       ACType,AMType : byte;
                       ADim   : integer;
                       AOwner : TCorpus);
Begin
  Inherited Create;
  _AddRef;
  OutputType:=TOutputType.Create;
  ClipName:=cbContact;
  Owner:=AOwner;
  Name:=AName;
  Caption:=Name;
  Side:=ASide;
  Y:=AY;
  CType:=ACType;
  MType:=AMType;
  Dimension:=ADim;
  Color:=dcNormal;
  ValueRect:=Rect(0,-5,-1,0);

  OutputType.System:=16;
  Delay:=0;
  GetMem(ISelf,SizeOf(PContact)); FillChar(ISelf^,SizeOf(IContact),0);
  ISelf^:=Self;
End;

Constructor TContact.CreateFirst(aOwner : TCorpus);
Begin
  Create('',2,2,0,0,0,aOwner);
End;

Destructor  TContact.Destroy;
Begin
  {$IFNDEF NoAndrew}
  PreModelingInfo.Free;
  {$ENDIF}
  {$IFNDEF NoVHDL}
//  VHInfo.Free;
  {$ENDIF}
  OutputType.Free;
  FreeMem(ISelf);
  if Assigned(Hub) then THub(Hub).Contact:=nil;
  Inherited Destroy;
End;

Function    TContact.ReadData(Stream : TNStream) : boolean;
Var V : byte;
Begin
  V:=Stream.ReadByte;
  if V>6 then InvalidNumberVersion(5);
  Inherited ReadData(Stream);
  Name        :=Stream.ReadStr;
  if V>0 then Caption:=Stream.ReadStr
    else Caption:=Name;
  if V>1 then BusName:=Stream.ReadStr;
  Y             :=Stream.ReadInt;
  {$IFDEF NewEditor}
  if not (Self is TIOContact) then Y:=Y*2+1;
  {$ENDIF}

  CType         :=Stream.ReadByte;
  MType         :=Stream.ReadByte;
  if V<4 then
    Begin
      Case MType of
        mtBI : PType:=ptZ;
        mtZ  : Begin PType:=ptZ;  MType:=mtOut; End;
        mtOC : Begin PType:=ptOC; MType:=mtBI; End;
        mtOE : Begin PType:=ptOE; MType:=mtBI; End;
        else PType:=ptNone;
      End;
    End
  else
    PType:=Stream.ReadByte;
  Dimension     :=Stream.ReadInt;
  Side          :=Stream.ReadByte;
  FValueRect.TopLeft:=Stream.ReadPoint;
  OutputType.System:=Stream.ReadByte;
  Delay         :=Stream.ReadLongint;
  OutputType.EnumName:=Stream.ReadStr;
  if V>4 then
    OutputType.EnumEnable:=Stream.ReadBoolean
  else
    OutputType.EnumEnable:=Flags[4];
  if V>5 then
    OutputType.LeadingZero:=Stream.ReadBoolean;
  if V>2 then MagicWord:=Stream.ReadInt else MagicWord:=-1;
  ReadData:=True;
End;

Function    TContact.WriteData(Stream : TNStream) : boolean;
Begin
  Stream.WriteByte   (6);
  Inherited WriteData(Stream);
  Stream.WriteStr    (Name);
  Stream.WriteStr    (Caption);
  Stream.WriteStr    (BusName);
  Stream.WriteInt    (Y);
  Stream.WriteByte   (CType);
  Stream.WriteByte   (MType);
  Stream.WriteByte   (PType);
  Stream.WriteInt    (Dimension);
  Stream.WriteByte   (Side);
  Stream.WritePoint  (ValueRect.TopLeft);
  Stream.WriteByte   (OutputType.System);
  Stream.WriteLongint(Delay);
  Stream.WriteStr    (OutputType.EnumName);
  Stream.WriteBoolean(OutputType.EnumEnable);
  Stream.WriteBoolean(OutputType.LeadingZero);
  Stream.WriteInt    (MagicWord);
  WriteData:=True;
End;

Procedure   TContact.DrawValue;
Var
  CF,CT : longint;
  SS    : string;
Begin
  if (Owner.Color=dcNormal) and (Color=dcNormal) and (not OutValueChanged) then
    Begin CT:=Palette[clContactValue].Color; End
  else
    Begin CT:=Palette[clCorpusDrag].Color; End;
  CF:=Palette[clSpace].Color;
  With Image do
    Begin
      SS:=outValue;
      if Length(SS)=0 then outValue:='?';
      { Set size Value }
      FValueRect.BottomRight:=
        Point(Canvas.TextWidth(SS),Canvas.TextHeight(SS));
      if Side<>drLeft then
        TextOut(Position.X+ValueRect.Left+Step,
          Position.Y+ValueRect.Top-2,SS,CT,CF)
      else
        TextOut(Position.X+ValueRect.Left-ValueRect.Right,
          Position.Y+ValueRect.Top-2,SS,CT,CF);
    End;
End;

Procedure   TContact.Draw;
Var
  R            : TRect;
  CF,CT,CI     : TColor;
  SS           : string;
  S,F,D,H,I,DD : integer;
  aUpper       : boolean;
  P1,P2        : TPoint;
  Step,Step2,Step4,Gap  : integer;
  CC           : TCorpus;
  Zoom         : double;
Begin
  Zoom:=BaseZoom;
  Step:=UConsts.Step;
  Step2:=UConsts.Step2;
  Step4:=UConsts.Step4;
  CC:=TCorpus(Owner);
  if(CC<>nil)then
  begin
  Zoom:=CC.Zoom;
  Step:=CC.Step;
  Step2:=CC.Step2;
  Step4:=CC.Step4;
  end;
  Gap:=Round(LineWidth*Zoom);
  R:=Owner.Bounds;
  H:=Step div 2;
  if (Owner.Color=dcNormal) then
    Begin
      Case Color of
        dcDrag   : CI:=Palette[clCorpusDrag       ].Color;
        dcError  : CI:=Palette[clContactNotConnect].Color;
        dcSelect : CI:=Palette[clContactSelect    ].Color;
        else       CI:=Palette[clContactFrame     ].Color;
      End;
    End
  else CI:=Palette[clCorpusDrag].Color;
  CT:=Palette[clContactText].Color;
  With Image do
    Begin
      If Side in [drLeft,drRight] then D:=R.Top+Step*Y+H
        else D:=R.Left+Step*Y+H;
      InttoGrid(D,Step2);
      Case Side of
        drLeft  : Begin S:=R.Left;   F:=S-H; End; //HERE
        drRight : Begin S:=R.Right;  F:=S+H; End;
        drUp    : Begin S:=R.Top;    F:=S-H; End;
        drDown  : Begin S:=R.Bottom; F:=S+H; End;
        else Exit;
      End;
      // Рисуем вход контакта
      Canvas.Pen.Width:=Round(LineWidth*Zoom);
      if Side in [drLeft,drRight] then
        Begin
          P1:=Point(S,D); P2:=Point(F,D);
          if Side=drLeft then
            Begin
              Dec(P1.X); Dec(P2.X);
            End else Inc(P1.X);
        End
      else
        Begin
          P1:=Point(D,S); P2:=Point(D,F);
          if Side=drUp then Dec(P1.Y) else Inc(P1.Y);
        End;
      if Side in [drLeft,drRight] then
        Begin
          if CType in [ctBus,ctDOTBus] then
            Begin
              Line(P1.X,P1.Y  ,P2.X,P2.Y  ,CI);
              Line(P1.X,P1.Y+Gap,P2.X,P2.Y+Gap,CI);
              Line(P1.X,P1.Y-Gap,P2.X,P2.Y-Gap,Palette[clBusFrame].Color);
              Line(P1.X,P1.Y+2*Gap,P2.X,P2.Y+2*Gap,Palette[clBusFrame].BkColor);
            End
          else
            Begin
              Line(P1.X,P1.Y  ,P2.X,P2.Y  ,CI);
              Line(P1.X,P1.Y-Gap,P2.X,P2.Y-Gap,Palette[clLineFrame].Color);
              Line(P1.X,P1.Y+Gap,P2.X,P2.Y+Gap,Palette[clLineFrame].BkColor);
            End;
        End
      else
        Begin
          if CType in [ctBus,ctDOTBUS] then
            Begin
              Line(P1.X  ,P1.Y,P2.X  ,P2.Y,CI);
              Line(P1.X+Gap,P1.Y,P2.X+Gap,P2.Y,CI);
              Line(P1.X-Gap,P1.Y,P2.X-Gap,P2.Y,Palette[clBusFrame].Color);
              Line(P1.X+2*Gap,P1.Y,P2.X+2*Gap,P2.Y,Palette[clBusFrame].BkColor);
            End
          else
            Begin
              Line(P1.X  ,P1.Y,P2.X  ,P2.Y,CI);
              Line(P1.X-Gap,P1.Y,P2.X-Gap,P2.Y,Palette[clLineFrame].Color);
              Line(P1.X+Gap,P1.Y,P2.X+Gap,P2.Y,Palette[clLineFrame].BkColor);
            End;
        End;
      // Рисуем тип контакта
      if (CType in [ctDOT,ctDOTBUS]) or
        (Not NewContactStyle and (CType=ctDOTCLK) ) then
        Begin
          if Side in [drLeft,drUp] then I:=S-2*Gap else I:=S+2*Gap;
          Canvas.Brush.Color:=Palette[clSpace].Color;
          Canvas.Pen.Width:=Round(LineWidth*Zoom);
          if Side in [drLeft,drRight] then
            Circle(I,D,Step4,CI,Canvas.Brush.Color)
          else
            Circle(D,I,Step4,CI,Canvas.Brush.Color);
          Canvas.Pen.Width:=Round(LineWidth*Zoom);
        End;
      // Рисуем фронты
      if CType in [ctCLK,ctDOTCLK] then
        Begin
          if CType=ctCLK then DD:=1 else DD:=-1;
          if NewContactStyle then
            Case Side of
              drLeft  : Line(S+(H div 2)*DD,D-H div 2,S-(H div 2)*DD,D+H div 2,CI);
              drRight : Line(S-(H div 2)*DD,D-H div 2,S+(H div 2)*DD,D+H div 2,CI);
              drUp    : Line(D+H div 2,S+(H div 2)*DD,D-H div 2,S-(H div 2)*DD,CI);
              drDown  : Line(D-H div 2,S+(H div 2)*DD,D+H div 2,S-(H div 2)*DD,CI);
            End
          else
            if Side in [drLeft,drRight] then
              Begin
                Line(S,D-H div 2,S+Sign(S-F)*H,D,CI);
                Line(S,D+H div 2,S+Sign(S-F)*H,D,CI);
              End
            else
              Begin
                Line(D-H div 2,S,D,S+Sign(S-F)*H,CI);
                Line(D+H div 2,S,D,S+Sign(S-F)*H,CI);
              End;
        End;
      { Рисуем название }
      SS:=Self.Caption;
      if Length(SS)>0 then
        Begin
          aUpper:=(SS[1]='^');
          if aUpper then SS:=Copy(SS,2,Length(SS));
        End else aUpper:=False;
      if Length(SS)>0 then
        Begin
          //!Canvas.Font.Name :=Palette[clContactText].FontName;
          Canvas.Font.Size :=Round(Zoom*Palette[clContactText].Size);    //TScheme(Owner)
          Canvas.Font.Style:=Palette[clContactText].FontStyles;
          CF:=Palette[clCorpusFrame].Color;
          Case Side of
            drLeft,drRight :
              Begin
                if Side=drLeft then I:=S+4*Gap
                  else I:=S-Canvas.TextWidth(SS)-4*Gap;
                TextOut(I,D-H+(Step-Canvas.TextHeight(SS)) div 2,SS,CT,CF);
                if aUpper then
                  Line(I,D-H+(Step-Canvas.TextHeight(SS)) div 2,
                    I+Canvas.TextWidth(SS),D-H+(Step-Canvas.TextHeight(SS)) div 2,
                    Canvas.Font.Color);
              End;
            else
              Begin
                if Side=drDown then I:=S-4*Gap
                  else I:=S+Canvas.TextWidth(SS)+4*Gap;
                VTextOut(D-H+(Step-Canvas.TextHeight(SS)) div 2,I,SS,CT,CF);
                if aUpper then
                  Line(D-H+(Step-Canvas.TextHeight(SS)) div 2,I,
                    D-H+(Step-Canvas.TextHeight(SS)) div 2,I+Canvas.TextWidth(SS),
                    Canvas.Font.Color);
              End;
            End;
        End;
      if Dimension>1 then
        Begin
          SS:=IntToStr(Dimension);
          CI:=Palette[clContactDimension].Color;
          //!Canvas.Font.Name :=Palette[clContactDimension].FontName;
          Canvas.Font.Size :=Round(Zoom*Palette[clContactDimension].Size);   //TScheme(Owner)
          Canvas.Font.Style:=Palette[clContactDimension].FontStyles;
          CF:=Palette[clSpace].Color;
          D:=D-Canvas.TextHeight(SS);
          Case Side of
            drLeft  : Begin TextOut(F-Canvas.TextWidth(SS)+Step2-2*Gap,D,SS,CI,CF); End;
            drRight : Begin TextOut(F-Step2+2*Gap,D,SS,CI,CF); End;
            drUp    : Begin VTextOut(D,F+Step2-2*Gap,SS,CI,CF); End;
            drDown  : Begin VTextOut(D,F-Step2+2*Gap+Canvas.TextWidth(SS),SS,CI,CF); End;
          End;
        End;
      if Not Assigned(Self.Owner) then Exit;
      // Contact name
      if Not Assigned(Self.Owner.Owner) then Exit; // Если это не на схеме
      if Image.Tag=1 then Exit;

      if Assigned(Self.Hub) then Exit;
      SS:=BusName;
      if Length(SS)=0 then Exit;
      Canvas.Font.Size :=Round(Zoom*Palette[clLineName].Size);       //TScheme(Owner)
      Canvas.Font.Style:=Palette[clLineName].FontStyles;
      CI:=Palette[clLineName].Color;
      {Case Side of
        drLeft  : DrawBusName(Image,Point(Position.X-Round(9*(Zoom-2)),Position.Y-Round(Step/Zoom*Y)+Step*Y+Step),Side,SS,CI);
        drRight : DrawBusName(Image,Point(Position.X+Step2,Position.Y-Round(Step/Zoom*Y)+Step*Y+Step),Side,SS,CI);
        drUp    : DrawBusName(Image,Point(Position.X-Round(Step/Zoom*Y)+Step*Y+Step,Position.Y-Round(9*(Zoom-2))),Side,SS,CI);
        drDown  : DrawBusName(Image,Point(Position.X-Round(Step/Zoom*Y)+Step*Y+Step,Position.Y+Step2),Side,SS,CI);
      end;}
      If Side in [drLeft,drRight] then
       DrawBusName(Image,Point(Position.X+Step2,Position.Y+Step),Side,SS,CI)
      else
       DrawBusName(Image,Point(Position.X+Step,Position.Y+Step2),Side,SS,CI);
    End;
End;

Procedure   TContact.Draw_(Image : TImageWithScroll; Palette : TPalette);
Var
  CC     : TColor;
  N      : string;
  R      : TRect;
  D,F,S,Gap  : integer;
  P1,P2  : TPoint;
  Step,Step2:integer;
  Zoom : double;
  C : TCorpus;
Begin
  Gap:=Round(LineWidth*Zoom);
  Zoom:=1;
  Step:=UConsts.Step;
  Step2:=UConsts.Step2;
   C:=TCorpus(Owner);
  if(C<>nil)then
  begin
  Zoom:=C.Zoom;
  Step:=C.Step;
  Step2:=C.Step2;
  Step4:=C.Step4;
  end;
  R:=Owner.Bounds;
  if Not Assigned(Hub) then
  With Image do
    Begin
      Case Color of
        dcDrag   : CC:=Palette[clCorpusDrag       ].Color;
        dcError  : CC:=Palette[clContactNotConnect].Color;
        else       CC:=Palette[clContactFrame     ].Color;
      End;
      if Side in [drLeft,drRight] then D:=R.Top+Step*Y+Step2
        else D:=R.Left+Step*Y+Step2;
      Case Side of
        drLeft  : Begin S:=R.Left;   F:=S-Step2; End;
        drRight : Begin S:=R.Right;  F:=S+Step2; End;
        drUp    : Begin S:=R.Top;    F:=S-Step2; End;
        drDown  : Begin S:=R.Bottom; F:=S+Step2; End;
        else Exit;
      End;
      // Contact
      Canvas.Pen.Width:=Round(LineWidth*Zoom);
      if Side in [drLeft,drRight] then
        Begin
          P1:=Point(S,D); P2:=Point(F,D);
          if Side=drLeft then
            Begin
              Dec(P1.X); Dec(P2.X);
            End else Inc(P1.X);
        End
      else
        Begin
          P1:=Point(D,S); P2:=Point(D,F);
          if Side=drUp then Dec(P1.Y) else Inc(P1.Y);
        End;
      if Side in [drLeft,drRight] then
        Begin
          if CType in [ctBus,ctDOTBus] then
            Begin
              Line(P1.X,P1.Y  ,P2.X,P2.Y  ,CC);
              Line(P1.X,P1.Y+Gap,P2.X,P2.Y+Gap,CC);
            End
          else
              Line(P1.X,P1.Y  ,P2.X,P2.Y  ,CC);
        End
      else
        Begin
          if CType in [ctBus,ctDOTBUS] then
            Begin
              Line(P1.X  ,P1.Y,P2.X  ,P2.Y,CC);
              Line(P1.X+1,P1.Y,P2.X+Gap,P2.Y,CC);
            End
          else
              Line(P1.X  ,P1.Y,P2.X  ,P2.Y,CC);
        End;
      // Contact name
      N:=BusName;
      if Length(N)=0 then Exit;
      CC:=Palette[clLineName].Color;
      DrawBusName(Image,Position,Side,N,CC);
    End;
End;

{$IFNDEF NoVHDL}
{Procedure   TContact.SetVHInfo(I : TContactVHInfo);
Begin
  FVHInfo.Free;
  FVHInfo:=I;
End;}
{$ENDIF}

Procedure   TContact.SetValue(aValue : string);
Begin
  FValue:=aValue;
  NewValue:=NewValue;
End;

Function    TContact.GetValue : string;
Begin
  Result:=FValue;
End;

Procedure   TContact.SetNewValue(S : string);
Begin
  FNewValue:=S;
  if S='' then S:=Value;
  S := OutputType.Convert(S);
  if Length(S)=0 then S := '?';
  OutValueChanged := CompareText(OutValue, S) <> 0;   
  OutValue := S;
{
  OutValue:=OutputType.Convert(S);
  if Length(OutValue)=0 then
    if Length(S)=0 then OutValue:='?'
      else OutValue:=S;}
End;

Procedure   TContact.CreatePicture(Layer : TLayer);
Begin
  if FDraw=nil then
    begin FDraw:=TDrawCorpusContact.Create(Layer,Self); TDrawBase(Owner.FDraw).AddItem(FDraw); end;
End;

Function    TContact.CursorIn(X,Y : integer) : boolean;
Var
  R : TRect;
  I,H,S,F : integer;
  Step,Step2:integer;
  Zoom : double;
  CC : TCorpus;
Begin
  Zoom:=1;
  Step:=UConsts.Step;
  Step2:=UConsts.Step2;
   CC:=TCorpus(Owner);
  if(CC<>nil)then
  begin
  Zoom:=CC.Zoom;
  Step:=CC.Step;
  Step2:=CC.Step2;
  end;
  R:=Owner.Bounds; H:=Step div 2;
  if CType in [ctCLK,ctDOTCLK] then I:=Step div 4 else I:=0;
  S:=Self.Y*Step; F:=S+Step;
  With Self do
  Case Side of
    drLeft  : AssignRect(R,R.Left-Step,R.Top+S,
      R.Left+I+H*Length(Caption),R.Top+F);
    drRight : AssignRect(R,R.Right-I-H*Length(Caption),R.Top+S,
      R.Right+Step,R.Top+F);
    drUp    : AssignRect(R,R.Left+S,R.Top-Step,
      R.Left+F,R.Top+I+H*Length(Caption));
    drDown  : AssignRect(R,R.Left+S,R.Bottom-I-H*Length(Caption),
      R.Left+F,R.Bottom+Step);
  End;
  Result:=PointInRect(Point(X,Y),R);
End;

Function    TContact.GetRealPosition : TPoint;
Var
  D : integer;
  R : TRect;
  Step:integer;
  CC :  TCorpus;
Begin
  Step:=UConsts.Step;
  CC:=TCorpus(Owner);
  if (CC.Owner<>nil)  then
  if TObject(CC.Owner).ClassName='TScheme' then
    Step:=TScheme(CC.Owner).Step;
  R:=Owner.Bounds; D:=Step*Y;
  Case Side of
    drLeft  : Result:=Point(R.Left-Step,R.Top+D);
    drRight : Result:=Point(R.Right,R.Top+D);
    drUp    : Result:=Point(R.Left+D,R.Top-Step);
    drDown  : Result:=Point(R.Left+D,R.Bottom);
    else Result:=Point(-Step,-Step);
  End;
End;

Function    TContact.GetHideValue : boolean;
Begin
  Result:=False;
  if Assigned(Owner) then
    if Owner.HideCorpusValue then Exit;
  Result:=Flags[flHideValue];
End;

Function    TContact.GetSelfHideValue : boolean;
Begin
  Result:=Flags[flHideValue];
End;

Procedure   TContact.SetHideValue(F : boolean);
Begin
  Flags[flHideValue]:=F;
End;

Function    TContact.GetIsCanSendValue : boolean;
Begin
  Result:=MType<>mtIn
End;

Function    TContact.GetIsCanReciveValue : boolean;
Begin
  Result:=MType<>mtOut
End;

Function    TContact.GetIsCanZ : boolean;
Var M : integer;
Begin
  if Not Assigned(Owner) and (MType=mtIn) then M:=mtOut
    else M:=MType;
  Result:=(PType=ptZ) and (M<>mtIn);
End;

Function    TContact.GetIsCanIO : boolean;
Begin
  Result:=MType=mtBI;
End;

Function    TContact.GetMTypeR : byte;
Begin
  Result:=FMType;
  if Not Assigned(Owner) then
    if Result=mtIn then Result:=mtOut
      else
    if Result=mtOut then Result:=mtIn;
End;

Procedure   TContact.SetColor(C : byte);
Begin
  FColor:=C;
End;

Function    TContact.CopyTo : pointer;
Var R : TContact;
Begin
  Result:=TContact.Create(Name,Side,Y,CType,MType,Dimension,Owner);
  R:=Result;
  try
    R.PType       :=PType;
    R.LName       :=LName;
    R.FFlags      :=FFlags;
    R.Caption     :=Caption;
    R.OutputType.Assign(OutputType);
    R.BusName     :=BusName;
//    R.Color       :=Color;
    R.ValueRect   :=ValueRect;
    R.Delay       :=Delay;
    R.Owner       :=Owner;
    R.MagicWord   :=MagicWord;
    {$IFNDEF NoVHDL}
//    R.VHInfo      :=VHInfo;
    {$ENDIF}
  except
    R.Free; raise;
  End;
End;

Procedure   TContact.MakeHub(Net : TBaseClass);
Var H : THub;
Begin
  Hub:=nil;
  H:=THub(TNet(Net).HubAt(Position));
  if Not Assigned(H) then Exit;
  if Not Assigned(H.Contact) then H.Contact:=nil;
  H.Contact:=Self;
  Hub:=H;
End;

Procedure   TContact.PrepareModeling;
{$IFNDEF NoAndrew}
Var
  BusItem : TBusItem;
  Net     : TNet;
{$ENDIF}
Begin
  {$IFNDEF NoAndrew}
  try
    PreModelingInfo.Free;
    PreModelingInfo:=TContactPreModeling.Create(Self,Dimension);
    Color:=dcNormal;
    if Self is TIOContact then Net:=TNet(TIOContact(Self).Scheme.Net)
      else Net:=TNet(Owner.Net);
    if Not Assigned(Hub) and (Length(BusName)>0) then
    if (Pos('[',BusName)=0) and (Pos(',',BusName)=0) then
      Begin
        BusItem:=Net.InvBus.ExistItem(BusName);
        if Not Assigned(BusItem) then
          Net.InvBus.AddItem(BusName,-1,TBusSource.Create(Self,nil))
        else
          BusItem.AddSource(TBusSource.Create(Self,nil));
      End;
  except
    on E : Exception do
      ErrorBox(E.Message,0);
  End;
  {$ENDIF}
End;

Procedure   TContact.CopyToString(S : TINIStrings);
Begin
  S.Add(ClipName);
  Inherited CopyToString(S);
  S.Values['Caption'      ]:=          Caption;
  S.Values['Name'         ]:=          Name;
  S.Values['BusName'      ]:=          BusName;
  S.Values['CType'        ]:=IntToStr (CType       );
  S.Values['MType'        ]:=IntToStr (MType       );
  S.Values['PType'        ]:=IntToStr (PType       );
  S.Values['Dimension'    ]:=IntToStr (Dimension   );
  S.Values['ValueRect'    ]:=RectToStr(ValueRect   );
  S.Values['System'       ]:=IntToStr (OutputType.System);
  S.Values['EnumName'     ]:=OutputType.EnumName;
  S.Values['EnumEnable'   ]:=BooleanToStr(OutputType.EnumEnable);
  S.Values['Delay'        ]:=IntToStr (Delay       );
  S.Values['FY'           ]:=IntToStr (FY          );
  S.Values['Side'         ]:=IntToStr (Side        );
End;

Procedure   TContact.CopyFromString(S : TINIStrings);
Begin
  Inherited CopyFromString(S);
  Caption     :=          S.Values['Caption'      ];
  Name        :=          S.Values['Name'         ];
  BusName     :=          S.Values['BusName'      ];
  PType       :=StrToIntDef(S.Values['PType'      ],0);
  CType       :=StrToIntDef(S.Values['CType'      ],0);
  MType       :=StrToIntDef(S.Values['MType'      ],0);
  Dimension   :=StrToIntDef(S.Values['Dimension'  ],2);
  ValueRect   :=StrToRect(S.Values['ValueRect'    ]);
  OutputType.System    :=StrToIntDef(S.Values['System'],2);
  OutputType.EnumName  :=S.Values['EnumName'     ];
  OutputType.EnumEnable:=StrToBoolean(S.Values['EnumEnable']);
  Delay       :=StrToIntDef(S.Values['Delay'        ],1);
  FY          :=StrToIntDef(S.Values['FY'           ],1);
  Side        :=StrToIntDef(S.Values['Side'         ],0);
End;

Function    TContact.Compare(C : TContact) : boolean;
Begin
  Result:=False;
  if (CType<>C.CType) or (MType<>C.MType) or
    (Dimension<>C.Dimension) or (Name<>C.Name) then Exit;
  Result:=True;
End;

{ TCorpus }
{----------------- TCorpus --------------------}
// Interface version
Function    TCorpus.GetVersion : integer;
Begin
  Result:=0;
End;
// Corpus name
Function    TCorpus.GetName : PChar;
Begin
  Result:=PChar(Name);
End;
Procedure   TCorpus.SetName(S : PChar);
Begin
  Name:=S;
End;
// Help file
Function    TCorpus.GetHelpFile : PChar;
Begin
  cBufStr:=Parameters[dpHelpFile];
  Result:=PChar(cBufStr);
End;
Procedure   TCorpus.SetHelpFile(S : PChar);
Begin
  Parameters[dpHelpFile]:=S;
End;
// Comments
Function    TCorpus.GetComments : PChar;
Begin
  Result:=PChar(Comment);
End;
Procedure   TCorpus.SetComments(S : PChar);
Begin
  Comment:=S;
End;
// Model type (mtXXX)
Function    TCorpus.GetModelType : integer;
Begin
  Result:=FModelType;
End;
Procedure   TCorpus.SetModelType(S : integer);
Begin
  FModelType:=S;
End;
// DLL model parameters
Function    TCorpus.GetDLLName : PChar;
Begin
  cBufStr:=Parameters[dpDLLFileName];
  Result:=PChar(cBufStr);
End;
Procedure   TCorpus.SetDLLName(S : PChar);
Begin
  Parameters[dpDLLFileName]:=S;
End;
Function    TCorpus.GetDLLProc : PChar;
Begin
  cBufStr:=Parameters[dpDLLProcName];
  Result:=PChar(cBufStr);
End;
Procedure   TCorpus.SetDLLProc(S : PChar);
Begin
  Parameters[dpDLLProcName]:=S;
End;
// Bounds of corpus
Function    TCorpus.GetBounds : TRect;
Begin
  Result:=FBounds;
  Result.Left  :=Result.Left   div Step;
  Result.Right :=Result.Right  div Step;
  Result.Top   :=Result.Top    div Step;
  Result.Bottom:=Result.Bottom div Step;
End;
Procedure   TCorpus.SetBounds(S : TRect);
Begin
  S.Left  :=S.Left  *Step;
  S.Right :=S.Right *Step;
  S.Top   :=S.Top   *Step;
  S.Bottom:=S.Bottom*Step;
  FBounds:=S;
End;
// Left and right divider position (x - left, y - right)
Function    TCorpus.GetSides : TPoint;
Begin
  Result:=Point(LSide,RSide);
End;
Procedure   TCorpus.SetSides(P : TPoint);
Begin
  LSide:=P.X; RSide:=P.Y;
End;
// Horizontal dividers
//   Side - drLeft,drUp(long),drRight
//   Pos  - position
Function    TCorpus.GetBlocks(Side,Pos : integer) : boolean;
Begin
  Result:=FBlocks.IndexOf(Pointer(IntToInt(Side,Pos)))>=0;
End;
Procedure   TCorpus.SetBlocks(Side,Pos : integer; S : boolean);
Var I,J : integer;
Begin
  J:=IntToInt(Side,Pos);
  I:=FBlocks.IndexOf(Pointer(J));
  if S then
    Begin if I<0 then FBlocks.Add(Pointer(J)); End
  else
    if I>=0 then FBlocks.Delete(I);
End;
Procedure   TCorpus.ClearBlocks;
Begin
  FBlocks.Clear;
End;
// Flags of corpus (cfXXXX)
Function    TCorpus.GetFlags : integer;
Begin
  Result:=FFlags;
End;
Procedure   TCorpus.SetFlags(S : integer);
Begin
  FFlags:=S;
End;
// Delay of corpus
Function    TCorpus.GetDelay : comp;
Begin
  Result:=Delay;
End;
Procedure   TCorpus.SetDelay(S : comp);
Begin
  Delay:=S;
End;
// Memory parameters
//   T - memory init parameter (mtXXXX)
//   V - value
Procedure   TCorpus.GetMemoryParams(Var T,V : integer);
Begin
  T:=Integer(MemorySet.SType);
  V:=MemorySet.Constant;
End;

Procedure   TCorpus.SetMemoryParams(T,V : integer);
Begin
  MemorySet.SType:=TMemoryInitType(T);
  MemorySet.Constant:=V;
End;
// Parameters
Function    TCorpus.GetParameterCount : integer;
Begin
  Result:=FParameters.Count;
End;
Procedure   TCorpus.GetParameter;
Begin
  P:=FParameters.Params[S];
End;
Procedure   TCorpus.NewParameter;
Var PP : TDeviceParameter;
Begin
  PP:=TDeviceParameter.Create('',dptString,0);
  FParameters.Add(PP);
  P:=PP;
End;
Procedure   TCorpus.DelParameter(S : integer);
Begin
  FParameters.AtFree(S);
End;
Procedure   TCorpus.ClearParameters;
Begin
  FParameters.FreeAll;
End;

Function    TCorpus.FindParameter(aName : PChar; Var P : ICorpusParameter) : boolean; stdcall;
var I : integer;
begin
  P:=nil;
  For I:=0 to FParameters.Count-1 do
    if CompareText(FParameters.Params[I].Caption,aName)=0 then
      begin
        P:=FParameters.Params[I]; Break;
      end;
  Result:=P<>nil;
end;

// Contacts
Function    TCorpus.GetContactCount : integer;
Begin
  Result:=FContact.Count;
End;

function    TCorpus.FindContact(S : PChar; Var P : IContact) : HResult; stdcall;
Var C : TContact;
Begin
  C:=nil;
  if FindContactByName(S,C) then P:=C.ISelf^ else P:=nil;
  if P<>nil then Result:=s_Ok else Result:=s_False;
End;

function    TCorpus.GetContact(S : integer; Var P : IContact) : HResult;stdcall;
Begin
  P:=Contact[S].ISelf^;
  if P<>nil then Result:=s_Ok else Result:=s_False;
End;

function    TCorpus.NewContact(Var P : IContact) : HResult;             stdcall;
Var C : TContact;
Begin
  C:=TContact.CreateFirst(Self);
  FContact.Add(C);
  P:=C.ISelf^;
  if P<>nil then Result:=s_Ok else Result:=s_False;
End;

function    TCorpus.DelContact(S : integer) : HResult;                  stdcall;
Begin
  FContact.AtFree(S);
  Result:=s_Ok;
End;

Procedure   TCorpus.ClearContacts;
Begin
  FContact.FreeAll;
End;

// Texts
Function    TCorpus.GetTextCount : integer;
Begin
  Result:=FText.Count;
End;
Procedure   TCorpus.GetText;
Begin
  P:=Text[S].ISelf^;
End;
Procedure   TCorpus.NewText;
Var T : TCorpusText;
Begin
  T:=TCorpusText.CreateFirst(Self);
  FText.Add(T);
  P:=T.ISelf^;
End;
Procedure   TCorpus.DelText(S : integer);
Begin
  FText.AtFree(S);
End;
Procedure   TCorpus.ClearTexts;
Begin
  FText.FreeAll;
End;
// Scheme
Procedure   TCorpus.GetScheme;
Begin
  P:=nil;
  if NotSave then Exit;
  if Not Assigned(FInternalScheme) then
    FInternalScheme:=TScheme.CreateFromProject(Project,Name,SetExt(FileName,SchemeExt));
  P:=TScheme(FInternalScheme).ISelf^;
End;

Procedure   TCorpus.EraseScheme;
Begin
  if NotSave then Exit;
  if Not Assigned(FInternalScheme) then
    FInternalScheme:=TScheme.CreateFromProject(Project,Name,SetExt(FileName,SchemeExt));
  With TScheme(FInternalScheme) do
    Begin
      ClearAll;
      Save;
      Project.DeleteThis(FileName);
      Free;
    End;
  FInternalScheme:=nil;
End;

Function    TCorpus.GetSelf : pointer;
begin
  Result:=Self;
end;

// Make copy of corpus
Procedure   TCorpus.Assign(Corpus : ICorpus);
Var
  C : TCorpus;
  S : TINIStrings;
begin
  C:=Corpus.GetSelf;
  S:=TIniStrings.Create;
  try
    C.CopyToString(S);
    S.Tag:=1;
    CopyFromString(S);
  finally
    S.Free;
  end;
end;

// Get project file name
Function    TCorpus.GetProjectFileName : PChar;
begin
  Result:=PChar(Project.FileName);
end;

// Get device properties
Function    TCorpus.GetDeviceProperties(Index : integer) : PChar;
begin
  Result:=PChar(Parameters[Index]);
end;

// Set device properties
Procedure   TCorpus.SetDeviceProperties(Index : integer; S : PChar);
begin
  if (Index<=dpMaxIndex) and (Index>=0) then
    Parameters[Index]:=S;
end;

Function CompContact(Item1, Item2: Pointer): Integer;
Begin
  Result:=TContact(Item1).Side-TContact(Item2).Side;
  if Result=0 then
    Result:=TContact(Item1).Y-TContact(Item2).Y;
End;

Function    TCorpus.FindDLLParams(var aFileName,aProcName : string) : boolean;
var
  CPU : TCPU;
  F   : boolean;
begin
  Result:=False;
  F:=ModelType[dmScheme];
  if ModelType[dmDLL] or F then
    begin
      aFileName:=GetDLLName;
      aProcName:=GetDLLProc;
    end;
  if aFileName='' then
    if ModelType[dmBlackBox] or F then
      begin
        CPU:=CPUList.FindCPUByName(Parameters[dpBlackBoxName]);
        if not Assigned(CPU) then exit;
        aFileName:=uSystem.SetRelativePath(ProgramPath,CPU.ModelDLLFile);
        aProcName:=CPU.ModelDLLProc;
        if aFileName='' then exit;
      end else exit;
  Result:=True;
end;

Constructor TCorpus.Create_;
Begin
  Inherited Create;
  MagicWord:=Random(High(Integer));
  Time:=Now;
  _AddRef;
  ClipName:=cbCorpus;
  FContact:=TNList.Create; 
  FText   :=TNList.Create;
  FParam  :=TStringList.Create;
  FBlocks :=TList.Create;
  Color   :=dcNormal;
  CreationFlag := cfManual;
  ModelType[dmScheme]:=True;
  Tok[0]:=0;
  Tok[1]:=0;
  Tok[2]:=0;
  Tok[3]:=0;
  Delay:=1;
  NotSave:=True;
  Zoom:=UConsts.BaseZoom;
  Step:=UConsts.Step;
  Step2:=UConsts.Step2;
  Step4:=UConsts.Step4;
End;

Constructor TCorpus.Create(
                   AName,AFileName,AProjectName : string;
                   ABounds : TRect; aOwner : pointer);
var
 I,N,J : integer;
 R : TRect;
Begin
  Inherited Create;
//  GetMem(ISelf,SizeOf(PCorpus)); FillChar(ISelf^,SizeOf(ICorpus),0);
//  ISelf^:=Self;
  _AddRef;
  Time:=Now;
  MagicWord:=Random(High(Integer));
  ClipName:=cbCorpus;
  Project:=GetProject(AProjectName);
  if Not Assigned(Project) then
    raise Exception.CreateFMT(Ph(phmfProjectNotInclude),[ExtractFileName(AProjectName)]);
  FContact :=nil;
  FParam   :=nil;
  FText    :=nil;
  FParameters:=TDeviceParameters.Create;
  R:=aBounds;

  Bounds:=R;
  Name:=aName;
  FileName:=aFileName;
  FContact:=TNList.Create; //FContact.Sort(CompContact);
  FText:=TNList.Create;
  FParam:=TStringList.Create;
  FBlocks:=TList.Create;
  Color:=dcNormal;
  CreationFlag := cfManual;
  ModelType[dmScheme]:=True;
  Tok[0]:=0;
  Tok[1]:=0;
  Tok[2]:=0;
  Tok[3]:=0;
  Delay:=1;
  NotSave:=True;
  Owner:=aOwner;
  Zoom:=UConsts.BaseZoom;
  Step:=UConsts.Step;
  Step2:=UConsts.Step2;
  Step4:=UConsts.Step4;
  //FScheme:=nil;
End;

Destructor  TCorpus.Destroy;
Begin
  if Assigned(FInternalScheme) then TObject(FInternalScheme).Free;
//  FreeMem(ISelf);
  if Assigned(Ptr) then TObject(Ptr).Free;
  PicBlack.Free;
  PicWhite.Free;
  FBlocks.Free;
  FParam.Free;
  FParameters.Free;
  FContact.Free;
  FText.Free;
  Inherited Destroy;
End;

Constructor TCorpus.CreateFirst(AProject,AFile : string; aOwner : Pointer);
Begin
  Create('Device',AFile,AProject,DefaultDeviceSize,aOwner);
End;

Constructor TCorpus.CreateFromProject(P : TProject; AFileName : string; AOwner : Pointer);
Begin
  if Not Assigned(P) then Fail;
  if Not Assigned(P.Stream) then Fail;
  _AddRef;
  AFileName:=DeleteExt(AFileName)+CorpusExt;

  try CreateFirst(P.FileName,AFileName,aOwner)
  except
    raise EReadError.CreateFMT(Ph(pherReadFile),[P.FileName]);
  End;

  if P.ExistData(FileName) then
    Begin
      if P.PrepareForRead(FileName) then
        if ReadData(P.Stream) then Exit;
    End else Exit;
  raise EReadError.CreateFMT(Ph(pherReadFile),[P.FileName]);
End;




Function    TCorpus.ReadData(Stream : TNStream) : boolean;

  Function  AReadData(List : TNList; N : integer) : boolean;
  Var
    O : TBaseClass;
    I,K : integer;
  Begin
    Result:=False;
    List.FreeAll;
    K:=Stream.ReadInt;
    For I:=1 to K do
      Begin
        Case N of
          0 : O:=TContact   .Create('',drLeft,1,ctLine,mtIn,1,Self);
          1 : O:=TCorpusText.Create('',0,0,Self);
          else O:=nil;
        End;
        if Assigned(O) then
          Begin
            if Not O.ReadData(Stream) then Exit;
            List.Add(O);
          End;
      End;
    Result:=True;
  End;
  Procedure BReadData(List : TStringList);
  Var I,K : integer;
  Begin
    List.Clear;
    K:=Stream.ReadInt;
    For I:=1 to K do List.Add(Stream.ReadStr);
  End;
  Procedure aReadBlock;
  Var I,K : integer;
  Begin
    FBlocks.Clear; K:=Stream.ReadInt;
    For I:=1 to K do FBlocks.Add(Pointer(Stream.ReadInt));
  End;
  Procedure aReadParametersOld;
  Var
    I,IC,J,JC : integer;
  Begin
    IC:=Stream.ReadInt;
    For I:=1 to IC do
      Begin
        Stream.ReadString;
        Stream.ReadInt;
        JC:=Stream.ReadInt;
        For J:=1 to JC do Stream.ReadString;
        Stream.ReadStr;
        Stream.ReadStr;
        Stream.ReadInt;
        Stream.ReadStr;
        Stream.ReadBoolean;
      End;
  End;
  Procedure aReadParameters;
  Var
    I,IC : integer;
  Begin
    IC:=Stream.ReadInt;
    For I:=1 to IC do
      FParameters.Add(TDeviceParameter.CreateFromInfo(Stream.ReadString));
  End;
Var
  V   : word;
  D : integer;
Begin
  Result:=False;
  With Stream do
    Begin
              V:=ReadWord;
      {$IFNDEF LoadDEMOProjects}
      if V=7 then raise Exception.Create(Ph(phDataSavedDEMOVersion));
      if V>10 then InvalidNumberVersion(10);
      Inherited  ReadData(Stream);
      if V>0 then Name:=ReadStr;
      Comment  :=ReadStr;
                 Read(Time,SizeOf(TDateTime));
      Bounds   :=ReadRect;

      State    :=ReadWord;
      FModelType:=ReadWord;
      D        :=ReadLongint;
      if V>3 then Delay:=Stream.ReadComp
        else Delay:=D;
      if V=4 then
        if Delay=1000000 then Delay:=1;
      if ReadLongint<>MagicSign then Exit;
      if Not AReadData(FContact,0) then Exit;
      if ReadLongint<>MagicSign then Exit;
      if Not AReadData(FText,1) then Exit;
      if ReadLongint<>MagicSign then Exit;
      BReadData(FParam);
      if ReadLongint<>MagicSign then Exit;
      if V>1 then aReadBlock;
      if V>2 then
        Begin
          LSide:=ReadInt;
          RSide:=ReadInt;
          if ReadLongint<>MagicSign then Exit;
        End;
      if V>5 then
        Begin
          MemorySet.SType   :=TMemoryInitType(ReadInt);
          MemorySet.Constant:=ReadInt;
        End;
      if V>7 then MagicWord:=ReadInt else MagicWord:=-1;
      {$ELSE}
      if V=7 then // Read DEMO data
        Begin
                  V:=ReadWord;
          if V>10 then InvalidNumberVersion(10);

          // Bottom
          if ReadLongint<>MagicSign then Exit;
          if Not AReadData(FContact,0) then Exit;
          if ReadLongint<>MagicSign then Exit;
          if Not AReadData(FText,1) then Exit;
          if ReadLongint<>MagicSign then Exit;
          BReadData(FParam);
          if ReadLongint<>MagicSign then Exit;
          if V>1 then aReadBlock;
          if V>2 then
            Begin
              LSide:=ReadInt;
              RSide:=ReadInt;
              if ReadLongint<>MagicSign then Exit;
            End;
          if V>5 then
            Begin
              MemorySet.SType   :=TMemoryInitType(ReadInt);
              MemorySet.Constant:=ReadInt;
            End;
          if V>7 then MagicWord:=ReadInt;
          // Top
          Inherited  ReadData(Stream);
          if V>0 then Name:=ReadStr;
          Comment   :=ReadStr;
                     Read(Time,SizeOf(TDateTime));
          Bounds    :=ReadRect;
		  CreationFlag := ReadWord;
          FModelType:=ReadWord;
          D         :=ReadLongint;
          if V>3 then Delay:=Stream.ReadComp
            else Delay:=D;
          if V=4 then
            if Delay=1000000 then Delay:=1;
        End
      else  // Read Normal data
        Begin
          if V>10 then InvalidNumberVersion(10);
          Inherited  ReadData(Stream);
          if V>0 then Name:=ReadStr;
          Comment  :=ReadStr;
                     Read(Time,SizeOf(TDateTime));
          Bounds   :=ReadRect;
		  CreationFlag := ReadWord;
		  //CreationFlag := cfManual;
          FModelType:=ReadWord;
          D        :=ReadLongint;
          if V>3 then Delay:=Stream.ReadComp
            else Delay:=D;
          if V=4 then
            if Delay=1000000 then Delay:=1;
          if ReadLongint<>MagicSign then Exit;
          if Not AReadData(FContact,0) then Exit;
          if ReadLongint<>MagicSign then Exit;
          if Not AReadData(FText,1) then Exit;
          if ReadLongint<>MagicSign then Exit;
          BReadData(FParam);
          if ReadLongint<>MagicSign then Exit;
          if V>1 then aReadBlock;
          if V>2 then
            Begin
              LSide:=ReadInt;
              RSide:=ReadInt;
              if ReadLongint<>MagicSign then Exit;
            End;
          if V>5 then
            Begin
              MemorySet.SType   :=TMemoryInitType(ReadInt);
              MemorySet.Constant:=ReadInt;
            End;
          if V>7 then MagicWord:=ReadInt else MagicWord:=-1;
        End;
      {$ENDIF}
      if V>9 then aReadParameters
        else
      if V>8 then aReadParametersOld;
    End;
  if (FModelType<>dmScheme) and (FModelType<>dmDLL) and (FModelType<>dmBlackBox) and (FModelType<>dmVHDL) then FModelType:=dmScheme;
  NotSave:=False;
  Result:=True;
End;

Procedure   TCorpus.CheckMagic;
Var
  I : integer;
  C : TContact;
Begin
  For I:=0 to CountContact-1 do
    Begin
      C:=Contact[I];
      C.MagicWord:=Random(High(Integer));
      While GetContactByID(C.MagicWord)<>C do
        C.MagicWord:=Random(High(Integer));
    End;
end;

Function    TCorpus.WriteData(Stream : TNStream) : boolean;
  Function  AWriteData(List : TNList) : boolean;
  Var I : integer;
  Begin
    Result:=False;
    Stream.Write(List.Count,SizeOf(List.Count));
    For I:=0 to List.Count-1 do
      if Not TBaseClass(List.Items[I]).WriteData(Stream) then Exit;
    Result:=True;
  End;
  Procedure BWriteData(List : TStringList);
  Var I : integer;
  Begin
    I:=List.Count;
    Stream.Write(I,SizeOf(I));
    For I:=0 to List.Count-1 do
      Stream.WriteStr(List.Strings[I]);
  End;
  Procedure aWriteBlock;
  Var I : integer;
  Begin
    I:=FBlocks.Count; Stream.Write(I,SizeOf(I));
    For I:=0 to FBlocks.Count-1 do Stream.WriteInt(Blocks[I]);
  End;
  Procedure aCheckMagic;
  Var
    I : integer;
    C : TContact;
  Begin
    For I:=0 to CountContact-1 do
      Begin
        C:=Contact[I];
        if C.MagicWord=-1 then C.MagicWord:=Random(High(Integer));
        While GetContactByID(C.MagicWord)<>C do
          C.MagicWord:=Random(High(Integer));
      End;
  End;
  Procedure aWriteParameters;
  Var
    I : integer;
    P : TDeviceParameter;
  Begin
    if Not Assigned(FParameters) then
      Begin I:=0; Stream.WriteInt(I); Exit; End;
    Stream.WriteInt(FParameters.Count);
    For I:=0 to FParameters.Count-1 do
      Begin
        P:=FParameters[I];
        Stream.WriteStr(P.AsStringInfo);
      End;
  End;
Begin
  aCheckMagic;
  Result:=False;
  With Stream do
    Begin
      {$IFNDEF SaveDEMOProjects}
      WriteWord   (10);
      Inherited WriteData(Stream);
      WriteStr    (Name);
      WriteStr    (Comment);
      Write       (Time,SizeOf(TDateTime));
      WriteRect   (Bounds);
	  WriteWord   (CreationFlag);
      WriteWord   (FModelType);
      WriteLongint(0);
      WriteComp   (Delay);
      WriteLongint(MagicSign);
      if Not AWriteData(FContact) then Exit;
      WriteLongint(MagicSign);
      if Not AWriteData(FText) then Exit;
      WriteLongint(MagicSign);
      BWriteData(FParam);
      WriteLongint(MagicSign);
      aWriteBlock;
      WriteInt(LSide);
      WriteInt(RSide);
      WriteLongint(MagicSign);
      WriteInt(Integer(MemorySet.SType));
      WriteInt(MemorySet.Constant);
      WriteInt(MagicWord);
      {$ELSE}
      WriteWord   (7);
      WriteWord   (10);
      // Bottom
      WriteLongint(MagicSign);
      if Not AWriteData(FContact) then Exit;
      WriteLongint(MagicSign);
      if Not AWriteData(FText) then Exit;
      WriteLongint(MagicSign);
      BWriteData(FParam);
      WriteLongint(MagicSign);
      aWriteBlock;
      WriteInt(LSide);
      WriteInt(RSide);
      WriteLongint(MagicSign);
      WriteInt(Integer(MemorySet.SType));
      WriteInt(MemorySet.Constant);
      WriteInt(MagicWord);
      // Top
      Inherited WriteData(Stream);
      WriteStr    (Name);
      WriteStr    (Comment);
      Write       (Time,SizeOf(TDateTime));
      WriteRect   (Bounds);
      WriteWord   (State);
      WriteWord   (FModelType);
      WriteLongint(0);
      WriteComp   (Delay);
      {$ENDIF}
      aWriteParameters;
    End;
  Result:=True;
End;

Function    TCorpus.Save : boolean;
Begin
//  if Not Modified then Begin Result:=True; Exit; End;
  Result:=False;
  if Not Assigned(Project) then Exit;
  TruncateItems;
  if Project.PrepareForWrite(FileName) then
    Begin
      Result:=WriteData(Project.Stream);
      Project.AfterWrite;
      Modified:=False;
    End
  else
    raise Exception.CreateFmt(Ph(pherWriteFile),[Project.FileName]);
End;

Procedure   TCorpus.Update(Image : TImageWithScroll; Palette : TPalette);
Var
  P : TPoint;
  I : integer;
  R,RR : TRect;
  Step,Step2   : integer;
Begin
  Step:=TScheme(Owner).Step;  //TCorpus.Owner
  Step2:=TScheme(Owner).Step2;
  R:=Bounds;
  With Image do
    Begin
      Canvas.Font.Name:=fnContactName;
      RR:=DrawBounds;
      if IntersectBounds(RR,R) then
        Begin
          MakeImage(Image,Palette);
          P:=Bounds.TopLeft;
          Dec(P.X,Image.Delta.X+Step); Dec(P.Y,Image.Delta.Y+Step);
          PicBlack.CopyPicture(Image.Canvas,P.X,P.Y,False);
          PicWhite.CopyPicture(Image.Canvas,P.X,P.Y,True);
          if Color<>dcNormal then
            Begin
              if Color=dcDrag then I:=Palette[clCorpusDrag].Color
                else I:=Palette[clCorpusNotHaveDescribe].Color;
              RR:=Bounds;
              GrowRect(RR,2,0); Dec(RR.Right);
              Line(RR.Left ,RR.Top   ,RR.Right,RR.Top   ,I);
              Line(RR.Left ,RR.Bottom,RR.Right,RR.Bottom,I);
              Line(RR.Left ,RR.Top   ,RR.Left ,RR.Bottom,I);
              Line(RR.Right,RR.Top   ,RR.Right,RR.Bottom,I);
            End;
        End;
    End;
  Image.Canvas.Font.Name :=fnContactName;
  Image.Canvas.Font.Size :=Round(TScheme(Owner).Zoom*Palette[clLineName].Size);      //TScheme(Owner)
  Image.Canvas.Font.Style:=Palette[clLineName].FontStyles;
  For I:=0 to CountContact-1 do Contact[I].Draw(Image,Palette);
End;

Procedure   TCorpus.CreatePicture(Layer : TLayer);
var I : integer;
Begin
  if FDraw=nil then
    begin FDraw:=TDrawCorpus.Create(Layer,Self); TDrawBase(TScheme(Owner).ADraw).AddItem(FDraw); end;
  For I:=0 to FContact.Count-1 do
    TContact(FContact.List[I]).CreatePicture(Layer);
  For I:=0 to FText.Count-1 do
    TCorpusText(FText.List[I]).CreatePicture(Layer);
End;

Procedure   TCorpus.UpdatePalette;
Begin
End;

Procedure   TCorpus.UpdatePicture;
Begin
End;

procedure TCorpus.ReSize(FZoomScale : Double; OldFZoomScale : Double);
var
 R : TRect;
 D : integer;
begin
 R := Bounds;
 R.Left:=Round((R.Left/OldFZoomScale*FZoomScale));
 R.Right:=Round((R.Right/OldFZoomScale*FZoomScale));
 R.Top:=Round((R.Top/OldFZoomScale*FZoomScale));
 R.Bottom:=Round((R.Bottom/OldFZoomScale*FZoomScale));
 Bounds:=R;
 Zoom:=FZoomScale;
 Step:=round(Zoom*UConsts.Step);
 Step2:=round(Zoom*UConsts.Step2);
 Step4:=round(Zoom*UConsts.Step4);
end;

Procedure   TCorpus.Draw(Image : TImageWithScroll;Palette : TPalette);
Var
  R,RR : TRect;
  I,J,Side : integer;
  C,CF : longint;
  CL : TColor;
Begin
  R:=Bounds;
  With Image do
    begin
       Canvas.Font.Name:=fnContactName;
      RR:=DrawBounds;
      if Not IntersectBounds(RR,R) then Exit;
      Inc(R.Top); Dec(R.Bottom);
      if Flags[cfNotModeling] then CL := Palette[clCorpusDisable].Color
        else
      if not ModelType[dmScheme] then CL := Palette[clCorpusNotScheme].Color
        else CL := Palette[clCorpusFill].Color;
       FillRect(R,CL);
      Canvas.Brush.Style := bsSolid;
      if Self.Color=dcNormal then
        Begin
          C :=Palette[clCorpusFrame].Color;
          CF:=Palette[clCorpusFrame].BkColor;
        End
      else
        Begin
          C :=Palette[clCorpusDrag].Color;
          CF:=C;
        End;
      For I:=0 to CountContact-1 do Contact[I].Draw(Image,Palette);
      Line(R.Left ,R.Top   ,R.Right,R.Top   ,C);
      Line(R.Left ,R.Top   ,R.Left ,R.Bottom,C);
      Line(R.Right,R.Bottom,R.Right,R.Top   ,CF);
      Line(R.Right,R.Bottom,R.Left ,R.Bottom,CF);
    end;

  For I:=0 to TextCount   -1 do Text   [I].Draw(Image,Palette);
  For I:=0 to CountBlock-1 do
    Begin
      J   :=Blocks[I];
      Side:=IntH(J);
	  J   :=R.Top+(IntL(J)+1)*Step;
	  Case Side of
        drUp    : Image.Line(R.Left,J,R.Right,J,C);
        drLeft  : if LSide>0 then Image.Line(R.Left,J,R.Left+LSide,J,C);
        drRight : if RSide>0 then Image.Line(R.Right-RSide,J,R.Right,J,C);
      End;
    End;
  if LSide>0 then Image.Line(R.Left +LSide,R.Top,R.Left +LSide,R.Bottom,C);
  if RSide>0 then Image.Line(R.Right-RSide,R.Top,R.Right-RSide,R.Bottom,C);

End;


Function    TCorpus.CursorIn(X,Y : integer) : boolean;
Begin
  Result:=PointInRect(Point(X,Y),Bounds);
End;

Function    TCorpus.GetModelType_(Model : word) : boolean;
Begin
  Result:=(FModelType and Model=Model);
End;

Procedure   TCorpus.SetModelType_(Model : word; Enable : boolean);
Begin
  if Enable then
    FModelType:=FModelType or Model
  else
    FModelType:=FModelType and Not Model;
End;

Function   TCorpus.GetProjectName : string;
Begin
  GetProjectName:=Project.FileName;
End;

Procedure TCorpus.SetProjectName(S : string);
Begin
  Project:=GetProject(S);
  if Not Assigned(Project) then Exit;
  FileName:=Project.NewFileName+CorpusExt;
End;

Function  TCorpus.GetBounds_ : TRect;
Begin
  Result:=FBounds;
End;

Procedure TCorpus.SetBounds_(B : TRect);
var
  Step2 : integer;
Begin
  Step2:=9;
  if (Owner<>nil)  then
  if TObject(Owner).ClassName='TScheme' then
    Step2:=TScheme(Owner).Step2;
  BoundsToGrid(B,Step2);              //TScheme(Owner).
  if B.Right<=B.Left then B.Right:=B.Left+Step;
  if B.Bottom<=B.Top then B.Bottom:=B.Top+Step;
  FBounds:=B;
  if LSide>=Width then LSide:=0;
  if RSide>=Width then RSide:=0
    else
  if RSide+LSide>=Width then RSide:=0;
End;

Procedure   TCorpus.CheckLine;
Var I : integer;
Begin
  For I:=0 to CountContact-1 do
    With Contact[I] do
      if Assigned(Hub) then
        Begin
          THub(Hub).Number:=-2;
          Net.CheckHub(THub(Hub));
          THub(Hub).Number:=0;
        End;
End;

Procedure TCorpus.TruncateItems;
Var
  I : integer;
  C : TContact;
  Size : TPoint;
Begin
  Size:=Point(Bounds.Right-Bounds.Left-1,Bounds.Bottom-Bounds.Top-1);
  Size.X:=Size.X div Step; Size.Y:=Size.Y div Step;
  For I:=CountContact-1 downto 0 do
    Begin
      C:=Contact[I];
      Case C.Side of
        drLeft,drRight : if C.Y<=Size.Y then Continue;
        drUp,drDown    : if C.Y<=Size.X then Continue;
      End;
      FContact.FreeItem(C);
    End;
  For I:=FBlocks.Count-1 downto 0 do
    if IntL(Integer(FBlocks[I]))>=Size.Y then FBlocks.Delete(I);
End;

Procedure TCorpus.SetContact(Index : integer; C : TContact);
Begin
  if (Index>0) and (Index<FContact.Count) then FContact.AtFree(Index);
  if Assigned(C) then
    Begin
      FContact.Add(C);
      Bounds:=Bounds;
    End;
End;

Function  TCorpus.GetCountContact : integer;
Begin
  Result:=FContact.Count;
End;

Function  TCorpus.GetCountText : integer;
Begin
  Result:=FText.Count;
End;

Function  TCorpus.GetParamName : string;
Begin
  Result:=Parameters[dpFileName];
  Result:=Copy(Result,2,Length(Result));
End;

Procedure TCorpus.SetParamName(S : string);
Begin
  Parameters[dpFileName]:='*'+S;
End;

Function  TCorpus.TextCount : integer;
Begin
  Result:=FText.Count;
End;

Function  TCorpus.GetText_(Index : integer) : TCorpusText;
Begin
  Result:=FText.List[Index];
End;

Function  TCorpus.GetContact_(Index : integer) : TContact;
Begin
  Result:=FContact.List[Index];
End;

Procedure TCorpus.SetColor(C : byte);
Begin
  FColor:=C;
End;

Function  TCorpus.GetParam(Index : integer) : string;
Begin
  if (Index<0) or (Index>=FParam.Count) then Result:=''
    else Result:=FParam.Strings[Index];
  if Result='' then
    Case Index of
      dpEvent : Result:='12345';
    End;
End;
Procedure TCorpus.SetParam(Index : integer; S : string);
Var
  I : integer;
Begin
  if Index<0 then Exit;
  For I:=FParam.Count-1 to Index do
    FParam.Add('');
  FParam[Index]:=S;
End;

Function  TCorpus.GetTok(Index : integer) : real;
Begin
  if IntInRange(Index,0,3) then GetTok:=FTok[Index]
    else GetTok:=-1;
End;

Procedure TCorpus.SetTok(Index : integer; T : real);
Begin
  if Tok[Index]=-1 then Exit;
  FTok[INdex]:=Abs(T);
End;

Procedure   TCorpus.MakeHubs(Net : TBaseClass);
Var I : integer;
Begin
  For I:=0 to CountContact-1 do
    Contact[I].MakeHub(Net);
End;

Function    TCorpus.MakeLocal(Var X,Y : integer) : boolean;
Begin
  MakeLocal:=False;
  if CursorIn(X,Y) then Exit;
  X:=(X-Bounds.Left) div CharSize;
  Y:=(Y-Bounds.Top ) div CharSize;
  MakeLocal:=True;
End;

Function    TCorpus.FindContactAtPos(X,Y : integer) : TContact;
Var I : integer;
Begin
  For I:=0 to CountContact-1 do
    if Contact[I].CursorIn(X,Y) then
      Begin Result:=FContact.Items[I]; Exit; End;
  Result:=nil;
End;

Function    TCorpus.FindTextAtPos(X,Y : integer) : TCorpusText;
Var I : integer;
Begin
  For I:=0 to TextCount-1 do
    if Text[I].CursorIn(X,Y) then
      Begin Result:=Text[I]; Exit; End;
  Result:=nil;
End;

Function    TCorpus.GetContactAt(Side : byte; Y : integer) : TContact;
Var I : integer;
Begin
  For I:=0 to CountContact-1 do
    Begin
      Result:=Contact[I];
      if (Result.Side=Side) and (Result.Y=Y) then Exit;
    End;
  Result:=nil;
End;

Function    TCorpus.GetFreePlaceForContact(MType : byte; Var Side : byte; Var Y : integer) : boolean;
Var
  J : integer;
  FI : boolean;
  Function aFindOnce : boolean;
  Begin
    Result:=False;
    if Y<0 then Exit;
    if Side in [drLeft,drRight] then
      Begin
        if Y>=(Bounds.Bottom-Bounds.Top) div Step then Exit;
      End
    else
      if Y>=(Bounds.Right-Bounds.Left) div Step then Exit;
    Result:=Not Assigned(GetContactAt(Side,Y));
  End;
  Function AFind : boolean;
  Var I : integer;
  Begin
    Result:=True;
    For I:=0 to J do
      Begin
        Y:=I;
        if Not Assigned(GetContactAt(Side,Y)) then Exit;
      End;
    Result:=False;
  End;
Begin
  FI:=(MType=mtIn);
  Result:=True;

  // Может там уже пусто
  if aFindOnce then Exit;

  J:=((Bounds.Bottom-Bounds.Top) div Step)-1;
  if FI then Side:=drLeft else Side:=drRight;
  if AFind then Exit;
  if FI then Side:=drRight else Side:=drLeft;
  if AFind then Exit;
  J:=((Bounds.Right-Bounds.Left) div Step)-1;
  if FI then Side:=drUp else Side:=drDown;
  if AFind then Exit;
  if FI then Side:=drDown else Side:=drUp;
  if AFind then Exit;
  Result:=False;
End;

Function    TCorpus.GetSideWidth(aSide : integer) : integer;
Var I : integer;
Begin
  With MainForm.Canvas.Font do
    Begin
      //Name :=Palette[clContactText].FontName;
      Size :=Palette[clContactText].Size;
      Style:=Palette[clContactText].FontStyles;
    End;
  Result:=0;
  For I:=0 to CountContact-1 do
    With Contact[I] do
      if Side=aSide then
        Result:=Max(Result,MainForm.Canvas.TextWidth(Caption)+Step2);
End;

Procedure   TCorpus.Move(X,Y : integer);
Var R : TRect;
Begin
  R:=Bounds; MoveRectTo(R,X,Y); Bounds:=R;
End;

Procedure TCorpus.MoveTo(dx,dy : integer; Elastic : boolean);
Var
  R : TRect;
  I : integer;
Begin
  R:=Bounds;
  MoveRect(R,dx,dy);
  Bounds:=R;
  For I:=0 to CountContact-1 do
    With Contact[I] do
      if Assigned(Hub) then
        if Elastic then THub(Hub).MoveTo(dx,dy)
          else Hub:=nil;

End;

Procedure   TCorpus.ShowHelp;
var
  F : boolean;
  S : string;
  CPU : TCPU;
begin
  if ModelType[dmBlackBox] then
    begin
      CPU:=CPUList.FindCPUByName(Parameters[dpBlackBoxName]);
      if not Assigned(CPU) then exit;
      S:=FullHelpFileName(ExtractFilePath(uSystem.SetRelativePath(ProgramPath,CPU.ModelDLLFile)),Parameters[dpHelpFile],MainForm.LNGName,F);
      if Not F then exit;
    end
  else
    begin
      S:=Parameters[dpHelpFile];
      if S<>'' then S:=Project.FullHelpFileName(S,F);
      if not F then
        begin
          S:=Project.FullHelpFileName(Project.HelpFile,F);
          if not F then Exit;
          S:=S+'#'+Name;
        end;
      end;
  StartHelp(S);
end;

Function    TCorpus.NewPin : TContact;
begin
  Result:=TContact.CreateFirst(Self);
  try
    {$IFDEF NewEditor}
    UpdateContact(Result);
    {$ENDIF}
    if not GetFreePlaceForContact(Result.MType,Result.FSide,Result.FY) then
      begin Result.Free; Result:=nil; end;
    AddContact(Result);
  except
    Result.Free; raise;
  end;
end;

Procedure   TCorpus.DirError;
Var T : TPoint;
Begin
  With ErrorParams do
    Begin
      if Assigned(aContact) then T:=aContact.Position
        else T:=Bounds.TopLeft;
      if Assigned(Owner) then
        MessageWindow.AddEditorMessage(aError,aMsg,TScheme(Owner).ProjectName,
          TScheme(Owner).FileName,TScheme(Owner).Name,T,0)
      else
        MessageWindow.AddEditorMessage(aError,aMsg,ProjectName,
          FileName,Name,T,0);
    End;
End;

Procedure   TCorpus.Error(aError : TMessageType; aMsg : string; aContact : TContact);
Begin
  ErrorParams.aError  :=aError;
  ErrorParams.aMsg    :=aMsg;
  ErrorParams.aContact:=aContact;
  DirError;
End;

Procedure   TCorpus.PrepareModeling;
Var
  I   : integer;
  P   : TDeviceParameter;
  Procedure aCheckAsm(P : TDeviceParameter);
  Var
    I   : integer;
    CPU : TCPU;
    S   : string;
  begin
    // Get CPU
    S:=P.ValueAsString;
    CPU:=CPUList.FindCPUByName(S);
    if Not Assigned(CPU) then
      Begin
        MessageWindow.AddEditorMessage(
          erWarning,Format(Ph(pherAssemblerNotFound),[S]),
          TScheme(Owner).ProjectName,TScheme(Owner).FileName,
          Name,Bounds.TopLeft,0);
        Exit;
      End;
    // Find source
    For I:=0 to FParameters.Count-1 do
      Begin
        P:=FParameters[I];
        if P.Default then Continue;
        S:=P.Caption;
        if CompareText(Copy(S,Length(S)-3,4),',SRC')=0 then
          CPU.Assembler(P.ValueAsString,P.Params.Text,Self);
      End;
  End;
  procedure aCheckProject(P : TDeviceParameter);
  var S   : string;
  begin
    // Get CPU
    S:=P.ValueAsString;
    if not FileExists(FullName(S)) then
{    if CompileWProject(S)<>s_Ok then}
      begin
        MessageWindow.AddDebugMessage(
          erError,Format(Ph(pherFileNotFound),[S]),
          TScheme(Owner).ProjectName,
          TScheme(Owner).FileName,
          Name,Bounds.TopLeft,0,nil,0);
        Exit;
      end;
  end;
Begin
  for I:=0 to CountContact-1 do
    Contact[I].PrepareModeling;
  // Check autostart parameters
  try
    For I:=0 to FParameters.Count-1 do
      Begin
        P:=FParameters[I];
        if P.Default then Continue;
//        if Not P.Options[dpoAutoStart] then Continue;
        if (P.Type_=dptAssembler) and (ModelTypeInt<>dmScheme) then aCheckAsm(P)
          else
        if (P.Type_=dptProject) and (ModelTypeInt<>dmScheme) then aCheckProject(P);
      End;
  except
  End;
End;

Function    TCorpus.GetContactByID(ID : TID) : TContact;
Var I : integer;
Begin
  if CountContact>0 then
    Begin
      I:=Contact[0].MagicWord;
      if I=-1 then Begin Result:=FContact[ID]; Exit; End;
      For I:=0 to CountContact-1 do
        Begin
          Result:=Contact[I];
          if Result.MagicWord=ID then Exit;
        End;
    End;
  Result:=nil;
End;

Function    TCorpus.GetIDByContact(Contact : TContact) : TID;
Begin
  Result:=Contact.MagicWord;
  if Result=-1 then Result:=FContact.IndexOf(Contact);
End;

Function    TCorpus.FindContactByName(aName : string; Var aContact : TContact) : boolean;
Var I,J : integer;
Begin
  J:=FContact.IndexOf(aContact);
  aContact:=nil;
  For I:=J+1 to CountContact-1 do
    Begin
      aContact:=Contact[I];
      if StrIComp(PChar(aContact.Name),PChar(aName))=0 then Break;
      aContact:=nil;
    End;
  Result:=Assigned(aContact);
End;

Procedure   TCorpus.CopyParameters(C : TCorpus);
  Procedure aCopyContacts;
  Var
    I : integer;
    CC,CO : TContact;
  Begin
    // Copy parameters
    For I:=0 to C.CountContact-1 do
      Begin
        CC:=C.Contact[I];
        if FindContactByName(CC.Name,CO) then
          Begin
            CO.BusName     :=CC.BusName;
            CO.OutputType.Assign(CC.OutputType);
            CO.ValueRect   :=CC.ValueRect;
          End;
      End;
  End;
Begin
  MagicWord:=C.MagicWord;
  Move(C.Bounds.Left,C.Bounds.Top);
  FFlags   :=C.FFlags;
  Owner    :=C.Owner;
  aCopyContacts;
  FParameters.Assign(C.FParameters);
  FParam.Assign(C.FParam);
End;

Procedure   TCorpus.CopyToString(S : TINIStrings);
Var
  I : integer;
  F : boolean;
Begin
  F:=Not S.FSections;
  if F then
    Begin
      S.Add(ClipName);
      S.InitWriteSections;
    End;
  Inherited CopyToString(S);
  S.Values['Name'     ]:=              Name         ;
  S.Values['FileName' ]:=              FileName     ;
  S.Values['Project'  ]:=              ProjectName  ;
  S.Values['Comment'  ]:=              Comment      ;
  S.Values['Bounds'   ]:=RectToStr    (Bounds      );
  S.Values['Color'    ]:=IntToStr     (Color       );
  S.Values['ModelType']:=IntToStr     (FModelType  );
  S.Values['Delay'    ]:=CompToStr    (Delay       );
  S.Values['State'    ]:=IntToStr     (CreationFlag);
  S.Values['Time'     ]:=DateTimeToStr(Time        );
  S.Values['LSide'    ]:=IntToStr     (LSide       );
  S.Values['RSide'    ]:=IntToStr     (RSide       );
  S.Values['CContact' ]:=IntToStr     (CountContact);
  S.Values['CText'    ]:=IntToStr     (CountText   );
  S.Values['MemoryType']:=IntToStr    (Integer(MemorySet.SType));
  S.Values['MemoryConstant']:=IntToStr(MemorySet.Constant );
  S.WriteSection(cbCorpus);

  For I:=0 to FParam.Count-1 do S.Add(FParam.Strings[I]);
  S.WriteSection(cbCorpusParameters_);

  For I:=0 to FParameters.Count-1 do
    S.Add(FParameters[I].AsStringInfo);
  S.WriteSection(cbCorpusParameters);

  For I:=0 to CountBlock-1 do S.Add(IntToStr(Blocks[I]));
  S.WriteSection(cbCorpusBlock);

  For I:=0 to CountContact-1 do
    Begin
      Contact[I].CopyToString(S);
      S.WriteSection(cbCorpusContact);
    End;

  For I:=0 to CountText-1 do
    Begin
      Text[I].CopyToString(S);
      S.WriteSection(cbCorpusText);
    End;

  if F then S.DoneWriteSections;
End;

Procedure   TCorpus.CopyFromString(S : TINIStrings);
Var
  I,CC,CT : integer;
  TC      : TContact;
  TT      : TCorpusText;
  F       : boolean;
Begin
  F:=Not S.FSections;
  if F then
    Begin
      if S[0]<>ClipName then Abort; S.Delete(0);
      S.InitReadSections;
    End;
  S.ReadSection(cbCorpus);
  Inherited CopyFromString(S);
  if S.Tag=0 then
    begin
  Name     :=              S.Values['Name'     ] ;
  FileName :=              S.Values['FileName' ] ;
  Project  :=GetProject   (S.Values['Project'  ]);
//  if Not Assigned(Project) then Abort;
  Comment  :=              S.Values['Comment'  ] ;
  Color    :=StrToInt     (S.Values['Color'    ]);
  FModelType:=StrToInt     (S.Values['ModelType']);
  CreationFlag := StrToInt     (S.Values['State'    ]);
  Time     :=StrToDateTime(S.Values['Time'     ]);
    end;
  Delay    :=StrToComp    (S.Values['Delay'    ]);
  Bounds   :=StrToRect    (S.Values['Bounds'   ]);
  LSide    :=StrToInt     (S.Values['LSide'    ]);
  RSide    :=StrToInt     (S.Values['RSide'    ]);
  CC       :=StrToInt     (S.Values['CContact' ]);
  CT       :=StrToInt     (S.Values['CText'    ]);
  MemorySet.SType:=TMemoryInitType(StrToInt(S.Values['MemoryType']));
  MemorySet.Constant:=StrToInt(S.Values['MemoryConstant']);
  if Not Assigned(Project) then Abort;

  S.ReadSection(cbCorpusParameters_);
  if S.Tag=0 then
    begin
  FParam.Clear;
  For I:=1 to S.Count-1 do FParam.Add(S.Strings[I]);
    end;

  S.ReadSection(cbCorpusParameters);
  if S.Tag=0 then
    begin
  FParameters.FreeAll;
  For I:=1 to S.Count-1 do
    FParameters.Add(TDeviceParameter.CreateFromInfo(S.Strings[I]));
    end;

  S.ReadSection(cbCorpusBlock);
  FBlocks.Clear;
  For I:=1 to S.Count-1 do FBlocks.Add(Pointer(StrToInt(S.Strings[I])));

  FContact.FreeAll;
  For I:=0 to CC-1 do
    Begin
      S.ReadSection(cbCorpusContact);
      TC:=TContact.CreateFirst(Self);
      try
        TC.CopyFromString(S);
        FContact.Add(TC);
      except
        TC.Free; raise;
      End;
    End;
  FText.FreeAll;
  For I:=0 to CT-1 do
    Begin
      S.ReadSection(cbCorpusText);
      TT:=TCorpusText.CreateFirst(Self);
      try
        TT.CopyFromString(S);
        FText.Add(TT);
      except
        TT.Free; raise;
      End;
    End;
  if F then S.DoneReadSections;
End;

Function    TCorpus.CopyTo : TCorpus;
Var
  I : integer;
  C : TContact;
  T : TCorpusText;
Begin
  Result:=TCorpus.Create(Name,FileName,Project.FileName,Bounds,Owner);
  try
    Result.Zoom:= Zoom;
    Result.Step:= Step;
    Result.Step2:= Step2;
    Result.Step4:= Step4;
    Result.FFlags :=FFlags;
    Result.Comment:=Comment;
    Result.MemorySet:=MemorySet;
    For I:=0 to FContact.Count-1 do
      Begin
        C:=Contact[I].CopyTo;
        C.Owner:=Result;
        Result.FContact.Add(C);
      End;
    For I:=0 to FText.Count-1 do
      Begin
        T:=Text[I].CopyTo;
        T.Owner:=Result;
        Result.FText.Add(T);
      End;
    For I:=0 to FParam.Count-1 do
      Result.FParam.Add(FParam[I]);
    Result.Color:=FColor;
    For I:=0 to 3 do
      Result.FTok[I]:=FTok[I];
    Result.FModelType:=FModelType;
    Result.Delay    :=Delay;
	Result.CreationFlag := CreationFlag;
    Result.Time     :=Time;
    Result.Owner    :=Owner;
    Result.NotSave  :=NotSave;
    Result.LSide    :=LSide;
    Result.RSide    :=RSide;
    Result.MagicWord:=MagicWord;
    Result.ClearBlocks;
    Result.CopyBlockFrom(FBlocks);

    For I:=0 to FParameters.Count-1 do
      Result.FParameters.Add(FParameters.Params[I].CopyTo);
  except
    Result.Free; raise;
  End;
End;

Function    TCorpus.FullName(FileName : string) : string;
Begin
  Result:=uSystem.SetRelativePath(ExtractFilePath(Project.FileName),FileName);
End;

Function    TCorpus.GetHeight : integer;
Begin
  Result:=Bounds.Bottom-Bounds.Top;
End;

Function    TCorpus.GetWidth : integer;
Begin
  Result:=Bounds.Right-Bounds.Left;
End;

function    TCorpus.GetParameterInfo(Param : ICorpusParameter; Index : integer) : Pointer;
begin
  Result:=nil;
  case Index of
    0 : ;
    {$IFDEF WithWInter}
    1 :
      begin
        if Param=nil then exit;
        Result:=StoreString(GetWProjectESI(FullName(fParameters.ParamsValueByName['Project']),PChar(Param.GetValue),fParameters.ParamsValueByName['CPU Type']));
      end;
    {$ENDIF}
  end;
end;

function    TCorpus.GetRelativePath(const FileName : string) : string;
begin
  if Owner<>nil then
    Result:=ExtractRelativePath(TScheme(Owner).ProjectName,FileName)
  else
    Result:=FileName;
end;

function    TCorpus.SetRelativePath(const FileName : string) : string;
begin
  if Owner<>nil then
    Result:=uSystem.SetRelativePath(ExtractFilePath(TScheme(Owner).ProjectName),FileName)
  else
    Result:=FileName;
end;

Procedure   TCorpus.ClearImage;
Begin
  PicBlack.Free; PicBlack:=nil;
  PicWhite.Free; PicWhite:=nil;
End;

Procedure   TCorpus.MakeImage(Image : TImageWithScroll; Palette : TPalette);
Var
  H : HDC;
Begin
  if Not Assigned(PicBlack) then PicBlack:=TPic.Create
    else
  if Not Assigned(PicWhite) then PicWhite:=TPic.Create
    else Exit;
  if Not Assigned(PicWhite) then PicWhite:=TPic.Create
    else Exit;

  H:=Image.Canvas.Handle;
  OldPos:=Bounds.TopLeft;
  try
    Image.FLocked:=True; Image.Delta:=Point(0,0);
    Move(Step,Step);
    PicWhite.Size:=Point(Width+Step*2,Height+Step*2);
    PicBlack.Size:=PicWhite.Size;
    Image.Canvas.Handle:=PicWhite.Canvas.Handle;
    Image.FillRect(Image.Canvas.ClipRect,clBlack);
    Draw(Image,Palette);
    Image.Canvas.Handle:=PicBlack.Canvas.Handle;
    Palette.AllBlack:=True;
    Draw(Image,Palette);
  finally
    Image.FLocked:=False;
    Palette.AllBlack:=False;
    Image.Canvas.Handle:=H;
    Move(OldPos.X,OldPos.Y);
  End;
End;

Function  TCorpus.GetBlock(Index : integer) : integer;
Begin
  if (Index>=0) and (Index<FBlocks.Count) then
    Result:=Integer(FBlocks[Index])
  else
    Result:=-1;
End;

Procedure TCorpus.SetBlock(Side : byte; Index : integer);
Var
  I : integer;
  P : Pointer;
Begin
  P:=Pointer(IntToInt(Side,Index));
  I:=FBlocks.IndexOf(P);
  if I<0 then FBlocks.Add(P)
    else FBlocks.Delete(I);
End;

Procedure TCorpus.CopyBlockFrom(List : TList);
Var I : integer;
Begin
  For I:=0 to List.Count-1 do
    FBlocks.Add(List[I]);
End;

Function  TCorpus.GetCountBlock : integer;
Begin
  Result:=FBlocks.Count;
End;

Function  TCorpus.GetIndex : integer;
Begin
  if Not Assigned(Owner) then Result:=-1
    else
  Result:=TScheme(Owner).FCorpus.IndexOf(Self);
End;

Function  TCorpus.GetHideCValue : boolean;
Var S : string;
Begin
  Result:=False;
  S:=Parameters[dpCorpusModeling];
  if Length(S)>0 then Result:=(S[1]='*');
End;

Procedure TCorpus.SetHideCValue(F : boolean);
Var S : string;
Begin
  S:=Parameters[dpCorpusModeling];
  While Length(S)<1 do S:=S+' ';
  if F then S[1]:='*' else S[1]:=' ';
  Parameters[dpCorpusModeling]:=S;
End;

Function  TCorpus.GetHideSValue : boolean;
Var S : string;
Begin
  Result:=False;
  S:=Parameters[dpCorpusModeling];
  if Length(S)>1 then Result:=(S[2]='*');
End;

Procedure TCorpus.SetHideSValue(F : boolean);
Var S : string;
Begin
  S:=Parameters[dpCorpusModeling];
  While Length(S)<2 do S:=S+' ';
  if F then S[2]:='*' else S[2]:=' ';
  Parameters[dpCorpusModeling]:=S;
End;

Function  TCorpus.GetRef : boolean;
Begin
  Result:=Flags[cfReference];
End;

Procedure TCorpus.SetRef(F : boolean);
Begin
  Flags[cfReference]:=F;
End;

Function  TCorpus.GetVHDLAbsent : boolean;
Begin
  Result:=Flags[cfVHDLAbsent];
End;

Procedure TCorpus.SetVHDLAbsent(F : boolean);
Begin
  Flags[cfVHDLAbsent]:=F;
End;

Function  TCorpus.IndexOfBlock(Side : byte; y : integer) : integer;
Var P : Pointer;
Begin
  P:=Pointer(IntToInt(Side,y));
  Result:=FBlocks.IndexOf(P);
End;

Function    TCorpus.Compare(C : TCorpus) : boolean;
Var I : integer;
Begin
  Result:=False;
  if (Project<>C.Project) or (FileName<>C.FileName) or
     (Delay<>C.Delay) or (FModelType<>C.FModelType) or
     (CountContact<>C.CountContact) then Exit;
  For I:=0 to CountContact-1 do
    if Not Contact[I].Compare(C.Contact[I]) then Exit;
  Result:=True;
End;

Function  TCorpus.GetModelingEnabled : boolean;
Begin
  Result:=Not Flags[cfNotModeling];
End;

Procedure   TCorpus.AddContact(C : TContact);
begin
  FContact.Add(C);
  C.Owner:=Self;
end;

Procedure   TCorpus.DeleteContact(C : TContact);
begin
  FContact.DeleteItem(C);
end;

Procedure AnnotateToFile(Project : TProject; AnnName,TMPFileName : string);
Var
  Size : integer;
  Stream : TNStream;
Begin
  EraseFile(TMPFileName);
  AnnName:=SetExt(AnnName,AnnExt);
  if Project.PrepareForRead(AnnName) then
    Begin
      Size:=Project.Stream.ReadInt;
    End else Exit;
  Stream:=TNStream.Create(TMPFileName,fmCreate);
  try
    Stream.CopyFrom(Project.Stream,Size);
  finally
    Stream.Free;
  End;
End;

Procedure FileToAnnotate(Project : TProject; AnnName,TMPFileName : string);
Var
  Stream : TNStream;
Begin
  Stream:=TNStream.Create(TMPFileName,fmOpenRead);
  try
    AnnName:=SetExt(AnnName,AnnExt);
    if Project.PrepareForWrite(AnnName) then
      Begin
        Project.Stream.WriteInt(Stream.Size);
        Project.Stream.CopyFrom(Stream,Stream.Size);
        Project.AfterWrite;
      End
    else
      raise EWriteError.Create(Project.FileName);
  finally
    Stream.Free;
  End;
End;

Procedure StringToAnnotate(Project : TProject; Const AnnName,Text : string);
Begin
  if Project.PrepareForWrite(SetExt(AnnName,AnnExt)) then
    Begin
      Project.Stream.WriteStr(Text);
      Project.AfterWrite;
    End
  else raise EWriteError.Create(Project.FileName);
End;

End.
