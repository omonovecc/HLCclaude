unit UProject;

interface

Uses
  Forms, Windows, SysUtils, Classes, ComCtrls, Dialogs, Controls,
  UCMConsts, USystem, UResourceFile, UDeviceParameter, UHelp,
  {$IFDEF EKey}EKey2_unr,{$ENDIF}
  MemoryWizard, UExtDesigner, uStrs,
  EnvOptionsForm,
  SystemPlus;

Const
  pifFolder = 1;
  pifMain   = 2;

Type
  TCopyType = (ctOne,ctProject,ctAll);

  TProject = class;
  TProjectItem = class;

  TNodeData = class(TBase)
  private
    Function    GetIsFolder : boolean;
    Procedure   SetIsFolder(F : boolean);
  public
    Project  : TProject;
	ProjectName : string;
	FileName,HelpFile : string;
	Options : byte;
	property    IsFolder : boolean read GetIsFolder write SetIsFolder;
	Constructor Create(AProject : TProject; aProjectName,aFileName,aHelpFile : string; aOptions : byte);
	destructor  Destroy; override;
	Function    CopyTo : TNodeData;
  End;

  TProjectItemType = (itProject,itFolder,itCorpus);
  TProjectItemRecord = record
	Project  : TProject;
	FileName : string;
	Type_    : TProjectItemType;
	Node     : TTreeNode;
  End;

  RChangeName = record
	Project          : TProject;
	FileName,NewName : string;
  End;

  TProjectItemConnect = class(TBase)
  private
    Function    GetIsFolder : boolean;
    Procedure   SetIsFolder(F : boolean);
  public
    Name,FileName,ProjectName,HelpFile : string;
	Options : byte;
	property    IsFolder : boolean read GetIsFolder write SetIsFolder;
	Constructor CreateFrom(P : TProjectItem);
	Constructor Create(aName,aFileName,aProjectName,aHelpFile : string; aOptions : byte);
  End;

  TProjectItem = class(TBase)
  private
	Function  GetConnect(Index : integer) : TProjectItemConnect;
	Function  GetProjectItem(Index : integer) : TProjectItem;
	Function    GetIsFolder : boolean;
	Procedure   SetIsFolder(F : boolean);
  public
	Name,FileName,HelpFile : string;
	Project       : TProject;
	CountLink     : integer;
	Children      : TNList;
	Options       : byte;
	property    IsFolder : boolean read GetIsFolder write SetIsFolder;
	property Connect[Index : integer] : TProjectItemConnect read GetConnect; Default;
	property Item[Index : integer] : TProjectItem read GetProjectItem;

	Constructor Create(AName,AFileName,AProjectName : string);
	Constructor CreateFirst;
	Destructor  Destroy; override;
	Function    ReadData(Stream : TNStream) : boolean;
	Function    ReadDataOnly(Stream : TNStream) : boolean;
	Function    WriteData(Stream : TNStream) : boolean;
	Function    InsertChild(Index : integer; Name : string; P : TProjectItem; C : pointer = nil) : boolean;
	Procedure   DeleteChild(P : TProjectItemConnect);
    Procedure   DeleteChildByName(AFileName : string; P : TProject);
    Procedure   Link;
    Function    UnLink : boolean;
    Function    GetProjectName : string;
    Function    Save : boolean;

    Function    ChildByName(AFileName : string; P : TProject) : TProjectItemConnect;
	Function    ChildByCaption(aCaption : string; IsDevice : boolean) : TProjectItem;
	Function    Count : integer;
    Procedure   ClearAll;
    Procedure   UnlinkAll;
  End;

  TWProject = class{$IFDEF Debug}(TBase){$ENDIF}
  private
    FWInterProject : boolean;
    Function    GetCaption : string;
    Function    GetIndexOf : integer;
    Procedure   SetIndexOf(I : integer);
    Function    GetReadOnly : boolean;
    Procedure   SetReadOnly(B : boolean);
    Procedure   SetFlag(AFlag : word; Enable : boolean);
	Function    GetFlag(AFlag : word) : boolean;
  public
    Flags    : word;
    Editor : pointer;
    Modified : boolean;
    Name,FileName,HelpFile : string;
    property WInterProject : boolean read FWInterProject;
    property IndexOf : integer  read GetIndexOf write SetIndexOf;
	property Caption : string read GetCaption write Name;
    property ReadOnly   : boolean  read GetReadOnly write SetReadOnly;

    constructor Create(FileName,Caption : string);
    destructor  Destroy;                                                            override;
    function    PrepareClose : boolean; virtual;
  end;

  // TProject - работа с файлом проекта
  TProject = class(TWProject)
  private
	Function  GetStream : TNStream;
	Function  GetProtect : boolean;
	Procedure SetProtect(B : boolean);
	Function  GetHide : boolean;
	Procedure SetHide(B : boolean);
  public
	TempFileName : string;
	Params   : TDeviceParameters;
	Password : string;
	Link     : longint;   { Количество пользователей (=0 => Уничтожение)}
	ResFile  : TResourceFile;
	CreationFlags: integer;

	property Stream     : TNStream read GetStream;
	property Protect    : boolean  read GetProtect  write SetProtect;
	property HideScheme : boolean  read GetHide     write SetHide;

	{$IFDEF EKey}
	constructor Create_(AFileName : string);
	{$ENDIF}
	constructor Create(AFileName : string);
	Destructor  Destroy; Override;

	Function    Save : boolean;
	Function    PrepareForRead(AName : string) : boolean;
	Function    PrepareForWrite(AName : string) : boolean;
	Procedure   AfterWrite;
	Function    ExistData(AFileName : string) : boolean;
	Procedure   DeleteData(AFileName : string);
	Procedure   DeleteThis(aFileName : string);

	Function    NewItem(aName,aFileName : string) : TProjectItem;
	Function    NewFileName : string;
	Function    GetPointName(FileName : string) : string;

	Function    ShortFileName : string;
	Function    PrepareClose : boolean; override;

	Function    GetItem(FileName : string) : TProjectItem;
	Function    AddChild(ParentName : string; Child : TProjectItem; Index : integer) : boolean;
	Procedure   DeleteChild(ParentName : string; Child : TProjectItem);
	Procedure   DeleteChildByName(ParentName,ChildName : string; P : TProject);

	Function    NewDevice(ParentName,AName : string) : string;
	Function    NewFolder(ParentName,aName : string; Index : integer) : string;
	Procedure   InsertDevice(ParentName,DeviceName,FileName,HelpFile : string; P : TProject);
	Procedure   DeleteDevice(ParentName,FileName : string; P : TProject);
	Procedure   ChangeDeviceName(FileName,Name : string; P : TProject);

	Function    CountOfItems(const aExt : string) : integer;

	Function	ChkDbl(name: string): boolean;
	Function    FindFirst(Var FullName : string) : TProjectItem;

	Procedure   Rename(OldName,NewName : string);

	Procedure   UpdateLinks;
	Procedure   ConvertDEMO;
	Procedure   ConvertOldAnnotation;
	Function    FullHelpFileName(const aFileName : string; var F : boolean) : string;

	procedure   ItemToFile(const ItemName,FileName : string);
	procedure   ItemFromFile(const ItemName,FileName : string);
	function    ItemToString(const ItemName : string) : string;
  End;

