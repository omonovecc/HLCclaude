unit UVHDLBuilder;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, UTestes, MemoryExt,
  PreModeling, DLLManager, UVHDLTest, EnvOptionsForm, UMessageWindow,
  UDialog, UProject, UVHDLProject, UCorpus, UScheme, USystem, UExtDesigner,
  UConsts, Buttons, IntTypes, Mask, EditDelay, uHIComps, uFastChip;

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
    ComboBoxSystem: TComboBox;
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
    Panel2: TPanel;
    EditForVHDL: TRadioButton;
    EditForScheme: TRadioButton;
    ButtonApply: TButton;
    EditOutputDir: TEditDir;
    CheckUseSignal: TCheckBox;
    CheckProjectFile: TCheckBox;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure ComboBoxSystemChange(Sender: TObject);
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
    DLLSupport    : TVHDLSupport;  // Поддержка DLL моделей
    FBuildTest    : boolean;       // Нужно ли строить тестовый файл
    FExtractBIZ   : boolean;       // Нужно ли разбивать сложные контакты
    FLocalSignal  : boolean;       // Использовать сигналы для пересылки
    FPrName,FPName,FDName,FName : string;

    NameList      : TStringList;

    Procedure   NextDevice(DeviceName : string);
    Procedure   NextSubDevice(DeviceName : string);
    Procedure   Done(Files : TStringList);

    Procedure   LinkCorpus(C : TCorpus; List : TStringList; ExtractBIZ : boolean);

    function    CheckPinsName(C, CC : TContact) : boolean;
    Function    GetContactDescribe(C : TContact; aTab : integer; aNameSource,aExtractBIZ,aTypeInvert,aNeedSignal,aNeedDir,aNeedType : boolean; aList : TStringList) : string;
    Procedure   InsertCorpusContactDescribe(Tab : integer; Corpus : TCorpus; aIsTop : boolean; List : TStringList; CheckError : boolean = False);
    Procedure   CreateCorpusDescribe(Corpus : TCorpus; Name : string; aIsTop : boolean; List : TStringList);
    Function    CreateDescribe(Project : TProject; C : TCorpus; S : TScheme; aIsTop : boolean) : TStringList;
    Function    CreateExternalDescribe(C : TCorpus; aIsTop : boolean) : TStringList;
    Procedure   BuildDevice(Project : TProject; C : TCorpus; Const DeviceName,Name : string; aBuildTest,aIsTop : boolean);
    Procedure   Build(Const ProjectName,ParentName,DeviceName,Name : string);
    Procedure   BuildTest(C : TCorpus; S : TScheme; TestFile : string);
//    Procedure   CreateSchemeDescribe(Scheme : TScheme; Name : string; List : TStringList);
    Procedure   CreateSchemeDescribe2(Scheme : TScheme; Name : string; List : TStringList);
    Procedure   CreateSchemeDescribe_(Scheme : TScheme; Name : string; List : TStringList; aIsTopScheme : boolean);
    Procedure   CreateSchemeDescribe__(Scheme : TScheme; Name : string; List : TStringList; aIsTopScheme : boolean);
    Function    StartBuilder : TStringList;
  public
    { Public declarations }
    Projects      : TProjectsVHDL; // VHDL проекты
    Constructor Create_(ProjectName,ParentName,DeviceName,Name : string);
    Procedure   LoadPhrase;
  end;

var
  VHDLBuilderForm: TVHDLBuilderForm;
  
Const
  vhdlProjectName : boolean = False;
  vhdlMemHeap     : TMemory = nil;

function SetVendorOptions(const Name : string) : integer;

implementation

{$R *.DFM}
Uses
  uDesktop,
  uFPSLICEditor, SystemPlus, Phrase, ULanguage, UMain, teTextEditor;

Function vhdlValue(C : char; Dim : integer) : string;
Begin
  Result:=RepChar(C,Dim);
  if Dim>1 then Result:='"'+Result+'"'
    else Result:=''''+Result+'''';
End;

//////////////////////////////////////////////////////////
//////////////////// TVHDLBuilderForm ////////////////////
//////////////////////////////////////////////////////////

Procedure   TVHDLBuilderForm.BuildTest(C : TCorpus; S : TScheme; TestFile : string);
Var
  List : TStringList;
  FName : string;
  SS     : string;
  T     : TTime;

  Procedure BuildFirst;
  Var I  : integer;
  Begin
    List.Add('library ieee;');
    List.Add('use ieee.std_logic_1164.all;');
    List.Add('');
    List.Add('entity TestDevice is');
    List.Add('end TestDevice;');
    List.Add('');
    List.Add('architecture behavior of TestDevice is');
    List.Add('  component '+StrToID(C.MName));
    InsertCorpusContactDescribe(2,C,True,List);
    List.Add('  end component;');

    For I:=0 to C.CountContact-1 do
      List.Add(GetContactDescribe(C.Contact[I],2,True,False,False,True,False,True,nil)+';');
    List.Add('begin');
    LinkCorpus(C,List,False);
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
    List.Add('STOP '+IntToStr(Round(T+1))+';');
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
    if options.FullOutputTesting then FName:=ChangeFileExt(Options.DefaultTestFile,'')+'_m.tst'
      else FName:=C.FullName(TestFile);

    if flVHDLTestFileType=tftVHDL then
      Begin
        BuildFirst;
        List.Add(GetVHDLTestFile(FName,S,T));
        BuildLast;
      End
    else
      Begin
        SS:=GetVECTestFile(FName,S,T);
        BuildFirstVec;
        List.Add(SS);
        BuildLastVec;
      End;
    if flVHDLTestFileType=tftVEC then
      FName:=SetExt(ExtractFileName(StrToID(C.Name)),'.VEC')
    else
      FName:=ExtractFileName(FName);
    Projects.AddTestDescribe(FName,'TestDevice',List,(flVHDLTestFileType=tftVHDL));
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

Constructor TVHDLBuilderForm.Create_(ProjectName,ParentName,DeviceName,Name : string);
Var
  S : string;
  W : word;                                    
