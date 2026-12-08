unit IntModelSupport;
// Обеспечивает выполнение моделей без загрузки их из DLL (для отладки в
// режиме, когда система HLCCAD загружается из DLL).

interface

uses
  Classes, IntTypes, SysUtils, SystemPlus;

type
  TIntSupport = class
    private
      FList: TList;
    public
      constructor Create;
      destructor  Destroy; override;
      procedure RegInt(aFileName, aFunName: string; aInit: TInit);
      function  GetIntModel(aFileName, aFunName: string):TInit;
  end;

const
  IntSupport: TIntSupport = nil;

implementation

type
  TDLL = class
    FileName, FunName: string;
    Init: TInit;
    constructor Create(aFileName, aFunName: string; aInit: TInit);
    function    Same(aFileName, aFunName: string):boolean;
  end;

function    TDLL.Same(aFileName, aFunName: string):boolean;
begin
  Result:=(StrIComp(PChar(aFileName), PChar(FileName))=0) and
          (StrIComp(PChar(aFunName), PChar(FunName))=0);
end;

constructor TDLL.Create(aFileName, aFunName: string; aInit: TInit);
begin
  inherited create;
  FileName:=ExpandFileName(aFileName);
  FunName:=aFunName;
  Init:=aInit;
end;

constructor TIntSupport.Create;
begin
  inherited;
  FList:=TList.Create;
end;

destructor  TIntSupport.Destroy;
begin
  FreeList(FList);
  inherited;
end;

procedure TIntSupport.RegInt(aFileName, aFunName: string; aInit: TInit);
begin
  FList.Add(TDLL.Create({Expand}ExtractFileName(aFileName), aFunName, aInit));
end;

function  TIntSupport.GetIntModel(aFileName, aFunName: string):TInit;
var i: integer;
begin
  Result:=nil;
  if not Assigned(Self) then exit;
  aFileName:=ExpandFileName(aFileName);
  for i:=0 to FList.Count-1 do
    if TDLL(FList[i]).Same(aFileName, aFunName) then
      begin
        Result:=TDLL(FList[i]).Init;
        exit;
      end;
end;

initialization
  IntSupport:=TIntSupport.Create;
  
finalization
  IntSupport.Free;

end.
