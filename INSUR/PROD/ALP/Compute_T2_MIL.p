/* 
      Compute formula T2 as classic Level Term plans 
      
*/

DEFINE INPUT  PARAMETER Poldver         AS DEC  NO-UNDO.
DEFINE INPUT  PARAMETER Pinsno          AS INT  NO-UNDO.

{incl\sysvar.I}
{INSUR\PROD\ALP\ALPCMPTMP.I}
{INSUR\PROD\ALP\ALPTCH.I}
{INSUR\PROD\ALPSTR.I "SHARED"}

DEF VAR aQx         AS DEC     NO-UNDO EXTENT 120.
DEF VAR aDx         AS DEC     NO-UNDO EXTENT 120.
DEF VAR aQxJ        AS DEC     NO-UNDO EXTENT 120.
DEF VAR aDxJ        AS DEC     NO-UNDO EXTENT 120.
DEF VAR Dn          AS DEC     NO-UNDO EXTENT 120.
DEF VAR Bv          AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBeg      AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResEnd      AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegD     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegP     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegA     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegW     AS DEC     NO-UNDO EXTENT 120. 
DEF VAR Wddctfee    AS DEC     NO-UNDO .
DEF VAR nt          AS DEC     NO-UNDO .
DEF VAR Alow_neg    AS DEC INIT 0.10    NO-UNDO .
DEF VAR na          AS DEC     NO-UNDO .
DEF VAR na2         AS DEC     NO-UNDO .
DEF VAR nw          AS DEC     NO-UNDO .
DEF VAR ti          AS DEC     NO-UNDO .
DEF VAR di          AS DEC     NO-UNDO .
DEF VAR Wo          AS DEC     NO-UNDO .
DEF VAR Wb          AS DEC     NO-UNDO .
DEF VAR Wl          AS DEC     NO-UNDO .
DEF VAR SPD         AS DEC     NO-UNDO .
DEF VAR SPP         AS DEC     NO-UNDO .
DEF VAR SPA         AS DEC     NO-UNDO .
DEF VAR SPA2        AS DEC     NO-UNDO .
DEF VAR SPSum       AS DEC     NO-UNDO .
DEF VAR DnSum       AS DEC     NO-UNDO .
DEF VAR Wd          AS DEC     NO-UNDO .
DEF VAR i           AS INT     NO-UNDO .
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
DEF VAR ma2         AS INT     NO-UNDO .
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
DEF VAR Wfix        AS LOG     NO-UNDO.

DEF VAR Pc_ret          AS CHAR    NO-UNDO.
DEF VAR Pl_table        AS CHAR    NO-UNDO.
DEF VAR Cur_code        AS CHAR    NO-UNDO.
DEF VAR nMR             AS DEC     NO-UNDO .  
DEF VAR DC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR PC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR AC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR AC2             AS DEC     NO-UNDO EXTENT 120.   
DEF VAR WC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR APm0            AS DEC     NO-UNDO .  
DEF VAR APm             AS DEC     NO-UNDO .  
DEF VAR APD0            AS DEC     NO-UNDO .  
DEF VAR APD             AS DEC     NO-UNDO .  
DEF VAR AAPD1           AS DEC     NO-UNDO .  
DEF VAR AAPD2           AS DEC     NO-UNDO .  
DEF VAR APP             AS DEC     NO-UNDO .  
DEF VAR APA             AS DEC     NO-UNDO .  
DEF VAR APA2            AS DEC     NO-UNDO .  
DEF VAR APW             AS DEC     NO-UNDO .  
DEF VAR RPD             AS DEC     NO-UNDO .  
DEF VAR ARPD1           AS DEC     NO-UNDO .  
DEF VAR ARPD2           AS DEC     NO-UNDO .  
DEF VAR RPP             AS DEC     NO-UNDO .  
DEF VAR RPA             AS DEC     NO-UNDO .  
DEF VAR RPA2            AS DEC     NO-UNDO .  
DEF VAR RPW             AS DEC     NO-UNDO .  
DEF VAR SPW             AS DEC     NO-UNDO .  
DEF VAR Wr              AS DEC     NO-UNDO .  
DEF VAR Wrd             AS DEC     NO-UNDO .  
DEF VAR Wrp             AS DEC     NO-UNDO .  
DEF VAR Wra             AS DEC     NO-UNDO .  
DEF VAR Wra2            AS DEC     NO-UNDO .  
DEF VAR Wrw             AS DEC     NO-UNDO .  
DEF VAR Wrvp            AS DEC     NO-UNDO .  
DEF VAR vr              AS DEC     NO-UNDO .  
DEF VAR nn              AS DEC     NO-UNDO .  
DEF VAR mm              AS DEC     NO-UNDO .  
DEF VAR Wdthrsrv        AS DEC     NO-UNDO .  
DEF VAR Wptdrsrv        AS DEC     NO-UNDO .  
DEF VAR Waccrsrv        AS DEC     NO-UNDO .  
DEF VAR Wwarrsrv        AS DEC     NO-UNDO .  
DEF VAR Wminprem        AS DEC     NO-UNDO .  
DEF VAR Wdifprem        AS DEC     NO-UNDO .  
DEF VAR Wwarate         AS DEC     NO-UNDO .  
DEF VAR Wwarate1        AS DEC     NO-UNDO .  
DEF VAR Wwarate2        AS DEC     NO-UNDO .  
DEF VAR Waccrat         AS DEC     NO-UNDO .  
DEF VAR Waccrat2        AS DEC     NO-UNDO .  
DEF VAR Wimdth_rat      AS DEC     NO-UNDO .  
DEF VAR Wimptd_rat      AS DEC     NO-UNDO .  
DEF VAR Wiptd_rat       AS DEC     NO-UNDO .  
DEF VAR wpolyear        AS INT     NO-UNDO.

DEFINE TEMP-TABLE b-cmpdata LIKE t-cmpdata.

for each t-tchtbl:
    delete t-tchtbl.
end.

FIND FIRST T-CMPDATA NO-LOCK NO-ERROR.
FIND FIRST T-STRALP NO-LOCK NO-ERROR.