function  GetProject(AFileName : string) : TProject;
function  GetWProject(AFileName : string) : TWProject;
function  GetAnyProject(AFileName : string) : TWProject;
Procedure FreeProject(AFileName : string);
Procedure CloseProject(AFileName : string);
Procedure InitProjectList;
Procedure DoneProjectList;
Procedure CreateProject(FileName : string);
Procedure LoadProject(AFileName : string);
function  LoadWProject(FileName,Name : string) : TWProject;
Procedure ClearProjects;
Function  GetProjectAt(I : integer) : TProject;
Function  GetProjectFileNameAt(I : integer) : string;
Procedure RenameProject(ProjectName,NewName : string);
Function  IsEqualProject(FileName1,FileName2 : string) : boolean;
function  GetWProjectStrs : string;

Const
  ProjectSignature  : string = 'HLCCAD Project file';
  ProjectRootName   : string = 'ProjectRoot48621327';
  ProjectHideDevice : string = 'ProjectHide82190756';
  ProjectInfo       : string = 'Project information';
  ProjectInformation: string = 'Project 19874928374';
  ProjectPassword   : string = 'Project 17263861239';
  ProjectParameters : string = 'Project 73716818176';
  ProjectAnnotate   : string = 'Project annot';

  // секция для сохранения флагов показывающеих каким образом создавалась схема
  // содержит один int, биты:
  // 0 - генерировалось МПА
  // 1 - изменялась вручную
  ProjectCreationFlags : string = 'Project Creation';

  pfReadOnly   = 1;
  pfProtect    = 2;
  pfHideScheme = 4;

  PPP          : pointer = nil;

Var
  ListProject : TNList;

implementation

Uses
  uWInterEditor, UProjectInspector, UConsts, UMain, UCorpus, UScheme,
  {$IFDEF NewProject}
  uProject2,
  {$ENDIF}
  ULanguage, Phrase, UCopyForm;

function GetWProjectStrs : string;
var
  I : integer;
  P : TWProject;
begin
  Result:='';
  for I:=0 to ListProject.Count-1 do
    begin
      P:=ListProject.List[I];
      if not (P is TProject) then
        begin
          if Result<>'' then Result:=Result+#13;
          Result:=Result+P.FileName;
        end;
    end;
end;

Type
  TwixStrings = record
    A,B : string;
  End;

Const
  cEqualNames : TwixStrings = (A:'';B:'');
  StopRename  : boolean = false;
  FormCopy    : TFormCopy = nil;

{------------------- TNodeData -----------------------------------}
Function    TNodeData.GetIsFolder : boolean;
begin
  Result:=(Options and pifFolder)<>0;
end;

Procedure   TNodeData.SetIsFolder(F : boolean);
begin
  if F then Options:=Options or pifFolder
    else Options:=Options and not pifFolder;
end;

Constructor TNodeData.Create(AProject : TProject; aProjectName,aFileName,aHelpFile : string; aOptions : byte);
Begin
  Inherited Create;
  Project:=AProject;
  ProjectName:=aProjectName;
  FileName:=aFileName;
  HelpFile:=aHelpFile;
  Options:=aOptions;
End;

destructor  TNodeData.Destroy;
begin
  inherited;
end;

Function    TNodeData.CopyTo : TNodeData;
Begin
  Result:=TNodeData.Create(Project,ProjectName,FileName,HelpFile,Options);
End;

{----------------- TProjectItemConnect --------------------}
Constructor TProjectItemConnect.CreateFrom;
Begin
  Inherited Create;
  Name       :=P.Name;
  FileName   :=P.FileName;
  ProjectName:=P.Project.FileName;
  Options    :=P.Options;
End;

Constructor TProjectItemConnect.Create(aName,aFileName,aProjectName,aHelpFile : string; aOptions : byte);
Begin
  Inherited Create;
  Name       :=aName;
  FileName   :=aFileName;
  ProjectName:=aProjectName;
  Options    :=aOptions;
End;

Function    TProjectItemConnect.GetIsFolder : boolean;
begin
  Result:=(Options and pifFolder)<>0;
end;

Procedure   TProjectItemConnect.SetIsFolder(F : boolean);
begin
  if F then Options:=Options or pifFolder
    else Options:=Options and not pifFolder;
end;
//////////////////// TProjectItem ////////////////////
Function    TProjectItem.GetIsFolder : boolean;
begin
  Result:=(Options and pifFolder)<>0;
end;

Procedure   TProjectItem.SetIsFolder(F : boolean);
begin
  if F then Options:=Options or pifFolder
    else Options:=Options and not pifFolder;
end;

Function    TProjectItem.GetProjectItem(Index : integer) : TProjectItem;
Var P : TProject;
Begin
  Result:=nil;
  With Connect[Index] do
    Begin
      P:=Project; {GetProject(ProjectName);} { TODO -oLitvinov : Для загрузки переименованных проектов }
      if Not Assigned(P) then Exit;
      Result:=P.GetItem(FileName);
      Result.Name:=Name;
    End;
End;

Function    TProjectItem.GetConnect(Index : integer) : TProjectItemConnect;
Begin
  if ValidIndexList(Index,Children) then Result:=Children.List[Index]
    else Result:=nil;
End;

Constructor TProjectItem.Create(AName,AFileName,AProjectName : string);
Begin
  Inherited Create;
  Children:=nil; CountLink:=0;
  Project:=GetProject(AProjectName);
  if Not Assigned(Project) then Abort;
  Name:=AName;
  FileName:=AFileName;
  Children:=TNList.Create;
End;

Constructor TProjectItem.CreateFirst;
Begin
  Inherited Create;
  Name:='';
  FileName:=ProjectRootName;
  Project:=nil;
  Children:=TNList.Create;
  CountLink:=0;
End;

Destructor  TProjectItem.Destroy;
Begin
  Children.Free;
  Inherited Destroy;
End;

Function    TProjectItem.ReadData(Stream : TNStream) : boolean;
Var
  I,K             : integer;
  AFileName,AName,aHelp,S : string;
//  Pos             : longint;
//  AProject        : TProject;
  V               : word;
  B               : byte;
