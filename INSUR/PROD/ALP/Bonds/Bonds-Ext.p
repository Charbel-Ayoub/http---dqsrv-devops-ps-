DEFINE INPUT PARAM PD_TO    AS DATE NO-UNDO.

DEFINE TEMP-TABLE T-PROD NO-UNDO
        FIELD T-PRODCODE AS CHAR.

&SCOPED-DEFINE BOND-START-COM-YR     1 
&SCOPED-DEFINE BOND-END-COM-YR       1 
&SCOPED-DEFINE BOND-PCT-PREM-YR      1 
&SCOPED-DEFINE BOND-MAX-PCT          10 
&SCOPED-DEFINE TECH-RATE             4.5
&SCOPED-DEFINE PROD-LIST             "KSA,KSF"

&SCOPED-DEFINE MSG-FONT              6 
&SCOPED-DEFINE MSG-COLOR             14

DEF VAR LD_PrintDate        AS DATE             NO-UNDO.
DEF VAR LD_BondPct          AS DEC              NO-UNDO.
DEF VAR LD_tech             AS DEC              NO-UNDO.
DEF VAR LD_FXRate           AS DEC              NO-UNDO.
DEF VAR LD_BondAmt          AS DEC              NO-UNDO.
DEF VAR ld_anlprem          AS DEC              NO-UNDO.
DEF VAR LC_Cur              AS CHAR             NO-UNDO.
DEF VAR i                   AS INT              NO-UNDO.
DEF VAR LI_I                AS INT              NO-UNDO.
DEF VAR LI_SERNO            AS INT              NO-UNDO.
DEF VAR LL_Work             AS LOG              NO-UNDO.
DEF VAR LC_MSG              AS CHAR             NO-UNDO.
DEF VAR LI_Prem             AS INT              NO-UNDO.
DEF VAR LC_Temp             AS CHAR             NO-UNDO.
DEF VAR LC_WORK             AS CHAR             NO-UNDO.
DEF VAR LD_POLCOMRate       AS DEC              NO-UNDO.
DEF VAR LD_BPOLCOMRate      AS DEC              NO-UNDO.
DEF VAR MAIN-WIN            AS WIDGET-HANDLE    NO-UNDO.
DEF VAR LH_PMSG             AS WIDGET-HANDLE    NO-UNDO.

{INCL\SYSVAR.I}      
{INSUR\PROD\ALP\BONDS\BONDS.I "SHARED"}

DEFINE BUFFER B-POLCOM FOR POLCOM.
DEFINE BUFFER C-POLCOM FOR POLCOM.
DEFINE BUFFER B-SMAALP FOR SMAALP.

ASSIGN LC_MSG   = "Extracting Contracts... Please Wait!" + FILL(" ",30)
       MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, NO, yes, INPUT-OUTPUT LH_PMSG).
                                       
DO LI_I = 1 TO NUM-ENTRIES({&PROD-LIST}):
    CREATE T-PROD.
    ASSIGN T-PROD.T-PRODCODE = ENTRY(LI_I,{&PROD-LIST}).    
END.

