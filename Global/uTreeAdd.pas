unit uTreeAdd;

interface

uses
  Classes, Windows, Controls, Comctrls, Stdctrls, SysUtils, Math, ExtCtrls, Buttons,
  MemoryWizard, ComObj, EditDelay,
  uTree, uPacker, uStrs;

type
  PInteger = ^integer;
  PString  = ^string;
  PInt64   = ^int64;

  TChooseFileEvent = function (Sender : ITreeItem; Data : pointer; Value : PChar) : PChar; stdcall;
  TButtonClick = function (Sender : ITreeItem; Data : pointer) : HResult; stdcall;

type
  TTreeBase = class(TBaseInterfaced, ITreeItem)
    FNameStr : string;
    FNode : ITreeItemNode;
    function    AddRef : integer;
    function    Release : integer;
    function    _RefCount : integer;
    function    itreeNewInstance(var TI : ITreeItem) : HResult; virtual; stdcall;
    function    itreeGetText : PChar; virtual; stdcall;
    function    itreeAllowEdit : boolean; virtual; stdcall;
    function    itreeSetText(P : PChar) : HResult; virtual; stdcall;
    function    itreeGetCount : integer; virtual; stdcall;
    function    itreeGetItem(Index : integer; var Item : ITreeItem) : HResult; virtual; stdcall;
    function    itreeDelItem(Item : ITreeItem) : HResult; virtual; stdcall;
    function    itreeSetItemNode(Node : ITreeItemNode) : HResult; virtual; stdcall;
    function    itreeDelete(Parent : ITreeItem) : HResult; virtual; stdcall;
    function    itreeStartDrag : HResult; virtual; stdcall;

    constructor Create(NameStr : string);
  end;

  TTreeIList = class(TInterfaceList, ITreeItem, ITreeItemView, IPackerItem)
    FNameStr,FImageStr : string;
    FNode : ITreeItemNode;
    Tag : integer;
    {$IFDEF Debug}
    procedure   AfterConstruction; override;
    procedure   BeforeDestruction; override;
    {$ENDIF}
    function    ipackerSelf : pointer; stdcall;
    function    ipackerIsSave : boolean; virtual; stdcall;
    function    ipackerClassName : PChar; virtual; stdcall;
    function    ipackerID : PChar; virtual; stdcall;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,ID : PChar; var I : IPackerItem) : HResult; virtual; stdcall;
    function    ipackerFindItem(ClassName,ID : PChar; var P : IPackerItem) : HResult; stdcall;
    function    ipackerDelItem(Itm: IPackerItem) : HResult; stdcall;
    function    ipackerStore(W : IPackerWriter) : HResult; virtual; stdcall;
    function    ipackerLoad (W : IPackerReader) : HResult; virtual; stdcall;

    function    itreeStartDrag : HResult; virtual; stdcall;
    function    itreeNewInstance(var TI : ITreeItem) : HResult; virtual; stdcall;
    function    itreeGetText : PChar; virtual; stdcall;
    function    itreeGetCount : integer; virtual; stdcall;
    function    itreeGetItem(Index : integer; var Item : ITreeItem) : HResult; virtual; stdcall;
    function    itreeSetItemNode(Node : ITreeItemNode) : HResult; virtual; stdcall;
    function    itreeDelete(Parent : ITreeItem) : HResult; virtual; stdcall;
    function    itreeDelItem(Item : ITreeItem) : HResult; virtual; stdcall;
    function    itreeSetText(P : PChar) : HResult; virtual; stdcall;
    function    itreeAllowEdit : boolean; virtual; stdcall;

    function    itreeImageHandle(var ImageName : PChar) : HBitmap; virtual; stdcall;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; virtual; stdcall;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; virtual; stdcall;
    function    itreeHide : HResult; virtual; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; virtual; stdcall;
  private
  end;

  TTreeList = class(TList, IUnknown, ITreeItem, ITreeItemView, IPackerItem)
    FNameStr,FImageStr : string;
    FRefCount: Integer;
    Tag : integer;
    FNode : ITreeItemNode;
    {$IFDEF Debug}
    procedure   AfterConstruction; override;
    procedure   BeforeDestruction; override;
    {$ENDIF}
    function    QueryInterface(const IID: TGUID; out Obj): HResult; virtual; stdcall;
    function    _AddRef: Integer; virtual; stdcall;
    function    _Release: Integer; virtual; stdcall;

    function    ipackerSelf : pointer; stdcall;
    function    ipackerIsSave : boolean; virtual; stdcall;
    function    ipackerClassName : PChar; virtual; stdcall;
    function    ipackerID : PChar; virtual; stdcall;
    function    ipackerCreateObject(Reader : IPackerReader; ClassName,FID: PChar; var P : IPackerItem) : HResult; virtual; stdcall;
    function    ipackerFindItem(ClassName,ID : PChar; var P : IPackerItem) : HResult; virtual; stdcall;
    function    ipackerDelItem(Itm : IPackerItem) : HResult; stdcall;
    function    ipackerStore(W : IPackerWriter) : HResult; virtual; stdcall;
    function    ipackerLoad (W : IPackerReader) : HResult; virtual; stdcall;

    function    itreeStartDrag : HResult; virtual; stdcall;
    function    itreeNewInstance(var TI : ITreeItem) : HResult; virtual; stdcall;
    function    itreeGetText : PChar; virtual; stdcall;
    function    itreeGetCount : integer; virtual; stdcall;
    function    itreeGetItem(Index : integer; var Item : ITreeItem) : HResult; virtual; stdcall;
    function    itreeSetItemNode(Node : ITreeItemNode) : HResult; virtual; stdcall;
    function    itreeDelete(Parent : ITreeItem) : HResult; virtual; stdcall;
    function    itreeDelItem(Item : ITreeItem) : HResult; virtual; stdcall;
    function    itreeSetText(P : PChar) : HResult; virtual; stdcall;
    function    itreeAllowEdit : boolean; virtual; stdcall;

    function    itreeImageHandle(var ImageName : PChar) : HBitmap; virtual; stdcall;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; virtual; stdcall;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; virtual; stdcall;
    function    itreeHide : HResult; virtual; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; virtual; stdcall;
  private
  end;

  TTreeItemSimple = class(TTreeBase, ITreeItemView)
  protected
    FImageStr : string;
    FControl : TWinControl;
  public
    constructor Create(NameStr,ImageStr : string);

    function    itreeNewInstance(var TI : ITreeItem) : HResult; override; stdcall;
    function    itreeImageHandle(var ImageName : PChar) : HBitmap; virtual; stdcall;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; virtual; stdcall;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; virtual; stdcall;
    function    itreeHide : HResult; virtual; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; virtual; stdcall; 
  end;

  TTreeItemString = class(TTreeItemSimple)
  protected
    FValue     : PString;
    FSaveValue : string;
    FEdit      : TEdit;
    FReadOnly  : boolean;
  public
    constructor Create(Value : PString; Name,ImageStr: string; ReadOnly  : boolean);

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;
    procedure   OnKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState); virtual;
  end;

  TTreeItemComboBox = class(TTreeItemSimple)
  protected
    FValueStr  : PString;
    FValueInt  : PInteger;
    FStrItems, FSaveValue : string;
    FSaveValueInt : integer;
    FEdit      : TComboBox;
    FFixed : boolean;
  public
    constructor CreateStr(Value : PString; StrItems,Name,ImageStr: string); 
    constructor CreateInt(Value : PInteger; StrItems,Name,ImageStr: string);

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;
    procedure   OnKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState); virtual;
  end;

  TTreeItemFileName = class(TTreeItemString)
  protected
    FOnChooseFile : TChooseFileEvent;
    FPtr : pointer;
    procedure   OnButtonClick(Sender : TObject);
  public
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    procedure   OnKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState); override;

    constructor Create(Value : PString; Name,ImageStr: string; ReadOnly  : boolean; Handler : TChooseFileEvent; Ptr : pointer);
  end;

  TTreeItemInteger = class(TTreeItemString, ITreeItemView)
  protected
    FValueStr : string;
    FValue : PInteger;
  public
    constructor Create(Value : PInteger; Name,ImageStr: string; ReadOnly  : boolean);

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;
    procedure   OnUDClickEvent(Sender: TObject; var AllowChange: Boolean; NewValue: SmallInt; Direction: TUpDownDirection);
  end;

  TTreeItemButton = class(TTreeItemSimple, ITreeItemView)
  protected
    FOnClick : TButtonClick;
    FPtr : pointer;
    procedure   OnClick(Sender : TObject);
  public
    constructor Create(Name,ImageStr: string; Handler : TButtonClick; Ptr : pointer);

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;
  end;

  TTreeItemMemo = class(TTreeItemSimple, ITreeItemView)
  protected
    FEdit    : TMemo;
    FSaveStr : string;
    FString  : PString;
  public
    procedure   OnKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState);

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;

    constructor Create(Value : PString; Name,ImageStr: string);
  end;

  TTreeItemDelay = class(TTreeItemSimple, ITreeItemView)
  protected
    FEdit    : TEditDelay;
    FSave    : int64;
    FValue   : PInt64;
  public
    procedure   OnKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState);

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;

    constructor Create(Value : PInt64; Name,ImageStr: string);
  end;

