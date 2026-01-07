/*
   Create Unpaid and generate accounting movements for alproduct transactions.
*/
DEF PARAMETER BUFFER ULPTRANS FOR ULPTRANS.

DEF NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEF NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.

DEF BUFFER B-UNPAID FOR UNPAID.
DEFINE BUFFER T-COMFILE FOR COMFILE.

DEF VAR LI_RATE         AS DEC      NO-UNDO.
DEF VAR LI_CurDec       AS INT      NO-UNDO.
DEF VAR LI_SerNo        AS INT      NO-UNDO.
DEF VAR LI_AccDoc       AS INT      NO-UNDO.
DEF VAR LD_CurRate      AS DEC      NO-UNDO.
DEF VAR LC_DBAcc1       AS CHAR     NO-UNDO.
DEF VAR LC_CRAcc1       AS CHAR     NO-UNDO.
DEF VAR LC_CRAcc2       AS CHAR     NO-UNDO.
DEF VAR LC_CRAcc3       AS CHAR     NO-UNDO.
DEF VAR LC_CRAcc4       AS CHAR     NO-UNDO.
DEF VAR LC_CYDBAcc1     AS CHAR     NO-UNDO.
DEF VAR LC_CYCRAcc1     AS CHAR     NO-UNDO.
DEF VAR LC_CYCRAcc2     AS CHAR     NO-UNDO.
DEF VAR LC_CYCRAcc3     AS CHAR     NO-UNDO.
DEF VAR LC_CYCRAcc4     AS CHAR     NO-UNDO.
DEF VAR LC_Libelle      AS CHAR     NO-UNDO.
DEF VAR LC_DOCSOURCE    AS CHAR     NO-UNDO.
DEF VAR LC_REFERCODE    AS CHAR     NO-UNDO.
DEF VAR iReceipt        AS INT INIT 0 NO-UNDO.
DEF VAR LD_TotLC        AS DEC      NO-UNDO.
DEF VAR LC_CUR        AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR i             AS INT     NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT INIT 0 NO-UNDO.
DEF VAR LI_CCDec      AS INT     NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LI_Nbr        AS INT EXTENT 2 NO-UNDO.
DEF VAR LD_TotalFC    AS DEC EXTENT 2 NO-UNDO.
DEF VAR LD_TotalLC    AS DEC EXTENT 2 NO-UNDO.
DEF VAR LD_CCTotal    AS DEC EXTENT 2 NO-UNDO.
DEF VAR LD_NetFC      AS DEC     NO-UNDO.
DEF VAR LD_NetLC      AS DEC     NO-UNDO.
DEF VAR LD_NetCC      AS DEC     NO-UNDO.
DEF VAR LD_ChgFC      AS DEC     NO-UNDO.
DEF VAR LD_ChgLC      AS DEC     NO-UNDO.
DEF VAR LD_ChgCC      AS DEC     NO-UNDO.
DEF VAR LD_TotFC      AS DEC     NO-UNDO.
DEF VAR LD_TotCC      AS DEC     NO-UNDO.
DEF VAR LD_LOANLC     AS DEC     NO-UNDO.
DEF VAR LD_LOANFC     AS DEC     NO-UNDO.
DEF VAR LD_LOANCC     AS DEC     NO-UNDO.
DEF VAR LD_ILOANLC    AS DEC     NO-UNDO.
DEF VAR LD_ILOANFC    AS DEC     NO-UNDO.
DEF VAR LD_ILOANCC    AS DEC     NO-UNDO.
DEF VAR LC_DBAcc      AS CHAR    NO-UNDO.
DEF VAR LC_CRAcc      AS CHAR    NO-UNDO.
DEF VAR LL_Error      AS LOG     NO-UNDO.
DEF VAR iNotBalanced  AS INT     NO-UNDO.

&SCOPED-DEFINE  GL-CLAIMS        "_GL-CLAIMS"
&SCOPED-DEFINE  SURRENDER-VALUE  "SURRENDER-VALUE"
&SCOPED-DEFINE  STP-ON-LOANS     "CLAIM-STAMPS-L"
&SCOPED-DEFINE  INT-ON-LOANS     "INTEREST-CAPITAL"

&SCOPED-DEFINE  GL-CLIENTS       "_GL-CLIENTS"
&SCOPED-DEFINE  LOAN-POLICY      "LOAN-POLICY"
&SCOPED-DEFINE  SURRENDER-DUE    "SURRENDER-DUE"

&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  CHG-ON-LOANS     "CHG-ON-LOANS"
&SCOPED-DEFINE  RECEIV-PREMIUM   "RECEIV-PREMIUMS"


{incl\sysvar.i}
{incl\DQ-LOOKUP.i}  
RUN Initialise.     
IF RETURN-VALUE <> "" THEN RETURN RETURN-value.

SURR_TRN:
DO TRANSACTION
   ON ERROR  UNDO SURR_TRN,  RETURN "ERROR-1"
   ON ENDKEY UNDO SURR_TRN,  RETURN "ERROR-2"
   ON STOP   UNDO SURR_TRN,  RETURN "ERROR-3"
   ON QUIT   UNDO SURR_TRN,  RETURN "ERROR-4":
    
    RUN CreateUnpaid.        
    IF RETURN-VALUE <> "" THEN UNDO SURR_TRN, RETURN "ERROR-" + RETURN-VALUE.

    RUN CreateAccDocuments.  
    IF RETURN-VALUE <> "" THEN UNDO SURR_TRN, RETURN "ERROR-" + RETURN-VALUE.  

    RUN CheckBalance.        
    IF RETURN-VALUE <> "" THEN UNDO SURR_TRN, RETURN "ERROR-" + RETURN-VALUE.  

    RUN GENERATE_ACTG.       
    IF RETURN-VALUE <> "" THEN UNDO SURR_TRN, RETURN "ERROR-" + RETURN-VALUE.
                          
    RUN UPDATE_ULPTRANS.     
    IF RETURN-VALUE <> "" THEN UNDO SURR_TRN, RETURN "ERROR-" + RETURN-VALUE.
                                            
