/* Program: insur\reports\R-Products.p
   Purpose: Insurance Products
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "RISEC1"
&SCOPED-DEFINE REP_DESC         "Selected Reinsurance Path Treaties"
&SCOPED-DEFINE REP_TABLE        RIPATH
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE REP_SCOPE        R
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       105
&SCOPED-DEFINE PAGE_LENGTH      100
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "insur\reports\"
&SCOPED-DEFINE PROG_NAME        "R-RISEC"
&SCOPED-DEFINE REP_TEMP         "RISEC.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes    /* COMMENT THIS LINE TO IMPLEMENT */  */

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

DEF VAR P_Filename      AS CHAR                     NO-UNDO.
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

DEF VAR LC_RIPath       AS CHAR                     NO-UNDO.
DEF VAR LC_LinkPath     AS CHAR                     NO-UNDO.
DEF VAR LC_PathType     AS CHAR                     NO-UNDO.
DEF VAR LC_PathStatus   AS CHAR                     NO-UNDO.
DEF VAR LL_AddSAR       AS LOG                      NO-UNDO.
DEF VAR LC_TYPE         AS CHAR                     NO-UNDO.
DEF VAR LC_FREQ         AS CHAR                     NO-UNDO.
DEF VAR LC_RIPathName   AS CHAR                     NO-UNDO.
DEF VAR LL_ActivePath   AS LOG                      NO-UNDO.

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
        CAPS(GC_CoName)                AT  1    FORMAT "X(44)"
          "Date:"                      AT 86
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "REINSURANCE PATH TREATIES"    AT 36
          "Page:"                      AT 86
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
        "R/I Path:" AT 5
            LC_RIPath FORMAT "X(7)" "-" 
            LC_RIPathName FORMAT "X(60)"
            LL_ActivePath FORMAT "ACTIVE/INACTIVE" SKIP
        FILL("-",98) AT 4 FORMAT "X(98)"
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        /* " " SKIP(1)
        "R/I Path:" AT 5
            LC_RIPath FORMAT "X(7)" "-" 
            RIPATH.RIPathName FORMAT "!(60)"
            RIPATH.ActivePath FORMAT "ACTIVE/INACTIVE" SKIP(1) */
          "    Type:" AT 5 LC_PathType FORMAT "X(11)"
              "Linked to:" 
              LC_LinkPath FORMAT "X(7)" "-" 
              RIPATH.HeaderName FORMAT "!(50)" SKIP(1)
          " Effective:" AT 15 RIPATH.Path_Date FORMAT "99/99/9999"
                 "U/Year:" TO 55 RIPATH.Und_Year
                  "Basis:"  TO 70 RIPATH.UY_Based FORMAT "UNDERWRITING YEAR/CLEAN CUT"
          "Limits C/Y:" AT 15 CURRENCY.Cur_Short
              "#Accounts:" TO 55 RIPATH.Nbr_Acc
              "   Status:" TO 70 LC_PathStatus FORMAT "X(20)" SKIP(1)
          "   Q/SHARE:" AT 15 RIPATH.Quota_Share FORMAT "[X]/[ ]"
              "Accepted Business:" TO 55 RIPATH.QS_AccBus FORMAT ">>9%" 
                    "Limits" SKIP(1)
          "             SURPLUS    ------- FACOB -------" AT 22
          "     TREATY   #Lines   #Lines  Acc.Bus Get OK" AT 22
          "     LAYER#   ------   ------  ------- ------" AT 22
          "       1     " AT 22 RIPATH.Surplus[1] " " RIPATH.Facob_Lines[1] "   " RIPATH.Facob_ABP[1] FORMAT ">>9%" "  " RIPATH.Facob_Mode[1]
          "       2     " AT 22 RIPATH.Surplus[2] " " RIPATH.Facob_Lines[2] "   " RIPATH.Facob_ABP[2] FORMAT ">>9%" "  " RIPATH.Facob_Mode[2]
          "       3     " AT 22 RIPATH.Surplus[3] " " RIPATH.Facob_Lines[3] "   " RIPATH.Facob_ABP[3] FORMAT ">>9%" "  " RIPATH.Facob_Mode[3] SKIP(1)
   WITH FRAME REP-RIPath WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
         "- WORKING X/LOSS:" AT 18 SKIP
          "              LIMIT    IN EXCESS OF" AT 22 SKIP
                         RIPATH.WXoLimit[1] AT 26 RIPATH.WXoLPriority SKIP
                         RIPATH.WXoLimit[2] AT 26 SKIP
                         RIPATH.WXoLimit[3] AT 26 SKIP
   WITH FRAME REP-EXCESS WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
          "- CATASTROPHY X/LOSS:" AT 18 SKIP
          "              LIMIT    IN EXCESS OF" AT 22 SKIP
                         RIPATH.CXoLimit[1] AT 26 RIPATH.CXoLPriority SKIP
                         RIPATH.CXoLimit[2] AT 26 SKIP
                         RIPATH.CXoLimit[3] AT 26 SKIP
   WITH FRAME REP-CEXCESS WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
          "- STOP LOSS:" AT 18 SKIP
          "              L/RATIO    IN EXCESS OF" AT 22 SKIP
                         RIPATH.SLMaxLR[1] AT 26 RIPATH.SLMinLR SKIP
                         RIPATH.SLMaxLR[2] AT 26 SKIP
                         RIPATH.SLMaxLR[3] AT 26 SKIP
   WITH FRAME REP-STOP WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "TREATY:" AT 5
        LC_TYPE  FORMAT "X(50)" SKIP(1)
   WITH FRAME REP-TREATY DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   
   FORM 
        "Account no:"           TO 31
             TREATY.Acc_Seq   " - "
             TREATY.Reference   SKIP(1)
        "Release Frequency:" TO 31 LC_FREQ FORMAT "X(30)" SKIP
        "Premium Deposit:"   TO 31 TREATY.Prm_Deposit  TO 44
        "Loss Deposit:"      TO 75 TREATY.Loss_Deposit TO 89 SKIP
        "Interest:"          TO 31 TREATY.IntRate      TO 44
        "Premium Reserves:"  TO 75 TREATY.PremReserves TO 89 SKIP
        "Loss Reserves:"      TO 31 TREATY.LossReserves TO 44
        "Commission:"         TO 75 TREATY.ComRate      TO 89 FORMAT ">>9.99 %" SKIP
        "Brokerage:"          TO 31 TREATY.Brokerage    TO 44
        "Overriding:"         TO 75 TREATY.Overriding   TO 89 SKIP
        "Management Expenses:" TO 31 TREATY.Mgt_Exp     TO 44
        "Profit Commission:"   TO 75 TREATY.Profit_Com  TO 89 SKIP
        "Loss Carried Forward/yrs:" TO 31 TREATY.LCF_Yrs TO 34 SKIP(1)
   WITH FRAME REP-ACCQS DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM 
        "Account no:"              TO 31
        TREATY.Acc_Seq   " - "
        TREATY.Reference   SKIP(1)
        "Min Deposit Premium(MDP):"    TO 31 TREATY.XoLMDP      TO 44
        "Premium/Insured:"             TO 75 TREATY.PrmPerIns   TO 89 SKIP
        "#Free Reinstatements:"        TO 31 TREATY.NFreeReinst TO 44
        "#Reinstatements / MDP:"       TO 75 TREATY.NReinstMDP  TO 89 SKIP
        "Minimum Pct:"                 TO 31 TREATY.XoLMinPct   TO 44 
        "Maximum Pct:"                 TO 75 TREATY.XolMaxPct   TO 89 SKIP
        "Loading Factor:"              TO 31 TREATY.XoLoading   TO 44 SKIP(1)
   WITH FRAME REP-ACCWXL DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
        
   FORM 
        TTYSECUR.PIN       AT 4    COLUMN-LABEL "Pin"
        PERSONS.FirstName          COLUMN-LABEL "Descrýiption"           
        TTYSECUR.Sec_Refer         COLUMN-LABEL "Reference"           
        TTYSECUR.Sec_Share         COLUMN-LABEL "Share" format ">>9.99%"
   WITH FRAME REP-SECUR  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.
                   
