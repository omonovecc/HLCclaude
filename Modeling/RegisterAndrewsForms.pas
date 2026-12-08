unit RegisterAndrewsForms;

interface

Uses
  Forms, TimeNavigatorForm, 
  {$IFDEF Debug}
  ObjectViewerForm,
  {$ENDIF}
  SessionTreeForm, CompileProcessForm;

procedure RegisterForms;

implementation

procedure RegisterForms;
begin
//  Application.CreateForm(TTimeCommander, TimeCommander);
//  Application.CreateForm(TMessageOptions, MessageOptions);
//  Application.CreateForm(TModelingOptions, ModelingOptions);
{  Application.CreateForm(TObjectsViewer, ObjectsViewer);}
  Application.CreateForm(TSessionTree, SessionTree);
  Application.CreateForm(TCompileProcess, CompileProcess);
end;

end.
