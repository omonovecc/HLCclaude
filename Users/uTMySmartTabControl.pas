unit uTMySmartTabControl;

interface

uses
  Windows, Messages, SysUtils, Controls, Classes, ComCtrls, Graphics;

const
  MY_WS_EX_LAYERED = $00080000;
  MY_LWA_COLORKEY = $00000001;
  MY_WS_EX_NOACTIVATE = $08000000;

type
  TSetLayeredWindowAttributes = function(hwnd: HWND; crKey: COLORREF;
    bAlpha: Byte; dwFlags: DWORD): BOOL; stdcall;

function MySetLayeredWindowAttributes(hwnd: HWND; crKey: COLORREF;
  bAlpha: Byte; dwFlags: DWORD): BOOL;

type
  TBeforeCreateNewTab = procedure(Sender: TObject; var DoCreate: Boolean) of object;
  TOnCreateNewTab = procedure(Sender: TObject; var NewTab: string;
    var TabIndex: Integer) of object;
  TBeforeDeleteTab = procedure(Sender: TObject; TabIndex: Integer;
    var DoDelete: Boolean) of object;
  TOnDeleteTab = procedure(Sender: TObject; TabIndex: Integer) of object;
  TBeforeChange = procedure(Sender: TObject; TabToChangeOn: Integer) of object;
  TBeforeMoveTab = procedure(Sender: TObject; TargetTabIndex: Integer; NewIndex: Integer; var DoMove: Boolean) of object;

  TMySmartTabControl = class;

  { Drag Window }

  TDragTabWnd = class(TCustomControl)
  private
    FCaption: string;
    FFont: TFont;
    FColor: TColor;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent; const ACaption: string;
      const AFont: TFont; const AColor: TColor;
      const AWidth, AHeight: Integer); reintroduce;
  end;

  { Indicator Window }

  TTargetIndicatorWnd = class(TCustomControl)
  private
    FTransparentColor: TColor;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); reintroduce;
    procedure AfterConstruction; override;
  end;

  { Close Tab Button }

  TCloseTabButtonWnd = class(TCustomControl)
  private
    FTransparentColor: TColor;
    FIsPressed: Boolean;
    FIsHighlighting: Boolean;
    FTabIndex: Integer;
    FMySmartTabControl: TMySmartTabControl;
    procedure SetLayered;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMLButtonDown(var Message: TWMLButtonDown); message WM_LBUTTONDOWN;
    procedure WMLButtonUp(var Message: TWMLButtonUp); message WM_LBUTTONUP;
    procedure WMCaptureChanged(var Message: TMessage); message WM_CAPTURECHANGED;
    procedure WMMouseActivate(var Message: TWMMouseActivate); message WM_MOUSEACTIVATE;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent; ATabIndex: Integer); reintroduce;
    procedure AfterConstruction; override;
  end;

  { Component }

  TMySmartTabControl = class(TTabControl)
  private
    // Events
    FBeforeCreateNewTab: TBeforeCreateNewTab;
    FOnCreateNewTab: TOnCreateNewTab;
    FBeforeDeleteTab: TBeforeDeleteTab;
    FOnDeleteTab: TOnDeleteTab;
    FBeforeChange: TBeforeChange;
    FBeforeMoveTab: TBeforeMoveTab;

    // Properties
    FUseCloseButton: Boolean;
    FAddTabCaption: string;
    FCanDragTabs: Boolean;

    FIsCaptured: Boolean;
    FIsDragging: Boolean;

    FDragWnd: TDragTabWnd;
    FIndicatorWnd: TTargetIndicatorWnd;
    FCloseTabButtonWnd: TCloseTabButtonWnd;
    FStartDragTabIndex: Integer;
    FEndDragTabIndex: Integer;
    FCurrentTargetTabIndex: Integer;
    FOldActiveTabIndex: Integer;

    function GetAddTabIndex: Integer;
    procedure SetAddTabCaption(const Value: string);

    procedure MoveTabTo(const TargetTabIndex: Integer; const NewIndex: Integer);

    procedure CreateDragWindow;
    procedure DestroyDragWindow;
    procedure UpdateDragWindowPosition(const X, Y: Integer);

    procedure CreateTargetIndicator(TabIndex: Integer);
    procedure DestroyTargetIndicator;
    procedure UpdateTargetIndicatorPosition(TabIndex: Integer);
    procedure ShowTargetIndicator(TabIndex: Integer);
    procedure HideTargetIndicator;

    procedure CreateCloseTabButton(TabIndex: Integer);
    procedure DestroyCloseTabButton;
    procedure UpdateCloseTabButtonPosition(TabIndex: Integer);
    procedure ShowCloseTabButton(TabIndex: Integer);
    procedure HideCloseTabButton;
  protected
    procedure WMCaptureChanged(var Message: TMessage); message WM_CAPTURECHANGED;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure RestoreActiveTab;
    procedure CreateNewTab(AInsertBeforeIndex: Integer);
    procedure DeleteTab(TabToDelete: Integer);
  published
    { Standard visual and layout properties exposed in the Object Inspector. }
    property Align;
    property Anchors;
    property Constraints;
    property Enabled;
    property Font;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabHeight;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnChange;
    property OnChanging;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property AddTabCaption: string read FAddTabCaption write SetAddTabCaption;
    property BeforeCreateNewTab: TBeforeCreateNewTab
      read FBeforeCreateNewTab write FBeforeCreateNewTab;
    property OnCreateNewTab: TOnCreateNewTab
      read FOnCreateNewTab write FOnCreateNewTab;
    property BeforeDeleteTab: TBeforeDeleteTab
      read FBeforeDeleteTab write FBeforeDeleteTab;
    property OnDeleteTab: TOnDeleteTab
      read FOnDeleteTab write FOnDeleteTab;
    property BeforeChange: TBeforeChange
      read FBeforeChange write FBeforeChange;
    property BeforeMoveTab: TBeforeMoveTab
      read FBeforeMoveTab write FBeforeMoveTab;
    property UseCloseButton: Boolean
      read FUseCloseButton write FUseCloseButton default False;
    property CanDragTabs: Boolean
      read FCanDragTabs write FCanDragTabs default False;
  end;

