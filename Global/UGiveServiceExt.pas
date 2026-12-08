unit UGiveServiceExt;

interface

Uses
  Classes, SysUtils,
  SystemPlus, UFormCascade, IntTypesExt,
  uStrs;

Type
  THLCCADExt = class(TBaseInterfaced, ISystemControl, IVHDLParams)
  protected
     fValues : TStrings;
  public
    procedure   sysctrlRegisterWindow(var FI : IFormControl); stdcall;
    procedure   sysctrlUnRegisterWindow(var FI : IFormControl); stdcall;

    function  GetValue(ValueName : PChar) : PChar; stdcall;
    procedure SetValue(ValueName,Value : PChar); stdcall;
    procedure AddVHDLFile(FileName : PChar); stdcall;

    destructor Destroy; override;
  end;

implementation

uses
  uVHDLBuilder;

procedure THLCCADExt.AddVHDLFile(FileName: PChar);
var
  S : TStringList;
begin
  try
    if VHDLBuilderForm=nil then exit;
    if VHDLBuilderForm.Projects=nil then exit;
    S:=TStringList.Create;
    try
      S.LoadFromFile(FileName);
      VHDLBuilderForm.Projects.AddDescribe(nil,ChangeFileExt(ExtractFileName(FileName),''),FileName,0,S);
    finally
      S.Free;
    end;
  except
  end;
end;

destructor THLCCADExt.Destroy;
begin
  inherited;
  fValues.Free;
end;

function THLCCADExt.GetValue(ValueName: PChar): PChar;
begin
  Result:=nil;
  if fValues=nil then exit;
  Result:=StoreString(fValues.Values[ValueName]);
end;

procedure THLCCADExt.SetValue(ValueName, Value: PChar);
begin
  if fValues=nil then fValues:=TStringList.Create;
  fValues.Values[ValueName]:=Value;
end;

Procedure   THLCCADExt.sysctrlRegisterWindow(var FI : IFormControl);
begin
  RegisterIForm(FI);
end;

Procedure   THLCCADExt.sysctrlUnRegisterWindow(var FI : IFormControl);
begin
  UnRegisterForm(FI);
end;

end.
