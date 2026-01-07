FUNCTION Dyn-Func RETURNS Logical:
END.
/* define user-defined functions */

FUNCTION Pre_POLCOM RETURNS CHAR :
DEF BUFFER S-POLCOM         FOR POLCOM.
DEF BUFFER B-Polcom         FOR Polcom.
DEF VAR    LI_NEWSerNo      AS INT  NO-UNDO.
DEF VAR    I                AS INT  NO-UNDO.
DEF VAR    LC_Pyramid       AS CHAR NO-UNDO.
DEF VAR    LD_Com1Rate      AS DEC  NO-UNDO.
DEF VAR    LI_Com2Period    AS INT  NO-UNDO.
DEF VAR    LD_Com2Rate      AS DEC  NO-UNDO.
DEF VAR    LI_Com3Period    AS INT  NO-UNDO.
DEF VAR    LD_Com3Rate      AS DEC  NO-UNDO.
DEF VAR    Li_ROUND         AS INT  NO-UNDO.
DEF VAR    ll_FalseFleet    AS LOG  NO-UNDO.
DEF VAR    ll_CoCover       AS LOG  NO-UNDO.
DEF VAR    LC_MainProd      AS CHAR NO-UNDO.
DEF VAR    Li_FleetStr      AS INT  NO-UNDO.
DEF VAR    ll_fraction      AS LOG  NO-UNDO.
DEF VAR    LC_Schedule      AS CHAR NO-UNDO. 
DEF VAR    K                AS INT  NO-UNDO.
DEF VAR    Ld_Total         AS DEC  NO-UNDO.
DEF VAR    Li_LastSchedule  AS INT  NO-UNDO.
DEF VAR    Ld_LastSchedule  AS DATE NO-UNDO.

FIND POLCOM WHERE POLCOM.POL_SERNO = LI_SERNO NO-ERROR.
IF NOT AVAIL POLCOM  THEN RETURN "Pre-Polcom : POLCOM NOT AVAILABLE, Serial no" + STRING(Li_Serno).
LC_OriginalStatus = Polcom.STATUS_Code.
FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "Pre-Polcom  : Product " + POLCOM.PRODUCT + " NOT AVAILABLE, SERIAL NUMBER"
            + STRING(LI_SERNO).
FIND PRODSTR WHERE PRODSTR.PRODUCT = POLCOM.PRODUCT 
               AND PRODSTR.STR_NO  = (IF LL_UPDATEPOL THEN POLCOM.STR_NO ELSE PRODUCT.PROD_STR)  NO-LOCK NO-ERROR.
              
IF AVAILABLE PRODSTR  THEN DO:
    ASSIGN LC_Pyramid     = PRODSTR.Pyr_ID.
    IF Polcom.Com_Type = "" THEN
       ASSIGN LD_Com1Rate    = PRODSTR.Com1_Rate 
              LI_Com2Period  = PRODSTR.Com2_Period 
              LD_Com2Rate    = PRODSTR.Com2_Rate 
              LI_Com3Period  = PRODSTR.Com3_Period 
              LD_Com3Rate    = PRODSTR.Com3_Rate.
    ELSE 
       ASSIGN LD_Com1Rate    = PRODSTR.FCom1_Rate     
              LI_Com2Period  = PRODSTR.Com2_Period   
              LD_Com2Rate    = PRODSTR.FCom2_Rate     
              LI_Com3Period  = PRODSTR.Com3_Period   
              LD_Com3Rate    = PRODSTR.FCom3_Rate.    
END.
ELSE RETURN "Pre-Polcom :STRATEGY NOT AVAILABLE FOR PRODUCT  " + POLCOM.PRODUCT + " SERIAL NUMBER " + STRING(LI_SERNO).
IF NOT LL_UPDATEPOL  THEN DO:
    GET-POLSERNO:
    REPEAT:
       FIND LAST S-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
       IF NOT AVAILABLE S-POLCOM THEN
          ASSIGN LI_NEWSerNo  = 1.
       ELSE
          ASSIGN LI_NEWSerNo  = S-POLCOM.Pol_SerNo + 1 NO-ERROR.
       IF NOT ERROR-STATUS:ERROR AND
          LI_NEWSerNo > 0 THEN LEAVE GET-POLSERNO.
    END.
END.
ELSE ASSIGN LI_NEWSERNO = LI_SERNO. /* WE ARE UPDATING AN EXISTING POLCOM*/
FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                   AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                   AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-ERROR.
IF AVAILABLE T-ASSOCIATE THEN RETURN "Pre-Polcom:T-ASSOCIATE RECORD SHOULD NOT BE AVAILABLE AT THIS POINT:SOURCE PIN " + STRING(LI_SRCPIN) + 
    " ,SERIAL NUMBER: " + STRING(LI_SERNO)  .

CREATE T-ASSOCIATE.
ASSIGN T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
       T-ASSOCIATE.T-TYPE   = "POLSERNO"
       T-ASSOCIATE.T-FROM   = /*STRING(LI_SERNO)*/ STRING(Li_PolSernoTemp)
       T-ASSOCIATE.T-TO     = STRING(LI_NEWSERNO).
            
ASSIGN POLCOM.POL_SERNO = LI_NEWSERNO
       POLCOM.REC_TYPE = "0"
       POLCOM.PROPOSAL = POLCOM.POLICY_NO
       POLCOM.STR_NO   = (IF LL_UPDATEPOL THEN POLCOM.STR_NO ELSE PRODUCT.PROD_STR).

IF PRODUCT.FleetPolicy AND (DQ-LOOKUP("MainProd", PRODUCT.ProductScope,"","=,") <> "")THEN DO:
        ASSIGN LL_FalseFleet = YES
               LC_MainProd   = trim(DQ-LOOKUP("MainProd", PRODUCT.ProductScope,"","=,")). 
END.
IF DQ-LOOKUP("COCover", PRODUCT.ProductScope,"","=,") <> "" THEN DO:
    RETURN "Pre-Polcom Error CoCover in Product Scope".
END.

IF ll_FalseFleet THEN DO:
    IF LC_MainProd = "" THEN RETURN "Pre-Polcom Error  Main Prod is empty".

    FIND  B-Polcom WHERE B-Polcom.Product     = LC_MainProd
                     AND B-Polcom.Rec_Type    = "1" 
                     AND B-Polcom.STATUS_Code = "I"
                     AND B-Polcom.Cur_code    = Polcom.Cur_Code NO-LOCK NO-ERROR.
    IF NOT AVAIL B-Polcom THEN DO:
        RETURN "Pre-Polcom Error ,Mother Fleet Record was not found " + Polcom.Product .
    END.

    
    FIND LAST Fleetpol WHERE FleetPol.Rec_Type = "1" 
                         AND FleetPol.Product   = Lc_MainProd
                         AND FleetPol.Policy_No = B-Polcom.Policy_No NO-LOCK NO-ERROR.
    IF NOT AVAIL FleetPol THEN DO:
        RETURN "Pre-Polcom Error  FleetPol is not available ".
    END.
    ASSIGN Li_FleetStr = FleetPol.FleetSeq.

    FIND PRODSTR WHERE PRODSTR.Product = TRIM(B-POLCOM.Product) + "-" + TRIM(STRING(FLEETPOL.Pol_SerNo))
                   AND PRODSTR.Str_No = FLEETPOL.FleetSeq NO-LOCK NO-ERROR.
    IF AVAILABLE PRODSTR THEN 
        ASSIGN LC_Pyramid     = PRODSTR.Pyr_ID
               LI_Com2Period  = PRODSTR.Com2_Period 
               LI_Com3Period  = PRODSTR.Com3_Period   .
    IF Polcom.Com_Type = "" THEN
       ASSIGN LD_Com1Rate    = PRODSTR.Com1_Rate 
              LD_Com2Rate    = PRODSTR.Com2_Rate 
              LD_Com3Rate    = PRODSTR.Com3_Rate.
    ELSE 
       ASSIGN LD_Com1Rate    = PRODSTR.FCom1_Rate     
              LD_Com2Rate    = PRODSTR.FCom2_Rate     
              LD_Com3Rate    = PRODSTR.FCom3_Rate.    
END.
                        
IF Li_FleetStr <> 0 AND NOT ll_UpdatePol THEN 
    ASSIGN Polcom.Str_No = /*Li_FleetStr.*/ B-Polcom.Str_No.

FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                   AND T-ASSOCIATE.T-TYPE   = "PIN"
                   AND T-ASSOCIATE.T-FROM   = STRING(POLCOM.PIN) NO-ERROR.
IF NOT AVAILABLE T-ASSOCIATE THEN
     RETURN "Pre-Polcom :T-ASSOCIATE RECORD WAS NOT FOUND:SOURCE PIN " + STRING(LI_SRCPIN) + 
             " ,PIN: " + STRING(POLCOM.PIN)  .
ASSIGN POLCOM.PIN = INT(T-ASSOCIATE.T-TO).
FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(li_srcpin)
                   AND T-ASSOCIATE.T-TYPE = "PIN"
                   AND T-ASSOCIATE.T-FROM = STRING(POLCOM.INSPIN) NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-ASSOCIATE THEN 
    RETURN "Pre-Polcom :T-ASSOCIATE RECORD WAS NOT FOUND:SOURCE PIN " + STRING(LI_SRCPIN) + 
            " ,INSURED PIN: " + STRING(POLCOM.INSPIN)  .
ASSIGN POLCOM.INSPIN = INT(T-ASSOCIATE.T-TO).

FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
IF NOT AVAIL persons  THEN RETURN  "Pre-Polcom : Not Available persons " + STRING(POLCOM.PIN).

IF POLCOM.NBR_RISKS = 0  THEN POLCOM.NBR_RISKS = 1.

FIND AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE NO-LOCK NO-ERROR.
IF AVAIL AGENTS  THEN ASSIGN POLCOM.AGT_AREA = AGENTS.AGT_AREA
                             POLCOM.AGT_TYPE = AGENTS.AGT_TYPE.
ELSE RETURN "Pre-Polcom : AGENT RECORD NOT AVAILABLE " + POLCOM.AGT_CODE + " policy : " + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).

ASSIGN Polcom.Policy_Seq = 0.
IF LOOKUP(GC_Codir,"Arope") > 0 AND Polcom.Cur_Code = "01" THEN ASSIGN Polcom.RoundTo = 1000. 

IF POLCOM.AGT_TYPE  = "M" THEN DO:
    FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = POLCOM.AGT_CODE
                        AND AGTPYR.Pyr_ID   = LC_Pyramid NO-LOCK NO-ERROR.
    IF NOT AVAILABLE AGTPYR THEN RETURN "Pre-Polcom :AGENT PYRAMID NOT AVAILABLE FOR AGENT CODE " + POLCOM.AGT_CODE + " PYRAMID" + LC_PYRAMID 
         + " POLICY NUMBER " + POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).
    IF POLCOM.POLICY_SEQ = 0 OR NOT PRODUCT.Long_Term THEN DO: 
        ASSIGN POLCOM.LEVEL         = AGTPYR.Level.
        /*commissions are the same as in prodstr */
    END.
END.
ELSE DO:
    ASSIGN POLCOM.LEVEL =  "1".
    FIND PYRCATEG WHERE PYRCATEG.Pyr_ID = LC_Pyramid
                    AND PYRCATEG.Agt_Type = POLCOM.AGT_TYPE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PYRCATEG THEN DO:
        RETURN "Pre-Polcom :PYRCATEG NOT FOUND FOR PYRAMID " + LC_PYRAMID + " AGENT TYPE " + POLCOM.AGT_TYPE + " ,POLICY" + 
            POLCOM.PRODUCT + "\" + STRING(POLCOM.POLICY_NO).
    END.
    ASSIGN Ld_Com1Rate   = ROUND(LD_Com1Rate * PYRCATEG.Com_Pct / 100,2)
           Ld_Com2Rate   = ROUND(LD_Com2Rate * PYRCATEG.Com_Pct / 100,2)
           Ld_Com3Rate   = ROUND(LD_Com3Rate * PYRCATEG.Com_Pct / 100,2).
END.
IF LOOKUP(Gc_Codir,"AMI,Fidelity,Medgulf") = 0 THEN
    ASSIGN POLCOM.Com1_Rate    = Ld_Com1Rate
           POLCOM.Com2_Rate    = Ld_Com2Rate
           POLCOM.Com3_Rate    = Ld_Com3Rate
           POLCOM.Com2_Period  = Li_Com2Period
           POLCOM.Com3_Period  = Li_Com3Period .

ASSIGN POLCOM.UND_YR       = YEAR(TODAY)
       POLCOM.Issued       = ? /*not issued yet*/
       POLCOM.Status_Code  = "0"
       POLCOM.Status_Date  = (IF LL_UPDATEPOL THEN POLCOM.Status_Date ELSE TODAY)
       POLCOM.Disc_Type    = "0"
       POLCOM.PROPSIGNED   = yes
       POLCOM.User_No      = Gi_Userno
       POLCOM.AgencyNo     = (IF LOOKUP(Gc_Codir,"Fidelity,AMI,Capital,MEDGULF") = 0 THEN INT(Gc_Agency) ELSE Polcom.AgencyNo) /*medgulf ??????????*/
       POLCOM.Nbr_Copies   = 2 
       POLCOM.Src_of_Bus   = "0" /*DIRECT*/
       POLCOM.ENDINCEPTION = ?
       POLCOM.CHANGE_DATE  = ?
       POLCOM.ADR_SEQ      = (IF POLCOM.ADR_SEQ = 0 THEN 1 ELSE POLCOM.ADR_SEQ)
       POLCOM.OtherData    = STRING(TODAY,"99/99/9999") + "," +
                                        STRING(TIME,"HH:MM") + "," +
                                        GC_Agency + "," +
                                        TRIM(STRING(GI_UserNo)) + "," + ",,,,,"                      
       POLCOM.POLICYNAME   = {INCL\FULLNAME.I}   
       Polcom.Who_Pays     = (IF Polcom.Who_Pays  = "" THEN "C" ELSE Polcom.Who_Pays )
       Polcom.Lang         = (IF Polcom.Lang      = "" THEN "0" ELSE Polcom.Lang).
IF Polcom.Acc_Pin = 0 THEN 
   ASSIGN Polcom.Acc_Pin = Polcom.Pin .
ELSE DO :
  /* IF NOT ll_updatepol THEN DO:         */
       FIND Perforid WHERE Perforid.SOURCEPin = Li_SrcPin 
                       AND Perforid.PersonId  = STRING(Polcom.Acc_Pin) NO-LOCK NO-ERROR.
       IF NOT AVAIL Perforid  THEN DO :
           RETURN "Perforid was not found ,Source " + STRING(Li_SrcPin) +  "Pin" + STRING(Polcom.Acc_Pin).
       END.
       ASSIGN Polcom.Acc_Pin = Perforid.Pin.
   /* END.*/
   IF Polcom.Cc_Seq <> 0 AND Polcom.Pay_Mode <> "K"  THEN DO:
       RETURN "Error Payment Mode".
   END.
   IF NOT ll_updatepol AND Polcom.Pay_Mode = "K" THEN DO:         
        FIND T-CrCards WHERE T-CrCards.Pin    = INT(Perforid.PersonId)
                         AND T-CrCards.cc_Seq = Polcom.CC_Seq NO-LOCK NO-ERROR.
        IF NOT AVAIL T-CrCards THEN DO:
            MESSAGE perforid.personid SKIP polcom.cc_Seq. 
            RETURN "Error CrCards".
        END.
        ASSIGN Polcom.CC_Seq         = T-CrCards.ToSeq
               Polcom.COL_Code       = "_" + T-CrCards.CC_ID.
   END.
END.

IF POLCOM.CUR_CODE  = "01" THEN 
    ASSIGN  Li_Round = 0.
ELSE 
    ASSIGN  Li_Round = 2.       

RUN lib\NxtRenew.p (Polcom.Inception, Polcom.Expiry , Polcom.Pay_Frq,
                                OUTPUT POLCOM.Next_Premium,
                                OUTPUT LL_Fraction).
