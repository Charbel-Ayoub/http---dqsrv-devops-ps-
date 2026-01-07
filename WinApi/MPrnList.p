/* File: WinAPI\GPrList.p - Get Printers Lists Names and Ports */
{\dqprog\winapi\windows.i}

DEFINE VARIABLE pPrinterEnum  as MEMPTR NO-UNDO.
DEFINE VARIABLE pcbNeeded     as INTEGER NO-UNDO.
DEFINE VARIABLE pcReturned    as INTEGER NO-UNDO.
DEFINE VARIABLE RetValue      as INTEGER NO-UNDO.

DEFINE VARIABLE pPrinterInfo  as MEMPTR NO-UNDO.
DEFINE VARIABLE StructSize    as INTEGER INITIAL 84.

DEFINE VARIABLE i             as INTEGER NO-UNDO.
DEFINE VARIABLE lpPrinterName as MEMPTR  NO-UNDO.
DEFINE VARIABLE lpPortName    as MEMPTR  NO-UNDO.
DEFINE VARIABLE lpPortAll     as MEMPTR  NO-UNDO.
DEFINE VARIABLE j             as INTEGER NO-UNDO.
def var ibyte   as int   no-undo.
def var cString as char  no-undo.

  /* The first call to EnumPrinters is only to 
     get the required memory size */

   SET-SIZE(pPrinterEnum) = 30.  /* A default bobo value */

   Run EnumPrinters{&A} in hpApi(2, /* = PRINTER_ENUM_LOCAL */
                                 "", 
                                 2, 
                                 get-pointer-value(pPrinterEnum),
                                 get-size(pPrinterEnum), 
                                 OUTPUT pcbNeeded, 
                                 OUTPUT pcReturned, 
                                 OUTPUT RetValue).

   /* RetValue will now be FALSE (=error) because we did not
      supply enough memory. But at least we know now how much
      memory was required (pcbNeeded) and also how many printers
      were found (pcReturned) */
      
   /* no printers installed, then return (rare) */
   if pcbNeeded=0 then do:
      /* message "No printers found". */
      run DeAlloc.
      return "ERROR".
   end.

   /* Reset the size of pPrinterEnum to the correct size */
   SET-SIZE(pPrinterEnum) = 0.
   SET-SIZE(pPrinterEnum) = pcbNeeded.
    
   /* The second call actually fills the pPrinterEnum structure */

   Run EnumPrinters{&A} in hpApi(2,  /* = PRINTER_ENUM_LOCAL */
                                 "", 
                                 2,
                                 get-pointer-value (pPrinterEnum),
                                 get-size(pPrinterEnum), 
                                 OUTPUT pcbNeeded,
                                 OUTPUT pcReturned, 
                                 OUTPUT RetValue).

   /* pPrinterEnum holds a couple of PRINTER_INFO_2 records.
      the number of records is pcReturned.
      the number of bytes copied to pPrinterEnum is pcbNeeded.
      size of one PRINTER_INFO_2 record is 84 bytes.
   */
        
   do i=0 to pcReturned - 1 :       
        
      set-pointer-value(pPrinterInfo) = get-pointer-value(pPrinterEnum) + (i * StructSize).
      assign cString = "".
      do j = 0 to 83:
         iByte = get-byte(pPrinterInfo, j).
         assign cString = cString + chr(iByte).
      end. 
      Message i SKIP
              cString.
   end.

   /* Clean Up  */
   run DeAlloc.
   
procedure DeAlloc:
   SET-SIZE(pPrinterEnum) = 0.
end.
