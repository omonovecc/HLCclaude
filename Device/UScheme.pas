unit uScheme;

interface

Uses
  Graphics, Windows, Classes, UProject, SysUtils, Controls, ComCtrls,
  UConsts,  UBaseClass, Menus, UMath, UCorpus, UImageWithScroll,
  UFontName, UMessageWindow, USystem, SystemPlus, UExtDesigner,
  BaseClasses, UHelp, uStrs, zlib,
  UMessageView, Phrase, ULanguage, EnvOptionsForm, ULayers,
  UPalette;

Const
  mtIn  = 0;
  mtOut = 1;
Const
  cbIOContact        = 'HLCCAD IOContact';
  cbScheme           = 'HLCCAD Scheme';
  cbSchemeParameters = 'HLCCAD Scheme parameters';
  cbSchemeText       = 'HLCCAD Scheme text';

const
  sitNone = 0;
  sitText = 1;

  StudentConstDelta      = 13639;

Type
  TScheme = class;

  TSchemeItem = class(TBaseClass)
  private
    fBounds : TRect;
    procedure SetBounds(const Value: TRect);
  public
    AutoSize : boolean;
    OldBounds : TRect;
    property Bounds : TRect read fBounds write SetBounds;

    function    ReadData(Stream : TNStream) : boolean;                             override;
    function    WriteData(Stream : TNStream) : boolean;                            override;
    function    CheckCursorType(var P : TPoint) : TCursor; virtual;
    function    Move(P,Delta : TPoint; Cursor : TCursor) : boolean; virtual;
    function    CopyTo : TSchemeItem; virtual;

    function    Edit : boolean; virtual;
  end;

  TSchemeText = class(TSchemeItem)
  public
    Text : string;
    Color,BkColor : TColor;
    TextAttr : integer;
    Size : integer;
    Style : TFontStyles;
    Zoom : double;
    Transparent : boolean;
    constructor Create;
    destructor  Destroy; override;

    function    CheckCursorType(var P : TPoint) : TCursor; override;
    function    ReadData(Stream : TNStream) : boolean;                             override;
    function    WriteData(Stream : TNStream) : boolean;                            override;
    procedure   CopyToString(S : TINIStrings);                                     override;
    procedure   CopyFromString(S : TINIStrings);                                   override;
    function    CopyTo : TSchemeItem; override;
    function    Edit : boolean; override;

    procedure   ReSize(FZoomScale,OldFZoomScale : Double);                         override;
    procedure   Draw(Image : TImageWithScroll; Palette : TPalette);                override;
  end;

  TIOContact = class(TContact)
  public
    Function    GetMType : byte;                       override;    stdcall;
    Procedure   SetMType(S : byte);                    override;    stdcall;
    // Position of contact
      // if contact on corpus
        //   X  - side of corpus (drXXXX)
        //   Y  - number of position on corpus
      // if contact on scheme
        //   X,Y - position on scheme
    Function    GetPosition : TPoint;                 override;     stdcall;
    Procedure   SetPosition(S : TPoint);              override;     stdcall;
    // Side
    //   For corpus - side of corpus (drXXXX)
    //   For scheme - direction of contact (drLeft,drRight)
    Procedure   SetSide(S : integer);                 override;     stdcall;
    //   Width - width of scheme contact
    Function    GetWidth : integer;                   override;     stdcall;
    Procedure   SetWidth(S : integer);                override;     stdcall;
    // Get Index (for ICorpus.DelContact)
    Function    GetIndex : integer;                   override;     stdcall;
  private
    FBounds : TRect;
    FDrawBounds : TRect;
  public
    Scheme    : TScheme;
    OldBounds : TRect;
    property Bounds     : TRect  read FBounds write FBounds;
    property DrawBounds : TRect  read FDrawBounds;
    property IndexOf    : integer read GetIndex;

    Constructor Create(AName   : string;
                       aBounds : TRect;
                       ACType  : byte;
                       AMType  : byte;
                       ADim    : integer;
                       AScheme : TScheme);
    Constructor CreateFirst(
                       aBounds : TRect;
                       AScheme : TScheme);
    Procedure   CreatePicture(Layer : TLayer);                                     override;
    Function    GetRealPosition : TPoint;                                          override;
    Function    ReadData(Stream : TNStream) : boolean;                             override;
    Function    WriteData(Stream : TNStream) : boolean;                            override;
    Procedure   DrawValue(Image : TImageWithScroll; Palette : TPalette);           override;
    Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);                override;
    Function    CursorIn(X,Y : integer) : boolean;                                 override;
    procedure   ReSize(FZoomScale : Double; OldFZoomScale : Double);               override;
    Procedure   Move(x,y : integer);
    Procedure   MoveTo(dx,dy : integer; Elastic : boolean);
    Procedure   CheckLine;

    Function    CopyTo : pointer;                                                  override;
    Procedure   CopyToString(S : TINIStrings);                                     override;
    Procedure   CopyFromString(S : TINIStrings);                                   override;
  End;

  TScheme = class(TBaseScheme,IScheme)
  public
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
  private
    FMessageView      : TMessageView; // For error show
    Function  GetProjectName : string;
    Function  GetParam(Index : integer) : string;
    Procedure SetParam(Index : integer; S : string);
    Function  GetCorpus_(Index : integer) : TCorpus;
    Procedure SetCorpus_(Index : integer; D : TCorpus);
    Function  GetCountContact : integer;
    Function  GetContact_(Index : integer) : TIOContact;
    Procedure SetContact_(Index : integer; P : TIOContact);
    Function  GetBounds : TRect;
    procedure SetZoom(Z : double);
    Procedure SetMessageView(MV : TMessageView);
  public
    FZoom      : double;
    fItems    : TNList;
    ISelf     : PScheme;
    MagicWord : integer;
    FDraw     : pointer;
    ModelingStateFile,TestFile,Name,FileName    : string;
    FParam           : TStringList;
    FStep,FStep2,FStep4     : integer;      { шаг сетки }
    Net              : TBaseClass;
    State            : word;
    Project          : TProject;

    FCorpus          : TNList;

    Time             : TDateTime;
    FContact         : TNList;
    Color            : byte;
    Modified         : boolean;
    FullDraw         : boolean; { не рисовать спрайтами }
    Reload           : boolean;
    Owner            : pointer;

    TempPtr          : TObject; // For debug window sprite
    Delta            : TPoint;  // For debug window delta

    // Свойства
    property ADraw     : pointer read FDraw       write FDraw;
    property ProjectName                 : string     read GetProjectName;
    property Parameters[Index : integer] : string     read GetParam   write SetParam;
    property Corpus[Index : integer]     : TCorpus    read GetCorpus_  write SetCorpus_; default;
    property Contact[Index : integer]    : TIOContact read GetContact_ write SetContact_;
    property Bounds                      : TRect      read GetBounds;
    property Zoom : double read FZoom write SetZoom;
    property Step : integer read FStep;
    property Step2 : integer read FStep2;
    property Step4 : integer read FStep4;
    property MessageView                 : TMessageView read FMessageView write SetMessageView;
    property Contacts                    : TNList       read FContact;

    Function  CountContact : integer;
    Function  CountCorpus : integer;

    Procedure   CheckMagic;
    Constructor Create_;
    Constructor Create(AName,AFileName,AProjectName : string);
    Constructor CreateFromProject(P : TProject; aName,aFileName : string);
    Destructor  Destroy;                                Override;
    Function    ReadData(Stream : TNStream) : boolean;  Override;
    Function    WriteData(Stream : TNStream) : boolean; Override;
    procedure   ReSizeToNormal;
    procedure   ReSizeToN(N : integer);
    Procedure   Draw(Image : TImageWithScroll; Palette : TPalette);

    Function    SaveTo : boolean;
    Function    FullName(FileName : string) : string;

    Procedure   CreatePicture(Layer : TLayer);
    Procedure   EnabledAll(F : boolean);

    Function    GetIOContactByXY(X,Y : integer) : TIOContact;
    Procedure   InsertIO(Index : integer; IO : TIOContact);
    Procedure   DeleteIO(Index : integer);

    Procedure   InsertCorpus(Index : integer; C : TCorpus);
    Procedure   DeleteCorpus(Index : integer);

    Function    NewPin(R : TRect) : TContact;
    Procedure   AddContact(C : TContact);
    Procedure   DeleteContact(C : TContact);

    Function    GetShortFileName : string;
    Function    FindItem(X,Y,Count : integer) : TBaseClass;
    Function    GetCorpusByXY(X,Y : integer) : TCorpus;
    Function    GetCorpusByXY2(X,Y : integer) : TCorpus; // для отображения курсора crMove над контактами корпуса
    Procedure   Delete(D : TCorpus);
    Procedure   AddCorpusTo(X,Y : integer; C : TCorpus; aClear : boolean);
    Function    CountDeviceByName(AFileName : string) : integer;
    Function    FindContactByName(aName : string) : TContact;
    Function    GetContactByName(aName : string; Var aContact : TContact) : boolean;
    Function    GetCorpusByName(aName : string) : TCorpus;

    Procedure   ChangeName(RC : RChangeName);
    Procedure   UpdateReference(Var O : TCorpus; Always : boolean = False);

    Procedure   ShowHelp;

    Function    GetCorpusByID(ID : TID) : TCorpus;
    Function    GetIDByCorpus(Corpus : TCorpus) : TID;
    Function    GetContactByID(ID : TID) : TContact;
    Function    GetIDByContact(Contact : TContact) : TID;
    Procedure   SetModelingConnect;
    Procedure   PrepareModeling;
    Function    PlacementInScheme(ContactName : string; Var Count : longint) : TIOContact;
    Procedure   MakeHubs;
    Procedure   DrawValue(Image : TImageWithScroll; Palette : TPalette);

    Procedure   CopyToString(S : TINIStrings);          Override;
    Procedure   CopyFromString(S : TINIStrings);        Override;
  End;

