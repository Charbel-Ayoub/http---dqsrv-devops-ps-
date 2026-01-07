/*   File: lib\CheckTrn.p
  Purpose: Check if a Transaction is Pending
*/
IF TRANSACTION THEN DO:
   MESSAGE "You are in the middle of a Pending Transaction." SKIP(1)
           "Running this Process is Not Allowed!"  SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "Transaction is Pending...".
   RETURN "ERROR".
END.
RETURN "".