implementation

const
  E_NOINTERFACE = HResult($80004002);

{ TTreeList }
{$IFDEF Debug}
procedure   TTreeIList.AfterConstruction;
begin
  RegObj(Self);
  inherited;
end;

procedure   TTreeIList.BeforeDestruction;
begin
  UnRegObj(Self);
  inherited;
end;
{$ENDIF}

function TTreeIList.ipackerClassName: PChar;
begin
  Result:='List';
end;

function TTreeIList.ipackerCreateObject(Reader : IPackerReader; ClassName,ID: PChar; var I: IPackerItem): HResult;
begin
  Result:=s_False;
end;

function TTreeIList.ipackerLoad(W: IPackerReader): HResult;
begin
  Result:=W.LoadObjects(Self,nil);
end;

function TTreeIList.ipackerStore(W: IPackerWriter): HResult;
var
  I : integer;
  U : IPackerItem;
begin
  Result:=s_Ok;
  for I:=0 to Count-1 do
    begin
      Result:=Items[I].QueryInterface(GID_IPackerItem,U);
      if Result<>s_Ok then exit;
      W.StoreObject(U);
    end;
end;

function    TTreeIList.itreeStartDrag : HResult;
begin
  Result:=1;
end;

function    TTreeIList.itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
var
  P : TTreeIList;
  I : integer;
  T : ITreeItem;
