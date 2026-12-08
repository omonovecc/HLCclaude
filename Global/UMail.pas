unit UMail;

interface

Uses
  Classes, Windows, SysUtils, Math;

Type
  TMailConnect = class
  private
    FMailSlot : THandle;
  public
    Constructor Create(Address,Name : string);
    Destructor  Destroy; Override;
    Function    Read(Var Data; Size : integer) : boolean;
  End;

Procedure SendMailMessage(Address,Name : string; Var Data; Size : integer);
Function  ComputerName : string;

implementation

Function  ComputerName : string;
Var
  P : PChar;
  I : integer;
Begin
  I:=254;
  GetMem(P,255);
  try
    if GetComputerName(P,I) then Result:=P
      else Result:='';
  finally
    FreeMem(P,255);
  End;
End;

Constructor TMailConnect.Create(Address,Name : string);
Begin
  Inherited Create;
  Address:='\\'+Address+'\mailslot\'+Name;
  FMailSlot:=CreateMailslot(
      PChar(Address),
      0,                              { no maximum message size         }
      0,                              { no time-out for read operations }
      nil);                           { no security attributes          }
  if FMailSlot=INVALID_HANDLE_VALUE then
    raise Exception.Create('Error create mailslot');
End;

Function    TMailConnect.Read(Var Data; Size : integer) : boolean;
Var sMessage,I : integer;
Begin
  if Not GetMailslotInfo(FMailSlot,nil,sMessage,nil,nil) then
    raise Exception.Create('Invalid mail slot');
  Result:=sMessage>0;
  if Not Result then Exit;
  if sMessage>Size then sMessage:=Size;
  if Not ReadFile(FMailSlot,Data,sMessage,I,nil) then
    raise Exception.Create('Error read message');
  if I<>sMessage then
    raise Exception.Create('Error read message');
End;

Destructor  TMailConnect.Destroy;
Begin
  CloseHandle(FMailSlot);
  Inherited;
End;

Procedure   SendMailMessage(Address,Name : string; Var Data; Size : integer);
Var
  hFile  : THandle;
  aWrite : integer;
  P      : pointer;
Begin
  Address:='\\'+Address+'\mailslot\'+Name;
  hFile:=CreateFile(PChar(Address),
    GENERIC_WRITE,FILE_SHARE_READ,nil,
    OPEN_EXISTING,FILE_ATTRIBUTE_NORMAL,0);
  if hFile=INVALID_HANDLE_VALUE then
    raise Exception.Create('Error create message');
  try
    P:=nil;
    if Not WriteFile(hFile,Data, Size, aWrite, P) then
      raise Exception.Create('Error send message');
  finally
    CloseHandle(hFile);
  End;
End;

end.