Function  OpenSchemeEditor(ProjectName,FileName : string) : Pointer;
Function  CheckSchemeOnExistence(ProjectName,FileName : string) : boolean;

Const
  NeedShowException : boolean = True;

implementation

Uses
  UCLConsts, UNet, UProjectInspector, UMain, UDrag, Forms, UBus, UContactParameters,
  {$IFNDEF NoEditor}
  UDeviceEditor,
  {$ENDIF}
  uTextEdit, UDrawDevice, UResourceFile, UPicture;

//////////////////// TIOContact ////////////////////
Function    TIOContact.GetMType : byte;
Begin
  Result:=FMType;
  if Result=mtIn then Result:=mtOut
    else
  if Result=mtOut then Result:=mtIn;
End;

Procedure   TIOContact.SetMType(S : byte);
Begin
  FMType:=S;
  // Invert type
  FMType:=GetMType;
End;
// Position of contact
  // if contact on corpus
    //   X  - side of corpus (drXXXX)
    //   Y  - number of position on corpus
  // if contact on scheme
    //   X,Y - position on scheme
Function    TIOContact.GetPosition : TPoint;
Begin
  Result:=Point(FBounds.Left div Step,FBounds.Top div Step);
End;
Procedure   TIOContact.SetPosition(S : TPoint);
Begin
  Move(S.X*Step,S.Y*Step);
End;
Procedure   TIOContact.SetSide(S : integer);
Begin
  if Not (S in [drLeft,drRight]) then S:=drRight;
  FSide:=S; 
End;
//   Width - width of scheme contact
Function    TIOContact.GetWidth : integer;
Begin
  Result:=(FBounds.Right-FBounds.Left) div Step;
End;
Procedure   TIOContact.SetWidth(S : integer);
Begin
  FBounds.Right:=FBounds.Left+S*Step;
End;
// Get Index (for ICorpus.DelContact)
Function    TIOContact.GetIndex : integer;
Begin
  Result:=Scheme.FContact.IndexOf(Self);
End;

Constructor TIOContact.Create(
                       AName   : string;
                       aBounds : TRect;
                       ACType  : byte;
                       AMType  : byte;
                       ADim    : integer;
                       AScheme : TScheme);
var
  R : TRect;
Begin
  Inherited Create(AName,0,0,ACType,AMType,ADim,nil);
  ClipName:=cbIOContact;
  Scheme:=aScheme;
  Bounds:=aBounds;
  ValueRect:=Rect(0,-5,-1,0);
  if AMType=mtIn then Side:=drRight else Side:=drLeft;
  if CType in [ctBus,ctDOTBUS] then
    begin
      if Dimension=1 then CType:=ctLine
    end
  else
    if Dimension>1 then CType:=ctBus;
  Version:=4;
End;

Constructor TIOContact.CreateFirst(
                   aBounds : TRect;
                   AScheme : TScheme);
Begin
  Create('DATA',aBounds,ctLine,mtIn,1,AScheme);
End;

Function    TIOContact.ReadData(Stream : TNStream) : boolean;
  Procedure aReadBounds;
  Var
    B : TRect;
    S : string;
  Begin
    B.Left:=Stream.ReadInt; B.Top :=FY;
    With MainForm.Canvas do
      Begin
        Font.Size:=CharSize;
//        Font.Name:=fnContactName;
        S:=Caption;
        if Length(S)>0 then
          if S[1]='^' then S:=Copy(S,2,Length(S));
        B.Right:=B.Left+TextWidth(S)+2*Step;
        B.Bottom:=B.Top+Step;
      End;
    RectToGrid(B,Scheme.Step);
    Bounds:=B;
  End;
Begin
  Version:=Stream.ReadWord;
  if Version>3 then InvalidNumberVersion(3);
  Inherited ReadData(Stream);

  if Version>2 then Bounds:=Stream.ReadRect
    else aReadBounds;
  if Version>1 then BusName:=Stream.ReadStr;
  Result:=True;
End;

Function    TIOContact.WriteData(Stream : TNStream) : boolean;
Begin
  Stream.WriteWord(3);
  Inherited WriteData(Stream);
  Stream.WriteRect(Bounds);
  Stream.WriteStr(BusName);
  Result:=True;
End;

Procedure   TIOContact.CreatePicture(Layer : TLayer);
Begin
  if FDraw=nil then
    begin FDraw:=TDrawSchemeContact.Create(Layer,Self); TDrawBase(Scheme.ADraw).AddItem(FDraw); end;
End;

Procedure   TIOContact.DrawValue;
Var
  CF,CT : longint;
  SS    : string;
Begin
  if Color=dcNormal then
    Begin CT:=Palette[clIOValue].Color; End
  else
    Begin CT:=Palette[clIODrag].Color; End;
  CF:=Palette[clSpace].Color;
  With Image do
    Begin
      SS:=outValue;
      if Length(SS)=0 then outValue:='?';
      { Set size Value }
      FValueRect.BottomRight:=
        Point(Canvas.TextWidth(SS),Canvas.TextHeight(SS));
      Dec(LocalPos.Y,FValueRect.Bottom);
      if Side=drRight then
        TextOut(Position.X+ValueRect.Left-ValueRect.Right,
          Position.Y+ValueRect.Top-2,SS,CT,CF)
      else
        TextOut(Position.X+ValueRect.Left+Step,
          Position.Y+ValueRect.Top-2,SS,CT,CF);
    End;
End;

Procedure   TIOContact.Draw;
Var
  W,H,I,J,Gap  : integer;
  C,CF,CU,CD : longint;
  S          : string;
  R,RR       : TRect;
  ULine      : boolean;
  P1,P2      : TPoint;
  Step,Step2 : integer;

  Procedure aDrawBounds;
  Var F : boolean;
  Begin
    With Image do
      Begin
        if Side=drLeft then
          Begin
            P1:=Point(R.Right+Step2,R.Top+H);
            P2:=Point(R.Right,R.Top+H);
          End
        else
          Begin
            P1:=Point(R.Left-Step2,R.Top+H);
            P2:=Point(R.Left,R.Top+H);
          End;
         if CType in [ctBus,ctDOTBus] then
          Begin
            if Color=dcError then CU:=Palette[clContactNotConnect].Color
              else CU:=Palette[clBus].Color;
            Line(P1.X,P1.Y  ,P2.X,P2.Y  ,CU);
            Line(P1.X,P1.Y+1*Gap,P2.X,P2.Y+1*Gap,CU);
            Line(P1.X,P1.Y-1*Gap,P2.X,P2.Y-1*Gap,Palette[clBusFrame].Color);
            Line(P1.X,P1.Y+2*Gap,P2.X,P2.Y+2*Gap,Palette[clBusFrame].BkColor);
          End
        else
          Begin
            if Color=dcError then CU:=Palette[clContactNotConnect].Color
              else CU:=Palette[clBus].Color;
            Line(P1.X,P1.Y  ,P2.X,P2.Y  ,CU);
            Line(P1.X,P1.Y-1*Gap,P2.X,P2.Y-1*Gap,Palette[clLineFrame].Color);
            Line(P1.X,P1.Y+1*Gap,P2.X,P2.Y+1*Gap,Palette[clLineFrame].BkColor);
          End;
        // Fill inner
        if MType=mtBI then
          Begin
            Polygon([
              Point(R.Left+Step2 ,R.Bottom),
              Point(R.Left       ,R.Top+H+1*Gap),
              Point(R.Left       ,R.Top+H-1*Gap),
              Point(R.Left+Step2 ,R.Top),
              Point(R.Right-Step2,R.Top),
              Point(R.Right      ,R.Top+H-1*Gap),
              Point(R.Right      ,R.Top+H+1*Gap),
              Point(R.Right-Step2,R.Bottom)
              ],CU,CF);
            Line(R.Left       ,R.Top+H+1*Gap,R.Left+Step2 ,R.Bottom ,CD);
            Line(R.Left+Step2 ,R.Bottom ,R.Right-Step2,R.Bottom ,CD);
            Line(R.Right-Step2,R.Bottom ,R.Right      ,R.Top+H+1*Gap,CD);
          End
        else
          Begin
            F:=MType=mtIn;
            if F then F:=(Side=drLeft)
              else F:=(Side=drRight);
            if F then
              Begin
                Polygon([
                  Point(R.Left+Step2 ,R.Bottom),
                  Point(R.Left       ,R.Top+H+1*Gap),
                  Point(R.Left       ,R.Top+H-1*Gap),
                  Point(R.Left+Step2 ,R.Top),
                  Point(R.Right      ,R.Top),
                  Point(R.Right      ,R.Bottom)
                  ],CU,CF);
                Line(R.Right     ,R.Top    ,R.Right     ,R.Bottom,CD);
                Line(R.Left+Step2,R.Bottom ,R.Right     ,R.Bottom,CD);
              End
            else
              Begin
                Polygon([
                  Point(R.Right-Step2,R.Top),
                  Point(R.Right      ,R.Top+H-1*Gap),
                  Point(R.Right      ,R.Top+H+1*Gap),
                  Point(R.Right-Step2,R.Bottom),
                  Point(R.Left       ,R.Bottom),
                  Point(R.Left       ,R.Top)
                  ],CU,CF);
                Line(R.Right      ,R.Top+H+1*Gap,R.Right-Step2,R.Bottom,CD);
                Line(R.Right-Step2,R.Bottom ,R.Left       ,R.Bottom,CD);
              End;
          End;

        //!Canvas.Font.Name :=Palette[clIOText].FontName;
        Canvas.Font.Size :=Round(Scheme.Zoom*Palette[clIOText].Size);   //TScheme(Owner)
        Canvas.Font.Style:=Palette[clIOText].FontStyles;
        C:=Palette[clIOText].Color;
        S:=Self.Caption;
        R:=Rect(R.Left+Step2,R.Top+1,R.Right-Step2,R.Bottom-1);
