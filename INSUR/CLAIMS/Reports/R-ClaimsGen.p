/******************************************************************************************

   Program: insur\reports\R-ClaimsRep.p

   Purpose: Printing of Claims Report.
   
   Author : Wassim El-DEEK. 
   
   Comments :
   
 REPORT DEFINITION: ***********************************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "CLMREP"
&SCOPED-DEFINE REP_DESC         "Claims Report"
&SCOPED-DEFINE REP_TABLE        CLAIMS
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE
&SCOPED-DEFINE REP_SCOPE        R
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       120
&SCOPED-DEFINE PAGE_LENGTH      80
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "Insur\Claims\Reports\"
&SCOPED-DEFINE PROG_NAME        "R-ClaimsRep.P"
&SCOPED-DEFINE REP_TEMP         ""
&SCOPED-DEFINE STOP-AT-END      no

&SCOPED-DEFINE ByHealthCare     1    
&SCOPED-DEFINE ByDoctor         2    
&SCOPED-DEFINE ByPolicyHolder   3    
&SCOPED-DEFINE ByInsured        4
&SCOPED-DEFINE ByBatchNo        5
    
/* END REPORT DEFINITION.   *****************************************/


/* PARAMETER DEFINITION .   *****************************************/

DEF INPUT  PARAMETER  Main-Op    AS INT   NO-UNDO.
DEF INPUT  PARAMETER  MAIN-PIN   AS CHAR  NO-UNDO.
DEF INPUT  PARAMETER  Status-Op  AS INT   NO-UNDO. 
DEF INPUT  PARAMETER  Beg-Date   AS DATE  NO-UNDO.
DEF INPUT  PARAMETER  End-Date   AS DATE  NO-UNDO.
DEF INPUT  PARAMETER  LL_YTDClaims AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER  P_Filename AS CHAR  NO-UNDO. 


/*----------------- Variable Definitions ---------------------------*/

DEF VAR LC_RepName      AS CHAR                             NO-UNDO.
DEF VAR REP-MSG1        AS CHAR                             NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                             NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                             NO-UNDO.
DEF VAR LC_Work         AS CHAR                             NO-UNDO.

DEF VAR I               AS INT                              NO-UNDO.
DEF VAR MAXI            AS INT                              NO-UNDO.
DEF VAR TOTNOTCOV       AS DEC                              NO-UNDO.
DEF VAR INT-PIN         AS INT                              NO-UNDO.

DEF VAR cMonths         AS CHAR NO-UNDO.     
DEF VAR cDate           AS CHAR NO-UNDO.     
DEF VAR dDate           AS DATE NO-UNDO.     
DEF VAR nNbr            AS INT  NO-UNDO.

ASSIGN MAXI = 60
       cMonths = "Jan,Feb,Mar,Apr,May,Jun,Jul,Aug,Sep,Oct,Nov,Dec".

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/


/* REPORT LOGIC STARTS HERE    ********************************************/



ASSIGN REP-MSG1 = "Cleaning Temporary files, Please wait..."
       REP-MSG2 = ">".
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
RUN CLEAN_DOCDET.       
ASSIGN REP-MSG1 = "Searching, Please wait..."
       REP-MSG2 = ">"
       I = 1.
DISPLAY REP-MSG1 REP-MSG2 WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
IF MAIN-OP = 5 THEN DO:
    IF TRIM(MAIN-PIN) = "" THEN
        ASSIGN INT-PIN = 0.
    ELSE 
        ASSIGN INT-PIN = 900.
END.
ELSE
    ASSIGN INT-PIN = INTEGER(MAIN-PIN).
LC_Work = (IF MAIN-OP <> {&ByBatchNo}
              THEN ("IR$" + STRING(YEAR(Beg-Date),"9999")  + 
                            (IF LL_YTDClaims THEN "" ELSE ENTRY(MONTH(Beg-Date),cMonths))
                             + "*")
              ELSE "").
