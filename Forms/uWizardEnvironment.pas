unit uWizardEnvironment;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, IntTypes,
  OleCtrls, SHDocVw, IniFiles, uSecConsts, StdCtrls, ExtCtrls, uComExt, ComObj;

type
  TFormWizardEnvironment = class(TForm)
    WebBrowser: TWebBrowser;
    PanelOptions: TPanel;
    CheckDntShow: TCheckBox;
    procedure WebBrowserBeforeNavigate2(Sender: TObject;
      const pDisp: IDispatch; var URL, Flags, TargetFrameName, PostData,
      Headers: OleVariant; var Cancel: WordBool);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    RootPath : string;
    LinkURL : string;
    Loading : boolean;
  end;

var
  FormWizardEnvironment: TFormWizardEnvironment;

function  ChooseEnvironment : string;
procedure ChooseDeviceForRun;

implementation

uses uSystem, uConsts, uMain, uHelp, uProject, uResourceFile, uProjectInspector, uCorpus,
  uStrs, Shadow, Keys, Phrase, uLanguage, EnvOptionsForm;

{$R *.DFM}

function  SelectLink(const Caption, RegKey, FileName, RootPath : string) : string;
var
  F : TFormWizardEnvironment;
  s : string;
begin
  f := TFormWizardEnvironment.Create(nil);
  try
    f.Caption := Caption;
    f.CheckDntShow.Caption := Ph(phDontShowAgain);
    f.PanelOptions.Visible := not Options.WizardMode;
    f.Loading := True;

    s := GetRegStr(RegKey+'Last', '', False);
    if s <> '' then s := '#'+StrToID(s);
    f.RootPath := RootPath;
    f.WebBrowser.Navigate(FileName+s);
    f.Loading := False;
    if f.ShowModal <> mrOk then result := ''
      else result := f.LinkURL;
    if result <> '' then
      SetRegStr(RegKey+'Last', result);
    if not Options.WizardMode then
      if f.CheckDntShow.Checked then
        SetRegBoolean(RegKey, False);
  finally
    f.Release;
  end;
end;

procedure ChooseDeviceForRun;
var
  i, j, k, l : integer;
  p : TProject;
  pi : TProjectItem;
  slink, s, sColor : string;
  c : TCorpus;
  HT : TStringList;
begin
  if not Options.WizardMode then
    if not GetRegBoolean('ShowDeviceForRun', True, True) then exit;
  HT := TStringList.Create;
  try
    HT.Text := HT_Head+' bgcolor=#FFFFFF topmargin="0" bottommargin="0" leftmargin="0" rightmargin="0">';
    HT.Add('<table bgcolor=#000000 border="0" cellSpacing=1 cellPadding=8 width="99%" border=0><FONT face=tahoma,arial,helvetica,sans-serif size=2>');
    HT.Add('<tr><td valign="middle" align="middle" bgcolor=#F0B00F><small><b>'+Ph(phCaption)+'</td>');
    HT.Add('<td valign="middle" align="middle" width="100%" bgcolor=#F0B00F><small><b>'+Ph(phdeComments)+'</td></tr>');

    l := 0;
    for i := 0 to ListProject.Count-1 do
      begin
        p := ListProject[i];
        if not (TObject(p) is TProject) then continue;
        for j := 0 to p.ResFile.Index.Count-1 do
          begin
            s := TResourceItem(p.ResFile.Index[j]).Key;
            if (ExtractFileExt(s) <> PointExt) and (s <> ProjectRootName) then continue;
            pi := p.GetItem(s);
            try
              for k := 0 to pi.Count-1 do
                begin
                  if pi.Connect[k].Options and pifMain <> pifMain then continue;
                  try
                    c := ProjectInspector.LoadCorpus(p, pi.Connect[k].FileName);
                    try
                      s := GetValues(c.Comment, MainForm.LngName);
                    finally
                      c.Free;
                    end;
                    if HT.Count and 1 = 0 then sColor := '#F4EDE8' else sColor := '#5BB0BB';
                    slink := 'data://' + pi.Connect[k].ProjectName+'*'+pi.Connect[k].FileName + '*'+pi.Connect[k].Name;
                    HT.Add('<tr><td valign="top" bgcolor='+sColor+'><a name="' + StrToID(sLink) +
                      '" href="'+sLink+'">'+p.Caption+': '+pi.Connect[k].Name+'</a></td>');
                    HT.Add('<td valign="top" valign="top" width="100%" bgcolor='+sColor+'>'+s+'</td></tr>');
                    Inc(l);
                  except
                  end;
                end;
            finally
              pi.Free;
            end;
          end;
      end;
    if l = 0 then exit;
    HT.Add('</font></table>'+HT_Tail);
    s := ChangeFileExt(GetTempFileName, '.htm');
    HT.SaveToFile(s);

    s := SelectLink(Ph(phSelectDeviceForRun), 'ShowDeviceForRun', s, '');
    if s = '' then exit;

    Delete(s, 1, 7);
    i := Pos('*', s);
    sColor := Copy(s, 1, i-1);
    Delete(s, 1, i);
    i := Pos('*', s);
    try
      Run(sColor, Copy(s, 1, i-1), Copy(s, i+1, MaxInt));
    except
      if ViewMode = vmEdit then Options.WizardMode := False;
    end;
  finally
    HT.Free;
  end;
end;

function StringListSortCompare(List: TStringList; Index1, Index2: Integer): Integer;
var
  i1, i2 : integer;
