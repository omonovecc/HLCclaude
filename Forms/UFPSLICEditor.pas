unit UFPSLICEditor;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, Buttons,
  uCorpus, uMath;

type
  TFormFPSLICEditor = class(TForm)
    PanelButtons: TPanel;
    PortList: TListBox;
    LinkList: TListBox;
    Button1: TSpeedButton;
    Button2: TSpeedButton;
    Button3: TSpeedButton;
    Button5: TSpeedButton;
    Button6: TSpeedButton;
    Button7: TSpeedButton;
    Button8: TSpeedButton;
    Button9: TSpeedButton;
    Button10: TSpeedButton;
    Button4: TSpeedButton;
    Button11: TButton;
    Button12: TButton;
    Button13: TButton;
    Button14: TButton;
    LabelPort: TLabel;
    LabelLink: TLabel;
    Button15: TButton;
    Button16: TButton;
    procedure FormCreate(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button11Click(Sender: TObject);
    procedure Button12Click(Sender: TObject);
    procedure Button15Click(Sender: TObject);
    procedure Button16Click(Sender: TObject);
  private
    { Private declarations }
    function  aGetName(const S : string) : string;

    procedure Link(I1,I2 : integer);
    procedure UnLinkPort(I : integer);
    procedure UnLinkLink(I : integer);
    function  IndexFrom(List : TStrings; S : string) : integer;
    function aGetLink(const S: string): string;
  public
    { Public declarations }
    DeviceNames,LinkNames : TStringList;
    Corpus : TCorpus;
    constructor Create_(C : TCorpus; Execute : boolean);
    procedure   SaveToFile(const FileName : string);
  end;

var
  FormFPSLICEditor: TFormFPSLICEditor;

implementation

{$R *.DFM}
Uses
  uMain, uNet;

function  TFormFPSLICEditor.IndexFrom(List : TStrings; S : string) : integer;
begin
  S:=aGetName(S);
  for Result:=0 to List.Count-1 do
    if aGetName(List[Result])=S then exit;
  Result:=-1;
end;

procedure TFormFPSLICEditor.Link(I1,I2 : integer);
begin
  UnLinkPort(I1);
  UnLinkLink(I2);
  
  PortList.Items[I1]:=PortList.Items[I1]+' ('+aGetName(LinkNames[I2])+')';
  LinkNames[I2]:=LinkNames[I2]+' ('+aGetName(PortList.Items[I1])+')';

  I1:=IndexFrom(LinkList.Items,LinkNames[I2]);
  if I1>=0 then
    LinkList.Items[I1]:=LinkNames[I2];
end;

procedure TFormFPSLICEditor.UnLinkPort(I : integer);
var
  S : string;
begin
  S:=aGetLink(PortList.Items[I]);
  PortList.Items[I]:=aGetName(PortList.Items[I]);
  if S='' then exit;
  I:=IndexFrom(LinkNames,S);
  if I<0 then exit;
  UnLinkLink(I);
end;

procedure TFormFPSLICEditor.UnLinkLink(I : integer);
var
  S : string;
begin
  S:=aGetLink(LinkNames[I]);
  LinkNames[I]:=aGetName(LinkNames[I]);
  I:=IndexFrom(LinkList.Items,LinkNames[I]);
  if I>=0 then
    LinkList.Items[I]:=aGetName(LinkList.Items[I]);
  if S='' then exit;
  I:=IndexFrom(PortList.Items,S);
  if I<0 then exit;
  UnLinkPort(I);
end;

constructor TFormFPSLICEditor.Create_(C : TCorpus; Execute : boolean);
var
  FF,I,J,K,P1,P2 : integer;
  Pin : TContact;
  BusName,BusItem,BusParam : string;
  function aToName(const S : string; var Name : string; var I : integer) : string;
  begin
    I:=Length(S);
    if I>0 then
      while S[I] in ['0'..'9'] do Dec(I);
    Name:=Copy(S,1,I);
    I:=StrToIntDef(Copy(S,I+1,MaxInt),-2);
    Result:=Name;
    if I>=0 then Result:=Result+'['+IntToStr(I)+']';
  end;
  procedure aPut;
  begin
    if BusParam<>'' then
      begin
        if BusName<>'' then BusName:=','+BusName;
        if P2>=0 then
          if P2=P1 then BusName:='['+IntToStr(P1)+']'+BusName
            else BusName:='['+IntToStr(P1)+'-'+IntToStr(P2)+']'+BusName;
        BusName:=BusParam+BusName;
      end;
    BusParam:=BusItem; P2:=K; P1:=K;
  end;
begin
  Create(nil);
  FormCreate(nil);
  Corpus:=C;
  for I:=0 to Corpus.Contacts.Count-1 do
    begin
      FF:=PortList.Items.Count;
      Pin:=Corpus.Contacts[I];
      if Pin.Dimension=1 then
        PortList.Items.Add(Pin.Name)
      else
        for J:=0 to Pin.Dimension-1 do
          PortList.Items.Add(Pin.Name+'['+IntToStr(J)+']');
      BusName:=Pin.BusName;
      J:=0;
      while aGetLastName(BusName,BusItem,BusParam) do
        if BusParam='' then
          begin
            K:=IndexFrom(LinkNames,BusItem);
            if K>=0 then Link(FF+J,K);
            Inc(J);
          end
        else
          While aGetLastRange(BusParam,P1,P2) do
            repeat
              K:=IndexFrom(LinkNames,BusItem+IntToStr(P2));
              if K>=0 then Link(FF+J,K);
              Inc(J);
              if P1=P2 then break;
              P2:=P2+Sign(P1-P2);
            until False;
    end;
  for I:=0 to PortList.Items.Count-1 do
    begin
      J:=Integer(PortList.Items.Objects[I]);
      if J>=1 then
        PortList.Items.Strings[I]:=PortList.Items.Strings[I]+' ('+LinkNames[J-1]+')';
    end;

  if not Execute then exit;  
  if ShowModal<>mrOk then abort; //!!!!!!!!!!!!!!!

  FF:=0;
  for I:=0 to Corpus.Contacts.Count-1 do
    begin
      Pin:=Corpus.Contacts[I];
      if Pin.Dimension=1 then
        begin
          Pin.BusName:=aToName(aGetLink(PortList.Items[FF]),BusItem,K);
          Inc(FF);
        end
      else
        begin
          P2:=-2; BusParam:=''; BusName:='';
          for J:=0 to Pin.Dimension-1 do
            begin
              aToName(aGetLink(PortList.Items[FF]),BusItem,K);
              if BusItem='' then
                begin
                  BusItem:=Pin.Name+IntToStr(J);
                  K:=-2;
                end;
              Inc(FF);
              if BusParam<>BusItem then
                aPut
              else
                if (Abs(P1-K)=1) and ((P1=P2) or (K=P1-Sign(P2-P1))) then
                  begin
                    P1:=K;
                  end
                else
                  aPut;
            end;
          aPut;
          Pin.BusName:=BusName;
        end;
    end;
end;

procedure TFormFPSLICEditor.FormCreate(Sender: TObject);
var I : integer;
begin
  LinkNames:=TStringList.Create;
  for I:=0 to 15 do
    LinkNames.AddObject('IOSELA'+IntToStr(I),Pointer(0));
  for I:=0 to 15 do
    LinkNames.AddObject('INTA'+IntToStr(I),Pointer(1));
  for I:=0 to 7 do
    LinkNames.AddObject('ADINA'+IntToStr(I),Pointer(2));
  for I:=0 to 7 do
    LinkNames.AddObject('ADOUTA'+IntToStr(I),Pointer(3));
  LinkNames.AddObject('FIOREA',Pointer(4));
  LinkNames.AddObject('FIOWEA',Pointer(4));
  for I:=0 to 15 do
    LinkNames.AddObject('MADDRA'+IntToStr(I),Pointer(5));
  for I:=0 to 7 do
    LinkNames.AddObject('MDINA'+IntToStr(I),Pointer(6));
  for I:=0 to 7 do
    LinkNames.AddObject('MDOUTA'+IntToStr(I),Pointer(7));
  LinkNames.AddObject('WEA',Pointer(8));
  LinkNames.AddObject('SRAMCLK',Pointer(8));
  LinkNames.AddObject('GCLK5_',Pointer(9));
  LinkNames.AddObject('GCLK6_',Pointer(9));

  Button1Click(Button1);
end;

procedure TFormFPSLICEditor.Button1Click(Sender: TObject);
var I : integer;
begin
  LabelLink.Caption:=TSpeedButton(Sender).Hint;
  LinkList.Clear;
  for I:=0 to LinkNames.Count-1 do
    begin
      if Integer(LinkNames.Objects[I])=TWinControl(Sender).Tag then
        LinkList.Items.Add(LinkNames[I]);
    end;
end;

function TFormFPSLICEditor.aGetName(const S : string) : string;
var I : integer;
begin
  Result:=S;
  I:=Pos(' ',Result);
  if I>0 then Delete(Result,I,MaxInt);
end;

function TFormFPSLICEditor.aGetLink(const S : string) : string;
var I : integer;
begin
  I:=Pos('(',S);
  if I>0 then
    begin
      Result:=S;
      Delete(Result,1,I);
      Delete(Result,Length(Result),1);
    end
  else Result:='';
end;

procedure TFormFPSLICEditor.Button11Click(Sender: TObject);
var
  I1,I2 : integer;
begin
  I1:=PortList.ItemIndex;
  if I1<0 then exit;
  I2:=LinkList.ItemIndex;
  if I2<0 then exit;
  I2:=IndexFrom(LinkNames,LinkList.Items[I2]);
  if I2<0 then exit;
  Link(I1,I2);
end;

procedure TFormFPSLICEditor.Button12Click(Sender: TObject);
var
  I : integer;
begin
  I:=PortList.ItemIndex;
  if I<0 then exit;
  UnLinkPort(I);
end;

procedure TFormFPSLICEditor.Button15Click(Sender: TObject);
var
  I : integer;
begin
  I:=LinkList.ItemIndex;
  if I<0 then exit;
  UnLinkLink(I);
end;

procedure   TFormFPSLICEditor.SaveToFile(const FileName : string);
const
  cNames : array[0..9] of string = (
    'AVR_IO_Selects',
    'FPGA_Interrupts',
    'Data_from_AVR',
    'Data_to_AVR',
    'AVR_Controls',
    'SRAM_Address',
    'Data_from_SRAM',
    'Data_to_SRAM',
    'SRAM_Controls',
    'AVR_Side_Clocks');
var
  Strs : TStringList;
  S,SS     : string;
  I,J : integer;
  function aChangePort(const S : string) : string;
  var I : integer;
  begin
    Result:=LowerCase(S);
    for I:=0 to Length(Result) do
      case Result[I] of
        '[' : Result[I]:='(';
        ']' : Result[I]:=')';
      end;
  end;
  function aChangeAVR(const S : string) : string;
  begin
    Result:=S;
    if Result[Length(Result)]='_' then
      Delete(Result,Length(Result),1);
  end;
begin
  Strs:=TStringList.Create;
  try
    for I:=Low(cNames) to High(cNames) do
      begin
        S:='';
        for J:=0 to LinkNames.Count-1 do
          begin
            if LinkNames.Objects[J]<>Pointer(I) then continue;
            SS:=aGetLink(LinkNames[J]);
            if SS='' then continue;
            S:=S+''''+aChangePort(SS)+'''='''+aChangeAVR(aGetName(LinkNames[J]))+''' ';
          end;
        if S<>'' then
          Strs.Add(cNames[I]+' ('+S+')');
      end;
    Strs.SaveToFile(FileName);
  finally
    Strs.Free;
  end;
end;

procedure TFormFPSLICEditor.Button16Click(Sender: TObject);
var FileName : string;
begin
  FileName:='';
  if not ChooseFile('Select files','*.ict|*.ict','ict',FileName,False) then exit;
  SaveToFile(FileName);
end;

end.
