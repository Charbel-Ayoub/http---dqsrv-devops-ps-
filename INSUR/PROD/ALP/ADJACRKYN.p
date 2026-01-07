/*
   ADJACR Adjust Acquisition and commission rates.
*/

/* Input Parameters */
DEF INPUT  PARAMETER Xamd       AS LOG  NO-UNDO.
DEF INPUT  PARAMETER Xage       AS INT  NO-UNDO.
DEF INPUT  PARAMETER Xtag       AS INT  NO-UNDO.
DEF INPUT  PARAMETER Xprma      AS DEC  NO-UNDO.
DEF INPUT  PARAMETER Xnyr       AS INT  NO-UNDO.
DEF INPUT  PARAMETER Xother     AS CHAR NO-UNDO.

/* Output Parameters */
DEF OUTPUT PARAMETER Xaq        AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Xax        AS INT  NO-UNDO.
DEF OUTPUT PARAMETER Xcm        AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Xcx        AS INT  NO-UNDO.

/* Local Variables */
DEF VAR XAcqStruct AS CHAR NO-UNDO.
DEF VAR XComStruct AS CHAR NO-UNDO.
DEF VAR Xmaxage    AS INT  NO-UNDO.
DEF VAR XnRate     AS INT  NO-UNDO.

DEF VAR Xoprma      AS DEC  NO-UNDO.
DEF VAR Xoaq        AS CHAR NO-UNDO.
DEF VAR Xoax        AS INT  NO-UNDO.
DEF VAR Xocm        AS CHAR NO-UNDO.
DEF VAR Xocx        AS INT  NO-UNDO.
DEF VAR Xotag       AS INT  NO-UNDO.
DEF VAR Xaqs_t      AS CHAR NO-UNDO.
DEF VAR Xaloc_t     AS CHAR NO-UNDO.
DEF VAR LC_WORK     AS CHAR    NO-UNDO.
DEF VAR cLimits     AS CHAR    NO-UNDO.
DEF VAR nLimits     AS INT     NO-UNDO.
DEF VAR cEntry      AS CHAR    NO-UNDO.
DEF VAR LI_I        as int     no-undo.
DEF VAR LI_J        as int     no-undo.
DEF VAR LI_n        as int     no-undo.
DEF VAR LI_tag      as int     no-undo.
DEF VAR LD_maq_x    AS DEC     NO-UNDO.
DEF VAR LD_mcm_x    AS DEC     NO-UNDO.
DEF VAR LD_rate     AS DEC     NO-UNDO.
DEF VAR LD_WORK     AS DEC     NO-UNDO.
DEF VAR LI_AGE      as int     no-undo.
DEF VAR LI_otag     as int     no-undo.
DEF VAR LD_PRM      AS DEC     NO-UNDO.
DEF VAR LI_TRM      AS INT     NO-UNDO.
DEF VAR Aprv        AS CHAR    NO-UNDO.
DEF VAR Cprv        AS CHAR    NO-UNDO.
DEF VAR Anew        AS CHAR    NO-UNDO.
DEF VAR Cnew        AS CHAR    NO-UNDO.
DEF VAR Aold        AS CHAR    NO-UNDO.
DEF VAR Cold        AS CHAR    NO-UNDO.
DEF VAR LI_NUM_RATE AS INT     NO-UNDO.

/* Include Files */
{INSUR\PROD\ALPSTR.I "SHARED"}
{incl\sysvar.i}
{incl\dq-lookup.i}

/* Prepare Variables */
FIND FIRST T-STRALP NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-STRALP THEN RETURN "ERROR Product Strategy not found".
ASSIGN XAcqStruct = T-STRALP.AcqRegularRates
       XComStruct = T-STRALP.ComRegularRates
       Xmaxage    = T-STRALP.AcqComTermAge
       XnRate     = T-STRALP.AcqComNbrRates.

