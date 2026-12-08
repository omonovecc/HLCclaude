unit EnvOptionsForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ComCtrls, SystemPlus, Registry, Keys,
  Help, UHelp, Constants, Broadcasting, UMemorySet, UExtDesigner,
  USections, Spin, SpinLongEdit, EditDelay, UConsts, Buttons,
  ExtSoft, IntTypes, EditTime, uHIComps, Mask;

type
  PContactViewType = ^TContactViewType;
  TContactViewType = (vtLineStateOnly, vtOutputStateOnly, vtBothStates);
  TContactValueParameter = (vp0,vp1);
  TShortString = string[255];

const
  CContactViewType : array[0..2] of TContactViewType = (vtLineStateOnly, vtOutputStateOnly, vtBothStates);
  CContactValueParameter : TContactValueParameter = vp0;

  tgoModeling                =  $01;
  tgoVHDL                    =  $02;
  tgoVHDLExt                 =  $04;
  tgoAutoStart               =  $08;
  tgoBuildStatist            =  $10;
  tgoFullOutputTesting       =  $20;
  tgoDLInfo                  =  $40;
  tgoUniICS                  =  $80;

type
  ROptions = record
	HelpBrowser: TBrowserType;
	ContactViewType : TContactViewType;
	RealTime, SaveTime, UseTest, UseSubTest, UpdateAlways : boolean;
	SaveTrace, ShowStartupOptions, NoneStopModeling: boolean;
	TimeLimit    : TTime;
	AddLineAsBus : boolean;

	CompactWindowType : boolean;
	EnableWinterWindows : boolean;

	AnalyseTime : TTime;

	UnitedOptions : boolean;
	StopOnError : boolean;
	SaveTraceInRange : boolean;
	SaveFrom,SaveTo : TTime;
	CheckReceiver,CheckSource,CheckCanFired : boolean;
	CLMode,CMDMode,NeedLoadModelingDesktop, WizardMode : boolean;
	DefaultTestFile        : TShortString;
	DefaultVHDLFile        : TShortString;
	FlagVHDLTest           : boolean;

	PinNameAsBusName       : boolean;
	ModelingOptimization   : boolean;
	SaveLogFile            : boolean;
	VHDL_making            : boolean;
	GlobalMemorySet        : boolean;
	GlobalMemorySetData    : TMemorySet;
	ModelingPriority       : TPriority;

    BufferedOutput         : boolean;
	FullOutputTesting      : boolean;
    SchemeOutputValue      : boolean;
    SafeMemoryPool         : integer;
    ShowComment            : boolean;
    ConfirmInternal        : boolean;
    VHDLOutputDir          : TShortString;

    // Test gen options
    tgoVHDLTester : TShortString;
    tgoStatist    : TShortString;
    tgoOutput     : TShortString;
    tgoFlags      : integer;
  end;

  TOptions = class(TPublic)
	private
{      FHelpBrowser: TBrowserType;
	  FContactViewType : TContactViewType;
	  FRealTime,FTimed, FUseTest, FUseSubTest,
      FUpdateAlways : boolean;
      FSaveTrace, FShowStartupOptions, FNoneStopModeling: boolean;
	  FTimeLimit    : TTime;
      FAddLineAsBus : boolean;

      FCompactWindowType : boolean;
      FEnableWinterWindows : boolean;

      FAnalyseTime : TTime;}
      fLoadDesktop, fLoadWInterDesktop : boolean;

      function  GetHelpBrowserN: integer;
      procedure SetHelpBrowserN(n : integer);
      function  GetContactViewType: integer;
      procedure SetContactViewTypeN(n: integer);
      procedure SetContactViewType(a : TContactViewType);
      Procedure SetAddLineAsBus(F : boolean);
	  Function  GetModelProtectLevel : integer;
      Procedure SetModelProtectLevel(I : integer);
	  Procedure SetAnalyseTime(T : TTime);
	function GetLoadWInterDesktop: boolean;
    function GetLoadDesktop: boolean;
    public
	  Data : ROptions;
