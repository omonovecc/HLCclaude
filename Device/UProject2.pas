unit UProject2;

interface

Uses
  Forms, Windows, SysUtils, Classes, ComCtrls, Dialogs, Controls, Buttons, extCtrls,
  UCMConsts, USystem, UResourceFile, UDeviceParameter, UHelp,
  MemoryWizard, UExtDesigner, uTree, uTreeAdd, uProjectRef, uProject,
  SystemPlus, uStrs, IntTypes;

Const
  IID_IProjectItem = '{78823FD8-713D-4D5A-B05B-5D75A13DC245}';
  GID_IProjectItem : TGUID = IID_IProjectItem;
  
Type
  TCopyType = (ctOne,ctProject,ctAll);

  TProjectItem = class;

  IProjectItem  = interface(IUnknown)
    [IID_IProjectItem]
    function    GetSelf : TProjectItem; register;
  end;

  TProjectItem = class(TTreeList, IProjectItem)
  private
    FOptions : byte;

    function    GetItemPtr(I: ITreeItem): TProjectItem;
    function    GetSelf : TProjectItem; register;
    procedure   SetOptions(I : byte);
  public
    ProjectName,FileName : string;
    Parent   : TProjectItem;
    Project  : TProject;
    Corpus,Scheme : pointer;
    HelpFile      : string;
    Node          : ITreeItemNode;
    Control       : TWinControl;
    Panel         : TPanel;
    property Options : byte read FOptions write SetOptions;
    constructor Create(ProjectName : string; P : TProject; Parent : TProjectItem; Name,FileName : string; _Type : integer);
    destructor  Destroy; override;
    function    GetProjectFileName : string;
    procedure   Load;
    procedure   Save;

    function    itreeNewInstance(var TI : ITreeItem) : HResult; override;
    function    itreeAllowEdit : boolean; override;
    function    itreeSetText(P : PChar) : HResult; override;
    function    itreeDelItem(Item : ITreeItem) : HResult; override;
    function    itreeDelete(Parent : ITreeItem) : HResult; override;
    function    itreeStartDrag : HResult; override;

    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; override;
    function    itreeHide : HResult; override;
  end;

implementation

Uses
  StdCtrls, Spin, SpinLongEdit, EditDelay,
  uWInterEditor, UProjectInspector, UConsts, UMain, UCorpus, UScheme,
  uDeviceParameters, uCPU,
  ULanguage, Phrase, UCopyForm;

Type
  TCorpusParameterItem = class(TTreeBase, ITreeItemView)
    FCorpus  : TCorpus;
    FParam   : TDeviceParameter;
    FEditor  : TTreeItemSimple;
    FString  : string;
    FInteger : integer;
    FInt64   : int64;
    constructor Create(Corpus : TCorpus; Param : TDeviceParameter);

    function    itreeImageHandle(var ImageName : PChar) : HBitmap; stdcall;
    function    itreeStateImageHandle(var ImageName : PChar) : HBitmap; stdcall;
    function    itreeShow(View : ITreeView; H : integer; var R : TRect; CanEdit : boolean) : HResult; stdcall;
    function    itreeHide : HResult; stdcall;
    function    itreeOnDblClick(View : ITreeView; ViewShift : TShiftState) : HResult; stdcall;
  end;

{ TCorpusParameterItem }

constructor TCorpusParameterItem.Create(Corpus : TCorpus; Param: TDeviceParameter);
begin
  inherited Create(Param.GetCaption);
  Self.FParam:=Param; Self.FCorpus:=Corpus;
end;
     
function TCorpusParameterItem.itreeHide: HResult;
begin
  if FEditor<>nil then
    begin
      FEditor.itreeHide;
      FEditor.Release;
      FEditor:=nil;
      case FParam.Type_ of
        dptString, dptValue, dptText,
        dptAssembler,dptProject,
        dptFileName  :
          FParam.ValueAsString:=FString;
        dptEnumerate,dptLogical,dptNumber :
          FParam.ValueAsInteger:=FInteger;
        dptTime      :
          FParam.ValueAsInt64:=FInt64;
      end;
    end;
  Result:=s_Ok;
end;

function TCorpusParameterItem.itreeImageHandle(var ImageName: PChar): HBitmap;
begin
  ImageName:='PARAMETER';
  Result:=LoadBitmap(HInstance,ImageName);
end;

function TCorpusParameterItem.itreeStateImageHandle(var ImageName: PChar): HBitmap;
begin
  Result:=0;
end;

function ChooseFile(Sender : ITreeItem; Ptr : pointer; Value : PChar) : PChar; stdcall;
var
  S : string;
begin
  S:=Value;
  if UMain.ChooseFile('','*.*','',S,True) then Result:=StoreString(S)
    else Result:=StoreString(Value);
end;

function OnButtonClick(Sender : ITreeItem; Ptr : pointer) : HResult; stdcall;
begin
  With TCorpusParameterItem(Ptr) do
    if FParam.EditValue(FCorpus, nil, nil) then Result:=s_Ok
      else Result:=s_False;