begin
  P:=nil;
  try
    P := TTreeIList.Create;
    For I:=0 to Count-1 do
      begin
        if ITreeItem(Items[I]).itreeNewInstance(T)<>0 then abort;
        Add(T);
        T:=nil;
      end;
    TI:=P as ITreeItem;
    Result:=0;
  except
    P.Free;
    Result:=-1;
  end;
end;

function    TTreeIList.itreeGetText : PChar;
begin
  if FNameStr='' then FNameStr:=ClassName;
  Result:=PChar(FNameStr);
end;

function    TTreeIList.itreeGetCount : integer;
begin
  Result:=Count;
end;

function    TTreeIList.itreeGetItem(Index : integer; var Item : ITreeItem) : HResult;
begin
  try
    Item:=ITreeItem(Items[Index]);
    Result:=0;
  except
    Result:=1;
  end;
end;

function    TTreeIList.itreeSetItemNode(Node : ITreeItemNode) : HResult; stdcall;
begin
  FNode:=Node;
  Result:=0;
end;

function    TTreeIList.itreeDelete(Parent : ITreeItem) : HResult; stdcall;
begin
  if Parent=nil then
    begin Result:=s_False; exit; end;
  Result:=Parent.itreeDelItem(Self);
end;

function    TTreeIList.itreeDelItem(Item : ITreeItem) : HResult; stdcall;
begin
  Remove(Item);
  Result:=0;
end;

function    TTreeIList.itreeSetText(P : PChar) : HResult;
begin
  FNameStr:=P;
  Result:=S_ok;
end;

function    TTreeIList.itreeAllowEdit : boolean;
begin
  Result:=False;
end;

function    TTreeIList.itreeImageHandle(var ImageName : PChar) : HBitmap;
begin
  ImageName:=PChar(FImageStr);
  if FImageStr<>'' then Result:=LoadBitmap(HInstance,PChar(FImageStr)) else Result:=0;
