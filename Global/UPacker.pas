unit uPacker;

interface

Const
  // Errors
  perFormat =  2;

Const
  IID_IPackerItem    = '{95999E25-FC3B-4E9F-85FE-E0D74D4AF062}';
  GID_IPackerItem    : TGUID = IID_IPackerItem;
  IID_IPackerReader  = '{B78F5729-A1CB-4BC7-807A-55053620CEDE}';
  GID_IPackerReader  : TGUID = IID_IPackerReader;
  IID_IPackerWriter  = '{E4A09EC7-36C1-4152-B3EB-EBD01A04568B}';
  GID_IPackerWriter  : TGUID = IID_IPackerWriter;
  IID_IPackerFactory = '{AEF7E53A-0516-41FF-995B-E7901C52BC0F}';
  GID_IPackerFactory : TGUID = IID_IPackerFactory;

type
  IPackerReader = interface;
  IPackerWriter = interface;

  IPackerItem = interface(IUnknown)
    [IID_IPackerItem]
    function    ipackerSelf : pointer; stdcall;
    function    ipackerIsSave : boolean; stdcall;
    function    ipackerClassName : PChar; stdcall;
    function    ipackerID : PChar; stdcall;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID : PChar; var Itm : IPackerItem) : HResult; stdcall;
    function    ipackerFindItem(ClassName,ID : PChar; var Itm : IPackerItem) : HResult; stdcall;
    function    ipackerDelItem(Itm: IPackerItem) : HResult; stdcall;

    function    ipackerStore(W : IPackerWriter) : HResult; stdcall;
    function    ipackerLoad (W : IPackerReader) : HResult; stdcall;
  end;

  IPackerReader = interface(IUnknown)
    [IID_IPackerReader]
    function    LoadFromFile(FileName : PChar) : HResult; stdcall;
    function    LoadFromText(P : PChar) : HResult; stdcall;

    function    LoadObjects(Sender : IPackerItem; ClassName : PChar) : HResult; stdcall;
    function    GetStr(Name,DefValue : PChar) : PChar; stdcall;
    function    GetBln(Name : PChar; DefValue : boolean) : boolean; stdcall;
    function    GetInt(Name : PChar; DefValue : integer) : integer; stdcall;
    function    GetID : PChar; stdcall;
  end;

  IPackerWriter = interface(IUnknown)
    [IID_IPackerWriter]
    function    SaveToFile(FileName : PChar) : HResult; stdcall;
    function    SaveAsText : PChar; stdcall;

    function    StoreObject(Item : IPackerItem) : HResult; stdcall;
    function    SetStr(Name,Value : PChar) : HResult; stdcall;
    function    SetBln(Name : PChar; Value : boolean) : HResult; stdcall;
    function    SetInt(Name : PChar; Value : integer) : HResult; stdcall;
  end;

  IPackerFactory = interface(IUnknown)
    [IID_IPackerFactory]
    function    CreatePackerReader(var R : IPackerReader) : HResult; stdcall;
    function    CreatePackerWriter(var W : IPackerWriter) : HResult; stdcall;
  end;

Const
  PackerFactory : IPackerFactory = nil;

implementation

Uses
  Classes, SysUtils, Windows,
  SystemPlus, uStrs;

type
  TPackerItem = class
    Owner : TPackerItem;
    FClassName,FID : string;
    FStrs : TStrings;
    FObjs : TList;
    constructor Create(ClassName : string);
    destructor  Destroy;                                                             override;
    procedure   AddItem(O : TPackerItem);
  end;

{ TPackerItem }

constructor TPackerItem.Create;
var I : integer;
begin
  inherited Create;
  I:=Pos(':',ClassName);
  if I>1 then
    begin
      FClassName:=Copy(ClassName,1,I-1);
      FID:=Copy(ClassName,I+1,MaxInt);
    end;
  FStrs:=TStringList.Create;
  FObjs:=TList.Create;
end;

destructor  TPackerItem.Destroy;
begin
  FStrs.Free;
  FreeList(FObjs);
  inherited;
