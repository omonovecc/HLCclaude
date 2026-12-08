unit UMemConverter;

interface

Uses
  Windows, Classes, SysUtils, SystemPlus, USystem, IntTypes;

Const
  ermFileNotOpen       = 1;
  ermIncorrectFormat   = 3;
  ermNotFoundEndOfFile = 4;
  ermNotSupport        = 5;
  ermFileNotRead       = 6;
  ermCantConvertToHex  = 7;

  HexDataLen           = 16;

Type
  TMemoryFormatType = (mfMEM,mfHEX,mfBIN);

  TMemoryBase   = class;
  TMemoryReader = class;
  TOnError = procedure (Sender : TMemoryBase; Code,Help : integer);
  // Addr and size in bit
  TOnWrite = function  (Addr : integer; Data : Pointer; Size : integer) : HResult of object;

  TMemoryBase = class
  private
    FOnError      : TOnError;
  public
    Tag           : integer;
    Position      : TPoint;
    FileName      : string;
    FOpen         : boolean;
    property    OnError  : TOnError read FOnError write FOnError;
  End;

  TMemoryReader = class(TMemoryBase)
  private
    FFile         : TextFile;
    FOnError      : TOnError;
    FBuf,FCurWord : string;
    FPos          : TPoint;
    FOnWrite      : TOnWrite;
    function    WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult;
  public
    property    CurWord  : string   read FCurWord write FCurWord;
    property    OnWrite  : TOnWrite read FOnWrite write FOnWrite;

    // Общие
    Constructor Create(aFileName : string; aOnError : TOnError; aTag : integer);
    Destructor  Destroy; override;
    Procedure   Error(Code,Help : integer; aStop : boolean);
    Procedure   NextLine;
    Function    GetNextStr : string;
    Function    GetNextInt(SN,DN : integer) : integer;
    Function    GetAsInt(SN,DN : integer) : integer;

    // Настраиваемые
    Procedure   Init;    virtual;
    Procedure   Run;     virtual; abstract;
    Function    IsComment(const S : string) : boolean; virtual;
  End;

  { Формат прошивки
      ; $AN   - система счисления адреса
      ; $DN   - система счисления данных
      ; $DD   - размерность данных в битах
      ; $A    - установить адрес

      ; Эти установки по умолчанию
      $AN 16
      $DN 16
      $DD 8
      $A 20
      11 12 13 14 15
  }
  TMemReader = class(TMemoryReader)
  private
    AN,DN,DD,A : integer;
  public
    Procedure   Init; override;
    Procedure   Run;  override;
    Function    IsComment(const S : string) : boolean; override;
  End;

  { Intel HEX
      Record Format
        :LLAAAARRDDDD......DDDDCC
         LL     Length field. Number of data bytes.
         AAAA   Address field. Address of first byte.
         RR     Record type field. 00 for data and 01 for end of record.
         DD     Data field.
         CC     Checksum field. One's complement of length, address,
                  record type and data fields modulo 256.

        Example:
        :06010000010203040506E4
        :00000001FF
          или
        :06 0100 00 = 01 02 03 04 05 06 E4
        :00 0000 01 = FF
  }
  THEXReader = class(TMemoryReader)
    Procedure   Run;  override;
  End;

  TBINReader = class(TMemoryReader)
  private
    FStream : TFileStream;
  public
    Constructor Create(aFileName : string; aOnError : TOnError; aTag : integer);
    Destructor  Destroy; override;
    Procedure   Run;  override;
  End;

  //////////////////// TMemoryWriter ////////////////////
  TMemoryWriter = class(TMemoryBase)
  private
    FFile     : TextFile;
    FFileName : string;
    FOnError  : TOnError;
  public
    property    OnError : TOnError read FOnError write FOnError;

    Constructor Create(aFileName : string; aOnError : TOnError; aTag : integer);
    Destructor  Destroy; override;
    Procedure   Error(Code,Help : integer; aStop : boolean);

    function    WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult; virtual; abstract;
    Procedure   Init; virtual;
  End;

  THEXWriter = class(TMemoryWriter)
  private
    FBitPerWord    : integer;
    FBytePerWord   : integer;
    FFlex          : boolean;  // FBitPerWord mod 8 <> 0
    Procedure   WriteBufferToHex(A,S : integer; aBuffer : pointer);
  public
    Constructor Create(aFileName : string; aOnError : TOnError; BitPerWord : integer; aTag : integer);
    function    WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult; override;
  End;

  TMEMWriter = class(TMemoryWriter)
  private
    FAddr     : integer;
    FCount    : integer;
  public
    function    WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult; override;
    Procedure   Init; override;
  End;

  TBINWriter = class(TMemoryWriter)
  private
    FAddr     : integer;
    Stream    : TFileStream;
  public
    Constructor Create(aFileName : string; aOnError : TOnError; aTag : integer);
    Destructor  Destroy; override;
    function    WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult; override;
  End;