end;

function    TTreeIList.itreeStateImageHandle(var ImageName : PChar) : HBitmap;
begin
  Result:=0;
end;

function    TTreeIList.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
begin
  Result:=1;
end;

function    TTreeIList.itreeHide : HResult;
begin
  Result:=0;
end;

function    TTreeIList.itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult;
begin
  Result:=s_Ok;
end;

function TTreeIList.ipackerID: PChar;
begin
  Result:=PChar(FNameStr);
end;

function TTreeIList.ipackerIsSave: boolean;
begin
  Result:=Count>0;
end;

{ TTreeList }

{$IFDEF Debug}
procedure   TTreeList.AfterConstruction;
begin
  RegObj(Self);
  inherited;
end;

procedure   TTreeList.BeforeDestruction;
begin
  UnRegObj(Self);
  inherited;
end;
{$ENDIF}

function    TTreeList.QueryInterface(const IID: TGUID; out Obj): HResult; stdcall;
begin
  if GetInterface(IID, Obj) then Result := 0 else Result := E_NOINTERFACE;
end;

function    TTreeList._AddRef: Integer; stdcall;
begin
  Result := InterlockedIncrement(FRefCount);
end;

function    TTreeList._Release: Integer; stdcall;
begin
  Result := InterlockedDecrement(FRefCount);
  if Result = 0 then Destroy;
end;

function    TTreeList.itreeStartDrag : HResult; 
begin
  Result:=1;
end;

function    TTreeList.itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
var
  L : TTreeList;
  I : integer;
  P : TObject;
begin
  L:=nil;
  try
    L:=Pointer(NewInstance);
    L.Create;
    For I:=0 to Count-1 do
      begin
        P:=TObject(Items[I]).NewInstance;
        if P=nil then abort;
        L.Add(P);
      end;
    TI:=L;
    if TI=nil then abort;
    Result:=0;
  except
    L.Free;
    Result:=-1;
  end;
end;

function    TTreeList.itreeGetText : PChar;
begin
  if FNameStr='' then FNameStr:=ClassName;
  Result:=PChar(FNameStr);
end;

function    TTreeList.itreeGetCount : integer; 
begin
  Result:=Count;
end;

function    TTreeList.itreeGetItem(Index : integer; var Item : ITreeItem) : HResult;
begin
  if TObject(Items[Index]).GetInterface(StringToGUID(IID_ITreeItem),Item) then Result:=0
    else Result:=E_NOINTERFACE;
end;

function    TTreeList.itreeDelete(Parent : ITreeItem) : HResult; stdcall;
begin
  if Parent=nil then
    begin Result:=1; exit; end;
  Result:=Parent.itreeDelItem(Self);
end;

function    TTreeList.itreeDelItem(Item : ITreeItem) : HResult; stdcall;
begin
  Result:=1;
end;

function    TTreeList.itreeSetText(P : PChar) : HResult;
begin
  FNameStr:=P;
  Result:=S_ok;
end;

function    TTreeList.itreeSetItemNode(Node : ITreeItemNode) : HResult; stdcall;
begin
  FNode:=Node;
  Result:=0;
end;

function    TTreeList.itreeAllowEdit : boolean;
begin
  Result:=False;
end;

function    TTreeList.itreeImageHandle(var ImageName : PChar) : HBitmap;
begin
  ImageName:=PChar(FImageStr);
  if FImageStr<>'' then Result:=LoadBitmap(HInstance,PChar(FImageStr)) else Result:=0;
end;

function    TTreeList.itreeStateImageHandle(var ImageName : PChar) : HBitmap;
begin
  Result:=0;
end;

function    TTreeList.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
begin
  Result:=1;
end;

function    TTreeList.itreeHide : HResult;
begin
  Result:=0;
end;

function    TTreeList.itreeOnDblClick(View : ITreeView; ViewShift : TShiftState): HResult;
begin
  Result:=s_Ok;
end;

{ TTreeItemSimple }

constructor TTreeItemSimple.Create(NameStr,ImageStr : string);
begin
  inherited Create(NameStr);
  FImageStr:=ImageStr;
end;