procedure Register;

implementation

procedure Register;
begin
  RegisterComponents('Win32', [TMySmartTabControl]);
end;

function MySetLayeredWindowAttributes(hwnd: HWND; crKey: COLORREF;
  bAlpha: Byte; dwFlags: DWORD): BOOL;
var
  User32: HMODULE;
  Proc: TSetLayeredWindowAttributes;
begin
  Result := False;
  User32 := GetModuleHandle('user32.dll');
  if User32 = 0 then
    Exit;
  @Proc := GetProcAddress(User32, 'SetLayeredWindowAttributes');
  if Assigned(Proc) then
    Result := Proc(hwnd, crKey, bAlpha, dwFlags);
end;

{ TDragTabWnd }

constructor TDragTabWnd.Create(AOwner: TComponent; const ACaption: string;
  const AFont: TFont; const AColor: TColor; const AWidth, AHeight: Integer);
begin
  inherited Create(AOwner);
  FCaption := ACaption;
  FFont := AFont;
  FColor := AColor;
  Width := AWidth;
  Height := AHeight;
  Visible := True;

  DoubleBuffered := True;
end;

procedure TDragTabWnd.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.Style := WS_POPUP;
  Params.ExStyle := Params.ExStyle or WS_EX_TOOLWINDOW or MY_WS_EX_NOACTIVATE;
end;

procedure TDragTabWnd.Paint;
var
  R: TRect;
begin
  R := ClientRect;

  Canvas.Brush.Color := FColor;
  Canvas.FillRect(R);

  Canvas.Pen.Color := clBtnHighlight;
  Canvas.MoveTo(R.Left, R.Bottom - 1);
  Canvas.LineTo(R.Left, R.Top);
  Canvas.LineTo(R.Right - 1, R.Top);
  Canvas.Pen.Color := clBtnShadow;
  Canvas.LineTo(R.Right - 1, R.Bottom - 1);
  Canvas.LineTo(R.Left, R.Bottom - 1);

  Canvas.Font.Assign(FFont);
  Canvas.Brush.Style := bsClear;
  DrawText(Canvas.Handle, PChar(FCaption), -1, R,
    DT_CENTER or DT_VCENTER or DT_SINGLELINE);
