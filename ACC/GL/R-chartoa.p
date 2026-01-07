/* Program: acc\gl\R-Trial.p
   Purpose: Trial Balance
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME     "GLTRIAL"
&SCOPED-DEFINE REP_DESC     "Trial Balance"
&SCOPED-DEFINE REP_TABLE    CHART
&SCOPED-DEFINE WHERE-CLAUSE REP_TABLE    
&SCOPED-DEFINE REP_SCOPE    T
&SCOPED-DEFINE PASS_RECID   no
&SCOPED-DEFINE REP_TYPE     "2"
&SCOPED-DEFINE PAGE_WIDTH   132
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  12
&SCOPED-DEFINE PATH_NAME    "acc\gl\"
&SCOPED-DEFINE PROG_NAME    "R-TRIAL.P"
&SCOPED-DEFINE REP_TEMP     "TRIAL.PRN"
&SCOPED-DEFINE STOP-AT-END  no

/* &SCOPED-DEFINE TEST-MODE    yes   COMMENT THIS LINE TO IMPLEMENT */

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
  DEF VAR PI_Month    AS INT  NO-UNDO.
  DEF VAR PC_Fiscal   AS CHAR NO-UNDO.
  DEF VAR PC_CY       AS CHAR NO-UNDO.
  DEF VAR PI_Level    AS INT  NO-UNDO.
  DEF VAR PL_PrntAll  AS LOG  NO-UNDO.
  DEF VAR P_Filename  AS CHAR NO-UNDO.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID     AS RECID NO-UNDO.
  DEF OUTPUT PARAMETER P_Filename  AS CHAR  NO-UNDO.
 &ELSE
  DEF INPUT  PARAMETER PI_Month    AS INT  NO-UNDO.
  DEF INPUT  PARAMETER PC_Fiscal   AS CHAR NO-UNDO.
  DEF INPUT  PARAMETER PC_CY       AS CHAR NO-UNDO.
  DEF INPUT  PARAMETER PI_Level    AS INT  NO-UNDO.
  DEF INPUT  PARAMETER PL_PrntAll  AS LOG  NO-UNDO.
  DEF OUTPUT PARAMETER P_Filename  AS CHAR NO-UNDO.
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

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 130).

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.

DEF VAR LC_Cur     AS CHAR NO-UNDO.
DEF VAR LD_Balance AS DEC  NO-UNDO.
DEF VAR LD_DBTotal AS DEC  NO-UNDO.
DEF VAR LD_CRTotal AS DEC  NO-UNDO.
DEF VAR LC_First   AS CHAR NO-UNDO.
DEF VAR LC_Classes AS CHAR NO-UNDO.
DEF VAR LC_Name    AS CHAR NO-UNDO.
DEF VAR LC_Data    AS CHAR NO-UNDO.
DEF VAR LC_Work    AS CHAR NO-UNDO.
DEF VAR LI_Index   AS INT  NO-UNDO.
DEF VAR LD_DBTotLC AS DEC  NO-UNDO.
DEF VAR LD_CRTotLC AS DEC  NO-UNDO.
DEF VAR LD_DBTotFC AS DEC  NO-UNDO.
DEF VAR LD_CRTotFC AS DEC  NO-UNDO.
DEF VAR LD_DBTotCC AS DEC  NO-UNDO.
DEF VAR LD_CRTotCC AS DEC  NO-UNDO.
DEF VAR LC_DBBal   AS CHAR NO-UNDO.
DEF VAR LC_CRBal   AS CHAR NO-UNDO.
DEF VAR LD_BalFC   AS DEC  NO-UNDO.
DEF VAR LC_BalFC   AS CHAR NO-UNDO.
DEF VAR LC_LCY     AS CHAR NO-UNDO.
DEF VAR LC_LCY1    AS CHAR NO-UNDO.
DEF VAR LC_CCY     AS CHAR NO-UNDO.
DEF VAR LC_Error   AS CHAR NO-UNDO.
                                     
/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR NO-UNDO.

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY
       LD_DBTotal = 0
       LD_CRTotal = 0
       LC_Classes = "".
FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
RUN lib\GetCYDes.p (Budget_Cur, no, OUTPUT LC_Work).
    ASSIGN LC_CCY = ENTRY(2,LC_Work).
RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
    ASSIGN LC_LCY = ENTRY(2,LC_Work).

&IF DEFINED(TEST-MODE) &THEN
ASSIGN PC_Fiscal  = "1997"
       PI_Month   = 12
       PI_Level   = 5
       PL_PrntAll = no
       PC_CY      = "LC".
