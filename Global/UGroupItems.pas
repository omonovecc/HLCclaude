unit UGroupItems;

interface

Uses
  Usystem, DataSources, ContactModel, CorpusModel, MemoryWizard;

Type
  // Этот объект должен появиться в DataSources.pas
  TGroupSource = class end;

  // Группа линий контакта
  TGroupLines = class(TBase)
    FContact       : TContactModel;// Контакт
    FFrom,FTo      : integer;          // С какой линий и по какую
    Constructor Create(aContact : TContactModel; aFrom,aTo : integer);
  End;

  // Группа линий контакта
  TGroupBits = class
    FCorpus        : TCorpusModel; // Корпус
    FMemID         : integer;          // Номер памяти
    FFrom,FTo      : integer;          // С какого бита и по какой
    Constructor Create(aCorpus : TCorpusModel; aMemID,aFrom,aTo : integer);
  End;

  TSourceGroup = class
  private
    FDimension     : integer;
//    FData          : TGroupSource;
    FItems         : TNList;
  public
    Name           : string;
    property Dimension : integer read FDimension;
    property Items     : TNList  read FItems;

    Constructor Create(aName : string);
    Destructor  Destroy; override;

    Procedure   AddGroupLines(P : TGroupLines);
    Procedure   AddGroupBits (P : TGroupBits);
  End;

implementation

//////////////////// TGroupLines ////////////////////
Constructor TGroupLines.Create(aContact : TContactModel; aFrom,aTo : integer);
Begin
  Inherited Create;
  FContact:=aContact; FFrom:=aFrom; FTo:=aTo;
End;

//////////////////// TGroupBits ////////////////////
Constructor TGroupBits.Create(aCorpus : TCorpusModel; aMemID,aFrom,aTo : integer);
Begin
  Inherited Create;
  FCorpus:=aCorpus; FMemID:=aMemID; FFrom:=aFrom; FTo:=aTo;
End;

//////////////////// TSourceGroup ////////////////////
Constructor TSourceGroup.Create(aName : string);
Begin
  Inherited Create;
  Name:=aName; FDimension:=0;
  FItems:=TNList.Create;
End;

Destructor  TSourceGroup.Destroy;
Begin
  Inherited;
  FItems.Free;
//  FData
End;

Procedure   TSourceGroup.AddGroupLines(P : TGroupLines);
Begin
  FItems.Add(P);
  Inc(FDimension,P.FFrom-P.FTo);
End;

Procedure   TSourceGroup.AddGroupBits (P : TGroupBits);
Begin
  FItems.Add(P);
  Inc(FDimension,P.FFrom-P.FTo);
End;

end.
