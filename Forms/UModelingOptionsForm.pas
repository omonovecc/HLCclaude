unit UModelingOptionsForm;

interface

uses
  {$IFDEF Debug} MemoryWizard, {$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, UHelp, ComCtrls, Menus, Keys,
  EnvOptionsForm, Spin, SpinLongEdit, EditDelay;

type
  TModelingOptions = class(TForm)
    Panel: TPanel;
    ButtonOk: TButton;
    UseTest: TCheckBox;
    UseSubTest: TCheckBox;
    StoreTrace: TCheckBox;
    GroupSaveRange: TGroupBox;
    LabelFrom: TLabel;
    LabelTo: TLabel;
    EditTo: TEditDelay;
    EditFrom: TEditDelay;
    CheckSaveTraceRange: TCheckBox;
    GroupTime: TGroupBox;
    CheckNonstopmodeling: TCheckBox;
    LabelTimeLimit_: TLabel;
    TimeLimit: TEditDelay;
    CheckRealTime: TCheckBox;
    CheckUpdate: TCheckBox;
    ButtonCancel: TButton;
    CheckLoadWInterDesktop: TCheckBox;
    CheckLoadDesktop: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    function  FormHelp(Command: Word; Data: Integer; var CallHelp: Boolean): Boolean;
    procedure FormActivate(Sender: TObject);
    procedure ButtonOkClick(Sender: TObject);
    procedure TimeLimitKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure CheckSaveTraceRangeClick(Sender: TObject);
    procedure CheckNonstopmodelingClick(Sender: TObject);
  public
    Function  HandleEvent(var Message: TMessage) : boolean;
    Procedure LoadPhrase;
  end;

function EditOptionsComplete:boolean;

var
  ModelingOptions: TModelingOptions;

implementation

uses
  UMain, UCMConsts, ULanguage, Phrase;

{$R *.DFM}

function EditOptionsComplete:boolean;
begin
  try
    With TModelingOptions.Create(nil) do
      try
        LoadPhrase;
        Result:=ShowModal=mrOk;
      finally
        Release;
      end;
  except
    Result:=False;
  End;
end;

Function  TModelingOptions.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
  End;
End;

Procedure TModelingOptions.LoadPhrase;
Begin
                        Caption:=Ph(phmeoModelingOptions);
  UseTest              .Caption:=Ph(phmeoUseTestFile);
  UseSubTest           .Caption:=Ph(phmeoUseSubTestFiles);
  StoreTrace           .Caption:=Ph(phmeoSaveTrace);
  CheckNonstopModeling .Caption:=Ph(phmeoNoneStopModeling);
  CheckRealTime        .Caption:=Ph(phmeoRealTimeModeling);
  LabelTimeLimit_      .Caption:=Ph(phmeoTimeLimit);
  CheckUpdate          .Caption:=Ph(phmeoUpdateAlways);
  CheckLoadWInterDesktop.Caption:=Ph(phmeoLoadWInterDesktop);
  CheckLoadDesktop     .Caption:=Ph(phmeoLoadDesktop);
  {$IFNDEF WithWInter}
  CheckLoadWInterDesktop.Visible:=False;
  {$ENDIF}
  ButtonOk             .Caption:=Ph(phOk                     );

  CheckSaveTraceRange  .Caption:=Ph(phmeoSaveTraceInRange);
  CheckSaveTraceRange.Width:=Canvas.TextWidth(CheckSaveTraceRange.Caption+'Wg');
  CheckNonstopModeling.Width:=Canvas.TextWidth(CheckNonstopModeling.Caption+'Wg');
  LabelFrom            .Caption:=Ph(phmeoSaveFrom);
  LabelTo              .Caption:=Ph(phmeoSaveTo  );

  ButtonCancel         .Caption:=Ph(phCancel);
End;

procedure TModelingOptions.FormCreate(Sender: TObject);
begin
  {$IFDEF Debug} RegObj(Self); {$ENDIF}
  CheckSaveTraceRangeClick(Self);
  Application.HookMainWindow(HandleEvent);
end;

procedure TModelingOptions.FormDestroy(Sender: TObject);
begin
  Application.UnHookMainWindow(HandleEvent);
  {$IFDEF Debug} UnRegObj(Self); {$ENDIF}
end;

function TModelingOptions.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  Result:=false;
  CallHelp:=false;
  StartHelp(Self);
end;

procedure TModelingOptions.FormActivate(Sender: TObject);
begin
  try ActiveControl:=TimeLimit; //ButtonOk;
  except End;
  UseTest.Checked:=Options.UseTest;
  UseSubTest.Checked:=Options.UseSubTest;
  StoreTrace.Checked:=Options.SaveTrace;
  TimeLimit.DelayFull:=Options.TimeLimit;
  CheckRealTime.Checked:=Options.RealTime;
  CheckUpdate.Checked:=Options.UpdateAlways;
  CheckNonstopModeling.Checked:=Options.NonestopModeling;

  CheckSaveTraceRange.Checked:=Options.SaveTraceInRange;
  EditFrom.DelayFull:=Options.SaveFrom;
  EditTo.DelayFull:=Options.SaveTo;
  CheckLoadWInterDesktop.Checked:=True;
  CheckLoadDesktop.Checked:=True;

  CheckNonstopmodelingClick(nil);
  CheckSaveTraceRangeClick(nil);
end;

procedure TModelingOptions.ButtonOkClick(Sender: TObject);
begin
  Options.UseTest:=UseTest.Checked;
  Options.UseSubTest:=UseSubTest.Checked;
  Options.SaveTrace:=StoreTrace.Checked;
  Options.TimeLimit:=TimeLimit.Delay;
  Options.RealTime:=CheckRealTime.Checked;
  Options.UpdateAlways:=CheckUpdate.Checked;
  Options.NonestopModeling:=CheckNonstopModeling.Checked;
  Options.SaveTraceInRange:=CheckSaveTraceRange.Checked;
  Options.SaveFrom:=EditFrom.Delay;
  Options.SaveTo:=EditTo.Delay;
  Options.LoadWInterDesktop:=CheckLoadWInterDesktop.Checked;
  Options.LoadDesktop:=CheckLoadDesktop.Checked;
  With Options do
    if SaveFrom>SaveTo then SaveTo:=SaveFrom;
end;

procedure TModelingOptions.TimeLimitKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  case Key of
    vk_Return : Begin
                  ButtonOkClick(Self);
                  ModalResult:=mrOk;
                End;
    vk_Escape : ModalResult:=mrCancel;
  end;
end;

procedure TModelingOptions.CheckSaveTraceRangeClick(Sender: TObject);
  Procedure aSet(F : boolean);
  Begin
    LabelFrom.Enabled:=F;
    EditFrom.Enabled:=F;
    LabelTo.Enabled:=F;
    EditTo.Enabled:=F;
  End;
begin
  aSet(CheckSaveTraceRange.Checked);
end;

procedure TModelingOptions.CheckNonstopmodelingClick(Sender: TObject);
  Procedure aSet(F : boolean);
  Begin
    LabelTimeLimit_.Enabled:=F;
    TimeLimit.Enabled:=F;
  End;
begin
  aSet(Not CheckNonStopModeling.Checked);
end;


end.