// отображение значений
      property SaveTraceInRange        : boolean read Data.SaveTraceInRange write Data.SaveTraceInRange;
      property SaveFrom                : TTime read Data.SaveFrom write Data.SaveFrom;
      property SaveTo                  : TTime read Data.SaveTo write Data.SaveTo;
      property CheckReceiver           : boolean read Data.CheckReceiver write Data.CheckReceiver;
      property CheckSource             : boolean read Data.CheckSource write Data.CheckSource;
      property CheckCanFired           : boolean read Data.CheckCanFired write Data.CheckCanFired;
      property CLMode                  : boolean read Data.CLMode write Data.CLMode;
      property CMDMode                 : boolean read Data.CMDMode write Data.CMDMode;
      property WizardMode              : boolean read Data.WizardMode write Data.WizardMode;
      property NeedLoadModelingDesktop : boolean read Data.NeedLoadModelingDesktop write Data.NeedLoadModelingDesktop;
      property DefaultTestFile         : TShortString read Data.DefaultTestFile write Data.DefaultTestFile;
      property DefaultVHDLFile         : TShortString read Data.DefaultVHDLFile write Data.DefaultVHDLFile;
      property FlagVHDLTest            : boolean read Data.FlagVHDLTest write Data.FlagVHDLTest;

	  property PinNameAsBusName       : boolean read Data.PinNameAsBusName write Data.PinNameAsBusName;
	  property ModelingOptimization   : boolean read Data.ModelingOptimization write Data.ModelingOptimization;
	  property SaveLogFile            : boolean read Data.SaveLogFile write Data.SaveLogFile;
	  property VHDL_making            : boolean read Data.VHDL_making write Data.VHDL_making;
	  property GlobalMemorySet        : boolean read Data.GlobalMemorySet write Data.GlobalMemorySet;
	  property GlobalMemorySetData    : TMemorySet read Data.GlobalMemorySetData write Data.GlobalMemorySetData;
	  property ModelingPriority       : TPriority read Data.ModelingPriority write Data.ModelingPriority;

	  property BufferedOutput         : boolean read Data.BufferedOutput write Data.BufferedOutput;
	  property FullOutputTesting      : boolean read Data.FullOutputTesting write Data.FullOutputTesting;
	  property SchemeOutputValue      : boolean read Data.SchemeOutputValue write Data.SchemeOutputValue;
	  property SafeMemoryPool         : integer read Data.SafeMemoryPool write Data.SafeMemoryPool;
	  property ShowComment            : boolean read Data.ShowComment write Data.ShowComment;
	  property ConfirmInternal        : boolean read Data.ConfirmInternal write Data.ConfirmInternal;
	  property VHDLOutputDir          : TShortString read Data.VHDLOutputDir write Data.VHDLOutputDir;

	  // Test gen options
	  property tgoVHDLTester : TShortString read Data.tgoVHDLTester write Data.tgoVHDLTester;
	  property tgoStatist    : TShortString read Data.tgoStatist write Data.tgoStatist;
	  property tgoOutput     : TShortString read Data.tgoOutput write Data.tgoOutput;
	  property tgoFlags      : integer read Data.tgoFlags write Data.tgoFlags;

	  property AnalyseTime   : TTime read Data.AnalyseTime write SetAnalyseTime;
	  property LoadWInterDesktop : boolean read GetLoadWInterDesktop write fLoadWInterDesktop;
	  property LoadDesktop : boolean read GetLoadDesktop write fLoadDesktop;

	  property AddLineAsBus  : boolean read Data.AddLineAsBus write SetAddLineAsBus;
	  property ContactViewType: TContactViewType read Data.ContactViewType write SetContactViewType;
	  property ContactViewTypeN: integer read GetContactViewType write SetContactViewTypeN;
// help
	  property HelpBrowserN: integer read GetHelpBrowserN write SetHelpBrowserN;
	  property HelpBrowser: TBrowserType read Data.HelpBrowser;
// modeling options
	  property NoneStopModeling: boolean read Data.NoneStopModeling write Data.NoneStopModeling;
	  property TimeLimit: TTime read Data.TimeLimit write Data.TimeLimit;
	  property SaveTime: boolean read Data.SaveTime write Data.SaveTime; // Замерять время исп-я моделей ?
	  property UseTest: boolean read Data.UseTest write Data.UseTest;
	  property UseSubTest: boolean read Data.UseSubTest write Data.UseSubTest;
	  property SaveTrace: boolean read Data.SaveTrace write Data.SaveTrace;
	  property ShowStartupOptions: boolean read Data.ShowStartupOptions write Data.ShowStartupOptions;
	  property RealTime: boolean read Data.RealTime write Data.RealTime;
	  property UpdateAlways : boolean read Data.UpdateAlways write Data.UpdateAlways;
// analys
	  property CompactWindowType : boolean read Data.CompactWindowType write Data.CompactWindowType;
	  property EnableWinterWindows : boolean read Data.EnableWinterWindows write Data.EnableWinterWindows;
	  property ModelProtectLevel : integer read GetModelProtectLevel write SetModelProtectLevel;

	  constructor Create; { грузит значения из реестра }
	  function ContactViewTypeToString(v : TContactViewType): string;
	public
  end;

Const
  Options: TOptions = nil;

