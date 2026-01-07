DEF INPUT PARAM PI_SERNO  AS INT  NO-UNDO.
DEF INPUT PARAM LI_SRCPIN AS CHAR NO-UNDO.
DEF INPUT PARAM LC_TYPE   AS CHAR NO-UNDO.

&SCOPED-DEFINE PRODUCT-TABLE    PSMADEP
&SCOPED-DEFINE TEMPLATE-KEY     "_$PAG"
&SCOPED-DEFINE MAX-CHAR-SIZE    800
&SCOPED-DEFINE MAX-NBR-LINES    20
&SCOPED-DEFINE MODULE           PSMADEP
&SCOPED-DEFINE MAIN-TABLE       PSMADEP
&SCOPED-DEFINE GROUPPA          yes
&SCOPED-DEFINE CVR-DTH           "DTH"
&SCOPED-DEFINE CVR-PTD           "PTD"
&SCOPED-DEFINE CVR-MED           "MED"
&SCOPED-DEFINE CVR-DI            "IND" /*Daily Indemnity */
&SCOPED-DEFINE TO-LIMITS-RATE   (XLD_PolCurRate / XLD_LimCurRate)
&SCOPED-DEFINE TO-POLICY-RATE   (XLD_LimCurRate / XLD_PolCurRate)

DEF BUFFER B-Psmadep  FOR Psmadep.
DEF BUFFER BT-PSMADEP FOR Psmadep.   

DEF VAR P_Action            AS CHAR   NO-UNDO INIT "Edit". /*Necessary for the SMALIB.i include*/
DEF VAR LC_Product          AS CHAR   NO-UNDO.             /*Necessary for the SMALIB.i include*/
DEF VAR LI_PIN              AS INT    NO-UNDO.              /*Necessary for the SMALIB.i include*/
DEF VAR LC_PINName          AS CHAR   NO-UNDO.             /*Necessary for the SMALIB.i include*/
DEF VAR LI_NBRERR           AS INT    NO-UNDO.             /*Necessary for the SMALIB.i include*/
DEF VAR LC_Message          AS CHAR   NO-UNDO.             /*Necessary for the SMALIB.i include*/
DEF VAR LI_RISKNO           AS INT    NO-UNDO INIT 1.      /*Necessary for the SMALIB.i include*/
DEF VAR LD_INSDOB           AS DATE   NO-UNDO.
DEF VAR LC_OccupClass       AS CHAR   NO-UNDO.
DEF VAR LD_SumInsured       AS DEC    NO-UNDO.
DEF VAR LL_WeeklyIncome     AS LOG    NO-UNDO.
DEF VAR LI_AnnIncome        AS INT    NO-UNDO.
DEF VAR LI_DailyIncome      AS INT    NO-UNDO.
DEF var LL_OverrideRates    AS LOG    NO-UNDO.
DEF VAR LI_Age              AS INT    NO-UNDO.
DEF VAR LD_DthRate          AS DEC    NO-UNDO.
DEF VAR LD_ADR              AS DEC    NO-UNDO.
DEF VAR LC_Yvalue           AS CHAR   NO-UNDO.
DEF VAR Li_XValue           AS INT    NO-UNDO.
DEF VAR Li_Count            AS INT    NO-UNDO.
DEF VAR LL_PTDCover         AS LOG    NO-UNDO.
DEF VAR LD_WIM              AS DEC    NO-UNDO.
DEF VAR ll_Error            AS LOG    NO-UNDO INIT NO.
DEF VAR LD_WLS              AS DEC    NO-UNDO.
DEF VAR LD_WLI              AS DEC    NO-UNDO.
DEF VAR LC_CoverList        AS CHAR   NO-UNDO.
DEF VAR i                   AS INT    NO-UNDO.
DEF VAR ld_Rates            AS DEC    NO-UNDO EXTENT 4.
DEF var LD_PTD              AS DEC    NO-UNDO.  
DEF VAR LD_MXR              AS DEC    NO-UNDO.
DEF VAR LD_DIR              AS DEC    NO-UNDO.
DEF VAR LD_WDL              AS DEC    NO-UNDO.
DEF VAR Li_AccPrem          AS INT    NO-UNDO.
DEF VAR Li_DiPrem           AS INT    NO-UNDO.
DEF VAR Li_PTDPrem          AS INT    NO-UNDO.
DEF VAR ll_MedExp           AS LOG    NO-UNDO.
DEF VAR Li_MxPrem           AS INT    NO-UNDO.
DEF VAR LD_TotalPrem        AS DEC    NO-UNDO.
DEF VAR Ld_TotalDeathPrem   AS DEC    NO-UNDO.
DEF VAR Ld_TotalMedPrem     AS DEC    NO-UNDO.
DEF VAR Ld_TotalPTDPrem     AS DEC    NO-UNDO.
DEF VAR Ld_TotalDIPrem      AS DEC    NO-UNDO.
/*Save Record*/
DEF VAR Li_NbrIns           AS INT    NO-UNDO.
DEF VAR LD_FRate            AS DEC    NO-UNDO.
DEF VAR LD_Value            AS DEC    NO-UNDO.
DEF VAR LD_SI               AS DEC    NO-UNDO.
DEF VAR LC_DIncome          AS CHAR   NO-UNDO.
DEF VAR SB_DthRate          AS DEC    NO-UNDO.
DEF VAR SB_PTDRate          AS DEC    NO-UNDO.
DEF VAR SB_DIRate           AS DEC    NO-UNDO.
DEF VAR Lc_CurDesc          AS CHAR   NO-UNDO.
DEF VAR SB_MXRate           AS DEC    NO-UNDO.
DEF VAR nI                  AS INT    NO-UNDO.
DEF VAR nD                  AS DEC    NO-UNDO.
DEF VAR nC                  AS CHAR   NO-UNDO.
DEF VAR LL_AccumPIN         AS LOG    NO-UNDO.
DEF VAR LC_AccumList        AS CHAR   NO-UNDO.
DEF VAR LD_AccumSAR         AS DEC    NO-UNDO.
DEF VAR LD_CYConvRate       AS DEC    NO-UNDO.
DEF VAR LI_ROUNDTO          AS INT    NO-UNDO INIT 2.