Begin
//  Result:=False;
  V:=Stream.ReadWord;
  if V>5 then InvalidNumberVersion(5);
  Self.Name:=Stream.ReadStr;
  if V>3 then HelpFile:=Stream.ReadStr;

  CountLink:=Stream.ReadInt;
  if V>2 then Options:=Stream.ReadByte;
  Children.FreeAll;
  Stream.Read(K,SizeOf(K));
  For I:=1 to K do
    Begin
      S:=Stream.ReadStr;               // ProjectName
      AFileName:=Stream.ReadStr;       // FileName
      if V=0 then aName:='Unknown name'         // Name
		else AName:=Stream.ReadStr;
      if V>1 then B:=Stream.ReadByte   // Type
        else B:=0;
      if V>4 then aHelp:=Stream.ReadStr else aHelp:=''; // Help
      Children.Add(TProjectItemConnect.Create(AName,AFileName,S,aHelp,B));
    End;
  Result:=True;
End;

Function    TProjectItem.ReadDataOnly(Stream : TNStream) : boolean;
Var V : word;
Begin
  V:=Stream.ReadWord;
  if V>5 then InvalidNumberVersion(5);
  Self.Name:=Stream.ReadStr;
  if V>3 then HelpFile:=Stream.ReadStr;
  CountLink:=Stream.ReadInt;
  if V>2 then Options:=Stream.ReadByte;
  Children.FreeAll;
  Result:=True;
End;

Function    TProjectItem.WriteData(Stream : TNStream) : boolean;
Var
  I : integer;
Begin
  Stream.WriteWord(5);
  Stream.WriteStr(Name);
  Stream.WriteStr(HelpFile);
  Stream.WriteInt(CountLink);
  Stream.WriteByte(Options);
  Stream.Write(Children.Count,SizeOf(Children.Count));
  For I:=0 to Children.Count-1 do
    With Connect[I] do
      Begin
        Stream.WriteStr(ExtractFileName(ProjectName));
        Stream.WriteStr(FileName);
        Stream.WriteStr(Name);
		Stream.WriteByte(Options);
        Stream.WriteStr(HelpFile);
      End;
  WriteData:=True;
End;

Function    TProjectItem.InsertChild(Index : integer; Name : string; P : TProjectItem; C : pointer = nil) : boolean;
Var
  PC : TProjectItemConnect;
  S  : string;
  PName,FName,HName : string;
  Opt : integer;
  CC : TCorpus absolute C;
Begin
  Result:=False;
  { Вставим в список сыновей }
  if P<>nil then
    begin
      if Name='' then Name:=P.Name;
      PName:=P.Project.FileName;
      FName:=P.FileName;
      HName:=P.HelpFile;
      Opt  :=P.Options;
    end else
  if C<>nil then
    begin
      if Name='' then Name:=CC.Name;
      PName:=CC.Project.FileName;
      FName:=CC.FileName;
      HName:=CC.Parameters[dpHelpFile];
      Opt  :=0;
    end
  else exit;
  PC:=TProjectItemConnect.Create(Name,FName,PName,HName,Opt);
  if Index>-1 then
    Begin
      if Index>Children.Count then Children.Add(PC)
        else Children.Insert(Index,PC);
	End else Children.Add(PC);
//  if P.Project=Project then P.Link;
//  P.Save;
  { Сообщим дереву об изменении }
  S:=FileName;
  if S=ProjectRootName then S:='';
  Result:=True;
End;

(*Function    TProjectItem.InsertChild(Index : integer; Name : string; P : TProjectItem) : boolean;
Var
  PC : TProjectItemConnect;
  S  : string;
Begin
  Result:=False;
  { Вставим в список сыновей }
  if Not Assigned(P) then Exit;
  if Name='' then Name:=P.Name;
  PC:=TProjectItemConnect.Create(Name,P.FileName,P.Project.FileName,P.HelpFile,P.Options);
  if Index>-1 then
    Begin
      if Index>Children.Count then Children.Add(PC)
        else Children.Insert(Index,PC);
    End else Children.Add(PC);
//  if P.Project=Project then P.Link;
//  P.Save;
  { Сообщим дереву об изменении }
  S:=FileName;
  if S=ProjectRootName then S:='';
  Result:=True;
End;
*)
Procedure   TProjectItem.DeleteChild(P : TProjectItemConnect);
Var
  List : TStringList; { Список элементов для удаления }
  Prj  : TProject;
//  I    : integer;

  Function  ANotNeed(ItemName : string) : boolean;
  Var
    Itm : TProjectItem;
    Cnt : TProjectItemConnect;
    I   : integer;
  Begin
    Result:=True;
    Itm:=Prj.GetItem(ItemName);
    if Not Assigned(Itm) then Exit;
    try
      if Itm.Project<>Self.Project then Exit;
      { Если не нужен родитель }
      if Itm.UnLink then
        Begin
          { Не нужны и дети }
          For I:=0 to Itm.Count-1 do
            Begin
              Cnt:=Itm[I];
              if EqualFileName(ItemName,Cnt.FileName) then Continue;
              { Если общий проект }
              if EqualFileName(Cnt.ProjectName,Prj.FileName) then
                { Можно ли удалить ребенка }
                Result:=Result and ANotNeed(Cnt.FileName);
            End;
          { Если дети смогли удалится - значит и родитель тоже }
          if Result then List.Add(ItemName);
        End
      else
        { Сохраним ради LinkCount }
        Itm.Save;
    except
      on E : Exception do ErrorBox(E.Message,0);
    End;
    Itm.Free;
  End;

Begin
  if Not Assigned(P) then Exit;
{  List:=TStringList.Create;
  Prj:=Project;
  try
    if ANotNeed(P.FileName) then
      For I:=List.Count-1 downto 0 do Project.DeleteData(List[I]);
  except
    on E : Exception do ErrorBox(E.Message,0);
  End;
  List.Free;}
  Children.FreeItem(P);
End;

Function    TProjectItem.ChildByName(AFileName : string; P : TProject) : TProjectItemConnect;
Var I : integer;
Begin
  { Поиск узла-сына}
  For I:=0 to Count-1 do
    Begin
	  Result:=Connect[I];
      if (Result.FileName=AFileName) and IsEqualProject(Result.ProjectName,P.FileName) then Exit;
    End;
  Result:=nil;
End;

Function    TProjectItem.ChildByCaption(aCaption : string; IsDevice : boolean) : TProjectItem;
Var
  I : integer;
  P : TProjectItemConnect;
Begin
  { Поиск узла-сына}
  For I:=0 to Count-1 do
	Begin
	  P:=Connect[I];
	  if CompareText(P.Name,aCaption)=0 then
		if not (IsDevice and P.IsFolder) then
		  Begin
			Result:=Item[I];
			Exit;
		  End;
	End;
  Result:=nil;
End;

