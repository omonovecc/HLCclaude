unit UVHDLBuilder;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls,
  PreModeling, DLLManager, UVHDLTest,
  UDialog, UProject, UVHDLProject, UCorpus, UScheme, USystem,
  UConsts, Buttons, IntTypes, Mask, ToolEdit;

type
  TVHDLBuilderState = (vhfsNormal,vhfsModal);
  TVHDLBuilderForm = class(TForm)
    PanelButton: TPanel;
    PanelMain: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    PanelInput: TPanel;
    LabelOutputDir: TLabel;
    GroupBoxInput: TGroupBox;
    CheckTest: TCheckBox;
    CheckDelay: TCheckBox;
    CheckExtractZ: TCheckBox;
    ButtonByProject: TRadioButton;
    ButtonByDevice: TRadioButton;
    PanelOutput: TPanel;
    LabelCurrent: TLabel;
    LabelCurrent_: TLabel;
    LabelTotal_: TLabel;
    LabelTotal: TLabel;
    LabelVHDLName: TLabel;
    CheckShowVHDLText: TCheckBox;
    Panel1: TPanel;
    CheckTestVHDL: TRadioButton;
    CheckTestVEC: TRadioButton;
    ComboBoxSystem: TComboBox;
    EditOutputDir: TDirectoryEdit;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ComboBoxSystemChange(Sender: TObject);
    procedure CheckTestClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
    procedure ButtonOkClick(Sender: TObject);
    procedure EditOutputDirDblClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    FCancel       : boolean;           // Нужно ли остановить построение
    FLock         : boolean;
    FState        : TVHDLBuilderState; // Состояние окна

    FCount        : integer;       // Кол-во построенных VHDL устройств
    Projects      : TProjectsVHDL; // VHDL проекты
    DLLSupport    : TVHDLSupport;  // Поддержка DLL моделей
    FBuildTest    : boolean;       // Нужно ли строить тестовый файл
    FExtractBIZ   : boolean;       // Нужно ли разбивать сложные контакты
    FPrName,FPName,FDName,FName : string;

    NameList      : TStringList; // Для генерации описаний

    Procedure   NextDevice(DeviceName : string);
    Procedure   Done(Files : TStringList);

    {$IFNDEF NoVHDL}
    Function    GetContactNameList(C : TContact; Prefix : string; aNeedID,aExternal,aType : boolean) : string;
    {$ENDIF}
    Function    GetContactDescribe(C : TContact; aTab : integer; aExternal,aTypeInvert,aNeedDir : boolean) : string;
    Procedure   InsertCorpusContactDescribe(Tab : integer; Corpus : TCorpus; aIsTop : boolean; List : TStringList);
    Procedure   CreateCorpusDescribe(Corpus : TCorpus; Name : string; aIsTop : boolean; List : TStringList);
    Function    CreateDescribe(Project : TProject; C : TCorpus; S : TScheme; aIsTop : boolean) : TStringList;
    Function    CreateExternalDescribe(C : TCorpus; aIsTop : boolean) : TStringList;
    Procedure   BuildDevice(Project : TProject; C : TCorpus; Const DeviceName,Name : string; aBuildTest,aIsTop : boolean);
    Procedure   Build(Const ProjectName,ParentName,DeviceName,Name : string);
    Procedure   BuildTest(C : TCorpus; TestFile : string);
//    Procedure   CreateSchemeDescribe(Scheme : TScheme; Name : string; List : TStringList);
    Procedure   CreateSchemeDescribe2(Scheme : TScheme; Name : string; List : TStringList);
    Procedure   CreateSchemeDescribe_(Scheme : TScheme; Name : string; List : TStringList; aIsTopScheme : boolean);
    Function    StartBuilder : TStringList;
  public
    { Public declarations }
    Constructor Create_(ProjectName,ParentName,DeviceName,Name : string);
    Procedure   LoadPhrase;
  end;

var
  VHDLBuilderForm: TVHDLBuilderForm;
Const
  vhdlProjectName : boolean = False;

implementation

{$R *.DFM}
Uses
  SystemPlus, Phrase, ULanguage, UMain, teTextEditor;

//////////////////// TVHDLBuilderForm ////////////////////

Constructor TVHDLBuilderForm.Create_(ProjectName,ParentName,DeviceName,Name : string);
Var
  S : string;
