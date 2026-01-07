DEF INPUT PARAM PI_SERNO AS INT  NO-UNDO.
DEF INPUT PARAM PD_FDATE AS DATE NO-UNDO.

&SCOPED-DEFINE  GL-END-MONTH     "_GL-END-MONTH"
&SCOPED-DEFINE  UNPAID-PREMIUM   "RECEIV-PREMIUMS"
&SCOPED-DEFINE  TRANSITORY-ACC   "_GL-TRANSITORY"
&SCOPED-DEFINE  PREMIUM-INCOME   "REG-ACC-PROD"
&SCOPED-DEFINE  GL-COMMISSION    "_GL-COMMISSION"
&SCOPED-DEFINE  DUE-DISCOUNTS    "DUE-DISCOUNTS"


DEF VAR LD_FDate      AS DATE    NO-UNDO.
DEF VAR LD_TDate      AS DATE    NO-UNDO.
DEF VAR LC_PremIncAcc AS CHAR    NO-UNDO.
DEF VAR LC_UnpPremAcc AS CHAR    NO-UNDO.
DEF VAR LC_DiscGLAcc  AS CHAR    NO-UNDO.
DEF VAR LC_Libelle    AS CHAR    NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LI_DocNo      AS INT     NO-UNDO.
DEF VAR LI_DocSeq     AS INT     NO-UNDO.
DEF VAR LC_SubType    AS CHAR    NO-UNDO.
DEF VAR LD_CCTotal    AS DEC     NO-UNDO.
DEF VAR LC_CCurCode   AS CHAR    NO-UNDO.
DEF VAR LD_CCurRate   AS DEC     NO-UNDO.
DEF VAR LD_FCurRate   AS DEC     NO-UNDO.
DEF VAR LD_TotDBLC    AS DEC     NO-UNDO.
DEF VAR LD_TotCRLC    AS DEC     NO-UNDO.
DEF VAR LD_TotalFC    AS DEC     NO-UNDO.
DEF VAR LD_TotalLC    AS DEC     NO-UNDO.
DEF VAR LD_TotLC      AS DEC     NO-UNDO.
DEF VAR LI_Nbr        AS INT     NO-UNDO.
DEF VAR LD_DiscountLC AS DEC     NO-UNDO.
DEF VAR LD_DiscountCC AS DEC     NO-UNDO.
DEF VAR LD_AccNetFC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetLC   AS DEC     NO-UNDO.
DEF VAR LD_AccNetCC   AS DEC     NO-UNDO.
DEF VAR LI_RoundLC    AS INT     NO-UNDO.

/* IssueSubfyl */
DEF VAR LI_FirstDocNo AS INT     NO-UNDO.
DEF VAR LI_BOMStation AS INT     NO-UNDO.
DEF VAR LD_Rate       AS DEC     NO-UNDO.
DEF VAR LI_CurDec     AS INT     NO-UNDO.
DEF VAR LD_NetLC      AS DEC     NO-UNDO.
DEF VAR LI_LCDec      AS INT     NO-UNDO.
DEF VAR LD_ChargesLC  AS DEC     NO-UNDO.
DEF VAR cProdStr      AS CHAR    NO-UNDO.
DEF VAR iStrNo        AS INT     NO-UNDO.
DEF VAR LD_StampsRate AS DEC     NO-UNDO.
DEF VAR LD_MunTaxRate aS DEC     NO-UNDO.
DEF VAR LL_TaxExempt  AS LOG     NO-UNDO.
DEF VAR LL_StpExempt  AS LOG     NO-UNDO.
DEF VAR LD_StpRate    AS DEC     NO-UNDO.
DEF VAR LD_TaxRate    AS DEC     NO-UNDO.
DEF VAR LD_FixedLC    AS DEC     NO-UNDO. 
DEF VAR LD_FixedFC    AS DEC     NO-UNDO.
DEF VAR LD_CostFC     AS DEC     NO-UNDO.
DEF VAR LD_CostLC     AS DEC     NO-UNDO.
DEF VAR LD_StampsLC   AS DEC     NO-UNDO.
DEF VAR LD_TaxLC      AS DEC     NO-UNDO.
DEF VAR LI_CCDec      AS INT     NO-UNDO.
DEF VAR LD_RINetPrm   AS DEC     NO-UNDO.
DEF VAR LD_RIExpiry   AS DATE    NO-UNDO.
DEF VAR LI_PrvCess    AS INT     NO-UNDO.
DEF VAR LI_NRec       AS INT     NO-UNDO.

/* Initialize */
DEF VAR LC_ErrCYRates  AS CHAR NO-UNDO.

DEF VAR LD_CYRates      AS DEC   EXTENT 99 NO-UNDO.
DEF VAR LI_Rounding     AS INT   EXTENT 99 NO-UNDO.
DEF VAR LI_RoundDec     AS INT   EXTENT 99 NO-UNDO.

DEF VAR LD_CYDate       AS DATE  NO-UNDO.
DEF VAR LC_Msg          AS CHAR  NO-UNDO.
DEF VAR LL_Work         AS LOG   NO-UNDO.
DEF VAR LL_Err          AS LOG   NO-UNDO.

DEF VAR LD_Date         AS DATE  NO-UNDO.
DEF VAR LI_Station      AS INT   NO-UNDO.
DEF VAR LI_Error        AS INT   NO-UNDO.
DEF VAR LL_One          AS LOG   NO-UNDO INIT NO.

DEF NEW SHARED TEMP-TABLE T-GLDOCDET NO-UNDO LIKE GLDOCDET.
DEF NEW SHARED TEMP-TABLE T-GLDOCHDR NO-UNDO LIKE GLDOCHDR.

{incl\sysvar.i}

FIND FIRST SYSENV NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "SYSENV-NOT-FOUND".

