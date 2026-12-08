{$A+,B-,C-,D+,E-,F-,G+,H+,I+,J+,K-,L+,M-,N+,O-,P+,Q+,R+,S-,T-,U-,V+,W-,X+,Y+,Z1}
//*L*
//  Purpose: TDSPPanel compoonent ("Сигналы с опциями")
//
//  RCS:
//      $Source    : DspPanel.pas
//      $Revision  : 1.1
//      $Date      : 10/8/1999 19:30 $ --- 13/04/2000 19:30 $
//      $Copyright : Nalegach Vyacheslav (Gomel State University)
//*L*

//{$Define Demo_DSP}
{$DEFINE InHLCCAD}

unit DspPanel;

interface
uses
  {$IFDEF inDebug} dbugintf,{$ENDIF}
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, StdCtrls, Buttons, MMSystem, Spin, menus,
  //-----------==================--------------------
  {$IFDEF InHLCCAD} USections, {$ENDIF}
  DspChart, EditDelay,  LongScrollBar, SystemPlus;

const
  OptionsPanelWidth = 210;
  OptionsPanelHeight= 287;
  MinChartWidth     = ChartMinX;      // Минимальные размеры
  MinChartHeight    = ChartMinY;      //                     компонента HChart

  SpeedPanelHeight  = 18;
var
  FDemoVerMessage   : String = 'It''s inaccessible in demo version';
  Snd_not_present   : String = 'Sound Card is not installed';
  Snd_play_error    : String = 'Another application is playing audio';
  Snd_path_file     : String = '';
type
  long      = longint;
  TitleWave = record
              id_riff   : array [1..4] of char;   // RIFF
              len_riff  : long;

              id_chuck  : array [1..4] of char;   // WAVE

              fmt       : array [1..4] of char;   // fmt
              len_chuck : long;

              id_type   : smallint ;
              channels  : smallint ;
              freq      : long;
              bytes     : long;
              align     : smallint;
              bits      : smallint;

              id_data   : array [1..4] of char;   // data
              len_data  : longint;
            end;

