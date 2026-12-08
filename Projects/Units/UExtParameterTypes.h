#ifndef UExtParameterTypes.h
#define UExtParameterTypes.h
  interface IExtParameter: public IUnknown{
    // Get current language
    virtual char * __stdcall GetLanguage()=0;
    // Get data caption
    virtual char * __stdcall GetCaption()=0;
    // Set new value caption
    virtual void   __stdcall SetCaption(char *S)=0;
    // Get data size
    virtual int    __stdcall GetDataSize()=0;
    // Get data pointer (ReadOnly)
    virtual void * __stdcall GetData()=0;
    // Set new data
    virtual void   __stdcall SetData(void *Ptr,int Size)=0;
    // Get value size
    virtual int    __stdcall GetValueSize()=0;
    // Get value pointer (ReadOnly)
    virtual void * __stdcall GetValue()=0;
    // Set new value
    virtual void   __stdcall SetValue(void *Ptr,int Size)=0;
    // Get text parameters
    virtual char * __stdcall GetTextParameters()=0;
    // Set text parameters
    virtual  void   __stdcall SetTextParameters(char *S)=0;
    // Get DLL path
    virtual char * __stdcall GetDLLPath()=0;
    // Get scheme project path
    virtual char * __stdcall GetSchemeProjectPath()=0;

    // Get corpus for designer
    virtual void   __stdcall GetCorpus(ICorpus **P);
    // Start Help
    virtual void   __stdcall StartHelp(char *FileName)=0;
    // Get main application handle
    virtual int    __stdcall GetMainHandle()=0;
  };

//  TInitExtParameterDesigner = procedure (EP : IExtParameter); stdcall;
#endif