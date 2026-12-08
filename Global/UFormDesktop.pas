unit UFormDesktop;

interface

Uses
  Classes, Windows, Forms, USections;

Type
  TFormDesktop = record
    SectionName	             : string;
    Left,Top,Width,Height    : integer;
    ClientWidth,ClientHeight : integer;
    Visible                  : boolean;
    State                    : TWindowState;
  End;
Var
  TempDesktop : TFormDesktop;

Procedure FormGetDesktop (F : TForm; Var R : TFormDesktop);
Procedure FormSetDesktop (F : TForm; R : TFormDesktop);
Procedure FormLoadDesktop(Var R : TFormDesktop; DSK : TSectionStrings);
Procedure FormSaveDesktop(R : TFormDesktop; DSK : TSectionStrings; DoClear : boolean);

implementation

Procedure FormGetDesktop(F : TForm; Var R : TFormDesktop);
Begin
  if Not Assigned(F) then Exit;
  R.State       :=F.WindowState;
  F.WindowState :=wsNormal;
  F.WindowState :=wsNormal;
  R.ClientWidth :=F.ClientWidth;
  R.ClientHeight:=F.ClientHeight;
  R.Left        :=F.Left;
  R.Top         :=F.Top;
  R.Width       :=F.Width;
  R.Height      :=F.Height;
  R.Visible     :=F.Visible;
End;

Procedure FormSetDesktop(F : TForm; R : TFormDesktop);
Begin
  if Not Assigned(F) then Exit;
  F.ClientWidth :=R.ClientWidth;
  F.ClientHeight:=R.ClientHeight;
  F.Left        :=R.Left;
  F.Top         :=R.Top;
  F.Width       :=R.Width;
  F.Height      :=R.Height;
  F.WindowState :=R.State;
  F.Visible     :=R.Visible;

  if F.Left+F.Width<Screen.DesktopLeft then F.Left:=Screen.DesktopLeft+Screen.DesktopWidth;
  if F.Top+F.Height<Screen.DesktopTop then F.Top:=Screen.DesktopTop+Screen.DesktopHeight-F.Height;
  if F.Left>Screen.DesktopLeft+Screen.DesktopWidth then F.Left:=Screen.DesktopLeft+Screen.DesktopWidth-F.Width;
  if F.Top>Screen.DesktopTop+Screen.DesktopHeight then F.Top:=Screen.DesktopTop+Screen.DesktopHeight-F.Height;
End;

Procedure FormLoadDesktop(Var R : TFormDesktop; DSK : TSectionStrings);
Begin
  DSK.ReadSection(R.SectionName,nil);
  R.State       :=DSK.ReadWindowState('State',R.State);
  R.ClientWidth :=DSK.ReadInteger('ClientWidth' ,R.ClientWidth );
  R.ClientHeight:=DSK.ReadInteger('ClientHeight',R.ClientHeight);
  R.Top   	:=DSK.ReadInteger('Top'         ,R.Top         );
  R.Left  	:=DSK.ReadInteger('Left'        ,R.Left        );
  R.Width       :=DSK.ReadInteger('Width'       ,R.Width       );
  R.Height      :=DSK.ReadInteger('Height'      ,R.Height      );
  R.Visible     :=DSK.ReadBool   ('Visible'     ,R.Visible     );
End;

Procedure FormSaveDesktop(R : TFormDesktop; DSK : TSectionStrings; DoClear : boolean);
begin
  if DoClear then DSK.Clear;
  DSK.WriteInteger('Top'         ,R.Top         );
  DSK.WriteInteger('Left'        ,R.Left        );
  DSK.WriteInteger('Width'       ,R.Width       );
  DSK.WriteInteger('Height'      ,R.Height      );
  DSK.WriteInteger('ClientWidth' ,R.ClientWidth );
  DSK.WriteInteger('ClientHeight',R.ClientHeight);
  DSK.WriteBool   ('Visible'     ,R.Visible     );
  DSK.WriteWindowState('State'   ,R.State       );
  DSK.WriteSection(R.SectionName,nil);
end;

end.