Type
  TOnGetPhrase = Function (Sender : TObject; Index : integer) : string of object;

  TDSPPanel = class(TCustomPanel)
  private
    // Private declarations
    FHChart     : THChart;       // Собственно компонент для отображения графика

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
    FLineModeGroup : TRadioGroup;// прямая, лесенка, частота, аппроксимация

    FSystem        ,             // Выбор системы счисления
    FSMRate        ,             // Wave rate (exm. 44000)
    FCurrChart     : TComboBox;  // Выбор текущего сигнала

    FOnChange      : TNotifyEvent;
    FOnFindValue   : TOnFindValue;
    FOnGetValue    : TOnGetValue ;
    FOnGetPhrase   : TOnGetPhrase;
    FOnOptChange   : TNotifyEvent;
    FStrRem        : integer;

    FOnDragOver    : TDragOverEvent;   // Обработка событий Drag&Drop
    FOnDragDrop    : TDragDropEvent;
    FOnEndDrag     : TEndDragEvent;
    FOnStartDrag   : TStartDragEvent;
    FDragItemCursor: TCursor;          // Курсор при перетаскивании контакта

    procedure SetDragCursor( aCursor : TCursor );
    Procedure SetHorScroll(P : TLongScrollBar);
    Procedure SetVerScroll(P : TLongScrollBar);

    Procedure SetOnFindValue( P : TOnFindValue );
    Procedure SetOnGetValue ( P : TOnGetValue  );
    Procedure SetOnGetPhrase( P : TOnGetPhrase );

    procedure HChartOnChange   (Sender: TObject);
    procedure CurrChartOnChange(Sender: TObject);

    procedure HandleOnResize   (Sender: TObject);
    procedure HandeleOnLineMode(Sender: TObject);

    {$ifndef Demo_DSP}
    procedure SystemOnChange   (Sender: TObject);
    procedure HandleSaveWave   (Sender: TObject);
    procedure HandlePlayWave   (Sender: TObject);
    procedure SaveWaveFile     ( FileName : String );
    {$else}
    procedure HandleDemoVer   (Sender: TObject);
    {$endif}

    procedure HandleZoomYBtn  (Sender: TObject);
    procedure HandleLegend    (Sender: TObject);
    procedure HandleOptionsBtn(Sender: TObject);
    procedure HandleRepaint   (Sender: TObject);

    procedure InitPanels   ( aOwner     : TComponent );
    procedure SetStrRem    ( aStrRem    : integer    );
    Procedure HandleDragOver(Sender, Source: TObject; X, Y : Integer;
                              State        : TDragState; var Accept: Boolean);
    procedure HandleDragDrop(Sender, Source: TObject; X, Y : Integer);
    procedure HandleEndDrag (Sender, Source: TObject; X, Y : Integer);
    procedure HandleStartDrag(Sender       : TObject; var DragObject: TDragObject);
  public
    // Public declarations
    isLoaded    : boolean;    // is Component loaded
    property ZoomYBtn   : TSpeedButton read FZoomYBtn;    // Кнопка авто/ручного зумирования
    property ChartLegend: TSpeedButton read FChartLegend; // Показать / скрыть легенду
    property OptionsBtn : TSpeedButton read FOptionsBtn;  // Отобразить / Скрыть опции

    Constructor Create(aOwner : TComponent); Override;
    Destructor  Destroy;                     Override;
    procedure   Loaded;                      Override;

    {$IFDEF InHLCCAD}
    Procedure   LoadDesktop(DSK : TSectionStrings);
    Procedure   SaveDesktop(DSK : TSectionStrings);
    {$ENDIF}

    Function    GetPhrase(Index : integer) : string;
    Procedure   LoadPhrase;

    property    HChart : THChart read FHChart write FHChart;
    property    StrRem : integer read FStrRem write SetStrRem;
    property    DragItemCursor : TCursor read FDragItemCursor write SetDragCursor;

    Procedure   RepaintAll;        // Repaint All controls  (HandleRepaint)
    Procedure   Clear;
    Procedure   AddContacts(L : TList);
    Procedure   Lock;
    Procedure   UnLock;
  published
    // Published declarations for HChart handle events and initializations
    property HorScroll   : TLongScrollBar read FHorScroll write SetHorScroll;
    property VerScroll   : TLongScrollBar read FVerScroll write SetVerScroll;

    property OnChange    : TNotifyEvent read FOnChange    write FOnChange;
    property OnFindValue : TOnFindValue read FOnFindValue write SetOnFindValue;
    property OnGetValue  : TOnGetValue  read FOnGetValue  write SetOnGetValue;
    property OnGetPhrase : TOnGetPhrase read FOnGetPhrase write SetOnGetPhrase;
    // Options Button Click
    property OnOptChange : TNotifyEvent read FOnOptChange write FOnOptChange;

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
    property OnDragDrop : TDragDropEvent read FOnDragDrop write FOnDragDrop;
    property OnDragOver : TDragOverEvent read FOnDragOver write FOnDragOver;
    property OnEndDrag  : TEndDragEvent  read FOnEndDrag  write FOnEndDrag;
    property OnStartDrag: TStartdragEvent read FOnStartDrag write FOnStartDrag;
        
    property OnEnter;
    property OnExit;
    property OnMouseDown;
    property OnMouseMove;
    property OnMouseUp;
    property OnResize;
  end;

procedure Register;

implementation
{$R *.res}

Uses DSPPhrase;

procedure Register;
begin  RegisterComponents('HLCCAD', [TDSPPanel]); end;

///////////////////////// TFullChart /////////////////////////
Procedure TDSPPanel.Clear;
Begin
  with HChart do
  begin
    ContactsList.Clear;
    isUpdateSeries := true;
    ReDrawChart;
    isUpdateSeries := false;
  end;
End;

Procedure TDSPPanel.Lock;
Begin End;

Procedure TDSPPanel.UnLock;
Begin
  with HChart do
  if maxTime>1000 then
  begin
    StartTime := 50; RangeTime := MaxTime;
  end;
  HChart.SilenceDone;
End;

Procedure TDSPPanel.AddContacts(L : TList);
Begin HChart.SetContacts( L ); End;