IF t-stralp.termlifeplan AND Xamd THEN DO:
   IF Xother <> "" THEN DO:
       ASSIGN   Xoaq   =        DQ-LOOKUP("ORG_ACQ" , Xother, "" , "=|")
                Xoax   = INT (  DQ-LOOKUP("ORG_ACQY", Xother, "0", "=|"))
                Xocm   =        DQ-LOOKUP("ORG_COM" , Xother, "" , "=|")
                Xocx   = INT (  DQ-LOOKUP("ORG_COMY", Xother, "0", "=|")).
    END.
    ASSIGN  Xaq = Xoaq                     /*  Restore Old Acquisition List,*/
            Xcm = Xocm                     /*     and   "  Commission      .*/
            Xax = Xoax
            Xcx = Xocx.
    RETURN "".
END.

assign LI_NUM_RATE = max(XnRate - 1,1)
       Li_tag      = MIN(Xtag,Xmaxage).

IF XAcqStruct = "" OR NUM-ENTRIES(XAcqStruct, "|") < 2 THEN XAcqStruct = "999:0:0:Y|".
IF XComStruct = "" OR NUM-ENTRIES(XComStruct, "|") < 2 THEN XComStruct = "999:0:0|".

RUN GETMAXRATE (ENTRY(1, XAcqStruct, "|"), "",LI_NUM_RATE, OUTPUT LD_maq_x).
RUN GETMAXRATE (ENTRY(1, XComStruct, "|"), "",LI_NUM_RATE, OUTPUT LD_mcm_x).

IF t-stralp.termlifeplan THEN ASSIGN LD_mcm_x = 0 
                                     LD_maq_x = 0.
MESSAGE ENTRY(1, XComStruct, "|") SKIP Xage SKIP li_tag SKIP LD_mcm_x.

/* New Business */
IF NOT Xamd  THEN DO:
   RUN GetRateStr (ENTRY(1, XAcqStruct, "|"), Xage, li_tag, LD_maq_x, 1, LI_NUM_RATE,FALSE ,OUTPUT Xaq).
   RUN GetRateStr (ENTRY(1, XComStruct, "|"), Xage, li_tag, LD_mcm_x, 1, LI_NUM_RATE,t-stralp.termlifeplan,OUTPUT Xcm).
   assign Xax = 1
          Xcx = 1.
   RETURN "".
END.
/*
*............................. AMENDMENT ......................................
*/
IF Xother <> "" THEN DO:
   ASSIGN   Xoprma = DEC (  DQ-LOOKUP("ORG_PRM" , Xother, STRING(Xprma), "=|"))
            Xoaq   =        DQ-LOOKUP("ORG_ACQ" , Xother, Xaq , "=|")
            Xoax   = INT (  DQ-LOOKUP("ORG_ACQY", Xother, STRING(Xax), "=|"))
            Xocm   =        DQ-LOOKUP("ORG_COM" , Xother, Xcm , "=|")
            Xocx   = INT (  DQ-LOOKUP("ORG_COMY", Xother, STRING(Xcx), "=|"))
            Xotag  = INT (  DQ-LOOKUP("ORG_TAG" , Xother, STRING(Xtag), "=|"))
            Xaqs_t =        DQ-LOOKUP("ORG_ACQT", Xother, "" , "=|")
            Xaloc_t =       DQ-LOOKUP("ORG_ALOCT", Xother, "" , "=|").
END.
ASSIGN  Xaq = Xoaq                     /*  Restore Old Acquisition List,*/
        Xcm = Xocm                     /*     and   "  Commission      .*/
        Xax = Xoax
        Xcx = Xocx
        LD_PRM = Xprma - Xoprma                         /* DELTA(Premium)*/
        LI_TRM = Xtag - Xotag.                  /* DELTA(Term age)*/
IF LD_PRM = 0 AND LI_TRM = 0 THEN RETURN "".          /* Same PREMIUM & POLICY TERM*/
/*
*...................... POLICY TERM was modified ..............................
*/

IF LI_TRM <> 0 THEN DO:
   ASSIGN LI_age  = Xage - Xnyr
          LI_otag = MIN(Xotag,Xmaxage).
   /*................... Acquisition ...........*/
   RUN GET_DELTA_STR (Xoaq, ENTRY(1, XAcqStruct, "|"), Xax, LI_AGE, li_tag, LI_OTAG, LD_maq_x, LI_NUM_RATE, OUTPUT Xaq).
   /*....................COMMISSION.....................*/
   RUN GET_DELTA_STR (Xocm, ENTRY(1, XComStruct, "|"), Xcx, LI_AGE, li_tag, LI_OTAG, LD_mcm_x, LI_NUM_RATE, OUTPUT Xcm).
