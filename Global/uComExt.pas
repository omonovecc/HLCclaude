unit uComExt;

interface

uses
  db, SysUtils, ActiveX, Windows, Classes, AxCtrls, Variants;

const
  IID_IProgressDialog : TGUID = '{EBBC7C04-315E-11d2-B62F-006097DF5BD4}';
  CLSID_ProgressDialog : TGUID = '{F8383852-FCD3-11d1-A6B9-006097DF5BD4}';

  // Flags for IProgressDialog::StartProgressDialog() (dwFlags)
  PROGDLG_NORMAL          = $00000000;      // default normal progress dlg behavior
  PROGDLG_MODAL           = $00000001;      // the dialog is modal to its hwndParent (default is modeless)
  PROGDLG_AUTOTIME        = $00000002;      // automatically updates the "Line3" text with the "time remaining" (you cant call SetLine3 if you passs this!)
  PROGDLG_NOTIME          = $00000004;      // we dont show the "time remaining" if this is set. We need this if dwTotal < dwCompleted for sparse files
  PROGDLG_NOMINIMIZE      = $00000008;      // Do not have a minimize button in the caption bar.
  PROGDLG_NOPROGRESSBAR   = $00000010;      // Don't display the progress bar

  // Time Actions (dwTimerAction)
  PDTIMER_RESET           = $00000001;       // Reset the timer so the progress will be calculated from now until the first ::SetProgress() is called so

type
  IProgressDialog = interface(IUnknown)
    ['{EBBC7C04-315E-11d2-B62F-006097DF5BD4}']
    procedure StartProgressDialog(hwndParent : HWND; punkEnableModless : IUnknown; dwFlags : DWORD; pvResevered : pointer); stdcall;
    procedure StopProgressDialog; stdcall;
    procedure SetTitle(pwzTitle : WideString); stdcall;
    procedure SetAnimation(hInstAnimation : integer; idAnimation : UINT); stdcall;
    function  HasUserCancelled : BOOL; stdcall;
    procedure SetProgress(dwCompleted, dwTotal : DWORD); stdcall;
    procedure SetProgress64(ullCompleted, ullTotal : int64); stdcall;
    procedure SetLine(dwLineNum : DWORD; pwzString : WideString; fCompactPath : BOOL; pvResevered : pointer); stdcall;
    procedure SetCancelMsg(pwzCancelMsg : WideString; pvResevered : pointer); stdcall;
    procedure Timer(dwTimerAction : DWORD; pvResevered : pointer); stdcall;
  end;

function NewGuid : TGUID;
function NewGuidStr : string;
function GUIDToStr(const G : TGUID) : string;
function VarToDisp(V : OLEVariant) : IDispatch;
function VarToStr(V : OLEVariant) : string;
function GetRefs(I : pointer) : integer;
function VarToStream(V : OLEVariant) : TStream;
function VarToInt(V : OLEVariant) : integer;
function QueryInterfaceExt(U : IUnknown; const IID: TGUID; out Obj): boolean;
function VarQueryInterfaceExt(V : Variant; const IID: TGUID; out Obj): boolean;
function BlobToStream(f : TField) : IStream;
procedure VarToBlob(Value : Variant; f : TField);

function CopyStream(Stream : TStream; bNeedFree : boolean = False) : TStream;

implementation

function VarToDisp(V : OLEVariant) : IDispatch;
begin
  Result:=IDispatch(tagVariant(V).dispVal);
end;

function NewGuid : TGUID;
begin
  CoCreateGuid(Result);
end;

function NewGuidStr : string;
begin
  Result:=GUIDToStr(NewGuid);
end;

function GUIDToStr(const G : TGUID) : string;
var
  BufGUID: array [0..255] of WideChar;
begin
  StringFromGUID2(G,BufGUID,SizeOf(BufGUID));
  Result := BufGUID;
end;

function VarToStr(V : OLEVariant) : string;
begin
  case VarType(V) of
    varString,varOleStr : Result:=V;
    else Result:='';
  end;
end;

function GetRefs(I : pointer) : integer;
var U : IUnknown absolute I;
begin
  if I = nil then
    begin Result := 0; exit; end;
  U._AddRef;
  Result:=U._Release;
end;

function CopyStream(Stream : TStream; bNeedFree : boolean) : TStream;
begin
  result := TMemoryStream.Create;
  try
    result.CopyFrom(Stream, 0);
    result.Position := Stream.Position;
  except
    result := nil; 
  end;
  if bNeedFree then Stream.Free;
end;

function VarToStream(V : OLEVariant) : TStream;
var
  U : IUnknown;
begin
  Result:=nil;
  if VarType(V)<>varUnknown then exit;
  U:=V;
  if U=nil then exit;
  Result:=TOleStream.Create(U as IStream);
end;

function VarToInt(V : OLEVariant) : integer;
begin
  if VarType(V) in [varInteger, varSmallint, varByte] then Result := V
    else Result := 0;
end;

function QueryInterfaceExt(U : IUnknown; const IID: TGUID; out Obj): boolean; 
begin
  Result := False;
  if U = nil then exit;
  Result := U.QueryInterface(IID,Obj) = s_Ok;
end;

function VarQueryInterfaceExt(V : Variant; const IID: TGUID; out Obj): boolean;
var
  U : IUnknown;
begin
  Result := False;
  U := IDispatch(tagVariant(V).dispVal);
  if U = nil then exit;
  Result := U.QueryInterface(IID,Obj) = s_Ok;
end;

function BlobToStream(f : TField) : IStream;
var
  S : TStreamAdapter;
  M : TMemoryStream;
begin
  Result := nil;
  if not f.IsBlob then exit;
  if TBlobField(f).BlobSize = 0 then exit;
  M := TMemoryStream.Create;
  S := TStreamAdapter.Create(M, soOwned);
  try
    Result:=S as IStream;
    TBlobField(f).SaveToStream(S.Stream);
    M.Position := 0;
  except
    S.Free; raise;
  end;
end;

procedure VarToBlob(Value : Variant; f : TField);
var
  U : IUnknown;
  I : IStream;
  S : TOleStream;
begin
  if VarType(Value) <> varUnknown then exit;
  if not f.IsBlob then exit;
  U := Value;
  if U=nil then exit;
  I := U as IStream;
  if I=nil then exit;
  S := TOleStream.Create(I);
  try
    TBlobField(f).LoadFromStream(S);
  finally
    S.Free;
  end;
end;

end.
