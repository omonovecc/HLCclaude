unit UValueView;

interface

Uses
  Classes, DataSources;

Type
  TBaseView = class
  private
    FValue    : pointer;
    FLineMode : integer;
    FHistory  : TBaseHistory;
  public
    property Value : pointer read FValue;
    property VH : TBaseHistory read FHistory write FHistory;
    Constructor Create(aValue : pointer);
    Constructor CreateFromString(Prefix : string; P : pointer);                    virtual;
    Procedure   SaveAsString(Prefix : string; P : Pointer);                        virtual;
    Procedure   OpenSource;                                                        virtual;
    Function    GetLinked : TList;                                                 virtual;
    Function    GetName : string;                                                  virtual;
    Function    GetDim : integer;                                                  virtual;
    Function    GetMaxLen : integer;                                               virtual;
    Function    GetLastTime(T : comp) : comp;                                      virtual;
    Function    GetNextTime(T : comp) : comp;                                      virtual;
    Procedure   SetValueState(I : integer);                                        virtual;
    Function    GetOutputOptions : pointer;                                        virtual;
    Procedure   SetOutputOptions(P : pointer);                                     virtual;
    Function    ValueToOutputValue(const S : string) : string;                     virtual;

    // For history
    Procedure   PrepareCreator(T : comp);                                          virtual;
    Function    CheckChanging(Time : comp) : comp;                                 virtual;
    Function    FindValueFrom(Time : comp; Value : string; Sys : integer) : comp;  virtual;
    Function    GetValueFromList(Index : integer) : string;                        virtual;
    Function    GetPointerFromList(Index : integer) : pointer;                     virtual;

    // For diagram and dsp
    Function    IsLine : boolean;                                                  virtual;
    property    LineMode : integer read FLineMode write FLineMode;
    Function    FindValue(T: Comp; var Value: String): Integer;                    virtual;
    Function    GetValue(Index: Integer; var T: Comp; var Value: String): Integer; virtual;

    // Set range info
    //   TimeFrom,TimeTo - time range
    //   LeftValue       - value on left
    //   RightValue      - value on right
    //   MinValue        - minimal value in range
    //   MaxValue        - maximal value in range
    Procedure   GetValueRangeInfo(var TimeFrom,TimeTo : int64; var LeftValue,RightValue,MinValue,MaxValue : string);
    // Find range for digrams
    //   TimeFrom   - from what time
    //   TimeTo     - next value changing time
    //   Value      - value in this range
    //   Compressed - range have several values 
    // if there is next value than return TRUE
    Function    GetValueRange(var TimeFrom,TimeTo : int64; var Value : string; var Compressed : boolean) : boolean;
  End;

implementation

//////////////////// TBaseView ////////////////////
Constructor TBaseView.Create(aValue : pointer);
Begin
  Inherited Create;
  FValue:=aValue;
End;

Constructor TBaseView.CreateFromString;
Begin
End;

Procedure   TBaseView.SaveAsString;
Begin
End;

Procedure   TBaseView.OpenSource;
Begin
End;

Function    TBaseView.GetLinked : TList;
Begin
  Result:=nil;
End;

Function    TBaseView.GetName : string;
Begin
  Result:='';
End;

Function    TBaseView.GetDim : integer;
Begin
  Result:=1;
End;

Function    TBaseView.GetMaxLen : integer;
Begin
  Result:=1;
End;

Function    TBaseView.GetLastTime(T : comp) : comp;
Begin
  Result:=-1;
End;

Function    TBaseView.GetNextTime(T : comp) : comp;
Begin
  Result:=-1;
End;

Procedure   TBaseView.SetValueState(I : integer);
Begin
End;

Function    TBaseView.GetOutputOptions : pointer;
Begin
  Result:=nil;
End;

Procedure   TBaseView.SetOutputOptions(P : pointer);
Begin
End;

Function    TBaseView.ValueToOutputValue(const S : string) : string;
Begin
  Result:=S;
End;

Procedure   TBaseView.PrepareCreator(T : comp);
Begin
End;

Function    TBaseView.CheckChanging(Time : comp) : comp;
Begin
  Result:=-1;
End;

Function    TBaseView.FindValueFrom(Time : comp; Value : string; Sys : integer) : comp;
Begin
  Result:=-1;
End;

Function    TBaseView.GetValueFromList(Index : integer) : string;
Begin
  Result:='';
End;

Function    TBaseView.GetPointerFromList(Index : integer) : pointer;
Begin
  Result:=nil;
End;

Function    TBaseView.IsLine : boolean;
Begin
  Result:=True;
End;

Function    TBaseView.FindValue(T: Comp; var Value: String): Integer;
Begin
  Result:=-1;
End;

Function    TBaseView.GetValue(Index: Integer; var T: Comp; var Value: String): Integer;
Begin
  Result:=-1;
End;

Procedure   TBaseView.GetValueRangeInfo(var TimeFrom,TimeTo : int64; var LeftValue,RightValue,MinValue,MaxValue : string);
begin
end;

Function    TBaseView.GetValueRange(var TimeFrom,TimeTo : int64; var Value : string; var Compressed : boolean) : boolean;
begin
  Result:=False;
end;

end.