CASE MAIN-OP:
   WHEN {&ByHealthCare} OR WHEN {&ByDoctor} OR WHEN {&ByBatchNo} THEN DO:
      IF INT-PIN > 0 THEN DO:
            ASSIGN LC_WORK = LC_Work + " " +
                             (IF MAIN-OP = {&ByHealthCare} THEN "HC$" ELSE "") + 
                             (IF MAIN-OP = {&ByDoctor}     THEN "DR$" ELSE "") +
                             (IF MAIN-OP = {&ByBatchNo}    THEN "RF$" ELSE "") + MAIN-PIN.
            /* MESSAGE LC_Work. */
            FOR EACH CLAIMS  WHERE CLAIMS.MedIndex CONTAINS LC_WORK
                               AND (Status-Op = 3 OR CLAIMS.ClaimStatus = STRING(Status-Op)) NO-LOCK,
                EACH POLCOM   WHERE POLCOM.POL_SERNO = CLAIMS.POL_SERNO NO-LOCK,               
                EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
                IF MAIN-OP = 5 THEN DO:
                   RUN GetClaims (MAIN-OP).
                END.
                ELSE DO:
                   cDate = ENTRY(1,SUBSTR(ENTRY(15, CLAIMS.MedIndex, " "),4),"$").
                   RUN GetDate (cDate, OUTPUT dDate).
                   IF dDate >= Beg-Date AND
                      dDate <= End-Date THEN DO:
                      RUN GetClaims (MAIN-OP).
                   END.
                END.
            END.
      END.
      ELSE DO:
            FOR EACH CLAIMS  WHERE CLAIMS.MedIndex CONTAINS LC_WORK
                               AND (Status-Op = 3 OR CLAIMS.ClaimStatus = STRING(Status-Op)) NO-LOCK,
                EACH POLCOM   WHERE POLCOM.POL_SERNO = CLAIMS.POL_SERNO NO-LOCK,               
                EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
                cDate = ENTRY(1,SUBSTR(ENTRY(15, CLAIMS.MedIndex, " "),4),"$").
                RUN GetDate (cDate, OUTPUT dDate).
                IF dDate >= Beg-Date AND
                   dDate <= End-Date THEN DO:
                   RUN GetClaims (MAIN-OP).
                END.
            END.
      END.      
   END.    
   WHEN {&ByPolicyHolder} THEN DO:
      FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS LC_WORK
                        AND (Status-Op = 3 OR CLAIMS.ClaimStatus = STRING(Status-Op)) NO-LOCK, 
          EACH POLCOM WHERE POLCOM.Pol_SerNo = CLAIMS.Pol_SerNo 
                        AND (INT-PIN = 0 OR POLCOM.PIN = INT-PIN) NO-LOCK,
          EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
          cDate = ENTRY(1,SUBSTR(ENTRY(15, CLAIMS.MedIndex, " "),4),"$").
          RUN GetDate (cDate, OUTPUT dDate).
          IF dDate >= Beg-Date AND
             dDate <= End-Date THEN DO:
             RUN GetClaims (MAIN-OP).
          END.
      END. 
   END.
   WHEN {&ByInsured} THEN DO:
      FOR EACH CLAIMS WHERE CLAIMS.MedIndex CONTAINS LC_WORK
                        AND (Status-Op = 3 OR CLAIMS.ClaimStatus = STRING(Status-Op)) 
                        AND (INT-PIN  = 0 OR CLAIMS.PIN = INT-PIN) NO-LOCK, 
          EACH POLCOM   WHERE POLCOM.POL_SERNO = CLAIMS.POL_SERNO NO-LOCK,                        
          EACH CURRENCY WHERE CURRENCY.Cur_Code = CLAIMS.Cur_Code NO-LOCK:
          cDate = ENTRY(1,SUBSTR(ENTRY(15, CLAIMS.MedIndex, " "),4),"$").
          RUN GetDate (cDate, OUTPUT dDate).
          IF dDate >= Beg-Date AND
             dDate <= End-Date THEN DO:
             RUN GetClaims (MAIN-OP).
          END.
      END. 
   END.        
END CASE.   
RETURN "".
/* REPORT LOGIC ENDS   HERE *********************************************/

PROCEDURE CLEAN_DOCDET:
   DELETE FROM DOCDET WHERE DOCDET.DOCTYPE BEGINS "CLAIMS|" + GC_STATION + "|".
END PROCEDURE.

FUNCTION GET_FOLLOW RETURNS CHAR (INPUT LC_STRING AS CHAR, INPUT LC_KEY AS CHAR):
   DEF VAR LI_Work AS INT NO-UNDO.
   
   ASSIGN LI_Work = INDEX(LC_STRING, LC_KEY).
   IF LI_Work > 0 THEN 
      RETURN(ENTRY(2,ENTRY(1,SUBSTRING(LC_String, LI_Work)," "),"$")).
   ELSE 
    RETURN("").
END FUNCTION.

PROCEDURE GetClaims:

DEF INPUT PARAMETER LI_TYPE   AS INT  NO-UNDO.

