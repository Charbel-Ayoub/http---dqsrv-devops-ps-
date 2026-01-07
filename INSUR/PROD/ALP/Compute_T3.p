/* 
      Compute Formula T3 FOR TREMPLIN COVER 
*/

{INCL\SYSVAR.I}
{INSUR\PROD\ALP\AlpTrmpCmp.i}
{INSUR\PROD\ALPSTR.I "SHARED"}

DEF VAR aQx             AS DEC     NO-UNDO EXTENT 120.
DEF VAR aDx             AS DEC     NO-UNDO EXTENT 120.
DEF VAR aQxJ            AS DEC     NO-UNDO EXTENT 120.
DEF VAR aDxJ            AS DEC     NO-UNDO EXTENT 120.
DEF VAR Dn              AS DEC     NO-UNDO EXTENT 120.
DEF VAR Bv              AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBeg          AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResEND          AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegD         AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegP         AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegA         AS DEC     NO-UNDO EXTENT 120. 
DEF VAR ResBegW         AS DEC     NO-UNDO EXTENT 120. 
DEF VAR Wddctfee        AS DEC     NO-UNDO.
DEF VAR nt              AS DEC     NO-UNDO.
DEF VAR Alow_Neg        AS DEC     INIT 0.10    NO-UNDO.
DEF VAR na              AS DEC     NO-UNDO.
DEF VAR na2             AS DEC     NO-UNDO.
DEF VAR nw              AS DEC     NO-UNDO.
DEF VAR ti              AS DEC     NO-UNDO.
DEF VAR di              AS DEC     NO-UNDO.
DEF VAR Wo              AS DEC     NO-UNDO.
DEF VAR Wb              AS DEC     NO-UNDO.
DEF VAR Wl              AS DEC     NO-UNDO.
DEF VAR SPD             AS DEC     NO-UNDO.
DEF VAR SPP             AS DEC     NO-UNDO.
DEF VAR SPA             AS DEC     NO-UNDO.
DEF VAR SPA2            AS DEC     NO-UNDO.
DEF VAR SPSum           AS DEC     NO-UNDO.
DEF VAR DnSum           AS DEC     NO-UNDO.
DEF VAR Wd              AS DEC     NO-UNDO.
DEF VAR i               AS INT     NO-UNDO.
DEF VAR j               AS DEC     NO-UNDO.
DEF VAR k               AS DEC     NO-UNDO.
DEF VAR cFile           AS CHAR    NO-UNDO.
DEF VAR lLoop           AS LOG     NO-UNDO.
DEF VAR V0              AS DEC     NO-UNDO.
DEF VAR V1              AS DEC     NO-UNDO.          
DEF VAR V2              AS DEC     NO-UNDO.
DEF VAR xA              AS DEC     NO-UNDO.
DEF VAR Px              AS DEC     NO-UNDO.
DEF VAR Rx              AS DEC     NO-UNDO.
DEF VAR V               AS DEC     NO-UNDO.
DEF VAR VP              AS DEC     NO-UNDO.
DEF VAR Px_1            AS DEC     NO-UNDO.
DEF VAR Rx_1            AS DEC     NO-UNDO.
DEF VAR mt              AS INT     NO-UNDO.
DEF VAR ma              AS INT     NO-UNDO.
DEF VAR ma2             AS INT     NO-UNDO.
DEF VAR mw              AS INT     NO-UNDO.
DEF VAR LI              AS INT     NO-UNDO.
DEF VAR t               AS INT     NO-UNDO.
DEF VAR tt              AS INT     NO-UNDO.
DEF VAR Af              AS DEC     NO-UNDO.
DEF VAR MLD             AS DEC     NO-UNDO.
DEF VAR MLP             AS DEC     NO-UNDO.
DEF VAR Af0             AS DEC     NO-UNDO.
DEF VAR APT             AS DEC     NO-UNDO.
DEF VAR WRnd_Up         AS DEC     NO-UNDO.
DEF VAR TAPD            AS DEC     NO-UNDO.
DEF VAR TAPM            AS DEC     NO-UNDO.
DEF VAR TAPP            AS DEC     NO-UNDO.
DEF VAR TAPA            AS DEC     NO-UNDO.
DEF VAR TAPW            AS DEC     NO-UNDO.
DEF VAR TAF             AS DEC     NO-UNDO.
DEF VAR TRSK            AS DEC     NO-UNDO.
DEF VAR CAloc           AS DEC     NO-UNDO.
DEF VAR TAloc           AS DEC     NO-UNDO.
DEF VAR TEAloc          AS DEC     NO-UNDO.
DEF VAR SARt            AS DEC     NO-UNDO.
DEF VAR RSKt            AS DEC     NO-UNDO.
DEF VAR Aloc            AS DEC     NO-UNDO.
DEF VAR nResult         AS DEC     NO-UNDO.
DEF VAR nDIFf           AS DEC     NO-UNDO.
DEF VAR ResEndPY        AS DEC     NO-UNDO.
DEF VAR Wv1             AS DEC     NO-UNDO.
DEF VAR LD_Work         AS DEC     NO-UNDO.
DEF VAR Wfix            AS LOG     NO-UNDO.

