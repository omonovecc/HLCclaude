unit UMasterCorpus;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs, Math,
  ExtCtrls, StdCtrls, ComCtrls, Buttons, Spin, UImageWithScroll, UCorpus, UExtDesigner
  ,UHelp;

type
  TMasterCorpusForm = class(TForm)
    ButtonPanel: TPanel;
    PageControl: TPageControl;
    TabLocation: TTabSheet;
    ButtonPrev: TButton;
    ButtonNext: TButton;
    ButtonCancel: TButton;
    TabParameters: TTabSheet;
    PanelLocation: TPanel;
    LabelProject: TLabel;
    LabelDevice: TLabel;
    EditProjectName: TComboBox;
    EditDeviceName: TEdit;
    PanelParameters: TPanel;
    CheckScheme: TRadioButton;
    CheckDLL: TRadioButton;
    GroupBoxModelType: TGroupBox;
    EditDLLProc: TEdit;
    EditDLLName: TEdit;
    LabelDLLProcedure: TLabel;
    LabelDLLFileName: TLabel;
    LabelDelay: TLabel;
    EditDelay: TSpinEdit;
    TabContacts: TTabSheet;
    PanelContacts: TPanel;
    ButtonInsertContacts: TButton;
    ButtonClear: TButton;
    PanelImage: TPanel;
    Image: TImageWithScroll;
    HScrollBar: TScrollBar;
    VScrollBar: TScrollBar;
    CheckLeftDivider: TCheckBox;
    CheckRightDivider: TCheckBox;
    CheckInsertName: TCheckBox;
    TabAnnotate: TTabSheet;
    PanelAnnotate: TPanel;
    EditAnnotation: TMemo;
    LabelAnnotation: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure ButtonNextClick(Sender: TObject);
    procedure ButtonPrevClick(Sender: TObject);
    procedure CheckSchemeClick(Sender: TObject);
    procedure ButtonClearClick(Sender: TObject);
    Procedure CheckButton(Sender: TObject);
    procedure ImageChangeScroll(Sender: TObject);
    procedure ButtonInsertContactsClick(Sender: TObject);
    procedure CheckDivider(Sender: TObject);
    procedure CheckInsertNameClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
  public
    { Public declarations }
    Active  : integer;
    FCorpus : TCorpus;
    Function  CheckPage : boolean;
    Procedure InitPage;

    Procedure SetData;
    Procedure DrawImage;
    Procedure Run;
    Procedure LoadPhrase;
  end;

var
  MasterCorpusForm: TMasterCorpusForm;

implementation

{$R *.DFM}
Uses
  UProject, USystem, UMain, Phrase, ULanguage, UConsts, UCLConsts,
  UMasterContact, UFontName, UMath, UProjectInspector;

Procedure TMasterCorpusForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
                       Caption:=Ph(phMasterCorpusForm        );
  ButtonPrev          .Caption:=Ph(phPrevious                );
  ButtonNext          .Caption:=Ph(phNext                    );
  ButtonCancel        .Caption:=Ph(phCancel                  );

  LabelProject        .Caption:=Ph(phmcProjectName           );
  LabelDevice         .Caption:=Ph(phmcDeviceName            );

  CheckScheme         .Caption:=Ph(phmcCheckScheme           );
  CheckDLL            .Caption:=Ph(phmcCheckDLL              );
  LabelDelay          .Caption:=Ph(phmcDelay                 );
  LabelDLLFileName    .Caption:=Ph(phmcDLLFileName           );
  LabelDLLProcedure   .Caption:=Ph(phmcDLLProcedure          );

  CheckLeftDivider    .Caption:=Ph(phmcLeftDivider           );
  CheckRightDivider   .Caption:=Ph(phmcRightDivider          );
  CheckInsertName     .Caption:=Ph(phmcInsertName            );
  ButtonInsertContacts.Caption:=Ph(phmcInsertContacts        );
  ButtonClear         .Caption:=Ph(phmcClear                 );

  LabelAnnotation     .Caption:=Ph(phmcAnnotation            );
End;

Procedure TMasterCorpusForm.InitPage;
Begin
  Case Active of
    2 : DrawImage;
  End;
End;

Function  TMasterCorpusForm.CheckPage : boolean;
Begin
  Case Active of
    0 :
      Begin
        Result:=(EditProjectName.Text<>'') and (EditDeviceName.Text<>'');
        if Result then
          Result:=Not TProject(ListProject[EditProjectName.ItemIndex]).ReadOnly;
      End;
    1 :
      if CheckScheme.Checked then Result:=True
        else
      Result:=(EditDLLName.Text<>'') and (EditDLLProc.Text<>'');
    else Result:=True;
  End;
End;

Procedure TMasterCorpusForm.SetData;
Var I : integer;
Begin
  // Location
  EditProjectName.Items.Clear;
  For I:=0 to ListProject.Count-1 do
    With TProject(ListProject[I]) do
      EditProjectName.Items.Add(Name+' - '+FileName);
  // Parameters
  CheckScheme.Checked:=True;
  CheckSchemeClick(CheckScheme);
End;

// Global methods
procedure TMasterCorpusForm.FormCreate(Sender: TObject);
Var I : integer;
begin
  LoadPhrase;

  if ListProject.Count=0 then Abort;
  For I:=0 to PageControl.PageCount-1 do
    PageControl.Pages[I].TabVisible:=False;
  FCorpus:=TCorpus.Create_;
  FCorpus.Bounds:=Rect(Step*2,Step*2,Step*4,Step*4);
  SetData;

  Active:=0;
  With PageControl do ActivePage:=Pages[Active];
  CheckButton(Sender);