Function  MemoryFileToType(FileName : string) : TMemoryFormatType;
Procedure ConvertMemoryFile(aSource,aDest : string; aOnError : TOnError; WordSize,Tag : integer);
Procedure ConvertMemoryFileByFormat(aSource,aDest : string; aSrcFmt,aDstFmt : TMemoryFormatType; aOnError : TOnError; WordSize,Tag : integer);

implementation

{$IFDEF HLCCAD}
Uses
  UMessageWindow, Phrase, ULanguage;

Procedure OnErrorDef(Sender : TMemoryBase; Code,Help : integer);
var S : string;
begin
  Case Code of
    ermFileNotOpen       : S:=Ph(pherFileNotOpen);
    ermIncorrectFormat   : S:=Ph(pherFileIncorrectFormat);
    ermNotFoundEndOfFile : S:=Ph(pherFileNotFoundEndOfFile);
    ermNotSupport        : S:=Ph(pherNotSupport);
    ermFileNotRead       : S:=Ph(pherFileNotRead);
    ermCantConvertToHex  : S:=Ph(pherCantConvertToHex);
    else Exit;
  end;
  MessageWindow.AddTextFileMessage(erError,Sender.FileName,Format(S,[Sender.FileName]),Sender.Position,0,Help);
end;
{$ENDIF}

//////////////////// TMemReader ////////////////////
Constructor TMemoryReader.Create;
Begin
  Inherited Create;
  FOnError:=aOnError;  Tag:=aTag;
  if Length(aFileName)=0 then Error(ermFileNotOpen,0,True);

  FileName:=aFileName;
  // Open file
  try
    if Not FileExists(aFileName) then Abort;
    IOResult; AssignFile(FFile,aFileName);
    Reset(FFile); FOpen:=True;
  except Error(ermFileNotOpen,18,True); End;
  FBuf:=''; FPos.X:=0; FPos.Y:=0; Position:=FPos;
  Init;
End;

Destructor  TMemoryReader.Destroy;
Begin
  if FOpen then
    try CloseFile(FFile); except end;
  Inherited;
End;

Procedure   TMemoryReader.NextLine;
Begin
  FBuf:='';
End;

