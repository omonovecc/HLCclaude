unit UMatrixDesigner;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ComCtrls, UIndicators, UExtDesigner, UExtParameterTypes,
  Buttons, Math, uHIComps;

type
  TFormMatrixDesigner = class(TForm)
    GroupSize: TGroupBox;
    LabelWidth: TLabel;
    LabelHeight: TLabel;
    LabelRows: TLabel;
    LabelCols: TLabel;
    LabelCR: TLabel;
    Edit1: TEdit;
    EditWidth: TUpDown;
    Edit2: TEdit;
    EditHeight: TUpDown;
    Edit3: TEdit;
    EditRows: TUpDown;
    Edit4: TEdit;
    Edit7: TEdit;
    EditCR: TUpDown;
    ButtonOk: TButton;
    ButtonCancel: TButton;
    LabelShape: TLabel;
    EditShape: TComboBox;
    GroupColors: TGroupBox;
    LabelLight: TLabel;
    LabelDark: TLabel;
    LabelBack: TLabel;
    CheckPalette: TCheckBox;
    EditNumber_: TEdit;
    EditNumber: TUpDown;
    Edit5: TEdit;
    EditCount: TUpDown;
    LabelCC: TLabel;
    Edit6: TEdit;
    EditCC: TUpDown;
    EditCols: TUpDown;
    ColorLight: TEditColor;
    ColorDark: TEditColor;
    ColorBack: TEditColor;
    CheckEnable: TCheckBox;
    procedure ColorLightChange(Sender: TObject);
    procedure Edit5Change(Sender: TObject);
    procedure EditNumber_Change(Sender: TObject);
    function FormHelp(Command: Word; Data: Integer;
      var CallHelp: Boolean): Boolean;
  private
    { Private declarations }
    Data   : PIdata;
    FFresh : TNotifyEvent;
  public
    { Public declarations }
    Constructor Create_(const Path,Language : string; Var aData : TIdata; EnableCount : boolean; aFresh : TNotifyEvent);
    Procedure   SetData;
    Procedure   GetColor;
    Procedure   SetColor;
  end;

var
  FormMatrixDesigner: TFormMatrixDesigner;

Function CountToDim(I : integer) : integer;

implementation

{$R *.DFM}
Uses
  UExtDesignerExt, SystemPlus, IntTypes;

Constructor TFormMatrixDesigner.Create_(const Path,Language : string; Var aData : TIdata; EnableCount : boolean; aFresh : TNotifyEvent);
Var
  OldData : pointer;
  OldSize : integer;
begin
  inherited Create(nil);
  OldData := nil;

  HelpFile:=Path+'Help\'+Language+'\'+HelpFile;
  if CompareText(Language,'russian')=0 then
    begin
                       Caption:='Матрица';
      GroupSize       .Caption:='Размеры';
      GroupColors     .Caption:='Цвета';
      LabelWidth      .Caption:='Ширина';
      LabelHeight     .Caption:='Высота';
      LabelRows       .Caption:='Строк';
      LabelCols       .Caption:='Столбцов';
      LabelCC         .Caption:='Зазор между столбцами';
      LabelCR         .Caption:='Зазор между строками';
      LabelShape      .Caption:='Форма';
      ButtonCancel    .Caption:='Отмена';
      LabelLight      .Caption:='Светящий';
      LabelDark       .Caption:='Тусклый';
      LabelBack       .Caption:='Фон';
      CheckPalette    .Caption:='Палитра';
      CheckEnable     .Caption:='Разрешающий сигнал';
      EditShape.Items.Text:='Квадрат'#13#10'Овал';
    end;

  OldSize:=0;
  SetColor;
  IDataToLine(aData,OldData,OldSize);
  try
    EditWidth   .Position:=aData.Width;
    EditHeight  .Position:=aData.Height;
    EditRows    .Position:=aData.Rows;
    EditCols    .Position:=aData.Cols;
    EditCR      .Position:=aData.VH;
    EditCC      .Position:=aData.VW;
    EditShape   .ItemIndex:=aData.Shape;
    CheckPalette.Checked :=GetBtI(aData.Options,iopPalette)=1;
    EditCount   .Position:=aData.CountColors;

    ColorLight  .ColorValue:=aData.Light;
    ColorDark   .ColorValue:=aData.Dark;
    ColorBack   .ColorValue:=aData.Back;

    Edit3       .Enabled:=EnableCount;
    Edit4       .Enabled:=EnableCount;
    EditRows    .Enabled:=EnableCount;
    EditCols    .Enabled:=EnableCount;
    LabelCols   .Enabled:=EnableCount;
    LabelRows   .Enabled:=EnableCount;
    Edit5       .Enabled:=EnableCount;
    EditCount   .Enabled:=EnableCount;
    CheckPalette.Enabled:=EnableCount;
    CheckEnable .Checked:=GetBtI(aData.Options,iopEnabledLine)=1;

    Data:=@aData;

    GetColor;

    FFresh:=aFresh;
    if ShowModal<>mrOk then InitIDataFrom(dtScale,aData,OldSize,OldData)
      else SetData;
  finally
    FreeMem(OldData);
  end;
end;

