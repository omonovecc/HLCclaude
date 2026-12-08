unit Constants;

interface

const
  LineStates = ['0','1','P','U','Z'];

// max = 12
  cmBase       = 1000;
  cmDrawTime   = cmBase+1; { Прорисовка значений P1=^TTime }
  cmGetCurTime = cmBase+2; { Получить время P1=^TTime }
  cmCloseModelingSession = cmBase+3; { Закрытие сеанс P1-^TSession
    p2-^Boolean (Default=true) }
  cmCanCloseModelingSession = cmBase+12; { Закрытие сеанс P1-^Boolean (Default=true) }
  cmExportContactsValues = cmBase+4; { Перенести ред-ые значения в систему }
(*{ Ищет, возможно уже открыт TBitArrayViewer для данного TMemoryDataSource   }
  cmFindMemoryViewer = cmBase+2; { Прорисовка значений P1=TMemoryDataSource }*)
  cmMaxTimeChanged = cmBase+5; { Увеличилось число смод-го времени }
// Способ отображения значений контактов изменился.
// @TContactViewType, Ord(TContactViewType), nil
  cmCCVTFChanged = cmBase+6; // Common contact view type flag changed

// Команды для получения и контроля информации о фильтрах,
// установленных в системе. (P1-TFilter)
{  cmFiltersGetList = cmBase+7; // запросить список фильтров (P1-TList)
  cmFilterChanged  = cmBase+8; // изменился (редактировался) фильтр
  cmFilterDelete   = cmBase+9; // удаляется фильтр
  cmFilterCreate   = cmBase+10;// создан новый фильтр
  cmFilterFoldered = cmBase+11; // фильтр выродился в папку
 }

{ Drag&Drop ID }
  dnTreeSchemeModel  = 'HLCCAD drag TTreeSchemeModel';
  dnTreeCorpusModel  = 'HLCCAD drag TTreeCorpusModel';
  dnTreeContactModel = 'HLCCAD drag TTreeContactModel';
  dnTreeMemoryModel  = 'HLCCAD drag TMemory';
  dnFilter           = 'HLCCAD drag TFilter';

  FilterExtension        = '.FTF';
  LogicFunctionExtension = '.LRM';
  TestExtension          = '.TST';
  VHDLTestExtension      = '.TS2';
  SystemFile             = 'HLCCAD';

implementation

end.


