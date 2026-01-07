Define SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.


DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LD_CAmount   AS DEC  NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.
DEF VAR DESC_PIN     AS CHAR NO-UNDO.
DEF VAR LC_STATUS    AS CHAR NO-UNDO.
DEF VAR LL_PLACE     AS LOG  NO-UNDO.
DEF VAR li_accpin    AS INT  NO-UNDO.
DEF VAR li_accseq    AS INT  NO-UNDO.
DEF VAR LD_DBAMT     AS DEC  NO-UNDO.
DEF VAR LD_CRAMT     AS DEC  NO-UNDO.
DEF VAR LD_FcBal     AS DEC  NO-UNDO.
DEF VAR LC_price     AS CHAR NO-UNDO.
DEF VAR LC_prvfsc    AS CHAR NO-UNDO.
DEF VAR LC_accname   AS CHAR NO-UNDO.
DEF VAR LC_trnamnt   AS CHAR NO-UNDO.
DEF VAR LC_frais     AS CHAR NO-UNDO.
DEF VAR LC_pconf     AS CHAR NO-UNDO.
DEF VAR LC_stat      AS CHAR NO-UNDO.
DEF VAR LC_rcv_amnt  AS DEC  NO-UNDO.
DEF VAR lc_fundesc   AS CHAR NO-UNDO.

DEF BUFFER B-CODES FOR CODES.

{INCL\SYSVAR.I}

FOR EACH DOCDET WHERE DOCDET.DocType   = "ORDCONF-" + GC_STATION:
   DELETE DOCDET.
END.
FIND FIRST T-ORDPLACE NO-LOCK NO-ERROR.
IF AVAILABLE T-ORDPLACE THEN DO:
    FIND FIRST ORDPLACE WHERE ORDPLACE.ORDPLACE_NO  = T-ORDPLACE.ORDPLACE_NO
                          AND ORDPLACE.ORDPLACE_SEQ = T-ORDPLACE.ORDPLACE_SEQ NO-LOCK NO-ERROR.
    IF AVAILABLE ORDPLACE THEN ASSIGN LC_STAT = (IF ORDPLACE.ORDPLACE_Status = "P" THEN "Processed" ELSE "(Not Processed)").