//        Inc(R.Left,W div 2);
        if Length(S)>0 then
          if S[1]='^' then
            Begin
              I:=R.Left+(R.Right-R.Left-Canvas.TextWidth(S)) div 2;
              J:=R.Top+(R.Bottom-R.Top-Canvas.TextHeight(S)) div 2;
              Line(I,J,I+Canvas.TextWidth(S)-5*Gap,J,C);
              S:=Copy(S,2,Length(S));
            End;
        TextOut(R.Left+(R.Right-R.Left-Canvas.TextWidth(S)) div 2,
          R.Top+(R.Bottom-R.Top-Canvas.TextHeight(S)) div 2,S,C,CF);
      End;
  End;

Begin
  Gap:=Round(LineWidth*Scheme.Zoom);
  Image.Canvas.Pen.Width:=Gap;
  Step:=Scheme.Step;
  Step2:=Scheme.Step2;
  CF:=Palette[clIOFill ].Color;
  Case Color of
    dcDrag   : Begin CU:=Palette[clIODrag].Color; CD:=CU; End;
    dcSelect : Begin CU:=Palette[clIOSelect].Color; CD:=CU; End;
    else Begin CU:=Palette[clIOFrame].Color; CD:=Palette[clIOFrame].BkColor; End;
  End;
  With Image do
    Begin
      R:=Bounds; FDrawBounds:=R;
      Inc(R.Top); Dec(R.Bottom); 
      RR:=DrawBounds;
      H:=(R.Bottom-R.Top) div 2;
      if IntersectBounds(RR,R) then aDrawBounds;

      R:=Bounds;
      if Dimension>1 then
        Begin
          //!Canvas.Font.Name :=Palette[clIODimension].FontName;
          Canvas.Font.Size :=Round(Scheme.Zoom*Palette[clIODimension].Size);   //TScheme(Owner)
          Canvas.Font.Style:=Palette[clIODimension].FontStyles;
          C:=Palette[clIODimension].Color;
          S:=IntToStr(Dimension);
          CF:=Palette[clSpace].Color;
          J:=R.Top+((R.Bottom-R.Top) div 2)-Canvas.TextHeight(S);
          if Side=drLeft then TextOut(R.Right,J,S,C,CF)
            else TextOut(R.Left-Canvas.TextWidth(S),J,S,C,CF);
        End;
      if Not Assigned(Hub) then
        Begin
          S:=BusName;
          if Length(S)=0 then Exit;
          ULine:=False;
          if Length(S)>0 then
            if S[1]='^' then
              Begin
                ULine:=True;
                S:=Copy(S,2,Length(S));
              End;
          //!Canvas.Font.Name :=Palette[clLineName].FontName;
          Canvas.Font.Size :=Round(Scheme.Zoom*Palette[clLineName].Size); //TScheme(Owner)
          Canvas.Font.Style:=Palette[clLineName].FontStyles;
          C:=Palette[clLineName].Color;
          CF:=Palette[clSpace].Color;
          W:=Canvas.TextWidth(S); H:=Canvas.TextHeight(S);
          if Side=drLeft then
            Begin
              Inc(FDrawBounds.Right,W);
              TextOut(R.Right+Step,R.Top+(Step-H) div 2,S,C,CF);
              if ULine then
                Line(R.Right+Step,R.Top+(Step-H) div 2,R.Right+Step+W,R.Top+(Step-H) div 2,C)
            End
          else
            Begin
              Dec(FDrawBounds.Right,W);
              TextOut(R.Left-W-Step,
                R.Top+(Step-H) div 2,S,C,CF);
              if ULine then
                Line(
                  R.Left-W-Step,R.Top+(Step-H) div 2,
                  R.Left-Step,R.Top+(Step-H) div 2,C);
            End;
        End;
    End;
End;

Function    TIOContact.CursorIn(X,Y : integer) : boolean;
Var R : TRect;
Begin
  R:=Bounds;
  if Side=drRight then Dec(R.Left,Scheme.Step2) else Inc(R.Right,Scheme.Step2); 
  CursorIn:=PointInRect(Point(X,Y),R);
End;

Function  TIOContact.GetRealPosition : TPoint;
Var R : TRect;
Begin
  R:=Bounds;
  if Side=drLeft then Result:=Point(R.Right,R.Top)
    else Result:=Point(R.Left-Scheme.Step,R.Top);
End;

Procedure   TIOContact.Move(x,y : integer);
Var R : TRect;
Begin
  R:=Bounds;
  R.Right :=X+R.Right-R.Left;
  R.Bottom:=Y+R.Bottom-R.Top;
  R.Left  :=X;
  R.Top   :=Y;
  BoundsToGrid(R,Scheme.Step2);
  Bounds:=R;
End;

Procedure   TIOContact.MoveTo(dx,dy : integer; Elastic : boolean);
Var R : TRect;
Begin
  R:=Bounds;
  MoveRectTo(R,R.Left+dx,R.Top+dy);
  BoundsToGrid(R,Scheme.Step2);
  Bounds:=R;
  if Assigned(Hub) then
    if Elastic then THub(Hub).MoveTo(dx,dy)
      else Hub:=nil;
End;

Procedure   TIOContact.CheckLine;
Begin
  if Assigned(Hub) then
    Begin
      THub(Hub).Number:=-2;
      TNet(Scheme.Net).CheckHub(THub(Hub));
      THub(Hub).Number:=0;
    End;
End;

Function TIOContact.CopyTo : pointer;
Begin
  Result:=TIOContact.Create(Name,Bounds,CType,MType,Dimension,Scheme);
  try
    TIOContact(Result).Caption     :=Caption;
    TIOContact(Result).Side        :=Side;
    TIOContact(Result).OutputType.Assign(OutputType);
    TIOContact(Result).BusName     :=BusName;
    TIOContact(Result).ValueRect   :=ValueRect;
    TIOContact(Result).Delay       :=Delay;
    TIOContact(Result).Scheme      :=Scheme;
    TIOContact(Result).MagicWord   :=MagicWord;
  except
    TIOContact(Result).Free; raise;
  End;
End;

Procedure   TIOContact.CopyToString(S : TINIStrings);
Begin
  S.Add(ClipName);
  Inherited CopyToString(S);
  S.Values['Bounds']:=RectToStr(FBounds);
End;

Procedure   TIOContact.CopyFromString(S : TINIStrings);
Begin
  Inherited CopyFromString(S);
  FBounds:=StrToRect(S.Values['Bounds']);
End;

procedure TIOContact.ReSize(FZoomScale : Double; OldFZoomScale : Double);
var
 R : TRect;
begin
 R := Bounds;
 R.Left:=Round(R.Left/OldFZoomScale*FZoomScale);
 R.Right:=Round(R.Right/OldFZoomScale*FZoomScale);
 R.Top:=Round(R.Top/OldFZoomScale*FZoomScale);
 R.Bottom:=Round(R.Bottom/OldFZoomScale*FZoomScale);
 Bounds:=R;
end;

//////////////////// TScheme ////////////////////
// Interface version
Function    TScheme.GetVersion : integer;
Begin
  Result:=0;
End;
// Test file
Function    TScheme.GetTestFile : PChar;
Begin
  Result:=PChar(TestFile);
End;
Procedure   TScheme.SetTestFile(S : PChar);
Begin
  TestFile:=S;
End;
// Delete contacts, corpuses and connects
Procedure   TScheme.ClearAll;
Begin
  FContact.FreeAll;
  FCorpus .FreeAll;
End;
// Contacts
Function    TScheme.GetContactCount : integer;
Begin
  Result:=FContact.Count;
End;
Procedure   TScheme.GetContact;
Begin
  P:=Contact[S].ISelf^;
End;
Procedure   TScheme.FindContact;
Var C : TContact;
Begin
  C:=nil;
  if GetContactByName(S,C) then P:=C.ISelf^ else P:=nil;
End;
Procedure   TScheme.NewContact;
Var C : TIOContact;
Begin
  C:=TIOContact.CreateFirst(Rect(Step*3,Step*3,Step*14,Step*4),Self);
  FContact.Add(C);
  P:=C.ISelf^;
End;
Procedure   TScheme.DelContact(S : integer);
Begin
  FContact.AtFree(S);
End;
Procedure   TScheme.ClearContacts;
Begin
  FContact.FreeAll;
End;
// Connects       
Function    TScheme.GetConnectCount : integer;
Begin
  Result:=0;
End;
Procedure   TScheme.GetConnect;
Begin
  P:=nil;
End;
Procedure   TScheme.NewConnect;
Begin
  P:=nil;
End;    
Procedure   TScheme.DelConnect(S : integer);
Begin
End;
Procedure   TScheme.ClearConnects;
Begin
End;
// Corpuses
Function    TScheme.GetCorpusCount : integer;
Begin
  Result:=FCorpus.Count;
End;
Procedure   TScheme.GetCorpus;
Begin
  P:=Corpus[S];
End;
Procedure   TScheme.NewCorpus;
Var C : TCorpus;
Begin
  C:=TCorpus.Create('Device',SetExt(Project.NewFileName,CorpusExt),
    Project.FileName,DefaultDeviceSize,Self);
  AddCorpusTo(Step*Random(10),Step*Random(10),C,True);
  P:=C;
End;
// ProjectName - filename of project file (Standard.prj)
// Name - name of corpus with folders (Logic\AND\AND8)
Procedure   TScheme.AddCorpus;
Var
  PR : TProject;
  PI : TProjectItem;
  S  : string;
  C  : TCorpus;
