/*
 Place orders for paid premiums
*/
{incl\sysvar.i}
DEF PARAMETER BUFFER unpaid FOR unpaid.

DEF VAR LC_WORK AS CHAR NO-UNDO.

FIND subfyl WHERE subfyl.sub_serno = UNPAID.SerialNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE subfyl THEN RETURN "".
                                           
FIND polcom WHERE polcom.pol_serno = subfyl.pol_serno NO-LOCK no-error.
IF NOT AVAILABLE polcom THEN RETURN "".

FIND product WHERE product.product = polcom.product NO-LOCK NO-ERROR.
IF NOT AVAILABLE product OR NOT product.alproduct OR NOT product.ulproduct THEN RETURN "".

FIND ALPSUBS WHERE ALPSUBS.REFERCODE = UNPAID.REFERCODE 
               AND ALPSUBS.SERIALNO  = UNPAID.SERIALNO NO-LOCK NO-ERROR.
IF NOT AVAILABLE ALPSUBS THEN RETURN "".

IF ALPSUBS.Issu_Type = "A" THEN LC_WORK = "PRM".
IF ALPSUBS.Issu_Type = "I" THEN LC_WORK = "BST".
IF ALPSUBS.Issu_Type = "B" THEN LC_WORK = "SSOP".

RUN INSUR\PROD\ALP\ALPPREMIUM.P(BUFFER UNPAID, BUFFER SUBFYL,"", LC_WORK).
IF RETURN-VALUE <> "" THEN DO:
   ASSIGN LC_WORK = RETURN-VALUE.
   RETURN LC_WORK.
END.

/*
{INSUR\ALPPREMIUM.I "P"}
IF NOT LRTRN THEN RETURN "ALP PREMIUM ERROR - " + RETURN-VALUE.
*/

RETURN "".