Function    TMemoryReader.GetNextStr : string;
  // Удалим ведущие пробелы
  Procedure aDeleteFirstSpace;
  Var I,J : integer;
  Begin
    J:=0;
    For I:=1 to Length(FBuf) do
      if (FBuf[I]=' ') or (FBuf[I]=#9) then J:=I else Break;
    if J>0 then
      Begin
        Delete(FBuf,1,J);
        Inc(FPos.X,J);
        Position:=FPos;
      End;
  End;
var I,J : integer;
Begin
  Result:=''; FCurWord:='';
  // Если закончилась строка
  if Length(FBuf)=0 then
    Begin
      // Если не конец файла
      if EOF(FFile) then Exit;
      // Найдём не пустую строку
      While Not EOF(FFile) do
        Begin
          // Читаем строку из файла
          Readln(FFile,FBuf); Inc(FPos.Y); FPos.X:=1; Position:=FPos;
          // Если она пустая - то к следующей
          if Length(FBuf)>0 then Break;
        End;
    End;
  // Удалим ведущие пробелы
  aDeleteFirstSpace;
  // Проверим комментарий
  if Length(FBuf)>0 then
    if IsComment(FBuf) then
      Begin FBuf:=''; Result:=GetNextStr; Exit; End;
  // Вырежем слово
  I:=Pos(' ',FBuf);
  J:=Pos(#9,fBuf);
  if I<1 then I:=J
    else
  if J>1 then I:=Min(I,J);
  if I>0 then
    Begin
      Result:=Copy(FBuf,1,I-1);
      Delete(FBuf,1,I);
    End
  else
    Begin
      Result:=FBuf;
      FBuf:='';
    End;
  FCurWord:=Result;
End;

Function    TMemoryReader.GetNextInt(SN,DN : integer) : integer;
Begin
  Result:=0;
  try
    CurWord:=SystemExchange(GetNextStr,SN,DN);
    if DN=10 then Result:=StrToInt(CurWord);
  except
    Error(ermIncorrectFormat,34,True);
  End;
End;

Function    TMemoryReader.GetAsInt(SN,DN : integer) : integer;
Begin
  Result:=0;
  try
    CurWord:=SystemExchange(CurWord,SN,DN);
    if DN=10 then Result:=StrToInt(CurWord);
  except
    Error(ermIncorrectFormat,34,True);
  End;
End;

function    TMemoryReader.WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult;
Begin
  if Assigned(FOnWrite) then Result:=FOnWrite(Addr,Data,Size)
    else Result:=s_Ok;
End;

Procedure   TMemoryReader.Error(Code,Help : integer; aStop : boolean);
Begin
  if Assigned(FOnError) then FOnError(Self,Code,Help)
  {$IFDEF HLCCAD}
    else OnErrorDef(Self,Code,Help)
  {$ENDIF};
  if aStop then Abort;
End;

Procedure   TMemoryReader.Init;
Begin
End;

Function    TMemoryReader.IsComment(const S : string) : boolean;
Begin
  Result:=False;
End;

//////////////////// TMemReader ////////////////////
Procedure   TMemReader.Init;
Begin
  AN:=16; // Сс адреса
  DN:=16; // Сс данных
  DD:=8;  // Размерность данных
  A:=0;   // Адрес
End;

Function    TMemReader.IsComment(const S : string) : boolean;
Begin
  Result:=(S[1]=';');
End;

Procedure   TMemReader.Run;
Var
  S,NS : string;
  I,J : integer;
Begin
  Repeat
    NS:='';
    S:=UpperCase(GetNextStr);
    if Length(S)=0 then Break;
    if S='$AN' then AN:=GetNextInt(10,10)
      else
    if S='$DN' then DN:=GetNextInt(10,10)
      else
    if S='$DD' then DD:=GetNextInt(10,10)
      else
    if S='$A' then A:=GetNextInt(AN,10)*DD
      else
    if S[1]='$' then // For old version
      Begin
        NS:=S;
        I:=Pos(',',S);
        if I<1 then Error(ermIncorrectFormat,35,True);
        CurWord:=Copy(S,2,I-2);
        if Length(CurWord)>0 then A:=GetAsInt(10,10);
        Delete(S,1,I);

        I:=Pos(',',S);
        if I<1 then Error(ermIncorrectFormat,35,True);
        CurWord:=Copy(S,1,I-1);
        if Length(CurWord)>0 then DD:=GetAsInt(10,10);
        Delete(S,1,I);
        A:=A*DD;

        CurWord:=S;
        if Length(CurWord)>0 then DN:=GetAsInt(10,10);
      End
    else
      Begin
        if S='' then Abort;
        GetAsInt(DN,16);
        CurWord:=Copy(CurWord,1,DD);
        J:=((DD+7) div 8)*2;
        CurWord:=RepChar('0',J-Length(CurWord))+CurWord;
        CurWord:=Copy(CurWord,Length(CurWord)-J+1,J);
        J:=Length(CurWord) shr 1;
        try
          For I:=1 to J do
            FCurWord[I]:=Char(HexToInt(Copy(CurWord,(I-1)*2+1,2)));
        except
          Error(ermIncorrectFormat,35,True);
        end;  
        SetLength(FCurWord,J);
        {//if DD and 7 = 0 then }MirrorStr(PChar(FCurWord),J);
        try
          I:=WriteMemory(A,@CurWord[1],DD);
        except I:=s_False; end;
        if I<>s_Ok then Error(ermIncorrectFormat,-1,True);
        Inc(A,DD);
      End;
  Until False;
  WriteMemory(-1,nil,0);
End;

//////////////////// THEXReader ////////////////////
Procedure   THEXReader.Run;
Var
  aData,S : string;
  I,L,A : integer;
Begin
  try
    Repeat
      S:=GetNextStr;
      if Length(S)=0 then Error(ermNotFoundEndOfFile,37,True);
      if Length(S)<11 then
        Begin Error(ermIncorrectFormat,38,False); NextLine; Continue; End;
      // Comment
      if S[1]<>':' then
        Begin NextLine; Continue; End;
      L:=HexToInt(Copy(S,2,2));   // Length
      A:=HexToInt(Copy(S,4,4)); // Address
      S:=Copy(S,8,2);
      if S='01' then Break; // Correct exit
      if S<>'00' then
        Begin Error(ermNotSupport,40,False); NextLine; Continue; End;
      if Length(CurWord)<>11+L*2 then
        Begin Error(ermIncorrectFormat,39,False); NextLine; Continue; End;

      S:=Copy(CurWord,10,L*2);
      SetLength(aData,L);
      For I:=1 to L do
        Begin
          try aData[I]:=Char(HexToInt(Copy(S,I*2-1,2)));
          except Error(ermIncorrectFormat,0,False); NextLine; Break; End;
        End;
      try
        I:=WriteMemory(A*8,@aData[1],L*8);
      except I:=s_False; end;
      if I<>s_Ok then Error(ermIncorrectFormat,-1,True);
    Until False;
    WriteMemory(-1,nil,0);
  except
    Error(ermFileNotRead,0,True);
  End;
End;

//////////////////// TBINReader ////////////////////
Constructor TBINReader.Create;
Begin
  Inherited Create('',aOnError,aTag);
  FileName:=aFileName;
  try FStream:=TFileStream.Create(aFileName,fmOpenRead);
  except Error(ermFileNotOpen,0,True); End;
End;

Destructor  TBINReader.Destroy;
Begin
  FStream.Free; FileName:='';
  Inherited;
End;

Procedure   TBINReader.Run;
Var
  BlockSize,A,I,C : integer;
  S   : string;
Begin
  try
    BlockSize:=$FFFF;
    A:=0; SetLength(S,BlockSize);
    C:=FStream.Size;
    Repeat
      I:=C-A;
      if I<BlockSize then BlockSize:=I;
      I:=FStream.Read(S[1],BlockSize);
      if I=0 then Break;
      try
        I:=WriteMemory(A*8,@S[1],I*8);
      except I:=s_False; end;
      if I<>s_Ok then Error(ermIncorrectFormat,-1,True);
      Inc(A,I);
    Until False;
    WriteMemory(-1,nil,0);
  except
    Error(ermFileNotRead,0,True);
  End;
End;

//////////////////// TMemoryWriter ////////////////////
Constructor TMemoryWriter.Create;
Begin
  Inherited Create;
  FOnError:=aOnError; Tag:=aTag;

  if Length(aFileName)=0 then Exit;
  FFileName:=aFileName;
  try Assign(FFile,aFileName); Rewrite(FFile);
  except Error(ermFileNotOpen,18,True); Abort; End;
  Init;
End;

Destructor  TMemoryWriter.Destroy;
Begin
  if Length(FFileName)<>0 then
    try Close(FFile); except End;
  Inherited;
End;

Procedure   TMemoryWriter.Init;
Begin
End;

Procedure   TMemoryWriter.Error(Code,Help : integer; aStop : boolean);
Begin
  if Assigned(FOnError) then FOnError(Self,Code,Help);
  if aStop then Abort;
End;

//////////////////// THEXWriter ////////////////////
Constructor THEXWriter.Create;
Begin
  Inherited Create(aFileName,aOnError,aTag);
  FBitPerWord:=BitPerWord;
  FBytePerWord:=(FBitPerWord+7) div 8;
  FFlex:=True;  
End;

Procedure   THEXWriter.WriteBufferToHex(A,S : integer; aBuffer : pointer);
Var
  I : integer;
  C,CC : byte;
  SS   : string;
  Buffer : PBytes absolute aBuffer;
Begin
  if S=0 then
    Begin
      Writeln(FFile,':00000001FF');
      Exit;
    End;
  C:=0; SS:='';
  For I:=0 to S-1 do
    Begin
      CC:=Buffer[I];
      Asm
        push ax
        push bx
        xor ax,ax
        mov al,C
        mov bl,CC
        add al,bl
        mov C,al
        pop bx
        pop ax
      End;
      SS:=SS+IntToHex(Buffer[I],2);
    End;
  I:=Byte(A+S);
{  Asm
    push eax
    push bx
    mov bl,C
    mov eax,I
    add bl,al
    adc bl,ah
    mov C,bl
    pop bx
    pop eax
  End;}
  C:=(C+I) and $FF;
  if C>0 then C:=$100-C;

  Writeln(FFile,':'+IntToHex(S,2)+IntToHex(A,4)+'00'+SS+IntToHex(C,2)); //$100-Byte(C)
End;

function    THEXWriter.WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult; 
Begin
  if Assigned(Data) then
    Begin
      if (Addr mod FBitPerWord <> 0) or (Size<>FBitPerWord) then Error(ermCantConvertToHex,0,True);
//      if Size and 7<>0 then
      MirrorStr(PChar(Data),(Size+7) div 8);
      Addr:=Addr div FBitPerWord; Size:=(FBitPerWord+7) div 8;
      WriteBufferToHex(Addr,Size,Data);
    End
  else
    // Write tail
    WriteBufferToHex(0,0,nil);
  Result:=s_Ok;
End;

//////////////////// TMEMWriter ////////////////////
Procedure   TMEMWriter.Init;
Begin
  FAddr:=0;
  FCount:=0;
  Writeln(FFile,'; Settings');
  Writeln(FFile,'$AN 16');
  Writeln(FFile,'$DN 2');
  Writeln(FFile,'; Data');
End;

function    TMEMWriter.WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult;
Var I : integer;
Begin
  if Assigned(Data) then
    Begin
      // If not continue data
      if FAddr<>Addr then
        Begin
          FAddr:=Addr;
          Writeln(FFile,'$A  '+IntToHex(FAddr,2));
        End;
      Writeln(FFile,'$DD '+IntToStr(Size));
      For I:=0 to (Size shr 3)-1 do
        Write(FFile,IntToBinStr(PBytes(Data)^[I],8));
      I:=Size and 7;
      if I<>0 then
        Write(FFile,IntToBinStr(PBytes(Data)^[(Size shr 3)+1],I));
      Writeln(FFile);
      Inc(FAddr,Size);
    End
  else
    // Write tail
    Writeln(FFile,'; End data');
  Result:=s_Ok;
End;

//////////////////// TBINWriter ////////////////////
Constructor TBINWriter.Create;
Begin
  Inherited Create('',aOnError,aTag);

  FFileName:=aFileName;
  try Stream:=TFileStream.Create(FFileName,fmCreate);
  except Error(ermFileNotOpen,18,True); Abort; End;
End;

Destructor  TBINWriter.Destroy;
Begin
  Stream.Free;
  FFileName:='';
  Inherited;
End;

function    TBINWriter.WriteMemory(Addr : integer; Data : Pointer; Size : integer) : HResult;
Begin
  Result:=s_False;
  if Not Assigned(Data) then Exit;
  if (FAddr<>Addr shr 3) or (Size and 7<>0) then Error(ermIncorrectFormat,0,True);
  Size:=Size shr 3;
  Stream.Write(Data^,Size);
  Inc(FAddr,Size);
  Result:=s_Ok;
End;

//////////////////// GLOBAL ////////////////////
Function  MemoryFileToType(FileName : string) : TMemoryFormatType;
Var S : string;
Begin
  S:=UpperCase(ExtractFileExt(FileName));
  if S='.HEX' then Result:=mfHEX
    else
  if S='.BIN' then Result:=mfBIN
    else Result:=mfMEM;
End;

Procedure ConvertMemoryFile;
Begin
  ConvertMemoryFileByFormat(
    aSource,aDest,
    MemoryFileToType(aSource),MemoryFileToType(aDest),
    aOnError,WordSize,Tag);
End;

Procedure ConvertMemoryFileByFormat(aSource,aDest : string; aSrcFmt,aDstFmt : TMemoryFormatType; aOnError : TOnError; WordSize,Tag : integer);
Var
  R : TMemoryReader;
  W : TMemoryWriter;
Begin
  try
    W:=nil; R:=nil;
    try
      // If not need convert
      if aDstFmt=aSrcFmt then
        Begin
          // If need copy to another file
          if CompareText(aDest,aSource)<>0 then CopyFile(aSource,aDest);
          Exit;
        End;
      // Init reader
      Case aSrcFmt of
        mfHEX : R:=THEXReader.Create(aSource,@aOnError,Tag);
        mfBIN : R:=TBINReader.Create(aSource,@aOnError,Tag);
        else    R:=TMEMReader.Create(aSource,@aOnError,Tag);
      End;
      Case aDstFmt of
        mfHEX : W:=THEXWriter.Create(aDest,@aOnError,WordSize,Tag);
        mfBIN : W:=TBINWriter.Create(aDest,@aOnError,Tag);
        else    W:=TMEMWriter.Create(aDest,@aOnError,Tag);
      End;
      R.OnWrite:=W.WriteMemory;
      R.Run;
    finally
      W.Free; R.Free;
    End;
  except
  end;
End;

procedure OnErr(Sender : TObject; Code,Help : integer);
Begin
End;

Begin
{  ConvertMemoryFile('W:\ROM.prm','W:\ROM.hex',@OnErr,16,0);
  sleep(10);}
{  ConvertMemoryFile('D:\jmp1.mem','D:\jmp1.bin',@OnErr);
  ConvertMemoryFile('D:\jmp1.bin','D:\jmp1.hex',@OnErr);
  ConvertMemoryFile('D:\jmp1.hex','D:\jmp1_.mem',@OnErr);

  ConvertMemoryFile('D:\jmp1_.mem','D:\jmp2.mem',@OnErr);

  ConvertMemoryFile('D:\jmp2.mem','D:\jmp2.hex',@OnErr);
  ConvertMemoryFile('D:\jmp2.hex','D:\jmp2.bin',@OnErr);
  ConvertMemoryFile('D:\jmp2.bin','D:\jmp2_.mem',@OnErr);
}end.