Begin
  P:=nil;
  PR:=GetProject(ProjectName);
  if Not Assigned(PR) then Exit;
  S:=Name;
  PI:=PR.FindFirst(S);
  if Not Assigned(PI) then Exit;
  try
    S:=SetExt(PI.FileName,CorpusExt);
  finally
    PI.Free;
  end;
  if Not PR.ExistData(S) then Exit;
  C:=TCorpus.CreateFromProject(PR,S,Self);
  CheckMagic;
  AddCorpusTo(Step*Random(20),Step*Random(20),C,True);
  P:=C;
End;
Procedure   TScheme.DelCorpus(S : integer);
Begin
  FCorpus.AtFree(S);
End;
Procedure   TScheme.ClearCorpuses;
Begin
  FCorpus.FreeAll;
End;
// Save scheme
Procedure   TScheme.Save;
Begin
  Modified:=True;
  SaveTo;
End;

Procedure TScheme.SetZoom(Z : double);
begin
  FZoom:=Z;
  FStep:=Round(UConsts.Step*FZoom);
  FStep2:=Round(UConsts.Step2*FZoom);
  FStep4:=Round(UConsts.Step4*FZoom);
end;

Procedure   TScheme.AssignCorpusPins(Corpus : ICorpus);
var
  I : integer;
  R : TRect;
  ICC : IContact;
  CC  : TIOContact;
begin
  FContact.FreeAll;
  R.Left:=Step*2; R.Right:=Step*4;
  R.Top:=Step*2; R.Bottom:=Step*3;
  For I:=0 to Corpus.GetContactCount-1 do
    begin
      Corpus.GetContact(I,ICC);
      try
        CC:=TIOContact.Create(ICC.GetName,R,ICC.GetCType,ICC.GetMType,ICC.GetDimension,Self);
        CC.PType:=ICC.GetPType;
        FContact.Add(CC);
        CC.Side:=drLeft;
        Case CC.MType of
          mtIn  : CC.MType:=mtOut;
          mtOut : CC.MType:=mtIn;
        end;
      finally
        ICC:=nil;
      end;
      MoveRect(R,0,Step*2);
    end;
end;

Constructor TScheme.Create_;
Begin
  Zoom:=UConsts.BaseZoom;
  Inherited Create;
  _AddRef;
  MagicWord:=Random(High(Integer));
  fItems:=TNList.Create;
  Time     :=Now;
  ClipName :=cbScheme;
  FContact:=TNList.Create;
  Color    :=1;
  State    :=0;
  FCorpus  :=TNList.Create;
  FParam   :=TStringList.Create;
  Net      :=TNet.Create;
  GetMem(ISelf,SizeOf(IScheme)); FillChar(ISelf^,SizeOf(IScheme),0); ISelf^:=Self;
End;

Constructor TScheme.Create(AName,AFileName,AProjectName : string);
Begin
  Create_;
  Project:=GetProject(AProjectName);
  if Not Assigned(Project) then Abort;

  Name     :=aName;
  FileName :=SetExt(aFileName,SchemeExt);
End;

Destructor  TScheme.Destroy;
Begin
  fItems.Free;
  FCorpus.Free;
  FContact.Free;
  Net.Free;
  TempPtr.Free;
  FMessageView.Free;
  if Assigned(ISelf) then FreeMem(ISelf);
  Inherited Destroy;
End;

procedure TScheme.ReSizeToN(N : integer);
var
    I,J         : integer;
    ZoomFactor  : double;
begin
ZoomFactor:=UConsts.ZoomFactor;
if (N<0) then
   ZoomFactor:=-ZoomFactor;
   
For J:=1 to abs(N) do
   begin
   Zoom:=Zoom+ZoomFactor;
   For I:=0 to FContact.Count-1 do
      TBaseClass(FContact.Items[I]).ReSize(Zoom,Zoom-ZoomFactor);
   For I:=0 to FCorpus.Count-1 do
      TBaseClass(FCorpus.Items[I]).ReSize(Zoom,Zoom-ZoomFactor);
   for I:=0 to fItems.Count-1 do
      TSchemeItem(FItems.List[I]).ReSize(Zoom,Zoom-ZoomFactor);

   Net.ReHub(Zoom,Zoom-ZoomFactor);
   end;
end;

procedure   TScheme.ReSizeToNormal;
Var I,J,N : integer;
begin
   N:=Round((Zoom-UConsts.BaseZoom)/ZoomFactor);
   For J:=1 to N do
   begin
   Zoom:=Zoom-ZoomFactor;
   For I:=0 to FContact.Count-1 do
      TBaseClass(FContact.Items[I]).ReSize(Zoom,Zoom+ZoomFactor);
   For I:=0 to FCorpus.Count-1 do
      TBaseClass(FCorpus.Items[I]).ReSize(Zoom,Zoom+ZoomFactor);
   for I:=0 to fItems.Count-1 do
      TSchemeItem(FItems.List[I]).ReSize(Zoom,Zoom+ZoomFactor);
   Net.ReHub(Zoom,Zoom+ZoomFactor);
   end;

end;

Procedure   TScheme.SetMessageView(MV : TMessageView);
Begin
  FMessageView.Free;
  FMessageView:=MV;
End;

Constructor TScheme.CreateFromProject(P : TProject; aName,aFileName : string);
Begin
  { Стандартная инициализация }
  try
    Create(aName,AFileName,P.FileName);
  except
    raise EReadError.CreateFMT(Ph(pherReadFile),[P.FileName]);
  End;
  { Если уже создано описание - загрузить }
  if P.ExistData(FileName) then
    Begin
      if P.PrepareForRead(FileName) then
        if ReadData(P.Stream) then Exit;
    End else Exit;
  raise EReadError.CreateFMT(Ph(pherReadFile),[P.FileName]);
End;

Function    TScheme.ReadData(Stream : TNStream) : boolean;    //Herrrrrr
  Function AReadContacts(List : TNList) : boolean;
  Var
    O : TBaseClass;
    I,K : integer;
    D:TIOContact;
   Begin
    Result:=False;
    List.FreeAll; K:=Stream.ReadInt;
    For I:=1 to K do
      Begin
        O:=TIOContact.Create('',Rect(0,0,1,1),ctLine,mtIn,1,Self);
        if Assigned(O) then
          Begin O.ReadData(Stream);
           List.Add(O); End else Exit;
      End;
    Result:=True;
  End;
  Function  BReadData(List : TStringList) : boolean;
  Var I,K : integer;
  Begin
    Result:=False;
    List.Clear; K:=Stream.ReadInt;
    try
      For I:=1 to K do List.Add(Stream.ReadStr);
    except
      Exit;
    End;
    Result:=True;
  End;
  Function  aReadDevices(List : TNList) : boolean;
  Var
    O     : TCorpus;
    I,K,J,N   : integer;
    S     : string;
    Pos   : integer;
    Zoom  : Double;
  Begin
    List.FreeAll; K:=Stream.ReadInt;
    For I:=1 to K do
      Begin
        S:=Stream.ReadStr;
        O:=TCorpus.CreateFirst(S,Stream.ReadStr,Self);
        try
          Pos:=0;
          O.ReadData(Stream);
          {Zoom:=1.0;
          N:=Round((UConsts.Zoom-1)/0.35);
          UConsts.Step:=18;
          UConsts.Step2:=9;
          UConsts.Step4:=4;
          For J:=1 to N do
           begin
            Zoom:=Zoom+0.35;
            UConsts.Step:=Round(UConsts.Step/(Zoom-0.35)*Zoom);
            UConsts.Step2:=Round(UConsts.Step2/(Zoom-0.35)*Zoom);
            UConsts.Step4:=Round(UConsts.Step4/(Zoom-0.35)*Zoom);
            O.ReSize(Zoom,Zoom-0.35);
           end;}

          O.Owner:=Self;
          O.Net:=TNet(Net);
          List.Add(O);
          try
            if O.Reference then
              try
                Pos:=Stream.Position;
                Self.UpdateReference(O);
              finally
                Stream.Position:=Pos;
              End;
          except
            List.DeleteItem(O); raise;
          End;
        except
          O.Free; raise;
        End;
      End;
    if List.Count>1 then
      if TCorpus(List[0]).MagicWord=TCorpus(Corpus[1]).MagicWord then
        For I:=0 to List.Count-1 do
          TCorpus(Corpus[I]).MagicWord:=-1;
    Result:=True;
  End;
  Procedure UpdateIO;
  Var I : integer;
  Begin
    For I:=0 to CountContact-1 do
      With Contact[I] do
        if MType=mtIn then
          Begin
            Side:=drLeft;
            MType:=mtOut;
           End
        else
          Begin
            Side:=drRight;
            MType:=mtIn;
          End;
  End;
  procedure aReadItems;
  var
    I : integer;
    P : TSchemeItem;
  begin
    fItems.FreeAll;
    for I:=0 to Stream.ReadInt-1 do
      begin
        P:=nil;
        case Stream.ReadByte of
          sitText : P:=TSchemeText.Create;
          else abort;
        end;
        P.ReadData(Stream);
        fItems.Add(P);
        if Stream.ReadLongint<>MagicSign then abort;
      end;
  end;
Var
  I,Pos : longint;
  V     : word;
  PI    : TProjectItem;
  p     : pointer;
  strs  : TStringList;
Begin
  Result:=False;
  GlobalV:=1;
  With Stream do
    Begin
      V:=ReadWord;
      {$IFDEF Student}
      if V>1000 then Dec(V,StudentConstDelta)
        else InvalidNumberVersion(6);
      {$ENDIF}
      if V>6 then InvalidNumberVersion(6);
      Inherited ReadData(Stream);
                Pos:=Position;
      Name      :=Project.GetPointName(FileName);
                SeekFromBegin(Pos);
                Read(State,SizeOf(State));
                Read(Time,SizeOf(TDateTime));