RUN Initialise.
IF RETURN-VALUE <> "" THEN RETURN "INITIALISE-ERROR".

/*RUN GetSemaphore (OUTPUT LC_Work).
IF LC_Work = "" THEN DO:*/
    ISSUE-ONE:
    FOR EACH PRODUCT WHERE PRODUCT.ALProduct NO-LOCK,
        EACH ALPSUBS WHERE ALPSUBS.Issued   = ld_Fdate /*<= ld_tdate*/
                       AND ALPSUBS.AgencyNo >= 0
                       AND ALPSUBS.AgencyNo <= 999
                       AND ALPSUBS.PRODUCT   = PRODUCT.PRODUCT
                       AND ALPSUBS.REFERCODE = "POL#"
                       AND ALPSUBS.Pol_SerNo = PI_SERNO 
                       USE-INDEX ALPISSU NO-LOCK, 
        EACH POLCOM  WHERE POLCOM.Pol_SerNo = ALPSUBS.Pol_SerNo NO-LOCK,
        EACH SUBFYL  WHERE SUBFYL.Sub_SerNo = ALPSUBS.SerialNo
                       AND CAN-DO("1,2,3",subfyl.sub_type)
                       AND SUBFYL.Is_Issued = NO
                       AND SUBFYL.Acc_Dest  = PRODUCT.Acc_Dest
                       AND SUBFYL.Cur_Code  = POLCOM.Cur_Code
                       AND SUBFYL.Product   = POLCOM.Product
             BREAK BY SUBFYL.Acc_Dest 
                   BY SUBFYL.Cur_Code 
                   BY SUBFYL.Product:
        
        ASSIGN LL_One = YES.

        IF FIRST-OF(SUBFYL.Product) OR FIRST-OF(SUBFYL.Cur_Code) THEN DO: 
            ASSIGN LD_TotalFC = 0  
                   LD_TotalLC = 0
                   LI_Nbr     = 0.
        
            RUN lib\GetCYRat.p (LD_Date /*TODAY*/, SUBFYL.Cur_Code, OUTPUT LD_Rate).
            ASSIGN LI_Work = INTEGER(SUBFYL.Cur_Code)
                   LD_CYRates[LI_Work] = LD_Rate.
            
            RUN GetCtrlAcc.
            IF RETURN-VALUE <> "" THEN DO:
                LL_Err = YES.
                UNDO ISSUE-ONE, NEXT ISSUE-ONE.
            END.
        END.
    
        /* Adjust Conversion to Local C/Y */
        IF SUBFYL.Cur_Code <> "01" THEN DO:
           RUN AdjConv.
           IF RETURN-VALUE <> "" THEN DO: 
               LL_Err = YES.
               UNDO ISSUE-ONE, NEXT ISSUE-ONE.
           END.
        END.
          
        IF SUBFYL.Pay_Mode = "A" THEN DO:
           RUN AccountRcpt.
           IF RETURN-VALUE <> "" THEN DO:
               LL_Err = YES.
               UNDO ISSUE-ONE, NEXT ISSUE-ONE.
           END.
        END.
        ELSE DO:     /* Non Current A/c Receipts */
           ASSIGN LI_Nbr     = LI_Nbr     + 1
                  LD_TotalFC = LD_TotalFC + SUBFYL.FC_Total
                  LD_TotalLC = LD_TotalLC + SUBFYL.LC_Total.
        END.
        
        IF LAST-OF(SUBFYL.Product) OR LAST-OF(SUBFYL.Cur_Code) THEN DO:
           IF LI_Nbr > 0 THEN DO: 
                RUN NonAccountRcpt.
                IF RETURN-VALUE <> "" THEN DO:
                    LL_Err = YES.
                    UNDO ISSUE-ONE, NEXT ISSUE-ONE.
                END.
           END.
        END.
    END. /* FOR EACH PRODUCT */ 
/*END.*/

IF LL_Err THEN DO:
    MESSAGE "Accounting Error Occured!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
    RETURN "Accounting Error Occured".
END.

/*RUN GetSemaphore (OUTPUT LC_Work).
IF LC_Work = "" THEN DO:
    RUN UpdateDocHdr.
    IF RETURN-VALUE = "" THEN RUN SetSemaphore("UpdateDocHdr").
                         ELSE RETURN "UpdateDocHdr-" + RETURN-VALUE.
END.*/

RUN UpdateDocHdr.
IF RETURN-VALUE <> "" THEN RETURN "UpdateDocHdr-" + RETURN-VALUE.

/*RUN GetSemaphore (OUTPUT LC_Work).
IF LC_Work = "UpdateDocHdr"  THEN DO:
    RUN UpdateLoop.
    IF RETURN-VALUE = "" THEN RUN SetSemaphore("").
                         ELSE RETURN "UpdateLoop-" + RETURN-VALUE. 
END.*/

RUN UpdateLoop.
IF RETURN-VALUE <> "" THEN RETURN "UpdateLoop-" + RETURN-VALUE. 

ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(TODAY,"99/99/9999"),4) + " Issuing Subscriptions " + 
                Trim(String(LI_NRec,">>>>>9")) + " Receipts, w/ " +
                Trim(String(LI_Error ,">>>>>9")) + " Error(s)".
/*RUN DBSysLog IN DQ-LIB1 ("U/W", "One-ALP-Receipt", 31, LC_Work).*/

IF LI_Error = 0 THEN DO:
   IF LL_One THEN MESSAGE "Accounting Transactions Were Generated" SKIP(1) VIEW-AS ALERT-BOX INFORMATION.
             ELSE MESSAGE "No Accounting Transactions Were Generated" SKIP(1) VIEW-AS ALERT-BOX INFORMATION.
   RETURN "".