DEF VAR PC_Ret          AS CHAR    NO-UNDO.
DEF VAR Pl_table        AS CHAR    NO-UNDO.
DEF VAR Cur_code        AS CHAR    NO-UNDO.
DEF VAR nMR             AS DEC     NO-UNDO.  
DEF VAR DC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR PC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR AC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR AC2             AS DEC     NO-UNDO EXTENT 120.   
DEF VAR WC              AS DEC     NO-UNDO EXTENT 120.   
DEF VAR APm             AS DEC     NO-UNDO.  
DEF VAR APD             AS DEC     NO-UNDO.  
DEF VAR APP             AS DEC     NO-UNDO.  
DEF VAR APA             AS DEC     NO-UNDO.  
DEF VAR APA2            AS DEC     NO-UNDO.  
DEF VAR APW             AS DEC     NO-UNDO.  
DEF VAR RPD             AS DEC     NO-UNDO.  
DEF VAR RPP             AS DEC     NO-UNDO.  
DEF VAR RPA             AS DEC     NO-UNDO.  
DEF VAR RPA2            AS DEC     NO-UNDO.  
DEF VAR RPW             AS DEC     NO-UNDO.  
DEF VAR SPW             AS DEC     NO-UNDO.  
DEF VAR Wr              AS DEC     NO-UNDO.  
DEF VAR Wrd             AS DEC     NO-UNDO.  
DEF VAR Wrp             AS DEC     NO-UNDO.  
DEF VAR Wra             AS DEC     NO-UNDO.  
DEF VAR Wra2            AS DEC     NO-UNDO.  
DEF VAR Wrw             AS DEC     NO-UNDO.  
DEF VAR Wrvp            AS DEC     NO-UNDO.  
DEF VAR vr              AS DEC     NO-UNDO.  
DEF VAR nn              AS DEC     NO-UNDO.  
DEF VAR mm              AS DEC     NO-UNDO.  
DEF VAR WDthRsrv        AS DEC     NO-UNDO.  
DEF VAR WPTDRsrv        AS DEC     NO-UNDO.  
DEF VAR WAccRsrv        AS DEC     NO-UNDO.  
DEF VAR WWarRsrv        AS DEC     NO-UNDO.  
DEF VAR WMinPrem        AS DEC     NO-UNDO.  
DEF VAR Wwarate         AS DEC     NO-UNDO.  
DEF VAR Wwarate1        AS DEC     NO-UNDO.  
DEF VAR Wwarate2        AS DEC     NO-UNDO.  
DEF VAR Waccrat         AS DEC     NO-UNDO.  
DEF VAR Waccrat2        AS DEC     NO-UNDO.  
DEF VAR WimDth_Rat      AS DEC     NO-UNDO.  
DEF VAR WimPTD_Rat      AS DEC     NO-UNDO.  
DEF VAR WiPTD_Rat       AS DEC     NO-UNDO.  
DEF VAR WPolYear        AS INT     NO-UNDO.
DEF VAR LD_OrgPrm       AS DEC     NO-UNDO.
DEF VAR LD_OrgVar       AS DEC     NO-UNDO.
DEF VAR LI_PTD          AS INT     NO-UNDO.
DEF VAR LD_TOTPRM       AS DEC     NO-UNDO.
FIND FIRST T-TrmpDATA NO-LOCK NO-ERROR.
FIND FIRST T-STRALP   NO-LOCK NO-ERROR.

ASSIGN WPolYear  = MAX(T-TrmpDATA.Pol_Year - 1, 0).

ASSIGN aQx           = -1   
       aQxj          = -1   
       aDx           = -1
       aDxj          = -1
       Waccrat       = 0    /* Acc */
       Waccrat2      = 0    /* Acc */
       Wwarate1      = 0    /* WAR */
       Wwarate2      = 0    /* WAR */
       Wwarate       = 0    /* WAR */
       WimDth_Rat    = 0
       Wddctfee      = 0
       WiPTD_Rat     = 0. 

       /*WiPTD_Rat = T-STRALP.PtdDthRate.*/

/*ASSIGN  WimDth_Rat  = T-STRALP.MinDthRatePerMil.*/
/*
IF (T-CMPDATA.Cntrprd + WPolYear) > T-STRALP.DeducePolicyPrd THEN DO:
    RUN Insur\GetCorrespRate.p(T-CMPDATA.CvrA_Amt,T-STRALP.DeduceCapLimit,4, OUTPUT Wddctfee).
    IF RETURN-VALUE <> "" THEN ASSIGN Wddctfee = 0.
    ASSIGN WimDth_Rat = MAX((WimDth_Rat - Wddctfee),0).
END.
*/

/*ASSIGN WimDth_Rat  = MAX(WimDth_Rat, T-CMPDATA.Min_Rate_Dth)
       WimPTD_Rat  = MAX(T-STRALP.MinPTDRatePerMil, T-CMPDATA.Min_Rate_PTD)*/

ASSIGN WAccRsrv    = 0
       WWarRsrv    = 0
       WMinPrem    = t-stralp.TrmpMinPrem.

/*RUN CmpMinPrm(T-CMPDATA.Pay_Frq, OUTPUT WMinPrem).  */

ASSIGN WDthRsrv    = T-TrmpDATA.RSRV_DTH 
       WPTDRsrv    = T-TrmpDATA.RSRV_PTD.

ASSIGN Af0      = 0
       WRnd_Up  = 0.49
       di       = t-stralp.trmptchrate / 100 /*T-STRALP.DiscRate / 100                   */
       ti       = t-stralp.trmptchrate / 100 /*T-STRALP.TchRate  / 100                   */
       vr       = 1.

ASSIGN vp = 1.

/*IF T-CMPDATA.CvrA_VAR > 0 THEN DO:
    ASSIGN vr = 1 + (T-CMPDATA.CvrA_VAR / 100).        
END.
ASSIGN vp = 1 + (T-CMPDATA.VARRate / 100).            
*/


/*IF NOT T-CMPDATA.CvrA_Decreasing  THEN vr = 1. */