Begin
  FCancel:=True;
  Create(nil);
  LoadPhrase;
  FState:=vhfsNormal;

  ButtonApply.Enabled:=True; ButtonApply.Visible:=True;
  ButtonCancel.Enabled:=True; ButtonCancel.Visible:=True;
  EditOutputDir.Text:=Options.VHDLOutputDir;
  EditOutputDir.Enabled:=True;
  CheckTest    .Checked:=(VHDLOptions and flVHDLTest)<>0;
  CheckProjectFile.Checked:=(VHDLOptions and flVHDLProjectFile)<>0;
  CheckTestVHDL.Checked:=flVHDLTestFileType=tftVHDL;
  CheckTestVEC .Checked:=flVHDLTestFileType=tftVEC;
  EditForScheme.Checked:=flVHDLVECType=tvtScheme;
  EditForVHDL  .Checked:=flVHDLVECType=tvtVHDL;
  CheckDelay   .Checked:=(VHDLOptions and flVHDLDelay)<>0;
  CheckExtractZ.Checked:=(VHDLOptions and flVHDLExtractZ)<>0;
  CheckUseSignal.Checked:=(VHDLOptions and flVHDLUseLocal)<>0;
  ButtonByProject.Checked:=(VHDLOptions and flVHDLByDevice)=0;
  ButtonByDevice .Checked:=(VHDLOptions and flVHDLByDevice)<>0;
  CheckShowVHDLText.Checked:=flVHDLShowVHDLText and not Options.CLMode;
  ComboBoxSystem.ItemIndex:=VHDLType;
  ButtonOk.ModalResult:=mrOk; ButtonOk.Caption:=Ph(phOk);

  if Not Options.CLMode then
    begin
      W:=ShowModal;
      if W=mrCancel then Abort;
    end else W:=mrOk;

  S:=EditOutputDir.Text;
  if Length(S)>0 then
    if S[Length(S)]<>'\' then S:=S+'\';
  if Not MakeDirs(S) then Exception.Create('Error create path '+S);
  Options.VHDLOutputDir:=ExtractFilePath(S);
  EditOutputDir.Text:=Options.VHDLOutputDir; EditOutputDir.Update;

  if not CheckUseSignal.Checked then CheckExtractZ.Checked:=False;
  if CheckTest.Checked then VHDLOptions:=VHDLOptions or flVHDLTest
    else VHDLOptions:=VHDLOptions and Not flVHDLTest;
  if CheckProjectFile.Checked then VHDLOptions:=VHDLOptions or flVHDLProjectFile
    else VHDLOptions:=VHDLOptions and Not flVHDLProjectFile;
  if EditForScheme.Checked then flVHDLVECType:=tvtScheme else flVHDLVECType:=tvtVHDL;
  if CheckDelay.Checked then VHDLOptions:=VHDLOptions or flVHDLDelay
    else VHDLOptions:=VHDLOptions and Not flVHDLDelay;
  if CheckExtractZ.Checked then VHDLOptions:=VHDLOptions or flVHDLExtractZ
    else VHDLOptions:=VHDLOptions and Not flVHDLExtractZ;
  if CheckUseSignal.Checked then VHDLOptions:=VHDLOptions or flVHDLUseLocal
    else VHDLOptions:=VHDLOptions and Not flVHDLUseLocal;
  if ButtonByProject.Checked then VHDLOptions:=VHDLOptions and Not flVHDLByDevice
    else VHDLOptions:=VHDLOptions or flVHDLByDevice;
  flVHDLShowVHDLText:=CheckShowVHDLText.Checked;
  VHDLType:=ComboBoxSystem.ItemIndex;

  ButtonApply.Enabled:=False; ButtonApply.Visible:=False;
  ButtonCancel.Enabled:=False; ButtonCancel.Visible:=False;
  LabelVHDLName.Enabled:=False;
  ButtonByProject.Enabled:=False; ButtonByDevice.Enabled:=False;
  ComboBoxSystem.Enabled:=False;  LabelOutputDir.Enabled:=False;
  EditOutputDir.Enabled:=False;
  CheckTest.Enabled:=False; CheckDelay.Enabled:=False; CheckProjectFile.Enabled:=False;
  if CheckTestVHDL.Checked then flVHDLTestFileType:=tftVHDL; CheckTestVHDL.Enabled:=False;
  if CheckTestVEC.Checked then flVHDLTestFileType:=tftVEC; CheckTestVEC.Enabled:=False;
  CheckExtractZ.Enabled:=False;
  CheckUseSignal.Enabled:=False;
  CheckShowVHDLText.Enabled:=False;
  EditForVHDL.Enabled:=False;
  EditForScheme.Enabled:=False;

  if W=mrAll then exit;
  ButtonOk.ModalResult:=mrCancel; ButtonOk.Caption:=Ph(phCancel);
  FCancel:=False; FCount:=0;
  FPrName   :=ProjectName;
  FPName    :=ParentName;
  FDName    :=DeviceName;
  FName     :=Name;
  FBuildTest:=(VHDLOptions and flVHDLTest)<>0;
  FLocalSignal:=(VHDLOptions and flVHDLUseLocal)<>0;
  FExtractBIZ:=((VHDLOptions and flVHDLExtractZ)<>0) and FLocalSignal;
  FState:=vhfsModal;
  if Not Options.CLMode then ShowWindow(Self);
  try
    MessageWindow.Clear;
    try
      MessageWindow.LockShow:=True;
      try
        Done(StartBuilder);
      except
        on E : EAbort do ;
        else raise;
      end;
    finally
      MessageWindow.LockShow:=False;
    end;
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
      begin
        if MessageWindow.MessageList.Items.Count>0 then ShowWindow(MessageWindow);
        if Not Options.CLMode then ShowModal;
      end;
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
  CheckProjectFile .Caption:=Ph(phvbProjectFile         );
  CheckDelay       .Caption:=Ph(phvbDelay               );
  CheckShowVHDLText.Caption:=Ph(phvbShowVHDLText        );
  CheckExtractZ    .Caption:=Ph(phvbExtractZ            );
  CheckUseSignal   .Caption:=Ph(phvbCheckUseSignal      );
  LabelVHDLName    .Caption:=Ph(phvbVHDLfilename        );
  ButtonByProject  .Caption:=Ph(phvbProjectName         );
  ButtonByDevice   .Caption:=Ph(phvbDeviceName          );
  LabelTotal_      .Caption:=Ph(phvbTotal               );
  LabelCurrent_    .Caption:=Ph(phvbCurrent             );
  EditForScheme    .Caption:=Ph(phvbForScheme           );
  EditForVHDL      .Caption:=Ph(phvbForVHDL             );
  ButtonCancel     .Caption:=Ph(phCancel                );
  ButtonApply      .Caption:=Ph(phApply                 );
End;

Procedure TVHDLBuilderForm.NextDevice(DeviceName : string);
Begin
  LabelCurrent.Caption:=DeviceName;  LabelCurrent.Update;
  Inc(FCount);
  LabelTotal.Caption:=IntToStr(FCount); LabelTotal.Update;
  if FCancel then Abort;
End;

Procedure TVHDLBuilderForm.NextSubDevice(DeviceName : string);
Begin
  if DeviceName<>'' then
    begin
      LabelCurrent.Hint:=LabelCurrent.Caption;
      LabelCurrent.Caption:=LabelCurrent.Caption+'\'+DeviceName;
    end
  else
    LabelCurrent.Caption:=LabelCurrent.Hint;
  LabelCurrent.Update;
  Inc(FCount);
  LabelTotal.Caption:=IntToStr(FCount); LabelTotal.Update;
  if FCancel then Abort;
End;

procedure TVHDLBuilderForm.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  if FState=vhfsModal then Action:=caNone;
end;

function SetVendorOptions(const Name : string) : integer;
  function aIs(const Vendor,Product : string) : boolean;
  begin
    Result:=(CompareText(Name,Vendor)=0) or (CompareText(Name,Product)=0) or
      (CompareText(Name,Vendor+' '+Product)=0); 
  end;
