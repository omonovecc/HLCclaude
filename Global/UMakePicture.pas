unit UMakePicture;

interface

Uses Windows,
	Forms,
	Classes,
	UScheme,
	UCorpus,
	UProject,
	UProjectInspector,
	USystem,
	jpeg,
	//SystemPlus,

	SysUtils,
	//ComCtrls,
	//Dialogs,
	//Controls,
	//UPalette,
	//Graphics,
	UMain,
	UCLConsts,
	UConsts,
	UResourceFile,
	UImageWithScroll;

procedure MakePicture(ProjectName, DeviceName, FileName :string);

implementation

procedure MakePicture(ProjectName, DeviceName, FileName :string);
Var
  Project : TProject;
  Img     : TImageWithScroll;
  R       : TRect;
  scheme  : TScheme;
  corpus  : TCorpus;
  i       : integer;
  s       : string;
  jpg     : TJpegImage;

begin
  LoadProject(ProjectName);
  Project := GetProject(ProjectName);
  if Project = nil then
	begin
	  ExitCode := 1;
	  exit;
	end;

  for i:= 0 to Project.ResFile.Index.Count-1 do
	begin
	  s := TResourceItem(Project.ResFile.Index[I]).key;
	  if ExtractFileExt(TResourceItem(Project.ResFile.Index[I]).Key)=CorpusExt then
		begin
		  corpus := TCorpus.CreateFromProject(Project, s, nil);
		  if (CompareText(corpus.Name, DeviceName)=0) then break;
		end;
	end;
  if (CompareText(corpus.Name, DeviceName) <> 0) then
	begin
	  //Application.MessageBox('Device not found', pchar(DeviceName), 0);
	  ExitCode := 1;
	  exit;
	end;

  corpus := TCorpus.CreateFromProject(Project, s, nil);
  scheme := TScheme.CreateFromProject(Project, corpus.Name, SetExt(corpus.FileName, SchemeExt));

  R:=scheme.Bounds;
  R.Right:=R.Right-R.Left;
  R.Bottom:=R.Bottom-R.Top;
  Img := TImageWithScroll.Create(nil);
  jpg := TJpegImage.create();
  try
	Img.Width:=R.Right + 30; Img.Height:=R.Bottom;
	Img.Picture:=nil; Img.UpDate;
	Img.Clear(Palette[clSpace].Color);
	scheme.Draw(Img,Palette);
	jpg.CompressionQuality := 90;
	jpg.Assign(Img.Picture.Bitmap);
	jpg.SaveToFile(FileName);
  finally
	Img.Free; jpg.Free;
  end;
end;

end.