ASSIGN SPD   = 0 
       SPP   = 0 
       SPA   = 0 
       SPW   = 0 
       SPSum = 0
       DnSum = 0
       V0    = 0 /*(IF T-STRALP.CoverADisc = "E" THEN 1 ELSE ( IF T-STRALP.CoverADisc = "M"  THEN 0.5 ELSE 0))*/
       V1    = 1 / EXP(( 1 + di),V0).

ASSIGN xA = T-TrmpDATA.InsAge[1].
DO t = 1 TO T-TrmpDATA.CntrPrd:
    RUN QX_Rates (1,t,OUTPUT aQX[t], OUTPUT aDX[t]).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    ASSIGN AQX[T] = AQX[T] / 1000
           ADX[T] = ADX[T] / 1000.
END.

/*
IF T-CMPDATA.InsAge[2] > 0 THEN DO:
    ASSIGN xA = T-CMPDATA.InsAge[2].
    DO t = 1 TO T-CMPDATA.CntrPrd:
        RUN QX_Rates (2,t,OUTPUT aQXJ[t], OUTPUT aDXJ[t]).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
        ASSIGN AQXJ[T] = AQXJ[T] / 1000
               ADXJ[T] = ADXJ[T] / 1000.
    END.
    DO I = 1 TO T-CMPDATA.CntrPrd:
        ASSIGN J = T-CMPDATA.InsAge[1] + I - 1
               K = T-CMPDATA.InsAge[2] + I - 1.

        ASSIGN aQx[i]  = (IF j >= T-STRALP.MaxTermAge THEN 0 ELSE aQx[i])
               aQxj[i] = (IF k >= T-STRALP.MaxTermAge THEN 0 ELSE aQxj[i])
               aDx[i]  = (IF j >= T-STRALP.DisabilityMaxTermAge THEN 0 ELSE aDx[i])
               aDxJ[i] = (IF K >= T-STRALP.DisabilityMaxTermAge THEN 0 ELSE aDxJ[i]).

        ASSIGN aQX[i]  = aQX[i] + aQXJ[i] - (aQX[i] * aQXJ[i])
               aDX[i]  = aDX[i] + aDXJ[i] - (aDX[i] * aDXJ[i]).
    END.
END.
*/

ASSIGN xA = T-TrmpDATA.InsAge[1] /*MAX(T-CMPDATA.InsAge[1],T-CMPDATA.InsAge[2])*/                /* Insured's Age & JOINT LIFE AGE */
       nn = T-TrmpDATA.CntrPrd                                                                   /* Insurance Period */
       mm = T-TrmpDATA.PayPrd                                                                    /* Payment Period */
       Wo = 0
       /*Wo = T-STRALP.LoadingFactor - (T-STRALP.LoadingFactorDeducAge * (xA - WPolYear)) - (T-STRALP.LoadingFactorDeducTrm * (nn + WPolYear))     /* AdMIN. Loading*/
       Wo = MIN(Wo, (IF T-STRALP.MAXLoadingFactor > 0 THEN T-STRALP.MAXLoadingFactor ELSE Wo))  /* Maximum */
       Wo = MAX(Wo, T-STRALP.MINLoadingFactor)*/                                                  /* Minimum */ 
       Wo = 1 + Wo
       Wl = 0 /*T-STRALP.AddLoading / 1000*/
       Wb = 1.                                           

/*IF T-CMPDATA.InsAge[2] > 0 THEN ASSIGN xA = MIN(T-CMPDATA.InsAge[1],T-CMPDATA.InsAge[2]).*/

/*............. */
/*
ASSIGN DC = T-CMPDATA.CvrA_Amt.                            /* ASsured Capitals*/.
IF T-CMPDATA.CvrA_Decreasing AND vr >= 1 THEN DO:
        DO t = 2 TO nn:
        ASSIGN  DC[t] = ROUND((DC[1] * ( 1 - (1 / EXP(vr,(nn - t + 1 )))) / ( 1 - ( 1 / EXP(vr,nn) ))) + WRnd_Up,0).
    END.
END.
ELSE IF T-CMPDATA.CvrA_Decreasing AND vr = 1 THEN DO:
    DO t = 2 TO nn:
       ASSIGN  DC[t] = ROUND((DC[1] * ( 1 - ((t - 1) / nn))) + WRnd_Up,0).
    END.
END.
ELSE IF NOT T-CMPDATA.CvrA_Decreasing AND vr > 1 THEN DO:
    DO t = 2 TO nn:
        DC[t] = ROUND(( DC[1] * EXP(vr,(t - 1))) + WRnd_Up,0).
    END.
END.
ASSIGN Wddctfee = DC[1] * Wddctfee / 1000.
*/

ASSIGN LD_OrgPrm = T-TrmpDATA.Anl_Premium
       LD_OrgVar = T-TrmpDATA.VarRate.

ASSIGN DC = 0.
DO t = 1 TO nn:
    RUN INSUR\PROD\ALP\GET_TremplinSI.P(LD_OrgPrm, (NN - T + 1), LD_OrgVar, t-stralp.trmptchrate, OUTPUT DC[t],OUTPUT LD_TOTPRM).
    ASSIGN LD_OrgPrm = round(LD_OrgPrm * (1 + (LD_OrgVar / 100)),0).
END.

ASSIGN pc  = 0
       Ac  = 0
       Ac2 = 0
       Wc  = 0.

ASSIGN LI_PTD = (IF T-TrmpDATA.ptd_cvr[1] <> "" THEN 1 ELSE 0).

ASSIGN nt = MAX(MIN(nn,T-STRALP.TrmpMaxTrmPTDAge - xA),0).             /* PTD ASsured Capitals*/

DO t = 1 TO nt:
   ASSIGN PC[t] = DC[t] * LI_PTD.