Type
  TEnvOptions = class(TForm)
    PanelMain: TPanel;
    PageControl: TPageControl;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    TabModeling: TTabSheet;
    TabMain: TTabSheet;
    GroupMessage: TGroupBox;
	CheckMessOnTop: TCheckBox;
	CheckDoubleEqualOne: TCheckBox;
    GroupModelingOptions: TGroupBox;
    UseTest: TCheckBox;
	UseSubTest: TCheckBox;
    SaveTrace: TCheckBox;
    SaveTime: TCheckBox;
    CheckShowOptions: TCheckBox;
    CheckRealTime: TCheckBox;
    GroupDeviceEditor: TGroupBox;
    CheckDEDefault: TCheckBox;
    CheckDECopy: TRadioButton;
    CheckDERef: TRadioButton;
    GroupDebug: TGroupBox;
    BoxDDragCursor: TComboBox;
    LabelDDragCursor: TLabel;
    CheckDEAutoSave: TCheckBox;
    CheckUpdate: TCheckBox;
    GroupTime: TGroupBox;
    TimeLimit: TEditDelay;
    LabelTimeLimit_: TLabel;
	CheckNonstopModeling: TCheckBox;
	GroupSaveRange: TGroupBox;
    LabelFrom: TLabel;
    LabelTo: TLabel;
	EditTo: TEditDelay;
    EditFrom: TEditDelay;
    CheckSaveTraceRange: TCheckBox;
    CheckDEAutoSetContactName: TCheckBox;
    CheckDEFixedCorpusText: TCheckBox;
    GroupCompile: TGroupBox;
    CheckPinNameAsBusName: TCheckBox;
    GroupWindowsType: TGroupBox;
    CheckVariableType: TRadioButton;
    CheckFixedType: TRadioButton;
    GroupChecking: TGroupBox;
    CheckReceiver: TCheckBox;
    CheckSource: TCheckBox;
    LabelChange: TLabel;
    BoxChange: TComboBox;
    BoxModelCheckingLevel: TComboBox;
    LabelModelLevelChecking: TLabel;
	CheckCanFired: TCheckBox;
	CheckModelingOptimization: TCheckBox;
    CheckSaveLogFile: TCheckBox;
    GroupPremodeling: TGroupBox;
	CheckGlobalMemorySet: TCheckBox;
    ButtonMemory: TBitBtn;
    CheckBufferedOutput: TCheckBox;
    CheckSchemeOutputValue: TCheckBox;
    LabelSafememoryPool: TLabel;
    EditSafememoryPool: TEdit;
    LabelModelingPriority: TLabel;
    EditModelingPriority: TComboBox;
    GroupBoxMain: TGroupBox;
    CheckShowWellcome: TCheckBox;
    CheckShowComment: TCheckBox;
    CheckConfirmInternal: TCheckBox;
    BoxTextColor: TEditColor;
    CheckShowEnvironment: TCheckBox;
    CheckShowDevice: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
	procedure ButtonOkClick(Sender: TObject);
	procedure FormShow(Sender: TObject);
    procedure CheckSaveTraceRangeClick(Sender: TObject);
    procedure CheckNonstopModelingClick(Sender: TObject);
	function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
    procedure ButtonMemoryClick(Sender: TObject);
  private
    { Private declarations }
    MemoryData : TMemorySet;
  public
    { Public declarations }
    Procedure LoadPhrase;
    Function  HandleEvent(var Message: TMessage) : boolean;
    class Procedure SaveDesktop(DSK : TSectionStrings);
    class Procedure LoadDesktop(DSK : TSectionStrings);
  end;

Var
  EnvOptions : TEnvOptions;

procedure ShowEnvOptionsForm;

implementation

uses
  UMain, Phrase, ULanguage, UCMConsts, USecConsts, UColorDialog,
  UAnnotateForm, UProjectInspector, UMessageWindow, ModelingSession,
  GiveService, TimeNavigatorForm;

{$R *.DFM}

{=========================== TOptions ================================}

function TOptions.ContactViewTypeToString(v : TContactViewType): string;
const
  ViewTypeStrings : array[0..2] of string = (
    'состояния линий', 'выходные значения', 'оба типа' );
begin
  Result:=ViewTypeStrings[Ord(v)];
end;

function TOptions.GetContactViewType: integer;
begin
  Result:=Ord(ContactViewType);
end;

procedure TOptions.SetContactViewType(a : TContactViewType);
begin
  if Data.ContactViewType=a then exit else Data.ContactViewType:=a;
  Dispatcher.SendMessage(Self, cmCCVTFChanged, @Data.ContactViewType, pointer(Ord(a)), nil);
end;

procedure TOptions.SetContactViewTypeN(n: integer);
//const
//  ViewTypes: array[0..2] of TContactViewType =
//          (vtLineStateOnly, vtOutputStateOnly, vtBothStates);
begin
  ContactViewType:=CContactViewType[n];
end;

function TOptions.GetHelpBrowserN: integer;
begin
  Result:=ord(HelpBrowser);
end;

procedure TOptions.SetHelpBrowserN(n : integer);
Const
  BrowserTypes : array[0..3] of TBrowserType = (
    btDefault, btIExplore, btNetscape, btInternal );
begin
  Data.HelpBrowser:=BrowserTYpes[n];
  SetBrowserType(Data.HelpBrowser);
end;

Procedure TOptions.SetAddLineAsBus(F : boolean);
Begin
  Data.AddLineAsBus:=F;
  SendAppMessage(cmRereadOptions,0);
End;

Function  TOptions.GetModelProtectLevel : integer;
Begin
  Result:=HLCCADInterfaceObj.ProtectionLevel;
End;

