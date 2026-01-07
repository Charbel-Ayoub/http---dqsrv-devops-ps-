/* File: WinAPI\GPrName.p - Get Printer Name */
DEF OUTPUT PARAMETER pcPrinterName AS CHAR NO-UNDO.
DEF VAR PrinterName AS CHAR NO-UNDO.
   LOAD "System" BASE-KEY "HKEY_CURRENT_CONFIG".
   USE "System".
   GET-KEY-VALUE SECTION "CurrentControlSet\Control\Print\Printers"
       KEY "default" VALUE PrinterName.
   UNLOAD "System".
   ASSIGN pcPrinterName = PrinterName.
RETURN "".
