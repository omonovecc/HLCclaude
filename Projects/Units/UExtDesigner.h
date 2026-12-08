/////////////////////////////////////
// Modified: 02.02.2000            //
// Owner   : Litvinov              //
/////////////////////////////////////
#ifndef UExtDesigner.h
#define UExtDesigner.h

#include <windows.h>

// Memory parameters
const
  mtRandom = 0,
  mtByte   = 1,
  mt16     = 2,
  mt32     = 3;

// Connect parameters
const
  ltLine     = 0,
  ltBus      = 1;

// Direction
const
  drUp    = 0,
  drDown  = 1,
  drLeft  = 2,
  drRight = 3;

// Contact types
const
  // Model types
  mtIn     = 0,
  mtOut    = 1,
  mtBi     = 2,

  // Phisical types
  hptNone   = 0, // Normal
  ptZ      = 1, // Z state
  ptOC     = 2, // Open collector
  ptOE     = 3, // Open emmiter

  // Contact types
  ctLine   = 0, // Normal
  ctDOT    = 1, // Inverse
  ctClk    = 2, // Falling edge
  ctDOTClk = 3, // Risinge edge
  ctBus    = 4, // Bus
  ctDOTBus = 5; // Inverse bus

// Corpus parameters (Flags)
const
  cfReference    =  1, // Reference on corpus
  cfVHDLAbsent   =  2, // Is have VHDL description
  cfNotModeling  =  4; // Not modeling

// Corpus model type
const
  dmScheme   = 1, // Scheme model
  dmDLL      = 2, // DLL model
  dmBlackBox = 4; // Black box

// Corpus parameter types and options
const
  cptString     = 0,
  cptNumber     = 1,
  cptTime       = 2,
  cptValue      = 3,
  cptEnumerate  = 4,
  cptText       = 5,
  cptFileName   = 6,
  cptAssembler  = 7,
  cptLogical    = 8,
  cptExternal   = 9,

  dpoOnMenu     = 1;

