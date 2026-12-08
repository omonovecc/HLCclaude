//*L*
//  Purpose: FullChart compoonent ("Сигналы с опциями") 
//
//  RCS:
//      $Source    : FullChart.pas
//      $Revision  : 1.0
//      $Date      : 1/11/1999 19:30 $
//      $Copyright : Nalegach Vyacheslav (Gomel State University) 
//*L*

unit FullChart;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, Buttons, MMSystem, Spin,
  //-----------==================--------------------
  HChart, LongScrollBar, SystemPlus;

const
    OptionsPanelWidth = 310;
    MinX = 150;  MinY = 260;

var Snd_not_present : String = 'Sound Card is not installed';
    Snd_play_error  : String = 'Unknown problems with Sound card';
    Snd_file        : String = 'c:\_temp.wav';

type
  long      = longint;
  TitleWave = record
              id_riff   : array [1..4] of char;   { RIFF }
              len_riff  : long                ;

              id_chuck  : array [1..4] of char;   { WAVE }

              fmt       : array [1..4] of char;   { fmt  }
              len_chuck : long ;

              id_type   : smallint ;
              channels  : smallint ;
              freq      : long;
              bytes     : long;
              align     : smallint;
              bits      : smallint;

              id_data   : array [1..4] of char;   { data }
              len_data  : longint;
            end;

Type
  // !!
  TOnGetPhrase = Function (Index : integer) : string of object;

  TFullChart = class(TCustomPanel)
  private
    { Private declarations }
    FHChart     : THChart  ;     // Собственно компонент для отображения графика

    FSpeedBar    ,               // Панель управления с маленькими кнопками
    FOptionsPanel: TPanel;       // Панель со всеми опциями
                                 //    Кнопки панели управления
    FSaveDialog : TSaveDialog;   // Диалог выбора имени файла

    FHorScroll  ,                // Полосы прокрутки
    FVerScroll  : TLongScrollBar;// горизонтальная и вертикальная

    FOpenBtn    ,                // Открытие Wave файла как сигнала
    FSaveBtn    ,                // Сохранение текущего сигнала как Wave файла
    FZoomYBtn   ,                // Кнопка авто/ручного зумирования
    FRepaintBtn ,                // Обновить(перерисовать) графики
    FPlayBtn    ,                // Проиграть текущий сигнал
    FChartLegend,                // Показать / скрыть легенду
    FOptionsBtn : TSpeedButton;  // Отобразить / Скрыть опции

    FXYLabel, FXYValue,
    FLabel21, FLabel22,
    FLabel2 , FLabel3 : TLabel;  // Метки у различных компонентов

    FRadio_Bit8 ,                // Кнопки переключения размерности
    FRadio_Bit16: TRadioButton;  // Wave файла : 8, 16 бит

    FWaveBox       ,
    FGeneralBox    : TGroupBox;
                                 // Определяет параметры линии у сигнала:
    FLineModeGroup ,             // прямая, лесенка, частота, аппроксимация
    FCorrectGroup  : TRadioGroup;// Режим коррекции ошибок

    FSystem        ,             // Выбор системы счисления
    FSMRate        ,             // Wave rate (exm. 44000)
    FCurrChart     : TComboBox;  // Выбор текущего сигнала

    FOnChange      : TNotifyEvent;
    FOnFindValue   : TOnFindValue;
    FOnGetValue    : TOnGetValue ;

    Procedure SetHorScroll(P : TLongScrollBar);
    Procedure SetVerScroll(P : TLongScrollBar);

    Procedure SetOnFindValue( P : TOnFindValue );
    Procedure SetOnGetValue ( P : TOnGetValue  );

    procedure SaveWaveFile     ( FileName : String );

    procedure HChartOnChange   (Sender: TObject);
    procedure CurrChartOnChange(Sender: TObject);
    procedure SystemOnChange   (Sender: TObject);
    
    procedure HandleOnEnter    (Sender: TObject);
    procedure HandleOnResize   (Sender: TObject);
    procedure HandleErrorClick (Sender: TObject);
    procedure HandeleOnLineMode(Sender: TObject);

    procedure HandleSaveWave  (Sender: TObject);
    procedure HandlePlayWave  (Sender: TObject);
    procedure HandleZoomYBtn  (Sender: TObject);
    procedure HandleLegend    (Sender: TObject);
    procedure HandleOptionsBtn(Sender: TObject);
    procedure HandleRepaint   (Sender: TObject);
    procedure HChartOnCanResize(     Sender    : TObject;
                                 var NewWidth  ,
                                     NewHeight : Integer;
                                 var Resize    : Boolean);
    procedure InitPanels   (aOwner : TComponent);
  public
    { Public declarations }
    Constructor Create(aOwner : TComponent); Override;
    Destructor  Destroy;                     Override;

    Procedure LoadPhrase;
    property  HChart : THChart read FHChart write FHChart;
  published
    // Published declarations for HChart handle events and initializations

    property HorScroll  : TLongScrollBar read FHorScroll write SetHorScroll;
    property VerScroll  : TLongScrollBar read FVerScroll write SetVerScroll;

    property OnChange    : TNotifyEvent read FOnChange write FOnChange;
    property OnFindValue : TOnFindValue read FOnFindValue write SetOnFindValue;
    property OnGetValue  : TOnGetValue  read FOnGetValue  write SetOnGetValue;
    
