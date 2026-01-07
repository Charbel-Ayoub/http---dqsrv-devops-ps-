/* 
    Eval_Comput.p Prepare Temp File to process compute 
*/

{INSUR\PROD\ALP\KYNCVRS.I}
{INSUR\PROD\ALP\ALPCMPTMP.I "NEW"}
{INSUR\PROD\ALPSTR.I "NEW" "SHARED"}
/*{INSUR\PROD\ALP\ALPTCH.I "NEW"}*/
{INSUR\PROD\ALP\ALPTCH.I}
{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}
{INCL\GetProg.i}



DEF PARAMETER BUFFER POLCOM FOR POLCOM.

DEF VAR LI              AS INT  NO-UNDO.
DEF VAR LC_COMPUTCODE   AS CHAR NO-UNDO.
DEF VAR LC_VARNAME      AS CHAR NO-UNDO.
DEF VAR LC_WORK         AS CHAR NO-UNDO.
DEF VAR Lc_FleetMain    AS CHAR NO-UNDO.
DEF VAR Li_FleetStrNo   AS INT NO-UNDO.

DEF VAR LC_ComRates     LIKE SMAALP.ComRates NO-UNDO.
DEF VAR LI_ComEntry     LIKE SMAALP.ComEntry NO-UNDO.

DEF VAR i       AS INT NO-UNDO.
DEF VAR LI_Time AS INT NO-UNDO.

ASSIGN LI_TIME = TIME.

FIND SMAALP WHERE SMAALP.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SMAALP THEN RETURN "2 - SMAALP Record Not Found".

RUN CREATE_CMPDATA.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RUN CMP_COMPUT.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

/*RUN CREATE_TECHNICAL.
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.*/

RETURN "".

