unit UFirst;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Buttons;

type
  TFormFirst = class(TForm)
    ButtonTeachEditing: TSpeedButton;
    ButtonTeachModeling: TSpeedButton;
    Image1: TImage;
    Image2: TImage;
    TextEditing: TStaticText;
    EditEnglish: TRadioButton;
    EditRussian: TRadioButton;
    TextModeling: TStaticText;
    CheckHide: TCheckBox;
    ButtonClose: TButton;
    ButtonSlide: TSpeedButton;
    TextSlide: TStaticText;
    procedure EditEnglishClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ButtonTeachEditingClick(Sender: TObject);
  private
    { Private declarations }
    FShow : boolean;
  public
    { Public declarations }
    Procedure   LoadPhrase;
    Constructor Create_;
  end;

var
  FormFirst: TFormFirst;

function ShowWelcome : boolean;

implementation

{$R *.DFM}
Uses
  Registry, UConsts, UMain, UHelp, UTeach;

function ShowWelcome : boolean;
begin
  try
    TFormFirst.Create_.Release;
    result := True;
  except
    result := False;
    if Application.Terminated then abort;
  end;
end;

procedure   TFormFirst.LoadPhrase;
begin
  Caption:=cProduct;
  if EditEnglish.Checked then
    begin
      TextEditing .Caption:='Education with editing facilities in incremental mode';
      TextModeling.Caption:='Education by governing modeling and facilities an analysis in incremental mode';
      TextSlide   .Caption:='Demonstrations of system possibility';
      CheckHide   .Caption:='Don''t show this window again';
      ButtonClose .Caption:='Close';
    end else
  if EditRussian.Checked then
    begin
      TextEditing .Caption:='Обучение средствам редактирования в пошаговом режиме';
      TextModeling.Caption:='Обучение управлению моделированием и средствами анализа в пошаговом режиме';
      TextSlide   .Caption:='Демонстрация возможностей системы';
      CheckHide   .Caption:='Не показывать это окно снова';
      ButtonClose .Caption:='Закрыть';
    end
  else
    begin
      TextEditing .Caption:='';
      TextModeling.Caption:='';
    end;
end;

procedure TFormFirst.EditEnglishClick(Sender: TObject);
begin
  LoadPhrase;
end;

Constructor TFormFirst.Create_;
var
  R : TRegistry;
  S : string;
begin
  fShow := True;
  Create(nil);
  try
    R := TRegistry.Create;
    try
      R.RootKey := HKEY_CURRENT_USER;
      R.OpenKey('Software\'+CProduct,True);
      try
        FShow:=R.ReadBool('Intro');
		//if CompareText(R.ReadString('Language'),'RUSSIAN')=0 then EditRussian.Checked:=True
		//else EditEnglish.Checked:=True;
		if CompareText(R.ReadString('Language'),'ENGLISH')=0 then EditEnglish.Checked:=True
		else EditRussian.Checked:=True;
	  except
		try
		  //R.WriteBool('Intro',True);
		  R.WriteBool('Intro', False);
		  EditRussian.Checked:=True;
		except end;
      end;
    finally
      R.Free;
    end;
  except
  end;
  try
	S:=ExtractFilePath(ParamStr(0));
	EditRussian.Enabled:=FileExists(S+'russian.lng');
	EditEnglish.Enabled:=FileExists(S+'english.lng');
	if not EditRussian.Enabled and not EditEnglish.Enabled then
	  begin
		Application.HandleException(Exception.Create('Not found language file (lng)'));
		Application.Terminate;
		abort;
	  end;
	if EditEnglish.Enabled then EditEnglish.Checked:=True
	  else
	if EditRussian.Enabled then EditRussian.Checked:=True;
  except
  end;
  if not FShow then Abort;

  LoadPhrase;

  // для студенческой версии при первом запуске устанавливаем все по-умлчанию
  MainForm.LNGName:='RUSSIAN';
  MainForm.ReloadPhrase;
  exit; // не показываем диалоги первоначальной настройки системы

  if ShowModal <> mrOk then abort;

  try
    R:=TRegistry.Create;
    try
      R.RootKey:=HKEY_CURRENT_USER;
      R.OpenKey('Software\'+CProduct,True);
      if CheckHide.Checked then
        R.WriteBool('Intro',False);
      if EditEnglish.Checked then S:='English'
        else S:='Russian';
      R.WriteString('Language',S);
      MainForm.LNGName:=S;
      MainForm.ReloadPhrase;
    finally
      R.Free;
    end;
  except
  end;
  Case Tag of
    1 : StartTeach(ExtractFilePath(ParamStr(0))+'..\Help\'+MainForm.LNGName+'\Teach\Editing\');
    2 : StartTeach(ExtractFilePath(ParamStr(0))+'..\Help\'+MainForm.LNGName+'\Teach\Modeling\');
    3 : StartHelp(ExtractFilePath(ParamStr(0))+'..\Help\'+MainForm.LNGName+'\Demo\Default.htm');
    else abort;
  end;
end;

procedure TFormFirst.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=27 then ModalResult:=mrCancel;
end;

procedure TFormFirst.ButtonTeachEditingClick(Sender: TObject);
begin
  Tag:=TButton(Sender).Tag;
  ModalResult:=mrOK;
end;

end.