END.

/************************************* internal procedures *************************************/
PROCEDURE Initialise.
    FOR EACH T-GLDOCHDR:
       DELETE T-GLDOCHDR.
    END.
    
    FOR EACH T-GLDOCDET:
       DELETE T-GLDOCDET.
    END.
    
    FIND POLCOM WHERE POLCOM.POL_SERNO = ULPTRANS.POL_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM  THEN RETURN "POLCOM NOT FOUND".
    
    FIND PRODSTR WHERE PRODSTR.PRODUCT = POLCOM.Product
                   AND PRODSTR.STR_NO  = POLCOM.STR_NO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODSTR THEN RETURN "NO-PRODSTR".
    
    FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
    
    FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CURRENCY THEN RETURN "CURRENCY NOT FOUND".
    ASSIGN LI_CurDec = CURRENCY.Nbr_Dec.
    
    FIND FIRST CYRATES WHERE CYRATES.Cur_Code    = POLCOM.Cur_Code 
                         AND CYRATES.Cur_Month   = MONTH(TODAY)
                         AND CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
    ASSIGN LI_Rate = CYRATES.Cur_Rate[DAY(TODAY)].

    ASSIGN LC_docsource = "TR"
           LD_TotFC    = ULPTRANS.Trn_Amount 
           LD_ChgFC    = ULPTRANS.Trn_Fees
           LD_LOANFC   = DEC(DQ-LOOKUP("LOAN",ULPTRANS.Surr_out_Acc,"0","=|"))
           LD_ILOANFC  = DEC(DQ-LOOKUP("LOANINT",ULPTRANS.Surr_out_Acc,"0","=|"))
           LD_LOANFC   = LD_LOANFC + DEC(DQ-LOOKUP("APS",ULPTRANS.Surr_out_Acc,"0","=|"))
           LD_ILOANFC  = LD_ILOANFC + DEC(DQ-LOOKUP("APSINT",ULPTRANS.Surr_out_Acc,"0","=|")).
           
    CASE ULPTRANS.Trn_Type:
        WHEN "W" THEN DO:    /* APS */
            ASSIGN LC_REFERCODE = "APS#"
                   LD_NetFC    = ULPTRANS.Trn_Amount - ULPTRANS.Trn_Fees.
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&LOAN-POLICY}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                                 OUTPUT LC_DBAcc1).
            IF RETURN-VALUE <> "" THEN DO:
                RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&LOAN-POLICY} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
                RETURN "CONTROL-ACCOUNT-ERROR-1".
            END. 
            ASSIGN LC_CYDBAcc1 = "01".
            RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&CHG-ON-LOANS} , "" , OUTPUT LC_CRAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&CHG-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-2".
            END. 
            ASSIGN LC_CYCRAcc1 = "01".
            /*
            RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&RECEIV-PREMIUM},(PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                                OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&RECEIV-PREMIUM} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-3".
            END. 
            ASSIGN LC_CYCRAcc2 = "01".
            */
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&SURRENDER-DUE},ULPTRANS.Cur_Code, OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&SURRENDER-DUE} +
                              " Cur : " + ULPTRANS.Cur_Code + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-4".
            END. 
            ASSIGN LC_CYCRAcc2 = ULPTRANS.Cur_Code.
        END.
        WHEN "Z" OR WHEN "X" THEN DO:    /* SETTLE APS */
            ASSIGN LC_REFERCODE = (IF ULPTRANS.Trn_Type = "Z" THEN "RAP#" ELSE "LNR#")
                   LD_NetFC    = ULPTRANS.Trn_Amount - LD_ILOANFC
                   LD_TotFC    = ULPTRANS.Trn_Amount + ULPTRANS.Trn_Fees.
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&SURRENDER-DUE},ULPTRANS.Cur_Code, OUTPUT LC_DBAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&SURRENDER-DUE} +
                              " Cur : " + ULPTRANS.Cur_Code + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-1".
            END. 
            ASSIGN LC_CYDBAcc1 = ULPTRANS.Cur_Code.

            RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&CHG-ON-LOANS} , "" , OUTPUT LC_CRAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&CHG-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-2".
            END. 
            ASSIGN LC_CYCRAcc1 = "01".

            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&LOAN-POLICY}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                                 OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
                RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&LOAN-POLICY} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
                RETURN "CONTROL-ACCOUNT-ERROR-1".
            END. 
            ASSIGN LC_CYCRAcc2 = "01".

            RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&INT-ON-LOANS} , "" , OUTPUT LC_CRAcc4).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&INT-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-5".
            END.
            ASSIGN LC_CYCRAcc4 = "01".
        END.
        WHEN "L" THEN DO:    /* Loan */
            ASSIGN LC_REFERCODE = "LOP#"
                   LD_NetFC    = ULPTRANS.Trn_Amount - ULPTRANS.Trn_Fees.
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&LOAN-POLICY}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                                 OUTPUT LC_DBAcc1).
            IF RETURN-VALUE <> "" THEN DO:
                RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&LOAN-POLICY} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
                RETURN "CONTROL-ACCOUNT-ERROR-1".
            END. 
            ASSIGN LC_CYDBAcc1 = "01".
            RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&CHG-ON-LOANS} , "" , OUTPUT LC_CRAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&CHG-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-2".
            END. 
            ASSIGN LC_CYCRAcc1 = "01".
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&SURRENDER-DUE},ULPTRANS.Cur_Code, OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&SURRENDER-DUE} +
                              " Cur : " + ULPTRANS.Cur_Code + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-4".
            END. 
            ASSIGN LC_CYCRAcc2 = ULPTRANS.Cur_Code.
        END.
        WHEN "9" OR WHEN "C" THEN DO:
            ASSIGN LC_REFERCODE = "SRV#"
                   LD_NetFC     = (IF ULPTRANS.Trn_Type = "C" THEN (ULPTRANS.Trn_Amount + ULPTRANS.Trn_Fees)
                                                              ELSE (ULPTRANS.Trn_Amount + ULPTRANS.Trn_Fees + LD_LOANFC + LD_ILOANFC)).
            RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&SURRENDER-VALUE},(PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                                 OUTPUT LC_DBAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&SURRENDER-VALUE} +
                             " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-1".
            END. 
            ASSIGN LC_CYDBAcc1 = "01".
            RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&STP-ON-LOANS} , "" , OUTPUT LC_CRAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&STP-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-2".
            END. 
            ASSIGN LC_CYCRAcc1 = "01".
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&SURRENDER-DUE}, (ULPTRANS.Cur_Code), OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&SURRENDER-DUE} +
                              " Cur : " + ULPTRANS.Cur_Code + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-3".
            END. 
            ASSIGN LC_CYCRAcc2 = ULPTRANS.Cur_Code.
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&LOAN-POLICY}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                                 OUTPUT LC_CRAcc3).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&LOAN-POLICY} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-4".
            END.
            ASSIGN LC_CYCRAcc3 = "01".
            RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&INT-ON-LOANS} , "" , OUTPUT LC_CRAcc4).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&INT-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-5".
            END.
            ASSIGN LC_CYCRAcc4 = "01".
        END.        
        /*WHEN "I" THEN DO:    /* BOOSTER */
            ASSIGN LC_REFERCODE = "PRM#"
                   LD_NetFC    = ULPTRANS.Trn_Amount - ULPTRANS.Trn_Fees.
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&LOAN-POLICY}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                                 OUTPUT LC_DBAcc1).
            IF RETURN-VALUE <> "" THEN DO:
                RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&LOAN-POLICY} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
                RETURN "CONTROL-ACCOUNT-ERROR-1".
            END. 
            ASSIGN LC_CYDBAcc1 = "01".
            RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&CHG-ON-LOANS} , "" , OUTPUT LC_CRAcc1).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&CHG-ON-LOANS} + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-2".
            END. 
            ASSIGN LC_CYCRAcc1 = "01".
            /*
            RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&RECEIV-PREMIUM},(PRODUCT.Br_Code + PRODUCT.Acc_Dest),
                                OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-END-MONTH} + "-" + {&RECEIV-PREMIUM} +
                              " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-3".
            END. 
            ASSIGN LC_CYCRAcc2 = "01".
            */
            RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&SURRENDER-DUE},ULPTRANS.Cur_Code, OUTPUT LC_CRAcc2).
            IF RETURN-VALUE <> "" THEN DO:
               RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&SURRENDER-DUE} +
                              " Cur : " + ULPTRANS.Cur_Code + " NOT FOUND").
               RETURN "CONTROL-ACCOUNT-ERROR-4".
            END. 
            ASSIGN LC_CYCRAcc2 = ULPTRANS.Cur_Code.
        END.
        */
        OTHERWISE DO:
            RETURN "Transaction Not Coded Yet".
        END.
    END CASE.
    RETURN "".