ASSIGN wpolyear  = max(T-CMPDATA.Pol_year - 1,0).

if (T-CMPDATA.CntrPrd + wpolyear) < t-stralp.MinDthRateYears then DO:
   CREATE b-cmpdata.
   BUFFER-COPY t-cmpdata TO b-cmpdata.

   ASSIGN T-CMPDATA.InsAge[1]      = T-CMPDATA.InsAge[1] - wpolyear
          T-CMPDATA.InsAge[2]      = max(T-CMPDATA.InsAge[2] - wpolyear,0)
          T-CMPDATA.Pol_year       = 1
          T-CMPDATA.Anl_Premium    = 0
          T-CMPDATA.CntrPrd        = t-stralp.MinDthRateYears
          T-CMPDATA.PayPrd         = t-stralp.MinDthRateYears
          T-CMPDATA.RSRV_DTH       = 0
          T-CMPDATA.RSRV_PTD       = 0
          T-CMPDATA.RSRV_ACC       = 0
          T-CMPDATA.RSRV_WAR       = 0.

   RUN insur\prod\alp\compute_t2.p(FALSE,Pinsno).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

   FIND FIRST t-tchtbl NO-LOCK NO-ERROR.
   IF AVAILABLE t-tchtbl THEN
      ASSIGN b-CMPDATA.min_rate_dth = MAX(b-CMPDATA.min_rate_dth,t-TCHTBL.DTH_Rate).
   for each t-tchtbl:
       delete t-tchtbl.
   end.
   FOR EACH t-cmpdata:
       DELETE t-cmpdata.
   END.
   CREATE t-cmpdata.
   BUFFER-COPY b-cmpdata TO t-cmpdata.

end.

ASSIGN aQx       = -1
       aQxj      = -1
       aDx       = -1
       aDxj      = -1
       Waccrat   = (T-CMPDATA.AccRate[1] + T-CMPDATA.AccSubr[1]) * (IF T-CMPDATA.acc_cvr[1] <> "" THEN 1 ELSE 0)
       Waccrat2  = (T-CMPDATA.AccRate[2] + T-CMPDATA.AccSubr[2]) * (IF T-CMPDATA.acc_cvr[2] <> "" THEN 1 ELSE 0).

ASSIGN Wwarate1  = ((T-CMPDATA.WarRate[1] + T-CMPDATA.WarSubr[1]) * (IF T-CMPDATA.WAR_cvr[1] <> "" THEN 1 ELSE 0))
       Wwarate2  = ((T-CMPDATA.WarRate[2] + T-CMPDATA.WarSubr[2]) * (IF T-CMPDATA.WAR_cvr[2] <> "" THEN 1 ELSE 0))
       Wwarate   = Wwarate1 + Wwarate2 - (Wwarate1 * Wwarate2 / 1000).

/*
       Wiptd_rat = T-STRALP.PtdDthRate.

/*IF (T-CMPDATA.DthSubr[1] + T-CMPDATA.DthSubr[2] + T-CMPDATA.ptdSubr[1] + T-CMPDATA.PTDSubr[2]) > 0 
   THEN ASSIGN Wiptd_rat = 0.*/

ASSIGN Wiptd_rat = (Wiptd_rat * (1 + (T-CMPDATA.ptdSubr[1] / 100))) / (1 + (T-CMPDATA.DthSubr[1] / 100)).
ASSIGN Wiptd_rat = (Wiptd_rat * (1 + (T-CMPDATA.ptdSubr[2] / 100))) / (1 + (T-CMPDATA.DthSubr[2] / 100)).

IF T-CMPDATA.INSAGE[2] > 0 THEN ASSIGN Wiptd_rat = 0.

*/
/* This percentage should not be used, 
   the PTD premium will be computed based on PTD tables rate */

ASSIGN Wiptd_rat = 0. 

       /*Wiptd_rat = T-STRALP.PtdDthRate.*/

ASSIGN  Wimdth_rat  = T-STRALP.MinDthRatePerMil.

IF (T-CMPDATA.Cntrprd + wpolyear) > t-stralp.deducepolicyprd THEN DO:
   run insur\GetCorrespRate.p(t-cmpdata.CvrA_amt,T-STRALP.DeduceCapLimit,4, output Wddctfee).
   If Return-value <> "" then assign Wddctfee = 0.
   ASSIGN Wimdth_rat = max((Wimdth_rat - Wddctfee),0).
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
       di = T-STRALP.DiscRate / 100                   
       ti = T-STRALP.TchRate  / 100                   
       vr = 1.

IF T-CMPDATA.CvrA_var > 0 THEN DO:
   ASSIGN vr = 1 + (T-CMPDATA.CvrA_var / 100).        
END.
ASSIGN vp = 1 + (T-CMPDATA.VarRate / 100).            


/****************** FORCE PREMIUM VARIATION TO 0 AND
     ************** CAPITAL VARIATION TO 0 IF NOT MORTGAGE */

vp = 1.
IF NOT T-CMPDATA.CvrA_Decreasing  THEN vr = 1. 

ASSIGN SPD = 0 
       SPP = 0 
       SPA = 0 
       SPW = 0 
       SPSum = 0
       DnSum = 0
       V0 = (IF t-stralp.CoverADisc = "E" THEN 1 ELSE ( IF t-stralp.CoverADisc = "M"  THEN 0.5 ELSE 0))
       V1 = 1 / EXP(( 1 + di),V0).

ASSIGN xA = T-CMPDATA.InsAge[1].                                         
DO t = 1 TO T-CMPDATA.CntrPrd:
   RUN qx_rates ( 1,t,OUTPUT aQX[t], OUTPUT aDX[t]).
   IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
   ASSIGN AQX[T] = AQX[T] / 1000
          ADX[T] = ADX[T] / 1000.
END.