//      if V>1 then FStep:=ReadInt else Step:=18;
      if V>0 then TestFile:=ReadStr;
      if V>2 then
        begin
          {$IFDEF OldMDesktop}
          ModelingStateFile := ReadStr;
          {$ELSE}
{          ModelingStateFile := '';
          ReadStr;}
          if V>5 then ModelingStateFile := ReadStr
            else
          ModelingStateFile := PackStr(StrsToStr('Default=' + StrsToStr(ReadStr + #13'[WInter]'#13'WIDFile='+
            StrToHex(Project.ItemToString(ChangeFileExt(FileName, WIDExt))))));
          {$ENDIF}
        end;
      if ReadLongint<>MagicSign then Exit;
      AReadContacts(FContact);
      if ReadLongint<>MagicSign then Exit;
      AReadDevices(FCorpus);
      if ReadLongint<>MagicSign then Exit;
      Net.ReadData(Stream);
      if ReadLongint<>MagicSign then Exit;
      BReadData(FParam);
      if ReadLongint<>MagicSign then Exit;
      if V>3 then aReadItems;
      if V>1 then MagicWord:=ReadInt else MagicWord:=-1;
      MakeHubs;
    End;
  if GlobalV=0 then UpdateIO;
  if V>0 then
    Begin
      PI:=Project.GetItem(SetExt(FileName,PointExt));
      if Assigned(PI) then
      try
        if CountCorpus=PI.Count then
          For I:=0 to CountCorpus-1 do
            Corpus[I].Name:=PI.Connect[I].Name;
      finally
        PI.Free;
      End;
    End;
  ReadData:=True;
End;

Procedure TScheme.CheckMagic;
Var
  I : integer;
  C : TCorpus;
  CC : TIOContact;
Begin
  MagicWord:=Random(High(Integer));
  For I:=0 to CountCorpus-1 do
    Begin
      C:=Corpus[I];
      C.MagicWord:=Random(High(Integer));
      While GetCorpusByID(C.MagicWord)<>C do
        C.MagicWord:=Random(High(Integer));
      C.CheckMagic;
    End;
  For I:=0 to CountContact-1 do
    Begin
      CC:=Contact[I];
      CC.MagicWord:=Random(High(Integer));
      While GetContactByID(CC.MagicWord)<>CC do
        CC.MagicWord:=Random(High(Integer));
    End;
End;

Function    TScheme.WriteData(Stream : TNStream) : boolean;
  Procedure AWriteData(List : TNList);
  Var I : integer;
  Begin
    Stream.WriteInt(List.Count);
    For I:=0 to List.Count-1 do TBaseClass(List[I]).WriteData(Stream);
  End;
  Procedure AWriteDevices;
  Var I : integer;
  Begin
    Stream.WriteInt(CountCorpus);
    For I:=0 to CountCorpus-1 do
      With Corpus[I] do
        Begin
          Stream.WriteStr(Project.FileName);
          Stream.WriteStr(FileName);
          WriteData(Stream);
          NotSave:=False;
        End;
  End;
  Procedure BWriteData(List : TStringList);
  Var I : integer;
  Begin
    Stream.WriteInt(List.Count);
    For I:=0 to List.Count-1 do Stream.WriteStr(List[I]);
  End;
  Procedure aCheckMagic;
  Var
    I : integer;
    C : TCorpus;
    CC : TIOContact;
  Begin
    if MagicWord=-1 then MagicWord:=Random(High(Integer));
    For I:=0 to CountCorpus-1 do
      Begin
        C:=Corpus[I];
        if C.MagicWord=-1 then C.MagicWord:=Random(High(Integer));
        While GetCorpusByID(C.MagicWord)<>C do
          C.MagicWord:=Random(High(Integer));
      End;
    For I:=0 to CountContact-1 do
      Begin
        CC:=Contact[I];
        if CC.MagicWord=-1 then CC.MagicWord:=Random(High(Integer));
        While GetContactByID(CC.MagicWord)<>CC do
          CC.MagicWord:=Random(High(Integer));
      End;
  End;
  procedure aWriteItems;
  var I : integer;
  begin
    Stream.WriteInt(fItems.Count);
    for I:=0 to fItems.Count-1 do
      begin
        TSchemeItem(fItems.List[I]).WriteData(Stream);
        Stream.WriteLongint(MagicSign);
      end;
  end;
Begin
  aCheckMagic;
  With Stream do
    Begin
      {$IFNDEF Student}
      WriteWord   (6);
      {$ELSE}
      WriteWord   (6+StudentConstDelta);
      {$ENDIF}
      Inherited WriteData(Stream);
      Write(State,SizeOf(State));
      Time:=Now;
      Write(Time,SizeOf(TDateTime));
      WriteStr(TestFile);
      WriteStr(ModelingStateFile);
      
      WriteLongint(MagicSign);
      AWriteData(FContact);
      WriteLongint(MagicSign);
      AWriteDevices;
      WriteLongint(MagicSign);
      Net.WriteData(Stream);
      WriteLongint(MagicSign);
      BWriteData(FParam);
      WriteLongint(MagicSign);
      aWriteItems;
      WriteInt(MagicWord);
    End;
  WriteData:=True;
End;

Procedure TScheme.UpdateReference;
Var
  OO : TCorpus;
  I  : integer;
Begin
  if Not O.Reference and not Always then Exit;
  OO:=ProjectInspector.LoadCorpus(O.Project,O.FileName);
  if Not Assigned(OO) then Exit;
  I:=O.IndexOf;
  OO.CopyParameters(O);
  OO.ModelTypeInt:=O.ModelTypeInt;
  TScheme(O.Owner).FCorpus[I]:=OO;
  O.Free;
  TScheme(OO.Owner).MakeHubs;
  O:=OO;
End;

Function    TScheme.GetBounds : TRect;
Var
  I : integer;
  Procedure aGet(R : TRect);
  Begin
    Result.Right :=Max(Result.Right ,R.Right +Step);
    Result.Bottom:=Max(Result.Bottom,R.Bottom+Step);
  End;
Begin
  Result:=Rect(0,0,0,0);
  For I:=0 to CountContact-1 do aGet(Contact[I].DrawBounds);
  For I:=0 to CountCorpus-1 do aGet(Corpus[I].Bounds);
  aGet(TNet(Net).Bounds);
End;

Procedure   TScheme.Draw(Image : TImageWithScroll; Palette : TPalette);
  Procedure bDraw(List : TNList);
  Var I : integer;
  Begin
    For I:=0 to List.Count-1 do
      TCorpus(List.Items[I]).Update(Image,Palette);
  End;
  Procedure aDraw(List : TNList);
  Var I : integer;
  Begin
    For I:=0 to List.Count-1 do
      TBaseClass(List.Items[I]).Draw(Image,Palette);
  End;
Var
  S : string;
  I : integer;
Begin
  S:=Parameters[dpEvent];
  if S='' then S:='12345';
  FullDraw:=True;

  for I:=0 to fItems.Count-1 do
    TSchemeItem(FItems.List[I]).Draw(Image,Palette);

  Image.Canvas.Font.Name:=fnContactName;
  For I:=Length(S) downto 1 do
    Case S[I] of
      epDevice : if FullDraw then aDraw(FCorpus) else bDraw(FCorpus);
      epInOut  : aDraw(FContact);
      epLine   : Net.Draw(Image,Palette);
    End;
End;

Function  TScheme.CountContact : integer;
Begin
  Result:=FContact.Count;
End;

Function  TScheme.CountCorpus : integer;
Begin
  Result:=FCorpus.Count;
End;

Function    TScheme.FindItem(X,Y,Count : integer) : TBaseClass;
Var
  S : string;
  I : integer;

  Function AFind(List : TNList; Var P : TBaseClass) : boolean;
  Var
    I : integer;
  Begin
    AFind:=True;
    For I:=0 to List.Count-1 do
      Begin
        P:=TBaseClass(List[I]);
        if P.CursorIn(X,Y) then
          Begin
            if Count=0 then Exit;
            Dec(Count);
          End;
      End;
    AFind:=False;
  End;

Begin
  S:=Parameters[4];
  if S='' then S:='12345';
  For I:=1 to Length(S) do
    Case S[I] of
      epDevice : if AFind(FCorpus,Result) then Exit;
      epInOut  : if AFind(FContact,Result) then Exit
    End;
  Result:=nil;
End;

Procedure   TScheme.EnabledAll(F : boolean);
Var I : integer;
Begin
  For I:=0 to CountCorpus-1 do Corpus[I].Enabled:=F;
End;

Procedure   TScheme.CreatePicture(Layer : TLayer);
var
  I,J : integer;
  P  : TDrawPolyLine;
  N   : TNet;
  H   : THub;
  C   : TConnect;
