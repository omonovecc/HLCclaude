unit TextImportWizardForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, UProjectInspector, Grids, Outline,
  DirOutln, FileCtrl, SelectDirForm, UProject, ULog2Pas, SystemPlus,
  Constants;

type
  TTextImportWizard = class(TForm)
    Panel1: TPanel;
    SourceGroupBox: TGroupBox;
    SourceNameEdit: TEdit;
    SourceNameLabel: TLabel;
    BrowseSourceButton: TButton;
    SubSourceCheckBox: TCheckBox;
    DestGroupBox: TGroupBox;
    Label1: TLabel;
    DestPrjComboBox: TComboBox;
    GoButton: TButton;
    CloseButton: TButton;
    OptionsGroupBox: TGroupBox;
    Label2: TLabel;
    LFExtEdit: TEdit;
    UseLF: TCheckBox;
    ExtensionEdit: TEdit;
    Panel2: TPanel;
    Info: TMemo;
    SourceExtensionsLabel: TLabel;
    DestPathLabel: TLabel;
    DestPathEdit: TEdit;
    DestPathBrowseButton: TButton;
    LabelDCCPath: TLabel;
    EditDCCPath: TEdit;
    Button1: TButton;
    procedure BrowseSourceButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure GoButtonClick(Sender: TObject);
    procedure DestPathBrowseButtonClick(Sender: TObject);
    procedure DestPrjComboBoxChange(Sender: TObject);
    procedure Button1Click(Sender: TObject);
  private
    { Private declarations }
    FLog: TLog2Pas;
    procedure ProcessFile(AFile: string; var ALog: TLog2Pas);
    procedure ProcessDirectory(ADir: string; var ALog: TLog2PAs);
{ True - если в качестве проекта-приемника указано создавать проект с именем католога }    
    function  GetAsFolder: boolean;
  public
    property  AsFolder: boolean read GetAsFolder;
    { Public declarations }
  end;

procedure ShowTextImportWizard;

implementation

uses
  Reformer;
  
{$R *.DFM}

function  TTextImportWizard.GetAsFolder: boolean;
begin
  Result:=DestPrjComboBox.ItemIndex=DestPrjComboBox.Items.Count-1;
end;

procedure TTextImportWizard.BrowseSourceButtonClick(Sender: TObject);
var
  s : string;
  d : boolean;
begin
  s:=GetSelected(True, D);
  if s='' then exit;
{  ExtensionEdit.Enabled:=D;
  SourceExtensionsLabel.Enabled:=D;
  SubSourceCheckBox.Enabled:=D;}
  SourceNameEdit.Text:=s;
  if AsFolder and (DestPathEdit.Text='') then
    DestPathEdit.Text:=ExtractFilePath(s);
end;

procedure TTextImportWizard.FormCreate(Sender: TObject);
var
  s : TStringList;
  i : integer;
begin
  s:=ProjectInspector.ProjectList;
  DestPrjComboBox.Clear;
  with DestPrjComboBox.Items do
    for i:=0 to S.Count-1 do
      Add(s[i]);
  DestPrjComboBox.Items.Add('as folder');
  DestPrjComboBox.ItemIndex:=S.Count;
end;

procedure TTextImportWizard.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TTextImportWizard.GoButtonClick(Sender: TObject);
var
  r: TextFile;
  i: integer;
begin
  GoButton.Enabled:=false;
  GoButton.Update;
  CloseButton.Enabled:=false;
  CloseButton.Update;
  try
    Info.Lines.Clear;
    if DestPathEdit.text<>'' then
      if not DirectoryExists(DestPathEdit.text) then
        raise exception.create(' аталог '+DestPathEdit.text+' не существует!');
    if FileExists(SourceNameEdit.Text) then
      ProcessFile(SourceNameEdit.Text, FLog)
    else
      if DirectoryExists(SourceNameEdit.Text) then
        ProcessDirectory(SourceNameEdit.Text, FLog);
  finally
    GoButton.Enabled:=true;
    CloseButton.Enabled:=true;
    FLog.Free;
    {$i-}
    System.Assign(r,DestPathEdit.text+'Report.txt'); Append(r);
    if IOResult<>0 then Rewrite(r);
    if IOResult=0 then
      try
        writeln(r);
        writeln(r,RepChar('_',77));
        writeln(r,'Generated ',DateToStr(Now),' ',sysutils.TimeToStr(Time),' by HLCCAD');
        writeln(r,'Source directory: ',SourceNameEdit.text,
                  '  ,Subfolders: ',SubSourceCheckBox.Checked,
                  '  ,Extension: ',ExtensionEdit.text);
        writeln(r,'Destination directory: ',DestPathEdit.text);
        writeln(r,'Build delphi-models: ',UseLF.Checked,
                  '  LF-Extension: ',LFExtEdit.text);
        writeln(r,'Delphi compiler: ',EditDCCPath.text);
        writeln(r,RepChar('*',77));
        for i:=0 to Info.Lines.Count-1 do
          writeln(r, Info.Lines[i]);
      finally
        System.Close(r);
      end;
  end;
