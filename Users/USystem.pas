unit USystem;

interface

Uses
  SysUtils, Classes, Controls, Windows, Forms,
  SystemPlus,
  {$IFDEF HLCCAD}
  {$IFDEF MemHeap} MemHeap, {$ENDIF}
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  UConsts,
  {$ENDIF}
  Dialogs, Graphics;

Const
  NilRect : TRect = (Left:0;Top:0;Right:0;Bottom:0);
var
  NullString : string;

Type
  EAccessDenied = class(Exception)
    Constructor Create(FileName : string);
  End;
  EWriteError   = class(Exception)
    Constructor Create(FileName : string);
  End;
  EReadError    = class(Exception)
    Constructor Create(FileName : string);
  End;
  EReadOnly     = class(Exception)
    Constructor Create(FileName : string);
  End;
  EDataFormatError = class(Exception)
    Constructor Create(FileName : string);
  End;
  ETextException = class(Exception)
    Pos : TPoint;
    FileName : string;
    constructor Create (const FileName : string; Pos : TPoint; const Msg: string);
    constructor CreateFmt(const FileName : string; Pos : TPoint; const Msg: string; const Args: array of const);
  end;

Type
  PComp = ^Comp;

  PArrayOfByte = ^TArrayOfByte;
  TArrayOfByte = array[0..1024000] of byte;

  PArrayOfPoint = ^TArrayOfPoint;
  TArrayOfPoint = array[0..1024000] of TPoint;

  PArrayOfPointers = ^TArrayOfPointers;
  TArrayOfPointers = array[0..1024000] of Pointer;

  PPointers = ^TPointerArray;
  TPointerArray = array[0..1024000] of pointer;

  PPtrItem = ^TPtrItem;
  TPtrItem = record
    Ptr  : longint;
    Next : PPtrItem;
  End;

  TPointers = class
  private
    First : PPtrItem;
    Function    GetPtr(Index : integer) : longint;
    Procedure   SetPtr(Index : integer; Data : longint);
    Function    GetCount : integer;
  public
    property Item[Index : integer] : longint read GetPtr write SetPtr;
    property Count : integer read GetCount;
    Constructor Create(Data : PPtrItem);
    Destructor  Destroy; Override;
  End;

  TStoreProc  = procedure (S : TStream; Item : pointer) of Object;
  TCreateProc = function (S : TStream):pointer of object;

  TJudge = function(Item : pointer):boolean of object;
  TAction = procedure(Item : pointer) of object;

  TNList = class(TList)
    procedure   DeleteIfTrue(AJudge : TJudge);
    procedure   ForAll(AAction : TAction);
    function    FirstThat(AJudge : TJudge):integer;
    function    LastThat(AJudge : TJudge):integer;
    procedure   ActionIfTrue(AJudge : TJudge; AAction : TAction);
    function    FirstPtrThat(AJudge : TJudge):pointer;
    function    LastPtrThat(AJudge : TJudge):pointer;

    Function    CutItem(Index : integer) : Pointer;
    Function    CutLastItem : Pointer;
    Procedure   FreeItem(Item : TObject);
    Procedure   DeleteItem(Item : TObject);
    Procedure   AtFree(Index : longint);  Virtual;
    Procedure   FreeAll;
    Destructor  Destroy; Override;
    procedure   Store(S : TStream; Storer : TStoreProc);
    constructor Load(S : TStream; Creator : TCreateProc);

    Constructor Create;
  End;

  TINIStrings = class(TStringList)
  private
    FNew : TStrings;
    FPos : integer;
  public
    Tag  : integer;
    SectionName : string;
    FSections : boolean;
    Constructor Create;
    Destructor  Destroy; Override;
    Procedure InitReadSections;
    Procedure ReadSection(aName : string);
    Procedure DoneReadSections;
    Procedure InitWriteSections;
    Procedure WriteSection(aName : string);
    Procedure DoneWriteSections;
  End;

  TBufferRecordList = class
  private
    FList     : PPointerList;
    FCount    : Integer;
    FCapacity : Integer;
    FRecSize  : integer;
    FBufSize  : integer;
    FBufCount : integer;
  protected
    function  Get(Index: Integer): Pointer;
    procedure Grow; virtual;
    procedure SetCapacity(NewCapacity: Integer);
    Function  GetCount : integer;
  public
    property RecSize : integer read FRecSize write FRecSize; {!!!}

    Constructor Create(aRecSize,aBufSize : integer);
    destructor  Destroy; override;
    Procedure   Load(S : TNStream);
    Procedure   Save(S : TNStream);
    function    Add(Item: Pointer): Integer;
    function    NewItem: Pointer;
    procedure   Clear;
    class procedure Error(const Msg: string; Data: Integer); virtual;

    property Capacity: Integer read FCapacity write SetCapacity;
    property Count: Integer read GetCount;
    property Items[Index: Integer]: Pointer read Get; default;
    property List: PPointerList read FList;
  End;

  TCompList = class
  private
    FList : TBufferRecordList;
    Function GetComps(Index : integer) : comp;
    Function GetCount : integer;
  public
    property Comps[Index : integer] : comp read GetComps;
    property Count : integer read GetCount;

    Constructor Create;
    Destructor  Destroy; Override;

    Procedure   Load(S : TNStream);
    Procedure   Save(S : TNStream);

    Procedure   Add(C : comp);
    Procedure   Clear;
    Function    Find(C : comp) : integer;
    Function    Next(C : comp) : comp;
  End;

Function  CopyString(const S : string; P1,P2 : integer) : string;
Procedure InvalidNumberVersion(I : integer);
Function  CStrToStr(S : string) : string;

Function  EqualFileName(F1,F2 : string) : boolean;
Function  GetFreeFileName(Ext : string) : string;
Function  ExistFile(const FileName : string) : boolean;
Function  FindFile(const Mask,Dir : string) : string;
Procedure StrOnlyToStream(Stream : TStream; S : string);
Procedure EraseFile(FileName : string);
Function  CopyFile(const FileName, DestName: TFileName) : boolean;
Function  CopyStreamToFile(Var Source : TNStream; Const SourceName,DestName : string) : boolean;
Function  RenameFile(const SourceName,DestName : string) : boolean;
Function  CreateFile(const FileName : string) : boolean;
Function  DeleteExt(FileName : string) : string;
Function  SetExt(const FileName,Ext : string) : string;
Function  GetExt(const FileName : string) : string;
Function  SetFilePath(FileName,Path : string) : string;
{$IFDEF HLCCAD}
Function  MakeDirs(FullPath : string) : boolean;
{$ENDIF}