END.

/* Accident */
/*ASSIGN na = MAX(MIN(nn,T-STRALP.AccdMaxTermAge - T-CMPDATA.InsAge[1]),0).           /* ACCIDENT ASsured Capitals*/*/
/*
IF  Waccrat > 0 THEN DO:
    DO t = 1 TO na:
       ASSIGN AC[t] = DC[t] * T-CMPDATA.Acc_PCT[1] / 100.
    END.
END.
*/
/* Accident */
/*ASSIGN na2 = MAX(MIN(nn,T-STRALP.AccdMaxTermAge - T-CMPDATA.InsAge[2]),0).           /* ACCIDENT ASsured Capitals*/*/
/*
IF  Waccrat2 > 0 AND T-CMPDATA.InsAge[2] > 0 THEN DO:
    DO t = 1 TO na2:
       ASSIGN AC2[t] = DC[t] * T-CMPDATA.Acc_PCT[2] / 100.
    END.
END.
*/
/* War */
/*ASSIGN nw       = MAX(MIN(nn,T-STRALP.WarMaxTermAge - xA),0)                /* WAR ASsured Capitals*/
       LD_Work  = MAX(T-CMPDATA.WAR_PCT[1],T-CMPDATA.WAR_PCT[2]).*/
/*
DO t = 1 TO nw:
   ASSIGN WC[t] = DC[t] * LD_Work / 100
          WC[t] = MIN(WC[t],T-CMPDATA.War_MAX).
END.
*/

/*...................*/
DO t = 1 TO nn :                                          /* Year of Insurance */
    ASSIGN j   = xA + t - 1                              /* Current Age */
           Px  = ( 1 - aQx[t])
           Rx  = (IF t = 1 THEN 1 ELSE (Rx_1 * Px_1))
           V   = EXP(vp,(t - 1))                           /* Premium VARiation */
           V2  = 1 / EXP(( 1 + di),(t - 1)).               /* Discount FacTOr 2 */
    
    ASSIGN Wb = 0
           Li = (t + WPolYear).
    RUN Insur\ComputeRate.p(Li,100,T-STRALP.TrmpAdmnFee,2, OUTPUT LD_Work).
    IF RETURN-VALUE <> "" THEN ASSIGN LD_Work = 0.
    /*
    ASSIGN Wb = Wb + LD_Work
           Li = j.
    RUN Insur\ComputeRate.p(Li,100,T-STRALP.CollectFee,2, OUTPUT LD_Work).
    IF RETURN-VALUE <> "" THEN ASSIGN LD_Work = 0.
    ASSIGN Wb = Wb + LD_Work
           Li = T-CMPDATA.AcqEntry + t - 1.
    RUN Insur\ComputeAcr.p(Li,100,100,T-CMPDATA.AcqRates,2, OUTPUT LD_Work).
    IF RETURN-VALUE <> "" THEN RETURN "Invalid Acquisition Structure in Acquisition year: " + STRING(Li,">>9") + " " + RETURN-VALUE.
    */
    ASSIGN Wb = Wb + LD_Work
           Wb = Wb / 100.
/*
IF gl_develop THEN DO:
   MESSAGE "t: " t SKIP 
           "DC[t]: " DC[t] SKIP
           "aQx[t]: " aQx[t] SKIP 
           "V1: " V1 SKIP 
           "Wo: " Wo SKIP 
           "Wl: " Wl SKIP 
           "Rx: " Rx SKIP 
           "V2: " V2.
END.
*/

    ASSIGN Wl    = (IF t > mm THEN 0 ELSE Wl)
           DnSum = DnSum + (Rx * V2 * V * (1 - Wb))
           Dn[t] = DnSum
           Bv[t] = Wb
           SPSum = DC[t] * ((aQx[t] * V1 * Wo) + Wl) * Rx * V2
           SPD   = SPD + SPSum
           SPSum = PC[t] * aDx[t] * V1 * Wo * Rx * V2
           SPP   = SPP + SPSum
           /*-- SPSum = AC[t] * (Waccrat / 1000) * Rx * V2*/
           SPSum = AC[t] * (Waccrat / 1000) /**/
           SPA   = SPA + SPSum
           SPSum = AC2[t] * (Waccrat2 / 1000) /**/
           SPA2  = SPA2 + SPSum
           /*-- SPSum = WC[t] * (Wwarate / 1000) * Rx * V2*/
           SPSum = WC[t] * (Wwarate / 1000) /**/
           SPW   = SPW + SPSum.


/*IF gl_develop THEN DO:
 MESSAGE "Dn[t]: " Dn[t] SKIP.
END.*/
           
    ASSIGN Px_1 = Px
           Rx_1 = Rx.
END.

ASSIGN Wl  = 0 /*T-STRALP.AddLoading / 1000*/
       SPD = SPD - (WDthRsrv * Wo)
       SPP = SPP - (WPTDRsrv * Wo)
       SPA = SPA - WAccRsrv /**/
       SPW = SPW - WWarRsrv.  /**/
/*
IF gl_develop  THEN DO:
    MESSAGE "spd: " spd SKIP
            "spp: " spp.
END.
*/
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
        ResEND  = 0
        ResBegD = 0
        ResBegP = 0
        ResBegA = 0
        ResBegW = 0.
              
