/************* CONFIRM WARNINGS*****************************/
DEF INPUT PARAMETER PD_EXDATE       AS DATE     NO-UNDO.

&SCOPED-DEFINE LETTER-EQUAL-DLM     "="
&SCOPED-DEFINE LETTER-SEPAR-DLM     "|"

DEF VAR LC_TYPE             AS CHAR     NO-UNDO.
DEF VAR LC_WORK             AS CHAR     NO-UNDO.
DEF VAR PC_LTRREF           AS CHAR     NO-UNDO.
DEF VAR LC_LANG             AS CHAR     NO-UNDO.
DEF VAR LD_TOT_AMOUNT       AS DEC      NO-UNDO.
DEF VAR LD_CASHVALUE        AS DEC      NO-UNDO.
DEF VAR LC_ACCKEY           AS CHAR     NO-UNDO.
DEF VAR LD_AVAILABLE        AS DEC      NO-UNDO.
DEF VAR LL_WORK             AS LOG      NO-UNDO.
DEF VAR LC_ACTION           AS CHAR     NO-UNDO.
DEF VAR ld_lapsdate         AS DATE     NO-UNDO.
DEF VAR LR_RECID            AS RECID    NO-UNDO.
DEF VAR LC_ULPDETAIL        AS CHAR     NO-UNDO.
DEF VAR Lc_DocDirectory     AS CHAR     NO-UNDO.
DEF VAR LC_FileName         AS CHAR     NO-UNDO.
DEF VAR LC_RETURN           AS CHAR     NO-UNDO.
DEF VAR LC_Program          AS CHAR     NO-UNDO. /* G.Farah */ 
DEF VAR li_i                AS INT      NO-UNDO. /* G.Farah */
DEF VAR LI_PolSerNo         AS INT      NO-UNDO. /* G.Farah */

DEF VAR LC_MSG                  AS CHAR             NO-UNDO.
DEF VAR MAIN-WIN                AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LH_PMSG                 AS WIDGET-HANDLE    NO-UNDO.
&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

DEF BUFFER BF-WARNINGS  FOR WARNINGS.
DEF BUFFER  B-WARNINGS  FOR WARNINGS.
DEF BUFFER    POLCOM    FOR POLCOM.
DEF BUFFER BF-POLCOM    FOR POLCOM.
DEF BUFFER BF-UNPAID    FOR UNPAID.
DEF BUFFER W-UNPAID     FOR unpaid.
/*
DEF BUFFER B-Smaalp     FOR Smaalp.
DEF BUFFER BUF-SMAALP   FOR Smaalp.
*/

DEFINE BUFFER BUF-POLCOM FOR POLCOM. /* G.farah */
DEFINE BUFFER X-POLCOM   FOR polcom. /* G.farah */

DEF TEMP-TABLE T-PolCancel 
    FIELD Product      AS CHAR 
    FIELD PolicyNo     AS INT 
    FIELD Pin          AS INT 
    FIELD PolCanceled  AS LOG 
    FIELD Reason       AS CHAR  
    INDEX idxPol    Product PolicyNo.

{incl\sysvar.I}
{incl\getprog.i}
{incl\dq-lookup.i}
{INSUR\Prod\alp\transactions\ALPTRN.I   "NEW"}
{INSUR\Prod\alp\transactions\ULPTRANS.I "NEW"}
{Insur\Funds\placeorder.i "NEW"}

DEF TEMP-TABLE TMP-ULPTRANS NO-UNDO LIKE ULPTRANS.

ASSIGN LC_MSG = "Confirm Warnings Please Wait!".

MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\Message.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).