Begin
  FCancel:=True;
  Create(nil);
  LoadPhrase;
  FState:=vhfsNormal;

  ButtonCancel     .Enabled:=True; ButtonCancel.Visible:=True;
  EditOutputDir    .Text   :=flVHDLOutputDir;
  EditOutputDir    .Enabled:=True;
  CheckTest        .Checked:=(VHDLOptions and flVHDLTest)<>0;
  CheckTestVHDL    .Checked:=flVHDLTestFileType=tftVHDL;
  CheckTestVEC     .Checked:=flVHDLTestFileType=tftVEC;
  CheckDelay       .Checked:=(VHDLOptions and flVHDLDelay)<>0;
  CheckExtractZ    .Checked:=(VHDLOptions and flVHDLExtractZ)<>0;
  ButtonByProject  .Checked:=(VHDLOptions and flVHDLByDevice)=0;
  ButtonByDevice   .Checked:=(VHDLOptions and flVHDLByDevice)<>0;
  CheckShowVHDLText.Checked:=flVHDLShowVHDLText;
  ComboBoxSystem   .ItemIndex:=VHDLType;
  ButtonOk.ModalResult:=mrOk; ButtonOk.Caption:=Ph(phOk);

  if ShowModal<>mrOk then Abort;

  S:=EditOutputDir.Text;
  if Length(S)>0 then
    if S[Length(S)]<>'\' then S:=S+'\';
  MakePath(S);
  flVHDLOutputDir:=ExtractFilePath(S);
  EditOutputDir.Text:=flVHDLOutputDir; EditOutputDir.Update;

  if CheckTest.Checked then VHDLOptions:=VHDLOptions or flVHDLTest
    else VHDLOptions:=VHDLOptions and Not flVHDLTest;
  if CheckDelay.Checked then VHDLOptions:=VHDLOptions or flVHDLDelay
    else VHDLOptions:=VHDLOptions and Not flVHDLDelay;
  if CheckExtractZ.Checked then VHDLOptions:=VHDLOptions or flVHDLExtractZ
    else VHDLOptions:=VHDLOptions and Not flVHDLExtractZ;
  if ButtonByProject.Checked then VHDLOptions:=VHDLOptions and Not flVHDLByDevice
    else VHDLOptions:=VHDLOptions or flVHDLByDevice;
  flVHDLShowVHDLText:=CheckShowVHDLText.Checked;
  VHDLType:=ComboBoxSystem.ItemIndex;

  ButtonCancel.Enabled:=False; ButtonCancel.Visible:=False;
  LabelVHDLName.Enabled:=False;
  ButtonByProject.Enabled:=False; ButtonByDevice.Enabled:=False;
  ComboBoxSystem.Enabled:=False;  LabelOutputDir.Enabled:=False;
  EditOutputDir.Enabled:=False; 
  CheckTest.Enabled:=False; CheckDelay.Enabled:=False;
  if CheckTestVHDL.Checked then flVHDLTestFileType:=tftVHDL; CheckTestVHDL.Enabled:=False;
  if CheckTestVEC.Checked then flVHDLTestFileType:=tftVEC; CheckTestVEC.Enabled:=False;
  CheckExtractZ.Enabled:=False;
  CheckShowVHDLText.Enabled:=False;

  ButtonOk.ModalResult:=mrCancel; ButtonOk.Caption:=Ph(phCancel);
  FCancel:=False; FCount:=0;
  FPrName   :=ProjectName;
  FPName    :=ParentName;
  FDName    :=DeviceName;
  FName     :=Name;
  FBuildTest:=(VHDLOptions and flVHDLTest)<>0;
  FExtractBIZ:=(VHDLOptions and flVHDLExtractZ)<>0;
  FState:=vhfsModal;
  Show;
  try
    Done(StartBuilder);
  except
    FState:=vhfsNormal; raise;
  End;
End;

Procedure TVHDLBuilderForm.Done(Files : TStringList);
Var I : integer;
Begin
  try
    FState:=vhfsNormal; Hide;
    LabelCurrent_.Visible:=False; LabelCurrent.Visible:=False;
    ButtonOk.Caption:=Ph(phOk);
    if flVHDLShowVHDLText then
      Begin
        try
          For I:=0 to Files.Count-1 do TextManager.OpenFromFile(Files[I]);
        except End;
      End
    else
      ShowModal;
  finally
    Files.Free;
  End;
End;

Procedure   TVHDLBuilderForm.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
                    Caption:=Ph(phVHDLBuilder           );
  LabelOutputDir   .Caption:=Ph(phvbOutputDir           );
  CheckTest        .Caption:=Ph(phvbTest                );
  CheckDelay       .Caption:=Ph(phvbDelay               );
  CheckShowVHDLText.Caption:=Ph(phvbShowVHDLText        );
  CheckExtractZ    .Caption:=Ph(phvbExtractZ            );
  LabelVHDLName    .Caption:=Ph(phvbVHDLfilename        );
  ButtonByProject  .Caption:=Ph(phvbProjectName         );
  ButtonByDevice   .Caption:=Ph(phvbDeviceName          );
  LabelTotal_      .Caption:=Ph(phvbTotal               );
  LabelCurrent_    .Caption:=Ph(phvbCurrent             );
  ButtonCancel     .Caption:=Ph(phCancel                );
End;

Procedure TVHDLBuilderForm.NextDevice(DeviceName : string);
Begin
  LabelCurrent.Caption:=DeviceName;  LabelCurrent.Update;
  Inc(FCount);
  LabelTotal.Caption:=IntToStr(FCount); LabelTotal.Update;
  if FCancel then Abort;
End;

procedure TVHDLBuilderForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if FState=vhfsModal then Action:=caNone;
end;

procedure TVHDLBuilderForm.ComboBoxSystemChange(Sender: TObject);
begin
  FLock:=True;
  try
    Case ComboBoxSystem.ItemIndex of
      1 : // PeakVHDL
        Begin
          CheckTest .Checked:=True;
          CheckTestVHDL.Checked:=True;
          CheckDelay.Checked:=True;
          CheckExtractZ.Checked:=False;
          ButtonByProject.Checked:=True;
        End;
      2 : // MaxPlus
        Begin
          CheckTest .Checked:=True;
          CheckTestVEC.Checked:=True;
          CheckDelay.Checked:=False;
          CheckExtractZ.Checked:=True;
          ButtonByDevice.Checked:=True;
        End;
    End;
  finally
    FLock:=False;
  End;
