/* -----------------------------------------------------------------------------
  Purpose:     Extract Data from Unpaid & AlpSubs files and create warnings file 
  PARAMETERS:  INPUT : Pl_Date Extraction Date  
               action values: 1 - 1st Reminder
                              2 - 2nd Reminder then apl
                              3 - 3rd Reminder then Laps
                              4 - Policy is lapsed without any APL
                              5 - Policy APL will start
                              6 - Policy is Lapsed after APL
                              7 - Continue APL 
                              8 - Not Used
                              9 - Policy should be cancelled
                             11 - Policy PaidUp 
----------------------------------------------------------------- */

DEF INPUT PARAMETER PL_date     AS DATE NO-UNDO.

&SCOPED-DEFINE LTR1_MONTHS      2
&SCOPED-DEFINE LTR2_MONTHS      2
&SCOPED-DEFINE APS_MONTHS       1 /*2*/
&SCOPED-DEFINE CANC_MONTHS      1 /*3*/

DEF VAR   Lc_type               AS CHAR NO-UNDO.
DEF VAR   LC_action             AS CHAR NO-UNDO.
DEF VAR   LC_action1            AS CHAR NO-UNDO.
DEF VAR   Lc_ltrRef             AS CHAR NO-UNDO.
DEF VAR   pc_list               AS CHAR NO-UNDO.
DEF VAR   li_pin                AS INT  NO-UNDO.
DEF VAR   li_POL                AS INT  NO-UNDO.
DEF VAR   LC_acc                AS CHAR NO-UNDO.
DEF VAR   ld_todate             AS DATE NO-UNDO.
DEF VAR   ld_wrkdate            AS DATE NO-UNDO.
DEF VAR   ld_lapsdate           AS DATE NO-UNDO.
DEF VAR   ld_thismnth           AS DATE NO-UNDO.
DEF VAR   ld_ltr1done           AS LOG  NO-UNDO.
DEF VAR   ld_ltr2done           AS LOG  NO-UNDO.
DEF VAR   ld_LTR1mnth           AS DATE NO-UNDO.
DEF VAR   ld_LTR2mnth           AS DATE NO-UNDO.
DEF VAR   ld_APSmnth            AS DATE NO-UNDO.
DEF VAR   ld_sop2apl            AS DEC  NO-UNDO.
DEF VAR   ld_sop2laps           AS DEC  NO-UNDO.
DEF VAR   LD_PRVDATE            AS DATE NO-UNDO.
DEF VAR   LC_ACCKEY             AS CHAR NO-UNDO.
DEF VAR   LD_RTDATE             AS DATE NO-UNDO.
DEF VAR   LD_TOT_AMOUNT         AS DEC  NO-UNDO.
DEF VAR   LD_CASHVALUE          AS DEC  NO-UNDO.
DEF VAR   LD_AVAILABLE          AS DEC  NO-UNDO.
DEF VAR   LL_DEVELOP            AS LOG  NO-UNDO.
DEF VAR   ld_today              AS DATE NO-UNDO.
DEF VAR   LL_SetPaidUp          AS LOG  NO-UNDO.

DEF VAR   i AS INT NO-UNDO.

DEF VAR LC_MSG                  AS CHAR             NO-UNDO.
DEF VAR MAIN-WIN                AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LH_PMSG                 AS WIDGET-HANDLE    NO-UNDO.
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

DEF BUFFER BF-WARNINGS  FOR WARNINGS.
{INSUR\prod\alp\transactions\ALPTRN.I "NEW"}
{incl\sysvar.i}
{incl\getprog.i}

