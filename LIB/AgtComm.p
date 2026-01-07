DEF VAR    LD_OvrRates               AS DEC  EXTENT 4        NO-UNDO.
DEF VAR    LD_OvrComRate             AS DEC                  NO-UNDO.

DEF INPUT  PARAMETER LC_AgtCode      LIKE POLCOM.Agt_Code    NO-UNDO.
DEF INPUT  PARAMETER LI_AgtLevel     AS INT                  NO-UNDO.
DEF INPUT  PARAMETER LC_AgtType      AS CHAR                 NO-UNDO.
DEF INPUT  PARAMETER LC_Product      LIKE POLCOM.Product     NO-UNDO.
DEF INPUT  PARAMETER LI_Str          LIKE POLCOM.Str_No      NO-UNDO.
DEF INPUT  PARAMETER LD_SubComRate   LIKE SUBFYL.Com_Rate    NO-UNDO.
DEF INPUT  PARAMETER LD_SubIssued    LIKE SUBFYL.Issued      NO-UNDO.
DEF OUTPUT PARAMETER LD_AdjComRate   AS DEC                  NO-UNDO.


FOR EACH PRODSTR WHERE PRODSTR.Product = LC_Product
                   AND PRODSTR.Str_No  = LI_Str NO-LOCK:
    IF LC_AgtType = "M" AND LI_AgtLevel > 0 THEN DO: 
       FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
           IF NOT AVAILABLE PYRAMID THEN
              ASSIGN LD_OvrRates = 100.
           ELSE DO:
               IF PYRAMID.Effective > LD_SubIssued THEN DO:
                  ASSIGN LD_OvrRates [1] = PYRAMID.Previous_Pct[1] 
                         LD_OvrRates [2] = PYRAMID.Previous_Pct[2] 
                         LD_OvrRates [3] = PYRAMID.Previous_Pct[3] 
                         LD_OvrRates [4] = PYRAMID.Previous_Pct[4].
               END.
               ELSE DO:
                  ASSIGN LD_OvrRates [1] = PYRAMID.Override_Pct[1] 
                         LD_OvrRates [2] = PYRAMID.Override_Pct[2] 
                         LD_OvrRates [3] = PYRAMID.Override_Pct[3] 
                         LD_OvrRates [4] = PYRAMID.Override_Pct[4].
               END.
           END.
       ASSIGN LD_AdjComRate = ROUND(LD_SubComRate * LD_OvrRates[LI_AgtLevel] / 100,2)
              /*LD_OvrComRate = 100 - LD_OvrRates[LI_AgtLevel]*/.
       /*IF PRODSTR.Ovrd_Period < LI_PolYear + 1 THEN
              LD_OvrComRate = 0.*/
    END.
    ELSE DO:
       ASSIGN LD_AdjComRate = LD_SubComRate
              LD_OvrComRate = 0.
    END.
END. 