end;

{ TTargetIndicatorWnd }

constructor TTargetIndicatorWnd.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  if AOwner is TMySmartTabControl then
    FTransparentColor := TColor(ColorToRGB(TMySmartTabControl(AOwner).Color) xor $00FFFFFF)
  else
    FTransparentColor := clWhite;
end;

procedure TTargetIndicatorWnd.AfterConstruction;
begin
  inherited;
  MySetLayeredWindowAttributes(Handle, ColorToRGB(FTransparentColor), 0, MY_LWA_COLORKEY);
end;

procedure TTargetIndicatorWnd.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.Style := WS_POPUP;
  Params.ExStyle := Params.ExStyle or WS_EX_TOOLWINDOW or WS_EX_TOPMOST or
    MY_WS_EX_NOACTIVATE or MY_WS_EX_LAYERED;
end;

procedure TTargetIndicatorWnd.Paint;
var
  R: TRect;
begin
  R := ClientRect;
  Canvas.Brush.Color := FTransparentColor;
  Canvas.FillRect(R);

  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Style := psDot;
  Canvas.Pen.Color := clBlack;
  Canvas.Rectangle(R.Left + 1, R.Top + 1, R.Right - 1, R.Bottom - 1);
end;

{ Close Button }

constructor TCloseTabButtonWnd.Create(AOwner: TComponent; ATabIndex: Integer);
begin
  inherited Create(AOwner);
  FMySmartTabControl := TMySmartTabControl(AOwner);
  FTransparentColor := TColor(ColorToRGB(FMySmartTabControl.Color) xor $00FFFFFF);
  FIsPressed := False;
  FIsHighlighting := False;
  FTabIndex := ATabIndex;
end;

procedure TCloseTabButtonWnd.AfterConstruction;
begin
  inherited;
  MySetLayeredWindowAttributes(Handle, ColorToRGB(FTransparentColor), 0, MY_LWA_COLORKEY);
end;

procedure TCloseTabButtonWnd.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.Style := WS_POPUP;
  Params.ExStyle := Params.ExStyle or WS_EX_TOOLWINDOW or WS_EX_TOPMOST or
    MY_WS_EX_NOACTIVATE or MY_WS_EX_LAYERED;
end;

procedure TCloseTabButtonWnd.SetLayered;
begin
  MySetLayeredWindowAttributes(Handle, ColorToRGB(FTransparentColor), 0, MY_LWA_COLORKEY);
end;

procedure TCloseTabButtonWnd.Paint;
var
  R: TRect;
  X: Integer;
begin
  R := ClientRect;
  X := Trunc((R.Bottom - R.Top) / 3);

  Canvas.Brush.Color := FTransparentColor;
  Canvas.FillRect(R);

  if not FIsHighlighting then
  begin
    Canvas.Pen.Color := RGB(180, 180, 180);
    Canvas.Brush.Color := RGB(220, 220, 220);
  end
  else
  begin
    Canvas.Pen.Color := RGB(200, 200, 200);
    Canvas.Brush.Color := RGB(240, 240, 240);
  end;

  Canvas.Pen.Width := Trunc((R.Bottom - R.Top) / 10);
  Canvas.Ellipse(R.Left, R.Top, R.Right, R.Bottom);

  if not FIsHighlighting then
    Canvas.Pen.Color := RGB(140, 140, 140)
  else
    Canvas.Pen.Color := RGB(160, 160, 160);

  Canvas.Pen.Width := Trunc((R.Bottom - R.Top) / 5);
  Canvas.MoveTo(R.Left + X, R.Top + X);
  Canvas.LineTo(R.Right - X, R.Bottom - X);
  Canvas.MoveTo(R.Right - X, R.Top + X);
  Canvas.LineTo(R.Left + X, R.Bottom - X);
end;

procedure TCloseTabButtonWnd.CMMouseEnter(var Message: TMessage);
begin
  FIsHighlighting := True;
  Invalidate;
end;

procedure TCloseTabButtonWnd.CMMouseLeave(var Message: TMessage);
begin
  FIsHighlighting := False;
  Invalidate;
