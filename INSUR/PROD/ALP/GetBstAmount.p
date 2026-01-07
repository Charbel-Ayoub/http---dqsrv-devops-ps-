/*
  Check if time to issue bOOSTER AMOUNT
*/    
DEFINE PARAMETER BUFFER bst-smaalp FOR smaalp.
DEFINE INPUT  PARAMETER PAY-frq    AS char NO-UNDO.
DEFINE OUTPUT PARAMETER BST-AMOUNT AS DEC NO-UNDO.

DEFINE VARIABLE li AS INT NO-UNDO.
DEFINE VARIABLE lj AS INT NO-UNDO.
DEFINE VARIABLE plissu AS LOG NO-UNDO.

    ASSIGN plissu = FALSE.
    IF bst-smaalp.bst_amt > 0 AND bst-smaalp.pol_year >= bst-smaalp.bst_startyr THEN DO:
       IF bst-smaalp.pol_year = bst-smaalp.bst_startyr THEN ASSIGN Lj = 0.
       ELSE ASSIGN Li = bst-smaalp.pol_year - bst-smaalp.bst_startyr
                   LJ = Li MOD bst-smaalp.bst_EachYr.
       IF lj = 0 THEN ASSIGN plissu = true.
    END.
    IF plissu THEN DO:
       IF BST-SMAALP.Bst_frqYearly THEN ASSIGN BST-AMOUNT = BST-SMAALP.Bst_amt.
       ELSE ASSIGN BST-AMOUNT = ROUND(BST-SMAALP.Bst_amt / MAX(INDEX("YH Q       M",PAY-frq),1),2).
    END.
RETURN "".