END.
DEF BUFFER ORDPLACE FOR T-ORDPLACE.
  ASSIGN LC_prvfsc = STRING(INT(gc_fiscal) - 1). 
   FOR EACH ORDPLACE   /*WHERE ORDPLACE.ORDPLACE_NO = PI_REF*/          NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code   = ORDPLACE.CurCode NO-LOCK 
                       BREAK BY ORDPLACE.CurCode BY ORDPLACE.PIN:
       
       FIND funds WHERE FUNDS.FundCode = ORDPLACE.FundCode NO-LOCK NO-ERROR.
       IF AVAILABLE funds THEN ASSIGN Li_accpin = FUNDS.FundSrcPIN
                                      Li_accseq = FUNDS.FundSrcPINSeq
                                      lc_fundesc = FUNDS.FundDesc.
                          ELSE ASSIGN Li_accpin = 0
                                      Li_accseq = 0
                                      lc_fundesc =  "".
       
       /*
       IF li_accpin <> 0  THEN DO:
           FIND accounts WHERE accounts.pin   = li_accpin
                           AND accounts.pin_seq = li_accseq
                         NO-LOCK NO-ERROR.
           IF NOT AVAILABLE accounts THEN ASSIGN LC_accname = "".
                                     ELSE ASSIGN LC_accname = ACCOUNTS.Acc_Name.
           /*RUN lib\GetAcNam.p(Li_accpin,Li_accseq,NO,OUTPUT LC_accname).
           IF RETURN-VALUE <> "" THEN ASSIGN LC_accname = "".*/
           FIND tpacctf WHERE TPACCTF.Fiscal_Year = gc_fiscal 
                          AND TPACCTF.PIN         = li_accpin
                          AND TPACCTF.PIN_Seq     = li_accseq
                        NO-LOCK NO-ERROR.
           IF NOT AVAILABLE tpacctf THEN DO:
               MESSAGE "TPACCTF Not Available".
               RETURN "error".
           END.
           FIND FIRST ledger  WHERE   LEDGER.Fiscal_Year = gc_fiscal NO-LOCK NO-ERROR.
           IF NOT AVAILABLE ledger
                  THEN FIND ledger  WHERE   LEDGER.Fiscal_Year = LC_prvfsc NO-LOCK NO-ERROR.
           ASSIGN ld_dbamt = 0
                  ld_cramt = 0 
                  ld_fcbal = 0.
           RUN insur\lib\getbalat.p(TRUE, BUFFER TPACCTF, BUFFER LEDGER,TODAY,
                                    OUTPUT LD_DBAMT, OUTPUT LD_CRAMT, OUTPUT LD_FcBal).
       END.
       */
       
       find persons where persons.pin = ORDPLACE.PIN no-lock no-error.
       if available persons then ASSIGN DESC_PIN  = {incl\fullname.i}.
                            ELSE ASSIGN DESC_PIN  = "".
       
       /*FIND B-CODES WHERE B-CODES.TBL_NAME = "ORDER_STATUS"
                      AND B-CODES.CODE     = ORDPLACE.ORDPLACE_Status NO-LOCK NO-ERROR.
       IF AVAILABLE B-CODES THEN ASSIGN LC_STAT = B-CODES.Eng_Full.
                            ELSE ASSIGN LC_STAT = "".*/
      
      FIND FUNDS WHERE FUNDS.FundCode = ORDPLACE.FundCode NO-LOCK NO-ERROR.
      ASSIGN LL_PLACE = (IF AVAILABLE FUNDS THEN FUNDS.PlaceByAmt ELSE NO)
             LC_price = (IF (ORDPLACE.Placed_Trns = "S") 
                             THEN string(ORDPLACE.SBIDPValue,">>>,>>>,>>9.99<<<<<")
                             ELSE string(ORDPLACE.SASKPValue,">>>,>>>,>>9.99<<<<<")).
      ASSIGN LC_trnamnt = STRING(ORDPLACE.Placed_amount,">>>,>>>,>>>,>>9.99<")
             LC_frais   = (IF (ORDPLACE.Placed_Trns <> "S") 
                        THEN STRING((ORDPLACE.Placed_amount - (ORDPLACE.Placed_Part * ORDPLACE.SASKPValue)),"->>>>>>>>>>>9.99<")
                        ELSE STRING(((ORDPLACE.Placed_Part * ORDPLACE.SBIDPValue) - ORDPLACE.Placed_amount),"->>>>>>>>>>>9.99<"))
             LC_pconf   = (IF (ORDPLACE.Placed_Trns <> "P")
                           then STRING(ORDPLACE.Placed_Part * - 1)
                           else STRING(ORDPLACE.Placed_Part))
             /*LC_stat    = (IF ORDPLACE.ORDPLACE_Status = "P" THEN "" ELSE "Not Processed")*/
             LC_rcv_amnt = (IF (ORDPLACE.Placed_Trns <> "P")
                           THEN (ORDPLACE.Placed_amount * - 1)
                           ELSE (ORDPLACE.Placed_amount)).

        
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "ORDCONF-" + GC_STATION
             DOCDET.Det_Seq     = ORDPLACE.PIN 
             DOCDET.Det_Section = ORDPLACE.FundCode
             DOCDET.Det_Fld1    = (ORDPLACE.FundCode + "-" + lc_fundesc)              
             /*DOCDET.Det_Fld1    = STRING(li_accpin,">>>>>>9") + "-" + STRING(li_accseq,"999") + " / " + LC_accname*/
             DOCDET.Det_Fld2    = (IF ordplace.Required_Trns = "P" Then "Purchase" ELSE 
                                  (IF ordplace.Required_Trns = "S"  then "Sale" else "Switching")) + "^" +
                                   STRING(ORDPLACE.Placed_Part)
                                  /*(IF (ORDPLACE.Placed_Trns = "P") THEN ("Purchase") ELSE ("Sale")) + "^" + STRING(ORDPLACE.Placed_Part)*/
             DOCDET.Det_Fld3    = (STRING(LC_rcv_amnt, "->>>>>>>>9.99<"))
             /*DOCDET.Det_Fld3    = (IF (ORDPLACE.Placed_Trns = "S")THEN (STRING(LC_rcv_amnt, "->>>>>>>>9.99<")) ELSE (STRING(LC_rcv_amnt, ">>>>>>>>9.99<")))*/
             DOCDET.Det_Fld4    = string(LD_FcBal,"->>>>>>>>>>>9.99<")
             DOCDET.Det_Fld5    = (IF ORDPLACE.ORDPLACE_NO = 0 THEN ""
                                   ELSE (STRING(ORDPLACE.ORDPLACE_NO,">>>>>>>>>9") + "/" + 
                                         STRING(ORDPLACE.ORDPLACE_SEQ,">>>>9")))
             DOCDET.Det_Fld6    = CURRENCY.Cur_Short
             DOCDET.Det_Fld7    = DESC_PIN + "^" + LC_price + "^" + LC_frais + "^" + LC_pconf + "^" + LC_stat
             DOCDET.Det_Fld8    = STRING(ORDPLACE.ORDPLACE_DATE,"99/99/9999") + "^" + string(today,"99/99/9999").
    end. 
    find first DOCDET where DOCDET.DocType   = "ORDCONF-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        IF gl_develop THEN message "Nothing To Print".
        return "".
    end.
    ASSIGN LC_DocType = "ORDCONF-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "ORD-Conf"
             lc_work    = "insur\funds\funds.prl"
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Place Orders Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
RETURN "".