Begin
  if FDraw=nil then
    begin
      FDraw:=TDrawScheme.Create(Layer,Self);
      Layer.SetGroup(FDraw);
      N:=Pointer(Net);
      N.EnabledAll;
      For I:=0 to N.Count-1 do
        begin
          H:=N.Hub[I];
          if Not H.Enabled then Continue;
          For J:=0 to H.Count-1 do
            begin
              C:=H.Connect[J];
              if Not C.Enabled then Continue;

              P:=TDrawPolyLine.Create(Layer,clBlack,False,C.LType+1);
              TDrawBase(FDraw).AddItem(P);
              P.AddPoint(-1,TDrawBase(FDraw).PosOldToNew(C.H1.Position));
              P.AddPoint(-1,TDrawBase(FDraw).PosOldToNew(C.H2.Position));
              P.FPoint.Name:=C.LName; P.LPoint.Name:=C.RName;
{              if Assigned(C.H1.Owner) then
                P.FPoint.Position:=TDrawCorpusContact(TContact(C.H1.Owner).ADraw).Hotdot;
              if Assigned(C.H2.Owner) then
                P.LPoint.Position:=TDrawCorpusContact(TContact(C.H2.Owner).ADraw).Hotdot;}
              P.FixedPosition;

              C.Enabled:=False;
            end;
          H.Enabled:=False;
        end;
    End;
  For I:=0 to FContact.Count-1 do
    TContact(FContact.List[I]).CreatePicture(Layer);
  For I:=0 to FCorpus.Count-1 do
    TCorpus(FCorpus.List[I]).CreatePicture(Layer);
End;

Function    TScheme.NewPin(R : TRect) : TContact;
begin
  Result:=TIOContact.CreateFirst(R,Self);
  try
    {$IFDEF NewEditor}
    UpdateContact(Result);
    {$ENDIF}
    FContact.Add(Result);
  except
    Result.Free; raise;
  end;
end;

Procedure   TScheme.AddContact(C : TContact);
begin
  FContact.Add(C);
  TIOContact(C).Scheme:=Self;
  C.MagicWord:=Random(High(Integer));
end;

Procedure   TScheme.DeleteContact(C : TContact);
begin
  FContact.DeleteItem(C);
end;

Function    TScheme.GetShortFileName : string;
Var I : integer;
Begin
  I:=Pos('.',FileName);
  if I<1 then Result:=FileName;
  Result:=Copy(FileName,1,I-1);
End;

Function    TScheme.SaveTo : boolean;

  Procedure aUnlink(PI : TProjectItem);
  Var
    I,J : integer;
    S1,S2 : string;
    F     : boolean;
  Begin
    For I:=0 to PI.Count-1 do
      Begin
        S1:=PI.Connect[I].FileName;
        F:=True;
        For J:=0 to CountCorpus-1 do
          Begin
            S2:=Corpus[J].FileName;
            if SetExt(S1,'')=SetExt(S2,'') then
              Begin F:=False; Break; End;
          End;
        if F then PI.Connect[I].Name:=#1;
      End;
    For I:=PI.Count-1 downto 0 do
      if PI.Connect[I].Name=#1 then
        PI.DeleteChildByName(S1,GetProject(PI.Connect[I].ProjectName));
    PI.Children.FreeAll;
  End;

  Procedure UpdateItems;
  Var
    PI,PI_ : TProjectItem;
    I      : integer;
    S      : string;
  Begin
    PI:=Project.GetItem(SetExt(FileName,PointExt));
    if Not Assigned(PI) then Exit; //raise EWriteError.Create(Project.FileName);
    try
      aUnlink(PI);
      For I:=0 to CountCorpus-1 do
        Begin
          S:=SetExt(Corpus[I].FileName,PointExt);
          if Not Corpus[I].Project.ExistData(S) then
            Begin
              PI_:=Corpus[I].Project.NewItem(
                Corpus[I].Name,S);
              PI_.Free;
            End;
          PI_:=Corpus[I].Project.GetItem(S);
//          if Not Assigned(PI_) then raise EWriteError.Create(Project.FileName);
          try
            if not PI.InsertChild(-1,Corpus[I].Name,PI_,Corpus[I]) then
              raise EWriteError.Create(Project.FileName);
          finally
            PI_.Free;
          End;
        End;
      PI.Save;
      ProjectInspector.RereadDevice(PI);
    finally
      PI.Free;
    End;
  End;

var I,N,J : integer;
Begin
  if Not Modified then
  Begin
        Result:=True;
        Exit;
  End;

   N:=Round((Zoom-1)/ZoomFactor);
   ReSizeToNormal;

  UpdateItems;
  if Project.PrepareForWrite(FileName) then
    begin
      if Not WriteData(Project.Stream) then
        raise EAccessDenied.Create(Project.FileName);
    end
  else
    raise Exception.CreateFmt(Ph(pherWriteFile),[Project.FileName]);
  Project.AfterWrite;

  For I:=0 to CountCorpus-1 do
    With Corpus[I] do
      if ModelTypeInt=dmScheme then
        begin
          Modified:=True;
          Save;
        end;
   ReSizeToN(N);
//  Project.Save;
  Modified:=False;
  Result:=True;
End;

Function    TScheme.GetCorpusByXY(X,Y : integer) : TCorpus;
Var
  I : integer;
Begin
  For I:=FCorpus.Count-1 downto 0 do
    Begin
      Result:=Corpus[I];
      if Result.CursorIn(X,Y) then Exit;
    End;
  Result:=nil;
End;

Function    TScheme.GetCorpusByXY2(X,Y : integer) : TCorpus;
Var
  I : integer;
  C : TContact;
Begin
  For I:=FCorpus.Count-1 downto 0 do
    Begin
      Result:=Corpus[I];
      if Result.CursorIn(X,Y) then Exit;
      C:=Result.FindContactAtPos(X,Y);
      if (Assigned(C)) then Exit;
    End;
  Result:=nil;
End;

Function    TScheme.GetIOContactByXY(X,Y : integer) : TIOContact;
  Function AFind(List : TNList) : TIOContact;
  Var I : integer;
  Begin
    For I:=0 to List.Count-1 do
      Begin
        Result:=TIOContact(List.Items[I]);
        if Result.CursorIn(X,Y) then Exit;
      End;
    Result:=nil;
  End;
Begin
  Result:=AFind(FContact);
End;

Procedure   TScheme.InsertIO(Index : integer; IO : TIOContact);
Begin
  FContact.Insert(Index,IO);
End;

Procedure   TScheme.DeleteIO(Index : integer);
Begin
  FContact.AtFree(Index);
End;

Procedure   TScheme.InsertCorpus(Index : integer; C : TCorpus);
Begin
  FCorpus.Insert(Index,C);
  C.Owner:=Self;
End;

Procedure   TScheme.DeleteCorpus(Index : integer);
Begin
  FCorpus.AtFree(Index);
End;

Function  TScheme.GetProjectName : string;
Begin
  Result:=Project.FileName;
End;

Function  TScheme.GetParam(Index : integer) : string;
Begin
  if ValidIndexStringList(Index,FParam) then Result:=FParam.Strings[Index]
    else Result:='';
  if Result='' then
    Case Index of
      dpEvent : Result:='12345';
    End;
End;

Procedure TScheme.SetParam(Index : integer; S : string);
Begin
  While FParam.Count<Index do FParam.Add('');
  FParam.Insert(Index,S);
End;

Function  TScheme.GetCorpus_(Index : integer) : TCorpus;
Begin
  if (Index<0) or (Index>=FCorpus.Count) then Result:=nil
    else Result:=TCorpus(FCorpus.List[Index]);
End;

Procedure TScheme.SetCorpus_(Index : integer; D : TCorpus);
Begin
  D.Owner:=Self;
  if Index<FCorpus.Count then
    Begin
      Corpus[Index].Free;
      FCorpus[Index]:=D;
    End
  else FCorpus.Add(D);
End;

Function  TScheme.GetCountContact : integer;
Begin
  GetCountContact:=FContact.Count;
End;

Function  TScheme.GetContact_(Index : integer) : TIOContact;
Begin
  if ValidIndexList(Index,FContact) then
    Result:=FContact.List[Index] else Result:=nil;
End;

Procedure TScheme.SetContact_(Index : integer; P : TIOContact);
Begin
  if (Index>=0) and (Index<FContact.Count) then
    Begin
      TContact(FContact.List[Index]).Free;
      if Assigned(P) then
        FContact[Index]:=P
      else
        FContact.Delete(Index);
    End
  else
    if Assigned(P) then FContact.Add(P);
End;

Function    TScheme.CountDeviceByName(AFileName : string) : integer;
Var I : integer;
Begin
  Result:=0;
  For I:=0 to CountCorpus-1 do
    if StrIComp(PChar(Corpus[I].FileName),PChar(AFileName))=0 then Inc(Result);
End;

Procedure   TScheme.Delete(D : TCorpus);
Begin
  FCorpus.FreeItem(D);
End;

Procedure   TScheme.AddCorpusTo(X,Y : integer; C : TCorpus; aClear : boolean);
Var I,N,Step2 : integer;
   Scale : Double;
Begin
  if DeleteExt(C.FileName)=DeleteExt(FileName) then Exit;
  C.Move(X,Y);
  C.Net:=TNet(Net);
  C.Owner:=Self;
  C.Color:=dcNormal;
  if aClear then
    For I:=0 to C.CountContact-1 do C.Contact[I].BusName:='';
  Corpus[CountCorpus]:=C;
End;

Procedure   TScheme.ChangeName(RC : RChangeName);
Var
  I : integer;
  C : TCorpus;
Begin
  For I:=0 to CountCorpus-1 do
    Begin
      C:=Corpus[I];
      if (C.Project=RC.Project) and (C.FileName=RC.FileName) then
        C.Name:=RC.NewName;
    End;
End;

