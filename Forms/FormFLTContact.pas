unit FormFltContact;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ComCtrls, StdCtrls, ExtCtrls, SpinLongEdit, EditDelay, Spin, IntTypes;

type
  TFormContactFilter = class(TForm)
    PageControl: TPageControl;
    tsContactType: TTabSheet;
    tsValue: TTabSheet;
    ButtonOk: TButton;
    gbChangedInRange: TGroupBox;
    LabelChangingCounter: TLabel;
    LabelChangingTime: TLabel;
    ChangingCounterFrom: TSpinEdit;
    ChangingCounterTo: TSpinEdit;
    ChangingTimeFrom: TEditDelay;
    ChangingTimeTo: TEditDelay;
    gbHaveValueInRange: TGroupBox;
    LabelTime: TLabel;
    LabelValue: TLabel;
    ValueInRangeEditTimeFrom: TEditDelay;
    ValueInRangeEditTimeTo: TEditDelay;
    ValueInRangeValue: TEdit;
    ValueInRangeSys: TSpinEdit;
    gbDimensionInRange: TGroupBox;
    LabelDimensionInRange: TLabel;
    DimensionInRangeFrom: TSpinEdit;
    DimensionInRangeTo: TSpinEdit;
    tsMore: TTabSheet;
    gbNames: TGroupBox;
    LabelNamesContact: TLabel;
    LabelNamesCorpus: TLabel;
    NamesContact: TEdit;
    NamesCorpus: TEdit;
    gbChangingSpeed: TGroupBox;
    LabelChangingSpeedSpeed: TLabel;
    LabelChangingSpeedTime: TLabel;
    ChangintSpeedTimeFrom: TEditDelay;
    ChangintSpeedTimeTo: TEditDelay;
    ChangintSpeedSpeedFrom: TEditDelay;
    ChangintSpeedSpeedTo: TEditDelay;
    gbType: TGroupBox;
    OutTypePanel: TPanel;
    cbNormal: TCheckBox;
    cbOC: TCheckBox;
    cbOE: TCheckBox;
    cbZ: TCheckBox;
    OutOptionsPanel: TPanel;
    cbLine: TCheckBox;
    cbDot: TCheckBox;
    cbDotClock: TCheckBox;
    cbClock: TCheckBox;
    cbBus: TCheckBox;
    cbDotBus: TCheckBox;
    ContactTypePanel: TPanel;
    cbIn: TCheckBox;
    cbOut: TCheckBox;
    cbBi: TCheckBox;
    OutOwnerPanel: TPanel;
    cbOnScheme: TCheckBox;
    cbOnCorpus: TCheckBox;
    cbOnPrincipical: TCheckBox;
    ButtonOutTYpes: TButton;
    ButtonOutOptions: TButton;
    ContactTypeButton: TButton;
    ButtonOutOwner: TButton;
    NamesSensContact: TCheckBox;
    NamesSensCorpus: TCheckBox;
    ChangintSpeedAll: TCheckBox;
    ButtonCancel: TButton;
    PanelFilterName: TPanel;
    EditFilterName: TEdit;
    ContactButton: TButton;
    procedure ButtonOutTYpesClick(Sender: TObject);
    procedure ButtonOutOptionsClick(Sender: TObject);
    procedure ContactTypeButtonClick(Sender: TObject);
    procedure ButtonOutOwnerClick(Sender: TObject);
    procedure gbChangedInRangeClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure ContactButtonClick(Sender: TObject);
  private
    function  GetContactTypes:TContactTypes;
    procedure SetContactTypes(ATypes: TContactTypes);
    function  GetOutTypes:TOutTypes;
    procedure SetOutTypes(ATypes: TOutTypes);
    function  GetOutOptions:TContactOptions;
    procedure SetOutOptions(ATypes: TContactOptions);
    function  GetOwnerTypes: TOutOwnerTypes;
    procedure SetOwnerTypes(ATypes: TOutOwnerTypes);
  public
    property ContactTypes: TContactTypes read GetContactTypes write SetContactTypes;
    property OutTypes: TOutTypes read GetOutTypes write SetOutTypes;
    property OutOptions: TContactOptions read GetOutOptions write SetOutOptions;
    property OutOwnerTypes: TOutOwnerTypes read GetOwnerTypes write SetOwnerTypes;
    Procedure LoadPhrase;
  end;