end;

function TCorpusParameterItem.itreeOnDblClick(View: ITreeView;
  ViewShift: TShiftState): HResult;
begin
  Result:=s_Ok;
end;

function TCorpusParameterItem.itreeShow(View: ITreeView; H: integer;
  var R: TRect; CanEdit: boolean): HResult;

  procedure aGetEditor;
  begin
    case FParam.Type_ of
      dptString, dptValue :
        if FParam.Params.Count=0 then
          begin
            FString:=FParam.ValueAsString;
            FEditor:=TTreeItemString.Create(@FString,'','',False);
          end
        else
          begin
            FString:=FParam.ValueAsString;
            FEditor:=TTreeItemComboBox.CreateStr(@FString,FParam.GetParams,'','');
          end;
      dptFileName  :
        begin
          FString:=FParam.ValueAsString;
          FEditor:=TTreeItemFileName.Create(@FString,'','',False,ChooseFile,Self);
        end;
      dptNumber    :
        begin
          FInteger:=FParam.ValueAsInteger;
          FEditor:=TTreeItemInteger.Create(@FInteger,'','',False);
        end;
      dptEnumerate :
        begin
          FInteger:=FParam.ValueAsInteger;
          FEditor:=TTreeItemComboBox.CreateInt(@FInteger,StoreString(FParam.Params.Text),'','');
        end;
      dptLogical :
        begin
          FInteger:=FParam.ValueAsInteger;
          FEditor:=TTreeItemComboBox.CreateInt(@FInteger,'True'#$A'False','','');
        end;
      dptAssembler : 
        begin
          FString:=FParam.ValueAsString;
          FEditor:=TTreeItemComboBox.CreateStr(@FString,StoreString(GetCPUNameListStr),'','');
        end;
      dptProject :
        begin
          FString:=FParam.ValueAsString;
          FEditor:=TTreeItemComboBox.CreateStr(@FString,StoreString(GetWProjectStrs),'','');
        end;
      dptTime      :
        begin
          FInt64:=FParam.ValueAsInt64;
          FEditor:=TTreeItemDelay.Create(@FInt64,'','');
        end;
      dptText      :
        begin
          FString:=FParam.ValueAsString;
          FEditor:=TTreeItemMemo.Create(@FString,'','');
        end;
      dptExternal  :
        begin
          FEditor:=Pointer(TTreeItemButton.Create('','',OnButtonClick,Self));
        end;
    end;
  end;

begin
  Result:=0;
  if FEditor=nil then aGetEditor;
  if FEditor<>nil then FEditor.itreeShow(View,H,R,CanEdit);
end;

{ TProjectItem }

procedure   TProjectItem.Load;
var
  I,J : integer;
  S3,S2,S1 : string;
  P : pointer;
  V : integer;
  C : TCorpus;
begin
  if Project=nil then exit;

  // FOLDER
  if FOptions and pitFolder<>0 then
    begin
      if Project.PrepareForRead(FileName) then
        With Project.Stream do
          begin
            V:=ReadWord;
            if V>5 then InvalidNumberVersion(5);
            FNameStr:=ReadStr;
            if V>3 then HelpFile:=ReadStr;
            ReadInt; // LinkCount
            if V>2 then {Options:=}ReadByte;

            I:=ReadInt;
            While I>0 do
              begin
                Dec(I);
                S1:=ReadStr;
                P:=GetProject(S1);
                if P<>Project then P:=nil else S1:='';
                S2:=ReadStr;
                if V=0 then S3:='???'
                  else S3:=ReadStr;
                if V>1 then J:=ReadByte   // Type
                  else J:=0;
                if V>4 then ReadStr; // Help
                Add(TProjectItem.Create(S1,P,Self,S3,S2,J));
              end;
          end;
      For I:=0 to Count-1 do
        TProjectItem(List[I]).Load;
    end
  else
  // DEVICE
    begin
      Corpus:=TCorpus.CreateFromProject(Project,FileName,nil);
      Case TCorpus(Corpus).ModelTypeInt of
        dmScheme   : 
          if Project.ExistData(ChangeFileExt(FileName,SchemeExt)) then
            begin
              Scheme:=TScheme.CreateFromProject(Project,FNameStr,FileName);
              For I:=0 to TScheme(Scheme).FCorpus.Count-1 do
                begin
                  C:=TScheme(Scheme).Corpus[I];
                  Add(TProjectItem.Create('',Project,Self,C.Name,C.FileName,0));
                end;
            end;
        dmDLL, dmBlackBox :
          begin
            for I:=0 to TCorpus(Corpus).FParameters.Count-1 do
              Add(TCorpusParameterItem.Create(Corpus,TCorpus(Corpus).FParameters[I]));
          end;
        dmVHDL     : ;
      end;
      Options:=Options;
    end;
end;

procedure   TProjectItem.Save;
var
  I : integer;
  P : TProjectItem;
begin
  if Project=nil then exit;

  // FOLDER
  if FOptions and pitFolder<>0 then
    begin
      if Project.PrepareForWrite(FileName) then
        try
          With Project.Stream do
            begin
              WriteWord(5);
              WriteStr(FNameStr);
              WriteStr(HelpFile);
              WriteInt(0);
              WriteByte(Options);
              WriteInt(Count);

              WriteInt(Count);
              for I:=0 to Count-1 do
                begin
                  P:=TProjectItem(List[I]);
                  WriteStr(P.GetProjectFileName);
                  WriteStr(P.FileName);
                  WriteInt(P.FOptions);
                end;
            end;
        finally
          Project.AfterWrite;
        end;
      For I:=0 to Count-1 do
        TProjectItem(List[I]).Save;
    end
  else
  // DEVICE
    begin
      if Corpus<>nil then TCorpus(Corpus).Save;
      if Scheme<>nil then TScheme(Scheme).Save;
    end;
end;

constructor TProjectItem.Create(ProjectName : string; P: TProject; Parent : TProjectItem; Name,FileName: string; _Type : integer);
begin
  inherited Create;
  Project:=P; Options:=_Type; Self.Parent:=Parent; Self.ProjectName:=ProjectName;
  FNameStr:=Name;
  if FileName='' then Self.FileName:=Project.NewFileName
    else Self.FileName:=FileName;
end;

destructor TProjectItem.Destroy;
begin
  TObject(Corpus).Free;
  TObject(Scheme).Free;
  inherited;
end;

function TProjectItem.GetProjectFileName: string;
begin
  if Project<>nil then
    Result:=Project.FileName
  else
    Result:=ProjectName;
end;

function TProjectItem.itreeAllowEdit: boolean;
begin
  Result:=True;
end;

function TProjectItem.itreeDelete(Parent: ITreeItem): HResult;
var
  P : TProjectItem;
begin
  Result:=s_False;
  if Project=nil then exit;

  // PROJECT
  if Parent=nil then
    begin
      if Project.PrepareClose then
        Result:=s_Ok;
    end
  else
    begin
      P:=GetItemPtr(Parent);
      if P=nil then exit;
      // Subdevice
      if P.FOptions and pitFolder=0 then exit;
      // Delete
      Project.DeleteChildByName(P.FileName,FileName,Project);
      P.Remove(Self);
      Result:=s_Ok;
    end;
end;

function TProjectItem.itreeDelItem(Item: ITreeItem): HResult;
begin
  Result:=s_Ok;
end;

function TProjectItem.itreeNewInstance(var TI: ITreeItem): HResult;
begin
  Result:=s_False;
end;

function TProjectItem.GetItemPtr(I: ITreeItem): TProjectItem;
var
  PI : IProjectItem;
begin
  if I.QueryInterface(GID_IProjectItem,PI)<>s_Ok then Result:=nil
    else Result:=PI.GetSelf;
end;

function TProjectItem.itreeSetText(P: PChar): HResult;
begin
  FNameStr:=P;
  Result:=s_Ok;
end;

function TProjectItem.itreeStartDrag: HResult;
begin
  if Project=nil then Result:=s_False
    else Result:=s_Ok;
end;

function TProjectItem.GetSelf: TProjectItem;
begin
  Result:=Self;
end;

procedure TProjectItem.SetOptions(I: byte);
begin
  FOptions:=I;
  if FOptions and pitFolder<>0 then FImageStr:='FOLDER'
    else
      if Scheme<>nil then
        FImageStr:='SCHEME'
      else
        FImageStr:='DEVICE';
end;

function TProjectItem.itreeShow(View: ITreeView; H: integer; var R: TRect; CanEdit: boolean): HResult;
  procedure aNewButton(const BtnName : string; I : integer);
  begin
    With TSpeedButton.Create(Panel) do
      begin
        Parent:=Panel;
        Left:=1000;
        Align:=alLeft;
        Flat:=True;
        Width:=22;
        Glyph.LoadFromResourceName(HInstance,BtnName);
        Tag:=I;
        Margin:=-1;
        //OnClick:=Self.OnButtonClick;
      end;
  end;
begin
  if not CanEdit then begin Result:=s_False; exit; end;
  if Control=nil then
    begin
      Control:=TWinControl.CreateParentedControl(H);
      Panel:=TPanel.Create(Control);
      Panel.Parent:=Control;
      Panel.Align:=alClient;
      Panel.BevelInner:=bvNone;
      Panel.BevelOuter:=bvNone;
      if Corpus<>nil then
        begin
          aNewButton('EDITOR'              ,0);
          aNewButton('DEVICEPARAMETERS'    ,1);
          aNewButton('HELP'                ,2);
          if Scheme<>nil then
          aNewButton('RUN'                 ,3);
        end;
    end;
  Control.SetBounds(R.Left,R.Top,R.Right-R.Left,R.Bottom-R.Top);
  Result:=s_Ok;
end;

function TProjectItem.itreeHide: HResult;
begin
  FreeAndNil(Control);
  Result:=0;
end;

end.