END.
ELSE DO:
   ASSIGN LC_Work = "Month: " + SUBSTRING(STRING(TODAY,"99/99/9999"),4) + " ACC.GENERATED. " + 
                    Trim(String(LI_NRec,">>>>>9")) + " Receipts, w/ " +
                    Trim(String(LI_Error,">>>>>9")) + "Error(s)".
   /*RUN SysLog IN DQ-LIB1 ("One-ALP-RECEIPT - " + LC_Work).*/
 
  
   MESSAGE "Error(s) Occured - Operation was Aborted!" SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "Operation was Aborted".
END.

RETURN "".


/******************************** Internal procedures ****************************/
PROCEDURE Initialise:


/*ASSIGN LD_Date    = DATE(MONTH(TODAY),1,YEAR(TODAY))*/  /* TODAY.*/
/*           
FIND CODES WHERE CODES.TBL_NAME = "_SEMAPHORES"
             AND CODES.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.

IF AVAIL CODES THEN DO: 
    ASSIGN LD_FDATE = date(INT(ENTRY(1,CODES.ENG_FULL,"/")), 1, INT(ENTRY(2,CODES.ENG_FULL,"/"))).
    */
    ASSIGN LD_FDATE = TODAY. /*PD_FDATE.*/
    run lib\Lastday.p (LD_FDATE, output li_work).
    ASSIGN LD_tDATE = date(month(LD_FDATE),li_work,year(LD_FDATE))
           LD_Date  = LD_Fdate.
/*END.*/

RUN lib\GetCYRat.p (LD_Date /*TODAY*/, SYSENV.Budget_Cur, OUTPUT LD_CCurRate).
IF RETURN-VALUE <> "" THEN RETURN "OLD-CY-RATES".

LD_CYDate = LD_Date /* TODAY*/.
FOR EACH CURRENCY NO-LOCK:
    IF CURRENCY.Cur_Code = "01" THEN DO:
       {insur\GetRound.i CURRENCY.Cur_Code LI_Work}
       ASSIGN LD_CYRates[1]  = 1
              LI_Rounding[1] = (IF GC_CoDir = "Nisr" THEN 0 ELSE LI_Work)
              LI_RoundDec[1] = CURRENCY.Nbr_Dec.
    END.
    ELSE DO:
       IF CURRENCY.Last_Update < LD_CYDate THEN
          LC_ErrCYRates = LC_ErrCYRates + " " + CURRENCY.Cur_Short.
       RUN lib\GetCYRat.p (LD_CYDate, CURRENCY.Cur_Code, OUTPUT LD_Rate).
       ASSIGN LI_Work = INTEGER(CURRENCY.Cur_Code)
              LD_CYRates[LI_Work] = LD_Rate.
       ASSIGN LI_Rounding[LI_Work] = 1
              LI_RoundDec[LI_Work] = CURRENCY.Nbr_Dec.
    END.
END.
ASSIGN LI_LCDec = (IF LOOKUP(GC_CoDir,"Nisr") > 0 THEN LI_RoundDec[1] ELSE 0)
       LI_CCDec = LI_RoundDec[INTEGER(SYSENV.Budget_Cur)].

RUN lib\SysParam.p ("_SYSTEM.INI", "_BOM-STATION", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN DO:
    RETURN "Unknown Beginning of Month Station!".
END.
ASSIGN LI_BOMStation = INTEGER(LC_Work)
       LI_Station    = /*LI_BOMStation. */ INT(GC_Station).

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_Station  NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_DocNo = GLDOCHDR.Doc_No.
   ELSE LI_DocNo = 0.

ASSIGN LI_Error      = 0  
       LI_FirstDocNo = LI_DocNo + 1.

RETURN "".
END PROCEDURE.

PROCEDURE GetCtrlAcc:
RUN lib\GetGLAcc.p ({&GL-END-MONTH} , {&UNPAID-PREMIUM}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest), 
                        OUTPUT LC_UnpPremAcc).
IF RETURN-VALUE <> "" THEN DO:
    ASSIGN LI_Error = LI_Error + 1
           LC_Msg   = "Control A/c: " + {&GL-END-MONTH} + "-" + {&UNPAID-PREMIUM} + " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND".
    RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
    RETURN LC_Msg.
END. 

RUN lib\GetGLAcc.p ({&TRANSITORY-ACC} , {&PREMIUM-INCOME}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_PremIncAcc).
IF RETURN-VALUE <> "" THEN DO:
   ASSIGN LI_Error = LI_Error + 1
          LC_Msg   = "Control A/c: " + {&TRANSITORY-ACC} + "-" + {&PREMIUM-INCOME} + " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND".
   RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
   RETURN LC_Msg.
END. 

RUN lib\GetGLAcc.p ({&GL-COMMISSION} , {&DUE-DISCOUNTS}, (PRODUCT.Br_Code + PRODUCT.Acc_Dest), OUTPUT LC_DiscGLAcc).
IF RETURN-VALUE <> "" THEN DO:
   ASSIGN LI_Error = LI_Error + 1
          LC_Msg   = "Control A/c: " + {&GL-COMMISSION} + "-" + {&DUE-DISCOUNTS} + " Branch: " + PRODUCT.Br_Code + " A/c Dst: " + PRODUCT.Acc_Dest + " NOT FOUND".
   RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
   RETURN LC_Msg.
END. 
RETURN "".
END PROCEDURE.

PROCEDURE UpdateLoop:

ASSIGN LI_NRec  = 0.