Procedure AssignRect(Var R : TRect; X1,Y1,X2,Y2 : longint);
Procedure MoveRectTo(Var R : TRect; X,Y : longint);
Function  EqualRect(const R1,R2 : TRect) : boolean;
Procedure GrowRect(Var R : TRect; X,Y : integer); overload;
Procedure GrowRect(Var R : TRect; X : integer); overload;
Procedure MoveRect(Var R : TRect; DX,DY : integer);
Function  IntersectBounds(R1,R2 : TRect) : boolean;
Function  PointInRect(P : TPoint; R : TRect) : boolean;
Function  LineInRect(P1,P2 : TPoint; R : TRect) : boolean;

Function  MovePoint(P : TPoint; dx,dy : integer) : TPoint;
Function  PointToGrid(R : TPoint; Grid : integer) : TPoint;

Procedure SwapInt(Var A,B : longint);
Procedure SwapPtr(Var A,B : Pointer);
Procedure SwapObj(Var A,B);
Procedure SwapStr(Var A,B : string);
Function  SetLenStr(S : string; Len : integer; First : boolean) : string;
Function  SetMaxLenStr(S : string; Len : integer; First : boolean) : string;
Function  ValidIndexList(Index : longint; List : TList) : boolean;
Function  ValidIndexStringList(Index : longint; List : TStringList) : boolean;

Procedure LoadCursor(Index : longint; FileName : string);
Procedure ErrorBox(Message : string; HelpCtx : longint);

Function IndexToColor(Index : integer) : TColor;
Function ColorToIndex(Index : TColor) : integer;

Function SetRelativePath(PathName,FileName : string) : string;
Function GetWindowsDir : string;

Function  PtrToHex(Ptr : pointer; Size : integer) : string;
Procedure HexToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
Function  PtrToStr(Ptr : pointer; Size : integer) : string;
Procedure StrToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
Function  StrsToStr(Strs : TStrings) : string;
Function  StrToStrs(S : string) : string;
Function  PasStrToStr(const S : string) : string;
{ For TPointers}
Function NewPtrItem(Ptr : longint; Next : PPtrItem) : PPtrItem;
{---------------}
Function BooleanToStr(F : boolean) : string;
Function StrToBoolean(S : string) : boolean;
Function FontStyleToStr(S : TFontStyles) : string;
Function StrToFontStyle(S : string) : TFontStyles;
Function RectToStr(R : TRect) : string;
Function StrToRect(S : string) : TRect;
Function PointToStr(P : TPoint) : string;
Function StrToPoint(S : string) : TPoint;
Function WindowStateToStr(State : TWindowState) : string;
Function StrToWindowState(S : string) : TWindowState;
Function SetBinStrLength(S : string; Len : integer) : string;
Procedure EraseSpaceAround(var S : string);

Function  GetCountSymbolsBySet(const S : string; CS : TCharSet) : integer;


Procedure PutToClip(S : string);
Function  GetFromClip : string;
Function  GetNameFromClip : string;
Function  GetListFromClip : TStringList;

Function  IntToInt(IH,IL : integer) : integer;
Function  IntH(I : integer) : integer;
Function  IntL(I : integer) : integer;
Function  HexLength(I : integer) : integer;

Function  GetTempDir : string;
Procedure SetControlEnabled(C : TWinControl; Enabled : boolean);
Function  MyUpperCase(S : string) : string;
Function  MyLowerCase(S : string) : string;

Function  FileToStr(FileName : string; OnlyFirst : boolean) : string;

Procedure SetMask(Var Data : integer; Mask : integer; SR : boolean);
Function  URLToFile(Var S : string) : string;

Procedure _PutInfo(const S : string);
Procedure _AddInfo(const S : string);

function DirExists(Name: string): Boolean;
function NormalDir(const DirName: string): string;
function RemoveBackSlash(const DirName: string): string;
function GetItemHeight(Font: TFont): Integer;

implementation

Uses
  {$IFDEF HLCCAD}
  ULanguage, Phrase, //FileUtil,
  {$ENDIF}
  UMath, Clipbrd;

////////////////////// ETextException ////////////////////
constructor ETextException.Create (const FileName : string; Pos : TPoint; const Msg: string);
begin
  Inherited Create(Msg);
  Self.Pos:=Pos;
  Self.FileName:=FileName;
end;

constructor ETextException.CreateFmt (const FileName : string; Pos : TPoint; const Msg: string; const Args: array of const);
begin
  Inherited CreateFmt(Msg,Args);
  Self.Pos:=Pos;
  Self.FileName:=FileName;
end;

function GetItemHeight(Font: TFont): Integer;
var
  DC: HDC;
  SaveFont: HFont;
  Metrics: TTextMetric;
begin
  DC := GetDC(0);
  try
    SaveFont := SelectObject(DC, Font.Handle);
    GetTextMetrics(DC, Metrics);
    SelectObject(DC, SaveFont);
  finally
    ReleaseDC(0, DC);
  end;
  Result := Metrics.tmHeight + 1;
end;