procedure TDSPPanel.SetStrRem( aStrRem: integer );
begin
  FStrRem := aStrRem;  FHChart.StrRem := aStrRem;
  FHCHart.Repaint;     HChartOnChange(nil); Repaint;
end;

{$IFDEF InHLCCAD}
Procedure TDSPPanel.LoadDesktop(DSK : TSectionStrings);
Begin
  With FHChart do
  begin
    CurrentTime := DSK.ReadTime  ('DP_CurrentTime', CurrentTime);
    RangeTime   := DSK.ReadTime  ('DP_RangeTime'  , RangeTime  );
    StartTime   := DSK.ReadTime  ('DP_StartTime'  , StartTime  );
    MaxTime     := DSK.ReadTime  ('DP_MaxTime'    , MaxTime    );

    CountX      := DSK.ReadInteger('DP_CountX', CountX );
    CountY      := DSK.ReadInteger('DP_CountY', CountY );

    CurrentValue := DSK.ReadTime ('DP_CurrentValue', CurrentValue );
    RangeValue   := DSK.ReadTime ('DP_RangeValue'  , RangeValue   );
    StartValue   := DSK.ReadTime ('DP_StartValue'  , StartValue   );
    MaxValue     := DSK.ReadTime ('DP_MaxValue'    , MaxValue     );
  end;

  FSMRate.ItemIndex        := DSK.ReadInteger( 'DP_RateIndex', FSMRate.ItemIndex       );
  FLineModeGroup.ItemIndex := DSK.ReadInteger( 'DP_LineIndex', FLineModeGroup.ItemIndex);
  FSystem.ItemIndex        := DSK.ReadInteger( 'DP_System'   , FSystem.ItemIndex       );
  FRadio_Bit8.checked      := DSK.ReadBool   ( 'DP_Bit8'     , FRadio_Bit8.checked     );
  FRadio_Bit16.checked     := DSK.ReadBool   ( 'DP_Bit16'    , FRadio_Bit16.checked    );
  FZoomYBtn.down           := DSK.ReadBool   ( 'DP_Zoom'     , FZoomYBtn.down          );
  FChartLegend.down        := DSK.ReadBool   ( 'DP_Legend'   , FChartLegend.down       );
  FOptionsBtn.down         := DSK.ReadBool   ( 'DP_Options'  , FOptionsBtn.down        );

  HandleZoomYBtn  ( Self );
  HandleLegend    ( Self );
  HandleOptionsBtn( Self );
End;

Procedure TDSPPanel.SaveDesktop(DSK : TSectionStrings);
Begin
  with FHChart do
  begin
    DSK.WriteTime  ('DP_CurrentTime', CurrentTime);
    DSK.WriteTime  ('DP_RangeTime'  , RangeTime  );
    DSK.WriteTime  ('DP_StartTime'  , StartTime  );
    DSK.WriteTime  ('DP_MaxTime'    , MaxTime    );

    DSK.WriteInteger('DP_CountX', CountX );
    DSK.WriteInteger('DP_CountY', CountY );

    DSK.WriteTime   ('DP_CurrentValue', CurrentValue );
    DSK.WriteTime   ('DP_RangeValue'  , RangeValue   );
    DSK.WriteTime   ('DP_StartValue'  , StartValue   );
    DSK.WriteTime   ('DP_MaxValue'    , MaxValue     );
  end;
//-------------------------------------------------------------
  DSK.WriteInteger('DP_RateIndex'  ,FSMRate.ItemIndex        );
  DSK.WriteInteger('DP_LineIndex'  ,FLineModeGroup.ItemIndex );
  DSK.WriteInteger('DP_System'     ,FSystem.ItemIndex        );
  DSK.WriteBool   ('DP_Bit8'       ,FRadio_Bit8.checked      );
  DSK.WriteBool   ('DP_Bit16'      ,FRadio_Bit16.checked     );
  DSK.WriteBool   ('DP_Zoom'       ,FZoomYBtn.down           );
  DSK.WriteBool   ('DP_Legend'     ,FChartLegend.down        );
  DSK.WriteBool   ('DP_Options'    ,FOptionsBtn.down         );
End;
{$ENDIF}