Procedure   TProjectItem.DeleteChildByName(AFileName : string; P : TProject);
Begin
  Project.Modified:=True;
  DeleteChild(ChildByName(AFileName,P));
End;

Procedure   TProjectItem.Link;
Begin
End;

Function    TProjectItem.UnLink;
Begin
  Result:=False;
End;

Function    TProjectItem.GetProjectName : string;
Begin
  if Assigned(Project) then
    Result:=Project.FileName else Result:='';
End;

Function    TProjectItem.Count : integer;
Begin
  Count:=Children.Count;
End;

Procedure   TProjectItem.ClearAll;
Begin
  Children.FreeAll;
End;

Procedure   TProjectItem.UnlinkAll;
Begin
//  While Count>0 do DeleteChild(Connect[0]);
End;

Function    TProjectItem.Save : boolean;
Begin
  Result:=False;
  if Project.PrepareForWrite(FileName) then
    if WriteData(Project.Stream) then
      Begin
        Project.AfterWrite;
        Result:=True;
      End;
End;
{-------------------------------- TProject -----------------------------}

Function    TWProject.GetCaption : string;
Begin
  if Name='' then Result:=FileName else Result:=Name;
End;

constructor TWProject.Create(FileName,Caption : string);
begin
  inherited Create;

  if not (Self is TProject) then FWInterProject:=True;

  Self.FileName:=FileName;
  Self.Caption:=Caption;
  if not (Self is TProject) then
    begin
      ProjectInspector.AddProject(Self);
      ListProject.Add(Self);
    end;
end;

destructor  TWProject.Destroy;
begin
  ProjectInspector.DeleteProject(FileName);
  if Editor<>nil then TObject(Editor).Free;
  inherited;
end;

function    TWProject.PrepareClose : boolean;
begin
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if Editor<>nil then
    begin
      Result:=TWInterDesktop(Editor).CanClose;
      if not Result then exit;
    end;
  {$ENDIF}
  {$ENDIF}
  FreeProject(FileName);
  Result:=True;
end;

Function  TWProject.GetReadOnly : boolean;
Begin
  Result:=GetFlag(pfReadOnly);
End;

Procedure TWProject.SetReadOnly(B : boolean);
Begin
  SetFlag(pfReadOnly,B);
  Modified:=True;
End;

Function  TProject.GetProtect : boolean;
Begin
  Result:=GetFlag(pfProtect);
End;

Procedure TProject.SetProtect(B : boolean);
Begin
  SetFlag(pfProtect,B);
  Modified:=True;
End;

Function  TProject.GetHide : boolean;
Begin
  Result:=GetFlag(pfHideScheme);
End;

Procedure TProject.SetHide(B : boolean);
Begin
  SetFlag(pfHideScheme,B);
  Modified:=True;
End;

Procedure   TProject.InsertDevice(ParentName,DeviceName,FileName,HelpFile : string; P : TProject);
Var
  DeviceItem : TProjectItem;
Begin
  if Not Assigned(P) then Exit;
  if Length(ParentName)=0 then ParentName:=ProjectRootName
    else ParentName:=SetExt(ParentName,PointExt);
  FileName  :=SetExt(FileName  ,PointExt);
  DeviceItem:=TProjectItem.Create(DeviceName,FileName,P.FileName);
  if Not Assigned(DeviceItem) then Exit;
  if P.PrepareForRead(DeviceItem.FileName) then
    if Not DeviceItem.ReadData(P.Stream) then
      Begin DeviceItem.Free; Exit; End;
  if Not AddChild(ParentName,DeviceItem,-1) then
    Begin DeviceItem.Free; Exit; End;
  ProjectInspector.InsertDevice(ParentName,DeviceName,FileName,HelpFile,Self,P,0);
End;

Procedure   TProject.DeleteDevice(ParentName,FileName : string; P : TProject);
Begin
  if Not Assigned(P) then Exit;
  if Length(ParentName)=0 then ParentName:=ProjectRootName
    else ParentName:=SetExt(ParentName,PointExt);
  FileName  :=SetExt(FileName  ,PointExt);
  DeleteChildByName(ParentName,FileName,P);
  ProjectInspector.DeleteDevice(ParentName,FileName,Self,P);
End;

Procedure   TProject.ChangeDeviceName(FileName,Name : string; P : TProject);
Var
  PI : TProjectItem;
  RC : RChangeName;
Begin
  if Not Assigned(P) then Exit;
  FileName:=SetExt(FileName,PointExt);
  PI:=GetItem(FileName);  if Not Assigned(PI) then Exit;
  PI.Name:=Name;
  if PI.Save then
    ProjectInspector.ChangeDeviceName(FileName,Name,P);
  PI.Free;
  RC.Project:=P; RC.FileName:=FileName; RC.NewName:=Name;
  SendAppMessage(cmRefreshTitle,Longint(@RC));
End;

Function    TProject.CountOfItems(const aExt : string) : integer;
var I : integer;
begin
  Result:=0;
  For I:=0 to ResFile.Index.Count-1 do
    if ExtractFileExt(TResourceItem(ResFile.Index[I]).Key)=aExt then Inc(Result);
end;

Function    TProject.GetStream : TNStream;
Begin
  Result:=ResFile.Stream;
End;

{$IFDEF EKey}
constructor TProject.Create(AFileName : string);
const F : boolean = True;
begin
  try
	if F then
	  if not RollExt(@TProject.Create_,@TProject.Destroy,5,2,2,nil) then
		raise Exception.Create('EKey not plugged/correct or port not valid');
	F:=False;
	Create_(aFileName);
  finally
  end;
end;
{$ENDIF}

constructor TProject.{$IFDEF EKey}Create_{$ELSE}Create{$ENDIF}(AFileName : string);
Var
  S      : string;
  Stream : TNStream;
  P      : TProjectItem;
  I      : integer;
  Pos    : longint;
  Mode   : word;
  {$IFDEF NewProject}
  PI     : UProject2.TProjectItem;
  {$ENDIF}
  Procedure AError;
  Begin
    raise Exception.Create(Format(Ph(pherAccessDenied),[AFileName]));
  End;