DO t = MAX(mm,1) TO 1 BY -1:         /* Year of Insurance*/
    ASSIGN mt   = MAX(MIN(nt,t),1)
           ma   = MAX(MIN(na,t),1)
           ma2  = MAX(MIN(na2,t),1)
           mw   = MAX(MIN(nw,t),1)
           APD  = SPD / Dn[t]
           MLD  = 1
           APP  = SPP / Dn[mt]
           MLP  = 1
           APA  = SPA / ma
           APA2 = SPA2 / ma2
           APW  = SPW / mw
           /*APA = SPA / Dn[ma] 
           APW = SPW / Dn[mw]*/
           APm  = APD + APP + APA + APA2 + APW.
    

    IF t > mm THEN ASSIGN APm  = 0
                          APD  = 0
                          APP  = 0
                          APA  = 0
                          APA2 = 0
                          APW  = 0.
    lLoop = FALSE.
    DO tt = 1 TO nn:
        ASSIGN APt = 0
               Af  = 0.
        
        /*........................... Death ............................*/
        IF tt <= t THEN ASSIGN APt = APD * EXP(vp,(tt - 1))
                              Af  = (((APD + Wddctfee) * EXP(vp,(tt - 1))) * (1 - (((1 - Bv[tt]) / Wo) / MLD))) + (DC[t] * Wl / Wo) - Wddctfee
                              Af0 = (IF tt = 1 THEN Af ELSE Af0).
        ASSIGN Wv1 = V1.
        IF t > mm THEN ASSIGN APt = 0
                              Af  = 0.
        
        ASSIGN ResEndPY = ( IF tt = 1 THEN WDthRsrv ELSE (ResBegD[tt - 1] * (1 + ti))).
        ASSIGN ResBegD[tt] = (ResEndPY + APt - Af - (DC[tt] * aQx[tt] * Wv1 ) ) * (1 / (1 - aQx[tt])).
        /*........................... PTD......................................*/
        ASSIGN APt = 0
               Af  = 0.
        IF tt <= t THEN ASSIGN APt = APP * EXP(vp,(tt - 1))
                               /*Af  =(APt  * ( 1 - ( (1 - Bv[tt]) / MLP)))*/
                               Af  =(APt  * ( 1 - (((1 - Bv[tt]) / Wo) / MLP)))
                               Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
        
        ASSIGN Wv1 = V1.
        IF tt > mt THEN ASSIGN APt = 0
                               Af  = 0.
                              
        ASSIGN ResEndPY = (IF tt = 1 THEN WPTDRsrv ELSE (ResBegP[tt - 1] * (1 + ti)))
               ResBegP[tt] = (ResEndPY + APt - Af - (PC[tt] * aDx[tt] * Wv1 ) ) * (1 / (1 - aQx[tt])).

        /* War  ACC*/
        /*........................... ACC ...............................*/
        ASSIGN APt = 0
              Af  = 0
              Af0 = 0.
        /*IF tt <= t  THEN ASSIGN APt = APA * EXP(vp,(tt - 1))
                               Af  = (APt * Bv[tt])
                               Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
        IF tt > ma THEN ASSIGN APt = 0
                              Af  = 0.*/
        IF tt <= t THEN DO:
          IF tt <= ma  THEN ASSIGN APt = APA.
          IF tt <= ma2 THEN ASSIGN APt = APt + APA2.
        END.
        ASSIGN ResEndPY = (IF tt=1 THEN WAccRsrv ELSE (ResBegA[tt - 1] * (1 + ti))).
        ASSIGN ResBegA[tt] = (ResEndPY + APt - Af - ((AC[tt] * (Waccrat / 1000)) + (AC2[tt] * (Waccrat2 / 1000)) ) ) * (1 / (1 - aQx[tt])).
        /*........................... WAR ....................................*/
        ASSIGN APt = 0
              Af  = 0.
        IF tt <= t THEN ASSIGN APt = APW * EXP(vp,(tt - 1))
                              /*Af  =(APt  * Bv[tt])*/
                              Af  = 0
                              Af0 = Af0 + (IF tt = 1 THEN Af ELSE 0).
        IF tt > mw  THEN ASSIGN APt = 0
                               Af  = 0.
        ASSIGN ResEndPY = ( IF tt = 1 THEN WWarRsrv ELSE (ResBegW[tt - 1] * (1 + ti)))
              ResBegW[tt] = (ResEndPY + APt - Af - (WC[tt] * (Wwarate / 1000) ) ) * (1 / (1 - aQx[tt]))
              ResBeg[tt]  = ResBegD[tt] + ResBegP[tt] + ResBegA[tt] + ResBegW[tt]
              ResEND[tt]  = ResBeg[tt] * (1 + ti).
        /*War  ACC */
        /*
        IF NOT T-STRALP.AllowNegativeRsrv AND ROUND(ResEND[tt],2) < - Alow_neg  THEN DO:
            ASSIGN lLoop = TRUE.
            LEAVE.
        END.
        */
    END.
   IF NOT lLoop THEN LEAVE.
END.

ASSIGN mm = (IF t = 1 AND mm = 0 THEN 0 ELSE t).