/* END OF FORMS DEFINITION:   **************************************/

FIND RIPATH WHERE RECID(RIPATH) = P_RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE RIPATH THEN RETURN.
FIND CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN.
    ASSIGN LC_RIPath   = (RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999"))
           LC_LinkPath = (RIPATH.LinkClass  + "-" + STRING(RIPATH.LinkSeq, "999"))
           LC_Pathtype = ENTRY(INTEGER(RIPATH.PathType), "STANDALONE,HEADER,CHILD")
           LC_RIPathName = CAPS(RIPATH.RIPathName)
           LL_ActivePath = RIPATH.ActivePath
           REP-MSG1 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9"))
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 65 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
    RUN lib\GetFull.p ("_RI-PATH-STATUS", RIPATH.Path_Status, "0", no, OUTPUT LC_PathStatus).
    LC_PathStatus = CAPS(LC_PathStatus).
    /* IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO: */
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
    /* END.*/

     DISPLAY STREAM R-STREAM
            LC_LinkPath
            RIPATH.HeaderName 
            LC_PathType 
            RIPATH.Path_Date
            CURRENCY.Cur_Short  
            RIPATH.Nbr_Acc 
            LC_PathStatus 
            RIPATH.Und_Year 
            RIPATH.UY_Based
            RIPATH.Quota_Share    RIPATH.QS_AccBus
            RIPATH.Surplus[1] RIPATH.Facob_Lines[1] RIPATH.Facob_ABP[1] RIPATH.Facob_Mode[1]
            RIPATH.Surplus[2] RIPATH.Facob_Lines[2] RIPATH.Facob_ABP[2] RIPATH.Facob_Mode[2]
            RIPATH.Surplus[3] RIPATH.Facob_Lines[3] RIPATH.Facob_ABP[3] RIPATH.Facob_Mode[3]
       WITH FRAME REP-RIPath.
     DOWN STREAM R-STREAM  WITH FRAME REP-RIPath.
     
     IF Wxolimit[1] > 0 THEN DO:
        DISPLAY STREAM R-STREAM
               RIPATH.WXoLimit[1] RIPATH.WXoLPriority RIPATH.WXoLimit[2] RIPATH.WXoLimit[3]   
          WITH FRAME REP-EXCESS.
        DOWN STREAM R-STREAM  WITH FRAME REP-EXCESS.     
     END.

     IF CXOlimit[1] > 0 THEN DO:
        DISPLAY STREAM R-STREAM
               RIPATH.CXOLimit[1] RIPATH.CXOLpriority RIPATH.CXOLimit[2] RIPATH.CXOLimit[3]
          WITH FRAME REP-CEXCESS.
        DOWN STREAM R-STREAM  WITH FRAME REP-CEXCESS.     
     END.

     IF SLMaxLr[1] > 0 THEN DO:
        DISPLAY STREAM R-STREAM
               RIPATH.SLMaxLr[1] RIPATH.SLMinLr RIPATH.SLMaxLr[2] RIPATH.SLMaxLr[3]
          WITH FRAME REP-STOP.
        DOWN STREAM R-STREAM  WITH FRAME REP-STOP.     
     END.
     
     FOR EACH TREATY OF RIPATH NO-LOCK
         BREAK BY TREATY.TYPE
               BY TREATY.Acc_Seq:
    
        IF FIRST-OF(TREATY.TYPE) THEN DO:
           CASE TREATY.TYPE:
              WHEN "QS" THEN ASSIGN LC_TYPE = "QUOTA SHARE".
              WHEN "S1" THEN ASSIGN LC_TYPE = "SURPLUS ONE".
              WHEN "S2" THEN ASSIGN LC_TYPE = "SURPLUS TWO".        
              WHEN "S3" THEN ASSIGN LC_TYPE = "SURPLUS THREE".        
              WHEN "F1" THEN ASSIGN LC_TYPE = "FACOB ONE".        
              WHEN "F2" THEN ASSIGN LC_TYPE = "FACOB TWO".        
              WHEN "F3" THEN ASSIGN LC_TYPE = "FACOB THREE".        
              WHEN "W1" THEN ASSIGN LC_TYPE = "1st WORKING EXCESS OF LOSS".        
              WHEN "W2" THEN ASSIGN LC_TYPE = "2nd WORKING EXCESS OF LOSS".        
              WHEN "W3" THEN ASSIGN LC_TYPE = "3rd WORKING EXCESS OF LOSS".        
              WHEN "C1" THEN ASSIGN LC_TYPE = "1st CATASTROPHY EXCESS OF LOSS".        
              WHEN "C2" THEN ASSIGN LC_TYPE = "2nd CATASTROPHY EXCESS OF LOSS".        
              WHEN "C3" THEN ASSIGN LC_TYPE = "3rd CATASTROPHY EXCESS OF LOSS".        
              WHEN "L1" THEN ASSIGN LC_TYPE = "1st STOP LOSS".        
              WHEN "L2" THEN ASSIGN LC_TYPE = "2nd STOP LOSS".        
              WHEN "L3" THEN ASSIGN LC_TYPE = "3rd STOP LOSS".        
           END CASE.   
        
           DISPLAY STREAM R-STREAM
              LC_TYPE
           WITH FRAME REP-TREATY.
        END.
        
        CASE TREATY.ReleaseFrq:
           WHEN "4" THEN ASSIGN LC_FREQ = "MONTHLY".
           WHEN "3" THEN ASSIGN LC_FREQ = "QUARTERLY".
           WHEN "2" THEN ASSIGN LC_FREQ = "HALF-YEARLY".
           WHEN "1" THEN ASSIGN LC_FREQ = "YEARLY".
        END CASE.   

        IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} - 5 THEN DO:
           PAGE STREAM R-STREAM.
           VIEW STREAM R-STREAM FRAME REP-Header.       
        END.       
        IF NOT(SUBSTRING(TREATY.TYPE,1,1) = "W" OR SUBSTRING(TREATY.TYPE,1,1) = "C" OR 
           SUBSTRING(TREATY.TYPE,1,1) = "L") THEN DO:
           DISPLAY STREAM R-STREAM
                TREATY.Acc_Seq TREATY.Reference   
                LC_FREQ TREATY.Prm_Deposit TREATY.Loss_Deposit
                TREATY.IntRate TREATY.PremReserves TREATY.LossReserves 
                TREATY.ComRate TREATY.Brokerage TREATY.Overriding
                TREATY.Mgt_Exp TREATY.Profit_Com TREATY.LCF_Yrs 
           WITH FRAME REP-ACCQS.
           DOWN STREAM R-STREAM  WITH FRAME REP-ACCQS.     
        END.
        ELSE DO:
           DISPLAY STREAM R-STREAM
                TREATY.Acc_Seq TREATY.Reference TREATY.XoLMDP 
                TREATY.PrmPerIns TREATY.NFreeReinst TREATY.NReinstMDP  
                TREATY.XoLMinPct TREATY.XolMaxPct TREATY.XoLoading 
           WITH FRAME REP-ACCWXL.
           DOWN STREAM R-STREAM  WITH FRAME REP-ACCWXL.     
        END.

        FOR EACH TTYSECUR WHERE TTYSECUR.Class_Code = TREATY.Class_Code AND 
                                TTYSECUR.Path_Seq = INTEGER(TREATY.Path_Seq)  AND
                                TTYSECUR.Type = TREATY.Type NO-LOCK:
            FIND FIRST PERSONS WHERE PERSONS.PIN = TTYSECUR.PIN NO-LOCK.
            
            IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} - 3 THEN DO:
               PAGE STREAM R-STREAM.
               VIEW STREAM R-STREAM FRAME REP-Header.       
            END.       
            DISPLAY STREAM R-STREAM
                TTYSECUR.PIN       COLUMN-LABEL "PIN"
                PERSONS.FirstName  COLUMN-LABEL "S E C U R I T Y"
                TTYSECUR.Sec_Refer 
                TTYSECUR.Sec_Share  
            WITH FRAME REP-SECUR.
            DOWN STREAM R-STREAM  WITH FRAME REP-SECUR.     
        END.
        DISPLAY STREAM R-STREAM
        WITH FRAME REP_DETAIL-E.
        DOWN STREAM R-STREAM WITH FRAME REP_DETAIL-E.     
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
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.

DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

