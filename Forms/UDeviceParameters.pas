unit UDeviceParameters;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Spin, EditDelay, UHelp, uHIComps, uCorpus, WindowsPlus,
  uSystem, uDeviceParameter, Menus, MemoryWizard, Buttons, IntTypes;

type
  TFormDeviceParameters = class;
  
  TDeviceParameterEditor = class(TBase)
  private
    FCorpus  : TCorpus;
    FPanel   : TPanel;
    FParam   : TDeviceParameter;
    FLabel   : TLabel;
    FEditor  : TWinControl;
    fMainForm: TFormDeviceParameters;
    fParams : TDeviceParameters;
    Procedure   OnLabelClick(Sender: TObject);
    Procedure   OnEnter(Sender: TObject);
    Procedure   OnButtonClick(Sender: TObject);
    Procedure   OnMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    Procedure   OnChooseFile(Sender : TObject);
    procedure   AOnAfterButtonClick(Sender : TObject);
    procedure ProjectButtonClick(Sender: TObject);
    procedure ProjectIDDropDown(Sender: TObject);
    procedure OnProjectFile(Sender: TObject);
    procedure OnExit(Sender: TObject);
  public
    property Editor : TWinControl read FEditor;
    constructor Create(aMainForm: TFormDeviceParameters; aCorpus : TCorpus; aParam : TDeviceParameter; aParams : TDeviceParameters);
    Procedure   ChangeEditor;
    Procedure   Delete(IsRealy : boolean);
    Procedure   ChangeType;
    Procedure   GetData;
    Procedure   SetData;
    Procedure   Clear;
  End;

  TFormDeviceParameters = class(TForm)
    PanelButton: TPanel;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    PopupMenu: TPopupMenu;
    N1: TMenuItem;
    MNew: TMenuItem;
    MChange: TMenuItem;
    MDelete: TMenuItem;
    MDefault: TMenuItem;
    Box: TScrollBox;
    PanelControls: TPanel;
    PanelTop: TPanel;
    PanelTopLeft: TPanel;
    Splitter: TSplitter;
    PanelTopRight: TPanel;
    ButtonNew: TButton;
    ButtonDelete: TButton;
    ButtonDefault: TButton;
    N2: TMenuItem;
    MCopy: TMenuItem;
    MCopyAll: TMenuItem;
    MPaste: TMenuItem;
    ButtonChange: TButton;
    ButtonOrder: TButton;
    ButtonFromProject: TButton;
    MClear: TMenuItem;
    procedure FormDestroy(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure MNewClick(Sender: TObject);
    procedure MDeleteClick(Sender: TObject);
    procedure MChangeClick(Sender: TObject);
    procedure MDefaultClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure SplitterMoved(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ButtonOrderClick(Sender: TObject);
    procedure ButtonFromProjectClick(Sender: TObject);
    procedure MCopyClick(Sender: TObject);
    procedure MCopyAllClick(Sender: TObject);
    procedure MPasteClick(Sender: TObject);
    procedure MClearClick(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  public
    { Private declarations }
    FParams      : TDeviceParameters;
    FDPEList     : TList;
    FLabelWidth  : extended;
    FLastControl : TWinControl;
    FCorpus      : pointer;
    Procedure CreateAll;
    Procedure Sort;
    Function  GetActiveEditor : TDeviceParameterEditor;
  public
    { Public declarations }
    Constructor Create_(var Params : TDeviceParameters; C : Pointer);
  end;

var
  FormDeviceParameters: TFormDeviceParameters;

implementation

{$R *.DFM}
Uses
  SystemPlus,
  uInputInteger, uInputTime, uInputValue, uInputEnumerate,
  uLanguage, Phrase, uCPU, uMain, uWInterEditor, uProject,
  uSelectDeviceParameter, uScheme;

//////////////////// TDeviceParameterEditor ////////////////////
Constructor TDeviceParameterEditor.Create;
Begin
  Inherited Create;
  fMainForm := aMainForm;
  FCorpus:=aCorpus;
  FParam:=aParam;
  fParams:=aParams;
  fParam.Editor:=Self;
  ChangeEditor;
End;

Procedure   TDeviceParameterEditor.Delete(IsRealy : boolean);
Begin
  if FormDeviceParameters.FLastControl=FPanel then
    FormDeviceParameters.FLastControl:=nil;
  FPanel.Free;
  if IsRealy then
    With FormDeviceParameters.FParams do Delete(IndexOf(FParam));
  With FormDeviceParameters.FDPEList do Delete(IndexOf(Self));
  Free;
End;

Procedure   TDeviceParameterEditor.ChangeType;
Begin
  TFormDeviceParameter.Create_(FParam,FormDeviceParameters.FCorpus).Release;
  ChangeEditor;
End;

Procedure   TDeviceParameterEditor.GetData;
Var
  S : string;
  I : integer;
  C : comp;
Begin
  if not FEditor.Visible then exit;
  Case FParam.Type_ of
    dptString :
      Begin
        if FParam.Params.Count=0 then S:=TEdit(FEditor).Text else S:=TComboBox(FEditor).Text;
        if Length(S)=0 then FParam.SetValue(nil,0)
          else FParam.SetValue(@S[1],Length(S)+1);
      End;
    dptValue :
      Begin
        S:=TEdit(FEditor).Text;
        if Length(S)=0 then FParam.SetData(nil,0)
          else FParam.SetData(@S[1],Length(S)+1);
        S:=ValueToBinValue(S);
        if Length(S)=0 then FParam.SetValue(nil,0)
          else FParam.SetValue(@S[1],Length(S)+1);
      End;
    dptFileName :
      Begin
        S:=TEditFileName(FEditor).Text;
        if Length(S)=0 then FParam.SetValue(nil,0)
          else FParam.SetValue(@S[1],Length(S)+1);
      End;
    dptNumber    :
      Begin
        try I:=TSpinEdit(FEditor).Value;
        except Exit; End;
        FParam.SetValue(@I,4);
      End;
    dptTime      :
      Begin
        try C:=TEditDelay(FEditor).Delay;
        except Exit; End;
        FParam.SetValue(@C,8);
      End;
    dptEnumerate,dptLogical :
      Begin
        I:=TComboBox(FEditor).ItemIndex;
        FParam.SetValue(@I,4);
      End;
    dptText      :
      Begin
        S:=TMemo(FEditor).Text;
        if Length(S)=0 then FParam.SetValue(nil,0)
          else FParam.SetValue(@S[1],Length(S)+1);
      End;
    dptAssembler,dptProject,dptProjectID :
      Begin
        S:=TComboBox(FEditor).Text;
        if Length(S)=0 then FParam.SetValue(nil,0)
          else FParam.SetValue(@S[1],Length(S)+1);
      End;
    dptExternal  : ;
  End;
End;

Procedure   TDeviceParameterEditor.SetData;
var
  I : integer;
  S : string;
  DP : TDeviceParameter;
begin
  case FParam.Type_ of
    dptEnumerate : TComboBox(FEditor).Items.Text:=FParam.Params.Text;
    dptLogical   :
      With TComboBox(FEditor) do
        Begin Items.Add('False'); Items.Add('True'); End;
    dptAssembler :
      Begin
        TComboBox(FEditor).Items.Clear;
        TComboBox(FEditor).Items.Text:=GetCPUNameListStr;
      End;
    dptProject :
      Begin
        TComboBox(FEditor).Items.Clear;
        TComboBox(FEditor).Items.Text:=GetWProjectStrs;
        for I:=0 to TComboBox(FEditor).Items.Count-1 do
          begin
            S:=TComboBox(FEditor).Items[I];
            if S<>'' then
              TComboBox(FEditor).Items[I]:=ExtractRelativePath(FCorpus.ProjectName,S);
          end;
      End;
    dptProjectID :
      begin
        TComboBox(FEditor).Items.Clear;
        {$IFDEF WithWInter}
        {$IFDEF NewWInter}
        if FCorpus<>nil then
          begin
            DP:=FCorpus.FParameters.ParamsByType[dptProject];
            if DP<>nil then
              TComboBox(FEditor).Items.Text:=
                GetWProjectCPUIDs(
                  fCorpus.FullName(DP.ValueAsString),
                  fCorpus.DParameters.ParamsValueByName['CPU Type']);
          end;
        {$ENDIF}
	{$ENDIF}
      end;
  end;
  if Not Assigned(FParam.Value) then Exit;
  case FParam.Type_ of
    dptString :
      if FParam.Params.Count=0 then TEdit(FEditor).Text:=PChar(FParam.Value) else TComboBox(FEditor).Text:=PChar(FParam.Value);
    dptValue :
      if FParam.Params.Count=0 then TEdit(FEditor).Text:=PChar(FParam.Data) else TComboBox(FEditor).Text:=PChar(FParam.Data);
    dptFileName :
      TEditFileName(FEditor).Text:=PChar(FParam.Value);
    dptNumber    : TSpinEdit(FEditor).Value:=PInteger(FParam.Value)^;
    dptTime      : TEditDelay(FEditor).Delay:=PComp(FParam.Value)^;
    dptEnumerate : try TComboBox(FEditor).ItemIndex:=PInteger(FParam.Value)^; except End;
    dptText      : TMemo(FEditor).Text:=PChar(FParam.Value);
    dptAssembler,dptProject,dptProjectID : TComboBox(FEditor).Text:=PChar(FParam.Value);
    dptLogical   : try TComboBox(FEditor).ItemIndex:=PInteger(FParam.Value)^; except End;
    dptExternal  : ;
  end;
end;

procedure   TDeviceParameterEditor.Clear;
begin
  FParam.SetValue(nil,0);
  Case FParam.Type_ of
    dptString :
      if FParam.Params.Count=0 then TEdit(FEditor).Text:=PChar(FParam.Value)
        else TComboBox(FEditor).Text:='';
    dptValue :
      if FParam.Params.Count=0 then TEdit(FEditor).Text:=PChar(FParam.Data)
        else TComboBox(FEditor).Text:='';
    dptFileName :
      TEditFileName(FEditor).Text:=PChar(FParam.Value);
    dptNumber    : TSpinEdit(FEditor).Value:=0;
    dptTime      : TEditDelay(FEditor).Delay:=0;
    dptEnumerate : try TComboBox(FEditor).ItemIndex:=0; except End;
    dptText      : TMemo(FEditor).Text:='';
    dptAssembler,dptProject,dptProjectID : TComboBox(FEditor).Text:='';
    dptLogical   : try TComboBox(FEditor).ItemIndex:=0; except End;
    dptExternal  : ;
  End;
End;

procedure   TDeviceParameterEditor.AOnAfterButtonClick(Sender : TObject);
begin
  if FCorpus<>nil then
    With TEditFileName(Sender) do
      Text:=FCorpus.GetRelativePath(Text);
end;

procedure   TDeviceParameterEditor.OnProjectFile(Sender : TObject);
var
  filename : string;
begin
  if FCorpus<>nil then
    With TComboBox(Sender) do
      begin
        filename := FCorpus.SetRelativePath(text);
        if ChooseFile(Ph(phmfAddProject), Ph(phWProjectExtension), 'wid', filename, True) then
          if ShiftKeyDown then text := filename
            else Text := FCorpus.GetRelativePath(filename);
      end;
end;

Procedure   TDeviceParameterEditor.ChangeEditor;
  Function aGetEditor : TWinControl;
  var
    C : TControl;
  Begin
    Case FParam.Type_ of
      dptString    :
        if FParam.Params.Count=0 then
          begin Result:=TEdit.Create(FPanel); TEdit(Result).OnEnter:=OnEnter; end
        else
          begin Result:=TComboBox.Create(FPanel); TComboBox(Result).OnEnter:=OnEnter; end;
      dptNumber    : Begin Result:=TSpinEdit.Create(FPanel); TSpinEdit(Result).OnEnter:=OnEnter; End;
      dptTime      : Begin Result:=TEditDelay.Create(FPanel); TEditDelay(Result).OnEnter:=OnEnter; End;
      dptValue     : Begin Result:=TEdit.Create(FPanel); TEdit(Result).OnEnter:=OnEnter; End;
      dptEnumerate,dptLogical :
        Begin Result:=TComboBox.Create(FPanel); TComboBox(Result).Style:=csDropDownList; TComboBox(Result).OnEnter:=OnEnter; End;
      dptAssembler :
        begin Result:=TComboBox.Create(FPanel); TComboBox(Result).OnEnter:=OnEnter; end;
      dptProjectID :
        begin
          Result:=TComboBox.Create(FPanel);
          with TComboBox(Result) do
            begin
              OnEnter:=OnEnter;
              OnDropDown:=ProjectIDDropDown;
            end;
        end;
      dptProject :
        begin
          C:=TSpeedButton.Create(fPanel);
          C.Parent:=fPanel; C.Align:=alRight;
          TSpeedButton(C).OnClick:=ProjectButtonClick;
          try TSpeedButton(C).Glyph.LoadFromResourceName(HInstance, 'PROJECT'); except end;
          Result:=TComboBox.Create(FPanel);
          TComboBox(Result).OnEnter := OnEnter;
          TComboBox(Result).OnExit := OnExit;
          TComboBox(Result).OnDblClick := OnProjectFile;
          C.Width:=Result.Height;
          C.Tag:=Integer(C);
        end;
      dptText      : Begin Result:=TMemo.Create(FPanel); Result.Height:=60; TMemo(Result).OnEnter:=OnEnter; End;
      dptFileName  :
        begin
          Result:=TEditFileName.Create(FPanel);
          TEdit(Result).OnEnter:=OnEnter;
          TEditFileName(Result).Filter:=Ph(phParameterFileExtension);
          
          TEditFileName(Result).OnAfterButtonClick:=AOnAfterButtonClick;
          TEdit(Result).OnDblClick:=OnChooseFile;
        end;
      dptExternal  : Begin Result:=TButton.Create(FPanel); TButton(Result).Caption:=FParam.Caption; TButton(Result).OnEnter:=OnEnter; TButton(Result).OnClick:=OnButtonClick; End;
      else Result:=nil;
    End;
    if Not Assigned(Result) then Exit;
    Result.Parent:=FPanel;
    Case FParam.Type_ of
      dptTime : TEditDelay(Result).Loaded;
      dptString : if FParam.Params.Count>0 then TComboBox(Result).Items.Text:=FParam.Params.Text;
    end;
    FPanel.Height:=Result.Height+4;
    Result.Align:=alClient;
  End;
Begin
  if Assigned(FPanel) then
    Begin
      FLabel.Caption:=FParam.Caption;
      FEditor.Free; FEditor:=nil;
      FEditor:=aGetEditor;
    End
  else
    Begin
      FPanel:=TPanel.Create(FormDeviceParameters.PanelControls);
      FPanel.Parent:=FormDeviceParameters.PanelControls;
      FPanel.BorderWidth := 2;
      FPanel.BevelOuter:=bvNone;
      FPanel.Top:=FormDeviceParameters.PanelControls.Height+1;
      FPanel.Align:=alTop;
      FPanel.Tag:=Integer(Self);
      FPanel.OnMouseDown:=OnMouseDown;
      FEditor:=aGetEditor;
      FLabel:=TLabel.Create(FPanel);
      FLabel.Parent:=FPanel;
      FLabel.Caption:=FParam.Caption;
      FLabel.OnMouseDown:=OnMouseDown;
      if Assigned(FEditor) then
        Begin
          FLabel.Width:=FormDeviceParameters.PanelTopLeft.Width;
          FLabel.AutoSize:=False;
          FLabel.Align:=alLeft;
          FLabel.Layout:=tlCenter;
        End;
      OnLabelClick(nil);
      FormDeviceParameters.PanelControls.Height:=FPanel.Top+FPanel.Height+2;
    End;
  if Assigned(FEditor) then
    Begin
      try SetData; except end;
      FEditor.Visible:=Not FParam.Default;
    End;
end;

procedure   TDeviceParameterEditor.ProjectIDDropDown(Sender : TObject);
var
  DP : TDeviceParameter;
  S : string;
begin
  TComboBox(FEditor).Items.Clear;
  {$IFDEF WithWInter}
  {$IFDEF NewWInter}
  if FCorpus<>nil then
    begin
      DP:=TDeviceParameterEditor(fParam.Editor).fParams.ParamsByName['CPU type'];
      if DP=nil then exit;
      TDeviceParameterEditor(DP.Editor).GetData;
      S:=DP.ValueAsString;

      DP:=TDeviceParameterEditor(fParam.Editor).fParams.ParamsByType[dptProject];
      if DP=nil then exit;
      TDeviceParameterEditor(DP.Editor).GetData;

      TComboBox(FEditor).Items.Text:=
        GetWProjectCPUIDs(
          fCorpus.FullName(DP.ValueAsString),
          S);
    end;
  {$ENDIF}
  {$ENDIF}
end;

procedure   TDeviceParameterEditor.ProjectButtonClick(Sender : TObject);
var
  i : integer;
begin
  With TDeviceParameterEditor(TPanel(TSpeedButton(Sender).Parent).Tag) do
    begin
      for i := 0 to TFormDeviceParameters(fPanel.Owner.Owner).fDPEList.Count-1 do
        TDeviceParameterEditor(TFormDeviceParameters(fPanel.Owner.Owner).FDPEList[i]).GetData;
//      GetData;
      fParam.EditValue(fCorpus,nil, fParams);
    end;
end;

Procedure   TDeviceParameterEditor.OnLabelClick(Sender: TObject);
Var S : TFontStyles;
begin
  if Assigned(Sender) then
    Begin
      FormDeviceParameters.FLastControl:=FPanel;
      FParam.ShowMenu:=Not FParam.ShowMenu;
    End;
  S := FLabel.Font.Style;
  if FParam.ShowMenu then Include(S,fsBold)
    else Exclude(S,fsBold);
  FLabel.Font.Style:=S;
end;

procedure   TDeviceParameterEditor.OnEnter(Sender: TObject);
begin
  FormDeviceParameters.FLastControl:=FPanel;
end;

procedure   TDeviceParameterEditor.OnExit(Sender: TObject);
begin
  GetData;
end;

Procedure   TDeviceParameterEditor.OnButtonClick(Sender: TObject);
Begin
  FParam.EditValue(FormDeviceParameters.FCorpus, nil, fParams);
End;

Procedure   TDeviceParameterEditor.OnMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  I : integer;
  c : TControl;
Begin
  FormDeviceParameters.FLastControl:=FPanel;
  if Sender is TLabel then
    if Button = mbLeft then
      Begin
        if Shift=[ssLeft,ssShift] then OnLabelClick(Sender)
          else
        if Shift=[ssLeft] then
          Begin
            for I:=0 to FEditor.Owner.ComponentCount-1 do
              begin
                c := TControl(FEditor.Owner.Components[I]);
                if not (c is TLabel) then
                  with c do
                    if Left>0 then
                      Visible := FParam.Default;
              end;
//            FEditor.Visible:=FParam.Default;
            FParam.Default:=Not FParam.Default;
          End;
      End;
End;

Procedure   TDeviceParameterEditor.OnChooseFile(Sender : TObject);
Var FileName : string;
Begin
  FileName:=TEdit(FEditor).Text;
  if Not ChooseFile(Ph(phdprSelectFile),Ph(phAllFileExtension),'',FileName,True) then Exit;
  With FormDeviceParameters do
    if Assigned(FCorpus) then
      if Assigned(TCorpus(FCorpus).Owner) then
        FileName:=SetRelativePath(ExtractFilePath(
          TScheme(TCorpus(FCorpus).Owner).ProjectName),FileName);
  TEdit(FEditor).Text:=FileName;
End;

//////////////////// TFormDeviceParameters ////////////////////
Constructor TFormDeviceParameters.Create_;
Var I : integer;
Begin
  Create(nil);
  FCorpus := C;
  FParams := Params.CopyTo;

  SplitterMoved(nil);
  
  ButtonFromProject.Enabled := Assigned(FCorpus);

  if ShowModal <> mrOk then abort;
  
  for i := 0 to FDPEList.Count-1 do
    TDeviceParameterEditor(FDPEList.List[I]).GetData;
  SwapPtr(Pointer(FParams),Pointer(Params));
End;

Procedure TFormDeviceParameters.CreateAll;
Var I : integer;
Begin
  For I:=0 to FParams.Count-1 do
    FDPEList.Add(TDeviceParameterEditor.Create(Self, FCorpus,FParams[I],fParams));
End;

Procedure TFormDeviceParameters.Sort;
Var
  P : TDeviceParameterEditor;
  I : integer;
Begin
  For I:=FDPEList.Count-1 downto 0 do
    Begin
      P:=FDPEList.List[I];
      P.GetData;
      P.Delete(False);
    End;
  CreateAll;
End;

procedure TFormDeviceParameters.FormCreate(Sender: TObject);
begin
  FormDeviceParameters:=Self;
  FParams:=TDeviceParameters.Create;
  FDPEList:=TList.Create;
  PanelTopLeft.Width:=PanelTop.Width div 2;

  // Load phrase
  if IsLanguageLoaded then
    Begin
                    Caption:=Ph(phdprsTitle          );
      MNew         .Caption:=Ph(phNew                );
      MChange      .Caption:=Ph(phEdit_              );
      MDefault     .Caption:=Ph(phDefault            );
      MDelete      .Caption:=Ph(phDelete             );
      MClear       .Caption:=Ph(phClear              );
      MCopy        .Caption:=Ph(phmnCopy             );
      MCopyAll     .Caption:=Ph(phmnCopyAll          );
      MPaste       .Caption:=Ph(phmnPaste            );
      ButtonOk     .Caption:=Ph(phOk                 );
      ButtonCancel .Caption:=Ph(phCancel             );
      ButtonNew    .Caption:=Ph(phNew                );
      ButtonDelete .Caption:=Ph(phDelete             );
      ButtonChange .Caption:=Ph(phEdit_              );
      ButtonDefault.Caption:=Ph(phDefault            );
      ButtonOrder  .Caption:=Ph(phOrder_             );
      ButtonFromProject.Caption:=Ph(phdprFromProject );
    End;
end;

procedure TFormDeviceParameters.FormDestroy(Sender: TObject);
begin
  FParams.Free;
  FDPEList.Free;
end;

procedure TFormDeviceParameters.MNewClick(Sender: TObject);
Var P : TDeviceParameter;
begin
  P:=TDeviceParameter.Create('',dptString,0);
  try
    TFormDeviceParameter.Create_(P,FCorpus).Release;
    FParams.Add(P);
    FDPEList.Add(TDeviceParameterEditor.Create(Self, FCorpus,P,fParams));
  except
    P.Free; Abort;
  End;
end;

Function  TFormDeviceParameters.GetActiveEditor : TDeviceParameterEditor;
Var
  P : TComponent;
  Function aCheck(P : TComponent) : TComponent;
  Begin
    Result:=nil;
    if Not Assigned(P) then Exit;
    P:=P.Owner;
    if Not Assigned(P) then Exit;
    if Not Assigned(P.Owner) then Exit;
    if P.Owner<>PanelControls then Exit;
    Result:=P;
  End;
Begin
  Result:=nil;
  P:=aCheck(ActiveControl);
  if Not Assigned(P) then
    Begin
      if Not Assigned(FLastControl) then Exit;
      if FLastControl.Owner<>PanelControls then Exit;
      P:=FLastControl;
    End;
  Result:=Pointer(P.Tag);
End;

procedure TFormDeviceParameters.MDeleteClick(Sender: TObject);
Var P : TDeviceParameterEditor;
begin
  P:=GetActiveEditor;
  if Not Assigned(P) then Exit;
  if P.FEditor=ActiveControl then SelectNext(ActiveControl,True,True);
  P.Delete(True);
end;

procedure TFormDeviceParameters.MChangeClick(Sender: TObject);
Var P : TDeviceParameterEditor;
begin
  P:=GetActiveEditor;
  if Not Assigned(P) then Exit;
  P.ChangeType;
end;

procedure TFormDeviceParameters.MDefaultClick(Sender: TObject);
Var P : TDeviceParameterEditor;
begin
  P:=GetActiveEditor;
  if Not Assigned(P) then Exit;
  P.FEditor.Visible:=P.FParam.Default;
  P.FParam.Default:=Not P.FParam.Default;
end;

procedure TFormDeviceParameters.FormResize(Sender: TObject);
begin
  PanelControls.Top:=PanelTop.Height;
  PanelControls.Width:=Box.ClientWidth;
//  PanelTopLeft.Width:=Round(PanelTop.Width/FLabelWidth);
  SplitterMoved(Sender);
end;

procedure TFormDeviceParameters.SplitterMoved(Sender: TObject);
Var I : integer;
begin
  FLabelWidth:=PanelTop.Width/PanelTopLeft.Width;
  For I:=0 to FDPEList.Count-1 do
    TDeviceParameterEditor(FDPEList[I]).FLabel.Width:=Splitter.Left;
end;

procedure TFormDeviceParameters.FormShow(Sender: TObject);
begin
  CreateAll;
end;

procedure TFormDeviceParameters.ButtonOrderClick(Sender: TObject);
begin
  TFormSelectDeviceParameter.Create_(FParams,True).Release;
  Sort;
end;

procedure TFormDeviceParameters.ButtonFromProjectClick(Sender: TObject);
Var P : TDeviceParameter;
begin
  if Not Assigned(TCorpus(FCorpus).Project) then Exit;
  With TFormSelectDeviceParameter.Create_(TCorpus(FCorpus).Project.Params,False) do
    try
      P:=GetActiveParameter;
    finally
      Release;
    End;
  if Not Assigned(P) then Exit;
  P:=P.CopyTo;
  FParams.Add(P);
  FDPEList.Add(TDeviceParameterEditor.Create(Self, FCorpus,P,fParams));
end;

procedure TFormDeviceParameters.MCopyClick(Sender: TObject);
Var
  P : TDeviceParameterEditor;
  S : TINIStrings;
begin
  P:=GetActiveEditor;
  if Not Assigned(P) then Exit;
  S:=TINIStrings.Create;
  try
    S.Values['ClassName']:=cbCorpusParameters;
    S.Values['Count']:='1';
    S.Values['Data1']:=P.FParam.AsStringInfo;
    PutToClip(S.Text);
  finally
    S.Free;
  End;
end;

procedure TFormDeviceParameters.MCopyAllClick(Sender: TObject);
Var
  I : integer;
  S : TINIStrings;
begin
  if FParams.Count=0 then Exit;
  S:=TINIStrings.Create;
  try
    S.Values['ClassName']:=cbCorpusParameters;
    S.Values['Count']:=IntToStr(FParams.Count);
    For I:=0 to FParams.Count-1 do
      S.Values['Data'+IntToStr(I+1)]:=FParams.Params[I].AsStringInfo;
    PutToClip(S.Text);
  finally
    S.Free;
  End;
end;

procedure TFormDeviceParameters.MPasteClick(Sender: TObject);
Var
  S : TINIStrings;
  I,J : integer;
  P   : TDeviceParameter;
begin
  S:=TINIStrings.Create;
  try
    S.Text:=GetFromClip;
    if S.Values['ClassName']<>cbCorpusParameters then Exit;
    J:=StrToInt(S.Values['Count']);
    For I:=1 to J do
      Begin
        P:=TDeviceParameter.CreateFromInfo(S.Values['Data'+IntToStr(I)]);
        FParams.Add(P);
        FDPEList.Add(TDeviceParameterEditor.Create(Self, FCorpus,P,fParams));
      End;
  finally
    S.Free;
  End;
end;

procedure TFormDeviceParameters.MClearClick(Sender: TObject);
Var P : TDeviceParameterEditor;
begin
  P:=GetActiveEditor;
  if Not Assigned(P) then Exit;
  P.Clear;
end;

function TFormDeviceParameters.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  StartHelp(Self);
  Result:=True;
end;

end.