begin
  if aIs('Accolade','PeakVHDL') then
    begin
      Result:=flVHDLTest or flVHDLDelay or flVHDLByDevice;
      flVHDLTestFileType:=tftVHDL;
      VHDLType:=1;
    end else
  if aIs('Altera','Max+PlusII') then
    begin
      Result:=flVHDLTest or flVHDLByDevice or flVHDLUseLocal;
      flVHDLTestFileType:=tftVEC;
      VHDLType:=2;
    end else
  if aIs('Triscend','FastChip') then
    begin
      Result:=flVHDLByDevice or flVHDLProjectFile;
      flVHDLTestFileType:=tftVHDL;
      VHDLType:=3;
    end else
  if aIs('Atmel','SystemDesigner') then
    begin
      Result:=flVHDLByDevice or flVHDLProjectFile;
      flVHDLTestFileType:=tftVHDL;
      VHDLType:=4;
    end else
  if aIs('Exemplar','Leonardo') then
    begin
      Result:=flVHDLByDevice;
      flVHDLTestFileType:=tftVHDL;
      VHDLType:=4;
    end else Result:=0;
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
          CheckProjectFile.Checked:=False;
        End;
      2 : // Altera MaxPlus
        Begin
          CheckTest .Checked:=True;
          CheckTestVEC.Checked:=True;
          CheckDelay.Checked:=False;
          CheckExtractZ.Checked:=True;
          ButtonByDevice.Checked:=True;
          CheckProjectFile.Checked:=False;
        End;
      3 : // Triscend FastChip
        Begin
          CheckTest     .Checked:=False;
          CheckTestVEC  .Checked:=False;
          CheckDelay    .Checked:=False;
          CheckExtractZ .Checked:=False;
          ButtonByDevice.Checked:=True;
          CheckProjectFile.Checked:=True;
        End;
      4 : // Atmel SystemDesigner
        Begin
          CheckTest     .Checked:=False;
          CheckTestVEC  .Checked:=False;
          CheckDelay    .Checked:=False;
          CheckExtractZ .Checked:=False;
          ButtonByDevice.Checked:=True;
          CheckProjectFile.Checked:=True;
        End;
      5 : // Exemplar Leonardo
        Begin
          CheckTest     .Checked:=False;
          CheckTestVEC  .Checked:=False;
          CheckDelay    .Checked:=False;
          CheckExtractZ .Checked:=False;
          ButtonByDevice.Checked:=True;
          CheckProjectFile.Checked:=True;
        End;
    End;
  finally
    FLock:=False;
  End;
end;

procedure TVHDLBuilderForm.FormDeactivate(Sender: TObject);
begin
  if FState=vhfsModal then ShowWindow(Self);
end;

/////////////////////////////////////////////////////
//////////////////// VHDLBuilder ////////////////////
/////////////////////////////////////////////////////
Function    TVHDLBuilderForm.StartBuilder : TStringList;
Begin
  Result:=TStringList.Create;
  try
    DLLSupport:=TVHDLSupport.Create;
    MessageWindow.Clear;
    NeedShowException:=False;
    Projects:=TProjectsVHDL.Create; NameList:=TStringList.Create;
    try
      Build(FPrName,FPName,FDName,FName);
      Result:=Projects.Save(FPrName,Options.VHDLOutputDir);
    finally
      NameList.Free;
      NeedShowException:=True;
      Projects.Free;
      DLLSupport.Free;
//      TMemory.FreeList(vhdlMemHeap);
      if not MessageWindow.Empty then ShowWindow(MessageWindow);
    End;
  except
    on EAbort do ;
    else begin Result.Free; raise; end;
  End;
End;

Function    TVHDLBuilderForm.GetContactDescribe(C : TContact; aTab : integer; aNameSource,aExtractBIZ,aTypeInvert,aNeedSignal,aNeedDir,aNeedType : boolean; aList : TStringList) : string;
Var
  I : integer;
  Prefix,aName : string;
  B            : byte;
  P            : pointer;
  Function aGetTail(aType,aDim : integer) : string;
  Begin
    if Not aNeedType then
      Begin Result:=''; Exit; End;
    Result:=' std_logic';
    if aDim>1 then
      Result:=Result+'_vector('+IntToStr(aDim-1)+' downto 0)';
    if aNeedDir then
      Case aType of
        mtIn  : Result:=' in' +Result;
        mtOut : Result:=' out'+Result;
        else    Result:=' inout'+Result;
      End;
//    {if aNeedSignal then }Result:=Result+' := '+vhdlValue('Z',aDim);
    Result:=' :'+Result;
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
  if Assigned(aList) then
    Begin
      P:=NameList;
      NameList:=aList;
    End else P:=nil;
  try
    NameList.Clear;
    if aNeedSignal then Prefix:='  signal '
      else Prefix:=RepChar(' ',aTab);
    if aNameSource then aName:=C.Name
      else aName:=C.LName;
    B:=aGetType(C.MType); I:=C.Dimension;
    if aExtractBIZ then
      Case B of
        mtIn :
          Begin
            // Input data
            if C.IsCanZ then
              Begin
                NameList.Add(Prefix+StrToID(aName+'_i')+aGetTail(mtIn,I));
                NameList.Add(Prefix+StrToID(aName+'_ie')+aGetTail(mtIn,I));
              End
            else
              NameList.Add(Prefix+StrToID(aName)+aGetTail(mtIn,I));
          End;
        mtOut  :
          Begin
            // Out data
            if C.IsCanZ then
              Begin
                NameList.Add(Prefix+StrToID(aName+'_o')+aGetTail(mtOut,I));
                NameList.Add(Prefix+StrToID(aName+'_oe')+aGetTail(mtOut,I));
              End
            else
              NameList.Add(Prefix+StrToID(aName)+aGetTail(mtOut,I));
          End;
        mtBI  :
          Begin
            // Input data
            NameList.Add(Prefix+StrToID(aName+'_i')+aGetTail(aGetType(mtIn),I));
            NameList.Add(Prefix+StrToID(aName+'_o')+aGetTail(aGetType(mtOut),I));
            if C.IsCanZ then
              Begin
                NameList.Add(Prefix+StrToID(aName+'_ie')+aGetTail(aGetType(mtIn),I));
                NameList.Add(Prefix+StrToID(aName+'_oe')+aGetTail(aGetType(mtOut),I));
              End;
          End;
      End
    else
      NameList.Add(Prefix+StrToID(aName)+aGetTail(B,I));
    if aNeedType then
      For I:=0 to NameList.Count-2 do
        NameList[I]:=NameList[I]+';';
    Result:=NameList.Text;
    // Delete last #13#10
    if aNeedType then
      if Length(Result)>2 then Delete(Result,Length(Result)-1,2);
  finally
    if Assigned(aList) then NameList:=P;
  End;
End;

function TVHDLBuilderForm.CheckPinsName(C, CC : TContact) : boolean;
var
  s, ss : string;
//  r11, r12, r21, r22 : integer;
  procedure aExtractNameParams(Pin : TContact; var OnlyName : string; var r1,r2 : integer);
  var
    i : integer;
  begin
    OnlyName := Pin.Name;  r1 := 0; r2 := 0;
    for i := Length(OnlyName) downto 1 do
      if not (OnlyName[i] in ['0'..'9']) then
        begin
//          OnlyName := Copy(OnlyName, 1,
        end;
  end;
begin
  result := True;
end;

