library BJComps;

uses
  SysUtils,
  Forms,
  Classes,
  Viewer in 'Viewer.pas' {FormViewer},
  BaseExtModel,
  SystemPlus,
  IntTypes,
  UModelPatterns in '..\..\Units\UModelPatterns.pas',
  uComExt in '..\..\UnitsPlus\uComExt.pas';

{$R *.RES}
/////////////////////////// TBJCards //////////////////////////////////
// Устройство хранит колоду карт, может тасовать и выдавать их по очереди
// Device keeps cards, can do exchange and give their by turns
Type
  TBJCards = class(TBaseModel)
    // Указатели на контакты устройства
    PGetCard,PRnd,PCard,PGetAddr1,PGetAddr2,PReadMem,PWriteMem,PReady,PLoad : pointer;
    // Значения входов
    // Values of inputs
    VGetCard,VRnd,VGetAddr1,VGetAddr2,VReadMem,VWriteMem,VLoad : PChar;

    // Колода карт
    // Cards
    Cards  : array[0..51] of byte;
    // Номер текущей карты
    // Number of current card
    CC     : integer;
    // Переменные для реализации тасования
    // Variable for realization exchange
    A1,A2,V1,V2 : integer;

    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart;                                                           override;
    Procedure   OnChanged;                                                           override;
  End;

Constructor TBJCards.Create(aHLCCAD: IHLCCAD; aAction : integer);
var
  I : integer;
  S : TStringList;
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  // Найдём все входы по имени
  // Find all pins by name
  if Not FindContacts([@PGetCard,@PRnd,@PGetAddr1,@PGetAddr2,@PReadMem,@PWriteMem,@PLoad],['GetCard','Rnd','GetCard','GetAddr2','ReadMem','WriteMem','Load'],mtIN) then Exit;
  // Найдём все выходы по имени
  // Find all output by name
  if Not FindContacts([@PCard,@PReady],['Card','Ready'],mtOUT) then Exit;
  // Проверим размерность контактов
  // Check dimensionality of contacts
  if Not CheckDimensions([PGetCard,PRnd,PCard,PGetCard,PGetAddr2,PReadMem,PWriteMem,PReady,PLoad],[1,5,6,1,1,1,1,1,1]) then Exit;
  // Получим указатели на значения входов
  // Get pointers on values of inputs
  VGetCard :=HLCCAD.GetContactValue(PGetCard);
  VRnd     :=HLCCAD.GetContactValue(PRnd);
  VGetAddr1:=HLCCAD.GetContactValue(PGetAddr1);
  VGetAddr2:=HLCCAD.GetContactValue(PGetAddr2);
  VReadMem :=HLCCAD.GetContactValue(PReadMem);
  VWriteMem:=HLCCAD.GetContactValue(PWriteMem);
  VLoad    :=HLCCAD.GetContactValue(PLoad);

  Name:='BJCards';

  // Проинициализируем колоду карт
  // Init cards
  For I:=0 to 51 do
    begin
      CC:=I mod 13;
      if CC<9 then Inc(CC,2)
        else Inc(CC,3);
      Cards[I]:=((I div 13) shl 4) or CC;
    end;
  // Перетасуем
  // Exchange
  For I:=0 to 1000 do
    begin
      A1:=Random(52);
      A2:=Random(52);
      CC:=Cards[A1]; Cards[A1]:=Cards[A2]; Cards[A2]:=CC;
    end;
  // Сохраним порядок карт в виде файла прошивки
  // Save order of cards in the manner of file of lace trim
  try
    S:=TStringList.Create;
    try
      S.Add('$DD 6');
      S.Add('$DN 10');
      For I:=0 to 31 do
        S.Add(IntToStr(Cards[I]));
      S.SaveToFile(ExtractFilePath(HLCCAD.GetProjectPath)+'Cards1.mem');
      S.Clear;
      S.Add('$DD 6');
      S.Add('$DN 10');
      For I:=32 to 51 do
        S.Add(IntToStr(Cards[I]));
      S.SaveToFile(ExtractFilePath(HLCCAD.GetProjectPath)+'Cards2.mem');
    finally
      S.Free;
    end;
  except
  end;