IF  T-CMPDATA.InsAge[2] > 0 THEN DO:
    ASSIGN xA = T-CMPDATA.InsAge[2].                                         
    DO t = 1 TO T-CMPDATA.CntrPrd:
       RUN qx_rates ( 2,t,OUTPUT aQXJ[t], OUTPUT aDXJ[t]).
       IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
       ASSIGN AQXJ[T] = AQXJ[T] / 1000
              ADXJ[T] = ADXJ[T] / 1000.
    END.
    DO I = 1 TO T-CMPDATA.CntrPrd:
       ASSIGN J = T-CMPDATA.InsAge[1] + I - 1
              K = T-CMPDATA.InsAge[2] + I - 1.
       ASSIGN aQx[i]  = (IF j >= t-stralp.MaxTermAge THEN 0 ELSE aQx[i])
              aQxj[i] = (IF k >= t-stralp.MaxTermAge THEN 0 ELSE aQxj[i])
              aDx[i]  = (IF j >= t-stralp.DisabilityMaxTermAge THEN 0 ELSE aDx[i])
              aDxJ[i] = (IF K >= t-stralp.DisabilityMaxTermAge THEN 0 ELSE aDxJ[i]).
       ASSIGN aQX[i] = aQX[i] + aQXJ[i] - (aQX[i] * aQXJ[i])
              aDX[i] = aDX[i] + aDXJ[i] - (aDX[i] * aDXJ[i]).
    END.
END.

ASSIGN xA = MAX(T-CMPDATA.InsAge[1],T-CMPDATA.InsAge[2])                        /* Insured's Age & JOINT LIFE AGE*/
       nn = T-CMPDATA.CntrPrd                                                    /* Insurance Period*/
       mm = T-CMPDATA.PayPrd                                                     /* Payment Period */
       Wo = T-STRALP.LoadingFactor - (T-STRALP.LoadingFactorDeducAge * (xA - wpolyear)) - (T-STRALP.LoadingFactorDeducTrm * (nn + wpolyear))     /* Admin. Loading*/
       Wo = min(Wo, (IF T-STRALP.MaxLoadingFactor > 0 THEN T-STRALP.MaxLoadingFactor ELSE Wo))   /* Maximum*/
       Wo = max(Wo, T-STRALP.MinLoadingFactor)                                                   /* Minimum*/
       Wo = 1 + Wo
       Wl = T-STRALP.AddLoading / 1000
       Wb = 1.                                           

IF T-CMPDATA.InsAge[2] > 0 THEN ASSIGN xA = MIN(T-CMPDATA.InsAge[1],T-CMPDATA.InsAge[2]).

/*............. */

ASSIGN dc = t-cmpdata.CvrA_amt.                             /* Assured Capitals*/.
IF T-CMPDATA.CvrA_Decreasing AND vr >= 1 THEN DO:
    do t = 2 to nn:
       ASSIGN  DC[t] = round((DC[1] * ( 1 - (1 / exp(vr,(nn - t + 1 )))) / ( 1 - ( 1 / exp(vr,nn) ))) + Wrnd_up,0).
    END.
END.
ELSE IF T-CMPDATA.CvrA_Decreasing AND vr = 1 THEN DO:
    do t = 2 to nn:
       ASSIGN  DC[t] = round((DC[1] * ( 1 - ((t - 1) / nn))) + Wrnd_up,0).
    END.
END.
ELSE IF NOT T-CMPDATA.CvrA_Decreasing AND vr > 1 THEN DO:
    Do t = 2 to nn:
        DC[t] = round(( DC[1] * EXP(vr,(t - 1))) + Wrnd_up,0).
    END.
END.
ASSIGN Wddctfee = DC[1] * Wddctfee / 1000.

ASSIGN pc  = 0
       Ac  = 0
       Ac2 = 0
       Wc  = 0. 

nt = MAX(MIN(nn,t-stralp.DisabilityMaxTermAge - xA),0).             /* PTD Assured Capitals*/

DO t = 1 to nt:
   ASSIGN PC[t] = DC[t] * T-CMPDATA.PTD_Pct_DTH / 100.
END.

na = MAX(MIN(nn,t-stralp.AccdMaxTermAge - T-CMPDATA.InsAge[1]),0).           /* ACCIDENT Assured Capitals*/
IF  Waccrat > 0 THEN DO:
    do t = 1 to na:
       ASSIGN AC[t] = DC[t] * T-CMPDATA.Acc_PCT[1] / 100.
    END.
END.

na2 = MAX(MIN(nn,t-stralp.AccdMaxTermAge - T-CMPDATA.InsAge[2]),0).           /* ACCIDENT Assured Capitals*/
IF  Waccrat2 > 0 AND T-CMPDATA.InsAge[2] > 0 THEN DO:
    do t = 1 to na2:
       ASSIGN AC2[t] = DC[t] * T-CMPDATA.Acc_PCT[2] / 100.
    END.
END.

nw = MAX(MIN(nn,t-stralp.WarMaxTermAge - xA),0).                /* WAR Assured Capitals*/
ld_work = MAX(T-CMPDATA.WAR_PCT[1],T-CMPDATA.WAR_PCT[2]).
DO t = 1 to nw:
   ASSIGN WC[t] = DC[t] * ld_work / 100
          WC[t] = MIN(WC[t],T-CMPDATA.War_max).
END.
/*...................*/
Do t = 1 to nn :                 /* Year of Insurance */
  ASSIGN j    = xA + t - 1                  /* Current Age */
         Px   = ( 1 - aQx[t])
         Rx   = (if t = 1 THEN 1 ELSE (Rx_1 * Px_1))
         V    = exp(vp,(t - 1))                         /* Premium Variation*/
         V2   = 1 / EXP(( 1 + di),(t - 1)).           /* Discount Factor 2  */
   
   ASSIGN Wb = 0
          Li = (t + wpolyear).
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
   
   ASSIGN Wl    = (IF t > mm THEN 0 ELSE Wl)
          DnSum = DnSum + (Rx * V2 * V * (1 - Wb))
          Dn[t] = DnSum
          Bv[t] = Wb
          SPSum = DC[t] * ((aQx[t] * V1 * Wo) + Wl) * Rx * V2
          SPD   = SPD + SPSum
          SPSum = PC[t] * aDx[t] * V1 * Wo * Rx * V2
          SPP   = SPP + SPSum
          /*SPSum = AC[t] * (Waccrat / 1000) * Rx * V2*/
          SPSum = AC[t] * (Waccrat / 1000)
          SPA   = SPA + SPSum
          SPSum = AC2[t] * (Waccrat2 / 1000)
          SPA2  = SPA2 + SPSum
          /*SPSum = WC[t] * (Wwarate / 1000) * Rx * V2*/
          SPSum = WC[t] * (Wwarate / 1000)
          SPW   = SPW + SPSum.

   ASSIGN Px_1 = Px
          Rx_1 = Rx.