Procedure TDSPPanel.SetOnFindValue( P : TOnFindValue );
begin FOnFindValue := P; FHChart.OnFindValue := P; end;

Function TDSPPanel.GetPhrase(Index : integer) : string;
begin
  if Assigned(FOnGetPhrase)
    then Result:=FOnGetPhrase(Self,Index) else Result := '#';
end;

Procedure TDSPPanel.SetOnGetPhrase( P : TOnGetPhrase );
begin FOnGetPhrase := P; end;

Procedure TDSPPanel.SetOnGetValue( P : TOnGetValue );
begin FOnGetValue := P; FHChart.OnGetValue := P; end;

Procedure TDSPPanel.SetHorScroll(P : TLongScrollBar);
begin FHorScroll:=P; FHChart.SetHorScroll( P ); end;

Procedure TDSPPanel.SetVerScroll(P : TLongScrollBar);
begin FVerScroll:=P; FHChart.SetVerScroll( P ); end;

Procedure TDSPPanel.LoadPhrase;
var savesys : integer;
Begin
  Loaded; FHChart.SilenceDone;
  if Not Assigned(FOnGetPhrase) then Exit;

  {$ifdef Demo_DSP}  FXYLabel.Caption := '';
  {$Else}            FXYLabel.Caption := GetPhrase( hcCursor );
  {$endif}

  FWaveBox.Caption := GetPhrase( hcWaveform );
  FLabel21.Caption := GetPhrase( hcSamRate  );
  FLabel22.Caption := GetPhrase( hcNumBits  );

  FGeneralBox.Caption := GetPhrase( hcGenOptions );
  FLabel2.Caption     := GetPhrase( hcCurChart   );
  FLabel3.Caption     := GetPhrase( hcSystem     );

  FLineModeGroup.Caption := GetPhrase( hcLineMode);
  with FLineModeGroup.Items do
  begin
    Strings[0] := GetPhrase( hcLMLine   );
    Strings[1] := GetPhrase( hcLMStairs );
    Strings[2] := GetPhrase( hcLMFreq   );
    Strings[3] := GetPhrase( hcLMApprox );
  end;
  savesys := FSystem.ItemIndex;
  with FSystem.Items do
  begin
    Strings[0] := GetPhrase( hcSSBinary );
    Strings[1] := GetPhrase( hcSSOctal  );
    Strings[2] := GetPhrase( hcSSDecimal);
    Strings[3] := GetPhrase( hcSSHex    );
    Strings[4] := GetPhrase( hcSSChar   );

    FSystem.ItemIndex := savesys;
  end;

  //Button_hints
  FOpenBtn.Hint     := GetPhrase( hcBHOpen    );
  FSaveBtn.Hint     := GetPhrase( hcBHSave    );
  FPlayBtn.Hint     := GetPhrase( hcBHPlay    );
  FRepaintBtn.Hint  := GetPhrase( hcBHRefresh );
  FZoomYBtn.Hint    := GetPhrase( hcBHZoom    );
  FChartLegend.Hint := GetPhrase( hcBHLegend  );
  FOptionsBtn.Hint  := GetPhrase( hcBHOptions );

  Snd_not_present := GetPhrase( hcSnd_not_present );
  Snd_play_error  := GetPhrase( hcSnd_play_error  );

  FDemoVerMessage := GetPhrase( hcDemo_Version    );
End;

procedure TDSPPanel.HChartOnChange(Sender: TObject);
var i, N : integer;
begin
  if Assigned(FOnChange) then FOnChange( Self );
  if not isLoaded then exit;
  {$ifdef Demo_DSP}
  FXYValue.Caption := '';
  {$Else}
  with FHChart do
    FXYValue.Caption := '('+DelayToRemStr(CurrentTime,FStrRem)+
                      ' , '+MyValueToStr(CurrentValue)+')';
  {$endif}

  if (FHChart.isUpdateSeries) then
  with FCurrChart.Items, FHChart do
  begin
    Clear;
    N := CountContacts;
    for i:=0 to N-1 do Add( Contacts[i].GetName );
    FCurrChart.ItemIndex := ActiveContact;
    if (N<>0) then
      FLineModeGroup.ItemIndex := Integer( Contacts[ActiveContact].LineMode );
  end;