END PROCEDURE.

PROCEDURE CreateUnpaid.   
DEF VAR LD_AMT AS DEC NO-UNDO.
CRT_UNP:
DO TRANSACTION
   ON ERROR  UNDO CRT_UNP, RETURN "CRT_UNP ERROR"
   ON ENDKEY UNDO CRT_UNP, RETURN "CRT_UNP ENDKEY"
   ON STOP   UNDO CRT_UNP, RETURN "CRT_UNP STOP"
   ON QUIT   UNDO CRT_UNP, RETURN "CRT_UNP QUIT":
                                               
   IF ULPTRANS.Trn_Amount = 0 THEN RETURN "".

   IF ULPTRANS.Trn_Type = "W" THEN 
      ASSIGN li_serno = integer(entry(2,ULPTRANS.TRN_HDR,"/"))
             LD_AMT   = LD_TotFC.
   ELSE IF ULPTRANS.Trn_Type = "Z" THEN 
      ASSIGN LI_SERNO = 0
             LD_AMT   = LD_TotFC.
   ELSE IF ULPTRANS.Trn_Type = "L" THEN 
      ASSIGN LI_SERNO = 0
             LD_AMT   = LD_NETFC.
   ELSE IF LOOKUP(ULPTRANS.Trn_Type,"9,C") > 0 THEN 
      ASSIGN LI_SERNO = 0
             LD_AMT   = LD_NETFC.   
   /*ELSE IF ULPTRANS.Trn_Type = "I" THEN 
      ASSIGN LI_SERNO = 0
             LD_AMT   = LD_NETFC.*/
   ELSE IF ULPTRANS.Trn_Type = "X" THEN 
      ASSIGN LI_SERNO = 0
             LD_AMT   = LD_TotFC.
   ELSE RETURN "Transaction Not Coded Yet".

   CREATE UNPAID.
   IF LI_SERNO = 0 THEN DO:
       GET-SERNO:
       REPEAT:
          FIND LAST B-UNPAID WHERE B-UNPAID.ReferCode = LC_REFERCODE 
                               AND B-UNPAID.SerialNo > 0  NO-LOCK NO-ERROR.
          LI_SerNo = (IF AVAILABLE B-UNPAID THEN B-UNPAID.SerialNo ELSE 0) + 1.
          ASSIGN UNPAID.SerialNo  = LI_SerNo NO-ERROR.
          IF NOT ERROR-STATUS:ERROR AND LI_SerNo > 0 THEN LEAVE GET-SERNO.
       END.
   END.

   ASSIGN UNPAID.ReferCode     = LC_REFERCODE
          UNPAID.SerialNo      = LI_SerNo
          UNPAID.Product       = POLCOM.Product
          UNPAID.Policy_No     = POLCOM.Policy_No
          UNPAID.ReferNo       = POLCOM.Pol_SerNo
          UNPAID.PIN           = POLCOM.Acc_PIN 
          UNPAID.PINSeq        = 0 /*POLCOM.Acc_PIN_Seq*/ 
          UNPAID.Agt_Code      = POLCOM.Agt_Code
          UNPAID.CollectorCode = (IF LC_REFERCODE = "APS#" THEN "/LA" ELSE 
                                 (IF POLCOM.Col_Code = "" THEN "%" + POLCOM.Agt_Code ELSE "" /*POLCOM.Col_Code request#3875 */))
          UNPAID.Col_Code      = POLCOM.Col_Code /* what if APS ???*/
          UNPAID.Cur_Code      = POLCOM.Cur_Code
          UNPAID.Prm_Status    = "U" 
          UNPAID.DueDate       = ULPTRANS.TRN_VDate 
          UNPAID.TotalFC       = LD_AMT
          UNPAID.PAIDFC        = 0
          UNPAID.PAIDLC        = 0
          UNPAID.PaidDate      = ?
          UNPAID.UNCLEAREDFC   = 0
          UNPAID.UNCLEAREDLC   = 0
          UNPAID.DIFFXCHNG     = 0
          UNPAID.DISCOUNT      = 0
          UNPAID.ADDDISCOUNTFC = 0
          UNPAID.ADDDISCOUNTLC = 0.

   IF ULPTRANS.Trn_Type = "W" THEN ASSIGN UNPAID.TotalFC = ULPTRANS.Trn_Amount - ULPTRANS.Trn_Fees.

   IF UNPAID.Cur_Code <> "01" THEN DO:
       ASSIGN UNPAID.TotalLC = ROUND((UNPAID.TotalFC * LI_Rate), LI_CurDec).
   END.
   ELSE ASSIGN UNPAID.TotalLC = UNPAID.TotalFC.
   /*
   IF ULPTRANS.Trn_Type = "W" THEN DO:
       FIND SUBFYL WHERE SUBFYL.Sub_SerNo = LI_SerNo NO-LOCK NO-ERROR.
       IF NOT AVAILABLE SUBFYL THEN RETURN "NO-SUBFYL".
       ASSIGN iReceipt = SUBFYL.Endors_No.
       RUN Create-T-Com (BUFFER POLCOM , BUFFER SUBFYL , BUFFER PRODUCT , BUFFER PRODSTR).
       IF RETURN-VALUE <> "" THEN UNDO CRT_UNP, RETURN RETURN-VALUE.
   END.
   */   
