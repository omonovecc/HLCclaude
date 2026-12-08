// Создание корпуса устройства по описаниюf
unit UCorpusBuilder;

interface

Uses
  Windows, UConsts, UCorpus, USystem, SysUtils, Classes, UMath, Graphics,
  UExtDesigner, SystemPlus;

Type
  TContactType      = (ctOrdinary,ctInverse,ctFFront,ctBFront);
  TContactModelType = (ctIn,ctOut);
  TContactSide      = (csLeft,csRight);
  TDividerType      = (dtLeft,dtRight,dtTotal);

Type
  TCorpusBuilder = class
  private
    FLText,FRText,FTText : TStringList;
    FMaxDY    : integer;
    FDivider  : integer;
    FCorpus   : TCorpus;
  public
    property Corpus : TCorpus read FCorpus;

    Constructor Create;
    Destructor  Destroy; Override;

    Procedure   InitCorpus(ProjectName,Name : string);
    Procedure   AddContact(Caption,Name : string;
                         Dimension : integer;
                         MType : TContactModelType;
                         CType : TContactType;
                         Side : TContactSide;
                         dy : integer);
    Procedure   AddVerDivider;
    Procedure   AddHorDivider(T : TDividerType; dy : integer);
    Procedure   AddBlockName(T : TDividerType; dy : integer; Text : string);

    Procedure   SetDLL(FileName,Name : string; Delay : TTime);
    Procedure   SetROMContents(FileName : string);
    Procedure   SetAnnotate(FileName : string);
    Function    MakeCorpus : TCorpus;
  End;

implementation

Uses
  UMain, UCLConsts, UProjectInspector, UFontName;

Function    TCorpusBuilder.MakeCorpus : TCorpus;
Var
  I,dl,dr,di : integer;
  Size : TPoint;
  Procedure aSetText(List : TStringList; StartX,LengthX : integer);
  Var
    I : integer;
    T : TCorpusText;
  Begin
    For I:=0 to List.Count-1 do
      Begin
        T:=TCorpusText.Create(List[I],
          StartX+(LengthX-MainForm.Canvas.TextWidth(List[I])) div 2,
          2+Step*Integer(List.Objects[I]),FCorpus);
        try
          T.Style:=MainForm.Canvas.Font.Style;
          T.Size :=MainForm.Canvas.Font.Size;
          T.Color:=clBlack;
          FCorpus.FText.Add(T);
        except
          T.Free; raise;
        End;
      End;
  End;
Begin
  Result:=FCorpus;
  Size.Y:=FMaxDY*Step;
  dl:=FCorpus.GetSideWidth(drLeft);
  dr:=FCorpus.GetSideWidth(drRight);
  With MainForm.Canvas.Font do
    Begin
      Name :=fnCorpusText;
      Size :=Palette[clContactText].Size;
      Style:=Palette[clContactText].FontStyles;
    End;
  di:=0;
  For I:=0 to FTText.Count-1 do
    di:=Max(di,MainForm.Canvas.TextWidth(FTText[I]));
  Inc(di,Step2);

  Size.X:=Max(Step*4,dl+dr+di+Step);
  PointToGrid(Size,Step);
  FCorpus.Bounds:=Rect(0,0,Size.X,Size.Y);

  if FDivider>0 then FCorpus.LSide:=dl;
  if FDivider>1 then FCorpus.RSide:=dr;

  aSetText(FLText,0,dl);
  aSetText(FTText,dl,Size.X-dl-dr);
  aSetText(FRText,Size.X-dr,dr);
  FCorpus.Modified:=True;
  FCorpus.Save;
End;

Constructor TCorpusBuilder.Create;
Begin
  Inherited Create;
  FCorpus:=TCorpus.Create_;
  FLText:=TStringList.Create;
  FRText:=TStringList.Create;
  FTText:=TStringList.Create;
End;

Destructor  TCorpusBuilder.Destroy;
Begin
  FCorpus.Free;
  FLText.Free;
  FRText.Free;
  FTText.Free;
  Inherited;
End;

Procedure   TCorpusBuilder.InitCorpus(ProjectName,Name : string);
Begin
  FCorpus.Name:=Name;
  FCorpus.ProjectName:=ProjectName;
  if Not Assigned(FCorpus.Project) then
    raise Exception.Create('Error create project:'+ProjectName);
  FCorpus.Project.InsertDevice('',Name,FCorpus.FileName,'',FCorpus.Project);

  ProjectInspector.InsertDevice('',Name,SetExt(FCorpus.FileName,PointExt),
    '',FCorpus.Project,FCorpus.Project,0);

  FMaxDY:=1;
  FCorpus.FContact.FreeAll;
  FCorpus.FText.FreeAll;
  FCorpus.FParam.Clear;
  FCorpus.FBlocks.Clear;
  FDivider:=0;
  FCorpus.ModelType[dmScheme]:=True;
  FCorpus.ModelType[dmDLL   ]:=False;
  FLText.Clear;
  FTText.Clear;
  FRText.Clear;
