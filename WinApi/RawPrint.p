/* Purpose: Dump raw data to printer
   Suppose you have a file that contains printer control codes, and now you 
   want to send this file to a printer. The file may have been created by a 
   report engine when the port was set to "FILE:". 
   The following procedure copies the file to a printer. 
   This example will send file to printer even if in printer properties port 
   is FILE:
   This is because variable OutFileName = "", but it can be changed to a 
   filename or perhaps even to a UNC-name for a printer. 

   Notes: The procedure fails if the printer is a local printer and not a 
          network printer. For local printers the variable OutFileName need to 
          be initialized to the value of the device associated to printer 
          (i.e. LPT1:). 
          For retrieving the port name associated to the printer you can use the 
          procedure specified in 'Get a list of available printers'. 

*/
DEFINE INPUT PARAMETER PrinterName AS CHAR NO-UNDO. /* As set in Printer properties */
DEFINE INPUT PARAMETER FileName AS CHAR NO-UNDO.


DEFINE VARIABLE x AS INT NO-UNDO.
DEFINE VARIABLE hPrinter AS INT NO-UNDO.
DEFINE VARIABLE hFile AS INT NO-UNDO.
DEFINE VARIABLE pBuf AS MEMPTR NO-UNDO.
DEFINE VARIABLE FileSize AS INT NO-UNDO.
DEFINE VARIABLE iSize AS INT NO-UNDO.
DEFINE VARIABLE xSize AS INT NO-UNDO.
DEFINE VARIABLE pFileName AS MEMPTR NO-UNDO.
DEFINE VARIABLE OutFileName AS CHAR  NO-UNDO.
DEFINE VARIABLE pOutFileName AS MEMPTR NO-UNDO.
DEFINE VARIABLE DataType AS CHAR  NO-UNDO.
DEFINE VARIABLE pDataType AS MEMPTR NO-UNDO.
DEFINE VARIABLE pDocInfo AS MEMPTR NO-UNDO.

   RUN OpenPrinterA (PrinterName,output hPrinter,0, output x).
   IF x = 0
   THEN MESSAGE "Error opening printer: " PrinterName VIEW-AS ALERT-BOX.
   ELSE DO:
     RUN CreateFileA (FileName , -2147483648,0,0,3,128,0,output hFile). /* -2147483648 = $80000000 */
     IF hFile = -1
     THEN MESSAGE "Error opening file: " FileName VIEW-AS ALERT-BOX.
     ELSE DO:
       RUN GetFileSize (hFile,0,output FileSize).
       IF FileSize = -1
       THEN MESSAGE "Wrong file size" VIEW-AS ALERT-BOX.
       ELSE DO:
         SET-SIZE(pBuf) = FileSize.

         RUN ReadFile(hFile,pBuf,FileSize,output iSize,0, output x).
         IF x = 0
         THEN MESSAGE "Error reading file: " FileName VIEW-AS ALERT-BOX.
         ELSE DO:
           IF iSize = 0
           THEN MESSAGE "Attempt to read beyond end of file:" FileName VIEW-AS ALERT-BOX.
           ELSE DO:
             OutFileName = "".
             DataType = "RAW".
             SET-SIZE(pDocInfo) = 12.
             SET-SIZE(pFileName) = length(FileName) + 1.
             PUT-STRING(pFileName,1) = FileName.
             SET-SIZE(pOutFileName) = length(OutFileName) + 1.
             PUT-STRING(pOutFileName,1) = OutFileName.
             SET-SIZE(pDataType) = length(DataType) + 1.
             PUT-STRING(pDataType,1) = DataType.
             PUT-LONG(pDocInfo,1) = get-pointer-value(pFileName).
             PUT-LONG(pDocInfo,5) = get-pointer-value(pOutFileName).
             PUT-LONG(pDocInfo,9) = get-pointer-value(pDataType).

             RUN StartDocPrinterA (hPrinter,1,pDocInfo,output x).
             IF x = 0 THEN DO:
                 RUN GetLastError(output x).
                 MESSAGE "Error : " x VIEW-AS ALERT-BOX.
             END.

             RUN WritePrinter(hPrinter,pBuf,iSize,output xSize,output x).
             IF x = 0 THEN DO:
                 RUN GetLastError(output x).
                 MESSAGE "Error writing to printer: " PrinterName iSize xsize x VIEW-AS ALERT-BOX.
             END.

             RUN EndDocPrinter(hPrinter,output x).
           END.
         END.
       END.
       RUN CloseHandle(hFile,output x).
       IF x = 0 THEN MESSAGE "Error closing file: " FileName.
     END.


     RUN ClosePrinter(hPrinter,output x).
     IF x = 0
     THEN MESSAGE "Error closing printer: " PrinterName VIEW-AS ALERT-BOX.
   END.
    
   SET-SIZE(pBuf) = 0.
   SET-SIZE(pDocInfo) = 0.
   SET-SIZE(pFileName) = 0.
   SET-SIZE(pOutFileName) = 0.
   SET-SIZE(pDataType) = 0.