Procedure TOptions.SetModelProtectLevel(I : integer);
Begin
  HLCCADInterfaceObj.ProtectionLevel:=I;
End;

Procedure TOptions.SetAnalyseTime(T : TTime);
Begin
  Data.AnalyseTime:=T;
  TimeCommander.SendedTime:=T;
End;

constructor TOptions.Create; { грузит значения из реестра }
begin
  inherited Create;
  Data.StopOnError   := true;
  ShowComment        :=True;
  ConfirmInternal    :=True;
  SaveFrom           :=0;
  SaveTo             :=1000000;
  TimeLimit          :=1000000;
  NoneStopModeling   :=False;
  SaveTime           :=False;
  UseTest            :=True;
  UseSubTest         :=False;
  SaveTrace          :=true;
  ShowStartupOptions :=False;
  RealTime           :=False;
  UpdateAlways       :=False;
  ModelingOptimization:=False;
  SaveLogFile        :=False;
  ContactViewTypeN   :=0;
  CheckReceiver      :=True;
  CheckSource        :=True;
  CheckCanFired      :=True;
  ModelProtectLevel  :=1;
  BufferedOutput     :=True;
  HelpBrowserN       :=3;
  fLoadWInterDesktop := True;
  fLoadDesktop       := True;

  GlobalMemorySet := True;
  Data.GlobalMemorySetData.SType := mtByte;
  Data.GlobalMemorySetData.Constant := 0;

//  ModelingPriority:=pcHighPriority;
  ModelingPriority := pcNormalPriority;

  SchemeOutputValue:=True;
  tgoOutput:='D:\Tester';
  tgoFlags :=tgoModeling+tgoBuildStatist;
end;

{=====================================================================}

procedure ShowEnvOptionsForm;
var
  W : TEnvOptions;
begin
  Application.CreateForm(TEnvOptions, w);
  if not Assigned(w) then exit;
  try
	if W.ShowModal<>mrOk then exit;
	Options.HelpBrowserN:=0; //W.GroupHelp.ItemIndex;
	Options.NoneStopModeling:=W.CheckNonstopModeling.Checked;
	Options.RealTime:=W.CheckRealTime.Checked;
	Options.TimeLimit:=W.TimeLimit.Delay;
	Options.SaveTime:=W.SaveTime.Checked;
	Options.UseTest:=W.UseTest.Checked;
	Options.UseSubTest:=W.UseSubTest.Checked;
	Options.SaveTrace:=W.SaveTrace.Checked;
	Options.ShowStartupOptions:=W.CheckShowOptions.Checked;
	Options.UpdateAlways:=W.CheckUpdate.Checked;
	Options.ModelingOptimization:=W.CheckModelingOptimization.Checked;
	Options.SaveLogFile:=W.CheckSaveLogFile.Checked;
  finally
	w.Release;
  end;
end;

Procedure TEnvOptions.LoadPhrase;
Begin
  if Not IsLanguageLoaded then Exit;
							 Caption:=Ph(pheoTitle                );

  // Slava
  TabMain                   .Caption:=Ph(pheoMain                 );
  GroupMessage              .Caption:=Ph(pheoMessage              );
  CheckMessOnTop            .Caption:=Ph(pheoMessOnTop            );
  CheckDoubleEqualOne       .Caption:=Ph(pheoDoubleEqualOne       );
  GroupDeviceEditor         .Caption:=Ph(pheoDeviceEditor         );
  CheckDEDefault            .Caption:=Ph(pheoDEDefault            );
  CheckDECopy               .Caption:=Ph(pheoDECopy               );
  CheckDERef                .Caption:=Ph(pheoDERef                );
  CheckDEAutoSave           .Caption:=Ph(pheoDEAutoSave           );
  CheckDEAutoSetContactName .Caption:=Ph(pheoDEAutoSetContactName );
  CheckDEFixedCorpusText    .Caption:=Ph(pheoDEFixedCorpusText    );
  GroupDebug                .Caption:=Ph(pheoDebug                );
  LabelDDragCursor          .Caption:=Ph(pheoDDragCursor          );
  LabelChange               .Caption:=Ph(phoeChangingValue        );

  GroupCompile              .Caption:=Ph(pheoCompile              );
  CheckPinNameAsBusName     .Caption:=Ph(pheoPinNameAsBusName     );

  // Andrew
{  GroupHelp                 .Caption:=Ph(phmeoGroupHelp           );
  GroupHelp.Items.Clear;
  GroupHelp.Items.Add(Ph(phmeoDefaultSystemBrowser));
  GroupHelp.Items.Add(Ph(phmeoMSInternetExplore   ));
  GroupHelp.Items.Add(Ph(phmeoNetscapeNavigator   ));
  GroupHelp.Items.Add(Ph(phmeoInternalBrowser     ));}

  TabModeling               .Caption:=Ph(phmeoModeling            );
  GroupModelingOptions      .Caption:=Ph(phmeoModelingOptions);
  CheckUpdate               .Caption:=Ph(phmeoUpdateAlways);
  CheckModelingOptimization .Caption:=Ph(pheoCheckModelingOptimization);
  CheckSaveLogFile          .Caption:=Ph(pheoSaveLogFile);
  UseTest                   .Caption:=Ph(phmeoUseTestFile);
  UseSubTest                .Caption:=Ph(phmeoUseSubTestFiles);
  SaveTrace                 .Caption:=Ph(phmeoSaveTrace);
  LabelTimeLimit_           .Caption:=Ph(phmeoTimeLimit);
  SaveTime                  .Caption:=Ph(phmeoSaveTime);
  CheckShowOptions          .Caption:=Ph(phmeoShowStartupOptions);
  CheckShowComment          .Caption:=Ph(pheomShowComments);
  CheckConfirmInternal      .Caption:=Ph(pheomConfirmInternal);