END.
RETURN "".
END PROCEDURE.

PROCEDURE CreateAccDocuments.
    
FIND FIRST SYSENV NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".

FIND CURRENCY WHERE CURRENCY.Cur_Code = SYSENV.Budget_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "NO-CC-CY".
LI_CCDec = CURRENCY.Nbr_Dec.

RUN lib\GetCYRat.p (TODAY, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
IF RETURN-VALUE <> "" THEN RETURN "NO-CC-RATE".

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_DocNo = GLDOCHDR.Doc_No.
   ELSE LI_DocNo = 0.

LI_AccDoc = 0.

CRT-ACC:
DO TRANSACTION
    ON ERROR  UNDO CRT-ACC, RETURN "CRT-ACC-ERROR"
    ON ENDKEY UNDO CRT-ACC, RETURN "CRT-ACC-ENDKEY"
    ON STOP   UNDO CRT-ACC, RETURN "CRT-ACC-STOP"
    ON QUIT   UNDO CRT-ACC, RETURN "CRT-ACC-QUIT":
                
    ASSIGN LI_DocNo    = LI_DocNo + 1
           LD_TotLC    = ROUND((LD_TotFC * LI_RATE), LI_CurDec)
           LD_ChgLC    = ROUND((LD_ChgFC * LI_RATE), LI_CurDec)
           LD_LOANLC   = ROUND((LD_LOANFC * LI_RATE), LI_CurDec)
           LD_ILOANLC  = ROUND((LD_ILOANFC * LI_RATE), LI_CurDec)
           LD_NetLC    = ROUND((LD_NetFC * LI_RATE), LI_CurDec)
           LD_NetCC    = LD_NetFC
           LD_ChgCC    = LD_ChgFC
           LD_TotCC    = LD_TotFC
           LD_LOANCC   = LD_LOANFC
           LD_ILOANCC  = LD_ILOANFC.
           
    
    /****************************************************************************/

    IF ULPTRANS.Cur_Code <> SYSENV.Budget_Cur THEN
          ASSIGN LD_NetCC   = ROUND(LD_NetLC / LD_CCurRate, LI_CCDec)
                 LD_ChgCC   = ROUND(LD_ChgLC / LD_CCurRate, LI_CCDec)
                 LD_TotCC   = ROUND(LD_TotLC / LD_CCurRate, LI_CCDec)
                 LD_LOANCC  = ROUND(LD_LOANLC / LD_CCurRate, LI_CCDec)
                 LD_ILOANCC = ROUND(LD_ILOANLC / LD_CCurRate, LI_CCDec).
            
    ASSIGN LC_Libelle = TRIM(ULPTRANS.Product) + "/" + TRIM(STRING(ULPTRANS.Policy_no)) +
                        (IF iReceipt > 0
                        THEN " R/" + TRIM(STRING(iReceipt))
                        ELSE "") + 
                        " (" + LC_REFERCODE + " " +
                        TRIM(STRING(ULPTRANS.Trn_refer)) + ") on " +
                        string(ULPTRANS.Trn_date,"99/99/9999").

    IF LD_TotFC <> 0 AND LC_DBAcc1 <> "" THEN DO:
        ASSIGN LI_DocSeq = LI_DocSeq + 1.
        RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, LC_CYDBAcc1, ULPTRANS.Cur_Code,
                             LC_DBAcc1, -1, LD_TotFC, LD_TotLC,LD_TotCC, LD_TotFC).
        IF RETURN-VALUE <> "" THEN UNDO CRT-ACC, RETURN RETURN-VALUE.
    END.

    IF LD_ChgFC <> 0 AND LC_CRAcc1 <> "" THEN DO:
       ASSIGN LI_DocSeq = LI_DocSeq + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, LC_CYCRAcc1, ULPTRANS.Cur_Code,
                            LC_CRAcc1, 1, LD_ChgFC, LD_ChgLC,LD_ChgCC, LD_ChgFC).
       IF RETURN-VALUE <> "" THEN UNDO CRT-ACC, RETURN RETURN-VALUE. 
    END.

    IF LD_NetFC <> 0 AND LC_CRAcc2 <> "" THEN DO:
       ASSIGN LI_DocSeq = LI_DocSeq + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, LC_CYCRAcc2, ULPTRANS.Cur_Code,
                            LC_CRAcc2, 1, LD_NetFC, LD_NetLC ,LD_NetCC, LD_NetFC).
       IF RETURN-VALUE <> "" THEN UNDO CRT-ACC, RETURN RETURN-VALUE. 
    END.    

    IF LD_LoanFC <> 0 AND LC_CRAcc3 <> "" THEN DO:
       ASSIGN LI_DocSeq = LI_DocSeq + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, LC_CYCRAcc3, ULPTRANS.Cur_Code,
                            LC_CRAcc3,  1, LD_LoanFC, LD_LoanLC,LD_LoanCC, LD_LoanFC).
       IF RETURN-VALUE <> "" THEN UNDO CRT-ACC, RETURN RETURN-VALUE. 
    END.

    IF LD_ILoanFC <> 0 AND LC_CRAcc4 <> "" THEN DO:
       ASSIGN LI_DocSeq = LI_DocSeq + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, LC_CYCRAcc4, ULPTRANS.Cur_Code,
                            LC_CRAcc4,   1, LD_ILoanFC, LD_ILoanLC,LD_ILoanCC, LD_ILoanFC).
       IF RETURN-VALUE <> "" THEN UNDO CRT-ACC, RETURN RETURN-VALUE. 
    END.    
