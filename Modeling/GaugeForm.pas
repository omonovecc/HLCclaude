unit GaugeForm;

interface

uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Gauges, ExtCtrls;

type
  TGaugeForm = class(TForm)
    Panel1: TPanel;
    Gauge1: TGauge;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    function  GetMaxValue:integer;
    procedure SetMaxValue(AValue : integer);
    function  GetProgress:integer;
    procedure SetProgress(AValue : integer);
  public
    { Public declarations }
    property MaxValue:integer read GetMaxValue write SetMaxValue;
    property Progress:integer read GetProgress write SetProgress;
  end;

const
  Gauge : TGaugeForm = nil;

procedure OpenGauge(const S : string);
procedure CloseGauge;

implementation

uses
  uDesktop;
{$R *.DFM}

function  TGaugeForm.GetMaxValue:integer;
begin
  GetMaxValue:=Gauge1.MaxValue;
end;

procedure TGaugeForm.SetMaxValue(AValue : integer);
begin
  Gauge1.MaxValue:=AValue;
end;

function  TGaugeForm.GetProgress:integer;
begin
  GetProgress:=Gauge1.Progress;
end;

procedure TGaugeForm.SetProgress(AValue : integer);
begin
  Gauge1.Progress:=AValue;
end;

procedure OpenGauge(const S : string);
begin
  if not Assigned(Gauge) then Application.CreateForm(TGaugeForm,Gauge);
  if not Assigned(Gauge) then exit;
  Gauge.Caption:=s;
  Gauge.Progress:=0;
  ShowWindow(Gauge);
end;

procedure CloseGauge;
begin
  if Assigned(Gauge) then
    begin
      Gauge.Close;
      Gauge.Free;
      Gauge:=nil;
    end;
end;

procedure TGaugeForm.FormCreate(Sender: TObject);
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
end;

procedure TGaugeForm.FormDestroy(Sender: TObject);
begin
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
end;

end.