DEF BUFFER B-UNPAID FOR UNPAID.
DEF TEMP-TABLE dummy NO-UNDO FIELD dummy-field AS CHAR FORMAT 'X(1)'.
CREATE dummy.
ASSIGN dummy-field = "U".
/*
CREATE dummy.
ASSIGN dummy-field = "W".
*/
FIND FIRST WARNINGS WHERE warnings.wrn_status   = "W" NO-LOCK NO-ERROR.
IF AVAILABLE WARNINGS THEN DO:
    ASSIGN LD_PRVDATE = WARNINGS.Extract_Date.
    FOR EACH WARNINGS WHERE WARNINGS.Extract_Date = LD_PRVDATE 
                       AND  LOOKUP(WARNINGS.wrn_status,"W,C") > 0  NO-LOCK:
        FIND BF-WARNINGS WHERE RECID(BF-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE BF-WARNINGS THEN DO:
            IF LOCKED BF-WARNINGS THEN DO: 
                MESSAGE "Some Records Are Locked, Please Try Again Later".
                RETURN "ERROR".
            END.
        END.
        DELETE BF-WARNINGS.
    END.
END.
Ld_today = TODAY.

ASSIGN LC_MSG = "Extracting Warnings Please Wait!"
       LI_POL = 0.

MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

EXTR_WARNG:
DO TRANSACTION
   ON ERROR  UNDO EXTR_WARNG, RETURN "ERROR"
   ON ENDKEY UNDO EXTR_WARNG, RETURN "ERROR"
   ON STOP   UNDO EXTR_WARNG, RETURN "ERROR"
   ON QUIT   UNDO EXTR_WARNG, RETURN "ERROR":

   FOR EACH product  NO-LOCK,
        EACH DUMMY   NO-LOCK, 
        EACH unpaid  WHERE unpaid.prm_status  = DUMMY.dummy-field 
                       AND unpaid.product     = product.product
                       AND LOOKUP(UNPAID.ReferCode,"POL#") > 0   NO-LOCK,
        EACH SUBFYL  WHERE SUBFYL.SUB_SERNO = UNPAID.SERIALNO    NO-LOCK,
        EACH alpsubs WHERE alpsubs.refercode  = unpaid.refercode
                       AND alpsubs.serialno   = unpaid.serialno  NO-LOCK,
        EACH polcom  WHERE polcom.rec_type    = "1"
                       AND polcom.product     = alpsubs.product 
                       AND polcom.policy_no   = alpsubs.policy_no
                       AND index("IL",polcom.status_code) > 0    NO-LOCK, 
        EACH SMAALP OF POLCOM NO-LOCK,
        EACH currency WHERE currency.cur_code = alpsubs.cur_code NO-LOCK 
        BREAK BY alpsubs.product
              BY alpsubs.policy_no
              BY SUBFYL.ISSUED: 

        IF NOT product.alproduct THEN NEXT.

        IF ENTRY(1,SMAALP.Wrn_Detail,"|") <> "" THEN NEXT. /*TO SKIP CHECKING IF THE POLICY NEEDS WARNINGS*/

        IF (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) <= 0 THEN NEXT.
        IF (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC) <= ROUND((UNPAID.TotalFC - UNPAID.Discount - UNPAID.AddDiscountFC) * 0.05,2) THEN NEXT.
        /*IF gl_develop AND POLCOM.POLICY_NO <> 5534 THEN NEXT.*/

        FIND B-UNPAID WHERE B-UNPAID.ReferCode = "APS#" 
                        AND B-UNPAID.SerialNo  = UNPAID.SerialNo
                      NO-LOCK NO-ERROR.
        IF AVAILABLE B-UNPAID THEN NEXT.
        

        IF LI_POL <> ALPSUBS.POLICY_NO THEN DO:
           ASSIGN LI_POL = ALPSUBS.POLICY_NO
                  LC_action     = ""
                  ld_lapsdate   = ?.
    
           IF polcom.Status_Code = "L" THEN DO:
              ASSIGN ld_todate = POLCOM.STATUS_DATE.
              RUN lib\AddMth.p(INPUT-OUTPUT ld_todate,{&CANC_MONTHS}).
              IF ld_todate <= ld_today THEN DO: 
                 ASSIGN LC_action = "9".
                 RUN CREAT_WRN_REC (BUFFER ALPSUBS, PL_DATE, LC_ACTION).
              END.
              NEXT.
           END.

           ASSIGN ld_wrkdate    = (IF SUBFYL.ISSUED < alpsubs.inception THEN alpsubs.inception ELSE SUBFYL.ISSUED)
                  ld_wrkdate    = date(month(ld_wrkdate),1,YEAR(ld_wrkdate))
                  ld_thismnth   = date(month(ld_today),1,YEAR(ld_today))
                  ld_LTR1mnth   = ld_wrkdate.

           RUN lib\AddMth.p(INPUT-OUTPUT ld_LTR1mnth,{&LTR1_MONTHS}).

           IF ld_wrkdate > ld_thismnth OR 
              (ld_thismnth < ld_LTR1mnth AND NOT SMAALP.POLAPL) THEN NEXT.

           IF smaalp.polApl AND ld_wrkdate <= ld_thismnth THEN do:
              ASSIGN LC_action = "7".
           END.

           ASSIGN ld_LTR2mnth = ld_LTR1mnth
                  ld_ltr1done = FALSE.
           FIND FIRST BF-WARNINGS WHERE BF-warnings.refercode    = alpsubs.refercode
                                    AND BF-warnings.serialno     = alpsubs.serialno
                                    AND BF-WARNINGS.Wrn_Status   = "D"
                                    AND BF-warnings.wrn_Action   = "1" NO-LOCK NO-ERROR.
           IF AVAILABLE BF-WARNINGS THEN DO:
              ASSIGN ld_LTR2mnth = DATE(MONTH(bf-warnings.extract_date),1,YEAR(bf-warnings.extract_date)) /*bf-warnings.extract_date*/
                     ld_ltr1done = TRUE.
              IF YEAR(BF-WARNINGS.EXTRACT_DATE) = 1900 THEN
                 ASSIGN ld_LTR2mnth = date(month(bf-warnings.wrn_lapsdate),1,YEAR(bf-warnings.wrn_lapsdate)). /* bf-warnings.wrn_lapsdate.*/
           END.
           RUN lib\AddMth.p(INPUT-OUTPUT ld_LTR2mnth,{&LTR2_MONTHS}).

           ASSIGN ld_APSmnth = ld_LTR2mnth
                  ld_ltr2done = false.
           FIND FIRST BF-WARNINGS WHERE BF-warnings.refercode    = alpsubs.refercode
                                    AND BF-warnings.serialno     = alpsubs.serialno
                                    AND BF-WARNINGS.Wrn_Status   = "D"
                                    AND BF-warnings.wrn_Action   = "2" NO-LOCK NO-ERROR.
           IF AVAILABLE BF-WARNINGS THEN DO:
              ASSIGN ld_APSmnth = DATE(MONTH(bf-warnings.extract_date),1,YEAR(bf-warnings.extract_date)) /*bf-warnings.extract_date*/
                     ld_ltr2done = true.
              IF YEAR(BF-WARNINGS.EXTRACT_DATE) = 1900 THEN
                 ASSIGN ld_LTR2mnth = date(month(bf-warnings.wrn_lapsdate),1,YEAR(bf-warnings.wrn_lapsdate)). /* bf-warnings.wrn_lapsdate.*/
           END.

           RUN lib\AddMth.p(INPUT-OUTPUT ld_APSmnth,{&APS_MONTHS}).

           IF LC_action = "" AND ld_thismnth >= ld_APSmnth THEN DO:
              ASSIGN LC_action = "5".
           END.

           IF LC_action = "" AND ld_thismnth >= ld_LTR2mnth AND NOT ld_ltr2done THEN DO:
              ASSIGN LC_action = "2". 
           END.

           IF LC_action = "" AND ld_thismnth >= ld_LTR1mnth AND NOT ld_ltr1done THEN DO:
              ASSIGN LC_action = "1".
           END.

           IF LC_action = "" THEN NEXT.

           IF LOOKUP(LC_action,"2,5") > 0 THEN DO:
              RUN CHECK_PRV_WRN.
           END.

           IF LC_action <> "1" AND 
              alpsubs.inception = polcom.firstinception THEN DO:
              ASSIGN LC_action = "9".
              RUN CREAT_WRN_REC (BUFFER ALPSUBS, PL_DATE, LC_ACTION).
              NEXT.
           END.

           IF LOOKUP(LC_action,"5,7") > 0 THEN DO:
              LC_action1 = LC_action.
              RUN getcashvalue(BUFFER polcom,alpsubs.inception,OUTPUT ld_sop2apl, OUTPUT ld_sop2laps,INPUT-OUTPUT LC_action1).
              IF ld_sop2apl <= 0 THEN DO:
                 IF LC_action1 = "5" THEN ASSIGN LC_action = "4".
                 IF LC_action1 = "7" THEN ASSIGN LC_action = "6".
              END.
           END.

           IF LOOKUP(LC_action,"4,6") > 0 THEN DO:
              RUN CMP_LAPS_DATE.
              IF RETURN-VALUE <> "" THEN UNDO EXTR_WARNG, RETURN "ERROR".
           END.
           /* G.Farah */
           IF LC_action = "4" AND Product.Product = "KMP" THEN DO:
               ASSIGN LC_ACCKEY = TRIM(PRODUCT.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/PRM".

               RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"0",alpsubs.inception,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
               IF LD_AVAILABLE > 0 THEN DO:
                   ASSIGN LC_ACTION = "11".
                   RUN CREAT_WRN_REC (BUFFER ALPSUBS, PL_DATE, LC_ACTION).
               END.
           END.
           /** G.Farah **/
           IF LC_ACTION <> "" THEN DO:
              RUN CREAT_WRN_REC (BUFFER ALPSUBS, PL_DATE, LC_ACTION).
           END.
           /*MESSAGE "LC_ACTION: " LC_ACTION.*/
        END.
      /*  i = i + 1.
        IF GL_Develop AND i = 25 THEN LEAVE.  /*test*/  */
    END.  
    /* EXTRACT THE WARNING FOR NON ALP PRODUCTS */
    RUN INSUR\LETTERS\WrnExtractGnrl.p(Pl_Date).
    IF RETURN-VALUE <> "" THEN do:
        IF Gl_develop THEN MESSAGE "Extracting Warning for non ALP returned: " RETURN-VALUE.
        UNDO EXTR_WARNG, RETURN "ERROR".
    END.
    /****************************************************************/
END.

RUN lib\Message.p (MAIN-WIN, "", {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).

RETURN "".


PROCEDURE CREAT_WRN_REC:
/*Create Warning Record */
DEF PARAMETER BUFFER b-alpsubs      FOR alpsubs.
DEF INPUT PARAMETER  pl_date        AS DATE NO-UNDO.
DEF INPUT PARAMETER  pc_details     AS CHAR NO-UNDO.

Create-Wrn:
DO TRANSACTION 
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":
    
      CREATE warnings.
      ASSIGN warnings.extract_date = pl_date
             warnings.refercode    = b-alpsubs.refercode
             warnings.serialno     = b-alpsubs.serialno
             warnings.product      = b-alpsubs.product
             warnings.policy_no    = b-alpsubs.policy_no
             warnings.wrn_action   = pc_details
             warnings.wrn_lapsdate = ld_lapsdate
             warnings.wrn_status   = "W".
      RELEASE warnings.
END.
RETURN "".
END PROCEDURE.

PROCEDURE getcashvalue:
DEF PARAMETER BUFFER  b-polcom        FOR polcom.
DEF INPUT  PARAMETER  pl_date         AS DATE NO-UNDO.
DEF output PARAMETER  pld_sop2apl     AS DEC  NO-UNDO.
DEF output PARAMETER  pld_sop2laps    AS DEC  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER  Pc_action AS CHAR NO-UNDO.

DEF VAR    LC_ACCKEY        AS CHAR     NO-UNDO.
DEF VAR    LD_TOT_AMOUNT    AS DEC      NO-UNDO.
DEF VAR    LD_CASHVALUE     AS DEC      NO-UNDO.
DEF VAR    li_pin           AS INT      NO-UNDO.
DEF VAR    LC_acc           AS CHAR     NO-UNDO.
DEF VAR    ld_todate        AS DATE     NO-UNDO.
DEF VAR    pc_list          AS CHAR     NO-UNDO.
DEF VAR    pc_value         AS CHAR     NO-UNDO.
DEF VAR    pc_value1        AS CHAR     NO-UNDO.
DEF VAR    pc_value2        AS CHAR     NO-UNDO.
DEF VAR    LD_COEFFAPL      AS DEC      NO-UNDO.
DEF VAR    LC_WORK          AS CHAR     NO-UNDO.
DEF VAR    LD_AVAILABLE     AS DEC      NO-UNDO.

ASSIGN LC_acc        = trim(b-polcom.product) + "/" + TRIM(STRING(b-polcom.policy_no))
       li_pin        = b-polcom.pin
       ld_todate     = pl_date
       pld_sop2laps  = 0
       pld_sop2apl   = 0.

IF PC_ACTION = "5" THEN DO:
   ASSIGN LC_ACCKEY = TRIM(PRODUCT.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/PRM".
   RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"0",LD_ToDate,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
   IF LD_AVAILABLE > 0 THEN ASSIGN PC_ACTION = "7".
END.

IF PC_ACTION = "7" THEN DO:
   ASSIGN LC_ACCKEY = TRIM(PRODUCT.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/".
   RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"2",LD_ToDate,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
   ASSIGN pld_sop2laps  = LD_CASHVALUE
          pld_sop2apl   = (IF LD_AVAILABLE = 0 THEN 1 ELSE LD_AVAILABLE).
END.

RETURN "".
END PROCEDURE.

PROCEDURE CHECK_PRV_WRN:

    FIND FIRST BF-WARNINGS WHERE BF-warnings.refercode    = alpsubs.refercode
                          AND BF-warnings.serialno     = alpsubs.serialno
                          AND BF-WARNINGS.Wrn_Status   = "D"
                          AND BF-warnings.wrn_Action   = "1" 
                          NO-LOCK NO-ERROR.
    IF NOT AVAILABLE BF-WARNINGS THEN ASSIGN LC_ACTION = "1".
    ELSE IF LC_action = "5" THEN DO:
        FIND FIRST BF-WARNINGS WHERE BF-warnings.refercode    = alpsubs.refercode
                                 AND BF-warnings.serialno     = alpsubs.serialno
                                 AND BF-WARNINGS.Wrn_Status   = "D"
                                 AND (BF-warnings.wrn_Action   = "2" 
                                 OR  BF-warnings.wrn_Action   = "3")       
                                 NO-LOCK NO-ERROR.
        IF NOT AVAILABLE BF-WARNINGS THEN ASSIGN LC_action = "2". 

    END.

END PROCEDURE.

PROCEDURE CMP_LAPS_DATE:
    ASSIGN ld_lapsdate   = alpsubs.inception.
      /* compute the period that the cash value is enough for */
    FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".
    ASSIGN LC_ACCKEY = (TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/")
           LD_RTDATE = SUBFYL.Inception.
    FIND_LPSDATE:
    REPEAT:
      IF LD_RTDATE = SUBFYL.Expiry THEN DO:
          ASSIGN LD_RTDATE = SUBFYL.Expiry - 1.
          LEAVE FIND_LPSDATE.
      END.
      RUN value(getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"3",LD_RTDATE,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE,OUTPUT LD_AVAILABLE).
      IF RETURN-VALUE <> "" THEN RETURN "SOP-ERROR".
      IF LD_CASHVALUE = 0 THEN DO:
          LEAVE FIND_LPSDATE.
      END.
      IF LD_CASHVALUE < 0 THEN DO:
          ASSIGN LD_RTDATE = LD_RTDATE - 1.
          LEAVE FIND_LPSDATE.
      END.
      LD_RTDATE = LD_RTDATE + 1.
    END.
    ASSIGN ld_lapsdate = LD_RTDATE.
RETURN "".
END PROCEDURE.
