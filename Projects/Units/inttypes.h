//---------------------------------------------------------------------------
#ifndef IntTypesH
#define IntTypesH
#include <condefs.h>

const
// Команды передаваемые в BuildVHDL
  vhdlGetDescribe = 1,
  vhdlGetName     = 2,

  vhdlTest        =  1,
  vhdlDelay       =  2,
  vhdlByDevice    =  4,
  vhdlExtractZ    =  8,

// Errors - коды ошибок, вызываемые из модели
  erContactsCount = 1, // Неверное число контактов
  erContactType   = 2, // Неверный тип контакта         (Param - TContactModel)
  erContactDim    = 3, // Неверная размерность контакта (Param - TContactModel)
  erContactFind   = 4, // Ошибка поиска контакта (нет контакта с именем). (Param - PChar)
  erContactAccess = 5, // Ошибка доступа к контакту (недопустимое обращение) Param - TContactModel
  erVHDLAbsent    = 6, // Не имеет VHDL описания
  erParameters    = 7, // Неверная строка параметров
  erDebugError    = 8, // Пользовательская ошибка (Param - PChar)

  // Memory options
  flRead      = 1,
  flWrite     = 2,
  flReadWrite = 3,
  flOnChange  = 4,// Вызывать при изменении значений
  flOnTime    = 8,// В реальном времени
  flCPU       = 16,

  // ContactOptions
  mtIn  = 0,
  mtOut = 1,
  mtBi  = 2,

  // Тип контакта
  ptNormal = 0, // Обычный
  ptZ      = 1, // С Z состоянием
  ptOC     = 2, // Открытый коллектор
  ptOE     = 3, // Открытый эммитер

  // ContactOptions
  ctLine   = 0,
  ctDOT    = 1,
  ctClk    = 2,
  ctDOTClk = 3,
  ctBus    = 4,
  ctDOTBus = 5,

  // Value type
  vtRegister = 0,
  vtFlag     = 1,
  vtBit      = 2,
//  const char ContactTypes[][10]={"Line", "DOT", "Clk", "DOTClk", "Bus", "DOTBus"};

  // CheckFlag constants
  cfSaveTrace = 0,
  // memory options
  // memory type
  atRegister = 0,
  atFlag     = 1,
  atBit      = 2,
  atMemory   = 3,
  // memory access
  atRead     = 256,
  atWrite    = 512,
  atHide     = 1024,

  mmUnknown   = 0,
  mmCheck     = 1,
  mmModeling  = 2,
  mmVHDLBuild = 3;

/*  enum TContactTypes   {ctIn, ctOut, ctBi};
  enum TOutTypes       {otNormal, otZ, otOE, otOC};
  enum TContactOptions {ooLine, ooDOT, ooClk, ooDOTClk, ooBus, ooDOTBus,ooError};
  enum TOutOwnerTypes  {otOnScheme, otOnCorpus, otOnPrincipical};

  enum TContactTypeReadable  {ctIn, ctBi}; // [otIn, otBi]
  enum TContactTypeWriteable {ctOut, ctBi};
  enum OutTypesAll           {otNormal, otZ, otOE, otOC};
  enum OutOptionsAll         {ooLine, ooDOT, ooClk, ooDOTClk, ooBus, ooDOTBus};
  enum OutOwnerTypesAll      {otOnScheme, otOnCorpus, otOnPrincipical};
*/

/******************************************************************************\
\******************************************************************************/

#define TModelEvent void*
#define THLCCADEvent void*

const
// Трасса контакта состоит из двух историй:
//  - значения, которые модель подавала на контакт (WriteValue)
//  - значения, которые были на линиях контакта (ReadValue)
  ahReadValue  = 1,
  ahWriteValue = 2;

// Интерфейс обработки изменений на контакте.
// Передается моделью в контакт. Вызывается контактом.
// Контакт поддерживает ТОЛЬКО ОДИН интерфейс реакции на изменение!
// При установке модель передает ID и процедуру обработчика.
// При изменении вызывается процедура обработчика и ей передается ID
//  и указатель на контакт, на котором произошло изменение.

