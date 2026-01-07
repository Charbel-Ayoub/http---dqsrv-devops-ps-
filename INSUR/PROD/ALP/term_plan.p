/* 
      Compute formula T1 as classic Level Term plans 
      
*/

DEFINE INPUT  PARAMETER Poldver         AS DEC  NO-UNDO.
DEFINE INPUT  PARAMETER Pinsno          AS INT  NO-UNDO.

{incl\sysvar.I}
{INSUR\PROD\ALP\ALPCMPTMP.I}
{INSUR\PROD\ALP\ALPTCH.I}
{INSUR\PROD\ALPSTR.I "SHARED"}

DEF VAR aQx         AS DEC     NO-UNDO EXTENT 120.
DEF VAR aDx         AS DEC     NO-UNDO EXTENT 120.
DEF VAR Dn          AS DEC     NO-UNDO EXTENT 120.
DEF VAR Bv          AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBeg      AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResEnd      AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegD     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegP     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegA     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegW     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR nt          AS DEC     NO-UNDO .
DEF VAR na          AS DEC     NO-UNDO .
DEF VAR nw          AS DEC     NO-UNDO .
DEF VAR ti          AS DEC     NO-UNDO .
DEF VAR di          AS DEC     NO-UNDO .
DEF VAR Wo          AS DEC     NO-UNDO .
DEF VAR Wb          AS DEC     NO-UNDO .
DEF VAR Wl          AS DEC     NO-UNDO .
DEF VAR SPD         AS DEC     NO-UNDO .
DEF VAR SPP         AS DEC     NO-UNDO .
DEF VAR SPA         AS DEC     NO-UNDO .
DEF VAR SPSum       AS DEC     NO-UNDO .
DEF VAR DnSum       AS DEC     NO-UNDO .
DEF VAR Wd          AS DEC     NO-UNDO .
DEF VAR i           AS DEC     NO-UNDO .
DEF VAR j           AS DEC     NO-UNDO .
DEF VAR k           AS DEC     NO-UNDO .
DEF VAR cFile       AS CHAR    NO-UNDO .
DEF VAR lLoop       AS LOG     NO-UNDO .
DEF VAR V0          AS DEC     NO-UNDO .
DEF VAR V1          AS DEC     NO-UNDO .          
DEF VAR V2          AS DEC     NO-UNDO .
DEF VAR xA          AS DEC     NO-UNDO .
DEF VAR Px          AS DEC     NO-UNDO .
DEF VAR Rx          AS DEC     NO-UNDO .
DEF VAR V           AS DEC     NO-UNDO .
DEF VAR VP          AS DEC     NO-UNDO .
DEF VAR Px_1        AS DEC     NO-UNDO .
DEF VAR Rx_1        AS DEC     NO-UNDO .
DEF VAR mt          AS INT     NO-UNDO .
DEF VAR ma          AS INT     NO-UNDO .
DEF VAR mw          AS INT     NO-UNDO .
DEF VAR LI          AS INT     NO-UNDO .
DEF VAR t           AS INT     NO-UNDO .
DEF VAR tt          AS int     NO-UNDO .
DEF VAR Af          AS DEC     NO-UNDO .
DEF VAR MLD         AS DEC     NO-UNDO .
DEF VAR MLP         AS DEC     NO-UNDO .
DEF VAR Af0         AS DEC     NO-UNDO .
DEF VAR APT         AS DEC     NO-UNDO .
DEF VAR wrnd_up     AS DEC     NO-UNDO .
DEF VAR TAPD        AS DEC     NO-UNDO .
DEF VAR TAPM        AS DEC     NO-UNDO .
DEF VAR TAPP        AS DEC     NO-UNDO .
DEF VAR TAPA        AS DEC     NO-UNDO .
DEF VAR TAPW        AS DEC     NO-UNDO .
DEF VAR TAF         AS DEC     NO-UNDO .
DEF VAR TRSK        AS DEC     NO-UNDO .
DEF VAR CAloc       AS DEC     NO-UNDO .
DEF VAR TAloc       AS DEC     NO-UNDO .
DEF VAR TEAloc      AS DEC     NO-UNDO .
DEF VAR SARt        AS DEC     NO-UNDO .
DEF VAR RSKt        AS DEC     NO-UNDO .
DEF VAR Aloc        AS DEC     NO-UNDO .
DEF VAR nResult     AS DEC     NO-UNDO .
DEF VAR nDiff       AS DEC     NO-UNDO .
DEF VAR ResEndPY    AS DEC     NO-UNDO .
DEF VAR Wv1         AS DEC     NO-UNDO .
DEF VAR LD_WORK     AS DEC     NO-UNDO .