END.

ASSIGN Wl = T-STRALP.AddLoading / 1000
       SPD = SPD - (Wdthrsrv * Wo)
       SPP = SPP - (Wptdrsrv * Wo)
       SPA = SPA - Waccrsrv
       SPW = SPW - Wwarrsrv.

/*.......................*/
/*  Compute APm(t): */

ASSIGN  mt      = 0 
        ma      = 0 
        ma2     = 0 
        mw      = 0
        APm     = 0
        APD     = 0 
        APP     = 0 
        APA     = 0 
        APA2    = 0 
        APW     = 0
        MLD     = 0 
        MLP     = 0 
        ResBeg  = 0
        ResEnd  = 0
        ResBegD = 0
        ResBegP = 0
        ResBegA = 0
        ResBegW = 0.

DO  t = max(mm,1) to 1 BY -1:         /* Year of Insurance*/
   ASSIGN mt = max(min(nt,t),1)
          ma = max(min(na,t),1)
          ma2 = max(min(na2,t),1)
          mw = max(min(nw,t),1)
          APD = SPD / Dn[t]
          MLD = 1
          APP = SPP / Dn[mt]
          MLP = 1
          APA = SPA / ma
          APA2 = SPA2 / ma2
          APW = SPW / mw
          /*APA = SPA / Dn[ma] 
          APW = SPW / Dn[mw]*/
          APm = APD + APP + APA + APA2 + APW.

   

   if t > mm THEN ASSIGN APm  = 0
                         APD  = 0
                         APP  = 0
                         APA  = 0
                         APA2 = 0
                         APW  = 0.
   lLoop = FALSE.
   DO tt = 1 to nn:
      ASSIGN APt = 0
             Af  = 0.

/*........................... Death ............................*/
       if tt <= t THEN ASSIGN APt = APD * EXP(vp,(tt - 1))
                              Af  = (((APD + Wddctfee) * EXP(vp,(tt - 1))) * (1 - (((1 - Bv[tt]) / Wo) / MLD))) + (DC[t] * Wl / Wo) - Wddctfee
                              Af0 = (IF tt = 1 THEN Af ELSE Af0).
       ASSIGN Wv1 = V1.
       if t > mm THEN ASSIGN APt = 0
                             Af  = 0.

       ASSIGN ResEndPY = ( IF tt = 1 THEN Wdthrsrv else (ResBegD[tt - 1] * (1 + ti))).
       ASSIGN ResBegD[tt] = (ResEndPY + APt - Af - (DC[tt] * aQx[tt] * Wv1 ) ) * (1 / (1 - aQx[tt])).
/*........................... PTD......................................*/
       ASSIGN APt = 0
              Af  = 0.
       if tt <= t THEN ASSIGN APt = APP * EXP(vp,(tt - 1))
                              /*Af  =(APt  * ( 1 - ( (1 - Bv[tt]) / MLP)))*/
                              Af  =(APt  * ( 1 - (((1 - Bv[tt]) / Wo) / MLP)))
                              Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).

       ASSIGN Wv1 = V1.
       if tt > mt THEN ASSIGN APt = 0
                              Af  = 0.
                              
       ASSIGN ResEndPY = (IF tt = 1 THEN Wptdrsrv ELSE (ResBegP[tt - 1] * (1 + ti))).                    
       ASSIGN ResBegP[tt] = (ResEndPY + APt - Af - (PC[tt] * aDx[tt] * Wv1 ) ) * (1 / (1 - aQx[tt])).
/*........................... ACC ...............................*/
       ASSIGN APt = 0
              Af  = 0
              Af0 = 0.
       /*if tt <= t  THEN ASSIGN APt = APA * EXP(vp,(tt - 1))
                               Af  = (APt * Bv[tt])
                               Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
       if tt > ma THEN ASSIGN APt = 0
                              Af  = 0.*/
       IF tt <= t THEN DO:
          IF tt <= ma  THEN ASSIGN APt = APA.
          IF tt <= ma2 THEN ASSIGN APt = APt + APA2.
       END.
       ASSIGN ResEndPY = (IF tt=1 THEN Waccrsrv ELSE (ResBegA[tt - 1] * (1 + ti))).
       ASSIGN ResBegA[tt] = (ResEndPY + APt - Af - ((AC[tt] * (Waccrat / 1000)) + (AC2[tt] * (Waccrat2 / 1000)) ) ) * (1 / (1 - aQx[tt])).
/*........................... WAR ....................................*/
       ASSIGN APt = 0
              Af  = 0.
       if tt <= t THEN ASSIGN APt = APW * EXP(vp,(tt - 1))
                              /*Af  =(APt  * Bv[tt])*/
                              Af  = 0
                              Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
       if tt > mw  THEN ASSIGN APt = 0
                               Af  = 0.
       ASSIGN ResEndPY = ( IF tt = 1 THEN Wwarrsrv ELSE (ResBegW[tt - 1] * (1 + ti)))
              ResBegW[tt] = (ResEndPY + APt - Af - (WC[tt] * (Wwarate / 1000) ) ) * (1 / (1 - aQx[tt]))
              ResBeg[tt]  = ResBegD[tt] + ResBegP[tt] + ResBegA[tt] + ResBegW[tt]
              ResEnd[tt]  = ResBeg[tt] * (1 + ti).

       if NOT T-STRALP.AllowNegativeRsrv AND ROUND(ResEnd[tt],2) < - Alow_neg  THEN DO:
          ASSIGN lLoop = TRUE.
          leave.
       END.
   END.
   if NOT lLoop THEN leave.
END.
ASSIGN mm = (IF t = 1 AND mm = 0 THEN 0 ELSE t).

