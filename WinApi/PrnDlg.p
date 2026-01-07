/********************************************************************
  name        : WinAPI\PrnDlg.p
  author      : Johan Bouduin
  date        : 13/02/1998
  purpose     : get printers
  syntax      : run WinAPI\PrnDlg
  parameters  : input PC_PRINTER_NAME as character
                input PH_CALLER as handle
  internal procedures : 
                PROC_FREEMEM : de-allocate reserved memory
  internal functions :
  external functions :
                OpenPrinter "winspool.drv"
                ClosePrinter "winspool.drv"
                PrinterProperties "winspool.drv"
  modifications :
*********************************************************************/
&scoped-define A A

/***** Parameter definitions ****************************************/
  define input parameter PC_PRINTER_NAME as character no-undo.
  define input parameter PH_CALLER       as handle no-undo.

/***** Variable definitions *****************************************/
  define variable VM_PRINTER_HANDLE as memptr no-undo.
  define variable VI_RETURN_VALUE   as integer no-undo.
  define variable VM_PRINTER_NAME   as memptr no-undo.
  define variable VM_DEFAULTS       as memptr no-undo.
  
/***** External procedures ******************************************/

procedure OpenPrinter{&A} EXTERNAL "winspool.drv" :
   define input  parameter PC_PRINTER_NAME   as char.       
   define input  parameter VM_PRINTER_HANDLE as long.        
   define input  parameter VM_DEFAULTS       as long.       
   define return parameter VI_RETURN_VALUE   as short.
end procedure.

procedure ClosePrinter external "winspool.drv" :
  define input  parameter VH_PRINTER_HANDLE as long.
  define return parameter VI_RETURN_VALUE   as short.
end procedure.

procedure PrinterProperties EXTERNAL "winspool.drv" :
  define input  parameter VH_PARENT         as long.
  define input  parameter VH_PRINTER_HANDLE as long.
  define return parameter VI_RETURN_VALUE   as short.
end procedure.  

/***** Main-block ***************************************************/
do:

  /***** get a printer handle ***************************************/
  set-size(VM_PRINTER_HANDLE) = 4. 
  run OPENPRINTER{&A}(
    input PC_PRINTER_NAME,
    input get-pointer-value(VM_PRINTER_HANDLE),
    input get-pointer-value(VM_DEFAULTS),
    output VI_RETURN_VALUE).

  if  VI_RETURN_VALUE eq 0
  then do:
    message "An error occurred while trying to open the printer"
      view-as alert-box error.
    return "OPEN-ERROR".
  end.

  /***** call printerproperties *************************************/
  run PRINTERPROPERTIES(
    input PH_CALLER:HWND,
    input get-long(VM_PRINTER_HANDLE,1),
    output VI_RETURN_VALUE).

  /***** close the printer ******************************************/
  run CLOSEPRINTER(
    input get-long(VM_PRINTER_HANDLE,1),
    output VI_RETURN_VALUE).    
  if  VI_RETURN_VALUE eq 0
  then do:
    message "An error occurred while trying to close the printer"
      view-as alert-box error.
    return "CLOSE-ERROR".
  end.
  run PROC_FREEMEM.
  return "".
end.

/***** internal procedures ******************************************/
   
procedure PROC_FREEMEM:   
  SET-SIZE(VM_PRINTER_HANDLE) = 0. 
end.