DEF VAR Pc_ret          AS CHAR NO-UNDO.
DEF VAR Pl_table        AS CHAR NO-UNDO.
DEF VAR Cur_code        AS CHAR NO-UNDO.
DEF VAR TO_OUTPUT_PARAM AS CHAR NO-UNDO.
DEF VAR nMR             AS DEC     NO-UNDO .  
DEF VAR DC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR PC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR AC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR WC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR APm             AS DEC     NO-UNDO .  
DEF VAR APD             AS DEC     NO-UNDO .  
DEF VAR APP             AS DEC     NO-UNDO .  
DEF VAR APA             AS DEC     NO-UNDO .  
DEF VAR APW             AS DEC     NO-UNDO .  
DEF VAR RPD             AS DEC     NO-UNDO .  
DEF VAR RPP             AS DEC     NO-UNDO .  
DEF VAR RPA             AS DEC     NO-UNDO .  
DEF VAR RPW             AS DEC     NO-UNDO .  
DEF VAR SPW             AS DEC     NO-UNDO .  
DEF VAR Wr              AS DEC     NO-UNDO .  
DEF VAR Wrd             AS DEC     NO-UNDO .  
DEF VAR Wrp             AS DEC     NO-UNDO .  
DEF VAR Wra             AS DEC     NO-UNDO .  
DEF VAR Wrw             AS DEC     NO-UNDO .  
DEF VAR Wrvp            AS DEC     NO-UNDO .  
DEF VAR vr              AS DEC     NO-UNDO .  
DEF VAR n               AS DEC     NO-UNDO .  
DEF VAR m               AS DEC     NO-UNDO .  
DEF VAR Wdthrsrv        AS DEC     NO-UNDO .  
DEF VAR Wptdrsrv        AS DEC     NO-UNDO .  
DEF VAR Waccrsrv        AS DEC     NO-UNDO .  
DEF VAR Wwarrsrv        AS DEC     NO-UNDO .  
DEF VAR Wminprem        AS DEC     NO-UNDO .  
DEF VAR Wwarate         AS DEC     NO-UNDO .  
DEF VAR Waccrat         AS DEC     NO-UNDO .  
DEF VAR Wimdth_rat      AS DEC     NO-UNDO .  
DEF VAR Wimptd_rat      AS DEC     NO-UNDO .  
DEF VAR Wiptd_rat       AS DEC     NO-UNDO .  
DEF VAR Tgetminprm      AS DEC     NO-UNDO .  
DEF VAR Woldver         AS DEC     NO-UNDO . 

DEF VAR Linsno          AS INT     NO-UNDO.

ASSIGN Linsno = (IF Pinsno < 1 OR Pinsno > 2 THEN 1 ELSE Pinsno).

for each t-tchtbl:
    delete t-tchtbl.
end.

FIND FIRST T-CMPDATA NO-LOCK NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

/*
if (TI_INSURANCE_PERIOD + TI_POLICY_YEAR) < ZTRM_MDTH_YR THEN DO:

   Tgetminprm           = ACLONE(TI_INPUT_PARAM)
   TI_INSURED_AGE       = TI_INSURED_AGE - TI_POLICY_YEAR  /* T-CMPDATA.InsAge -  */
   TI_POLICY_YEAR       = 0
   TI_MIN_PREMIUM       = 0  
   TI_INSURANCE_PERIOD  = ZTRM_MDTH_YR /*T-CMPDATA.CntrPrd*/
   TI_PAYMENT_PERIOD    = ZTRM_MDTH_YR /*T-CMPDATA.CntrPrd*/
   TI_RSRV_EPY_DTH      = 0
   TI_RSRV_EPY_PTD      = 0
   TI_RSRV_EPY_ACC      = 0
   TI_RSRV_EPY_WAR      = 0
   TO_OUTPUT_PARAM      = Computerm(FALSE,TI_INPUT_PARAM,FALSE)
   K                    = TO_DEATH_RATE
   TI_INPUT_PARAM       = ACLONE(Tgetminprm)
   TI_MDTH_RAT          = MAX(TI_MDTH_RAT,K)
   TO_OUTPUT_PARAM      = {}
end.
*/

ASSIGN Woldver  = Poldver.
       
ASSIGN aQx       = -1
       aDx       = -1
       Waccrat   = T-CMPDATA.AccRate[Linsno]
       Wwarate   = T-CMPDATA.WarRate[Linsno]
       Wiptd_rat = T-STRALP.PtdDthRate.

/** ......... SNA ONLY **/
ASSIGN /*Wb = (100 - (ZCollect_fee_Per + ZAdm_fee_Yrs_2)) / 100*/
       Wb = (100 - (                  25               )) / 100
       /*Wiptd_rat  = Wiptd_rat * ( 1 + (((TI_SUBST_RAT_PTD - TI_SUBST_RAT_DTH) * Wb) / 100))*/
       Wiptd_rat  = Wiptd_rat * ( 1 + (((                   0                 ) * Wb) / 100))
       Wwarate = ROUND(Wwarate * Wb,2)
       Waccrat = ROUND(Waccrat * Wb,2).
/*.............SPECIAL SNA AND FEES = 20% */


ASSIGN  Wimdth_rat  = T-STRALP.MinDthRatePerMil.

IF T-CMPDATA.Cntrprd > t-stralp.deducepolicyprd THEN DO:
   run insur\GetCorrespRate.p(t-cmpdata.CvrA_amt,T-STRALP.DeduceCapLimit,4, output ld_work).
   If Return-value <> "" then assign ld_work = 0.
   ASSIGN Wimdth_rat = max((Wimdth_rat - Ld_work),0).
END.

ASSIGN  Wimdth_rat  = MAX(Wimdth_rat, T-CMPDATA.min_rate_dth)
        Wimptd_rat  = MAX(T-STRALP.MinPTDRatePerMil, T-CMPDATA.min_rate_ptd)
        Wdthrsrv    = T-CMPDATA.RSRV_DTH
        Wptdrsrv    = T-CMPDATA.RSRV_PTD
        Waccrsrv    = T-CMPDATA.RSRV_ACC
        Wwarrsrv    = T-CMPDATA.RSRV_WAR
        Wminprem    = 0.

RUN CmpMinPrm(T-CMPDATA.Pay_Frq,OUTPUT Wminprem).

