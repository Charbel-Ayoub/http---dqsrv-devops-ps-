/* Program: insur\reports\R-Pers01.p
   Purpose: Clients 5 years Old with In Force Policies
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "PERS01"
&SCOPED-DEFINE REP_DESC         "Old Clients with IN FORCE Policies"
&SCOPED-DEFINE REP_TABLE        PERSONS
&SCOPED-DEFINE WHERE-CLAUSE       
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       no
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       240
&SCOPED-DEFINE PAGE_LENGTH      66
&SCOPED-DEFINE HEADER_SIZE      4
&SCOPED-DEFINE PATH_NAME        "root\reports\"
&SCOPED-DEFINE PROG_NAME        "R-Pers01.p"
&SCOPED-DEFINE REP_TEMP         "Pers01.xpr"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes    /* COMMENT THIS LINE TO IMPLEMENT */ */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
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
DEF VAR P_Filename      AS CHAR  NO-UNDO.
DEF VAR cName           AS CHAR  NO-UNDO.
DEF VAR nNbr            AS INT   NO-UNDO.
DEF VAR nYears          AS INT   NO-UNDO.
DEF VAR dDate           AS DATE  NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 100)
       dDate       = TODAY
       nYears      = 5.
RUN util\InpInt.w ("#Years", "Clients Old Since...", ">9",
                   "Enter the Nbr. of years to Consider when Selecting Old CLients, based on In Date.",
                   INPUT-OUTPUT nYears).

RUN lib\SubMth.p (INPUT-OUTPUT dDate, (nYears * 12)).
dDate = DATE(MONTH(dDate), 01, YEAR(dDate)).

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.

DEF VAR i               AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.
DEF VAR LL_NewPage      AS LOG                      NO-UNDO.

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
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      AT 70
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "OLD CLIENTS" AT 23
          "SINCE" dDate FORMAT "99/99/9999"
          "WITH IN FORCE POLICIES"
          "Page:"                      AT 70
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        PERSONS.PIN   AT 10    LABEL "PIN" FORMAT ">>>>>>>9"
        PERSONS.Gender         LABEL "Gnd" FORMAT " X"
        cName                  LABEL "Full Name" FORMAT "X(40)"
        PERSONS.In_Date        LABEL "In Date"   FORMAT "99/99/9999"
        nNbr                   LABEL "#Policies" FORMAT ">>9"
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/
  
FOR EACH PERSONS WHERE PERSONS.In_Date <> ?
                   AND PERSONS.In_Date <  dDate NO-LOCK:
    ASSIGN REP-MSG1 = "Processing PIN: " + TRIM(STRING(PERSONS.PIN, ">>>>>>>9")) +
                      " - Printed: " + TRIM(STRING(LI_Nbr, ">>>,>>9")).
    DISPLAY REP-MSG1
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
    IF GL_Develop AND LI_Nbr >= 100 THEN LEAVE.
    nNbr = 0.
    FOR EACH POLCOM FIELDS WHERE POLCOM.PIN = PERSONS.PIN
                      AND POLCOM.Rec_Type = "1"
                      AND INDEX("IAS", POLCOM.Status_Code) > 0
                      AND POLCOM.Expiry < TODAY NO-LOCK:
        nNbr = nNBr + 1.
    END.
    IF nNbr = 0 THEN NEXT.
    
    ASSIGN LI_Nbr   = LI_Nbr + 1
           REP-MSG1 = "Processing PIN: " + TRIM(STRING(PERSONS.PIN, ">>>>>>>9")) +
                      " - Printed: " + TRIM(STRING(LI_Nbr, ">>>,>>9"))
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 65 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       LL_NewPage = yes.
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
    END.
    cName = {incl\FullName.i}.
    DISPLAY STREAM R-STREAM
            PERSONS.PIN 
            PERSONS.Gender
            cName
            PERSONS.In_Date
            nNbr
       WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.

    LL_NewPage = no.
END.
DISPLAY STREAM R-STREAM
        ""
        SKIP(1)
        "#Clients:" AT 10
        TRIM(STRING(LI_Nbr,">>>,>>9"))
       WITH FRAME REP-FOOTER NO-LABELS STREAM-IO WIDTH 240.
DOWN STREAM R-STREAM  WITH FRAME REP-FOOTER.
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

 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFilD.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.
DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\reports\R-Access.p  */