END.
/*
*.......................... PREMIUM was modified and > 0 ......................
*
*/
IF LD_PRM > 0 THEN DO:

   /*..................... IF ORIGINAL AGE TO BE APPLY ON AMENDMENT 
   *..................... CHANGE NEXT SENTENCE TO LI_age=Xage - Xnyr  */
   ASSIGN LI_age = Xage
          Aprv = Xaq
          Cprv = Xcm.
   RUN GetRateStr (ENTRY(1, XAcqStruct, "|"), LI_age, li_tag, LD_maq_x, LD_PRM, LI_NUM_RATE,FALSE ,OUTPUT Anew).
   RUN GetRateStr (ENTRY(1, XComStruct, "|"), LI_age, li_tag, LD_mcm_x, LD_PRM, LI_NUM_RATE,FALSE ,OUTPUT Cnew).

   ASSIGN Xaq = ""
          Xcm = ""
          Aold = FILL(",",LI_NUM_RATE)
          Cold = FILL(",",LI_NUM_RATE).
   DO LI_i = 1 TO LI_NUM_RATE + 1:
       IF LI_i > LI_NUM_RATE + 2 - Xax THEN
          LI_j = LI_NUM_RATE + 1.
        ELSE
          LI_j = Xax + LI_i - 1.

       IF ENTRY(3,ENTRY(LI_I,Anew),":") <> ENTRY(3,ENTRY(LI_J,Xoaq),":") THEN DO:
          IF ENTRY(3,ENTRY(LI_I,Anew),":") = "Y" THEN DO:
             ENTRY(LI_I,Aold) = ENTRY(LI_I,Xaqs_t).
          END.
           ELSE DO: /* ENTRY(3,ENTRY(LI_I,Anew),":") = "N" */
               ASSIGN Ld_Work = (DEC(ENTRY(LI_I,Xaqs_t)) + DEC(ENTRY(LI_I,Xaloc_t))) / 100
                      Ld_Work = round(DEC(ENTRY(LI_I,Xaqs_t)) / Ld_Work,2).
               ENTRY(LI_I,Aold) = STRING(ld_work * Xoprma).
           END.
       END.
       ELSE DO:
            ENTRY(LI_I,Aold) = STRING(DEC(ENTRY(2,ENTRY(LI_J,Aprv),":")) * Xoprma).
       END.
       /*
       IF ENTRY(3,ENTRY(LI_I,Anew),":") = ENTRY(3,ENTRY(LI_J,Xoaq),":") THEN DO:
          ENTRY(LI_I,Aold) = STRING(DEC(ENTRY(2,ENTRY(LI_J,Aprv),":")) * Xoprma).
       END.
       ELSE DO:
             ENTRY(LI_I,Aold) = STRING((DEC(ENTRY(LI_I,Xaqs_t)) / 100) * Xoprma).
             lc_work = ENTRY(LI_I,Anew).
             ENTRY(3,LC_WORK,":") = "Y".
             ENTRY(LI_I,Anew) = LC_WORK.
       END.
       */
       LD_RATE = DEC(ENTRY(2,ENTRY(LI_I,Anew),":")).
       LD_RATE = ROUND((LD_RATE + dec(ENTRY(LI_I,Aold))) / Xprma , 2).
       IF LD_RATE < LD_maq_x THEN LD_RATE = LD_maq_x.
       lc_work = ENTRY(LI_I,Anew).
       ENTRY(2,lc_work,":") = STRING(LD_RATE).
       ENTRY(LI_I,Anew) = lc_work.
              
       IF LI_i > 6 - Xcx THEN
          LI_j = LI_NUM_RATE + 1.
        ELSE
          LI_j = Xcx + LI_i - 1.

       ENTRY(LI_I,Cold) = STRING(DEC(ENTRY(2,ENTRY(LI_J,Cprv),":")) * Xoprma).
       LD_RATE = DEC(ENTRY(2,ENTRY(LI_I,Cnew),":")).
       LD_RATE = ROUND((LD_RATE + dec(entry(li_i,Cold))) / Xprma ,2).
       IF LD_RATE < LD_mcm_x THEN ld_rate = LD_mcm_x.
       lc_work = ENTRY(LI_I,Cnew).
       ENTRY(2,Lc_work,":") = STRING(LD_RATE).
       ENTRY(LI_I,Cnew) = lc_work.
       
   end.

   LI_i = LI_NUM_RATE + 1.
   lc_work = ENTRY(LI_I,Anew).
   ENTRY(2,lc_work,":") = STRING(LD_maq_x).
   ENTRY(LI_I,Anew) = lc_work.
   lc_work = ENTRY(LI_I,Cnew).
   ENTRY(2,lc_work,":") = STRING(LD_mcm_x).
   ENTRY(LI_I,Cnew) = lc_work.

   ASSIGN Xaq = Anew
          Xcm = Cnew
          Xax = 1
          Xcx = 1.       /* Reset indexes to 1. */