END. /*TRANSACTION*/

RETURN "".
END PROCEDURE.

PROCEDURE CheckBalance:
DEF VAR iNotBalanced  AS INT     NO-UNDO.
    ASSIGN /*LL_UpdateDB = no*/
           iNotBalanced = 0.
    FOR EACH T-GLDOCHDR:
        ASSIGN T-GLDOCHDR.LC_Debit  = 0
               T-GLDOCHDR.LC_Credit = 0.
        FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                              AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                              AND T-GLDOCDET.Doc_No = T-GLDOCHDR.Doc_No NO-LOCK:
            IF T-GLDOCDET.LC_Amount > 0 THEN
               T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
            ELSE
               T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
        END.
        ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).
        IF NOT T-GLDOCHDR.Balanced THEN
           iNotBalanced = iNotBalanced + 1.
    END.
    IF iNotBalanced > 0 THEN DO:
       MESSAGE TRIM(STRING(LI_AccDoc,">>>,>>9")) "Accounting Documents will be Generated." SKIP(1)
               "with" TRIM(STRING(iNotBalanced,">>>,>>9")) + " NOT BALANCED Documents!" SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
       RETURN "ERROR".   
    END.
    /*LL_UpdateDB = (LI_AccDoc > 0).
    MESSAGE TRIM(STRING(LI_AccDoc,">>>,>>9")) "Accounting Documents will be Generated" SKIP(1)
       VIEW-AS ALERT-BOX INFORMATION.*/
RETURN "".
END PROCEDURE.


PROCEDURE CreateDocHdr:

    DEF INPUT PARAMETER PC_Libel  AS CHAR  NO-UNDO.
    DEF INPUT PARAMETER PI_DocNo  LIKE GLDOCHDR.Doc_No     NO-UNDO.
    DEF INPUT PARAMETER PD_TotLC  LIKE GLDOCHDR.LC_CREDIT  NO-UNDO.
    DEF INPUT PARAMETER PC_DocSrc LIKE GLDOCHDR.Doc_Source NO-UNDO.
    
    CREATE T-GLDOCHDR.
    ASSIGN T-GLDOCHDR.Fiscal_Year  = STRING(YEAR(TODAY))  
           T-GLDOCHDR.Station_No   = INTEGER(GC_Station) 
           T-GLDOCHDR.Doc_No       = PI_DocNo
           T-GLDOCHDR.Doc_Date     = TODAY
           T-GLDOCHDR.Doc_Source   = PC_DocSrc
           T-GLDOCHDR.Doc_Desc     = PC_Libel
           T-GLDOCHDR.LC_Credit    = ABSOLUTE(PD_TotLC) 
           T-GLDOCHDR.LC_Debit     = ABSOLUTE(PD_TotLC)
           T-GLDOCHDR.Link_Type    = ""
           T-GLDOCHDR.Link_Refer   = ""
           T-GLDOCHDR.Nbr_Details  = 2 /*MUST BE UPDATED LATER*/
           T-GLDOCHDR.User_No      = GI_USERNO
           T-GLDOCHDR.Balanced     = no
           T-GLDOCHDR.Posted       = no
           T-GLDOCHDR.Reversed     = NO
           LI_AccDoc = LI_AccDoc + 1.
RETURN "".
END PROCEDURE.