End;

// Инициализация устройства
Procedure   TBJCards.AutoStart;
begin
  // Установим во время 0 значение выходов
  // Install during 0 values of output
  HLCCAD.SetContactValue(PCard    ,'000000');
  if VLoad='1' then HLCCAD.SetContactValue(PReady   ,'0')
    else HLCCAD.SetContactValue(PReady   ,'1')
end;

// Обработчик изменений на контактах
// Handler of changing on contacts
Procedure   TBJCards.OnChanged;
Begin
  // Если нужно выдать карту
  // If needed to give card
  if VGetCard='1' then
    begin
      // Установим значение на выход
      // Set Value on output
      HLCCAD.SetContactValue(PCard,PChar(IntToBinStr(Cards[CC],6)));
      // Изменим номер текущей карты
      // Change current card number
      Inc(CC); if CC>51 then CC:=0;
    end else
  // Если нужно запомнить 1 адрес
  // If needed to remember 1 address
  if VGetAddr1='1' then
    begin
      // Запоминаем
      // Remember
      A1:=PBinStrToInt(PRnd);
      if A1>51 then A1:=0;
    end else
  // Если нужно запомнить 2 адрес
  // If needed to remember 2 addresses
  if VGetAddr2='1' then
    begin
      // Запоминаем
      // Remember
      A2:=PBinStrToInt(PRnd);
      if A2>51 then A1:=51;
    end else
  // Если нужно прочитать данные
  // If needed to read data
  if VReadMem='1' then
    begin
      // Читаем
      // Read
      V1:=Cards[A1]; V2:=Cards[A2];
    end else
  // Если нужно записать данные
  // If needed to write data
  if VWriteMem='1' then
    begin
      // Записываем
      // Write
      Cards[A1]:=V2; Cards[A2]:=V1;
    end;
End;

Function BJCards_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  // Создать модель устройства
  // To create device model
  Result:=TBJCards.Create(HLCCAD^,Action).PSelf;
End;

/////////////////////////// TBJControl //////////////////////////////////
Type
  TBJControl = class(TBaseModel)
    PReset,PInitOut,PpGet,PpPass,PcGet,PClk,PNewRnd,PGetAddr1,PGetAddr2,PStart,PcPass,PReadM,PWriteM,PGetKey,PGetCard,PPutCardC,PPutCardP,PCheckResult,PSelect : pointer;
    VpGet,VpPass,VcGet,VClk,VNewRnd,VGetAddr1,VGetAddr2,VStart,VcPass : PChar;
    State : integer;
    Mem : IMemory;
    LastClk : char;
    MStart,MPGet,MPPass : boolean;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart; override;
    Procedure   OnChanged; override;
    procedure AfterCreate; override;
    Procedure OnDestroy; override;
  End;

Constructor TBJControl.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if Not FindContacts([@PReset,@PpGet,@PpPass,@PcGet,@PClk,@PStart,@PcPass],['Reset','pGet','pPass','cGet','Clk','Start','cPass'],mtIN) then Exit;
  if Not FindContacts([@PReadM,@PWriteM,@PGetKey,@PGetCard,@PPutCardC,@PPutCardP,@PCheckResult,@PInitOut,@PNewRnd,@PGetAddr1,@PGetAddr2,@PSelect],['ReadM','WriteM','GetKey','GetCard','PutCardC','PutCardP','CheckResult','InitOut','NewRnd','GetAddr1','GetAddr2','Sel'],mtOUT) then Exit;
  if Not CheckDimensions([PReset,PpGet,PpPass,PcGet,PClk,PNewRnd,PGetAddr1,PGetAddr2,PStart,PcPass,PReadM,PWriteM,PGetKey,PGetCard,PPutCardC,PPutCardP,PCheckResult,PInitOut,PSelect],[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]) then Exit;
  VpGet       :=HLCCAD.GetContactValue(PpGet);
  VpPass      :=HLCCAD.GetContactValue(PpPass);
  VcGet       :=HLCCAD.GetContactValue(PcGet);
  VClk        :=HLCCAD.GetContactValue(PClk);
  VNewRnd     :=HLCCAD.GetContactValue(PNewRnd);
  VGetAddr1   :=HLCCAD.GetContactValue(PGetAddr1);
  VGetAddr2   :=HLCCAD.GetContactValue(PGetAddr2);
  VStart      :=HLCCAD.GetContactValue(PStart);
  VcPass      :=HLCCAD.GetContactValue(PcPass);
  Name:='BJControl';
  State:=15;
  LastClk:='0';
