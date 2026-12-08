unit uViewItems_TLB;

// ************************************************************************ //
// WARNING                                                                    
// -------                                                                    
// The types declared in this file were generated from data read from a       
// Type Library. If this type library is explicitly or indirectly (via        
// another type library referring to this type library) re-imported, or the   
// 'Refresh' command of the Type Library Editor activated while editing the   
// Type Library, the contents of this file will be regenerated and all        
// manual modifications will be lost.                                         
// ************************************************************************ //

// PASTLWTR : $Revision:   1.88  $
// File generated on 01.06.2002 18:34:18 from Type Library described below.

// *************************************************************************//
// NOTE:                                                                      
// Items guarded by $IFDEF_LIVE_SERVER_AT_DESIGN_TIME are used by properties  
// which return objects that may need to be explicitly created via a function 
// call prior to any access via the property. These items have been disabled  
// in order to prevent accidental use from within the object inspector. You   
// may enable them by defining LIVE_SERVER_AT_DESIGN_TIME or by selectively   
// removing them from the $IFDEF blocks. However, such items must still be    
// programmatically created via a method of the appropriate CoClass before    
// they can be used.                                                          
// ************************************************************************ //
// Type Lib: W:\HLCCAD\Global\uViewItems.tlb (1)
// IID\LCID: {DCFD0123-2C5C-4018-A738-83D3CDFAAC35}\0
// Helpfile: 
// DepndLst: 
//   (1) v2.0 stdole, (C:\WINDOWS\System32\stdole2.tlb)
//   (2) v4.0 StdVCL, (C:\WINDOWS\System32\STDVCL40.DLL)
// ************************************************************************ //
{$TYPEDADDRESS OFF} // Unit must be compiled without type-checked pointers. 
interface

uses Windows, ActiveX, Classes, Graphics, OleServer, OleCtrls, StdVCL;

// *********************************************************************//
// GUIDS declared in the TypeLibrary. Following prefixes are used:        
//   Type Libraries     : LIBID_xxxx                                      
//   CoClasses          : CLASS_xxxx                                      
//   DISPInterfaces     : DIID_xxxx                                       
//   Non-DISP interfaces: IID_xxxx                                        
// *********************************************************************//
const
  // TypeLibrary Major and minor versions
  uViewItemsMajorVersion = 1;
  uViewItemsMinorVersion = 0;

  LIBID_uViewItems: TGUID = '{DCFD0123-2C5C-4018-A738-83D3CDFAAC35}';

  IID_IViewItem: TGUID = '{57805E22-45C1-47C9-9F06-2BB81729D988}';
  IID_IViewEnum: TGUID = '{739A5231-FC64-441D-B63B-93EB5D21B636}';
type

// *********************************************************************//
// Forward declaration of types defined in TypeLibrary                    
// *********************************************************************//
  IViewItem = interface;
  IViewEnum = interface;
  IViewEnumDisp = dispinterface;

// *********************************************************************//
// Declaration of structures, unions and aliases.                         
// *********************************************************************//
  PUserType1 = ^TGUID; {*}

  trect = packed record
    top: SYSINT;
    left: SYSINT;
    bottom: SYSINT;
    right: SYSINT;
  end;


// *********************************************************************//
// Interface: IViewItem
// Flags:     (0)
// GUID:      {57805E22-45C1-47C9-9F06-2BB81729D988}
// *********************************************************************//
  IViewItem = interface(IUnknown)
    ['{57805E22-45C1-47C9-9F06-2BB81729D988}']
    function  CreateView(ParentHWND: SYSINT): HResult; stdcall;
    function  GetBounds(out rect: TGUID): HResult; stdcall;
    function  SetBounds(var rect: TGUID): HResult; stdcall;
    function  SetScale(value: Double): HResult; stdcall;
    function  SetVisible(Cmd: Byte; var value: Byte): HResult; stdcall;
  end;

// *********************************************************************//
// Interface: IViewEnum
// Flags:     (4416) Dual OleAutomation Dispatchable
// GUID:      {739A5231-FC64-441D-B63B-93EB5D21B636}
// *********************************************************************//
  IViewEnum = interface(IDispatch)
    ['{739A5231-FC64-441D-B63B-93EB5D21B636}']
    procedure GetCount(out value: SYSINT); safecall;
    procedure GetDescribe(idx: SYSINT; out describe: PChar; out id: TGUID); safecall;
  end;

// *********************************************************************//
// DispIntf:  IViewEnumDisp
// Flags:     (4416) Dual OleAutomation Dispatchable
// GUID:      {739A5231-FC64-441D-B63B-93EB5D21B636}
// *********************************************************************//
  IViewEnumDisp = dispinterface
    ['{739A5231-FC64-441D-B63B-93EB5D21B636}']
    procedure GetCount(out value: SYSINT); dispid 1;
    procedure GetDescribe(idx: SYSINT; out describe: {??PChar} OleVariant; 
                          out id: {??TGUID} OleVariant); dispid 2;
  end;

implementation

uses ComObj;

end.
