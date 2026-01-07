/*   File: insur\prod\AMITarif.p
  Purpose: Compute MVI Premium 
*/

DEF PARAMETER BUFFER SMAMVI FOR SMAMVI.
DEF OUTPUT PARAMETER PL_Decline AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER PC_Message AS CHAR NO-UNDO.

/* Declare MVI Pre-processors and Variables */

{insur\prod\MVI-VAR.i}  /* Declare MVI Variables & Pre-processors */
{insur\tech\TEMPSTR.i}        /* Define TEMP-TABLE TEMPSTR */

DEF VAR LD_Work             AS DEC     NO-UNDO.
DEF VAR LD_Loading          AS DEC     NO-UNDO.
DEF VAR LD_MinPremium       AS DEC     NO-UNDO.
DEF VAR LD_MinPremAdj       AS DEC     NO-UNDO.
DEF VAR LD_TPLLoading       AS DEC     NO-UNDO.
DEF VAR LD_TPLGenLoading    AS DEC     NO-UNDO.
DEF VAR LD_TheftLoading     AS DEC     NO-UNDO.
DEF VAR LD_HoldUpLoading    AS DEC     NO-UNDO.
DEF VAR LD_Rate             AS DEC     NO-UNDO.
DEF VAR LD_UBIPremium       AS DEC     NO-UNDO.
DEF VAR LI_NbrPsg           AS INT     NO-UNDO.
DEF VAR CRLF                AS CHAR    NO-UNDO.

   ASSIGN CRLF             = chr(13) + chr(10)
          LD_Loading       = 0  /* Linear Loading */
          LD_TPLGenLoading = 0  /* Linear Loading */
          LD_Loading       = 1  /* Compound Loading */
          LD_TPLGenLoading = 1  /* Compound Loading */
          PC_Message       = ""
          PL_Decline       = no
          LD_UBIPremium    = 0.
   
   /***** Compute Premiums Logic *****/
   
   FOR EACH TEMPSTR WHERE TEMPSTR.T-Section > " ":
       IF T-Loading = 999.99 THEN DO:
          ASSIGN PC_Message = PC_Message + CRLF + "- " + T-SecName
                 PL_Decline = yes.
       END.
       ELSE DO:
          IF T-Type = "Loading" THEN DO:
             CASE T-Section:
                  WHEN "VBC" THEN ASSIGN LD_TheftLoading  = T-Loading.
                  WHEN "VBH" THEN ASSIGN LD_HoldUpLoading = T-Loading.
                  WHEN "TSI" THEN ASSIGN LD_TPLLoading    = T-Loading.
                  OTHERWISE  DO:
                           ASSIGN LD_Loading = LD_Loading 
                                                 * (1 + (T-Loading / 100))  /* Compound */
                                                 /* + T-Loading       Linear */
                                  LD_TPLGenLoading = LD_TPLGenLoading 
                                                 * (1 + ((IF T-Section = "CDD" 
                                                             THEN 0
                                                             ELSE T-Loading) / 100)).
                        END.
             END.
          END.
          ELSE DO:
             CASE T-Section:
                  WHEN "PSI" THEN DO:
                     ASSIGN LI_NbrPsg = (IF SMAMVI.PsgrScope = "2" 
                                            THEN 1 
                                            ELSE (IF SMAMVI.PsgrScope = "3"
                                                     THEN SMAMVI.NbrSeats
                                                     ELSE (SMAMVI.NbrSeats + 1)))
                            SMAMVI.PsgrPrem = T-Premium * LI_NbrPsg.
                   END.
             END CASE.
          END.
       END.
   END.
   /* ASSIGN LD_Loading = 1 + (LD_Loading / 100).    Linear */
   CASE SMAMVI.CoverType:
        WHEN "C" THEN DO:                    /* Comprehensive */
             IF NOT SMAMVI.Theft THEN           /* THEFT Cover */
                SMAMVI.TheftPrem = 0.
             ELSE DO:
                ASSIGN LD_TheftLoading  = 1 + (LD_TheftLoading / 100)
                       LD_MinPremium    = {&THEFT-MIN-PREM} * LD_TheftLoading
                       SMAMVI.TheftPrem = MAXIMUM(SMAMVI.MarketValue * 
                                                   ({&THEFT-RATE} / 100) * 
                                                   LD_TheftLoading,
                                                  LD_MinPremium).
             END.
             
             IF NOT SMAMVI.HoldUp THEN          /* HOLD-UP Cover */
                SMAMVI.HoldUpPrem = 0.
             ELSE DO:
                ASSIGN LD_HoldUpLoading = 1 + (LD_HoldUpLoading / 100)
                       LD_MinPremium    = {&HOLDUP-MIN-PREM} * LD_HoldUpLoading
                       SMAMVI.HoldUpPrem    = MAXIMUM(SMAMVI.MarketValue * 
                                                    ({&HOLDUP-RATE} / 100) * 
                                                    LD_HoldUpLoading,
                                                  LD_MinPremium).
             END.
             /* TPL COVER */
             ASSIGN LD_Work    = LD_Loading     /* Save Loading */
                    LD_Loading = LD_TPLGenLoading.
             /* Adjust with Unlimited Body Injury */
             IF SMAMVI.UnlimitedBI THEN DO:
                IF {&ULIMITED-BI-MODE} = "P" THEN
                   ASSIGN LD_UBIPremium = {&ULIMITED-BI}.
                ELSE
                   ASSIGN LD_UBIPremium = 0
                          LD_Loading = LD_Loading * (1 + ({&ULIMITED-BI-LOADING} / 100)).
             END.

             ASSIGN SMAMVI.TPLPrem = MAXIMUM({&TPL-BASIC-PREMIUM} * LD_Loading *
                                                 (1 + (LD_TPLLoading / 100)), 
                                              {&TPL-MIN-PREMIUM}) +
                                     LD_UBIPremium
                    LD_Loading      = LD_Work.  /* Restore Loading */

             /* ALL-RISKS COVER */
             /* AROPE - Vehicule Age contains Rates % */
             FIND TEMPSTR WHERE TEMPSTR.T-Section = "VAG" NO-ERROR.
             {&AR-BASIC-RATE} = T-Premium.
             IF {&AR-BASIC-RATE} = 0 THEN DO:
                ASSIGN PC_Message = PC_Message + CRLF + "- Comprehensive Rate% is Nil."
                       PL_Decline = yes.
             END.
             /* Get Comprehensive Loading */
             FIND TEMPSTR WHERE TEMPSTR.T-Section = "CDD" NO-ERROR.
             ASSIGN LD_MinPremAdj   = T-Loading 
                    SMAMVI.SOSPrem  = (IF SMAMVI.SOSCover THEN {&AR-SOS-PREMIUM}  ELSE 0)
                    SMAMVI.ExtPrem  = (IF SMAMVI.ExtCover THEN {&TPL-EXT-PREMIUM} ELSE 0)
                    SMAMVI.FirePrem = ROUND(SMAMVI.MarketValue * ({&FIRE-RATE}     / 100) * LD_Loading, 0)
                    LD_MinPremium   = {&AR-MIN-PREMIUM} * (1 + (LD_MinPremAdj / 100))
                    SMAMVI.CmprPrem = MAXIMUM(SMAMVI.MarketValue *
                                                 ({&AR-BASIC-RATE} / 100) * 
                                                 LD_Loading,
                                              LD_MinPremium)
                                      - (SMAMVI.TPLPrem + SMAMVI.FirePrem).
         END.
        WHEN "T" OR WHEN "B" THEN DO:        /* TPL or Body Injury */ 
             /* Adjust with Unlimited Body Injury */
             IF SMAMVI.UnlimitedBI THEN DO:
                IF {&ULIMITED-BI-MODE} = "P" THEN
                   ASSIGN LD_UBIPremium = {&ULIMITED-BI}.
                ELSE
                   ASSIGN LD_UBIPremium = 0
                          LD_Loading = LD_Loading * (1 + ({&ULIMITED-BI-LOADING} / 100)).
             END.
             ASSIGN SMAMVI.SOSPrem  = (IF SMAMVI.SOSCover THEN {&TPL-SOS-PREMIUM} ELSE 0)
                    SMAMVI.ExtPrem  = (IF SMAMVI.ExtCover THEN {&TPL-EXT-PREMIUM} ELSE 0)
                    SMAMVI.TPLPrem  = MAXIMUM({&TPL-BASIC-PREMIUM} * LD_Loading *
                                                 (1 + (LD_TPLLoading / 100)), 
                                              {&TPL-MIN-PREMIUM}) +
                                      LD_UBIPremium
                    SMAMVI.CmprPrem   = 0
                    SMAMVI.TheftPrem  = 0
                    SMAMVI.FirePrem   = 0
                    SMAMVI.HoldUpPrem = 0.
         END.
   END CASE.

   IF SMAMVI.Substandard <> 0 THEN DO:
      ASSIGN LD_Rate           = (100 + SMAMVI.Substandard) / 100
             SMAMVI.CmprPrem   = ROUND(SMAMVI.CmprPrem   * LD_Rate, 0)
             SMAMVI.TPLPrem    = ROUND(SMAMVI.TPLPrem    * LD_Rate, 0)
             SMAMVI.SOSPrem    = ROUND(SMAMVI.SOSPrem    * LD_Rate, 0)
             SMAMVI.PsgrPrem   = ROUND(SMAMVI.PsgrPrem   * LD_Rate, 0)
             SMAMVI.ExtPrem    = ROUND(SMAMVI.ExtPrem    * LD_Rate, 0)
             SMAMVI.FirePrem   = ROUND(SMAMVI.FirePrem   * LD_Rate, 0)
             SMAMVI.TheftPrem  = ROUND(SMAMVI.TheftPrem  * LD_Rate, 0)
             SMAMVI.HoldUpPrem = ROUND(SMAMVI.HoldUpPrem * LD_Rate, 0).
   END.

   ASSIGN SMAMVI.TotalPrem = ROUND(SMAMVI.CmprPrem  + SMAMVI.TPLPrem    + 
                                   SMAMVI.SOSPrem   + SMAMVI.PsgrPrem   + 
                                   SMAMVI.ExtPrem   + SMAMVI.FirePrem   +
                                   SMAMVI.TheftPrem + SMAMVI.HoldUpPrem +
                                   0.00, 0).
   IF PL_Decline THEN DO:
      ASSIGN PC_Message = CRLF + "** Decline Reason(s):" + CRLF + PC_Message.
   END.
   ELSE DO:
      ASSIGN PC_Message = CRLF + "** Rating Details:" + CRLF +
                          "  - General Loading: " + STRING((LD_Loading - 1) * 100, "->>9.99%") + CRLF +
                          "  - TPL  Loading: " + STRING(LD_TPLLoading, "->>9.99%") + CRLF +
                          "  - TPL  Premium: " + Trim(STRING(SMAMVI.TPLPrem, ">>>,>>>,>>9")) + CRLF +
                          "  - O/D  Premium: " + Trim(STRING(SMAMVI.CmprPrem, ">>>,>>>,>>9")) + CRLF +
                          "  - Fire Premium: " + Trim(STRING(SMAMVI.FirePrem, ">>>,>>>,>>9")) + CRLF +
                          "  - Theft Rate: "  + STRING(LD_TheftLoading,  "->>9.99%") +  " - P= " + 
                                       TRIM(STRING(SMAMVI.TheftPrem, ">>>,>>>,>>9")) + CRLF +
                          "  - HoldUp Rate: " + STRING(LD_HoldUpLoading, "->>9.99%") +  " - P= " + 
                                       TRIM(STRING(SMAMVI.HoldUpPrem, ">>>,>>>,>>9")).
   END.   

RETURN "".

/* eof insur\prod\AMITarif.p */