End;

procedure   TBJControl.AfterCreate;
begin
  inherited;
  HLCCAD.MemNew('Stat',32,0,32,atRegister+atRead+atWrite,Mem);
end;

procedure TBJControl.OnDestroy;
begin
  inherited;
  Mem:=nil;
end;

Procedure   TBJControl.AutoStart;
begin
  if Mem<>nil then Mem.WriteBits(0,32,@State);
  HLCCAD.SetContactValue(PReadM      ,'0');
  HLCCAD.SetContactValue(PWriteM     ,'0');
  HLCCAD.SetContactValue(PGetKey     ,'0');
  HLCCAD.SetContactValue(PGetCard    ,'0');
  HLCCAD.SetContactValue(PPutCardC   ,'0');
  HLCCAD.SetContactValue(PPutCardP   ,'0');
  HLCCAD.SetContactValue(PGetAddr1   ,'0');
  HLCCAD.SetContactValue(PGetAddr2   ,'0');
  HLCCAD.SetContactValue(PNewRnd     ,'0');
  HLCCAD.SetContactValue(PInitOut    ,'0');
  HLCCAD.SetContactValue(PCheckResult,'0');
  HLCCAD.SetContactValue(PReset      ,'0');
end;

Procedure   TBJControl.OnChanged;
begin
  MStart:=MStart or (VStart='1'); MPGet:=MPGet or (VPGet='1'); MPPass:=MPPass or (VPPass='1');
  if (VClk='0') and (VClk<>LastClk) then
    begin
      Inc(State);
      if State>15 then State:=0;
      Case State of
        6  : if Not MStart then State:=0;
        12 : if MPGet then State:=9
               else
             if Not MPPass then State:=11;
        14 : if VcGet='1' then State:=12;
        15 : State:=0;
      end;
      MStart:=False; MPGet:=False; MPPass:=False;
      AutoStart;
    end
  else
  if (VClk='1') and (VClk<>LastClk) then
    begin
      Case State of
        0       : HLCCAD.SetContactValue(PNewRnd  ,'1');
        1       : begin
                    HLCCAD.SetContactValue(PNewRnd  ,'1');
                    HLCCAD.SetContactValue(PGetAddr1,'1');
                  end;
        2       : HLCCAD.SetContactValue(PGetAddr2,'1');
        3       : HLCCAD.SetContactValue(PReadM   ,'1');
        4       : HLCCAD.SetContactValue(PWriteM  ,'1');
        5       : HLCCAD.SetContactValue(PGetKey  ,'1');

        6       : HLCCAD.SetContactValue(PInitOut ,'1');
        7       : HLCCAD.SetContactValue(PGetCard ,'1');
        8       : HLCCAD.SetContactValue(PPutCardP,'1');
        9       : HLCCAD.SetContactValue(PGetCard ,'1');
        10      : HLCCAD.SetContactValue(PPutCardP,'1');

        11      : HLCCAD.SetContactValue(PGetKey  ,'1');
        12      : HLCCAD.SetContactValue(PGetCard ,'1');
        13      : HLCCAD.SetContactValue(PPutCardC,'1');
        14      : HLCCAD.SetContactValue(PCheckResult,'1');
        15      : HLCCAD.SetContactValue(PReset   ,'1');
      end;
    end;
  if (State<8) then HLCCAD.SetContactValue(PSelect,'1')
    else HLCCAD.SetContactValue(PSelect,'0');
  LastClk:=VClk^;
  if Mem<>nil then Mem.WriteBits(0,32,@State);
