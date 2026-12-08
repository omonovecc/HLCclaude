unit UTestConverter;

interface

Uses

	ParserInterface, UAnalysator;

procedure ConvertTestToWInter(src: string; dst: string);

implementation

Const

  ertstInvalidValue = 10000;

  cmtstNotSupport   = $110000;
  cmtstSET          = $10000;
  cmtstDIFF         = $20000;
  cmtstCHECK        = $30000;
  cmtstLOAD         = $40000;
  cmtstCMPE         = $50000;
  cmtstCMPNE        = $60000;

Type

	//TTestAnalysator = class;
	TTestConverter = class(TTextSystem)