&ENDIF

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      TO 119
          LC_RepDate                   TO 130   FORMAT "X(10)"     SKIP(1)
        "LEVEL"                        AT 35
          PI_Level                              FORMAT "9"
          "TRIAL BALANCE IN"
          LC_LCY                                FORMAT "X(4)"
          "AT END"
          CAPS(ENTRY(PI_Month, {incl\Months.i})) + " " + PC_Fiscal
                                                FORMAT "X(20)"
          "Page:"                      TO 119
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9"))  FORMAT "X(3)"  SKIP
        "Print Zero Balance A/c?"      AT 1
          PL_PrntAll                       
        LC_Fill                      AT 1 FORMAT "X(130)"

          "-------- B A L A N C E in"  AT 63
            LC_LCY1                         FORMAT "X(4)"
            "--------" 
          "G/Ledger no Description                                   D3L      D  E  B  I  T    C  R  E  D  I  T " 
                                       AT 1
           "C/Y          Balance in C/Y" 
          "----------- --------------------------------------------- --- ------------------- -------------------"
                                       AT 1
           "---- -----------------------" 
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        CHART.GL_No       FORMAT "99-999-99.9"
        LC_Name           FORMAT "X(45)"
        LC_Data           FORMAT "XXX"
        LC_DBBal          FORMAT "X(19)"
        LC_CRBal          FORMAT "X(19)"
        LC_Cur            FORMAT "X(4)"
        LC_BalFC          FORMAT "X(22)"
   WITH FRAME REP-Detail     DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_FILL                  AT  1  FORMAT "X(130)" SKIP
        LC_Error   AT  5 FORMAT "X(55)"
        LC_DBBal   AT 63 FORMAT "X(19)"
        LC_CRBal         FORMAT "X(19)"        
        "Printed by:"            TO 123
        LI_User                  TO 130 FORMAT ">>>>>9"
   WITH FRAME REP-TOTALS DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM 
        LC_FILL                  AT  1  FORMAT "X(130)" SKIP
   WITH FRAME REP-Footer COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/
ASSIGN LC_LCY  = (IF PC_CY = "CC" THEN LC_CCY ELSE LC_LCY)
       LC_LCY1 = LC_LCY.

