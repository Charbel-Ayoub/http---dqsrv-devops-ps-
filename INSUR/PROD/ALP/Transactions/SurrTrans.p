DEF PARAMETER BUFFER ULPTRANS FOR ULPTRANS.

DEF NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEF NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.

DEF BUFFER B-UNPAID FOR UNPAID.

DEF VAR LI_RATE         AS DEC      NO-UNDO.
DEF VAR LI_CurDec       AS INT      NO-UNDO.
DEF VAR LI_SerNo        AS INT      NO-UNDO.
DEF VAR LI_AccDoc       AS INT      NO-UNDO.
DEF VAR LD_CurRate      AS DEC      NO-UNDO.

&SCOPED-DEFINE  GL-CLIENTS       "_GL-CLIENTS"
&SCOPED-DEFINE  GL-CLAIMS        "_GL-CLAIMS"
&SCOPED-DEFINE  SURRENDER-VALUE  "SURRENDER-VALUE"
&SCOPED-DEFINE  SURRENDER-DUE    "SURRENDER-DUE"
&SCOPED-DEFINE  LOAN-POLICY      "LOAN-POLICY"
&SCOPED-DEFINE  INT-ON-LOANS     "INTEREST-CAPITAL"
&SCOPED-DEFINE  STP-ON-LOANS     "CLAIM-STAMPS-L"

{incl\sysvar.i}
{insur\funds\placeorder.i}

RUN Initialise.
IF RETURN-VALUE <> "" THEN RETURN "INITIALISE-ERROR".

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

    /*RUN INSUR\PROD\ALP\TRANSACTIONS\DO_PLACEORDER.P(BUFFER ULPTRANS).
    IF RETURN-VALUE <> "" THEN UNDO SURR_TRN, RETURN "ERROR-" + RETURN-VALUE.*/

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

FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN RETURN "CURRENCY NOT FOUND".
ASSIGN LI_CurDec = CURRENCY.Nbr_Dec.

FIND FIRST CYRATES WHERE CYRATES.Cur_Code    = POLCOM.Cur_Code 
                     AND CYRATES.Cur_Month   = MONTH(TODAY)
                     AND CYRATES.Fiscal_Year = STRING(YEAR(TODAY),"9999") NO-LOCK NO-ERROR.
IF NOT AVAILABLE CYRATES THEN RETURN "NO-CYRATES".
ASSIGN LI_Rate = CYRATES.Cur_Rate[DAY(TODAY)].

RETURN "".
END PROCEDURE.

PROCEDURE CreateUnpaid.

CRT_UNP:
DO TRANSACTION
   ON ERROR  UNDO CRT_UNP, RETURN "CRT_UNP ERROR"
   ON ENDKEY UNDO CRT_UNP, RETURN "CRT_UNP ENDKEY"
   ON STOP   UNDO CRT_UNP, RETURN "CRT_UNP STOP"
   ON QUIT   UNDO CRT_UNP, RETURN "CRT_UNP QUIT":

   
   GET-SERNO:
   REPEAT:
      FIND LAST B-UNPAID WHERE B-UNPAID.ReferCode = "SRV#" 
                           AND B-UNPAID.SerialNo > 0  NO-LOCK NO-ERROR.
      LI_SerNo = (IF AVAILABLE B-UNPAID THEN B-UNPAID.SerialNo ELSE 0) + 1.
      ASSIGN UNPAID.SerialNo = LI_SerNo NO-ERROR.
      IF NOT ERROR-STATUS:ERROR AND LI_SerNo > 0 THEN LEAVE GET-SERNO.
   END.
   
   CREATE UNPAID.
   ASSIGN UNPAID.ReferCode     = "SRV#"
          UNPAID.SerialNo      = LI_SerNo
          UNPAID.Product       = POLCOM.Product
          UNPAID.Policy_No     = POLCOM.Policy_No
          UNPAID.ReferNo       = POLCOM.Pol_SerNo
          UNPAID.PIN           = POLCOM.Acc_PIN 
          UNPAID.PINSeq        = POLCOM.Acc_PIN_Seq
          UNPAID.Agt_Code      = POLCOM.Agt_Code
          UNPAID.CollectorCode = (IF POLCOM.Col_Code = "" THEN "%" + POLCOM.Agt_Code ELSE POLCOM.Col_Code)
          UNPAID.Col_Code      = POLCOM.Col_Code 
          UNPAID.Cur_Code      = ULPTRANS.Cur_Code
          UNPAID.Prm_Status    = "U" 
          UNPAID.DueDate       = ULPTRANS.TRN_VDate 
          UNPAID.TotalFC       = - ULPTRANS.Trn_Amount
          UNPAID.PAIDFC        = 0
          UNPAID.PAIDLC        = 0
          UNPAID.PaidDate      = ?
          UNPAID.UNCLEAREDFC   = 0
          UNPAID.UNCLEAREDLC   = 0
          UNPAID.DIFFXCHNG     = 0
          UNPAID.DISCOUNT      = 0
          UNPAID.ADDDISCOUNTFC = 0
          UNPAID.ADDDISCOUNTLC = 0.

   IF UNPAID.Cur_Code <> "01" THEN DO:
       RUN lib\GetCYRat.p (TODAY, UNPAID.Cur_Code, OUTPUT LD_CurRate).
       IF RETURN-VALUE <> "" THEN UNDO, RETURN "C/Y RATE NOT FOUND".
       UNPAID.TotalLC = ROUND((UNPAID.TotalFC * LD_CurRate), LI_CurDec).
   END.
   ELSE ASSIGN UNPAID.TotalLC = UNPAID.TotalFC.