Procedure TVHDLBuilderForm.InsertCorpusContactDescribe(Tab : integer; Corpus : TCorpus; aIsTop : boolean; List : TStringList; CheckError : boolean);
Var
  ii,I,J,K  : integer;
  C      : TContact;
  S      : string;
Begin
  With List do
    Begin
      J:=Corpus.CountContact;
      For I:=0 to Corpus.CountContact-1 do
        Begin
          C:=Corpus.Contact[I];
          if CheckError then
            for ii := 0 to Corpus.CountContact-1 do
              if i <> ii then
                CheckPinsName(C, Corpus.Contact[ii]);
          S:=GetContactDescribe(C,Tab+7,True,not aIsTop and FExtractBIZ,False,False,True,True,nil);
          if I<J-1 then S:=S+';' else S:=S+');';
          if I=0 then
            Begin
              For K:=1 to Length(S) do if S[K]<>' ' then Break;
              S:=RepChar(' ',Tab)+'  port('+Copy(S,K,High(Integer));
            End;
          Add(S);
        End;
    End;
End;

Procedure   TVHDLBuilderForm.CreateCorpusDescribe(Corpus : TCorpus; Name : string; aIsTop : boolean; List : TStringList);
Begin
  With List do
    Begin
      Add('library ieee;');
      Add('use ieee.std_logic_1164.all;');
      Add('');
      Add('entity '+StrToID(Name)+' is');
      InsertCorpusContactDescribe(0, Corpus, aIsTop, List, True);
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
                if IC.ModelType[dmDLL] then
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
      Case Projects.HaveDescribe(Project,C.Name,C.FileName) of
        -1 : ;
        -2 : begin C.Error(erError,Ph(pherSchemeNameConflict),nil); Abort; end;
        else exit;
      End;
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
        if FLocalSignal then
          CreateSchemeDescribe_(S,S.Name,SL,aIsTop)
        else
          CreateSchemeDescribe__(S,S.Name,SL,aIsTop); 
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
  L1,L2 : TStringList;
Begin
  Result:=TStringList.Create; L1:=nil; L2:=nil;
  try
    try
      FName:=C.Name; NextSubDevice(FName);
      try
        L1:=TStringList.Create; L2:=TStringList.Create;
        DLLSupport.GetVHDL(C,C.MName,L1,L2);
        if MessageWindow.Errors>0 then abort;
        if C.MName='' then
          raise Exception.Create(Ph(phvbHaventDescribe)+' ('+C.Name+')');
        if C.VHDLAbsent then Exit;
        Case Projects.HaveDescribe(C.Project,C.MName,C.FileName) of
          -1 : ;
          -2 : exit; //begin C.Error(erError,Ph(pherSchemeNameConflict),nil); Abort; end;
          else exit;
        End;

        Result.AddStrings(L1);
        CreateCorpusDescribe(C,C.MName,aIsTop,Result);
        Result.AddStrings(L2);
      finally
        NextSubDevice('');
      end;
    finally
      L1.Free; L2.Free;
    end;
  except
    Result.Free; raise;
  End;
End;

Procedure TVHDLBuilderForm.BuildDevice(Project : TProject; C : TCorpus; Const DeviceName,Name : string; aBuildTest,aIsTop : boolean);
Var
  I : integer;
  S : TScheme;
  Text : TStringList;
Begin
  Application.ProcessMessages; Text:=nil;
  try
    C.MName:=C.Name;
    // Если это схема
    if C.ModelType[dmScheme] then
      Begin
        C.MName:=C.Name;
        if C.VHDLAbsent then Exit;
        S:=TScheme.CreateFromProject(C.Project,Name,SetExt(DeviceName,SchemeExt));
        try
          S.Name:=C.Name;
          Text:=CreateDescribe(Project,C,S,aIsTop);
          if aBuildTest then
            begin
              C.LName:=C.Name;
              For I:=0 to C.CountContact-1 do
                With C.Contact[I] do
                  LName:=Name;
              BuildTest(C,S,S.TestFile);
            end;
          if VHDLOptions and flVHDLProjectFile<>0 then
            try
              Case ComboBoxSystem.ItemIndex of
                3 : MakeFastChipProject(ExtractFilePath(Options.VHDLOutputDir)+StrToID(C.Name)+'.n',C);
                4 :
                  With TFormFPSLICEditor.Create_(C,False) do
                    try
                      SaveToFile(ExtractFilePath(Options.VHDLOutputDir)+StrToID(C.Name)+'.ict');
                    finally
                      Release;
                    end;
              end;
            except
            end;
        finally S.Free;
        End;
      End else
    // Если это корпус
    if C.ModelType[dmDLL] or C.ModelType[dmBlackBox] then Text:=CreateExternalDescribe(C,aIsTop)
      else Exit;
    if C.VHDLAbsent then Exit;
    // Добавим описание в проект
    if Assigned(Text) then
      if Text.Count>0 then
        Projects.AddDescribe(Project,C.MName,C.FileName,0,Text);
  finally
    Text.Free;
  end;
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
    if C.ModelType[dmDLL] then VHDLOptions:=VHDLOptions and Not flVHDLExtractZ;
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

Procedure TVHDLBuilderForm.LinkCorpus(C : TCorpus; List : TStringList; ExtractBIZ : boolean);
Var
  FC,J,K : integer;
  CC     : TContact;
  S,SS   : string;
  FChar  : char;
  NL     : TStringList;
//  L      : TNList;
Begin
  // Get contact count
  FC:=C.CountContact-1;
  if Assigned(C.Ptr) then Inc(FC,TList(C.Ptr).Count);
  // Start
  FChar:=',';
  List.Add('  c'+StrToID(C.LName)+' : '+StrToID(C.MName)+' port map (');
  if Length(C.LName)=0 then SS:='' else SS:=StrToID(C.LName)+'_';
  // For each contacts
  NL:=TStringList.Create;
  try
    For J:=0 to C.CountContact-1 do
      Begin
        // Get describe
        CC:=C.Contact[J];
        GetContactDescribe(CC,0,True ,FExtractBIZ and ExtractBIZ,False,False,False,False,nil);
        GetContactDescribe(CC,0,False,FExtractBIZ and ExtractBIZ,False,False,False,False,NL);
        For K:=0 to NameList.Count-1 do
          Begin
            S:='    '+NameList[K]+'=>'+StrToID({SS+}NL[K]);
            if (FC>0) or (K<NameList.Count-1) then S:=S+FChar;
            List.Add(S);
          End;
        Dec(FC);
      End;
  finally
    NL.Free;
  End;
{        L:=C.Ptr;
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
      End;}
  List.Add('  );');
End;