/*................   Proceed   ..........*/
RUN Comput_Prm(1).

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
        TEAloc = (WDthRsrv + WPTDRsrv + WAccRsrv + WWarRsrv) 
        TAloc  = (TEAloc / (1 + ti)).

 ASSIGN PC_Ret = "".
 DO t = 1 TO nn:
    ASSIGN  APD  = (IF t <= mm  THEN APD  ELSE 0)
            APP  = (IF t <= mt  THEN APP  ELSE 0)
            APA  = (IF t <= ma  THEN APA  ELSE 0)
            APA2 = (IF t <= ma2 THEN APA2 ELSE 0)
            APW  = (IF t <= mw  THEN APW  ELSE 0)
            Wrd  = (IF t <= mm  THEN Wrd  ELSE 0)
            Wrp  = (IF t <= mt  THEN Wrp  ELSE 0)
            Wra  = (IF t <= ma  THEN Wra  ELSE 0)
            Wra2 = (IF t <= ma2 THEN Wra2 ELSE 0)
            Wrw  = (IF t <= mw  THEN Wrw  ELSE 0).
     /*
     IF t > 1 AND  vp > 1 THEN DO:
        ASSIGN APD  = (APD  - Wrd)  * vp
               APP  = (APP  - Wrp)  * vp
               APA  = (APA  - Wra)  * vp
               APA2 = (APA2 - Wra2) * vp
               APW  = (APW  - Wrw)  * vp.
        RUN Comput_Prm(t).
     END.
     */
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

     ASSIGN Af     = (IF Apm = 0 THEN 0 ELSE Af)
            SARt   = MAX(DC[t] - (ResBeg[t] / V1 ), 0)
            RSKt   = (SARt  * aQx[t] * V1) + (PC[t] * aDx[t] * V1) + (AC[t] * (Waccrat / 1000) ) + (AC2[t] * (Waccrat2 / 1000) ) + (WC[t] * (Wwarate / 1000)) /**/
            Aloc   = APm - (Af + RSKt)
            TAloc  = (Taloc * (1 + ti)) + Aloc
            TEaloc = (TEaloc + Aloc) * (1 + ti).
IF T = 1 THEN DO:
     ASSIGN T-TrmpDATA.TrmpAnlPrem = APM
            T-TrmpDATA.TrmpFrqPrem = APM
            T-TrmpDATA.TrmpDTHRate = RPD
            T-TrmpDATA.TrmpPTDRate = RPP
            T-TrmpDATA.TrmpDTHPrem = APD
            T-TrmpDATA.TrmpPTDPrem = APP
            T-TrmpDATA.TrmpDTHRSRV = (ResBegD[t] * (1 + ti))
            T-TrmpDATA.TrmpPTDRSRV = (ResBegP[t] * (1 + ti))
            T-TrmpDATA.TrmpDTHSI   = DC[1]
            T-TrmpDATA.TrmpPTDSI   = PC[1].

     IF T-TrmpDATA.TrmpAnlPrem > 0 THEN DO:
        RUN Insur\Prod\ALP\GET_FrqPrm.p(BUFFER T-STRALP,T-TrmpDATA.TrmpAnlPrem,T-TrmpDATA.Pay_Frq,"",
                                        OUTPUT T-TrmpDATA.TrmpFrqPrem).
        /*IF T-TCHTBL.Year_Seq = 1 THEN DO:
           RUN GetMinPrm (T-CMPDATA.Pay_Frq,OUTPUT LD_Work).
           IF RETURN-VALUE <> "" OR T-TCHTBL.FrqPrm < LD_Work THEN DO:
              RETURN "Computed premium is " + STRING(T-TCHTBL.FrqPrm) + " , MINimum Premium is " + STRING(LD_Work).
           END.
        END.*/
     END.
END.
/*IF GL_DEVELOP THEN DO:
   MESSAGE "t: " t SKIP
           "dc: " dc[t] SKIP
           "pc: " pc[t] SKIP
           "APM: " APM SKIP
           "APD: " APD SKIP
           "APP: " APP SKIP
           "Af:  " AF SKIP 
           "SAR: " SARt SKIP 
           "RSKP: " RSKT SKIP 
           "ALOC: " ALOC SKIP
           "Rsvdth: " ResbegD[t] SKIP
           "Rsvptd: " Resbegp[t].
END.*/
     /*
     IF NOT T-STRALP.AllowNegativeRsrv AND t < nn AND 
       (ROUND(ResBeg[t],2) < - Alow_neg OR ROUND(TAloc,2) < - Alow_neg OR 
        ROUND(ResEND[t],2) < - Alow_neg OR ROUND(TEAloc,2) < - Alow_neg) THEN DO:

           ASSIGN PC_Ret = "Negative Reserve NOT allowed at year: " + STRING(t).
           LEAVE.
     END.

     IF t = nn  AND (ROUND(ResBeg[t],2) > Alow_neg   OR ROUND(TAloc,2) >    Alow_neg  OR
                     ROUND(ResEND[t],2) > Alow_neg   OR ROUND(TEAloc,2) >   Alow_neg  OR
                     ROUND(ResBeg[t],2) < - Alow_neg OR ROUND(TAloc,2)  < - Alow_neg  OR
                     ROUND(ResEND[t],2) < - Alow_neg OR ROUND(TEAloc,2) < - Alow_neg) THEN DO:
        ASSIGN PC_Ret = "Negative Reserve NOT allowed at lASt year: " + STRING(t).
     END.
     
     ASSIGN TAPM  = TAPM  + APM
            TAPD  = TAPD  + APD
            TAPP  = TAPP  + APP
            TAPA  = TAPA  + APA + APA2
            TAPW  = TAPW  + APW
            TAF   = TAF   + Af
            TRSK  = TRSK  + RSKt
            CAloc = CAloc + Aloc.
      */      
 END.
/*
ASSIGN nResult = TAF + TRSK + CAloc
       nDIFf   = (TAPD + TAPP + TAPA + TAPW) - nResult.
IF ROUND(nDIFf,2) <> 0 THEN 
    ASSIGN PC_Ret = "Difference bet0ween Total premiums and (risk,fees,allocation)".
*/
RETURN PC_Ret.