Procedure   TFormMatrixDesigner.SetData;
begin
  Data.Options:=SetBtI(Data.Options,iopPalette,Byte(CheckPalette.Checked));
  Data.Options:=SetBtI(Data.Options,iopEnabledLine,Byte(CheckEnable.Checked));

  Data.Width        :=EditWidth   .Position;
  Data.Height       :=EditHeight  .Position;
  Data.Rows         :=EditRows    .Position;
  Data.Cols         :=EditCols    .Position;
  Data.VW           :=EditCC      .Position;
  Data.VH           :=EditCR      .Position;
  Data.Shape        :=EditShape   .ItemIndex;
  Data.CountColors  :=EditCount   .Position;

  Data.Light        :=ColorLight  .ColorValue;
  Data.Dark         :=ColorDark   .ColorValue;
  Data.Back         :=ColorBack   .ColorValue;

  Data.HW :=CountToDim(Data.CountColors);

  if Assigned(fFresh) then fFresh(Self);
end;

procedure TFormMatrixDesigner.ColorLightChange(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  SetColor;
  if Assigned(FFresh) then FFresh(Self);
end;

procedure TFormMatrixDesigner.Edit5Change(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  if Sender=Edit5 then
    begin
      SetIDataCountColors(Data^,EditCount.Position);
      EditNumber.Max:=EditCount.Position;
    end;
  SetData;
end;

procedure TFormMatrixDesigner.EditNumber_Change(Sender: TObject);
begin
  if Not Assigned(Data) then Exit;
  GetColor;
end;

Procedure TFormMatrixDesigner.GetColor;
begin
  if not Assigned(Data) then exit;
  if Not CheckPalette.Checked then
    ColorLight.ColorValue:=Data.Light
  else
    if Data.Colors.Count>=EditNumber.Position then
      ColorLight.ColorValue:=TColor(Data.Colors.List[EditNumber.Position-1])
    else
      ColorLight.ColorValue:=Data.Light;
end;

Procedure TFormMatrixDesigner.SetColor;
begin
  if Not Assigned(Data) then Exit;
  if Not CheckPalette.Checked then
    Data.Light:=ColorLight.ColorValue
  else
    begin
      if EditNumber.Position>EditCount.Position then Exit;
      While Data.Colors.Count<EditNumber.Position do Data.Colors.Add(Pointer(Data.Light));
      TColor(Data.Colors.List[EditNumber.Position-1]):=ColorLight.ColorValue;
    end;
end;

Function CountToDim(I : integer) : integer;
var E : extended;
begin
  if I=0 then
    begin Result:=1; Exit; end;
  E:=Log2(I);
  Result:=Trunc(E);
  if Result<>E then Inc(Result);
end;

// External parameter editor
Procedure Matrix_Designer(EP : IExtParameter); stdcall;
Var
  Data  : TIdata;
  C     : ICorpus;
  CC    : uExtDesigner.IContact;
  R     : TRect;
  I     : integer;
  P     : pointer;
  Strs  : TStringList;
  FP,FE : boolean;
Begin
  try
  try
    // Get data
    InitIdataFrom(dtMatrix,Data,EP.GetValueSize,EP.GetValue);
     // Create designer
    Application.Handle:=EP.GetMainHandle; Strs:=nil;
    try
      Strs:=TStringList.Create;
      EP.GetCorpus(C);
      if Not Assigned(C) then Exit;
      try
        C.FindContact('E',CC);
        Data.Options:=SetBtI(Data.Options,iopEnabledLine,Byte(CC<>nil));
        C.FindContact('P',CC);
        Data.Options:=SetBtI(Data.Options,iopPalette,Byte(CC<>nil));
        CC := nil;

        TFormMatrixDesigner.Create_(EP.GetDLLPath,EP.GetLanguage,Data,True,nil).Release;
        Application.ProcessMessages;

        IDataToLine(Data,P,I);
        EP.SetValue(P,I);

        FP:=GetBtI(Data.Options,iopPalette)=1;
        FE:=GetBtI(Data.Options,iopEnabledLine)=1;

        R:=C.GetBounds; R.Bottom:=R.Top+2;
        if FP then Inc(R.Bottom);
        if FE then Inc(R.Bottom);
        C.SetBounds(R);

        if FP then
          begin
            if Not CheckContact(C,'R',True,True,CountToDim(Data.Rows),mtIn,0,Strs) then Exit;
            if Not CheckContact(C,'C',True,True,CountToDim(Data.Cols),mtIn,1,Strs) then Exit;
            if Not CheckContact(C,'P',True,True,CountToDim(Data.CountColors),mtIn,2,Strs) then Exit;
            if FE then
              if not CheckContact(C,'E',True,True,1,mtIn,3,Strs) then Exit;
          end
        else
          begin
            if Not CheckContact(C,'R',True,True,Data.Rows,mtIn,0,Strs) then Exit;
            if Not CheckContact(C,'C',True,True,Data.Cols,mtIn,1,Strs) then Exit;
            if FE then
              if not CheckContact(C,'E',True,True,1,mtIn,2,Strs) then Exit;
          end;
        CheckContacts(C,Strs);
      finally
        C:=nil;
      end;
    finally
      Strs.Free;
      Application.Handle:=0;
    end;
  finally
    FreeIData(Data);
  end;
  except
    on E : EAbort do;
    on E : Exception do Application.ShowException(E);
  End;
End;

function TFormMatrixDesigner.FormHelp(Command: Word; Data: Integer;
  var CallHelp: Boolean): Boolean;
begin
  CallHelp:=False;
  Result:=True;
  SendMessage(Application.Handle,cmShowHelp,Integer(PChar(HelpFile)),0);
end;

Exports
  Matrix_Designer;

end.