/*-Getting the list of policies that are allowed the cover increase.-*/
BONDS:
DO TRANSACTION
   ON ERROR  UNDO BONDS, RETURN "ERROR"
   ON ENDKEY UNDO BONDS, RETURN "ERROR"
   ON STOP   UNDO BONDS, RETURN "ERROR"
   ON QUIT   UNDO BONDS, RETURN "ERROR":
                                                    
    FOR EACH T-PROD NO-LOCK,
        EACH PRODUCT WHERE PRODUCT.PRODUCT    = T-PROD.T-PRODCODE
                       AND PRODUCT.ALPRODUCT NO-LOCK,
        EACH POLCOM  WHERE POLCOM.REC_TYPE    = "1"
                       AND POLCOM.PRODUCT     = PRODUCT.PRODUCT 
                       AND POLCOM.ISSUED     <= PD_TO NO-LOCK,
        EACH B-SMAALP  WHERE B-SMAALP.POL_SERNO   = POLCOM.POL_SERNO 
                         AND B-SMAALP.Sales_SerNo < 3 NO-LOCK:
                                                                         
        IF INDEX("IAL",POLCOM.STATUS_CODE) > 0 THEN DO:
             IF B-SMAALP.Sales_SerNo <> 0 THEN NEXT.
        END.
        ELSE IF INDEX("CUB",POLCOM.STATUS_CODE) > 0 THEN DO:
             IF B-SMAALP.Sales_SerNo = 0 THEN NEXT.
             IF B-SMAALP.GrpProduct <> "" OR B-SMAALP.GrpPolicy > 0 THEN NEXT.
        END.
        ELSE NEXT.

        LC_MSG = TRIM(LC_MSG) + ">".
        IF LENGTH(LC_MSG) > 70 THEN ASSIGN LC_MSG = ">" + FILL(" ",60).                                                              
        RUN lib\MESSAGE.p (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, NO, NO, INPUT-OUTPUT LH_PMSG).

        FIND AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE NO-LOCK NO-ERROR.
        IF NOT AVAIL AGENTS OR AGENTS.Agt_Type = "S" THEN NEXT. /* S = SNA DIRECT*/
    
        /*-USING: GrpProduct GrpPolicy-************************************************/
        IF B-SMAALP.GrpProduct <> "" AND B-SMAALP.GrpPolicy > 0 THEN DO:        
            FIND B-POLCOM WHERE B-POLCOM.Rec_Type  = "1"
                            AND B-POLCOM.Product   = B-SMAALP.GrpProduct
                            AND B-POLCOM.Policy_No = B-SMAALP.GrpPolicy NO-LOCK NO-ERROR. 
            IF NOT AVAIL B-POLCOM THEN DO:
                IF GL_DEVELOP THEN MESSAGE "B-POLCOM NOT FOUND - LI_SERNO = " LI_SERNO.
                NEXT.
            END.
            IF INDEX("IAL",B-POLCOM.STATUS_CODE) = 0 THEN NEXT.
        END.
        ELSE DO:
            FIND B-POLCOM WHERE B-POLCOM.POL_SERNO = POLCOM.POL_SERNO NO-LOCK NO-ERROR.
        END.
        /******************************************************************************/
        IF INDEX("IAL",POLCOM.STATUS_CODE) = 0 THEN DO:
           CREATE T-BNDTRNS.
           ASSIGN T-BNDTRNS.PIN         = B-POLCOM.PIN         
                  T-BNDTRNS.BondRef     = POLCOM.PRODUCT
                                          + "/" + SUBSTR(STRING(YEAR(POLCOM.FIRSTINCEPTION)),3,2)
                                          + "/" + TRIM(STRING(POLCOM.POLICY_NO)).
           NEXT.
        END.

                                              
        /*-Three Premiums Paid.-*******************************************************/
        ASSIGN LI_Prem = 0. 
                                                                                        
        FOR EACH UNPAID WHERE UNPAID.Prm_Status = "P"
                          AND UNPAID.Product    = POLCOM.Product
                          AND UNPAID.Policy     = POLCOM.Policy_No
                          AND UNPAID.ReferCode  = "POL#" 
                          AND unpaid.paiddate <= pd_to NO-LOCK,
            EACH subfyl WHERE subfyl.sub_serno = unpaid.serialno 
                          AND LOOKUP(SUBFYL.SUB_TYPE,"0,3") > 0 /* NEW + RECEIPT ONLY*/ 
                          NO-LOCK:
            ASSIGN LI_Prem = LI_Prem + 1.
        END.
    
        IF LI_Prem < 3 THEN DO:
            NEXT.
        END.

        /*
        FOR EACH SUBFYL WHERE SUBFYL.PRODUCT   = B-POLCOM.Product                       
                          AND SUBFYL.POLICY_NO = B-POLCOM.Policy_No                     
                          AND LOOKUP(SUBFYL.SUB_TYPE,"0,3") > 0 /* NEW + RECEIPT ONLY*/ 
                          AND SUBFYL.SUB_STATUS = "P" NO-LOCK:                          
            ASSIGN LI_Prem = LI_Prem + 1.                                               
        END.
        */
        /******************************************************************************/
        IF POLCOM.Policy_Seq = 0  THEN ASSIGN LD_AnlPrem = POLCOM.Anl_Premium.
        ELSE DO:
            FIND LAST C-POLCOM WHERE C-POLCOM.Rec_Type  = "2" 
                                  AND C-POLCOM.Product   = POLCOM.Product
                                  AND C-POLCOM.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
            IF AVAIL C-POLCOM THEN ASSIGN LD_AnlPrem = C-POLCOM.Anl_Premium.
            ELSE ASSIGN LD_AnlPrem = POLCOM.Anl_Premium.
        END.
        ASSIGN LD_Tech   = 4.5
               LD_FXRate = 1.

        RUN INSUR\PROD\ALPGETSTR.P (POLCOM.Product,POLCOM.Str_No,"TchRate",POLCOM.Cur_Code,OUTPUT LC_WORK).
        IF RETURN-VALUE <> "" THEN ASSIGN LC_Work = "0".

        ASSIGN LD_Tech = DEC(LC_Work).

        RUN lib\GetCYRat.p (POLCOM.Issued, POLCOM.Cur_Code  ,  OUTPUT LD_POLCOMRate).
        RUN lib\GetCYRat.p (POLCOM.Issued, B-POLCOM.Cur_Code,  OUTPUT LD_BPOLCOMRate).
                                                          
        ASSIGN LD_FXRate    = LD_POLCOMRate / LD_BPOLCOMRate
               LD_BondPct   = MIN({&BOND-PCT-PREM-YR} * (B-SMAALP.CntrPrd + b-smaalp.pol_year - 1), {&BOND-MAX-PCT})
               LD_BondAmt   = ROUND((LD_BondPct * ld_anlprem * LD_FXRate) / 100 , 2)
               LD_PrintDate = TODAY.
        RUN Lib\AddMth.p(INPUT-OUTPUT LD_PrintDate,2).

