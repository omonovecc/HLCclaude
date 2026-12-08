unit uTree;

interface

uses
  Classes, Controls, Comctrls, Windows;

Const
  IID_ITreeItemNode   = '{B83F5AD1-682D-4E84-A777-617236AAB344}';
  IID_ITreeItem       = '{2D47A10C-265E-4CC4-BAB2-A02BBAD283CB}';
  IID_ITreeItemView   = '{F61C69CA-1A55-4BB3-B2BE-81A3B9941068}';
  IID_ITreeItemDrag   = '{DC9442C1-CC1B-40C3-BE95-2A3567BA407F}';
  IID_ITreeItemDragEx = '{F15E51F1-40A0-44A5-91EB-216347F60D6F}';
  IID_ITreeView       = '{FEE79BED-51D8-4C06-8A76-29A2C4BBF0C6}';
  IID_IInterfaceBase  = '{A27DB169-902A-42A8-8B2D-7652A309F606}';

type
  ITreeView = interface;
  ITreeItem = interface;

  IInterfaceBase = interface(IUnknown)
    [IID_IInterfaceBase]
    function ibaseGetSelf : pointer; stdcall;
    function ibaseGetLink : pointer; stdcall;
    function ibaseGetFlag(Index : integer) : boolean; stdcall;
  end;

  ITreeItemNode = interface(IUnknown)
    [IID_ITreeItemNode]
    function    itreeInsertItem(Index : integer; Item : ITreeItem) : HResult; stdcall;
    function    itreeAddItem(Item : ITreeItem) : HResult; stdcall;
    function    itreeDelete : HResult; stdcall;
  end;

  ITreeItem = interface(IUnknown)
    [IID_ITreeItem]
    function    itreeNewInstance(var TI : ITreeItem) : HResult; stdcall;
    function    itreeGetText : PChar; stdcall;
    function    itreeAllowEdit : boolean; stdcall;
    function    itreeSetText(P : PChar) : HResult; stdcall;
    function    itreeGetCount : integer; stdcall;
    function    itreeGetItem(Index : integer; var Item : ITreeItem) : HResult; stdcall;
    function    itreeDelItem(Item : ITreeItem) : HResult; stdcall;
    function    itreeSetItemNode(Node : ITreeItemNode) : HResult; stdcall;
    function    itreeDelete(Parent : ITreeItem) : HResult; stdcall;
    function    itreeStartDrag : HResult; stdcall;
  end;

  ITreeItemView = interface(IUnknown)
    [IID_ITreeItemView]
    function    itreeImageHandle(var ImageName : PChar) : HBitmap; stdcall;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; stdcall;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; stdcall;
    function    itreeHide : HResult; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; stdcall;
  end;

  ITreeItemDrag = interface(IUnknown)
    [IID_ITreeItemDrag]
    function    itreeDragOver(I: ITreeItem; X, Y: integer; State: TDragState; var Accept: Boolean) : HResult; stdcall;
    function    itreeDragDrop(I: ITreeItem; X,Y: integer) : HResult; stdcall;
    function    itreeDragOverExt(O: TObject; X,Y: integer; State: TDragState; var Accept: Boolean) : HResult; stdcall;
    function    itreeDragDropExt(O: TObject; X,Y: integer): HResult; stdcall;
  end;

  ITreeItemDragEx = interface(IUnknown)
    [IID_ITreeItemDragEx]
    procedure   itreeFinished(Target: ITreeItem; X, Y: Integer; Accepted: Boolean); stdcall;
    function    itreeGetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor; stdcall;
    function    itreeGetDragImage: HBitmap; stdcall;
  end;

  ITreeView = interface(IUnknown)
    [IID_ITreeView]
    function    itreeUpdateItem(Item : ITreeItem) : HResult; stdcall;
    function    itreeDeleteItem(Item : ITreeItem) : HResult; stdcall;
    function    itreeInsertItem(Index : integer; Owner,Item : ITreeItem) : HResult; stdcall;
    function    itreeAddItem(Owner,Item : ITreeItem) : HResult; stdcall;
    function    itreeRefreshNodeInfo(Node : ITreeItemNode) : HResult; stdcall;
  end;

implementation

end.