PROCEDURE CREATE_CMPDATA:
    DEF VAR Lret    AS CHAR NO-UNDO.
    
    DO TRANSACTION:
        CREATE  T-CMPDATA.
        ASSIGN  T-CMPDATA.Pol_SerNo     = POLCOM.Pol_SerNo
                T-CMPDATA.Product       = POLCOM.Product
                T-CMPDATA.Str_No        = POLCOM.Str_No
                T-CMPDATA.CMP_OPT       = ""
                T-CMPDATA.Cur_Code      = POLCOM.Cur_Code
                T-CMPDATA.Pay_Frq       = POLCOM.Pay_Frq
                T-CMPDATA.Pay_Mode      = POLCOM.Pay_Mode
                T-CMPDATA.Frq_Premium   = POLCOM.NET_FRQ
                T-CMPDATA.Anl_Premium   = POLCOM.Anl_Premium
                /*T-CMPDATA.Cmp_Cntrl     = "N"*/ .
        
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
                T-CMPDATA.ManagFees     = 0 
                T-CMPDATA.AgeCompMthod  = SMAALP.AgeCompMthod
                T-CMPDATA.PayPrd        = SMAALP.PayPrd
                T-CMPDATA.CntrPrd       = SMAALP.CntrPrd
                T-CMPDATA.SAR_Type      = SMAALP.SAR_Type 
                LC_ComRates             = SMAALP.ComRates
                LI_ComEntry             = SMAALP.ComEntry.

        ASSIGN  T-CMPDATA.CvrA_Decreasing = SMAALP.CvrA_Decreasing
                T-CMPDATA.min_rate_dth    = 0
                T-CMPDATA.min_rate_PTD    = 0
                T-CMPDATA.RSRV_DTH        = 0
                T-CMPDATA.RSRV_PTD        = 0
                T-CMPDATA.RSRV_ACC        = 0
                T-CMPDATA.RSRV_WAR        = 0
                T-CMPDATA.Acc_PCT         = 0
                T-CMPDATA.WAR_PCT         = 0.

        ASSIGN LI = 0.
        FOR EACH ALPINS WHERE ALPINS.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
            ASSIGN LI = 1.
            IF ALPINS.PIN <> POLCOM.INSPIN THEN ASSIGN LI = 2.
            ASSIGN  T-CMPDATA.InsPin[LI] = ALPINS.Pin 
                    T-CMPDATA.InsAge[LI] = ALPINS.InsAge
                    T-CMPDATA.Gender[LI] = ALPINS.Gender
                    T-CMPDATA.Trmage[LI] = ALPINS.Trmage.
        
        /*  Get Death Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&DEATH_CVR_CODE} NO-LOCK NO-ERROR.
            IF AVAILABLE ALPINSCVR THEN DO:
               ASSIGN  T-CMPDATA.dth_cvr[LI]    = ALPINSCVR.CVROPTION
                       T-CMPDATA.DthSubr[LI]    = ALPINSCVR.CvrSubr
                       T-CMPDATA.AddSubr[LI]    = ALPINSCVR.Add_Subr
                       T-CMPDATA.AddSubryr[LI]  = ALPINSCVR.Add_Subryr.
            END.
        
        /*  Get PTD Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&PTD_CVR_CODE} NO-LOCK NO-ERROR.
            IF AVAILABLE ALPINSCVR THEN DO:
               ASSIGN  T-CMPDATA.ptd_cvr[LI]    = ALPINSCVR.CVROPTION
                       T-CMPDATA.ptdSubr[LI]    = ALPINSCVR.CvrSubr.
            END.
                   
        /*  Get Accident Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&ACC_CVR_CODE} NO-LOCK NO-ERROR.
            IF AVAILABLE ALPINSCVR THEN DO:
               ASSIGN  T-CMPDATA.Acc_cvr[LI]    = ALPINSCVR.CVROPTION
                       T-CMPDATA.AccSubr[LI]    = ALPINSCVR.CvrSubr
                       T-CMPDATA.Acc_PCT[LI]    = SMAALP.Acc_pct
                       T-CMPDATA.AccRate[LI]    = SMAALP.ACC_RATE /*ALPINSCVR.CvrRate*/.
            END.
        
        /*  Get War Cover per Insured */
            FIND ALPINSCVR WHERE ALPINSCVR.Pol_SerNo = ALPINS.Pol_SerNo AND
                                 ALPINSCVR.PIN       = ALPINS.PIN AND
                                 ALPINSCVR.Cover     = {&WAR_CVR_CODE} NO-LOCK NO-ERROR.
            IF AVAILABLE ALPINSCVR THEN DO:
               ASSIGN  T-CMPDATA.War_cvr[LI]    = ALPINSCVR.CVROPTION
                       T-CMPDATA.WarSubr[LI]    = ALPINSCVR.CvrSubr
                       T-CMPDATA.War_PCT[LI]    = SMAALP.War_pct
                       T-CMPDATA.WarRate[LI]    = SMAALP.WAR_RATE /* ALPINSCVR.CvrRate*/.
            END.
        END.
        IF LI = 0 THEN RETURN "3 - ALPINS Record Not Found".
        
        FOR EACH ALPDPND WHERE ALPDPND.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
            CREATE T-CMPDPND.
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
    IF RETURN-VALUE <> "" THEN DO:        
        RETURN RETURN-VALUE.
    END.
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    IF NOT AVAIL T-STRALP THEN DO:
       CREATE T-STRALP.
    END.
    /**/
    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"ComputationCode",POLCOM.CUR_CODE,OUTPUT Lc_computcode).
    IF RETURN-VALUE <> "" THEN DO:        
        RETURN RETURN-VALUE.
    END.
    ASSIGN T-STRALP.ComputationCode = Lc_computcode.  

    ASSIGN LC_VARNAME = "".
    IF T-CMPDATA.Pay_Frq = "M" THEN ASSIGN LC_VARNAME = "FrqChargesMonthly".
    IF T-CMPDATA.Pay_Frq = "Q" THEN ASSIGN LC_VARNAME = "FrqChargesQuarterly".
    IF T-CMPDATA.Pay_Frq = "H" THEN ASSIGN LC_VARNAME = "FrqChargesHalfYearly".
    IF LC_VARNAME <> "" THEN DO:
       RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,LC_VARNAME,POLCOM.CUR_CODE,OUTPUT LC_WORK).
       IF RETURN-VALUE <> "" THEN DO:           
           RETURN RETURN-VALUE.
       END.
       ASSIGN T-STRALP.FrqChargesMonthly    = LC_WORK
              T-STRALP.FrqChargesQuarterly  = LC_WORK
              T-STRALP.FrqChargesHalfYearly = LC_WORK.
    END.
                                                                  
    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"TchRate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.TchRate = DECIMAL(LC_WORK).                   

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"Proj1Rate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.Proj1Rate = DECIMAL(LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"Proj2Rate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.Proj2Rate = DECIMAL(LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"DiscRate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.DiscRate = DECIMAL(LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"MaxTermAge",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.MaxTermAge = INTEGER(LC_WORK).                  

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"PrefixCode",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.PrefixCode = LC_WORK.                               

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CoverBMaxTermAge",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CoverBMaxTermAge = INTEGER(LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CoverCMaxTermAge",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CoverCMaxTermAge = INTEGER(LC_WORK).             

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"AcqIrregularRates",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.AcqIrregularRates = DECIMAL(LC_WORK).       

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CvrBExeedTrm",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CvrBExeedTrm = (LC_WORK = "YES").

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CvrCStartCvrB",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CvrCStartCvrB = (LC_WORK = "YES").

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CollectFee",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CollectFee = (LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"AddCollecFees",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.AddCollecFees = (LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"AdmnFee",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.AdmnFee = (LC_WORK).                            

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"BreakevenRatio",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.BreakevenRatio = (LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"AllocCostRate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.AllocCostRate = DECIMAL(LC_WORK).                

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"MgtFeeMaxAlloc",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.MgtFeeMaxAlloc = DECIMAL(LC_WORK).

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"QxDxRateTbl",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.QxDxRateTbl = (LC_WORK).                          

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CILLCoverCode",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CILLCoverCode = (LC_WORK).

    /*RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"PTDRatesTbl",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.PTDRatesTbl = (LC_WORK).*/

    /*RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"CILRatesTbl",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.CILRatesTbl = (LC_WORK).                           */

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"MedimLoading",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.MedimLoading = (LC_WORK = "YES").

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"DeathLoadingRate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.DeathLoadingRate = DECIMAL(LC_WORK).               

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"PTDLoadingRate",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.PTDLoadingRate = DECIMAL(LC_WORK).                 

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"DisabilityMaxTermAge",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.     
    ASSIGN T-STRALP.DisabilityMaxTermAge = INTEGER(LC_WORK).        

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"AccMaxTermAge",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.AccdMaxTermAge = INTEGER(LC_WORK).              

    RUN INSUR\PROD\ALPGETSTR.P(Lc_FleetMain,Li_FleetStrNo,"WarMaxTermAge",POLCOM.CUR_CODE,OUTPUT LC_WORK).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN T-STRALP.WarMaxTermAge = INTEGER(LC_WORK).
                                                                        
    RETURN "".                                                          
END PROCEDURE.

PROCEDURE CMP_COMPUT:
    DEF VAR LC_RETURN AS CHAR NO-UNDO.

    RUN TO_COMPUT("9").  
    LC_RETURN = RETURN-VALUE.

    RETURN LC_RETURN.
 
END PROCEDURE.

PROCEDURE TO_COMPUT:
    DEFINE INPUT PARAMETER Pc_opt AS CHAR NO-UNDO.
    
    DEF VAR Lret            AS CHAR NO-UNDO.
    
    ASSIGN Lret = "". 
    FIND FIRST T-STRALP NO-LOCK NO-ERROR.
    
    CASE LC_COMPUTCODE: 
         WHEN {&RETIR_MENT} THEN DO:                          
             RUN VALUE(GetProgram("INSUR\prod\alp\Compute_C1.p",GL_DEVELOP)) (Pc_opt,OUTPUT Lret).
             IF Lret <> "" THEN ASSIGN Lret = "4 - " + Lret.
             IF RETURN-VALUE <> "" THEN ASSIGN Lret = "5 - Error In Computation Process: " + RETURN-VALUE.
         END.
         WHEN {&WAIVER_PRM} THEN DO:             
             RUN VALUE(GetProgram("INSUR\prod\alp\Compute_C1.p",GL_DEVELOP)) (Pc_opt,OUTPUT Lret).
             IF Lret <> "" THEN ASSIGN Lret = "4 - " + Lret.
             IF RETURN-VALUE <> "" THEN ASSIGN Lret = "4 - Error In Computation Process: " + RETURN-VALUE.
         END.
         OTHERWISE DO:
              ASSIGN Lret = "4 - Computation Code not implemented yet".
         END.
    END CASE.
    
    RETURN Lret.
END PROCEDURE.