/*................   Proceed   ..........*/
RUN Comput_prm(1).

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
        Wdifprem = 0 
        TEAloc = (Wdthrsrv + Wptdrsrv + Waccrsrv + Wwarrsrv)
        TAloc  = (TEAloc / (1 + ti)).

 ASSIGN Pc_ret = "".
 DO t = 1 to nn:
    ASSIGN  APD  = (IF t <= mm  THEN APD ELSE 0)
            APP  = (IF t <= mt THEN APP ELSE 0)
            APA  = (IF t <= ma THEN APA ELSE 0)
            APA2 = (IF t <= ma2 THEN APA2 ELSE 0)
            APW  = (IF t <= mw THEN APW ELSE 0)
            Wrd  = (IF t <= mm  THEN Wrd ELSE 0)
            Wrp  = (IF t <= mt THEN Wrp ELSE 0)
            Wra  = (IF t <= ma THEN Wra ELSE 0)
            Wra2 = (IF t <= ma2 THEN Wra2 ELSE 0)
            Wrw  = (IF t <= mw THEN Wrw ELSE 0).

     IF t > 1 AND  vp > 1 THEN DO:
        ASSIGN APD = (APD - Wrd) * vp
               APP = (APP - Wrp) * vp
               APA = (APA - Wra) * vp
               APA2 = (APA2 - Wra2) * vp
               APW = (APW - Wrw) * vp.
        RUN Comput_prm(t).
     END.

     ASSIGN APm = APD + APP + APA + APA2 + APW 
            Wr  = Wrd + Wrp + Wra + Wra2 + Wrw.

     /*IF ROUND(APM,0) <> APM THEN DO:
        ASSIGN Wrd = Wrd + ROUND(APM,0) - APM
               APD = APD + ROUND(APM,0) - APM
               APm = APD + APP + APA + APA2 + APW 
               Wr  = Wrd + Wrp + Wra + Wra2 + Wrw.
     END.*/

     ASSIGN Af  = ((APD - Wrd + Wddctfee) * ( 1 - ( ( (1 - Bv[t]) / Wo)  / MLD ) ) ) + (DC[t] * Wl / Wo) - Wddctfee + 
                  ((APP - Wrp)            * ( 1 - ( ( (1 - Bv[t]) / Wo)  / MLP ) ) ) +  Wr.
                  /*((APA - Wra) * Bv[t]) +
                  ((APW - Wrw) * Bv[t]) + Wr.*/

     ASSIGN Af = (IF Apm = 0 THEN 0 ELSE Af)
            SARt = max(DC[t] - (ResBeg[t] / V1 ), 0)
            RSKt = (SARt  * aQx[t] * V1) + (PC[t] * aDx[t] * V1) + (AC[t] * (Waccrat / 1000) ) + (AC2[t] * (Waccrat2 / 1000) ) + (WC[t] * (Wwarate / 1000))
            Aloc = APm - (Af + RSKt)
            TAloc  = (Taloc * (1 + ti)) + Aloc
            TEaloc = (TEaloc + Aloc) * (1 + ti).

     FIND FIRST t-TCHTBL WHERE t-tchtbl.Station_No = GC_STATION
                           AND t-tchtbl.Tch_Option = T-CMPDATA.CMP_OPT
                           AND t-tchtbl.Year_Seq   = t
                           EXCLUSIVE NO-WAIT no-error.
     if not available t-tchtbl then Create  t-tchtbl.

     ASSIGN ARPD1 = 0
            AAPD1 = 0
            ARPD2 = 0
            AAPD2 = 0
            APD0  = APD
            APM0  = APM
            AF0   = AF.

     ASSIGN t-tchtbl.Station_No           = GC_STATION
            t-tchtbl.Tch_Option           = T-CMPDATA.CMP_OPT
            t-tchtbl.Year_Seq             = t
            t-TCHTBL.Frq_Seq              = 1
            t-TCHTBL.Annuity_Period       = mm
            t-TCHTBL.Age[1]               = T-CMPDATA.InsAge[1] + t - 1
            t-TCHTBL.Age[2]               = (IF T-CMPDATA.InsAge[2] = 0 THEN 0 ELSE (T-CMPDATA.InsAge[2] + t - 1)).

     ASSIGN I = (IF t-TCHTBL.Age[1] >= t-stralp.MaxTermAge THEN 0 ELSE 1)
            J = (IF t-TCHTBL.Age[2] >= t-stralp.MaxTermAge THEN 0 ELSE 1)
            J = (IF t-TCHTBL.Age[2] = 0 THEN 0 ELSE J).

     if (T + wpolyear) <= T-CMPDATA.AddSubryr[1] then 
         ASSIGN ARPD1 = T-CMPDATA.AddSubr[1] 
                AAPD1 = ROUND(DC[t] * ARPD1 / 1000 , 0).
    
     if (T + wpolyear) <= T-CMPDATA.AddSubryr[2] then 
         ASSIGN ARPD2 = T-CMPDATA.AddSubr[2] 
                AAPD2 = ROUND(DC[t] * ARPD2 / 1000 , 0).

     ASSIGN AAPD1 = AAPD1 * I
            ARPD1 = ARPD1 * I
            AAPD2 = AAPD2 * J
            ARPD2 = ARPD2 * J.

     IF t = 1 AND (APM0 + AAPD1 + AAPD2) < Wminprem THEN DO:
        ASSIGN Wdifprem = Wminprem - (APM0 + AAPD1 + AAPD2).
     END.
     ASSIGN APM0 = APM0 + Wdifprem
            AF0  = AF0  + Wdifprem
            APD0 = APD0 + Wdifprem.

     ASSIGN t-TCHTBL.Allocation           = Aloc
            t-TCHTBL.Fees                 = Af0
            t-TCHTBL.RiskPrem             = RSKt + AAPD1 + AAPD2
            t-TCHTBL.FrqPrm               = 0
            t-TCHTBL.Premium              = APM0 + AAPD1 + AAPD2
            t-TCHTBL.CumulPrm             = TAPM + t-TCHTBL.Premium
            t-TCHTBL.CvrA_Amt             = DC[t]
            t-TCHTBL.InvAmount            = SARt
            t-TCHTBL.SumAtRiskDth[1]      = (IF T-STRALP.SarEqSI THEN DC[t] ELSE SARt) * I
            t-TCHTBL.SumAtRiskDth[2]      = (IF T-STRALP.SarEqSI THEN DC[t] ELSE SARt) * J
            t-TCHTBL.DTH_Covr[1]          = (IF (APD0 * I) = 0 THEN "N" ELSE "Y")
            t-TCHTBL.DTH_Covr[2]          = (IF (APD0 * J) = 0 THEN "N" ELSE "Y")
            t-TCHTBL.DTH_Rate             = (RPD + ARPD1 + ARPD2) * MAX(I,J)
            t-TCHTBL.Rates_DTH[1]         = RPD * I
            t-TCHTBL.Rates_DTH[2]         = RPD * J
            t-TCHTBL.DTH_PRM[2]           = (IF aQX[t] = 0 THEN 0 ELSE round(APD0 * (aQXJ[t] / aQX[t]) * J,2))
            t-TCHTBL.DTH_PRM[1]           = (APD0 - t-TCHTBL.DTH_PRM[2]) * I
            t-TCHTBL.DTH_PRM[2]           = APD0 - t-TCHTBL.DTH_PRM[1].

     ASSIGN t-TCHTBL.Rates_DTH[1]         = t-TCHTBL.Rates_DTH[1] + ARPD1
            t-TCHTBL.Rates_DTH[2]         = t-TCHTBL.Rates_DTH[2] + ARPD2
            t-TCHTBL.DTH_PRM[1]           = t-TCHTBL.DTH_PRM[1]   + AAPD1 
            t-TCHTBL.DTH_PRM[2]           = t-TCHTBL.DTH_PRM[2]   + AAPD2.

     ASSIGN I = (IF t-TCHTBL.Age[1] >= t-stralp.DisabilityMaxTermAge THEN 0 ELSE 1) * (IF T-CMPDATA.ptd_cvr[1] <> "" THEN 1 ELSE 0)
            J = (IF t-TCHTBL.Age[2] >= t-stralp.DisabilityMaxTermAge THEN 0 ELSE 1) * (IF T-CMPDATA.ptd_cvr[2] <> "" THEN 1 ELSE 0)
            J = (IF t-TCHTBL.Age[2] = 0 THEN 0 ELSE J)
            t-TCHTBL.SumAtRiskPTD[1]      = PC[t] * I
            t-TCHTBL.SumAtRiskPTD[2]      = PC[t] * J
            t-TCHTBL.PTD_Covr[1]          = (IF (APP * I ) > 0 THEN "Y" ELSE "N")
            t-TCHTBL.PTD_Covr[2]          = (IF (APP * J ) > 0 THEN "Y" ELSE "N")
            t-TCHTBL.PTD_Rate             = RPP * MAX(I,J)
            t-TCHTBL.Rates_PTD[1]         = RPP * I
            t-TCHTBL.Rates_PTD[2]         = RPP * J
            t-TCHTBL.PTD_PRM[2]           = (IF aDX[t] = 0 THEN 0 ELSE round(APP * (aDXJ[t] / aDX[t]) * J,2))
            t-TCHTBL.PTD_PRM[1]           = (APP - t-TCHTBL.PTD_PRM[2]) * I
            t-TCHTBL.PTD_PRM[2]           = APP - t-TCHTBL.PTD_PRM[1].

     ASSIGN I = (IF t-TCHTBL.Age[1] >= t-stralp.ACCDMaxTermAge THEN 0 ELSE 1) * (IF T-CMPDATA.acc_cvr[1] <> "" THEN 1 ELSE 0)
            J = (IF t-TCHTBL.Age[2] >= t-stralp.ACCDMaxTermAge THEN 0 ELSE 1) * (IF T-CMPDATA.acc_cvr[2] <> "" THEN 1 ELSE 0)
            J = (IF t-TCHTBL.Age[2] = 0 THEN 0 ELSE J)
            t-TCHTBL.SumAtRiskAcc[1]      = AC[t] * I
            t-TCHTBL.SumAtRiskAcc[2]      = AC2[t] * J
            t-TCHTBL.ACC_Covr[1]          = (IF APA > 0 THEN "Y" ELSE "N")
            t-TCHTBL.ACC_Covr[2]          = (IF APA2 > 0 THEN "Y" ELSE "N")
            t-TCHTBL.ACC_Rate             = RPA + RPA2
            t-TCHTBL.Rates_ACC[1]         = RPA * I
            t-TCHTBL.Rates_ACC[2]         = RPA2 * J
            t-TCHTBL.ACC_PRM[1]           = APA * I
            t-TCHTBL.ACC_PRM[2]           = APA2 * J

            I = (IF t-TCHTBL.Age[1] >= t-stralp.WARMaxTermAge THEN 0 ELSE 1) * (IF T-CMPDATA.War_cvr[1] <> "" THEN 1 ELSE 0)
            J = (IF t-TCHTBL.Age[2] >= t-stralp.WARMaxTermAge THEN 0 ELSE 1) * (IF T-CMPDATA.War_cvr[2] <> "" THEN 1 ELSE 0)
            J = (IF t-TCHTBL.Age[2] = 0 THEN 0 ELSE J)
            t-TCHTBL.SumAtRiskWar[1]      = WC[t] * I
            t-TCHTBL.SumAtRiskWar[2]      = WC[t] * J
            t-TCHTBL.WAR_Covr[1]          = (IF APW > 0 THEN "Y" ELSE "N")
            t-TCHTBL.WAR_Covr[2]          = (IF APW > 0 THEN "Y" ELSE "N")
            t-TCHTBL.War_Rate             = RPW * MAX(I,J)
            t-TCHTBL.Rates_War[1]         = RPW * I
            t-TCHTBL.Rates_War[2]         = RPW * J
            t-TCHTBL.WAR_PRM[2]           = (IF Wwarate = 0 THEN 0 ELSE round(APW * ((T-CMPDATA.WarRate[2] + T-CMPDATA.WarSubr[2]) / Wwarate) * J,2))
            t-TCHTBL.WAR_PRM[1]           = (APW - t-TCHTBL.WAR_PRM[2]) * I
            t-TCHTBL.WAR_PRM[2]           = APW - t-TCHTBL.WAR_PRM[1]

            t-TCHTBL.MinCashValue         = ResEnd[t]                /* total reserve end of the year*/
            t-TCHTBL.P1_CashValue         = (ResBegD[t] * (1 + ti))  /* Death reserve end of the year*/
            t-TCHTBL.P2_CashValue         = (ResBegP[t] * (1 + ti))  /* PTD   reserve end of the year*/
            t-TCHTBL.InvP1_CashValue      = ResBegD[t]  /* Death reserve BEGINING of the year*/
            t-TCHTBL.InvP2_CashValue      = ResBegP[t]  /* PTD   reserve BEGINING of the year*/
            T-TCHTBL.Annuity_P1CashValue  = (ResBegA[t] * (1 + ti))  /* ACC   reserve end of the year*/
            T-TCHTBL.Annuity_P2CashValue  = (ResBegW[t] * (1 + ti))  /* WAR   reserve end of the year*/
            T-TCHTBL.WL_P1_Amt            = ResBegA[t]  /* ACC   reserve BEGINING of the year*/
            T-TCHTBL.WL_P2_Amt            = ResBegW[t]  /* WAR   reserve BEGINING of the year*/
            .
     IF t-TCHTBL.Premium > 0 THEN DO:
        RUN insur\prod\alp\GET_frqprm.p(BUFFER t-stralp,t-TCHTBL.Premium,T-CMPDATA.Pay_Frq,
                                        "POL_SERNO=" + STRING(T-CMPDATA.POL_SERNO) + "|",OUTPUT t-TCHTBL.FrqPrm).
        IF t-tchtbl.Year_Seq = 1 THEN DO:
           RUN GetMinPrm (T-CMPDATA.Pay_Frq,OUTPUT Ld_work).
           IF RETURN-VALUE <> "" OR t-TCHTBL.FrqPrm < Ld_work THEN DO:
              RETURN "Computed premium is " + STRING(t-TCHTBL.FrqPrm) + " , Minimum Premium is " + STRING(ld_work).
           END.
        END.
     END.
     RELEASE T-TCHTBL.
           /*
           TCHTBL.Acquisition

           TCHTBL.Annuity_MinCashValue 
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
            */
     
     IF NOT T-STRALP.AllowNegativeRsrv AND  t < nn AND 
       (ROUND(ResBeg[t],2) < - Alow_neg OR ROUND(TAloc,2) < - Alow_neg OR 
        ROUND(ResEnd[t],2) < - Alow_neg OR ROUND(TEAloc,2) < - Alow_neg) THEN do:

           ASSIGN Pc_ret = "Negative Reserve not allowed at year: " + STRING(t).
           LEAVE.
     END.

     IF t = nn  AND (ROUND(ResBeg[t],2) > Alow_neg  OR ROUND(TAloc,2) > Alow_neg  OR
                    ROUND(ResEnd[t],2) > Alow_neg  OR ROUND(TEAloc,2) > Alow_neg  OR
                    ROUND(ResBeg[t],2) < - Alow_neg OR ROUND(TAloc,2)  < - Alow_neg OR
                    ROUND(ResEnd[t],2) < - Alow_neg OR ROUND(TEAloc,2) < - Alow_neg) THEN DO:
        ASSIGN Pc_ret = "Negative Reserve not allowed at last year: " + STRING(t).
     END.
     ASSIGN TAPM = TAPM + APM0
            TAPD = TAPD + APD0
            TAPP = TAPP + APP
            TAPA = TAPA + APA + APA2
            TAPW = TAPW + APW
            TAF  = TAF  + Af0
            TRSK = TRSK + RSKt
            CAloc = CAloc + Aloc.
 END.