//  LabelBufferSize           .Caption:=Ph(phmeoBufferSize);
  CheckNonstopModeling      .Caption:=Ph(phmeoNoneStopModeling);
  CheckRealTime             .Caption:=Ph(phmeoRealTimeModeling);
  CheckSaveTraceRange       .Caption:=Ph(phmeoSaveTraceInRange);
  LabelFrom                 .Caption:=Ph(phmeoSaveFrom);
  LabelTo                   .Caption:=Ph(phmeoSaveTo);

  CheckSaveTraceRange.Width:=Canvas.TextWidth(CheckSaveTraceRange.Caption+'Wg');
  CheckNonstopModeling.Width:=Canvas.TextWidth(CheckNonstopModeling.Caption+'Wg');

  GroupWindowsType          .Caption:=Ph(pheoWindowsType           );
  CheckVariableType         .Caption:=Ph(pheowtVariableType        );
  CheckFixedType            .Caption:=Ph(pheowtFixedType           );

  GroupChecking             .Caption:=Ph(pheoChecking              );
  CheckReceiver             .Caption:=Ph(pheoCheckReceiver         );
  CheckSource               .Caption:=Ph(pheoCheckSource           );
  CheckCanFired             .Caption:=Ph(pheoCheckCanFired         );
  LabelModelLevelChecking   .Caption:=Ph(pheoCheckModelLevelProtect);

  CheckGlobalMemorySet      .Caption:=Ph(pheoCheckMemoryInitialization);
  CheckBufferedOutput       .Caption:=Ph(pheoCheckBufferedOutput   );
  CheckSchemeOutputValue    .Caption:=Ph(pheoCheckSchemeOutput     );
  LabelSafememoryPool       .Caption:=Ph(pheoSafememoryPool        );

  LabelModelingPriority     .Caption:=Ph(pheoModelingPriority      );
  EditModelingPriority      .Items.Text:=
	Ph(pheoIdle)+#13#10+Ph(pheoNormal)+#13#10+Ph(pheoHigh)+#13#10+Ph(pheoRealtime);

  CheckShowWellcome         .Caption:=Ph(pheomShowWellcome         );
  CheckShowEnvironment      .Caption:=Ph(pheomShowEnvironment      );
  CheckShowDevice           .Caption:=Ph(pheomShowDevice           );

  ButtonOk                  .Caption:=Ph(phOk                      );
  ButtonCancel              .Caption:=Ph(phCancel                  );
End;

class Procedure TEnvOptions.SaveDesktop(DSK : TSectionStrings);
Begin
  DSK.Clear;
  With Options do
	Begin
	  DSK.WriteInteger('ModelingContactViewType'   ,ContactViewTypeN);
	  DSK.WriteBool   ('ModelingRealTime'          ,RealTime);
	  DSK.WriteBool   ('ModelingTimed'             ,SaveTime);
	  DSK.WriteBool   ('ModelingUseTest'           ,UseTest);
	  DSK.WriteBool   ('ModelingUseSubTest'        ,UseSubTest);
	  DSK.WriteBool   ('ModelingUpdateAlways'      ,UpdateAlways);
	  DSK.WriteBool   ('ModelingOptimization'      ,ModelingOptimization);
	  DSK.WriteBool   ('ModelingSaveLogFile'       ,SaveLogFile);
	  DSK.WriteBool   ('ModelingSaveTrace'         ,SaveTrace);
	  DSK.WriteBool   ('ModelingShowStartupOptions',ShowStartupOptions);
	  DSK.WriteBool   ('ModelingNoneStopModeling'  ,NoneStopModeling);
	  DSK.WriteTime   ('ModelingTimeLimit'         ,TimeLimit);
	  DSK.WriteBool   ('ModelingSaveTraceInRange'  ,SaveTraceInRange);
	  DSK.WriteTime   ('ModelingSaveFrom'          ,SaveFrom);
	  DSK.WriteTime   ('ModelingSaveTo'            ,SaveTo);
	  DSK.WriteBoolean('ModelingCheckReceiver'     ,CheckReceiver);
	  DSK.WriteBoolean('ModelingCheckSource'       ,CheckSource);
	  DSK.WriteBoolean('ModelingCheckCanFired'     ,CheckCanFired);
	  DSK.WriteInteger('ModelingModelProtectLevel' ,ModelProtectLevel);
	  DSK.WriteBoolean('ModelingGlobalMemorySet'   ,GlobalMemorySet);
	  DSK.WriteInteger('ModelingGlobalMemoryType'  ,Integer(GlobalMemorySetData.SType));
	  DSK.WriteInteger('ModelingGlobalMemoryValue' ,GlobalMemorySetData.Constant);
	  DSK.WriteBoolean('ShowComment'               ,ShowComment);
	  DSK.WriteBoolean('ConfirmInternal'           ,ConfirmInternal);
	  DSK.WriteBoolean('CheckSchemeOutput'         ,SchemeOutputValue);
	  DSK.WriteInteger('SafememoryPool'            ,SafememoryPool);
	  DSK.WriteInteger('ModelingPriority'          ,Integer(ModelingPriority));

	  DSK.WriteBoolean('DiagramAddLineAsBus'       ,AddLineAsBus);
	  DSK.WriteBoolean('CompactWindowType'         ,CompactWindowType);
	  DSK.WriteBoolean('EnableWinterWindows'       ,EnableWinterWindows);
	  DSK.WriteBoolean('ContactNameAsBusName'      ,PinNameAsBusName);

	  DSK.WriteString ('tgoOutput'                 ,tgoOutput);
	  DSK.WriteString ('tgoVHDLTester'             ,tgoVHDLTester);
	  DSK.WriteString ('tgoStatist'                ,tgoStatist);
	  DSK.WriteInteger('tgoFlags'                  ,tgoFlags);

	  DSK.WriteInteger('HelpBrowser'               ,HelpBrowserN);
	End;
  DSK.WriteSection(secOptions,nil);