end;

procedure TCloseTabButtonWnd.WMLButtonDown(var Message: TWMLButtonDown);
begin
  FIsPressed := True;
  SetCapture(Handle);
end;

procedure TCloseTabButtonWnd.WMLButtonUp(var Message: TWMLButtonUp);
var
  Pt: TPoint;
begin
  if not FIsPressed then
  begin
    if GetCapture = Handle then
      ReleaseCapture;
    Exit;
  end;

  if GetCapture = Handle then
    ReleaseCapture;

  FIsPressed := False;
  Pt := SmallPointToPoint(Message.Pos);

  if PtInRect(ClientRect, Pt) then
    if Assigned(FMySmartTabControl) then
      FMySmartTabControl.DeleteTab(FTabIndex);
end;

procedure TCloseTabButtonWnd.WMCaptureChanged(var Message: TMessage);
begin
  { Intentionally left blank. }
end;

procedure TCloseTabButtonWnd.WMMouseActivate(var Message: TWMMouseActivate);
begin
  Message.Result := MA_NOACTIVATE;
end;

{ TMySmartTabControl }

constructor TMySmartTabControl.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);

  FUseCloseButton := False;
  FCanDragTabs := False;
  FAddTabCaption := '';
  FOldActiveTabIndex := -1;

  FIsCaptured := False;
  FIsDragging := False;
  FStartDragTabIndex := -1;
  FCurrentTargetTabIndex := -1;
  FEndDragTabIndex := -1;

  FDragWnd := nil;
  FIndicatorWnd := nil;
  FCloseTabButtonWnd := nil;

end;

destructor TMySmartTabControl.Destroy;
begin
  ReleaseCapture;
  DestroyDragWindow;
  DestroyTargetIndicator;
  DestroyCloseTabButton;
  inherited;
end;

function TMySmartTabControl.GetAddTabIndex: Integer;
begin
  if FAddTabCaption = '' then
    Result := -1
  else
    Result := Tabs.IndexOf(FAddTabCaption);
end;

procedure TMySmartTabControl.SetAddTabCaption(const Value: string);
begin
  FAddTabCaption := Value;
end;

procedure TMySmartTabControl.RestoreActiveTab;
var
  I: Integer;
  AddIndex: Integer;
begin
  AddIndex := GetAddTabIndex;

  if (FOldActiveTabIndex >= 0) and
    (FOldActiveTabIndex < Tabs.Count) and
    (FOldActiveTabIndex <> AddIndex) then
  begin
    TabIndex := FOldActiveTabIndex;
    Exit;
  end;

  if Tabs.Count = 0 then
  begin
    TabIndex := -1;
    Exit;
  end;

  if (TabIndex < 0) or (TabIndex = AddIndex) then
    for I := Tabs.Count - 1 downto 0 do
      if I <> AddIndex then
      begin
        TabIndex := I;
        Exit;
      end;

  if (Tabs.Count = 1) and (AddIndex = 0) then
    TabIndex := -1;
end;

{ Mouse }

procedure TMySmartTabControl.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  TargetTabIndex: Integer;
begin
  inherited;

  if (not FCanDragTabs) or (Button <> mbLeft) then
    Exit;

  TargetTabIndex := IndexOfTabAt(X, Y);
  if TargetTabIndex < 0 then
    Exit;

  if TargetTabIndex = GetAddTabIndex then
    CreateNewTab(-1)
  else
  begin
    HideCloseTabButton;
    SetCapture(Handle);
    FIsCaptured := True;
    FStartDragTabIndex := TargetTabIndex;

    if TabIndex <> TargetTabIndex then
    begin
      if Assigned(FBeforeChange) then
        FBeforeChange(Self, TargetTabIndex);
      TabIndex := TargetTabIndex;
    end;
  end;
end;

