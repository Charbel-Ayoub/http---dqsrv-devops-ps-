/* Program: R-COB.p
   Purpose: Print Class of business risks
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME     "CLASS LIST"
&SCOPED-DEFINE REP_DESC     "Class of Business Risks"
&SCOPED-DEFINE REP_TABLE    CLOFBUS
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE REP_SCOPE    T  
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"   /* constant*/
&SCOPED-DEFINE PAGE_WIDTH   100
&SCOPED-DEFINE PAGE_LENGTH  100
&SCOPED-DEFINE HEADER_SIZE  10
&SCOPED-DEFINE PATH_NAME    "INSUR\REPORTS\"
&SCOPED-DEFINE PROG_NAME    "R-COB.P"
&SCOPED-DEFINE REP_TEMP     "COB.PRN"
&SCOPED-DEFINE STOP-AT-END  no
/* &SCOPED-DEFINE TEST-MODE    yes   /* COMMENT THIS LINE TO IMPLEMENT */ */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
   &IF "{&REP_SCOPE}" = "R" &THEN 
        DEF VAR P_RECID        AS RECID NO-UNDO.
        DEF VAR P_Filename     AS CHAR  NO-UNDO.
        FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
        IF AVAILABLE {&REP_TABLE} THEN 
              P_RECID = RECID({&REP_TABLE}).
        ELSE DO: 
              MESSAGE "NO RECORD".
              RETURN. 
        END.
    &ELSE
        DEF VAR P_Filename      AS CHAR NO-UNDO. 
    &ENDIF
&ELSE
    &IF "{&REP_SCOPE}" = "R" &THEN
        DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.        
        DEF OUTPUT PARAMETER P_Filename  AS CHAR  NO-UNDO.
    &ELSE
      /*  DEF INPUT  PARAMETER    PI_Acc          AS INT   NO-UNDO 
        DEF INPUT  PARAMETER    PI_F1           AS INT   NO-UNDO. 
        DEF OUTPUT PARAMETER    P_Filename      AS CHAR  NO-UNDO. */
    &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR REP-MSG1        AS CHAR                     NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                     NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_FILL         AS CHAR                     NO-UNDO.
DEF VAR P_FileName      AS CHAR                     NO-UNDO.
DEF VAR LI_Nbr          AS INT  NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName 
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 132). 
      
DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/


/** ================    REPORT VARIABLES     ======================**/

DEF VAR I           AS  INT             NO-UNDO.
DEF VAR J           AS  INT             NO-UNDO.
DEF VAR ACC         AS  INT             NO-UNDO     FORMAT "9999999". 
DEF VAR X           AS  INT             NO-UNDO.
DEF VAR Y           AS  CHAR            NO-UNDO.
DEF VAR LC_STRING   AS  CHAR            NO-UNDO.
DEF VAR LC_LINE     AS  CHAR            NO-UNDO INIT 
                        "---------------------------------------------------------------------".

/** ===========        END VARIABLES      =========================**/

{incl\MakeRep.i}  /**------  DO NOT REMOVE THIS LINE  -------------*/
                                         
/* ===================     MAIN LOOP    =====================================**/

/* --------------- INITIALISE  VARIABLES --------------------------*/

/****
ASSIGN LI_User    = GI_UserNo
       LD_Date   = TODAY .
*****/

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}. 

/*-----------------------------------------------------------------*/
      
/*------------- FORMS DEFINITION ----------------------------------*/

FORM HEADER
        GC_CoName                               AT  1               FORMAT "X(40)"
        "Date:"                                 AT 74
        LC_RepDate                                                  FORMAT "X(10)" 
        SKIP
        "INSURANCE CLASSES OF BUSINESS"         AT 30 SKIP
        "Page:"                                 AT 74
        TRIM(STRING(PAGE-NUMBER(R-STREAM),">>>>9"))                 FORMAT "X(6)" 
        SKIP(1)
        "--------------------------------------------------------------------------------" AT 10
        "Code   D e s c r i p t i o n" AT 10
        "--------------------------------------------------------------------------------" AT 10
         WITH FRAME REP-HEADER PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO .


FORM
        CLOFBUS.Class_Code AT 10
        "  "
        CLOFBUS.Class_Desc  FORMAT "!(50)"
   WITH FRAME REP-DETAIL DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.  

/*------------  END FORMS      -------------------------------------*/

/*- LOOP BEGINS HERE   ---------------------------------------------*/

I = 0. 

VIEW STREAM R-STREAM FRAME REP-HEADER.

FOR EACH CLOFBUS NO-LOCK: 
    ASSIGN REP-MSG1 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9"))
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 65 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    DISPLAY STREAM R-STREAM
        CLOFBUS.Class_Code 
        CLOFBUS.Class_Desc            
        WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
    
    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
        PAGE STREAM R-STREAM.                   /* Skip to the next page */
        VIEW STREAM R-STREAM FRAME REP-Header.  /* Print header */
    END.    
END.

/*- END LOOP           ----------------------------------------------*/

OUTPUT STREAM R-STREAM CLOSE.  /* == CLOSING  OUTPUT STREAM == */ 
ASSIGN  REP-MSG1 = ""
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1 REP-MSG2
        WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated." VIEW-AS ALERT-BOX INFORMATION IN WINDOW REPORT-WIN.

    ASSIGN REPORT-WIN:VISIBLE = no.
    RUN util\ViewFile.w (LC_RepName).
    ASSIGN REPORT-WIN:VISIBLE = yes.
DELETE WIDGET REPORT-WIN.
RETURN "".


/* REPORT LAYOUT DESIGN:    ****************************************************

....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0....+....1....+....2....+....3....+....4....+....5...
SOCIETE NATIONALE D'ASSURANCE                                                                                                 DATE: 99/99/9999
                                                      BALANCES FOR YYYY                                                       PAGE: 99999
                                                        XXXXXXXXXXXXX

----------|-------------------|-------------------|--------------------|-------------------|-------------------|--------------------|


....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0....+....1....+....2....+....3....+....4....+....5...

END REPORT LAYOUT DESIGN.   ***************************************************/

