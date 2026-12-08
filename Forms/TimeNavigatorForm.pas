unit TimeNavigatorForm;

interface

uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Spin, ExtCtrls, BroadCasting, Constants,
  UConsts, HTMLBrowserForm, Menus, EditDelay,
  TimeNavigator, SystemPlus, USections;

type
  TTimeCommander = class(TForm)
    TN: TTimeNavigator;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure TNSend(Sender: TObject);
    procedure TNRight(Sender: TObject);
    procedure TNLeft(Sender: TObject);
    procedure TNShortLeft(Sender: TObject);
    procedure TNShortRight(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    MI: TMenuItem;
    FSendedTime : TTime;
    Locked      : integer;
    FCaption    : string;
    procedure SetSendedTime(ATime : TTime);
    { Private declarations }
    function  SetCurrentMsg(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
    function  MaxTimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
    procedure OnTopClick(Sender: TObject);
    Procedure LoadDesktop(DSK : TSectionStrings);
    Procedure SaveDesktop(DSK : TSectionStrings);
  public
    { Public declarations }
    property  SendedTime: TTime read FSendedTime write SetSendedTime;
//    property  CurrentTime : TTime;
    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
  end;

var
  TimeCommander: TTimeCommander;

implementation

uses
  UMain, ModelingSession, ULanguage, Phrase, UCMConsts, UDebug,
  UCorpus, UScheme, DataSources;

{$R *.DFM}

Procedure TTimeCommander.LoadDesktop(DSK : TSectionStrings);
Begin
  DSK.ReadSection('TimeNavigator',nil);
  if DSK.ReadBoolean('Visible',Visible) then Show else Hide;
  ClientWidth :=DSK.ReadInteger('ClientWidth' ,ClientWidth );
  ClientHeight:=DSK.ReadInteger('ClientHeight',ClientHeight);
  Top         :=DSK.ReadInteger('Top'   ,Top   );
  Left        :=DSK.ReadInteger('Left'  ,Left  );
  Width       :=DSK.ReadInteger('Width' ,Width );
  if DSK.ReadBool('OnTop',(FormStyle=fsStayOnTop))
    then FormStyle:=fsStayOnTop
    else FormStyle:=fsNormal;
  TN.LoadDesktop(DSK);
End;

Procedure TTimeCommander.SaveDesktop(DSK : TSectionStrings);
Begin
  DSK.Clear;
  DSK.WriteBoolean('Visible',Visible);
  DSK.WriteInteger('Top'   ,Top   );
  DSK.WriteInteger('Left'  ,Left  );
  DSK.WriteInteger('Width' ,Width );
  DSK.WriteInteger('ClientWidth' ,ClientWidth );
  DSK.WriteInteger('ClientHeight',ClientHeight);
  DSK.WriteBool   ('OnTop'       ,(FormStyle=fsStayOnTop));
  TN.SaveDesktop(DSK);
  DSK.WriteSection('TimeNavigator',nil);
End;

Procedure TTimeCommander.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  FCaption:=Ph(phtnTitle);
  Caption:=FCaption;
  MI.Caption:=Ph(phOnTop);
  TN.LoadPhrase;
End;

Function  TTimeCommander.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmLoadModelingDesktop : LoadDesktop(TSectionStrings(Message.WParam));
    cmSaveModelingDesktop : SaveDesktop(TSectionStrings(Message.WParam));
    cmCloseModelingWindows: begin TN.Timer.Enabled:=False; if Visible then Hide; end;
  End;
End;

function  TTimeCommander.MaxTimeChanged(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
begin
  TN.MaxTime:=PTime(P1)^;
  SendAppMessage(cmMaxTimeChanging,Integer(P1));
  Result:=false;
end;

procedure TTimeCommander.SetSendedTime(ATime : TTime);
var
  t : TTime;
begin
  if (FSendedTime=ATime) or (aTime<0) or (aTime>MaxTime) then exit
    else FSendedTime:=ATime;
  t:=ATime;
  SendAppMessage(cmTimeChanging,Integer(@T));
  Dispatcher.SendMessage(Self, cmDrawTime, @T, nil, nil);
end;

procedure TTimeCommander.FormCreate(Sender: TObject);
begin
  TimeCommander:=Self;
  MI:= TMenuItem.Create(Self);
  MI.Caption := 'On top';
  MI.OnClick:=OnTopClick;
  TN.PopupMenu.Items.Add(MI);
  LoadPhrase;
  Dispatcher.AddMessageHandler(SetCurrentMsg, cmDrawTime);
  Dispatcher.AddMessageHandler(MaxTimeChanged, cmMaxTimeChanged);
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  Application.HookMainWindow(HandleEvent);
end;

function  TTimeCommander.SetCurrentMsg(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean;
begin
  Result:=false;
  if Locked>0 then exit else inc(Locked); { Если сам же и послал - не обрабатывать! }
  try
    TN.CurrentTime:=PTime(p1)^;
  finally
    dec(Locked);
  end;
end;

procedure TTimeCommander.FormDestroy(Sender: TObject);
begin
  TimeCommander:=nil;
  Application.UnHookMainWindow(HandleEvent);
  Dispatcher.DelHandler(SetCurrentMsg);
  Dispatcher.DelHandler(MaxTimeChanged);
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
end;

function TTimeCommander.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  Result:=false;
  CallHelp:=false;
  StartHelp(Self);
end;

procedure TTimeCommander.TNSend(Sender: TObject);
begin
//  if Locked>0 then exit;
  SendedTime:=TN.CurrentTime;
  Caption:=DelayToStrDelayPoint(FSendedTime,False)+' - '+FCaption;
end;

procedure TTimeCommander.OnTopClick(Sender: TObject);
begin
  with TMenuItem(Sender) do
    begin
      Checked:=not Checked;
      if Checked then FormStyle:=fsStayOnTop else FormStyle:=fsNormal;
    end;
end;

procedure TTimeCommander.TNRight(Sender: TObject);
Var
  I,J : integer;
  S   : TScheme;
  Cor : TCorpus;
  CT,T : TTime;
  E   : boolean;
  Function  aCheckTime(V : TBaseHistory) : boolean;
  Var
    TT : TTime;
  Begin
    Result:=False;
     V.GotoTime(CT,0);
    if not V.Go(hdNext) then exit;
    TT := V.GetCurrentTime;
    if TT<T then T:=TT;
    Result:=(T=CT+1);
    E:=Result;
  End;
begin
  if Not Assigned(DebugForm) then Exit;
  S:=DebugForm.AScheme;
  if Not Assigned(S) then Exit;

  T:=TN.MaxTime; E:=False; CT:=TN.CurrentTime;
  for i:=0 to S.CountContact-1 do
    if aCheckTime(S.Contact[i].ValueHistory) then Break;
  if Not E then
    For i:=0 to S.CountCorpus-1 do
      Begin
        Cor:=S.Corpus[i];
        for j:=0 to Cor.CountContact-1 do
          if aCheckTime(Cor.Contact[j].ValueHistory) then Break;
        if E then Break;
      End;
  TN.CurrentTime:=T;
end;

procedure TTimeCommander.TNLeft(Sender: TObject);
Var
  I,J : integer;
  S   : TScheme;
  Cor : TCorpus;
  CT,T : TTime;
  E   : boolean;
  Function  aCheckTime(V : TBaseHistory) : boolean;
  Var
    TT : TTime;
  Begin
    Result:=False;
    V.GotoTime(CT,0);
    if V.GetCurrentTime=CT then
      if not V.Go(hdPrevious) then exit;
    TT := V.GetCurrentTime;
    if TT>T then T:=TT;
    Result:=(T=CT-1);
    E:=Result;
  End;
begin
  if Not Assigned(DebugForm) then Exit;
  S:=DebugForm.AScheme;
  if Not Assigned(S) then Exit;

  T:=0; E:=False; CT:=TN.CurrentTime;
  for i:=0 to S.CountContact-1 do
    if aCheckTime(S.Contact[i].ValueHistory) then Break;
  if Not E then
    For i:=0 to S.CountCorpus-1 do
      Begin
        Cor:=S.Corpus[i];
        for j:=0 to Cor.CountContact-1 do
          if aCheckTime(Cor.Contact[j].ValueHistory) then Break;
        if E then Break;
      End;
  TN.CurrentTime:=T;
end;

procedure TTimeCommander.TNShortLeft(Sender: TObject);
begin
  TN.CurrentTime:=TN.CurrentTime-TN.Step;
end;

procedure TTimeCommander.TNShortRight(Sender: TObject);
begin
  TN.CurrentTime:=TN.CurrentTime+TN.Step;
end;

procedure TTimeCommander.FormActivate(Sender: TObject);
begin
  FocusControl(TN.Scroll); 
end;

end.