ASSIGN Af0 = 0
       wrnd_up = 0.49
       di = T-STRALP.DiscRate / 100                   /* Discount  Rate*/  /*T-STRALP.DiscRate*/
       ti = T-STRALP.TchRate  / 100                   /* Technical Rate*/ /* T-STRALP.TchRate */
       vr = 1.

IF T-CMPDATA.CvrA_var > 0 THEN DO:
   ASSIGN vr = 1 + (T-CMPDATA.CvrA_var / 100).        /* Variation Rate of capital */ /* T-CMPDATA.CvrA_var*/
END.
ASSIGN vp = 1 + (T-CMPDATA.VarRate / 100).            /* Variation Rate premium */ /* T-CMPDATA.Frst_Premium / T-CMPDATA.Frq_Premium */


/****************** FORCE PREMIUM VARIATION TO 0 AND
     ************** CAPITAL VARIATION TO 0 IF NOT MORTGAGE */

vp = 1.
IF NOT T-CMPDATA.CvrA_Decreasing  THEN vr = 1. /* CvrA_Decreasing */

ASSIGN SPD = 0 
       SPP = 0 
       SPA = 0 
       SPW = 0 
       SPSum = 0
       DnSum = 0
       V0 = (IF t-stralp.CoverADisc = "E" THEN 1 ELSE ( IF t-stralp.CoverADisc = "M"  THEN 0.5 ELSE 0))
       V1 = 1 / EXP(( 1 + di),V0).


ASSIGN xA = T-CMPDATA.InsAge[Linsno]                                            /* Insured's Age*/
       xA = MAX(T-CMPDATA.InsAge[1],T-CMPDATA.InsAge[2])                        /* Insured's Age & JOINT LIFE AGE*/
       n = T-CMPDATA.CntrPrd                                                    /* Insurance Period*/
       m = T-CMPDATA.PayPrd                                                     /* Payment Period */
       Wo = T-STRALP.LoadingFactor - (T-STRALP.LoadingFactorDeducAge * (xA - T-CMPDATA.Pol_year)) - (T-STRALP.LoadingFactorDeducTrm * (n + T-CMPDATA.Pol_year))     /* Admin. Loading*/
       Wo = min(Wo, (IF T-STRALP.MaxLoadingFactor > 0 THEN T-STRALP.MaxLoadingFactor ELSE Wo))   /* Maximum*/
       Wo = max(Wo, T-STRALP.MinLoadingFactor)                                                   /* Minimum*/
       Wo = 1 + Wo
       Wl = T-STRALP.AddLoading / 1000
       Wb = 1.                                           /* 1 + ((ZAdm_fee_Yrs_2+ZCollect_fee_Per)/100)*/

ASSIGN xA = T-CMPDATA.InsAge[Linsno].                                         /* Insured's Age*/

DO t = 1 TO n:
   RUN qx_rates ( Linsno,t,OUTPUT aQX[t], OUTPUT aDX[t]).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   ASSIGN AQX[T] = AQX[T] / 1000
          ADX[T] = ADX[T] / 1000.
END.

/*............. */

ASSIGN dc = t-cmpdata.CvrA_amt.                             /* Assured Capitals*/.
IF T-CMPDATA.CvrA_Decreasing AND vr >= 1 THEN DO:
    do t = 2 to n:
       ASSIGN  DC[t] = round((DC[1] * ( 1 - (1 / exp(vr,(n - t + 1 )))) / ( 1 - ( 1 / exp(vr,n) ))) + Wrnd_up,0).
    END.
END.
ELSE IF T-CMPDATA.CvrA_Decreasing AND vr = 1 THEN DO:
    do t = 2 to n:
       ASSIGN  DC[t] = round((DC[1] * ( 1 - ((t - 1) / n))) + Wrnd_up,0).
    END.
END.
ELSE IF NOT T-CMPDATA.CvrA_Decreasing AND vr > 1 THEN DO:
    Do t = 2 to n:
        DC[t] = round(( DC[1] * EXP(vr,(t - 1))) + Wrnd_up,0).
    END.
END.


ASSIGN pc = 0
       Ac = 0
       Wc = 0. 

nt = MAX(MIN(n,t-stralp.DisabilityMaxTermAge - xA),0).             /* PTD Assured Capitals*/
DO t = 1 to nt:
   ASSIGN PC[t] = DC[t] * T-CMPDATA.PTD_Pct_DTH / 100.
END.

                                   
na = MAX(MIN(n,t-stralp.AccdMaxTermAge - xA),0).           /* ACCIDENT Assured Capitals*/
do t = 1 to na:
   ASSIGN AC[t] = DC[t] * T-CMPDATA.Acc_PCT[linsno] / 100.
END.

nw = MAX(MIN(n,t-stralp.WarMaxTermAge - xA),0).                /* WAR Assured Capitals*/
DO t = 1 to nw:
   ASSIGN WC[t] = DC[t] * T-CMPDATA.WAR_PCT[linsno] / 100
          WC[t] = MIN(WC[t],T-CMPDATA.War_max).