UPDATE-LOOP:
FOR EACH ALPSUBS WHERE ALPSUBS.Issued    = ld_fdate /*<= ld_tdate */
                   AND ALPSUBS.AgencyNo >= 0  
                   AND ALPSUBS.AgencyNo <= 999
                   AND ALPSUBS.PRODUCT  >= "" 
                   AND ALPSUBS.PRODUCT  <= "ZZZ"
                   AND ALPSUBS.REFERCODE = "POL#"
                   AND ALPSUBS.Pol_SerNo = PI_SERNO USE-INDEX ALPISSU NO-LOCK,
   EACH POLCOM  WHERE POLCOM.Pol_SerNo  = ALPSUBS.Pol_SerNo NO-LOCK,
   EACH PRODUCT WHERE PRODUCT.PRODUCT   = POLCOM.PRODUCT NO-LOCK,
   EACH SUBFYL  WHERE SUBFYL.Sub_SerNo = ALPSUBS.SerialNo
                  AND CAN-DO("1,2,3",subfyl.sub_type)
                  AND SUBFYL.Is_Issued = NO :
   IF subfyl.sub_type = "1" THEN
      RUN insur\CrPrnDoc.p (BUFFER POLCOM, "01", SUBFYL.Sub_SerNo, ""). /*amendment*/
   ELSE DO:
       RUN insur\CrPrnDoc.p (BUFFER POLCOM, "03", SUBFYL.Sub_SerNo, ""). /*receipt*/
   END.
   ASSIGN LI_NRec          = LI_NRec + 1
          SUBFYL.Is_Issued = yes
          SUBFYL.Issued    = LD_Date /*TODAY*/.


   FIND UNPAID WHERE UNPAID.ReferCode = "POL#"
                 AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN DO:
      ASSIGN LI_Error = LI_Error + 1
             LC_Msg   = "Missing UNPAID - Commission Not Created!".
      RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
      UNDO UPDATE-LOOP, NEXT UPDATE-LOOP.
   END.

   /* gen fac acc */
   /*
   RUN insur\prod\alp\renewal\GenFacAcc.p(BUFFER POLCOM, BUFFER SUBFYL, BUFFER PRODUCT).
   IF RETURN-VALUE <> "" THEN UNDO UPDATE-LOOP, NEXT UPDATE-LOOP.
   */

   RUN IssueUpdate.
   IF RETURN-VALUE <> "" THEN UNDO UPDATE-LOOP, NEXT UPDATE-LOOP.

END.
RETURN "".
END PROCEDURE.

PROCEDURE SetStrategy:

DEF INPUT  PARAMETER cRecType AS CHAR NO-UNDO.
DEF INPUT  PARAMETER cProduct AS CHAR NO-UNDO.
DEF INPUT  PARAMETER iPolicy  AS INT  NO-UNDO.
DEF INPUT  PARAMETER iStr_No  AS INT  NO-UNDO.
DEF OUTPUT PARAMETER xProdStr AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER xStrNo   AS INT  NO-UNDO.

FIND FLEETDET WHERE FLEETDET.Rec_Type = cRecType
                AND FLEETDET.Product  = cProduct
                AND FLEETDET.Policy_No = iPolicy NO-LOCK NO-ERROR.
IF AVAILABLE FLEETDET THEN DO:
  ASSIGN xProdStr = TRIM(cProduct) + "-" + TRIM(STRING(FLEETDET.Pol_SerNo))
         xStrNo   = FLEETDET.FleetSeq.
END.
ELSE DO:
  ASSIGN xProdStr = cProduct
         xStrNo   = iStr_No.
END.
RETURN "".
END PROCEDURE.

PROCEDURE UpdateDocHdr:
DEF VAR LL_Error        AS LOG      NO-UNDO.
DEF VAR LR_RECID        AS RECID    NO-UNDO.

FOR EACH T-GLDOCHDR:
    FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                          AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                          AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:
        RUN ControlDocument.
        IF RETURN-VALUE <> "" THEN RETURN "ControlDocument-" + RETURN-VALUE.

        ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.

        IF T-GLDOCDET.LC_Amount < 0
           THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
           ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
    END.

    ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).

    IF NOT T-GLDOCHDR.Balanced THEN DO:
      /* Check if Difference is Due to Rounding of LC, and if So, Try to Adjust 
                  LC Amounts              Date: Sep. 27th, 1999 */

      RUN acc\gl\TDocAdjLC.p (LR_RECID).   /* Try to Adjust */
      IF RETURN-VALUE = "" THEN DO:
         ASSIGN T-GLDOCHDR.LC_Debit    = 0
                T-GLDOCHDR.LC_Credit   = 0
                T-GLDOCHDR.Nbr_Details = 0.

         FOR EACH T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = T-GLDOCHDR.Fiscal_Year
                               AND T-GLDOCDET.Station_No  = T-GLDOCHDR.Station_No
                               AND T-GLDOCDET.Doc_No      = T-GLDOCHDR.Doc_No NO-LOCK:

             RUN ControlDocument.
             IF RETURN-VALUE <> "" THEN RETURN "ControlDocument2-" + RETURN-VALUE.

             ASSIGN T-GLDOCHDR.Nbr_Details = T-GLDOCHDR.Nbr_Details + 1.

             IF T-GLDOCDET.LC_Amount < 0
                THEN T-GLDOCHDR.LC_Debit  = T-GLDOCHDR.LC_Debit  - T-GLDOCDET.LC_Amount.
                ELSE T-GLDOCHDR.LC_Credit = T-GLDOCHDR.LC_Credit + T-GLDOCDET.LC_Amount.
         END.
         ASSIGN T-GLDOCHDR.Balanced = (T-GLDOCHDR.LC_Debit = T-GLDOCHDR.LC_Credit).
         IF NOT T-GLDOCHDR.Balanced THEN DO:
            ASSIGN LI_Error = LI_Error + 1
                   LC_Msg   = T-GLDOCHDR.Doc_Desc + " - UNBALANCED(W/ADJ)".
            RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
         END.
      END.
      ELSE DO:
         ASSIGN LI_Error = LI_Error + 1
                LC_Msg   = T-GLDOCHDR.Doc_Desc + " - UNBALANCED".
         RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
      END.
    END.
