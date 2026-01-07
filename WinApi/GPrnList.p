/* File: WinAPI\GPrList.p - Get Printers Lists Names and Ports */
{\dqprog\winapi\windows.i}

DEF OUTPUT PARAMETER pcPrinterNames AS CHAR NO-UNDO. /* as List */
DEF OUTPUT PARAMETER pcPrinterPorts AS CHAR NO-UNDO. /* as List */

DEFINE VARIABLE pPrinterEnum  as MEMPTR NO-UNDO.
DEFINE VARIABLE pcbNeeded     as INTEGER NO-UNDO.
DEFINE VARIABLE pcReturned    as INTEGER NO-UNDO.
DEFINE VARIABLE RetValue      as INTEGER NO-UNDO.

DEFINE VARIABLE pPrinterInfo  as MEMPTR NO-UNDO.
DEFINE VARIABLE StructSize    as INTEGER INITIAL 84.

DEFINE VARIABLE i             as INTEGER NO-UNDO.
DEFINE VARIABLE lpPrinterName as MEMPTR  NO-UNDO.
DEFINE VARIABLE lpPortName    as MEMPTR  NO-UNDO.

  ASSIGN pcPrinterNames = ""
         pcPrinterPorts = "".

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
     
      /* the second LONG field in the PRINTER_INFO_2 structure is 
         a pointer to a string holding the printer name */
      set-pointer-value(lpPrinterName) = get-long(pPrinterInfo, 5).

      /* the 4th LONG field in the PRINTER_INFO_2 structure is 
         a pointer to a string holding the port name */
      set-pointer-value(lpPortName)    = get-long(pPrinterInfo,13).
      ASSIGN pcPrinterNames = pcPrinterNames + "," + get-string(lpPrinterName,1)
             pcPrinterPorts = pcPrinterPorts + "," + get-string(lpPortName,1).
      /*
      message "printername=" get-string(lpPrinterName,1) skip
              "portname="    get-string(lpPortName,1)
               view-as alert-box. */
   end.
   ASSIGN pcPrinterNames = SUBSTR(pcPrinterNames,2)
          pcPrinterPorts = SUBSTR(pcPrinterPorts,2).

   /* Clean Up  */
   run DeAlloc.
   
procedure DeAlloc:
   SET-SIZE(pPrinterEnum) = 0.
end.