End;

Function BJControl_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TBJControl.Create(HLCCAD^,Action).PSelf;
End;

/////////////////////////// TBJComputer //////////////////////////////////
Type
  TBJComputer = class(TBaseModel)
    PRead,PRst,PCard,PGet,PPass,POver,PBonus : pointer;
    VRead,VRst,VCard : PChar;

    Bonus : integer;
    Tuz   : boolean;

    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart;                                                           override;
    Procedure   OnChanged;                                                           override;
  End;

Constructor TBJComputer.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if Not FindContacts([@PRead,@PRst,@PCard],['Read','Rst','Card'],mtIN) then Exit;
  if Not FindContacts([@PGet,@PPass,@POver,@PBonus],['Get','Pass','Over','Bonus'],mtOUT) then Exit;
  if Not CheckDimensions([PRead,PRst,PCard,PGet,PPass,POver,PBonus],[1,1,6,1,1,1,6]) then Exit;
  VRead :=HLCCAD.GetContactValue(PRead);
  VRst  :=HLCCAD.GetContactValue(PRst);
  VCard :=HLCCAD.GetContactValue(PCard);
  Name:='BJComputer';

End;

Procedure   TBJComputer.AutoStart;
begin
  HLCCAD.SetContactValue(PGet  ,'0');
  HLCCAD.SetContactValue(PPass ,'0');
  HLCCAD.SetContactValue(POver ,'0');
  HLCCAD.SetContactValue(PBonus,'000000');
end;

Procedure   TBJComputer.OnChanged;
var
  I : integer;
  Procedure aSetOut(P : pointer; V : boolean);
  begin
    if V then HLCCAD.SetContactValue(P,'1')
      else HLCCAD.SetContactValue(P,'0');
  end;
Begin
  if VRst='1' then
    begin
      Bonus:=0; Tuz:=False;
    end
  else
    if VRead='1' then
      begin
        I:=PBinStrToInt(VCard) and $F;
        Tuz:=(I=15) or Tuz;
        // Card -> Bonus
        Case I of
          2 ..10  : ;
          12..14  : I:=I-10;
          15      : I:=11;
          else I:=0;
        end;
        Inc(Bonus,I);
      end;
  I:=Bonus; if (I>21) and Tuz then Dec(I,10);
  aSetOut(PGet ,I<18);
  aSetOut(PPass,I<22);
  aSetOut(POver,I>21);
  HLCCAD.SetContactValue(PBonus,PChar(IntToBinStr(I,6)));
End;

Function BJComputer_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TBJComputer.Create(HLCCAD^,Action).PSelf;
End;

Type
  TBJViewer = class(TBaseFormModel)
    PPWin,PCWin,PPSum,PCSum,PRst,PCard,PWho,PAdd,PRate,PBonus,PShow,PInput,PGet,PPass,PInsCoin,PNext,PInc,PDec : pointer;
    VPWin,VCWin,VPSum,VCSum,VRst,VCard,VWho,VAdd,VRate,VBonus,VShow,VInput : PChar;
    Form  : TFormViewer;
    LRst  : char;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart;                                                           override;
    Procedure   AfterCreate;                                                         override;
    Procedure   OnChanged;                                                           override;
  End;