end;

procedure TTextImportWizard.ProcessDirectory(ADir: string; var ALog: TLog2PAs);
var
  S : TSearchRec;
  R : integer;
begin
  Info.Lines.add('Directory: '+ADir);
{ Process files }
  R := FindFirst(ADir+'\*.'+ExtensionEdit.Text, faAnyFile, S);
  try
    while R = 0 do
    begin
      if S.Attr and faDirectory=0 then
        ProcessFile(ADir+'\'+S.Name, ALog);
      R := FindNext(S);
    end;
  finally
    FindClose(S);
  end;

{ Process sub-directories }
  if not SubSourceCheckBox.Checked then exit;
  R := FindFirst(ADir+'\*.*', faDirectory, S);
  try
    while R = 0 do
    begin
      if S.Attr and faDirectory<>0 then
        if (S.Name<>'.') and (S.Name<>'..') then
          ProcessDirectory(ADir+'\'+S.Name, ALog);
      R := FindNext(S);
    end;
  finally
    FindClose(S);
  end;
end;

procedure TTextImportWizard.DestPathBrowseButtonClick(Sender: TObject);
var
  s : string;
  d : boolean;
begin
  s:=GetSelected(False, D);
  if not d or (s='') then exit;
{  ExtensionEdit.Enabled:=D;
  SourceExtensionsLabel.Enabled:=D;
  SubSourceCheckBox.Enabled:=D;}
  DestPathEdit.Text:=s;
end;

procedure TTextImportWizard.ProcessFile(AFile: string; var ALog: TLog2PAs);
var
  s, p, n : string; { ProjectName }
  i       : integer;
begin
  if FileExists(ChangeFileExt(AFile, LogicFunctionExtension)) then
    Info.Lines.add('File: '+AFile+' ['+LogicFunctionExtension+']')
  else
    Info.Lines.add('File: '+AFile);
  if AsFolder then
    begin { as folder }
      p:=ExtractFilePath(AFile);
      if p<>'' then
        begin
          if p[length(p)]='\' then SetLength(p,length(p)-1);
          i:=length(p);
          while i>0 do if p[i]='\' then break else dec(i);
          if i>0 then
            p:=Copy(p,i+1, High(integer));
        end;
      s:=DestPathEdit.text;
      if s<>'' then
        if s[length(s)]<>'\' then s:=s+'\';
      p:=s+p+'.prj';
    end
  else
    p:=GetProjectFileNameAt(DestPrjComboBox.ItemIndex);
  n:=ExtractFileName(AFile);
  i:=length(n); { ”брать расширение }
  while i>0 do if n[i]='.' then break else dec(i);
  if i>0 then n:=Copy(n,1,i-1);
  TReformer.Create(p, n, AFile, EditDCCPath.Text, ALog, UseLF.Checked);
end;

procedure TTextImportWizard.DestPrjComboBoxChange(Sender: TObject);
begin
  DestPathLabel.Enabled:=AsFolder;
  DestPathEdit.Enabled:=DestPathLabel.Enabled;
  DestPathBrowseButton.Enabled:=DestPathLabel.Enabled;
end;

procedure ShowTextImportWizard;
var
  TIW: TTextImportWizard;
begin
  Application.CreateForm(TTextImportWizard, TIW);
  TIW.ShowModal;
  TIW.Release;
end;


procedure TTextImportWizard.Button1Click(Sender: TObject);
var
  s : string;
  d : boolean;
begin
  s:=GetSelected(True, D);
  if not d or (s='') then exit;
  SourceNameEdit.Text:=s;
end;

end.
