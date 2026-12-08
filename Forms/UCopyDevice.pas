unit UCopyDevice;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Gauges, StdCtrls, ExtCtrls, ComCtrls,
  UProject, UCorpus, UScheme, USystem, UConsts, Phrase, ULanguage, UExtDesigner;

type
  TFormCopyDevice = class(TForm)
    PanelButton: TPanel;
    PanelMain: TPanel;
    LabelDevice_: TLabel;
    LabelDevice: TLabel;
    LabelProject_: TLabel;
    LabelProject: TLabel;
    ButtonCancel: TButton;
    procedure FormCreate(Sender: TObject);
    procedure ButtonCancelClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    FExit        : boolean;

    Procedure   CopyProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord; CT : TCopyType);
    Procedure   MoveProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord);
  public
    { Public declarations }
    Constructor Create_(aCopy : boolean; Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord; CT : TCopyType);
    Procedure   LoadPhrase;
  end;

var
  FormCopyDevice: TFormCopyDevice;

// Drag and copy
Procedure CopyProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord; CT : TCopyType);
Procedure MoveProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord);

implementation

uses UProjectInspector;

{$R *.DFM}

////////////////////////// TFormCopyDevice //////////////////////
Procedure   TFormCopyDevice.CopyProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord; CT : TCopyType);
  Procedure aCopyDevice(SProject,DProject : TProject; Name,SName,DName : string; IsCreate : boolean);
  Var
    N : string;
    C : TCorpus;
    S : TScheme;
    F : boolean;
    P : TProject;
    I,J : integer;
    PList,OList,NList,NameList : TStringList;
  Begin
    if Not IsCreate then N:=DProject.NewDevice(DName,Name)
      else N:=DName;
    N:=SetExt(N,'');
    // Copy corpus
    C:=ProjectInspector.LoadCorpus(SProject,SName);
    LabelProject.Caption:=SProject.FileName; LabelProject.Update;
    LabelDevice.Caption :=C.Name; LabelDevice.Update;
    Application.ProcessMessages; if FExit then Exit;
    try
      C.FileName:=N+CorpusExt;
      C.Project:=DProject;
      C.Modified:=True;
      C.Save;
    finally
      C.Free;
    End;
    Application.ProcessMessages; if FExit then Exit;
    // Copy annotation
    if SProject.ExistData(SetExt(SName,AnnExt)) then
      Begin
        AnnotateToFile(SProject,SName,TMPPath+flAnnEditFile);
        FileToAnnotate(DProject,N,TMPPath+flAnnEditFile);
      End;
    Application.ProcessMessages; if FExit then Exit;
    // Copy scheme
    if SProject.ExistData(SetExt(SName,SchemeExt)) then
      Begin
        S:=ProjectInspector.LoadScheme(SProject,Name,SName);
        try
          // Set new scheme parameters
          S.FileName:=N+SchemeExt;
          S.Project:=DProject;
          S.Modified:=True;
          // Copy corpuses
          PList:=nil; OList:=nil; NList:=nil; NameList:=nil;
          try
            // Init information lists
            if CT=ctAll then PList:=TStringList.Create;
            if CT<>ctOne then
              Begin
                OList:=TStringList.Create; NList:=TStringList.Create;
                NameList:=TStringList.Create;
              End;
            // if not copy one
            if CT<>ctOne then
            // For each corpuses
            For I:=0 to S.CountCorpus-1 do
              Begin
                C:=S.Corpus[I];
                // Default name
                N:=C.FileName;
                // if not DLL model
                if C.ModelType[dmScheme] then
                if C.Project.ExistData(SetExt(C.FileName,SchemeExt)) then
                  Begin
                    // if copy from one project only
                    if CT=ctProject then
                      if C.Project=SProject then
                        Begin
                          // May by his was copies
                          J:=OList.IndexOf(C.FileName);
                          if J<0 then
                            Begin
                              // if find his first -> create new device
                              OList.Add(C.FileName);
                              N:=DProject.NewFileName+CorpusExt;
                              NList.Add(N);
                            End else N:=NList[J];
                        End;
                    // if copy all
                    if CT=ctAll then
                      Begin
                        // May by his was copies
                        F:=False;
                        For J:=0 to OList.Count-1 do
                          if AnsiStrIComp(PChar(C.FileName),PChar(OList[J]))=0 then
                            if AnsiStrIComp(PChar(C.Project.FileName),PChar(PList[J]))=0 then
                              Begin F:=True; Break; End;
                        if Not F then
                          Begin
                            // if find his first -> create new device
                            PList.Add(C.Project.FileName);
                            OList.Add(C.FileName);
                            N:=DProject.NewFileName+CorpusExt;
                            NList.Add(N);
                          End
                        else N:=NList[J];
                      End;

                    // Set new parameters
                    if Assigned(NameList) then NameList.Add(C.Name);
                    C.FileName:=N;
                    C.Project:=DProject;
                  End;
                Application.ProcessMessages; if FExit then Exit;
              End;
            S.SaveTo;
            Application.ProcessMessages; if FExit then Exit;
            if CT<>ctOne then
              For I:=0 to NList.Count-1 do
                if CT=ctProject then
                  Begin
                    aCopyDevice(SProject,DProject,NameList[I],OList[I],NList[I],True);
                    if FExit then Exit;
                  End
                else
                  Begin
                    P:=GetProject(PList[I]);
                    if Assigned(P) then
                      Begin
                        aCopyDevice(P,DProject,NameList[I],OList[I],NList[I],True);
                        if FExit then Exit;
                      End
                    else
                      MessageDlg(Format(Ph(pherProjectNotLoad),[PList[I]]),
                        mtWarning,[mbOk],0);
                  End;
          finally
            PList.Free; OList.Free; NList.Free; NameList.Free;
          End;
        finally
          S.Free;
        End;
      End;
    Application.ProcessMessages; if FExit then Exit;
  End;
  Procedure aCopyFolder(SProject,DProject : TProject; Name,SName,DName : string);
  Var
    I : integer;
    SI : TProjectItem;
    S  : string;
    C  : TProjectItemConnect;
    P  : TProject;
  Begin
    Application.ProcessMessages; if FExit then Exit;
    SI:=SProject.GetItem(SName);
    try
      // Copy project item
      S:=DProject.NewFolder(DName,Name,0);
      For I:=0 to SI.Count-1 do
        Begin
          C:=SI.Connect[I];
          if C.IsFolder then
            aCopyFolder(SProject,DProject,C.Name,C.FileName,S)
          else
            Begin
              P:=GetProject(C.ProjectName);
              if Assigned(P) then
                Begin
                  aCopyDevice(P,DProject,C.Name,C.FileName,S,False);
                  Application.ProcessMessages; if FExit then Exit;
                End
              else
                if CT=ctAll then
                  MessageDlg(Format(Ph(pherProjectNotLoad),[C.ProjectName]),
                    mtWarning,[mbOk],0);
            End;
        End;
    finally
      SI.Free;
    End;
    S:=SetExt(S,'');
  End;