typedef void __stdcall (*PContactChangeHandler)(void *aContact,void *aP1,void *aP2);
// Интерфейс доступа к истории значений контакта.
interface IContact : public IUnknown{
  // тип активной истории - состояния линий или записанные значений
    virtual int    __stdcall GetActiveHistoryType()=0;// ahReadValue, ...
    virtual void * __stdcall GetHistory(int AHistoryType)=0;

    virtual int    __stdcall GetHistoryLength(void *aHistory)=0;
    virtual char * __stdcall GetHistoryValue(void *aHistory,int AIndex,__int64 *ATime)=0;
    virtual int    __stdcall GetHistoryValueIndex(void *aHistory,__int64 ATime)=0;

    virtual char * __stdcall GetCurrentHistoryValue(void *aHistory)=0;
    virtual char * __stdcall GetHistoryValueAtTime(void *aHistory,__int64 ATime)=0;

    virtual void   __stdcall SetChangeHandler(PContactChangeHandler aHandler,void *aP1,void *aP2)=0;
    };

interface IMemory : public IUnknown{
    public:
    virtual void   __stdcall Map(char *aName, int aBitAddr, int aBitSize, int aBitOffset, int aBPW, unsigned short aOptions, IMemory **IMem)=0;
    virtual void  * __stdcall GetPtr()=0;// Return first byte ptr for direct access

    virtual void   __stdcall ReadBits  (int aBitAddr, int aBitSize, void *aDst)=0;
    virtual void   __stdcall WriteBits (int aBitAddr, int aBitSize, void *aSrc)=0;
    virtual void   __stdcall WriteBytes(int aBitAddr, int aBitSize, void *aSrc)=0;

    virtual void   __stdcall ReadStr  (int aBitAddr, int aBitSize, char *aDst)=0;
    virtual void   __stdcall WriteStr  (int aBitAddr, int aBitSize, char *aDst)=0;

    virtual void   __stdcall Readln  (void *aDst)=0; // write all!
    virtual void   __stdcall Writeln (void *aSrc)=0; // write all - Optimized!

    virtual bool   __stdcall LoadFromFile(char *aFileName)=0;
};

interface IModel;
interface IHLCCAD : public IUnknown{
    public:
    virtual bool   __stdcall LinkFault()=0;
    virtual void   __stdcall ErrorMsg(int Code,void *Param)=0;
    virtual bool   __stdcall TerminationOn()=0;
    virtual HWND   __stdcall MainHandle()=0;
//    virtual void   __stdcall CallSyn(IModel AModel,int AParam)=0;
    virtual __int64 __stdcall GetTime()=0; // текущее модельное время
    virtual void   __stdcall GetDeviceParam(char *S,void **Data,int &Size)=0;

    // Contacts parameters
    virtual char * __stdcall GetContactName(void *Contact)=0;
    virtual unsigned short __stdcall GetContactCType(void *Contact)=0; // ctXXXX
    virtual unsigned short __stdcall GetContactMType(void *Contact)=0; // mtXXXX
    virtual unsigned short __stdcall GetContactPType(void *Contact)=0; // ptXXXX

    virtual __int64  __stdcall GetDeviceDelay()=0;
    virtual int   __stdcall GetContactDim(void *Contact)=0;
//    virtual int    __stdcall GetContactRWOptions(void *C)=0; // flRead, flWrite, flReadWrite
//    virtual void   __stdcall InsertContact(char *AName, int ADim, void *PContact,int AOptions)=0;
    virtual int    __stdcall GetContactCount()=0;
    virtual void * __stdcall GetContact(char *Name)=0;
    virtual void * __stdcall GetContactAt(int i)=0;
    virtual char * __stdcall GetContactValue(void *Contact)=0;
    virtual char * __stdcall GetValidContactValue(void *Contact)=0;
    virtual void   __stdcall SetContactValue(void *Contact,char *Value)=0;
    virtual void   __stdcall SetZ(void *Contact)=0;
//    virtual void   __stdcall LinkContacts(void *C1,void *C2,bool SetLink)=0;