IF RETURN-VALUE <> "" THEN RETURN "Pre_POLCOM  : Error NxtRenew Product : " + Polcom.Product  + "\" +  STRING(Polcom.Policy_no).
                                
      
IF ll_falseFleet THEN DO :
   FIND FIRST bFLEETPOL WHERE bFLEETPOL.Pol_SerNo = FleetPol.Pol_SerNo 
                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE bFLEETPOL THEN DO:
      RETURN  "Could Not Lock the Master Policy Record " .
   END.
   FIND Fleetdet WHERE Fleetdet.Pol_Serno  =  bFLEETPOL.Pol_SerNo 
                   AND FleetDet.Rec_Type  =  "0"
                   AND FleetDet.Product   =  Polcom.Product 
                   AND FleetDet.Policy_no =  Polcom.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAIL FleetDet  THEN DO:
       CREATE FLEETDET.
       ASSIGN FLEETDET.Pol_SerNo = bFLEETPOL.Pol_SerNo
              FLEETDET.Rec_Type  = "0"
              FLEETDET.Product   = POLCOM.Product
              FLEETDET.Policy_No = POLCOM.Policy_No
              FLEETDET.FleetSeq  = bFLEETPOL.FleetSeq
              bFLEETPOL.NbrCertificates = bFLEETPOL.NbrCertificates + 1
              FLEETDET.FleetCert = bFLEETPOL.NbrCertificates.
   END.
END.
IF LOOKUP(GC_Codir,"Arope,SNA") > 0 THEN DO:
    /*VALIDATE SCHEDULE PAYMENT*/
    IF GC_Codir = "AROPE" AND Polcom.PaymentSchedule <> "" THEN DO:
        
        IF SUBSTR(Polcom.PaymentSchedule,1,1) = "," THEN
            RETURN "Pre-Polcom: Invalid format of Payment schedule".
    
        DO I = 1 TO NUM-ENTRIES(Polcom.PaymentSchedule):
            ASSIGN Ld_Total = Ld_Total + DEC(ENTRY(1,ENTRY(I,Polcom.PaymentSchedule),":")) NO-ERROR.
            IF ERROR-STATUS:ERROR THEN
                RETURN "Pre-Polcom: Invalid Data Types in Payment Schedule".
        END.
        IF Ld_Total <> 100 THEN
            RETURN "Pre-Polcom: Invalid Payment Schedule Percentages".
        ASSIGN LC_Schedule     = ENTRY(2,ENTRY(NUM-ENTRIES(Polcom.PaymentSchedule),Polcom.PaymentSchedule),":") /*Get last month of schedule*/
               Li_LastSchedule = INT(LC_Schedule) 
               Ld_LastSchedule = Polcom.Inception NO-ERROR. 
        IF ERROR-STATUS:ERROR THEN
                RETURN "Pre-Polcom: Invalid Data Types in Payment Schedule".
        RUN Lib\AddMth.p(INPUT-OUTPUT Ld_LastSchedule, Li_LastSchedule ).
        IF RETURN-VALUE <> "" THEN RETURN "Pre_POLCOM  : Add Month Error Policy no  : " + Polcom.Product + "\" + STRING(Polcom.Policy_No) .
        IF Ld_LastSchedule > Polcom.Expiry THEN
            RETURN "Pre-Polcom: Last schedule exceeds policy expiry " .
    END.
    /**/
    FIND CODES WHERE CODES.TBL_NAME = "EXTERNAL_INT" 
                 AND CODES.CODE     = POLCOM.AGT_CODE + "-" + POLCOM.PRODUCT + "-" + POLCOM.Cur_Code  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
        FIND CODES WHERE CODES.TBL_NAME = "EXTERNAL_INT" 
                     AND CODES.CODE     = "DEF" + "-" + POLCOM.PRODUCT + "-" + POLCOM.Cur_Code NO-LOCK NO-ERROR.
    END.  
    IF AVAILABLE CODES THEN DO:
        IF LOOKUP(Gc_Codir,"SNA") > 0 THEN DO:
           /* ASSIGN POLCOM.Disc_Type      = (IF DEC(CODES.ENG_SHORT) <> 0 THEN "2" ELSE POLCOM.Disc_Type)
                   POLCOM.Disc_Pct       = DEC(CODES.ENG_SHORT)
                   POLCOM.DISC_PCT       = ROUND(((POLCOM.Disc_Pct * POLCOM.TOTAL_PREM) / POLCOM.NET_PREMIUM ),2)
                   POLCOM.DISCAMT        = ROUND((POLCOM.DISC_PCT * POLCOM.NET_PREMIUM) / 100,Li_ROUND).
*/
            IF INDEX(Codes.Eng_Full,"U")  = 0 THEN DO: /* Paid in acc */
                ASSIGN POLCOM.Disc_Type      = (IF DEC(CODES.ENG_SHORT) <> 0 THEN "2" ELSE POLCOM.Disc_Type)
                       POLCOM.Disc_Pct       = DEC(CODES.ENG_SHORT)
                       POLCOM.DISC_PCT       = ROUND(((POLCOM.Disc_Pct * POLCOM.TOTAL_PREM) / POLCOM.NET_PREMIUM ),2)
                       POLCOM.DISCAMT        = ROUND((POLCOM.DISC_PCT * POLCOM.NET_PREMIUM) / 100,Li_ROUND)
                       POLCOM.Pay_Mode       = (IF INT(CODES.ENG_FULL) <> 0 THEN "A" ELSE POLCOM.Pay_Mode)
                       POLCOM.WHO_PAYS       = (IF INT(CODES.ENG_FULL) <> 0 THEN "3" ELSE POLCOM.WHO_PAYS)
                       POLCOM.Acc_PIN        = (IF INT(CODES.ENG_FULL) <> 0 THEN INT(CODES.ENG_FULL) ELSE POLCOM.Acc_PIN)
                       POLCOM.Acc_PIN_Seq    = (IF INT(CODES.ENG_FULL) <> 0 THEN INT(CODES.FRN_FULL) ELSE POLCOM.Acc_PIN_Seq )
                       POLCOM.COM1_RATE      = (IF INT(CODES.ARB_FULL) <> 0 THEN DEC(CODES.ARB_FULL) ELSE POLCOM.COM1_RATE)
                       POLCOM.COM1_RATE      = (IF INT(CODES.ENG_FULL) <> 0 THEN ROUND(((POLCOM.COM1_RATE  * POLCOM.TOTAL_PREM) / POLCOM.NET_PREMIUM ),2) ELSE POLCOM.COM1_RATE)
                       POLCOM.COM2_RATE      = (IF INT(CODES.ENG_FULL) <> 0 THEN POLCOM.COM1_RATE ELSE POLCOM.COM2_RATE)
                       POLCOM.COM2_PERIOD    = (IF INT(CODES.ENG_FULL) <> 0 THEN 99 ELSE POLCOM.COM2_PERIOD) .
                       POLCOM.DISCPAYER      = (IF POLCOM.COM1_RATE = 0 THEN "C" ELSE "").

            END.
            ELSE DO :
                ASSIGN POLCOM.Acc_PIN        = (IF CODES.ENG_FULL <> "" THEN INT(SUBSTRING(CODES.ENG_FULL,2)) ELSE POLCOM.Acc_PIN)
                       POLCOM.WHO_PAYS       = (IF CODES.ENG_FULL <> ""  THEN "3" ELSE POLCOM.WHO_PAYS)
                       POLCOM.COM1_RATE      = (IF CODES.ENG_FULL <> "" THEN DEC(CODES.ARB_FULL) ELSE POLCOM.COM1_RATE)
                       POLCOM.COM1_RATE      = (IF CODES.ENG_FULL <> "" THEN ROUND(((POLCOM.COM1_RATE  * POLCOM.TOTAL_PREM) / POLCOM.NET_PREMIUM ),2) ELSE POLCOM.COM1_RATE)
                       POLCOM.COM2_RATE      = (IF CODES.ENG_FULL <> "" THEN POLCOM.COM1_RATE ELSE POLCOM.COM2_RATE)
                       POLCOM.COM2_PERIOD    = (IF CODES.ENG_FULL <> "" THEN 99 ELSE POLCOM.COM2_PERIOD) .

            END.
            /*POLCOM.DISCPAYER      = (IF POLCOM.COM1_RATE = 0 THEN "C" ELSE "").*/
        END.
        ELSE DO :
        
            ASSIGN POLCOM.Disc_Type      = (IF DEC(CODES.ENG_full) <> 0 THEN "2" ELSE POLCOM.Disc_Type)
                   POLCOM.Disc_Pct       = DEC(CODES.ENG_SHORT)
                   POLCOM.DISC_PCT       = ROUND(((POLCOM.Disc_Pct * POLCOM.TOTAL_PREM) / POLCOM.NET_PREMIUM ),2)
                   POLCOM.DISCAMT        = ROUND((POLCOM.DISC_PCT * POLCOM.NET_PREMIUM) / 100,Li_ROUND)
                   POLCOM.Pay_Mode       = (IF INT(CODES.ENG_FULL) <> 0 THEN "A" ELSE POLCOM.Pay_Mode)
                   POLCOM.WHO_PAYS       = (IF INT(CODES.ENG_FULL) <> 0 THEN "3" ELSE POLCOM.WHO_PAYS)
                   POLCOM.Acc_PIN        = (IF INT(CODES.ENG_FULL) <> 0 THEN INT(CODES.ENG_FULL) ELSE POLCOM.Acc_PIN)
                   POLCOM.Acc_PIN_Seq    = (IF INT(CODES.ENG_FULL) <> 0 THEN INT(CODES.FRN_FULL) ELSE POLCOM.Acc_PIN_Seq )
                   POLCOM.COM1_RATE      = (IF INT(CODES.ARB_FULL) <> 0 THEN DEC(CODES.ARB_FULL) ELSE POLCOM.COM1_RATE)
                   POLCOM.COM1_RATE      = (IF INT(CODES.arb_FULL) <> 0 THEN ROUND(((POLCOM.COM1_RATE  * POLCOM.TOTAL_PREM) / POLCOM.NET_PREMIUM ),2) ELSE POLCOM.COM1_RATE)
                   POLCOM.COM2_RATE      = (IF INT(CODES.arb_FULL) <> 0 THEN POLCOM.COM1_RATE ELSE POLCOM.COM2_RATE)
                   POLCOM.COM2_PERIOD    = (IF INT(CODES.arb_FULL) <> 0 THEN 99 ELSE POLCOM.COM2_PERIOD) .
    
            IF CODES.FRN_SHORT <> "" AND CODES.FRN_SHORT <> "0" THEN DO: /*ONLY AVAILABLE WHEN FOR CUR CODE 01*/
                ASSIGN POLCOM.DISCAMT     = INT(CODES.FRN_SHORT)
                       POLCOM.DISC_PCT    = ROUND(POLCOM.DISCAMT / POLCOM.NET_PREMIUM * 100,2)
                       POLCOM.COM1_RATE   = ROUND(POLCOM.DISCAMT / POLCOM.NetFirst * 100,2)
                       POLCOM.COM2_RATE   = POLCOM.COM1_RATE
                       POLCOM.COM2_PERIOD = 99.
            END.       
        END.
    END.                         