end;

procedure TDSPPanel.CurrChartOnChange(Sender: TObject);
begin FHChart.ActiveContact := FCurrChart.ItemIndex; end;

procedure TDSPPanel.HandeleOnLineMode(Sender: TObject);
begin
  with FHChart do
  if CountContacts <> 0 then
  begin
    Contacts[ActiveContact].LineMode := FLineModeGroup.ItemIndex;
    ReDrawChart;
  end;
end;

{$ifdef Demo_DSP}
procedure TDSPPanel.HandleDemoVer(Sender: TObject);
begin MSBox( FDemoVerMessage ); end;
{$endif}

Procedure TDSPPanel.RepaintAll;
begin
  HandleRepaint( Self );
end;

procedure TDSPPanel.HandleRepaint(Sender: TObject);
begin
  FHChart.ReDrawChart; repaint;  // Компонент отрисовки сигналов
  FSpeedBar.Invalidate;          // Панель управления с маленькими кнопками
  FOptionsPanel.repaint;         // Панель со всеми опциями
  FWaveBox.repaint; FGeneralBox.repaint;

  FLineModeGroup.repaint;        // прямая, лесенка, частота, аппроксимация
  FRadio_Bit8.repaint;           // Кнопки переключения размерности
  FRadio_Bit16.repaint;          // Wave файла : 8, 16 бит

  FSystem.repaint;               // Выбор системы счисления
  FSMRate.repaint;               // Wave rate (exm. 44000)
  FCurrChart.repaint;            // Выбор текущего сигнала
end;

{$ifndef Demo_DSP}
procedure TDSPPanel.SaveWaveFile( FileName : String );
var
  stVal       : String;
  Value       : smallint;  //-32767..32767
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

  Contact := FHCHart.GetContacts( FHChart.ActiveContact );
  with FHChart do
  begin
    ps := HFindValue( StartTime, Contact, stVal );
    if ps=-2 then exit; // FindValue does not exist

    ps := HGetValue( ps, Contact, stVal, Time );
    if ps=-2 then exit; // GetValue does not exist
    N := 0;
    repeat
      inc(N);
      if ps<0 then break;

      ps := HGetValue( ps, Contact, stVal, Time );
    until false;

    //Init and Save TitleWave structure
    xFreq := StrToInt( FSMRate.Text );
    xBits := 8 + 8*integer(FRadio_bit16.Checked);
    with TW do
    begin
      id_riff   := 'RIFF';
      len_riff  := N*(xBits div 8)+36;
      id_chuck  := 'WAVE';
      fmt       := 'fmt ';
      len_chuck := 16;

      id_type   := 1;        // type - Samples
      channels  := 1;        // Channels
      freq      := xFreq;    // 22050;      // Sample Per Sec
      bytes     := xFreq *(xBits div 8);    // Bytes Per Sec
      align     := 2;        // Aligned
      bits      := xBits;    // LEN Data
      id_data   := 'data';
      len_data  := N*(xBits div 8);
    end;

    FF := TFileStream.Create( FileName, fmCreate );
    try
      FF.Write( TW, Sizeof(TW) );

      ps := HFindValue( StartTime, Contact, stVal );
      repeat
        if ps<0 then break;
        ps := HGetValue( ps, Contact, stVal, Time );
        Value := MySBinStrToInt( StVal );
(*
        if xBits=8 then
        begin
          if Value+128>32000
            then Value := 32000;  //else Value := 128+Value;
        end;
*)
        CH_X:=Chr(Lo( Value )); CH_Y:=Chr(Hi( Value ));

        if xBits=16 then FF.Write( Ch_Y, Sizeof(ch_Y));
        FF.Write( Ch_X, Sizeof(Ch_X));
      until false;
//    except MSBox('Не могу записать файл');
    finally FF.Destroy;
    end;
  end;
end;