const
  // Size of grid in pixels
  Step = 18;


  // Text on the corpus
  interface ICorpusText: public IUnknown{
    // Interface version
    virtual int    __stdcall GetVersion()=0;
    // Text
    virtual char * __stdcall GetText()=0;
    virtual void   __stdcall SetText(char *S)=0;
    // Position of text by top-left corner of corpus
    virtual TPoint __stdcall GetPosition()=0;
    virtual void   __stdcall SetPosition(TPoint P)=0;
    // Size of text
    virtual int    __stdcall GetSize()=0;
    virtual void   __stdcall SetSize(int S)=0;
    // Color of text (TColor)
    virtual int    __stdcall GetColor()=0;
    virtual void   __stdcall SetColor(int S)=0;
    // Style of text (TFontStyles)
    virtual TFontStyles __stdcall GetStyle()=0;
    virtual void   __stdcall SetStyle(TFontStyles S)=0;
    // Get Index (for ICorpus.DelText)
    virtual void   __stdcall GetIndex()=0;
  };

  // Corpus (scheme) contact
  interface IContact: public IUnknown{
    // Interface version
    virtual int    __stdcall GetVersion()=0;
    // Caption of contact (visible name)
    virtual char * __stdcall GetCaption()=0;
    virtual void   __stdcall SetCaption(char *S)=0;
    // Name of contact (modeling name)
    virtual char * __stdcall GetName()=0;
    virtual void   __stdcall SetName(char *S)=0;
    // Link name of contact
    virtual char * __stdcall GetLinkName()=0;
    virtual void   __stdcall SetLinkName(char *S)=0;
    // Contacts types (ctXXXX,mtXXXX,ptXXXX)
    virtual unsigned char __stdcall GetCType()=0;
    virtual void   __stdcall SetCType(unsigned char S)=0;
    virtual unsigned char __stdcall GetMType()=0;
    virtual void   __stdcall SetMType(unsigned char S)=0;
    virtual unsigned char __stdcall GetPType()=0;
    virtual void   __stdcall SetPType(unsigned char S)=0;
    // Position of contact
      // if contact on corpus
        //   X  - side of corpus (drXXXX)
        //   Y  - number of position on corpus
      // if contact on scheme
        //   X,Y - position on scheme
    virtual TPoint __stdcall GetPosition()=0;
    virtual void   __stdcall SetPosition(TPoint S)=0;
    // Side
    //   For corpus - side of corpus (drXXXX)
    //   For scheme - direction of contact (drLeft,drRight)
    virtual int    __stdcall GetSide()=0;
    virtual void   __stdcall SetSide(int S)=0;
    //   Width - width of scheme contact
    virtual int    __stdcall GetWidth()=0;
    virtual void   __stdcall SetWidth(int S)=0;
    // Contacts dimension
    virtual int    __stdcall GetDimension()=0;
    virtual void   __stdcall SetDimension(int S)=0;
    // Contacts output value parameters
    // Notation
    virtual int    __stdcall GetNotation()=0;
    virtual void   __stdcall SetNotation(int S)=0;
    // Flags to use enumerate types
    virtual bool   __stdcall GetEnumEnable()=0;
    virtual void   __stdcall SetEnumEnable(bool S)=0;
    // Name of enumerates type
    virtual char * __stdcall GetEnumName()=0;
    virtual void   __stdcall SetEnumName(char *S)=0;
    // Position
    virtual TPoint __stdcall GetValuePosition()=0;
    virtual void   __stdcall SetValuePosition(TPoint S)=0;
    // Get Index (for ICorpus.DelContact)
    virtual int    __stdcall GetIndex()=0;
    // Edit parameters
    virtual bool   __stdcall DoEdit();
  };

  // Corpus parameter
  interface ICorpusParameter: public IUnknown{
    // Interface version
    virtual int    __stdcall GetVersion()=0;
    // Caption
    virtual char * __stdcall GetCaption()=0;
    virtual void   __stdcall SetCaption(char *S)=0;
    // Caption for button (external type)
    virtual char * __stdcall GetInfo()=0;
    virtual void   __stdcall SetInfo(char *S)=0;
    // Type of parameter
    virtual int    __stdcall GetType()=0;
    virtual void   __stdcall SetType(int S)=0;
    // Data (not visible)
    virtual void * __stdcall GetData()=0;
    virtual int    __stdcall GetDataSize()=0;
    virtual void   __stdcall SetData(void *P,int S)=0;
    // Value
    virtual void * __stdcall GetValue()=0;
    virtual int    __stdcall GetValueSize()=0;
    virtual void   __stdcall SetValue(void *P,int S)=0;
    // Text (string with #13#10)
    virtual char * __stdcall GetParams()=0;
    virtual void   __stdcall SetParams(char *S)=0;
    // Options (dptXXXX)
    virtual int    __stdcall GetOptions()=0;
    virtual void   __stdcall SetOptions(int S)=0;
    // Flag of default parameter
    virtual bool   __stdcall GetDefault()=0;
    virtual void   __stdcall SetDefault(bool S)=0;
    // "Before execute" name list
    virtual char * __stdcall GetBeforeList()=0;
    virtual void   __stdcall SetBeforeList(char *S)=0;
    // "After execute" name list
    virtual char * __stdcall GetAfterList()=0;
    virtual void   __stdcall SetAfterList(char *S)=0;
  };