END. /*LD_PRM > 0 */

RETURN "".

PROCEDURE GET_UP_LOOKUP:
    DEF INPUT  PARAMETER PC_STRING AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_VALUE  AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_TYPE   AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_DELIM  AS CHAR NO-UNDO.
    DEF OUTPUT PARAMETER PC_RETURN AS CHAR NO-UNDO.
    /*************/
    DEF VAR LC_e_DLM AS CHAR NO-UNDO.
    DEF VAR LC_v_DLM AS CHAR NO-UNDO.
    DEF VAR LI_I     AS INT  NO-UNDO.
    DEF VAR LC_VALUE AS CHAR NO-UNDO.
    DEF VAR LC_ENTRY AS CHAR NO-UNDO.
    DEF VAR LL_OK    AS LOG  NO-UNDO.
    /*************/
    IF PC_STRING = "" THEN RETURN "".
    
    ASSIGN LC_e_DLM = (IF SUBSTR(PC_DELIM,2,1) = "" THEN "," ELSE SUBSTR(PC_DELIM,2,1))
           LC_v_DLM = (IF SUBSTR(PC_DELIM,1,1) = "" THEN ":" ELSE SUBSTR(PC_DELIM,1,1)).
    DO LI_I = 1 TO NUM-ENTRIES(PC_STRING,LC_e_DLM):
       ASSIGN LC_ENTRY = ENTRY(LI_I,PC_STRING,LC_e_DLM)
              LC_VALUE = ENTRY(1,LC_ENTRY,LC_v_DLM).
       ASSIGN LL_OK = FALSE.
       CASE PC_TYPE:
          WHEN "Int"  THEN IF INT(PC_VALUE) <= INT(LC_VALUE) THEN ASSIGN LL_OK = TRUE.
          WHEN "dec"  THEN IF dec(PC_VALUE) <= dec(LC_VALUE) THEN ASSIGN LL_OK = TRUE.
          WHEN "char" THEN IF     PC_VALUE  <=     LC_VALUE  THEN ASSIGN LL_OK = TRUE.
       END.
       IF LL_OK THEN DO:
          PC_RETURN = LC_ENTRY.
          RETURN "".
       END.
    END.
    RETURN "".
END PROCEDURE.

PROCEDURE GETMAXRATE:
    DEF INPUT  PARAMETER PC_STRING AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_DELIM  AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PI_nRate  AS INT  NO-UNDO.
    DEF OUTPUT PARAMETER PD_MAX    AS DEC  NO-UNDO.
    /*************/
    DEF VAR LC_e_DLM AS CHAR NO-UNDO.
    DEF VAR LC_v_DLM AS CHAR NO-UNDO.
    DEF VAR LI_I     AS INT  NO-UNDO.
    DEF VAR LD_VALUE AS DEC  NO-UNDO.
    DEF VAR LC_ENTRY AS CHAR NO-UNDO.
    /*************/
    IF PC_STRING = "" THEN RETURN "".
    RUN GET_UP_LOOKUP (PC_STRING,STRING(PI_nRate + 1),"INT",PC_DELIM, OUTPUT LC_WORK).    

    ASSIGN LC_e_DLM = (IF SUBSTR(PC_DELIM,2,1) = "" THEN "," ELSE SUBSTR(PC_DELIM,2,1))
           LC_v_DLM = (IF SUBSTR(PC_DELIM,1,1) = "" THEN ":" ELSE SUBSTR(PC_DELIM,1,1)).
    ASSIGN LD_VALUE = DEC(ENTRY(3,LC_WORK,LC_v_DLM))
           PD_MAX = LD_VALUE.