DEF VAR  LI_Index  AS INT  NO-UNDO.
DEF VAR  LC_Desc   AS CHAR NO-UNDO.
DEF VAR  LC_KEY    AS CHAR NO-UNDO.
DEF VAR  LI_KeyPin AS INT  NO-UNDO.

   CASE LI_TYPE:
      WHEN {&ByHealthCare} THEN DO:
         ASSIGN LC_Desc   = "H/C Provider"
                LC_Key    = GET_FOLLOW(CLAIMS.MedIndex,"HC$")
                LI_KeyPin = INTEGER(LC_Key)
                LC_Key    = STRING(LI_KeyPin,"99999999999")  + "-" + STRING(POLCOM.PRODUCT,"X(5)") + 
                            STRING(POLCOM.policy_NO,"999999999") + STRING(CLAIMS.ClaimYear,"9999") +
                            STRING(CLAIMS.ClaimNo,"999999999").
      END.
      WHEN {&ByDoctor} THEN DO:
         ASSIGN LC_Key    = GET_FOLLOW(CLAIMS.MedIndex,"HC$")
                LI_KeyPin = INTEGER(LC_Key).
         IF LI_KeyPIN <> 0 THEN RETURN "".
         ASSIGN LC_Desc   = "Doctor"
                LC_Key    = GET_FOLLOW(CLAIMS.MedIndex,"DR$")
                LI_KeyPin = INTEGER(LC_Key)
                LC_Key    = STRING(LI_KeyPin,"99999999999")  + "-" + STRING(POLCOM.PRODUCT,"X(5)") + 
                            STRING(POLCOM.policy_NO,"999999999") + STRING(CLAIMS.ClaimYear,"9999") +
                            STRING(CLAIMS.ClaimNo,"999999999").
      END.
      WHEN {&ByBatchNo} THEN DO:
         ASSIGN LC_Desc   = "Batch"
                LC_Key    = GET_FOLLOW(CLAIMS.MedIndex,"RF$") + "-" + STRING(POLCOM.PRODUCT,"X(5)") + 
                            STRING(POLCOM.policy_NO,"999999999") + STRING(CLAIMS.ClaimYear,"9999") +
                            STRING(CLAIMS.ClaimNo,"999999999") 
                LI_KeyPin = 0.
      END.
      WHEN {&ByPolicyHolder} THEN DO:
         ASSIGN LC_Desc   = "Policyholder"
                LC_Key    = STRING(POLCOM.PIN,"9999999999")  + "-" + STRING(POLCOM.PRODUCT,"X(5)") + 
                            STRING(POLCOM.policy_NO,"999999999") + STRING(CLAIMS.ClaimYear,"9999") +
                            STRING(CLAIMS.ClaimNo,"999999999")
                LI_KeyPin = POLCOM.PIN.
      END.
      WHEN {&ByInsured} THEN DO:
         ASSIGN LC_Desc   = "Insured"
                LC_Key    = STRING(CLAIMS.PIN,"9999999999") + "-" + STRING(POLCOM.PRODUCT,"X(5)") + 
                            STRING(POLCOM.policy_NO,"999999999") + STRING(CLAIMS.ClaimYear,"9999") +
                            STRING(CLAIMS.ClaimNo,"999999999")
                LI_KeyPin = CLAIMS.PIN.
      END.

   END CASE.      

   ASSIGN TOTNOTCOV = 0.
   FOR EACH CLAIMRI WHERE CLAIMRI.ClaimSerNo = CLAIMS.ClaimSerNo NO-LOCK:
       IF NUM-ENTRIES(CLAIMRI.CashLoss,",") >= 3 THEN
          ASSIGN TOTNOTCOV = TOTNOTCOV + DECIMAL(ENTRY(3,CLAIMRI.CashLoss)).
   END.
   DO TRANSACTION:
      CREATE DOCDET.
      ASSIGN DOCDET.DOCTYPE   = "CLAIMS|" + GC_STATION + "|" + LC_Key
          DOCDET.POL_SERNO = POLCOM.PIN
          DOCDET.SUB_SERNO = CLAIMS.ClaimSerNo
          DOCDET.DET_TYPE  = STRING(LI_TYPE,"9")
          DOCDET.Det_Seq   = LI_KeyPin
          DOCDET.DET_FLD1  = LC_Desc
          DOCDET.DET_FLD2  = (IF CURRENCY.Nbr_Dec = 2 THEN STRING(TotNotCov, ">>>,>>>,>>>,>>9.99")
                                                      ELSE STRING(TotNotCov, ">>>,>>>,>>>,>>9.999")).
      DOCDET.DET_FLD3  = GET_FOLLOW(CLAIMS.MedIndex,"CP$").
      DOCDET.DET_FLD4  = GET_FOLLOW(CLAIMS.MedIndex,"RF$").
      DOCDET.DET_FLD5  = GET_FOLLOW(CLAIMS.MedIndex,"DC$").
      nNbr = nNbr + 1.
   END.
   ASSIGN  REP-MSG2 = (IF I = MAXI THEN ">" ELSE REP-MSG2 + ">")
                  I = (IF I = MAXI THEN 1 ELSE I + 1).
   DISPLAY REP-MSG1 REP-MSG2 WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
    
END PROCEDURE.

PROCEDURE GetDate:
{insur\claims\GetDate.i}
END PROCEDURE.

/* EOF Ims28\Dev\Wassim\R-MostImpCL.p  */

/* REPORT LAYOUT DESIGN:    *************************************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   *************************************************************************/

