unit DemoConstants;

interface

const
  {$IFDEF IEESD2000}
    {$IFDEF Standard}
    demoCorpusLimit      = 250;
    {$ELSE}
      {$IFDEF Professional}
      demoCorpusLimit      = 1000;
      {$ELSE}
      demoCorpusLimit      = 25;
      {$ENDIF}
    {$ENDIF}
  {$ELSE}
    {$IFDEF Standard}
    demoCorpusLimit      = 500;
    {$ELSE}
      {$IFDEF Professional}
      demoCorpusLimit      = 5000;
      {$ELSE}
      demoCorpusLimit      = 100;
      {$ENDIF}
    {$ENDIF}
  {$ENDIF}


implementation

end.