ASSIGN nResult = TAF + TRSK + CAloc
       nDiff   = (TAPD + TAPP + TAPA + TAPW) - nResult.
IF ROUND(nDiff,2) <> 0 THEN DO:
   Pc_ret = "Difference between total premiums and (risk,fees,allocation)".
END.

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
    ASSIGN Minprm  = 0.
    ASSIGN Pminprm = MAX(Minprm,T-CMPDATA.Anl_Premium).

    RETURN "".
End Procedure.

PROCEDURE GetMinPrm:
    DEFINE INPUT PARAMETER Pfrq AS CHAR NO-UNDO.
    DEFINE OUTPUT PARAMETER Pminprm AS DEC NO-UNDO.
    
    DEFINE VAR  Frqchg      As CHAR NO-UNDO.
    DEFINE VAR  Minprm      As DEC  NO-UNDO.
    DEFINE VAR  ld_work     As DEC  NO-UNDO.
    DEFINE VAR  Nfrq        As INT  NO-UNDO.
    
    ASSIGN  Minprm      = T-STRALP.MinRegularPrmYear.
    If Pfrq = "H" Then
       ASSIGN Minprm = T-STRALP.MinRegularPrmHalfYear.
    If Pfrq = "Q" Then
       ASSIGN Minprm = T-STRALP.MinRegularPrmQuarter.
    If Pfrq = "M" Then
       ASSIGN Minprm = T-STRALP.MinRegularPrmMonth.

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
    define var lrnwload   as dec no-undo.

    assign ld_dth = 0
           ld_ptd = 0
           lage   = T-CMPDATA.InsAge[Lins] + Lyr - 1.
    run insur\PROD\ALP\getqxrat1.p("1",t-stralp.QxDxRateTbl,Lage,T-CMPDATA.Gender[Lins],1,OUTPUT Ld_dth).
    if return-value <> "" then return "Error in death Rates".

    if T-CMPDATA.ptd_cvr[lins] <> "" AND T-CMPDATA.ptd_cvr[lins] <> t-stralp.CILLCoverCode then do:
       run insur\PROD\ALP\getqxrat1.p("2",t-stralp.QxDxRateTbl,Lage,T-CMPDATA.Gender[Lins],1,OUTPUT Ld_PTD).
       if return-value <> "" then return "Error in PTD Rates".
    end.
    if T-CMPDATA.ptd_cvr[lins] <> "" AND T-CMPDATA.ptd_cvr[lins] = t-stralp.CILLCoverCode then do:
       run insur\PROD\ALP\getqxrat1.p("3",t-stralp.QxDxRateTbl,Lage,T-CMPDATA.Gender[Lins],1,OUTPUT Ld_PTD).
       if return-value <> "" then return "Error in Critical Illness Rates".
    end.
    
    if T-STRALP.MedimLoading THEN DO:
       run insur\PROD\ALP\getqxrat1.p("1",t-stralp.QxDxRateTbl,(Lage + 1),T-CMPDATA.Gender[Lins],1,OUTPUT Ld_rat).
       if return-value <> "" or ld_rat = 0 then Ld_rat = Ld_dth.
       assign ld_dth = (ld_dth + ld_rat) / 2.
    END.

    if Lage >= T-STRALP.DisabilityMaxTermAge then assign ld_ptd = 0.
    lrnwload = 0.
    IF T-CMPDATA.SAR_TYPE = "YES" THEN DO:
       lrnwload = t-stralp.RenewMultiRate.
    END.

    assign ld_dth = ld_dth * (1 + ((T-STRALP.DeathLoadingRate + lrnwload)/ 100))
           ld_ptd = ld_ptd * (1 + ((T-STRALP.PTDLoadingRate + lrnwload)  / 100))
           ld_dth = ld_dth * (1 + (T-CMPDATA.DthSubr[Lins]   / 100))
           ld_ptd = ld_ptd * (1 + (T-CMPDATA.PtdSubr[Lins]   / 100)).
           /*ld_dth = ld_dth + (if (Lyr + wpolyear) <= T-CMPDATA.AddSubryr[Lins] then T-CMPDATA.AddSubr[Lins] else 0).*/

    ASSIGN Ldthrate = Ld_dth
           Lptdrate = Ld_ptd.