    // Memory parameters
    virtual void   __stdcall ReadBytes(int Addr,int Count,void *Buf)=0;
    virtual void   __stdcall WriteBytes(int Addr,int Count,void *Buf)=0;
    virtual int    __stdcall LoadMemoryFromTextFile(int ACapacity, char *AName)=0;

    virtual int    __stdcall CreateMemory(int Size,char *Name)=0;
    virtual int    __stdcall mLoadMemoryFromTextFile(int Index,int ACapacity,char *AName)=0;
    virtual char * __stdcall mReadValue(int Index,int Addr,int Count)=0;
    virtual void   __stdcall mWriteValue(int Index,int Addr,char *Value)=0;
    virtual void   __stdcall mReadBytes(int Index,int Addr,int Count,void *Buf)=0;
    virtual void   __stdcall mWriteBytes(int Index,int Addr,int Count,void *Buf)=0;

    // Values parameters
    virtual void * __stdcall CreateValue(char *AName,int AAddr,int ASize,int AType)=0;
    virtual void * __stdcall mCreateValue(int Index,char *AName,int AAddr,int ASize,int AType)=0;
    virtual char * __stdcall ReadValue(int Addr,int Count)=0;
    virtual void   __stdcall WriteValue(int Addr,char * Value)=0;

    // VHDL support
    virtual void   __stdcall InsertVHDLString(char *S)=0;
    virtual int    __stdcall GetVHDLOptions()=0;

    // Global
    virtual char * __stdcall GetProjectPath()=0;
//    virtual void   __stdcall FreePChar(char *P)=0;
    virtual void   __stdcall SaveMemFileAsHex(char *SourceFileName,char *DestFileName)=0;
    virtual int    __stdcall GetPosition()=0;
    virtual void   __stdcall SetPosition(int APos)=0;
    virtual int    __stdcall Seek(int Offset,unsigned short Origin)=0; // Origin: soFromBeginning, soFromCurrent,

    virtual void   __stdcall ReadBuffer(void *Dest,int Count)=0;    // Stream -> Dest
    virtual void   __stdcall WriteBuffer(void *Source,int Count)=0; // Source->Stream

    virtual void   __stdcall SetModelOptions(int AOptions)=0; // flOnTime,flOnChange,flCPU
    virtual THLCCADEvent __stdcall AddEvent(TModelEvent ME,int ALevel,__int64 Time)=0;
    virtual void   __stdcall DelEvent(THLCCADEvent HE);

    virtual void   __stdcall SetSubTime(__int64 ASubTime)=0;

// получить интерфейс доступа к трассе контакта
    virtual void   __stdcall GetContactInterface(void *AContact,IContact **aContact)=0;
// управление отображаемым временем
    virtual __int64 __stdcall GetViewTime()=0;
    virtual void   __stdcall SetViewTime(__int64 ATime)=0;
// получить путь к DLL модели
    virtual char * __stdcall GetModelPath()=0;
// получить имя файла-проекта, из которого корпус был перенесен на схему.
    virtual char * __stdcall GetSourceProjectName()=0;
// механизм сохранения и восстановления параметров моделью
    virtual void __stdcall SetDeviceParamValue(char *S,void *Value,int Size)=0;
    virtual void __stdcall SetDeviceParamData(char *S,void *Data,int Size)=0;
//  Procedure GetDeviceParam(S : PChar; Var Data : Pointer; Var Size : integer); stdcall;
    virtual void __stdcall GetDeviceParamData(char *S,void *Var,int *Size)=0;
    virtual void __stdcall Log(char *aMsg,bool aImmediately)=0;
    virtual unsigned int __stdcall GetHInstance()=0;

    virtual void __stdcall Idle()=0;

