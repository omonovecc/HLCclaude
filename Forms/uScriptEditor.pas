unit uScriptEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Buttons, uHelp,
  StdCtrls, ExtCtrls, ComCtrls, uStrs,
  uTreeView, teTextEditor;

type
  TFormScriptEditor = class(TForm)
    TreeView: TITreeView;
    PanelButtons: TPanel;
    ButtonClose: TButton;
    Splitter1: TSplitter;
    PanelEditor: TPanel;
    procedure FormResize(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormScriptEditor: TFormScriptEditor;

function  ScriptEditor : HResult;

implementation

{$R *.DFM}
Uses
  Phrase, uLanguage, uConsts, uTree, uTreeAdd, ExtSoft, UMain;

Type
  TScriptItem = class(TTreeItemSimple)
    FileName : string;
    Text     : TStringList;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    constructor Create(FileName : string);
    destructor  Destroy; override;
    procedure   OnButtonClick(Sender : TObject);
  end;

{ TScriptItem }

constructor TScriptItem.Create(FileName: string);
begin
  inherited Create(ChangeFileExt(ExtractFileName(FileName),''),'SCRIPT');
  Self.FileName:=FileName;
  Text:=TStringList.Create;
  Text.LoadFromFile(FileName);
end;

destructor TScriptItem.Destroy;
begin
  Text.Free;
  inherited;
end;

function TScriptItem.itreeShow(View: ITreeView; H: integer; var R: TRect;
  CanEdit: boolean): HResult;
var
  Panel : TPanel;
  procedure aNewButton(const BtnName : string; I : integer);
  begin
    With TSpeedButton.Create(Panel) do
      begin
        Parent:=Panel;
        Left:=1000;
        Align:=alLeft;
        Flat:=True;
        Width:=21;
        try Glyph.LoadFromResourceName(HInstance,BtnName);
        except end;
        Tag:=I;
        Margin:=-1;
        OnClick:=Self.OnButtonClick;
      end;
  end;
begin
  inherited itreeShow(View,H,R,CanEdit);
  Result:=0;
  if FControl=nil then
    begin
      Panel:=TPanel.Create(nil);
      Panel.ParentWindow:=H;
      FControl:=Panel;
      FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
      Panel.BevelInner:=bvNone;
      Panel.BevelOuter:=bvNone;

      aNewButton('TEXTEDITOR',0);
      aNewButton('OPTIONS',1);
    end else
  FControl.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
end;

procedure TScriptItem.OnButtonClick(Sender: TObject);
var
  LastCurrent,S : string;
  I : integer;
  procedure aExec(S : string);
  begin
    S:=ChangeWord(S,'%Language%',MainForm.LNGName);
    ExecSoft(S,ProgramPath,swShowNormal,True,pcNormalPriority);
  end;
begin
  case TSpeedButton(Sender).Tag of
    0 :
      begin
        TextManager.OpenFromFile(FileName);
      end;
    1 :
      begin
        LastCurrent:=GetCurrentDir;
        try
          SetCurrentDir(ProgramPath);

          S:=Text.Values['ScriptConfig'];
          if S<>'' then
            aExec(S);
          I:=0;
          repeat
            S:=Text.Values['ScriptConfig'+IntToStr(I)];
            if S<>'' then aExec(S)
              else break;
            Inc(I);
          until false;
        finally
          SetCurrentDir(LastCurrent);
        end;
      end;
  end;
end;

function  ScriptEditor : HResult;
var
  SR : TSearchRec;
  SI : TScriptItem;
begin
  FormScriptEditor:=TFormScriptEditor.Create(nil);
  try
    if FindFirst(ProgramPath+'Scripts\*.sct',faArchive,SR)=0 then
      repeat
        if SR.Attr and faArchive = faArchive then
          begin
            SI:=TScriptItem.Create(ProgramPath+'Scripts\'+SR.Name);
            FormScriptEditor.TreeView.AddItem(nil,SI);
          end;
      until FindNext(SR)<>0;
    FindClose(SR);
    if FormScriptEditor.ShowModal=mrOk then Result:=s_Ok else Result:=s_False;
  finally
    FormScriptEditor.Free;
  end;
end;

procedure TFormScriptEditor.FormResize(Sender: TObject);
begin
  TreeView.EditorBounds:=Rect(2,0,PanelEditor.Width-2,PanelEditor.Height);
  TreeView.Refresh;
end;

procedure TFormScriptEditor.FormCreate(Sender: TObject);
begin
  TreeView.EditorHandle:=PanelEditor.Handle;
  FormResize(nil);
              Caption:=Ph(phScriptEditor);
  ButtonClose.Caption:=Ph(phClose);
end;

procedure TFormScriptEditor.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action:=caFree;
end;

function TFormScriptEditor.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  StartHelp(Self);
  Result:=True;
end;

end.