End;

Procedure   TCorpusBuilder.AddContact(Caption,Name : string;
                     Dimension : integer;
                     MType : TContactModelType;
                     CType : TContactType;
                     Side : TContactSide;
                     dy : integer);
Var C : TContact;
Begin
  FMaxDY:=Max(FMaxDY,dy+1);
  C:=TContact.Create(Name,0,dy,0,0,Dimension,FCorpus);
  try
    C.Caption:=Caption;
    if MType=ctIn then C.MType:=mtIn else C.MType:=mtOut;
    Case CType of
      ctOrdinary : if Dimension=1 then C.CType:=ctLine else C.CType:=ctBus;
      ctInverse  : if Dimension=1 then C.CType:=ctDOT  else C.CType:=ctDOTBus;
      ctFFront   : C.CType:=ctCLK;
      ctBFront   : C.CType:=ctDOTCLK;
    End;
    if Side=csLeft then C.Side:=drLeft else C.Side:=drRight;
    FCorpus.FContact.Add(C);
  except
    C.Free; raise;
  End;
End;

Procedure   TCorpusBuilder.AddVerDivider;
Begin
  Inc(FDivider);
End;

Procedure   TCorpusBuilder.AddHorDivider(T : TDividerType; dy : integer);
Var I : integer;
Begin
  if T=dtLeft then I:=drLeft
    else
  if T=dtRight then I:=drRight
    else I:=drUp;
  FCorpus.SetBlock(I,dy);
End;

Procedure   TCorpusBuilder.SetDLL(FileName,Name : string; Delay : TTime);
Begin
  FCorpus.ModelType[dmScheme]:=False;
  FCorpus.ModelType[dmDLL   ]:=True;

  FCorpus.Parameters[dpDLLFileName]:=
    ExtractRelativePath(FCorpus.Project.FileName,FileName);
  FCorpus.Parameters[dpDLLProcName]:=Name;
  FCorpus.Delay:=Delay;
End;

Procedure   TCorpusBuilder.SetROMContents(FileName : string);
Var S : string;
Begin
  S:=ExtractFileName(FileName);
  FCorpus.Parameters[dpFileName]:='*'+S;
  CopyFile(FileName,ExtractFilePath(FCorpus.ProjectName)+S);
End;

Procedure   TCorpusBuilder.SetAnnotate(FileName : string);
Begin
  FileToAnnotate(FCorpus.Project,SetExt(FCorpus.FileName,AnnExt),FileName);
End;

Procedure   TCorpusBuilder.AddBlockName(T : TDividerType; dy : integer;  Text : string);
Var L : TStringList;
Begin
  Case T of
    dtLeft  : L:=FLText;
    dtRight : L:=FRText;
    else L:=FTText;
  End;
  L.AddObject(Text,Pointer(dy));
End;

{
  Example

procedure TMainForm.Button1Click(Sender: TObject);
Const
  pnProject = 'D:\1.prj';
begin
  CreateProject(pnProject);
  LoadProject(pnProject);
  With TCorpusBuilder.Create do
    try
      InitCorpus(pnProject,'Устройство N1');
      AddContact('In1','1',1,ctIn,ctOrdinary,csLeft,1);
      AddContact('In2','1',1,ctIn,ctInverse ,csLeft,2);
      AddContact('In3','1',2,ctIn,ctInverse ,csLeft,3);

      AddContact('Out1','1',1,ctOut,ctOrdinary,csRight,1);
      AddContact('Out2','1',1,ctOut,ctInverse ,csRight,2);
      AddContact('Out3','1',2,ctOut,ctInverse ,csRight,3);

      AddVerDivider;
      AddVerDivider;

      AddHorDivider(dtLeft ,0);
      AddHorDivider(dtRight,1);
      AddHorDivider(dtTotal,2);

      AddBlockName(dtTotal,0,'Устройство');
      AddBlockName(dtTotal,1,'N1');
      AddBlockName(dtLeft ,2,'Lt');
      AddBlockName(dtRight,4,'Rt');

      SetDLL('D:\1\K555.DLL','Device',5);
      SetROMContents('D:\1\1.rom');
      SetAnnotate('D:\1\1.ann');
      MakeCorpus;
    finally
      Free;
    End;
end;
}
end.