procedure TDSPPanel.HandlePlayWave(Sender: TObject);
var PPath : PChar;
begin
  if FHChart.CountContacts = 0 then exit;
  
  // Надо проверить установлена ли вообще звуковая карточка
  if not (WaveOutGetNumDevs > 0) then
    begin ShowMessage( Snd_not_present ); exit; end;

  PPath := StrAlloc(300);
  GetTempPath( 200, PPath );
  Snd_path_file := PPath+'_temp.wav';
  StrDispose( PPath );

  SaveWaveFile( Snd_path_file );
  if not sndPlaySound( PCHar(Snd_path_file), SND_ASYNC or SND_FILENAME
                                          or SND_NOSTOP or SND_NOWAIT)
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

procedure TDSPPanel.HandleSaveWave(Sender: TObject);
begin
  if FHChart.CountContacts = 0 then exit;
  if not FSavedialog.Execute then exit;

  SaveWaveFile( FSavedialog.FileName );
end;

procedure TDSPPanel.SystemOnChange(Sender: TObject);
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
{$endif}

procedure TDSPPanel.HandleLegend(Sender: TObject);
begin FHChart.Legend.Visible := FChartLegend.Down; end;

procedure TDSPPanel.HandleZoomYBtn(Sender: TObject);
begin
  FHChart.AutoZoomY := FZoomYBtn.Down;
//  FAutoZoomCheck.Checked := FZoomYBtn.Down;
end;

procedure TDspPanel.SetDragCursor( aCursor : TCursor );
begin
  FDragItemCursor := aCursor; dcDragContact := aCursor;
end;

Procedure TDSPPanel.HandleDragOver(Sender, Source: TObject; X, Y: Integer;
                                   State: TDragState; var Accept: Boolean);
begin
  Accept:=false;
  if Assigned(FOnDragOver)
    then FOnDragOver(Sender,Source,X,Y,State,Accept);
  if Accept then FDragType := dtExernalDrag;
end;

procedure TDSPPanel.HandleDragDrop(Sender, Source: TObject; X, Y : Integer);
begin
  if (FDragType=dtExernalDrag) and Assigned(FOnDragDrop) then
  begin
    FOnDragDrop(Sender,Source,X,Y);
    FDragType := dtNoneDrag;
  end;
//  EndDrag(true);
end;

procedure TDSPPanel.HandleEndDrag(Sender, Source: TObject; X, Y : Integer);
begin
  if Assigned(FOnEndDrag)
    then FOnEndDrag(Sender,Source,X,Y);
end;

procedure TDspPanel.HandleStartDrag(Sender: TObject; var DragObject: TDragObject);
begin
  if Assigned(FOnStartDrag)
    then FOnStartDrag(Sender,DragObject);
end;

procedure TDSPPanel.HandleOnResize(Sender: TObject);
begin
  FHChart.left := 0; FSpeedBar.left := 0;
  HandleOptionsBtn(Self);
end;

procedure TDSPPanel.HandleOptionsBtn(Sender: TObject);
begin
  if Assigned(FOnOptChange) then FOnOptChange( Self );
  // Show/Hide Options panel
  if FOptionsBtn.Down then
  if Width >= OptionsPanelWidth+MinChartWidth then
  begin
    FHChart.Align := alNone;
    FHChart.left  := 0;
    FHChart.width := width-OptionsPanelWidth;
    FHChart.Align := alLeft;
    FOptionsPanel.Align := alRight;
    FOptionsPanel.Width := OptionsPanelWidth;
    FOptionsPanel.Left := Self.width-OptionsPanelWidth;

    if Width < OptionsPanelWidth+MinChartWidth then
       Width := OptionsPanelWidth+MinChartWidth;
  end else
  begin
    FOptionsPanel.Align := alNone;
    FOptionsPanel.Left := FHChart.width+2;
  end;
  if not FOptionsBtn.Down then
  with FOptionsPanel do
  begin
    Align := alNone;
    Width := 0; Left := Self.width;
    FHChart.width := Self.Width;
  end;
end;