PROCEDURE CreateDocDetail:

    DEF INPUT PARAMETER PI_DocNo    AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_DocSeq   AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_PIN      AS INT      NO-UNDO.
    DEF INPUT PARAMETER PI_PINSeq   AS INT      NO-UNDO.
    DEF INPUT PARAMETER PC_Libelle  AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_AccCur   AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_OrgCur   AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PC_GLNO     AS CHAR     NO-UNDO.
    DEF INPUT PARAMETER PI_SIGN     AS INT      NO-UNDO.
    DEF INPUT PARAMETER PD_FCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_LCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_CCAmt    AS DEC      NO-UNDO.
    DEF INPUT PARAMETER PD_OCAmt    AS DEC      NO-UNDO.

    IF PI_DocSeq = 1 THEN DO:
       RUN CreateDocHdr (LC_Libelle, PI_DocNo, LD_TotLC, LC_docsource).
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.

    IF PC_AccCur = "01" THEN PD_FCAmt = PD_LCAmt.

    CREATE T-GLDOCDET.
    ASSIGN T-GLDOCDET.Fiscal_Year = STRING(YEAR(TODAY))   
           T-GLDOCDET.Station_No  = INTEGER(GC_Station)   
           T-GLDOCDET.Doc_No      = PI_DocNo
           T-GLDOCDET.Doc_Seq     = PI_DocSeq
           T-GLDOCDET.Doc_Date    = TODAY
           T-GLDOCDET.Third_Party = (PI_PIN > 0)
           T-GLDOCDET.PIN         = PI_PIN
           T-GLDOCDET.PIN_Seq     = PI_PINSeq
           T-GLDOCDET.GL_No       = PC_GLNO
           T-GLDOCDET.Cur_Code    = PC_AccCur
           T-GLDOCDET.Doc_Libelle = PC_Libelle
           T-GLDOCDET.FC_Amount   = (ABSOLUTE(PD_FCAmt) * PI_Sign)
           T-GLDOCDET.LC_Amount   = (ABSOLUTE(PD_LCAmt) * PI_Sign)
           T-GLDOCDET.CC_Amount   = (ABSOLUTE(PD_CCAmt) * PI_Sign)
           T-GLDOCDET.OC_Amount   = ABSOLUTE(PD_OCAmt)
           T-GLDOCDET.Org_Cur     = PC_OrgCur
           T-GLDOCDET.Anl_Status  = ""
           T-GLDOCDET.Formula_ID  = "".

RETURN "".
END PROCEDURE.

PROCEDURE SETERROR:
DEF INPUT PARAMETER cMsg AS CHAR NO-UNDO.
    MESSAGE cMsg VIEW-AS ALERT-BOX ERROR.
    RETURN "".
END PROCEDURE.


PROCEDURE UPDATE_ULPTRANS:
    FIND CURRENT ULPTRANS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
    IF NOT AVAILABLE ULPTRANS THEN RETURN "NO-ULPTRANS".

    IF ULPTRANS.Trn_Amount = 0 THEN RETURN "".

    ASSIGN ULPTRANS.ReferCode  = UNPAID.ReferCode 
           ULPTRANS.SerialNo   = UNPAID.SerialNo.

END.

PROCEDURE GENERATE_ACTG:
DEF VAR LR_RECID        AS RECID        NO-UNDO.
DEF VAR LL_Error        AS LOG          NO-UNDO.
DEF VAR LC_Work         AS CHAR         NO-UNDO.
    UPDATE-DOCHDR:
    DO TRANSACTION ON ERROR  UNDO UPDATE-DOCHDR, RETURN "UPDATE-DOCHDR-ERROR"
                   ON STOP   UNDO UPDATE-DOCHDR, RETURN "UPDATE-DOCHDR-STOP"
                   ON QUIT   UNDO UPDATE-DOCHDR, RETURN "UPDATE-DOCHDR-QUIT"
                   ON ENDKEY UNDO UPDATE-DOCHDR, RETURN "UPDATE-DOCHDR-ENDKEY":

        FOR EACH T-GLDOCHDR NO-LOCK:
            FIND GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                            AND GLDOCHDR.Station_No  = T-GLDOCHDR.Station_No 
                            AND GLDOCHDR.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK NO-ERROR.
            IF NOT AVAIL GLDOCHDR THEN DO:
                CREATE GLDOCHDR.
                BUFFER-COPY T-GLDOCHDR
                         TO   GLDOCHDR.
            END.
            ASSIGN LR_RECID = RECID(GLDOCHDR).
            FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                                  AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                                  AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
                FIND GLDOCDET WHERE GLDOCDET.Fiscal_Year = T-GLDOCDET.Fiscal_Year
                                AND GLDOCDET.Station_No  = T-GLDOCDET.Station_No 
                                AND GLDOCDET.Doc_No      = T-GLDOCDET.Doc_No 
                                AND GLDOCDET.Doc_Seq     = T-GLDOCDET.Doc_Seq NO-LOCK NO-ERROR.   
                IF NOT AVAIL GLDOCDET THEN DO:
                    CREATE GLDOCDET.
                    BUFFER-COPY T-GLDOCDET
                             TO   GLDOCDET.
                END.
            END.

            /* Post Created Document */
            LL_Error = no.
            RUN acc\gl\Doc-Post.p (LR_RECID).
            IF RETURN-VALUE <> "" THEN DO:
               MESSAGE "Error [" + RETURN-VALUE + "] Occured while Posting Document!" SKIP(1)
                      "Please Inform Data Quest Immediately." SKIP(1)
                  VIEW-AS ALERT-BOX ERROR.
               ASSIGN LC_Work = GC_Dir + "GLDocErr.txt"
                      LL_Error = yes.
               RUN acc\gl\R-AcDoc.p (LR_RECID, OUTPUT LC_WORK).
               RUN util\ViewFilD.w (LC_WORK).
            END.
            IF LL_Error THEN
               UNDO UPDATE-DOCHDR, RETURN "ERROR-POSTING".
        END.
    END.