Procedure TVHDLBuilderForm.CreateSchemeDescribe_(Scheme : TScheme; Name : string; List : TStringList; aIsTopScheme : boolean);
Var
  CopyList : TStringList;
  Links,LinkRead,LinkWrite : TList;

  // Set unique name for corpuses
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
        {if K>0 then }C.LName:=StrToID(C.MName+'0');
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

  // Set unikal name for contacts
  Procedure aSetContactNames;
  Var
    I,J : integer;
    C   : TContact;
    CO  : TCorpus;
    Procedure aSetName(C : TContact);
    Var CPI : TContactPremodeling;
    Begin
      // Set logical name
      CPI:=C.PreModelingInfo;
      CPI.FInputNeed  :=C.IsCanSendValue;
      CPI.FOutputNeed :=C.IsCanReciveValue;
      CPI.FEnableNeed :=False;
      if FExtractBIZ then
        Begin
          CPI.FEnableNeed:=C.IsCanZ;
          if CPI.FEnableNeed then
            Begin
              if Assigned(C.Owner) then
                Begin
                  CPI.FInputName  :=StrToID(C.LName+'_i' );
                  CPI.FIEnableName:=StrToID(C.LName+'_ie');
                  CPI.FOutputName :=StrToID(C.LName+'_o' );
                  CPI.FOEnableName:=StrToID(C.LName+'_oe');
                End
              else
                Begin
                  CPI.FInputName  :=StrToID(C.LName+'_o' );
                  CPI.FIEnableName:=StrToID(C.LName+'_oe');
                  CPI.FOutputName :=StrToID(C.LName+'_i' );
                  CPI.FOEnableName:=StrToID(C.LName+'_ie');
                End;
            End
          else
            Begin
              CPI.FInputName  :=StrToID(C.LName);
              CPI.FOutputName :=CPI.FInputName;
            End;
        End
      else
        Begin
          CPI.FInputName  :=StrToID(C.LName);
          CPI.FOutputName :=CPI.FInputName;
        End;
    End;
  Begin
    For I:=0 to Scheme.CountContact-1 do
      Begin
        C:=Scheme.Contact[I];
        C.LName:=StrToID(C.Name);
        aSetName(C);
      End;

    Scheme.EnabledAll(False);
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        CO:=Scheme.Corpus[I];
        For J:=0 to CO.CountContact-1 do
          Begin
            C:=CO.Contact[J];
            C.LName:=StrToID(CO.LName+'_'+C.Name);
            aSetName(C);
          End;
      End;
  End;

  Procedure aAnalyseContactLinks(MainC : TContact);
  Var
    I,J,K   : integer;
    S,SE,SS : string;
    CPI     : TContactPreModeling;
    LPI     : TLinePremodeling;
    FComplite : boolean;
    aCanZ     : boolean;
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
            if Not CPI.ExactConnection(MainC.PreModelingInfo) then
              FComplite:=False;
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

    aCanZ:=MainC.IsCanZ;
    // if need emulate Z
    if CheckExtractZ.Checked then
      begin
        // Если источники полностью совпадают
        if FComplite then
          Begin
            // Объединим их через OR
            S:=''; SE:='';
            For I:=0 to LinkWrite.Count-1 do
              Begin
                CPI:=LinkWrite.List[I];
                // Сначала данные
                if Length(S)>0 then S:=S+' or ';
                S:=S+CPI.FOutputName;
                // Затем управляющие Z
                if aCanZ then
                  if CPI.FEnableNeed then
                    Begin
                      if Length(SE)>0 then SE:=SE+' and ';
                      SE:=SE+CPI.FOEnableName;
                    End;
              End;
            if Length(S)>0 then
              CopyList.Add('  '+MainC.PremodelingInfo.FInputName+'<='+S+';');
            if Length(SE)>0 then
              CopyList.Add('  '+MainC.PremodelingInfo.FIEnableName+'<='+SE+';');
          End
        else
          // Если источники комбинируются
          Begin
            // По всем линиям
            For I:=0 to MainC.Dimension-1 do
              Begin
                LPI:=MainC.PreModelingInfo.Lines[I];
                S:=''; SE:='';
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
                          if aCanZ and CPI.FEnableNeed then
                            Begin
                              if Length(SE)>0 then SE:=SE+' and ';
                              SE:=SE+CPI.FOEnableName+SS;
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
                  CopyList.Add('  '+CPI.FIEnableName+SS+'<='+SE+';');
              End;
          End;
        // If top scheme then add BF
        if aIsTopScheme and FExtractBIZ and Not Assigned(MainC.Owner) and MainC.IsCanZ then
          Begin
            CPI:=MainC.PremodelingInfo;
            if MainC.IsCanReciveValue then
              if MainC.Dimension>1 then
                For I:=0 to MainC.Dimension-1 do
                  Begin
                    S:='('+IntToStr(I)+')';
                    CopyList.Add('  '+MainC.LName+S+'<='+CPI.FInputName+S+
                      ' when '+CPI.FIEnableName+S+'=''0'' else ''Z'';');
                  End
              else
                CopyList.Add('  '+MainC.LName+'<='+CPI.FInputName+
                      ' when '+ CPI.FIEnableName+'=''0'' else ''Z'';');
            if MainC.IsCanSendValue then
              Begin
                CopyList.Add('  '+CPI.FOutputName+'<='+MainC.LName+';');
                CopyList.Add('  '+CPI.FOEnableName+'<='+vhdlValue('0',MainC.Dimension)+';');
              End;
          End;
      end
    else
      // if not emulate Z
      begin
        // Если источники полностью совпадают
        if FComplite then
          Begin
{            For I:=0 to LinkWrite.Count-1 do
              begin
                TContactPreModeling(LinkWrite.List[I]).FOutputName:=MainC.PremodelingInfo.FInputName;
              end;}
            S:='  '+MainC.PremodelingInfo.FInputName+'<=';
            For I:=0 to LinkWrite.Count-1 do
              CopyList.Add(S+TContactPreModeling(LinkWrite.List[I]).FOutputName+';');
          End
        else
          // Если источники комбинируются
          Begin
            // По всем линиям
            For I:=0 to MainC.Dimension-1 do
              Begin
                LPI:=MainC.PreModelingInfo.Lines[I];

                CPI:=MainC.PremodelingInfo;
                // Если нужен индекс
                if TContact(CPI.Contact).Dimension>1 then
                  SS:='('+IntToStr(I)+')' else SS:='';
                S:='  '+CPI.FInputName+SS+'<=';

                // По всем связанным контактам
                For J:=0 to LinkWrite.Count-1 do
                  Begin
                    CPI:=LinkWrite.List[J];
                    // По всем линиям связанного контакта
                    For K:=0 to TContact(CPI.Contact).Dimension-1 do
                      // Если линии свзязаны
                      if LPI.Linked[CPI.Lines[K]] then
                        Begin
                          if TContact(CPI.Contact).Dimension>1 then
                            SS:='('+IntToStr(K)+')' else SS:='';
                          CopyList.Add(S+CPI.FOutputName+SS+';');
                        End;
                  End;
              End;
          End;
      end;
    Links.Count:=0; LinkRead.Count:=0; LinkWrite.Count:=0;
  End;

  // Check links
  Procedure aCheckLinks;
  Var I,J : integer;
  Begin
    Links:=nil; LinkRead:=nil; LinkWrite:=nil;
    CopyList.Add('  -- Links...');
    try
      Links:=TList.Create; LinkRead:=TList.Create; LinkWrite:=TList.Create;
      For I:=0 to Scheme.CountCorpus-1 do
        With Scheme.Corpus[I] do
          For J:=0 to CountContact-1 do
            aAnalyseContactLinks(Contact[J]);
      For I:=0 to Scheme.CountContact-1 do aAnalyseContactLinks(Scheme.Contact[I]);
    finally
      Links.Free; LinkRead.Free; LinkWrite.Free;
    End;
  End;

  // Build new signals
  Procedure aBuildSignal;
  Var
    I,J  : integer;
    C    : TCorpus;
    CC   : TContact;
  Begin
    List.Add('  -- Internal signals...');
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        C:=Scheme.Corpus[I];
        if C.VHDLAbsent then Continue;
        For J:=0 to C.CountContact-1 do
          List.Add(GetContactDescribe(C.Contact[J],0,False,FExtractBIZ,False,True,False,True,nil)+';');
      End;
    if FExtractBIZ and aIsTopScheme then
      Begin
        For I:=0 to Scheme.CountContact-1 do
          Begin
            CC:=Scheme.Contact[I];
            if CC.IsCanZ or CC.IsCanIO then
              List.Add(GetContactDescribe(CC,0,False,FExtractBIZ,True,True,False,True,nil)+';');
          End
      End;
  End;

  Procedure aBuildMap;
  Var
    I : integer;
    C : TCorpus;
  Begin
    List.Add('  -- Link devices...');
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        // Get corpus
        C:=Scheme.Corpus[I];
        // If it absent
        if C.VHDLAbsent then Continue;
        // Link corpus
        LinkCorpus(C,List,True);
      End;
  End;