interface IScheme;
  interface ICorpus: public IUnknown{
    // Interface version
    virtual int    __stdcall GetVersion()=0;
    // Corpus name
    virtual char * __stdcall GetName()=0;
    virtual void   __stdcall SetName(char *S)=0;
    // Help file
    virtual char * __stdcall GetHelpFile()=0;
    virtual void   __stdcall SetHelpFile(char *S)=0;
    // Comments
    virtual char * __stdcall GetComments()=0;
    virtual void   __stdcall SetComments(char *S)=0;
    // Model type (mtXXX)
    virtual int    __stdcall GetModelType()=0;
    virtual void   __stdcall SetModelType(int S)=0;
    // DLL model parameters
    virtual char * __stdcall GetDLLName()=0;
    virtual void   __stdcall SetDLLName(char *S)=0;
    virtual char * __stdcall GetDLLProc()=0;
    virtual void   __stdcall SetDLLProc(char *S)=0;
    // Bounds of corpus
    virtual TRect  __stdcall GetBounds()=0;
    virtual void   __stdcall SetBounds(TRect S)=0;
    // Left and right divider position (x - left, y - right)
    virtual TPoint __stdcall GetSides()=0;
    virtual void   __stdcall SetSides(TPoint P)=0;
    // Horizontal dividers
    //   Side - drLeft,drUp(long),drRight
    //   Pos  - position
    virtual bool   __stdcall GetBlocks(int Side,int Pos)=0;
    virtual void   __stdcall SetBlocks(int Side,int Pos,bool S)=0;
    virtual void   __stdcall ClearBlocks()=0;
    // Flags of corpus (cfXXXX)
    virtual int    __stdcall GetFlags()=0;
    virtual void   __stdcall SetFlags(int S)=0;
    // Delay of corpus
    virtual __int64 __stdcall GetDelay()=0;
    virtual void    __stdcall SetDelay(__int64 S)=0;
    // Memory parameters
    //   T - memory init parameter (mtXXXX)
    //   V - value
    virtual void    __stdcall GetMemoryParams(int *T,int *V)=0;
    virtual void    __stdcall SetMemoryParams(int T,int V)=0;

    // Parameters
    virtual int     __stdcall GetParameterCount()=0;
    virtual void    __stdcall GetParameter(int S,ICorpusParameter **P)=0;
    virtual void    __stdcall NewParameter(ICorpusParameter **P)=0;
    virtual void    __stdcall DelParameter(int S)=0;
    virtual void    __stdcall ClearParameters()=0;

    // Contacts
    virtual int     __stdcall GetContactCount()=0;
    virtual void    __stdcall GetContact(int S,IContact **C)=0;
    virtual void    __stdcall FindContact(char *S,IContact **C)=0;
    virtual void    __stdcall NewContact(IContact **C)=0;
    virtual void    __stdcall DelContact(int S)=0;
    virtual void    __stdcall ClearContacts()=0;

    // Texts
    virtual int     __stdcall GetTextCount()=0;
    virtual void    __stdcall GetText(int S,ICorpusText **T)=0;
    virtual void    __stdcall NewText(ICorpusText **T)=0;
    virtual void    __stdcall DelText(int S)=0;
    virtual void    __stdcall ClearTexts()=0;
    // Scheme
    virtual void    __stdcall GetScheme(IScheme **S)=0;
    virtual void    __stdcall EraseScheme()=0;
  };

  interface ISchemeConnect: public IUnknown{
    // Interface version
    virtual int     __stdcall GetVersion()=0;
    // Left and right or top and bottom position (only horizontal or vertical)
    virtual TRect   __stdcall GetPosition()=0;
    virtual void    __stdcall SetPosition(TRect R)=0;
    // Names
    virtual char * __stdcall GetLName()=0;
    virtual void   __stdcall SetLName(char *S)=0;
    virtual char * __stdcall GetRName()=0;
    virtual void   __stdcall SetRName(char *S)=0;
    // Line type (ltXXXX)
    virtual unsigned char __stdcall GetLineType()=0;
    virtual void   __stdcall SetLineType(unsigned char S)=0;
    // Linked contacts
    virtual void __stdcall GetLeftContact(IContact **C)=0;
    virtual void __stdcall GetRightContact(IContact **C)=0;
  };

  interface IScheme: public IUnknown{
    // Interface version
    virtual int    __stdcall GetVersion()=0;
    // Test file
    virtual char * __stdcall GetTestFile()=0;
    virtual void   __stdcall SetTestFile(char *S)=0;

    // Delete contacts, corpuses and connects
    virtual void   __stdcall ClearAll()=0;

    // Contacts
    virtual int    __stdcall GetContactCount()=0;
    virtual void   __stdcall GetContact(int S,IContact **C)=0;
    virtual void   __stdcall FindContact(char *S,IContact **C)=0;
    virtual void   __stdcall NewContact(IContact **C)=0;
    virtual void   __stdcall DelContact(int S)=0;
    virtual void   __stdcall ClearContacts()=0;

    // Connects
    virtual int    __stdcall GetConnectCount()=0;
    virtual void   __stdcall GetConnect(int S,ISchemeConnect **SC)=0;
    virtual void   __stdcall NewConnect(ISchemeConnect **SC)=0;
    virtual void   __stdcall DelConnect(int S)=0;
    virtual void   __stdcall ClearConnects()=0;

    // Corpuses
    virtual int    __stdcall GetCorpusCount()=0;
    virtual void   __stdcall GetCorpus(int S,ICorpus **C)=0;
    // Create new corpus
    // Note: before call GetScheme for new corpus you must call Save for current scheme
    virtual void   __stdcall NewCorpus(ICorpus **C)=0;
    // ProjectName - filename of project file (Standard.prj)
    // Name - name of corpus with folders (Logic\AND\AND8)
    virtual void   __stdcall AddCorpus(char *ProjectName,char *Name,ICorpus **C)=0;
    virtual void   __stdcall DelCorpus(int S)=0;
    virtual void   __stdcall ClearCorpuses()=0;

    // Save scheme
    virtual void   __stdcall Save()=0;
  };
#endif