/*        FIND SMAALP WHERE RECID(SMAALP) = RECID(B-SMAALP) EXCLUSIVE-LOCK NO-ERROR.*/
        
        CREATE T-BONDS.
        ASSIGN T-BONDS.PIN           = B-POLCOM.PIN         
               T-BONDS.BondProd      = (IF LD_Tech = 4.5 THEN "BOND_B" ELSE "BOND_A")
               T-BONDS.Cur           = B-POLCOM.CUR_CODE 
               T-BONDS.IssueDate     = TODAY
               T-BONDS.PrintDate     = PD_To
               T-BONDS.EffectiveDate = POLCOM.INCEPTION
               T-BONDS.MaturityDate  = B-POLCOM.EXPIRY       
               T-BONDS.InitialAmt    = LD_BondAmt
               T-BONDS.FutureAmt     = 0
               T-BONDS.BondStatus    = "N"
               T-BONDS.StatusDate    = TODAY
               T-BONDS.Sequence      = 0
               T-BONDS.BondSAMT      = -1 /*?????????*/
               T-BONDS.BondRANT      = 0
               T-BONDS.Note          = ""
               T-BONDS.BondRef       = POLCOM.PRODUCT
                                       + "/" + SUBSTR(STRING(YEAR(POLCOM.FIRSTINCEPTION)),3,2)
                                       + "/" + TRIM(STRING(POLCOM.POLICY_NO))
               T-BONDS.BondPolNo     = B-POLCOM.PRODUCT
                                       + "/" + SUBSTRING(STRING(YEAR(B-POLCOM.firstINCEPTION)),3,2) 
                                       + "/" + TRIM(STRING(B-POLCOM.POLICY_NO))                              
               T-BONDS.ExtractDate   = PD_To
               T-BONDS.BondRate      = LD_BondPct
               T-BONDS.Premium       = ROUND(ld_anlprem * LD_FXRATE, 2)
               T-BONDS.POL_SERNO     = POLCOM.POL_SERNO.
                   
        /*i = i + 1.           
        IF gl_develop AND i = 15 THEN LEAVE.*/
    END.    
END.    

ASSIGN LC_MSG   = ""
       MAIN-WIN = CURRENT-WINDOW:HANDLE.
RUN lib\MESSAGE.P (MAIN-WIN, LC_MSG, {&MSG-FONT}, {&MSG-COLOR}, YES, YES, INPUT-OUTPUT LH_PMSG).

RETURN "".