end;

procedure TVHDLBuilderForm.CheckTestClick(Sender: TObject);
begin
  if Not FLock then
    ComboBoxSystem.ItemIndex:=0;
end;

procedure TVHDLBuilderForm.FormDeactivate(Sender: TObject);
begin
  if FState=vhfsModal then Show;
end;

procedure TVHDLBuilderForm.FormCreate(Sender: TObject);
begin
  NameList:=TStringList.Create;
end;

procedure TVHDLBuilderForm.FormDestroy(Sender: TObject);
begin
  NameList.Free;
end;

//////////////////// VHDLBuilder ////////////////////
Function    TVHDLBuilderForm.StartBuilder : TStringList;
Begin
  Result:=TStringList.Create;
  try
    NeedShowException:=False;
    Projects:=TProjectsVHDL.Create;
    try
      DLLSupport:=TVHDLSupport.Create;
      try
        Build(FPrName,FPName,FDName,FName);
        Result:=Projects.Save(FPrName,flVHDLOutputDir);
      finally
        DLLSupport.Free;
      End;
    finally
      NeedShowException:=True;
      Projects.Free;
    End;
  except
    Result.Free; raise;
  End;
End;

{$IFNDEF NoVHDL}
Function    TVHDLBuilderForm.GetContactNameList(C : TContact; Prefix : string; aNeedID,aExternal,aType : boolean) : string;
  Function ToID(S : string) : string;
  Begin
    if aNeedID then Result:=StrToID(S) else Result:=S;
  End;
Begin
  Result:=C.Name;
  if Length(Prefix)>0 then
    Result:=Prefix+'_'+Result;
  if aType and FExtractBIZ and Not aExternal then // Если разбивается на несколько
    Case C.MType of
      mtIn,mtOut :
        if C.PType<>ptNone then Result:=ToID(Result)+','+ToID(Result+'_en')
          else Result:=ToID(Result);
      else Result:=ToID(Result)+','+ToID(Result+'_en')+','+ToID(Result+'_out');
    End
  else Result:=ToID(Result);
End;
{$ENDIF}

Function    TVHDLBuilderForm.GetContactDescribe(C : TContact; aTab : integer; aExternal,aTypeInvert,aNeedDir : boolean) : string;
{$IFNDEF NoVHDL}
Var
  I,CL : integer;
  Prefix,aName : string;
{$ENDIF}
  Function aGetTail(aType,aDim : integer) : string;
  Begin
    Result:=' std_logic';
    if aDim>1 then
      Result:=Result+'_vector('+IntToStr(aDim-1)+' downto 0)';
    if aNeedDir then
      Case aType of
        mtIn  : Result:=' in' +Result;
        mtOut : Result:=' out'+Result;
        else    Result:=' bi' +Result;
      End;
  End;
  Function aGetType(B : byte) : byte;
  Begin
    Result:=B;
    if aTypeInvert then
      if B=mtIn then Result:=mtOut
        else
      if B=mtOut then Result:=mtIn;
  End;
Begin
  {$IFNDEF NoVHDL}
  NameList.Clear;
  Prefix:=RepChar(' ',aTab);
  aName:=C.LName; if Length(aName)=0 then aName:=StrToID(C.Name);
  Case aGetType(C.MType) of
    mtIn  : NameList.Add(Prefix+aName+aGetTail(mtIn,C.Dimension));
    mtOut :
      Begin
        // Out data
        NameList.Add(Prefix+aName+aGetTail(mtOut,C.Dimension));
        if FExtractBIZ then
          if Not aExternal then
            Begin
              // Out enable
              if Assigned(C.VHInfo) then CL:=C.VHInfo.CountLinks else CL:=0;
              I:=C.Dimension-Cl;
              if I>0 then NameList.Add(Prefix+aName+'_e'+aGetTail(mtOut,I));
              // Input link
              if CL>0 then
                Begin
                  NameList.Add(Prefix+aName+'_l'+aGetTail(mtIn,CL));
                  NameList.Add(Prefix+aName+'_le'+aGetTail(mtIn,CL));
                End;
            End;
      End;
    mtBI  :
      Begin
        if FExtractBIZ and Not aExternal then
          Begin
            // Out data
            NameList.Add(Prefix+aName+aGetTail(mtOut,C.Dimension));
            // Out enable
            if Assigned(C.VHInfo) then CL:=C.VHInfo.CountLinks else CL:=0;
            I:=C.Dimension-CL;
            if I>0 then NameList.Add(Prefix+aName+'_e'+aGetTail(mtOut,I));
            // Input link
            if CL>0 then
              Begin
                NameList.Add(Prefix+aName+'_l'+aGetTail(mtIn,CL));
                NameList.Add(Prefix+aName+'_le'+aGetTail(mtIn,CL));
              End
            else
              NameList.Add(Prefix+aName+'_i'+aGetTail(mtIn,C.Dimension));
          End
        else
          NameList.Add(Prefix+aName+aGetTail(mtBI,C.Dimension));
      End;
  End;
  For I:=0 to NameList.Count-2 do
    NameList[I]:=NameList[I]+';';
  {$ENDIF}
  Result:=NameList.Text;
  // Delete last #13#10
  if Length(Result)>2 then Delete(Result,Length(Result)-1,2);
End;