return "".

end procedure.

procedure Comput_prm:
    DEFINE INPUT PARAMETER Pi AS INT NO-UNDO.

    DEFINE VARIABLE WRPP     AS DEC NO-UNDO.
    DEFINE VARIABLE Wrnd_up1 AS DEC NO-UNDO.
    DEFINE VARIABLE Wrnd_up2 AS DEC NO-UNDO.
    DEFINE VARIABLE Won_rate AS INT NO-UNDO.

    ASSIGN Won_rate = 2
           Wrd      = ROUND(APD,6)
           Wrp      = ROUND(APP,6)
           Wra      = ROUND(APA,6)
           Wra2     = ROUND(APA2,6)
           Wrw      = ROUND(APW,6).

    IF DC[Pi] > 0 THEN ASSIGN RPD = ROUND((APD * 1000 / DC[Pi]) , 6).
    ELSE ASSIGN RPD = 0.
    IF APD > 0 AND Wimdth_rat > RPD THEN DO:
       ASSIGN RPD = Wimdth_rat
              APD = ROUND((RPD * DC[Pi]) / 1000,6).
    END.

    IF PC[Pi] > 0 THEN ASSIGN RPP = ROUND((APP * 1000 / PC[Pi]) , 6).
    ELSE ASSIGN RPP = 0.
    IF Wiptd_rat > 0 AND APP > 0 THEN DO:
       ASSIGN WRPP = ROUND((RPD * Wiptd_rat / 100),6).
       /*IF WRPP > RPP THEN*/ RPP = WRPP.
       ASSIGN APP = ROUND((RPP * PC[PI]) / 1000,6).
    END.
    IF APP > 0 AND Wimptd_rat > RPP THEN DO: 
       ASSIGN RPP = Wimptd_rat
              APP = ROUND((RPP * PC[PI]) / 1000,6).
    END.

    IF AC[PI] > 0 THEN ASSIGN RPA = ROUND((APA * 1000 / AC[Pi]) , 6).
    ELSE ASSIGN RPA = 0.
    IF AC2[PI] > 0 THEN ASSIGN RPA2 = ROUND((APA2 * 1000 / AC2[Pi]) , 6).
    ELSE ASSIGN RPA2 = 0.
    IF WC[PI] > 0 THEN ASSIGN RPW = ROUND((APW * 1000 / WC[Pi]) , 6).
    ELSE ASSIGN RPW = 0.

    ASSIGN Wrnd_up2 = 0
           RPD      = ROUND(RPD + Wrnd_up2,4)
           RPP      = ROUND(RPP + Wrnd_up2,4)
           RPA      = ROUND(RPA + Wrnd_up2,4)
           RPA2     = ROUND(RPA2 + Wrnd_up2,4)
           RPW      = ROUND(RPW + Wrnd_up2,4)
           APD      = ROUND(((RPD * DC[Pi]) / 1000),2)
           APP      = ROUND(((RPP * PC[Pi]) / 1000),2)
           APA      = ROUND(((RPA * AC[Pi]) / 1000),2)
           APA2     = ROUND(((RPA2 * AC2[Pi]) / 1000),2)
           APW      = ROUND(((RPW * WC[Pi]) / 1000),2).

    ASSIGN APm  = APD + APP + APA + APA2 + APW
           Wfix = FALSE.
/*     if Pi = 1 AND (Wminprem > APm OR (APm - Wminprem) <= 1) THEN DO: */
/*        ASSIGN Apm   = Wminprem                                       */
/*               APD   = APm - (APP + APA + APA2 + APW)                 */
/*               Wfix  = TRUE.                                          */
/*     END.                                                             */
    if APm <> round(APm + Wrnd_up2,0) THEN DO:
       ASSIGN APm = round(APm + Wrnd_up2,0)
              APD = APm - (APP + APA + APA2 + APW)
              Wfix  = TRUE.
    END.
    
    IF Wfix AND DC[pi] > 0 THEN ASSIGN RPD = ROUND((APD * 1000 / DC[Pi]) , 4).

    ASSIGN  Wrd = APD - Wrd
            Wrp = APP - Wrp
            Wra = APA - Wra
            Wra2 = APA2 - Wra2
            Wrw = APW - Wrw
            Wr = Wrd + Wrp + Wra + Wra2 + Wrw.

return "".

end procedure.