{    // General properties
    property Alignment;  property BevelInner;  property BevelOuter;
    property BevelWidth; property BorderWidth; property BorderStyle;
    property FullRepaint; property Caption; property Color;
    property Locked; property ParentColor; property ParentCtl3D;
    property ParentFont; property ParentShowHint;
}    
    property Align;
    property DragCursor;
    property DragMode;
    property Enabled;
    property Ctl3D;
    property Font;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop;
    property Visible;
    //====================//
    property OnClick;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
    property OnStartDrag;
  end;

procedure Register;

implementation
{$R *.res}

{$IFDEF HLCCAD}
Uses ULanguage, DSPPhrase;
{$ENDIF}

procedure Register;
begin  RegisterComponents('HLCCAD', [TFullChart]); end;

///////////////////////// TFullChart /////////////////////////
Procedure TFullChart.SetOnFindValue( P : TOnFindValue );
begin FOnFindValue := P; FHChart.OnFindValue := P; end;

Procedure TFullChart.SetOnGetValue( P : TOnGetValue );
begin FOnGetValue := P; FHChart.OnGetValue := P; end;

Procedure TFullChart.SetHorScroll(P : TLongScrollBar);
begin FHorScroll:=P; FHChart.SetHorScroll( P ); end;

Procedure TFullChart.SetVerScroll(P : TLongScrollBar);
begin FVerScroll:=P; FHChart.SetVerScroll( P ); end;

Procedure TFullChart.LoadPhrase;
var savesys : integer;
Begin
  HandleOnEnter( Self );
  {$IFDEF HLCCAD}
  if Not IsLanguageLoaded then Exit;
  FXYLabel.Caption := PH( phhcCursor   );
  FWaveBox.Caption := PH( phhcWaveform );
  FLabel21.Caption := PH( phhcSamRate  );
  FLabel22.Caption := PH( phhcNumBits  );

  FGeneralBox.Caption := PH( phhcGenOptions );
  FLabel2.Caption     := PH( phhcCurChart   );
  FLabel3.Caption     := PH( phhcSystem     );

  FLineModeGroup.Caption := PH( phhcLineMode   );
  with FLineModeGroup.Items do
  begin
    Strings[0] := PH( phhcLMLine   );
    Strings[1] := PH( phhcLMStairs );
    Strings[2] := PH( phhcLMFreq   );
    Strings[3] := PH( phhcLMApprox );
  end;
  savesys := FSystem.ItemIndex;
  with FSystem.Items do
  begin
    Strings[0] := PH( phhcSSBinary );
    Strings[1] := PH( phhcSSOctal  );
    Strings[2] := PH( phhcSSDecimal);
    Strings[3] := PH( phhcSSHex    );
    Strings[4] := PH( phhcSSChar   );

    FSystem.ItemIndex := savesys;
  end;

  //Button_hints
  FOpenBtn.Hint     := PH( phhcBHOpen    );
  FSaveBtn.Hint     := PH( phhcBHSave    );
  FPlayBtn.Hint     := PH( phhcBHPlay    );
  FRepaintBtn.Hint  := PH( phhcBHRefresh );
  FZoomYBtn.Hint    := PH( phhcBHZoom    );
  FChartLegend.Hint := PH( phhcBHLegend  );
  FOptionsBtn.Hint  := PH( phhcBHOptions );

  Snd_not_present := PH( phhcSnd_not_present );
  Snd_play_error  := PH( phhcSnd_play_error  );
  {$ENDIF}
End;