Procedure TVHDLBuilderForm.InsertCorpusContactDescribe(Tab : integer; Corpus : TCorpus; aIsTop : boolean; List : TStringList);
Var
  I,J    : integer;
  C      : TContact;
  STab,S : string;
  L      : TNList;
Begin
  STab:=RepChar(' ',Tab);
  List.Add(STab+'  port(');
  J:=Corpus.CountContact;
  L:=Corpus.Ptr;
  if Assigned(L) then J:=J+L.Count;
  For I:=0 to Corpus.CountContact-1 do
    Begin
      C:=Corpus.Contact[I];
      S:=GetContactDescribe(C,Tab+7,aIsTop,False,True);
      if I<J-1 then S:=S+';';
      List.Add(S);
    End;
  if Assigned(L) then
    Begin
      if L.Count>0 then
        List.Add(STab+'       -- Additional signal');
      For I:=0 to L.Count-1 do
        Begin
          C:=L[I];
          S:=GetContactDescribe(C,Tab+7,False,False,True);
          if I<L.Count-1 then S:=S+';';
          List.Add(S);
        End;
    End;
  List.Add(STab+'  );');
End;

Procedure TVHDLBuilderForm.CreateCorpusDescribe(Corpus : TCorpus; Name : string; aIsTop : boolean; List : TStringList);
Begin
  With List do
    Begin
      Add('library ieee;');
      Add('use ieee.std_logic_1164.all;');
      Add('');
      Add('entity '+StrToID(Name)+' is');
      InsertCorpusContactDescribe(0,Corpus,aIsTop,List);
      Add('end '+StrToID(Name)+';');
      Add('');
    End;
End;

Function  TVHDLBuilderForm.CreateDescribe(Project : TProject; C : TCorpus; S : TScheme; aIsTop : boolean) : TStringList;
Var
  I,J    : integer;
  IC     : TCorpus;
  CC     : TContact;
  SL     : TStringList;
  L      : TList;
//  F      : boolean;
  Procedure aCheckCorpus;
  Var I,J : integer;
  Begin
    C.Ptr:=TNList.Create;
    For I:=0 to S.CountCorpus-1 do
      Begin
        IC:=TCorpus(S.Corpus[I]);
        if IC.VHDLAbsent then
          Begin
            For J:=0 to IC.CountContact-1 do
              Begin
                CC:=IC.Contact[J];
                if IC.GetModelType(dmDLL) then
                  CC.Name:=IC.LName+CC.Name
                else
                  CC.Name:=IC.LName+'_'+CC.LName;
                TNList(C.Ptr).Add(CC.CopyTo);
              End;
          End
        else
          Begin
            if Assigned(IC.Ptr) then
              Begin
                For J:=0 to TNList(IC.Ptr).Count-1 do
                  TNList(C.Ptr).Add(TNList(IC.Ptr)[J]);
                TNList(IC.Ptr).Clear;
              End;
          End;
      End;
  End;
Begin
  // Построение описания для схемы
  Result:=TStringList.Create;
  With Result do
    try
      if Projects.HaveDescribe(Project,C.Name) then
        Begin {aCheckCorpus;} Exit; End;
      FName:=C.MName; NextDevice(FName);
      // Для всех корпусов внутри схемы построим описание
      For I:=0 to S.CountCorpus-1 do
        Begin
          IC:=S.Corpus[I];
          BuildDevice(IC.Project,IC,IC.FileName,IC.Name,False,False);
        End;
      // Собственно для устройства
      SL:=TStringList.Create;
      try
        // Построим описание схемы
        CreateSchemeDescribe_(S,S.Name,SL,aIsTop);
        // Найдём все контакты с негенерируемых устройств
        C.Ptr:=TNList.Create;
        For I:=0 to S.CountCorpus-1 do
          Begin
            IC:=TCorpus(S.Corpus[I]);
            // Если устройство не генерируется
            if IC.VHDLAbsent then
              Begin
                For J:=0 to IC.CountContact-1 do
                  Begin
                    CC:=IC.Contact[J];
                    CC.Name:=CC.LName;
                    TNList(C.Ptr).Add(CC.CopyTo);
                  End;
              End
            else
              Begin
                if Assigned(IC.Ptr) then
                  Begin
                    L:=IC.Ptr;
                    For J:=0 to L.Count-1 do
                      Begin
                        CC:=L[J];
                        CC.Name:=IC.LName+'_'+CC.Name;
                        CC.LName:=StrToID(CC.Name);
                        TNList(C.Ptr).Add(CC);
                      End;
                    TNList(IC.Ptr).Clear;
                  End;
              End;
          End;
        // Построим описание схемы 2
        CreateSchemeDescribe2(S,S.Name,SL);
        CreateCorpusDescribe(C,C.Name,aIsTop,Result);
        Result.AddStrings(SL);
      finally
        SL.Free;
      End;
    except
      Free; raise;
    End;
End;

Function  TVHDLBuilderForm.CreateExternalDescribe(C : TCorpus; aIsTop : boolean) : TStringList;
Var
  T : TStringList;
