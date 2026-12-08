unit Broadcasting;

interface

Uses
  SysUtils, Windows, Classes, SystemPlus, MemoryWizard;

Type

  THandleMessage = function (Sender : TObject; msgID : integer; P1,P2,P3 : pointer):boolean of object;

  THandleType = (
    htAll,   { Обрабатывать все сообщения }
    htRange  { Обрабатывать из диапазона }
  );

  THandler = class(TPublic)
    private
      FHandle      : THandleMessage;
      FHandleType  : THandleType;
      FMin,FMax    : integer;
      FObject      : TObject;

    protected
      property HType: THandleType read FHandleType write FHandleType;
      property msgMin: integer read FMin write FMin;
      property msgMax: integer read FMax write FMax;

    public
      property Handler: THandleMessage read FHandle write FHandle;
      property HObject: TObject read FObject write FObject;
      constructor CreateForAll(AHandler : THandleMessage);
      constructor CreateForRange(AHandler : THandleMessage; AMin,AMax : integer);
      function    Accepted(msg : integer):boolean;
  {$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
  {$ENDIF}
  end;

  TDispatcher = class(TBase)
    Private
      FClients  : TList;   { THandler - приемники сообщений }
      Nodelete  : boolean; 

    protected
      property  Clients: TList read FClients write FClients;

    Public
      procedure AddHandler(AHandler : THandleMessage);
      procedure AddRangeHandler(AHandler : THandleMessage; msgFirst,msgLast : integer);
      procedure AddMessageHandler(AHandler : THandleMessage; msgID : integer);
      procedure DelHandler(AHandler : THandleMessage);
      function  SendMessage(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):TObject;

      constructor Create;
      destructor  Destroy; override;
  {$IFDEF Debug}
      procedure   AboutMyself(D : TStrings); override;
  {$ENDIF}
  end;

const
  Dispatcher : TDispatcher = nil;

implementation

{========================== THandler =================================}

constructor THandler.CreateForAll(AHandler : THandleMessage);
begin
  inherited Create;
  Handler:=AHandler;
  HType:=htAll;
  HObject:=CutObjectPtr(AHandler);
end;

constructor THandler.CreateForRange(AHandler : THandleMessage; AMin,AMax : integer);
begin
  inherited Create;
  Handler:=AHandler;
  msgMin:=AMin;
  msgMax:=AMax;
  HType:=htRange;
  HObject:=CutObjectPtr(AHandler);
end;

function THandler.Accepted(msg : integer):boolean;
begin
  Accepted:=(HType=htAll) or ((HType=htRange) and (msg>=msgMin) and (msg<=msgMax));
end;
{$IFDEF Debug}
procedure   THandler.AboutMyself(D : TStrings);
begin
  D.Add('');
  D.Add('Обработчик сообщений');
  D.Add('Диапазон:');
  if HType=htAll then D.Add('Все сообщения')
    else D.Add('['+IntToStr(msgMin)+'..'+IntToStr(msgMax)+']');
end;

{$ENDIF}
{========================= TDispatcher ================================}

procedure TDispatcher.AddHandler(AHandler : THandleMessage);
Var
  H : THandler;
begin
  if not Assigned(AHandler) or not Assigned(Self) then exit;
  H:=nil;
  try
    H:=THandler.CreateForAll(AHandler);
    Clients.Add(H);
  except
    H.Free;
  end;
end;

procedure TDispatcher.AddMessageHandler(AHandler : THandleMessage; msgID : integer);
begin
  AddRangeHandler(AHandler, msgID, msgID);
end;

procedure TDispatcher.AddRangeHandler(AHandler : THandleMessage; msgFirst,msgLast : integer);
Var
  H : THandler;
begin
  if not Assigned(AHandler) or not Assigned(Self) then exit;
  H:=nil;
  try
    H:=THandler.CreateForRange(AHandler,msgFirst,msgLast);
    Clients.Add(H);
  except
    H.Free;
  end;
end;

procedure TDispatcher.DelHandler(AHandler : THandleMessage);
var
  i : integer;
  H : THandler;
  AObject : TObject;
begin
  if not Assigned(Self) then exit;
  AObject:=CutObjectPtr(AHandler);
  with Clients do
    for i:=Count-1 downto 0 do
      begin
        H:=Items[i];
        if not Assigned(H) then continue;
        if (@H.FHandle=@AHandler) and (H.FObject=AObject) then
          begin
            if NoDelete then Items[i]:=nil
              else Delete(i);
            H.Free;
          end;
      end;
end;

function  TDispatcher.SendMessage(Sender : TObject; msgID : integer; P1,P2,P3 : pointer):TObject;
var
  i : integer;
  T : THandler;
begin
  SendMessage:=nil;
  if not Assigned(Self) then exit;
  NoDelete:=true;
  for i:=Clients.Count-1 downto 0 do
    begin
      T:=Clients[i];
      if not Assigned(T) then continue;
      with T do
        if Accepted(msgID) then
          if Handler(Sender,msgID,P1,P2,P3) then
            begin
              SendMessage:=HObject;
              break;
            end;
    end;
  NoDelete:=false;
  Clients.Pack;
end;

constructor TDispatcher.Create;
begin
  inherited Create;
  Clients:=TList.Create;
  Clients.Capacity:=1000;
end;

destructor  TDispatcher.Destroy;
begin
  Clients.Free;
  inherited Destroy;
end;
{$IFDEF Debug}
procedure   TDispatcher.AboutMyself(D : TStrings);
var i : integer;
begin
  D.Add('');
  D.Add('Диспетчер сообщений');
  D.Add('Всего обработчиков: '+IntToStr(Clients.Count));
  for i:=0 to Clients.Count-1 do
    if Assigned(Clients[i]) then
      THandler(Clients[i]).AboutMyself(D);
end;

{$ENDIF}

begin
  Dispatcher:=TDispatcher.Create;
end.
