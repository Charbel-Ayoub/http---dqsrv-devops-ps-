/* PreComput Prepare Temp File to process compute */
/***************************************************
 *      REC_TYPE    Update  Method      Decatomic   one Pass   3 Passes    Adjacr      Update Tables
 *
 *          "0"      no      ""          yes         no         yes          no             no
 *          "0"      yes     ""          yes         no         yes          yes            yes
 *
 *          "0"      no      "0"         no          yes        no           no             no
 *          "0"      yes     "0"         no          yes        no           yes            yes
 *
 *          "0"      no      "1"         no          no         yes          no             no
 *          "0"      yes     "1"         no          no         yes          yes            yes
 *
 *          "0"      no      "2"         no          no         yes          no             no
 *          "0"      yes     "2"         no          no         yes          no             yes
 *
 *          "1"      no      ""          no          no         yes          no             no
 *          "1"      yes     ""          no          no         yes          yes            yes
 *
 *          "1"      no      "1"         no          no         yes          no             no
 *          "1"      yes     "1"         no          no         yes          no             yes
 *
 *          "1"      no      "2"         no          no         yes          no             no
 *          "1"      yes     "2"         no          no         yes          no             yes
 *
 ***************************************************/
 /*******        *******************       **********/
 DEF VAR LL_DEBUG        AS LOG INIT NO NO-UNDO.
 /*******        *******************       **********/
 /***************************************************/

&SCOPED-DEFINE PROPOSAL_REC             (LOOKUP(POLCOM.REC_TYPE,"0,S") > 0)

{INSUR\PROD\ALP\KYNCVRS.I}
{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}
{INSUR\PROD\ALP\ALPCMPTMP.I "NEW"}
{INSUR\PROD\ALP\AlpTrmpCmp.i "NEW"}
{INSUR\PROD\ALP\ALPTCH.I}
{incl\sysvar.I}
{incl\DQ-LOOKUP.I}

/*define new shared temp-table t-qxtable no-undo like qxtable.
define new shared temp-table t-qxrates no-undo like qxrates.*/

&SCOPED-DEFINE MSG-FONT         23
&SCOPED-DEFINE MSG-COLOR        14

DEF INPUT PARAMETER PI_SERNO AS INT  NO-UNDO.
DEF INPUT PARAMETER PL_UPDAT AS LOG  NO-UNDO.
DEF INPUT PARAMETER PC_OPT   AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_MTHOD AS CHAR NO-UNDO.

DEF VAR LI              AS INT  NO-UNDO.
DEF VAR LJ              AS INT  NO-UNDO.
DEF VAR LC_COMPUTCODE   AS CHAR NO-UNDO.
def var ltm             as char             NO-UNDO.
DEF VAR LC_RV           AS CHAR NO-UNDO.
DEF VAR LH_PMSG         AS WIDGET-HANDLE         NO-UNDO.
DEF VAR LC_MSG          AS CHAR NO-UNDO.
DEF VAR MAIN-WIN        AS WIDGET-HANDLE NO-UNDO.
DEF VAR LL_WORK         AS LOG NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.
DEF VAR LC_ComRates     like SMAALP.ComRates NO-UNDO.
DEF VAR LI_ComEntry     LIKE SMAALP.ComEntry NO-UNDO.
DEF VAR Lc_FleetMain    AS CHAR NO-UNDO.
DEF VAR Li_FleetStrNo   AS INT NO-UNDO.
DEF VAR LC_profil       AS CHAR     NO-UNDO.
DEF VAR OTHRCVR_CODE    AS CHAR     NO-UNDO.
DEF VAR PD_AccumSAR     AS DEC      NO-UNDO.
DEF VAR LD_AccumSAR     AS DEC      NO-UNDO.
DEF VAR LD_Anl_Premium  AS DEC      NO-UNDO.
DEF VAR LD_FRQ_Premium  AS DEC      NO-UNDO.
DEF VAR LC_Pos          AS CHAR     NO-UNDO.
DEF VAR LC_PPos         AS CHAR     NO-UNDO.
DEF VAR LI_Entry        AS INT      NO-UNDO.

{incl\GetProg.i}
ASSIGN LC_Pos  = (IF NUM-ENTRIES(PC_OPT,"|") > 1 THEN ENTRY(2,PC_OPT,"|") ELSE "") /* G.Farah */
       PC_OPT  = ENTRY(1,PC_OPT,"|") /* G.Farah */
       LC_PPos = (IF LC_Pos <> "" THEN "|POS" ELSE ""). /* G.Farah */
IF LC_Pos = "" THEN MAIN-WIN = CURRENT-WINDOW:HANDLE.

FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_SERNO no-lock no-error.
IF NOT AVAILABLE POLCOM THEN RETURN "1 - POLCOM Record Not Found".

FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo no-lock no-error.
IF NOT AVAILABLE SMAALP THEN RETURN "2 - SMAALP Record Not Found".

IF NOT {&PROPOSAL_REC} AND PC_MTHOD = ""  THEN ASSIGN PC_MTHOD = "1".

IF LL_DEBUG THEN MESSAGE "CALL CREATE DATA".
RUN CREATE_CMPDATA.
IF LL_DEBUG THEN MESSAGE "RETURN FROM CREATE DATA"  SKIP RETURN-VALUE.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

IF LL_DEBUG THEN MESSAGE "CALL COMPUTE".
LL_WORK = session:set-wait-state("general"). 
RUN CMP_COMPUT.
LL_WORK = session:set-wait-state(""). 
IF LL_DEBUG THEN MESSAGE "RETURN FROM CALL COMPUTE"  SKIP RETURN-VALUE.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

find first t-cmpdata no-lock no-error.
if gl_develop then do:
    find first t-cmpdata no-lock no-error.
    output to VALUE(GC_DIR + "dumpcmpdata.txt").
    IF AVAILABLE t-cmpdata THEN DO:
        export delimiter "," t-cmpdata.
    END.
    output close.
    output to VALUE(GC_DIR + "dumpcmpdpnd.txt").
    FOR EACH T-CMPDPND no-lock:
        export delimiter "," t-cmpdpnd.
    END.
    output close.
    output to VALUE(GC_DIR + "dumptchtbl.txt").
    FOR EACH T-tchtbl no-lock:
        export delimiter "," t-tchtbl.
    END.
    output close.
    output to VALUE(GC_DIR + "dumptchdpnd.txt").
    FOR EACH T-tchdpnd no-lock:
        export delimiter "," t-tchdpnd.
    END.
    output close.
end.

IF {&PROPOSAL_REC} AND PL_UPDAT THEN DO:
    IF LL_DEBUG THEN MESSAGE "CALL UPDATE".
    RUN UPDAT_REALDATA.
    IF LL_DEBUG THEN MESSAGE "RETURN FROM UPDATE" SKIP RETURN-VALUE.
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
END.

Return "".

