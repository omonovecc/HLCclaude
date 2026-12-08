#include <string.h>
#include <stdlib.h>
#include "inttypes.h"

class BaseExtModel: public IModel
  {
    public:
	// IUnknown
    int RefCount; // —чЄтчик ссылок
    HRESULT __stdcall QueryInterface(REFIID riid, void ** ppvObject)
    {
            return E_NOINTERFACE;
    }
    ULONG __stdcall AddRef()
    {	return ++RefCount;
    }
    ULONG __stdcall Release()
	{
		if(!--RefCount)
		{
			delete this;
			return 0;
		}
		return RefCount;
    }

    bool Valid;     // признак что модель создана без ошибок
    IHLCCAD *HLCCAD;
    Base(IHLCCAD *aHLCCAD)
    {
    	RefCount=1;
    	Valid = true;
    }
	// IModel
    virtual int __stdcall Version(){return 1;}
    virtual bool __stdcall Correct(){return Valid;}
    virtual long __stdcall Options(){return flOnChange;}
    virtual void __stdcall OnChanged(){}
    virtual void __stdcall AutoStart(){OnChanged();}
    virtual void __stdcall AfterCreate(){};
    virtual void __stdcall OnDestroy(){};
    virtual long __stdcall MemorySize(){return 0;}
    virtual __int64 __stdcall ExecAfter(){return -1;}
    virtual void __stdcall ShowForms(){}
    virtual int __stdcall DizAssembler (void *Data, char **AsmLine){return 0;}
    virtual int __stdcall GetInstrSize (void *Data){return 0;}
    virtual int __stdcall GetMaxInstrLength(){return 0;}
    virtual int __stdcall IsInstructionRun(){return 0;}
    virtual int __stdcall GetCodeMemoryWordSize(){return 0;}
    virtual void __stdcall Save(){}
    virtual void __stdcall Load(){}
    virtual char* __stdcall VHDLGetName(){return NULL;}
    virtual void __stdcall VHDLBuildDescribe(){}
    virtual void __stdcall VHDLLibraryDescribe(){}

    virtual void   __stdcall SaveEvent(TModelEvent ME){}
    virtual TModelEvent __stdcall LoadEvent(THLCCADEvent HE){}
    virtual void   __stdcall  ExecEvent(TModelEvent ME){}

    virtual int __stdcall GetExecutedInstructionCount(){return 0;};

	// Check package contacts
    bool FindContact(void** pPin, char* sName, const int nMType, int* nDimension = NULL, bool bCanAbsent = false)
    {
      *pPin = HLCCAD->GetContact(sName);
      if (!(*pPin))
	  {
	    Valid = false;
        HLCCAD->ErrorMsg(erContactFind, sName);
	  	return false;
	  }
      if (HLCCAD->GetContactMType(*pPin) != nMType)
	  {
	    Valid = false;
        HLCCAD->ErrorMsg(erContactType, pPin);
	  	return false;
	  }
	  if (nDimension)
      	*nDimension = HLCCAD->GetContactDim(*pPin);
   	  return true;
    }

	// Get package parameters
	char* GetParamFile(char* ParamName, char* DefValue)
	{
      void* P;
      char* PP,*res;
      int I;
      hlccad->GetDeviceParam(ParamName, &P, I);
      PP = hlccad->GetProjectPath();
      if (!I) res = DefValue;
        else res=(char*)P;
      if (strlen(res)>0) res = SetRelativePath(PP,res);
      return res;
	}
	char* GetParamFileSrc(char* ParamName, char* DefValue, char* Ext)
	{
      char *res;
      res = GetParamFile(ParamName,DefValue);
      if (strcmp(res,DefValue)) return res;
      res = GetParamFile(strcat(ParamName,",src"),DefValue);
      if (!strlen(res))return res;
//    if (*Ext)res=(char*)ChangeFileExt(res,Ext);   ???
      return res;
    }
    char* GetParamStr(char* ParamName, char* DefValue)
    {
      void *P;
      int I;
      hlccad->GetDeviceParam(ParamName, &P, I);
      if (I > 0) return (char*)P; else return DefValue;
    }

    int GetParamInt(char* ParamName, int DefValue)
    {
      void* P=new int;
      int I;
      hlccad->GetDeviceParam(ParamName, &P, I);
      if (I == 4) return *(int*)P; else return DefValue;
    }
    __int64 GetParamComp(char* ParamName, __int64 DefValue)
    {
      void* P;
      int I;
      hlccad->GetDeviceParam(ParamName, &P, I);
      if (I == 8) return *(__int64*)P; else return DefValue;
    }
    bool GetParamBoolean(char* ParamName, bool DefValue)
    {
      void* P;
      int I;
      hlccad->GetDeviceParam(ParamName, &P, I);
      if (I == 1) return *(bool*)P; else return DefValue;
    }
    char* GetParamValue(const char* ParamName, int Dim, const char* DefValue)
    {
      char *res;
      res = GetParamStr((char*)ParamName, (char*)DefValue);
//    Delete(Result,1,Length(Result)-Dim);
//    Result:=RepChar(' ',Dim-Length(Result))+Result;
      return res;
    }
  };

inline char* SetRelativePath(char* PathName,char* FileName )
{
  char* res;
  res = FileName;
  if (strlen(FileName) > 1)   //'\'
    if(FileName[1] == ':' || FileName[1] == 92) return res;
  res = strcat(PathName, FileName);
  return res;
};