function    TTreeItemSimple.itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
var P : TTreeItemSimple;
begin
  try
    P:=TTreeItemSimple(NewInstance);
    P.Create(FNameStr,FImageStr);
    TI:=P as ITreeItem;
    if TI=nil then abort;
    Result:=0;
  except
    Result:=-1;
  end;
end;

function TTreeItemSimple.itreeImageHandle(var ImageName: PChar): HBitmap;
begin
  ImageName:=PChar(FImageStr);
  if FImageStr<>'' then Result:=LoadBitmap(HInstance,PChar(FImageStr)) else Result:=0;
end;

function TTreeItemSimple.itreeStateImageHandle(var ImageName: PChar): HBitmap;
begin
  Result:=0;
end;

function    TTreeItemSimple.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
begin
  Result:=1;
end;

function    TTreeItemSimple.itreeHide : HResult;
begin
  FreeAndNil(FControl);
  Result:=0;
end;

function TTreeItemSimple.itreeOnDblClick(View : ITreeView; ViewShift : TShiftState): HResult;
begin
  Result:=s_Ok;
end;

{ TTreeItemString }

constructor TTreeItemString.Create(Value: PString; Name,ImageStr: string; ReadOnly  : boolean);
begin
  inherited Create(Name,ImageStr);
  FValue:=Value; FReadOnly:=ReadOnly;
end;

procedure   TTreeItemString.OnKeyEvent(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key=27 then
    begin
      Key:=0;
      FEdit.Text:=FSaveValue;
    end;
end;

function    TTreeItemString.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
begin
  inherited itreeShow(View,H,R,CanEdit);
  Result:=0;
  if FControl=nil then
    begin
      FControl:=TWinControl.Create(nil);
      FControl.ParentWindow:=H;
      FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);

      if CanEdit and not FReadOnly then
        begin
          FSaveValue:=FValue^;
          FEdit:=TEdit.Create(FControl);
          With FEdit do
            begin
              Parent:=FControl;
              Align:=alClient;
              Ctl3D:=True;
              Text:=FValue^;
              OnKeydown:=Self.OnKeyEvent;
            end;
        end
      else
        begin
          With TLabel.Create(FControl) do
            begin
              Parent:=FControl;
              Align:=alClient;
              Layout:=tlCenter;
              Caption:=FValue^;
            end;
        end;
    end else
  FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
end;

function    TTreeItemString.itreeHide : HResult;
begin
  if FEdit<>nil then
    FValue^:=FEdit.Text;
  Result:=inherited itreeHide;
  FEdit:=nil;
end;

{ TTreeItemInteger }

constructor TTreeItemInteger.Create(Value: PInteger; Name,ImageStr: string; ReadOnly : boolean);
begin
  inherited Create(@FValueStr,Name,ImageStr,ReadOnly);
  FValue:=Value;
  FValueStr:=IntToStr(FValue^);
end;

procedure   TTreeItemInteger.OnUDClickEvent(Sender: TObject; var AllowChange: Boolean; NewValue: SmallInt; Direction: TUpDownDirection);
begin
  AllowChange:=False;
  case Direction of
    updUp : FEdit.Text:=IntToStr(StrToIntDef(FEdit.Text,0)+1);
    updDown : FEdit.Text:=IntToStr(Max(1,StrToIntDef(FEdit.Text,0)-1));
  end;
end;

function    TTreeItemInteger.itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult;
var
  F     : boolean;
begin
  F:=FControl=nil;
  Result:=inherited itreeShow(View,H,R,CanEdit);
  if (FEdit<>nil) and F and CanEdit and (FControl<>nil) and (Result=0) then
    begin
      FEdit.MaxLength:=250;
      With TUpDown.Create(FControl) do
        begin
          Parent:=FControl;
          Left:=200;
          Width:=12;
          Align:=alRight;
          Max:=100;
          Position:=50;
          OnChangingEx:=OnUDClickEvent;
        end;
    end;
end;

function    TTreeItemInteger.itreeHide : HResult;
begin
  inherited itreeHide;
  if not FReadOnly then
    FValue^:=StrToIntDef(FValueStr,0);
  Result:=0;
end;

{ TTreeItemFileName }

procedure TTreeItemFileName.OnButtonClick(Sender: TObject);
begin
  if @FOnChooseFile<>nil then
    FEdit.Text:=FOnChooseFile(Self,PChar(FEdit.Text),FPtr);
