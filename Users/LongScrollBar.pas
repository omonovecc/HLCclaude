unit LongScrollBar;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TLongScrollBar = class(TScrollBar)
  private
    FLongMax,FLongMin,FLongPosition : Comp;
    Procedure DoScroll(var Message: TWMScroll);
    Procedure CNHScroll(var Message: TWMHScroll); message CN_HSCROLL;
    Procedure CNVScroll(var Message: TWMVScroll); message CN_VSCROLL;
  protected
  public
    Procedure   SetLongParams(aPosition, aMin, aMax: Comp);
  published
    property LongMin      : Comp read FLongMin;
    property LongMax      : Comp read FLongMax;
    property LongPosition : Comp read FLongPosition;
  end;

procedure Register;

implementation

{ TLongScrollBar }
//Uses SystemPlus;

Procedure   TLongScrollBar.SetLongParams(aPosition, aMin, aMax: Comp);
Begin
  if aMax<aMin then aMax:=aMin;
  FLongMin:=aMin;
  FLongMax:=aMax;
  FLongPosition:=aPosition;

  Min:=0;
  Max:=1024;
  SmallChange:=1;
  LargeChange:=16;
  aMin:=FLongMax-FLongMin;
  if aMin=0 then Position:=0
    else Position:=Trunc(((FLongPosition-FLongMin)/(FLongMax-FLongMin))*1024);
End;

Procedure TLongScrollBar.DoScroll(var Message: TWMScroll);
var
  NewPos     : Comp;
  ScrollInfo : TScrollInfo;
Begin
  With Message do
  Begin
    NewPos := FLongPosition;
    case TScrollCode(ScrollCode) of
      scLineUp   : NewPos:=NewPos-SmallChange;
      scLineDown : NewPos:=NewPos+SmallChange;
      scPageUp   : NewPos:=NewPos-LargeChange;
      scPageDown : NewPos:=NewPos+LargeChange;
      scPosition, scTrack:
        With ScrollInfo do
          Begin
            cbSize:=SizeOf(ScrollInfo);
            fMask :=SIF_ALL;
            GetScrollInfo(Handle, SB_CTL, ScrollInfo);
            NewPos:=Trunc((FLongMin+ScrollInfo.nTrackPos*(FLongMax-FLongMin)/(Max-Min)));
          End;
      scTop      : NewPos := FLongMin;
      scBottom   : NewPos := FLongMax;
    end;
    if NewPos < FLongMin then NewPos:=FLongMin;
    if NewPos > FLongMax then NewPos:=FLongMax;
    FLongPosition:=NewPos;
    if Assigned(OnChange) then OnChange(Self);
  End;
End;

procedure TLongScrollBar.CNHScroll(var Message: TWMHScroll);
begin
  DoScroll(Message);
  Inherited;
end;

procedure TLongScrollBar.CNVScroll(var Message: TWMVScroll);
begin
  DoScroll(Message);
  Inherited;
end;

Procedure Register;
Begin
  RegisterComponents('HLCCAD', [TLongScrollBar]);
End;

end.