FOR EACH WARNINGS WHERE WARNINGS.Extract_Date = PD_EXDATE
                    AND WARNINGS.Wrn_Status   = "W" NO-LOCK,
    EACH POLCOM WHERE POLCOM.Rec_Type  = "1" 
                  AND POLCOM.Product   = WARNINGS.Product
                  AND POLCOM.Policy_No = WARNINGS.Policy_No 
                NO-LOCK:
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN UNDO, RETURN "NO-PRODUCT".
    
    FIND W-UNPAID WHERE W-UNPAID.ReferCode  = Warnings.ReferCode 
                    AND W-UNPAID.SERIALNO   = WARNINGS.SERIALNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE W-UNPAID OR W-UNPAID.PRM_STATUS <> "U" THEN DO:
        FIND  B-WARNINGS WHERE RECID(B-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE B-WARNINGS THEN DO:
            IF LOCKED B-WARNINGS THEN RETURN "Record Locked Please Try Again Later".
            ELSE RETURN "Record Not Found".
        END.
        ASSIGN B-WARNINGS.Wrn_Status = "C".
        NEXT.
    END.
    FIND SUBFYL WHERE SUBFYL.SUB_SERNO = W-UNPAID.SERIALNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SUBFYL THEN UNDO, RETURN "SUBFYL-NOT-FOUND".
    
    ASSIGN LC_ULPDETAIL = ""
           PC_LTRREF    = ""
           LC_TYPE      = ""
           LI_PolSerNo  = Polcom.Pol_SerNo.
    
    IF Warnings.Wrn_Action = "1" THEN DO:
        RUN CREATE_LETTER("RM").
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
    END.
    IF Warnings.Wrn_Action = "2" THEN DO:
        /*IF PRODUCT.ALPRODUCT THEN DO: request# 11731*/
        RUN CASH_MODE.  
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        /*END.*/
        RUN CREATE_LETTER("MD").
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
    END.

    IF Warnings.Wrn_Action = "5" THEN DO:
        RUN APL_OPERATION.  /*APL*/
        IF RETURN-VALUE <> "" AND RETURN-VALUE <> "NO" THEN 
           UNDO, NEXT.
        IF RETURN-VALUE = "NO" THEN DO:
            RUN UPD_SMAALP("NO-APS").
            IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        END.
        ELSE DO:
            RUN SET_2_COLC.
            IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        END.
    END.
    IF Warnings.Wrn_Action = "7" THEN DO:
        RUN APL_OPERATION.  /*APL*/
        IF RETURN-VALUE <> "" AND RETURN-VALUE <> "NO" THEN 
           UNDO, NEXT.
        IF RETURN-VALUE = "NO" THEN DO:
            RUN UPD_SMAALP("NO-APS").
            IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        END.
        ELSE DO:
            RUN SET_2_COLC.
            IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        END.
    END.
    IF Warnings.Wrn_Action = "4" THEN DO:
        RUN POLICY_LAPSED.  /*SET POLICY TO LAPSED*/
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        RUN CREATE_LETTER("LP"). 
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
    END.
    IF Warnings.Wrn_Action = "6" THEN DO:
        RUN POLICY_LAPSED.  /*SET POLICY TO LAPSED*/
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
        RUN CREATE_LETTER("LR"). 
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
    END.

    IF Warnings.Wrn_Action = "9" AND NOT Product.ALProduct THEN DO:
        RUN CANCEL_POLICY.  /* Cancel Policy for Non Life Product*/
        IF RETURN-VALUE <> "" THEN DO:
            /*RUN UPDT_WARNINGS ("C").*/
           /* UNDO, NEXT. */ 
           NEXT .  /* sans Undo sinon il fera delete T-Polcancel Record */
        END.
        RUN CREATE_LETTER("CP").   
        IF RETURN-VALUE <> "" THEN UNDO, NEXT.
    END.  
    IF warnings.wrn_Action = "11" THEN DO:  /*to set the policy to paid up*/
        RUN POLICY_PaidUp.
        IF RETURN-VALUE <> "" THEN DO:

            NEXT.
        END.
    END.
    RUN UPDT_WARNINGS ("D").
END.

IF CAN-FIND (FIRST T-PolCancel NO-LOCK ) THEN DO:
    RUN lib\SysParam.p ("_SYSTEM.INI", "_Documents-Dir", OUTPUT Lc_DocDirectory). 
    OS-CREATE-DIR VALUE(Lc_DocDirectory + "\WrnExtrctPolCancel\").
    ASSIGN LC_FileName = STRING(DAY(PD_EXDATE),"99") + "-" + STRING(MONTH(PD_EXDATE),"99") + "-" + STRING(YEAR(PD_EXDATE),"9999") .
    OUTPUT TO VALUE (Lc_DocDirectory + "\WrnExtrctPolCancel\" + LC_FileName + ".Csv").
    MESSAGE "Product , PolicyNo , Pin , Policy Cancelled  ,  Reason ".
    FOR EACH T-PolCancel :
        EXPORT DELIMITER "," T-PolCancel.
    END.
    OUTPUT CLOSE.

    MESSAGE "Check the Policies Cancelled Details Exported Under " + Lc_DocDirectory + "\WrnExtrctPolCancel\" + LC_FileName + ".Csv"  
        VIEW-AS ALERT-BOX INFORMATION .
END.
RUN lib\Message.p (MAIN-WIN, "", {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).

RETURN "".

PROCEDURE CREATE_LETTER:
    DEF INPUT PARAMETER     PC_TYPE     AS CHAR     NO-UNDO.
    /*LETTERS FOR 1 & 2 & 3 & 5 ARE DONE IN RB AND THEY ONLY NEED REFCODE & PC_SERNO AS DETAILS*/
    IF LC_ULPDETAIL <> "" THEN ASSIGN LC_ULPDETAIL = SUBSTR(LC_ULPDETAIL,2).
    
    ASSIGN LC_TYPE = PC_TYPE
           LC_WORK = ("PC_REFCODE"   + {&LETTER-EQUAL-DLM} + Warnings.ReferCode         + {&LETTER-SEPAR-DLM} +
                      "PC_SERNO"     + {&LETTER-EQUAL-DLM} + STRING(Warnings.SerialNo)) .
           LC_lang = "2".  /* POLCOM.Lang*/
    IF LC_ULPDETAIL <> "" THEN 
        ASSIGN LC_WORK = LC_WORK  + {&LETTER-SEPAR-DLM} 
                       + "PC_ULPDETAIL" + {&LETTER-EQUAL-DLM} + LC_ULPDETAIL.
    RUN INSUR\LETTERS\CREATELETTER.P(LC_TYPE + ","+ LC_Lang,BUFFER POLCOM, Lc_Work, YES, OUTPUT PC_LtrRef).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR-LETTER-" + LC_TYPE.
    RETURN "".
END PROCEDURE.

PROCEDURE CASH_MODE:
    FOR EACH UNPAID WHERE  UNPAID.Prm_Status = "W"
                       AND UNPAID.PRODUCT    = POLCOM.PRODUCT
                       AND UNPAID.POLICY_NO  = POLCOM.POLICY_NO
                       AND UNPAID.SENT      <> "1" NO-LOCK:
        FIND BF-UNPAID WHERE RECID(BF-UNPAID) = RECID(UNPAID) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE BF-UNPAID THEN DO:
            RETURN "Unpaid Record Is Locked, Please Try Again Later-ERROR-CASH-MODE-1".
            /*RETURN "ERROR-CASH-MODE-1".*/
        END.
        ASSIGN BF-UNPAID.Prm_Status  = "U"
               BF-UNPAID.PaidFC      = 0
               BF-UNPAID.UnclearedFC = 0 
               BF-UNPAID.PaidLC      = 0 
               BF-UNPAID.UnclearedLC = 0 .
               /*UNPAID.DueDate*/

        /**rima-22/03/2006**/
        IF PRODUCT.ALPRODUCT THEN DO:
            FIND ALPSUBS OF UNPAID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE ALPSUBS THEN  ASSIGN ALPSUBS.Sub_Status = "U".
        END.

        IF UNPAID.ReferCode = "POL#" OR UNPAID.ReferCode = "REF#" THEN DO:
            FIND SUBFYL WHERE SUBFYL.Sub_SerNo = UNPAID.SerialNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAIL SUBFYL THEN ASSIGN SUBFYL.Sub_Status =  "U".
        END.
        /**rima-22/03/2006**/

    END.

    FIND BF-POLCOM WHERE RECID(BF-POLCOM) = RECID(POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE BF-POLCOM THEN DO:
        IF LOCKED BF-POLCOM THEN RETURN "Policy Record Is Locked Please Try Again Later-ERROR-CASH-MODE-2".
        ELSE RETURN "Policy Record Is Not Available-ERROR-CASH-MODE-2".
        
    END.
    IF PRODUCT.ALPRODUCT THEN DO:
        RUN UPD_SMAALP("CSH").
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
    ASSIGN /*BF-POLCOM.Pay_Mode = "C".*/
           BF-POLCOM.COL_CODE = "/21".
    RETURN "".
END PROCEDURE.

PROCEDURE SET_2_COLC:
    FIND BF-POLCOM WHERE RECID(BF-POLCOM) = RECID(POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE BF-POLCOM THEN DO:
        IF LOCKED BF-POLCOM THEN RETURN "Policy Record Is Locked Please Try Again Later-ERROR-SET_2_COLC-1".
        ELSE RETURN "Policy Record Is Not Available-ERROR-SET_2_COLC-1".
    END.
    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE SMAALP THEN DO:
        IF LOCKED SMAALP THEN RETURN "Advanced Life Record Is Locked Please Try Again Later-NO-SMAALP-1".
        ELSE RETURN "Advanced Life Record Not Available-NO-SMAALP-1".
    END.
    ASSIGN SMAALP.Lstupd = TODAY.
    IF NUM-ENTRIES(SMAALP.Wrn_Detail,"|") > 1 THEN ASSIGN POLCOM.COL_CODE = ENTRY(2,SMAALP.Wrn_Detail,"|").
    RETURN "".
END PROCEDURE.

PROCEDURE POLICY_LAPSED:
    FIND BF-POLCOM WHERE RECID(BF-POLCOM) = RECID(POLCOM) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE BF-POLCOM THEN DO:
        IF LOCKED BF-POLCOM THEN RETURN "Policy Record Is Locked Please Try Again Later-ERROR-POLICY_LAPSED".
        ELSE RETURN "Policy Record Is Not Available-ERROR-POLICY_LAPSED".
    END.
    ASSIGN BF-POLCOM.Status_Code = "L"
           BF-POLCOM.Status_Date = TODAY
           BF-POLCOM.Change_Date = WARNINGS.wrn_lapsdate.
    RELEASE BF-POLCOM.
    RUN UPD_SMAALP("LAP").
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    RETURN "".
END PROCEDURE.

PROCEDURE UPD_SMAALP:
    DEF INPUT PARAMETER PC_OPTION       AS CHAR     NO-UNDO.
    FIND SMAALP WHERE SMAALP.POL_SERNO = POLCOM.POL_SERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE SMAALP THEN DO:
        IF LOCKED SMAALP THEN RETURN "Advanced Life Record Is Locked Please Try Again Later-NO-SMAALP-2".
        ELSE RETURN "Advanced Life Record Not Available-NO-SMAALP-2".
    END.
    ASSIGN SMAALP.Lstupd = TODAY.
    IF PC_OPTION = "CSH" THEN DO:
       IF NUM-ENTRIES(SMAALP.Wrn_Detail,"|") < 2 THEN ASSIGN SMAALP.Wrn_Detail = " | ".
       ASSIGN ENTRY(2,SMAALP.Wrn_Detail,"|") = POLCOM.COL_CODE.
    END.
    IF PC_OPTION = "NO-APS" THEN ASSIGN SMAALP.PolApl = TRUE.
    RETURN "".
END PROCEDURE.

PROCEDURE APL_OPERATION:
DEF VAR LL_APSDONE AS LOG NO-UNDO.
Create-APL:
DO TRANSACTION 
   ON ERROR  UNDO Create-APL, RETURN "ERROR"
   ON ENDKEY UNDO Create-APL, RETURN "ERROR"
   ON STOP   UNDO Create-APL, RETURN "ERROR"
   ON QUIT   UNDO Create-APL, RETURN "ERROR":

    FOR EACH TMP-ULPTRANS:
        DELETE TMP-ULPTRANS.
    END.

    FIND UNPAID WHERE UNPAID.ReferCode  = Warnings.ReferCode 
                  AND UNPAID.SERIALNO   = WARNINGS.SERIALNO  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE UNPAID THEN UNDO Create-APL, RETURN "NO-APS-UNPAID".
    ASSIGN LR_RECID = RECID(UNPAID).

    FIND BF-UNPAID WHERE BF-UNPAID.ReferCode = "APS#" /*warnings.refercode*/
                     AND BF-UNPAID.SerialNo  = UNPAID.SERIALNO 
                   NO-LOCK NO-ERROR.
    IF AVAILABLE BF-UNPAID THEN DO:
        FIND BF-WARNINGS WHERE RECID(BF-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE BF-WARNINGS THEN DO:
            IF LOCKED BF-WARNINGS THEN ASSIGN LC_RETURN =  "Record Locked Please Try Again Later-ERROR-APL-OPERATION-1".
            ELSE ASSIGN LC_RETURN = "Record Not Found-ERROR-APL-OPERATION-1".
            UNDO Create-APL,RETURN LC_RETURN.
        END.
        ASSIGN BF-WARNINGS.Wrn_Status = "C".  
        RETURN "ERROR-APL-OPERATION-ALREADY-DONE".
    END.

    ASSIGN LC_ACCKEY = TRIM(PRODUCT.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/".
    RUN VALUE(GetProgram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"2",UNPAID.DUEDATE,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
    IF LD_AVAILABLE < 0 THEN DO:
        MESSAGE "Cannot Perform Automatic Premium Settlement!" SKIP(1) 
                "Cash Value not Enough For Operation, Policy " SKIP(1)
                 polcom.product + "/" + STRING(polcom.policy_no) SKIP(1)
                "Letter was cancelled".
        FIND BF-WARNINGS WHERE RECID(BF-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAILABLE BF-WARNINGS THEN DO:
            IF LOCKED BF-WARNINGS THEN ASSIGN LC_RETURN =  "Record Locked Please Try Again Later-ERROR-APL-OPERATION-3".
            ELSE ASSIGN LC_RETURN =  "Record Not Found-ERROR-APL-OPERATION-3".
            UNDO Create-APL,RETURN LC_RETURN. 
        END.
        ASSIGN BF-WARNINGS.Wrn_Status = "C".  
        RETURN "NO".
    END.
    RUN creat_aps(BUFFER UNPAID).
    IF RETURN-VALUE <> "" THEN UNDO Create-APL,RETURN RETURN-VALUE.
    
    RUN UPD_SMAALP("APL").
    IF RETURN-VALUE <> "" THEN UNDO Create-APL,RETURN RETURN-VALUE.
    LL_APSDONE = TRUE.
    /* for each unpaid for this policy get_sop if value >=0 then creat_aps.*/
    RUN TRY_2_APS.
    IF RETURN-VALUE <> "" AND RETURN-VALUE <> "NO" THEN UNDO Create-APL,RETURN RETURN-VALUE.
    IF RETURN-VALUE = "NO" THEN LL_APSDONE = FALSE.

    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.
    FOR EACH TMP-ULPTRANS NO-LOCK:
        CREATE TT-ULPTRANS.
        BUFFER-COPY TMP-ULPTRANS TO TT-ULPTRANS.
    END.
    ASSIGN LC_TYPE = "LA".
    RUN insur\prod\alp\transactions\gen_trs_ltr.p(LC_TYPE,OUTPUT PC_LtrRef).
    IF RETURN-VALUE <> "" THEN UNDO Create-APL, RETURN RETURN-VALUE.
    IF GL_DEVELOP THEN DO:
        MESSAGE "ROLL-BACK OPTION" SKIP(1)
                "Commit Transaction?" SKIP(1)
        VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Roll-Back Option..."
        UPDATE LL_WORK.
        IF NOT LL_Work THEN DO:
            UNDO Create-APL, RETURN "ERROR".
        END.
    END.    
    
END. /*TRANS*/

IF LL_APSDONE THEN RETURN "".
              ELSE RETURN "NO".

END PROCEDURE.


PROCEDURE Creat_APS:
    DEF PARAMETER BUFFER UNPAID FOR UNPAID.

    DEF BUFFER B-UNPAID         FOR UNPAID.

    DEF BUFFER UNPAPS           FOR UNPAID.
    DEF BUFFER UNPPOL           FOR UNPAID.
    
    DEF VAR ld_ChargePct    AS DEC      NO-UNDO.
    DEF VAR ld_Charge       AS DEC      NO-UNDO.
    DEF VAR ld_Amount       AS DEC      NO-UNDO.
    DEF VAR LC_FUNDCODE     AS CHAR     NO-UNDO.
    DEF VAR LC_PCTFUND      AS CHAR     NO-UNDO.

    /* CHECK IF THIS UNPAID RECORD ALREADY HAS APS*/
    FIND B-UNPAID WHERE B-UNPAID.ReferCode = "APS#" 
                    AND B-UNPAID.SerialNo  = UNPAID.serialno 
                 NO-LOCK NO-ERROR.
    IF AVAILABLE B-UNPAID THEN DO:
        MESSAGE "Cannot apply APS on this Policy! " + STRING(POLCOM.POLICY_NO).
        RETURN "ERROR".
    END.

    RUN INSUR\PROD\ALPGETSTR.P (POLCOM.PRODUCT,POLCOM.STR_NO,"LoanFundCode",POLCOM.CUR_CODE,OUTPUT LC_FUNDCODE).
    IF RETURN-VALUE <> "" THEN ASSIGN LC_FUNDCODE = "".

    ASSIGN LC_ACCKEY = TRIM(product.product) + "/" + TRIM(STRING(polcom.policy_no)) + "/APS-DUE"
           LC_PCTFUND  = "100".

    FOR EACH TT-ULPTRANS:
        DELETE TT-ULPTRANS.
    END.
    CLOSEAPS:
    DO TRANSACTION
       ON ERROR  UNDO CLOSEAPS, RETURN "ERROR"
       ON ENDKEY UNDO CLOSEAPS, RETURN "ERROR"
       ON STOP   UNDO CLOSEAPS, RETURN "ERROR"
       ON QUIT   UNDO CLOSEAPS, RETURN "ERROR":

        RUN INSUR\PROD\ALPGETSTR.P (POLCOM.PRODUCT,POLCOM.STR_NO,"TransChgAPL","",OUTPUT LC_work).
        ASSIGN ld_ChargePct = DEC(LC_work)
               ld_Amount    = (UNPAID.TotalFC - UNPAID.PaidFC  - UNPAID.Discount - UNPAID.AddDiscountFC)
               ld_Charge    = round(ld_Amount / ((100 - ld_ChargePct) / 100),2) - ld_Amount. 
        
        /*IF ld_Amount = 0 THEN RETURN "".*/

        CREATE ULPTRANS.
        ASSIGN ULPTRANS.Trn_Type     = "W" 
               ULPTRANS.Trn_Fiscal   = gc_fiscal 
               ULPTRANS.Trn_refer    = NEXT-VALUE(trnseq)   
               ULPTRANS.Cur_Code     = polcom.cur_code 
               ULPTRANS.PIN          = polcom.pin 
               ULPTRANS.Policy_No    = polcom.policy_no
               ULPTRANS.Pol_SerNo    = polcom.pol_serno
               ULPTRANS.Product      = polcom.product
               ULPTRANS.TRN_VDate    = unpaid.duedate
               ULPTRANS.User_No      = gi_userno
               ULPTRANS.Trn_date     = TODAY
               ULPTRANS.trn_Time     = STRING(TIME,"HH:MM:SS") 
               ULPTRANS.AgencyNo     = INT(GC_AGENCY)
               ULPTRANS.Fixed_Stamps = 0 
               ULPTRANS.Trn_Fees     =   ld_Charge
               ULPTRANS.Trn_Amount   = - (ld_Amount + ld_Charge)
               ULPTRANS.Trn_Fees     = - ULPTRANS.Trn_Fees
               ULPTRANS.trn_cost     = 0                                 
               ULPTRANS.trn_status   = "W"
               ULPTRANS.Acc_Type     = "APS"
               ULPTRANS.CC_Seq       = 0   
               ULPTRANS.TRN_HDR      = "#U" + unpaid.ReferCode + "/" + STRING(unpaid.SerialNo)
               ULPTRANS.TRN_SHDR     = "3"
               ULPTRANS.trn_rectyp   = "1"
               ULPTRANS.Surr_out_Acc = "" 
               ULPTRANS.Fund_out     = LC_FUNDCODE + "|" + LC_PCTFUND.
        
        
        RUN INSUR\PROD\ALP\TRANSACTIONS\ALPTrans_ACC.p(BUFFER ULPTRANS).
        IF RETURN-VALUE <> "" THEN DO: 
            IF GL_DEVELOP THEN MESSAGE "RETURN-VALUE " RETURN-VALUE.
            UNDO CLOSEAPS, RETURN "ALPTrans_ACC-ERROR " + RETURN-VALUE.
        END.

        CREATE TT-ULPTRANS.
        BUFFER-COPY ULPTRANS TO TT-ULPTRANS.
        
        RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P.
        IF RETURN-VALUE <> "" THEN UNDO CLOSEAPS, RETURN "DO_PLACEORDER-ERROR".
        
        CREATE TMP-ULPTRANS.
        BUFFER-COPY TT-ULPTRANS TO TMP-ULPTRANS.

        /*LC_ULPDETAIL = LC_ULPDETAIL + "!" + ULPTRANS.Trn_Type   + "^" 
                                          + STRING(ULPTRANS.Trn_Fiscal) + "^" 
                                          + STRING(ULPTRANS.Trn_refer).*/
        /* generate accounting */
        FIND CURRENT ULPTRANS NO-LOCK NO-ERROR.
        FIND UNPPOL WHERE UNPPOL.REFERCODE = "POL#" 
                      AND UNPPOL.SERIALNO  = ULPTRANS.SerialNo NO-LOCK NO-ERROR.
        IF NOT AVAIL UNPPOL THEN UNDO CLOSEAPS, RETURN "UNPPOL-NOT-FOUND".

        FIND UNPAPS WHERE UNPAPS.REFERCODE = "APS#" 
                      AND UNPAPS.SERIALNO  = ULPTRANS.SerialNo NO-LOCK NO-ERROR.
        IF NOT AVAIL UNPAPS THEN UNDO CLOSEAPS, RETURN "UNPAPS-NOT-FOUND".
        
        RUN INSUR\PROD\ALP\TRANSACTIONS\set-aps-topaid.P (BUFFER UNPAPS, BUFFER UNPPOL) . 
        /*IF RETURN-VALUE <> "" THEN MESSAGE "An Error Occured " + RETURN-VALUE skip(1)
                                           "Accounting Document Was Not Created"
                                   VIEW-AS ALERT-BOX ERROR.*/

     END. /*TRANS*/
RETURN "".
END PROCEDURE.

PROCEDURE TRY_2_APS:
    DEF BUFFER b-unpaid     FOR     unpaid.
    DEF VAR LC_ACCKEY   AS CHAR     NO-UNDO.

    ASSIGN LC_ACCKEY = TRIM(PRODUCT.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO)) + "/".

    FOR EACH UNPAID WHERE  UNPAID.Prm_Status = "U" 
                       AND UNPAID.PRODUCT    = POLCOM.PRODUCT
                       AND UNPAID.POLICY_NO  = POLCOM.POLICY_NO
                       AND UNPAID.ReferCode  = "POL#" NO-LOCK,
        EACH ALPSUBS WHERE ALPSUBS.ReferCode = UNPAID.REFERCODE
                       AND ALPSUBS.SerialNo  = UNPAID.SerialNo NO-LOCK:
        IF RECID(UNPAID) = LR_RECID THEN NEXT.
        FIND B-UNPAID WHERE B-UNPAID.ReferCode = "APS#" 
                        AND B-UNPAID.SerialNo  = UNPAID.SerialNo 
                      NO-LOCK NO-ERROR.
        IF AVAILABLE B-UNPAID THEN NEXT.
        RUN VALUE(Getprogram("insur\Prod\ALp\Transactions\GET_sop.p",gl_develop)) (POLCOM.POL_SERNO,LC_ACCKEY,"2",UNPAID.DUEDATE,OUTPUT LD_TOT_AMOUNT,OUTPUT LD_CASHVALUE, OUTPUT LD_AVAILABLE).
        IF LD_AVAILABLE >= 0 THEN DO: 
            RUN creat_aps(BUFFER UNPAID).
            IF RETURN-VALUE <> "" THEN RETURN "ERROR-TRY-2-APS " + RETURN-VALUE + "(" + POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) + ")".
        END.
        ELSE RETURN "NO".
    END.
    RETURN "".
END PROCEDURE.


PROCEDURE CANCEL_POLICY :
    DEF VAR LL_Done  AS LOG NO-UNDO.

    CREATE T-PolCancel.
    ASSIGN T-PolCancel.Product  = Polcom.Product
           T-PolCancel.PolicyNo = Polcom.Policy_No 
           T-PolCancel.Pin      = Polcom.Pin.
    RUN VALUE(Getprogram("insur\Letters\CancelPol.p",gl_develop))(Polcom.Pol_Serno,Subfyl.Inception ,OUTPUT LL_Done).
    IF RETURN-VALUE <> "" THEN DO:
        ASSIGN T-PolCancel.Reason      = RETURN-VALUE
               T-PolCancel.PolCanceled = LL_Done.
        RETURN RETURN-VALUE.
    END.
    ASSIGN T-PolCancel.PolCanceled = LL_Done .

RETURN "".
END PROCEDURE.

PROCEDURE POLICY_PaidUp:
    
    RUN VALUE(Getprogram("insur\Prod\PaidUp.p",gl_develop))(BUFFER SubFyl, INPUT LI_PolSerNo,INPUT-OUTPUT LC_Work).
    IF LC_Work <> "" THEN DO:
        RETURN LC_Work.
    END.
    
RETURN "".


END PROCEDURE.

PROCEDURE UPDT_WARNINGS:
    DEF INPUT PARAM Pstat AS CHAR NO-UNDO.

    /* ASSIGN LL_CANCELLD = (Pstat = "C")  
           LL_error    = (LC_WRN_ERR <> "").  */

    FIND BF-WARNINGS WHERE RECID(BF-WARNINGS) = RECID(WARNINGS) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE BF-WARNINGS THEN DO:
        /*ll_error = TRUE. */
        IF LOCKED BF-WARNINGS THEN RETURN "Warning Record Locked Please Try Again Later".
        ELSE RETURN "Warning Record Not Found".
    END.

    ASSIGN BF-WARNINGS.Wrn_Status = Pstat
           BF-WARNINGS.Ltr_Ref    = PC_LtrRef
           BF-WARNINGS.Ltr_Typ    = LC_TYPE.

    RETURN "".
END PROCEDURE.

/*PROCEDURE NOP:
    RETURN "".
END PROCEDURE.  */
