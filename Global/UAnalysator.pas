unit UAnalysator;

interface

Uses
  {$IFDEF Debug}MemoryWizard, {$ENDIF}
  Windows, Classes, SysUtils, {$IFDEF HLCCAD}UConsts,{$ENDIF} SystemPlus, ParserInterface;

Type
  TTextSystem = class({$IFDEF Debug}TBase{$ELSE}TInterfacedObject{$ENDIF}, IUnisanExternal)
  private
    FFactory   : IUnisanFactory;
    FAnalyzer  : IUnisanAnalyzer;
    FAutoStart : boolean;
    FStrs          : TStringList;      // Список найденных слов
    FCmds          : TList;            // Список найденных команд
    FConsts        : TList;            // Список найденных констант
//    FGetInt        : TCreateUnisanInstance;
    FLib           : integer;

    Function GetPoint : TPoint;
    Function GetPosX : integer;
    Function GetPosY : integer;
    Function GetCurrentFileName : string;
{    procedure AddWord(StrWord: PChar);
    procedure CheckEOF;}
  public
    property Position : TPoint  read GetPoint;
    property PosX : integer     read GetPosX;
    property PosY : integer     read GetPosY;
    property Column : integer   read GetPosX;
    property Line : integer     read GetPosY;
    property CurrentFileName : string read GetCurrentFileName;

    property Strs : TStringList read FStrs;
    property Cmds : TList       read FCmds;

    Procedure   Clear;
    Function    SeeLastStr : string;
    Function    LastStr : string;
    Function    AllText : string;
    Function    SeeLastCmd : integer;
    Function    LastCmd : integer;
    Function    SeeLastConst : integer;
    Function    LastConst : integer;

    Procedure   AddCommand(Command : integer);                                       virtual; stdcall;
    Procedure   AddString(StrWord : PChar);                                          virtual; stdcall;
    Procedure   AddConstant(Constant : integer);                                     virtual; stdcall;
    Procedure   ExecuteAction(I : integer);                                          virtual; stdcall;
    Function    SemanticPredicate(A : Integer) : Boolean;                            virtual; stdcall;
    Procedure   AddEOF;                                                              virtual; stdcall;
    procedure   Error(Code, Line, Column : Integer;
                      FileName, Param : PChar;
                      ErrID : Integer);                                              virtual; stdcall;
    Procedure   LetError(Message : string);
    Procedure   LetStdError(Code : integer; Param : PChar);
    Procedure   Terminate;

    // препроцессор
    // true  - поместить token в буфер
    // false - не помещать
    function  OnLexerToBuffer(var t : TTokenData) : boolean; virtual; stdcall;
    procedure OnBufferToParser(var t : TTokenData) ; virtual; stdcall;

    // вызываются лексером
    procedure OnLexerPushFile(file_name : pChar) ; virtual; stdcall;
    procedure OnLexerPopFile; virtual; stdcall;
    // вызывается для манипуляторов потока,
    // созданных IUnisanCharStream::Push[Back]Position
    procedure OnReloadPosition(line, column : integer; file_name : PChar); virtual; stdcall;

    // вызываются парсером
    procedure OnPopFile; virtual; stdcall;

    // построение дерева
    // Создание узла указанного типа. Описание констант -
    // типов узлов назодится в генерируемом файле с константами
    function CreateNode(node_type : integer) : pTreeNode; virtual; stdcall;
    // Определить поддеревья узла
    // nodes[0] - узел - корень
    // ndoes[1 ... cnt-1] - поддеревья
    function SetChildren(nodes : pTreeNode; cnt : integer) : pTreeNode; virtual; stdcall;
    // Добавить поддеревья к узлу
    // соответствует конструкции вида ~(root << node1 node2) в БНФ
    // nodes[0] - узел - корень
    // nodes[1 ... NodesCount-1] - поддеревья
    function AddChildren(nodes : pTreeNode; cnt : integer) : pTreeNode; virtual; stdcall;
    
    Procedure   AnalyseFromFile(const FileName : string);
    Procedure   AnalyseFromStr(const Text,FileName : string);
    Procedure   Analyse; virtual;

    Constructor Create(ArrFile : string; aAutoStart : boolean);
    Destructor  Destroy;                                                             override;
  End;

Const
  ertsNotSupport  = 1000;
  ertsUser        = 1001;

implementation

Type
  PInteger = ^Integer;
Const
  PLine   : PInteger = nil;
  PColumn : PInteger = nil;

//Procedure GetAnalyzerInterface(MS : IMessageSystem; Pre : IPreprocessor; ARRFileName : PChar; Analyzer : PAnalyzer); stdcall; external 'parser.dll' name 'GetAnalyzerInterface';
//Procedure FreeAnalyzerInterface(Analyzer : PAnalyzer); stdcall; external 'parser.dll' name 'FreeAnalyzerInterface';

/////////////////// TTextSystem ///////////////////////
Procedure   TTextSystem.Clear;
Begin
  FStrs.Clear;
  FCmds.Clear;
End;

Function    TTextSystem.LastCmd : integer;
Var I : integer;
Begin
  I:=FCmds.Count;
  if I>0 then Result:=Integer(FCmds.List[I-1]) else Result:=0;
  FCmds.Delete(I-1);
End;

Function    TTextSystem.SeeLastCmd : integer;
Var I : integer;
Begin
  I:=FCmds.Count;
  if I>0 then Result:=Integer(FCmds.List[I-1]) else Result:=0;
End;

Function    TTextSystem.LastConst : integer;
Var I : integer;
Begin
  I:=FConsts.Count;
  if I>0 then Result:=Integer(FConsts.List[I-1]) else Result:=0;
  FConsts.Delete(I-1);
