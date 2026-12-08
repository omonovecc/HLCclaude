unit CompileProcessForm;

interface

uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, Gauges, SystemPlus, EditDelay;

type
  TCompileProcess = class(TForm)
    PanelMain: TPanel;
    GaugePanel: TPanel;
    Gauge: TGauge;
    PanelCompileParam: TPanel;
    PanelWarnings: TPanel;
    LabelWarnings: TLabel;
    WarningsLabel: TLabel;
    PanelErrors: TPanel;
    LabelErrors: TLabel;
    ErrorsLabel: TLabel;
    PanelProject: TPanel;
    LabelProject: TLabel;
    ProjectNameLabel: TLabel;
    PanelCompiling: TPanel;
    LabelCompiling: TLabel;
    CompilingSchemeLabel: TLabel;
    PanelTotalDevice: TPanel;
    LabelTotalDevice: TLabel;
    TotalDevicesLabel: TLabel;
    PanelAction: TPanel;
    LabelAction: TLabel;
    ActionLabel: TLabel;
    StopButton: TButton;
    procedure StopButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    FErrors,
    FWarnings,
    FTotalDevices : integer;
    FActions : TStringList;
    FTreeDeviceCount : integer;
    FHideDisabled: boolean; // Disable HideForm method.
    procedure SetErrors(n : integer);
    procedure SetWarnings(n : integer);
    procedure SetTotalDevices(n : integer);
    procedure SetProjectName(AName : string);
    procedure SetSchemeName(AName : string);
  public
    property HideDisabled: boolean read FHideDisabled write FHideDisabled;
    procedure AddDevice;
    property TreeDeviceCount: integer read FTreeDeviceCount write FTreeDeviceCount;
    property ProjectName: string write SetProjectName;
    property SchemeName: string write SetSchemeName;
    property Warnings: integer read FWarnings write SetWarnings;
    property Errors: integer read FErrors write SetErrors;
    property TotalDevices: integer read FTotalDevices write SetTotalDevices;
    procedure Clear; { Очистить сообщения }
    procedure PushAction(AAction : string);
    procedure PopAction;
    procedure ShowForm;
    procedure HideForm;
    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
  end;

var
  CompileProcess: TCompileProcess;

implementation

Uses
  uDesktop,
  Modeling, EnvOptionsForm, Phrase, ULanguage, MultiLanguage;

{$R *.DFM}

Procedure TCompileProcess.LoadPhrase;
  Procedure aSetPhrase(Panel : TPanel; L,D : TLabel; P : string);
  Begin
    L.Caption:=P+':';
    D.AutoSize:=False;
    D.Left:=L.Left+L.Width+5;
    D.Width:=Panel.Width-D.Left-5;
  End;
Begin
  if Not IsLanguageLoaded then Exit;
  aSetPhrase(PanelProject    ,LabelProject      ,ProjectNameLabel    ,Ph(phcpProject      ));
  aSetPhrase(PanelProject    ,LabelProject      ,ProjectNameLabel    ,Ph(phcpProject      ));
  aSetPhrase(PanelCompiling  ,LabelCompiling    ,CompilingSchemeLabel,Ph(phcpCompiling    ));
  aSetPhrase(PanelTotalDevice,LabelTotalDevice  ,TotalDevicesLabel   ,Ph(phcpTotalDevices ));
  aSetPhrase(PanelAction     ,LabelAction       ,ActionLabel         ,Ph(phcpAction       ));
  aSetPhrase(PanelErrors     ,LabelErrors       ,ErrorsLabel         ,Ph(phcpErrors       ));
  aSetPhrase(PanelWarnings   ,LabelWarnings     ,WarningsLabel       ,Ph(phcpWarnings     ));

  Ph(phmcpCompile);
End;

Function  TCompileProcess.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if not FromMain(Message) then exit;
  case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  end;
End;

procedure TCompileProcess.AddDevice;
begin
  TotalDevices:=TotalDevices+1;
end;

procedure TCompileProcess.SetProjectName(AName : string);
begin
  ProjectNameLabel.Caption:=AName;
  ProjectNameLabel.Update;
end;

procedure TCompileProcess.SetSchemeName(AName : string);
begin
  CompilingSchemeLabel.Caption:=AName;
  CompilingSchemeLabel.Update;
end;

procedure TCompileProcess.SetErrors(n : integer);
begin
  FErrors:=n;
  ErrorsLabel.Caption:=IntToStr(n);
  ErrorsLabel.UpDate;
end;

procedure TCompileProcess.SetWarnings(n : integer);
begin
  FWarnings:=n;
  WarningsLabel.Caption:=IntToStr(n);
  WarningsLabel.Update;
end;

procedure TCompileProcess.SetTotalDevices(n : integer);
begin
  FTotalDevices:=n;
  if n mod 57=0 then
    begin
      TotalDevicesLabel.Caption:=IntToStr(n);
      TotalDevicesLabel.Update;
    end;
end;

procedure TCompileProcess.Clear;
begin
  ProjectNameLabel.Caption:='';
  CompilingSchemeLabel.Caption:='';
  FActions.Clear;
  Gauge.MinValue:=0;
  Gauge.MaxValue:=0;
  ActionLabel.Caption:='';
  TotalDevices:=0;
  Warnings:=0;
  Errors:=0;
end;

procedure TCompileProcess.StopButtonClick(Sender: TObject);
begin
  StopModeling:=true;
end;

procedure TCompileProcess.FormCreate(Sender: TObject);
begin
  LoadPhrase;
  FActions:=TStringList.Create;
{$IFDEF Debug}
  RegObj(Self);
{$ENDIF}
  Application.HookMainWindow(HandleEvent);
end;

procedure TCompileProcess.PushAction(AAction : string);
begin
  FActions.Add(AAction);
  ActionLabel.Caption:=AAction;
  ActionLabel.Update;
end;

procedure TCompileProcess.PopAction;
begin
  if FActions.Count>0 then
    FActions.Delete(FActions.Count-1);
  if FActions.Count>0 then
    ActionLabel.Caption:=FActions[FActions.Count-1]
  else
    ActionLabel.Caption:='';
  Gauge.MinValue:=0;
  Gauge.MaxValue:=0;
  Gauge.Progress:=0;
  ActionLabel.Update;
end;

procedure TCompileProcess.ShowForm;
begin
  if Options.CLMode then Exit;
//  Clear;
  ShowWindow(Self);
  Update;
end;

procedure TCompileProcess.HideForm;
begin
  if HideDisabled then exit;
//  Clear;
  Hide;
end;

procedure TCompileProcess.FormDestroy(Sender: TObject);
begin
{$IFDEF Debug}
  UnRegObj(Self);
{$ENDIF}
  Application.UnHookMainWindow(HandleEvent);
end;

procedure TCompileProcess.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if Action<>caHide then exit;
  HideDisabled:=false;
end;

end.
