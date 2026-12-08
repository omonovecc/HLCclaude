unit UMemoryOptionsTypes;

interface

Uses
  USystem;

Const
  mvVersion = 0;

  moTrace   = 1;

Type
  TCPUOptions = interface
    Function  GetVersion : integer;
    Function  Options : integer;
    Function  Params(Index : integer) : integer;
    Function  MemoryOptions(Name : PChar) : integer;
  End;

implementation

end.