procedure TFullChart.HChartOnCanResize(     Sender    : TObject;
                                        var NewWidth  ,
                                            NewHeight : Integer;
                                        var Resize    : Boolean);
begin
  Resize := false;
  if NewWidth<30 then exit;
  if NewHeight<30 then exit;
  Resize := true;
end;

procedure TFullChart.HChartOnChange(Sender: TObject);
var i, N : integer;
begin
  if Assigned(FOnChange) then FOnChange( Self );

  with FHChart do
    FXYValue.Caption := '('  +CompToStr(CurrentTime)+
                        ' , '+FloatToStr(CurrentValue)+')';

  if FHChart.isUpdateSeries  then
  with FCurrChart.Items, FHChart do
  begin
    FLineModeGroup.ItemIndex  := Integer( Contacts[ActiveChart].LineMode );
    Clear;
    N := CountContacts;
    for i:=0 to N-1 do Add( Contacts[i].Name );
    FCurrChart.ItemIndex := ActiveChart;
  end;
end;

procedure TFullChart.CurrChartOnChange(Sender: TObject);
begin FHChart.ActiveChart := FCurrChart.ItemIndex; end;

procedure TFullChart.SystemOnChange(Sender: TObject);
var i : integer;
begin
  with FSystem do
  begin
    if (Text = '') or (Text='1')
      then i := 10 else
    if Pos('(',Text )<>0
      then i := StrToInt( Copy( Text, 1, Pos('(',Text )-1 ))
      else i := StrToInt( Text );
  end;    
  FHChart.System := i;   
end;

procedure TFullChart.HandeleOnLineMode(Sender: TObject);
begin
  with FHChart do
  if CountContacts <> 0 then 
  begin
    Contacts[ActiveChart].LineMode := TLineMode( FLineModeGroup.ItemIndex );
    ReDrawChart;
  end;
end;

procedure TFullChart.HandleErrorClick(Sender: TObject);
begin FHChart.InErrorMode := TErrorMode(FCorrectGroup.ItemIndex); end;

procedure TFullChart.HandleOnResize(Sender: TObject);
begin
  FHChart.left := 0; FSpeedBar.left := 0;
  HandleOptionsBtn(Self);
end;

procedure TFullChart.HandleRepaint(Sender: TObject);
begin FHChart.ReDrawChart; end;

procedure TFullChart.HandleSaveWave(Sender: TObject);
begin
  if FHChart.CountContacts = 0 then exit;
  if not FSavedialog.Execute then exit;

  SaveWaveFile( FSavedialog.FileName );
end;

procedure TFullChart.SaveWaveFile( FileName : String );
var
  stVal       : String;
//  SHInt       : shortint;  {  -127..127  }
  Value       : smallint;  {-32767..32767}
  Time        : comp;
  xFreq,
  ps, N, xBits: integer;
  Ch_X, Ch_Y  : char;
  Contact     : pointer;
  tw          : TitleWave;
  FF          : TFileStream;
begin
  if FileExists( ExpandFileName( FileName ) ) then
     DeleteFile( ExpandFileName( FileName ) );

  Contact := FHCHart.GetContacts( FHChart.ActiveChart ).Contact;
  with FHChart do
  begin
    ps := FindValue( StartTime, Contact, stVal );
    if ps=-2 then exit; // FindValue does not exist

    ps := GetValue( ps, Contact, stVal, Time );
    if ps=-2 then exit; // GetValue does not exist
    N := 0;
    repeat
      inc(N);
      if ps<0 then break;

      ps := GetValue( ps, Contact, stVal, Time );
    until false;

    //Init and Save TitleWave structure
    xFreq := StrToInt( FSMRate.Text );
    xBits := 8 + 8*integer(FRadio_bit16.Checked);
    with TW do
    begin
      id_riff   := 'RIFF';
      len_riff  := N+36;
      id_chuck  := 'WAVE';
      fmt       := 'fmt ';
      len_chuck := 16;

      id_type   := 1;        // type - Samples
      channels  := 1;        // Channels
      freq      := xFreq;    // 22050;      // Sample Per Sec
      bytes     := xFreq div (xBits div 8); // Bytes Per Sec
      align     := 2;        // Aligned
      bits      := xBits;    // LEN Data
      id_data   := 'data';
      len_data  := N*(xBits div 8);
    end;

    FF := TFileStream.Create( FileName, fmCreate );
    try
      FF.Write( TW, Sizeof(TW) );

      ps := FindValue( StartTime, Contact, stVal );
      repeat
        if ps<0 then break;
        ps := GetValue( ps, Contact, stVal, Time );
        Value := MySBinStrToInt( StVal );

        if xBits=8 then
        begin
          if Value+128>32000
            then Value := 32000 else Value := 128+Value;
        end;

        CH_X:=Chr(Lo( Value )); CH_Y:=Chr(Hi( Value ));
        FF.Write( Ch_X, Sizeof(Ch_X));

        if xBits=16 then FF.Write( Ch_Y, Sizeof(ch_Y));
      until false;
