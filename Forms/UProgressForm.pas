unit UProgressForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, Gauges, ExtCtrls, ComCtrls, ImgList;

type
  TProgressEvent = function (sender : TObject) : boolean of object;
  TProgressStatus = (psNone,psWarning,psError);

  TProgressForm = class(TForm)
    Timer: TTimer;
    Log: TMemo;
    PanelMain: TPanel;
    PanelBar: TPanel;
    ButtonCancel: TBitBtn;
    ProgressBar: TProgressBar;
    ImageList: TImageList;
    CheckClose: TCheckBox;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure TimerTimer(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
    FCaption  : string;
    FItemName : string;
    fCloseOnFinish : boolean;
    FLog      : TStrings;
    FStatus   : TProgressStatus;
    Procedure   SetItemName(S : string);
    Procedure   SetPosition(I : integer);
    Procedure   SetMaxPos(I : integer);
    Procedure   SetOnTop(F : boolean);
    Function    Start(aProcess : TProgressEvent) : boolean;
    procedure   SetProgressStatus(P : TProgressStatus);
  public
    { Public declarations }
    property ItemName  : string  read  FItemName write SetItemName;
    property Position  : integer write SetPosition;
    property MaxPos    : integer write SetMaxPos;
    property OnTop     : boolean write SetOnTop;
    property Status    : TProgressStatus read FStatus write SetProgressStatus;
    property CloseOnFinish : boolean write fCloseOnFinish;

    Constructor Create__(aCaption : string; aProcess : TProgressEvent);
    Constructor Create_(aCaption : string; aProcess : TProgressEvent; var aLog : TStrings);
    Function    Continue : boolean;
    Procedure   Progress;
  end;

var
  ProgressForm: TProgressForm;

Procedure ShowProgress(Caption : string; Process : TProgressEvent); overload;
Procedure ShowProgress(Caption : string; Process : TProgressEvent; var aLog : TStrings); overload;

implementation

{$R *.DFM}
Uses
  uDesktop,
  EnvOptionsForm,
  ULanguage, Phrase;

Procedure ShowProgress(Caption : string; Process : TProgressEvent); overload;
Begin
  TProgressForm.Create__(Caption,Process).Release;
End;

Procedure ShowProgress(Caption : string; Process : TProgressEvent; var aLog : TStrings); overload;
Begin
  TProgressForm.Create_(Caption,Process,aLog).Release;
End;

procedure   TProgressForm.SetProgressStatus(P : TProgressStatus);
var I : integer;
begin
  FStatus:=P;
  I:=Ord(P);
  if (I>0) and (I<=ImageList.Count) then
    ImageList.GetBitmap(I-1,ButtonCancel.Glyph)
  else
    ButtonCancel.Glyph.FreeImage;
  ButtonCancel.Invalidate;
end;

Procedure   TProgressForm.SetItemName(S : string);
Begin
  FItemName:=S;
  Caption:=FCaption+S;
  Update;
End;

Procedure   TProgressForm.SetPosition(I : integer);
Begin
  ProgressBar.Position:=I;
  ProgressBar.Update;
End;

Procedure   TProgressForm.Progress;
Begin
  ProgressBar.Position:=ProgressBar.Position+1;
  ProgressBar.Update;
End;

Procedure   TProgressForm.SetMaxPos(I : integer);
Begin
  ProgressBar.Max:=I;
End;

Function    TProgressForm.Start(aProcess : TProgressEvent) : boolean;
Var
  SaveCursor  : TCursor;
begin
  CancelDrag;
  CheckClose.Caption:=Ph(phCloseAfterFinished);
  SaveCursor := Screen.Cursor;
  Screen.Cursor := crDefault;
  OnDeactivate:=FormDeactivate;
  try
    Include(FFormState, fsModal);
    try
      ShowWindow(Self);
      SendMessage(Handle, CM_ACTIVATE, 0, 0);
      ModalResult:=0;

      Result:=aProcess(Self);

      OnDeactivate:=nil;
      SendMessage(Handle, CM_DEACTIVATE, 0, 0);
    finally
      Exclude(FFormState, fsModal);
      OnDeactivate:=nil;
      Hide;
    end;
  finally
    Screen.Cursor:=SaveCursor;
  End;
  Result:=(Status=psNone);
{  if (not CheckClose.Checked or ((Status<>psNone) and not Options.CMDMode)) and not fCloseOnFinish then
    begin
      ButtonCancel.Caption:='Ok';
      ShowModal;
    end;}
end;

Constructor TProgressForm.Create__;
begin
  Create(nil);
  FCaption:=aCaption;
  Caption:=aCaption;
  Log.Visible:=False;
  fCloseOnFinish:=True;
  Start(aProcess);
end;

Constructor TProgressForm.Create_;
var
  F : boolean;
Begin
  Create(nil);
  FCaption:=aCaption;
  Caption:=aCaption;
  fCloseOnFinish:=True;

  FLog:=aLog;
  try
    Log.Lines.Text:=FLog.Text;
    aLog:=Log.Lines;
    F:=not Start(aProcess);
    if (not CheckClose.Checked) or (F and not Options.CMDMode) or not fCloseOnFinish then
      begin
        ButtonCancel.Caption:='Ok';
        ShowModal;
        fCloseOnFinish:=True;
      end;
  finally
    aLog:=FLog;
    aLog.Text:=Log.Text;
  end;
End;

Function    TProgressForm.Continue : boolean;
Begin
  Application.ProcessMessages;
  if Application.Terminated then ModalResult:=mrCancel;
  Result:=ModalResult=mrNone;
End;

procedure TProgressForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if ModalResult=mrNone then
    Begin
      Action:=caNone;
      ModalResult:=mrCancel;
    End;
end;

procedure TProgressForm.TimerTimer(Sender: TObject);
begin
  Application.ProcessMessages;
end;

Procedure   TProgressForm.SetOnTop(F : boolean);
begin
  if F then FormStyle:=fsStayOnTop
    else FormStyle:=fsNormal;
end;

procedure TProgressForm.FormDeactivate(Sender: TObject);
begin
  SetFocus;
end;

procedure TProgressForm.FormCreate(Sender: TObject);
begin
  CloseOnFinish:=True;
end;

end.