/////////////////////////// TBJViewer //////////////////////////////////
Constructor TBJViewer.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if Not FindContacts([@PPWin,@PCWin,@PPSum,@PCSum,@PRst,@PCard,@PWho,@PAdd,@PRate,@PBonus,@PShow,@PInput],['PWin','CWin','PSum','CSum','Rst','Card','Who','Add','Rate','Bonus','Show','Input'],mtIN) then Exit;
  if Not FindContacts([@PGet,@PPass,@PInsCoin,@PNext,@PInc,@PDec],['Get','Pass','InsCoin','Next','Inc','Dec'],mtOUT) then Exit;
  if Not CheckDimensions([PPWin,PCWin,PPSum,PCSum,PRst,PCard,PWho,PAdd,PRate,PBonus,PShow,PInput,PGet,PPass,PInsCoin,PNext,PInc,PDec],[1,1,6,6,1,6,1,1,16,16,1,1,1,1,1,1,1,1]) then Exit;
  VRst    :=HLCCAD.GetContactValue(PRst);
  VCard   :=HLCCAD.GetContactValue(PCard);
  VWho    :=HLCCAD.GetContactValue(PWho);
  VAdd    :=HLCCAD.GetContactValue(PAdd);
  VRate   :=HLCCAD.GetContactValue(PRate);
  VBonus  :=HLCCAD.GetContactValue(PBonus);
  VShow   :=HLCCAD.GetContactValue(PShow);
  VInput  :=HLCCAD.GetContactValue(PInput);
  VCSum   :=HLCCAD.GetContactValue(PCSum);
  VPSum   :=HLCCAD.GetContactValue(PPSum);
  VPWin   :=HLCCAD.GetContactValue(PPWin);
  VCWin   :=HLCCAD.GetContactValue(PCWin);
  Name:='BJViewer';
End;

Procedure   TBJViewer.AutoStart;
begin
  Inherited;
  HLCCAD.SetContactValue(PGet    ,'0');
  HLCCAD.SetContactValue(PPass   ,'0');
  HLCCAD.SetContactValue(PInsCoin,'0');
  HLCCAD.SetContactValue(PNext   ,'0');
  HLCCAD.SetContactValue(PInc    ,'0');
  HLCCAD.SetContactValue(PDec    ,'0');
end;

Procedure   TBJViewer.AfterCreate;
Begin
  Form:=TFormViewer.Create(Application);
  Form.Reset; Form.Show; Form.Update;
  FForm:=Form;
  Inherited;
End;

Procedure   TBJViewer.OnChanged;
var S : string;
Begin
  if Not Assigned(Form) then Exit;
  Form.Lock:=True;
  try
    if VInput^='1' then // Check buttons
      begin
        S:='0';
        S[1]:=Form.Buttons[0];
        HLCCAD.SetContactValue(PGet,PChar(S));
        S[1]:=Form.Buttons[1];
        HLCCAD.SetContactValue(PPass,PChar(S));
        S[1]:=Form.Buttons[2];
        HLCCAD.SetContactValue(PNext,PChar(S));
        S[1]:=Form.Buttons[3];
        HLCCAD.SetContactValue(PInc,PChar(S));
        S[1]:=Form.Buttons[4];
        HLCCAD.SetContactValue(PDec,PChar(S));
        S[1]:=Form.Buttons[5];
        HLCCAD.SetContactValue(PInsCoin,PChar(S));
        FillChar(Form.Buttons,SizeOf(Form.Buttons),'0');
      end
    else AutoStart;
    if VRst='1' then
      begin
        if LRst<>VRst then Form.Reset;
      end
    else
      begin
        Form.ShowAll:=VShow='1';
        if Form.ShowAll then
          begin
            Form.PWin   :=VPWin='1';
            Form.CWin   :=VCWin='1';
          end;
        Form.Bonus :=PBinStrToInt(VBonus);
        Form.Rate  :=PBinStrToInt(VRate);
        Form.PSum  :=PBinStrToInt(VPSum);
        Form.CSum  :=PBinStrToInt(VCSum);
        if (VRst='1') and (LRst<>VRst) then Form.Reset;
        if VAdd='1' then
          if Form.PushCard(VWho^='0',PBinStrToInt(VCard)) then
            HLCCAD.ErrorMsg(erDebugError,PChar('Duplicates card ('+IntToStr(PBinStrToInt(VCard))+')'));
      end;
    LRst:=VRst^;
  finally
    Form.Lock:=False;
  end;
  Form.Draw;
End;