//    except MSBox('Не могу записать файл');
    finally FF.Destroy;
    end;
  end;
end;

procedure TFullChart.HandlePlayWave(Sender: TObject);
begin
  // Надо проверить установлена ли вообще звуковая карточка
  if not (WaveOutGetNumDevs > 0) then
    begin ShowMessage( Snd_not_present ); exit; end;

  SaveWaveFile( Snd_file );
  if not sndPlaySoundA( PCHar(Snd_file), SND_SYNC or SND_FILENAME )
    then ShowMessage( Snd_play_error );
(*
{ flag values for wFlags parameter }
const
  SND_SYNC            = $0000;  { play synchronously (default) }
  SND_ASYNC           = $0001;  { play asynchronously }
  SND_NODEFAULT       = $0002;  { don't use default sound }
  SND_MEMORY          = $0004;  { lpszSoundName points to a memory file }
  SND_LOOP            = $0008;  { loop the sound until next sndPlaySound }
  SND_NOSTOP          = $0010;  { don't stop any currently playing sound }

  SND_NOWAIT          = $00002000;  { don't wait if the driver is busy }
  SND_ALIAS           = $00010000;  { name is a registry alias }
  SND_ALIAS_ID        = $00110000;  { alias is a predefined ID }
  SND_FILENAME        = $00020000;  { name is file name }
  SND_RESOURCE        = $00040004;  { name is resource name or atom }
  SND_PURGE           = $0040;      { purge non-static events for task }
  SND_APPLICATION     = $0080;      { look for application specific association }
*)
end;

procedure TFullChart.HandleLegend(Sender: TObject);
begin FHChart.Legend.Visible := FChartLegend.Down; end;

procedure TFullChart.HandleZoomYBtn(Sender: TObject);
begin
  FHChart.AutoZoomY := FZoomYBtn.Down;
//  FAutoZoomCheck.Checked := FZoomYBtn.Down;
end;

procedure TFullChart.HandleOptionsBtn(Sender: TObject);
begin
  // Show/Hide Options panel
  if FOptionsBtn.Down then
  begin
    FHChart.Align := alNone;
    FHChart.left  := 0;
    FHChart.width := width-OptionsPanelWidth;
    FHChart.Align := alLeft;
    FOptionsPanel.Align := alRight;
    FOptionsPanel.Width := OptionsPanelWidth;
    FOptionsPanel.Left := Self.width-OptionsPanelWidth;

    if Width < OptionsPanelWidth+MinX then
      Width := OptionsPanelWidth+MinX;
  end else
  with FOptionsPanel do
  begin
    Align := alNone;
    Width := 0; Left := Self.width;
    FHChart.width := Self.Width;
  end;
  if Height < MinY then Height := MinY;
  if Width  < MinX then Width  := MinX;
end;

procedure TFullChart.HandleOnEnter(Sender: TObject);
begin
  FZoomYBtn.Down := false; FOptionsBtn.Down := true;
  HandleOptionsBtn(Self); HandleZoomYBtn(Self);

  with FSMRate do
  if Items.Count<>9 then
  begin
    with Items do
    begin
      Add('48000'); Add('44100'); Add('32000');
      Add('22050'); Add('16000'); Add('11025');
      Add('8000' ); Add('6000' ); Add('5500' );
    end;
    ItemIndex := 1;
  end;

  with FLineModeGroup do
  if Items.Count<>4 then
  begin
    with Items do
    begin Add('Line'); Add('Stairs');
          Add('Freq'); Add('Approximation'); end;
    ItemIndex := 0;
  end;

  with FCorrectGroup do
  if Items.Count<>3 then
  begin
    with Items do
    begin Add('0'); Add('1'); Add('Random'); end;
    Columns := 1; ItemIndex := 1;
  end;

  with FSystem do
  if Items.Count<>16 then
  begin
    with Items do
    begin
      Add('2(binary)');  Add('8(octal)'); Add('10(decimal)');
      Add('16(hex)'); Add('256(char)');
      Add('3');  Add('4');  Add('5');
      Add('6');  Add('7');  Add('9');  Add('11');
      Add('12'); Add('13'); Add('14'); Add('15');
    end;
    ItemIndex := 2; 
  end;
end;

Constructor TFullChart.Create(aOwner : TComponent);
Begin
  Inherited;
  OnResize := HandleOnResize;

  Left  := 0;   Top    := 8;
  Width := OptionsPanelWidth+300; Height := MinY;
//  BevelKind  := bkNone;
  BevelInner := bvNone; BevelOuter := bvNone;
  InitPanels( aOwner );

  FSaveDialog := TSaveDialog.Create ( Self );
  with FSaveDialog do
  begin
    DefaultExt := '*.wav';
    Filter := 'Wave files (*.wav)|*.wav';
  end; 

  FHChart.onChange := HChartOnChange;
  FCurrChart.onChange := CurrChartOnChange;
  FSystem.OnChange    := SystemOnChange;

//  FHChart.OnCanResize    := HChartOnCanResize;  //   ????
  FCorrectGroup.OnClick  := HandleErrorClick;
  FLineModeGroup.OnClick := HandeleOnLineMode;
  onEnter := HandleOnEnter;

  FSaveBtn.OnClick    := HandleSaveWave;
  FPlayBtn.OnClick    := HandlePlayWave; 
  FZoomYBtn.OnClick   := HandleZoomYBtn;
  FChartLegend.OnClick:= HandleLegend;
  FOptionsBtn.OnClick := HandleOptionsBtn;
  FRepaintBtn.OnClick := HandleRepaint;
//  HandleOptionsBtn(Self);
End;

Destructor TFullChart.Destroy;
Begin Inherited; End;

procedure TFullChart.InitPanels(aOwner : TComponent);
var index : integer;
  procedure InitButton( Btn     : TSpeedButton; xImage : String;
                        HintStr : String;
                        isDown  : boolean );
  begin
    with Btn do
    begin
      inc(Index);
      Parent := FSpeedBar; Flat := true;
      Left  := (Index-1)*17;  Top := 0;  Height := 17;
      Width := 17;
      if isDown
        then GroupIndex := Index-1
        else GroupIndex := 0;
      Hint  := HintStr;  Enabled    := true;
      ShowHint := true;  AllowAllUp := isDown;
      if xImage <>'' then
      Glyph.LoadFromResourceName( hInstance, xImage );
    end;  
  end;

begin
  FHChart := THChart.Create( Self );
  with FHChart do
  begin
    Parent := Self; Align := alLeft;
    Left  := 1;    Top    := 17;
    Width := 232;  Height := 287;
    TabOrder := 0;
  end;
  
  FSpeedBar := TPanel.Create( Self );
  with FSpeedBar do
  begin
    Parent := Self;
    Left  := 1;   Top    := 1;
    Width := 575; Height := 18;
    Align := alTop; TabOrder := 2;
  end;
    FXYLabel := TLabel.Create ( Self );
    with FXYLabel do
    begin
      Parent:= FSpeedBar;
      Left     := 160;  Top := 1;
      AutoSize := true; Caption  := 'Cursor:';
    end;
    FXYValue := TLabel.Create ( Self );
    with FXYValue do
    begin
      Parent:= FSpeedBar;
      Left     := 210;  Top := 1;
      AutoSize := true; Caption  := '';
    end;

    index := 0;
    FOpenBtn := TSpeedButton.Create( Self );
{
    InitButton( FOpenBtn, '', 'Open WAVE file as new chart', false );
    FOpenBtn.Enabled := false;
}
    FSaveBtn := TSpeedButton.Create( Self );
    InitButton( FSaveBtn, 'Save_bmp', 'Save current chart as WAVE file', false );

    FPlayBtn    := TSpeedButton.Create( Self );
    InitButton( FPlayBtn, 'Sound_bmp', 'Play current signal', false );

    FRepaintBtn := TSpeedButton.Create( Self );
    InitButton( FRepaintBtn, 'Back_bmp', 'Refresh', false );

    FZoomYBtn := TSpeedButton.Create( Self );
    InitButton( FZoomYBtn, 'Zoom_bmp', 'Set Auto/Manual Zoom Values', true );
    FZoomYBtn.Down := true;

    FChartLegend := TSpeedButton.Create( Self );
    InitButton( FChartLegend, 'legend_bmp', 'View/Hide Signals legend', true );

    FOptionsBtn:= TSpeedButton.Create( Self );
    InitButton( FOptionsBtn, 'Options_bmp', 'View/hide options panel', true );
//------------------------------------------------
  FOptionsPanel := TPanel.Create( Self );
  with FOptionsPanel do
  begin
    Parent := Self;
    Align := alRight;
    Left  := 369; Top := 17;
    Width := OptionsPanelWidth; Height := 287;
    Align := alClient; TabOrder := 1;
  end;
//------------------------------------------------
  FWaveBox := TGroupBox.Create( Self );
  with FWaveBox do
  begin
    Parent := FOptionsPanel;
    Left  := 1;     Top     := 1;
    Width := 272;   Height  := 76;
    Align := alTop; TabOrder:= 0;
    Caption := 'Waveform';
  end;
    FLabel21 := TLabel.Create( Self );
    with FLabel21 do
    begin
      Parent:= FWaveBox;
      Left     := 10;  Top    := 24;
      AutoSize := true;//Height := 16;
      Caption  := 'Sampling Rate';
    end;
    FSMRate := TComboBox.Create( Self );
    with FSMRate do
    begin
      Parent:= FWaveBox;
      Left  := 115; Top    := 20;
      Width := 100;  Height := 21;
      ItemHeight := 13; TabOrder := 0;
      Style := csDropDownList;
    end;
    FLabel22 := TLabel.Create( Self );
    with FLabel22 do
    begin
      Parent:= FWaveBox;
      Left     := 10;   Top    := 50;
      AutoSize := true; //Height := 16;
      Caption  := 'Number of Bits';
    end;
    FRadio_Bit8 := TRadioButton.Create( Self );
    with FRadio_Bit8 do
    begin
      Parent:= FWaveBox;
      Left  := 115; Top    := 50;
      Width := 41 ; Height := 20;
      Caption := '8'; Checked := True;
      TabOrder := 1;  TabStop := True;
    end;
    FRadio_Bit16 := TRadioButton.Create( Self );
    with FRadio_Bit16 do
    begin
      Parent:= FWaveBox;
      Left  := 160; Top    := 50;
      Width := 41;  Height := 20;
      Caption := '16'; TabOrder := 2;
    end;
//------------------------------------------------
  FGeneralBox := TGroupBox.Create( Self );
  with FGeneralBox do
  begin
    Parent := FOptionsPanel;
    Left := 1;    Top    := 57;
    Width := 254; Height := 90;
    Align := alTop;  Caption := 'General options';
    TabOrder := 1;
  end;
    FLabel2 := TLabel.Create( Self );
    with FLabel2 do
    begin
      Parent:= FGeneralBox;
      Left     := 8;    Top    := 24;
      AutoSize := true;
      Caption  := 'Current Chart'
    end;
    FLabel3 := TLabel.Create( Self );
    with FLabel3 do
    begin
      Parent:= FGeneralBox;
      Left     := 8;    Top    := 53;
      AutoSize := true; //Height := 16;
      Caption  := 'System'
    end;
    FCurrChart := TComboBox.Create( Self );
    with FCurrChart do
    begin
      Parent:= FGeneralBox;
      Left  := 125;  Top    := 19;
      Width := 170; Height := 21;
      ItemHeight := 13;  TabOrder := 0;
      Style := csDropDownList;
    end;
    FSystem := TComboBox.Create( Self );
    with FSystem do
    begin
      Parent:= FGeneralBox;
      Left  := 125; Top    := 48;
      Width := 170; Height := 21;
      ItemHeight := 13;  TabOrder := 1;
    end;
//------------------------------------------------
  FLineModeGroup := TRadioGroup.Create( Self );
  with FLineModeGroup do
  begin
    Parent := FOptionsPanel;
    Left  := 1;   Top    := 167; //FGeneralBox.Top + FGeneralBox.Height;
    Width := 254; Height := Parent.Height-Top-15;
    Align := alTop; //refresh; Align := alNone;
    Columns := 2; TabOrder := 3;
    Caption := 'Line Mode';
  end;
//------------------------------------------------

  FCorrectGroup := TRadioGroup.Create( Self );
  with FCorrectGroup do
  begin
    Parent := FOptionsPanel;
    Left  := 151; Top    := 167;
//    Width := 100; Height := 100;
    Align := alClient; refresh; Align := alNone;
    Caption := 'Error correction';
    Columns := 3; TabOrder := 2;
    Visible := false;
  end;
end;

end.