End;

class Procedure TEnvOptions.LoadDesktop(DSK : TSectionStrings);
Begin
  DSK.ReadSection(secOptions,nil);
  With Options do
	Begin
	  ContactViewTypeN   :=DSK.ReadInteger('ModelingContactViewType'   ,ContactViewTypeN);
	  RealTime           :=DSK.ReadBool   ('ModelingRealTime'          ,RealTime);
	  SaveTime           :=DSK.ReadBool   ('ModelingTimed'             ,SaveTime);
	  UseTest            :=DSK.ReadBool   ('ModelingUseTest'           ,UseTest);
	  UseSubTest         :=DSK.ReadBool   ('ModelingUseSubTest'        ,UseSubTest);
	  UpdateAlways       :=DSK.ReadBool   ('ModelingUpdateAlways'      ,UpdateAlways);
	  ModelingOptimization:=DSK.ReadBool  ('ModelingOptimization'      ,ModelingOptimization);
	  SaveLogFile        :=DSK.ReadBool   ('ModelingSaveLogFile'       ,SaveLogFile);
	  SaveTrace          :=DSK.ReadBool   ('ModelingSaveTrace'         ,SaveTrace);
	  ShowStartupOptions :=DSK.ReadBool   ('ModelingShowStartupOptions',ShowStartupOptions);
	  NoneStopModeling   :=DSK.ReadBool   ('ModelingNoneStopModeling'  ,NoneStopModeling);
	  TimeLimit          :=DSK.ReadTime   ('ModelingTimeLimit'         ,TimeLimit);
	  SaveTraceInRange   :=DSK.ReadBool   ('ModelingSaveTraceInRange'  ,SaveTraceInRange);
	  SaveFrom           :=DSK.ReadTime   ('ModelingSaveFrom'          ,SaveFrom);
	  SaveTo             :=DSK.ReadTime   ('ModelingSaveTo'            ,SaveTo);
	  CheckReceiver      :=DSK.ReadBoolean('ModelingCheckReceiver'     ,CheckReceiver);
	  CheckSource        :=DSK.ReadBoolean('ModelingCheckSource'       ,CheckSource);
	  CheckCanFired      :=DSK.ReadBoolean('ModelingCheckCanFired'     ,CheckCanFired);
	  ModelProtectLevel  :=DSK.ReadInteger('ModelingModelProtectLevel' ,ModelProtectLevel);
	  GlobalMemorySet    :=DSK.ReadBoolean('ModelingGlobalMemorySet'   ,GlobalMemorySet);
	  Data.GlobalMemorySetData.SType:=TMemoryInitType(DSK.ReadInteger('ModelingGlobalMemoryType'  ,Integer(GlobalMemorySetData.SType)));
	  Data.GlobalMemorySetData.Constant:=DSK.ReadInteger('ModelingGlobalMemoryValue' ,GlobalMemorySetData.Constant);
	  SchemeOutputValue  :=DSK.ReadBoolean('CheckSchemeOutput'         ,SchemeOutputValue);
	  SafememoryPool     :=DSK.ReadInteger('SafememoryPool'            ,SafememoryPool);
	  ModelingPriority   :=TPriority(DSK.ReadInteger('ModelingPriority',Integer(ModelingPriority)));
	  ShowComment        :=DSK.ReadBoolean('ShowComment'               ,ShowComment);
	  ConfirmInternal    :=DSK.ReadBoolean('ConfirmInternal'           ,ConfirmInternal);

	  AddLineAsBus       :=DSK.ReadBoolean('DiagramAddLineAsBus'       ,AddLineAsBus);
	  CompactWindowType  :=DSK.ReadBoolean('CompactWindowType'         ,CompactWindowType);
	  EnableWinterWindows:=DSK.ReadBoolean('EnableWinterWindows'       ,EnableWinterWindows);
	  PinNameAsBusName   :=DSK.ReadBoolean('ContactNameAsBusName'      ,PinNameAsBusName);

	  tgoOutput          :=DSK.ReadString ('tgoOutput'                 ,tgoOutput);
	  tgoVHDLTester      :=DSK.ReadString ('tgoVHDLTester'             ,tgoVHDLTester);
	  tgoStatist         :=DSK.ReadString ('tgoStatist'                ,tgoStatist);
	  tgoFlags           :=DSK.ReadInteger('tgoFlags'                  ,tgoFlags);