END.

IF LI_Error > 0 THEN RETURN "ERROR-UpdateDocHdr".

FIND LAST GLDOCHDR WHERE GLDOCHDR.Fiscal_Year = GC_Fiscal
                     AND GLDOCHDR.Station_No  = LI_Station /*LI_BOMStation*/ NO-LOCK NO-ERROR.
IF AVAILABLE GLDOCHDR
   THEN LI_Work = GLDOCHDR.Doc_No + 1.
   ELSE LI_Work = 1.

IF LI_FirstDocNo <> LI_Work THEN DO:
   MESSAGE "Someone else have used the Station#" LI_Station /*LI_BOMStation*/ "while you were" SKIP
           "Committing the Extracted Receipt. This will create a Conflict with" SKIP
           "the Generated A/c Document." SKIP(1)
           "Therefore, I'll Quit this Process, and you MUST RE-RUN it again!" SKIP(1)
      VIEW-AS ALERT-BOX WARNING
     TITLE "A/c Generation Conflict!!!".
   RETURN "CONFLICT".
END.

RUN DumpAll.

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

PROCEDURE CreateDocHdr:

DEF INPUT PARAMETER PC_Libel AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_DocNo LIKE GLDOCHDR.Doc_No NO-UNDO.

FIND T-GLDOCHDR WHERE T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
                  AND T-GLDOCHDR.Station_No   = LI_Station /*LI_BOMStation*/
                  AND T-GLDOCHDR.Doc_No       = PI_DocNo NO-LOCK NO-ERROR.
IF NOT AVAIL T-GLDOCHDR THEN DO:
    CREATE T-GLDOCHDR.
    ASSIGN T-GLDOCHDR.Fiscal_Year  = GC_Fiscal
           T-GLDOCHDR.Station_No   = LI_Station /*LI_BOMStation*/
           T-GLDOCHDR.Doc_No       = PI_DocNo
           T-GLDOCHDR.Doc_Date     = LD_Date /*TODAY*/
           T-GLDOCHDR.Doc_Source   = "S3"
           T-GLDOCHDR.Doc_Desc     = PC_Libel
           T-GLDOCHDR.LC_Credit    = 0
           T-GLDOCHDR.LC_Debit     = 0
           T-GLDOCHDR.Link_Type    = ""
           T-GLDOCHDR.Link_Refer   = ""
           T-GLDOCHDR.Nbr_Details  = 0
           T-GLDOCHDR.User_No      = GI_UserNo
           T-GLDOCHDR.Balanced     = no
           T-GLDOCHDR.Posted       = no
           T-GLDOCHDR.Reversed     = no.
END.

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

FIND T-GLDOCDET WHERE T-GLDOCDET.Fiscal_Year = GC_Fiscal        
                  AND T-GLDOCDET.Station_No  = LI_Station /*LI_BOMStation*/
                  AND T-GLDOCDET.Doc_No      = PI_DocNo 
                  AND T-GLDOCDET.Doc_Seq     = PI_DocSeq NO-LOCK NO-ERROR.       
IF NOT AVAIL T-GLDOCDET THEN DO:
    CREATE T-GLDOCDET.
    ASSIGN T-GLDOCDET.Fiscal_Year = GC_Fiscal
           T-GLDOCDET.Station_No  = LI_Station /*LI_BOMStation*/
           T-GLDOCDET.Doc_No      = PI_DocNo
           T-GLDOCDET.Doc_Seq     = PI_DocSeq
           T-GLDOCDET.Doc_Date    = LD_Date /*TODAY*/
           T-GLDOCDET.Third_Party = (PI_PIN > 0)
           T-GLDOCDET.PIN         = PI_PIN
           T-GLDOCDET.PIN_Seq     = PI_PINSeq
           T-GLDOCDET.GL_No       = PC_GLNO
           T-GLDOCDET.Cur_Code    = PC_AccCur
           T-GLDOCDET.Doc_Libelle = PC_Libelle
           T-GLDOCDET.FC_Amount   = (PD_FCAmt * PI_Sign)
           T-GLDOCDET.LC_Amount   = (PD_LCAmt * PI_Sign)
           T-GLDOCDET.CC_Amount   = (PD_CCAmt * PI_Sign)
           T-GLDOCDET.OC_Amount   = PD_OCAmt
           T-GLDOCDET.Org_Cur     = PC_OrgCur
           T-GLDOCDET.Anl_Status  = ""
           T-GLDOCDET.Formula_ID  = "".
END.
RETURN "".
END PROCEDURE.

PROCEDURE ControlDocument:

DEF VAR LC_AcNo      AS CHAR NO-UNDO.
DEF VAR LC_GLAcNo    AS CHAR NO-UNDO.

ASSIGN LC_AcNo   = TRIM(STRING(T-GLDOCDET.PIN,">>>>>>>9")) +
                  "-" + STRING(T-GLDOCDET.PIN_Seq,"99")
      LC_GlAcNo = STRING(T-GLDOCDET.GL_NO,"99-999-99.9").