PROCEDURE CREATE_CMPDATA:
    
    DEF VAR Lret            AS CHAR NO-UNDO.
    
    DO TRANSACTION:
        
        ASSIGN LD_Anl_Premium = POLCOM.Anl_Premium - SMAALP.TRMP_ANLPRM              
               LD_FRQ_Premium = POLCOM.NET_FRQ     - SMAALP.TRMP_FRQPRM.

        Create  T-CMPDATA.
        ASSIGN  T-CMPDATA.Pol_SerNo     = POLCOM.Pol_SerNo
                T-CMPDATA.Product       = POLCOM.Product
                T-CMPDATA.Str_No        = POLCOM.Str_No
                T-CMPDATA.CMP_OPT       = PC_OPT
                T-CMPDATA.Cur_Code      = POLCOM.Cur_Code
                T-CMPDATA.Pay_Frq       = POLCOM.Pay_Frq
                T-CMPDATA.Pay_Mode      = POLCOM.Pay_Mode
                T-CMPDATA.Frq_Premium   = LD_FRQ_Premium
                T-CMPDATA.Anl_Premium   = LD_Anl_Premium.
        
        ASSIGN  T-CMPDATA.CMP_FRQINT    = SMAALP.Islamic_fund
                T-CMPDATA.VarRate       = SMAALP.VarRate
                T-CMPDATA.Income        = SMAALP.Income
                T-CMPDATA.PrmPct        = SMAALP.PrmPct
                T-CMPDATA.CvrA_amt      = SMAALP.CvrA_amt
                T-CMPDATA.CvrA_var      = SMAALP.CvrA_var
                T-CMPDATA.CvrB_amt      = SMAALP.CvrB_amt
                T-CMPDATA.CvrB_var      = SMAALP.CvrB_var
                T-CMPDATA.CvrB_mth      = SMAALP.CvrB_mth
                T-CMPDATA.CvrC_amt      = SMAALP.CvrC_amt     
                T-CMPDATA.CvrC_PCT      = SMAALP.CvrC_pct
                T-CMPDATA.CvrC_var      = SMAALP.CvrC_var
                T-CMPDATA.CvrE_amt      = SMAALP.CvrE_amt
                T-CMPDATA.CvrE_var      = SMAALP.CvrE_var
                T-CMPDATA.SoportFolio   = SMAALP.SoportFolio
                T-CMPDATA.PTD_Pct_DTH   = SMAALP.PTD_Pct_DTH
                T-CMPDATA.Acc_amt       = SMAALP.Acc_amt
                T-CMPDATA.Acc_var       = SMAALP.Acc_var
                T-CMPDATA.War_amt       = SMAALP.War_amt
                T-CMPDATA.War_var       = SMAALP.War_var
                T-CMPDATA.War_max       = SMAALP.War_max
                T-CMPDATA.AcqRates      = SMAALP.AcqRates
                T-CMPDATA.AcqEntry      = SMAALP.AcqEntry
                T-CMPDATA.Pol_year      = SMAALP.Pol_year
                T-CMPDATA.Bst_amt       = SMAALP.Bst_amt
                T-CMPDATA.Bst_var       = SMAALP.Bst_var
                T-CMPDATA.Bst_Startyr   = SMAALP.Bst_Startyr
                T-CMPDATA.Bst_Eachyr    = SMAALP.Bst_Eachyr
                T-CMPDATA.Bst_nbr       = SMAALP.Bst_nbr
                T-CMPDATA.Bst_frqyrly   = SMAALP.Bst_frqyearly
                T-CMPDATA.Retir_opt     = SMAALP.Retir_opt
                T-CMPDATA.Annuity_year  = SMAALP.Annuity_year
                T-CMPDATA.Sop_Inv       = SMAALP.Sop_Inv
                T-CMPDATA.ManagFees     = SMAALP.ManagFees
            /*(IF NOT {&PROPOSAL_REC} THEN 0 ELSE SMAALP.ManagFees)*/
                T-CMPDATA.AgeCompMthod  = SMAALP.AgeCompMthod
                T-CMPDATA.PayPrd        = SMAALP.PayPrd
                T-CMPDATA.CntrPrd       = SMAALP.CntrPrd
                T-CMPDATA.SAR_Type      = SMAALP.SAR_Type /*M= SAR = SI - CASH VALUE, S= SAR = SI + CASH VALUE */
                LC_ComRates             = SMAALP.ComRates
                LI_ComEntry             = SMAALP.ComEntry
                .
        /*T-CMPDATA.SAR_Type = "S".*/
        ASSIGN  T-CMPDATA.CvrA_Decreasing = SMAALP.CvrA_Decreasing
                T-CMPDATA.min_rate_dth    = 0
                T-CMPDATA.min_rate_PTD    = 0
                T-CMPDATA.RSRV_DTH        = 0
                T-CMPDATA.RSRV_PTD        = 0
                T-CMPDATA.RSRV_ACC        = 0
                T-CMPDATA.RSRV_WAR        = 0
                T-CMPDATA.Acc_PCT         = 0
                T-CMPDATA.WAR_PCT         = 0
                .
        IF SMAALP.TRMP_PIN > 0 THEN DO:
            Create  T-TrmpData.
            ASSIGN  T-TrmpData.Pol_SerNo      = t-cmpdata.pol_serno 
                    T-TrmpData.Pol_year       = T-cmpdata.Pol_year
                    T-TrmpData.CntrPrd        = SMAALP.Trmp_Prd
                    T-TrmpData.PayPrd         = SMAALP.Trmp_Prd
                    T-TrmpData.Pay_Frq        = T-CMPDATA.Pay_Frq
                    T-TrmpData.VarRate        = T-CMPDATA.VarRate
                    T-TrmpData.Anl_Premium    = T-CMPDATA.Anl_Premium
                    T-TrmpData.InsAge         = 0
                    T-TrmpData.Gender         = ""
                    T-TrmpData.DthSubr        = 0
                    T-TrmpData.AddSubr        = 0
                    T-TrmpData.AddSubryr      = 0
                    T-TrmpData.ptd_cvr        = ""
                    T-TrmpData.PtdSubr        = 0
                    T-TrmpData.RSRV_DTH       = 0
                    T-TrmpData.RSRV_PTD       = 0.
            FIND alptrm WHERE alptrm.pol_serno = polcom.pol_serno NO-LOCK NO-ERROR.
            IF AVAILABLE alptrm THEN DO:
               ASSIGN T-TrmpData.RSRV_DTH        = ALPTRM.Beg_Rsrv_dth
                      T-TrmpData.RSRV_PTD        = ALPTRM.Beg_Rsrv_Ptd.
            END.
        END.
        ASSIGN LI = 0.

        FOR EACH ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
            IF ALPINS.PIN = SMAALP.TRMP_PIN THEN DO:
               ASSIGN T-TrmpData.InsAge[1] = ALPINS.InsAge
                      T-TrmpData.Gender[1] = ALPINS.Gender.
            END.
            ELSE DO:
                ASSIGN LI = 1.
                IF ALPINS.PIN <> POLCOM.INSPIN THEN ASSIGN LI = 2.
                ASSIGN  T-CMPDATA.InsPin[LI] = ALPINS.Pin 
                        T-CMPDATA.InsAge[LI] = ALPINS.InsAge
                        T-CMPDATA.Gender[LI] = ALPINS.Gender
                        T-CMPDATA.Trmage[LI] = ALPINS.Trmage.
            END.
        /*  Get Death Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&DEATH_CVR_CODE} 
                                 no-lock no-error.
            if available ALPINSCVR THEN DO:
               IF ALPINS.PIN = SMAALP.TRMP_PIN THEN DO:
                  ASSIGN T-TrmpData.DthSubr[1]   = ALPINSCVR.CvrSubr
                         T-TrmpData.AddSubr[1]   = ALPINSCVR.Add_Subr
                         T-TrmpData.AddSubryr[1] = ALPINSCVR.Add_Subryr.
               END.
               ELSE DO:
                   ASSIGN  T-CMPDATA.dth_cvr[LI]    = ALPINSCVR.CVROPTION
                           T-CMPDATA.DthSubr[LI]    = ALPINSCVR.CvrSubr
                           T-CMPDATA.AddSubr[LI]    = ALPINSCVR.Add_Subr
                           T-CMPDATA.AddSubryr[LI]  = ALPINSCVR.Add_Subryr.
               END.
            end.                          
        
        /*  Get PTD Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&PTD_CVR_CODE}
                                 no-lock no-error.
            if available ALPINSCVR THEN DO:
                IF ALPINS.PIN = SMAALP.TRMP_PIN THEN DO:
                   ASSIGN T-TrmpData.ptd_cvr[1] = ALPINSCVR.CVROPTION
                          T-TrmpData.PtdSubr[1] = ALPINSCVR.CvrSubr.
                END.
                ELSE DO:
                   ASSIGN  T-CMPDATA.ptd_cvr[LI]    = ALPINSCVR.CVROPTION
                           T-CMPDATA.ptdSubr[LI]    = ALPINSCVR.CvrSubr.
                END.
            end.                          
                   
        /*  Get Accident Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&ACC_CVR_CODE} 
                                 no-lock no-error.
            if available ALPINSCVR AND ALPINS.PIN <> SMAALP.TRMP_PIN THEN DO:
               ASSIGN  T-CMPDATA.Acc_cvr[LI]    = ALPINSCVR.CVROPTION
                       T-CMPDATA.AccSubr[LI]    = ALPINSCVR.CvrSubr
                       T-CMPDATA.Acc_PCT[LI]    = SMAALP.Acc_pct
                       T-CMPDATA.AccRate[LI]    = SMAALP.ACC_RATE /*ALPINSCVR.CvrRate*/.
            end.                          
        
        /*  Get War Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&WAR_CVR_CODE} 
                                 no-lock no-error.
            if available ALPINSCVR AND ALPINS.PIN <> SMAALP.TRMP_PIN THEN DO:
               ASSIGN  T-CMPDATA.War_cvr[LI]    = ALPINSCVR.CVROPTION
                       T-CMPDATA.WarSubr[LI]    = ALPINSCVR.CvrSubr
                       T-CMPDATA.War_PCT[LI]    = SMAALP.War_pct
                       T-CMPDATA.WarRate[LI]    = SMAALP.WAR_RATE /* ALPINSCVR.CvrRate*/.
            end.                          
        END.
        IF LI = 0 THEN RETURN "3 - ALPINS Record Not Found".
        
        For Each ALPDPND WHERE ALPDPND.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
            Create T-CMPDPND.
            ASSIGN T-CMPDPND.Pol_SerNo          = ALPDPND.Pol_SerNo
                   T-CMPDPND.DP_seq             = ALPDPND.DP_Seq
                   T-CMPDPND.DP_age             = ALPDPND.DP_age
                   T-CMPDPND.Dp_Schl_Term_Age   = ALPDPND.Dp_Schl_Term_Age
                   T-CMPDPND.Dp_CvrC_pct        = ALPDPND.Dp_CvrC_pct
                   T-CMPDPND.Dp_Schooling       = ALPDPND.Dp_Schooling
                   T-CMPDPND.Dp_unv_yr          = ALPDPND.Dp_unv_yr
                   T-CMPDPND.Dp_university      = ALPDPND.Dp_university
                   T-CMPDPND.Dp_unv_st_age      = ALPDPND.Dp_unv_st_age
                   T-CMPDPND.Dp_unv_var         = ALPDPND.Dp_unv_var.
        END.
    END.
    
    RUN INSUR\PROD\GETFLEETPRD.P (BUFFER POLCOM, OUTPUT Lc_FleetMain,OUTPUT Li_FleetStrNo).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    RUN INSUR\PROD\ALP\GetProdStr.p(Lc_FleetMain,Li_FleetStrNo,T-CMPDATA.Cur_Code).
    IF RETURN-VALUE <> "" THEN RETURN "4S - Could Not Get Product Strategy".

    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    IF t-stralp.termlifeplan THEN DO:
       FIND alptrm WHERE alptrm.pol_serno = polcom.pol_serno NO-LOCK NO-ERROR.
       IF AVAILABLE alptrm THEN DO:
          ASSIGN T-CMPDATA.min_rate_dth    = ALPTRM.Min_Rate_Dth
                 T-CMPDATA.min_rate_PTD    = ALPTRM.Min_Rate_Ptd
                 T-CMPDATA.RSRV_DTH        = ALPTRM.Beg_Rsrv_dth
                 T-CMPDATA.RSRV_PTD        = ALPTRM.Beg_Rsrv_Ptd
                 T-CMPDATA.RSRV_ACC        = ALPTRM.Beg_Rsrv_Acc
                 T-CMPDATA.RSRV_WAR        = ALPTRM.Beg_Rsrv_War.
          ASSIGN LC_WORK = DQ-LOOKUP("RENEW" , ALPTRM.TRM_PARAM, "NO", "=|").
          ASSIGN T-CMPDATA.SAR_Type = LC_WORK.
       END.
    END.
    assign Lc_computcode = T-STRALP.ComputationCode
           OTHRCVR_CODE  = T-STRALP.InvCoverCode.

    IF {&PROPOSAL_REC} AND NOT SMAALP.PLAMD AND PL_UPDAT AND PC_MTHOD <> "2" THEN DO:
       IF LL_DEBUG THEN MESSAGE "RUN ADJACR" SKIP T-CMPDATA.AcqRates SKIP T-CMPDATA.AcqEntry.
       /*REINA*/
       IF SMAALP.ComEntry = 0  THEN ASSIGN LI_Entry = 1.
                               ELSE ASSIGN LI_Entry = SMAALP.ComEntry.
       /**/
       RUN INSUR\PROD\ALP\ADJACRKYN.P (FALSE,(T-CMPDATA.InsAge[1] - LI_Entry + 1),T-CMPDATA.Trmage[1],0,
                                       SMAALP.POL_YEAR - 1,"",
                                       OUTPUT T-CMPDATA.AcqRates,OUTPUT T-CMPDATA.AcqEntry,
                                       OUTPUT LC_ComRates,OUTPUT LI_ComEntry).
       
       IF LL_DEBUG THEN MESSAGE "RETURN ADJACR=" RETURN-VALUE SKIP T-CMPDATA.AcqRates SKIP T-CMPDATA.AcqEntry.
       IF RETURN-VALUE <> "" THEN RETURN "5S - Error in ADJACR: " + RETURN-VALUE.

       IF SMAALP.ComEntry > 1 THEN 
          ASSIGN T-CMPDATA.AcqEntry = SMAALP.ComEntry
                 LI_ComEntry        = SMAALP.ComEntry.
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE CMP_COMPUT:
    DEF VAR LC_PROGNAME AS CHAR NO-UNDO.
    DEF VAR LC_RETURN AS CHAR NO-UNDO.
    IF t-stralp.termlifeplan THEN DO:
       ASSIGN LC_PROGNAME = "INSUR\PROD\ALP\Compute_" + trim(LC_COMPUTCODE) + ".p".
       RUN value(LC_PROGNAME)(FALSE,1).
       IF  RETURN-VALUE = "" AND NOT {&PROPOSAL_REC} THEN DO:
           FIND FIRST T-TCHTBL NO-LOCK NO-ERROR.
           IF NOT AVAILABLE T-TCHTBL THEN RETURN "ERROR".
           IF LD_Anl_Premium <> t-TCHTBL.Premium  THEN 
              RETURN "Error Contract: " + polcom.product + "/" + trim(string(polcom.policy_no)) +
                     " Premium Changed from: " + trim(STRING(LD_Anl_Premium)) + " to: " + 
                     trim(STRING(t-TCHTBL.Premium)).
           IF t-TCHTBL.Annuity_Period <> SMAALP.PayPrd THEN 
              RETURN "Error Contract: " + polcom.product + "/" + trim(string(polcom.policy_no)) +
                     " Payment Period Changed from: " + trim(STRING(SMAALP.PayPrd)) + " to: " + 
                     trim(STRING(t-TCHTBL.Annuity_Period)).
       END.
       RETURN RETURN-VALUE.
    END.
    IF T-CMPDATA.CMP_OPT <> "ONE" THEN DO:
        IF  T-CMPDATA.Anl_Premium = 0 OR ({&PROPOSAL_REC} AND LC_COMPUTCODE = {&WAIVER_PRM}) then DO:
            IF LL_DEBUG THEN MESSAGE "CALL C1_COMPUT".
            RUN C1_COMPUT. 
            IF LL_DEBUG THEN MESSAGE "RETURN FROM C1_COMPUT" SKIP RETURN-VALUE.
        END.
        
        IF  return-value = "" and {&PROPOSAL_REC}  /*PC_MTHOD = ""*/ AND LC_COMPUTCODE = {&WAIVER_PRM} then DO:
            IF LL_DEBUG THEN MESSAGE "CALL W1_COMPUT".
            RUN W1_COMPUT.
            IF LL_DEBUG THEN MESSAGE "RETURN FROM W1_COMPUT" SKIP RETURN-VALUE.
        END.
    END.
    IF  RETURN-VALUE = "" AND T-CMPDATA.Anl_Premium > 0 THEN DO:
        IF LL_DEBUG THEN MESSAGE "CALL TO_COMPUT".
        RUN TO_COMPUT(PC_MTHOD).
        IF LL_DEBUG THEN MESSAGE "RETURN FROM TO_COMPUT" SKIP RETURN-VALUE.
    END.
    LC_RETURN = RETURN-VALUE.
    LC_MSG = "".
    IF LC_Pos = "" THEN DO:
        RUN lib\Message.p (MAIN-WIN, LC_MSG, 
                          {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
    END.
    ELSE MESSAGE LC_MSG.
    RETURN LC_RETURN.
 
END PROCEDURE.

PROCEDURE C1_COMPUT:
    def var Ld_minprm as dec no-undo.
    def var Ld_maxprm as dec no-undo.    
    def var Ld_maxprm0 as dec no-undo.    
    def var Li_nbrfrq as int no-undo.
    def var Ld_Target as dec no-undo.
    def var Ld_ratio  as dec no-undo.
    def var Ld_work   as dec no-undo.
    def var Ld_upper  as dec no-undo.
    def var Ld_lower  as dec no-undo.
    def var Ln        as int no-undo.
    def var Lleave    as log no-undo.
    DEF VAR lsavprm   AS DEC NO-UNDO.
    IF T-STRALP.PREFIX = {&SAFIR_PLAN} THEN DO:
       RETURN "Premium must be specified for SAFIR Plans".
    END.
    IF  LC_COMPUTCODE = {&RETIR_MENT} THEN DO:
        /*
        run INSUR\PROD\ALP\Cmp_Ann_Rate.P(0,T-STRALP.TchRate,t-cmpdata.Annuity_Year,T-STRALP.PayFeeOnAnnuity,output ld_ratio).
        if return-value <> "" then return "Could not compute premium".
        assign Ld_Target = round(smaalp.ann_year / Ld_ratio,0).
        */
        assign Ld_Target = SMAALP.Ann_Cumul.
        IF Ld_Target = 0 THEN ASSIGN Ld_Target = T-CMPDATA.CvrA_amt * 2.
        ASSIGN ld_target = 1. /* sna */
    END.
    
    IF  LC_COMPUTCODE = {&WAIVER_PRM} THEN DO:
        
        RUN insur\prod\alp\cmpcvre.p(T-CMPDATA.Pol_SerNo,T-CMPDATA.CvrC_var,t-stralp.DiscRate,T-CMPDATA.CntrPrd,OUTPUT Ld_Target,OUTPUT T-CMPDATA.CvrE_amt).
/*MESSAGE Ld_Target SKIP T-CMPDATA.CvrE_amt.        */
        IF T-CMPDATA.Anl_Premium > 0 THEN DO:
           run TO_COMPUT("9").
           IF  RETURN-VALUE = "" THEN DO:
               FIND LAST T-TCHTBL WHERE T-TCHTBL.Premium > 0 NO-LOCK NO-ERROR.
               IF  AVAILABLE T-TCHTBL AND T-TCHTBL.MinCashValue >= Ld_Target THEN DO:
                   IF T-TCHTBL.SumAtRiskACC[1] > t-stralp.AccdMaxAmt OR T-TCHTBL.SumAtRiskACC[2] > t-stralp.AccdMaxAmt THEN do:
                        RETURN "Accident Sum Insured Exceeded the Maximum Allowed: " + STRING(t-stralp.AccdMaxAmt).
                   END.
/*MESSAGE T-TCHTBL.MinCashValue.*/
                   IF T-TCHTBL.MinCashValue >= Ld_Target THEN RETURN "".
               END.
           END.
        END.

        ASSIGN lsavprm               = T-CMPDATA.Anl_Premium
               T-CMPDATA.Anl_Premium = 0
               T-CMPDATA.Income      = 0
               T-CMPDATA.PrmPct      = 10.

    END.
    
    Assign Li_nbrfrq = INDEX("YH Q       M",T-CMPDATA.Pay_Frq)
           Ld_minprm = T-STRALP.MinRegularPrmYear
           Ld_maxprm = T-STRALP.MaxRegularPrmYear.

    if Li_nbrfrq = 2  then assign Ld_minprm = T-STRALP.MinRegularPrmHalfYear
                                  Ld_maxprm = T-STRALP.MaxRegularPrmHalfYear.
    if Li_nbrfrq = 4  then assign Ld_minprm = T-STRALP.MinRegularPrmQuarter
                                  Ld_maxprm = T-STRALP.MaxRegularPrmQuarter.
    if Li_nbrfrq = 12 then assign Ld_minprm = T-STRALP.MinRegularPrmMonth
                                  Ld_maxprm = T-STRALP.MaxRegularPrmMonth.
    if Ld_maxprm = 0 or Ld_maxprm < Ld_minprm then assign Ld_maxprm = 99999999.
    assign ld_maxprm0 = ld_maxprm.
    
    if Ld_Target > 0 then assign Ld_maxprm = round(Ld_Target / T-CMPdata.PayPrd,0) * 2.
    else if T-CMPdata.CvrA_amt > 0 then assign Ld_maxprm = round(T-CMPdata.CvrA_amt / T-CMPdata.PayPrd,0) * 2.
        
    assign  T-CMPDATA.Frq_Premium = Ld_maxprm
            Ld_upper              = Ld_maxprm
            Ld_lower              = Ld_minprm
            Ln                    = 1
            Lleave                = FALSE.

    repeat:
        
        IF Lleave THEN LEAVE.

        assign  T-CMPDATA.Anl_Premium = (T-CMPDATA.Frq_Premium * Li_nbrfrq)
                Ln = Ln + 1.

        IF  LC_COMPUTCODE = {&WAIVER_PRM} THEN 
            ASSIGN T-CMPDATA.Income = T-CMPDATA.Anl_Premium * 10
                   T-CMPDATA.PrmPct = 10.
                
        if Ln > 100 THEN DO:
           RETURN "Max number of iteration is exceeded, Could not compute premium".
        END.
        LC_MSG = "Phase " + STRING(LN) + ":" + FILL(" ",30) + "Annual Premium: " +  STRING(T-CMPDATA.Anl_Premium).
        IF LC_Pos = "" THEN DO:
            RUN lib\Message.p (MAIN-WIN, LC_MSG, 
                                  {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
        END.
        ELSE MESSAGE LC_MSG.
        
        ASSIGN LH_PMSG:ROW = LH_PMSG:ROW - 5.
        run TO_COMPUT("9").
        IF  RETURN-VALUE <> "" THEN DO:
            IF T-CMPDATA.Frq_Premium >= Ld_maxprm THEN do:
               if Ld_maxprm < ld_maxprm0 then do:
                  assign ld_maxprm = ld_maxprm0
                         Ld_upper  = ld_maxprm0.
               end.
               else RETURN "Maximum Premium is not enough".
            end.   
            assign Ld_lower = T-CMPDATA.Frq_Premium 
                   Ld_work  = round(((Ld_upper - Ld_lower) / 2) + Ld_lower,0)
                   T-CMPDATA.Frq_Premium = Ld_work.
            next.
        END.
        ELSE DO:
            FIND LAST T-TCHTBL WHERE T-TCHTBL.Premium > 0 NO-LOCK NO-ERROR.
            IF  NOT AVAILABLE T-TCHTBL THEN RETURN "Could not compute premium - Technichal Table ERROR".
            IF  T-CMPDATA.Frq_Premium = Ld_minprm THEN DO:
                Lleave = TRUE.
                NEXT.
            END.
            IF  T-TCHTBL.MinCashValue = Ld_Target THEN DO:
                Lleave = TRUE.
                NEXT.
            END.
            IF  T-TCHTBL.MinCashValue < Ld_Target THEN do:
                assign Ld_lower = T-CMPDATA.Frq_Premium
                       Ld_work  = round(((Ld_upper - Ld_lower) / 2) + Ld_lower,0)
                       T-CMPDATA.Frq_Premium = Ld_work.
                if ld_work = Ld_lower then Lleave = TRUE.
                next.
            END.
            ELSE DO:
                assign Ld_upper = T-CMPDATA.Frq_Premium
                       Ld_work  = round(((Ld_upper - Ld_lower) / 2) + Ld_lower,0)
                       T-CMPDATA.Frq_Premium = Ld_work.
                if ld_work = Ld_upper then Lleave = TRUE.
                next.
            END.
        END.
    end.
    LC_MSG = "".
    IF LC_Pos = "" THEN DO:
        RUN lib\Message.p (MAIN-WIN, LC_MSG, 
                              {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
    END.
    ELSE MESSAGE LC_MSG.

    IF  LC_COMPUTCODE = {&RETIR_MENT} THEN DO:
        IF T-CMPDATA.Income > 0 THEN DO:
            ASSIGN LD_WORK  = ROUND((T-CMPDATA.Anl_Premium * 100) / T-CMPDATA.Income,2)
                   LD_UPPER = ROUND((T-CMPDATA.Income * LD_WORK / 100) + 0.4 , 0).
            IF LD_UPPER < T-CMPDATA.Anl_Premium THEN ASSIGN LD_WORK = LD_WORK + 0.01.
            ASSIGN  T-CMPDATA.PrmPct = LD_WORK
                    T-CMPDATA.Anl_Premium = ROUND((T-CMPDATA.Income * T-CMPDATA.PrmPct / 100) + 0.4 , 0).
        END.
        /*RUN INSUR\PROD\ALP\GET_FRQPRM.P(BUFFER T-STRALP,T-CMPDATA.Anl_Premium,T-CMPDATA.Pay_Frq,"",OUTPUT T-CMPDATA.Frq_Premium).*/
    END.
    IF  LC_COMPUTCODE = {&WAIVER_PRM} THEN DO:
        IF lsavprm > T-CMPDATA.Anl_Premium THEN ASSIGN T-CMPDATA.Anl_Premium = lsavprm.
        ASSIGN T-CMPDATA.Income = T-CMPDATA.Anl_Premium * 10
               T-CMPDATA.PrmPct = 10.
    END.
    RUN INSUR\PROD\ALP\GET_FRQPRM.P(BUFFER T-STRALP,T-CMPDATA.Anl_Premium,
                                    T-CMPDATA.Pay_Frq,"POL_SERNO=" + STRING(T-CMPDATA.POL_SERNO) + "|",OUTPUT T-CMPDATA.Frq_Premium).
    RETURN "".
END PROCEDURE.

PROCEDURE W1_COMPUT:
    def var Ld_mincvre as dec no-undo.
    def var Ld_maxcvre as dec no-undo.    
    def var Ld_Target  as dec no-undo.
    def var Ld_Cvre    as dec no-undo.
    def var Ld_ratio   as dec no-undo.
    def var Ld_work    as dec no-undo.
    def var Ld_upper   as dec no-undo.
    def var Ld_lower   as dec no-undo.
    def var Ln         as int no-undo.
    def var ll_first   as log no-undo.
    
    RUN insur\prod\alp\cmpcvre.p(T-CMPDATA.Pol_SerNo,T-CMPDATA.CvrC_var,t-stralp.DiscRate,T-CMPDATA.CntrPrd,OUTPUT Ld_Target,OUTPUT T-CMPDATA.CvrE_amt).
    
    Assign Ld_minCvre = T-CMPDATA.CvrE_amt
           Ld_maxCvre = 999999999.
    
    assign  Ld_upper              = Ld_maxCvre
            Ld_lower              = Ld_minCvre
            Ln                    = 1
            ll_first              = true.

    repeat:
        assign Ln = Ln + 1.
        if Ln > 100 THEN DO:
           RETURN "Max number of iteration is exceeded, Could not compute University Amount".
        END.
        IF LL_DEBUG THEN MESSAGE "call to_comput('0') (in w1_comput)" skip "ln" ln.
        LC_MSG = "Phase " + STRING(LN) + ":" + FILL(" ",30) + "University Cover Amount: " +  STRING(T-CMPDATA.CvrE_amt).
        IF LC_Pos = "" THEN DO:
            RUN lib\Message.p (MAIN-WIN, LC_MSG, 
                              {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
        END.
        ELSE MESSAGE LC_MSG.
        
        ASSIGN LH_PMSG:ROW = LH_PMSG:ROW - 5.
        run TO_COMPUT("9").
        IF LL_DEBUG THEN MESSAGE "RETURN FROM to_comput('0') (in w1_comput)" skip "ln" ln SKIP RETURN-VALUE.
        IF  RETURN-VALUE <> "" THEN DO:
            IF T-CMPDATA.CvrE_amt <= Ld_minCvre THEN RETURN RETURN-VALUE.
            ELSE ASSIGN T-CMPDATA.CvrE_amt = Ld_minCvre
                        Ld_maxCvre = Ld_minCvre.
            next.
        END.
        ELSE DO:
           FIND LAST T-TCHTBL WHERE T-TCHTBL.Premium > 0 NO-LOCK NO-ERROR.
           IF  NOT AVAILABLE T-TCHTBL THEN RETURN "Could not compute premium - Technichal Table ERROR".
           assign Ld_CVRE = ROUND((T-TCHTBL.MinCashValue / EXP((1 + (T-STRALP.DiscRate / 100)),(T-TCHTBL.Year_seq - 0.5))) + 0.4,0).
           IF  Ld_Target = T-TCHTBL.MinCashValue THEN Leave.
           IF  Ld_CVRE > T-CMPDATA.CvrE_amt THEN do:
               IF  T-CMPDATA.CvrE_amt = Ld_maxCvre and Ld_maxCvre = Ld_minCvre THEN LEAVE.
               assign Ld_lower             = T-CMPDATA.CvrE_amt
                      Ld_work              = Ld_CVRE
                      T-CMPDATA.CvrE_amt   = Ld_work.
           END.
        END.
        leave.
    end.
    LC_MSG = "".
    IF LC_Pos = "" THEN DO:
        RUN lib\Message.p (MAIN-WIN, LC_MSG, 
                          {&MSG-FONT}, {&MSG-COLOR}, yes, yes, INPUT-OUTPUT LH_PMSG).
    END.
    ELSE MESSAGE LC_MSG.
    RETURN "".
END PROCEDURE.

PROCEDURE TO_COMPUT:

    Define Input PARAMETER Pc_opt as char no-undo.
    
    DEF VAR Lret            AS CHAR NO-UNDO.
    IF LL_DEBUG THEN MESSAGE "START TO COMPUTE" SKIP.
    Lret = "".
    IF {&PROPOSAL_REC} AND SMAALP.PLAMD AND PL_UPDAT AND PC_MTHOD <> "2" THEN DO:
       IF LL_DEBUG THEN MESSAGE "RUN PLAMD ADJACR" SKIP 
                                T-CMPDATA.InsAge[1] skip T-CMPDATA.Trmage[1] skip
                                T-STRALP.AcqRegularRates skip T-STRALP.ComRegularRates skip
                                T-STRALP.AcqComTermAge skip T-STRALP.AcqComNbrRates skip
                                T-CMPDATA.Anl_Premium skip SMAALP.POL_YEAR - 1 skip SMAALP.AMND_DATA SKIP       
                                T-CMPDATA.AcqRates SKIP T-CMPDATA.AcqEntry.
       
       RUN INSUR\PROD\ALP\ADJACRKYN.P (TRUE,T-CMPDATA.InsAge[1],T-CMPDATA.Trmage[1],
                                    T-CMPDATA.Anl_Premium,SMAALP.POL_YEAR - 1,SMAALP.AMND_DATA,
                                    OUTPUT T-CMPDATA.AcqRates,OUTPUT T-CMPDATA.AcqEntry,
                                    OUTPUT LC_ComRates,OUTPUT LI_ComEntry).
       
       IF LL_DEBUG THEN MESSAGE "RETURN PLAMD ADJACR" SKIP 
                                T-CMPDATA.InsAge[1] skip T-CMPDATA.Trmage[1] skip
                                T-STRALP.AcqRegularRates skip T-STRALP.ComRegularRates skip
                                T-STRALP.AcqComTermAge skip T-STRALP.AcqComNbrRates skip
                                T-CMPDATA.Anl_Premium skip SMAALP.POL_YEAR - 1 skip SMAALP.AMND_DATA SKIP       
                                T-CMPDATA.AcqRates SKIP T-CMPDATA.AcqEntry SKIP
                                LC_ComRates SKIP LI_ComEntry.
       IF RETURN-VALUE <> "" THEN RETURN "8S - Error while computing ADJACR Rates".
    END.
    
    Case LC_COMPUTCODE:
         When {&RETIR_MENT} THEN DO:
             IF LL_DEBUG THEN MESSAGE "START COMPUTE_C1" SKIP.
              run VALUE(GetProgram("INSUR\prod\alp\Compute_C1.p",GL_DEVELOP)) (Pc_opt + LC_PPos,Output Lret).
              IF LL_DEBUG THEN MESSAGE "RETURN COMPUTE_C1" SKIP.
              /*If Lret <> "" AND GL_DEVELOP THEN MESSAGE LRET.*/
              If Lret <> "" Then ASSIGN Lret = "4 - " + Lret.
              If Return-Value <> "" Then Assign Lret = "4 - Error In Computation Process: " + Return-Value.
         END.
         When {&WAIVER_PRM} THEN DO:
              run VALUE(GetProgram("INSUR\prod\alp\Compute_C1.p",GL_DEVELOP)) (Pc_opt,Output Lret).
              If Lret <> "" Then ASSIGN Lret = "4 - " + Lret.
              If Return-Value <> "" Then Assign Lret = "4 - Error In Computation Process: " + Return-Value.
         END.
         OTHERWISE DO:
              ASSIGN Lret = "4 - Computation Code not implemented yet".
         END.
         
    END CASE.

    IF Lret = "" AND Pc_opt <> "9" AND SMAALP.TRMP_PIN > 0 THEN DO:
       RUN COMPUT_TRMPLIN.
       IF RETURN-VALUE <> "" THEN
          Assign Lret = "4 - Error In Tremplin Computation Process: " + Return-Value.
    END.
    /*
    if gl_develop then do:
        output to VALUE(GC_DIR + "trmplin.txt").
        FOR EACH T-TrmpData no-lock:
            export delimiter "," T-TrmpData.
        END.
        FIND FIRST t-trmpdata NO-LOCK NO-ERROR.
        output close.
    end.
    */
    RETURN Lret.

END PROCEDURE.

PROCEDURE UPDAT_REALDATA:
    DEF BUFFER BT-TCHTBL FOR T-TCHTBL.

    DEF VAR LI              AS INT  NO-UNDO.
    DEF VAR Lj              AS INT  NO-UNDO.
    DEF VAR Lsar            AS DEC  NO-UNDO.
    DEF VAR Lcomrate        AS DEC  NO-UNDO.
    DEF VAR Ld_work         AS DEC  NO-UNDO.
    DEF VAR Ld_work1        AS DEC  NO-UNDO.
    DEF VAR Ld_DATE         AS DATE NO-UNDO.
    DEF VAR Li_nbrfrq       AS INT  NO-UNDO.
    DEF VAR ORG_PRM         AS DEC  NO-UNDO.
    DEF VAR ORG_COMY        AS INT  NO-UNDO.
    DEF VAR ORG_COM         AS CHAR NO-UNDO.
    DEF VAR ORG_COM_RATE    AS DEC  NO-UNDO.
    DEF VAR RFND_COM        AS CHAR NO-UNDO.
    DEF VAR LD_SIAmt        AS DEC  NO-UNDO.

    FIND FIRST T-TCHTBL NO-LOCK NO-ERROR.
    IF NOT AVAILABLE T-TCHTBL THEN RETURN "ERROR-NOTCHTBL".

    LI = 0.

    UPDT-REC:
    DO TRANSACTION 
        ON ERROR   UNDO UPDT-REC, RETURN "ERROR"
        ON QUIT    UNDO UPDT-REC, RETURN "ERROR"
        ON STOP    UNDO UPDT-REC, RETURN "ERROR"
        ON ENDKEY  UNDO UPDT-REC, RETURN "ERROR":

        /* CONTROL RETRIES CAUSED BY LOCKED RECORDS */
        IF RETRY THEN DO:
           li = li + 1.
           if li > 100 then do:
              UNDO UPDT-REC, return "5 - Could not Update Records, at least one record locked".
           end.
        END.

        FIND POLCOM WHERE POLCOM.Pol_SerNo = PI_SERNO no-wait no-error.
        IF NOT AVAILABLE POLCOM THEN do:
           if locked polcom then undo updt-rec, retry.
           else UNDO UPDT-REC,RETURN "6 - POLCOM Record Not Found".
        end.   
        ASSIGN lj = LI_ComEntry.
        IF SMAALP.POL_YEAR = 1 THEN do: 
           run insur\computeAcr.p(LI_ComEntry,100,100,LC_ComRates,2, output ld_work).
           If Return-value <> "" then 
              UNDO UPDT-REC,RETURN "Invalid Commission Structure in year: " + STRING(LI_ComEntry).
           ASSIGN POLCOM.Com1_Rate = ld_work
                  Lcomrate         = POLCOM.Com1_Rate
                  lj               = LI_ComEntry + 1.

        END.
        IF SMAALP.POL_YEAR <= 2 THEN do: 
           run insur\computeAcr.p(Lj,100,100,LC_ComRates,2, output ld_work).
           If Return-value <> "" then 
              UNDO UPDT-REC,RETURN "Invalid Commission Structure in year: " + STRING(LI_ComEntry).
           ASSIGN POLCOM.Com2_Period   = 1
                  POLCOM.Com2_Rate     = ld_work
                  lj                   = lj + 1.
           IF SMAALP.POL_YEAR = 2 THEN Lcomrate = POLCOM.Com2_Rate.
        END.
        run insur\computeAcr.p(Lj,100,100,LC_ComRates,2, output ld_work).
        If Return-value <> "" then 
           UNDO UPDT-REC,RETURN "Invalid Commission Structure in year: " + STRING(LI_ComEntry).
        ASSIGN POLCOM.Com3_Period   = 99
               POLCOM.Com3_Rate     = ld_work
               LD_Anl_Premium       = T-TCHTBL.Premium.
               /*POLCOM.Anl_Premium   = T-TCHTBL.Premium.*/
        IF SMAALP.POL_YEAR > 2 THEN Lcomrate = POLCOM.Com3_Rate.

        IF t-stralp.termlifeplan THEN DO:
           FIND alptrm WHERE alptrm.pol_serno = polcom.pol_serno 
                             EXCLUSIVE NO-WAIT NO-ERROR.
           IF NOT AVAILABLE alptrm THEN CREATE alptrm.

           ASSIGN alptrm.pol_serno          = polcom.pol_serno
                  ALPTRM.EMin_Rate_Dth      = t-TCHTBL.DTH_Rate
                  ALPTRM.EMin_Rate_Ptd      = t-TCHTBL.PTD_Rate
                  ALPTRM.End_Rsrv_dth       = t-TCHTBL.P1_CashValue 
                  ALPTRM.End_Rsrv_Ptd       = t-TCHTBL.P2_CashValue
                  ALPTRM.End_Rsrv_Acc       = T-TCHTBL.Annuity_P1CashValue
                  ALPTRM.End_Rsrv_War       = T-TCHTBL.Annuity_P2CashValue.
        END.
        
        FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo no-wait no-error.
        IF NOT AVAILABLE SMAALP THEN DO:
           IF LOCKED SMAALP then undo updt-rec, retry.
           ELSE UNDO UPDT-REC,RETURN "7 - SMAALP Record Not Found".
        END.
        ASSIGN  SMAALP.PrmPct       = T-CMPDATA.PrmPct
                SMAALP.Income       = T-CMPDATA.Income
                SMAALP.CvrA_Amt     = T-TCHTBL.CvrA_amt
                SMAALP.CvrC_Amt     = T-TCHTBL.CvrC_amt
                SMAALP.CvrE_Amt     = T-TCHTBL.CvrE_amt
                SMAALP.Rsk_Prm      = T-TCHTBL.RiskPrem 
                SMAALP.Fees_Amt     = T-TCHTBL.Fees
                SMAALP.Aloc_Amt     = T-TCHTBL.Allocation
                SMAALP.Acq_Amt      = T-TCHTBL.Acquisition
                SMAALP.AcqRates     = T-CMPDATA.AcqRates
                SMAALP.AcqEntry     = T-CMPDATA.AcqEntry
                SMAALP.ComRates     = LC_ComRates
                SMAALP.ComEntry     = LI_ComEntry
                .
        Assign Li_nbrfrq           = INDEX("YH Q       M",T-CMPDATA.Pay_Frq)
               SMAALP.frqRsk_Prm   = ROUND(T-TCHTBL.RiskPrem / Li_nbrfrq ,2)
               SMAALP.frqAloc_Amt  = ROUND(T-TCHTBL.Allocation / Li_nbrfrq ,2)
               SMAALP.FRQAcq_Amt   = ROUND(T-TCHTBL.Acquisition / Li_nbrfrq ,2)
               SMAALP.frqFees_Amt  = t-tchtbl.FrqPrm - (SMAALP.frqRsk_Prm + SMAALP.frqAloc_Amt + SMAALP.FRQAcq_Amt).
        IF T-TCHTBL.Tch_Option <> "ONE"  THEN DO:
            FIND FIRST BT-TCHTBL WHERE BT-TCHTBL.Station_No  = T-TCHTBL.Station_No 
                                   AND BT-TCHTBL.Tch_Option  = T-TCHTBL.Tch_Option 
                                   AND BT-TCHTBL.Year_Seq    = T-CMPDATA.CntrPrd
                                 NO-LOCK NO-ERROR.
            IF AVAILABLE BT-TCHTBL THEN DO:
               assign SMAALP.Prm_Cumul = BT-TCHTBL.CumulPrm
                      SMAALP.Ann_Cumul = BT-TCHTBL.MinCashValue.
               IF NOT t-stralp.termlifeplan THEN DO:
                   find next bt-tchtbl no-lock no-error.
                   if available bt-tchtbl then do:
                      assign SMAALP.Ann_Year  = bt-tchtbl.Annuity_MinCashValue.
                             /*SMAALP.Ann_Cumul = bt-tchtbl.Annuity_MinCashValue * bt-tchtbl.Annuity_Period.*/
                   end.
               END.
            END.
            assign SMAALP.Unv_Cumul = 0.
                IF NOT t-stralp.termlifeplan THEN DO:
                for each t-tchdpnd no-lock:
                    assign SMAALP.Unv_Cumul = SMAALP.Unv_Cumul + t-tchdpnd.Dp_MinUniversity.
                end.
                DO LJ = 1 TO T-CMPDATA.Annuity_year:
                   FIND FIRST BT-TCHTBL WHERE BT-TCHTBL.Station_No  = T-TCHTBL.Station_No 
                                    AND BT-TCHTBL.Tch_Option  = T-TCHTBL.Tch_Option 
                                    AND BT-TCHTBL.Year_Seq    = T-CMPDATA.CntrPrd + LJ
                                  NO-LOCK NO-ERROR.
                   IF AVAILABLE BT-TCHTBL THEN DO:
                      IF LJ = 1 THEN assign SMAALP.Ann_Year = BT-TCHTBL.Annuity_MinCashValue.
                      /*assign SMAALP.Ann_Cumul = SMAALP.Ann_Cumul + BT-TCHTBL.Annuity_MinCashValue.*/
                   END.
                END.
            END.
        END.
        /* set polatm records to delete later*/
        FOR EACH polatm WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo:
            ASSIGN POLATM.Deduct_Mode = "to-delete".
        END.
        
        DO LJ = 1 TO 2:
            ASSIGN PD_AccumSAR = 0.
            /*  Set Covers per Insured [LJ] */
            IF T-CMPDATA.InsPin[LJ] > 0 AND T-CMPDATA.InsPin[LJ] <> SMAALP.TRMP_PIN THEN DO:
                FIND ALPINS WHERE ALPINS.POL_SERNO = POLCOM.Pol_SerNo     AND
                                  ALPINS.PIN       = T-CMPDATA.InsPin[LJ]
                                  /*NO-LOCK*/ NO-ERROR.
                IF NOT AVAILABLE ALPINS THEN 
                   UNDO UPDT-REC,RETURN "Could Not Find ALP Insured: " + STRING(T-CMPDATA.InsPin[LJ]).
                FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo     AND
                                     ALPINSCVR.PIN       = T-CMPDATA.InsPin[LJ]  AND
                                     ALPINSCVR.Cover     = {&DEATH_CVR_CODE} no-wait no-error.
                IF NOT AVAILABLE ALPINSCVR and LOCKED ALPINSCVR THEN undo updt-rec, retry.
                if available ALPINSCVR THEN DO:
                   ASSIGN  ALPINSCVR.si_amt         = T-TCHTBL.CVRA_AMT + T-TCHTBL.CVRB_TOT + T-TCHTBL.CVRC_TOT + T-TCHTBL.CVRE_AMT
                           ALPINSCVR.SumAtRisk      = T-TCHTBL.SumAtRiskDth[LJ]
                           ALPINSCVR.CvrRate        = (IF ALPINSCVR.SumAtRisk > 0 THEN T-TCHTBL.Rates_Dth[LJ] ELSE 0).
                   RUN CREATE_CVR_POLATM(LJ,T-STRALP.MaxTermAge,t-TCHTBL.DTH_PRM[Lj]).
                   IF RETURN-VALUE <> "" THEN 
                      UNDO UPDT-REC,RETURN "Could not create Polatm for cover: " + ALPINSCVR.Cover + " - " + RETURN-VALUE.
                   
                   /* Get Accum SAR */
                   FIND POLATM WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                                 AND POLATM.SMA_No     = LJ 
                                 AND POLATM.Cover      = alpinscvr.CvrOption NO-LOCK NO-ERROR.
                   IF NOT AVAIL POLATM THEN
                       UNDO UPDT-REC,RETURN "Could Not Find POLATM".
                   
                   RUN VALUE(GetProgram("insur\prod\PINAccumUW.p",GL_Develop)) 
                                        (ALPINS.PIN, POLATM.Class_Code, POLCOM.Pol_SerNo, OUTPUT PD_AccumSAR).

                  /* MESSAGE "ALPINS.PIN"  ALPINS.PIN SKIP
                           "PD_AccumSAR" PD_AccumSAR SKIP
                           "POLATM.SAR_Amt " POLATM.SAR_Amt.*/
                    
                   ASSIGN ALPINS.Acum_sar = PD_AccumSAR + POLATM.SAR_Amt.
                   /*MESSAGE "ALPINS.Acum_sar " ALPINS.Acum_sar. */
                   RELEASE ALPINSCVR.
                END.
                        
                FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo     AND
                                     ALPINSCVR.PIN       = T-CMPDATA.InsPin[LJ]  AND
                                     ALPINSCVR.Cover     = {&PTD_CVR_CODE} no-wait no-error.
                IF NOT AVAILABLE ALPINSCVR and LOCKED ALPINSCVR THEN undo updt-rec, retry.
                if available ALPINSCVR THEN DO:
                   ASSIGN  ALPINSCVR.si_amt         = T-TCHTBL.CVRA_AMT + T-TCHTBL.CVRB_TOT + T-TCHTBL.CVRC_TOT + T-TCHTBL.CVRE_AMT
                           ALPINSCVR.SumAtRisk      = T-TCHTBL.SumAtRiskPTD[LJ]
                           ALPINSCVR.CvrRate        = (IF ALPINSCVR.SumAtRisk > 0 THEN T-TCHTBL.Rates_PTD[LJ] ELSE 0).
                   IF t-stralp.termlifeplan THEN ASSIGN ALPINSCVR.si_amt = ALPINSCVR.SumAtRisk.
                   RUN CREATE_CVR_POLATM(LJ,T-STRALP.DisabilityMaxTermAge,t-TCHTBL.PTD_PRM[Lj]).
                   IF RETURN-VALUE <> "" THEN 
                      UNDO UPDT-REC,RETURN "Could not create Polatm for cover: " + ALPINSCVR.Cover + " - " + RETURN-VALUE.
                   release ALPINSCVR.
                end.                          
        
                FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo     AND
                                     ALPINSCVR.PIN       = T-CMPDATA.InsPin[LJ]  AND
                                     ALPINSCVR.Cover     = {&ACC_CVR_CODE} no-wait no-error.
                IF NOT AVAILABLE ALPINSCVR and LOCKED ALPINSCVR THEN undo updt-rec, retry.
                if available ALPINSCVR THEN DO:
                   ASSIGN  ALPINSCVR.SumAtRisk      = T-TCHTBL.SumAtRiskACC[LJ]
                           ALPINSCVR.si_amt         = ALPINSCVR.SumAtRisk
                           ALPINSCVR.CvrRate        = (IF ALPINSCVR.SumAtRisk > 0 THEN T-TCHTBL.Rates_ACC[LJ] ELSE 0).
                   RUN CREATE_CVR_POLATM(LJ,T-STRALP.AccdMaxTermAge,t-TCHTBL.ACC_PRM[Lj]).
                   IF RETURN-VALUE <> "" THEN 
                      UNDO UPDT-REC,RETURN "Could not create Polatm for cover: " + ALPINSCVR.Cover + " - " + RETURN-VALUE.
                   release ALPINSCVR.
                END.
        
                FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo     AND
                                     ALPINSCVR.PIN       = T-CMPDATA.InsPin[LJ]  AND
                                     ALPINSCVR.Cover     = {&WAR_CVR_CODE} no-wait no-error.
                IF NOT AVAILABLE ALPINSCVR and LOCKED ALPINSCVR THEN undo updt-rec, retry.
                if available ALPINSCVR THEN DO:
                   ASSIGN  ALPINSCVR.SumAtRisk      = T-TCHTBL.SumAtRiskWAR[LJ]
                           ALPINSCVR.si_amt         = ALPINSCVR.SumAtRisk
                           ALPINSCVR.CvrRate        = (IF ALPINSCVR.SumAtRisk > 0 THEN T-TCHTBL.Rates_WAR[LJ] ELSE 0).
                   RUN CREATE_CVR_POLATM(LJ,T-STRALP.WarMaxTermAge,t-TCHTBL.WAR_PRM[Lj]).
                   IF RETURN-VALUE <> "" THEN 
                      UNDO UPDT-REC,RETURN "Could not create Polatm for cover: " + ALPINSCVR.Cover + " - " + RETURN-VALUE.
                   release ALPINSCVR.
                end.                          
            END. /* if > 0 */
        END. /* do lj */
        IF SMAALP.TRMP_PIN > 0 THEN DO:
           FIND alptrm WHERE alptrm.pol_serno = polcom.pol_serno 
                             EXCLUSIVE NO-WAIT NO-ERROR.
           IF NOT AVAILABLE alptrm THEN CREATE alptrm.
           ASSIGN alptrm.pol_serno          = polcom.pol_serno
                  ALPTRM.EMin_Rate_Dth      = 0
                  ALPTRM.EMin_Rate_Ptd      = 0
                  ALPTRM.End_Rsrv_dth       = T-TrmpDATA.TrmpDTHRSRV
                  ALPTRM.End_Rsrv_Ptd       = T-TrmpDATA.TrmpPTDRSRV
                  ALPTRM.End_Rsrv_Acc       = 0
                  ALPTRM.End_Rsrv_War       = 0.

            ASSIGN SMAALP.TRMP_ANLPRM = T-TrmpDATA.TrmpAnlPrem
                   SMAALP.TRMP_FRQPRM = T-TrmpDATA.TrmpFrqPrem.
            
            FIND ALPINS WHERE ALPINS.POL_SERNO = POLCOM.Pol_SerNo     AND
                              ALPINS.PIN       = SMAALP.TRMP_PIN
                              /*NO-LOCK*/ NO-ERROR.
            IF NOT AVAILABLE ALPINS THEN 
               UNDO UPDT-REC,RETURN "Could Not Find ALP Insured: " + STRING(SMAALP.TRMP_PIN).
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo     AND
                                 ALPINSCVR.PIN       = SMAALP.TRMP_PIN  AND
                                 ALPINSCVR.Cover     = {&DEATH_CVR_CODE} no-wait no-error.
            IF NOT AVAILABLE ALPINSCVR and LOCKED ALPINSCVR THEN undo updt-rec, retry.
            if available ALPINSCVR THEN DO:
               /*RUN INSUR\PROD\ALP\GET_TremplinSI.P(LD_ANL_PREMIUM, SMAALP.Trmp_Prd,SMAALP.VarRate, T-STRALP.TrmpTchRate, OUTPUT LD_SIAmt,OUTPUT LD_TOTPRM).*/
               ASSIGN  ALPINSCVR.si_amt         = T-TrmpDATA.TrmpDTHSI
                       ALPINSCVR.SumAtRisk      = T-TrmpDATA.TrmpDTHSI
                       ALPINSCVR.CvrRate        = T-TrmpDATA.TrmpDTHRate.
               RUN CREATE_CVR_POLATM(2,T-STRALP.TrmpMaxTrmDthAge,T-TrmpDATA.TrmpDTHPrem).
               IF RETURN-VALUE <> "" THEN 
                  UNDO UPDT-REC,RETURN "Could not create Polatm for cover: " + ALPINSCVR.Cover + " - " + RETURN-VALUE.

               /* Get Accum SAR */
               FIND POLATM WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                             AND POLATM.SMA_No     = 2
                             AND POLATM.Cover      = alpinscvr.CvrOption NO-LOCK NO-ERROR.
               IF NOT AVAIL POLATM THEN
                   UNDO UPDT-REC,RETURN "Could Not Find POLATM".

               RUN VALUE(GetProgram("insur\prod\PINAccumUW.p",GL_Develop)) 
                                    (ALPINS.PIN, POLATM.Class_Code, POLCOM.Pol_SerNo, OUTPUT PD_AccumSAR).
               ASSIGN ALPINS.Acum_sar = PD_AccumSAR + POLATM.SAR_Amt.
               RELEASE ALPINSCVR.
            END.

            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = POLCOM.Pol_SerNo AND
                                 ALPINSCVR.PIN       = SMAALP.TRMP_PIN  AND
                                 ALPINSCVR.Cover     = {&PTD_CVR_CODE} no-wait no-error.
            IF NOT AVAILABLE ALPINSCVR and LOCKED ALPINSCVR THEN undo updt-rec, retry.
            if available ALPINSCVR THEN DO:
               ASSIGN  ALPINSCVR.si_amt         = T-TrmpDATA.TrmpPTDSI
                       ALPINSCVR.SumAtRisk      = T-TrmpDATA.TrmpPTDSI
                       ALPINSCVR.CvrRate        = T-TrmpDATA.TrmpPTDRate.
               RUN CREATE_CVR_POLATM(2,T-STRALP.TrmpMaxTrmPTDAge,T-TrmpDATA.TrmpPTDPrem).
               IF RETURN-VALUE <> "" THEN 
                  UNDO UPDT-REC,RETURN "Could not create Polatm for cover: " + ALPINSCVR.Cover + " - " + RETURN-VALUE.
               release ALPINSCVR.
            end.                          
        END. 

        IF NOT t-stralp.termlifeplan THEN DO:
           RUN CREATE_CVR_POLATM(0,0,0).
           IF RETURN-VALUE <> "" THEN UNDO UPDT-REC,RETURN "Could not clean Polatm records ! " + RETURN-VALUE.
        END.
        /* Delete remaining polatm records*/
        FOR EACH polatm WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo:
            IF POLATM.Deduct_Mode = "to-delete" THEN DELETE polatm.
        END.
        
       /* MESSAGE "T-TCHTBL.Premium + SMAALP.TRMP_ANLPRM: " T-TCHTBL.Premium SKIP SMAALP.TRMP_ANLPRM. /*reina*/ */

        ASSIGN POLCOM.Anl_Premium   = T-TCHTBL.Premium + SMAALP.TRMP_ANLPRM
               /*LD_FRQ_Premium       = t-tchtbl.FrqPrm            */
               POLCOM.NET_FRQ       = t-tchtbl.FrqPrm + SMAALP.TRMP_FRQPRM
               LD_FRQ_Premium       = POLCOM.NET_FRQ            
               POLCOM.Net_Period    = POLCOM.Anl_Premium
               POLCOM.Net_Premium   = POLCOM.Anl_Premium
               POLCOM.NetFirst      = POLCOM.NET_FRQ.

        /* Compute commission */
        ASSIGN Li_nbrfrq = INDEX("YH Q       M",POLCOM.Pay_Frq)
               Ld_work   = ROUND(LD_Anl_Premium / Li_nbrfrq ,2)
               Ld_work   = LD_FRQ_Premium
               Ld_work   = ROUND(Ld_work * Lcomrate / 100 ,2)
               smaalp.pol_acc_no = trim(STRING(SMAALP.ComEntry)) + ":" + trim(string(Ld_work)) + "|".

        IF {&PROPOSAL_REC} AND SMAALP.PLAMD AND SMAALP.ComEntry = 1 THEN DO:
           ASSIGN ORG_PRM   = DEC(DQ-LOOKUP("ORG_PRM", SMAALP.AMND_DATA, "0", "=|"))
                  ORG_COMY  = INT(DQ-LOOKUP("ORG_COMY", SMAALP.AMND_DATA, "0", "=|"))
                  ORG_COM   =     DQ-LOOKUP("ORG_COM", SMAALP.AMND_DATA, "", "=|").
           IF ORG_COMY > 0 AND ORG_COM <> "" AND ORG_COMY <> SMAALP.ComEntry THEN DO:
              run insur\computeAcr.p(ORG_COMY,100,100,ORG_COM,2, output ORG_COM_RATE).
              IF RETURN-VALUE <> "" THEN ORG_PRM = 0.
           END.
           ELSE ORG_PRM = 0.
           IF ORG_PRM > 0 THEN DO:
              ASSIGN Li_nbrfrq = INDEX("YH Q       M",POLCOM.Pay_Frq)
                     ORG_PRM   = ROUND(ORG_PRM / Li_nbrfrq , 2)
                     Ld_work   = ROUND(ORG_PRM * ORG_COM_RATE / 100 ,2)
                     Ld_work1  = ROUND(LD_Anl_Premium / Li_nbrfrq ,2)
                     Ld_work1  = round(Ld_work1 * Lcomrate / 100 ,2) - Ld_work.
              IF Ld_work > 0 AND ld_work1 > 0 THEN DO:
                 ASSIGN smaalp.pol_acc_no = trim(STRING(ORG_COMY)) + ":" + trim(string(Ld_work)) + "|" +
                                            trim(STRING(SMAALP.ComEntry)) + ":" + trim(string(Ld_work1)) + "|".
              END.
           END.
        END.

        IF {&PROPOSAL_REC} AND SMAALP.PLAMD THEN DO:
           ASSIGN RFND_COM = DQ-LOOKUP("RFND_COM", SMAALP.AMND_DATA, "", "=|")
                  RFND_COM = REPLACE(RFND_COM,"^","|")
                  SMAALP.POL_CPT_NO = RFND_COM.
        END.
        /**/
        IF SMAALP.PLAMD THEN DO:
           LD_DATE   = POLCOM.ENDINCEPTION.
           Li_nbrfrq = MAX(INDEX("M Q  H     Y",T-CMPDATA.Pay_Frq),1).
           LI = 0.
           DO WHILE LD_DATE < POLCOM.NEXT_PREMIUM:
              LD_DATE   = POLCOM.ENDINCEPTION.
              LI = LI + 1.
              RUN LIB\ADDMTH.P (INPUT-OUTPUT LD_DATE, (LI * Li_nbrfrq)).
           END.
           ASSIGN POLCOM.Net_Period = POLCOM.NET_FRQ * LI.
        END.

        ASSIGN POLCOM.Policy_Cost   = (IF smaalp.plamd THEN t-stralp.policyamndcost ELSE 
                                      (IF SMAALP.Pol_year > 1 THEN 0 ELSE t-stralp.policycost))
               Lj = SMAALP.Pol_year.
        run insur\computerate.p(Lj,LD_Anl_Premium,T-STRALP.AddFlatFee,2, output ld_work).
        If Return-value <> "" then assign ld_work = 0.
        ASSIGN POLCOM.Policy_Cost   = POLCOM.Policy_Cost + ld_work.

        IF SMAALP.Add_Feesyr >= SMAALP.Pol_year THEN
           ASSIGN POLCOM.Policy_Cost = POLCOM.Policy_Cost + SMAALP.Add_Fees.

        ASSIGN POLCOM.Total_Premium = POLCOM.Anl_Premium + POLCOM.Policy_Cost.
    END. /* Transaction */
    RETURN "".

END PROCEDURE.

PROCEDURE CREATE_CVR_POLATM:
    DEFINE INPUT PARAMETER PI_OPT       AS INT      NO-UNDO.
    DEFINE INPUT PARAMETER PI_TAG       AS INT      NO-UNDO.
    DEFINE INPUT PARAMETER Pd_prm       AS dec      NO-UNDO.

    DEF VAR I           AS INT      NO-UNDO.
    DEF VAR ltot        AS DEC      NO-UNDO.
    DEF VAR lcname      AS CHAR     NO-UNDO.
    DEF VAR LD_EXPDATE  AS DATE     NO-UNDO.
    DEF VAR Ltag        AS INT      NO-UNDO.
    DEF VAR Lpriod      AS INT      NO-UNDO.
    DEF VAR Ld_RIprm    AS DEC      NO-UNDO.
    DEF VAR Ld_RIcom    AS DEC      NO-UNDO.
    
    /*ASSIGN Ltag = 0.
    IF  PI_TAG > 0 THEN
        ASSIGN Ltag = (IF PI_TAG > 0 AND PI_TAG < ALPINS.TrmAge THEN PI_TAG ELSE ALPINS.TrmAge) - ALPINS.InsAge.*/
    
    ASSIGN Ltag = (IF PI_TAG > 0 AND PI_TAG < ALPINS.TrmAge THEN PI_TAG ELSE ALPINS.TrmAge)
           Lpriod = Ltag - ALPINS.InsAge + SMAALP.POL_YEAR - 1.

    POLATM-TABLES:
    DO TRANSACTION ON ERROR  UNDO POLATM-TABLES, RETURN "ERROR while updating real tables"
                   ON ENDKEY UNDO POLATM-TABLES, RETURN "ERROR while updating real tables"
                   ON QUIT   UNDO POLATM-TABLES, RETURN "ERROR while updating real tables"
                   ON STOP   UNDO POLATM-TABLES, RETURN "ERROR while updating real tables": 
        IF PI_OPT = 0 THEN DO:
           ASSIGN Ltot = 0.
           FOR EACH polatm WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo:
               IF POLATM.Cover <> OTHRCVR_CODE THEN DO:
                  IF POLATM.Deduct_Mode <> "to-delete" THEN 
                     ASSIGN ltot = ltot + POLATM.AnnCvrPrem.
               END.
           END.
           
           /* Create Other cover to complete the annual premium */
           ASSIGN Ltot = LD_Anl_Premium + SMAALP.TRMP_ANLPRM - Ltot.
           
           FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                         AND POLATM.SMA_No    = 1
                         AND POLATM.Cover     = OTHRCVR_CODE
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
           IF NOT AVAILABLE POLATM THEN DO:
              IF LOCKED polatm THEN DO:
                 UNDO POLATM-TABLES, RETURN "Polatm Record Is Locked, Please Try Again Later".
              END.
              CREATE POLATM.
              ASSIGN POLATM.Pol_SerNo  = POLCOM.Pol_SerNo
                     POLATM.SMA_No     = 1
                     POLATM.Cover      = OTHRCVR_CODE.
           END.
           FIND PERSON WHERE person.PIN = POLCOM.INSPIN NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PERSON THEN DO:
              UNDO POLATM-TABLES, RETURN "Could not find Person record for: " + STRING(POLCOM.INSPIN).
           END.
           ASSIGN lcname              = {incl\FullName.i}
                  POLATM.Deduct_Mode  = "0"
                  POLATM.SMADATA      = smaalp.prmfnd 
                  POLATM.Prm_Rate     = 0
                  POLATM.SI_Amt       = Ltot
                  POLATM.SAR_Amt      = Ltot
                  POLATM.AnnCvrPrem   = Ltot
                  POLATM.Ann_Premium  = POLATM.AnnCvrPrem.
           
           FIND prodtmpl WHERE prodtmpl.product = polcom.product
                           AND prodtmpl.str_no  = POLCOM.Str_No
                           AND prodtmpl.cover   = POLATM.Cover 
                           NO-LOCK NO-ERROR.
           IF NOT AVAILABLE prodtmpl THEN DO:
              UNDO POLATM-TABLES, RETURN "Could not find Product template for cover: " + POLATM.Cover.
           END. 
           ASSIGN POLATM.Class_Code   = PRODTMPL.CLASS_CODE
                  polatm.cov_inception = polcom.FIRSTinception
                  polatm.cov_expiry   = polcom.expiry
                  POLATM.Path_Seq     = 1.
           ASSIGN POLATM.AnnRIPrem    = Ltot
                  POLATM.RIComRate    = 0
                  POLATM.RiskData     = "1,100".

           RETURN "".
           
        END.
        
        DO I = 1 TO NUM-ENTRIES(alpinscvr.CVROPTION):
            FIND POLATM WHERE POLATM.Pol_SerNo = ALPINSCVR.Pol_SerNo
                          AND POLATM.SMA_No    = PI_OPT
                          AND POLATM.Cover     = ENTRY(I,alpinscvr.CVROPTION)
                          EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF NOT AVAILABLE POLATM THEN DO:
               IF LOCKED polatm THEN DO:
                  UNDO POLATM-TABLES, RETURN "Polatm Record Is Locked, Please Try Again Later".
               END.
               CREATE POLATM.
               ASSIGN POLATM.Pol_SerNo  = ALPINSCVR.Pol_SerNo
                      POLATM.SMA_No     = PI_OPT
                      POLATM.Cover      = ENTRY(I,alpinscvr.CVROPTION)
                      polatm.cov_inception = (IF {&PROPOSAL_REC} AND SMAALP.PLAMD THEN POLCOM.EndInception ELSE polcom.inception).

            END.
            
            FIND PERSON WHERE person.PIN = ALPINSCVR.PIN NO-LOCK NO-ERROR.
            IF NOT AVAILABLE PERSON THEN DO:
               UNDO POLATM-TABLES, RETURN "Could not find Person record for: " + STRING(ALPINSCVR.PIN).
            END.
            ASSIGN lcname              = {incl\FullName.i}
                   POLATM.Deduct_Mode  = "0"
                   POLATM.SMADATA      = "PIN: " + TRIM(STRING(ALPINSCVR.PIN)) + " | Name: " + lcname
                   POLATM.Prm_Rate     = 0
                   POLATM.SI_Amt       = alpinscvr.SI_Amt
                   POLATM.SAR_Amt      = ALPINSCVR.SumAtRisk
                   POLATM.AnnCvrPrem   = (IF I > 1 THEN 0 ELSE ROUND(ALPINSCVR.SumAtRisk * ALPINSCVR.CvrRate / 1000 , 2))
                   POLATM.AnnCvrPrem   = (IF t-stralp.termlifeplan AND I = 1 THEN Pd_prm ELSE POLATM.AnnCvrPrem)
                   POLATM.AnnCvrPrem   = (IF ALPINSCVR.PIN = SMAALP.TRMP_PIN THEN Pd_prm ELSE POLATM.AnnCvrPrem)
                   POLATM.Ann_Premium  = POLATM.AnnCvrPrem.
            
            FIND prodtmpl WHERE prodtmpl.product = polcom.product
                            AND prodtmpl.str_no  = POLCOM.Str_No
                            AND prodtmpl.cover   = POLATM.Cover 
                            NO-LOCK NO-ERROR.
            IF NOT AVAILABLE prodtmpl THEN DO:
               UNDO POLATM-TABLES, RETURN "Could not find Product template for cover: " + POLATM.Cover.
            END.
            ASSIGN POLATM.Class_Code   = PRODTMPL.CLASS_CODE
                   polatm.cov_inception = (IF polatm.cov_inception = ? OR NOT ({&PROPOSAL_REC} AND SMAALP.PLAMD) THEN polcom.inception ELSE polatm.cov_inception)
                   polatm.cov_expiry   = polcom.expiry
                   POLATM.Path_Seq     = 1
                   POLATM.RiskData     = "1,100".

            IF Lpriod > 0 THEN DO:
               /*ASSIGN LD_EXPDATE = polatm.cov_inception.*/
               /*
               ASSIGN LD_EXPDATE = polcom.expiry.
               DO WHILE ld_expdate > polcom.inception:
                  RUN LIB\subMTH.P(INPUT-OUTPUT LD_EXPDATE,12).
               END.
               RUN LIB\ADDMTH.P(INPUT-OUTPUT LD_EXPDATE,(Ltag * 12)).
               IF  LD_EXPDATE > polcom.expiry THEN ASSIGN LD_EXPDATE = polcom.expiry.
               ASSIGN polatm.cov_expiry   = LD_EXPDATE.
               */
               ASSIGN LD_EXPDATE = polcom.firstinception.
               RUN LIB\ADDMTH.P(INPUT-OUTPUT LD_EXPDATE,(Lpriod * 12)).
               IF  LD_EXPDATE > polcom.expiry THEN ASSIGN LD_EXPDATE = polcom.expiry.
               ASSIGN polatm.cov_expiry   = LD_EXPDATE.
            END.

            ASSIGN Ld_RIprm = POLATM.AnnCvrPrem
                   Ld_RIcom = 0.
            RUN GTRI_PRM_COM(I, Ltag, INPUT-OUTPUT Ld_RIprm, INPUT-OUTPUT Ld_RIcom).
            IF RETURN-VALUE <> "" THEN DO:
               UNDO POLATM-TABLES, RETURN "Could not find reinsurance treaty - " + RETURN-VALUE.
            END.
            ASSIGN POLATM.AnnRIPrem    = Ld_RIprm
                   POLATM.RIComRate    = Ld_RIcom.
        END.
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE GTRI_PRM_COM:
DEFINE INPUT PARAMETER Lcvridx  AS INT  NO-UNDO.
DEFINE INPUT PARAMETER Ltag     AS INT  NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER Pd_RIprm AS DEC  NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER Pd_RIcom AS DEC  NO-UNDO.

DEFINE VARIABLE dDATE       AS DATE NO-UNDO.
DEFINE VARIABLE iPathSeq    AS INT  NO-UNDO.
DEFINE VARIABLE cRIPath     AS CHAR NO-UNDO.
DEFINE VARIABLE dRate       AS DEC  NO-UNDO.
DEFINE VARIABLE dComRate    AS DEC  NO-UNDO.
DEFINE VARIABLE cMsg        AS CHAR NO-UNDO.

IF POLATM.Class_Code <> "" THEN DO:
   dDate = (IF POLCOM.Issued <> ? THEN POLCOM.Issued ELSE TODAY).
   RUN insur\GetRISeq.p (POLATM.Class_Code, dDate, POLCOM.Und_Yr, OUTPUT iPathSeq).
   cRIPath = "_" + POLATM.Class_Code + "-" + STRING(iPathSeq,"999").
   ASSIGN POLATM.Path_Seq     = iPathSeq.

   /*a.j. check if r/i prem same as insurance premium */
   FIND FIRST RIPATH WHERE RIPATH.Class_Code = POLATM.Class_Code
                       AND RIPATH.Path_Seq   = POLATM.Path_Seq 
                       NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RIPATH THEN DO:
      RETURN "R/I Path not found!" .
   END.
   
   IF NOT RIPATH.Quota_Share THEN DO:
      ASSIGN Pd_RIprm = POLATM.AnnCvrPrem
             Pd_RIcom = 0.
      RETURN "".
   END.
   /*
   cTPDOption = "A" TO BE SOLVED LATER
   LC_LifeClass = "1" TO BE SOLVED LATER
   LL_SpecialAcceptance = FALSE BE SOLVED LATER
   dSubRate = 0 SOLVED SEPARATLY
   */
   RUN lib\GetRIRate.p(cRIPath, POLATM.Cover, "A"/*cTPDOption*/, (SMAALP.Pol_year - 1), Ltag, 
                       ALPINS.Gender,ALPINS.InsAge, "1" /*LC_LifeClass*/,
                       POLATM.SAR_Amt, "P", 0, 0,FALSE /*LL_SpecialAcceptance*/,
                       POLCOM.Cur_Code,OUTPUT dRate, OUTPUT dComRate, OUTPUT cMsg).
   IF RETURN-VALUE <> "" OR dRate = 0 THEN DO:
       /*IF GL_DEVELOP THEN MESSAGE RETURN-VALUE.*/
       RETURN (RETURN-VALUE + " - " + cMsg).
   END.

   IF ALPINSCVR.Cover = {&ACC_CVR_CODE} OR ALPINSCVR.Cover = {&WAR_CVR_CODE} THEN DO:
      IF Lcvridx = 1 THEN ASSIGN dRate = dRate + ALPINSCVR.CvrSubr.
   END.
   ELSE ASSIGN dRate    = dRate * (1 + (ALPINSCVR.CvrSubr / 100))
               dRate    = dRate + (IF SMAALP.Pol_year > ALPINSCVR.Add_Subryr THEN 0 ELSE ALPINSCVR.Add_Subr).

   ASSIGN dRate    = ROUND(dRate,3)
          Pd_RIprm = round(POLATM.SAR_Amt * dRate / 1000,2)
          Pd_RIcom = dComRate.
END.
RETURN "".
END PROCEDURE.

PROCEDURE COMPUT_TRMPLIN:
    ASSIGN  T-TrmpData.Anl_Premium = T-CMPDATA.Anl_Premium.
    RUN INSUR\prod\alp\Compute_T3.p.
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    RETURN "".
END PROCEDURE.