End;

Function    TTextSystem.SeeLastConst : integer;
Var I : integer;
Begin
  I:=FConsts.Count;
  if I>0 then Result:=Integer(FConsts.List[I-1]) else Result:=0;
End;

Function    TTextSystem.LastStr : string;
Var I : integer;
Begin
  I:=FStrs.Count;
  if I>0 then
    Begin
      Result:=FStrs[I-1];
      FStrs.Delete(I-1);
    End
  else Result:='';
End;

Function    TTextSystem.AllText : string;
begin
  Result:=Strs.Text;
  Strs.Clear;
end;

Function    TTextSystem.SeeLastStr : string;
Var I : integer;
Begin
  I:=FStrs.Count;
  if I>0 then Result:=FStrs[I-1] else Result:='';
End;

Function  TTextSystem.GetPoint : TPoint;
Begin
  Result.X:=FAnalyzer.GetCurrentColumn;
  Result.Y:=FAnalyzer.GetCurrentLine;
End;

Function  TTextSystem.GetPosX : integer;
Begin
  Result:=FAnalyzer.GetCurrentColumn;
End;

Function  TTextSystem.GetPosY : integer;
Begin
  Result:=FAnalyzer.GetCurrentLine;
End;

Function  TTextSystem.GetCurrentFileName : string;
Begin
  Result:=FAnalyzer.GetCurrentFileName;
End;

Procedure TTextSystem.AddCommand(Command : integer);
Begin
End;

{Procedure TTextSystem.AddWord(StrWord : PChar);
Begin
  FStrs.Add(StrWord);
End;
}
Procedure TTextSystem.AddConstant(Constant : integer);
Begin
  FConsts.Add(Pointer(Constant));
End;

Procedure TTextSystem.ExecuteAction(I : integer);
Begin
End;

Function  TTextSystem.SemanticPredicate(A : Integer) : Boolean;
Begin
  Result:=True;
End;

{Procedure TTextSystem.CheckEOF;
Begin
End;
}
Procedure TTextSystem.Error(Code, Line, Column : Integer; FileName, Param : PChar; ErrID : Integer);
Begin
End;

Procedure   TTextSystem.LetError(Message : string);
Begin
  Error(ertsUser,Line,Column,'',PChar(Message),0);
End;

Procedure   TTextSystem.LetStdError(Code : integer; Param : PChar);
begin
  Error(Code,Line,Column,'',Param,0);
end;

Procedure   TTextSystem.Terminate;
Begin
  FAnalyzer.Terminate;
End;

Procedure TTextSystem.AnalyseFromFile(const FileName : string);
var cs : IUnisanCharStream;
Begin
  FAnalyzer.GetCharStream(@cs);
  cs.IncludeFile(PChar(FileName));
//  FAnalyzer.CharStream.IncludeFile(PChar(FileName));
  if FAutoStart then Analyse;
End;

Procedure TTextSystem.AnalyseFromStr(const Text,FileName : string);
var cs : IUnisanCharStream;
Begin
  FAnalyzer.GetCharStream(@cs);
  cs.IncludeText(PChar(Text),Length(Text),True);
//  FAnalyzer.CharStream.IncludeText(PChar(Text),Length(Text),True);
  if FAutoStart then Analyse;
End;

Procedure   TTextSystem.Analyse;
Begin
  FAnalyzer.Run;
  FAnalyzer.Reset;
End;

Constructor TTextSystem.Create(ArrFile : string; aAutoStart : boolean);
var
  CreateUnisanInstance : TCreateUnisanInstance; 
Begin
  Inherited Create;
  FLib:=LoadLibrary(PChar(ExtractFilePath(ParamStr(0))+'\parser.dll'));
  if FLib=0 then Abort;
  @CreateUnisanInstance:=GetProcAddress(FLib,'CreateUnisanInstance');
  if @CreateUnisanInstance=nil then Abort;

  CreateUnisanInstance(@FFactory);
  if not FFactory.CreateAnalyzer(Self,@FAnalyzer) then Abort;

  FStrs:=TStringList.Create;
  FCmds:=TList.Create;
  FConsts:=TList.Create;

  FAnalyzer.LoadFromFile(PChar(ArrFile));

  FAutoStart:=aAutoStart;
End;

Destructor  TTextSystem.Destroy;
Begin
  FAnalyzer:=nil;
  FFactory:=nil;
  try if FLib<>0 then FreeLibrary(FLib);
  except End;
  FStrs.Free;
  FCmds.Free;
  FConsts.Free;
  Inherited;
End;

function TTextSystem.AddChildren(nodes: pTreeNode;
  cnt: integer): pTreeNode;
begin
  result:=nil;
end;

procedure TTextSystem.AddEOF;
begin
end;

procedure TTextSystem.AddString(StrWord: PChar);
begin
end;

function TTextSystem.CreateNode(node_type: integer): pTreeNode;
begin
  Result := nil;
end;

procedure TTextSystem.OnBufferToParser(var t: TTokenData);
begin
end;

procedure TTextSystem.OnLexerPopFile;
begin
end;

procedure TTextSystem.OnLexerPushFile(file_name: pChar);
begin
end;

function TTextSystem.OnLexerToBuffer(var t: TTokenData): boolean;
begin
  result:=true;
end;

procedure TTextSystem.OnPopFile;
begin
end;

procedure TTextSystem.OnReloadPosition(line, column: integer;
  file_name: PChar);
begin
end;

function TTextSystem.SetChildren(nodes: pTreeNode;
  cnt: integer): pTreeNode;
begin
  Result := nil;
end;

End.