IF T-GLDOCDET.Third_Party THEN DO:
  FIND ACCOUNTS WHERE ACCOUNTS.PIN     = T-GLDOCDET.PIN
                  AND ACCOUNTS.PIN_Seq = T-GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
  IF NOT AVAILABLE ACCOUNTS THEN DO:
     ASSIGN LI_Error = LI_Error + 1
            LC_Msg   = "3rd Party A/c: " + LC_AcNo + " Not Found!".
     RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
     RETURN "ACCOUNTS-NOT-FOUND".
  END.

  IF ACCOUNTS.Cur_Code <> T-GLDOCDET.Cur_Code THEN DO:
     ASSIGN LI_Error = LI_Error + 1
            LC_Msg   = "3rd Party A/c: " + LC_AcNo + " C/y: " + ACCOUNTS.Cur_Code + " <> Transaction C/y: " + T-GLDOCDET.Cur_Code.
     RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
     RETURN "ACCOUNTS C/y <> Transaction C/y".
  END.

  FIND TPACCTF WHERE TPACCTF.Fiscal_Year  = T-GLDOCDET.Fiscal_Year
                 AND TPACCTF.PIN          = T-GLDOCDET.PIN
                 AND TPACCTF.PIN_Seq      = T-GLDOCDET.PIN_Seq NO-LOCK NO-ERROR.
  IF NOT AVAILABLE TPACCTF THEN DO:
     ASSIGN LI_Error = LI_Error + 1
            LC_Msg   = "3rd Party A/c:" + LC_AcNo + " Balances Record Not Found!".
     RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
     RETURN "TPACCTF-NOT-FOUND".
  END.
END.

FIND CHART WHERE CHART.GL_NO = T-GLDOCDET.GL_NO NO-LOCK NO-ERROR.
IF NOT AVAILABLE CHART THEN DO:
   ASSIGN LI_Error = LI_Error + 1
          LC_Msg   = "G/L: " + LC_GlAcNo + " Not Found!".
   RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
   RETURN "CHART-NOT-FOUND".
END.
IF CHART.Cur_Code <> T-GLDOCDET.Cur_Code THEN DO:
   ASSIGN LI_Error = LI_Error + 1
          LC_Msg   = "G/L: " + LC_GlAcNo + " C/y: " + CHART.Cur_Code + " <> Transaction C/y: " + T-GLDOCDET.Cur_Code.
   RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
   RETURN "CHART C/y <> TRANSACTION C/y".
END.             
FIND LEDGER  WHERE LEDGER.Fiscal_Year  = T-GLDOCDET.Fiscal_Year
              AND LEDGER.GL_NO        = T-GLDOCDET.GL_NO NO-LOCK NO-ERROR.
IF NOT AVAILABLE LEDGER THEN DO:
  ASSIGN LI_Error = LI_Error + 1
         LC_Msg   = "Ledger for G/L: " + LC_GlAcNo + " Not Found!".
  RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
  RETURN "LEDGER-NOT-FOUND".
END.
RETURN "".
END PROCEDURE.

PROCEDURE DumpAll:
OUTPUT TO VALUE(GC_Dir + "One-ALP-RcDocHdr.d").

EXPORT "RECEIPTS DOCUMENTS".
EXPORT "".
FOR EACH T-GLDOCHDR NO-LOCK:
    EXPORT T-GLDOCHDR.
END.
EXPORT "".

EXPORT "RECEIPTS DOCUMENTS DETAILS".
EXPORT "".
FOR EACH T-GLDOCDET NO-LOCK:
    EXPORT T-GLDOCDET.
END.

OUTPUT CLOSE.
RETURN "".
END PROCEDURE.


PROCEDURE IssueUpdate:

UPDATE-TRN:
DO TRANSACTION:
    IF SUBFYL.Pay_Mode = "A" /*By R.I. for ALProduct AND SUBFYL.Com_Rate <> 0  */ THEN DO:
       RUN SetStrategy (POLCOM.Rec_Type, POLCOM.Product, POLCOM.Policy_No, POLCOM.Str_No, OUTPUT cProdStr, OUTPUT iStrNo).
       FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                      AND PRODSTR.Str_No  = iStrNo  NO-LOCK NO-ERROR.
         IF NOT AVAILABLE PRODSTR THEN DO:
            ASSIGN LI_Error = LI_Error + 1
                   LC_Msg   = "Missing Strategy - Commission Not Created!".
            RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
            RETURN "PRODSTR-NOT-FOUND".
         END.
       RUN insur\CrSubCom.p (BUFFER POLCOM, 
                             BUFFER SUBFYL,
                             BUFFER PRODUCT,
                             BUFFER PRODSTR).
       IF RETURN-VALUE <> "" THEN DO:
          ASSIGN LI_Error = LI_Error + 1
                 LC_Msg   = RETURN-VALUE + " - Commission Not Created!".
          RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
          RETURN "". 
       END.
    END.
END.
RETURN "".
END PROCEDURE.

PROCEDURE CreateMsg:

DEF INPUT PARAMETER PI_SERNO AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_STAT  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_MSG   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_LREF  AS CHAR NO-UNDO.

RUN insur\prod\ALP\ErrorData.p (Pi_Serno,"UR",INPUT-OUTPUT PC_MSG).
IF RETURN-VALUE <> "" THEN RETURN "ErrorData-ERROR".
DO TRANSACTION ON ERROR  UNDO, RETURN "CreateMsg-ERROR"
               ON STOP   UNDO, RETURN "CreateMsg-STOP"
               ON QUIT   UNDO, RETURN "CreateMsg-QUIT"
               ON ENDKEY UNDO, RETURN "CreateMsg-ENDKEY":

    CREATE RNWMSG.
    ASSIGN  RNWMSG.RM_FISCAL    = STRING(YEAR(LD_TDate),"9999")
            RNWMSG.RM_MONTH     = STRING(MONTH(LD_TDate),"99")
            RNWMSG.POL_SERNO    = PI_SERNO
            RNWMSG.RM_STATUS    = PC_STAT
            RNWMSG.RM_MSG       = PC_MSG
            RNWMSG.RM_LtrRef    = PC_LREF.
    RELEASE RNWMSG.
END.
RETURN "".
END PROCEDURE.

PROCEDURE AdjConv:

ASSIGN LI_Work      = INTEGER(SUBFYL.Cur_Code)
       LI_CurDec    = LI_RoundDec[LI_Work]
       LD_NetLC     = ROUND((POLCOM.Net_Frq * LD_CYRates[LI_Work]), LI_LCDec)
       LD_NetLC     = ROUND((SUBFYL.FC_Net  * LD_CYRates[LI_Work]), LI_LCDec)
       LD_ChargesLC = ROUND((SUBFYL.FC_Charges * LD_CYRates[LI_Work]), LI_LCDec).

/* Did Net/LC or Charges/LC have Change? */
IF LD_NetLC <> SUBFYL.LC_Net THEN DO:
   RUN SetStrategy (POLCOM.Rec_Type, POLCOM.Product, POLCOM.Policy_No, POLCOM.Str_No, OUTPUT cProdStr, OUTPUT iStrNo).
   FIND PRODSTR WHERE PRODSTR.Product = cProdStr
                  AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODSTR THEN DO:
      ASSIGN LI_Error = LI_Error + 1
             LC_Msg   = "STRATEGY: " + cProdStr + "-" + STRING(iStrNo,"9999") + " Not Found".
      RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
      RETURN LC_Msg.
   END.
   FIND TAXRULES WHERE TAXRULES.Reg_Code = "S"
                   AND TAXRULES.Reg_No   = PRODSTR.Stamp_RegNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE TAXRULES THEN DO:
      ASSIGN LI_Error = LI_Error + 1
             LC_Msg   = "Stamps Rule# " + STRING(PRODSTR.Stamp_RegNo,"9999") + " Not Found".
      RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
      RETURN LC_Msg.
   END.
   LD_StampsRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
   FIND TAXRULES WHERE TAXRULES.Reg_Code = "T"
                   AND TAXRULES.Reg_No   = PRODSTR.Tax_RegNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE TAXRULES THEN DO:
      ASSIGN LI_Error = LI_Error + 1
             LC_Msg   = "Tax Rule# " + STRING(PRODSTR.Tax_RegNo,"9999") + " Not Found".
      RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
      RETURN LC_Msg.
   END.
   LD_MunTaxRate = DECIMAL(SUBSTR(TAXRULES.Reg_Data,1,5)).
   ASSIGN LL_TaxExempt  = POLCOM.Computation
          LL_StpExempt  = POLCOM.StpExempt
          LD_StpRate    = (IF LL_StpExempt THEN 0 ELSE LD_StampsRate)
          LD_TaxRate    = (IF LL_TaxExempt THEN 0 ELSE LD_MunTaxRate)
          LD_FixedLC    = SUBFYL.LC_Fixed 
          LD_FixedFC    = SUBFYL.FC_Fixed
          LD_CostLC     = SUBFYL.LC_Cost 
          LD_CostFC     = SUBFYL.FC_Cost 
          LI_RoundLC    = (IF SUBFYL.Cur_Code = "01" THEN LI_Rounding[1] ELSE (IF GC_CoDir = "Nisr" THEN 0 ELSE 1)).
   RUN lib\Premium.p (POLCOM.Src_of_Bus,
                      "01", 
                      LD_NetLC, 
                      INPUT-OUTPUT LD_ChargesLC, 
                      LD_CostLC, 
                      LD_FixedLC, 
                      LD_StpRate, 
                      LD_TaxRate, 
                      LI_Rounding[1],
                      OUTPUT  LD_StampsLC, 
                      OUTPUT  LD_TaxLC, 
                      OUTPUT  LD_TotLC).

   ASSIGN SUBFYL.LC_Net     = LD_NetLC  
          SUBFYL.LC_Charges = LD_ChargesLC
          SUBFYL.LC_Stamps  = LD_StampsLC  
          SUBFYL.LC_Tax     = LD_TaxLC
          SUBFYL.LC_Total   = LD_TotLC.

   FIND UNPAID WHERE UNPAID.ReferCode = "POL#"
                 AND UNPAID.SerialNo  = SUBFYL.Sub_SerNo EXCLUSIVE-LOCK NO-ERROR.
   IF NOT AVAILABLE UNPAID THEN DO:
      ASSIGN LI_Error = LI_Error + 1
             LC_Msg   = "UNPAID Record Not Found".
      RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
      RETURN LC_Msg.
   END.
   ASSIGN UNPAID.TotalLC = LD_TotLC.
END. 

RETURN "".
END PROCEDURE.