Function BJViewer_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TBJViewer.Create(HLCCAD^,Action).PSelf;
End;

//////////////////// TBJBank ////////////////////
Type
  TBJBank = class(TBaseModel)
    PSelect,PInsCoin,PIncRate,PDecRate,PClk,PCWin,PPWin,PCheckResult,PBonus,PRate,PEmpty : pointer;
    VSelect,VInsCoin,VIncRate,VDecRate,VClk,VCWin,VPWin,VCheckResult : PChar;
    Bonus,Rate : integer;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart; override;
    Procedure   OnChanged; override;
  End;

Constructor TBJBank.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if Not FindContacts([@PSelect,@PInsCoin,@PIncRate,@PDecRate,@PClk,@PPWin,@PCWin,@PCheckResult],['Sel','InsCoin','IncRate','DecRate','Clk','PWin','CWin','CheckResult'],mtIN) then Exit;
  if Not FindContacts([@PBonus,@PRate,@PEmpty],['Bonus','Rate','Empty'],mtOUT) then Exit;
  if Not CheckDimensions([PSelect,PInsCoin,PIncRate,PDecRate,PClk,PCWin,PPWin,PCheckResult,PBonus,PRate,PEmpty],[1,1,1,1,1,1,1,1,16,16,1]) then Exit;
  VInsCoin    :=HLCCAD.GetContactValue(PInsCoin);
  VIncRate    :=HLCCAD.GetContactValue(PIncRate);
  VDecRate    :=HLCCAD.GetContactValue(PDecRate);
  VClk        :=HLCCAD.GetContactValue(PClk);
  VPWin       :=HLCCAD.GetContactValue(PPWin);
  VCWin       :=HLCCAD.GetContactValue(PCWin);
  VSelect     :=HLCCAD.GetContactValue(PSelect);
  VCheckResult:=HLCCAD.GetContactValue(PCheckResult);
  Name:='BJBank';
End;

Procedure   TBJBank.AutoStart;
Begin
  HLCCAD.SetContactValue(PBonus      ,'0000000000000000');
  HLCCAD.SetContactValue(PRate       ,'0000000000000000');
  HLCCAD.SetContactValue(PEmpty      ,'0');
  Bonus:=0;
  Rate:=0;
End;

Procedure   TBJBank.OnChanged;
Begin
  if VInsCoin='1' then Inc(Bonus,10);
  if (VClk='1') and (VSelect='1') then
    begin
      if VIncRate='1' then Inc(Rate,1);
      if VDecRate='1' then if Rate>0 then Dec(Rate,1);
    end
  else
    if VCheckResult='1' then
      if VPWin='1' then Inc(Bonus,Rate)
        else
      if VCWin='1' then Dec(Bonus,Rate);
  if Rate>Bonus then Rate:=0;
  HLCCAD.SetContactValue(PBonus      ,PChar(IntToBinStr(Bonus,16)));
  HLCCAD.SetContactValue(PRate       ,PChar(IntToBinStr(Rate,16)));
  if (Rate=0) then HLCCAD.SetContactValue(PEmpty,'0')
    else HLCCAD.SetContactValue(PEmpty,'1');
End;

Function BJBank_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TBJBank.Create(HLCCAD^,Action).PSelf;
End;

/////////////////////////// TBJChecker //////////////////////////////////
Type
  TBJChecker = class(TBaseModel)
    PPlayer,PComputer,PPOver,PCOver,PPWin,PCWin : pointer;
    VPlayer,VComputer,VPOver,VCOver : PChar;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart; override;
    Procedure   OnChanged; override;
  End;