DEF SHARED VAR LC_OriginalStatus  AS CHAR NO-UNDO.

{incl\TM-InitX.i}
{incl\GetProg.i}
{insur\prod\SNA\Pag-var.i NEW}                     /* Declare PAg Variables  */

FIND SysEnv  WHERE SysEnv.Co_No    = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAIL SysEnv THEN RETURN "PSMADEP -  SYSENV NOT AVAILABLE-POLICY SERIAL NUMBER " +  STRING(PI_SERNO).

FIND Polcom WHERE Polcom.Pol_SerNo = PI_SERNO NO-ERROR.
IF NOT AVAIL Polcom  THEN RETURN "PSMADEP - POLCOM RECORD NOT FOUND :SERIAL NUMBER" + STRING(PI_SERNO).

FIND Product WHERE Product.Product = Polcom.Product NO-LOCK NO-ERROR.
IF NOT AVAIL PRODUCT THEN
    RETURN   "PSMADEP - PRODUCT " + POLCOM.PRODUCT  + "DOES NOT EXIST. POLICY SERIAL NUMBER " + 
    POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).

FIND PRODSTR WHERE PRODSTR.PRODUCT = POLCOM.PRODUCT 
               AND PRODSTR.STR_NO  = POLCOM.STR_NO NO-LOCK NO-ERROR.
IF NOT AVAIL PRODSTR THEN RETURN "PSMADEP -  PRODUCT STRATEGY NOT AVAILABLE " + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).

FIND Persons WHERE Persons.Pin = Polcom.InsPin NO-LOCK NO-ERROR.
IF NOT AVAIL PERSONS THEN RETURN "PSMADEP -  Persons NOT AVAILABLE " + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).

{insur\prod\SMADef.i}    /* Definitions for SMA Programs */
{insur\prod\SMAMain.i}
    /*MESSAGE POLCOM.PRODUCT SKIP Polcom.Policy_no SKIP RETURN-VALUE .*/
IF RETURN-VALUE <> "" THEN RETURN  RETURN-VALUE.
{insur\prod\SMALIB.i}    /* SMA Common Library */
{insur\prod\SMALIB01.i} 