END.
RETURN "".
END PROCEDURE.

PROCEDURE CreateAccDocuments.

DEF VAR LC_CUR        AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR i             AS INT     NO-UNDO.
DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT     NO-UNDO.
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
DEF VAR LD_TotLC      AS DEC     NO-UNDO.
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
DEF VAR iReceipt      AS INT     NO-UNDO.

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

    FIND PRODUCT WHERE PRODUCT.Product = ULPTRANS.Product NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PRODUCT THEN UNDO CRT-ACC, RETURN "CRT-ACC-NO-PRODUCT".
     
    IF ULPTRANS.Trn_Amount = 0 THEN UNDO CRT-ACC, RETURN "AMOUNT ZERO".

    ASSIGN LI_DocNo    = LI_DocNo + 1
           LD_NetFC    = ULPTRANS.Trn_Amount - ULPTRANS.trn_cost - ULPTRANS.Trn_Fees - ULPTRANS.Fixed_Stamps
           LD_NetLC    = ROUND((LD_NetFC * LI_RATE), LI_CurDec)
           LD_ChgFC    = ULPTRANS.Trn_Fees
           LD_ChgLC    = ROUND((LD_ChgFC * LI_RATE), LI_CurDec)
           LD_TotFC    = ULPTRANS.Trn_Amount 
           LD_TotLC    = ROUND((LD_TotFC * LI_RATE), LI_CurDec)
           LD_LOANFC   = DEC(ENTRY(1,ULPTRANS.Surr_out_Acc,"|"))
           LD_LOANLC   = ROUND((LD_LOANFC * LI_RATE), LI_CurDec)
           LD_ILOANFC  = DEC(ENTRY(2,ULPTRANS.Surr_out_Acc,"|"))
           LD_ILOANLC  = ROUND((LD_ILOANFC * LI_RATE), LI_CurDec)
           LD_NetCC    = LD_NetFC
           LD_ChgCC    = LD_ChgFC
           LD_TotCC    = LD_TotFC
           LD_LOANCC   = LD_LOANFC
           LD_ILOANCC  = LD_ILOANFC
           iReceipt    = 0.
    
    /****************************************************************************/

    IF ULPTRANS.Cur_Code <> SYSENV.Budget_Cur THEN
          ASSIGN LD_NetCC   = ROUND(LD_NetLC / LD_CCurRate, LI_CCDec)
                 LD_ChgCC   = ROUND(LD_ChgLC / LD_CCurRate, LI_CCDec)
                 LD_TotCC   = ROUND(LD_TotLC / LD_CCurRate, LI_CCDec)
                 LD_LOANCC  = ROUND(LD_LOANLC / LD_CCurRate, LI_CCDec)
                 LD_ILOANCC = ROUND(LD_ILOANLC / LD_CCurRate, LI_CCDec).
            
                  
     /*FIND SUBFYL WHERE SUBFYL.Sub_SerNo = ULPTRANS.SerialNo /*LI_SubSerNo*/ NO-LOCK NO-ERROR.
     IF AVAILABLE SUBFYL THEN ASSIGN iReceipt = SUBFYL.Endors_No.*/
              
     RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&SURRENDER-VALUE},
                        (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_DBAcc).

     IF RETURN-VALUE <> "" THEN DO:
         RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&SURRENDER-VALUE} +
                      " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
         UNDO CRT-ACC, RETURN "CONTROL-ACCOUNT-ERROR-1".
     END. 
                    
     ASSIGN LC_Libelle = TRIM(ULPTRANS.Product) + "/" + TRIM(STRING(ULPTRANS.Policy_no)) +
                         (IF iReceipt > 0
                             THEN " R/" + TRIM(STRING(iReceipt))
                             ELSE "") + 
                         " (" + "SRV#" + " " +
                         TRIM(STRING(ULPTRANS.Trn_refer)) + ") on " +
                         string(ULPTRANS.Trn_date,"99/99/9999").

    RUN CreateDocHdr (LC_Libelle, LI_DocNo, LD_TotLC, "TR").
    LI_DocSeq = 1.
    RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", ULPTRANS.Cur_Code,
                                  LC_DBAcc, -1, 
                                  LD_TotLC, LD_TotLC,
                                  LD_TotCC, LD_TotFC).
    
    IF LD_LoanLC <> 0 THEN DO:
        RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&LOAN-POLICY}, 
                            (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_CRAcc).
        IF RETURN-VALUE <> "" THEN DO:
           RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&LOAN-POLICY} +
                          " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND").
           UNDO CRT-ACC, RETURN "CONTROL-ACCOUNT-ERROR-2".
        END.
        ELSE DO: 
           LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", ULPTRANS.Cur_Code,
                          LC_CRAcc,  1, 
                          LD_LoanLC, LD_LoanLC,
                          LD_LoanCC, LD_LoanFC).
        END.
    END.
    IF LD_ILoanLC <> 0 THEN DO:
        RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&INT-ON-LOANS} , "" , OUTPUT LC_CRAcc).
        IF RETURN-VALUE <> "" THEN DO:
           RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&INT-ON-LOANS} + " NOT FOUND").
           UNDO CRT-ACC, RETURN "CONTROL-ACCOUNT-ERROR-3".
        END.
        ELSE DO:
           LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", ULPTRANS.Cur_Code,
                          LC_CRAcc,   1, 
                          LD_ILoanLC, LD_ILoanLC,
                          LD_ILoanCC, LD_ILoanFC).
        END.                  
    END.
    IF LD_ChgLC <> 0 THEN DO:
        RUN lib\GetGLAcc.p ({&GL-CLAIMS} , {&STP-ON-LOANS} , "" , OUTPUT LC_CRAcc).
        IF RETURN-VALUE <> "" THEN DO:
           RUN SetError ("Control A/c: " + {&GL-CLAIMS} + "-" + {&STP-ON-LOANS} + " NOT FOUND").
           UNDO CRT-ACC, RETURN "CONTROL-ACCOUNT-ERROR-4".
        END. 
        ELSE DO:
           LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", ULPTRANS.Cur_Code,
                          LC_CRAcc, 1, 
                          LD_ChgLC, LD_ChgLC,
                          LD_ChgCC, LD_ChgFC).
        END.                  
    END.
    IF LD_NetLC <> 0 THEN DO:
        RUN lib\GetGLAcc.p ({&GL-CLIENTS} , {&SURRENDER-DUE}, 
                            (ULPTRANS.Cur_Code), OUTPUT LC_CRAcc).
        IF RETURN-VALUE <> "" THEN DO:
           RUN SetError ("Control A/c: " + {&GL-CLIENTS} + "-" + {&SURRENDER-DUE} +
                          " Cur : " + ULPTRANS.Cur_Code + " NOT FOUND").
           UNDO CRT-ACC, RETURN "CONTROL-ACCOUNT-ERROR-5".
        END. 
        ELSE DO:
           LI_DocSeq = LI_DocSeq + 1.
           RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, ULPTRANS.Cur_Code, ULPTRANS.Cur_Code,
                              LC_CRAcc, 1, 
                              LD_NetFC, LD_NetLC ,
                              LD_NetCC, LD_NetFC).
        END.                  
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
    /*LL_UpdateDB = (LI_AccDoc > 0).*/
    MESSAGE TRIM(STRING(LI_AccDoc,">>>,>>9")) "Accounting Documents will be Generated" SKIP(1)
       VIEW-AS ALERT-BOX INFORMATION.