Constructor TBJChecker.Create(aHLCCAD: IHLCCAD; aAction : integer);
begin
  inherited Create(aHLCCAD, 0, flOnChange);
  if Not FindContacts([@PPlayer,@PComputer,@PPOver,@PCOver],['Player','Computer','POver','COver'],mtIN) then Exit;
  if Not FindContacts([@PpWin,@PcWin],['pWin','cWin'],mtOUT) then Exit;
  if Not CheckDimensions([PPlayer,PComputer,PPOver,PCOver,PPWin,PCWin],[6,6,1,1,1,1]) then Exit;
  VPlayer  :=HLCCAD.GetContactValue(PPlayer);
  VComputer:=HLCCAD.GetContactValue(PComputer);
  VPOver   :=HLCCAD.GetContactValue(PPOver);
  VCOver   :=HLCCAD.GetContactValue(PCOver);
  Name:='BJChecker';
end;

Procedure   TBJChecker.AutoStart;
begin
  HLCCAD.SetContactValue(PPWin     ,'0');
  HLCCAD.SetContactValue(PCWin     ,'0');
end;

Procedure   TBJChecker.OnChanged;
var
  F : boolean;
  S : string;
begin
  F:=PBinStrToInt(VComputer)>=PBinStrToInt(VPlayer);
  if (VCOver='0') and (F or (VPOver='1')) then S:='1' else S:='0';
  HLCCAD.SetContactValue(PCWin,PChar(S));
  if (VPOver='0') and (Not F or (VCOver='1')) then S:='1' else S:='0';
  HLCCAD.SetContactValue(PPWin,PChar(S));
end;

Function BJChecker_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
begin
  Result:=TBJChecker.Create(HLCCAD^,Action).PSelf;
end;

/////////////////////////// TBJSummer //////////////////////////////////
Type
  TBJSummer = class(TBaseModel)
    PGet,PCard,PRst,PBonus,POver : pointer;
    VGet,VCard,VRst : PChar;
    Bonus : integer;
    Tuz   : boolean;
    Constructor Create(aHLCCAD: IHLCCAD; aAction : integer);
    Procedure   AutoStart; override;
    Procedure   OnChanged; override;
  End;

Constructor TBJSummer.Create(aHLCCAD: IHLCCAD; aAction : integer);
Begin
  inherited Create(aHLCCAD, 0, flOnTime+flOnChange);
  if Not FindContacts([@PGet,@PCard,@PRst],['Get','Card','Rst'],mtIN) then Exit;
  if Not FindContacts([@PBonus,@POver],['Bonus','Over'],mtOUT) then Exit;
  if Not CheckDimensions([PGet,PCard,PRst,PBonus,POver],[1,6,1,6,1]) then Exit;
  VGet  :=HLCCAD.GetContactValue(PGet);
  VCard :=HLCCAD.GetContactValue(PCard);
  VRst  :=HLCCAD.GetContactValue(PRst);
  Name:='BJSummer';
End;

Procedure   TBJSummer.AutoStart;
Begin
  HLCCAD.SetContactValue(PBonus,'000000');
  HLCCAD.SetContactValue(POver ,'0');
  Bonus:=0;
  Tuz:=False;
End;

Procedure   TBJSummer.OnChanged;
var I : integer;
Begin
  if VRst='1' then begin Bonus:=0; Tuz:=False; AutoStart; end
    else
  if VGet='1' then
    begin
      I:=PBinStrToInt(VCard) and $F;
      Tuz:=(I=15) or Tuz;
      // Card -> Bonus
      Case I of
        2 ..10  : ;
        12..14  : I:=I-10;
        15      : I:=11;
        else I:=0;
      end;
      Inc(Bonus,I);
    end;
  I:=Bonus; if (I>21) and Tuz then Dec(I,10);
  if I>21 then
    HLCCAD.SetContactValue(POver ,'1')
  else
    HLCCAD.SetContactValue(POver ,'0');
  HLCCAD.SetContactValue(PBonus,PChar(IntToBinStr(I,6)));
End;

Function BJSummer_Init(HLCCAD: PHLCCAD; Action: integer):PModel; stdcall;
Begin
  Result:=TBJSummer.Create(HLCCAD^,Action).PSelf;
End;

Exports
  BJCards_Init, BJComputer_Init, BJViewer_Init, BJControl_Init, BJBank_Init, BJChecker_Init,
  BJSummer_Init;

end.