RETURN "".
END PROCEDURE.

PROCEDURE GetRateStr:
    DEF INPUT  PARAMETER PC_STRING AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PI_AGE    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PI_tag    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PD_MAX    AS DEC  NO-UNDO.
    DEF INPUT  PARAMETER PD_PRM    AS DEC  NO-UNDO.
    DEF INPUT  PARAMETER PI_nRate  AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PL_TERM   AS LOG  NO-UNDO.
    DEF OUTPUT PARAMETER PC_RETURN AS CHAR NO-UNDO.
    /****************/
    DEF VAR LI_I        as int     no-undo.
    DEF VAR LI_J        as int     no-undo.
    DEF VAR LI_JJ       as int     no-undo.
    DEF VAR LI_n        as int     no-undo.
    DEF VAR LC_WORK     AS CHAR    NO-UNDO.
    DEF VAR LD_RATE     AS DEC     NO-UNDO.
    /****************/
   ASSIGN PC_RETURN = FILL(",",PI_nRate).
   DO LI_I = 0 TO PI_nRate:
       li_n = Pi_tag - ( PI_age + LI_I).
       IF li_n <= 0 then do:
          li_n = 1.
       END.
       LI_J = LI_I + 1.
       LI_JJ = LI_J.
       IF PL_TERM THEN li_jj = PI_age.
       RUN GET_UP_LOOKUP (PC_STRING,STRING(LI_JJ),"INT","", OUTPUT LC_WORK).

       LD_RATE = MIN(DEC(ENTRY(3,LC_WORK,":")), DEC(ENTRY(2,LC_WORK,":")) * li_n) * PD_PRM.
       IF LD_RATE < PD_MAX THEN LD_RATE = PD_MAX.
       ENTRY(LI_J,PC_RETURN) = string(li_j) + ":" + string(ld_rate) 
             + (IF NUM-ENTRIES(LC_WORK,":") > 3 THEN ":" + ENTRY(4,LC_WORK,":") ELSE "").
   END. /* LI_I */
RETURN "".
END PROCEDURE.