procedure TDSPPanel.Loaded;
begin
  Inherited;
  if not isLoaded then
  begin                                                   // нач установки
    FZoomYBtn.Down := true; FOptionsBtn.Down := false;    // !!!!!
    HandleOptionsBtn(Self); HandleZoomYBtn(Self);
  end;

  FRadio_Bit8.Caption := '8';
  FRadio_Bit16.Caption:= '16';

  with FSMRate do
  if Items.Count<>9 then
  begin
    with Items do
    begin
      Add('48000'); Add('44100'); Add('32000');
      Add('22050'); Add('16000'); Add('11025');
      Add('8000' ); Add('6000' ); Add('5500' );
    end;
    ItemIndex := 6;
  end;

  with FLineModeGroup do
  if Items.Count<>4 then
  begin
    with Items do
    begin Add('Line'); Add('Stairs');
          Add('Freq'); Add('Approximation'); end;
    ItemIndex := 0;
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
  isLoaded := true;
end;

Constructor TDSPPanel.Create(aOwner : TComponent);
Begin
  Inherited;
  isMultiThread := true; isLoaded := false;
  Left  := 0;   Top    := 8;
  Width := OptionsPanelWidth+300; Height := MinChartHeight;
  BevelInner := bvNone; BevelOuter := bvNone;
  FDragItemCursor := dcDragContact;
  InitPanels( aOwner );

  FSaveDialog := TSaveDialog.Create ( Self );
  with FSaveDialog do
  begin
    DefaultExt := '*.wav';
    Filter := 'Wave files (*.wav)|*.wav';
  end;
  // Drag&Drop operations
  DragMode   := dmManual;

  FHChart.OnDragOver_  := HandleDragOver;
  FSpeedBar.OnDragOver := HandleDragOver;
  FWaveBox.OnDragOver  := HandleDragOver;
  FGeneralBox.OnDragOver    := HandleDragOver;
  FLineModeGroup.OnDragOver := HandleDragOver;

  FHChart.OnDragDrop   := HandleDragDrop;
  FSpeedBar.OnDragDrop := HandleDragDrop;
  FWaveBox.OnDragDrop  := HandleDragDrop;
  FGeneralBox.OnDragDrop    := HandleDragDrop;
  FLineModeGroup.OnDragDrop := HandleDragDrop;

  FSpeedBar.OnEndDrag  := HandleEndDrag;
  FHChart.OnEndDrag    := HandleEndDrag;

  FHChart.OnStartDrag_ := HandleStartDrag;

  OnResize             := HandleOnResize;
  FHChart.onChange     := HChartOnChange;
  FCurrChart.onChange  := CurrChartOnChange;

  FLineModeGroup.OnClick := HandeleOnLineMode;

  {$ifdef Demo_DSP}
  FSaveBtn.OnClick    := HandleDemoVer;
  FPlayBtn.OnClick    := HandleDemoVer;
  FZoomYBtn.OnClick   := HandleDemoVer;
  FSystem.OnChange    := HandleDemoVer;
  {$Else}
  FSystem.OnChange    := SystemOnChange;
  FSaveBtn.OnClick    := HandleSaveWave;
  FPlayBtn.OnClick    := HandlePlayWave;
  FZoomYBtn.OnClick   := HandleZoomYBtn;
  {$endif}

  FChartLegend.OnClick:= HandleLegend;
  FOptionsBtn.OnClick := HandleOptionsBtn;
  FRepaintBtn.OnClick := HandleRepaint;
End;

Destructor TDSPPanel.Destroy;
Begin Inherited; End;

procedure TDSPPanel.InitPanels(aOwner : TComponent);
const
  LHeight : integer = 15;  // Label Height
  CHeight : integer = 21;  // Combo box Height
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
  FSpeedBar := TPanel.Create( Self );
  with FSpeedBar do
  begin
    Parent := Self;
    Left  := 1;   Top    := 1;
    Width := 575; Height := SpeedPanelHeight;
    Align := alTop; TabOrder := 2;
  end;
  FHChart := THChart.Create( Self );
  with FHChart do
  begin
    Parent := Self; Align := alLeft;
    Left  := 1;    Top    := 17;
    Width := 232;  Height := MinChartHeight-Top-SpeedPanelHeight;
    TabOrder := 0;
  end;
    FXYLabel := TLabel.Create ( Self );
    with FXYLabel do
    begin
      Parent:= FSpeedBar;
      Left     := 160;  Top := 1;
      AutoSize := true; Caption :='';
      {$ifnDef Demo_DSP}
      Caption  := 'Cursor:';
      {$endif}
    end;
    FXYValue := TLabel.Create ( Self );
    with FXYValue do
    begin
      Parent:= FSpeedBar;
      Left     := 210;  Top := 1;
      AutoSize := true; Caption  := '(0ps,0)';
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
    Width := OptionsPanelWidth; Height := OptionsPanelHeight;
    Align := alClient; TabOrder := 1;
  end;