RETURN "".
END PROCEDURE.
/*
PROCEDURE Create-T-Com :

DEF PARAMETER BUFFER T-POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER SUBFYL    FOR SUBFYL.
DEF PARAMETER BUFFER PRODUCT   FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR   FOR PRODSTR.
DEF VAR LC_Work       AS CHAR           NO-UNDO.
DEF VAR LI_RoundTo    AS INT            NO-UNDO.
DEF VAR LI_RoundLC    AS INT            NO-UNDO.
DEF VAR LD_AgtComRate AS DEC            NO-UNDO.
DEF VAR LD_AgtComFC   AS DEC            NO-UNDO.
DEF VAR LD_AgtComLC   AS DEC            NO-UNDO.
DEF VAR LD_IntComRate AS DEC            NO-UNDO.
DEF VAR LD_IntComFC   AS DEC            NO-UNDO.
DEF VAR LD_IntComLC   AS DEC            NO-UNDO.
DEF VAR LD_PolCurRate AS DEC            NO-UNDO.
DEF VAR LI_ValueDate  AS INT            NO-UNDO.
DEF VAR LD_AdjComRate AS DEC            NO-UNDO.
DEF VAR LD_OvrComRate AS DEC            NO-UNDO.
DEF VAR LD_OvrRates   AS DEC  EXTENT 4  NO-UNDO.
DEF VAR LI_AgtLevel   AS INT            NO-UNDO.
DEF VAR LC_Agent      AS CHAR           NO-UNDO.
DEF VAR LC_Parents    AS CHAR           NO-UNDO.
DEF VAR LI_Nbr        AS INT            NO-UNDO.
DEF VAR i             AS INT            NO-UNDO.
DEF VAR LI_Level      AS INT            NO-UNDO.
DEF VAR LD_ComRate    AS DEC            NO-UNDO.
DEF VAR LI_PolYear    AS INT            NO-UNDO.
DEF VAR LI_Duration   AS INT            NO-UNDO.
DEF VAR LD_Discount   AS DEC            NO-UNDO.
DEF VAR LD_DiscShare  AS DEC            NO-UNDO.
DEF VAR LD_TotalCom   AS DEC            NO-UNDO.

IF SUBFYL.FC_Net   = 0 OR SUBFYL.Com_Rate = 0 THEN RETURN "".

RUN lib\GetCYDes.p  ("01", no, OUTPUT LC_Work).
    ASSIGN LI_RoundLC = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYDes.p  (SUBFYL.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN LI_RoundTo = INTEGER(ENTRY(3, LC_Work)).
RUN lib\GetCYRat.p (SUBFYL.Issued, SUBFYL.Cur_Code, OUTPUT LD_PolCurRate).

ASSIGN LI_PolYear    = INTEGER(SUBSTR(STRING(T-POLCOM.Policy_Seq,"9999"),1,2))
       LI_Duration   = (IF PRODUCT.Category <> "L" 
                           THEN 1
                           ELSE (Year(T-POLCOM.Expiry) - Year(T-POLCOM.Inception)))
       LI_AgtLevel   = INTEGER(T-POLCOM.Level)
       LD_Discount   = SUBFYL.Discount + SUBFYL.AddDiscount.

IF T-POLCOM.Agt_Type = "M" AND               /* Marketing Sales Force */
   LI_AgtLevel > 1       THEN DO:          /* and Not a UNIT-HEAD   */
   FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PYRAMID THEN
      ASSIGN LD_OvrRates = 100.
   ELSE DO:
      IF PYRAMID.Effective > SUBFYL.Issued THEN DO:
         ASSIGN LD_OvrRates [1] = PYRAMID.Previous_Pct[1] 
                LD_OvrRates [2] = PYRAMID.Previous_Pct[2] 
                LD_OvrRates [3] = PYRAMID.Previous_Pct[3] 
                LD_OvrRates [4] = PYRAMID.Previous_Pct[4].
      END.
      ELSE DO:
         ASSIGN LD_OvrRates [1] = PYRAMID.Override_Pct[1] 
                LD_OvrRates [2] = PYRAMID.Override_Pct[2] 
                LD_OvrRates [3] = PYRAMID.Override_Pct[3] 
                LD_OvrRates [4] = PYRAMID.Override_Pct[4].
      END.
   END.
   ASSIGN LD_AdjComRate = ROUND(SUBFYL.Com_Rate * 
                                LD_OvrRates[LI_AgtLevel] / 100, LI_RoundTo)
          LD_OvrComRate = 100 - LD_OvrRates[LI_AgtLevel].
   IF PRODSTR.Ovrd_Period < LI_PolYear + 1 THEN
      LD_OvrComRate = 0.
END.
ELSE DO:
   ASSIGN LD_AdjComRate = SUBFYL.Com_Rate
          LD_OvrComRate = 0.
END.

ASSIGN LI_ValueDate  = (YEAR(TODAY) * 100) + MONTH(TODAY)
       LD_AgtComRate = ROUND(LD_AdjComRate  * 
                            (100 - SUBFYL.IntrodComRate) / 100, LI_RoundTo)
       LD_AgtComFC   = ROUND(SUBFYL.FC_Net  * LD_AgtComRate / 100,LI_RoundTo)
       LD_AgtComLC   = ROUND((LD_AgtComFC   * LD_PolCurRate), LI_RoundLC)
       LD_IntComRate = LD_AdjComRate - LD_AgtComRate
       LD_IntComFC   = ROUND(SUBFYL.FC_Net  * LD_IntComRate / 100,LI_RoundTo) 
       LD_IntComLC   = ROUND((LD_IntComFC   * LD_PolCurRate), LI_RoundLC)
                       /* Agent pays Maximum his Commission and Co. pays the balance (if any) */
       LD_TotalCom   = ROUND(SUBFYL.FC_Net  * SUBFYL.Com_Rate / 100,LI_RoundTo).
IF LD_Discount <> 0 THEN 
   ASSIGN LD_Discount = (IF LD_Discount > 0
                         THEN MINIMUM(LD_Discount, LD_TotalCom)
                         ELSE MAXIMUM(LD_Discount, LD_TotalCom)).

