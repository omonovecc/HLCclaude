unit UVHDLExpression;

interface

Uses
  USystem, SystemPlus,
  UVHDLCompilerBase, UVHDLBase;

{Type
  TVHCExpression = class
  private
  public
    Opers : TNList;
    Code  : TVHCodeGenerator;
    Constructor Create(aCode : TVHCodeGenerator);
    Destructor  Destroy;                                                             override;

    Procedure   AddOper(P : TVHCVariable);
    Procedure   AddCom(C : integer);
  End;
}
implementation

end.
