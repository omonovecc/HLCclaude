unit uProjectRef;

interface

const
  pitFolder =    1;
  pitMain   =    2;

type
  TPIMove = (naAdd, naAddFirst, naAddChild, naAddChildFirst, naInsert);

  IProjectItem = interface(IUnknown)
    function    iprjGetName : PChar; stdcall;
    function    iprjGetCount : integer; stdcall;
    function    iprjGetItem(idx : integer; var P : IProjectItem) : HResult; stdcall;
    function    iprjGetType : integer; stdcall;
  end;

  IProject = interface(IProjectItem)
    function    iprjLoadFromFile(FileName: PChar) : HResult; stdcall;
    function    iprjSaveToFile(FileName: PChar) : HResult; stdcall;

    function    iprjNewItem(Owner : IProjectItem; Name : PChar; var P : IProjectItem) : HResult; stdcall;
    function    iprjMove(Src,Dst : IProjectItem; Mode : TPIMove) : HResult; stdcall;
  end;

implementation

end.