END.
Dyn-Func().
RETURN "".
END.

FUNCTION Pre_SMAMVI RETURNS CHAR :

    DEF VAR    I         AS INT NO-UNDO.

    FIND SMAMVI WHERE SMAMVI.POL_SERNO = LI_SERNO NO-ERROR.
    IF NOT AVAIL SMAMVI  THEN 
        RETURN "Pre_SMAMVI: SMAMVI NOT AVAILABLE FOR SERIAL NO" + STRING(LI_SERNO).

    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                       AND T-ASSOCIATE.T-TYPE   = "PIN"
                       AND T-ASSOCIATE.T-FROM   = STRING(SMAMVI.PIN) NO-ERROR.
    IF NOT AVAILABLE T-ASSOCIATE THEN 
        RETURN "Pre_SMAMVI :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(SMAMVI.PIN)  .
    ASSIGN SMAMVI.PIN = INT(T-ASSOCIATE.T-TO).
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(SMAMVI.POL_SERNO)  NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE THEN RETURN "T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(SMAMVI.POL_SERNO)  .
        ASSIGN SMAMVI.POL_SERNO    = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_Smamvi Error : Primary Key Violation " + STRING(Li_SerNo).
    END.
    {incl\IsNotCompany.i "Fidelity"} 
        ASSIGN SMAMVI.ENDINCEPTION = ?.
    &ENDIF

    Dyn-Func().
    RETURN "".
END.

FUNCTION Pre_SMALIFE RETURNS CHAR :

    DEF VAR    I         AS INT NO-UNDO.
    
    FIND SMALIFE WHERE SMALIFE.POL_SERNO = LI_SERNO 
                   AND SMALIFE.SMA_NO    = 1 NO-ERROR.
    IF NOT AVAIL SMALIFE  THEN 
        RETURN "Pre_SMALIFE: SMALIFE NOT AVAILABLE FOR SERIAL NO" + STRING(LI_SERNO).
    
    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                       AND T-ASSOCIATE.T-TYPE   = "PIN"
                       AND T-ASSOCIATE.T-FROM   = STRING(SMALIFE.PIN) NO-ERROR.
    IF NOT AVAILABLE T-ASSOCIATE THEN 
        RETURN "Pre_SMALIFE :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(SMALIFE.PIN)  .
    ASSIGN SMALIFE.PIN = INT(T-ASSOCIATE.T-TO).
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(SMALIFE.POL_SERNO)  NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE THEN RETURN "T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(SMALIFE.POL_SERNO)  .
        ASSIGN SMALIFE.POL_SERNO    = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_SmaLife Error: Primary Key Violation " + STRING(Li_SerNo)  .
    END.
    Dyn-Func().
    RETURN "".
END.

{incl\IsCompany.i "SNA"} 
FUNCTION Pre_SMATrv RETURNS CHAR :                                                                                                                            
    DEF VAR I AS INT NO-UNDO.
    
    FIND SMATrv WHERE SMATrv.Pol_SerNo = LI_SerNo NO-ERROR.
    IF NOT AVAIL SMATrv  THEN
        RETURN "Pre_SMATrv: SMATrv NOT AVAILABLE FOR SERIAL NO " + STRING(LI_SerNo).
    
    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                       AND T-ASSOCIATE.T-TYPE   = "PIN"
                       AND T-ASSOCIATE.T-FROM   = STRING(SMATrv.PIN) NO-ERROR.
    IF NOT AVAILABLE T-ASSOCIATE THEN
        RETURN "Pre_SMATrv :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(SMATrv.PIN)  .
    ASSIGN SMATrv.PIN = INT(T-ASSOCIATE.T-TO).
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(SMATrv.POL_SERNO)  NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE THEN RETURN "T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(SMATrv.POL_SERNO)  .
        ASSIGN SMATrv.POL_SERNO    = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_Smatrv Error : Primary Key Violation " + STRING(Li_SerNo).
    END.
    Dyn-Func().
    RETURN "".
END. 

FUNCTION Pre_TrvInsured RETURNS CHAR :                                                                                                                            

 DEF VAR I AS INT NO-UNDO.

 IF NOT LL_UPDATEPOL  THEN DO:
    FIND TrvInsured WHERE TrvInsured.POL_SERNO = LI_SERNO 
                      AND TrvInsured.Pin       = li_trvinspin NO-ERROR.    
    IF NOT AVAIL TrvInsured THEN
        RETURN "Pre_TrvInsured: TrvInsured NOT AVAILABLE FOR SERIAL NO" + STRING(LI_SERNO).

    /*keep it only if the trvinsured are created as persons in the point of sale */
    /*this procedure is called after the buffer is created, thus, we should be on a specific record of 
    trvinsured and we should not have a problem  ,but still it needs to be tested when the product is over */

    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                       AND T-ASSOCIATE.T-TYPE   = "PIN"
                       AND T-ASSOCIATE.T-FROM   = STRING(TrvInsured.PIN) NO-ERROR.
    IF NOT AVAILABLE T-ASSOCIATE THEN
        RETURN "Pre_TrvInsured :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(TrvInsured.PIN)  .
    
    ASSIGN TrvInsured.PIN = INT(T-ASSOCIATE.T-TO). 
    
    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                       AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                       AND T-ASSOCIATE.T-FROM   = STRING(TrvInsured.POL_SERNO)  NO-ERROR.
    IF NOT AVAIL T-ASSOCIATE THEN RETURN "T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(TrvInsured.POL_SERNO)  .
    
    ASSIGN TrvInsured.POL_SERNO    = INT(T-ASSOCIATE.T-TO) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN RETURN "Pre_TrvInsured Error : Primary Key Violation " + STRING(Li_SerNo) + STRING(TrvInsured.PIN).
 
 END.
 ELSE DO :
      FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                         AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                         AND T-ASSOCIATE.T-TO     = STRING(li_Serno) NO-ERROR.
      IF NOT AVAILABLE T-ASSOCIATE THEN
                RETURN "Pre_TrvInsured :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(TrvInsured.PIN)  .

      FIND TrvInsured WHERE TrvInsured.POL_SERNO = li_Serno /* INT(T-Associate.T-From) * (-1)*/ 
                     AND TrvInsured.Pin       = Li_TrvInsPin NO-ERROR.
      IF NOT AVAIL TrvInsured  THEN MESSAGE "not avail here " .
      
      FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                         AND T-ASSOCIATE.T-TYPE   = "PIN"
                         AND T-ASSOCIATE.T-FROM   = STRING(TrvInsured.PIN) NO-ERROR.
      IF NOT AVAILABLE T-ASSOCIATE THEN
                RETURN "Pre_TrvInsured :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(TrvInsured.PIN)  .
      ASSIGN TrvInsured.PIN = INT(T-ASSOCIATE.T-TO)
             TrvInsured.Pol_Serno = Li_Serno  NO-ERROR.
      IF ERROR-STATUS:ERROR THEN RETURN "Pre_TrvInsured Error : Primary Key Violation " + STRING(Li_SerNo) + STRING(T-Associate.T-To).

 END.
 Dyn-Func().
  
 RETURN "".