end;

Procedure TMasterCorpusForm.CheckButton(Sender: TObject);
Begin
  if Active=PageControl.PageCount-1 then
    Begin
      ButtonNext.Caption:=Ph(phFinish);
      ButtonNext.ModalResult:=mrOk;
    End
  else
    Begin
      ButtonNext.Caption:=Ph(phNext);
      ButtonNext.ModalResult:=mrNone;
    End;
  ButtonPrev.Enabled:=Active>0;
  ButtonNext.Enabled:=CheckPage;
End;

procedure TMasterCorpusForm.ButtonNextClick(Sender: TObject);
begin
  if Active=PageControl.PageCount-1 then Exit;
  Inc(Active);
  With PageControl do ActivePage:=Pages[Active];
  CheckButton(Sender);
  InitPage;
end;

procedure TMasterCorpusForm.ButtonPrevClick(Sender: TObject);
begin
  Dec(Active);
  With PageControl do ActivePage:=Pages[Active];
  CheckButton(Sender);
  InitPage;
end;

// Local methods
procedure TMasterCorpusForm.CheckSchemeClick(Sender: TObject);
begin
  SetControlEnabled(GroupBoxModelType,Sender=CheckDLL);
  CheckButton(Sender);
end;

Procedure TMasterCorpusForm.DrawImage;
Begin
  Image.Clear(Palette[clSpace].Color);
  FCorpus.Draw(Image,Palette);
End;

procedure TMasterCorpusForm.ButtonClearClick(Sender: TObject);
begin
  FCorpus.Bounds:=Rect(Step*2,Step*2,Step*4,Step*4);
  FCorpus.FContact.FreeAll;
  FCorpus.FBlocks.Clear;
  FCorpus.LSide:=0;
  FCorpus.RSide:=0;
  CheckInsertNameClick(nil);
  DrawImage;
end;

procedure TMasterCorpusForm.ImageChangeScroll(Sender: TObject);
begin
  DrawImage;
end;

procedure TMasterCorpusForm.ButtonInsertContactsClick(Sender: TObject);
begin
  With TMasterContactForm.Create(nil) do
    try
      if ShowModal=mrOk then
        Begin
          MakeContacts(FCorpus);
          CheckDivider(CheckLeftDivider);
          CheckDivider(CheckRightDivider);
          CheckInsertNameClick(nil);
        End;
    finally
      Release;
    End;
end;

procedure TMasterCorpusForm.CheckDivider(Sender: TObject);
begin
  if Sender=CheckLeftDivider then
    if CheckLeftDivider.Checked then
      FCorpus.LSide:=FCorpus.GetSideWidth(drLeft)
    else
      FCorpus.LSide:=0
  else
    if CheckRightDivider.Checked then
      FCorpus.RSide:=FCorpus.GetSideWidth(drRight)
    else
      FCorpus.RSide:=0;
  DrawImage;
end;

procedure TMasterCorpusForm.CheckInsertNameClick(Sender: TObject);
Var
  T : TCorpusText;
  I : integer;
  R : TRect;
  dl,dr : integer;
begin
  FCorpus.FText.FreeAll;
  dl:=FCorpus.GetSideWidth(drLeft);
  dr:=FCorpus.GetSideWidth(drRight);
  if CheckInsertName.Checked then
    Begin
      With MainForm.Canvas.Font do
        Begin
          Name :=fnCorpusText;
          Size :=Palette[clContactText].Size;
          Style:=[fsBold];
        End;
      T:=TCorpusText.Create(EditDeviceName.Text,FCorpus.LSide+Step2,2,FCorpus);
      try
        T.Size :=Palette[clContactText].Size;
        T.Style:=[fsBold];
        T.DrawColor:=Palette[clContactText].Color;
        I:=MainForm.Canvas.TextWidth(EditDeviceName.Text);
        FCorpus.FText.Add(T);
      except
        T.Free; raise;
      End;
    End
  else
    Begin
      FCorpus.FText.FreeAll;
      T:=nil;
      I:=0;
    End;
  R:=FCorpus.Bounds;
  R.Right:=R.Left+Max(Step*2,dl+dr+I+Step);
  IntToGrid(R.Right,Step);
  FCorpus.Bounds:=R;
  if Assigned(T) then T.DX:={dl+}(R.Right-R.Left{-dl-dr}-I) div 2;
  DrawImage;
end;

Procedure TMasterCorpusForm.Run;
Begin
  if ShowModal<>mrOk then Exit;
  FCorpus.Name:=EditDeviceName.Text;
  FCorpus.ProjectName:=EditProjectName.Text;
  FCorpus.Project.InsertDevice('',FCorpus.Name,FCorpus.FileName,'',FCorpus.Project);
  FCorpus.Modified:=True;
  FCorpus.Save;
  if EditAnnotation.Text<>'' then
    StringToAnnotate(FCorpus.Project,FCorpus.FileName,EditAnnotation.Text);

  ProjectInspector.InsertDevice('',FCorpus.Name,SetExt(FCorpus.FileName,PointExt),
    '',FCorpus.Project,FCorpus.Project,0);
End;

function TMasterCorpusForm.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

end.
