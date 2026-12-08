unit UMailInfo;

interface

Const
  MailName = 'HLCCAD';

  mcInfo    = 0;
  mcMessage = 1;
  mcExit    = 2;

Type
  RMailMessage = record
    DestName : string[40];
    Theme    : string[20];
    Command  : integer;
    Message  : string[100];
  End;

implementation

end.
 