//      HelpBrowserN       :=DSK.ReadInteger('HelpBrowser'               ,HelpBrowserN);
	End;
End;

Function  TEnvOptions.HandleEvent(var Message: TMessage) : boolean;
Begin
  Result:=False;
  if Pointer(Message.LParam)<>MainForm then Exit;
  Case Message.MSG of
    cmReloadPhrase : LoadPhrase;
    cmSaveDesktop : SaveDesktop(TSectionStrings(Message.WParam));
    cmLoadDesktop : LoadDesktop(TSectionStrings(Message.WParam));
  End;
End;

procedure TEnvOptions.FormCreate(Sender: TObject);
begin
{$IFDEF GSU}
  GroupHelp.Enabled:=False;
  GroupHelp.ItemIndex:=Ord(btNetscape);
{$ENDIF}
  LoadPhrase;
  Application.HookMainWindow(HandleEvent);
end;

procedure TEnvOptions.FormDestroy(Sender: TObject);
begin
  Application.UnhookMainWindow(HandleEvent);
end;

procedure TEnvOptions.ButtonOkClick(Sender: TObject);
begin
  With MessageWindow.MessageList do
    if CheckDoubleEqualOne.Checked then OnClick:=OnDblClick
      else OnClick:=nil;
  if CheckMessOnTop.Checked then MessageWindow.FormStyle:=fsStayOnTop
    else MessageWindow.FormStyle:=fsNormal;
  FAddCorpusQuest      :=Not CheckDEDefault.Checked;
  FAddCorpusCopy       :=CheckDECopy.Checked;
  FAutoSave            :=CheckDEAutoSave.Checked;
  FAutoSetContactName  :=CheckDEAutoSetContactName.Checked;
  FFixedCorpusText     :=CheckDEFixedCorpusText.Checked;
  FFixedCorpusTextColor:=BoxTextColor.ColorValue;

  Case BoxDDragCursor.ItemIndex of
    0 : DebugDragCursor:=crNone;
    1 : DebugDragCursor:=crMove;
    2 : DebugDragCursor:=crIntersect;
  End;
  Options.EnableWinterWindows:=Not CheckVariableType.Checked;
  Options.PinNameAsBusName:=CheckPinNameAsBusName.Checked;

  Options.SaveTraceInRange:=CheckSaveTraceRange.Checked;
  Options.SaveFrom:=EditFrom.Delay;
  Options.SaveTo:=EditTo.Delay;

  Options.CheckReceiver:=CheckReceiver.Checked;
  Options.CheckSource:=CheckSource.Checked;
  Options.CheckCanFired:=CheckCanFired.Checked;
  Options.ModelProtectLevel:=BoxModelCheckingLevel.ItemIndex;

  Options.GlobalMemorySet:=CheckGlobalMemorySet.Checked;
  Options.GlobalMemorySetData:=MemoryData;
  Options.BufferedOutput:=CheckBufferedOutput.Checked;
  Options.ModelingPriority:=TPriority(EditModelingPriority.ItemIndex);
  Options.ShowComment:=CheckShowComment.Checked;
  Options.ConfirmInternal:=CheckConfirmInternal.Checked;

  Options.SchemeOutputValue:=CheckSchemeOutputValue.Checked;
  Options.SafememoryPool:=StrToIntDef(EditSafememoryPool.Text,10);

  Options.HelpBrowserN    :=1; //GroupHelp.ItemIndex;
  SendAppMessage(cmReDraw,0);

  SetRegBoolean('Intro', CheckShowWellcome.Checked);
  SetRegBoolean('ShowEnvironmentWizard', CheckShowEnvironment.Checked);
  SetRegBoolean('ShowDeviceForRun', CheckShowDevice.Checked);
end;