END. 

FUNCTION CRCVR_TrvInsured RETURNS CHAR:
    
    DEF VAR LC_ATTRIBUTE  AS CHAR NO-UNDO.

    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "CRCVR_TrvInsured: T-ASSOCIATE NOT AVAILABLE : SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO).
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CRCVR_TrvInsured:POLCOM NOT AVAILABLE :SERIAL NUMBER " + T-ASSOCIATE.T-TO.
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CRCVR_TrvInsured: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    FIND SmaTrv WHERE SmaTrv.POL_SERNO = POLCOM.POL_SERNO NO-ERROR.
    IF NOT AVAIL SmaTrv THEN RETURN "CRCVR_TrvInsured:SmaTrv NOT AVAILABLE :SERIAL NUMBER " + STRING(POLCOM.POL_SERNO).
    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\SmaTrv.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_TYPE).
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.
    Dyn-Func().
    RETURN "".
END.        

FUNCTION Pre_PSMADEP RETURNS CHAR :                                                                                                                            
 DEF VAR I AS INT NO-UNDO.

  
 IF NOT LL_UPDATEPOL  THEN DO:
    FIND PSMADEP WHERE PSMADEP.POL_SERNO = LI_SERNO 
                      AND PSMADEP.Pin       = li_trvinspin NO-ERROR.    
    IF NOT AVAIL PSMADEP THEN
        RETURN "Pre_PSMADEP: PSMADEP NOT AVAILABLE FOR SERIAL NO" + STRING(LI_SERNO).

    /*keep it only if the trvinsured are created as persons in the point of sale */
    /*this procedure is called after the buffer is created, thus, we should be on a specific record of 
    trvinsured and we should not have a problem  ,but still it needs to be tested when the product is over */

    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                       AND T-ASSOCIATE.T-TYPE   = "PIN"
                       AND T-ASSOCIATE.T-FROM   = STRING(PSMADEP.PIN) NO-ERROR.
    IF NOT AVAILABLE T-ASSOCIATE THEN
        RETURN "Pre_PSMADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(PSMADEP.PIN)  .
    
    ASSIGN PSMADEP.PIN = INT(T-ASSOCIATE.T-TO). 
 
    FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                       AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                       AND T-ASSOCIATE.T-FROM   = STRING(PSMADEP.POL_SERNO)  NO-ERROR.
    IF NOT AVAIL T-ASSOCIATE THEN RETURN "T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(PSMADEP.POL_SERNO)  .
    
    ASSIGN PSMADEP.POL_SERNO    = INT(T-ASSOCIATE.T-TO) NO-ERROR.
    IF ERROR-STATUS:ERROR THEN RETURN "Pre_Psmadep Error : Primary Key Violation " + STRING(Li_SerNo) + STRING(Psmadep.PIN).
 
 END.
 ELSE DO :
      FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                         AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                         AND T-ASSOCIATE.T-TO     = STRING(li_Serno) NO-ERROR.
      IF NOT AVAILABLE T-ASSOCIATE THEN
                RETURN "Pre_PSMSADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(PSMADEP.PIN)  .

      FIND PSMADEP WHERE PSMADEP.POL_SERNO = li_Serno /* INT(T-Associate.T-From) * (-1)*/ 
                     AND PSMADEP.Pin       = Li_TrvInsPin NO-ERROR.
      IF NOT AVAIL PSMADEP  THEN MESSAGE "not avail here " .
      
      FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                         AND T-ASSOCIATE.T-TYPE   = "PIN"
                         AND T-ASSOCIATE.T-FROM   = STRING(PSMADEP.PIN) NO-ERROR.
      IF NOT AVAILABLE T-ASSOCIATE THEN
                RETURN "Pre_PSMADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(PSMADEP.PIN)  .
      ASSIGN PSMADEP.PIN = INT(T-ASSOCIATE.T-TO)
             PSMADEP.Pol_Serno = Li_Serno  NO-ERROR .
      IF ERROR-STATUS:ERROR THEN RETURN "Pre_PSMADEP ERROR : Primary Key Violation " + STRING(Li_SerNo) + STRING(Psmadep.PIN).
 END.
 Dyn-Func().
 RETURN "".
END. 

FUNCTION CRCVR_PSMADEP
 RETURNS CHAR:
    DEF VAR LC_ATTRIBUTE  AS CHAR NO-UNDO.
    
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "CRCVR_PSMADEP: T-ASSOCIATE NOT AVAILABLE : SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO).
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CRCVR_PSMADEP:POLCOM NOT AVAILABLE :SERIAL NUMBER " + T-ASSOCIATE.T-TO.
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CrCvr_PSMADEP: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\PSMADEP.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_TYPE). /*(INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN).*/
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.

    IF Polcom.Policy_No <> Li_PolNo THEN DO :
        FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                         AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

        IF NOT AVAIL PolPortf THEN DO:

            CREATE PolPortf.
            ASSIGN PolPortf.Product        = Polcom.Product 
                   PolPortf.Policy_No      = Polcom.Policy_no 
                   PolPortf.PolicySource   = STRING(LI_SRCPIN)
                   PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END. 
        ELSE DO :
            ASSIGN 
                PolPortf.PolicySource   = STRING(LI_SRCPIN)
                PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END.   
    END.       
    Dyn-Func().
    RETURN "".
END. /*fUNCTION CRCVR_MSMADEP*/
/**/

&ENDIF  /*if sna*/

FUNCTION Pre_SMAPA RETURNS CHAR :
    
    DEF VAR    I         AS INT NO-UNDO.

    FIND SMAPA WHERE SMAPA.POL_SERNO = LI_SERNO NO-ERROR.
    IF NOT AVAIL SMAPA  THEN 
        RETURN "SMAPA NOT AVAILABLE FOR SERIAL NUMBER  " + STRING(LI_SERNO).
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(SMAPA.POL_SERNO) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN 
            RETURN "pre_Smapa :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER " + STRING(SMAPA.POL_SERNO).
        ASSIGN SMAPA.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_Smapa Error : Primary Key Violation " + STRING(Li_SerNo).
    END.
    Dyn-Func().
    RETURN "".
END.

FUNCTION Pre_POLSMA RETURNS CHAR :

    DEF VAR    I         AS INT NO-UNDO.

    FIND POLSMA WHERE POLSMA.POL_SERNO = LI_SERNO
                  AND POLSMA.SMA_NO    = 1 NO-ERROR.
    IF NOT AVAIL POLSMA  THEN 
        RETURN "Pre_POLSMA: NOT AVAILABLE POLSMA FOR SERIAL NUMBER " + STRING(LI_SERNO) .
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(POLSMA.POL_SERNO) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN 
            RETURN "Pre_POLSMA:T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER  " + STRING(polsma.POL_SERNO)  .
        ASSIGN POLSMA.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_Polsma Error : Primary Key Violation " + STRING(Li_SerNo) .
    END.
    IF Polsma.Risk_No = 0 THEN 
        ASSIGN Polsma.Risk_No = 1.
    IF POLSMA.SMA_NO = 0 THEN 
        ASSIGN POLSMA.SMA_NO = 1.

    Dyn-Func().
    RETURN "".
END.


