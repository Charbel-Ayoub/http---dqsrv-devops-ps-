/*************************************
Insur\prod\alp\ReceiptUpdate.p

call alppremium.i for insur\receipt.p
**************************************/
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF PARAMETER BUFFER SUBFYL FOR SUBFYL.
DEF PARAMETER BUFFER UNPAID FOR UNPAID.

{incl\sysvar.i}

FIND product WHERE product.product = polcom.product NO-LOCK NO-ERROR.
IF NOT AVAILABLE product THEN RETURN "No Product was found".

 r-upd:
 DO TRANSACTION:
    {INSUR\ALPPREMIUM.I "P"}
    IF NOT LRTRN THEN UNDO r-upd, RETURN "ALP PREMIUM ERROR - " + RETURN-VALUE.
 END.
RETURN "".
/*end of receiptupdate.p*/