Begin
  if SR.Type_=itFolder then
    aCopyFolder(SR.Project,DR.Project,SR.Node.Text,SR.FileName,DR.FileName)
  else
    aCopyDevice(SR.Project,DR.Project,SR.Node.Text,SR.FileName,DR.FileName,False);
End;

Procedure   TFormCopyDevice.MoveProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord);
  Procedure aMovePlaceProjectItems;
  Var
    SI,DI : TProjectItem;
    SC    : TProjectItemConnect;
    F     : boolean;
  Begin
    Application.ProcessMessages; if FExit then Exit;
    // Get parent project item
    SI:=SPR.Project.GetItem(SPR.FileName);
    try
      if SPR.FileName=DR.FileName then DI:=SI
        else DI:=DR.Project.GetItem(DR.FileName);
      try
        // Get connect
        SC:=SI.ChildByName(SR.FileName,SR.Project);
        // Exchange connect
        SI.Children.DeleteItem(SC);
        DI.Children.Add(SC);
        SI.Save;
        if DI<>SI then DI.Save;
        // Correct treeview
        TV.Items.BeginUpdate;
        try
          F:=DR.Node.Expanded;
          SR.Node.MoveTo(DR.Node,naAddChild);
          DR.Node.Expanded:=F;
        finally
          TV.Items.EndUpdate;
        End;
      finally
        if DI<>SI then DI.Free;
      End;
    finally
      SI.Free;
    End;
  End;
  Procedure aDeleteProjectItems;
  Var SI : TProjectItem;
  Begin
    Application.ProcessMessages; if FExit then Exit;
    SI:=SPR.Project.GetItem(SPR.FileName);
    try
      SI.DeleteChildByName(SR.FileName,SR.Project);
      SI.Save;
    finally
      SI.Free;
    End;
    SR.Node.Delete;
  End;
Begin
  // If dest project the same
  if SPR.Project=DR.Project then
    aMovePlaceProjectItems
  else
  // Dest project is different from source
    Begin
      CopyProjectItems(TV,SPR,SR,DR,ctOne);
      aDeleteProjectItems;
    End;
  Application.ProcessMessages; if FExit then Exit;
End;

procedure TFormCopyDevice.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
                Caption:=Ph(phcdfTitle  );
  LabelProject_.Caption:=Ph(phcdfProject)+':';
  LabelDevice_ .Caption:=Ph(phcdfDevice )+':';
End;

procedure TFormCopyDevice.FormCreate(Sender: TObject);
begin
  LoadPhrase;
end;

Constructor TFormCopyDevice.Create_(aCopy : boolean; Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord; CT : TCopyType);
Begin
  Create(nil);
  FExit:=False;
  Show;
  try
    if aCopy then
      CopyProjectItems(TV,SPR,SR,DR,CT)
    else
      MoveProjectItems(TV,SPR,SR,DR);
  finally
  End;
  Release;
End;

procedure TFormCopyDevice.ButtonCancelClick(Sender: TObject);
begin
  FExit:=True;
end;

procedure TFormCopyDevice.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  FExit:=True;
end;

Procedure CopyProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord; CT : TCopyType);
Begin
  TFormCopyDevice.Create_(True,TV,SPR,SR,DR,CT).Release;
End;

Procedure MoveProjectItems(Var TV : TTreeView; Var SPR,SR,DR : TProjectItemRecord);
Begin
  TFormCopyDevice.Create_(False,TV,SPR,SR,DR,ctOne).Release;
End;

end.
