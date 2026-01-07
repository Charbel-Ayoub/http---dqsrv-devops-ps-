/* Program: insur\reports\R-Access.p
   Purpose: Access Administration Report
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "ACCESS"
&SCOPED-DEFINE REP_DESC         "Access Administration"
&SCOPED-DEFINE REP_TABLE        ACCESS
&SCOPED-DEFINE WHERE-CLAUSE       
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       no
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       240
&SCOPED-DEFINE PAGE_LENGTH      66
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "insur\reports\"
&SCOPED-DEFINE PROG_NAME        "R-Access.p"
&SCOPED-DEFINE REP_TEMP         "Access.PRN"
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
DEF VAR LC_NewCntr      AS CHAR                     NO-UNDO.

DEF VAR i               AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.
DEF VAR LL_Pwd          AS LOG                      NO-UNDO.
DEF VAR LL_NewPage      AS LOG                      NO-UNDO.
DEF VAR LC_Units        AS CHAR                     NO-UNDO.
DEF VAR LC_Users        AS CHAR                     NO-UNDO.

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
          "Date:"                      AT 150
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "IMS.2 ACCESS ADMINISTRATION REPORT"          AT 73
          "Page:"                      AT 150
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        MODULES.Module_Desc    LABEL "Process Name" FORMAT "X(30)"
        ACCESS.Button_Desc     LABEL "Task Name"    FORMAT "X(40)"
        ACCESS.Level           COLUMN-LABEL "Lvl"    FORMAT ">>>"
        ACCESS.Log_Event       LABEL "Log"          FORMAT "yes/"
        LL_Pwd                 LABEL "Pwd"          FORMAT "yes/"
        LC_Units               LABEL "Units/Departments" FORMAT "X(40)"
        LC_Users               LABEL "U s e r s"         FORMAT "X(40)"
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

FOR EACH ACCESS WHERE ACCESS.HideSecurity = no NO-LOCK,
    EACH MODULES OF ACCESS WHERE MODULES.Module_Status = 2 NO-LOCK
    BREAK BY MODULES.SysModule
          BY ACCESS.Module:
    IF FIRST-OF(ACCESS.Module) THEN DO:
       DOWN STREAM R-STREAM 2 WITH FRAME REP-Detail.
    END.
    ASSIGN LL_Pwd   = (ACCESS.Password <> "")
           REP-MSG1 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9"))
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 65 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    CASE ACCESS.Units:
         WHEN "*" THEN LC_Units = "ALL".
         WHEN ""  THEN LC_Units = "NONE".
         OTHERWISE ASSIGN LC_Units = REPLACE(ACCESS.Units, "*", "ALL ")
                          LC_Units = REPLACE(ACCESS.Units, "!", "Except ").
    END CASE.
    IF LENGTH(LC_Units) < 48 THEN
       LC_Units = LC_Units + " " + FILL("_", (48 - LENGTH(LC_Units))).
    CASE ACCESS.Users:
         WHEN "*" THEN LC_Users = "ALL".
         WHEN ""  THEN LC_Users = "NONE".
         OTHERWISE ASSIGN LC_Users = REPLACE(ACCESS.Users, "*", "ALL ")
                          LC_Users = REPLACE(ACCESS.Users, "!", "Except ").
    END CASE.
    IF LENGTH(LC_Users) < 48 THEN
       LC_Users = LC_Users + " " + FILL("_", (48 - LENGTH(LC_Users))).

    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       LL_NewPage = yes.
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
    END.

    DISPLAY STREAM R-STREAM
            MODULES.Module_Desc    WHEN FIRST-OF(ACCESS.Module) OR LL_NewPage
            ACCESS.Button_Desc
            ACCESS.Level
            ACCESS.Log_Event
            LL_Pwd
            LC_Units 
            LC_Users
       WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
    LL_NewPage = no.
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

 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFilD.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.
DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\reports\R-Access.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

