unit Lbledit;

{  This is my attempt to create an edit component with a build in label. There
   is only three new properties introduced.
   (i)   LabelCaption:   will be the label for the Edit box.
   (ii)  LabelAlignment: allow the user to locate the label on the left/top of
                         the Edit box.
   (iii) Gap:            distance between the label and the Edit box.
   All comments and bugs reports are welcomed.
   Hardy Yau
   CIS: 102144,712
}


interface

uses
  SysUtils, WinTypes, WinProcs, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls;

type
  TLabelAlignment = (laLeft, laTop);
  TLabelEdit = class(TEdit)
  private
    { Private declarations }
    FLabel: TLabel;
    FLabelAlignment: TLabelAlignment;
    FGap: Integer;
    procedure WMMove(var Msg: TWMMove); message WM_MOVE ;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;
    procedure CMParentFontChanged(var Msg: TMessage); message CM_PARENTFONTCHANGED;
  protected
    { Protected declarations }
    procedure SetParent(Value: TWinControl); override;
    function  GetLabelCaption: string; virtual;
    procedure SetLabelCaption(const Value: string); virtual;
    procedure SetLabelAlignment(const Value: TLabelAlignment); virtual;
    procedure SetGap(const Value: Integer); virtual;
    procedure AlignControls; virtual;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor  Destroy; override;
  published
    { Published declarations }
    property LabelCaption: string read GetLabelCaption write SetLabelCaption ;
    property LabelAlignment: TLabelAlignment read FLabelAlignment
      write SetLabelAlignment default laLeft;
    property Gap: Integer read FGap write SetGap default 6;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Additional', [TLabelEdit]);
end;

constructor TLabelEdit.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FLabel := TLabel.Create(nil) ;
  FLabel.Caption := 'Edit label' ;
  FLabel.AutoSize := True;
  FLabel.FocusControl := Self;
  FLabelAlignment := laLeft;
  FGap := 6;
end;

procedure TLabelEdit.SetParent(Value: TWinControl);
begin
  { make sure label has same parent as edit }
  if (Owner = nil) or not (csDestroying in Owner.ComponentState) then
      FLabel.Parent := Value;
  inherited SetParent(Value);
  AlignControls;
end;

destructor TLabelEdit.Destroy;
begin
  if (FLabel <> nil) and (FLabel.Parent = nil) then
      FLabel.Free ;
  inherited Destroy;
end;

procedure TLabelEdit.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (AComponent = FLabel) and (Operation = opRemove) then
    FLabel := nil;
end;

function  TLabelEdit.GetLabelCaption: string;
begin
  if (FLabel <> nil) then
     Result := FLabel.Caption
  else
     Result := '';
end;

procedure TLabelEdit.SetLabelCaption(const Value: String);
begin
  if (FLabel <> nil) and (Value <> LabelCaption) then
  begin
    FLabel.Caption := Value;
    AlignControls;
  end;
end;

procedure TLabelEdit.SetLabelAlignment(const Value: TLabelAlignment);
begin
  if (Value <> FLabelAlignment) then
  begin
    FLabelAlignment := Value;
    AlignControls;
  end;
end;

procedure TLabelEdit.SetGap(const Value: Integer);
begin
  if Value < 0 then
     raise Exception.Create('Displayment must be positive.');
  if Value <> FGap then
  begin
    FGap := Value;
    AlignControls;
  end;
end;

procedure TLabelEdit.WMMove(var Msg: TWMMove) ;
begin
  inherited;
  AlignControls;
end ;

procedure TLabelEdit.WMSize(var Msg: TWMSize);
begin
  inherited;
  AlignControls;
end;

procedure TLabelEdit.CMParentFontChanged(var Msg: TMessage);
begin
  inherited;
  AlignControls;
end;

procedure TLabelEdit.AlignControls;
begin
  if FLabel = nil then Exit;
  case LabelAlignment of
    laLeft:
      begin
        FLabel.Top := Top + (Height - FLabel.Height) div 2;
        FLabel.Left := Left - FGap - FLabel.Width;
      end;
    laTop:
      begin
        FLabel.Top := Top - FGap - FLabel.Height;
        FLabel.Left := Left;
      end;
  end;
end;

end.