end;

constructor TTreeItemFileName.Create(Value: PString; Name,
  ImageStr: string; ReadOnly: boolean; Handler: TChooseFileEvent; Ptr : pointer);
begin
  inherited Create(Value,Name,ImageStr,ReadOnly);
  FOnChooseFile:=Handler;
  FPtr:=Ptr;
end;

function TTreeItemFileName.itreeShow(View: ITreeView; H: integer;
  var R: TRect; CanEdit: boolean): HResult;
var
  B : TSpeedButton;
  F : boolean;
begin
  F:=FControl=nil;
  Result:=inherited itreeShow(View,H,R,CanEdit);
  if F and (FControl<>nil) and CanEdit then
    begin
      B:=TSpeedButton.Create(FControl);
      With B do
        begin
          Parent:=FControl;
          Align:=alRight;
          Width:=R.Bottom-R.Top;
          try Glyph.LoadFromResourceName(HInstance,'CHOOSEFILE');
          except end;
          OnClick:=OnButtonClick;
        end;
    end;
end;

procedure TTreeItemFileName.OnKeyEvent(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  inherited;
  if (Key=vk_Down) and (ssAlt in Shift) then
    OnButtonClick(Self);
end;

{ TTreeBase }

function TTreeBase.AddRef: integer;
begin
  Result:=_AddRef;
end;

constructor TTreeBase.Create(NameStr: string);
begin
  inherited Create;
  FNameStr:=NameStr;
end;

function TTreeBase.itreeAllowEdit: boolean;
begin
  Result:=False;
end;

function TTreeBase.itreeDelete(Parent: ITreeItem): HResult;
begin
  if Parent=nil then Result:=1
    else Result:=Parent.itreeDelItem(Self);
end;

function TTreeBase.itreeDelItem(Item: ITreeItem): HResult;
begin
  Result:=s_False;
end;

function TTreeBase.itreeGetCount: integer;
begin
  Result:=0;
end;

function TTreeBase.itreeGetItem(Index: integer; var Item: ITreeItem): HResult;
begin
  Result:=s_False;
end;

function TTreeBase.itreeGetText: PChar;
begin
  Result:=PChar(FNameStr);
end;

function TTreeBase.itreeNewInstance(var TI: ITreeItem): HResult;
begin
  Result:=s_False;
end;

function TTreeBase.itreeSetItemNode(Node: ITreeItemNode): HResult;
begin
  FNode:=Node;
  Result:=s_Ok;
end;

function TTreeBase.itreeSetText(P: PChar): HResult;
begin
  FNameStr:=P;
  Result:=S_ok;
end;

function TTreeBase.itreeStartDrag: HResult;
begin
  Result:=s_False;
end;

function  TTreeBase.Release : integer;
begin
  Result:=_Release;
end;

function TTreeBase._RefCount: integer;
begin
  Result:=RefCount;
end;

{ TTreeItemComboBox }

constructor TTreeItemComboBox.CreateStr(Value: PString; StrItems, Name,
  ImageStr: string);
begin
  inherited Create(Name,ImageStr);
  FValueStr:=Value; FStrItems:=StrItems;
end;

constructor TTreeItemComboBox.CreateInt(Value: PInteger; StrItems, Name,
  ImageStr: string);
begin
  inherited Create(Name,ImageStr);
  FValueInt:=Value; FStrItems:=StrItems;
end;

function TTreeItemComboBox.itreeHide: HResult;
begin
  if FEdit<>nil then
    if FValueStr<>nil then FValueStr^:=FEdit.Text
      else
    if FValueInt<>nil then FValueInt^:=FEdit.ItemIndex;
  Result:=inherited itreeHide;
  FEdit:=nil;
end;

function TTreeItemComboBox.itreeShow(View: ITreeView; H: integer;
  var R: TRect; CanEdit: boolean): HResult;
var
  Panel : TPanel;
  Strs  : TStringList;
begin
  inherited itreeShow(View,H,R,CanEdit);
  Result:=0;
  if FControl=nil then
    begin
      Panel:=TPanel.Create(nil);
      Panel.ParentWindow:=H;
      FControl:=Panel;
      FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
      Panel.BevelInner:=bvNone;
      Panel.BevelOuter:=bvNone;

      if CanEdit then
        begin
          if FValueStr<>nil then
            FSaveValue:=FValueStr^
          else
            FSaveValueInt:=FValueInt^;
          FEdit:=TComboBox.Create(Panel);
          With FEdit do
            begin
              Parent:=Panel;
              Align:=alClient;
              Ctl3D:=False;
              Items.Text:=FStrItems;
              if FValueStr=nil then
                begin
                  Style:=csDropDownList;
                  ItemIndex:=FValueInt^;
                end
              else
                begin
                  Style:=csDropDown;
                  Text:=FValueStr^;
                end;
              OnKeydown:=Self.OnKeyEvent;
            end;
        end
      else
        begin
          With TLabel.Create(Panel) do
            begin
              Parent:=Panel;
              Align:=alClient;
              Layout:=tlCenter;
              if FValueStr<>nil then
                Caption:=FValueStr^
              else
                begin
                  Strs:=TStringList.Create;
                  try
                    Strs.Text:=FStrItems;
                    try
                      if FValueInt^>=0 then
                        Caption:=Strs[FValueInt^];
                    except Caption:='' end;
                  finally
                    Strs.Free;
                  end;
                end;
            end;
        end;
    end else
  FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
end;

procedure TTreeItemComboBox.OnKeyEvent(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=27 then
    begin
      Key:=0;
      if FValueStr<>nil then
        FEdit.Text:=FSaveValue
      else
        FEdit.ItemIndex:=FSaveValueInt;
    end;
end;

{ TTreeItemButton }

constructor TTreeItemButton.Create(Name, ImageStr: string;
  Handler: TButtonClick; Ptr: pointer);
begin
  inherited Create(Name,ImageStr);
  FPtr:=Ptr; FOnClick:=Handler;
end;

function TTreeItemButton.itreeHide: HResult;
begin
  FreeAndNil(FControl);
  Result:=s_Ok;
end;

function TTreeItemButton.itreeShow(View: ITreeView; H: integer;
  var R: TRect; CanEdit: boolean): HResult;
var
  B : TButton;
begin
  Result:=0;
  if FControl=nil then
    begin
      FControl:=TWinControl.Create(nil);
      FControl.ParentWindow:=H;
      FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);

      if CanEdit then
        begin
          B:=TButton.Create(FControl);
          With B do
            begin
              Parent:=FControl;
              Align:=alClient;
              Caption:='';
              OnClick:=Self.OnClick;
            end;
        end;
    end else
  FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
end;

procedure TTreeItemButton.OnClick(Sender: TObject);
begin
  if Assigned(FOnClick) then FOnClick(Self,FPtr);
end;

{ TTreeItemMemo }

constructor TTreeItemMemo.Create(Value: PString; Name, ImageStr: string);
begin
  inherited Create(Name,ImageStr);
  FString:=Value;
end;

function TTreeItemMemo.itreeHide: HResult;
begin
  if FEdit<>nil then
    FString^:=FEdit.Lines.Text;
  Result:=inherited itreeHide;
end;

function TTreeItemMemo.itreeShow(View: ITreeView; H: integer; var R: TRect;
  CanEdit: boolean): HResult;
begin
  inherited itreeShow(View,H,R,CanEdit);
  Result:=0;
  if FControl=nil then
    begin
      FControl:=TWinControl.Create(nil);
      FControl.ParentWindow:=H;
      FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);

      if CanEdit then
        begin
          FSaveStr:=FString^;
          FEdit:=TMemo.Create(FControl);
          With FEdit do
            begin
              Parent:=FControl;
              Align:=alClient;
              Ctl3D:=True;
              Lines.Text:=FString^;
              OnKeydown:=Self.OnKeyEvent;
            end;
        end
      else
        begin
          With TLabel.Create(FControl) do
            begin
              Parent:=FControl;
              Align:=alClient;
              Layout:=tlTop;
              Caption:=FString^;
            end;
        end;
    end else
  FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
