unit UDrag;

interface

Uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Controls, Windows;

Type
  TDragObjectAuto = class(TDragObject)
  private
    FMemoryObj : TObject;
    Procedure SetMemoryObj(O : TObject);
  public
    Signature : string;
    Cursor    : TCursor;
    Data      : TObject;
    DoFree    : boolean;
    Delta     : TPoint;

    // For store old information
    MemoryRect   : TRect;
    MemoryScroll : TPoint;
    property MemoryObj  : TObject read FMemoryObj write SetMemoryObj;
    Constructor Create(aSignature : string; aCursor : TCursor; aData : TObject; aDoFree : boolean);
    Destructor  Destroy;                                                     override;
    procedure   AfterCreate;                                                 virtual;
    Procedure   Finished(Target: TObject; X, Y: Integer; Accepted: Boolean); override;
    Function    GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;    override;
    Function    GetName: string;                                             override;
  End;

implementation

Uses
  UConsts;

Destructor  TDragObjectAuto.Destroy;
Begin
  if DoFree then Data.Free;
  MemoryObj.Free;
  Inherited;
End;

Constructor TDragObjectAuto.Create;
Begin
  Inherited Create;
  Signature:=aSignature; Cursor:=aCursor; Data:=aData; DoFree:=aDoFree;
  AfterCreate;
End;

Procedure TDragObjectAuto.SetMemoryObj(O : TObject);
Begin
  FMemoryObj.Free; FMemoryObj:=O;
End;

Procedure   TDragObjectAuto.Finished(Target: TObject; X, Y: Integer; Accepted: Boolean);
Begin
  Free;
End;

procedure   TDragObjectAuto.AfterCreate;
begin
end;

Function    TDragObjectAuto.GetDragCursor(Accepted: Boolean; X, Y: Integer): TCursor;
Begin
  if Accepted then Result:=Cursor else Result:=crStop;
End;

Function    TDragObjectAuto.GetName: string;
Begin
  Result:=Signature;
End;

end.