   // Memory access subset
   // Options: atRead = 256, atWrite = 512, atHide = 1024, - atRegister=1, atFlag=2, atBit=3, atMemory=4
   // NewMem memory with acRead access can be writed in OnCreate method only!
   //
   // Bit numeration for MemRead/MemWrite:
   //                    High   bit  Low    High     bit      Low    High bit
   //                   [7,6,5,4,3,2,1,0], [15,14,13,12,11,10,9,8], [23,22,...
   virtual void __stdcall MemNew (char *aName, int aBitSize, int aBitOffset, int aBPW, unsigned short aOptions, IMemory **IMem)=0;
   virtual void __stdcall MemReg (char *aName, void *Buffer, int aBitSize, int aBitOffset, int aBPW, unsigned short aOptions, IMemory **IMem)=0;

   virtual int __stdcall CheckFlag(int cfFlag)=0; // return 1-true, 0-false, -1-unknown flag
   virtual void __stdcall SetDeviceDelay(__int64 *aDelay)=0;
   virtual char * __stdcall GetVHDLoutputDir()=0;
   virtual char * __stdcall GetLanguage()=0; // get current language
   virtual int __stdcall GetCompileMode()=0; // mmUnknown, mmCheck,mmModeling,mmVHDLBuild
    };

// Интерфейс модели (Вызывается или Init+прочее+Done или VHDL###+Done)
interface IModel : public IUnknown{
    public:
    // Parameters
    virtual int    __stdcall Version()=0; // версия модели
    virtual bool   __stdcall Correct()=0;
    virtual long   __stdcall Options()=0;
    virtual long   __stdcall MemorySize()=0;
    // Execute
    virtual void   __stdcall AutoStart()=0;// AutoStart выз-ся во время 0
    virtual void   __stdcall OnChanged()=0;
    virtual __int64 __stdcall ExecAfter()=0;
    // Analyse
    virtual void   __stdcall AfterCreate()=0;
    virtual void   __stdcall ShowForms()=0;
    virtual void   __stdcall OnDestroy()=0;
    virtual int    __stdcall DizAssembler(void *Data,char **AsmLine)=0;
    virtual int    __stdcall GetInstrSize(void *Data)=0;
    virtual int    __stdcall GetMaxInstrLength()=0;
    virtual int    __stdcall IsInstructionRun()=0;
    virtual int    __stdcall GetCodeMemoryWordSize()=0;

    virtual void   __stdcall Save()=0;
    virtual void   __stdcall Load()=0;
    // VHDL
    virtual char * __stdcall VHDLGetName()=0;
    virtual void   __stdcall VHDLBuildDescribe()=0;
    virtual void   __stdcall VHDLLibraryDescribe()=0;

    virtual void   __stdcall SaveEvent(TModelEvent ME)=0;
    virtual TModelEvent __stdcall LoadEvent(THLCCADEvent HE)=0;
    virtual void   __stdcall  ExecEvent(TModelEvent ME)=0;
    };

/******************************************************************************\
\******************************************************************************/

// Для каждой модели должна быть такая функция!
typedef IModel* __stdcall (*TInit)(IHLCCAD *HLCCAD,int Action);
//  TInit = function(HLCCAD: IHLCCAD; Action: integer):IModel; stdcall;

const
  acModel  = 1,
  acVHDL   = 2,
  acDizAsm = 3;
/*
// Вспомогательные процедуры и функции.
  int mtToContactType(unsigned char mType);
  int ptToOutType(unsigned char pType);
  int ctToOutOptions(unsigned char cType);

  unsigned short ContactOptionsToWord(int cOptions);
  unsigned short ContactTypeToWord(int cType);
  unsigned short OutTypeToWord(int oType);

  AnsiString OutTypesToStr(int ATypes);
  AnsiString OutOptionsToStr(int ATypes);
  AnsiString OutOwnerTypesToStr(int ATypes);

  AnsiString StrToID(AnsiString S);
  procedure Log(AnsiSstrings S);

*/
#endif