END.
/*...................*/
Do t = 1 to n :                 /* Year of Insurance */
  ASSIGN j    = xA + t - 1                  /* Current Age */
         Px   = ( 1 - aQx[t])
         Rx   = (if t = 1 THEN 1 ELSE (Rx_1 * Px_1))
         V    = exp(vp,(t - 1))                         /* Premium Variation*/
         V2   = 1 / EXP(( 1 + di),(t - 1)).           /* Discount Factor 2  */
   
   ASSIGN Wb = 0
          Li = (t + T-CMPDATA.Pol_year - 1).
   run insur\computerate.p(Li,100,T-STRALP.AdmnFee,2, output ld_work).
   If RETURN-VALUE <> "" then assign ld_work = 0.
   ASSIGN Wb = Wb + ld_work
          Li = j.
   run insur\computerate.p(Li,100,T-STRALP.CollectFee,2, output ld_work).
   If RETURN-VALUE <> "" then assign ld_work = 0.
   ASSIGN Wb = Wb + ld_work
          Li = T-CMPDATA.AcqEntry + t - 1.
   run insur\computeAcr.p(Li,100,100,T-CMPDATA.AcqRates,2, output ld_work).
   If Return-value <> "" then return "Invalid Acquisition Structure in Acquisition year: " + STRING(Li,">>9") + " " + Return-value.
   ASSIGN Wb = Wb + ld_work
          Wb = Wb / 100.

   ASSIGN DnSum = DnSum + (Rx * V2 * V * (1 - Wb))
          Dn[t] = DnSum
          Bv[t] = Wb
          SPSum = DC[t] * ((aQx[t] * V1 * Wo) + Wl) * Rx * V2
          SPD   = SPD + SPSum
          SPSum = PC[t] * aDx[t] * V1 * Rx * V2
          SPP   = SPP + SPSum
          SPSum = AC[t] * (Waccrat / 1000) * Rx * V2
          SPA   = SPA + SPSum
          SPSum = WC[t] * (Wwarate / 1000) * Rx * V2
          SPW   = SPW + SPSum.
   
   ASSIGN Px_1 = Px
          Rx_1 = Rx.
END.
MESSAGE SPD SKIP SPP SKIP SPA SKIP SPW.
ASSIGN SPD = SPD - (Wdthrsrv * Wo)
      SPP = SPP - Wptdrsrv
      SPA = SPA - Waccrsrv
      SPW = SPW - Wwarrsrv.
MESSAGE SPD SKIP SPP SKIP SPA SKIP SPW.

/*.......................*/
/*  Compute APm(t): */

ASSIGN  mt      = 0 
        ma      = 0 
        mw      = 0
        APm     = 0
        APD     = 0 
        APP     = 0 
        APA     = 0 
        APW     = 0
        MLD     = 0 
        MLP     = 0 
        ResBeg  = 0
        ResEnd  = 0
        ResBegD = 0
        ResBegP = 0
        ResBegA = 0
        ResBegW = 0.

DO  t = max(m,1) to 1 BY -1:         /* Year of Insurance*/
   ASSIGN mt = max(min(nt,t),1)
          ma = max(min(na,t),1)
          mw = max(min(nw,t),1)
          APD = SPD / Dn[t]
          MLD = 1
          APP = SPP / Dn[mt]
          MLP = 1
          APA = SPA / Dn[ma] 
          APW = SPW / Dn[mw]
          APm = APD + APP + APA + APW.

   if t > m THEN ASSIGN APm = 0
                        APD = 0
                        APP = 0
                        APA = 0
                        APW = 0.
   lLoop = FALSE.
   DO tt = 1 to n:
      ASSIGN APt = 0
             Af  = 0
             j   = xA + tt - 1                            /* Current Age*/
             k   = j.                                 /* Age for Qx */

/*........................... Death ............................*/
       if tt <= t THEN ASSIGN APt = APD * EXP(vp,(tt - 1))
                              Af  = (APt * (1 - (((1 - Bv[tt]) / Wo) / MLD))) + (DC[t] * Wl / Wo) 
                              Af0 = (IF tt = 1 THEN Af ELSE Af0).
       ASSIGN Wv1 = V1.
       if t > m THEN ASSIGN APt = 0
                            Af  = 0.
    
       ASSIGN ResEndPY = ( IF tt = 1 THEN Wdthrsrv else (ResBegD[tt - 1] * (1 + ti))).
       ASSIGN ResBegD[tt] = (ResEndPY + APt - Af - (DC[tt] * aQx[tt] * Wv1 ) ) * (1 / (1 - aQx[tt])).
/*........................... PTD......................................*/
       if tt <= t THEN ASSIGN APt = APP * EXP(vp,(tt - 1))
                              Af  =(APt  * ( 1 - ( (1 - Bv[tt]) / MLP)))
                              Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
       ASSIGN Wv1 = V1.
       if tt > mt THEN ASSIGN APt = 0
                              Af  = 0.
       ASSIGN ResEndPY = (IF tt = 1 THEN Wptdrsrv ELSE (ResBegP[tt - 1] * (1 + ti))).                    
       ASSIGN ResBegP[tt] = (ResEndPY + APt - Af - (PC[tt] * aDx[tt] * Wv1 ) ) * (1 / (1 - aQx[tt])).
/*........................... ACC ...............................*/
       if tt <= t  THEN ASSIGN APt = APA * EXP(vp,(tt - 1))
                               Af  = (APt * Bv[tt])
                               Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
       if tt > ma THEN ASSIGN APt = 0
                              Af  = 0.
       ASSIGN ResEndPY = (IF tt=1 THEN Waccrsrv ELSE (ResBegA[tt - 1] * (1 + ti))).
       ASSIGN ResBegA[tt] = (ResEndPY + APt - Af - (AC[tt] * (Waccrat / 1000) ) ) * (1 / (1 - aQx[tt])).
