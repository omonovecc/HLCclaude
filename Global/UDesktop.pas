unit UDesktop;

interface

Uses
  Classes, Forms, ExtCtrls, Controls, ComCtrls,
  MemoryExt, SysUtils,
  CorpusModel, USections, UCPU;

Procedure ValueSaveDesktop(Value : TMemory; DSK : TSectionStrings; Prefix : string);
Function  ValueReadDesktop(DSK : TSectionStrings; Prefix : string) : TMemory;
Procedure CPUSaveDesktop(CPU : TCPU; DSK : TSectionStrings; Prefix : string);
Function  CPUReadDesktop(DSK : TSectionStrings; Prefix : string; EnableDefault : boolean) : TCPU;
Procedure FormLoadDesktop(F : TForm; DSK : TSectionStrings);
Procedure FormSaveDesktop(F : TForm; DSK : TSectionStrings);
Procedure PanelLoadDesktop(P : TWinControl; DSK : TSectionStrings);
Procedure PanelSaveDesktop(P : TWinControl; DSK : TSectionStrings);
Procedure ToolBarLoadDesktop(CoolBar : TCoolBar; P : TToolBar; DSK : TSectionStrings);
Procedure ToolBarSaveDesktop(CoolBar : TCoolBar; P : TToolBar; DSK : TSectionStrings);
procedure ShowWindow(F : TForm);

implementation

Uses
  Windows, ModelingSession;

Type
  TWindowPlacement = record
    Length : integer;
    Flags : integer;
    ShowCmd : integer;
    ptMinPosition : TPoint;
    ptMaxPosition : TPoint;
    rcNormalPosition : TRect;
  End;

Procedure ValueSaveDesktop(Value : TMemory; DSK : TSectionStrings; Prefix : string);
Begin
  if Not Assigned(Value) or Not Assigned(DSK) then Exit;
  if Value.Corpus=nil then exit;
  DSK.WriteString (Prefix+'Owner',Value.Corpus.GetPathAsString);
  DSK.WriteString (Prefix+'Name' ,Value.Name );
  DSK.WriteInteger(Prefix+'Addr' ,Value.BitAddr);
  DSK.WriteInteger(Prefix+'Size' ,Value.BitSize);
  DSK.WriteInteger(Prefix+'Index',Value.MemIndex);
End;

Function  ValueReadDesktop(DSK : TSectionStrings; Prefix : string) : TMemory;
Var
  C  : TDLLLinker;
  N_ : string;
  I,A_,S_,I_ : integer;
Begin
  Result:=nil;
  if Not Assigned(DSK) then Exit;
  C:=Pointer(Session.Model.FindCorpusByPathString(DSK.ReadString(Prefix+'Owner','')));
  if Not Assigned(C) then Exit;
  if Not (C is TDLLLinker) then Exit;
  N_:=DSK.ReadString (Prefix+'Name' ,'');
  A_:=DSK.ReadInteger(Prefix+'Addr' ,0);
  S_:=DSK.ReadInteger(Prefix+'Size' ,0);
  I_:=DSK.ReadInteger(Prefix+'Index',0);
  For I:=0 to C.Mems.Count-1 do
    Begin
      Result:=C.Mems[I];
      if CompareText(Result.Name,N_)=0 then
        if (A_=Result.BitAddr) and (S_=Result.BitSize) and (I_=Result.MemIndex) then Exit;
    End;
  Result:=nil;
End;

Procedure CPUSaveDesktop(CPU : TCPU; DSK : TSectionStrings; Prefix : string);
Begin
  if Not Assigned(CPU) or Not Assigned(DSK) then Exit;
  DSK.WriteString(Prefix+'CPU',CPU.Caption);
End;

Function  CPUReadDesktop(DSK : TSectionStrings; Prefix : string; EnableDefault : boolean) : TCPU;
Begin
  Result:=nil;
  if Not Assigned(DSK) then Exit;
  Result:=CPUList.FindCPUByName(DSK.ReadString(Prefix+'CPU',''));
{  if Not Assigned(Result) then
    if EnableDefault then Result:=CPUList.DefaultCPU;}
End;

Procedure FormLoadDesktop(F : TForm; DSK : TSectionStrings);
Var
  WP : TWindowPlacement;
  R  : TRect;
Begin
  GetWindowPlacement(F.Handle,@WP);
  R:=WP.rcNormalPosition;
  R.Top     :=DSK.ReadInteger('Top'    ,R.Top     );
  R.Left    :=DSK.ReadInteger('Left'   ,R.Left    );
  R.Right   :=DSK.ReadInteger('Right'  ,R.Right   );
  R.Bottom  :=DSK.ReadInteger('Bottom' ,R.Bottom  );
{  FillChar(WP, SizeOf(WP), 0);
  WP.Length := SizeOf(WP);
  WP.rcNormalPosition:=R;
  WP.showCmd := SW_SHOWNORMAL;
  SetWindowPlacement(F.Handle,@WP);}
  F.BoundsRect := R;
  R:=Rect(Screen.DesktopLeft,Screen.DesktopTop,
    Screen.DesktopLeft+Screen.DesktopWidth,
    Screen.DesktopTop+Screen.DesktopHeight);
  AdjustWindowRect(R,Cardinal(F.FormStyle),F.Menu<>nil);
  try
    f.WindowState := TWindowState(DSK.ReadInteger('State',Integer(f.WindowState)));
    if DSK.ReadInteger('Visible',Integer(f.Visible))<>0 then ShowWindow(f);
  except
    ShowWindow(f);
  end;
End;

Procedure FormSaveDesktop(F : TForm; DSK : TSectionStrings);
Var
  WP : TWindowPlacement;
  R  : TRect;
Begin
  GetWindowPlacement(F.Handle,@WP);
  R:=WP.rcNormalPosition;
  DSK.WriteInteger('Visible',Integer(f.Visible));
  DSK.WriteInteger('Top'    ,R.Top     );
  DSK.WriteInteger('Left'   ,R.Left    );
  DSK.WriteInteger('Right'  ,R.Right   );
  DSK.WriteInteger('Bottom' ,R.Bottom  );
  DSK.WriteInteger('State'  ,Integer(f.WindowState));
End;

Procedure PanelLoadDesktop(P : TWinControl; DSK : TSectionStrings);
Begin
  P.SetBounds(DSK.ReadInteger(P.Name+'.Left',P.Left),DSK.ReadInteger(P.Name+'.Top',P.Top),
    P.Width,P.Height);
End;

Procedure PanelSaveDesktop(P : TWinControl; DSK : TSectionStrings);
Begin
  DSK.WriteInteger(P.Name+'.Top',P.Top);
  DSK.WriteInteger(P.Name+'.Left',P.Left);
End;

Procedure ToolBarLoadDesktop(CoolBar : TCoolBar; P : TToolBar; DSK : TSectionStrings);
Begin
  P.SetBounds(DSK.ReadInteger(P.Name+'.Left',P.Left),DSK.ReadInteger(P.Name+'.Top',P.Top),
    P.Width,P.Height);
End;

Procedure ToolBarSaveDesktop(CoolBar : TCoolBar; P : TToolBar; DSK : TSectionStrings);
Begin
  DSK.WriteInteger(P.Name+'.Top',P.Top);
  DSK.WriteInteger(P.Name+'.Left',P.Left);
End;

procedure ShowWindow(F : TForm);
begin
  if F.WindowState=wsMinimized then
    Windows.ShowWindow(F.Handle,SW_RESTORE)
  else
    F.Show;
end;

end.