FUNCTION Pre_POLSDATA RETURNS CHAR :

    DEF VAR    I         AS INT NO-UNDO.
    DEF VAR ll_ok        AS LOG  NO-UNDO.
    
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN RETURN "Pre_POLSDATA :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(Polsdata.POL_SERNO)  .

        FOR EACH POLSDATA WHERE POLSDATA.POL_SERNO = LI_SERNO
                            AND POLSDATA.SMA_NO    = 1 :
            ASSIGN POLSDATA.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
            IF ERROR-STATUS:ERROR THEN RETURN "Pre_POLSDATA :Primary Key Violation "  + string(Polsdata.FieldNo) + STRING(Li_SerNo) .
            ll_ok = FALSE.
            FOR EACH PRODSMA WHERE PRODSMA.Product = Polcom.Product 
                               AND PRODSMA.Str_No  = Polcom.Str_No NO-LOCK,
                EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID NO-LOCK:
                IF Smafield.FieldNo = POLSDATA.FieldNo  THEN ll_ok = TRUE.
            END.
            IF NOT ll_ok  THEN
                RETURN "Error Fieldno " + STRING(polsdata.fieldno).
        END.
    END.
    FOR EACH POLSDATA WHERE POLSDATA.POL_SERNO = Polcom.Pol_Serno
                        AND POLSDATA.SMA_NO    = 1 :
        
        ll_ok = FALSE.
        FOR EACH PRODSMA WHERE PRODSMA.Product = Polcom.Product 
                           AND PRODSMA.Str_No  = Polcom.Str_No NO-LOCK,
            EACH SMAFIELD WHERE SMAFIELD.FieldID = PRODSMA.FieldID NO-LOCK:
            IF Smafield.FieldNo = POLSDATA.FieldNo  THEN ll_ok = TRUE.
        END.
        IF NOT ll_ok  THEN
            RETURN "Error Fieldno " + STRING(Polsdata.Fieldno) .
    END.

    Dyn-Func().
    RETURN "".
END.


FUNCTION Pre_POLATM RETURNS CHAR :
    DEF BUFFER B-Polatm FOR Polatm.
    DEF VAR    I         AS INT NO-UNDO.
    
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN RETURN "Pre_Polatm :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(Polatm.Pol_Serno)  .
                                                         
        FOR EACH Polatm WHERE Polatm.Pol_Serno = Li_Serno
                          AND Polatm.Sma_No    = 1 :
            FIND B-Polatm WHERE B-Polatm.Pol_Serno = INT(T-ASSOCIATE.T-TO)
                          AND B-Polatm.Sma_No  = 1 
                          AND B-Polatm.Cover   = Polatm.Cover EXCLUSIVE-LOCK NO-ERROR.
            IF AVAIL B-Polatm THEN DELETE B-Polatm.
            ASSIGN POLatm.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR. 
            IF ERROR-STATUS:ERROR THEN RETURN "Pre_Polatm Error : Primary Key Violation " + STRING(Li_SerNo) + STRING(Polatm.Cover).
        FIND COVERAGE WHERE COVERAGE.Cover = Polatm.Cover NO-LOCK NO-ERROR.
        IF NOT AVAILABLE COVERAGE THEN  RETURN "Polatm - Error : Cover Code " + Polatm.Cover + " does not exist " + Polcom.Product  + "/" + STRING(Polcom.Policy_No).
        
        FIND PRODTMPL WHERE PRODTMPL.Product = Polcom.Product 
                        AND PRODTMPL.STR_NO  = Polcom.Str_No
                        AND PRODTMPL.COVER   = Polatm.Cover NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODTMPL  THEN RETURN "Polatm: Product TEMPLATE FOR COVER  " + Polatm.Cover + 
                        "Was Not Found" + Polcom.Product + "\" + STRING(Polcom.POLICY_NO).
        
        FIND PRODRI WHERE PRODRI.Product    = POLCOM.Product
                      AND PRODRI.Class_Code = Prodtmpl.Class_Code 
                       NO-LOCK NO-ERROR.
        IF NOT AVAILABLE PRODRI THEN RETURN "Polatm - Prodri for class code " + Prodtmpl.Class_Code  +  " was not found "  + Polcom.Product + "\" + STRING(Polcom.Policy_no).
           
        END.                                             
    END.
    Dyn-Func().
    RETURN "".
END.

FUNCTION Post_Polcom RETURNS CHAR :

    DEF VAR LI_PathSeq  AS INT  NO-UNDO.    
    DEF VAR LC_WORK     AS CHAR NO-UNDO.

    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "Post_Polcom: T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(li_serno)  .
        
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_Polcom: POLCOM WITH SERIAL NUMBER " + T-ASSOCIATE.T-TO + " NOT FOUND" .
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_Polcom: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.
                 
    CREATE-COVERS:
    FOR EACH PRODTMPL WHERE PRODTMPL.Product = POLCOM.PRODUCT 
                        AND PRODTMPL.Str_No  = POLCOM.STR_NO
                        AND PRODTMPL.Main_Cover NO-LOCK:
      RUN VALUE(GetProgram("insur\GetRISeq.p",Gl_Develop))(PRODTMPL.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_PathSeq).
      IF RETURN-VALUE <> "" THEN DO:
         RETURN "No R/I Path was Found for Class [" + PRODTMPL.Class_Code + "]" + "policy number " + POLCOM.PRODUCT
              + "\" + STRING(POLCOM.POLICY_NO).
      END.
      FIND POLATM WHERE POLATM.POL_SERNO = POLCOM.POL_SERNO 
                    AND POLATM.SMA_NO    = 1 
                    AND POLATM.COVER     = PRODTMPL.COVER NO-ERROR. 
      IF NOT AVAIL POLATM  THEN DO:
          CREATE POLATM.
          ASSIGN POLATM.Pol_SerNo  = POLCOM.Pol_SerNo 
                 POLATM.Cover      = PRODTMPL.Cover
                 POLATM.SMA_No     = 1
                 POLATM.Class_Code = PRODTMPL.Class_Code
                 POLATM.Path_Seq   = LI_PathSeq.
      END.                                                          
                                            
      /* Create POLSPCL with Cover Based  PRODSPCL.IncludeRef = "2" */
      FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                          AND PRODSPCL.IncludeRef = "2"  /* Cover Based */
                          AND LOOKUP(POLATM.Cover, PRODSPCL.CoversList) > 0 
                           NO-LOCK
          BREAK BY PRODSPCL.RecType:
          IF FIRST-OF (PRODSPCL.RecType) THEN DO:
             LC_WORK = "".
          END.
          LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
          IF LAST-OF (PRODSPCL.RecType) THEN DO:
             FIND POLSPCL WHERE POLSPCL.POL_SERNO = POLCOM.POL_SERNO 
                            AND POLSPCL.RECTYPE   = PRODSPCL.RECTYPE
                            AND POLSPCL.RECNO     = 1 NO-ERROR.
             IF NOT AVAIL POLSPCL  THEN DO:
                 CREATE POLSPCL.
                 ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                        POLSPCL.RecType     = PRODSPCL.RecType
                        POLSPCL.RecNo       = 1
                        POLSPCL.UserDefined = no
                        POLSPCL.Details     = SUBSTR(LC_WORK,2).
             END.
          END.
      END.
    END.
    
    /* Create POLSPCL with Allways Include */
    FOR EACH PRODSPCL WHERE PRODSPCL.Product = POLCOM.Product 
                      AND PRODSPCL.IncludeRef = "1" NO-LOCK
      BREAK BY PRODSPCL.RecType:
      IF FIRST-OF (PRODSPCL.RecType) THEN DO:
         LC_WORK = "".
      END.
      LC_WORK = LC_WORK + "," + PRODSPCL.GCondRef.
      IF LAST-OF (PRODSPCL.RecType) THEN DO:
         FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                        AND POLSPCL.RecType     = PRODSPCL.RecType
                        AND POLSPCL.RecNo       = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
         IF NOT AVAILABLE POLSPCL THEN DO:
            CREATE POLSPCL.
            ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                   POLSPCL.RecType     = PRODSPCL.RecType
                   POLSPCL.RecNo       = 1
                   POLSPCL.UserDefined = NO 
                   POLSPCL.Details     = SUBSTR(LC_WORK,2).
         END.
/*         ASSIGN POLSPCL.Details = POLSPCL.Details + (IF POLSPCL.Details <> "" THEN "," ELSE "") +
                                  SUBSTR(LC_WORK,2).*/
      END.
    END.
    
    /* Create Beneficiary Clause if Required */

    IF PRODUCT.Beneficiary THEN DO:
        FIND POLSPCL WHERE POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                       AND POLSPCL.RecType     = "8"
                       AND POLSPCL.RecNo       = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF NOT AVAIL POLSPCL  THEN DO:
            CREATE POLSPCL.
            ASSIGN POLSPCL.Pol_SerNo   = POLCOM.Pol_SerNo
                   POLSPCL.RecType     = "8"
                   POLSPCL.RecNo       = 1
                   POLSPCL.UserDefined = yes
                   POLSPCL.Details     = "". 
        END.
    END.
    
    Dyn-Func().
    RETURN "".
