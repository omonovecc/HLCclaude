/////////////////////////////////////////////////
// TTimeNavigator - навигатор времени
//   CurrentTime - текущее время
//   MaxTime     - предел времени
//   Step        - шаг приращения
//   AutoSend    - автоматически посылать значения
//
//   WidthEdit   - ширина ввода времени
//   ShowTime    - показывать строку ввода
//   ShowButtons - показывать кнопки
//   ShowScroll  - показывать полосу скролинга
//   Flat        - всплывающие кнопки
//
//   OnLeft      - обработчик события влево
//   OnShortLeft - обработчик события короткое влево
//   OnRight     - обработчик события вправо
//   OnShortRight- обработчик события короткое вправо
//   OnSend      - обработчик события послать значение
//   OnGetPhrase - обработчик события получить фразу
//
/////////////////////////////////////////////////
unit TimeNavigator;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  {$IFDEF InHLCCAD}
  USections,
  {$ENDIF}
  StdCtrls, EditDelay, ExtCtrls, Buttons, SpinLongEdit, Menus, EditDelayForm;

Const
  ButtonCount       = 5;
  tnbLeft           = 0;
  tnbShortLeft      = 1;
  tnbAuto           = 2;
  tnbShortRight     = 3;
  tnbRight          = 4;

Type
  PButtonsName = ^TButtonsName;
  TButtonsName = array[0..ButtonCount-1] of string;
Const
  NormalButtonsName : TButtonsName = (
    'BUTTONLEFT',
    'BUTTONSHORTLEFT',
    'BUTTONAUTO',
    'BUTTONSHORTRIGHT',
    'BUTTONRIGHT');
  AutoButtonsName : TButtonsName = (
    'BUTTONLEFTAUTO',
    'BUTTONSHORTLEFTAUTO',
    'BUTTONSTOP',
    'BUTTONSHORTRIGHTAUTO',
    'BUTTONRIGHTAUTO');

{$IFNDEF InHLCCAD}
Const
  phtnHLeft         =  0;
  phtnHShortLeft    =  1;
  phtnHShortRight   =  2;
  phtnHRight        =  3;
  phtnHLeftAuto     =  4;
  phtnHStop         =  5;
  phtnHRightAuto    =  6;
  phtnSend          =  7;
  phtnMShowAsNumber =  8;
  phtnMShowButtons  =  9;
  phtnMShowScroll   = 10;
  phtnMAutoSend     = 11;
  phtnMSend         = 12;
  phtnMStep         = 13;
  phtnMInterval     = 14;
  phtnNewStep       = 15;
  phtnStep          = 16;
  phtnNewInterval   = 17;
  phtnInterval      = 18;
  phtnMTime         = 19;
  phtnTime          = 20;
{$ENDIF}