FIND Currency WHERE Currency.Cur_Code =  {&BASIC-CUR} NO-LOCK NO-ERROR.
IF NOT AVAIL Currency  THEN DO:
   RETURN "Error in Basic Currency".
END. 

FIND Currency WHERE Currency.Cur_Code = Polcom.Cur_Code NO-LOCK NO-ERROR.
IF NOT AVAIL Currency  THEN DO:
   RETURN "Error in Currency".
END.

/*Validate Data*/
FOR EACH PSMADEP WHERE Psmadep.Pol_Serno = PI_SERNO NO-LOCK BREAK BY PsmaDep.Dep_No:
    
    ASSIGN Ld_InsDob = DATE(MAX(Psmadep.Dob_Month,1),MAX(Psmadep.Dob_Day,1),Psmadep.Dob_Year) .
    IF LD_InsDOB = ? THEN DO:
        RETURN ("Undefined Date of Birth").
    END.
   
    /*** Validate OCCUPATION CLASS ***/
    ASSIGN LC_OccupClass = Psmadep.OccupClass.
    IF INDEX("12345",LC_OccupClass) = 0 THEN DO:
        RETURN ("Undefined Occupation Class").
    END.
             
    /*** Validate DEATH SUM INSURED ***/
    ASSIGN LD_SumInsured = Psmadep.DTHSI.
    IF LD_SumInsured = 0 THEN DO:
        RETURN ("Undefined Death Sum Insured").
    END.
                        
    /*** Validate WEEKLY INCOME ***/
    ASSIGN LL_WeeklyIncome = Psmadep.DailyIncome
           LI_AnnIncome    = Psmadep.AnnIncome
           LI_DailyIncome  = Psmadep.DailyInd.
    IF LL_WeeklyIncome THEN DO:
        IF LI_AnnIncome     = 0 OR LI_DailyIncome = 0 THEN DO:
            RETURN ("Incomplete Daily Income Data").
        END.
    END.
    
    /*** SET WARNINGS ***/
    ASSIGN LL_OverrideRates = Psmadep.Substandard
           LD_DthRate       = Psmadep.DthRate
           LD_ADR           = Psmadep.DthRate
           LD_PTD           = Psmadep.PTDRate
           LD_MXR           = Psmadep.MedRate
           LD_DIR           = Psmadep.DailyIncRate 
           Li_Age           = Psmadep.Age .

    IF NOT LL_OverrideRates THEN DO:
        
        ASSIGN LI_Work = POLCOM.Policy_Seq / 100.
        IF LI_Work = 0 THEN DO:            /* 1st year */
            IF LI_Age > PRODUCT.MaxEntryAge THEN
                RETURN ("Age > Maximum Entry Age (" + STRING(PRODUCT.MaxEntryAge,"99")+ ")").
        END.
        ELSE DO:
            IF LI_Age > PRODUCT.MaxCoverAge THEN
                RETURN ("Age > Maximum Cover Age (" + STRING(PRODUCT.MaxCoverAge,"99")+ ")").
        END.
        
        IF LI_Age < PRODUCT.MinEntryAge THEN
            RETURN ("Age < Minimum Entry Age (" + STRING(PRODUCT.MinEntryAge,"99")+ ")").
        
        /*** Validate PTD Cover     ***/
        ASSIGN LL_PTDCover = Psmadep.PTDCover.
        IF LL_PTDCover THEN DO:
            IF LI_Age > {&MAX-PTDAGE} THEN 
                RETURN ("PTD Maximum Age: " + STRING({&MAX-PTDAGE}, "99")).
        END.
        
        /*** Validate WEEKLY INCOME ***/
          /*
          IF LL_WeeklyIncome THEN DO:
             RUN GetItemValue ("WIM", ENTRY(INTEGER(LC_OccupClass), "A,B,C,D,X"), OUTPUT LD_WIM, INPUT-OUTPUT LL_Error).
             RUN GetItemValue ("WLS", ENTRY(INTEGER(LC_OccupClass), "A,B,C,D,X"), OUTPUT LD_WLS, INPUT-OUTPUT LL_Error).
             RUN GetItemValue ("WLI", ENTRY(INTEGER(LC_OccupClass), "A,B,C,D,X"), OUTPUT LD_WLI, INPUT-OUTPUT LL_Error).
            /* RUN GetItemValue ("WDL", string(li_Deductparam,"99"), OUTPUT LD_WDL, INPUT-OUTPUT LL_Error).*/
             ASSIGN LI_Work = MINIMUM(LD_WIM,  (LD_SumInsured * LD_WLS / 100))
                    LI_Work = MINIMUM(LI_Work, ((LI_AnnIncome / 52 / Li_NbrDays) * LD_WLI / 100))
                    Li_Work = ROUND(Li_Work  * {&To-Policy-Rate},0).
        
             IF LI_DailyIncome > LI_Work THEN
                RETURN ("Maximum Daily Income: " + TRIM(STRING(LI_Work, ">>>,>>>,>>>,>>9"))).
        
        
             IF LI_DailyIncome < {&MIN-DIBENEF}  THEN
                RETURN ("Minimum Daily Income: " + TRIM(STRING({&MIN-DIBENEF} , ">>>,>>>,>>>,>>9"))).
        
          END.  */
    END. /*Not LL_Overrides*/
    
    ASSIGN Li_AccPrem   = Psmadep.DTHPrem
           LL_PTDCover  = Psmadep.PTDCover
           Li_DiPrem    = Psmadep.DailyIncPrem
           Li_PTDPrem   = Psmadep.PTDPrem
           ll_MedExp    = Psmadep.MedCover
           Li_MxPrem    = Psmadep.MedPrem .
    
    IF Li_AccPrem = 0  THEN DO:
        RETURN ("Undefined Death Premium " ).
    END.
   
    IF LL_PTDCover AND Li_PTDPrem = 0 THEN DO:
        RETURN ("Undefined PTD Premium " ).
    END.
    
    IF LL_WeeklyIncome AND Li_DiPrem = 0  THEN DO:
        RETURN ("Undefined TPD Premium " ).
    END.
    
    IF LL_MedExp AND Li_MxPrem = 0 THEN DO:
        RETURN ("Undefined Medical Premium").
    END.
    
    ASSIGN  LD_TotalPrem      = 0
            Ld_TotalDeathPrem = 0
            Ld_TotalMedPrem   = 0
            Ld_TotalPTDPrem   = 0
            Ld_TotalDIPrem    = 0 .
    
    FOR EACH BT-PSMADEP WHERE NOT (BT-PSMADEP.Cancelled)  NO-LOCK:
        ASSIGN Ld_TotalDeathPrem =  Ld_TotalDeathPrem + BT-Psmadep.DthPrem
               Ld_TotalMedPrem   =  Ld_TotalMedPrem   + BT-Psmadep.MedPrem
               Ld_TotalPTDPrem   =  Ld_TotalPTDPrem   + BT-Psmadep.PTDPrem
               Ld_TotalDIPrem    =  Ld_TotalDIPrem    + BT-Psmadep.DailyIncPrem.
    END. 

    ASSIGN Ld_TotalPrem =  Ld_TotalPrem + Ld_TotalDeathPrem + Ld_TotalMedPrem + Ld_TotalPTDPrem + Ld_TotalDIPrem.
    
    IF PRODSTR.MinPremium > 0 AND Ld_TotalPrem < PRODSTR.MinPremium THEN
        RETURN ("Total Premium < Min.Premium"). 
    
    /*Save Record*/
    ASSIGN SB_DthRate  = Psmadep.SBDthRate
           SB_PTDRate  = Psmadep.SBPTDRate
           SB_DIRate   = Psmadep.SBDIRate
           Lc_CurDesc  = Currency.Cur_Short
           SB_MXRate   = Psmadep.SBMedRate.
    
    Li_NbrIns = Li_NbrIns + 1 .
    
    /* ACCIDENT DEATH Cover */
    IF Psmadep.CANCELLED  THEN NEXT.
    
    ASSIGN LD_Si    = PSMADEP.DthSI /*cel*/
           LD_FRate = ROUND(PSMADEP.DthRate * (1 + (PSMADEP.SBDthRate / 100)), 3)
           LD_Value = ROUND(PSMADEP.DthSI * LD_FRate / 1000 , 0)
           LC_Work  = "0,0,0," +
                      (IF SB_DthRate > 0 
                          THEN (" - Substandard " + STRING(SB_DthRate, ">>9.99%") + chr(13) + chr(10))
                          ELSE "").
      RUN SetCover ({&CVR-DTH}, LD_SI, LD_FRate, LD_Value, LC_Work).

    /* PTD ACCIDENT Cover */
    IF PSMADEP.PTDRate > 0 THEN
        ASSIGN LD_FRate = ROUND(PSMADEP.PTDRate * (1 + (PSMADEP.SBPTDRate / 100)), 3)
               LD_Value = ROUND(PSMADEP.DthSI * LD_FRate / 1000,0)
               LD_SI    = PSMADEP.DthSI
               LC_Work  = "0,0,0," +
                         (IF SB_PTDRate > 0 
                             THEN (" - Substandard " + STRING(SB_PTDRate, ">>9.99%"))
                             ELSE "").
    ELSE
        ASSIGN LD_FRate = 0
               LD_Value = 0
               LD_SI    = 0 
               LC_Work = "0,0,0,".
     
    RUN SetCover ({&CVR-PTD}, LD_SI, LD_FRate, LD_Value, LC_Work).
         
    /* TPD - Daily Income Cover */
    IF PSMADEP.DailyIncome THEN DO:
       ASSIGN LD_Value   = PSMADEP.DailyInd * 52 * Li_NbrDays
              LD_FRate   = ROUND(PSMADEP.DailyIncRate * (1 + (SB_DIRate / 100)), 2)
              LC_Work    = (IF SB_DIRate > 0 
                               THEN (" - Substandard " + STRING(SB_DIRate, ">>9.99%") + chr(13) + chr(10))
                               ELSE "").
       IF PSMADep.DIDeduct = 0 THEN
          ASSIGN LC_DIncome = "0,0,0," + LC_Work.
       ELSE DO:
          ASSIGN LC_DIncome = "1,0," + 
                     TRIM(STRING(PSMADEP.DIDeduct * PSMADEP.DailyInd,">>>>>>>>9")) +
                     "," + LC_Work +
                     "- Deductible First " + TRIM(STRING(PSMADEP.DIDeduct,">9")) +
                     " Day(s) for a Daily Income of " + LC_CurDesc + " " +
                     TRIM(STRING(PSMADEP.DailyInd,">>>>>>>>9")) + ".".
       END.
       RUN SetCover ({&CVR-DI}, LD_Value, (LD_FRate * 10), PSMADEP.DailyIncPrem, LC_DIncome).
    END.
    ELSE
       RUN SetCover ({&CVR-DI}, 0, 0, 0, "0,0,0,"). 
    
    /* Medical Expenses Cover */
    IF PSMADEP.MedCover THEN DO:
       ASSIGN LD_FRate = ROUND(PSMADEP.MedRate * (1 + (SB_MXRate / 100)), 2)
              LD_Value = PSMADEP.MedSI
              LC_Work  = (IF SB_MXRate > 0 
                             THEN (" - Substandard " + STRING(SB_MXRate, ">>9.99%"))
                             ELSE "").
       IF PSMADEP.MedDeduct = 0 THEN
          ASSIGN LC_Work = "0,0,0," + LC_Work.
       ELSE
          ASSIGN LC_Work = "1,0," + 
                           TRIM(STRING(PSMADEP.MedDeduct,">>>>>>>>9")) + "," + LC_Work
                           + "-With a Deductible of " + string(PSMADEP.MedDeduct) +  " days. ".
       RUN SetCover ({&CVR-MED}, LD_Value, (LD_FRate * 10), PSMADEP.MedPrem, LC_Work).
    END.
    ELSE
       RUN SetCover ({&CVR-MED}, 0, 0, 0, "0,0,0,").
   
    ASSIGN  LI_RiskNo = Psmadep.Dep_no + 1 .
    RUN CreateCovers (LC_OccupClass).
       
    /* Update: a) Errors Record      in POLSPCL and
                   b) Beneficiary Clause in POLSPCL */
    RUN UpdateError.
    
    IF RETURN-VALUE = "ERROR" THEN
        RETURN "ERROR".
    IF LAST-OF(Psmadep.Dep_No) THEN DO:
        ASSIGN Polcom.Nbr_Risks = li_NbrIns /*Li_RiskNo */  .
    END.
