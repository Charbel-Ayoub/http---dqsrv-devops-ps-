/*-------------------------------------------------------------------------- 
    File: util\BrwToXls.p
 Purpose: Save a browse content, as ExcelSheet 
  Syntax: 
----------------------------------------------------------------------------*/ 
DEF INPUT PARAMETER hBrwHndl     AS WIDGET-HANDLE NO-UNDO.

{incl\sysvar.i}
{incl\ExcelDef.i}

&SCOPED-DEFINE BROWSE-NAME    hBrwHndl

DEF VAR cColumns     AS CHAR          NO-UNDO.
DEF VAR iMaxRows     AS INT           NO-UNDO.
DEF VAR lCurrent     AS LOG           NO-UNDO.
DEF VAR cTitle       AS CHAR          NO-UNDO.
DEF VAR LC_Work   AS CHAR NO-UNDO. 
DEF VAR cFileName AS CHAR NO-UNDO. 
DEF VAR cTextFile AS CHAR NO-UNDO. 
DEF VAR li_ok     AS INT  NO-UNDO. 
DEF VAR ll_ok     AS LOG  NO-UNDO. 
DEF VAR iColumn   AS INT  NO-UNDO. 
DEF VAR iNbrRows  AS INT  NO-UNDO. 

DEF STREAM X-Stream. 
LC_Work = {&BROWSE-NAME}:PRIVATE-DATA.
IF LC_Work <> "" THEN DO:
   ASSIGN cColumns = ENTRY(1,LC_Work,"|")
          iMaxRows = INTEGER(ENTRY(2,LC_Work,"|"))
          lCurrent = (ENTRY(3,LC_Work,"|") = "yes")
          cTitle   = ENTRY(4,LC_Work,"|").
END.
ELSE DO:
   ASSIGN cColumns = ""
          iMaxRows = 0
          lCurrent = no
          cTitle   = "".
END.

cTitle = (IF cTitle = "" THEN "Browse Contents" ELSE cTitle).
IF iMaxRows > 10000 THEN DO:
   MESSAGE "You're exceeding the Maximum #Records!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "NBR-ROWS".
END.
ASSIGN iNbrRows  = 0
       iMaxRows  = (IF iMaxRows = 0 THEN 3000 ELSE iMaxRows).
cTextFile = GC_Dir + "\Browse.txt".
RUN CreateXLS (cTextFile). 

ASSIGN cFileName = GC_Dir + "BrwHdr.TXT".
OUTPUT STREAM X-STREAM TO VALUE(cFileName).
EXPORT STREAM X-Stream DELIMITER ","
       CAPS(GC_CoName)
       GC_UserID
       "d" + STRING(TODAY,"99/99/9999")
       "t" + STRING(TIME, "HH:MM:SS")
       cTitle.
OUTPUT STREAM X-STREAM CLOSE.

ASSIGN cSheetsList    = cFileName + "," + cTextFile
       cDestSheetCol  = "I,V"  /* Destination Sheet Column */
       cXLSNRec       = "1," +
                        TRIM(String((iNbrRows + 3),">>>>>9"))  /* #Records */
       cOrgXLS     = "util\AnyBrowse.xls"
       cXLSFile    = GC_Dir + "\Browse.xls"
       cXLSCaption = "Browse Contents"
       iXLSSetupSheet  = 3
       iHideSheetsFrom = 2
       lXLSDelFiles    = no.
RUN CreateExcel.

RETURN RETURN-VALUE.


PROCEDURE CreateXLS :
DEF INPUT  PARAMETER ic_file  AS CHAR   NO-UNDO.

DEF VAR                 lh_browse       AS HANDLE                   NO-UNDO. 
DEF VAR                 lh_widg         AS HANDLE                   NO-UNDO. 
DEF VAR                 lc_file         AS CHAR                     NO-UNDO. 
DEF VAR                 cLine           AS CHAR FORMAT  "x(256)"    NO-UNDO. 
  
ASSIGN lc_file = ic_file . 
OUTPUT STREAM X-Stream TO VALUE(lc_file) . 
       
