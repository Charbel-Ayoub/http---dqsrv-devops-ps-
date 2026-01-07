/*  File: insur\GetNextPrem.i
 Purpose: Get Next Premium Date WHEN Long_Term AND NOT Single Premium
    Note: a POLCOM BUFFER must already be AVAILABLE
*/
DEF INPUT-OUTPUT PARAMETER PD_Expiry AS DATE NO-UNDO.
DEF VAR LD_NextFrq                   AS DATE NO-UNDO.
DEF VAR LD_IncpPlus1                 AS DATE NO-UNDO.

ASSIGN LD_IncpPlus1 = PD_Expiry
       LD_NextFrq = POLCOM.Expiry
       PD_Expiry  = LD_NextFrq.
DO WHILE LD_NextFrq > LD_IncpPlus1:
   RUN lib\SubMth.p (INPUT-OUTPUT LD_NextFrq, 12).
   PD_Expiry = LD_NextFrq.
   IF LD_NextFrq <= LD_IncpPlus1 THEN DO:
      RUN lib\AddMth.p (INPUT-OUTPUT PD_Expiry, 12).
   END.
END.
RETURN "".