/*........................... WAR ....................................*/
       if tt <= t THEN ASSIGN APt = APW * EXP(vp,(tt - 1))
                              Af  =(APt  * Bv[tt])
                              Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
       if tt > mw  THEN ASSIGN APt = 0
                               Af  = 0.
       ASSIGN ResEndPY = ( IF tt = 1 THEN Wwarrsrv ELSE (ResBegW[tt - 1] * (1 + ti)))
              ResBegW[tt] = (ResEndPY + APt - Af - (WC[tt] * (Wwarate / 1000) ) ) * (1 / (1 - aQx[tt]))
              ResBeg[tt]  = ResBegD[tt] + ResBegP[tt] + ResBegA[tt] + ResBegW[tt]
              ResEnd[tt]  = ResBeg[tt] * (1 + ti).

       if NOT T-STRALP.AllowNegativeRsrv AND ROUND(ResEnd[tt],6) < 0  THEN DO:
          ASSIGN lLoop = TRUE.
          leave.
       END.
   END.
   if NOT lLoop THEN leave.
END.
ASSIGN m = (IF t = 1 AND m = 0 THEN 0 ELSE t).

/*................   Proceed   ..........*/
RUN Comput_prm(1,Woldver).

ASSIGN  TAPD   = 0
        TAPP   = 0
        TAPA   = 0
        TAPW   = 0
        TAPM   = 0
        TAF    = 0
        TRSK   = 0
        TAloc  = 0 
        CAloc  = 0
        TEAloc = 0 
        TEAloc = (Wdthrsrv + Wptdrsrv + Waccrsrv + Wwarrsrv)
        TAloc  = (TEAloc / (1 + ti)).
/*
ASSIGN  TO_OUTPUT_PARAM = ARRAY(TO_OUTPUT_PARAM_NDICE).

ASSIGN  TO_RSRV_EPY_DTH = T-CMPDATA.RSRV_DTH
        TO_RSRV_EPY_PTD = T-CMPDATA.RSRV_PTD
        TO_RSRV_EPY_ACC = T-CMPDATA.RSRV_ACC
        TO_RSRV_EPY_WAR = T-CMPDATA.RSRV_WAR
        TO_PREMIUM_AMOUNT = APm
        TO_DEATH_RATE     = RPD
        TO_PTD_RATE       = RPP
        TO_ACC_RATE       = RPA
        TO_WAR_RATE       = RPW
        TO_COMPUT_OK      = TRUE 
        TO_PAYMENT_PERIOD = m
        TO_SUM_AT_RISK    = 0
        TO_TECHNICAL_FILE = cFile
        TO_RSK_PREMIUM    = 0
        TO_PTD_PREMIUM    = 0
        TO_FEE_PREMIUM    = 0
        TO_ACQ_PREMIUM    = 0
        TO_SUBADD_PREMIUM = 0
        TO_ALOC_PREMIUM   = 0
        TO_RSRV_EOY_DTH   = 0
        TO_RSRV_EOY_PTD   = 0
        TO_RSRV_EOY_ACC   = 0
        TO_RSRV_EOY_WAR   = 0
        TO_NXT_YEAR_CAP   = 0
        TO_NXT_YEAR_PRM   = 0.
*/
 ASSIGN Pc_ret = "".
 MESSAGE "INTO LAST LOOP".
 DO t = 1 to n:
    ASSIGN  APD = (IF t <= m  THEN APD ELSE 0)
            APP = (IF t <= mt THEN APP ELSE 0)
            APA = (IF t <= ma THEN APA ELSE 0)
            APW = (IF t <= mw THEN APW ELSE 0)
            Wrd = (IF t <= m  THEN Wrd ELSE 0)
            Wrp = (IF t <= mt THEN Wrp ELSE 0)
            Wra = (IF t <= ma THEN Wra ELSE 0)
            Wrw = (IF t <= mw THEN Wrw ELSE 0).

     IF t > 1 AND  vp > 1 THEN DO:
        ASSIGN APD = (APD - Wrd) * vp
               APP = (APP - Wrp) * vp
               APA = (APA - Wra) * vp
               APW = (APW - Wrw) * vp.
        RUN Comput_prm(t,Woldver).
     END.

     ASSIGN APm = APD + APP + APA + APW 
            Wr  = Wrd + Wrp + Wra + Wrw.

     ASSIGN Af  = ((APD - Wrd) * ( 1 - ( ( (1 - Bv[t]) / Wo)  / MLD ) ) ) + (DC[t] * Wl / Wo) + 
                  ((APP - Wrp) * ( 1 - (   (1 - Bv[t])        / MLP ) ) ) + 
                  ((APA - Wra) * Bv[t]) +
                  ((APW - Wrw) * Bv[t]) + Wr.

     ASSIGN Af = (IF Apm = 0 THEN 0 ELSE Af)
            SARt = max(DC[t] - (ResBeg[t] / V1 ), 0)
            RSKt = (SARt  * aQx[t] * V1) + (PC[t] * aDx[t] * V1) + (AC[t] * (Waccrat / 1000) ) + (WC[t] * (Wwarate / 1000))
            Aloc = APm - (Af + RSKt)
            TAloc  = (Taloc * (1 + ti)) + Aloc
            TEaloc = (TEaloc + Aloc) * (1 + ti).

     FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                           AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                           AND t-tchtbl.Year_Seq   = t
                           EXCLUSIVE NO-WAIT no-error.
    if not available t-tchtbl then Create  t-tchtbl.

    ASSIGN t-tchtbl.Station_No           = GC_STATION
           t-tchtbl.Tch_Option           = T-CMPDATA.CMP_OPT
           t-tchtbl.Year_Seq             = t
           t-TCHTBL.Frq_Seq              = 1
           t-TCHTBL.Age[linsno]          = T-CMPDATA.InsAge[Linsno] + t - 1
           t-TCHTBL.Allocation           = Aloc
           t-TCHTBL.Fees                 = Af
           t-TCHTBL.RiskPrem             = RSKt
           t-TCHTBL.Premium              = (IF APM = ? THEN 1 ELSE APM)
           t-TCHTBL.CumulPrm             = TAPM + APM
           t-TCHTBL.CvrA_Amt             = DC[t]
           t-TCHTBL.SumAtRiskDth[Linsno] = SARt
           t-TCHTBL.DTH_Covr[Linsno]     = (IF APD > 0 THEN "Y" ELSE "N")
           t-TCHTBL.DTH_Rate             = RPD
           t-TCHTBL.Rates_DTH[Linsno]    = RPD
                /* dth premium APD */
           t-TCHTBL.SumAtRiskPTD[Linsno] = PC[t]
           t-TCHTBL.PTD_Covr[Linsno]     = (IF APP > 0 THEN "Y" ELSE "N")
           t-TCHTBL.PTD_Rate             = RPP
           t-TCHTBL.Rates_PTD[Linsno]    = RPP
                /* PTD premium APP */
           t-TCHTBL.SumAtRiskAcc[Linsno] = AC[t]
           t-TCHTBL.ACC_Covr[Linsno]     = (IF APA > 0 THEN "Y" ELSE "N")
           t-TCHTBL.ACC_Rate             = RPA
           t-TCHTBL.Rates_ACC[Linsno]    = RPA
                /* ACC premium APA */
           t-TCHTBL.SumAtRiskWar[Linsno] = WC[t]
           t-TCHTBL.WAR_Covr[Linsno]     = (IF APW > 0 THEN "Y" ELSE "N")
           t-TCHTBL.War_Rate             = RPW
           t-TCHTBL.Rates_War[Linsno]    = RPW
                /* WAR premium APW */
           t-TCHTBL.MinCashValue         = ResEnd[t]                /* total reserve end of the year*/
           t-TCHTBL.P1_CashValue         = (ResBegD[t] * (1 + ti))  /* Death reserve end of the year*/
           t-TCHTBL.P2_CashValue         = (ResBegP[t] * (1 + ti))  /* PTD   reserve end of the year*/
           t-TCHTBL.InvP1_CashValue      = (ResBegA[t] * (1 + ti))  /* ACC   reserve end of the year*/
           t-TCHTBL.InvP2_CashValue      = (ResBegW[t] * (1 + ti))  /* WAR   reserve end of the year*/
           .