Begin
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  if AFileName='' then Exit;
    if Not ExistFile(AFileName) then
      begin
        raise Exception.Create(Format(Ph(pherFileNotFound),[AFileName]));
      end;
  inherited Create(aFileName,'');
  Params:=TDeviceParameters.Create;
  Stream:=TNStream.Create(AFileName,fmOpenRead+fmShareDenyNone);
  try
    { Проверим сигнатуру файла }
    S:=SetLenStr(S,Length(ProjectRootName),True);
	Stream.Read(S[1],Length(ProjectRootName));
    if S<>ProjectSignature then
      raise EDataFormatError.Create(aFileName);

    FileName:=AFileName;
    Flags:=Stream.ReadWord;
    Link:=1;
    Pos:=Stream.Position;
  except
    Stream.Free; raise;
  End;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  Stream.Free;
  if GetFlag(pfReadOnly) then
    Begin
      Mode:=fmOpenRead;
      TempFileName:=AFileName;
    End
  else
    Begin
      TempFileName:=TMPPath+GetFreeFileName(TempExt);
      if Not CopyFile(AFileName,TempFileName) then
		raise EAccessDenied.Create(TempFileName);
      Mode:=fmOpenReadWrite;
    End;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
  Stream:=TNStream.Create(TempFileName,Mode+fmShareDenyWrite);
  Stream.Seek(Pos,soFromBeginning);
  ResFile:=TResourceFile.Create(Stream,GetFlag(pfReadOnly));
  if Not Assigned(ResFile) then
    Begin
      AError; Fail;
	End;
  if PrepareForRead(ProjectInfo) then
	Name:=Stream.ReadStr;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}

  if PrepareForRead(ProjectCreationFlags) then
	CreationFlags := Stream.ReadInt
  else CreationFlags := 0;

  if PrepareForRead(ProjectInformation) then
    begin
      Stream.ReadInt;
	  HelpFile:=Stream.ReadStr;
    end;
  if PrepareForRead(ProjectPassword) then
    try Password:=SystemExchange(Stream.ReadStr,33,256);
    except Password:=''; End;
  if PrepareForRead(ProjectParameters) then
    try Params.AsStringInfo:=Stream.ReadStr;
    except End;
  ConvertOldAnnotation;
  if PrepareForRead(ProjectRootName) then
    Begin
      ListProject.Add(Self);
      try
        P:=GetItem(ProjectRootName);
        if Assigned(P) then
		  Begin
            ProjectInspector.AddProject(Self);
            ProjectInspector.TreeView.Items.BeginUpdate;
			try
              For I:=0 to P.Count-1 do
				ProjectInspector.InsertDevice('',P.Connect[I].Name,
                  P.Connect[I].FileName,P.Connect[I].HelpFile,Self,{GetProject(P.Connect[I].ProjectName),} Self,
                  P.Connect[I].Options);
            finally
              ProjectInspector.TreeView.Items.EndUpdate;
            End;
			if P.Count>0 then
              if CompareText(MyUpperCase(ExtractFileName(TProjectItemConnect(P.Children[0]).ProjectName)),
                MyUpperCase(ExtractFileName(FileName)))<>0 then
                  try
					if (Options.CLMode) then raise Exception.CreateFmt('Файл проекта был создан с неправильным именем %s и переименован в %s вне HLCCAD. Пересоздайте в HLCCAD файл проекта - с именем %s.',
					  [ExtractFileName(FileName),ExtractFileName(TProjectItemConnect(P.Children[0]).ProjectName), ExtractFileName(TProjectItemConnect(P.Children[0]).ProjectName)])
					else raise Exception.CreateFmt(Ph(pherIncorrectRenameProject),
                      [ExtractFileName(FileName),ExtractFileName(TProjectItemConnect(P.Children[0]).ProjectName)]);
                  except
                    on E : Exception do
					  Application.HandleException( E );
                  end;
            P.Free;

    {$IFDEF NewProject}
    PI:=UProject2.TProjectItem.Create('',Self,nil,'Root',ProjectRootName,1);
    PI.Load;
    ProjectInspector.ITreeView.AddItem(nil,PI);
    {$ENDIF}

            Exit;
		  End;
        P.Free;
      except
        ListProject.Delete(ListProject.IndexOf(Self)); raise;
      End;
    End;
  AError;
  I:=ListProject.IndexOf(Self);
  if I>=0 then ListProject.Delete(I);
  if Not ResFile.ReadOnly then EraseFile(TempFileName);
  ResFile.Free;
  {$IFDEF EKey} ekey2_unr.Empty; {$ENDIF}
End;

Destructor  TProject.Destroy;
Var F : boolean;
Begin
  ProjectInspector.DeleteProject(FileName);
  if Assigned(ResFile) then
	Begin
      try
        if not ReadOnlyFile(FileName,False) then
          if not ResFile.ReadOnly then
			if Modified then
              if not Save then
				raise EWriteError.CreateFMT(Ph(pherWriteFile),[FileName]);
      except
		on E : Exception do
          if not FGSU then Application.HandleException(E);
      End;
      F:=not ResFile.ReadOnly;
      ResFile.Free;
      if F then EraseFile(TempFileName);
    End;
  Params.Free;
  inherited Destroy;
End;

Function    TProject.Save : boolean;
Var S : string;
Begin
  Result:=False;
  if ResFile.ReadOnly then Exit;
  UpdateLinks;
  Stream.SeekFromBegin(19);
  Stream.WriteWord(Flags);
  if PrepareForWrite(ProjectInfo) then
	Begin
	  Stream.WriteStr(Name);
	  AfterWrite;
	End;
  if PrepareForWrite(ProjectCreationFlags) then
	begin
	  Stream.WriteInt(CreationFlags);
	  AfterWrite;
	end;
  if PrepareForWrite(ProjectInformation) then
	begin
	  Stream.WriteInt(0);
	  Stream.WriteStr(HelpFile);
	  AfterWrite;
	end;
  if PrepareForWrite(ProjectPassword) then
	Begin
      Stream.WriteStr(SystemExchange(Password,256,33));
      AfterWrite;
    End;
  if PrepareForWrite(ProjectParameters) then
    Begin
      Stream.WriteStr(Params.AsStringInfo);
      AfterWrite;
	End;
  S:=TMPPath+GetFreeFileName(TempExt);
  CreateFile(S);
  if ResFile.SwitchTo(TNStream.Create(S,fmOpenReadWrite+fmShareDenyWrite)) then
    Begin
      EraseFile(TempFileName);
      TempFileName:=S;               
      USystem.RenameFile(FileName,ChangeFileExt(FileName,'.~'+Copy(ExtractFileExt(FileName),2,255)));
      if CopyStreamToFile(ResFile.Stream,TempFileName,FileName) then Result:=True;
    End;
End;

Procedure   TProject.ConvertOldAnnotation;
Var
  I  : integer;
  RI : TResourceItem;
  S  : string;
  F  : boolean;
Begin
  try
    F:=True;
    S:=ExtractFileDir(FileName)+'\Help\';
	For I:=ResFile.Index.Count-1 downto 0 do
      Begin
        RI:=ResFile.Index[I];
        if ExtractFileExt(RI.Key)=AnnExt then
          Begin
            if F then
              try
                F:=False;
                MkDir(S);
              except
              end;
            if RI.Key='Project annot.ann' then
              begin
                HelpFile:=ChangeFileExt(S+ExtractFileName(FileName),'.rtf');
                AnnotateToFile(Self,'Project annot',HelpFile);
              end
			else
              AnnotateToFile(Self,RI.Key,ChangeFileExt(S+RI.Key,'.rtf'));
            ResFile.AtDelete(I);
            Modified:=True;
          End;
      End;
  except
  end;