var
  FormContactFilter: TFormContactFilter;

procedure EnableWinControl(wc: TWinControl; AEnable: boolean);
function  EnabledWinControl(wc: TWinControl):boolean;

implementation

{$R *.DFM}
Uses
  ULanguage, Phrase;

procedure EnableWinControlRec(wc: TWinControl; AEnable: boolean);
var
  i: integer;
  c: TControl;
begin
  for i:=0 to wc.ControlCount-1 do
    begin
      c:=wc.Controls[i];
      c.Enabled:=AEnable;
      if c is TWinControl then
        EnableWinControlRec(TWinControl(c), AEnable)
    end;
  wc.Enabled:=AEnable;
end;

procedure EnableWinControl(wc: TWinControl; AEnable: boolean);
begin
  EnableWinControlRec(wc, AEnable);
  wc.Enabled:=true;
end;

function  EnabledWinControl(wc: TWinControl):boolean;
begin
  Result:=wc.Controls[0].Enabled;
end;

function TFormContactFilter.GetContactTypes:TContactTypes;
begin
  Result:=[];
  if cbIn.Checked then include(Result, ctIn);
  if cbOut.Checked then include(Result, ctOut);
  if cbBI.Checked then include(Result, ctBi);
end;

procedure TFormContactFilter.SetContactTypes(ATypes: TContactTypes);
begin
  cbIn.Checked:=ctIn in ATypes;
  cbOut.Checked:=ctOut in ATypes;
  cbBi.Checked:=ctBi in ATypes;
end;

function TFormContactFilter.GetOutTypes:TOutTypes;
begin
  Result:=[];
  if cbNormal.Checked then include(Result, otNormal);
  if cbZ.Checked then include(Result, otZ);
  if cbOE.Checked then include(Result, otOE);
  if cbOC.Checked then include(Result, otOC);
end;

procedure TFormContactFilter.SetOutTypes(ATypes: TOutTypes);
begin
  cbNormal.Checked:=otNormal in ATypes;
  cbZ.Checked:=otZ in ATypes;
  cbOE.Checked:=otOE in ATypes;
  cbOC.Checked:=otOC in ATypes;
end;

function TFormContactFilter.GetOutOptions:TContactOptions;
begin
  Result:=[];
  if cbLine.Checked then include(Result, ooLine);
  if cbDot.Checked then include(Result, ooDot);
  if cbClock.Checked then include(Result, ooClk);
  if cbDotClock.Checked then include(Result, ooDotClk);
  if cbBus.Checked then include(Result, ooBus);
  if cbDotBus.Checked then include(Result, ooDotBus);
end;

procedure TFormContactFilter.SetOutOptions(ATypes: TContactOptions);
begin
  cbLine.Checked:=ooLine in ATypes;
  cbDot.Checked:=ooDot in ATypes;
  cbClock.Checked:=ooClk in ATypes;
  cbDotClock.Checked:=ooDotClk in ATypes;
  cbBus.Checked:=ooBus in ATypes;
  cbDotBus.Checked:=ooDotBus in ATypes;
end;

function TFormContactFilter.GetOwnerTypes: TOutOwnerTypes;
begin
  Result:=[];
  if cbOnScheme.Checked then include(Result, otOnScheme);
  if cbOnCorpus.Checked then include(Result, otOnCorpus);
  if cbOnPrincipical.Checked then include(Result, otOnPrincipical);
end;

procedure TFormContactFilter.SetOwnerTypes(ATypes: TOutOwnerTypes);
begin
  cbOnScheme.Checked:=otOnScheme in ATypes;
  cbOnCorpus.Checked:=otOnCorpus in ATypes;
  cbOnPrincipical.Checked:=otOnPrincipical in ATypes;
