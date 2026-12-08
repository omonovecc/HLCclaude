unit UAnnotateForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, ExtCtrls, UFormDesktop,
  UHelp, 
  USecConsts, USections, Menus, OleCtrls, SHDocVw;

type
  TAnnotateForm = class(TForm)
    PanelButtons: TPanel;
    ButtonBackward: TButton;
    ButtonForward: TButton;
    ButtonFresh: TButton;
    ButtonStop: TButton;
    HelpHTML: TWebBrowser;
    PopupMenu1: TPopupMenu;
    MCancel: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure EditorKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
  private
    { Private declarations }
  public
    { Public declarations }
    Name,FileName,ProjectName : string;
    Procedure NewAnnotate(aProjectName,aName,aFileName : string);
    Procedure UpdateAnnotate;
    Procedure UpdateTitle;
    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
  end;

var
  AnnotateForm: TAnnotateForm;

Procedure AnnotationEditor(FileName : string);

implementation

{$R *.DFM}
Uses
  Registry, 
  UProject, UCorpus, UMain, UCMConsts, UConsts, Phrase, ULanguage,
  USystem;

function StartApp(AParams : string) : boolean;
var
  StartupInfo       : TStartupinfo;
  ProcessInfo       : TProcessInformation;
  ProcInfoPtr       : PProcessInformation;
begin
  FillChar(StartupInfo,Sizeof(StartupInfo),#0);
  StartupInfo.cb := Sizeof(StartupInfo);
  StartupInfo.dwFlags := STARTF_USESHOWWINDOW;
  StartupInfo.wShowWindow := SW_SHOWNORMAL;
  ProcInfoPtr := @ProcessInfo;
  Result := CreateProcess(nil,
                   PChar(aParams),
                   nil,
                   nil,
                   false,
                   CREATE_NEW_CONSOLE or NORMAL_PRIORITY_CLASS,
                   nil,
                   nil,
                   Startupinfo,
                   ProcInfoPtr^);
//  if Result and Wait then WaitForSingleObject(ProcInfoPtr^.hProcess,INFINITE);
end;

Procedure AnnotationEditor(FileName : string);
var
  FE,S : string;
  R : TRegistry;

  Function  aOpen(const Path : string) : boolean;
  var
    I : integer;
    S : string;
  begin
    Result:=False;
    if R.OpenKey(Path,False) then
      try
        if Not R.OpenKey('shell\Edit\command',False) then
          if Not R.OpenKey('shell\Open\command',False) then Exit;
        try
          S:=R.ReadString('');
          if Length(S)=0 then Exit;
          I:=Pos('%1',S);
          if I>0 then S:=Copy(S,1,I-1)+FileName+Copy(S,I+2,High(Integer))
            else S:=S+' '+FileName;
          StartApp(S);
          Result:=True;
      finally
        R.CloseKey;
      end;
    finally
      R.CloseKey;
    end;
  end;
begin
  try
    R:=TRegistry.Create;
    try
      FE:=ExtractFileExt(FileName);

      R.RootKey:=HKEY_CLASSES_ROOT;
      if R.OpenKey(FE,False) then
        begin
          try
            S:=R.ReadString('');
          finally
            R.CloseKey;
          end;
          if aOpen(S) then Exit;
        end;

      R.RootKey:=HKEY_CLASSES_ROOT;
      if aOpen(FE+'\') then Exit;
    finally
      R.Free;
    end;
  except
  end;
end;

procedure TAnnotateForm.FormCreate(Sender: TObject);
begin
  Name:='';
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
end;

Function  TAnnotateForm.HandleEvent(var Message: TMessage) : boolean;
Var
  DSK : TSectionStrings;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmSaveDesktop  :
      Begin
        DSK:=TSectionStrings(Message.WParam);
        FormGetDesktop(Self,TempDesktop);
        TempDesktop.SectionName:=secAnnotationWindow;
        DSK.Clear;
        DSK.WriteBool('OnTop',(FormStyle=fsStayOnTop));
        FormSaveDesktop(TempDesktop,DSK,False);
       End;
    cmLoadDesktop :
      Begin
        DSK:=TSectionStrings(Message.WParam);
        FormGetDesktop(Self,TempDesktop);
        TempDesktop.SectionName:=secAnnotationWindow;
        FormLoadDesktop(TempDesktop,DSK);
        FormSetDesktop(Self,TempDesktop);
        if DSK.ReadBool('OnTop',(FormStyle=fsStayOnTop)) then FormStyle:=fsStayOnTop
          else FormStyle:=fsNormal;
      End;
  End;
End;

Procedure TAnnotateForm.UpdateAnnotate;
//Var P : TProject;
Begin
{  Editor.Lines.Clear;
  UpdateTitle;
  P:=GetProject(ProjectName);
  if Not Assigned(P) then Exit;
  AnnotateToFile(P,FileName,TMPPath+flAnnViewFile);
  try
    if ExistFile(TMPPath+flAnnViewFile) then
      Editor.Lines.LoadFromFile(TMPPath+flAnnViewFile);
  except End;
  }
End;

Procedure TAnnotateForm.UpdateTitle;
Begin
  if Length(Name)>0 then Caption:=Name+' - ' else Caption:='';
  Caption:=Caption+Ph(phAnnotate);
End;

Procedure TAnnotateForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
  UpdateTitle;
End;

Procedure TAnnotateForm.NewAnnotate(aProjectName,aName,aFileName : string);
Begin
{  Editor.Lines.Clear;
  ProjectName:=aProjectName;
  Name       :=aName;
  FileName   :=SetExt(aFileName,AnnExt);
  if Visible then UpdateAnnotate;}
End;

procedure TAnnotateForm.FormShow(Sender: TObject);
begin
  UpdateAnnotate;
end;

function TAnnotateForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TAnnotateForm.EditorKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key=27 then Hide;
end;

end.