end;

Function    TProject.PrepareForRead(AName : string) : boolean;
Begin
  PrepareForRead:=ResFile.PrepareForRead(AName);
End;

Function    TProject.PrepareForWrite(AName : string) : boolean;
Begin
  Result:=Not ReadOnly;
  if Result then
    Result:=ResFile.PrepareForWrite(AName);
  Modified:=True;
End;

Procedure   TProject.AfterWrite;
Begin
  ResFile.AfterWrite;
  Modified:=True;
End;

Function    TProject.ExistData(AFileName : string) : boolean;
Begin
  ExistData:=(ResFile.ItemByKey(AFileName)<>nil);
End;

Procedure   TProject.DeleteData(AFileName : string);
Begin
  ResFile.Delete(AFileName);
  AFileName:=DeleteExt(AFileName);
  ResFile.Delete(AFileName+PointExt);
  ResFile.Delete(AFileName+CorpusExt);
  ResFile.Delete(AFileName+SchemeExt);
  ResFile.Delete(AFileName+AnnExt);
  ResFile.Delete(AFileName+WIDExt);
  Modified:=True;
End;

Procedure   TProject.DeleteThis(aFileName : string);
Begin
  ResFile.Delete(AFileName);
  Modified:=True;
End;

Function    TProject.NewFileName : string;
Var
  S : string;
  I : integer;
Begin
  S:='              ';
  Repeat
    For I:=1 to Length(S) do
      S[I]:=Char(Byte('A')+Random(25));
    if FUserSetFileName then
      S:=InputBox('Input file name','File name',S);
  Until Not ExistData(S+PointExt);
  NewFileName:=S;
End;

Function    TProject.NewItem(aName,aFileName : string) : TProjectItem;
Begin
  Result:=TProjectItem.Create(aName,aFileName,FileName);
  try
    Result.Save;
  except
    Result.Free; raise;
  End;
  Modified:=True;
End;

Function    TProject.NewDevice(ParentName,AName : string) : string;
Var P : TProjectItem;
Begin
  Result:='';
  Result:=NewFileName+PointExt;
  if ParentName='' then ParentName:=ProjectRootName;
  P:=TProjectItem.Create(AName,Result,FileName);
//  AddChild(ParentName,P,-1);
//  P.Save;
//  Exit;
  try
    if AddChild(ParentName,P,-1) then
      Begin
        P.Save;
        if ParentName=ProjectRootName then ParentName:='';
        ProjectInspector.InsertDevice(ParentName,P.Name,P.FileName,P.HelpFile,Self,P.Project,0);
      End
    else Result:='';
  finally
    P.Free;
  End;
End;

Function    TProject.NewFolder(ParentName,aName : string; Index : integer) : string;
Var P : TProjectItem;
Begin
  Result:='';
  Result:=NewFileName+PointExt;
  if ParentName='' then ParentName:=ProjectRootName;
  P:=TProjectItem.Create(AName,Result,FileName);
  P.IsFolder:=True;
  try
    if AddChild(ParentName,P,Index) then
      Begin
        P.Save;
        if ParentName=ProjectRootName then ParentName:='';
		ProjectInspector.InsertDevice(ParentName,P.Name,P.FileName,P.HelpFile,Self,P.Project,pifFolder);
      End
    else Result:='';
  finally
    P.Free;
  End;
End;

Function    TProject.GetPointName(FileName : string) : string;
Var P : TProjectItem;
Begin
  Result:='';
  FileName:=SetExt(FileName,PointExt);
  if PrepareForRead(FileName) then
    Begin
      P:=TProjectItem.Create('',FileName,Self.FileName);
      try
        if Not P.ReadDataOnly(Stream) then
          Begin P.Free; Result:=''; Exit; End;
        Result:=P.Name;
      finally
        P.Free;
      End;
    End
  else Result:=#1;
End;

Function    TProject.ShortFileName : string;
Begin
  Result:=ExtractFileName(FileName);
End;

Function    TProject.PrepareClose : boolean;
Begin
  PrepareClose:=False;
  if SendAppMessage(cmIsOpenProjectEditor,Longint(Self))<>0 then
    if MessageDlg(Ph(phdeCloseProjectEditor),
      mtConfirmation,[mbYes,mbNo],0)=mrNo then Exit;
  if SendAppMessage(cmCloseProjectEditors,Longint(Self))<>0 then Exit;
  UpdateLinks;
  FreeProject(FileName);
  PrepareClose:=True;
End;

Function    TProject.GetItem(FileName : string) : TProjectItem;
Begin
  Result:=nil;
  if FileName='' then FileName:=ProjectRootName;
  if PrepareForRead(FileName) then
    Begin
      Result:=TProjectItem.Create('',FileName,Self.FileName);
      if Assigned(Result) then
        try
          if Not Result.ReadData(Stream) then
            Begin Result.Free; Result:=nil; Exit; End;
        except
          Result:=TProjectItem.Create('',FileName,Self.FileName);
          Result.Free; raise;
        End;
    End;
End;

Function    TProject.AddChild(ParentName : string; Child : TProjectItem; Index : integer) : boolean;
Var Parent : TProjectItem;
Begin
  Result:=False;
  Parent:=GetItem(ParentName);
  if Not Assigned(Parent) then Begin Child.Free; Exit; End;
  if Not Parent.InsertChild(Index,'',Child) then
    Begin Parent.Free; Exit; End;
  Result:=Parent.Save;
  Parent.Free;
End;

Procedure   TProject.DeleteChild(ParentName : string; Child : TProjectItem);
Var Parent : TProjectItem;
Begin
  Parent:=GetItem(ParentName);
  if Not Assigned(Parent) then Exit;
  Parent.DeleteChild(Parent.ChildByName(Child.FileName,Child.Project));
End;

Procedure   TProject.DeleteChildByName(ParentName,ChildName : string; P : TProject);
Var Parent : TProjectItem;
Begin
  if ParentName='' then ParentName:=ProjectRootName;
  Parent:=GetItem(ParentName);
  if Not Assigned(Parent) then Exit;
  try
    Parent.DeleteChildByName(ChildName,P);
    Parent.Save;
  finally
    Parent.Free;
  End;
End;

Procedure TWProject.SetFlag(AFlag : word; Enable : boolean);
Begin
  if Enable then
	Flags:=Flags or AFlag
  else
    Flags:=Flags and Not AFlag;
  Modified:=True;
End;

Function  TWProject.GetFlag(AFlag : word) : boolean;
Begin
  GetFlag:=(Flags and AFlag)=AFlag;
