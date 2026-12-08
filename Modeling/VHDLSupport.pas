unit VHDLSupport;

interface

uses
  constants, Classes, SystemPlus, SysUtils, Testes;

Type
  TTest = class(TPublic)
    Command: TTestCommand;
    Name, Value: string;
    Time: TTime;
    constructor Create(ACommand: TTestCommand; AName,AValue: string; ATime: TTime);
  end;

  // Анализ тестового файла
  // В Create передаётся имя тестового файла.
  // Метод Analyse начинает сканировать файл, попутно вызывая методы:
  //   SetValue  - Установить значение на контакт
  //     ( Name  - имя входа
  //       dTime - время от последнего события
  //       Value - значение в двоичной системе
  //     );
  //   TestValue - проверить значение на входе
  //     ( аналогично SetValue )
  // Примечание: значения устанавливаются только на входы схемы
  //             и толко они могут проверятся. Значения на контактах
  //             корпусов не тестируются и не устанавливаются
  TVHDLTestSupport = class(TAnalyseTestFile)
  private
    TestList: TList; // TTest
  protected
    procedure StartAnalyse; override;
    procedure FinishAnalyse; override;
    procedure Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime); override;

    Procedure SetValue(Name : string; dTime : TTime; Value : string);  Virtual; abstract;
    Procedure TestValue(Name : string; dTime : TTime; Value : string); Virtual; abstract;
  public
    destructor  destroy; override;
    constructor create(TestFile : string);
    constructor create_VHDLtest(TestFile : string);
  end;

  TVHDLTestSupportByName = class(TVHDLTestSupport)
    private
    protected
      Procedure FinishAnalyse; override;
    public
  end;

implementation

function TestSortCompare(Item1, Item2: Pointer): Integer;
var a,b: TTime;
begin
  a:=TTest(Item1).Time;
  b:=TTest(Item2).Time;
  if a>b then Result:=1 else
    if a<b then Result:=-1 else
      Result:=0;
end;

function TestSortCompareByName(Item1, Item2: Pointer): Integer;
Var
  T1 : TTest absolute Item1;
  T2 : TTest absolute Item2;
begin
  Result:=Integer(T1.Command)-Integer(T2.Command);
  if Result=0 then
    Begin
      Result:=CompareText(TTest(Item1).Name,TTest(Item2).Name);
      if Result=0 then Result:=TestSortCompare(Item1,Item2);
    End;
end;

{======================= TTest ========================================}

constructor TTest.Create(ACommand: TTestCommand; AName,AValue: string; ATime: TTime);
begin
  inherited Create;
  Command:=ACommand; Name:=AName; Value:=AValue; Time:=ATime;
  Attach{$IFDEF DInfo}(Self){$ENDIF};
end;

{======================= TVHDLTestSupport ==============================}

constructor TVHDLTestSupport.create_VHDLtest(TestFile : string);
begin
  Create(ChangeFileExt(TestFile, VHDLTestExtension));
end;

Constructor TVHDLTestSupport.Create(TestFile : string);
begin
  inherited Create(TestFile,'','','');
  TestList:=TList.Create;
end;

Destructor TVHDLTestSupport.Destroy;
begin
  FreePublicList(TestList{$IFDEF DInfo},Self{$ENDIF});
  inherited Destroy;
end;

procedure TVHDLTestSupport.Event(ACommand: TTestCommand; AName, AValue: string; ATime: TTime);
begin
  if ACommand in [tcSet, tcDiff] then
    TestList.Add(TTest.Create(ACommand, AName, AValue, ATime));
end;

procedure TVHDLTestSupport.StartAnalyse;
begin
  ClearPublicList(TestList{$IFDEF DInfo},Self{$ENDIF});
end;

procedure TVHDLTestSupport.FinishAnalyse;
var
  i: integer;
  t: TTest;
  l: TTime;
begin
  try
    l:=0;
    TestList.Sort(TestSortCompare);
    for i:=0 to TestList.Count-1 do
      begin
        t:=TTest(TestList[i]);
        with t do
          Case Command of
            tcSet: SetValue (Name ,Time-l, Value);
            tcDiff: TestValue(Name ,Time-l, Value);
          end;
        l:=t.Time;
      end;
  finally
    ClearPublicList(TestList{$IFDEF DInfo},Self{$ENDIF});
  end;
end;

//////////////////// TVHDLTestSupportByName ////////////////////
procedure TVHDLTestSupportByName.FinishAnalyse;
var
  i: integer;
  t: TTest;
begin
  try
    TestList.Sort(TestSortCompareByName);
    for i:=0 to TestList.Count-1 do
      begin
        t:=TTest(TestList[i]);
        with t do
          Case Command of
            tcSet: SetValue (Name ,Time, Value);
            tcDiff: TestValue(Name ,Time, Value);
          end;
      end;
  finally
    ClearPublicList(TestList{$IFDEF DInfo},Self{$ENDIF});
  end;
End;

end.
