unit uInterfaces;

interface

type
  IString = interface(IUnknown)
    function  GetLength : integer; stdcall;
    function  IsEmpty : boolean; stdcall;
    function  GetValue : PChar; stdcall;
    procedure SetValue(P : PChar); stdcall;
  end;

implementation

end.