End;

// проверка наличия устройств с одинаковым именем
Function TProject.ChkDbl(name: string): boolean;
var
	cnt, i: integer;
	pi: TProjectItem;
begin
	pi := GetItem(ProjectRootName);
	cnt := 0;
	for i:=0 to pi.Count-1 do
	begin
		if CompareText(pi.Connect[i].Name,name)=0 then inc(cnt);
	end;
	Result := cnt > 1;
end;

Function    TProject.FindFirst(Var FullName : string) : TProjectItem;
Var SS : string;
  Function  aGetSubDir(Var S : string) : string;
  Var
	I : integer;
	F : boolean;
  Begin
	Result:=''; F:=False;
	For I:=1 to Length(S) do
	  if S[I]='\' then Begin F:=True; Break; End;
	if Not F then I:=Length(S)+1;
	Result:=Copy(S,1,I-1);
	Delete(S,1,I);
  End;
Begin
  SS:=ExtractFileExt(FullName);
  if (CompareText(SS,'.cor')=0) or (CompareText(SS,'.sch')=0) then
	begin
	  Result:=GetItem(ChangeFileExt(FullName,PointExt));
	  FullName:='';
	  exit;
	end;
  Result:=GetItem(ProjectRootName);
  if Not Assigned(Result) then Exit;
  While Length(FullName)>0 do
	Begin
	  SS:=aGetSubDir(FullName);
	  Result:=Result.ChildByCaption(SS,Length(FullName)=0);
	  if Not Assigned(Result) then Exit;
	End;
End;

Procedure   TProject.Rename(OldName,NewName : string);
Var
  I : integer;
  Item : TResourceItem;
  S    : string;

  Function aChange(S : string) : string;
  Begin
    if EqualFileName(S,OldName) then Result:=NewName
      else Result:=S;
  End;
  Procedure aCheckPoint;
  Var
    P : TProjectItem;
    I : integer;
  Begin
    P:=GetItem(Item.Key);
    try
      For I:=0 to P.Count-1 do
        With P.Connect[I] do ProjectName:=aChange(ProjectName);
      P.Save;
    finally
      P.Free;
    End;
  End;
  Procedure aCheckCorpus;
  Var
    C : TCorpus;
  Begin
    C:=TCorpus.CreateFromProject(Self,Item.Key,nil);
    try C.Save;
    finally
      C.Free;
    End;
  End;
  Procedure aCheckScheme;
  Var
    S : TScheme;
  Begin
    S:=TScheme.CreateFromProject(Self,'',Item.Key);
    try
      S.Save;
    finally
      S.Free;
    End;
  End;
Begin
  S:=Name; if Length(S)=0 then S:=ExtractFileName(FileName);
  FormCopy.Push(S);
  For I:=0 to ResFile.Index.Count-1 do
    Begin
      Item:=ResFile.Index[I];
      if Item.Key=ProjectRootName then S:=PointExt
        else S:=ExtractFileExt(Item.Key);
      if S=PointExt then aCheckPoint
{        else
      if S=CorpusExt then aCheckCorpus}
        else
      if S=SchemeExt then aCheckScheme;
    End;
  Save;
  FormCopy.Pop;
End;

Function    TWProject.GetIndexOf : integer;
begin
  Result:=ListProject.IndexOf(Self);
end;

Procedure   TWProject.SetIndexOf(I : integer);
var J : integer;
begin
  J:=ListProject.IndexOf(Self);
  ListProject.Move(J,I);
end;

{----------------------------------------------------}
function  GetProject(aFileName : string) : TProject;
var
  I : integer;
  P : TWProject;
begin
  aFileName:=MyUpperCase(ExtractFileName(aFileName));
  if aFileName=MyUpperCase(ExtractFileName(cEqualNames.A)) then
    aFileName:=MyUpperCase(ExtractFileName(cEqualNames.B));
  for I:=0 to ListProject.Count-1 do
	begin
      P:=TWProject(ListProject.Items[I]);
      if not (P is TProject) then continue;
      Result:=Pointer(P);
      if MyUpperCase(ExtractFileName(P.FileName))=aFileName then exit;
    end;
  Result:=nil;
end;

function  GetWProject(aFileName : string) : TWProject;
var
  I : integer;
begin
  aFileName:=MyUpperCase(ExtractFileName(aFileName));
  if aFileName=MyUpperCase(ExtractFileName(cEqualNames.A)) then
    aFileName:=MyUpperCase(ExtractFileName(cEqualNames.B));
  for I:=0 to ListProject.Count-1 do
    begin
      Result:=TWProject(ListProject.Items[I]);
      if (Result is TProject) then continue;
      if MyUpperCase(ExtractFileName(Result.FileName))=aFileName then exit;
    end;
  Result:=nil;
end;

function  GetAnyProject(aFileName : string) : TWProject;
var
  I : integer;
begin
  aFileName:=MyUpperCase(ExtractFileName(aFileName));
  if aFileName=MyUpperCase(ExtractFileName(cEqualNames.A)) then
    aFileName:=MyUpperCase(ExtractFileName(cEqualNames.B));
  for I:=0 to ListProject.Count-1 do
    begin
      Result:=TWProject(ListProject.Items[I]);
      if MyUpperCase(ExtractFileName(Result.FileName))=aFileName then exit;
    end;
  Result:=nil;
end;

Procedure LoadProject(AFileName : string);
Begin
  if aFileName='' then Exit;
  try
    if Assigned(GetProject(AFileName)) then Exit;
    TProject.Create(AFileName);
    {$IFDEF GSU}
    MagicSign:=123454322;
    if Not Assigned(PPP) then Inc(MagicSign) else Dec(MagicSign);
    {$ENDIF}
  except
    on E : Exception do
      if Assigned(Application.OnException) then Application.OnException(nil,E)
      else if Options.CLMode = false then Application.HandleException(E);
  End;
End;

function LoadWProject(FileName,Name : string) : TWProject;
Begin
  Result:=nil;
  if FileName='' then Exit;
  try
    Result:=GetProject(FileName);
    if Assigned(Result) then exit;
    Result:=TWProject.Create(FileName,Name);
  except
    on E : Exception do
      if Assigned(Application.OnException) then Application.OnException(nil,E)
        else Application.HandleException(E);
  End;
End;

Procedure FreeProject(AFileName : string);
Var P : TWProject;
Begin
  P:=GetAnyProject(AFileName);
  if Assigned(P) then
    ListProject.FreeItem(P);
End;

Procedure CloseProject(AFileName : string);
Var P : TWProject;
Begin
  P:=GetAnyProject(AFileName);
  if Assigned(P) then
    P.PrepareClose;
End;

Procedure ClearProjects;
Begin
  ListProject.FreeAll;
