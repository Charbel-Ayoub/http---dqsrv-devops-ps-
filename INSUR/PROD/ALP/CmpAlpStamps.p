/*
 COMPUTE FIXED STAMPS AND ROUNT TOTAL PREMIUM THEN ADD DIFFERENCE TO CHARGE (ALP PRODUCT)
*/

DEFINE PARAMETER BUFFER polcom      FOR polcom.
DEFINE OUTPUT PARAMETER PD_FSTAMPS  AS DEC NO-UNDO.
DEFINE OUTPUT PARAMETER PD_CHARGE   AS DEC NO-UNDO.

DEF VAR LD_CYRate    AS DEC     NO-UNDO.
DEF VAR LD_FStamps   AS DEC     NO-UNDO.
DEF VAR LD_TOTPRM    AS DEC     NO-UNDO.
DEF VAR LD_Rounded   AS DEC     NO-UNDO.
DEF VAR LD_Diff      AS DEC     NO-UNDO.
DEF VAR LD_Chg       AS DEC     NO-UNDO.

{incl\sysvar.I}

FIND SYSENV WHERE SYSENV.Co_No = "01" NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "NO-SYSENV".

RUN lib/GetCYRat.p (TODAY, POLCOM.Cur_Code, OUTPUT LD_CYRate).
IF RETURN-VALUE <> "" THEN RETURN "Could not Calculate Rate".

ASSIGN LD_FStamps = ROUND(((SYSENV.LC_Fxd_Stp * POLCOM.Nbr_Copies) / LD_CYRate), 2)
       LD_TOTPRM  = POLCOM.NetFirst + POLCOM.Policy_Cost + POLCOM.Charges + LD_FStamps
       LD_CHG     = POLCOM.Charges.
                                                                           
IF POLCOM.RoundTo > 0 THEN DO:
   LD_Rounded = LD_TOTPRM.
   RUN lib\RoundUp.p (POLCOM.RoundTo, INPUT-OUTPUT LD_Rounded).
   LD_Diff = LD_Rounded - LD_TOTPRM.
   IF LD_Diff > 0 THEN DO:
      ASSIGN LD_Chg = POLCOM.Charges + LD_Rounded - LD_TOTPRM.
   END.
END.
ASSIGN PD_FSTAMPS = LD_FStamps
       PD_CHARGE  = LD_CHG.

RETURN "".