FOR EACH CHART WHERE CHART.GL_Level <= PI_Level OR PI_Level = 0 NO-LOCK,
    EACH CURRENCY OF CHART NO-LOCK:
    IF PI_Level = 0 THEN DO:
       ASSIGN LC_First = SUBSTR(CHART.GL_NO,1,1)
              LI_Index = INDEX(LC_Classes,LC_First).
       IF LI_Index > 0 THEN NEXT.
       ASSIGN LC_Classes = LC_Classes + LC_First.
    END.
    ASSIGN LD_Balance = 0
           LD_DBTotLC = 0
           LD_CRTotLC = 0
           LD_DBTotFC = 0
           LD_CRTotFC = 0
           LD_DBTotCC = 0
           LD_CRTotCC = 0.
    IF CHART.GL_Detail OR
       CHART.GL_3rdParty THEN DO:
       FIND LEDGER WHERE LEDGER.Fiscal_Year = PC_Fiscal
                     AND LEDGER.GL_NO       = CHART.GL_NO NO-LOCK NO-ERROR.
       IF NOT AVAILABLE LEDGER THEN NEXT.
       ASSIGN LD_DBTotLC = LC_Debit[14]
              LD_CRTotLC = LC_Credit[14]
              LD_DBTotFC = FC_Debit[14]
              LD_CRTotFC = FC_Credit[14]
              LD_DBTotCC = CC_Debit[14]
              LD_CRTotCC = CC_Credit[14]
              LD_BalFC   = LD_CRTotFC - LD_DBTotFC.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC.
    END.
    ELSE DO:
       IF PI_Level = 5 THEN NEXT.
       ASSIGN LC_First = SUBSTR(CHART.GL_NO,1,(PI_Level + 1)).
       FOR EACH LEDGER WHERE LEDGER.Fiscal_Year = PC_Fiscal
                         AND LEDGER.GL_NO BEGINS LC_First NO-LOCK:
          ASSIGN LD_DBTotLC = LD_DBTotLC + LC_Debit[14]
                 LD_CRTotLC = LD_CRTotLC + LC_Credit[14]
                 LD_DBTotFC = LD_DBTotFC + FC_Debit[14]
                 LD_CRTotFC = LD_CRTotFC + FC_Credit[14]
                 LD_DBTotCC = LD_DBTotCC + CC_Debit[14]
                 LD_CRTotCC = LD_CRTotCC + CC_Credit[14].
       END.
       ASSIGN LD_BalFC = LD_CRTotFC - LD_DBTotFC.
       IF PC_CY = "LC" THEN
          ASSIGN LD_Balance = LD_CRTotLC - LD_DBTotLC.
       ELSE
          ASSIGN LD_Balance = LD_CRTotCC - LD_DBTotCC.
    END.
    ASSIGN REP-MSG1 = ""
           REP-MSG2 = "Processing G/L: "+ TRIM(STRING(CHART.GL_NO, "99-999-99.9")).
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    IF PL_PrntAll OR 
       LD_Balance <> 0 THEN DO:
       IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
          ASSIGN LC_DBBal = STRING(LD_DBTotal,">>>,>>>,>>>,>>9.99<")
                 LC_CRBal = STRING(LD_CRTotal,">>>,>>>,>>>,>>9.99<")
                 LC_Error = "                        *** Running Totals / " + LC_LCY1 + " ***".
          DISPLAY STREAM R-STREAM 
                  LC_Fill
                  LC_Error
                  LC_DBBal
                  LC_CRBal
                  LI_User
             WITH FRAME REP-TOTALS.
          DOWN STREAM R-STREAM 1 WITH FRAME REP-TOTALS.
          PAGE STREAM R-STREAM.
          VIEW STREAM R-STREAM FRAME REP-Header.       
       END.    
       ASSIGN LC_Work = FILL("-", (CHART.GL_Level - 1)) + " "
              LC_Name = (IF CHART.GL_Level = 1 
                            THEN ""
                            ELSE LC_Work) + 
                            CHART.GL_Desc
              LC_Data = (IF CHART.GL_Detail   THEN "X" ELSE " ") +
                        (IF CHART.GL_3rdParty THEN "X" ELSE " ") +
                        STRING(CHART.GL_Level,"9")
              LC_DBBal = ""
              LC_CRBal = "".
       IF LD_Balance < 0 THEN
          ASSIGN LC_DBBal = STRING (- LD_Balance,">>>,>>>,>>>,>>9.99<").
       ELSE IF LD_Balance > 0 THEN
          ASSIGN LC_CRBal = STRING (  LD_Balance,">>>,>>>,>>>,>>9.99<").
       IF CHART.Cur_Code = "01" OR
          LD_BalFC = 0 THEN
          ASSIGN LC_Cur   = ""
                 LC_BalFC = "".
       ELSE
          ASSIGN LC_Cur   = CURRENCY.Cur_Short
                 LC_BalFC = STRING(LD_BalFC,">>>,>>>,>>>,>>9.99< DR").
       DISPLAY STREAM R-Stream
               CHART.GL_NO
               LC_Name
               LC_Data
               LC_DBBal
               LC_CRBal
               LC_Cur
               LC_BalFC
          WITH FRAME REP-Detail.
       DOWN STREAM R-STREAM 1 WITH FRAME REP-Detail.
    END.
    IF LD_Balance < 0 THEN
       ASSIGN LD_DBTotal = LD_DBTotal - LD_Balance.
    ELSE
       ASSIGN LD_CRTotal = LD_CRTotal + LD_Balance.
END.

ASSIGN LC_DBBal = STRING(LD_DBTotal,">>>,>>>,>>>,>>9.99<")
       LC_CRBal = STRING(LD_CRTotal,">>>,>>>,>>>,>>9.99<")
       LC_Error = (IF LD_DBTotal = LD_CRTotal
                      THEN "*** B A L A N C E   V E R I F I E D ***"
                      ELSE "*** ERROR - Difference: " + LC_LCY + " " +
                            TRIM(STRING((LD_CRTotal - LD_DBTotal),">>>,>>>,>>>,>>9.99< DR")) + " ***").
DISPLAY STREAM R-STREAM 
        LC_Fill
        LC_Error
        LC_DBBal
        LC_CRBal
        LI_User
   WITH FRAME REP-TOTALS.
DOWN STREAM R-STREAM 1 WITH FRAME REP-TOTALS.
DISPLAY STREAM R-STREAM 
        LC_Fill
   WITH FRAME REP-Footer.

OUTPUT STREAM R-STREAM CLOSE.

ASSIGN  REP-MSG1 = ""
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated."
      VIEW-AS ALERT-BOX INFORMATION
       IN WINDOW REPORT-WIN.

&IF DEFINED(TEST-MODE) &THEN
 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.
&ENDIF
DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF acc\gl\R-Trial.p */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0

....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