end;

procedure   TPackerItem.AddItem(O : TPackerItem);
begin
  O.Owner:=Self;
  FObjs.Add(O);
end;

Type
  TPackerReader = class(TInterfacedObject, IPackerReader)
  private
    function LoadFromList(Ss: TStrings): HResult;
  public
    MainItem, CurrItem : TPackerItem;
    constructor Create;
    destructor  Destroy; override;
    function    LoadFromFile(FileName : PChar) : HResult; stdcall;
    function    LoadFromText(P : PChar) : HResult; stdcall;
    function    LoadObjects(Sender : IPackerItem; ClassName : PChar) : HResult; stdcall;
    function    GetStr(Name,DefValue : PChar) : PChar; stdcall;
    function    GetBln(Name : PChar; DefValue : boolean) : boolean; stdcall;
    function    GetInt(Name : PChar; DefValue : integer) : integer; stdcall;
    function    GetID : PChar; stdcall;
  end;

{ TPackerReader }

function TPackerReader.LoadFromText(P: PChar): HResult;
var
  S : TStrings;
begin
  S:=TStringList.Create;
  try
    S.Text:=P;
    Result:=LoadFromList(S);
  finally
    S.Free;
  end;
end;

constructor TPackerReader.Create;
begin
  inherited Create;
  MainItem:=TPackerItem.Create('');
  CurrItem:=MainItem;
end;

destructor  TPackerReader.Destroy;
begin
  MainItem.Free;
  inherited;
end;

function    TPackerReader.LoadFromList(Ss : TStrings) : HResult;
var
  I       : integer;
  S,S1    : string;
  O,OO    : TPackerItem;
begin
  Result:=s_Ok;
  O:=MainItem;
  For I:=0 to Ss.Count-1 do
    begin
      S:=Ss[I];
      // Check keywords
      S1:=CutFirstSubStr(S);
      if CompareText(S1,'object')=0 then
        begin
          FrameStr(S);
          OO:=TPackerItem.Create(S);
          O.AddItem(OO);
          O:=OO;
        end else
      if CompareText(S1,'end')=0 then
        begin
          if O.Owner=nil then
            begin Result:=2; exit; end;
          O:=O.Owner;
        end
      else
        begin
          S:=Ss[I];
          FrameStr(S);
          O.FStrs.Add(S);
        end;
    end;
  if O.Owner<>nil then
    begin Result:=s_False; exit; end;
end;

function    TPackerReader.LoadFromFile(FileName : PChar) : HResult; stdcall;
var
  Ss      : TStrings;
begin
  Result:=0;
  try
    FreeAndNil(MainItem);
    MainItem:=TPackerItem.Create('');

    Ss:=TStringList.Create;
    try
      Ss.LoadFromFile(FileName);
      Result:=LoadFromList(Ss);
    finally
      Ss.Free;
    end;
    CurrItem:=MainItem;
  except
    if Result=0 then Result:=1;
  end;
end;

function    TPackerReader.GetStr(Name,DefValue : PChar) : PChar; stdcall;
begin
  Result:=StoreString(CurrItem.FStrs.Values[Name]);
  if Length(Result)=0 then Result:=DefValue;
end;

function    TPackerReader.GetBln(Name : PChar; DefValue : boolean) : boolean; stdcall;
var
  S : string;
begin
  S:=CurrItem.FStrs.Values[Name];
  if S='' then Result:=DefValue
    else Result:=S='1';
end;

function    TPackerReader.GetInt(Name : PChar; DefValue : integer) : integer; stdcall;
begin
  Result:=StrToIntDef(CurrItem.FStrs.Values[Name],DefValue);
end;

function    TPackerReader.LoadObjects(Sender : IPackerItem; ClassName : PChar) : HResult; stdcall;
var
  I  : integer;
  O  : TPackerItem;
  C  : TPackerItem;
  PI : IPackerItem;