END.               /*for each*/

RUN VALUE(GETPROGRAM("INSUR\validprp.P",gl_develop)) (BUFFER polcom, BUFFER product, BUFFER prodstr, BUFFER sysenv,
                     3, TRUE, OUTPUT nI, OUTPUT nD, OUTPUT nC) .
ASSIGN POLCOM.Status_Code = nC.
IF nC >= "5" THEN DO:
    RUN DistributeRisk.
    
    IF RETURN-VALUE = "" THEN DO:
        RUN CheckCessions.
        ASSIGN POLCOM.UW_Eval = 5.    /* Very Good */
        RUN UpdateError.
    END.
END.

IF POLCOM.Status_Code = "9" AND LC_Type = "New" AND LOOKUP("POS-NOISSUE",Product.ProductScope) = 0  THEN DO:
    RUN VALUE(GETPROGRAM("insur\prod\pos\ISSUEPROPOSAL.P",gl_develop)) (POLCOM.POL_SERNO).
    IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    IF LC_OriginalStatus = "B" THEN DO: /*born dead */
        RUN VALUE(GetProgram("Insur\Prod\Pos\IssueBornDead.p",GL_Develop))(BUFFER Polcom).
        IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
    END.
END.
ELSE DO :
    IF LOOKUP("POS-NOISSUE",Product.ProductScope) > 0 AND LOOKUP(Polcom.STATUS_Code,"5,6,9") > 0 THEN
        RETURN "".  
    FIND Codes WHERE Codes.Tbl_Name = "_pol-status"
                 AND Codes.CODE     = Polcom.STATUS_Code NO-LOCK NO-ERROR.
    RETURN "Proposal was not issued: " + Codes.Eng_Full.
