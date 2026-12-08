unit uTreeView;

interface

Uses
  Classes, ComCtrls, Controls, Windows, Messages, ExtCtrls, Graphics, SysUtils,
  CommCtrl, ComObj,
  uTree;

Type
  TITreeView = class(TCustomTreeView, ITreeView)
  private
    FShowList,FShowList2 : TList;
    FImageList : TImageList;
    FImageName : TStrings;
    FSImageList : TImageList;
    FSImageName : TStrings;
    FOldSelected : TTreeNode;
    OWindowProc : TWndMethod;
    FTimer      : TTimer;
    FMouse      : TPoint;
    FCnt,FTop,FBottom : integer;
    FNode        : TTreeNode;
    FEditing     : boolean;
    FEditorHandle : HWND;
    FEditorBounds : TRect;
    FCanEdit      : boolean;

{    FOnCustomDraw : TTVCustomDrawEvent;
    FOnDeletion   : TTVExpandedEvent;
    FOnDragDrop   : TDragDropEvent;
    FOnDragOver   : TDragOverEvent;
    FOnStartDrag  : TStartDragEvent;
    FOnEdited     : TTVEditedEvent;
    FOnEditing    : TTVEditingEvent;
    FOnKeydown    : TKeyEvent;}

    function itreeAddItem(Owner, Item: ITreeItem): HResult; stdcall;
    function itreeDeleteItem(Item: ITreeItem): HResult; stdcall;
    function itreeInsertItem(Index: integer; Owner,
      Item: ITreeItem): HResult; stdcall;
    function itreeUpdateItem(Item: ITreeItem): HResult; stdcall;
    function itreeRefreshNodeInfo(Node: ITreeItemNode): HResult; stdcall;

    procedure UpdateNode(Node : TTreeNode);

    procedure TreeViewDblClick(Sender : TObject);

    procedure OnTimerDrag(Sender: TObject);
    procedure TreeViewCNNotify(var Message: TMessage);
    procedure TreeViewCustomDraw(Sender: TCustomTreeView;
      const ARect: TRect; var DefaultDraw: Boolean);
    procedure TreeViewDeletion(Sender: TObject; Node: TTreeNode);
    procedure TreeViewDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure TreeViewDragOver(Sender, Source: TObject; X, Y: Integer;
      State: TDragState; var Accept: Boolean);
    procedure TreeViewEdited(Sender: TObject; Node: TTreeNode;
      var S: String);
    procedure TreeViewEditing(Sender: TObject; Node: TTreeNode;
      var AllowEdit: Boolean);
    procedure TreeViewStartDrag(Sender: TObject;
      var DragObject: TDragObject);
    procedure TreeViewMouseDown(Sender: TObject;
      Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TreeViewMouseMove(Sender: TObject;
      Shift: TShiftState; X, Y: Integer);
  public
    property EditorHandle : HWND read FEditorHandle write FEditorHandle;
    property EditorBounds : TRect read FEditorBounds write FEditorBounds;
    property Editing : boolean read FEditing;

    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function AddItem(From, Item: ITreeItem): TTreeNode;
    function AddItemFrom(From: TTreeNode; Item: ITreeItem): TTreeNode;
    function FindItem(Item: ITreeItem): TTreeNode;
    function DelItem(Item : TTreeNode) : boolean;
  published
    property Align;
    property Anchors;
    property AutoExpand;
    property BiDiMode;
    property BorderStyle;
    property BorderWidth;
    property ChangeDelay;
    property Color;
    property Ctl3D;
    property Constraints;
    property DragKind;
    property DragCursor;
    property DragMode;
    property Enabled;
    property Font;
    property HideSelection;
    property HotTrack;
//    property Images;
    property Indent;
    property ParentBiDiMode;
    property ParentColor default False;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ReadOnly;
    property RightClickSelect;
    property RowSelect;
    property ShowButtons;
    property ShowHint;
    property ShowLines;
    property ShowRoot;
    property SortType;
//    property StateImages;
    property TabOrder;
    property TabStop default True;
    property ToolTips;
    property Visible;
{    property OnAdvancedCustomDraw;
    property OnAdvancedCustomDrawItem;
    property OnChange;
    property OnChanging;
    property OnClick;
    property OnCollapsed;
    property OnCollapsing;
    property OnCompare;
    property OnContextPopup;
    property OnCustomDraw;
    property OnCustomDrawItem;
    property OnDblClick;
    property OnDeletion;
    property OnDragDrop;
    property OnDragOver;
    property OnEdited;
    property OnEditing;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnExpanding;
    property OnExpanded;
    property OnGetImageIndex;
    property OnGetSelectedIndex;}
    property OnKeyDown;
{    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnStartDock;
    property OnStartDrag;
    property Items;}
  end;

procedure Register;

implementation

{$R TITreeView.dcr}

Type
  TTreeNodeDrag = class(TDragObject)
    FItem : ITreeItem;
    constructor Create(var I : ITreeItem);
    destructor  Destroy; override;
    procedure   Finished(Target: TObject; X, Y: Integer; Accepted: Boolean); override;
  end;

constructor TTreeNodeDrag.Create(var I : ITreeItem);
begin
  inherited Create;
  FItem:=I;
end;

procedure TTreeNodeDrag.Finished(Target: TObject; X, Y: Integer; Accepted: Boolean);
begin
  Free;
end;

destructor  TTreeNodeDrag.Destroy;
begin
  FItem:=nil;
  inherited;
end;

Type
  TTreeNodeInfo = class(TInterfacedObject, ITreeItemNode, IInterfaceBase)
  private
    TI      : ITreeItem;
    TIV     : ITreeItemView;
    Node    : TTreeNode;
    function    itreeInsertItem(Index : integer; Item : ITreeItem) : HResult; stdcall;
    function    itreeAddItem(Item : ITreeItem) : HResult; stdcall;
    function    itreeDelete : HResult; stdcall;
    function    ibaseGetSelf : pointer; stdcall;
    function    ibaseGetLink : pointer; stdcall;
    function    ibaseGetFlag(Index : integer) : boolean; stdcall;
  public
    constructor Create(var TI : ITreeItem; Node : TTreeNode);
    destructor  Destroy;                                                             override;
    function    Hide : HResult;
    function    Show(Form : HWND; TV : ITreeView; R : TRect) : HResult;
    function    StartDrag(var O : TDragObject) : HResult;
    function    DragOver(O: TDragObject; X,Y: integer; State: TDragState; var Accept: Boolean) : HResult;
    function    DragDrop(O : TDragObject; X,Y: integer) : HResult;
    procedure   Clear;
    function    Delete : boolean;
    procedure   SetText;
    function    AllowEdit : boolean;
    procedure   DblClick(Sender : TObject);
  end;

constructor TTreeNodeInfo.Create(var TI : ITreeItem; Node : TTreeNode);
begin
  inherited create;
  Self.TI:=TI; Self.Node:=Node; 
  TI.itreeSetItemNode(Self);
  if TI.QueryInterface(StringToGUID(IID_ITreeItemView),TIV)<>0 then TIV:=nil;
end;

destructor  TTreeNodeInfo.Destroy;
begin
  Hide;
  if TI<>nil then
    TI.itreeSetItemNode(nil);
  TI:=nil;
  TIV:=nil;
  inherited;
end;

function    TTreeNodeInfo.AllowEdit : boolean;
begin
  Result:=TI.itreeAllowEdit;
end;

procedure   TTreeNodeInfo.DblClick(Sender : TObject);
begin
  if TI<>nil then TIV.itreeOnDblClick(TITreeView(Node.TreeView),[]);
end;

procedure   TTreeNodeInfo.SetText;
begin
  TI.itreeSetText(PChar(Node.Text));
end;

function    TTreeNodeInfo.Delete : boolean;
var
  P : ITreeItem;
begin
  if Node.Parent<>nil then
    P:=TTreeNodeInfo(Node.Parent.Data).TI
  else
    P:=nil;
  Result:=TI.itreeDelete(P)=s_Ok;
  P:=nil;
end;

procedure   TTreeNodeInfo.Clear;
begin
  Hide;
  if TI<>nil then
    TI.itreeSetItemNode(nil);
  TI:=nil;
  TIV:=nil;
end;

function    TTreeNodeInfo.itreeInsertItem(Index : integer; Item : ITreeItem) : HResult; stdcall;
var N : TTreeNode;
begin
  N:=TITreeView(Node.TreeView).AddItemFrom(Node,Item);
  N.MoveTo(Node.Item[Index],naInsert);
  Result:=S_Ok;
end;

function    TTreeNodeInfo.itreeAddItem(Item : ITreeItem) : HResult; stdcall;
begin
  TITreeView(Node.TreeView).AddItemFrom(Node,Item);
  Result:=S_Ok;
end;

function    TTreeNodeInfo.itreeDelete : HResult; stdcall;
begin
  Node.Delete;
  Result:=S_Ok;
end;

function    TTreeNodeInfo.ibaseGetSelf : pointer; stdcall;
begin
  Result:=Self;
end;

function    TTreeNodeInfo.ibaseGetFlag(Index : integer) : boolean; stdcall;
begin
  Result:=False;
end;

function    TTreeNodeInfo.Hide : HResult;
begin
  if TIV<>nil then Result:=TIV.itreeHide
    else Result:=S_Ok;
end;

function    TTreeNodeInfo.Show(Form : HWND; TV : ITreeView; R : TRect) : HResult;
begin
  Result:=S_Ok;
  if TIV=nil then exit;
  Result:=TIV.itreeShow(TV,Form,R,Node.Selected);
end;

function    TTreeNodeInfo.StartDrag(var O : TDragObject) : HResult;
begin
  Result:=TI.itreeStartDrag;
  if Result<>0 then exit;
  O:=TTreeNodeDrag.Create(TI);
  Result:=0;
end;

function    TTreeNodeInfo.DragOver(O: TDragObject; X,Y: integer; State: TDragState; var Accept: Boolean) : HResult;
var I : ITreeItemDrag;
begin
  Accept:=False;
  Result:=TI.QueryInterface(StringToGUID(IID_ITreeItemDrag),I);
  if Result<>0 then exit;
  if O is TTreeNodeDrag then
    Result:=I.itreeDragOver(TTreeNodeDrag(O).FItem,X,Y,State,Accept)
  else
    I.itreeDragOverExt(O,X,Y,State,Accept);
end;

function    TTreeNodeInfo.DragDrop(O : TDragObject; X,Y: integer) : HResult;
var I : ITreeItemDrag;
begin
  Result:=TI.QueryInterface(StringToGUID(IID_ITreeItemDrag),I);
  if Result<>0 then exit;
  if O is TTreeNodeDrag then
    Result:=I.itreeDragDrop(TTreeNodeDrag(O).FItem,X,Y)
  else
    I.itreeDragDropExt(O,X,Y);
end;

//////////////////// TITreeView ////////////////////
function    TITreeView.itreeUpdateItem(Item : ITreeItem) : HResult; stdcall;
var N : TTreeNode;
begin
  Result:=1;
  N:=FindItem(Item);
  if N=nil then exit;
  Items.BeginUpdate;
  try
    N.DeleteChildren;
    AddItemFrom(N,Item);
  finally
    Items.EndUpdate;
  end;
  Result:=0;
end;

function    TITreeView.itreeDeleteItem(Item : ITreeItem) : HResult; stdcall;
var N : TTreeNode;
begin
  Result:=1;
  N:=FindItem(Item);
  if N=nil then exit;
  N.Delete;
  Result:=0;
end;

function    TITreeView.itreeInsertItem(Index : integer; Owner,Item : ITreeItem) : HResult; stdcall;
var N : TTreeNode;
begin
  Result:=1;
  N:=FindItem(Item);
  if N=nil then exit;
  Items.BeginUpdate;
  try
    AddItem(Owner,Item);
  finally
    Items.EndUpdate;
  end;
  Result:=0;
end;

function    TITreeView.itreeAddItem(Owner,Item : ITreeItem) : HResult; stdcall;
var N : TTreeNode;
begin
  Result:=1;
  N:=FindItem(Item);
  if N=nil then exit;
  Items.BeginUpdate;
  try
    AddItem(Owner,Item);
  finally
    Items.EndUpdate;
  end;
  Result:=0;
end;

destructor  TITreeView.Destroy;
begin
  FShowList.Free;
  FShowList2.Free;
  inherited;
end;

function  TITreeView.FindItem(Item : ITreeItem) : TTreeNode;
begin
  Result:=Items.GetFirstNode;
  While Result<>nil do
    begin
       if TTreeNodeInfo(Result.Data).TI=Item then exit;
      Result:=Result.GetNext;
    end;
end;

procedure TITreeView.UpdateNode(Node : TTreeNode);
var
  I,J,SI : integer;
  HB  : HBitmap;
  B   : TBitmap;
  P   : PChar;
  D   : TTreeNodeInfo;
begin
  if Node=nil then exit;
  I:=-1; SI:=-1;
  D:=Node.Data;
  if D.TIV<>nil then
    begin
      P:=nil;
      HB:=D.TIV.itreeImageHandle(P);
      if HB<>0 then
        begin
          I:=FImageName.IndexOf(P);
          if I<0 then
            begin
              J:=FImageName.Add(P);
              B:=TBitmap.Create;
              B.Handle:=HB;
              I:=FImageList.AddMasked(B,B.Canvas.Pixels[0,0]);
              B.Free;
              FImageName.Objects[J]:=Pointer(I);
            end
          else
            I:=Integer(FImageName.Objects[I]);
        end;
      HB:=D.TIV.itreeStateImageHandle(P);
      if HB<>0 then
        begin
          SI:=FSImageName.IndexOf(P);
          if SI<0 then
            begin
              J:=FSImageName.Add(P);
              B:=TBitmap.Create;
              B.Handle:=HB;
              SI:=FSImageList.AddMasked(B,B.Canvas.Pixels[0,0]);
              B.Free;
              FSImageName.Objects[J]:=Pointer(SI);
            end
          else
            SI:=Integer(FSImageName.Objects[SI]);
        end;
    end;
  Node.StateIndex:=SI;
  Node.ImageIndex:=I;
  Node.SelectedIndex:=I;
  Node.Text:=D.TI.itreeGetText;
end;

function    TITreeView.AddItemFrom(From : TTreeNode; Item : ITreeItem) : TTreeNode;
  function aAddItem(N : TTreeNode; Item : ITreeItem) : TTreeNode;
  var
    I : integer;
    SItem : ITreeItem;
  begin
    Result:=nil;
    try
      if Item=nil then exit;
      N:=Items.AddChild(N,Item.itreeGetText);
      Result:=N;

      N.Data:=TTreeNodeInfo.Create(Item,N);
      TTreeNodeInfo(N.Data)._AddRef;
      UpdateNode(N);

      for I:=0 to Item.itreeGetCount-1 do
        begin
          Item.itreeGetItem(I,SItem);
          if SItem<>nil then aAddItem(N,SItem);
        end;
    except
      Result:=nil;
    end;
  end;
begin
  Items.BeginUpdate;
  try
    Result:=aAddItem(From,Item);
  finally
    Items.EndUpdate;
  end;
end;

function    TITreeView.AddItem(From,Item : ITreeItem) : TTreeNode;
begin
  if From<>nil then
    begin
      Result:=FindItem(From);
      if Result=nil then exit;
    end
    else Result:=nil;
  Result:=AddItemFrom(Result,Item);
end;

constructor TITreeView.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FImageList:=TImageList.Create(Self);
  FImageList.Height:=17; FImageList.Width:=17;
  FImageName:=TStringList.Create;

  FSImageList:=TImageList.Create(Self);
  FSImageList.Height:=17; FSImageList.Width:=17;
  FSImageList.Add(nil,nil);
  FSImageName:=TStringList.Create;
  FSImageName.Add('');
  
  DoubleBuffered:=True;
  DragMode:=dmAutomatic;

  _AddRef;
  FTimer:=TTimer.Create(Self);
  FTimer.Enabled:=False;
  FTimer.Interval:=100;
  FTimer.OnTimer:=OnTimerDrag;

  Images:=FImageList;
  FImageList.Height:=17;
  FImageList.Width :=17;
  FImageList.ShareImages:=True;

  StateImages:=FSImageList;
  FSImageList.Height:=17;
  FSImageList.Width :=17;
  FSImageList.ShareImages:=True;

  DoubleBuffered:=True;
  FShowList:=TList.Create;
  FShowList2:=TList.Create;

  OWindowProc:=WindowProc;
  WindowProc:=TreeViewCNNotify;

//  OnCustomDraw:=TreeViewCustomDraw;
  OnCustomDraw:=TreeViewCustomDraw;
  OnDeletion  :=TreeViewDeletion;
  OnDragDrop  :=TreeViewDragDrop;
  OnDragOver  :=TreeViewDragOver;
  OnStartDrag :=TreeViewStartDrag;
  OnEdited    :=TreeViewEdited;
  OnEditing   :=TreeViewEditing;
  OnMouseDown :=TreeViewMouseDown;
  OnDblClick  :=TreeViewDblClick;
end;

procedure TITreeView.TreeViewCustomDraw(Sender: TCustomTreeView; const ARect: TRect; var DefaultDraw: Boolean);
var
  N : TTreeNode;
  I : integer;
  P : pointer;
  R : TRect;
  ITV : ITreeView;
begin
  DefaultDraw:=True;
  N:=TopItem;
  if FOldSelected<>Selected then
    begin
      try
      if FOldSelected<>nil then
        TTreeNodeInfo(FOldSelected.Data).Hide;
      except
        ClassName;
      end;
      if Selected<>nil then
        TTreeNodeInfo(Selected.Data).Hide;
    end;
  // Show visible items
  ITV:=Self;
  try
    While N<>nil do
      begin
        I:=FShowList.IndexOf(N);
        if I>=0 then FShowList.List[I]:=nil;

        R:=N.DisplayRect(False);
        Inc(R.Top,FEditorBounds.Top);
        Inc(R.Bottom,FEditorBounds.Top);
        Inc(R.Left,FEditorBounds.Left+1);
        if FEditorBounds.Right>0 then R.Right:=FEditorBounds.Right
          else R.Right:=300;
        if TTreeNodeInfo(N.Data).Show(FEditorHandle,ITV,R)=0 then
          FShowList2.Add(N);
        N:=N.GetNextVisible;
      end;
  finally
    ITV:=nil;
  end;
  for I:=0 to FShowList.Count-1 do
    begin
      N:=FShowList.List[I];
      if N<>nil then
        TTreeNodeInfo(N.Data).Hide;
    end;
  FOldSelected:=Selected;
  FShowList.Clear;
  P:=FShowList; FShowList:=FShowList2; FShowList2:=P;
end;

procedure TITreeView.TreeViewDeletion(Sender: TObject; Node: TTreeNode);
begin
  FShowList.Remove(Node);
  if Node=FOldSelected then FOldSelected:=nil;
  With TTreeNodeInfo(Node.Data) do
    begin
      Clear;
      _Release;
    end;
end;

procedure TITreeView.TreeViewStartDrag(Sender: TObject;
  var DragObject: TDragObject);
var
  N : TTreeNode;
begin
  N:=Selected;
  if N=nil then Abort;
  if N.Data=nil then Abort;
  if TTreeNodeInfo(N.Data).StartDrag(DragObject)<>0 then Abort;
//  FTimer.Enabled:=True;
end;

procedure TITreeView.TreeViewDragOver(Sender, Source: TObject; X,
  Y: Integer; State: TDragState; var Accept: Boolean);
var
  N : TTreeNode;
begin
  if State=dsDragEnter then FTimer.Enabled:=True
    else
  if State=dsDragLeave then FTimer.Enabled:=False;
  Self.Items.GetFirstNode.Text:=IntToStr(Integer(FTimer.Enabled));
  FMouse.X:=X; FMouse.Y:=Y;
  if not (Source is TDragObject) then begin Accept:=False; exit; end;
  N:=GetNodeAt(X,Y);
  if N=nil then begin Accept:=False; exit; end;
  if N.Data=nil then begin Accept:=False; exit; end;
  if TTreeNodeInfo(N.Data).DragOver(TDragObject(Source),X,Y,State,Accept)<>0 then Accept:=False;
end;

procedure TITreeView.TreeViewDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  N : TTreeNode;
begin
  if not (Source is TDragObject) then exit;
  N:=GetNodeAt(X,Y);
  if N=nil then exit;
  if N.Data=nil then exit;
  TTreeNodeInfo(N.Data).DragDrop(TDragObject(Source),X,Y);
end;

procedure TITreeView.TreeViewEditing(Sender: TObject;
  Node: TTreeNode; var AllowEdit: Boolean);
begin
  if not FCanEdit then
    begin AllowEdit:=False; exit; end;
  AllowEdit:=TTreeNodeInfo(Node.Data).AllowEdit;
  if AllowEdit then FEditing:=True;
end;

procedure TITreeView.TreeViewCNNotify(var Message: TMessage);
begin
  OWindowProc(Message);
  if Message.Msg=48206 then
    if TWMNotify(Message).NMHdr^.code=TVN_ENDLABELEDIT then
      FEditing:=False;
end;

procedure TITreeView.TreeViewEdited(Sender: TObject; Node: TTreeNode; var S: String);
begin
  Node.Text:=S;
  TTreeNodeInfo(Node.Data).SetText;
end;

procedure TITreeView.OnTimerDrag(Sender : TObject);
var N : TTreeNode;
begin
  if FMouse.Y<20 then
    begin
      Inc(FTop);
      if FTop>0 then
        begin
          N:=TopItem.GetPrevVisible;
          if (N<>TopItem) and (N<>nil) then
            begin
              TopItem:=N;
              if TopItem=N then
                FNode:=nil;
            end;
        end;
    end else
  if FMouse.Y>ClientHeight-20 then
    begin
      Inc(FBottom);
      if FBottom>0 then
        begin
          N:=TopItem.GetNextVisible;
          if (N<>TopItem) and (N<>nil) then
            begin
              TopItem:=N;
              if TopItem=N then
                FNode:=nil;
            end;
        end;
    end
  else
    begin
      FTop:=0; FBottom:=0;
    end;

  N:=GetNodeAt(FMouse.X,FMouse.Y);
  if N=FNode then
    begin
      if FNode<>nil then
        begin
          Inc(FCnt);
          if FCnt=15 then
            begin
              N.Expanded:=not N.Expanded;
              FCnt:=0;
            end;
        end;
    end
  else
    begin
      FNode:=N;
      FCnt:=1;
    end;
end;

procedure Register;
begin
  RegisterComponents('Samples',[TITreeView]);
end;

function TITreeView.DelItem(Item: TTreeNode): boolean;
begin
  if Item=nil then Result:=False
    else Result:=TTreeNodeInfo(Item.Data).Delete;
end;

procedure TITreeView.TreeViewMouseDown(Sender: TObject;
  Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  P : pointer;
begin
  FCanEdit:=False;
  P:=GetNodeAt(X,Y);
  if P=nil then exit;
  Selected:=P;
  if Button=mbLeft then
    if ssShift in Shift then
      begin
        FCanEdit:=True;
        Selected.EditText;
      end
    else
      if Shift=[ssLeft] then
        Selected.Expanded:=not Selected.Expanded;
end;

procedure TITreeView.TreeViewMouseMove(Sender: TObject;
  Shift: TShiftState; X, Y: Integer);
const
  sShift : TShiftState = [ssLeft,ssMiddle,ssRight];
begin
  if Shift - sShift = Shift then

end;

function TITreeView.itreeRefreshNodeInfo(Node: ITreeItemNode): HResult;
var
  PI : IInterfaceBase;
  P : TTreeNodeInfo;
begin
  Result:=s_False;
  try
    PI:=Node as IInterfaceBase;
  except
    exit;
  end;
  if PI=nil then exit;
  P:=PI.ibaseGetSelf;
  if P=nil then exit;
  UpdateNode(P.Node);
  Result:=s_Ok;
end;

procedure   TITreeView.TreeViewDblClick(Sender : TObject);
begin
  if Selected=nil then exit;
  TTreeNodeInfo(Selected.Data).DblClick(Self);
  Selected.Expanded:=not Selected.Expanded;
end;

function TTreeNodeInfo.ibaseGetLink: pointer;
begin
  Result:=nil;
end;

end.