/* Internal Procedures -------------------------------------------------------------------------------------------------------------------*/
/* Compute Minimum Premium ---------------------------------------------------------------------------------------------------------------*/
/*
PROCEDURE CmpMinPrm:
    DEFINE INPUT  PARAMETER Pfrq    AS CHAR NO-UNDO.
    DEFINE OUTPUT PARAMETER PMinPrm AS DEC  NO-UNDO.
    
    DEFINE VAR FrqChg      AS CHAR NO-UNDO.
    DEFINE VAR MinPrm      AS DEC  NO-UNDO.
    DEFINE VAR LD_Work     AS DEC  NO-UNDO.
    DEFINE VAR Nfrq        AS INT  NO-UNDO.
    
    ASSIGN  MinPrm      = T-STRALP.MinRegularPrmYear
            Nfrq        = 1.
    
    IF Pfrq = "H" THEN
       ASSIGN FrqChg = T-STRALP.FrqChargesHalfYearly
              MinPrm = T-STRALP.MinRegularPrmHalfYear
              Nfrq   = 2.
    IF Pfrq = "Q" THEN
       ASSIGN FrqChg = T-STRALP.FrqChargesQuarterly
              MinPrm = T-STRALP.MinRegularPrmQuarter
              Nfrq   = 4.
    IF Pfrq = "M" THEN
       ASSIGN FrqChg = T-STRALP.FrqChargesMonthly
              MinPrm = T-STRALP.MinRegularPrmMonth
              Nfrq   = 12.
    
    IF Nfrq <> 1 THEN DO:
       RUN Insur\ComputeFees.p(100,FrqChg, 2, OUTPUT LD_Work).
       IF RETURN-VALUE <> "" THEN ASSIGN LD_Work = 0.
       ASSIGN LD_Work = 1 + (LD_Work / 100)
              MinPrm  = ROUND(((MinPrm * Nfrq) / LD_Work), 0).
    END.
    ASSIGN MinPrm  = 0
           PMinPrm = MAX(MinPrm,T-CMPDATA.Anl_Premium).

    RETURN "".
END PROCEDURE.
*/
/* Get Minimum Premium -------------------------------------------------------------------------------------------------------------------*/
/*
PROCEDURE GetMinPrm:
    DEFINE INPUT PARAMETER Pfrq AS CHAR NO-UNDO.
    DEFINE OUTPUT PARAMETER PMinPrm AS DEC NO-UNDO.
    
    DEFINE VAR  FrqChg      AS CHAR NO-UNDO.
    DEFINE VAR  MinPrm      AS DEC  NO-UNDO.
    DEFINE VAR  LD_Work     AS DEC  NO-UNDO.
    DEFINE VAR  Nfrq        AS INT  NO-UNDO.
    
    ASSIGN  MinPrm      = T-STRALP.MinRegularPrmYear.
    IF Pfrq = "H" THEN
       ASSIGN MinPrm = T-STRALP.MINRegularPrmHalfYear.
    IF Pfrq = "Q" THEN
       ASSIGN MinPrm = T-STRALP.MINRegularPrmQuarter.
    IF Pfrq = "M" THEN
       ASSIGN MinPrm = T-STRALP.MINRegularPrmMonth.

    ASSIGN PMinPrm = MinPrm.

    RETURN "".
END PROCEDURE.
*/
/* QX RATES ------------------------------------------------------------------------------------------------------------------------------*/
PROCEDURE QX_Rates:
    DEFINE INPUT  PARAMETER Lins        AS INT NO-UNDO.
    DEFINE INPUT  PARAMETER Lyr         AS INT NO-UNDO.
    DEFINE OUTPUT PARAMETER LDthRate    AS DEC NO-UNDO.
    DEFINE OUTPUT PARAMETER LPTDRate    AS DEC NO-UNDO.
    
    DEFINE VAR LD_Dth       AS DEC NO-UNDO.
    DEFINE VAR LD_PTD       AS DEC NO-UNDO.
    DEFINE VAR LD_rat       AS DEC NO-UNDO.
    DEFINE VAR lage         AS DEC NO-UNDO.
    DEFINE VAR lrnwload     AS DEC NO-UNDO.

    ASSIGN LD_Dth = 0
           LD_PTD = 0
           lage   = T-TrmpDATA.InsAge[Lins] + Lyr - 1.
    RUN Insur\PROD\ALP\GetQxRat1.p("1",T-STRALP.QxDxRateTbl,Lage,T-TrmpDATA.GENDer[Lins],1,OUTPUT LD_Dth).
    IF RETURN-VALUE <> "" THEN RETURN "Error in death Rates".

    IF T-TrmpDATA.ptd_cvr[lins] <> "" AND T-TrmpDATA.ptd_cvr[lins] <> T-STRALP.CILLCoverCode THEN DO:
       RUN Insur\PROD\ALP\getqxrat1.p("2",T-STRALP.QxDxRateTbl,Lage,T-TrmpDATA.GENDer[Lins],1,OUTPUT LD_PTD).
       IF RETURN-VALUE <> "" THEN RETURN "Error in PTD Rates".
    END.
    IF T-TrmpDATA.ptd_cvr[lins] <> "" AND T-TrmpDATA.ptd_cvr[lins] = T-STRALP.CILLCoverCode THEN DO:
       RUN Insur\PROD\ALP\getqxrat1.p("3",T-STRALP.QxDxRateTbl,Lage,T-TrmpDATA.GENDer[Lins],1,OUTPUT LD_PTD).
       IF RETURN-VALUE <> "" THEN RETURN "Error in Critical Illness Rates".
    END.
    
    IF T-STRALP.MedimLoading THEN DO:
       RUN Insur\PROD\ALP\getqxrat1.p("1",T-STRALP.QxDxRateTbl,(Lage + 1),T-TrmpDATA.GENDer[Lins],1,OUTPUT LD_rat).
       IF RETURN-VALUE <> "" or LD_rat = 0 THEN LD_rat = LD_Dth.
       ASSIGN LD_Dth = (LD_Dth + LD_rat) / 2.
    END.

    IF Lage >= T-STRALP.TrmpMaxTrmPtdAge THEN ASSIGN LD_PTD = 0.
    lrnwload = 0.

    /*IF T-CMPDATA.SAR_TYPE = "YES" THEN DO:
       lrnwload = T-STRALP.RenewMultiRate.
    END.*/

    ASSIGN LD_Dth = LD_Dth * (1 + ((T-STRALP.DeathLoadingRate + lrnwload)/ 100))
           LD_PTD = LD_PTD * (1 + ((T-STRALP.PTDLoadingRate + lrnwload)  / 100))
           LD_Dth = LD_Dth * (1 + (T-TrmpDATA.DthSubr[Lins]   / 100))
           LD_PTD = LD_PTD * (1 + (T-TrmpDATA.PtdSubr[Lins]   / 100)).
           LD_Dth = LD_Dth + (IF (Lyr + WPolYear) <= T-TrmpDATA.AddSubryr[Lins] THEN T-TrmpDATA.AddSubr[Lins] ELSE 0).

    ASSIGN LDthRate = LD_Dth
           LPTDRate = LD_PTD.