end;

procedure TFormContactFilter.ButtonOutTypesClick(Sender: TObject);
begin
  if OutTypes = OutTypesAll then OutTypes:=[] else OutTypes:=OutTypesAll;
end;

procedure TFormContactFilter.ButtonOutOptionsClick(Sender: TObject);
begin
  if OutOptions = OutOptionsAll then OutOptions:=[] else OutOptions:=OutOptionsAll;
end;

procedure TFormContactFilter.ContactTypeButtonClick(Sender: TObject);
begin
  if ContactTypes = ContactTypesAll then ContactTypes:=[] else ContactTypes:=ContactTypesAll;
end;

procedure TFormContactFilter.ButtonOutOwnerClick(Sender: TObject);
begin
  if OutOwnerTypes = OutOwnerTypesAll then OutOwnerTypes:=[] else OutOwnerTypes:=OutOwnerTypesAll;
end;

procedure TFormContactFilter.gbChangedInRangeClick(Sender: TObject);
begin
  EnableWinControl(Sender as TWinControl,not EnabledWinControl(Sender as TWinControl));
end;

Procedure TFormContactFilter.LoadPhrase;
begin
  if not IsLanguageLoaded then exit;
                           Caption:=Ph(phcftCaption);
  gbType                  .Caption:=Ph(phcftType                              );
  tsContactType           .Caption:=Ph(phcftContactParameters                 );
  cbOnScheme              .Caption:=Ph(phcftOnScheme                          );
  cbOnCorpus              .Caption:=Ph(phcftOnCorpus                          );
  cbOnPrincipical         .Caption:=Ph(phcftOnPrincipical                     );
  ButtonOutTYpes          .Caption:=Ph(phcftInverse                           );
  ButtonOutOptions        .Caption:=Ph(phcftInverse                           );
  ContactTypeButton       .Caption:=Ph(phcftInverse                           );
  ButtonOutOwner          .Caption:=Ph(phcftInverse                           );
  ContactButton           .Caption:=Ph(phcftInverse                           );

  tsValue                 .Caption:=Ph(phcftValue                             );
  gbChangedInRange        .Caption:=Ph(phcftChangedInRange                    );
  LabelChangingCounter    .Caption:=Ph(phcftChangingCounter                   );
  LabelChangingTime       .Caption:=Ph(phcftChangingTime                      );
  gbHaveValueInRange      .Caption:=Ph(phcftHaveValueInRange                  );
  LabelTime               .Caption:=Ph(phcftTime                              );
  LabelValue              .Caption:=Ph(phcftValue                             );
  gbDimensionInRange      .Caption:=Ph(phcftDimensionInRange                  );
  LabelDimensionInRange   .Caption:=Ph(phcftDimension                         );

  tsMore                  .Caption:=Ph(phcftMore                              );
  gbNames                 .Caption:=Ph(phcftNames                             );
  LabelNamesContact       .Caption:=Ph(phcftContactName                       );
  LabelNamesCorpus        .Caption:=Ph(phcftPackageName                       );
  NamesSensContact        .Caption:=Ph(phcftRegister                          );
  NamesSensCorpus         .Caption:=Ph(phcftRegister                          );
  gbChangingSpeed         .Caption:=Ph(phcftChangingSpeed                     );
  LabelChangingSpeedTime  .Caption:=Ph(phcftSpeedTime                         );
  LabelChangingSpeedSpeed .Caption:=Ph(phcftSpeedSpeed                        );
  ChangintSpeedAll        .Caption:=Ph(phcftAll                               );

  ButtonCancel            .Caption:=Ph(phCancel                               );
end;

procedure TFormContactFilter.FormCreate(Sender: TObject);
begin
  LoadPhrase;
end;

procedure TFormContactFilter.ContactButtonClick(Sender: TObject);
begin
  ButtonOutTYpesClick(Sender);
  ButtonOutOptionsClick(Sender);
  ContactTypeButtonClick(Sender);
  ButtonOutOwnerClick(Sender);
end;

end.