Procedure   TScheme.SetModelingConnect;
{$IFNDEF NoAndrew}
Var
  I,J  : integer;
{$ENDIF}
Begin
  {$IFNDEF NoAndrew}
  For I:=0 to CountCorpus-1 do
    For J:=0 to Corpus[I].CountContact-1 do
      With Corpus[I].Contact[J] do
        try
          TNet(Net).SetSource(Corpus[I].Contact[J],
            Dimension,THub(Hub),(MType<>mtOut),PreModelingInfo,'',0);
        except
          on E : ECompileError do
            Begin
              if Not NeedShowException then raise;
              E.Name:=Self.Name; E.ProjectName:=ProjectName;
              E.FileName:=FileName;
              MessageWindow.AddExceptionMessage(E);
            End;
        End;
  For I:=0 to CountContact-1 do
    With Contact[I] do
      try
        TNet(Net).SetSource(Contact[I],Dimension,THub(Hub),True,
          PreModelingInfo,'',0);
      except
        on E : ECompileError do
          Begin
            if Not NeedShowException then raise;
            E.ProjectName:=ProjectName; E.FileName:=FileName;
            E.Name:=Self.Name;
            MessageWindow.AddExceptionMessage(E);
          End;
      End;
  try
    TNet(Net).PostPrepareModeling;
  except
    on E : ECompileError do
      Begin
        if Not NeedShowException then raise;
        E.Name:=Self.Name; E.ProjectName:=ProjectName;
        E.FileName:=FileName;
        MessageWindow.AddExceptionMessage(E);
      End;
  End;
  {$ENDIF}
End;

Procedure   TScheme.PrepareModeling;
Var
  I : integer;
  BusItem : TBusItem;
  S       : string;
  P       : TContact;
Begin
  // Check test file
  if isAbsolutePath(TestFile) then
    MessageWindow.AddEditorMessage(erWarning,Ph(pherAbsolutePath),
      Self.ProjectName,Self.FileName,Self.Name,Bounds.TopLeft,0);

  TNet(Net).PrepareModeling;
  For I:=0 to CountCorpus-1 do
    With Corpus[I] do
      Begin
        PrepareModeling;
        MakeHubs(Net);
        P:=nil;
        if Self.GetContactByName(Name,P) then
          Begin
            MessageWindow.AddEditorMessage(erWarning,Ph(pherPinAndCorpusNameEqual),
              Self.ProjectName,Self.FileName,Self.Name,Bounds.TopLeft,0);
          End;
      End;
  // Check to invisible bus
  For I:=0 to CountContact-1 do
    With Contact[I] do
      Begin
        PrepareModeling;
        MakeHub(TNet(Net));
        if Not Assigned(Hub) then //and (Length(BusName)>0) then
          Begin
            S:=BusName;
            if Length(S)=0 then
              if Options.PinNameAsBusName then S:=Name
                else Continue;

            BusItem:=TNet(Net).InvBus.ExistItem(S);
            if Not Assigned(BusItem) then
              TNet(Net).InvBus.AddItem(S,-1,TBusSource.Create(Contact[I],nil))
            else
              BusItem.AddSource(TBusSource.Create(Contact[I],nil));
          End;
      End;
  SetModelingConnect;
End;

Procedure   TScheme.ShowHelp;
var
  F : boolean;
  S : string;
begin
  S:=Project.FullHelpFileName(Parameters[dpHelpFile],F);
  if not F then
    begin
      S:=Project.FullHelpFileName(Project.HelpFile,F);
      if not F then Exit;
      S:=S+'#'+Name;
    end;
  StartHelp(S);
end;

Function   TScheme.GetCorpusByID(ID : TID) : TCorpus;
Var I : integer;
Begin
  if CountCorpus>0 then
    Begin
      I:=Corpus[0].MagicWord;
      if I=-1 then Begin Result:=FCorpus[ID]; Exit; End;
      For I:=0 to CountCorpus-1 do
        Begin
          Result:=Corpus[I];
          if Result.MagicWord=ID then Exit;
        End;
    End;
  Result:=nil;
End;

Function   TScheme.GetIDByCorpus(Corpus : TCorpus) : TID;
Begin
  Result:=Corpus.MagicWord;
  if Result=-1 then Result:=FCorpus.IndexOf(Corpus);
End;

Function   TScheme.GetContactByID(ID : TID) : TContact;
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

Function   TScheme.GetIDByContact(Contact : TContact) : TID;
Begin
  Result:=Contact.MagicWord;
  if Result=-1 then Result:=FContact.IndexOf(Contact);
End;

Function  TScheme.PlacementInScheme(ContactName : string; Var Count : longint) : TIOContact;
Var
  I : integer;
  C : TIOContact;
Begin
  Result:=nil;
  Count:=0;
  For I:=0 to CountContact-1 do
    Begin
      C:=Contact[I];
      if C.Name=ContactName then
        Begin
          Result:=C; Inc(Count);
        End;
    End;
End;

Procedure   TScheme.MakeHubs;
Var I : integer;
Begin
  With TNet(Net) do
    For I:=0 to Count-1 do
      With Hub[I] do
        if Assigned(Contact) then
          Contact:=nil;
  For I:=0 to CountCorpus-1 do
    Begin
      Corpus[I].Net:=TNet(Net);
      Corpus[I].MakeHubs(Net);
    End;
  For I:=0 to CountContact-1 do
    Contact[I].MakeHub(Net);
End;

Function    TScheme.FindContactByName(aName : string) : TContact;
begin
  GetContactByName(aName,Result);
end;

Function    TScheme.GetContactByName(aName : string; Var aContact : TContact) : boolean;
Var I,J : integer;
Begin
  J:=FContact.IndexOf(aContact); aContact:=nil;
  For I:=J+1 to CountContact-1 do
    Begin
      aContact:=Contact[I];
      if CompareText(aContact.Name,aName)=0 then Break;
      aContact:=nil;
    End;
  Result:=Assigned(aContact);
End;

Function    TScheme.GetCorpusByName(aName : string) : TCorpus;
Var I : integer;
Begin
  For I:=0 to CountCorpus-1 do
    Begin
      Result:=Corpus[I];
      if StrIComp(PChar(Result.Name),PChar(aName))=0 then Exit;
    End;
  Result:=nil;
End;

Function  OpenSchemeEditor(ProjectName,FileName : string) : Pointer;
Begin
  Result:=nil;
End;

Function    TScheme.FullName(FileName : string) : string;
Begin
  Result:=SetRelativePath(ExtractFilePath(Project.FileName),FileName);
End;

Procedure   TScheme.DrawValue;
Var I,J : integer;
Begin
  With Image.Canvas.Font do
    Begin
      //Name :=Palette[clIOValue].FontName;
      Size :=Round(Palette[clIOValue].Size*Zoom);
      Style:=Palette[clIOValue].FontStyles;
    End;
  For I:=0 to CountContact-1 do
    Contact[I].DrawValue(Image,Palette);
  With Image.Canvas.Font do
    Begin
      //Name :=Palette[clContactValue].FontName;
      Size :=Round(Palette[clContactValue].Size*Zoom);
      Style:=Palette[clContactValue].FontStyles;
    End;
  For I:=0 to CountCorpus-1 do
    With Corpus[I] do
      For J:=0 to CountContact-1 do
        Contact[J].DrawValue(Image,Palette);
End;

Procedure   TScheme.CopyToString(S : TINIStrings);
Var I : integer;
Begin
  S.Add(ClipName);
  S.InitWriteSections;
  Inherited CopyToString(S);
  S.Values['Name'    ]:=             Name          ;
  S.Values['FileName']:=             FileName      ;
  S.Values['FileName']:=             ProjectName   ;
  S.Values['TestFile']:=             TestFile      ;
  S.Values['State'   ]:=IntToStr     (State       );
  S.Values['Time'    ]:=DateTimeToStr(Time        );
  S.Values['CContact']:=IntToStr     (CountContact);
  S.Values['CCorpus' ]:=IntToStr     (CountCorpus );
  S.WriteSection(cbScheme);

  For I:=0 to FParam.Count-1 do S.Add(FParam.Strings[I]);
  S.WriteSection(cbSchemeParameters);

  For I:=0 to CountContact-1 do
    Begin
      Contact[I].CopyToString(S);
      S.WriteSection(cbSchemeParameters);
    End;

  For I:=0 to CountCorpus-1 do
    Begin
      Corpus[I].CopyToString(S);
      S.WriteSection(cbSchemeParameters);
    End;

  Net.CopyToString(S);
  S.WriteSection(cbSchemeParameters);
  S.DoneWriteSections;
End;

Procedure   TScheme.CopyFromString(S : TINIStrings);
Var
  I,CI,CC : integer;
  TI      : TIOContact;
  TC      : TCorpus;
Begin
  if S[0]<>ClipName then Abort;
  S.Delete(0);
  S.InitReadSections;
  S.ReadSection(cbScheme);
  Inherited CopyFromString(S);
  Project :=GetProject   (S.Values['FileName']);
  if Not Assigned(Project) then Abort;
  Name    :=              S.Values['Name'    ] ;
  FileName:=              S.Values['FileName'] ;
  TestFile:=              S.Values['TestFile'] ;
  State   :=StrToInt     (S.Values['State'   ]);
  Time    :=StrToDateTime(S.Values['Time'    ]);
  CI      :=StrToInt     (S.Values['CContact']);
  CC      :=StrToInt     (S.Values['CCorpus' ]);

  S.ReadSection(cbCorpusParameters);
  FParam.Clear;
  For I:=1 to S.Count-1 do FParam.Add(S.Strings[I]);

  For I:=0 to CI-1 do
    Begin
      S.ReadSection(cbSchemeParameters);
      TI:=TIOContact.CreateFirst(Rect(0,0,0,0),Self);
      try
        TI.CopyFromString(S);
        FContact.Add(TI);
      except
        TI.Free; raise;
      End;
    End;
  For I:=0 to CC-1 do
    Begin
      S.ReadSection(cbSchemeParameters);
      TC:=TCorpus.CreateFirst('','',Self);
      try
        TC.CopyFromString(S);
        FCorpus.Add(TC);
      except
        TC.Free; raise;
      End;
    End;
  S.ReadSection(cbSchemeParameters);
  Net.CopyFromString(S);
  S.DoneReadSections;
End;