Begin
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

    // Описание устройств
    aBuildMap;
    // Построим связи
    List.AddStrings(CopyList);
  finally
    CopyList.Free;
  End;
End;

Procedure TVHDLBuilderForm.CreateSchemeDescribe__(Scheme : TScheme; Name : string; List : TStringList; aIsTopScheme : boolean);
Var
  SignalsStrs, MoveStrs, CopyList : TStringList;
  Links,LinkRead,LinkWrite : TList;
  BeginIndex : integer;

  // Set unique name for corpuses
  Procedure aSetCorpusNames;
  Var
    I,J,K : integer;
    C,CC  : TCorpus;
  Begin
    // Numerate equal names
    //! MName -> Name
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        C:=Scheme.Corpus[I];
        if Length(C.LName)<>0 then Continue;
        C.LName:=StrToID(C.Name);
        K:=0;
        For J:=I+1 to Scheme.CountCorpus-1 do
          Begin
            CC:=Scheme.Corpus[J];
            if CC.LName='' then
              if CompareText(CC.Name,C.Name)=0 then
                Begin
                  Inc(K); CC.LName:=StrToID(CC.Name+'_'+IntToStr(K));
                End;
          End;
        {if K>0 then }C.LName:=StrToID(C.Name+'_0');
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

  // Set unikal name for contacts
  Procedure aSetContactNames;
  Var
    I,J : integer;
    C   : TContact;
    CO  : TCorpus;
    Procedure aSetName(C : TContact);
    Var CPI : TContactPremodeling;
    Begin
      // Set logical name
      CPI:=C.PreModelingInfo;
      CPI.FInputNeed  :=C.IsCanSendValue;
      CPI.FOutputNeed :=C.IsCanReciveValue;
      CPI.FEnableNeed :=False;
      if FExtractBIZ then
        Begin
          CPI.FEnableNeed:=C.IsCanZ;
          if CPI.FEnableNeed then
            Begin
              if Assigned(C.Owner) then
                Begin
                  CPI.FInputName  :=StrToID(C.LName+'_i' );
                  CPI.FIEnableName:=StrToID(C.LName+'_ie');
                  CPI.FOutputName :=StrToID(C.LName+'_o' );
                  CPI.FOEnableName:=StrToID(C.LName+'_oe');
                End
              else
                Begin
                  CPI.FInputName  :=StrToID(C.LName+'_o' );
                  CPI.FIEnableName:=StrToID(C.LName+'_oe');
                  CPI.FOutputName :=StrToID(C.LName+'_i' );
                  CPI.FOEnableName:=StrToID(C.LName+'_ie');
                End;
            End
          else
            Begin
              CPI.FInputName  :=StrToID(C.LName);
              CPI.FOutputName :=CPI.FInputName;
            End;
        End
      else
        Begin
          CPI.FInputName  :=StrToID(C.LName);
          CPI.FOutputName :=CPI.FInputName;
        End;
    End;
  Begin
    For I:=0 to Scheme.CountContact-1 do
      Begin
        C:=Scheme.Contact[I];
        C.LName:=StrToID(C.Name);
        aSetName(C);
      End;

    Scheme.EnabledAll(False);
    For I:=0 to Scheme.CountCorpus-1 do
      Begin
        CO:=Scheme.Corpus[I];
        For J:=0 to CO.CountContact-1 do
          Begin
            C:=CO.Contact[J];
            C.LName:=StrToID(CO.LName+'_'+C.Name);
            aSetName(C);
          End;
      End;
  End;

  Procedure aAnalyseContactLinks(MainC : TContact);
  Var
    I,J,K   : integer;
    S,SE,SS : string;
    CPI     : TContactPreModeling;
    LPI     : TLinePremodeling;
    FComplite : boolean;
    aCanZ     : boolean;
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
            if Not CPI.ExactConnection(MainC.PreModelingInfo) then
              FComplite:=False;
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

    aCanZ:=MainC.IsCanZ;
    // if need emulate Z
    if CheckExtractZ.Checked then
      begin
        // Если источники полностью совпадают
        if FComplite then
          Begin
            // Объединим их через OR
            S:=''; SE:='';
            For I:=0 to LinkWrite.Count-1 do
              Begin
                CPI:=LinkWrite.List[I];
                // Сначала данные
                if Length(S)>0 then S:=S+' or ';
                S:=S+CPI.FOutputName;
                // Затем управляющие Z
                if aCanZ then
                  if CPI.FEnableNeed then
                    Begin
                      if Length(SE)>0 then SE:=SE+' and ';
                      SE:=SE+CPI.FOEnableName;
                    End;
              End;
            if Length(S)>0 then
              CopyList.Add('  '+MainC.PremodelingInfo.FInputName+'<='+S+';');
            if Length(SE)>0 then
              CopyList.Add('  '+MainC.PremodelingInfo.FIEnableName+'<='+SE+';');
          End
        else
          // Если источники комбинируются
          Begin
            // По всем линиям
            For I:=0 to MainC.Dimension-1 do
              Begin
                LPI:=MainC.PreModelingInfo.Lines[I];
                S:=''; SE:='';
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
                          if aCanZ and CPI.FEnableNeed then
                            Begin
                              if Length(SE)>0 then SE:=SE+' and ';
                              SE:=SE+CPI.FOEnableName+SS;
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
                  CopyList.Add('  '+CPI.FIEnableName+SS+'<='+SE+';');
              End;
          End;
        // If top scheme then add BF
        if aIsTopScheme and FExtractBIZ and Not Assigned(MainC.Owner) and MainC.IsCanZ then
          Begin
            CPI:=MainC.PremodelingInfo;
            if MainC.IsCanReciveValue then
              if MainC.Dimension>1 then
                For I:=0 to MainC.Dimension-1 do
                  Begin
                    S:='('+IntToStr(I)+')';
                    CopyList.Add('  '+MainC.LName+S+'<='+CPI.FInputName+S+
                      ' when '+CPI.FIEnableName+S+'=''0'' else ''Z'';');
                  End
              else
                CopyList.Add('  '+MainC.LName+'<='+CPI.FInputName+
                      ' when '+ CPI.FIEnableName+'=''0'' else ''Z'';');
            if MainC.IsCanSendValue then
              Begin
                CopyList.Add('  '+CPI.FOutputName+'<='+MainC.LName+';');
                CopyList.Add('  '+CPI.FOEnableName+'<='+vhdlValue('0',MainC.Dimension)+';');
              End;
          End;
      end
    else
      // if not emulate Z
      begin
        // Если источники полностью совпадают
        if FComplite then
          Begin
{            For I:=0 to LinkWrite.Count-1 do
              begin
                TContactPreModeling(LinkWrite.List[I]).FOutputName:=MainC.PremodelingInfo.FInputName;
              end;}
            S:='  '+MainC.PremodelingInfo.FInputName+'<=';
            For I:=0 to LinkWrite.Count-1 do
              CopyList.Add(S+TContactPreModeling(LinkWrite.List[I]).FOutputName+';');
          End
        else
          // Если источники комбинируются
          Begin
            // По всем линиям
            For I:=0 to MainC.Dimension-1 do
              Begin
                LPI:=MainC.PreModelingInfo.Lines[I];

                CPI:=MainC.PremodelingInfo;
                // Если нужен индекс
                if TContact(CPI.Contact).Dimension>1 then
                  SS:='('+IntToStr(I)+')' else SS:='';
                S:='  '+CPI.FInputName+SS+'<=';

                // По всем связанным контактам
                For J:=0 to LinkWrite.Count-1 do
                  Begin
                    CPI:=LinkWrite.List[J];
                    // По всем линиям связанного контакта
                    For K:=0 to TContact(CPI.Contact).Dimension-1 do
                      // Если линии свзязаны
                      if LPI.Linked[CPI.Lines[K]] then
                        Begin
                          if TContact(CPI.Contact).Dimension>1 then
                            SS:='('+IntToStr(K)+')' else SS:='';
                          CopyList.Add(S+CPI.FOutputName+SS+';');
                        End;
                  End;
              End;
          End;
      end;
    Links.Count:=0; LinkRead.Count:=0; LinkWrite.Count:=0;
  End;

  // Check links
  Procedure aCheckLinks;
  Var I,J : integer;
  Begin
    Links:=nil; LinkRead:=nil; LinkWrite:=nil;
    CopyList.Add('  -- Links...');
    try
      Links:=TList.Create; LinkRead:=TList.Create; LinkWrite:=TList.Create;
      For I:=0 to Scheme.CountCorpus-1 do
        With Scheme.Corpus[I] do
          For J:=0 to CountContact-1 do
            aAnalyseContactLinks(Contact[J]);
      For I:=0 to Scheme.CountContact-1 do aAnalyseContactLinks(Scheme.Contact[I]);
    finally
      Links.Free; LinkRead.Free; LinkWrite.Free;
    End;
  End;

  // Build new signals
  Procedure aBuildSignal;
  Var
    I,J  : integer;
    S    : string;
  Begin
    SignalsStrs.Sorted:=False;
    For I:=0 to SignalsStrs.Count-1 do
      begin
        S:=SignalsStrs[I];
        J:=Integer(SignalsStrs.Objects[I]);
        S:='  signal '+S+' : std_logic';
        if J>1 then S:=S+'_vector('+IntToStr(J-1)+' downto 0)';
        SignalsStrs[I]:=S+';';
      end;
    if SignalsStrs.Count=0 then exit;
    SignalsStrs.Insert(0,'  -- Internal signals...');
    List.Insert(BeginIndex,SignalsStrs.Text);
  End;

  Procedure aBuildMap;
  Var
    I,J,II,JJ,K,KK : integer;
    C : TCorpus;
    CC : TContact;
    S,SS    : string;
    MapStrs : TStringList;
    //////////////////// New ////////////////////
    Procedure aConnectLine(CDst,CSrc : TContact; IDst,ISrc : integer);
    var
      I : integer;
      S : string;
    begin
      if CSrc.Dimension=1 then I:=-2 else I:=ISrc;
      if CSrc.Owner<>nil then
        if CSrc.PreModelingInfo.GetLinkName(ISrc)='' then
          begin
            CSrc.PreModelingInfo.CreateLinkNames;
            SignalsStrs.AddObject(CSrc.LName,Pointer(CSrc.Dimension));
            CSrc.PremodelingInfo.LinkNames[ISrc]:=CSrc.LName;
            CSrc.PreModelingInfo.LinkNames.Objects[ISrc]:=Pointer(I);
          end;
      if CDst=nil then exit;
      if (Integer(CDst.PreModelingInfo.LinkNames.Objects[IDst])=-1) and (CDst.Owner<>nil) then
        begin
          CDst.PreModelingInfo.LinkNames[IDst]:=CSrc.LName;
          CDst.PreModelingInfo.LinkNames.Objects[IDst]:=Pointer(I);
        end
      else
        begin