MESSAGE "YEAR: " T " IS CREATED " t-TCHTBL.Premium 
    SKIP t-tchtbl.Station_No SKIP T-tchtbl.Tch_Option t-tchtbl.Year_Seq
    SKIP t-TCHTBL.Frq_Seq.

    RELEASE T-TCHTBL.
           /*
           TCHTBL.FrqPrm
           TCHTBL.Acquisition

           TCHTBL.Age[2]
           TCHTBL.DTH_Covr[2]
           TCHTBL.PTD_Covr[2]
           TCHTBL.ACC_Covr[2]              
           TCHTBL.WAR_Covr[2]
           TCHTBL.Rates_DTH[2]  
           TCHTBL.Rates_PTD[2] 
           TCHTBL.Rates_ACC[2] 
           TCHTBL.Rates_War[2]
           TCHTBL.SumAtRiskDth[2] 
           TCHTBL.SumAtRiskPTD[2]  
           TCHTBL.SumAtRiskAcc[2] 
           TCHTBL.SumAtRiskWar[2] 

           TCHTBL.Annuity_MinCashValue 
           TCHTBL.Annuity_P1CashValue 
           TCHTBL.Annuity_P2CashValue 
           TCHTBL.Annuity_Period 
           TCHTBL.CvrB_Amt 
           TCHTBL.CvrB_Disc 
           TCHTBL.CvrB_Mth 
           TCHTBL.CvrB_Tot 
           TCHTBL.CvrC_Amt 
           TCHTBL.CvrC_Disc 
           TCHTBL.CvrC_Period 
           TCHTBL.CvrC_Tot 
           TCHTBL.CvrE_Amt 
           TCHTBL.CvrE_Period 
           TCHTBL.CvrE_TOT 
           TCHTBL.Income 
           TCHTBL.InvAmount 
           TCHTBL.InvFees 
           TCHTBL.InvMinCashValue 
           TCHTBL.WL_Min_Amt 
           TCHTBL.WL_P1_Amt 
           TCHTBL.WL_P2_Amt 
            */
     /*
     if t = 1 THEN ASSIGN TO_PREMIUM_AMOUNT = APm
                          TO_SUM_AT_RISK    = (IF t-stralp.SarEqSi THEN DC[t] ELSE SARt)
                          TO_RSK_PREMIUM    = RSKt
                          TO_FEE_PREMIUM    = Af
                          TO_ALOC_PREMIUM   = Aloc
                          
                          TO_DTH_PREMIUM    = APD
                          TO_PTD_PREMIUM    = APP
                          TO_ACC_PREMIUM    = APA
                          TO_WAR_PREMIUM    = APW
                          
                          TO_RSRV_EOY_DTH   = (ResBegD[t] * (1 + ti))
                          TO_RSRV_EOY_PTD   = (ResBegP[t] * (1 + ti))
                          TO_RSRV_EOY_ACC   = (ResBegA[t] * (1 + ti))
                          TO_RSRV_EOY_WAR   = (ResBegW[t] * (1 + ti)).
     ELSE IF t = 2 THEN   ASSIGN TO_NXT_YEAR_CAP   = DC[t]
                                 TO_NXT_YEAR_PRM   = APm.
     */
     IF NOT T-STRALP.AllowNegativeRsrv AND  t < n AND 
       (ROUND(ResBeg[t],2) < -0.01 OR ROUND(TAloc,2) < -0.01 OR 
        ROUND(ResEnd[t],2) < -0.01 OR ROUND(TEAloc,2) < -0.01) THEN do:

           ASSIGN Pc_ret = "Negative Reserve not allowed at year: " + STRING(t).
           LEAVE.
     END.

     IF t = n  AND (ROUND(ResBeg[t],2) > 0.01  OR ROUND(TAloc,2) > 0.01  OR
                    ROUND(ResEnd[t],2) > 0.01  OR ROUND(TEAloc,2) > 0.01  OR
                    ROUND(ResBeg[t],2) < -0.01 OR ROUND(TAloc,2)  < -0.01 OR
                    ROUND(ResEnd[t],2) < -0.01 OR ROUND(TEAloc,2) < -0.01) THEN DO:
        ASSIGN Pc_ret = "Negative Reserve not allowed at last year: " + STRING(t).
     END.
     ASSIGN TAPM = TAPM + APM
            TAPD = TAPD + APD
            TAPP = TAPP + APP
            TAPA = TAPA + APA
            TAPW = TAPW + APW
            TAF  = TAF  + Af
            TRSK = TRSK + RSKt
            CAloc = CAloc + Aloc.
 END.