type
  TOnGetPhrase = Function (Sender : TObject; Index : integer) : string of object;

  TTimeNavigator = class(TCustomPanel)
  private
    { Private declarations }
    FAutoSend             : boolean;
    FStep                 : TTime;
    FMaxTime,FCurrentTime : TTime;

    FPanelButtons : TPanel;
    FButtons    : array[0..ButtonCount] of TSpeedButton;
    FButtonSend : TButton;
    FScroll     : TScrollBar;
    FTimer      : TTimer;
    FOnAuto     : TNotifyEvent;

    FPopupMenu     : TPopupMenu;
    MAutoSend      : TMenuItem;
    MSend          : TMenuItem;
    MStep          : TMenuItem;
    MTime,
    MInterval      : TMenuItem;

    FOnGetPhrase   : TOnGetPhrase;
    FOnSend,
    FOnLeft,
    FOnShortLeft,
    FOnRight,
    FOnShortRight : TNotifyEvent;

    FInt1         : integer;
    FB1           : boolean;

    Procedure   SetMaxTime(C : TTime);
    Procedure   SetCurrentTime(C : TTime);
    Procedure   UpdateTime;
    Procedure   OnButtonClick(Sender : TObject);
    Procedure   OnButtonSendClick(Sender : TObject);
    Procedure   OnTimer(Sender : TObject);
    Procedure   SetAutoSend(F : boolean);
    Procedure   MenuItemClick(Sender : TObject);
    Procedure   OnMenuPopup(Sender : TObject);
    {$IFNDEF InHLCCAD}
    Function    Ph(Index : integer) : string;
    {$ENDIF}
    Procedure   OnScrollEvent(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
    Function    GetFlat : boolean;
    Procedure   SetFlat(F : boolean);
    Function    GetIsLastTime : boolean;

    Function    GetAuto : boolean;
    Procedure   SetAuto(F : boolean);
  protected
    { Protected declarations }
    Procedure   SetStep(S : TTime);
  public
    { Public declarations }
    property Timer          : TTimer     read FTimer;
    property ButtonSend     : TButton    read FButtonSend;
    property MIAutoSend     : TMenuItem  read MAutoSend;
    property MISend         : TMenuItem  read MAutoSend;
    property MIStep         : TMenuItem  read MAutoSend;
    property MIInterval     : TMenuItem  read MAutoSend;
    property Scroll         : TScrollBar read fScroll;

    property IsLastTime     : boolean    read GetIsLastTime;
    property Auto           : boolean    read GetAuto write SetAuto;

    property PopupMenu;

    Constructor Create(AOwner: TComponent); override;
    Destructor  Destroy;                    override;
    Procedure   LoadPhrase;
    {$IFDEF InHLCCAD}
    Procedure   LoadDesktop(DSK : TSectionStrings);
    Procedure   SaveDesktop(DSK : TSectionStrings);
    {$ENDIF}
  published
    { Published declarations }
    property Align;
//    property Alignment;
//    property BevelInner;
//    property BevelOuter;
//    property BevelWidth;
//    property BorderWidth;
//    property BorderStyle;
    property DragCursor;
    property DragMode;
    property Enabled;
    property FullRepaint;
//    property Caption;
//    property Color;
//    property Ctl3D;
    property Font;
    property Locked;
    property ParentColor;
    property ParentCtl3D;
    property ParentFont;
    property ParentShowHint;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDrag;

    property MaxTime : TTime read FMaxTime write SetMaxTime;
    property CurrentTime : TTime read FCurrentTime write SetCurrentTime;
    property AutoSend    : boolean read FAutoSend write SetAutoSend;
    property Step        : TTime read FStep write SetStep;

    property Flat         : boolean         read GetFlat  write SetFlat;

    property WidthEdit    : integer read FInt1 write FInt1;
    property ShowTime     : boolean read FB1 write FB1;
    property ShowButtons  : boolean read FB1 write FB1;
    property ShowScroll   : boolean read FB1 write FB1;

    // Events
    property OnLeft       : TNotifyEvent read FOnLeft write FOnLeft;
    property OnShortLeft  : TNotifyEvent read FOnShortLeft write FOnShortLeft;
    property OnRight      : TNotifyEvent read FOnRight write FOnRight;
    property OnShortRight : TNotifyEvent read FOnShortRight write FOnShortRight;
    property OnSend       : TNotifyEvent read FOnSend write FOnSend;
    property OnGetPhrase  : TOnGetPhrase read FOnGetPhrase write FOnGetPhrase;
  end;

procedure Register;

implementation

{$IFDEF InHLCCAD}
Uses
  ULanguage, Phrase;
{$ENDIF}

{$IFDEF InHLCCAD}
Procedure   TTimeNavigator.LoadDesktop(DSK : TSectionStrings);
Begin
  Timer.Interval:=DSK.ReadInteger('TN_Interval',1000          );
  AutoSend      :=DSK.ReadBool   ('TN_AutoSend',True          );
  Step          :=DSK.ReadTime   ('TN_Step'    ,1             );
  if Step<1 then Step:=1;
End;

Procedure   TTimeNavigator.SaveDesktop(DSK : TSectionStrings);
Begin
  DSK.WriteBool   ('TN_AutoSend'   ,True          );
  DSK.WriteTime   ('TN_Step'       ,Step          );
  DSK.WriteInteger('TN_Interval'   ,Timer.Interval);
End;
{$ENDIF}

Constructor TTimeNavigator.Create(AOwner: TComponent);
Var I : integer;
  Function  aInitMenuItem(Text : string) : TMenuItem;
  Begin
    Result:=TMenuItem.Create(FPopupMenu);
    Result.Caption:=Text;
    Result.OnClick:=MenuItemClick;
    FPopupMenu.Items.Add(Result);
  End;
Begin
  Inherited;
  Caption:='';
  BevelInner:=bvNone;
  BevelWidth:=1;
  BevelOuter:=bvNone;
  BorderWidth:=0;
  Height:=22;
  FStep:=1;
  FMaxTime:=0;
  FCurrentTime:=0;
  Constraints.MinWidth:=50;
  Constraints.MinHeight:=22;
  Constraints.MaxHeight:=22;

  // Create buttons
  FPanelButtons:=TPanel.Create(Self);
  FPanelButtons.Caption:='';
  FPanelButtons.Top:=0;
  FPanelButtons.Left:=0;
  FPanelButtons.Width:=200;
  FPanelButtons.Align:=alLeft;
  FPanelButtons.BevelOuter:=bvNone;
  FPanelButtons.Parent:=Self;

  For I:=0 to ButtonCount-1 do
    Begin
      FButtons[I]:=TSpeedButton.Create(FPanelButtons);
      With FButtons[I] do
        Begin
          Top:=1; Width:=22; Height:=22;
          Left:=I*Width+2;
          Margin:=-1;
          NumGlyphs:=2;
          Parent:=FPanelButtons;
          OnClick:=Self.OnButtonClick;
        End;
    End;
  FButtonSend:=TButton.Create(FPanelButtons);
  With FButtonSend do
    Begin
      Caption:='Send';
      Width:=80; Height:=22;
      Top:=1;    Left:=ButtonCount*FButtons[1].Width+5;
      Parent:=FPanelButtons;
      OnClick:=OnButtonSendClick;
    End;

  // Create scroll
  FScroll:=TScrollBar.Create(Self);
  FScroll.Align:=alClient;
  FScroll.Min:=0;
  FScroll.Max:=1024;
  FScroll.OnScroll:=OnScrollEvent;
  FScroll.Parent:=Self;

  // Create timer
  FTimer:=TTimer.Create(Self);
  FTimer.Enabled:=False;
  FTimer.OnTimer:=OnTimer;

  FPopupMenu:=TPopupMenu.Create(Self);
  FPopupMenu.OnPopup:=OnMenuPopup;
  PopupMenu:=FPopupMenu;

  MAutoSend     :=aInitMenuItem('&Auto send');
                  aInitMenuItem('-');
  MSend         :=aInitMenuItem('Sen&d');
                  aInitMenuItem('-');
  MStep         :=aInitMenuItem('Ste&p...');
  MInterval     :=aInitMenuItem('&Interval...');
  MTime         :=aInitMenuItem('&Time...');

  Auto:=False;
End;

Destructor  TTimeNavigator.Destroy;
begin
  if Assigned(FTimer) then FTimer.Enabled:=False;
  inherited;
end;

Function    TTimeNavigator.GetAuto : boolean;
begin
  Result:=FTimer.Enabled
end;

Procedure   TTimeNavigator.SetAuto(F : boolean);
var
  I : integer;
  Names : PButtonsName;
begin
  if F then Names:=@AutoButtonsName else Names:=@NormalButtonsName;
  For I:=0 to ButtonCount-1 do
    try FButtons[I].Glyph.LoadFromResourceName(HInstance,Names[I]);
    except end;
  FTimer.Enabled:=F;
end;

Procedure   TTimeNavigator.LoadPhrase;
Begin
  {$IFDEF InHLCCAD}
  if Not IsLanguageLoaded then Exit;
  {$ENDIF}
  FButtons[tnbLeft      ].Hint   :=Ph(phtnHLeft          );
  FButtons[tnbShortLeft ].Hint   :=Ph(phtnHShortLeft     );
  FButtons[tnbAuto      ].Hint   :=Ph(phtnHStop          );
  FButtons[tnbShortRight].Hint   :=Ph(phtnHShortRight    );
  FButtons[tnbRight     ].Hint   :=Ph(phtnHRight         );
  FButtonSend            .Caption:=Ph(phtnSend           );

  MAutoSend              .Caption:=Ph(phtnMAutoSend     );
  MSend                  .Caption:=Ph(phtnMSend         );
  MStep                  .Caption:=Ph(phtnMStep         );
  MInterval              .Caption:=Ph(phtnMInterval     );
  MTime                  .Caption:=Ph(phtnMTime         );
End;

Function    TTimeNavigator.GetFlat : boolean;
Begin
  Result:=FButtons[0].Flat;
End;

Procedure   TTimeNavigator.SetFlat(F : boolean);
Var I : integer;
Begin
  For I:=0 to ButtonCount-1 do
    FButtons[I].Flat:=F;
End;

Function    TTimeNavigator.GetIsLastTime : boolean;
Begin
  Result:=(CurrentTime=MaxTime);
End;

Procedure   TTimeNavigator.SetStep(S : TTime);
Begin
  FStep:=S;
End;

Function Max(I,J : integer) : integer;
Begin
  if I>J then Result:=I else Result:=J;
End;

Procedure   TTimeNavigator.UpdateTime;
Begin
  if FMaxTime=0 then FScroll.Position:=0
    else FScroll.Position:=CompToInt((FCurrentTime*1024)/FMaxTime);
  FButtons[tnbLeft          ].Enabled:=(FCurrentTime>0);
  FButtons[tnbShortLeft     ].Enabled:=FButtons[tnbLeft].Enabled;
  FButtons[tnbRight         ].Enabled:=(FCurrentTime<FMaxTime);
  FButtons[tnbShortRight    ].Enabled:=FButtons[tnbRight].Enabled;
End;

Procedure   TTimeNavigator.SetCurrentTime(C : TTime);
Begin
  if C>FMaxTime then C:=FMaxTime;
  if C<0 then C:=0;
  if C=FCurrentTime then Exit;
  FCurrentTime:=C;
  UpdateTime;
  if FAutoSend then OnButtonSendClick(Self);
End;

Procedure   TTimeNavigator.SetMaxTime(C : TTime);
Begin
  FMaxTime:=C;
  UpdateTime;
End;

Procedure   TTimeNavigator.OnButtonClick(Sender : TObject);
  Procedure aCall(Event : TNotifyEvent);
  Begin
    if not assigned(Event) then exit;
    if Auto then FOnAuto:=Event
      else Event(Self);
  End;
Begin
  if Sender=FButtons[tnbLeft] then aCall(FOnLeft)
    else
  if Sender=FButtons[tnbShortLeft] then aCall(FOnShortLeft)
    else
  if Sender=FButtons[tnbShortRight] then aCall(FOnShortRight)
    else
  if Sender=FButtons[tnbRight] then aCall(FOnRight)
    else
  if Sender=FButtons[tnbAuto] then Auto:=Not Auto;
End;

Procedure   TTimeNavigator.OnButtonSendClick(Sender : TObject);
Begin
  if Assigned(FOnSend) then FOnSend(Self);
End;

Procedure   TTimeNavigator.OnTimer(Sender : TObject);
Begin
  if Assigned(FOnAuto) then FOnAuto(nil);
End;

Procedure   TTimeNavigator.SetAutoSend(F : boolean);
Begin
  FAutoSend:=F;
  FButtonSend.Visible:=Not F;

  if F then
    begin
      FPanelButtons.Width:=FButtonSend.Left;
      OnButtonSendClick(Self);
    end
  else
    FPanelButtons.Width:=FButtonSend.Left+FButtonSend.Width+5;
End;

Function    CStrToStr(const S : string) : string;
var I : integer;
begin
  Result:=S;
  repeat
    I:=Pos('&',Result);
    if I<1 then Break;
    Delete(Result,I,1);
  until False;
end;

Procedure   TTimeNavigator.MenuItemClick(Sender : TObject);
Var
  S : string;
  C : TTime;
Begin
  if Sender=MTime then
    begin
      C:=FCurrentTime;
      if Not InputDelayQuery(CStrToStr(Ph(phtnTime)),Ph(phtnTime),C) then Exit;
      CurrentTime:=C;
    end else
  if Sender=MAutoSend then AutoSend:=Not FAutoSend
    else
  if Sender=MSend then FButtonSend.Click
    else
  if Sender=MStep then
    Begin
      C:=FStep; if C<0 then C:=-C;
      if Not InputDelayQuery(Ph(phtnNewStep),Ph(phtnStep),C) then Exit;
      if C=0 then C:=1;
      if FStep<0 then C:=-C; FStep:=C;
    End else
  if Sender=MInterval then
    Begin
      S:=IntToStr(FTimer.Interval);
      if Not InputQuery(Ph(phtnNewInterval),Ph(phtnInterval),S) then Exit;
      FTimer.Interval:=StrToInt(S);
      if FTimer.Interval<1 then FTimer.Interval:=1;
    End;
End;

Procedure   TTimeNavigator.OnMenuPopup(Sender : TObject);
Begin
  MAutoSend    .Checked:=FAutoSend;
End;

{$IFNDEF InHLCCAD}
Function    TTimeNavigator.Ph(Index : integer) : string;
Begin
  if Assigned(FOnGetPhrase) then Result:=FOnGetPhrase(Self,Index)
    else
  Case Index of
    phtnHLeft          : Result:='Left';
    phtnHShortLeft     : Result:='Short left';
    phtnHShortRight    : Result:='Short right';
    phtnHRight         : Result:='Right';
    phtnHLeftAuto      : Result:='Left auto';
    phtnHStop          : Result:='Stop';
    phtnHRightAuto     : Result:='Right auto';
    phtnSend           : Result:='Send';
    phtnMShowAsNumber  : Result:='Show as &number';
    phtnMShowButtons   : Result:='Show &buttons';
    phtnMShowScroll    : Result:='Show &scroll';
    phtnMAutoSend      : Result:='&Auto send';
    phtnMSend          : Result:='Sen&d';
    phtnMStep          : Result:='Ste&p...';
    phtnMInterval      : Result:='&Interval...';
    phtnNewStep        : Result:='New step';
    phtnStep           : Result:='&Step';
    phtnNewInterval    : Result:='New interval';
    phtnInterval       : Result:='&Interval';
    else Result:='';
  End;
End;
{$ENDIF}

Procedure   TTimeNavigator.OnScrollEvent(Sender: TObject; ScrollCode: TScrollCode; var ScrollPos: Integer);
Begin
{  Case ScrollCode of
    scLineUp    : CurrentTime:=FCurrentTime-FStep;     // User clicked the top or left scroll arrow or pressed the Up or Left arrow key.
    scLineDown  : CurrentTime:=FCurrentTime+FStep;     // User clicked the bottom or right scroll arrow or pressed the Down or Right arrow key.
    scPageUp    : CurrentTime:=FCurrentTime-FStep*10;  // User clicked the area to the left of the thumb tab or pressed the PgUp key.
    scPageDown  : CurrentTime:=FCurrentTime+FStep*10;  // User clicked the area to the right of the thumb tab or pressed the PgDn key.
    scPosition  : CurrentTime:=(ScrollPos*FMaxTime)/1024; // User positioned the thumb tab and released it.
    scTrack     : if FAutoSend and (FMaxTime>0) then
                    CurrentTime:=(ScrollPos*FMaxTime)/1024; // User is moving the thumb tab.
    scTop       : ; // User moved the thumb tab to the top or far left on the scroll bar.
    scBottom    : ; // User moved the thumb tab to the bottom or far right on the scroll bar.
    scEndScroll : ; // User finished moving the thumb tab on the scroll bar;
  End;
  ScrollPos:=FScroll.Position;}
  Case ScrollCode of
    scLineUp    : OnButtonClick(FButtons[tnbShortLeft]);
    scLineDown  : OnButtonClick(FButtons[tnbShortRight]);
    scPageUp    : OnButtonClick(FButtons[tnbLeft]);
    scPageDown  : OnButtonClick(FButtons[tnbRight]);
    scPosition  : CurrentTime:=(ScrollPos*FMaxTime)/1024; // User positioned the thumb tab and released it.
    scTrack     : if FAutoSend and (FMaxTime>0) then
                    CurrentTime:=(ScrollPos*FMaxTime)/1024; // User is moving the thumb tab.
    scTop       : CurrentTime := 0; // User moved the thumb tab to the top or far left on the scroll bar.
    scBottom    : CurrentTime := MaxTime; // User moved the thumb tab to the bottom or far right on the scroll bar.
    scEndScroll : ; // User finished moving the thumb tab on the scroll bar;
  End;
  ScrollPos:=FScroll.Position;
End;

procedure Register;
begin
  RegisterComponents('HLCCAD', [TTimeNavigator]);
end;

end.