RETURN "".

END PROCEDURE.

/* Compute Premium -----------------------------------------------------------------------------------------------------------------------*/
PROCEDURE Comput_Prm:
    DEFINE INPUT PARAMETER Pi AS INT NO-UNDO.

    DEFINE VARIABLE WRPP     AS DEC NO-UNDO.
    DEFINE VARIABLE WRnd_Up1 AS DEC NO-UNDO.
    DEFINE VARIABLE WRnd_Up2 AS DEC NO-UNDO.
    DEFINE VARIABLE Won_rate AS INT NO-UNDO.

    ASSIGN Won_rate = 2
           Wrd      = ROUND(APD,6)
           Wrp      = ROUND(APP,6)
           Wra      = ROUND(APA,6)
           Wra2     = ROUND(APA2,6)
           Wrw      = ROUND(APW,6).

    IF DC[Pi] > 0 THEN ASSIGN RPD = ROUND((APD * 1000 / DC[Pi]) , 6).
    ELSE ASSIGN RPD = 0.

    IF APD > 0 AND WimDth_Rat > RPD THEN DO:
       ASSIGN RPD = WimDth_Rat
              APD = ROUND((RPD * DC[Pi]) / 1000,6).
    END.

    IF PC[Pi] > 0 THEN ASSIGN RPP = ROUND((APP * 1000 / PC[Pi]) , 6).
    ELSE ASSIGN RPP = 0.
    IF WiPTD_Rat > 0 AND APP > 0 THEN DO:
       ASSIGN WRPP = ROUND((RPD * WiPTD_Rat / 100),6).
       /*IF WRPP > RPP THEN*/ RPP = WRPP.
       ASSIGN APP = ROUND((RPP * PC[PI]) / 1000,6).
    END.
    IF APP > 0 AND WimPTD_Rat > RPP THEN DO: 
       ASSIGN RPP = WimPTD_Rat
              APP = ROUND((RPP * PC[PI]) / 1000,6).
    END.

    IF AC[PI] > 0 THEN ASSIGN RPA = ROUND((APA * 1000 / AC[Pi]) , 6).
    ELSE ASSIGN RPA = 0.
    IF AC2[PI] > 0 THEN ASSIGN RPA2 = ROUND((APA2 * 1000 / AC2[Pi]) , 6).
    ELSE ASSIGN RPA2 = 0.
    IF WC[PI] > 0 THEN ASSIGN RPW = ROUND((APW * 1000 / WC[Pi]) , 6).
    ELSE ASSIGN RPW = 0.

    ASSIGN WRnd_Up2 = 0
           RPD      = ROUND(RPD  + WRnd_Up2,4)
           RPP      = ROUND(RPP  + WRnd_Up2,4)
           RPA      = ROUND(RPA  + WRnd_Up2,4)
           RPA2     = ROUND(RPA2 + WRnd_Up2,4)
           RPW      = ROUND(RPW  + WRnd_Up2,4)
           APD      = ROUND(((RPD  * DC[Pi])   / 1000),2)
           APP      = ROUND(((RPP  * PC[Pi])   / 1000),2)
           APA      = ROUND(((RPA  * AC[Pi])   / 1000),2)
           APA2     = ROUND(((RPA2 * AC2[Pi])  / 1000),2)
           APW      = ROUND(((RPW  * WC[Pi])   / 1000),2).

    ASSIGN APm  = APD + APP + APA + APA2 + APW
           Wfix = FALSE.
    IF Pi = 1 AND (WMinPrem > APm OR (APm - WMinPrem) <= 1) THEN DO:
       ASSIGN Apm   = WMinPrem
              APD   = APm - (APP + APA + APA2 + APW)
              Wfix  = TRUE.
    END.
    IF APm <> ROUND(APm + WRnd_Up2,0) THEN DO:
       ASSIGN APm   = ROUND(APm + WRnd_Up2,0)
              APD   = APm - (APP + APA + APA2 + APW)
              Wfix  = TRUE.
    END.
    
    /*IF Wfix AND DC[pi] > 0 THEN ASSIGN RPD = ROUND((APD * 1000 / DC[Pi]) , 4).*/

    ASSIGN  Wrd  = APD  - Wrd
            Wrp  = APP  - Wrp
            Wra  = APA  - Wra
            Wra2 = APA2 - Wra2
            Wrw  = APW  - Wrw
            Wr   = Wrd  + Wrp + Wra + Wra2 + Wrw.

RETURN "".

END PROCEDURE.
