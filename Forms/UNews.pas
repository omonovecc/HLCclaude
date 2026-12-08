unit UNews;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls;

type
  TFormNews = class(TForm)
    Memo: TMemo;
    ButtonOk: TButton;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormNews: TFormNews;

implementation

{$R *.DFM}

end.