//          if Integer(CDst.PreModelingInfo.LinkNames.Objects[IDst])>=0 then exit; //! =-1
//          if Integer(CDst.PreModelingInfo.LinkNames.Objects[IDst])<>-1 then exit;
          S:='  '+CDst.LName;
          if CDst.Dimension>1 then S:=S+'('+IntToStr(IDst)+')';
          S:=S+' <= '+CSrc.LName;
          if CSrc.Dimension>1 then S:=S+'('+IntToStr(ISrc)+')';
          MoveStrs.Add(S+';');
        end;
    end;

    Procedure aMoveLinkMainIO(C : TContact);
    var
      C2      : TContact;
      I,J,K : integer;
      Links   : TList;
      LPI     : TLinePremodeling;
    begin
      C.PreModelingInfo.IsLinked:=True;
      Links:=C.PreModelingInfo.GetConnections;
      try
        For I:=Links.Count-1 downto 0 do
          begin
            C2:=TContact(TContactPreModeling(Links.List[I]).Contact);
            if C.PreModelingInfo.ExactConnection(C2.PremodelingInfo) then
              begin
                if C2.Owner<>nil then
                  SignalsStrs.AddObject(C2.LName,Pointer(C2.Dimension));
                if C2.Owner=nil then
                  MoveStrs.Add('  '+C2.LName+' <= '+C.LName+';')
                else
                  C2.LName:=C.LName;
                C2.PreModelingInfo.IsLinked:=True;
                FreeAndNil(C2.PreModelingInfo.LinkNames);
                Continue; 
              end;
            C2.PreModelingInfo.CreateLinkNames;
            For J:=0 to C.Dimension-1 do
              if C.PremodelingInfo.GetLinkName(J)='' then
                begin
                  LPI:=C.PreModelingInfo.Lines[J];
                  For K:=0 to C2.Dimension-1 do
                    if LPI.Linked[C2.PremodelingInfo.Lines[K]] then
                      aConnectLine(C2,C,K,J);
                end;
          end;
      finally
        Links.Free;
      end;
    end;
    Procedure aMoveLinkMain(C : TContact);
    var
      C2    : TContact;
      I,J   : integer;
      Links : TList;
      LPI   : TLinePremodeling;
      F     : boolean;
    begin
      if C.PreModelingInfo.IsLinked then exit;
      if not C.IsCanReciveValue then exit;
      C.PreModelingInfo.CreateLinkNames;

      For I:=0 to C.Dimension-1 do
        begin
          Links:=C.PremodelingInfo.Lines[I].GetConnections;
          try
            // For each links
            For J:=Links.Count-1 downto 0 do
              begin
                // Get source contact
                C2:=TLinePremodeling(Links.List[J]).Owner.Contact;
                // if C connected with BI pin then exit
                if (C2.Owner=nil) and (C2.MType=mtBI) then
                  begin Links.Clear; break; end;
                // if not source then delete
                if not C2.IsCanSendValue then
                  Links.Delete(J);
              end;
            // if no source then next
            if Links.Count=0 then Continue;
            // Check linked
            F:=Integer(C.PreModelingInfo.LinkNames.Objects[I])=-1;
            // if single connection
            if (Links.Count=1) and F then
              aConnectLine(C,TLinePremodeling(Links.List[0]).Owner.Contact,I,TLinePremodeling(Links.List[0]).IndexOf)
            else
              begin
                aConnectLine(nil,C,0,I);
                For J:=0 to Links.Count-1 do
                  begin
                    LPI:=Links.List[J];
                    aConnectLine(C,LPI.Owner.Contact,I,LPI.IndexOf);
                  end;
              end;
          finally
            Links.Free;
          end;
        end;
    end;
  Begin
    For I:=0 to Scheme.CountContact-1 do
      begin
        CC:=Scheme.Contacts.List[I];
        if CC.MType=mtBI then
          aMoveLinkMainIO(CC);
      end;

    For I:=0 to Scheme.CountContact-1 do
      aMoveLinkMain(Scheme.Contacts.List[I]);
    For I:=0 to Scheme.CountCorpus-1 do
      begin
        C:=Scheme.Corpus[I];
        For J:=0 to C.Contacts.Count-1 do
          aMoveLinkMain(C.Contacts.List[J]);
      end;

    /////////////////////////////////////////////////////
    MoveStrs.Duplicates:=dupIgnore;
    MoveStrs.Sort;

    List.Add('  -- Link devices...');
    MapStrs:=TStringList.Create;
    try
      For I:=0 to Scheme.CountCorpus-1 do
        Begin
          // Get corpus
          C:=Scheme.Corpus[I];
          // If it absent
          if C.VHDLAbsent then Continue;
          // Link corpus
          List.Add('  c'+StrToID(C.LName)+' : '+StrToID(C.MName)+' port map (');
          if Length(C.LName)=0 then SS:='' else SS:=StrToID(C.LName)+'_';
          MapStrs.Clear;
          For J:=0 to C.CountContact-1 do
            Begin
              // Get describe
              CC:=C.Contact[J];
              if CC.PreModelingInfo.LinkNames<>nil then
                begin
                  S:=''; K:=-2; JJ:=-10; KK:=0;
                  For II:=CC.Dimension-1 downto -1 do
                    begin
                      if II>=0 then
                        begin
                          SS:=CC.PreModelingInfo.LinkNames[II];
                          KK:=Integer(CC.PreModelingInfo.LinkNames.Objects[II]);
                          if (SS='') or (KK=-1) then
                            begin
                              if CC.Dimension=1 then KK:=-2 else KK:=II;
                              SS:=CC.LName;
                              SignalsStrs.AddObject(CC.LName,Pointer(CC.Dimension));
                            end;
                          // Если это продолжение
                          if (S=SS) and (JJ-1=KK) then begin JJ:=KK; Continue; end;
                          // Если это начало
                          if (JJ=-1) or (JJ=-10) then
                            begin S:=SS; K:=II; JJ:=KK; Continue; end;
                        end;
                      // Если это конец
                      if (JJ=-2) or (JJ>=0) then
                        begin
                          // Если соеденён только один бит
                          if S='' then
                            begin
                              SignalsStrs.AddObject(CC.LName,Pointer(CC.Dimension));
                              S:=CC.LName;
                            end;
                          if II=K-1 then
                            begin
                              if JJ>=0 then S:=S+'('+IntToStr(JJ)+')';
                              S:=' => '+S;
                              if CC.Dimension>1 then S:='('+IntToStr(II+1)+')'+S;
                              MapStrs.Add('     '+StrToID(CC.Name)+S);
                            end
                          else
                            begin
                              if K-II=CC.Dimension then
                                MapStrs.Add(Format('     %s => %s(%d downto %d)',
                                  [StrToID(CC.Name),S,JJ+(K-II-1),JJ]))
                              else
                                MapStrs.Add(Format('     %s(%d downto %d) => %s(%d downto %d)',
                                  [StrToID(CC.Name),K,II+1,S,JJ+(K-II-1),JJ]));
                            end;
                        end;
                      S:=SS; K:=II; JJ:=KK;
                    end;
                end
              else
                begin
                  if not CC.PreModelingInfo.IsLinked then
                    SignalsStrs.AddObject(CC.LName,Pointer(CC.Dimension));
                  MapStrs.Add('     '+StrToID(CC.Name)+' => '+CC.LName);
                end;
            End;
          For J:=0 to MapStrs.Count-2 do
            List.Add(MapStrs[J]+',');
          if MapStrs.Count>0 then
            List.Add(MapStrs[MapStrs.Count-1]+');');
        End;
    finally
      MapStrs.Free;
    end;
  End;