DO TRANSACTION
   ON ERROR  UNDO,  RETURN "ERROR"
   ON ENDKEY UNDO,  RETURN "ERROR"
   ON STOP   UNDO,  RETURN "ERROR"
   ON QUIT   UNDO,  RETURN "ERROR":

   IF LD_AgtComFC <> 0 THEN DO:   /* Main Agent Record */
      CREATE T-COMFILE.
      ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                           (LD_AgtComRate / SUBFYL.Com_Rate), LI_RoundTo)
             T-COMFILE.Agt_Code    = SUBFYL.Agt_Code
             T-COMFILE.Cur_Code    = SUBFYL.Cur_Code
             T-COMFILE.RecType     = "0"      /* Commission */
             T-COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
             T-COMFILE.ComStatus   = "U"
             T-COMFILE.PolYear     = LI_PolYear
             T-COMFILE.PolDuration = LI_Duration
             T-COMFILE.ComValue    = LI_ValueDate
             T-COMFILE.FC_ComAmt   = LD_AgtComFC
             T-COMFILE.LC_ComAmt   = LD_AgtComLC
             T-COMFILE.FC_Discount = LD_DiscShare
             T-COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
             T-COMFILE.ComType     = "C"      /* Commission */
             T-COMFILE.ComRate     = LD_AgtComRate
             T-COMFILE.IntRate     = LD_IntComRate
             T-COMFILE.OvrRate     = LD_OvrComRate
             T-COMFILE.AppliedRate = LD_AgtComRate
             T-COMFILE.SrcAgt      = SUBFYL.Agt_Code.
   END.
   
   IF LD_IntComFC <> 0 THEN DO:   /* Introductory Agent Record */
      CREATE T-COMFILE.      
      ASSIGN LD_DiscShare        = - Round(LD_Discount * 
                                           (LD_IntComRate / SUBFYL.Com_Rate), LI_RoundTo)
             T-COMFILE.Agt_Code    = SUBFYL.IntrodAgt
             T-COMFILE.Cur_Code    = SUBFYL.Cur_Code
             T-COMFILE.RecType     = "1"      /* Introductory Com. */
             T-COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
             T-COMFILE.ComStatus   = "U"
             T-COMFILE.PolYear     = LI_PolYear
             T-COMFILE.PolDuration = LI_Duration
             T-COMFILE.ComValue    = LI_ValueDate
             T-COMFILE.FC_ComAmt   = LD_IntComFC
             T-COMFILE.LC_ComAmt   = LD_IntComLC
             T-COMFILE.FC_Discount = LD_DiscShare
             T-COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
             T-COMFILE.ComType     = "I"      /* Introd.Com. */
             T-COMFILE.ComRate     = LD_AgtComRate
             T-COMFILE.IntRate     = LD_IntComRate
             T-COMFILE.OvrRate     = LD_OvrComRate
             T-COMFILE.AppliedRate = LD_IntComRate
             T-COMFILE.SrcAgt      = SUBFYL.Agt_Code.
   END.

   IF LD_OvrComRate > 0 AND
      LI_AgtLevel   > 1 THEN DO:          /* Distribute Override */
      FIND AGTPYR WHERE AGTPYR.Agt_Code = SUBFYL.Agt_Code
                    AND AGTPYR.Pyr_ID   = PRODSTR.Pyr_ID
                    AND AGTPYR.Level    = T-POLCOM.Level NO-LOCK NO-ERROR.
      IF AVAILABLE AGTPYR THEN DO:
         IF LI_AgtLevel = 2 THEN 
            ASSIGN LC_Parents = AGTPYR.UH_Code.
         ELSE 
            IF LI_AgtLevel = 3 THEN 
               ASSIGN LC_Parents = AGTPYR.CN_Code + "," + AGTPYR.UH_Code.
            ELSE
               ASSIGN LC_Parents = AGTPYR.SL_Code + "," + 
                                   AGTPYR.CN_Code + "," + AGTPYR.UH_Code.
         ASSIGN LI_Nbr   = LI_AgtLevel - 1
                LI_Level = LI_AgtLevel.
         DO i = 1 TO LI_Nbr:
            ASSIGN LC_Agent = ENTRY(i, LC_Parents)
                   LI_Level = LI_Level - 1.
            IF LC_Agent = "" THEN NEXT.
            ASSIGN LD_ComRate  = ROUND(SUBFYL.Com_Rate * 
                                       (LD_OvrRates[Li_Level] - 
                                         LD_OvrRates[LI_AgtLevel])
                                                       / 100, 2)
                   LD_AgtComFC = ROUND(SUBFYL.FC_Net * LD_ComRate / 100, LI_RoundTo)
                   LD_AgtComLC = ROUND((LD_AgtComFC  * LD_PolCurRate), LI_RoundLC).
            IF LD_AgtComFC <> 0 THEN DO:
               CREATE T-COMFILE.
               ASSIGN LD_DiscShare        = - Round(LD_Discount * (LD_ComRate / SUBFYL.Com_Rate), LI_RoundTo)
                      T-COMFILE.Agt_Code    = LC_Agent
                      T-COMFILE.Cur_Code    = SUBFYL.Cur_Code
                      T-COMFILE.RecType     = "2"    /* Override Com.*/
                      T-COMFILE.ComSerNo    = SUBFYL.Sub_SerNo
                      T-COMFILE.ComStatus   = "U"
                      T-COMFILE.PolYear     = LI_PolYear
                      T-COMFILE.PolDuration = LI_Duration
                      T-COMFILE.ComValue    = LI_ValueDate
                      T-COMFILE.FC_ComAmt   = LD_AgtComFC
                      T-COMFILE.LC_ComAmt   = LD_AgtComLC
                      T-COMFILE.FC_Discount = LD_DiscShare
                      T-COMFILE.LC_Discount = Round(LD_DiscShare * LD_PolCurRate, LI_RoundLC)
                      T-COMFILE.ComType     = "O"    /* Overriding */
                      T-COMFILE.ComRate     = LD_AgtComRate
                      T-COMFILE.IntRate     = LD_IntComRate
                      T-COMFILE.OvrRate     = LD_OvrComRate
                      T-COMFILE.AppliedRate = LD_ComRate
                      T-COMFILE.SrcAgt      = SUBFYL.Agt_Code.            
            END.
         END.
      END.
   END.
END. /* TRANSACTION */
RETURN "".
END PROCEDURE.
*/
