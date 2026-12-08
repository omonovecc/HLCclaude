unit UCLConsts;

Interface

Const
  clSpace              =  0;

  clCorpusFill         =  1;
  clCorpusFrame        =  2;
  clCorpusDrag         =  3;
  clContactFrame       =  4;
  clContactText        =  5;
  clContactDimension   =  6;
  clContactValue       =  7;
  clContactSelect      =  8;

  clIOFill             = 10;
  clIOFrame            = 11;
  clIOText             = 12;
  clIODimension        = 13;
  clIOValue            = 14;
  clIODrag             = 15;
  clIOSelect           = 16;

  clPoint              = 20;
  clLine               = 21;
  clLineFrame          = 22;
  clBus                = 23;
  clBusFrame           = 24;
  clLineName           = 25;
  clLineDrag           = 26;

  clCorpusNo           = 30; { Устройство не имеет описание            }
  clCorpusNotModeling  = 31; { Устройство не участвует в моделировании }
  clCorpusError        = 32; { Устройство - ошибка моделирования       }
  clContactChangeValue = 33; { Изменил значение }
  clContactNotModeling = 34; { Контакт не моделируется }
  clContactError       = 35; { Ошибка в моделировании }
  clLineNotModeling    = 36; { Линия не участвует в моделировании }
  clLineChangeValue    = 37; { Линия изменило значение }
  clLineActive         = 38; { Значение на линии 1 }
  clLinePassive        = 39; { Значение на линии 0 }

  clMessageFrame       = 40; { Сообщения об ошибках }
  clMessageText        = 41;

  clCorpusDisable      = 42;
  clCorpusNotScheme    = 43;

  clSignal0            = 50;
  clSignal1            = 51;
  clSignalZ            = 52;
  clSignalFail         = 53;
  clDiagramValue       = 54;

  clCorpusNotHaveDescribe = 60;
  clContactNotConnect     = 61;

implementation

end.
