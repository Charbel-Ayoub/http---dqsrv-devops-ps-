/*---------------------------------------------------------------------
         File: acc\gl\Doc-Chck.p
       AUTHOR: Nabil J. Salloum
         DATE: July 22nd, 1996
      Purpose: Post G/L Document Checking - Same as Doc-Post.p w/o Updates
    Parameter: DOC-RECID    RECID(W-GLDOCHDR)
         Note: Document Must not be Posted.

----------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT PARAMETER DOC-RECID  AS RECID  NO-UNDO.
   
DEF VAR LC_WORK    AS CHAR NO-UNDO.
DEF VAR LI_Month   AS INT  NO-UNDO.
DEF VAR LD_Date    AS DATE NO-UNDO.
DEF VAR LC_PrvYear AS CHAR NO-UNDO.
DEFINE SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR
    FIELD T_KEY          AS DEC
    INDEX GLDOCHDR IS PRIMARY FISCAL_YEAR STATION_NO DOC_NO.
  
DEFINE SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET
    FIELD T_KEY          AS DEC
    INDEX GLDOCDET IS PRIMARY FISCAL_YEAR STATION_NO DOC_NO DOC_SEQ.
{incl\GetCur.i}

DEF VAR LD_BalLC   AS DEC  NO-UNDO.
DEF VAR LD_BalCC   AS DEC  NO-UNDO.
DEF VAR LD_CCBal   AS DEC  NO-UNDO.
DEF VAR LD_CCRate  AS DEC  NO-UNDO.

DEF WORK-TABLE W-GLDOCHDR NO-UNDO LIKE GLDOCHDR.
DEF WORK-TABLE W-GLDOCDET NO-UNDO LIKE GLDOCDET.

FIND T-GLDOCHDR WHERE RECID(T-GLDOCHDR) = DOC-RECID NO-LOCK NO-ERROR.
CREATE W-GLDOCHDR.
BUFFER-COPY   T-GLDOCHDR
         TO W-GLDOCHDR.
FOR EACH T-GLDOCDET WHERE T-GLDOCDET.FISCAL_YEAR = T-GLDOCHDR.FISCAL_YEAR
                      AND T-GLDOCDET.STATION_NO  = T-GLDOCHDR.STATION_NO 
                      AND T-GLDOCDET.DOC_NO      = T-GLDOCHDR.DOC_NO NO-LOCK:
    CREATE W-GLDOCDET.
    BUFFER-COPY   T-GLDOCDET
             TO W-GLDOCDET.
END.

ASSIGN LC_PrvYear = STRING(INTEGER(GC_Fiscal) - 1, "9999").
         
MAKE-POSTING:
   DO TRANSACTION 
      ON ERROR   UNDO, RETURN "ERROR"
      ON QUIT    UNDO, RETURN "ERROR"
      ON STOP    UNDO, RETURN "ERROR"
      ON ENDKEY  UNDO, RETURN "ERROR":

      FIND FIRST W-GLDOCHDR EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE W-GLDOCHDR THEN DO:
         RUN AppMsg IN DQ-LIB1 ("GL0801", "I", OUTPUT LC_WORK).
         UNDO MAKE-POSTING, RETURN "ERROR".
      END.
      
      /******* DONE WHEN CREATING W-GLDOCDET - June 11, 1997 *************
      /* If Reversal Document consider orginal Document Date to get the
         Control C/Y rate (LD_CC_Rate), else consider document's date */
      ASSIGN W-GLDOCHDR.Posted = yes
             LI_Month = MONTH(W-GLDOCHDR.Doc_Date)
             LD_Date = IF W-GLDOCHDR.Doc_Source = "97" 
                          THEN date(substr(W-GLDOCHDR.Doc_Desc, 24, 10))
                          ELSE W-GLDOCHDR.Doc_Date.
      RUN lib\GetCYRat.p(LD_Date, CY_CC_Code, OUTPUT LD_CC_Rate).
      IF RETURN-VALUE = "ERROR" THEN UNDO MAKE-POSTING, RETURN "ERROR".
      ******************************************************************/
      ASSIGN LD_BalLC   = 0
             LD_BalCC   = 0
             LD_CCBal   = 0.
      FOR EACH W-GLDOCDET WHERE W-GLDOCDET.Fiscal_Year = W-GLDOCHDR.Fiscal_Year
                            AND W-GLDOCDET.Station_No  = W-GLDOCHDR.Station_No
                            AND W-GLDOCDET.Doc_No      = W-GLDOCHDR.Doc_No:
          IF W-GLDOCDET.Cur_Code = CY_CC_Code THEN
             ASSIGN LD_BalLC = LD_BalLC + W-GLDOCDET.LC_Amount
                    W-GLDOCDET.CC_Amount = W-GLDOCDET.FC_Amount
                    LD_BalCC = LD_BalCC + W-GLDOCDET.CC_Amount.
          ASSIGN LD_CCBal = LD_CCBal + W-GLDOCDET.CC_Amount.
      END.
      /* MESSAGE "CC-Bal:" LD_CCBal SKIP
              "Bal-LC:" LD_BalLC SKIP
              "Bal-CC:" LD_BalCC. */
      IF LD_CCBal <> 0 THEN DO:
         IF LD_BalLC <> 0 THEN DO:
            ASSIGN LD_CCRate = ABSOLUTE(LD_BalLC / LD_BalCC)
                   LD_CCBal  = 0.
            /* MESSAGE "CC-Rate:" LD_CCRate. */
            FOR EACH W-GLDOCDET WHERE W-GLDOCDET.Fiscal_Year = W-GLDOCHDR.Fiscal_Year
                                  AND W-GLDOCDET.Station_No  = W-GLDOCHDR.Station_No
                                  AND W-GLDOCDET.Doc_No      = W-GLDOCHDR.Doc_No:
                IF W-GLDOCDET.Cur_Code <> CY_CC_Code THEN DO:
                   ASSIGN W-GLDOCDET.CC_Amount = ROUND(W-GLDOCDET.LC_Amount / LD_CCRate,CY_CC_DEC).
                END.
                ASSIGN LD_CCBal = LD_CCBal + W-GLDOCDET.CC_Amount.
            END.
         END.
         /* MESSAGE "CC-Bal:" LD_CCBal. */
         IF LD_CCBal <> 0 THEN DO:
            FIND FIRST W-GLDOCDET WHERE W-GLDOCDET.Fiscal_Year = W-GLDOCHDR.Fiscal_Year 
                                    AND W-GLDOCDET.Station_No  = W-GLDOCHDR.Station_No
                                    AND W-GLDOCDET.Doc_No      = W-GLDOCHDR.Doc_No
                                    AND W-GLDOCDET.Cur_Code <> CY_CC_Code 
                                    AND ABSOLUTE(W-GLDOCDET.CC_Amount) > ABSOLUTE(LD_CCBal)
                                    NO-ERROR.
            IF AVAILABLE W-GLDOCDET THEN
               ASSIGN W-GLDOCDET.CC_Amount = W-GLDOCDET.CC_Amount - LD_CCBal.
            ELSE DO:
               UNDO MAKE-POSTING, RETURN "UNBALANCED F-CY".
            END.
         END.
      END.
      
      ASSIGN W-GLDOCHDR.Posted   = yes
             W-GLDOCHDR.Balanced = yes
             LI_Month          = MONTH(W-GLDOCHDR.Doc_Date).
                         
      FOR EACH W-GLDOCDET WHERE W-GLDOCDET.Fiscal_Year = W-GLDOCHDR.Fiscal_Year
                            AND W-GLDOCDET.Station_No  = W-GLDOCHDR.Station_No
                            AND W-GLDOCDET.Doc_No      = W-GLDOCHDR.Doc_No NO-LOCK:
          
          IF W-GLDOCDET.Third_Party THEN DO:
             /*** UPDATE 3rd Party Account ***/
             FIND ACCOUNTS WHERE ACCOUNTS.PIN = W-GLDOCDET.PIN
                             AND ACCOUNTS.PIN_Seq = W-GLDOCDET.PIN_Seq
                            NO-LOCK NO-ERROR.
             /*** CHECK FOR CORRUPTION HERE: {acc\accounts.err} ***/
             IF NOT AVAILABLE ACCOUNTS THEN DO:
                IF LOCKED ACCOUNTS THEN DO:
                   UNDO MAKE-POSTING, RETRY MAKE-POSTING.
                END.
                ELSE DO:
                   LC_Work = "TPA: " + TRIM(STRING(W-GLDOCDET.PIN,">>>>>>>>9")) + "-" +
                             STRING(W-GLDOCDET.PIN_Seq,"99") + " NOT FOUND".
                   UNDO MAKE-POSTING, RETURN LC_Work.
                END.
             END.
             
             IF ACCOUNTS.Cur_Code <> W-GLDOCDET.Cur_Code THEN DO:
                LC_Work = "TPA: " + TRIM(STRING(W-GLDOCDET.PIN,">>>>>>>>9")) + "-" +
                          STRING(W-GLDOCDET.PIN_Seq,"99") + " C/Y: " + ACCOUNTS.Cur_Code +
                          " # TRN C/Y: " + W-GLDOCDET.Cur_Code.
                UNDO MAKE-POSTING, RETURN LC_Work.
             END.
             
             FIND TPACCTF WHERE TPACCTF.Fiscal_Year  = W-GLDOCDET.Fiscal_Year
                            AND TPACCTF.PIN          = W-GLDOCDET.PIN
                            AND TPACCTF.PIN_Seq      = W-GLDOCDET.PIN_Seq
                           NO-LOCK NO-ERROR.
             IF NOT AVAILABLE TPACCTF THEN DO:
                IF LOCKED TPACCTF THEN DO:
                   UNDO MAKE-POSTING, RETRY MAKE-POSTING.
                END.
                ELSE DO:
                   IF W-GLDOCDET.Fiscal_Year = LC_PrvYear THEN DO: 
                   END.
                   ELSE DO:
                      LC_Work = "TPA: " + TRIM(STRING(W-GLDOCDET.PIN,">>>>>>>>9")) + "-" +
                                STRING(W-GLDOCDET.PIN_Seq,"99") + " BAL. NOT FOUND.".
                      UNDO MAKE-POSTING, RETURN LC_Work.
                   END.
                END.
             END.
          END.  /*** END UPDATE 3rd Party Account ***/

          DO:   /*** UPDATE G/Ledger  Account ***/
             FIND CHART WHERE CHART.GL_NO = W-GLDOCDET.GL_NO NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CHART THEN DO:
                LC_Work = "G/L: " + STRING(W-GLDOCDET.GL_NO,"99-999-99.9") + 
                          " NOT FOUND.".
                UNDO MAKE-POSTING, RETURN LC_Work.
             END.
             IF CHART.Cur_Code <> W-GLDOCDET.Cur_Code THEN DO:
                LC_Work = "G/L: " + STRING(W-GLDOCDET.GL_NO,"99-999-99.9") + 
                          " C/Y: " + CHART.Cur_Code +
                          " # TRN C/Y: " + W-GLDOCDET.Cur_Code.
                UNDO MAKE-POSTING, RETURN LC_Work.
             END.             
             FIND LEDGER  WHERE LEDGER.Fiscal_Year  = W-GLDOCDET.Fiscal_Year
                            AND LEDGER.GL_NO        = W-GLDOCDET.GL_NO
                             NO-LOCK NO-ERROR.
             IF NOT AVAILABLE LEDGER THEN DO:
                IF LOCKED LEDGER THEN DO:
                   UNDO MAKE-POSTING, RETRY MAKE-POSTING.
                END.
                ELSE DO:
                   IF W-GLDOCDET.Fiscal_Year = LC_PrvYear THEN DO:
                   END.
                   ELSE DO:
                      LC_Work = "G/L: " + STRING(W-GLDOCDET.GL_NO,"99-999-99.9") + 
                                " BAL. NOT FOUND.".
                      UNDO MAKE-POSTING, RETURN LC_Work.
                   END.
                END.
             END.
          END.  /*** END UPDATE G/Ledger  Account ***/
      END.  /* END FOR EACH W-GLDOCDET... */
   END.  /* END TRANSACTION */
RETURN "".

/* EOF acc\gl\Doc-Chck.p */
