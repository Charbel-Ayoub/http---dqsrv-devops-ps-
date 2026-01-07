/*  File: lib\GrossToNet.p
 Purpose: Given the Total Premium, Chg%, Cost, Fixed Stamps, Stamps% Tax% Compute
          the followings:
          a) Net Premium (if Net = 0 otherwise DO NOT CHANGE Net Premium),
          b) Charges Amount
          c) New Charges%
          d) Stamps Amount
          d) Total Amount
*/
DEF INPUT  PARAMETER pTotal   AS DEC NO-UNDO.
DEF INPUT  PARAMETER pChgPct  AS DEC NO-UNDO.
DEF INPUT  PARAMETER pCost    AS DEC NO-UNDO.
DEF INPUT  PARAMETER pFixed   AS DEC NO-UNDO.
DEF INPUT  PARAMETER pStpRate AS DEC NO-UNDO.
DEF INPUT  PARAMETER pTaxRate AS DEC NO-UNDO.
DEF INPUT  PARAMETER iRoundTo AS INT NO-UNDO.
DEF INPUT-OUTPUT PARAMETER pNet     AS DEC NO-UNDO.
DEF OUTPUT PARAMETER pCharges AS DEC NO-UNDO.
DEF OUTPUT PARAMETER pNewChgPct  AS DEC NO-UNDO.
DEF OUTPUT PARAMETER pStamps  AS DEC NO-UNDO.
DEF OUTPUT PARAMETER pTax     AS DEC NO-UNDO.

DEF VAR dTotal AS DEC NO-UNDO.
DEF VAR dAdd   AS DEC NO-UNDO.
ASSIGN dTotal = (pNet + pCost * (1 + (pStpRate + pTaxRate) / 100)) + pFixed
       dAdd = (IF iRoundTo = 0 THEN 0.49 ELSE 0).

IF dTotal > pTotal THEN RETURN "ERROR".

ASSIGN pCharges = pTotal - pFixed
       pCharges = ROUND((pCharges / (1 + (pStpRate + pTaxRate) / 100)) , 2)
       pStamps  = ROUND((pCharges * (pStpRate / 100)) + dAdd, iRoundTo)
       pTax     = ROUND((pCharges * (pTaxRate / 100)) + dAdd, iRoundTo)
       pCharges = pCharges - pCost.
IF pNet = 0 THEN DO:
   ASSIGN pNet = ROUND((pCharges / ((100 + pChgPct) / 100)), 0).
END.
ASSIGN pCharges = pTotal - (pNet + pCost + pStamps + pTax + pFixed).

/*MESSAGE "pCharges = " pTotal "- ( " pNet  " + "  pCost " + "  pStamps " + "  pTax " +"  pFixed ").".*/

IF pTotal > 0 THEN
   pCharges = MAXIMUM(pCharges, 0).
ELSE
   pCharges = MINIMUM(pCharges, 0).
ASSIGN pNewChgPct = ROUND(pCharges * 100 / pNet, 2).
dTotal = pNet + pCost + pCharges + pStamps + pTax + pFixed.
/*MESSAGE "in GrossToNet: " SKIP
        " pNet = " pNet SKIP
        " pCost = " pCost SKIP
        " pCharges = " pCharges SKIP
        " pStamps = " pStamps SKIP
        " pTax = " pTax SKIP
        " pFixed = " pFixed SKIP
        " dTotal = " dTotal.*/
IF dTotal <> pTotal THEN RETURN "WRONG-TOTAL".

RETURN "".
