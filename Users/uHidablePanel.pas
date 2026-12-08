unit uHidablePanel;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, Buttons;

type
  THidablePanel = class(TCustomPanel)
  private
    function GetMinimized: boolean;
    procedure SetMinimized(const Value: boolean);
  protected
    fHideButton : TSpeedButton;
    fOnHide, fOnShow, fOnChangeVisible : TNotifyEvent;
    function GetAlign: TAlign;
    procedure SetAlign(Value: TAlign);
    procedure EventHideButtonClick(Sender : TObject);
  public
    property DockManager;
    constructor Create(AOwner: TComponent); override;
  published
    property Minimized : boolean read GetMinimized write SetMinimized;
    property Align : TAlign read GetAlign write SetAlign;
    property Alignment;
    property Anchors;
    property AutoSize;
    property BevelInner;
    property BevelOuter;
    property BevelWidth;
    property BiDiMode;
    property BorderWidth;
    property BorderStyle;
    property Caption;
    property Color;
    property Constraints;
    property Ctl3D;
    property UseDockManager default True;
    property DockSite;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property FullRepaint;
    property Font;
    property Locked;
    property ParentBiDiMode;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnCanResize;
    property OnClick;
    property OnConstrainedResize;
    property OnContextPopup;
    property OnDockDrop;
    property OnDockOver;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGetSiteInfo;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDock;
    property OnStartDrag;
    property OnUnDock;
    property OnHide : TNotifyEvent read fOnHide write fOnHide;
    property OnShow : TNotifyEvent read fOnShow write fOnShow;
    property OnChangeVisible : TNotifyEvent read fOnChangeVisible write fOnChangeVisible;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Standard', [THidablePanel]);
end;

{ THidablePanel }

constructor THidablePanel.Create(AOwner: TComponent);
begin
  inherited;
  fHideButton := TSpeedButton.Create(Self);
  fHideButton.Parent := Self;
  fHideButton.Visible := False;
  fHideButton.Flat := True;
  fHideButton.Height := 0;
  fHideButton.Width := 0;
  fHideButton.OnClick := EventHideButtonClick;
end;

procedure THidablePanel.EventHideButtonClick(Sender: TObject);
begin
  if fHideButton = nil then exit;

  if fHideButton.Tag = 0 then
    begin
      if fHideButton.Align in [alLeft, alRight] then
        begin
          fHideButton.Tag := Width;
          ClientWidth := fHideButton.Width;
        end
      else
        begin
          fHideButton.Tag := Height;
          ClientHeight := fHideButton.Height;
        end;
      if Assigned(fOnHide) then fOnHide(Self);
    end
  else
    begin
      if fHideButton.Align in [alLeft, alRight] then
        Width := fHideButton.Tag
      else
        Height := fHideButton.Tag;
      fHideButton.Tag := 0;
      if Assigned(fOnShow) then fOnShow(Self);
    end;
  if Assigned(fOnChangeVisible) then fOnChangeVisible(Self);
end;

function THidablePanel.GetAlign: TAlign;
begin
  result := TCustomPanel(Self).Align;
end;

function THidablePanel.GetMinimized: boolean;
begin
  if fHideButton <> nil then
    result := fHideButton.Tag <> 0
  else
    result := False;
end;

procedure THidablePanel.SetAlign(Value: TAlign);
begin
  TCustomPanel(Self).Align := Value;
  if fHideButton = nil then exit;
  if Value in [alNone, alClient] then
    begin
      // Hide button
      fHideButton.Align := alNone;
      fHideButton.Visible := False;
    end
  else
    begin
      // Show button
      case Value of
        alTop : Value := alBottom;
        alBottom : Value := alTop;
        alLeft : Value := alRight;
        alRight : Value := alLeft;
        else exit;
      end;
      fHideButton.Align := Value;
      case Value of
        alLeft, alRight :
          begin
            fHideButton.Width := 8;
            fHideButton.Caption := '|';
          end;
        else
          begin
            fHideButton.Height:= 8;
            fHideButton.Caption := '-';
          end;
      end;
      fHideButton.Visible := True;
    end;
end;

procedure THidablePanel.SetMinimized(const Value: boolean);
begin
  if not (Value xor GetMinimized) then exit;
  if fHideButton <> nil then
    fHideButton.OnClick(self);
end;

end.