/******************/
/* DLL Procedures */
/******************/
PROCEDURE GetLastError EXTERNAL "kernel32.dll" :
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE StartDocPrinterA EXTERNAL "winspool.drv" :
    DEFINE INPUT PARAMETER hPrinter AS LONG.
    DEFINE INPUT PARAMETER Level AS LONG.
    DEFINE INPUT PARAMETER pDocInfo AS MEMPTR.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE EndDocPrinter EXTERNAL "winspool.drv" :
    DEFINE INPUT PARAMETER hPrinter AS LONG.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE CreateFileA EXTERNAL "kernel32.dll" :
    DEFINE INPUT PARAMETER lpFileName AS CHAR.
    DEFINE INPUT PARAMETER dwDesiredAccess AS LONG.
    DEFINE INPUT PARAMETER dwShareMode AS LONG.
    DEFINE INPUT PARAMETER lpSecurityAttributes AS LONG.
    DEFINE INPUT PARAMETER dwCreationDistribution AS LONG.
    DEFINE INPUT PARAMETER dwFlagsAndAttributes AS LONG.
    DEFINE INPUT PARAMETER hTemplateFile AS LONG.
    DEFINE RETURN PARAMETER hFile AS LONG.
END PROCEDURE.

PROCEDURE ReadFile EXTERNAL "kernel32.dll" :
    DEFINE INPUT PARAMETER hFile AS LONG.
    DEFINE INPUT PARAMETER lpBuffer AS MEMPTR.
    DEFINE INPUT PARAMETER nNumberOfBytesToRead AS LONG.
    DEFINE OUTPUT PARAMETER  lpNumberOfBytesRead AS LONG.
    DEFINE INPUT PARAMETER lpOverlapped AS LONG.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE WritePrinter EXTERNAL "winspool.drv" :
    DEFINE INPUT PARAMETER hPrinter AS LONG.
    DEFINE INPUT PARAMETER  pBuf AS MEMPTR.
    DEFINE INPUT PARAMETER cbBuf AS LONG.
    DEFINE output PARAMETER lpdwWritten AS LONG.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE OpenPrinterA EXTERNAL "winspool.drv" :
    DEFINE INPUT PARAMETER pPrinterName AS CHAR.
    DEFINE OUTPUT PARAMETER phPrinter AS LONG.
    DEFINE INPUT PARAMETER pDefault AS LONG.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE ClosePrinter EXTERNAL "winspool.drv" :
    DEFINE INPUT PARAMETER hPrinter AS LONG.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.

PROCEDURE GetFileSize EXTERNAL "kernel32.dll" :
    DEFINE INPUT PARAMETER hFile AS LONG.
    DEFINE INPUT PARAMETER lpFileSizeHigh AS LONG.
    DEFINE RETURN PARAMETER FileSize AS LONG.
END PROCEDURE.

PROCEDURE CloseHandle EXTERNAL "kernel32.dll" :
    DEFINE INPUT PARAMETER hObject AS LONG.
    DEFINE RETURN PARAMETER x AS LONG.
END PROCEDURE.