Begin
  Result:=TStringList.Create;
  With Result do
    try
      C.MName:=DLLSupport.GetVHDLName(C);
      if C.MName='' then
        raise Exception.Create(Ph(phvbHaventDescribe)+' ('+C.Name+')');
      if C.VHDLAbsent then Exit;
      if Projects.HaveDescribe(C.Project,C.MName) then Exit;
      FName:=C.MName; NextDevice(FName);

      T:=DLLSupport.GetVHDLLibraryDescribe(C);
      try AddStrings(T); finally T.Free; End;

      CreateCorpusDescribe(C,C.MName,aIsTop,Result);

      T:=DLLSupport.GetVHDLDescribe(C,C.MName);
      try AddStrings(T); finally T.Free; End;
    except
      Free; raise;
    End;
End;

Procedure TVHDLBuilderForm.BuildDevice(Project : TProject; C : TCorpus; Const DeviceName,Name : string; aBuildTest,aIsTop : boolean);
Var
  S : TScheme;
  Text : TStringList;
  {$IFNDEF NoVHDL}
  Procedure aCreateContactsInfo;
  Var
    I  : integer;
    CC : TContact;
    CI : TContactVHInfo;
    F  : boolean;
  Begin
    For I:=0 to C.CountContact-1 do
      Begin
        CC:=C.Contact[I];
        CC.VHInfo:=TContactVHInfo.Create;
        CI:=CC.VHInfo;
        if C.VHDLAbsent then
          Begin
            CI.CanRead :=True;
            CI.ReadZ   :=True;
            CI.CanWrite:=True;
            CI.WriteZ  :=True;
            CI.CanLink :=True;
          End
        else
          Begin
            F:=CC.IsCanZ;
            CI.CanRead :=CC.IsCanReciveValue;
            CI.ReadZ   :=CI.CanRead and F;
            CI.CanWrite:=CC.IsCanSendValue;
            CI.WriteZ  :=CI.CanWrite and F;
            CI.CanLink :=False;
          End;
      End;
  End;
  Procedure aLoadContactsInfo;
  Var
    I  : integer;
    CC : TContact;
    CI : TContactVHInfo;
    F  : boolean;
  Begin
{    For I:=0 to C.CountContact-1 do
      Begin
        CC:=C.Contact[I];
        CC.VHInfo:=TContactVHInfo.Create;
        CC.VHInfo.Assigned(FindInfo.
      End;}
  End;
  {$ENDIF}
Begin
  Application.ProcessMessages;
  C.MName:=C.Name;
  // Если это схема
  if C.GetModelType(dmScheme) then
    Begin
      C.MName:=C.Name;
      if C.VHDLAbsent then Exit;
      S:=TScheme.CreateFromProject(C.Project,Name,SetExt(DeviceName,SchemeExt));
      try
        S.Name:=C.Name;
        Text:=CreateDescribe(Project,C,S,aIsTop);
        if aBuildTest then BuildTest(C,S.TestFile);
      finally S.Free;
      End;
    End else
  // Если это корпус
  if C.GetModelType(dmDLL) then Text:=CreateExternalDescribe(C,aIsTop)
    else Exit;
  if C.VHDLAbsent then Exit;
  // Добавим описание в проект
  if Assigned(Text) then
    try Projects.AddDescribe(Project,C.MName,Text);
    finally Text.Free;
    End;
End;

Procedure TVHDLBuilderForm.Build(Const ProjectName,ParentName,DeviceName,Name : string);
Var
  P : TProject;
  C : TCorpus;
  S : TScheme;
  OldOptions : integer;
  OldAbsent : boolean;
Begin
  // Получим проект
  P:=GetProject(ProjectName);
  if Not Assigned(P) then
    raise Exception.Create('Error read project file '+ProjectName);
  // Получим образец (корпус со схемы или корпус)
  S:=nil;
  if (Length(ParentName)>0) and P.ExistData(SetExt(ParentName,SchemeExt)) then
    Begin
      S:=TScheme.CreateFromProject(P,'',SetExt(ParentName,SchemeExt));
      C:=S.GetCorpusByName(Name);
    End
  else C:=TCorpus.CreateFromProject(P,SetExt(DeviceName,CorpusExt),nil);
  // Построим описание
  try
    if Not Assigned(C) then raise EReadError.Create(ProjectName);
    C.Name:=Name;
    OldOptions:=VHDLOptions;
    if C.GetModelType(dmDLL) then VHDLOptions:=VHDLOptions and Not flVHDLExtractZ;
    OldAbsent:=C.VHDLAbsent;
    try
      if OldAbsent then C.VHDLAbsent:=False;
      BuildDevice(P,C,DeviceName,Name,FBuildTest,True);
    finally
      VHDLOptions:=OldOptions;
      C.VHDLAbsent:=OldAbsent;
    End;
  finally
    if Assigned(S) then S.Free else C.Free;
  End;
End;

Procedure TVHDLBuilderForm.CreateSchemeDescribe_(Scheme : TScheme; Name : string; List : TStringList; aIsTopScheme : boolean);
{$IFNDEF NoVHDL}
Var
  CopyList : TStringList;
  SignalList : TStringList;
  Links,LinkRead,LinkWrite : TList;

  Procedure aNewSignal(aName : string; aDim : integer);
  Begin
    SignalList.AddObject(aName,Pointer(aDim));
  End;

  // Set unikal name for corpuses
  Procedure aSetCorpusNames;
  Var
    I,J,K : integer;
    C,CC  : TCorpus;
  Begin
    // Numerate equal names
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        C:=Scheme.Corpus[I];
        if Length(C.LName)<>0 then Continue;
        C.LName:=StrToID(C.MName);
        K:=0;
        For J:=I+1 to Scheme.CountCorpus-1 do
          Begin
            CC:=Scheme.Corpus[J];
            if CC.LName='' then
              if CC.MName=C.MName then
                Begin
                  Inc(K); CC.LName:=StrToID(CC.MName+IntToStr(K));
                End;
          End;
        if K>0 then C.LName:=StrToID(C.MName+'0');
      End;
  End;

  // Set unikal name for contacts
  Procedure aSetContactNames;
  Var
    I,J : integer;
    C   : TContact;
    CO  : TCorpus;
  Begin
    For I:=0 to Scheme.CountContact-1 do
      Begin
        C:=Scheme.Contact[I];
        C.LName:=StrToID(C.Name);
      End;
    Scheme.EnabledAll(False);
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        CO:=Scheme.Corpus[I];
        For J:=0 to CO.CountContact-1 do
          Begin
            C:=CO.Contact[J];
            C.LName:=StrToID(CO.LName+'_'+C.Name);
          End;
      End;
  End;

  Procedure aBuildComponent;
  Var
    I,J  : integer;
    C,CC : TCorpus;
  Begin
    Scheme.EnabledAll(False);
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        C:=Scheme.Corpus[I];
        if C.Enabled then Continue;
        if C.VHDLAbsent then Continue;
        // Строим описание
        List.Add('  component '+StrToID(C.MName));
        InsertCorpusContactDescribe(2,C,False,List);
        List.Add('  end component;');
        // Не надо создавать описание для 2 одинаковых
        For J:=I+1 to Scheme.CountCorpus-1 do
          Begin
            CC:=Scheme.Corpus[J];
            if Not CC.Enabled then
              CC.Enabled:=(CC.MName=C.MName);
          End;
      End;
  End;

  Procedure aAnalyseContactLinks(MainC : TContact);
  Var
    I,J,K   : integer;
    S,SE,SS,SMain : string;
    C       : TContact;
    CPI     : TContactPreModeling;
    LPI     : TLinePremodeling;
    FComplite,FNewName : boolean;
    EZ : boolean;                 
  Begin
    // Если он не принимает сигналов - не нужен
    if Not MainC.IsCanReciveValue then Exit;
    // Получим список связанных контактов
    Links:=MainC.PreModelingInfo.GetConnections;
    LinkWrite.Count:=0; // Список источников
    LinkRead.Count:=0;  // Список приёмников
    FComplite:=True;    // Признак полной пересылки

    // Рассортируем по спискам
    For I:=0 to Links.Count-1 do
      Begin
        // Получим связь
        CPI:=Links.List[I];
        // Если может писать
        if TContact(CPI.Contact).IsCanSendValue then
          Begin
            // Если не полностью совпадает
            if Not CPI.ExactConnection(MainC.PreModelingInfo) then FComplite:=False
              else
                // Если есть не генерируемые
                if Assigned(TContact(CPI.Contact).VHInfo) then FComplite:=False;
            // Добавим в список источников
            LinkWrite.Add(CPI);
          End;
        // Если может читать
        if TContact(CPI.Contact).IsCanReciveValue then
          if CPI.ExactConnection(MainC.PreModelingInfo) then LinkRead.Add(CPI)
            else Continue;
      End;
    // Если нет источников
    if LinkWrite.Count=0 then Exit;

    // Если это внешний пин схемы
    if Not Assigned(MainC.Owner) then
      Begin
{        MainC.PreModelingInfo.FWriteName:=MainC.LName+'_i';
        aNewSignal(MainC.PreModelingInfo.FWriteName,MainC.Dimension);
        MainC.PreModelingInfo.FReinputNeed:=True;}
      End;

    // Check links (not generated corpus)

    // Если источники полностью совпадают и нет негенерируемых
    if FComplite then
      Begin
        // Если источников много
        if LinkWrite.Count>1 then
          Begin
            // Объединим их через OR
            S:=''; SE:='';
            EZ:=MainC.IsCanZ;
            For I:=0 to LinkWrite.Count-1 do
              Begin
                CPI:=LinkWrite.List[I];
                // Сначала данные
                if Length(S)>0 then S:=S+' or ';
                S:=S+CPI.FWriteName;
                // Затем управляющие Z
                if Not EZ then Continue;
                if Length(SE)>0 then SE:=SE+' and ';
                SE:=SE+CPI.FWriteName+'_e';
              End;
            if Length(S)>0 then
              CopyList.Add('  '+MainC.PremodelingInfo.FWriteName+'<='+S+';');
            if EZ and (Length(SE)>0) then
              CopyList.Add('  '+MainC.PremodelingInfo.FWriteName+'_e<='+SE+';');
          End
        else
          // Если источник только один
          Begin
            C:=TContact(TContactPremodeling(LinkWrite.List[0]).Contact);
            CopyList.Add('  '+MainC.PremodelingInfo.FInputName+'<='+C.PremodelingInfo.FOutputName+';');
            if C.IsCanZ and MainC.IsCanZ then
              CopyList.Add('  '+MainC.PremodelingInfo.FWriteName+'_e<='+C.PremodelingInfo.FReadName+'_e;')
          End;
      End
    else
      // Если источники комбинируются
      Begin
        // По всем линиям
        For I:=0 to MainC.Dimension-1 do
          Begin
            LPI:=MainC.PreModelingInfo.Lines[I];
            S:=''; SE:='';
            EZ:=MainC.IsCanZ;
            // По всем связанным контактам
            For J:=0 to LinkWrite.Count-1 do
              Begin
                CPI:=LinkWrite.List[J];
                // По всем линиям связанного контакта
                For K:=0 to TContact(CPI.Contact).Dimension-1 do
                  // Если линии свзязаны
                  if LPI.Linked[CPI.Lines[K]] then
                    Begin
                      // Если нужен индекс
                      if TContact(CPI.Contact).Dimension>1 then
                        SS:='('+IntToStr(K)+')' else SS:='';
                      // Сначала данные
                      if Length(S)>0 then S:=S+' or ';
                      S:=S+CPI.FOutputName+SS;
                      // Затем управляющие Z
                      if CPI.FEnableNeed and FExtractBIZ and MainC.IsCanZ and Not Assigned(MainC.Owner) then
                        Begin
                          if Length(SE)>0 then SE:=SE+' and ';
                          SE:=SE+CPI.FEnableName+SS;
                        End;
                    End;
              End;
            CPI:=MainC.PremodelingInfo;
            // Если нужен индекс
            if TContact(CPI.Contact).Dimension>1 then
              SS:='('+IntToStr(I)+')' else SS:='';
            if Length(S)>0 then
              CopyList.Add('  '+CPI.FInputName+SS+'<='+S+';');
            if Length(SE)>0 then
              CopyList.Add('  '+CPI.FEnableName+SS+'<='+SE+';');
          End;
      End;
    if FNewName then
      Begin
        CPI:=MainC.PremodelingInfo;
        CPI.FInputNeed:=True;
        CPI.FEnableNeed:=True;
        if MainC.Dimension>1 then
          For I:=0 to MainC.Dimension-1 do
            Begin
              S:='('+IntToStr(I)+')';
              CopyList.Add('  '+MainC.LName+S+'<='+CPI.FInputName+S+
                ' when '+CPI.FEnableName+S+'=''1'' else ''Z'';');
            End
        else
          CopyList.Add('  '+MainC.LName+'<='+CPI.FInputName+
                ' when '+CPI.FEnableName+'=''1'' else ''Z'';');
      End;
    Links.Count:=0; LinkRead.Count:=0; LinkWrite.Count:=0;
  End;

  // Check links
  Procedure aCheckLinks;
  Var I,J : integer;
  Begin
    Links:=nil; LinkRead:=nil; LinkWrite:=nil;
    try
      Links:=TList.Create; LinkRead:=TList.Create; LinkWrite:=TList.Create;
      For I:=0 to Scheme.CountContact-1 do aAnalyseContactLinks(Scheme.Contact[I]);
      For I:=0 to Scheme.CountCorpus-1 do
        With Scheme.Corpus[I] do
          For J:=0 to CountContact-1 do
            aAnalyseContactLinks(Contact[J]);
    finally
      Links.Free; LinkRead.Free; LinkWrite.Free;
    End;
  End;

  // Build new signals
  Procedure aBuildSignal;
  Var
    I,J  : integer;
    C    : TCorpus;
    // Создадим описание сигналов для контакта
    Procedure aSetContactInfo(Contact : TContact; F : boolean);
    Var
      S   : string;
      I   : integer;
      CPI : TContactPremodeling;
    Begin
      if Assigned(Contact.Owner) then S:=Contact.LName
        else S:='';
      I:=Contact.Dimension;
      if FExtractBIZ then
        Begin
          CPI:=Contact.PreModelingInfo;
          if CPI.FReinputNeed then
            Begin
              if Length(S)>0 then S:=S+',';
              S:=S+CPI.FReinputName;
            End else
          if CPI.FInputNeed and F then
            Begin
              if Length(S)>0 then S:=S+',';
              S:=S+CPI.FInputName;
            End;
          if CPI.FOutputNeed and F then
            Begin
              if Length(S)>0 then S:=S+',';
              S:=S+CPI.FOutputName;
            End;
          if CPI.FEnableNeed and F then
            Begin
              if Length(S)>0 then S:=S+',';
              S:=S+CPI.FEnableName;
            End;
        End;
      if Length(S)=0 then Exit;
      S:=S+' : std_logic';
      if I>1 then S:=S+'_vector('+IntToStr(I-1)+' downto 0);'
        else S:=S+';';
      List.Add('  signal '+S);
    End;
  Begin
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        C:=Scheme.Corpus[I];
        if C.VHDLAbsent then Continue;
        For J:=0 to C.CountContact-1 do
          aSetContactInfo(C.Contact[J],True);
      End;
    For I:=0 to Scheme.CountContact-1 do
      aSetContactInfo(Scheme.Contact[I],aIsTopScheme);
  End;

  Procedure aBuildMap;
  Var
    FC,I,J,K : integer;
    C   : TCorpus;
    S,SS   : string;
    FChar  : char;
    L   : TNList;
  Begin
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        C:=Scheme.Corpus[I];
        if C.VHDLAbsent then Continue;
        FC:=C.CountContact;
        if Assigned(C.Ptr) then Inc(FC,TList(C.Ptr).Count);
        if (FC>1) or Assigned(C.Ptr) then
          Begin
            FChar:=',';
            List.Add('  c'+StrToID(C.LName)+' : '+StrToID(C.MName)+' port map (');
            For J:=0 to C.CountContact-1 do
              Begin
                S:=GetContactNameList(C.Contact[J],'',True,False,True);
                Dec(FC);
                Repeat
                  K:=Pos(',',S);
                  if K<1 then K:=Length(S)+1;
                  SS:=Copy(S,1,K-1); Delete(S,1,K);
                  if (FC=0) and (Length(S)=0) then FChar:=' ';
                  List.Add('    '+SS+'=>'+StrToID(C.LName+'_'+SS)+FChar);
                Until Length(S)=0;
              End;
            L:=C.Ptr;
            if Assigned(L) then
              For J:=0 to L.Count-1 do
                Begin
                  S:=GetContactNameList(L[J],'',False,False,True);
                  Dec(FC);
                  Repeat
                    K:=Pos(',',S);
                    if K<1 then K:=Length(S)+1;
                    SS:=Copy(S,1,K-1); Delete(S,1,K);
                    if (FC=0) and (Length(S)=0) then FChar:=' ';
                    List.Add('    '+StrToID(SS)+'=>'+StrToID(C.LName+'_'+SS)+FChar);
                  Until Length(S)=0;
                End;
            List.Add('  );');
          End
        else
          List.Add('  c'+StrToID(C.LName)+' : '+StrToID(C.MName)+' port map ('+
            GetContactNameList(C.Contact[0],C.LName,True,False,True)+');');
      End;
  End;
{$ENDIF}
Begin
  {$IFNDEF NoVHDL}
  Scheme.PrepareModeling;
  CopyList:=TStringList.Create;
  try
    // Пронумеруем одинаковые имена (AND2LLL0 AND2LLL1 AND2LLL2)
    aSetCorpusNames;
    // Установим имена контактов
    aSetContactNames;

    List.Add('architecture behavior of '+StrToID(Name)+' is');
    // Описание компонент
    aBuildComponent;

    // Настроим имена и связи
    aCheckLinks;
    // Описание переменных
    aBuildSignal;
    List.Add('begin');

    {$IFDEF Demo}
    if FCount>10 then raise Exception.Create(Ph(phThisDeviceDEMO));
    {$ENDIF}

    // Описание устройств
    aBuildMap;
    // Построим связи
    List.AddStrings(CopyList);
  finally
    CopyList.Free;
  End;
  {$ENDIF}
End;

Procedure TVHDLBuilderForm.CreateSchemeDescribe2(Scheme : TScheme; Name : string; List : TStringList);
Begin
  List.Add('end behavior;');
End;

Procedure   TVHDLBuilderForm.BuildTest(C : TCorpus; TestFile : string);
Var
  List : TstringList;
  FName : string;

  Procedure BuildFirst;
  Var
    I  : integer;
    S  : string;
    CC : TContact;
  Begin
    List.Add('library ieee;');
    List.Add('use ieee.std_logic_1164.all;');
    List.Add('');
    List.Add('entity TestDevice is');
    List.Add('end TestDevice;');
    List.Add('');
    List.Add('architecture behavior of TestDevice is');
    List.Add('  component '+StrToID(C.MName));
    InsertCorpusContactDescribe(2,C,False,List);
    List.Add('  end component;');
    S:='  c'+StrToID(C.MName)+' : '+StrToID(C.MName)+' port map (';
    For I:=0 to C.CountContact-1 do
      Begin
        CC:=C.Contact[I];
        List.Add('  signal '+GetContactDescribe(CC,0,False,False,False)+';');
        if I>0 then S:=S+', ';
        S:=S+StrToID(CC.Name);
      End;
    List.Add('begin');
    List.Add(S+');');
    List.Add('INPUTS:');
    List.Add('  process');
    List.Add('  begin');
  End;

  Procedure BuildLast;
  Begin
    List.Add('    wait;');
    List.Add('  end process;');
    List.Add('end behavior;');
  End;

  Procedure BuildFirstVec;
  Begin
    List.Add('%');
    List.Add(' This Vector File create by HLCCAD');
    List.Add('%');
    List.Add('START 0;');
    List.Add('STOP 1000;');
    List.Add('UNIT ns;');
    List.Add('RADIX BIN;');
    List.Add('');
  End;

  Procedure BuildLastVec;
  Begin
  End;

Begin
  if TestFile='' then Exit;
  List:=TStringList.Create;
  try
    FName:=C.FullName(TestFile);
    if flVHDLTestFileType=tftVHDL then
      Begin
        BuildFirst;
        With TVHDLTest.Create(C,List,FName) do
          try Analyse;
          finally Free; End;
        BuildLast;
      End
    else
      Begin
        BuildFirstVec;
        With TVHDLTestVec.Create(C,List,FName) do
          try Analyse;
          finally Free; End;
        BuildLastVec;
      End;
    if flVHDLTestFileType=tftVEC then
      FName:=SetExt(ExtractFileName(StrToID(C.Name)),'.VEC');
    Projects.AddTestDescribe(FName,'TestDevice',List,
      (flVHDLTestFileType=tftVHDL));
  finally
    List.Free;
  End;
End;

procedure TVHDLBuilderForm.ButtonOkClick(Sender: TObject);
begin
  FCancel:=True;
end;

procedure TVHDLBuilderForm.EditOutputDirDblClick(Sender: TObject);
Var FileName : string;
begin
  if Not ChooseFile(Ph(phAllFileExtension),Ph(phAllFileExtension),'',FileName,True) then Exit;
  EditOutputDir.Text:=ExtractFilePath(FileName);
end;

End.
