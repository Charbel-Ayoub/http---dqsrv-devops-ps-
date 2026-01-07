/* Program: acc\reports\R-InvType.p
   Purpose: Invoices Type
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "Rec/Pay Types"
&SCOPED-DEFINE REP_DESC         "Receivables and Payables types"
&SCOPED-DEFINE REP_TABLE        CODES
&SCOPED-DEFINE WHERE-CLAUSE          
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       105
&SCOPED-DEFINE PAGE_LENGTH      100
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "acc\reports\"
&SCOPED-DEFINE PROG_NAME        "R-InvType.p"
&SCOPED-DEFINE REP_TEMP         "InvType.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/*&SCOPED-DEFINE TEST-MODE    yes    /* COMMENT THIS LINE TO IMPLEMENT */*/

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID    AS RECID NO-UNDO.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR REP-MSG1        AS CHAR                     NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                     NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR P_Filename AS CHAR  NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 100).

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR i               AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.
DEF VAR LC_Contd        AS CHAR                     NO-UNDO.
DEF VAR LC_PRODUCT      AS CHAR                     NO-UNDO INIT " ".
DEF VAR LC_PremType     AS CHAR                     NO-UNDO.
DEF VAR LC_ACC          AS CHAR                     NO-UNDO.
DEF VAR LC_ACC_PART     AS CHAR                     NO-UNDO.
DEF VAR LC_FIX          AS CHAR                     NO-UNDO.
DEF VAR LC_STRING       AS CHAR                     NO-UNDO.

/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR NO-UNDO.

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY
       LI_Nbr     = 0.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      AT 85
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "Payables/Receivables Types"   AT 35
          "Page:"                      AT 85
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        CODES.CODE         AT 8 COLUMN-LABEL "Code" FORMAT "X(8)"
        CODES.ENG_FULL          COLUMN-LABEL "Reference Description" FORMAT "X(40)"
        LC_ACC                  COLUMN-LABEL "Default G/L"  FORMAT "X(11)"
        LC_FIX                  COLUMN-LABEL "Fixed ?"   FORMAT "yes/"
        LC_ACC_PART             COLUMN-LABEL "G/L Begins"  
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

   FORM 
        ""                                 SKIP(1)
        "*** "         AT 5
        LC_String           FORMAT "X(20)" SKIP
        "--------------------------" AT 5 SKIP(1)
   WITH FRAME REP-GROUP  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX NO-LABELS USE-TEXT STREAM-IO.
        
   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

FOR EACH CODES
    WHERE CODES.Tbl_Name BEGINS "_INV-REFER-"  NO-LOCK
    BREAK BY CODES.TBL_NAME
          BY CODES.CODE:
      
    ASSIGN REP-MSG1 = ""
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9")).
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
    END.
    IF FIRST-OF(CODES.TBL_NAME) THEN DO:
       LC_STRING = TRIM(SUBSTRING(CODES.TBL_NAME,12,20)).
       IF LC_STRING = "P" THEN ASSIGN LC_STRING = "PAYABLES".
       ELSE ASSIGN LC_STRING = "RECEIVABLES".
       DISPLAY STREAM R-STREAM
         LC_STRING
         WITH FRAME REP-GROUP.
       DOWN STREAM R-STREAM  WITH FRAME REP-GROUP.
    END.
    ASSIGN LC_ACC = IF(CODES.Eng_Short =  "" ) THEN ("") ELSE (String(CODES.Eng_Short,"XX-XXX-XX.X"))
           LC_FIX = IF(CODES.Repl_With =  "yes" ) THEN ("yes") ELSE ("")
           LC_ACC_PART = IF (CODES.Frn_Short =  "" ) THEN ("") ELSE (String(CODES.Frn_Short,"XX-XXX")).

    DISPLAY STREAM R-STREAM
       CODES.CODE
       CODES.ENG_FULL
       LC_ACC
       LC_ACC_PART
       LC_FIX
       WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
END.

OUTPUT STREAM R-STREAM CLOSE.

ASSIGN  REP-MSG1 = "Total Records Printed: " + TRIM(STRING(LI_Nbr, ">>>,>>9"))
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated."
      VIEW-AS ALERT-BOX INFORMATION
       IN WINDOW REPORT-WIN.

 /* &IF DEFINED(TEST-MODE) &THEN */
 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.
 /* &ENDIF */
DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