//------------------------------------------------
  FWaveBox := TGroupBox.Create( Self );
  with FWaveBox do
  begin
    Parent := FOptionsPanel;
    Left   := 1; Top := 1; Height := 60;
    Align  := alTop; TabOrder:= 0;
    Caption := 'Waveform';
  end;
    FLabel21 := TLabel.Create( Self );
    with FLabel21 do
    begin
      Parent:= FWaveBox;
      Left     := 10;  Top := 15;
      AutoSize := true;//Height := 16;
      Caption  := 'Sampling Rate';
    end;
    FSMRate := TComboBox.Create( Self );
    with FSMRate do
    begin
      Parent:= FWaveBox;
      Left  := 10; Top    := 30;
      Width := 85; Height := CHeight;
      ItemHeight := 13; TabOrder := 0;
      Style := csDropDownList;
    end;
    FLabel22 := TLabel.Create( Self );
    with FLabel22 do
    begin
      Parent:= FWaveBox;
      Left     := 113;  Top := 15;
      AutoSize := true; //Height := 16;
      Caption  := 'Number of Bits';
    end;
    FRadio_Bit8 := TRadioButton.Create( Self );
    with FRadio_Bit8 do
    begin
      Parent:= FWaveBox;
      Left  := 115; Top    := 30;
      Width := 41 ; Height := 20;
      Caption := '8'; Checked := True;
      TabOrder := 1;  TabStop := True;
    end;
    FRadio_Bit16 := TRadioButton.Create( Self );
    with FRadio_Bit16 do
    begin
      Parent:= FWaveBox;
      Left  := 160; Top    := 30;
      Width := 41;  Height := 20;
      Caption := '16'; TabOrder := 2;
    end;
  Self.
//------------------------------------------------
  FGeneralBox := TGroupBox.Create( Self );
  with FGeneralBox do
  begin
    Parent := FOptionsPanel;
    Left := 1;    Top    := 57;
    Width := 254; Height := 100;
    Align := alTop;  Caption := 'General options';
    TabOrder := 1;
  end;
    FLabel2 := TLabel.Create( Self );
    with FLabel2 do
    begin
      Parent   := FGeneralBox;
      Left     := 10;   Top := 15;
      AutoSize := true;
      Caption  := 'Current Chart';
    end;
    FCurrChart := TComboBox.Create( Self );
    with FCurrChart do
    begin
      Parent:= FGeneralBox;
      Left  := 10;      Top     := FLabel2.Top+LHeight;
      Height:= CHeight; Width   := OptionsPanelWidth-20;
      ItemHeight := 13; TabOrder:= 0;
      Style := csDropDownList;
    end;
    FLabel3 := TLabel.Create( Self );
    with FLabel3 do
    begin
      Parent:= FGeneralBox;
      Left     := 10;   Top := FCurrChart.Top+CHeight+5;
      AutoSize := true;
      Caption  := 'System'
    end;
    FSystem := TComboBox.Create( Self );
    with FSystem do
    begin
      Parent:= FGeneralBox;
      Left  := 10;      Top   := FLabel3.Top+LHeight;
      Height:= CHeight; Width := OptionsPanelWidth-20;
      ItemHeight := 13;  TabOrder := 1;
    end;
//------------------------------------------------
  FLineModeGroup := TRadioGroup.Create( Self );
  with FLineModeGroup do
  begin
    Parent := FOptionsPanel;
    Left  := 1;   Top    := FGeneralBox.Top + FGeneralBox.Height;
    Width := 254; Height := 80;
    Align := alTop; //refresh; Align := alNone;
    Columns := 1; TabOrder := 3;
    Caption := 'Line Mode';
  end;
end;

end.
