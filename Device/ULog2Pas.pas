unit ULog2Pas;

interface

Uses
  Math,
  SysUtils, Classes, UCorpus, UMath, USystem, UAnalyseLog2Pas, ExtSoft,
  UExtDesigner, UConsts;

Type
  TLog2Pas = class
  private
    FDCC, FDprFileName, FProjectFileName : string;
    DPRText,DPRInt,DPRImp,DeviceList : TStringList;
    Procedure   AddHead;
    Procedure   AddTail;
    procedure   SetProjectFileName(s: string);
  public
    property DCC: string read FDCC;
    property ProjectFileName:string read FProjectFileName write SetProjectFileName;
    property DPRFileName:string read FDPRFileName;
    Constructor Create(aProjectFileName, aDCC : string);
    Destructor  Destroy; Override;
    // После Save только Free
    Procedure   Save;
    Procedure   Analyse(C : TCorpus; FileName : string);
  End;

implementation

Constructor TLog2Pas.Create(aProjectFileName, aDCC : string);
Begin
  Inherited Create;
  FDCC:=ADCC;
  ProjectFileName:=aProjectFileName;
  DPRText:=TStringList.Create;
  DPRInt:=TStringList.Create;
  DPRImp:=TStringList.Create;
  DeviceList:=TStringList.Create;
  AddHead;
End;

Destructor  TLog2Pas.Destroy;
Var S : string;
Begin
  try
    Save;
    S:=ExtractFilePath(DPRFileName);
    ExecSoft(DCC+' '+DPRFileName,S,swShowNormal,True,pcNormalPriority);
  except End;
  DPRText.Free;
  DPRInt.Free;
  DPRImp.Free;
  DeviceList.Free;
  Inherited;
End;

procedure   TLog2Pas.SetProjectFileName(s: string);
begin
  FProjectFileName:=s;
  FDprFileName:=ChangeFileExt(s,'.DPR');
end;

Procedure   TLog2Pas.AddHead;
Var S : string;
Begin
  S:=ChangeFileExt(ExtractFileName(Self.DPRFileName),'');
  DPRText.Add('{$F+}');
  DPRText.Add('{$IFDEF Unit}');
  DPRText.Add('Unit '+S+';');
  DPRText.Add('Interface');
  DPRText.Add('{$ELSE}');
  DPRText.Add('Library '+S+';');
  DPRText.Add('{$ENDIF}');
  DPRText.Add('');
  DPRText.Add('Uses');
  DPRText.Add('  SysUtils,');
  DPRText.Add('  Classes,');
  DPRText.Add('  BaseExtModel,');
  DPRText.Add('  IntTypes,');
  DPRText.Add('  SystemPlus,');
  DPRText.Add('  ModelLibrary;');
  DPRText.Add('');
End;

Procedure   TLog2Pas.AddTail;
Var
  I,Len : integer;
  S     : string;
Begin
  Len:=0;
  For I:=0 to DeviceList.Count-1 do Len:=Max(Len,Length(DeviceList[I]));
  if DeviceList.Count>0 then DPRText.Add('Type');
  DPRText.AddStrings(DPRInt);
  DPRText.Add('{$IFDEF Unit}');
  For I:=0 to DeviceList.Count-1 do
    DPRText.Add('  Function '+DeviceList[I]+'_Init(HLCCAD: IHLCCAD):IModel; stdcall;');
  DPRText.Add('');
  DPRText.Add('Implementation');
  DPRText.Add('{$ENDIF}');
  DPRText.Add('');
  DPRText.AddStrings(DPRImp);
  DPRText.Add('Exports');
  For I:=0 to DeviceList.Count-1 do Len:=Max(Len,Length(DeviceList[I]));
  Len:=Len+5;
  For I:=0 to DeviceList.Count-1 do
    Begin
      S:='  '+SetLenStr(DeviceList[I]+'_Init',Len,False)+' index '+IntToStr(I+1);
      if I=DeviceList.Count-1 then S:=S+';' else S:=S+',';
      DPRText.Add(S);
    End;
  DPRText.Add('');
  DPRText.Add('begin');
  DPRText.Add('end.');
End;

Procedure   TLog2Pas.Save;
Begin
  AddTail;
  DPRText.SaveToFile(DPRFileName);
End;

Procedure   TLog2Pas.Analyse(C : TCorpus; FileName : string);
Var
  Name  : string;
  Lines : TStringList;
Begin
  Name:=ChangeFileExt(ExtractFileName(FileName),'');
  DeviceList.Add(Name);
  Lines:=TStringList.Create;
  try
    Lines.LoadFromFile(FileName);
    Log2Pas(Name,Lines,DPRInt,DPRImp,C);
    C.ModelType[dmScheme]:=False;
    C.ModelType[dmDLL   ]:=True;
    C.Parameters[dpDllFileName]:=ChangeFileExt(ExtractFileName(DPRFileName),'.DLL');
    C.Parameters[dpDLLProcName]:=Name;
    C.Modified:=True;
    C.Save;
  finally
    Lines.Free;
  End;
End;

end.