ASSIGN nResult = TAF + TRSK + CAloc
       nDiff   = (TAPD + TAPP + TAPA + TAPW) - nResult.
IF ROUND(nDiff,2) <> 0 THEN Pc_ret = "Difference between total premiums and (risk,fees,allocation)".

Return Pc_ret.
     

PROCEDURE CmpMinPrm:
    DEFINE INPUT PARAMETER Pfrq AS CHAR NO-UNDO.
    DEFINE OUTPUT PARAMETER Pminprm AS DEC NO-UNDO.
    
    DEFINE VAR  Frqchg      As CHAR NO-UNDO.
    DEFINE VAR  Minprm      As DEC  NO-UNDO.
    DEFINE VAR  ld_work     As DEC  NO-UNDO.
    DEFINE VAR  Nfrq        As INT  NO-UNDO.
    
    ASSIGN  Minprm      = T-STRALP.MinRegularPrmYear
            Nfrq        = 1.
    
    If Pfrq = "H" Then
       ASSIGN Frqchg = T-STRALP.FrqChargesHalfYearly
              Minprm = T-STRALP.MinRegularPrmHalfYear
              Nfrq = 2.
    If Pfrq = "Q" Then
       ASSIGN Frqchg = T-STRALP.FrqChargesQuarterly
              Minprm = T-STRALP.MinRegularPrmQuarter
              Nfrq = 4.
    If Pfrq = "M" Then
       ASSIGN Frqchg = T-STRALP.FrqChargesMonthly
              Minprm = T-STRALP.MinRegularPrmMonth
              Nfrq = 12.
    
    If Nfrq <> 1 THEN DO:
       run insur\computeFees.p(100,Frqchg, 2, OUTPUT ld_work).
       If Return-value <> "" then assign ld_work = 0.
       ASSIGN ld_work = 1 + (ld_work / 100)
              Minprm  = ROUND(((Minprm * Nfrq) / ld_work), 0).
    End.

    ASSIGN Pminprm = Minprm.

    RETURN "".
End Procedure.

procedure QX_rates:
    define input  parameter Lins  as int no-undo.
    define input  parameter Lyr   as int no-undo.
    define output parameter Ldthrate as DEC no-undo.
    define output parameter Lptdrate as DEC no-undo.
    
    define var ld_dth as dec no-undo.
    define var ld_ptd as dec no-undo.
    define var ld_rat as dec no-undo.
    define var lage   as dec no-undo.

    assign ld_dth = 0
           ld_ptd = 0
           lage   = T-CMPDATA.InsAge[Lins] + Lyr - 1.
    run insur\PROD\ALP\getqxrat1.p("1",t-stralp.QxDxRateTbl,Lage,T-CMPDATA.Gender[Lins],1,OUTPUT Ld_dth).
    if return-value <> "" then return "Error in death Rates".

    if T-CMPDATA.ptd_cvr[lins] <> "" AND T-CMPDATA.ptd_cvr[lins] <> t-stralp.CILLCoverCode then do:
       run insur\PROD\ALP\getqxrat1.p("2",t-stralp.QxDxRateTbl,Lage,T-CMPDATA.Gender[Lins],1,OUTPUT Ld_PTD).
       if return-value <> "" then return "Error in PTD Rates".
    end.
    if T-CMPDATA.ptd_cvr[lins] = t-stralp.CILLCoverCode then do:
       run insur\PROD\ALP\getqxrat1.p("3",t-stralp.QxDxRateTbl,Lage,T-CMPDATA.Gender[Lins],1,OUTPUT Ld_PTD).
       if return-value <> "" then return "Error in Critical Illness Rates".
    end.
    
    if T-STRALP.MedimLoading THEN DO:
       run insur\PROD\ALP\getqxrat1.p("1",t-stralp.QxDxRateTbl,(Lage + 1),T-CMPDATA.Gender[Lins],1,OUTPUT Ld_rat).
       if return-value <> "" or ld_rat = 0 then Ld_rat = Ld_dth.
       assign ld_dth = (ld_dth + ld_rat) / 2.
    END.

    if Lage >= T-STRALP.DisabilityMaxTermAge then assign ld_ptd = 0.
    
    assign ld_dth = ld_dth * (1 + (T-STRALP.DeathLoadingRate / 100))
           ld_ptd = ld_ptd * (1 + (T-STRALP.PTDLoadingRate   / 100))
           ld_dth = ld_dth * (1 + (T-CMPDATA.DthSubr[Lins]   / 100))
           ld_ptd = ld_ptd * (1 + (T-CMPDATA.PtdSubr[Lins]   / 100))
           ld_dth = ld_dth + (if (Lyr + T-CMPDATA.Pol_year - 1) <= T-CMPDATA.AddSubryr[Lins] then T-CMPDATA.AddSubr[Lins] else 0).

    ASSIGN Ldthrate = Ld_dth
           Lptdrate = Ld_ptd.

