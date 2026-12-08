unit UResourceFile;

interface

Uses
  Classes, SysUtils, USystem, SystemPlus;

type
  TResourceItem = class
    Pos  : Longint;
    Size : Longint;
    Key  : string;
  end;

  TResourceFile = class
    Stream   : TNStream;
    Modified : Boolean;
    BasePos  : Longint;
    IndexPos : Longint;
    Index    : TNList;
    WorkItem : TResourceItem;
    ReadOnly : boolean;

    Constructor Create(AStream: TNStream; aReadOnly : boolean);
    Constructor CreateNew(AStream: TNStream);
    Destructor  Destroy; Override;
    Procedure   SaveDataInfo;
    Function    Count: Integer;
    Function    ItemByKey(Key : string) : TResourceItem;
    Procedure   Delete(Key: String);
    Procedure   AtDelete(Index : integer);
    Function    PrepareForRead(Key: String) : boolean;
    Function    PrepareForWrite(Key: String) : boolean;
    Procedure   AfterWrite;
    Function    SwitchTo(AStream: TNStream) : Boolean;
  End;

implementation

{$IFDEF HLCCAD}
Uses
  ULanguage, Phrase;
{$ENDIF}

Const
  ResourceSignature : Longint = $39342817;

{------------------- TResourceFile -----------------}
Constructor TResourceFile.Create(AStream: TNStream; aReadOnly : boolean);
Var
  P : TResourceItem;
  K,I : integer;
  L : longint;
Begin
  AStream.Read(L,4);
  if L<>ResourceSignature then Fail;
  Inherited Create;
  WorkItem:=nil;
  Index:=TNList.Create;
  Stream:=AStream;
  BasePos:=Stream.Position;
  ReadOnly:=aReadOnly;

  Stream.Read(IndexPos, SizeOf(IndexPos));
  With Stream do
    Begin
      Seek(BasePos+IndexPos,soFromBeginning);
      Read(K,SizeOf(K));
      For I:=1 to K do
        Begin
          P:=TResourceItem.Create;
          if Not Assigned(P) then Break;
          Read(P.Pos,SizeOF(P.Pos));
          Read(P.Size,SizeOF(P.Size));
          P.Key:=Stream.ReadStr;
          Index.Add(P);
        End;
    End;
End;

Constructor TResourceFile.CreateNew(AStream: TNStream);
Begin
  Inherited Create;
  Stream:=AStream;
  Stream.Write(ResourceSignature,4);
  WorkItem:=nil;
  Index:=TNList.Create;
  BasePos:=Stream.Position;
  IndexPos:=SizeOf(IndexPos);
End;

Procedure   TResourceFile.SaveDataInfo;
Var
  I : integer;
Begin
  if ReadOnly then Exit;
  { Сохраним структуру данных }
  Stream.Seek(BasePos,soFromBeginning);
  Stream.Write(IndexPos,SizeOf(IndexPos));
  Stream.Seek(BasePos+IndexPos,soFromBeginning);
  Stream.Write(Index.Count,SizeOf(Index.Count));
  For I:=0 to Index.Count-1 do
    With TResourceItem(Index.Items[I]) do
      Begin
        Stream.Write(Pos,SizeOf(Pos));
        Stream.Write(Size,SizeOf(Size));
        Stream.WriteStr(Key);
      End;
End;

Destructor TResourceFile.Destroy;
Begin
  SaveDataInfo;
  Index.Free;
  Stream.Free;
  Inherited Destroy;
End;

Function    TResourceFile.Count: Integer;
Begin
  Count:=Index.Count;
End;

Function    TResourceFile.ItemByKey(Key : string) : TResourceItem;
Var I : integer;
Begin
  For I:=0 to Index.Count-1 do
    Begin
      Result:=TResourceItem(Index.Items[I]);
      if Result.Key=Key then Exit;
    End;
  ItemByKey:=nil;
End;

Procedure   TResourceFile.Delete(Key: String);
Var
  I : integer;
Begin
  if ReadOnly then Exit;
  For I:=0 to Index.Count-1 do
    if TResourceItem(Index.Items[I]).Key=Key then
      Begin
        Index.Delete(I);
        Exit;
      End;
End;

Procedure   TResourceFile.AtDelete(Index : integer);
Begin
  Self.Index.Delete(Index);
End;

Function    TResourceFile.PrepareForRead(Key: String) : boolean;
Var
  P : TResourceItem;
Begin
  PrepareForRead:=False;
  P:=ItemByKey(Key);
  if Not Assigned(P) then Exit;
  Stream.Seek(BasePos+P.Pos,soFromBeginning);
  PrepareForRead:=True;
End;

Function    TResourceFile.PrepareForWrite(Key: String) : boolean;
Begin
  PrepareForWrite:=False;
  if ReadOnly then Exit;
  if Assigned(WorkItem) then WorkItem.Destroy;
  WorkItem:=ItemByKey(Key);
  if Not Assigned(WorkItem) then
    Begin
      WorkItem:=TResourceItem.Create;
      if Assigned(WorkItem) then
        Begin
          WorkItem.Key:=Copy(Key,1,20);
          WorkItem.Size:=0;
          Index.Add(WorkItem);
        End;
    End;
  if Not Assigned(WorkItem) then Exit;
  WorkItem.Pos:=IndexPos;
  Stream.Seek(BasePos + IndexPos,soFromBeginning);
  PrepareForWrite:=True;
End;

Procedure   TResourceFile.AfterWrite;
Begin
  if ReadOnly then Exit;
  IndexPos := Stream.Position-BasePos;
  WorkItem.Size := IndexPos-WorkItem.Pos;
  WorkItem:=nil;
End;

Function    TResourceFile.SwitchTo(AStream: TNStream): boolean;
Var I : integer;
  Function DoCopyResource(Item: TResourceItem) : boolean;
  Begin
    Result:=False;
    if Stream.Seek(BasePos+Item.Pos,soFromBeginning)<>
      BasePos+Item.Pos then Exit;
    Item.Pos:=AStream.Position-BasePos;
    if Item.Size>0 then
      if AStream.CopyFrom(Stream,Item.Size)<>Item.Size then Exit;
    Result:=True;
  End;
Begin
  Result:=False;
  if ReadOnly then Exit;
  SaveDataInfo;
  if Not Assigned(AStream) then Exit;
  try
    if Stream.Seek(0,soFromBeginning)<>0 then Exit;
    { Копируем пред данные }
    if AStream.Seek(0,soFromBeginning)<>0 then
      {$IFDEF HLCCAD}
      raise EAccessDenied.Create(Ph(phTempFile));
      {$ELSE}
      raise Exception.Create('Error read temp file');
      {$ENDIF}
    if AStream.CopyFrom(Stream,BasePos+4)<>BasePos+4 then
      {$IFDEF HLCCAD}
      raise EWriteError.Create(Ph(phTempFile));
      {$ELSE}
      raise Exception.Create('Error write temp file');
      {$ENDIF}
    { Копируем основные данные }
    For I:=0 to Index.Count-1 do
      if Not DoCopyResource(TResourceItem(Index.Items[I])) then
        {$IFDEF HLCCAD}
        raise EWriteError.Create(Ph(phTempFile));
        {$ELSE}
        raise Exception.Create('Error write temp file');
        {$ENDIF}
    IndexPos:=AStream.Position-BasePos;
  except
    Exit;
  End;
  Stream.Free;
  Stream:=AStream;
  SaveDataInfo;
  Result:=True;
End;

end.
