unit UProtect;

interface

Function GetHDDInfo : string;
Function GetCPUInfo : string;
Function GetROMInfo : string;

implementation

Uses
  Windows, SysUtils;

Function GetHDDInfo : string;
Var
  VolumeSerialNumber : integer;
  MaximumComponentLength : integer;
  FileSystemFlags : integer;
  SFile,SerialNumber : string;
  FSN, SDir, Buf: string;
  SPC,BPS,NFC,TNC : integer;
Begin
//  SFile:=ExtractFileDrive(ParamStr(0))+'\';
  SetLength(SFile,MAX_PATH);
  SetLength(Buf  ,MAX_PATH);
  SetLength(SDir ,MAX_PATH);
  SetLength(FSN  ,MAX_PATH);
  GetSystemDirectory(PChar(SFile), length(SFile));
  SFile:=ExtractFileDrive(SFile)+'\';
  MaximumComponentLength:=0;
  GetVolumeInformation(PChar(SFile),
                       PChar(Buf),
                       length(Buf),
                       @VolumeSerialNumber,
                       MaximumComponentLength,
                       FileSystemFlags,
                       PChar(FSN),
                       length(FSN));
  SerialNumber := IntToHex(HiWord(VolumeSerialNumber), 4) +
                  '-' +
                  IntToHex(LoWord(VolumeSerialNumber), 4);
  Result:=SerialNumber+PChar(Buf)+
    IntToStr(VolumeSerialNumber)+
    IntToStr(MaximumComponentLength)+
    IntToStr(FileSystemFlags)+PChar(FSN);
  if Not GetDiskFreeSpace(PChar(SFile),SPC,BPS,NFC,TNC) then
    raise Exception.Create('');
  Result:=Result+IntToStr(SPC)+IntToStr(BPS)+IntToStr(TNC);
End;

Function GetCPUInfo : string;
Var a,b,c,d : integer;
Begin
  try
    Asm
      xor eax,eax
      DB $0F,$A2 // CPUID
      mov a,eax
      mov b,ebx
      mov c,ecx
      mov d,edx
    End;
    Result:=IntToHex(A,8)+IntToHex(B,8)+IntToHex(C,8)+IntToHex(D,8);
    Asm
      mov eax,1
      DB $0F,$A2 // CPUID
      mov a,eax
      mov b,ebx
      mov c,ecx
      mov d,edx
    End;
    Result:=Result+IntToHex(A,8)+IntToHex(B,8)+IntToHex(C,8)+IntToHex(D,8);
  except
    SetLength(Result,64);
    FillChar(Result,64,'F');
  End;
End;

Function GetROMInfo : string;
Type
  BigArray = array[0..65535] of byte;
Var
  Mem1 : BigArray absolute $F0000;     // F000:0000 - F000:FFFF
                                       // F600:0000 - FE00:0000
  S    : string;
  I    : integer;
Begin
  SetLength(Result,High(Mem1)-Low(Mem1)+1);
  For I:=Low(Mem1) to High(Mem1) do
    Begin
      S:=IntToHex(Mem1[I],2);
      Result[I+1]:=S[1]; Result[I+2]:=S[2];
    End;
End;

end.