Begin
  Scheme.PrepareModeling;
  CopyList:=nil; SignalsStrs:=nil; MoveStrs:=nil;
  try
    CopyList:=TStringList.Create; SignalsStrs:=TStringList.Create; MoveStrs:=TStringList.Create;
    SignalsStrs.Duplicates:=dupIgnore;
    SignalsStrs.Sorted:=True;

    // Пронумеруем одинаковые имена (AND2LLL0 AND2LLL1 AND2LLL2)
    aSetCorpusNames;
    // Установим имена контактов
    aSetContactNames;

    List.Add('architecture behavior of '+StrToID(Name)+' is');
    // Описание компонент
    aBuildComponent;

    // Настроим имена и связи
//    aCheckLinks;
    // Описание переменных

    BeginIndex:=List.Add('begin');

    aBuildMap;
    aBuildSignal;
    List.Add(MoveStrs.Text);
  finally
    CopyList.Free;
    SignalsStrs.Free;
    MoveStrs:=nil;
  End;
End;

Procedure   TVHDLBuilderForm.CreateSchemeDescribe2(Scheme : TScheme; Name : string; List : TStringList);
Begin
  List.Add('end behavior;');
End;

procedure TVHDLBuilderForm.FormCreate(Sender: TObject);
begin
  VHDLBuilderForm:=Self;
end;

procedure TVHDLBuilderForm.FormDestroy(Sender: TObject);
begin
  VHDLBuilderForm:=nil;
end;

End.
