unit uVHDLLinker;

interface

Uses
  Classes, SysUtils, uSystem,
  uVHDLCompiler, uVHDLViewer, uVHDLCompilerBase, uVHDLBase;

Type
  TVHDLLinker = class
  private
    FFile : TVHCFile;
    FCode : TMemoryStream;
    FData : TMemoryStream;
  public
    constructor Create(_File : TVHCFile);
    destructor  Destroy;                                                             override;
    procedure   Linking;
    procedure   SaveSignalInfo(PP : TObject);
    procedure   SaveExpressionInfo(PP : TObject);
    procedure   SaveProcessInfo(PP : TObject);
  end;

implementation

//////////////////// TVHDLLinker ////////////////////
constructor TVHDLLinker.Create(_File : TVHCFile);
begin
  inherited Create;
  FFile:=_File;
  FCode:=TMemoryStream.Create;
  Linking;
end;

destructor  TVHDLLinker.Destroy;
begin
  FCode.Free;
  inherited;
end;

procedure   TVHDLLinker.SaveSignalInfo(PP : TObject);
var P : TVHCSignal absolute PP;
begin
  FData.Write(P,SizeOf(P));
  if P=nil then exit;
  StrToStream(FData,P.Name);
  FData.Write(P.SubType.BitSize,SizeOf(Integer));
  FData.Write(P.MType,SizeOf(Integer));
end;

procedure   TVHDLLinker.SaveExpressionInfo(PP : TObject);
{var
  P : TVHCExpression absolute PP;
  I : integer;}
begin
{  for I:=0 to P.HideItems.Count-1 do
    begin
      PI:=P.HideItems.List[I];
      if PI.CType=vcFunction then
        Case TVHCFunction(PI).Oper of
          voArrayItem :
            begin
              TVHCFunctionINDEX(PI).
            end;
          voMOV
          voMOVAfter
          voCE
          voCNE
          voCG
          voCGE
          voCL
          voCLE
        end;
    end;}
end;

procedure   TVHDLLinker.SaveProcessInfo(PP : TObject);
var P : TVHCProcess absolute PP;
begin
  FData.Write(P,SizeOf(P));
  if P=nil then exit;
  P.CheckItemsByType(vcExpression,SaveExpressionInfo);
end;

procedure   TVHDLLinker.Linking;
  procedure aVarToData(L : TList);
  var
    I : integer;
//    S : TVHVariable;
  begin
    for I:=0 to L.Count-1 do
      begin
//        S:=L.List[I];
//        S.Addr:=FData.Count;
//        FData.Count:=FData.Count+TVHCType(S.VarType).ByteSize;
      end;
  end;
  procedure aLinkProcess(P : TVHProcess);
  var I : integer;
  begin
    aVarToData(P.Variables);
    for I:=0 to P.Commands.Count-1 do
      begin

      end;
  end;
  procedure aEntity(E : TVHCEntity);
  begin
    E.CheckItemsByType(vcSignal,SaveSignalInfo);
    SaveSignalInfo(nil);
  end;
  procedure aMain;
  var
    I : integer;
    P : TVHCBase;
  begin
    for I:=0 to FFile.Items.Count-1 do
    begin
      P:=FFile.Items.List[I];
      if P is TVHCEntity then aEntity(Pointer(P))
        else
//      if P is TVHCArch then aArch(Pointer(P));  
    end;
  end;
begin
  aMain;
end;

end.