END. /*fUNCTION POLCOM*/


FUNCTION Post_SMAMVI RETURNS CHAR :
    
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "Post_SMAMVI: T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO)  .
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_SMAMVI: POLCOM WITH SERIAL NUMBER " + T-ASSOCIATE.T-TO + " NOT FOUND".
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_Polcom: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    FIND SMAMVI WHERE SMAMVI.POL_SERNO = POLCOM.POL_SERNO
                  AND SMAMVI.SMA_NO    = 1 NO-ERROR.
    IF NOT AVAILABLE SMAMVI  THEN RETURN "Post_SMAMVI: SMAMVI WITH SERIAL NUMBER " + STRING(POLCOM.POL_SERNO)  + " NOT AVAILABLE " .
    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\SMAMVI.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_TYPE).
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.
    
    IF Polcom.Policy_No <> Li_PolNo THEN DO :
        FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                         AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

        IF NOT AVAIL PolPortf THEN DO:
            
            CREATE PolPortf.
            ASSIGN PolPortf.Product        = Polcom.Product 
                   PolPortf.Policy_No      = Polcom.Policy_no 
                   PolPortf.PolicySource   = STRING(LI_SRCPIN)
                   PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END. 
        ELSE DO :
            ASSIGN 
                PolPortf.PolicySource   = STRING(LI_SRCPIN)
                PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
/*            RETURN "Post_Smamvi: Policy Portfolio already exists " +  LC_PRODUCT + "\" + STRING(LI_POLNO).*/
        END.   
    END.       
    Dyn-Func().
    RETURN "".
END. /*fUNCTION Post_SMAMVI*/

FUNCTION Post_SMALIFE RETURNS CHAR :

    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "Post_SMALIFE: T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO)  .
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_SMALIFE: POLCOM WITH SERIAL NUMBER " + T-ASSOCIATE.T-TO + " NOT FOUND".
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_Polcom: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    FIND SMALIFE WHERE SMALIFE.POL_SERNO = POLCOM.POL_SERNO
                   AND SMALIFE.SMA_NO    = 1 NO-ERROR.
    IF NOT AVAILABLE SMALIFE  THEN RETURN "Post_SMALIFE: SMALIFE WITH SERIAL NUMBER " + STRING(POLCOM.POL_SERNO)  + " NOT AVAILABLE " .
    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\SMALIFE.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_TYPE).
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.

    IF Polcom.Policy_No <> Li_PolNo THEN DO :
        FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                         AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

        IF NOT AVAIL PolPortf THEN DO:

            CREATE PolPortf.
            ASSIGN PolPortf.Product        = Polcom.Product 
                   PolPortf.Policy_No      = Polcom.Policy_no 
                   PolPortf.PolicySource   = STRING(LI_SRCPIN)
                   PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END. 
        ELSE DO :
            ASSIGN 
                PolPortf.PolicySource   = STRING(LI_SRCPIN)
                PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END.   
    END.       
    Dyn-Func().
    RETURN "".
END. /*fUNCTION Post_SMALIFE*/

FUNCTION Post_SMAPA RETURNS CHAR :

    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "Post_SMAPA: T-ASSOCIATE WAS NOT FOUND : SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO) .
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_SMAPA : POLCOM NOT AVAILABLE :SERIAL NUMBER " + T-ASSOCIATE.T-TO.
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_Polcom: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    FIND SMAPA WHERE SMAPA.POL_SERNO = POLCOM.POL_SERNO NO-ERROR.
    IF NOT AVAILABLE SMAPA  THEN RETURN "Post_SMAPA : SMAPA NOT AVAILABLE : SERIAL NUMBER " + STRING(POLCOM.POL_SERNO).
    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\SMAPA.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_TYPE).
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.                                                                          
    IF Polcom.Policy_No <> Li_PolNo THEN DO :
        FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                         AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

        IF NOT AVAIL PolPortf THEN DO:
            
            CREATE PolPortf.
            ASSIGN PolPortf.Product        = Polcom.Product 
                   PolPortf.Policy_No      = Polcom.Policy_no 
                   PolPortf.PolicySource   = STRING(LI_SRCPIN)
                   PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END. 
        ELSE DO :
            ASSIGN 
                PolPortf.PolicySource   = STRING(LI_SRCPIN)
                PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
/*            RETURN "Post_Smamvi: Policy Portfolio already exists " +  LC_PRODUCT + "\" + STRING(LI_POLNO).*/
        END.   
    END.       
    
    Dyn-Func().
    RETURN "".
END. /*fUNCTION Post_SMAPA*/


FUNCTION CRCVR_POLSDATA RETURNS CHAR:

    DEF VAR LC_ATTRIBUTE  AS CHAR NO-UNDO.

    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "CRCVR_POLSDATA: T-ASSOCIATE NOT AVAILABLE : SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO).
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CRCVR_POLSDATA:POLCOM NOT AVAILABLE :SERIAL NUMBER " + T-ASSOCIATE.T-TO.
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "Post_Polcom: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    FIND POLSMA WHERE POLSMA.POL_SERNO = POLCOM.POL_SERNO
                  AND POLSMA.SMA_NO    = 1 NO-ERROR.
    IF NOT AVAIL POLSMA  THEN RETURN "CRCVR_POLSDATA:POLSMA NOT AVAILABLE :SERIAL NUMBER " + STRING(POLCOM.POL_SERNO).
    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\POLSDATA.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_Type).
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.
    IF Polcom.Policy_No <> Li_PolNo THEN DO :
        FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                         AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

        IF NOT AVAIL PolPortf THEN DO:
            
            CREATE PolPortf.
            ASSIGN PolPortf.Product        = Polcom.Product 
                   PolPortf.Policy_No      = Polcom.Policy_no 
                   PolPortf.PolicySource   = STRING(LI_SRCPIN)
                   PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END. 
        ELSE DO :
            ASSIGN 
                PolPortf.PolicySource   = STRING(LI_SRCPIN)
                PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
/*            RETURN "Post_Smamvi: Policy Portfolio already exists " +  LC_PRODUCT + "\" + STRING(LI_POLNO).*/
        END.   
    END.       
    Dyn-Func().
    RETURN "".
END. /*fUNCTION CRCVR_POLSDATA*/