END.

RETURN "".

PROCEDURE InitialiseVariables:
    RUN GetParChar ("ACY" ,  OUTPUT {&BASIC-CUR}     ).   /*BASIC CUR CODE */
    RUN GetParDec  ("AD01",  OUTPUT {&MAX-ENTRYAGE}  ).   /*MAX ENTRY AGE */
    RUN GetParDec  ("AD02",  OUTPUT {&MAX-COVERAGE}  ).   /*MAX COVER AGE */
    RUN GetParChar ("ADIMC", OUTPUT {&DI-COVER}      ).   /*DAILY IND. COVER ALLOWED ? */
    RUN GetParChar ("ALOTH", OUTPUT {&OTHER-REL}     ).   /*ALLOW OTHER RELATIONS ?*/ /*NOT NEEDED IN THIS .W */
    RUN GetParChar ("ALPRT", OUTPUT {&PARENT-REL}    ).   /*ALLOW PARENTS ? */
    RUN GetParChar ("AMEDC", OUTPUT {&MED-COVER}     ).   /*ALLOW MED COVER ? */ 
    RUN GetParChar ("APTDC", OUTPUT {&PTD-COVER}     ).   /*ALLOW PTD cOVER ? */
    RUN GetParDec  ("CHAGE", OUTPUT {&CHILD-AGE}     ).   /* MAX AGE FOR CHILD CATEG */
    RUN GetParDec  ("CXPA",  OUTPUT {&MAX-PTDAGE}    ).   /*MAX PTD COVER AGE */
    RUN GetParDec  ("MINDI", OUTPUT {&MIN-DIBENEF}   ).   /* MINIMUM DAILY INCOME BENEFIT */
    RUN GetParDec  ("NBRCH", OUTPUT {&NBR-CHILD}     ).   /* NBR CHILDREN ALLOWED BEFORE THEY ARE EXTRA CHILDREN */
    RUN GetParDec  ("NBDYS", OUTPUT {&NBR-DAYS}      ).   /* Nbr of working days per week */
    ASSIGN {&MIN-DIBENEF} = {&MIN-DIBENEF} * {&To-Policy-Rate}.

RETURN "".

END PROCEDURE.
PROCEDURE CreateRecord :
    /*always return error */
    RETURN "CreateRecord-Error-PersonsID serial no " .
END PROCEDURE.

/*Reinsurance*/
{insur\DistributeRisk.i}
{insur\DistributePath.i}
{insur\DistPINAccum.i}
{insur\CheckCessions.i}
/**************************************************************************/