End;

Procedure InitProjectList;
Begin
  ListProject:=TNList.Create;
End;

Procedure DoneProjectList;
Begin
//!  ListProject.Free;
End;

Procedure CreateProject(FileName : string);
Var
  Stream : TNStream;
  P      : TResourceFile;
  I      : TProjectItem;
Begin
  Stream:=TNStream.Create(FileName,fmCreate);
  if Not Assigned(Stream) then Exit;
  StrOnlyToStream(Stream,ProjectSignature);
  Stream.WriteWord(0);
  P:=TResourceFile.CreateNew(Stream);
  if Assigned(P) then
    Begin
      I:=TProjectItem.CreateFirst;
      if Not Assigned(I) then Exit;
      if P.PrepareForWrite(I.FileName) then
        Begin
          if Not I.WriteData(Stream) then
            Begin
              I.Free;
              P.Free;
              EraseFile(FileName);
              Exit;
            End;
          P.AfterWrite;
        End;
      I.Free;
      P.Free;
    End
  else Stream.Free;
End;

Function  GetProjectAt(I : integer) : TProject;
Begin
  Result:=TProject(ListProject[I]);
End;

Function  GetProjectFileNameAt(I : integer) : string;
Begin
  Result:=GetProjectAt(I).FileName;
End;

Procedure RenameStop(S : TObject);
Begin
  StopRename:=True;
End;

Procedure RenameProject(ProjectName,NewName : string);
Var
  I : integer;
  P : TProject;
Begin
  cEqualNames.B:=NewName;
  cEqualNames.A:=ProjectName;
  StopRename:=False;
  FormCopy:=CreateCopyForm(True,@RenameStop);
  Application.ProcessMessages;
  try
    FormCopy.Push('Prepare...');
    For I:=0 to ListProject.Count-1 do
      Begin
        P:=ListProject[I];
        if EqualFileName(P.FileName,ProjectName) then
          P.FileName:=NewName;
        if StopRename then Exit;
        Application.ProcessMessages;
      End;
    FormCopy.Pop;
    For I:=0 to ListProject.Count-1 do
      Begin
        P:=ListProject[I];
        if not (TObject(p) is TProject) then continue;
        P.Rename(ProjectName,NewName);
        if StopRename then Exit;
        Application.ProcessMessages;
      End;
  finally
    cEqualNames.B:='';
    cEqualNames.A:='';
    FormCopy.Release; FormCopy:=nil;
  End;
End;

Function  IsEqualProject(FileName1,FileName2 : string) : boolean;
Begin
  Result:=CompareText(ExtractFileName(FileName1),ExtractFileName(FileName2))=0;
End;

Procedure   TProject.UpdateLinks;
Var
  L  : TStringList;
  Function  aFindLink(aName : string) : TProjectItem;
  Var I : integer;
  Begin
    I:=L.IndexOf(aName);
    if I<0 then Result:=nil else Result:=POinter(L.Objects[I]);
  End;
  Procedure aAddLink(aName,aFileName : string);
  Var
    I : integer;
    P : TProjectItem;
    C : TProjectItemConnect;
  Begin
    P:=aFindLink(aFileName);
    if Assigned(P) then Exit;
    P:=GetItem(aFileName);
    if Not Assigned(P) then Exit;
    P.Name:=aName;
    L.AddObject(aFileName,P);
    For I:=0 to P.Children.Count-1 do
      Begin
        C:=P.Children.Items[I];
        if IsEqualProject(FileName,C.ProjectName) then aAddLink(C.Name,C.FileName);
      End;
  End;
  Procedure aChecked;
  Var
    I  : integer;
    RI : TResourceItem;
  Begin
    For I:=ResFile.Index.Count-1 downto 0 do
      Begin
        RI:=ResFile.Index[I];
        if Copy(RI.Key,1,7)<>'Project' then
          if L.IndexOf(SetExt(RI.Key,PointExt))<0 then ResFile.AtDelete(I);
	  End;
  End;
  Procedure aFree;
  Var I : integer;
  Begin
    For I:=0 to L.Count-1 do L.Objects[I].Free;
  End;
Begin
  L:=TStringList.Create;
  try
    L.Sorted:=True;

    // Find all used items
    aAddLink('',ProjectRootName);
    // Delete all unused items
    aChecked;
    // Free items
    aFree;
  finally
    L.Free;
  End;
End;

Procedure   TProject.ConvertDEMO;
{$IFDEF LoadDEMOProjects}
{$IFNDEF SaveDEMOProjects}
Var
  I  : integer;
  RI : TResourceItem;
  S  : TScheme;
{$ENDIF}
{$ENDIF}
Begin
  {$IFDEF LoadDEMOProjects}
  {$IFNDEF SaveDEMOProjects}
  For I:=ResFile.Index.Count-1 downto 0 do
    Begin
      RI:=ResFile.Index[I];
	  if ExtractFileExt(RI.Key)=SchemeExt then
        Begin
          S:=ProjectInspector.LoadScheme(Self,'',RI.Key);
          try
			S.Save;
          finally
            S.Free;
          End;
        End;
    End;
  {$ENDIF}
  {$ENDIF}
End;

Function    TProject.FullHelpFileName(const aFileName : string; var F : boolean) : string;
begin
  Result:=UHelp.FullHelpFileName(ExtractFilePath(FileName),aFileName,MainForm.LNGName,F);
end;

procedure TProject.ItemFromFile(const ItemName, FileName: string);
var
  Stm : TFileStream;
  Buf : string;
begin
  try
    Stm:=TFileStream.Create(FileName,fmOpenRead);
    try
      SetLength(Buf,Stm.Size);
      Stm.Read(Buf[1],Stm.Size);
      if PrepareForWrite(ItemName) then
        begin
          Stream.WriteStr(Buf);
          AfterWrite;
        end;
    finally
      Stm.Free;
    end;
  except
  end;
end;

procedure TProject.ItemToFile(const ItemName, FileName: string);
var
  Stm : TFileStream;
  Buf : string;
begin
  try
    if not PrepareForRead(ItemName) then
      begin
        EraseFile(FileName);
        exit;
      end;
    Buf:=Stream.ReadStr;
    Stm:=TFileStream.Create(FileName,fmCreate);
    try
      Stm.Write(Buf[1],Length(Buf));
    finally
      Stm.Free;
    end;
  except
  end;
end;

function TProject.ItemToString(const ItemName: string): string;
var
  itm : TResourceItem;
  pos : integer;
begin
  result := '';
  pos := ResFile.Stream.Position;
  try
    itm := ResFile.ItemByKey(ItemName);
    if itm = nil then exit;
    if PrepareForRead(ItemName) then
      result := Stream.ReadStr;
  except
  end;
  ResFile.Stream.Position := pos;
end;

End.
