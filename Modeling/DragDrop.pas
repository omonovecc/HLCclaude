unit DragDrop;

interface

Uses
  Controls, Windows, SystemPlus;

Type
  TDragObjectPublic = class(TDragObject)
    Signature : string;
    Cursor    : TCursor;
    Data      : TObject;
    Delta     : TPoint;
    Constructor Create(aSignature : string; aCursor : TCursor; aData : TObject);
    Procedure   Finished(Target: TObject; X, Y: Integer; Accepted: Boolean); Override;
    Function    GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;    Override;
    Function    GetName: string;                                             Override;
    Destructor  Destroy; Override;
  End;

implementation

Uses
  UConsts;

Destructor  TDragObjectPublic.Destroy;
Begin
  if Assigned(Data) then
    if Data is TPublic then
      TPublic(Data).Detach{$IFDEF DInfo}(Self){$ENDIF};
  Inherited;
End;

Constructor TDragObjectPublic.Create;
Begin
  Inherited Create;
  Signature:=aSignature; Cursor:=aCursor; Data:=aData;
  if Assigned(Data) then
    if Data is TPublic then
      TPublic(Data).Attach{$IFDEF DInfo}(Self){$ENDIF};
End;

Procedure   TDragObjectPublic.Finished(Target: TObject; X, Y: Integer; Accepted: Boolean);
Begin
  Free;
End;

Function    TDragObjectPublic.GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;
Begin
  if Accepted then Result:=Cursor else Result:=crStop;
End;

Function    TDragObjectPublic.GetName: string;
Begin
  Result:=Signature;
End;

end.