return "".

end procedure.

procedure Comput_prm:
    DEFINE INPUT PARAMETER Pi AS INT NO-UNDO.
    DEFINE INPUT PARAMETER Pold AS LOG NO-UNDO.

    DEFINE VARIABLE Wrnd_up1 AS DEC NO-UNDO.
    DEFINE VARIABLE Wrnd_up2 AS DEC NO-UNDO.
    DEFINE VARIABLE Won_rate AS INT NO-UNDO.

    ASSIGN Won_rate = 3
           Wrd = ROUND(APD,6)
           Wrp = ROUND(APP,6)
           Wra = ROUND(APA,6)
           Wrw = ROUND(APW,6)
           Wrnd_up2 = 0.0049.
    
    IF DC[Pi] > 0 THEN ASSIGN RPD = ROUND((APD * 1000 / DC[Pi]) , 6).
    ELSE ASSIGN RPD = 0.
    IF APD > 0 AND Wimdth_rat > RPD THEN RPD = Wimdth_rat.
    IF NOT Pold THEN RPD = ROUND(RPD + Wrnd_up2,2).

    IF PC[Pi] > 0 THEN ASSIGN RPP = ROUND((APP * 1000 / PC[Pi]) , 6).
    ELSE ASSIGN RPP = 0.
    IF Wiptd_rat > 0 AND APP > 0 THEN RPP = ROUND((RPD * Wiptd_rat / 100),6).
    IF APP > 0 AND Wimptd_rat > RPP THEN RPP = Wimptd_rat.

    IF AC[PI] > 0 THEN ASSIGN RPA = ROUND((APA * 1000 / AC[Pi]) , 6).
    ELSE ASSIGN RPA = 0.
    IF WC[PI] > 0 THEN ASSIGN RPW = ROUND((APW * 1000 / WC[Pi]) , 6).
    ELSE ASSIGN RPW = 0.

    IF Won_rate = 1 THEN ASSIGN Wrnd_up2 = 0.49         
                                APD = ROUND(APD + Wrnd_up2 , 0)
                                APP = ROUND(APP + Wrnd_up2 , 0)
                                APA = ROUND(APA + Wrnd_up2 , 0)
                                APW = ROUND(APW + Wrnd_up2 , 0).
/* SNA 1*/
    ELSE IF Won_rate = 2 THEN ASSIGN Wrnd_up2 = 0.49
                                     APD      = ROUND(((RPD * DC[Pi]) / 1000) + Wrnd_up2,0)
                                     APP      = ROUND(((RPP * PC[Pi]) / 1000) , 0)
                                     APA      = ROUND(((RPA * AC[Pi]) / 1000) + Wrnd_up2,0)
                                     APW      = ROUND(((RPW * WC[Pi]) / 1000) + Wrnd_up2,0).
/* SNA 2 */
    ELSE IF Won_rate = 3 THEN DO:
            ASSIGN Wrnd_up2 = 0.0049.
            IF Pold THEN ASSIGN RPD = ROUND(RPD + Wrnd_up2,2).
            ASSIGN RPP = ROUND(RPP,2)
                   RPA = ROUND(RPA + Wrnd_up2,2)
                   RPW = ROUND(RPW + Wrnd_up2,2)
                   APD = ROUND(((RPD * DC[Pi]) / 1000),0)
                   APP = ROUND(((RPP * PC[Pi]) / 1000),0)
                   APA = ROUND(((RPA * AC[Pi]) / 1000),0)
                   APW = ROUND(((RPW * WC[Pi]) / 1000),0)
                   Wrnd_up2 = 0.
    END.

    ASSIGN APm = APD + APP + APA + APW.
    if Wminprem > APm OR (Wminprem + 1) = APm THEN ASSIGN Apm = Wminprem
                                                          APD = APm - (APP + APA + APW).

    if APm <> round(APm + Wrnd_up2,0) THEN ASSIGN APm = round(APm + Wrnd_up2,0)
                                                  APD = APm - (APP + APA + APW).

    ASSIGN  Wrd = APD - Wrd
            Wrp = APP - Wrp
            Wra = APA - Wra
            Wrw = APW - Wrw
            Wr = Wrd + Wrp + Wra + Wrw.
MESSAGE WRD SKIP APD SKIP WRP SKIP APP SKIP WRA SKIP APA SKIP WRW SKIP APW SKIP WR.   
    return "".

end procedure.