function RemoveBackSlash(const DirName: string): string;
begin
  Result := DirName;
  if (Length(Result) > 1) and
    (Result[Length(Result)] = '\') then
  begin
    if not ((Length(Result) = 3) and (UpCase(Result[1]) in ['A'..'Z']) and
      (Result[2] = ':')) then
      Delete(Result, Length(Result), 1);
  end;
end;

function DirExists(Name: string): Boolean;
var
  Code: Integer;
begin
  Code := GetFileAttributes(PChar(Name));
  Result := (Code <> -1) and (FILE_ATTRIBUTE_DIRECTORY and Code <> 0);
end;

Function URLToFile(Var S : string) : string;
var I : integer;
begin
  if Copy(S,1,8)='file:///' then Delete(S,1,8);
  Result:=S;
  For I:=Length(S) downto 1 do
    begin
      if S[I] in ['\','.'] then Break;
      if S[I]='#' then
        begin
          Result:=Copy(S,1,I-1);
          S:=Copy(S,I,Length(S));
          Exit;
        end;
    end;
  S:='';
end;

{$IFDEF HLCCAD}
Constructor EAccessDenied.Create(FileName : string);
Begin
  Inherited CreateFMT(Ph(pherAccessDenied),[FileName]);
End;
Constructor EWriteError.Create(FileName : string);
Begin
  Inherited CreateFMT(Ph(pherWriteFile),[FileName]);
End;
Constructor EReadError.Create(FileName : string);
Begin
  Inherited CreateFMT(Ph(pherReadFile),[FileName]);
End;
Constructor EReadOnly.Create(FileName : string);
Begin
  Inherited CreateFMT(Ph(pherFileReadOnly),[FileName]);
End;
Constructor EDataFormatError.Create(FileName : string);
Begin
  Inherited CreateFMT(Ph(pherDataFormatError),[FileName]);
End;
{$ELSE}
Constructor EAccessDenied.Create(FileName : string);
Begin
  Inherited CreateFMT('Access error "%s"',[FileName]);
End;
Constructor EWriteError.Create(FileName : string);
Begin
  Inherited CreateFMT('Error write file "%s"',[FileName]);
End;
Constructor EReadError.Create(FileName : string);
Begin
  Inherited CreateFMT('Error read file "%s"',[FileName]);
End;
Constructor EReadOnly.Create(FileName : string);
Begin
  Inherited CreateFMT('File read only "%s"',[FileName]);
End;
Constructor EDataFormatError.Create(FileName : string);
Begin
  Inherited CreateFMT('Data format error "%s"',[FileName]);
End;
{$ENDIF}

Function SetRelativePath(PathName,FileName : string) : string;
Begin
  Result:=FileName;
  if Length(FileName)>1 then
    Begin
      if FileName[2]=':' then Exit;
      if (FileName[1]='\') and (FileName[2]='\') then Exit;
    End;
  if FileName<>'' then Result:=PathName+FileName;
End;

Function GetWindowsDir : string;
Begin
  SetLength(Result,100);
  GetWindowsDirectory(PChar(Result),100);
  Result:=PChar(Result);
End;

Function  CStrToStr(S : string) : string;
Var I : integer;
Begin
  Result:='';
  For I:=1 to Length(S) do
    if S[I]<>'&' then Result:=Result+S[I];
End;

Procedure SwapInt(Var A,B : longint);
Var I : longint;
Begin
  I:=A; A:=B; B:=I;
End;

Procedure SwapPtr(Var A,B : Pointer);
Var O : TObject;
Begin
  O:=A; A:=B; B:=O;
End;

Procedure SwapObj(Var A,B);
Var
  O : TObject;
Begin
  O:=TObject(A); TObject(A):=TObject(B); TObject(B):=O;
End;

Procedure StrOnlyToStream(Stream : TStream; S : string);
Var
  i : byte;
Begin
  For I:=1 to Length(S) do Stream.Write(S[I],1);
End;

Function  ExistFile(const FileName : string) : boolean;
Begin
  Result:=FileExists(FileName);
End;

Function  FindFile(const Mask,Dir : string) : string;
Var SR : TSearchRec;
begin
  if FindFirst(Mask,faAnyFile,SR) = 0 then
    repeat
      if SR.Attr and faAnyFile <> 0 then
        begin Result:=Dir+SR.Name; exit; end;
    until FindNext(SR)<>0;
  Result:='';
end;

Function  GetPath(const FileName : string) : string;
Var J : longint;
Begin
  For J:=Length(FileName) downto 1 do
    if FileName[J]='\' then Break;
  Result:=Copy(FileName,1,J-1)+'\';
End;

Procedure EraseFile(FileName : string);
Var
  F : File;
Begin
  AssignFile(F,FileName);
  {$I-} Erase(F);
End; 

Function  DeleteExt(FileName : string) : string;
Begin
  if Length(FileName)>3 then
    if FileName[Length(FileName)-3]='.' then
      FileName:=Copy(FileName,1,Length(FileName)-4);
  DeleteExt:=FileName;
End;

Function  CreateFile(const FileName : string) : boolean;
Begin
  Result:=False;
  try
    TFileStream.Create(FileName,fmCreate).Free;
  except
    Exit;
  End;
  Result:=True;
End;

Procedure AssignRect(Var R : TRect; X1,Y1,X2,Y2 : longint);
Begin
  R.Left:=X1;  R.Top:=Y1;
  R.Right:=X2; R.Bottom:=Y2;
End;

Procedure MoveRectTo(Var R : TRect; X,Y : longint);
Begin
  R.Right :=X+(R.Right-R.Left);
  R.Bottom:=Y+(R.Bottom-R.Top);
  R.Left  :=X;
  R.Top   :=Y;
End;

Procedure MoveRect(Var R : TRect; DX,DY : integer);
Begin
  Inc(R.Left,DX); Inc(R.Right,DX);
  Inc(R.Top,DY);  Inc(R.Bottom,DY);
End;

Function  EqualRect(const R1,R2 : TRect) : boolean;
Begin
  EqualRect:=(R1.Top=R2.Top) and (R1.Left=R2.Left) and
             (R1.Bottom=R2.Bottom) and (R1.Right=R2.Right);
End;

Function  SetLenStr(S : string; Len : integer; First : boolean) : string;
Var I : integer;
Begin
  if Length(S)<Len then
    Begin
      Result:='';
      For I:=1 to Len-Length(S) do Result:=Result+' ';
      if First then Result:=Result+S
        else Result:=S+Result;
    End
  else Result:=Copy(S,1,Len);
End;

Function  SetMaxLenStr(S : string; Len : integer; First : boolean) : string;
var I : integer;
begin
  Result:='';
  For I:=1 to Len-Length(S) do Result:=Result+' ';
  if First then Result:=Result+S
    else Result:=S+Result;
end;

Procedure LoadCursor(Index : longint; FileName : string);
Begin
  FileName:=FileName+#0;
  Screen.Cursors[Index]:=LoadCursorFromFile(Addr(FileName[1]));
End;

{----------------- TPointers -------------------}
Function    TPointers.GetPtr(Index : integer) : longint;
Var P : PPtrItem;
Begin
  P:=First;
  While (P<>nil) and (Index>0) do Begin P:=P^.Next; Dec(Index); End;
  if Assigned(P) then Result:=P^.Ptr else Result:=0;
End;

Procedure   TPointers.SetPtr(Index : integer; Data : longint);
Var P : PPtrItem;
Begin
  P:=First;
  While (P<>nil) and (Index>0) do Begin P:=P^.Next; Dec(Index); End;
  if Assigned(P) then P^.Ptr:=Data;
End;

Function    TPointers.GetCount : integer;
Var P : PPtrItem;
Begin
  Result:=0; P:=First;
  While P<>nil do
    Begin Inc(Result); P:=P^.Next; End;
End;

Constructor TPointers.Create(Data : PPtrItem);
Begin
  {$IFDEF MemHeap} RegClass(Self); {$ENDIF}
  Inherited Create;
  First:=Data;
End;

Destructor  TPointers.Destroy;
Var P : PPtrItem;
Begin
  {$IFDEF MemHeap} UnRegClass(Self); {$ENDIF}
  While Assigned(First) do
    Begin
      P:=First^.Next;
      FreeMem(First,SizeOf(TPtrItem));
      First:=P;
    End;
  Inherited;
End;

Function NewPtrItem(Ptr : longint; Next : PPtrItem) : PPtrItem;
Begin
  GetMem(Result,SizeOf(TPtrItem));
  Result.Ptr:=Ptr; Result.Next:=Next;
End;
{------------------ TNList ----------------------}
procedure   TNList.ActionIfTrue(AJudge : TJudge; AAction : TAction);
var
  i : integer;
begin
  for i:=Count-1 downto 0 do
    if AJudge(List[i]) then AAction(ITems[i]);
end;

procedure   TNList.DeleteIfTrue(AJudge : TJudge);
var
  i : integer;
begin
  for i:=Count-1 downto 0 do
    if AJudge(List[i]) then Delete(i);
end;

procedure   TNList.ForAll(AAction : TAction);
var
  i : integer;
begin
  for i:=0 to Count-1 do
    AAction(List[i]);
end;

function    TNList.FirstThat(AJudge : TJudge):integer;
var
  i : integer;
begin
  for i:=0 to Count-1 do
    if AJudge(List[i]) then
      begin
        FirstThat:=i;
        exit;
      end;
  FirstThat:=-1;
end;

function    TNList.LastThat(AJudge : TJudge):integer;
var
  i : integer;
begin
  for i:=Count-1 downto 0 do
    if AJudge(List[i]) then
      begin
        LastThat:=i;
        exit;
      end;
  LastThat:=-1;
end;

function    TNList.FirstPtrThat(AJudge : TJudge):pointer;
Var I : integer;
Begin
  I:=FirstThat(AJudge);
  if I<0 then Result:=nil else Result:=List[I];
End;

function    TNList.LastPtrThat(AJudge : TJudge):pointer;
Var I : integer;
Begin
  I:=LastThat(AJudge);
  if I<0 then Result:=nil else Result:=List[I];
End;

Function    TNList.CutItem(Index : integer) : Pointer;
Begin
  Result:=List[Index];
  Delete(Index);
End;

Function    TNList.CutLastItem : Pointer;
Begin
  if Count=0 then Result:=nil
    else
      Begin
        Result:=List[Count-1];
        Delete(Count-1);
      End;
End;

Procedure   TNList.FreeItem(Item : TObject);
Begin
  {$IFDEF Debug}
  if Not Assigned(Self) then
    raise Exception.Create('Access error');
  {$ENDIF}
  if Not Assigned(Item) then Exit;
  AtFree(IndexOf(Item));
End;

Procedure   TNList.DeleteItem(Item : TObject);
Begin
  Delete(IndexOf(Item));
End;

Procedure  TNList.AtFree(Index : longint);
Begin
  {$IFDEF Debug}
  if Not Assigned(Self) then
    raise Exception.Create('Access error');
  {$ENDIF}
  if (Index<0) or (Index>Count-1) then Exit;
  TObject(Items[Index]).Free;
  Delete(Index);
End;

Procedure  TNList.FreeAll;
var
  i : longint;
Begin
  {$IFDEF Debug}
  if Not Assigned(Self) then
    raise Exception.Create('Access error');
  {$ENDIF}
  For i:=0 to Count-1 do
    try
      TObject(Items[i]).Free;
    except
      TObject(Items[i]).Free;
    end;
  Clear;
End;

Destructor TNList.Destroy;
Begin
  try
    {$IFDEF MemHeap} UnRegClass(Self); {$ENDIF}
    FreeAll;
    Inherited Destroy;
  except
    ClassName;
  End;
End;

Constructor TNList.Create;
Begin
  {$IFDEF MemHeap} RegClass(Self); {$ENDIF}
  Inherited Create;
End;

procedure TNList.Store(S : TStream; Storer : TStoreProc);
var i : longint;
Begin
  if not Assigned(S) or not Assigned(Storer) then exit;
  i:=Count; S.Write(i,SizeOf(i));
  for i:=0 to Count-1 do
    Storer(S,Items[i]);
End;

constructor TNList.Load(S : TStream; Creator : TCreateProc);
var i,n : longint;
Begin
  if not Assigned(S) or not Assigned(Creator) then fail;
  Create;
  S.Read(n,SizeOf(n));
  Capacity:=n;
  for i:=0 to n-1 do
    Add(Creator(s));
End;

{--------------------------------------------------------------}
Function FontStyleToStr(S : TFontStyles) : string;
Begin
  Result:='';
  if (fsBold      in S) then Result:=Result+'Bold,';
  if (fsItalic    in S) then Result:=Result+'Italic,';
  if (fsUnderline in S) then Result:=Result+'Underline,';
  if (fsStrikeOut in S) then Result:=Result+'StrikeOut,';
  Result:='['+Copy(Result,1,Length(Result)-1)+']';
End;

Function StrToFontStyle(S : string) : TFontStyles;
Begin
  Result:=[];
  if Pos('Bold'     ,S)>0 then Result:=Result+[fsBold];
  if Pos('Italic'   ,S)>0 then Result:=Result+[fsItalic];
  if Pos('Underline',S)>0 then Result:=Result+[fsUnderline];
  if Pos('StrikeOut',S)>0 then Result:=Result+[fsStrikeOut];
End;

Function  ValidIndexList(Index : longint; List : TList) : boolean;
Begin
  if Not Assigned(List) then Result:=False
    else
  Result:=(Index>=0) and (Index<List.Count);
End;

Function  ValidIndexStringList(Index : longint; List : TStringList) : boolean;
Begin
  if Not Assigned(List) then Result:=False
    else
  Result:=(Index>=0) and (Index<List.Count);
End;

Procedure GrowRect(Var R : TRect; X,Y : integer);
Begin
  Dec(R.Left,X);
  Inc(R.Right,X);
  Dec(R.Top,Y);
  Inc(R.Bottom,Y);
End;

Procedure GrowRect(Var R : TRect; X : integer);
Begin
  Dec(R.Left,X);
  Inc(R.Right,X);
  Dec(R.Top,X);
  Inc(R.Bottom,X);
End;

Function GetFreeFileName(Ext : string) : string;
Var I : longint;
Begin
  Result:='        '+Ext;
  Repeat
    For I:=1 to 8 do Result[I]:=Char(Byte('0')+Random(10));
  Until Not ExistFile(Result);
End;

Function  CopyFile(const FileName, DestName: TFileName) : boolean;
Var
  CopyBuffer: Pointer;
  BytesCopied: Longint;
  Source, Dest: longint;  { handles }
const
  ChunkSize: Longint = 8192; { copy in 8K chunks }
begin
  Result:=False;
  GetMem(CopyBuffer, ChunkSize); { allocate the buffer }
  try
    Source := FileOpen(FileName, fmOpenRead); { open source file }
    if Source < 0 then Exit;
    try
      Dest := FileCreate(DestName); { create output file; overwrite existing }
      if Dest < 0 then Exit;
      try
        repeat
          BytesCopied := FileRead(Source, CopyBuffer^, ChunkSize); { read chunk }
          if BytesCopied > 0 then { if we read anything... }
            FileWrite(Dest, CopyBuffer^, BytesCopied); { ...write chunk }
        until BytesCopied < ChunkSize; { until we run out of chunks }
      finally
        FileClose(Dest); { close the destination file }
        Result:=True;
      end;
    finally
      FileClose(Source); { close the source file }
    end;
  finally
    FreeMem(CopyBuffer, ChunkSize); { free the buffer }
  end;
end;

Function CopyStreamToFile(Var Source : TNStream; Const SourceName,DestName : string) : boolean;
Var Pos : longint;
Begin
  Result:=False;
  if Not Assigned(Source) then Exit;
  Pos:=Source.Position;
  Source.Free;
  Result:=CopyFile(SourceName,DestName);
  Source:=TNStream.Create(SourceName,fmOpenReadWrite+fmShareDenyWrite);
  if Not Assigned(Source) then
    Result:=False else Source.SeekFromBegin(Pos);
End;

Function  RenameFile(const SourceName,DestName : string) : boolean;
Var
  F : file;
begin
  Result:=True;
  try
    AssignFile(F,SourceName);
    Rename(F,Destname);
  except
    Result:=False;
  End;
end;

Function  SetExt(const FileName,Ext : string) : string;
Begin
  Result:=ChangeFileExt(FileName,Ext);
End;

Function  GetExt(const FileName : string) : string;
Begin
  Result:=ExtractFileExt(FileName);
End;

Procedure SwapStr(Var A,B : string);
Var C : string;
Begin
  C:=A; A:=B; B:=C;
End;

Procedure ErrorBox(Message : string; HelpCtx : longint);
Begin
  MessageDlg(Message,mtError,[mbOk],HelpCtx);
End;

Function  MovePoint(P : TPoint; dx,dy : integer) : TPoint;
Begin
  Result.X:=P.X+DX;
  Result.Y:=P.Y+DY;
End;

Function  PointToGrid(R : TPoint; Grid : integer) : TPoint;
Var HGrid : integer;
Begin
  HGrid:=Grid div 2;
  Result.X:=((R.X+HGrid) div Grid)*Grid;
  Result.Y:=((R.Y+HGrid) div Grid)*Grid;
End;

Function  IntersectBounds(R1,R2 : TRect) : boolean;
  Function AIntersectBounds(R1,R2 : TRect) : boolean;
  Begin
    Result:=
      PointInRect(R2.TopLeft,R1)  or
      PointInRect(R2.BottomRight,R1) or
      PointInRect(Point(R2.Right,R2.Top),R1) or
      PointInRect(Point(R2.Left,R2.Bottom),R1);
  End;
Begin
  Result:=True;
  if AIntersectBounds(R1,R2) or AIntersectBounds(R2,R1) then Exit;
  if LineInRect(Point(R1.Left ,R1.Top   ),Point(R1.Right,R1.Top   ),R2) then Exit;
  if LineInRect(Point(R1.Left ,R1.Bottom),Point(R1.Right,R1.Bottom),R2) then Exit;
  if LineInRect(Point(R1.Left ,R1.Top   ),Point(R1.Left ,R1.Bottom),R2) then Exit;
  if LineInRect(Point(R1.Right,R1.Top   ),Point(R1.Right,R1.Bottom),R2) then Exit;
  Result:=False;
End;

Function  PointInRect(P : TPoint; R : TRect) : boolean;
Begin
  Result:=(P.X>=R.Left) and (P.X<=R.Right) and
    (P.Y>=R.Top) and (P.Y<=R.Bottom);
End;

Function LineInRect(P1,P2 : TPoint; R : TRect) : boolean;
Begin
  Result:=True;
  if PointInRect(P1,R) or PointInRect(P2,R) then Exit;
  if P1.X=P2.X then
    Begin
      if (P1.X>=R.Left) and (P1.X<=R.Right) then
        Begin
          if P1.Y>P2.Y then SwapInt(P1.Y,P2.Y);
          if (P1.Y<R.Top) and (P2.Y>R.Bottom) then Exit;
        End;
    End else
  if P1.Y=P2.Y then
    Begin
      if (P1.Y>=R.Top) and (P1.Y<=R.Bottom) then
        Begin
          if P1.X>P2.X then SwapInt(P1.X,P2.X);
          if (P1.X<R.Left) and (P2.X>R.Right) then Exit;
        End;
    End;
  Result:=False;
End;

Function CopyString(const S : string; P1,P2 : integer) : string;
Begin
  Result:=Copy(S,P1,P2);
End;

Procedure InvalidNumberVersion(I : integer);
Begin
  {$IFDEF HLCCAD}
  raise Exception.Create(Ph(phInvalidNumberVersion));
  {$ENDIF}
End;

Procedure PutToClip(S : string);
Begin
  Clipboard.AsText:=S;
End;

Function  GetFromClip : string;
Begin
  Result:=Clipboard.AsText;
End;

Function  GetNameFromClip : string;
Begin
  With GetListFromClip do
    try
      if Count>0 then Result:=Strings[0] else Result:='';
    finally
      Free;
    End;
End;

Function  GetListFromClip : TStringList;
Begin
  Result:=TStringList.Create;
  try
    Result.Text:=Clipboard.AsText;
  except
    Result.Free;
  End;
End;

{-------------------------- TInitStrings -------------------------------}
Procedure CopyStrings(Source, Dest : TStrings);
Var I : integer;
Begin
  For I:=0 to Source.Count-1 do Dest.Add(Source[I]);
End;

Constructor TINIStrings.Create;
Begin
  {$IFNDEF NoAndrew}
  {$IFDEF Debug}
  RegistrateObject(Self);
  {$ENDIF}
  {$ENDIF}
  Inherited Create;
  FNew:=TStringList.Create;
End;

Destructor  TINIStrings.Destroy;
Begin
  {$IFNDEF NoAndrew}
  {$IFDEF Debug}
  UnregistrateObject(Self);
  {$ENDIF}
  {$ENDIF}
  FNew.Free; Inherited;
End;

Procedure   TINIStrings.InitReadSections;
  Function  aDecode(S : string) : string;
  Var I : integer;
  Begin
    I:=1; Result:='';
    While I<=Length(S) do
      Begin
        if S[I]='/' then
          Begin
            Case S[I+1] of
              '0' : Result:=Result+#10;
              '1' : Result:=Result+#13;
              '2' : Result:=Result+'/';
            End;
            Inc(I);
          End else Result:=Result+S[I];
        Inc(I);
      End;
  End;
Var I : integer;
Begin
  For I:=0 to Count-1 do
    Strings[I]:=aDecode(Strings[I]);
  CopyStrings(Self,FNew);
  FPos:=0;
  FSections:=True;
End;

Procedure   TINIStrings.ReadSection(aName : string);
Begin
  Text:=FNew[FPos];
  Inc(FPos);
End;

Procedure   TINIStrings.DoneReadSections;
Begin
  CopyStrings(FNew,Self);
  FNew.Text:='';
  FSections:=False;
End;

Procedure   TINIStrings.InitWriteSections;
Begin
  CopyStrings(Self,FNew);
  Text:='';
  FSections:=True;
End;

Procedure   TINIStrings.WriteSection(aName : string);
Begin
  Insert(0,aName);
  FNew.Add(Text);
  Text:='';
End;

Procedure   TINIStrings.DoneWriteSections;
  Function aCode(S : string) : string;
  Var
    I : integer;
    N : string;
  Begin
    Result:='';
    For I:=1 to Length(S) do
      Begin
        Case S[I] of
          #10 : N:='/0';
          #13 : N:='/1';
          '/' : N:='/2';
          else N:=S[I];
        End;
        Result:=Result+N;
      End;
  End;
Var I : integer;
Begin
  Text:='';
  CopyStrings(FNew,Self);
  FNew.Text:='';
  For I:=1 to Count-1 do
    Strings[I]:=aCode(Strings[I]);
  FSections:=False;
End;
///////////////////// TCompList ////////////////////
Procedure   TCompList.Load(S : TNStream);
Begin
  FList.Load(S);
End;

Procedure   TCompList.Save(S : TNStream);
Begin
  FList.Save(S);
End;

Function TCompList.GetComps(Index : integer) : comp;
Begin
  Result:=PComp(FList[Index])^;
End;

Function TCompList.GetCount : integer;
Begin
  if Self=nil then Result:=0
    else Result:=FList.Count;
End;

Constructor TCompList.Create;
Begin
  Inherited Create;
  FList:=TBufferRecordList.Create(SizeOf(Comp),128);
End;

Destructor  TCompList.Destroy;
Begin
  FList.Free;
  Inherited;
End;

Procedure   TCompList.Add(C : comp);
Begin
  FList.Add(@C);
End;

Procedure   TCompList.Clear;
Begin
  FList.Clear;
End;

// >=0 - номер найденного элемента
// -1  - не найден
// -2 .. - номер максимального наименьшего чем C
Function    TCompList.Find(C : comp) : integer;
Var
  I1,I2 : integer;
  CC    : comp;
Begin
  if Count=0 then
    Begin Result:=-1; Exit; End;
  if Count=1 then
    Begin
      CC:=PComp(FList[0])^;
      if CC<C then Result:=-2
        else Result:=-3;
      Exit;
    End;
  I1:=0; I2:=Count-1;
  Repeat
    Result:=(I1+I2) div 2;
    CC:=PComp(FList[Result])^;
    if (Result=I1) or (Result=I2) then
      Begin
        CC:=PComp(FList[I2])^;
        if CC=C then
          Begin Result:=I2; break; End;
        if CC<C then
          Begin Result:=-I2-2; break; End;
        CC:=PComp(FList[I1])^;
        if CC=C then
          Begin Result:=I1; break; End;
        if CC<C then
          Begin Result:=-I1-2; break; End;
        Result:=-I1-1;
        break;
      End;
    if C=CC then break;
    if CC>C then I2:=Result
      else I1:=Result;
  Until False;
  if Result<=-Count then Result:=-Count+1;
End;

Function    TCompList.Next(C : comp) : comp;
Var I : integer;
  Function aNext(Index : integer) : comp;
  Begin
    Inc(Index);
    if Index>=FList.Count then Result:=C
      else Result:=PComp(FList[Index])^;
  End;
Begin
  if FList.Count=0 then
    Begin Result:=C; Exit; End;
  I:=Find(C);
  if I>=0 then Result:=aNext(I)
    else
  if I<-2 then Result:=aNext(-I-2)
    else Result:=PComp(FList[0])^;
End;

{-----------------------------------------------------------------------}
Function BooleanToStr(F : boolean) : string;
Begin
  Result:=Char(Byte(F)+Byte('0'));
End;
Function StrToBoolean(S : string) : boolean;
Begin
  Result:=S<>'0';
End;
Function  RectToStr(R : TRect) : string;
Begin
  Result:=IntToStr(R.Left)+' '+IntToStr(R.Top)+' '+
    IntToStr(R.Right)+' '+IntToStr(R.Bottom);
End;

Function  StrToRect(S : string) : TRect;
  Function aGet : integer;
  Var I : integer;
  Begin
    Result:=0;
    I:=Pos(' ',S);
    if I<0 then Exit;
    Result:=StrToInt(Copy(S,1,I-1));
    S:=Copy(S,I+1,Length(S));
  End;
Begin
  S:=S+' ';
  Result.Left  :=aGet;
  Result.Top   :=aGet;
  Result.Right :=aGet;
  Result.Bottom:=aGet;
End;

Function IndexToColor(Index : integer) : TColor;
Begin
  Case Index of
     0 : Result:=clBlack;
     1 : Result:=clMaroon;
     2 : Result:=clGreen;
     3 : Result:=clOlive;
     4 : Result:=clNavy;
     5 : Result:=clPurple;
     6 : Result:=clTeal;
     7 : Result:=clSilver;
     8 : Result:=clGray;
     9 : Result:=clRed;
    10 : Result:=clLime;
    11 : Result:=clYellow;
    12 : Result:=clBlue;
    13 : Result:=clFuchsia;
    14 : Result:=clAqua;
    15 : Result:=clWhite;
    else Result:=clBlack;
  End;
End;

Function ColorToIndex(Index : TColor) : integer;
Begin
  Case Index of
    clBlack   : Result:= 0;
    clMaroon  : Result:= 1;
    clGreen   : Result:= 2;
    clOlive   : Result:= 3;
    clNavy    : Result:= 4;
    clPurple  : Result:= 5;
    clTeal    : Result:= 6;
    clSilver  : Result:= 7;
    clGray    : Result:= 8;
    clRed     : Result:= 9;
    clLime    : Result:=10;
    clYellow  : Result:=11;
    clBlue    : Result:=12;
    clFuchsia : Result:=13;
    clAqua    : Result:=14;
    clWhite   : Result:=15;
    else Result:=0;
  End;
End;

Function PointToStr(P : TPoint) : string;
Begin
  Result:=IntToStr(P.X)+' '+IntToStr(P.Y);
End;

Function StrToPoint(S : string) : TPoint;
Var I : integer;
Begin
  I:=Pos(' ',S);
  Result.X:=StrToInt(Copy(S,1,I-1));
  Result.Y:=StrToInt(Copy(S,I+1,Length(S)));
End;

Function WindowStateToStr(State : TWindowState) : string;
Begin
  Case State of
    wsMinimized : Result:='Min';
    wsMaximized : Result:='Max';
    else Result:='Normal';
  End;
End;

Function StrToWindowState(S : string) : TWindowState;
Begin
  if S='Min' then Result:=wsMinimized
    else
  if S='Max' then Result:=wsMaximized
    else Result:=wsNormal;
End;

Function SetBinStrLength(S : string; Len : integer) : string;
Begin
  if Len<Length(S) then
    Result:=Copy(S,1,Len)
  else
    Result:=RepChar('0',Len-Length(S))+S;
End;

Function  IntToInt(IH,IL : integer) : integer;
Begin
  Result:=(IH shl (SizeOf(Integer)*4)) or IL;
End;

Function  IntH(I : integer) : integer;
Begin
  Result:=I shr (SizeOf(Integer)*4);
End;

Function  IntL(I : integer) : integer;
Begin
  Result:=I and IntH(High(Integer));
End;

Function  GetTempDir : string;
Var P : PChar;
Begin
  P:=StrAlloc(1024);
  GetTempPath(1000,P);
  Result:=P;
  StrDispose(P);
End;

Function  SetFilePath(FileName,Path : string) : string;
Begin
  Result:=FileName;
  if Length(Result)>1 then
    Begin
      if Not (Result[2] in [':','\']) then
        Result:=ExpandFileName(ExtractFilePath(Path)+Result);
    End else Result:=Path+Result;
End;

function NormalDir(const DirName: string): string;
begin
  Result := DirName;
  if (Result <> '') and
    not (Result[Length(Result)] in [':', '\']) then
  begin
    if (Length(Result) = 1) and (UpCase(Result[1]) in ['A'..'Z']) then
      Result := Result + ':\'
    else Result := Result + '\';
  end;
end;

Function MakeDirs(FullPath : string) : boolean;
Var
  I : integer;
  Path,S : string;
Begin
  Result:=False;
  Path:=NormalDir(FullPath);
  S:='';
  Repeat
    I:=Pos('\',Path);
    if I<0 then Break;
    if Length(S)>0 then
      if S[Length(S)]<>'\' then S:=S+'\';
    S:=S+Copy(Path,1,I-1);
    Path:=Copy(Path,I+1,High(Integer));
    if Length(S)=0 then Begin S:='\'; Continue; End;
    if S[Length(S)] in [':','\'] then Begin S:=S+'\'; Continue; End;
    if DirExists(S) then Continue;
    if Not CreateDir(S) then Exit;
  Until Length(Path)=0;
  Result:=True;
End;

Procedure SetControlEnabled(C : TWinControl; Enabled : boolean);
Var I : integer;
Begin
  For I:=0 to C.ControlCount-1 do C.Controls[I].Enabled:=Enabled;
End;

Function MyUpCase(C : char) : char;
Const
  CUpChar : array['а'..'я'] of char =
    ('А','Б','В','Г','Д','Е','Ж','З','И','Й','К','Л','М','Н','О','П','Р',
     'С','Т','У','Ф','Х','Ц','Ч','Ш','Щ','Ъ','Ы','Ь','Э','Ю','Я');
Begin
  if C in ['а'..'я'] then Result:=CUpChar[C]
    else
  if C='ё' then Result:='Ё'
    else Result:=UpCase(C);
End;

Function MyUpperCase(S : string) : string;
Var I : integer;
Begin
  For I:=1 to Length(S) do
    S[I]:=MyUpCase(S[I]);
  Result:=S;
End;

Function MyLowCase(C : char) : char;
Const
  CLowChar : array['А'..'Я'] of char =
    ('а','б','в','г','д','е','ж','з','и','й','к','л','м','н','о','п','р',
     'с','т','у','ф','х','ц','ч','ш','щ','ъ','ы','ь','э','ю','я');
Begin
  if C in ['А'..'Я'] then Result:=CLowChar[C]
    else
  if C='Ё' then Result:='ё'
    else Result:=UpCase(C);
End;

Function MyLowerCase(S : string) : string;
Var I : integer;
Begin
  For I:=1 to Length(S) do
    S[I]:=MyLowCase(S[I]);
  Result:=S;
End;

Function  EqualFileName(F1,F2 : string) : boolean;
Begin
  Result:=CompareText(ExtractFileName(F1),ExtractFileName(F2))=0;
End;

////////////////////// TBufferRecordList /////////////////////
Constructor TBufferRecordList.Create(aRecSize,aBufSize : integer);
Begin
  Inherited Create;
  FRecSize:=aRecSize;
  FBufSize:=aBufSize;
  FBufCount:=FBufSize+1;
End;

destructor TBufferRecordList.Destroy;
begin
  Clear;
end;

Procedure   TBufferRecordList.Load(S : TNStream);
Var I : integer;
Begin
  Clear;
  Capacity :=S.ReadInt;
  FCount   :=S.ReadInt;
  FRecSize :=S.ReadInt;
  FBufSize :=S.ReadInt;
  FBufCount:=S.ReadInt;
  For I:=0 to FBufCount-1 do
    Begin
      GetMem(FList[I],FBufSize*FRecSize);
      S.Read(FList[I]^,FBufSize*FRecSize);
    End;
End;

Procedure   TBufferRecordList.Save(S : TNStream);
Var I : integer;
Begin
  S.WriteInt(FCount);
  S.WriteInt(FCapacity);
  S.WriteInt(FRecSize);
  S.WriteInt(FBufSize);
  S.WriteInt(FBufCount);
  For I:=0 to FBufCount-1 do
    S.Write(FList[I]^,FBufSize*FRecSize);
End;

Function TBufferRecordList.GetCount : integer;
Begin
  if FCount>0 then
    Result:=(FCount-1)*FBufSize
  else
    Result:=0;
  if FBufCount<=FBufSize then Result:=Result+FBufCount;
End;

function TBufferRecordList.Add(Item: Pointer): Integer;
begin
  Result := Count;
  System.Move(Item^, NewItem^, FRecSize);
end;

function TBufferRecordList.NewItem: Pointer;
begin
  if FBufCount>=FBufSize then
    Begin
      if FCount=FCapacity then Grow;
      GetMem(FList^[FCount],FBufSize*FRecSize);
      Inc(FCount);
      FBufCount:=0;
    End;
  Inc(FBufCount);

  Result := @PArrayOfByte(FList^[FCount-1])^[(FBufCount-1)*FRecSize];
end;

procedure TBufferRecordList.Clear;
Var I : integer;
begin
  For I:=FCount-1 downto 0 do FreeMem(FList^[I]);
  FCount:=0; 
end;

class procedure TBufferRecordList.Error(const Msg: string; Data: Integer);

  function ReturnAddr: Pointer;
  asm
          MOV     EAX,[EBP+4]
  end;

begin
  raise EListError.CreateFmt(Msg, [Data]) at ReturnAddr;
end;

function TBufferRecordList.Get(Index: Integer): Pointer;
Var I : integer;
begin
  I:=Index div FBufSize;
  if (I < 0) or (I >= FCount) then Result:=nil
    else Result:=@(PArrayOfByte(FList^[I])^[(Index mod FBufSize)*FRecSize]);
end;

procedure TBufferRecordList.Grow;
var
  Delta: Integer;
begin
  if FCapacity > 64 then Delta := FCapacity div 4 else
    if FCapacity > 8 then Delta := 16 else
      Delta := 4;
  SetCapacity(FCapacity + Delta);
end;

procedure TBufferRecordList.SetCapacity(NewCapacity: Integer);
begin
  if (NewCapacity < FCount) or (NewCapacity > MaxListSize) then Abort;
  if NewCapacity <> FCapacity then
  begin
    ReallocMem(FList, NewCapacity * SizeOf(Pointer));
    FCapacity := NewCapacity;
  end;
end;

Function PtrToHex(Ptr : pointer; Size : integer) : string;
Var
  P : PBytes absolute Ptr;
  I,J : integer;
  S : string;
Begin
  SetLength(Result,Size*2);
  J:=1;
  For I:=0 to Size-1 do
    Begin
      S:=IntToHex(P[I],2);
      Result[J]:=S[1]; Inc(J);
      Result[J]:=S[2]; Inc(J);
    End;
End;

Procedure HexToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
Var
  P : PBytes absolute Ptr;
  I,J : integer;
Begin
  if Assigned(Ptr) then
    Begin FreeMem(Ptr); Ptr:=nil; End;
  Size:=Length(Str) div 2;
  if Size=0 then Exit;
  GetMem(P,Size);
  try
    J:=1;
    For I:=0 to Size-1 do
      Begin
        P[I]:=HexToInt(Copy(Str,J,2)); Inc(J,2);
      End;
  except
    FreeMem(P); raise;
  End;
End;

Function  PtrToStr(Ptr : pointer; Size : integer) : string;
Begin
  SetLength(Result,Size);
  Move(Ptr^,Result[1],Size);
End;

Procedure StrToPtr(Str : string; Var Ptr : pointer; Var Size : integer);
Begin
  Size:=Length(Str);
  if Size=0 then
    Begin Ptr:=nil; Exit; End;
  GetMem(Ptr,Size+1);
  try
    Move(Str[1],Ptr^,Size);
    PChar(Ptr)[Size]:=#0;
  except
    FreeMem(Ptr); raise;
  End;
End;

Function StrsToStr(Strs : TStrings) : string;
Var
  I : integer;
  S : string;
Begin
  Result:='';
  try
    For I:=0 to Strs.Count-1 do
      Begin
        S:=Strs[I];
        Result:=Result+IntToHex(Length(S),8)+S;
      End;
  except End;
End;

Function  PasStrToStr(const S : string) : string;
Begin
  Result:=IntToHex(Length(S),4)+S;
End;

Function StrToStrs(S : string) : string;
Var I : integer;
Begin
  Result:='';
  try
    While Length(S)>0 do
      Begin
        I:=HexToInt(Copy(S,1,8)); Delete(S,1,8);
        Result:=Result+Copy(S,1,I); Delete(S,1,I);
        if Length(S)>0 then Result:=Result+#13#10;
      End;
  except End;
End;

Procedure SetMask(Var Data : integer; Mask : integer; SR : boolean);
begin
  if SR then Data:=Data or Mask
    else Data:=Data and not Mask;
end;

Const
  sInfo : TStringList = nil;

Procedure _PutInfo(const S : string);
var SS : TStringList;
begin
  SS:=TStringList.Create;
  SS.Add(S);
  SS.SaveToFile('W:\0.log');
  SS.Free;
end;

Procedure _AddInfo(const S : string);
begin
  if sInfo=nil then sInfo:=TStringList.Create;
  sInfo.Add(S);
  sInfo.SaveToFile('W:\0.log');
end;

Function  FileToStr(FileName : string; OnlyFirst : boolean) : string;
var S : TStringList;
begin
  Result:='';
  S:=TStringList.Create;
  try
    S.LoadFromFile(FileName);
    if not OnlyFirst then Result:=S.Text
      else
        if S.Count>0 then Result:=S[0];
  finally
    S.Free;
  end;
end;

Function  HexLength(I : integer) : integer;
var
  K : integer;
  J : Cardinal;
begin
  J:=$FFFFFFF0;
  Result:=1;
  For K:=1 to 8 do
    begin
     if I and J = 0 then
       begin Result:=K; exit; end;
     J:=J shl 4;
    end;
end;

Procedure EraseSpaceAround(var S : string);
var I : integer;
begin
  For I:=1 to Length(S) do
    if S[I]<>' ' then
      begin Delete(S,1,I-1); Break; end;
  For I:=Length(S) downto 1 do
    if S[I]<>' ' then
      begin Delete(S,I+1,MaxInt); Break; end;
end;

Function  GetCountSymbolsBySet(const S : string; CS : TCharSet) : integer;
var P : PChar;
begin
  Result:=0;
  if S='' then exit;
  P:=@S[1];
  While P^<>#0 do
    begin
      if P^ in CS then Inc(Result);
      Inc(P);
    end;
end;

End.