procedure TMySmartTabControl.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  CurrentTabIndex: Integer;
begin
  inherited;

  CurrentTabIndex := IndexOfTabAt(X, Y);

  if (ssLeft in Shift) and FIsCaptured and (FStartDragTabIndex >= 0) then
  begin
    if not FIsDragging then
    begin
      if CurrentTabIndex <> FStartDragTabIndex then
      begin
        FIsDragging := True;
        CreateDragWindow;
        ShowTargetIndicator(CurrentTabIndex);
      end;
    end
    else
    begin
      if CurrentTabIndex = FStartDragTabIndex then
      begin
        FIsDragging := False;
        DestroyDragWindow;
        HideTargetIndicator;
      end
      else if CurrentTabIndex = GetAddTabIndex then
      begin
        UpdateDragWindowPosition(X, Y);
        HideTargetIndicator;
      end
      else
      begin
        UpdateDragWindowPosition(X, Y);
        ShowTargetIndicator(CurrentTabIndex);
      end;
    end;
  end;

  if FUseCloseButton then
    ShowCloseTabButton(CurrentTabIndex);
end;

procedure TMySmartTabControl.MouseUp(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  inherited;

  if Button <> mbLeft then
    Exit;

  FEndDragTabIndex := IndexOfTabAt(X, Y);
  MoveTabTo(FStartDragTabIndex, FEndDragTabIndex);
  ReleaseCapture;
end;

procedure TMySmartTabControl.CMMouseLeave(var Message: TMessage);
var
  Pt: TPoint;
begin
  inherited;

  if Assigned(FCloseTabButtonWnd) then
  begin
    GetCursorPos(Pt);
    if WindowFromPoint(Pt) = FCloseTabButtonWnd.Handle then
      Exit;
  end;

  HideCloseTabButton;
end;

procedure TMySmartTabControl.WMCaptureChanged(var Message: TMessage);
begin
  inherited;

  if FIsCaptured then
  begin
    FIsCaptured := False;
    FIsDragging := False;
    FStartDragTabIndex := -1;
    FEndDragTabIndex := -1;
    DestroyDragWindow;
    HideTargetIndicator;
  end;
end;

{ Drag }

procedure TMySmartTabControl.CreateDragWindow;
var
  R: TRect;
  WndWidth, WndHeight: Integer;
begin
  if Assigned(FDragWnd) then
    Exit;

  if (FStartDragTabIndex < 0) or (FStartDragTabIndex >= Tabs.Count) then
    Exit;

  R := TabRect(FStartDragTabIndex);
  WndWidth := R.Right - R.Left;
  WndHeight := R.Bottom - R.Top;
  if WndWidth < 60 then WndWidth := 60;
  if WndHeight < 20 then WndHeight := 20;

  FDragWnd := TDragTabWnd.Create(Self, Tabs[FStartDragTabIndex],
    Font, Color, WndWidth, WndHeight);

  SetWindowPos(FDragWnd.Handle, HWND_TOPMOST, 0, 0, 0, 0,
    SWP_NOMOVE or SWP_NOSIZE or SWP_SHOWWINDOW or SWP_NOACTIVATE);
end;

procedure TMySmartTabControl.DestroyDragWindow;
begin
  if Assigned(FDragWnd) then
    FreeAndNil(FDragWnd);
end;

procedure TMySmartTabControl.UpdateDragWindowPosition(const X, Y: Integer);
var
  P: TPoint;
begin
  if not Assigned(FDragWnd) then
    CreateDragWindow;

  if not Assigned(FDragWnd) then
    Exit;

  P := ClientToScreen(Point(X, Y));
  FDragWnd.Left := P.X - FDragWnd.Width div 2;
  FDragWnd.Top := P.Y - FDragWnd.Height div 2;
  FDragWnd.Invalidate;
  FDragWnd.Update;
end;

{ Indicator }

procedure TMySmartTabControl.CreateTargetIndicator(TabIndex: Integer);
begin
  if (TabIndex = FStartDragTabIndex) or
    (TabIndex = FCurrentTargetTabIndex) or
    Assigned(FIndicatorWnd) or (TabIndex < 0) then
    Exit;

  FIndicatorWnd := TTargetIndicatorWnd.Create(Self);
end;

procedure TMySmartTabControl.DestroyTargetIndicator;
begin
  if Assigned(FIndicatorWnd) then
    FreeAndNil(FIndicatorWnd);
  FCurrentTargetTabIndex := -1;
end;

procedure TMySmartTabControl.UpdateTargetIndicatorPosition(TabIndex: Integer);
var
  R: TRect;
begin
  if TabIndex = FCurrentTargetTabIndex then
    Exit;

  if not Assigned(FIndicatorWnd) then
    CreateTargetIndicator(TabIndex);

  if not Assigned(FIndicatorWnd) then
    Exit;

  FCurrentTargetTabIndex := TabIndex;
  R := TabRect(FCurrentTargetTabIndex);
  MapWindowPoints(Handle, 0, R, 2);
  InflateRect(R, -2, -2);

  SetWindowPos(FIndicatorWnd.Handle, HWND_TOPMOST,
    R.Left, R.Top, R.Right - R.Left, R.Bottom - R.Top,
    SWP_NOACTIVATE or SWP_SHOWWINDOW);
end;

procedure TMySmartTabControl.ShowTargetIndicator(TabIndex: Integer);
begin
  if (TabIndex < 0) or (TabIndex = FStartDragTabIndex) or
    (TabIndex = GetAddTabIndex) then
  begin
    DestroyTargetIndicator;
    Exit;
  end;

  UpdateTargetIndicatorPosition(TabIndex);
end;

procedure TMySmartTabControl.HideTargetIndicator;
begin
  DestroyTargetIndicator;
end;

{ Close Tab Button }

procedure TMySmartTabControl.CreateCloseTabButton(TabIndex: Integer);
begin
  if Assigned(FCloseTabButtonWnd) or
    (TabIndex < 0) or (TabIndex >= Tabs.Count) then
    Exit;

  FCloseTabButtonWnd := TCloseTabButtonWnd.Create(Self, TabIndex);
end;

procedure TMySmartTabControl.DestroyCloseTabButton;
begin
  if Assigned(FCloseTabButtonWnd) then
    FreeAndNil(FCloseTabButtonWnd);
end;

procedure TMySmartTabControl.UpdateCloseTabButtonPosition(TabIndex: Integer);
var
  R: TRect;
  ControlRect: TRect;
  BtnSize: Integer;
  X: Integer;
begin
  if (TabIndex < 0) or (TabIndex >= Tabs.Count) then
    Exit;

  if Assigned(FCloseTabButtonWnd) and
    (FCloseTabButtonWnd.FTabIndex = TabIndex) then
    Exit;

  if not Assigned(FCloseTabButtonWnd) then
    CreateCloseTabButton(TabIndex);

  if not Assigned(FCloseTabButtonWnd) then
    Exit;

  FCloseTabButtonWnd.FTabIndex := TabIndex;

  R := TabRect(TabIndex);
  ControlRect := ClientRect;

  if (R.Left < ControlRect.Left) or (R.Right > ControlRect.Right) or
    (R.Top < ControlRect.Top) or (R.Bottom > ControlRect.Bottom) then
    Exit;

  MapWindowPoints(Handle, 0, R, 2);
  InflateRect(R, -2, -2);

  X := (R.Bottom - R.Top) div 6;
  InflateRect(R, -X, -X);
  BtnSize := R.Bottom - R.Top;

  SetWindowPos(FCloseTabButtonWnd.Handle, HWND_TOPMOST,
    R.Right - BtnSize - 2, R.Top, BtnSize, BtnSize,
    SWP_NOACTIVATE or SWP_SHOWWINDOW);
end;

procedure TMySmartTabControl.ShowCloseTabButton(TabIndex: Integer);
begin
  if ((Owner <> nil) and (csDesigning in Owner.ComponentState)) or
    (csDesigning in ComponentState) then
    Exit;

  if (TabIndex < 0) or (TabIndex >= Tabs.Count) or
    (TabIndex = GetAddTabIndex) or
    (FIsDragging and (TabIndex <> FStartDragTabIndex)) then
  begin
    DestroyCloseTabButton;
    Exit;
  end;

  UpdateCloseTabButtonPosition(TabIndex);
end;

procedure TMySmartTabControl.HideCloseTabButton;
begin
  DestroyCloseTabButton;
end;

{ Move Tab }

procedure TMySmartTabControl.MoveTabTo(const TargetTabIndex: Integer;
  const NewIndex: Integer);
var
  OldActiveIndex: Integer;
  NewActiveIndex: Integer;
  AddIndex: Integer;
  DoMove: Boolean;
begin
  if (NewIndex < 0) or (TargetTabIndex < 0) then
    Exit;
  if (NewIndex >= Tabs.Count) or (TargetTabIndex >= Tabs.Count) then
    Exit;

  DoMove := True;
  if Assigned(FBeforeMoveTab) then
    FBeforeMoveTab(Self, TargetTabIndex, NewIndex, DoMove);

  if (not DoMove) then
    Exit;  

  AddIndex := GetAddTabIndex;
  if (NewIndex = TargetTabIndex) or (NewIndex = AddIndex) or
    (TargetTabIndex = AddIndex) then
    Exit;

  OldActiveIndex := TabIndex;
  NewActiveIndex := OldActiveIndex;

  if OldActiveIndex = TargetTabIndex then
    NewActiveIndex := NewIndex
  else if (TargetTabIndex < OldActiveIndex) and (NewIndex >= OldActiveIndex) then
    Dec(NewActiveIndex)
  else if (TargetTabIndex > OldActiveIndex) and (NewIndex <= OldActiveIndex) then
    Inc(NewActiveIndex);

  Tabs.Move(TargetTabIndex, NewIndex);

  FOldActiveTabIndex := NewActiveIndex;
  TabIndex := NewActiveIndex;
  RestoreActiveTab;
end;

{ Add Tab }

procedure TMySmartTabControl.CreateNewTab(AInsertBeforeIndex: Integer);
var
  InsertBeforeIndex: Integer;
  NewTab: string;
  DoCreate: Boolean;
begin
  if ((Owner <> nil) and (csDesigning in Owner.ComponentState)) or
    (csDesigning in ComponentState) then
    Exit;

  DoCreate := True;
  if Assigned(FBeforeCreateNewTab) then
    FBeforeCreateNewTab(Self, DoCreate);

  if not DoCreate then
    Exit;

  if (AInsertBeforeIndex < 0) or (AInsertBeforeIndex > Tabs.Count) then
  begin
    InsertBeforeIndex := GetAddTabIndex;
    if InsertBeforeIndex < 0 then
      InsertBeforeIndex := Tabs.Count;
  end
  else
    InsertBeforeIndex := AInsertBeforeIndex;

  NewTab := 'New Tab';

  if Assigned(FOnCreateNewTab) then
    FOnCreateNewTab(Self, NewTab, InsertBeforeIndex);

  if InsertBeforeIndex < 0 then
    Exit;
  if InsertBeforeIndex > Tabs.Count then
    Exit;

  if NewTab = '' then
    Exit;

  Tabs.Insert(InsertBeforeIndex, NewTab);

  if Assigned(FBeforeChange) then
    FBeforeChange(Self, InsertBeforeIndex);
  TabIndex := InsertBeforeIndex;
end;

procedure TMySmartTabControl.DeleteTab(TabToDelete: Integer);
var
  DoDelete: Boolean;
  OldActiveIndex: Integer;
begin
  if (TabToDelete < 0) or (TabToDelete >= Tabs.Count) then
    Exit;
  if TabToDelete = GetAddTabIndex then
    Exit;

  HideCloseTabButton;

  DoDelete := True;
  if Assigned(FBeforeDeleteTab) then
    FBeforeDeleteTab(Self, TabToDelete, DoDelete);

  if not DoDelete then
    Exit;

  OldActiveIndex := TabIndex;

  if Assigned(FOnDeleteTab) then
    FOnDeleteTab(Self, TabToDelete);

  if TabToDelete < Tabs.Count then
    Tabs.Delete(TabToDelete);

  if Tabs.Count = 0 then
    TabIndex := -1
  else if OldActiveIndex > TabToDelete then
    TabIndex := OldActiveIndex - 1
  else if OldActiveIndex = TabToDelete then
  begin
    if TabToDelete >= Tabs.Count then
      TabIndex := Tabs.Count - 1
    else
      TabIndex := TabToDelete;
  end
  else
    TabIndex := OldActiveIndex;

  FOldActiveTabIndex := TabIndex;
  RestoreActiveTab;
end;

end.