PROCEDURE AccountRcpt:
ASSIGN LC_Libelle = "Receipt " + SUBFYL.Product + "/" + TRIM(STRING(SUBFYL.Policy_No,">>>>>>>9")) +
                           "/" + TRIM(STRING(SUBFYL.Endors_No,">>>>>>>9")) +
                           " Period: " + STRING(SUBFYL.Inception,"99/99/9999") + " - " +
                           STRING(SUBFYL.Expiry,"99/99/9999")
              LI_DocNo   = LI_DocNo + 1
              LD_DiscountLC  = ROUND((SUBFYL.Discount * LD_CYRates[LI_Work]), 0).
       RUN CreateDocHdr (LC_Libelle, LI_DocNo).
       IF RETURN-VALUE <> "" THEN RETURN "CreateDocHdr1-" + RETURN-VALUE.

       ASSIGN LI_DocSeq   = 0.
       IF SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN
          ASSIGN LD_CCTotal    = SUBFYL.FC_Total
                 LD_DiscountCC = SUBFYL.Discount.
       ELSE
          ASSIGN LD_CCTotal    = ROUND(LD_TotLC    / LD_CCurRate, LI_CCDec)
                 LD_DiscountCC = ROUND(LD_DiscountLC / LD_CCurRate, LI_CCDec).

       /* DEBIT Transaction */
       FIND ACCOUNTS WHERE ACCOUNTS.PIN     = SUBFYL.Acc_PIN
                       AND ACCOUNTS.PIN_Seq = SUBFYL.Acc_PIN_Seq
                       NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ACCOUNTS THEN DO:
          ASSIGN LI_Error = LI_Error + 1
                 LC_Msg   = "A/c: " + TRIM(STRING(SUBFYL.Acc_PIN,">>>>>>>9")) + "-" + STRING(SUBFYL.Acc_PIN_Seq,"99") + " Not Found".
          RUN CreateMsg(POLCOM.POL_SERNO,"E",LC_Msg,"").
          RETURN LC_Msg.
       END.
       ASSIGN LD_AccNetFC = (SUBFYL.FC_Total - SUBFYL.Discount)
              LD_AccNetLC = (SUBFYL.LC_Total - LD_DiscountLC)
              LD_AccNetCC = (LD_CCTotal - LD_DiscountCC)
              LI_DocSeq   = LI_DocSeq  + 1.
       RUN CreateDocDetail (LI_DocNo, LI_DocSeq, ACCOUNTS.PIN, ACCOUNTS.PIN_Seq, LC_Libelle, ACCOUNTS.Cur_Code, SUBFYL.Cur_Code,
                           ACCOUNTS.GL_No, -1, LD_AccNetFC, LD_AccNetLC, LD_AccNetCC, LD_AccNetFC).
       IF RETURN-VALUE <> "" THEN RETURN "CreateDocDetail1-" + RETURN-VALUE.
        
      /* DEBIT Discount if Any */
      IF SUBFYL.Discount > 0 THEN DO:
         LI_DocSeq = LI_DocSeq + 1.
         RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                              LC_DiscGLAcc, -1, LD_DiscountLC, LD_DiscountLC, LD_DiscountCC, SUBFYL.Discount).
         IF RETURN-VALUE <> "" THEN RETURN "CreateDocDetail2-" + RETURN-VALUE.
      END.
     
      /* CREDIT Transaction */
      LI_DocSeq = LI_DocSeq + 1.
      RUN CreateDocDetail (LI_DocNo, LI_DocSeq, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                           LC_PremIncAcc, 1, SUBFYL.LC_Total, SUBFYL.LC_Total, LD_CCTotal, SUBFYL.FC_Total).
      IF RETURN-VALUE <> "" THEN RETURN "CreateDocDetail3-" + RETURN-VALUE.

RETURN "".      
END PROCEDURE.


PROCEDURE NonAccountRcpt:
FIND CURRENCY WHERE CURRENCY.CUR_CODE = SUBFYL.CUR_CODE NO-LOCK NO-ERROR.
IF NOT AVAIL CURRENCY THEN RETURN "CURRENCY-NOT-FOUND".

ASSIGN LC_Libelle = "Month: " + SUBSTR(STRING(TODAY,"99/99/9999"),4) + " (" +
                           TRIM(STRING(LI_Nbr,">>>>>9")) + " Receipts) Product: " + PRODUCT.Product +
                           " in " + CURRENCY.Cur_Short
       LI_DocNo   = LI_DocNo + 1.

       RUN CreateDocHdr (LC_Libelle, LI_DocNo).
       IF RETURN-VALUE <> "" THEN RETURN "CreateDocHdr2-" + RETURN-VALUE.
       
       IF SUBFYL.Cur_Code = SYSENV.Budget_Cur THEN
          ASSIGN LD_CCTotal = LD_TotalFC.
       ELSE
          ASSIGN LD_CCTotal = ROUND(LD_TotalLC / LD_CCurRate, LI_CCDec).

       /* DEBIT Transaction */
       RUN CreateDocDetail (LI_DocNo, 1, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                            LC_UnpPremAcc, -1, LD_TotalLC, LD_TotalLC, LD_CCTotal, LD_TotalFC).
       IF RETURN-VALUE <> "" THEN RETURN "CreateDocDetail4-" + RETURN-VALUE.

       /* CREDIT Transaction */
       RUN CreateDocDetail (LI_DocNo, 2, 0, 0, LC_Libelle, "01", SUBFYL.Cur_Code,
                            LC_PremIncAcc, 1, LD_TotalLC, LD_TotalLC, LD_CCTotal, LD_TotalFC).
       IF RETURN-VALUE <> "" THEN RETURN "CreateDocDetail5-" + RETURN-VALUE.

RETURN "".
END PROCEDURE.

/*
PROCEDURE SetSemaphore:

DEF INPUT PARAMETER PC_Status  AS CHAR NO-UNDO.

DO TRANSACTION ON ERROR  UNDO, RETURN "SetSema-ERROR"
               ON STOP   UNDO, RETURN "SetSema-STOP"
               ON QUIT   UNDO, RETURN "SetSema-QUIT"
               ON ENDKEY UNDO, RETURN "SetSema-ENDKEY":

    FIND CODES WHERE CODES.TBL_NAME = "_SEMAPHORES"
                 AND CODES.CODE     = "ALP-RNW" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
     
    IF AVAIL CODES THEN DO: 
       ASSIGN CODES.Arb_Full = PC_Status.
    END.
     
    FIND CODES WHERE CODES.TBL_NAME = "_SEMAPHORES"
                 AND CODES.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
END.
RETURN "".
END PROCEDURE.
*/
/*
PROCEDURE GetSemaphore:

DEF OUTPUT PARAMETER PC_Status  AS CHAR NO-UNDO.

FIND CODES WHERE CODES.TBL_NAME = "_SEMAPHORES"
             AND CODES.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
 
IF AVAIL CODES THEN DO: 
   ASSIGN PC_Status = CODES.Arb_Full.
END.
     
RETURN "".
END PROCEDURE.
*/












