unit DLLManager;

interface

uses
  Classes, Windows, SysUtils, SystemPlus, IntTypes, UCorpus, UScheme,
  UMessageWindow, GiveService, UConsts, CorpusModel, ModelingSession;

Type

{ Example: M.LoadDLL('standard.dll', 'and') }
  TVHDLSupport = class(TPublic)
    MemSize : integer;
    // Получить описание VHDL для устройства
    Function GetVHDLDescribe(ACorpus : TCorpus; AName : string) : TStringList;
    Function GetVHDLLibraryDescribe(ACorpus : TCorpus) : TStringList;
    Function GetVHDLName(ACorpus : TCorpus): string;
    Function GetVHDL(ACorpus : TCorpus; Var Name : string; Var LibDescribe,Describe : TStringList) : boolean;
    constructor Create;
    destructor  destroy; override;
  end;

implementation

uses
  EnvOptionsForm, MemoryExt;

constructor TVHDLSupport.Create;
begin
  CompileMode := cmVHDLBuild;
  inherited;
                                        
  if not assigned(Memorial) then memorial := TMemorial.create;
  Memorial.Attach{$IFDEF DInfo}(Self){$ENDIF};
  Options.VHDL_making := true;
end;

destructor  TVHDLSupport.destroy;
begin
  if Memorial.Links=1 then
    begin
      Memorial.Detach{$IFDEF DInfo}(Self){$ENDIF};
      Memorial := nil;
    end
  else
    Memorial.Detach{$IFDEF DInfo}(Self){$ENDIF};

  Options.VHDL_making:=false;
  inherited;
end;

Function TVHDLSupport.GetVHDLDescribe(ACorpus : TCorpus; AName : string) : TStringList;
var
  CModel: TDLLLinker;
begin
  CModel := CreateDLLLinker(ACorpus, nil, nil, 0);
  try
    if not CModel.Enabled then abort;
    CModel.MemSrc.Traced:=false;
    MemSize:=CModel.MemSize;
    Result:=TStringList.Create;
    try
      HLCCADInterfaceObj.VHDLList:=Result;
      HLCCADInterfaceObj.SetCorpus(CModel);
      CModel.Model.VHDLBuildDescribe;
    except
      Result.Free;
      raise;
    end;
  finally
    CModel.Free;
  end;
end;

Function TVHDLSupport.GetVHDLLibraryDescribe(ACorpus : TCorpus) : TStringList;
var
  CModel: TDLLLinker;
begin
  CModel:=TDLLLinker.Create(ACorpus, nil, nil, 0);
  try
    if not CModel.Enabled then abort;
    CModel.MemSrc.Traced:=false;
    Result:=TStringList.Create;
    try
      HLCCADInterfaceObj.VHDLList:=Result;
      HLCCADInterfaceObj.SetCorpus(CModel);
      CModel.Model.VHDLLibraryDescribe;
    except
      Result.Free;
      raise;
    end;
  finally
    CModel.Free;
  end;
end;

Function TVHDLSupport.GetVHDLName(ACorpus : TCorpus): string;
var
  CModel: TDLLLinker;
begin
  CModel:=TDLLLinker.Create(ACorpus, nil, nil, 0);
  try
    if not CModel.Enabled then abort;
    CModel.MemSrc.Traced:=false;
    HLCCADInterfaceObj.VHDLList:=nil;
    HLCCADInterfaceObj.SetCorpus(CModel);
    Result:=CModel.Model.VHDLGetName;
  finally
    CModel.Free;
  end;
end;

Function TVHDLSupport.GetVHDL(ACorpus : TCorpus; Var Name : string; Var LibDescribe,Describe : TStringList) : boolean;
var
  CModel: TDLLLinker;
begin
  try
    CModel:=TDLLLinker.Create(ACorpus, nil, nil, 0);
    try
      if not CModel.Enabled then abort;
      CModel.MemSrc.Traced:=false;
      HLCCADInterfaceObj.VHDLList:=nil;
      HLCCADInterfaceObj.SetCorpus(CModel);
      Name:=CModel.Model.VHDLGetName;

      if LibDescribe<>nil then
        begin
          LibDescribe.Clear;
          HLCCADInterfaceObj.VHDLList:=LibDescribe;
          CModel.Model.VHDLLibraryDescribe;
        end;
      if Describe<>nil then
        begin
          Describe.Clear;
          HLCCADInterfaceObj.VHDLList:=Describe;
          CModel.Model.VHDLBuildDescribe;
        end;

      Result:=True;
    finally
      CModel.Free;
    end;
  except
    Result:=False;
  end;
end;

end.