procedure TEnvOptions.FormShow(Sender: TObject);
begin
  CheckDoubleEqualOne      .Checked:=Assigned(MessageWindow.MessageList.OnClick);
  CheckMessOnTop           .Checked:=(MessageWindow.FormStyle=fsStayOnTop);
  CheckDEDefault           .Checked:=Not FAddCorpusQuest;
  CheckDECopy              .Checked:=FAddCorpusCopy;
  CheckDERef               .Checked:=Not CheckDECopy.Checked;
  CheckDEAutoSave          .Checked:=FAutoSave;
  CheckDEAutoSetContactName.Checked:=FAutoSetContactName;
  CheckDEFixedCorpusText   .Checked:=FFixedCorpusText;
  BoxTextColor.ColorValue          :=FFixedCorpusTextColor;

  Case DebugDragCursor of
    crMove      : BoxDDragCursor.ItemIndex:=1;
    crIntersect : BoxDDragCursor.ItemIndex:=2;
    else BoxDDragCursor.ItemIndex:=0;
  End;
  CheckVariableType        .Checked:=Not Options.EnableWinterWindows;
  CheckFixedType           .Checked:=Options.EnableWinterWindows;
  BoxModelCheckingLevel    .ItemIndex:=Options.ModelProtectLevel;
  BoxModelCheckingLevel    .Enabled:=ViewMode<>vmModeling;

  CheckPinNameAsBusName.Checked:=Options.PinNameAsBusName;

//  GroupHelp.ItemIndex         :=Options.HelpBrowserN;
  SaveTime.Checked            :=Options.SaveTime;
  CheckNonstopModeling.Checked:=Options.NoneStopModeling;
  CheckRealTime.Checked       :=Options.RealTime;
  TimeLimit.DelayFull         :=Options.TimeLimit;
  SaveTime.Checked            :=Options.SaveTime;
  UseTest.Checked             :=Options.UseTest;
  UseSubTest.Checked          :=Options.UseSubTest;
  SaveTrace.Checked           :=Options.SaveTrace;
  CheckShowOptions.Checked    :=Options.ShowStartupOptions;
  CheckUpdate.Checked         :=Options.UpdateAlways;
  CheckModelingOptimization.Checked:=Options.ModelingOptimization;
  CheckSaveLogFile.Checked    :=Options.SaveLogFile;
  CheckSaveTraceRange.Checked :=Options.SaveTraceInRange;
  EditFrom.DelayFull          :=Options.SaveFrom;
  EditTo.DelayFull            :=Options.SaveTo;
  CheckReceiver.Checked       :=Options.CheckReceiver;
  CheckSource.Checked         :=Options.CheckSource;
  CheckCanFired.Checked       :=Options.CheckCanFired;
  CheckShowComment.Checked    :=Options.ShowComment;
  CheckConfirmInternal.Checked:=Options.ConfirmInternal;

  CheckGlobalMemorySet.Checked:=Options.GlobalMemorySet;
  MemoryData:=Options.GlobalMemorySetData;
  CheckBufferedOutput.Checked:=Options.BufferedOutput;
  EditModelingPriority.ItemIndex:=Integer(Options.ModelingPriority);

  CheckSchemeOutputValue.Checked:=Options.SchemeOutputValue;
  EditSafememoryPool.Text     :=IntToStr(Options.SafememoryPool);

//  GroupHelp.ItemIndex:=Options.HelpBrowserN;

  CheckSaveTraceRangeClick(nil);
  CheckNonstopModelingClick(nil);

  try
    CheckShowWellcome.Checked := GetRegBoolean('Intro', True, True);
    CheckShowEnvironment.Checked := GetRegBoolean('ShowEnvironmentWizard', True, True);
    CheckShowDevice.Checked := GetRegBoolean('ShowDeviceForRun', True, True);
  except end;
end;

procedure TEnvOptions.CheckSaveTraceRangeClick(Sender: TObject);
  Procedure aSet(F : boolean);
  Begin
    LabelFrom.Enabled:=F;
    EditFrom.Enabled:=F;
    LabelTo.Enabled:=F;
    EditTo.Enabled:=F;
  End;
begin
  aSet(CheckSaveTraceRange.Checked);
end;

procedure TEnvOptions.CheckNonstopModelingClick(Sender: TObject);
  Procedure aSet(F : boolean);
  Begin
    LabelTimeLimit_.Enabled:=F;
    TimeLimit.Enabled:=F;
  End;
begin
  aSet(Not CheckNonStopModeling.Checked);
end;

function TEnvOptions.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  {$IFNDEF NoAndrew}
  StartHelp(Self);
  {$ENDIF}
  Result:=True;
end;

procedure TEnvOptions.ButtonMemoryClick(Sender: TObject);
begin
  TFormMemorySetEdit.Create_(MemoryData).Release;
end;

function TOptions.GetLoadWInterDesktop: boolean;
begin
  Result := fLoadWInterDesktop;
  fLoadWInterDesktop := True;
end;

function TOptions.GetLoadDesktop: boolean;
begin
  Result := fLoadDesktop;
  fLoadDesktop := True;
end;

Initialization
  Options:=TOptions.Create;

finalization
  Options.Free;

end.