PROCEDURE GET_DELTA_STR:
    DEF INPUT  PARAMETER PC_OLDSTR AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PC_STRING AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER PI_ENTRY  AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PI_AGE    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PI_tag    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PI_otag    AS INT  NO-UNDO.
    DEF INPUT  PARAMETER PD_MAX    AS DEC  NO-UNDO.
    DEF INPUT  PARAMETER PI_nRate  AS INT  NO-UNDO.
    DEF OUTPUT PARAMETER PC_RETURN AS CHAR NO-UNDO.
    /**************************/
    DEF VAR S_tbl1      AS CHAR    NO-UNDO.
    DEF VAR S_tbl2      AS CHAR    NO-UNDO.
    DEF VAR S_tbl3      AS CHAR    NO-UNDO.
    DEF VAR X_tbl1      AS CHAR    NO-UNDO.
    DEF VAR X_tbl2      AS CHAR    NO-UNDO.
    DEF VAR X_tbl3      AS CHAR    NO-UNDO.
    DEF VAR N_tbl1      AS CHAR    NO-UNDO.
    DEF VAR N_tbl2      AS CHAR    NO-UNDO.
    DEF VAR N_tbl3      AS CHAR    NO-UNDO.
    DEF VAR LI_I        as int     no-undo.
    DEF VAR LC_WORK     AS CHAR    NO-UNDO.
    /**************************/
   ASSIGN   S_tbl1 = FILL(",",PI_nRate)
            S_tbl2 = FILL(",",PI_nRate)
            S_tbl3 = FILL(",",PI_nRate)
            X_tbl1 = FILL(",",PI_nRate)
            X_tbl2 = FILL(",",PI_nRate)
            X_tbl3 = FILL(",",PI_nRate)
            N_tbl1 = FILL(",",PI_nRate)
            N_tbl2 = FILL(",",PI_nRate)
            N_tbl3 = FILL(",",PI_nRate).

   DO LI_i = 1 TO PI_nRate + 1:

       RUN GET_UP_LOOKUP (PC_OLDSTR,STRING(LI_I),"INT","", OUTPUT LC_WORK).
       ENTRY(li_i,X_TBL2) = ENTRY(2,LC_WORK,":").

       RUN GET_UP_LOOKUP (PC_STRING,STRING(LI_I),"INT","", OUTPUT LC_WORK).
       assign ENTRY(li_i,S_TBL1) = ENTRY(2,LC_WORK,":")
              ENTRY(li_i,S_TBL2) = ENTRY(3,LC_WORK,":").

       IF DEC(ENTRY(li_i,S_TBL1)) <= 0 THEN 
          ASSIGN ENTRY(LI_I,S_TBL3) = "0".
       ELSE 
          ASSIGN ENTRY(LI_I,S_TBL3) = STRING(INT(DEC(ENTRY(li_i,S_TBL2)) / DEC(ENTRY(li_i,S_TBL1)))).

       IF (INT(ENTRY(LI_I,S_TBL3)) * DEC(ENTRY(li_i,S_TBL1))) <> DEC(ENTRY(li_i,S_TBL2)) THEN
          ASSIGN ENTRY(LI_I,S_TBL3) = STRING(INT(ENTRY(LI_I,S_TBL3)) + 1).

       ENTRY(li_i,X_TBL3) = STRING(MIN((PI_otag - (PI_Age + LI_i - 1)),INT(ENTRY(LI_I,S_TBL3)))).
       
       IF INT(ENTRY(LI_I,X_TBL3)) <= 0 THEN
          ASSIGN ENTRY(LI_I,X_TBL3) = "1"
                 ENTRY(LI_I,X_TBL1) = ENTRY(LI_I,X_TBL2).
        ELSE
          ASSIGN ENTRY(LI_I,X_TBL1) = string(ROUND( DEC(ENTRY(LI_I,X_TBL2)) / INT(ENTRY(LI_I,X_TBL3)),2)).

       ASSIGN ENTRY(LI_I,N_TBL1) = ENTRY(LI_I,X_TBL1)
              ENTRY(LI_I,N_TBL3) = STRING(MIN((Pi_tag - (PI_age + LI_i - 1)), INT(ENTRY(LI_I,S_TBL3)))).
       IF INT(ENTRY(LI_I,N_TBL3)) < 0 THEN
          ASSIGN ENTRY(LI_I,N_TBL3) = "0".

       ASSIGN ENTRY(LI_I,N_TBL2) = STRING(ROUND(DEC(ENTRY(LI_I,N_TBL1)) * INT(ENTRY(LI_I,N_TBL3)),2)).
       IF DEC(ENTRY(LI_I,N_TBL2)) < PD_MAX THEN
          ENTRY(LI_I,N_TBL2) = STRING(PD_MAX).
   END. /*DO LI_I*/
   
   IF PI_ENTRY > 1 THEN DO:
      DO LI_I = 1 TO PI_ENTRY - 1:
         PC_RETURN = PC_RETURN + "," + ENTRY(LI_I,PC_OLDSTR).
      END.
   END.
   DO li_i = PI_ENTRY TO PI_nRate + 1:
       PC_RETURN = PC_RETURN + "," + string(li_I) + ":" + ENTRY(LI_I,N_TBL2) +
                   (IF NUM-ENTRIES(LC_WORK,":") > 3 THEN ":" + ENTRY(4,LC_WORK,":") ELSE "").
   END.
   IF SUBSTR(PC_RETURN,1,1) = "," THEN PC_RETURN = SUBSTR(PC_RETURN,2).
RETURN "".
END PROCEDURE.
