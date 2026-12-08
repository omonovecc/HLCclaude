unit UInputValue;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TFormInputValue = class(TForm)
    EditValue: TEdit;
    LabelValue: TLabel;
    EditSystem: TComboBox;
    ButtonOk: TButton;
    ButtonCancel: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
    Constructor Create_(aCaption,aLabel : string; Var Value,System : string);
  end;

var
  FormInputValue: TFormInputValue;

Function  InputValue : integer;
Function  InputBinStrValue : string;
Function  InputAddress : comp;
Function  InputString(S : string) : string;

Function  InputBinStrParam(Var Value,ValueSys : string) : string;
Function  InputBinStrParamFromReg(Value,ValueSys : string) : string;

implementation

{$R *.DFM}
Uses
  SystemPlus, Phrase, ULanguage, Keys;

Constructor TFormInputValue.Create_(aCaption,aLabel : string; Var Value,System : string);
Begin
  Create(nil);
               Caption:=aCaption;
  LabelValue  .Caption:=aLabel;
  ButtonOk    .Caption:=Ph(phOk);
  ButtonCancel.Caption:=Ph(phCancel);
  EditValue.Text:=Value;
  EditSystem.Text:=System;

  if ShowModal<>mrOk then Abort;

  Value:=EditValue.Text;
  System:=EditSystem.Text;
End;

Function InputValue : integer;
Const
  S : string = '0';
  SS : string = '16';
Var
  I : integer;
Begin
  TFormInputValue.Create_(Ph(phivInput),Ph(phivValue),S,SS).Release;
  try I:=StrToInt(SS); except I:=2; End;
  try
    Result:=StrToInt(SystemExchange(S,I,10));
  except
    Result:=0;
  End;
End;

Function InputBinStrValue : string;
Const
  S : string = '0';
  SS : string = '16';
Var
  I : integer;
Begin
  TFormInputValue.Create_(Ph(phivInput),Ph(phivValue),S,SS).Release;
  if SS='' then
    Begin Result:=S; Exit; End;
  try I:=StrToInt(SS); except I:=2; End;
  try
    if I<>2 then
      Result:=SystemExchange(S,I,2);
  except
    Result:='';
  End;
End;

Function InputAddress : comp;
Const
  S : string = '0';
  SS : string = '16';
Var
  I : integer;
  SSS : string;
Begin
  TFormInputValue.Create_(Ph(phivInput),Ph(phivAddress),S,SS).Release;
  try I:=StrToInt(SS); except I:=2; End;
  try
    SSS:=SystemExchange(S,I,10);
    Result:=StrToComp(SSS);
  except
    Result:=0;
  End;
End;

Function InputString(S : string) : string;
Begin
  if Not InputQuery('Input','String',S) then Abort;
  Result:=S;
End;

Function InputBinStrParam(Var Value,ValueSys : string) : string;
Var
  I : integer;
Begin
  TFormInputValue.Create_(Ph(phivInput),Ph(phivValue),Value,ValueSys).Release;
  if ValueSys='' then
    Begin Result:=Value; Exit; End;
  try I:=StrToInt(ValueSys);
  except I:=2; End;
  try
    if I<>2 then
      Result:=SystemExchange(Value,I,2);
  except
    Result:='';
  End;
End;

Function  InputBinStrParamFromReg(Value,ValueSys : string) : string;
Var S1,S2 : string;
Begin
  S1:=GetRegStr(Value,'',True); S2:=GetRegStr(ValueSys,'',True);
  Result:=InputBinStrParam(S1,S2);
  SetRegStr(Value,S1); SetRegStr(ValueSys,S2);
End;

End.