end;

procedure TTreeItemMemo.OnKeyEvent(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=27 then
    begin
      Key:=0;
      FEdit.Lines.Text:=FSaveStr;
    end;
end;

{ TTreeItemDelay }

constructor TTreeItemDelay.Create(Value: PInt64; Name, ImageStr: string);
begin
  inherited Create(Name,ImageStr);
  FValue:=Value; 
end;

function TTreeItemDelay.itreeHide: HResult;
begin
  if FEdit<>nil then
    FValue^:=Trunc(FEdit.Delay); 
  FreeAndNil(FControl);
  Result:=s_Ok;
end;

function TTreeItemDelay.itreeShow(View: ITreeView; H: integer;
  var R: TRect; CanEdit: boolean): HResult;
begin
  inherited itreeShow(View,H,R,CanEdit);
  Result:=0;
  if FControl=nil then
    begin
      FControl:=TWinControl.Create(nil);
      FControl.ParentWindow:=H;
      FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);

      if CanEdit then
        begin
          FSave:=FValue^;
          FEdit:=TEditDelay.Create(FControl);
          With FEdit do
            begin
              Parent:=FControl;
              Align:=alClient;
              Ctl3D:=True;
              Loaded;
              DelayFull:=FValue^;
              OnKeydown:=Self.OnKeyEvent;
            end;
        end
      else
        begin
          With TLabel.Create(FControl) do
            begin
              Parent:=FControl;
              Align:=alClient;
              Layout:=tlCenter;
              Caption:=DelayToStrDelayPoint(FValue^,True);
            end;
        end;
    end else
  FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