FUNCTION CRCVR_Polatm RETURNS CHAR:
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "CRCVR_Polatm: T-Associate Not Available : SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO).
        FIND Polcom WHERE Polcom.Pol_Serno = INT(T-Associate.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CRCVR_Polatm:Polcom Not Available :Serial number " + T-ASSOCIATE.T-TO.
    END.
    ELSE DO:
        FIND Polcom WHERE Polcom.Rec_Type  = "0"
                      AND Polcom.Product   = Lc_Product
                      AND Polcom.Policy_No = LI_PolNo  NO-ERROR.
        IF NOT AVAIL Polcom THEN RETURN "Post_Polcom: Polcom " + Lc_Product + "\" + STRING(LI_POLNO) + " Not Found" .
    END.
    
    
      ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\Polatm.p", GL_Develop).
      RUN VALUE(LC_Program) (INPUT Polcom.Pol_Serno,Li_Serno,INPUT LI_SRCPIN, INPUT LC_Type).
      IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.
      IF Polcom.Policy_No <> Li_PolNo THEN DO :
          FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                           AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

          IF NOT AVAIL PolPortf THEN DO:

              CREATE PolPortf.
              ASSIGN PolPortf.Product        = Polcom.Product 
                     PolPortf.Policy_No      = Polcom.Policy_no 
                     PolPortf.PolicySource   = STRING(LI_SRCPIN)
                     PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
          END. 
          ELSE DO :
              ASSIGN 
                  PolPortf.PolicySource   = STRING(LI_SRCPIN)
                  PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
  /*            RETURN "Post_Smamvi: Policy Portfolio already exists " +  LC_PRODUCT + "\" + STRING(LI_POLNO).*/
          END.   
      END.       

    Dyn-Func().
    RETURN "".
END. /*fUNCTION CRCVR_POLSDATA*/


FUNCTION Pre_POLSPCL RETURNS CHAR : 
    DEF VAR    I         AS INT NO-UNDO.
    DEF BUFFER B-Polspcl FOR Polspcl.
    FIND POLSPCL WHERE POLSPCL.POL_SERNO = LI_SERNO 
                   AND Polspcl.RECTYPE   = LC_PolSpclType /*should be a global var */ 
                   AND Polspcl.RECNo     = LI_PolSpclRecNo
                   AND Polspcl.UserDefined   = LL_PolSpclUserDefined NO-ERROR.
    IF NOT AVAIL PolSpcl THEN RETURN "Error " .
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN 
            RETURN "Pre_POLSPCL:T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + "AND SERIAL NUMBER  " + STRING(LI_SERNO)  .

        FIND B-Polspcl WHERE B-Polspcl.POL_SERNO = INT(T-ASSOCIATE.T-TO) 
                         AND B-Polspcl.RECTYPE   = LC_PolSpclType /*should be a global var */ 
                         AND B-Polspcl.RECNo     = LI_PolSpclRecNo
                         AND B-Polspcl.UserDefined   = LL_PolSpclUserDefined NO-ERROR.
        IF AVAIL B-POLSPCL THEN DELETE B-POLSPCL. 
        ASSIGN POLSPCL.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR. /*created in dyntbl */
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_Polspcl Error : Primary Key Violation " + STRING(Li_SerNo) + LC_PolSpclType + string(LI_PolSpclRecNo) + STRING(LL_PolSpclUserDefined).
        
    END.
    Dyn-Func().     
    RETURN "". 
END.
/**/

FUNCTION Pre_MSMADEP RETURNS CHAR :
    DEF VAR    I         AS INT NO-UNDO.
    DEF BUFFER B-Msmadep FOR MsmaDep.
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN) 
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN RETURN "Pre_MSMADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(Li_Serno)  .
        FIND Polcom WHERE Polcom.Pol_Serno   = INT(T-ASSOCIATE.T-TO) NO-LOCK NO-ERROR.
        IF NOT AVAIL Polcom  THEN RETURN "Pre_MSMADEP :Polcom not available, Policy Serial no  " + T-Associate.T-To. 
        
        /*
        FOR EACH MSMADEP WHERE Msmadep.Product       = Polcom.Product 
                           AND MSMADEP.Policy_No     = LI_SERNO:
            FIND B-Msmadep WHERE B-Msmadep.Product   = Msmadep.Product 
                             AND B-Msmadep.Policy_No = INT(T-ASSOCIATE.T-TO)
                             AND B-Msmadep.CertNo    = Msmadep.CertNo  
                             AND B-Msmadep.Dep_No    = Msmadep.Dep_No  
                             AND B-Msmadep.RecType   = Msmadep.RecType NO-ERROR.
            IF AVAIL B-MsmaDep  THEN DELETE B-Msmadep.
                   MSMADEP.Policy_No = INT(T-ASSOCIATE.T-TO).
        END.    */
        FIND MSMADEP WHERE MSMADEP.Pin       = li_trvinspin 
                       AND MSMADEP.Product   = Polcom.Product 
                       AND MSMADEP.Policy_No = (-1) * Li_Serno NO-ERROR.
        IF NOT AVAIL Msmadep  THEN RETURN "Pre_MSMADEP: Msmadep NOT AVAILABLE FOR SERIAL NO" + STRING(LI_SERNO).
        MSMADEP.Policy_NO = INT(T-ASSOCIATE.T-TO) . 
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "PIN"
                           AND T-ASSOCIATE.T-FROM   = STRING(MSMADEP.PIN) NO-ERROR.
        IF NOT AVAILABLE T-ASSOCIATE THEN
            RETURN "Pre_MSMADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(MSMADEP.PIN)  .
        ASSIGN MSMADEP.PIN = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN "Pre_MSMADEP Error : Primary Key Violation " + STRING(MSMADEP.Policy_No) + STRING(T-Associate.T-To).
    END.
    ELSE DO :
      FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                         AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                         AND T-ASSOCIATE.T-TO     = STRING(li_Serno) NO-ERROR.
      IF NOT AVAILABLE T-ASSOCIATE THEN
                RETURN "Pre_MSMADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(MSMADEP.PIN)  .
      FIND MSMADEP WHERE MSMADEP.Pin       = Li_TrvInsPin
                     AND MSMADEP.Product   = Polcom.Product 
                     AND MSMADEP.Policy_No = INT(T-Associate.T-From) * (-1) NO-ERROR.
      IF NOT AVAIL msmadep  THEN MESSAGE "not avail here " .
      
      FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                         AND T-ASSOCIATE.T-TYPE   = "PIN"
                         AND T-ASSOCIATE.T-FROM   = STRING(MSMADEP.PIN) NO-ERROR.
      IF NOT AVAILABLE T-ASSOCIATE THEN
                RETURN "Pre_MSMADEP :T-ASSOCIATE NOT AVAILABLE:SOURCE PIN " + STRING(LI_SRCPIN) + " ,PIN: " + STRING(MSMADEP.PIN)  .
      ASSIGN MSMADEP.PIN = INT(T-ASSOCIATE.T-TO)
             Msmadep.Policy_no = Li_Serno NO-ERROR.
      IF ERROR-STATUS:ERROR THEN RETURN "Pre_MSMADEP Error : Primary Key Violation " + STRING(Li_SerNo) + STRING(T-Associate.T-To).

    END.
    Dyn-Func().
    RETURN "".
END.


FUNCTION CRCVR_MSMADEP RETURNS CHAR:
    DEF VAR LC_ATTRIBUTE  AS CHAR NO-UNDO.
    IF NOT LL_UPDATEPOL  THEN DO:
        FIND T-ASSOCIATE WHERE T-ASSOCIATE.T-SRCPIN = STRING(LI_SRCPIN)
                           AND T-ASSOCIATE.T-TYPE   = "POLSERNO"
                           AND T-ASSOCIATE.T-FROM   = STRING(LI_SERNO) NO-LOCK NO-ERROR.
        IF NOT AVAIL T-ASSOCIATE  THEN RETURN "CRCVR_MSMADEP: T-ASSOCIATE NOT AVAILABLE : SOURCE PIN " + STRING(LI_SRCPIN) + " AND SERIAL NUMBER " + STRING(LI_SERNO).
        FIND POLCOM WHERE POLCOM.POL_SERNO = INT(T-ASSOCIATE.T-TO) NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CRCVR_MSMADEP:POLCOM NOT AVAILABLE :SERIAL NUMBER " + T-ASSOCIATE.T-TO.
    END.
    ELSE DO:
        FIND POLCOM WHERE POLCOM.REC_TYPE  = "0"
                      AND POLCOM.PRODUCT   = LC_PRODUCT  
                      AND POLCOM.POLICY_NO = LI_POLNO  NO-ERROR.
        IF NOT AVAIL POLCOM  THEN RETURN "CrCvr_MSMADEP: POLCOM " + LC_PRODUCT + "\" + STRING(LI_POLNO) + " NOT FOUND" .
    END.

    ASSIGN LC_Program = GetProgram("INSUR\PROD\POS\MSMADEP.P", GL_Develop).
    RUN VALUE(LC_Program) (INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN,INPUT LC_TYPE). /*(INPUT POLCOM.POL_SERNO,INPUT LI_SRCPIN).*/
    IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.
    IF Polcom.Policy_No <> Li_PolNo THEN DO :
        FIND PolPortf WHERE PolPortf.Product    = Polcom.Product 
                         AND PolPortf.Policy_no = Polcom.Policy_No  NO-ERROR.

        IF NOT AVAIL PolPortf THEN DO:
            
            CREATE PolPortf.
            ASSIGN PolPortf.Product        = Polcom.Product 
                   PolPortf.Policy_No      = Polcom.Policy_no 
                   PolPortf.PolicySource   = STRING(LI_SRCPIN)
                   PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
        END. 
        ELSE DO :
            ASSIGN 
                PolPortf.PolicySource   = STRING(LI_SRCPIN)
                PolPortf.SourcePolicyNo = (IF LOOKUP(GC_CoDir,"AROPE") = 0 THEN STRING(Li_PolNo) ELSE STRING(Li_PolNo) + "-" + STRING(Li_OldPIN)).
/*            RETURN "Post_Smamvi: Policy Portfolio already exists " +  LC_PRODUCT + "\" + STRING(LI_POLNO).*/
        END.   
    END.       

    Dyn-Func().
    RETURN "".
END. /*fUNCTION CRCVR_MSMADEP*/
/**/  