RETURN "".
END PROCEDURE.


PROCEDURE CreateDocHdr:

    DEF INPUT PARAMETER PC_Libel  AS CHAR  NO-UNDO.
    DEF INPUT PARAMETER PI_DocNo  LIKE GLDOCHDR.Doc_No     NO-UNDO.
    DEF INPUT PARAMETER PD_TotLC  LIKE GLDOCHDR.LC_CREDIT  NO-UNDO.
    DEF INPUT PARAMETER PC_DocSrc LIKE GLDOCHDR.Doc_Source NO-UNDO.
    CREATE T-GLDOCHDR.
    ASSIGN T-GLDOCHDR.Fiscal_Year  = STRING(YEAR(TODAY))  /*LC_Fiscal*/
           T-GLDOCHDR.Station_No   = INTEGER(GC_Station) /*INTEGER(LC_Station)*/
           T-GLDOCHDR.Doc_No       = PI_DocNo
           T-GLDOCHDR.Doc_Date     = TODAY
           T-GLDOCHDR.Doc_Source   = PC_DocSrc
           T-GLDOCHDR.Doc_Desc     = PC_Libel
           T-GLDOCHDR.LC_Credit    = ABSOLUTE(PD_TotLC) 
           T-GLDOCHDR.LC_Debit     = ABSOLUTE(PD_TotLC)
           T-GLDOCHDR.Link_Type    = ""
           T-GLDOCHDR.Link_Refer   = ""
           T-GLDOCHDR.Nbr_Details  = 2
           T-GLDOCHDR.User_No      = 128      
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
    
    CREATE T-GLDOCDET.
    ASSIGN T-GLDOCDET.Fiscal_Year = STRING(YEAR(TODAY))   /*LC_Fiscal*/
           T-GLDOCDET.Station_No  = INTEGER(GC_Station)   /*INTEGER(LC_Station)*/
           T-GLDOCDET.Doc_No      = PI_DocNo
           T-GLDOCDET.Doc_Seq     = PI_DocSeq
           T-GLDOCDET.Doc_Date    = TODAY
           T-GLDOCDET.Third_Party = (PI_PIN > 0)
           T-GLDOCDET.PIN         = PI_PIN
           T-GLDOCDET.PIN_Seq     = PI_PINSeq
           T-GLDOCDET.GL_No       = PC_GLNO
           T-GLDOCDET.Cur_Code    = PC_AccCur
           T-GLDOCDET.Doc_Libelle = PC_Libelle
           T-GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
           T-GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
           T-GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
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

/*FIND CURRENT PLACEORDER NO-LOCK NO-ERROR.
IF NOT AVAILABLE PLACEORDER THEN RETURN "ERROR".*/
ASSIGN ULPTRANS.trn_status = "P"
       ULPTRANS.ReferCode  = UNPAID.ReferCode 
       ULPTRANS.SerialNo   = UNPAID.SerialNo
       ULPTRANS.trn_rectyp = "3"
       /*ULPTRANS.TRN_HDR    = ULPTRANS.TRN_HDR + " #O" +  PLACEORDER.PLORD_FISCAL + "-" + PLACEORDER.PLORD_Station + "-" + STRING(PLACEORDER.PLORD_OrdNo)*/.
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