/*** START BROWSE PROCESSING ***/
  ASSIGN ll_ok = (IF lCurrent THEN {&BROWSE-NAME}:SELECT-FOCUSED-ROW()
                              ELSE {&BROWSE-NAME}:SELECT-ROW(1))
         cLine  = ""
         lh_browse = {&BROWSE-NAME}. 
  IF NOT ll_ok THEN RETURN "NO-DATA".
     /* MESSAGE "Browse Handle:" lh_Browse. */
  IF NOT VALID-HANDLE( lh_browse ) THEN RETURN "NO-BROWSE". 
     /* MESSAGE "Browse Handle:" lh_Browse "IS VALID". */
  lh_widg = lh_browse:FIRST-COLUMN. 
  /* MESSAGE "Browse Handle:FIRST-COLUMN IS VALID". */
  IF NOT VALID-HANDLE( lh_widg )   THEN RETURN "NO-COLUMNS". 

  ASSIGN lh_widg  = lh_browse:FIRST-COLUMN
         hXLSParentHndl = lh_browse:FRAME
         ll_ok    = (IF lCurrent THEN {&BROWSE-NAME}:SELECT-FOCUSED-ROW()
                                 ELSE {&BROWSE-NAME}:SELECT-ROW(1))
         cLine = ""
         li_ok    = 1
         iColumn  = 1. 
  REPEAT : 
     IF NOT VALID-HANDLE( lh_widg ) THEN LEAVE. 
     IF cColumns <> "" AND
        LOOKUP(TRIM(STRING(iColumn)), cColumns) = 0 THEN DO:
        ASSIGN lh_widg = lh_widg :NEXT-COLUMN
               iColumn = iColumn + 1.
        NEXT.
     END.
     ASSIGN cLine = cLine + "," +
                    '"' + (IF lh_widg:LABEL <> ? THEN REPLACE(lh_widg:LABEL,"!", " ") ELSE "") + '"'
            lh_widg = lh_widg :NEXT-COLUMN
            li_ok   = li_ok + 1
            iColumn = iColumn + 1.
     IF li_ok > 100 THEN LEAVE. 
  END. /*do column*/ 
  PUT STREAM X-Stream UNFORMATTED SUBSTR(cLine,2) SKIP.

  DO WHILE ll_ok AND 
           (iNbrRows < iMaxRows):
     ASSIGN lh_widg  = lh_browse :FIRST-COLUMN
            cLine = ""
            li_ok    = 1
            iColumn  = 1.
     DO WHILE VALID-HANDLE( lh_widg ):
        IF cColumns <> "" AND
           LOOKUP(TRIM(STRING(iColumn)), cColumns) = 0 THEN DO:
           ASSIGN lh_widg = lh_widg :NEXT-COLUMN
                  iColumn = iColumn + 1.
           NEXT.
        END.
        IF lh_widg:DATA-TYPE BEGINS "INT" OR 
           lh_widg:DATA-TYPE BEGINS "DEC" THEN
           cLine = cLine + ','  + REPLACE(lh_widg:SCREEN-VALUE,",","").
        ELSE
           cLine = cLine + ',"' + REPLACE(lh_widg:SCREEN-VALUE,","," ") + '"'.
        ASSIGN lh_widg  = lh_widg :NEXT-COLUMN
               li_ok    = li_ok + 1
               iColumn  = iColumn + 1.
        IF li_ok > 100 THEN LEAVE. 
     END. /*do column*/ 
     PUT STREAM X-Stream UNFORMATTED SUBSTR(cLine,2) SKIP.     
     ASSIGN iNbrRows = iNbrRows + 1
            ll_ok = {&BROWSE-NAME}:SELECT-NEXT-ROW(). 
     PROCESS EVENTS. 
  END. 
     
  PUT STREAM X-Stream UNFORMATTED '" "' SKIP. 
  PUT STREAM X-Stream UNFORMATTED 
      '"' + TRIM(STRING(iNbrRows,">>>,>>9")) + ' Records were Printed."' SKIP. 

OUTPUT STREAM X-Stream CLOSE . 
RETURN "". 
END PROCEDURE. 

{incl\ExclProc.i}