end;

procedure TTreeItemDelay.OnKeyEvent(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=27 then
    begin
      Key:=0;
      FEdit.Delay:=FSave;
    end;
end;

function TTreeList.ipackerClassName: PChar;
begin
  Result:='List';
end;

function TTreeList.ipackerCreateObject(Reader : IPackerReader; ClassName,FID: PChar; var P: IPackerItem): HResult;
begin
  Result:=s_False; 
end;

function TTreeList.ipackerLoad(W: IPackerReader): HResult;
var I : integer;
begin
  Result:=s_False;
  for I:=0 to Count-1 do
end;

function TTreeList.ipackerStore(W: IPackerWriter): HResult;
var
  I : integer;
  U : IPackerItem;
begin
  Result:=s_Ok;
  for I:=0 to Count-1 do
    begin
      if not TObject(Items[I]).GetInterface(GID_IPackerItem,U) then
        begin Result:=s_False; exit; end;
      Result:=W.StoreObject(U);
      if Result<>s_Ok then exit;
    end;
end;

function TTreeIList.ipackerFindItem(ClassName,ID: PChar; var P: IPackerItem): HResult;
var I : integer;
begin
  Result:=s_Ok;
  for I:=0 to Count-1 do
    begin
      if Items[I].QueryInterface(GID_IPackerItem,P)<>s_Ok then Continue;
      if P<>nil then
        if CompareText(P.ipackerClassName,ClassName)=0 then
          if CompareText(P.ipackerID,ID)=0 then exit;
    end;
  P:=nil; 
end;

function TTreeList.ipackerFindItem(ClassName,ID: PChar; var P: IPackerItem): HResult;
var
  I : integer;
begin
  P:=nil; Result:=s_Ok;
  for I:=0 to Count-1 do
    begin
      if not TObject(Items[I]).GetInterface(GID_IPackerItem,P) then continue;
      if P<>nil then
        if StrComp(P.ipackerClassName,ClassName)=0 then
          if StrComp(P.ipackerID,ID)=0 then exit;
    end;
  P:=nil;
end;

function TTreeList.ipackerID: PChar;
begin
  Result:=PChar(FNameStr);
end;

function TTreeList.ipackerIsSave: boolean;
begin
  Result:=Count>0;
end;

function TTreeIList.ipackerSelf: pointer;
begin
  Result:=Self;
end;

function TTreeIList.ipackerDelItem(Itm: IPackerItem): HResult;
begin
  Remove(Itm);
  Result:=s_Ok;
end;

function TTreeList.ipackerSelf: pointer;
begin
  Result:=Self;
end;

function TTreeList.ipackerDelItem(Itm: IPackerItem): HResult;
begin
  Remove(Itm.ipackerSelf);
  Result:=s_Ok;
end;

end.
