unit AllClasses;

interface

implementation

uses
  ClassRegister
  ,BaseClasses
  ,BroadCasting
  ,CompileProcessForm
  ,ContactModel
  ,CorpusModel
  ,DataSources
  ,DLLManager
  ,DragDrop
  ,EnvOptionsForm
  ,GaugeForm
  ,GiveService
  ,Help
  ,HTMLBrowserForm
  ,LineModel
  ,Modeling
  ,ModelingSession
  {$IFDEF Debug}
  ,ObjectViewerForm
  {$ENDIF}
  ,OrderedTree
  ,PreModeling
  ,Reformer
  ,Resources
  ,SchemeModel
  ,SelectDirForm
  ,SessionTreeForm
  ,Shadow
  ,SystemPlus
  ,Testes
  ,TestFile
  ,TextImportWizardForm
  ,TimeNavigatorForm
  ,VHDLSupport
  ;

procedure RegisterAllClasses;
begin
  RegClass(TBaseContact);              //e:\0\hlccad\modeling\BaseClasses.pas
  RegClass(TBaseCorpus);               //e:\0\hlccad\modeling\BaseClasses
  RegClass(TBaseIOContact);            //e:\0\hlccad\modeling\BaseClasses
  RegClass(TBaseScheme);               //e:\0\hlccad\modeling\BaseClasses
  RegClass(THandler);                  //e:\0\hlccad\modeling\BroadCasting.pas
  RegClass(TDispatcher);               //e:\0\hlccad\modeling\BroadCasting
  RegClass(TCompileProcess);           //e:\0\hlccad\modeling\CompileProcessForm.pas
  RegClass(TContactModel);             //e:\0\hlccad\modeling\ContactModel.pas
  RegClass(TSimpleContactModel);       //e:\0\hlccad\modeling\ContactModel
  RegClass(TNotContactModel);          //e:\0\hlccad\modeling\ContactModel
  RegClass(TFrontContactModel);        //e:\0\hlccad\modeling\ContactModel
  RegClass(TInOutContactModel);        //e:\0\hlccad\modeling\ContactModel
  RegClass(TCorpusModel);              //e:\0\hlccad\modeling\CorpusModel.pas
  RegClass(TSchemeLinker);             //e:\0\hlccad\modeling\CorpusModel
  RegClass(TLibManager);               //e:\0\hlccad\modeling\CorpusModel
  RegClass(TDLLLinker);                //e:\0\hlccad\modeling\CorpusModel
  RegClass(TDataSource);               //e:\0\hlccad\modeling\DataSources.pas
  RegClass(TMemorySourceCommand);      //e:\0\hlccad\modeling\DataSources
  RegClass(TVHDLSupport);              //e:\0\hlccad\modeling\DLLManager.pas
  RegClass(TDragObjectPublic);         //e:\0\hlccad\modeling\DragDrop.pas
  RegClass(TOptions);                  //e:\0\hlccad\modeling\EnvOptionsForm.pas
  RegClass(TEnvOptions);               //e:\0\hlccad\modeling\EnvOptionsForm
  RegClass(TGaugeForm);                //e:\0\hlccad\modeling\GaugeForm.pas
  RegClass(THLCCAD);                   //e:\0\hlccad\modeling\GiveService.pas
  RegClass(TDefault);                  //e:\0\hlccad\modeling\Help.pas
  RegClass(TNetscape);                 //e:\0\hlccad\modeling\Help
  RegClass(TIExplore);                 //e:\0\hlccad\modeling\Help
  RegClass(THTMLBrowser);              //e:\0\hlccad\modeling\HTMLBrowserForm.pas
  RegClass(TBaseLine);                 //e:\0\hlccad\modeling\LineModel.pas
  RegClass(TLine);                     //e:\0\hlccad\modeling\LineModel
  RegClass(TLinesManager);             //e:\0\hlccad\modeling\LineModel
  RegClass(TModelTree);                //e:\0\hlccad\modeling\Modeling
  RegClass(TModelManager);             //e:\0\hlccad\modeling\Modeling
  RegClass(TModelingSession);          //e:\0\hlccad\modeling\ModelingSession.pas
  {$IFDEF Debug}
  RegClass(EObjectViewerException);    //e:\0\hlccad\modeling\ObjectViewerForm.pas
  RegClass(TObjectsViewer);            //e:\0\hlccad\modeling\ObjectViewerForm
  {$ENDIF}
  RegClass(TIntTree);                  //e:\0\hlccad\modeling\OrderedTree.pas
  RegClass(TLinePreModeling);          //e:\0\hlccad\modeling\PreModeling.pas
  RegClass(TContactPreModeling);       //e:\0\hlccad\modeling\PreModeling
  RegClass(TDirReformer);              //e:\0\hlccad\modeling\Reformer.pas
  RegClass(TReformer);                 //e:\0\hlccad\modeling\Reformer
  RegClass(TResources);                //e:\0\hlccad\modeling\Resources.pas
  RegClass(TSchemeModel);              //e:\0\hlccad\modeling\SchemeModel.pas
  RegClass(TSelectDir);                //e:\0\hlccad\modeling\SelectDirForm.pas
  RegClass(TSessionTree);              //e:\0\hlccad\modeling\SessionTreeForm.pas
  RegClass(TCompilingThread);          //e:\0\hlccad\modeling\Shadow.pas
  RegClass(EInvalidDestruction);       //e:\0\hlccad\modeling\SystemPlus.pas
  RegClass(TSemafor);                  //e:\0\hlccad\modeling\SystemPlus
  RegClass(TBitArray);                 //e:\0\hlccad\modeling\SystemPlus
  RegClass(TStringStack);              //e:\0\hlccad\modeling\SystemPlus
  RegClass(TRectangle);                //e:\0\hlccad\modeling\SystemPlus
  RegClass(TTimeExceed);               //e:\0\hlccad\modeling\SystemPlus
  RegClass(TMutex);                    //e:\0\hlccad\modeling\SystemPlus
  RegClass(TSemaphore);                //e:\0\hlccad\modeling\SystemPlus
  RegClass(TControlArranger);          //e:\0\hlccad\modeling\SystemPlus
  RegClass(TListPlus);                 //e:\0\hlccad\modeling\SystemPlus
  RegClass(TAnalyseTestFile);          //e:\0\hlccad\modeling\Testes.pas
  RegClass(TTestFileInstaller);        //e:\0\hlccad\modeling\Testes
  RegClass(TTestCommand);              //e:\0\hlccad\modeling\TestFile.pas
  RegClass(TTestSystem);               //e:\0\hlccad\modeling\TestFile
  RegClass(TTextImportWizard);         //e:\0\hlccad\modeling\TextImportWizardForm.pas
  RegClass(TTimeCommander);            //e:\0\hlccad\modeling\TimeNavigatorForm.pas
  RegClass(TModelValues);              //e:\0\hlccad\modeling\TreeModels
  RegClass(TTest);                     //e:\0\hlccad\modeling\VHDLSupport.pas
  RegClass(TVHDLTestSupport);          //e:\0\hlccad\modeling\VHDLSupport
  RegClass(TVHDLTestSupportByName);    //e:\0\hlccad\modeling\VHDLSupport
end;

initialization
  RegisterAllClasses;

end.