begin
  Result:=0;
  try
    C:=CurrItem;
    try
      for I:=0 to C.FObjs.Count-1 do
        begin
          O:=C.FObjs.List[I];
          if (ClassName=nil) or (CompareText(O.FClassName,ClassName)=0) then
            begin
              CurrItem:=O;
              if Sender.ipackerCreateObject(Self as IPackerReader,PChar(O.FClassName),PChar(O.FID),PI)<>0 then abort;
              if PI<>nil then
                Result:=PI.ipackerLoad(Self as IPackerReader);
              if Result<>s_Ok then
                begin
                  Sender.ipackerDelItem(PI);
                  PI:=nil;
                  exit;
                end;
            end;
        end;
    finally
      CurrItem:=C;
    end;
  except
    Result:=1;
  end;
end;

function TPackerReader.GetID: PChar;
begin
  Result:=PChar(CurrItem.FID);
end;

Type
  TPackerWriter = class(TInterfacedObject,IPackerWriter)
    Strs : TStrings;
    STab  : string;
    function    SaveToFile(FileName : PChar) : HResult; stdcall;
    function    SaveAsText : PChar; stdcall;
    function    StoreObject(Item: IPackerItem) : HResult; stdcall;
    function    SetStr(Name,Value : PChar) : HResult; stdcall;
    function    SetBln(Name : PChar; Value : boolean) : HResult; stdcall;
    function    SetInt(Name : PChar; Value : integer) : HResult; stdcall;

    constructor Create;
    destructor  Destroy; override;
  end;

{ TPackerWriter }

function    TPackerWriter.SaveAsText : PChar; stdcall;
begin
  Result:=Strs.GetText;
end;

constructor TPackerWriter.Create;
begin
  inherited Create;
  Strs:=TStringList.Create;
end;

destructor  TPackerWriter.Destroy;
begin
  Strs.Free;
  inherited;
end;

function    TPackerWriter.SaveToFile(FileName : PChar) : HResult; stdcall;
begin
  try
    Strs.SaveToFile(FileName);
    Result:=0;
  except
    Result:=1;
  end;
end;

function    TPackerWriter.SetStr(Name,Value : PChar) : HResult; stdcall;
begin
  try
    Strs.Add(STab+Name+'='+Value);
    Result:=0;
  except
    Result:=1;
  end;
end;

function    TPackerWriter.SetBln(Name : PChar; Value : boolean) : HResult; stdcall;
var S : string;
begin
  S:=Char(Byte('0')+Integer(Value));
  Result:=SetStr(Name,PChar(S));
end;

function    TPackerWriter.SetInt(Name : PChar; Value : integer) : HResult; stdcall;
begin
  Result:=SetStr(Name,PChar(IntToStr(Value)));
end;

function    TPackerWriter.StoreObject(Item : IPackerItem) : HResult; stdcall;
begin
  Result:=0;
  if Item=nil then exit;
  try
    if not Item.ipackerIsSave then
      begin
        Result:=Item.ipackerStore(Self as IPackerWriter);
        exit;
      end;
    Strs.Add(STab+'object '+Item.ipackerClassName+':'+Item.ipackerID);
    STab:=STab+'  ';
    Result:=Item.ipackerStore(Self as IPackerWriter);
    Delete(STab,1,2);
    Strs.Add(STab+'end');
  except
    Result:=1;
  end;
end;

{ TPackerFactory }

type
  TPackerFactory = class(TInterfacedObject, IPackerFactory)
    function    CreatePackerReader(var R : IPackerReader) : HResult; stdcall;
    function    CreatePackerWriter(var W : IPackerWriter) : HResult; stdcall;
  end;

function    TPackerFactory.CreatePackerReader(var R : IPackerReader) : HResult;
begin
  R:=TPackerReader.Create as IPackerReader;
  Result:=0;
end;

function    TPackerFactory.CreatePackerWriter(var W : IPackerWriter) : HResult;
begin
  W:=TPackerWriter.Create as IPackerWriter;
  Result:=0;
end;

initialization
  PackerFactory:=TPackerFactory.Create;
finalization
  PackerFactory:=nil;
end.
