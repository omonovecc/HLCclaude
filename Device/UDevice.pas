unit UDevice;

interface

Uses
  UScheme, UCorpus, Windows, SystemPlus,
  {$IFNDEF NoUndo}
  UEditHistory,
  {$ENDIF}
  UMessageView, MemoryWizard;

Type
  TDevice = class(TBase)
  private
    FScheme : TScheme;
    Procedure SetScheme(S : TScheme);
  public
    PScheme : TScheme;    { Схема-владелец корпуса                       }
    MCorpus : TCorpus;    { Основной корпус                              }
    Corpus  : TCorpus;    { Корпус из схемы                              }

    IsMain     : boolean; { В редакторе корпуса основной, иначе из схемы }
    CIndex     : integer; { Номер корпуса из схемы в редакторе корпуса   }
    Regime     : integer; { Режим редактора схемы                        }
    BlockRect  : TRect;   { Границы выделенного блока                    }
    ActivePage : integer; { Номер активной страницы                      }

    ScrollPos  : TPoint;  { Положение полос скроллинга                   }

    MessageView : TMessageView;
    {$IFNDEF NoUndo}
    EditHistory : TEditHistory;
    {$ENDIF}

    property Scheme : TScheme read FScheme write SetScheme; { Схема      }

    Function ParentName : string;

    Constructor Create;
    Destructor  Destroy; Override;

    {$IFNDEF NoUndo}
    Procedure   AddToHistory(Index : integer; Itm : TEHItem);
    Procedure   PasteToHistory(Index : integer; Itm : TEHItem);
    Procedure   ClearHistory;
    {$ENDIF}
  End;

implementation

Function TDevice.ParentName : string;
Begin
  if Assigned(PScheme) then Result:=PScheme.FileName
    else Result:='';
End;

Procedure TDevice.SetScheme(S : TScheme);
Begin
  FScheme:=S;
  {$IFNDEF NoUndo}
  EditHistory.Scheme:=S;
  {$ENDIF}
End;

Constructor TDevice.Create;
Begin
  Inherited Create;
  {$IFNDEF NoUndo}
  EditHistory:=TEditHistory.Create(nil);
  {$ENDIF}
  CIndex:=-1;
  ActivePage:=1;
End;

Destructor TDevice.Destroy;
Begin
  if Not Assigned(PScheme) then MCorpus.Free;
  PScheme.Free;
  Corpus.Free;
  Scheme.Free;
  MessageView.Free;
  {$IFNDEF NoUndo}
  EditHistory.Free;
  {$ENDIF}
  Inherited;
End;

{$IFNDEF NoUndo}
Procedure   TDevice.AddToHistory(Index : integer; Itm : TEHItem);
Begin
  EditHistory.Insert(Index,Itm);
End;

Procedure   TDevice.PasteToHistory(Index : integer; Itm : TEHItem);
Begin
  EditHistory.Add(Index,Itm);
End;

Procedure   TDevice.ClearHistory;
Begin
  EditHistory.Clear;
End;
{$ENDIF}

end.
