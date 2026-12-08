unit MultiLanguage;

interface

Uses
  Messages, Phrase, ULanguage, UCMConsts;

const
  cmReloadPhrase = UCMConsts.cmReloadPhrase;

function Ph(id: integer):string;
function FromMain(Message: TMessage):boolean;

implementation

Uses
  UMain; 

function Ph(id: integer):string;
begin
  Result:=ULanguage.Ph(id);
end;

function FromMain(Message: TMessage):boolean;
begin
  Result:=Pointer(Message.LParam)=MainForm;
end;

end.
