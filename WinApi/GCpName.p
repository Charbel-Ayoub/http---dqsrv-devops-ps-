/* File: WinAPI\GCpName.p - Get Computer Name */
DEF OUTPUT PARAMETER pcComputerName AS CHAR NO-UNDO.

DEFINE VARIABLE chrComputerName AS CHARACTER NO-UNDO FORMAT "X(16)".
DEFINE VARIABLE intBufferSize   AS INTEGER   NO-UNDO INITIAL 16.
DEFINE VARIABLE intResult       AS INTEGER   NO-UNDO.
DEFINE VARIABLE ptrToString     AS MEMPTR    NO-UNDO.

PROCEDURE GetComputerNameA EXTERNAL "KERNEL32.DLL":
    DEFINE OUTPUT       PARAMETER ptrToString     AS MEMPTR.
    DEFINE INPUT-OUTPUT PARAMETER intBufferSize   AS LONG.
    DEFINE RETURN       PARAMETER intResult       AS SHORT.
END PROCEDURE.

SET-SIZE(ptrToString) = 16.

RUN GetComputerNameA (OUTPUT       ptrToString,
                      INPUT-OUTPUT intBufferSize,
                      OUTPUT       intResult).

IF intResult = 1 THEN DO:
   ASSIGN chrComputerName = GET-STRING(ptrToString,1)
          pcComputerName  = chrComputerName.
   SET-SIZE(ptrToString) = 0.
   RETURN "".
END.
ELSE DO:
   ASSIGN pcComputerName  = "Unknown".
   SET-SIZE(ptrToString) = 0.
   RETURN "ERROR".
END.