begin
  i1 := Integer(List.Objects[Index1]); if i1 = 0 then i1 := List.Count;
  i2 := Integer(List.Objects[Index2]); if i2 = 0 then i2 := List.Count;
  result := i1 - i2;
  if result = 0 then
    result := CompareText(List[Index1], List[Index2]);
end;

function  ChooseEnvironment : string;
var
  i : integer;
  Files, HT : TStringList;
  sLink, sColor, sComment : string;
  INI : TINIFile;
  pdlg : IProgressDialog;
begin
  pdlg := CreateComObject(CLSID_ProgressDialog) as IProgressDialog;
  pdlg.SetTitle(Ph(phSearch_));
  pdlg.StartProgressDialog(0, nil, PROGDLG_NORMAL or PROGDLG_MODAL or PROGDLG_AUTOTIME or {PROGDLG_NOPROGRESSBAR or }PROGDLG_NOMINIMIZE, nil);
  pdlg.SetAnimation(HInstance, 101);

  result := '';
  if not Options.WizardMode then
    if not GetRegBoolean('ShowEnvironmentWizard', True, True) then exit;
  Options.WizardMode := False;
  HT := nil; Files := nil;
  try
    Files := TStringList.Create;
    Files.Duplicates := dupIgnore;
    Files.Sorted := True;

    HT := TStringList.Create;
    HT.Text := HT_Head+' bgcolor=#FFFFFF topmargin="0" bottommargin="0" leftmargin="0" rightmargin="0">';
    HT.Add('<table bgcolor=#000000 border="0" cellSpacing=1 cellPadding=8 width="99%" border=0><FONT face=tahoma,arial,helvetica,sans-serif size=2>');
    HT.Add('<tr><td valign="middle" align="middle" bgcolor=#F0B00F><small><b>'+Ph(phCaption)+'</td>');
    HT.Add('<td valign="middle" align="middle" width="100%" bgcolor=#F0B00F><small><b>'+Ph(phdeComments)+'</td></tr>');

    try
      INI := TINIFile.Create(ProgramPath+'BIN\Wizard.lst');
      try
        i := -1;
        repeat
          Inc(i);
          sLink := INI.ReadString('List', 'File'+IntToStr(i), '');
          if sLink = '' then break;
          sLink := SetRelativePath(ProgramPath+'Projects\', sLink);
//          sLink := SetRelativePath('D:\Litvinov\GSU\Install\DATA\Projects', sLink);
          if not FileExists(sLink) then continue;
          if Files.IndexOf(sLink) >=0 then continue;
          Files.AddObject(sLink, Pointer(i+1));
        until False;
      finally
        INI.Free;
      end;
    except
    end;

    try
      FindFiles('.evd;.env;', ProgramPath+'Projects\', True, True, pdlg, True, Files);
    except
    end;

    pdlg.SetLine(1, '', False, nil);
    if Files.Count = 0 then exit;

    Files.Sorted := False;
    Files.CustomSort(StringListSortCompare);

    for i := 0 to Files.Count - 1 do
      begin
        pdlg.SetProgress(i, Files.Count);
        result := Files[i];
        if result = '' then continue;

        try
          INI := TINIFile.Create(result);
          try
            sComment := INI.ReadString(secComments, MainForm.LNGName, '');
          finally
            INI.Free;
          end;
        except
        end;

        if i and 1 = 0 then sColor := '#F4EDE8' else sColor := '#5BB0BB';
        sLink := 'data://'+result;
        HT.Add('<tr><td valign="top" bgcolor='+sColor+'><a name="' + StrToID(sLink)+ '"><a href="'+
          sLink+'">'+ChangeFileExt(ExtractFileName(result),'')+'</a></a></td>');
        HT.Add('<td valign="top" valign="top" width="100%" bgcolor='+sColor+'>'+sComment+'</td></tr>');
      end;
    HT.Add('</font></table>'+HT_Tail);
    result := ChangeFileExt(GetTempFileName, '.htm');
    HT.SaveToFile(result);
  finally
    pdlg.StopProgressDialog;
    pdlg := nil;
    Files.Free;
    ht.Free;
  end;
  result := SelectLink(Ph(phEnvironmentWizard), 'ShowEnvironmentWizard', result, '');
  Delete(Result, 1, 7);
  if result <> '' then
    Options.WizardMode := True;
end;

procedure TFormWizardEnvironment.WebBrowserBeforeNavigate2(Sender: TObject;
  const pDisp: IDispatch; var URL, Flags, TargetFrameName, PostData,
  Headers: OleVariant; var Cancel: WordBool);
var
  i : integer;
  s : string;
begin
  if Loading then exit;
  LinkURL := URL;

  if Copy(LinkURL, 1, 5) <> 'data:' then
    begin
      i := Pos('$'+CProduct, LinkURL);
      if i > 0 then
        begin
          Delete(LinkURL, 1, i + length('$'+CProduct));
          LinkURL := RootPath + LinkURL;
        end;
      StartHelp(LinkURL);
      Cancel := True;
      exit;
    end;

  s := LinkURL;
  if Copy(s, Length(s), 1) = '/' then Delete(s, Length(s), 1);
  repeat
    i := Pos('%20', s);
    if i < 1 then break;
    s := Copy(s, 1, i-1)+' '+Copy(s, i+3, MaxInt);
  until False;
  LinkURL := s;
  Cancel := True;
  ModalResult := mrOk;
end;

procedure TFormWizardEnvironment.FormCreate(Sender: TObject);
begin
  CheckDntShow.Caption := Ph(phDontShowAgain);
end;

end.