Function  CheckSchemeOnExistence(ProjectName,FileName : string) : boolean;
Var Project : TProject;
Begin
  Result:=False;
  if (ProjectName='') or (FileName='') then Exit;
  Project:=GetProject(ProjectName);
  if Not Assigned(Project) then
    raise Exception.CreateFMT(Ph(phmfProjectNotInclude),[ExtractFileName(ProjectName)]);
  Result:=Project.ExistData(SetExt(FileName,SchemeExt));
End;

function TScheme.GetSelfCorpus(var Corpus: ICorpus): HResult;
begin
  Corpus:=TCorpus(Owner);
  if Corpus=nil then Result:=s_False else Result:=s_Ok;
end;

{ TSchemeText }

function TSchemeText.CheckCursorType(var P: TPoint): TCursor;
var
  PP : TPoint;
begin
  PP := P;
  Result := inherited CheckCursorType(P);
  if not Transparent then exit;
  case Result of
    crSizeBottomRight,crNone : exit;
    crSizeAll : begin P := PP; Result := crNone; exit; end;
  end;
  Dec(PP.X,Bounds.Left);
  Dec(PP.Y,Bounds.Top);
  P := PP;
  Result:=crSizeAll;
end;

procedure TSchemeText.CopyFromString(S: TINIStrings);
begin
  inherited;
  Bounds:=StrToRect(S.Values['Bounds']);
  Text:=StrToText(S.Values['Text']);
  Color:=StrToIntDef(S.Values['Color'],Color);
  BkColor:=StrToIntDef(S.Values['BkColor'],BkColor);
  TextAttr:=StrToIntDef(S.Values['TextAttr'],TextAttr);
  Size:=StrToIntDef(S.Values['Size'],Size);
  Style:=StrToFontStyle(S.Values['Style']);
end;

function TSchemeText.CopyTo: TSchemeItem;
begin
  Result:=TSchemeText.Create;
  with TSchemeText(Result) do
    begin
      Bounds:=Self.Bounds;
      AutoSize:=Self.AutoSize;
      Text:=Self.Text;
      Color:=Self.Color;
      BkColor:=Self.BkColor;
      TextAttr:=Self.TextAttr;
      Style:=Self.Style;
      Size:=Self.Size;
    end;
end;

procedure TSchemeText.CopyToString(S: TINIStrings);
begin
  inherited;
  S.Values['Bounds']:=RectToStr(Bounds);
  S.Values['Text']:=TextToStr(Text);
  S.Values['Color']:=IntToStr(Color);
  S.Values['BkColor']:=IntToStr(BkColor);
  S.Values['TextAttr']:=IntToStr(TextAttr);
  S.Values['Size']:=IntToStr(Size);
  S.Values['Style']:=FontStyleToStr(Style);
end;

constructor TSchemeText.Create;
begin
  inherited;
  Zoom:=1;
  Text:='Text';
  ClipName:=cbSchemeText;
  Color:=clBlack;
  BkColor:=clWhite;
  Size:=CharSize;
  TextAttr:=DT_EXPANDTABS or DT_LEFT or DT_NOPREFIX;
  Bounds:=Rect(10,10,100,100);
end;

destructor TSchemeText.Destroy;
begin
  inherited;
end;



procedure TSchemeText.ReSize(FZoomScale,OldFZoomScale : double);
var
 R : TRect;
begin
 Zoom:=FZoomScale;
 R := Bounds;
 R.Left:=Round(R.Left/OldFZoomScale*FZoomScale);
 R.Right:=Round(R.Right/OldFZoomScale*FZoomScale);
 R.Top:=Round(R.Top/OldFZoomScale*FZoomScale);
 R.Bottom:=Round(R.Bottom/OldFZoomScale*FZoomScale);
 Bounds:=R;
end;

procedure TSchemeText.Draw(Image: TImageWithScroll; Palette: TPalette);
var
  R : TRect;
begin
  R:=Image.DrawBounds;
  if not IntersectBounds(R,Bounds) then exit;

  R:=NormalRect(Bounds);
  OffsetRect(R,-Image.Delta.X,-Image.Delta.Y);

  Image.Canvas.Pen.Color:=Color;
  Image.Canvas.Brush.Color:=BkColor;
  Image.Canvas.Font.Color:=Color;
  Image.Canvas.Font.Size:=Round(Zoom*Size);
  Image.Canvas.Font.Style:=Style;
  if Transparent then
    begin
      Image.Canvas.Brush.Color:=Color;
      Image.Canvas.FrameRect(R);
      SetBkMode(Image.Canvas.Handle,Windows.TRANSPARENT);
    end
  else
    Image.Canvas.Rectangle(R);

  InflateRect(R,-2,-2);
  DrawText(Image.Canvas.Handle,PChar(Text),Length(Text),R,TextAttr);
end;

function TSchemeText.Edit: boolean;
begin
  try
    TFormEditText.Create_(Self).Release;
    Result:=True;
  except
    Result:=False;
  end;
end;

function TSchemeText.ReadData(Stream: TNStream): boolean;
var
  V : integer;
begin
  V := Stream.ReadByte;
  if V > 1 then InvalidNumberVersion(1);
  inherited ReadData(Stream);

  Text:=Stream.ReadString;
  Color:=Stream.ReadInt;
  BkColor:=Stream.ReadInt;
  TextAttr:=Stream.ReadInt;
  Size:=Stream.ReadInt;
  Stream.Read(Style,SizeOF(Style));
  if V > 0 then Transparent := Stream.ReadBoolean;

  Result:=True;
end;

function TSchemeText.WriteData(Stream: TNStream): boolean;
begin
  Stream.WriteByte(sitText);
  Stream.WriteByte(1);
  inherited WriteData(Stream);
  Stream.WriteString(Text);
  Stream.WriteInt(Color);
  Stream.WriteInt(BkColor);
  Stream.WriteInt(TextAttr);
  Stream.WriteInt(Size);
  Stream.Write(Style,SizeOf(Style));
  Stream.WriteBoolean(Transparent);

  Result:=True;
end;

{ TSchemeItem }

function TSchemeItem.CheckCursorType(var P: TPoint): TCursor;
const
  HotWidth = 4;
begin
  Result:=crNone;
  if not PtInRect(Bounds,P) then exit;
  if not AutoSize then
    begin
      if P.Y<Bounds.Top+HotWidth then
        begin
          if P.X<Bounds.Left+HotWidth then begin Dec(P.X,Bounds.Left); Dec(P.Y,Bounds.Top); Result:=crSizeTopLeft; end
            else
          if P.X>Bounds.Right-HotWidth then begin Dec(P.X,Bounds.Right); Dec(P.Y,Bounds.Top); Result:=crSizeTopRight; end
            else begin Dec(P.Y,Bounds.Top); Result:=crSizeTop; end
        end else
      if P.Y>Bounds.Bottom-HotWidth then
        begin
          if P.X<Bounds.Left+HotWidth then begin Dec(P.X,Bounds.Left); Dec(P.Y,Bounds.Bottom); Result:=crSizeBottomLeft; end
            else
          if P.X>Bounds.Right-HotWidth then begin Dec(P.X,Bounds.Right); Dec(P.Y,Bounds.Bottom); Result:=crSizeBottomRight; end
            else begin Dec(P.Y,Bounds.Bottom); Result:=crSizeBottom; end;
        end else
      if P.X<Bounds.Left+HotWidth then begin Dec(P.X,Bounds.Left); Result:=crSizeLeft; end
        else
      if P.X>Bounds.Right-HotWidth then begin Dec(P.X,Bounds.Right); Result:=crSizeRight; end
        else
      begin Dec(P.X,Bounds.Left); Dec(P.Y,Bounds.Top); Result:=crSizeAll; end;
    end
  else
    begin Dec(P.X,Bounds.Left); Dec(P.Y,Bounds.Top); Result:=crSizeAll; end;
end;

function TSchemeItem.CopyTo: TSchemeItem;
begin
  Abort;
  Result:=nil;
end;

function TSchemeItem.Edit: boolean;
begin
  Result:=False;
end;

function TSchemeItem.Move(P, Delta: TPoint; Cursor: TCursor): boolean;
begin
  Result:=True;
  case Cursor of
    crMove,crSizeAll : OffsetRect(fBounds,P.X-Delta.X-Bounds.Left,P.Y-Delta.Y-Bounds.Top);
    else
      begin
        case Cursor of
          crSizeTop,crSizeTopLeft,crSizeTopRight : fBounds.Top:=Min(fBounds.Bottom-Step,P.Y-Delta.Y);
          crSizeBottom,crSizeBottomLeft,crSizeBottomRight : fBounds.Bottom:=Max(fBounds.Top+Step,P.Y-Delta.Y);
        end;
        case Cursor of
          crSizeLeft,crSizeTopLeft,crSizeBottomLeft : fBounds.Left:=Min(fBounds.Right-Step,P.X-Delta.X);
          crSizeRight,crSizeTopRight,crSizeBottomRight : fBounds.Right:=Max(fBounds.Left+Step,P.X-Delta.X);
        end;
      end;
  end;
end;

function TSchemeItem.ReadData(Stream: TNStream): boolean;
begin
  Bounds:=Stream.ReadRect;
  Result:=True;
end;

procedure TSchemeItem.SetBounds(const Value: TRect);
begin
  fBounds := NormalRect(Value);
  if Abs(fBounds.Right-fBounds.Left)<Step then fBounds.Right:=fBounds.Left+Step;
  if Abs(fBounds.Bottom-fBounds.Top)<Step then fBounds.Bottom:=fBounds.Top+Step;
end;

function TSchemeItem.WriteData(Stream: TNStream): boolean;
begin
  Stream.WriteRect(fBounds);
  Result:=True;
end;

end.
