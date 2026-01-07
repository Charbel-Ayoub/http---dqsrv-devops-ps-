DEF INPUT  PARAMETER PD_Premium     AS DEC NO-UNDO.
DEF INPUT  PARAMETER PI_Term        AS DEC NO-UNDO.
DEF INPUT  PARAMETER PD_VarRate     AS DEC NO-UNDO.
DEF INPUT  PARAMETER PD_TechRate    AS DEC NO-UNDO.
DEF OUTPUT PARAMETER PD_SI          AS DEC NO-UNDO.
DEF OUTPUT PARAMETER PD_TOTAMT      AS DEC NO-UNDO.

DEF VAR LD_VarRate  AS DEC NO-UNDO.
DEF VAR LD_TechRate AS DEC NO-UNDO.
DEF VAR LD_totprem  AS DEC NO-UNDO.

ASSIGN LD_VarRate  = 1 + (PD_VarRate  / 100)
       LD_TechRate = 1 + (PD_TechRate / 100).

IF LD_VarRate = LD_TechRate THEN 
    ASSIGN PD_SI = PD_Premium * PI_Term.
ELSE
    ASSIGN PD_SI = ( PD_Premium * ( 1 - ( EXP(LD_VarRate,PI_Term) / EXP(LD_TechRate,PI_Term) ) )) / (1 - (LD_VarRate / LD_TechRate) ).   

IF LD_VarRate = 1 THEN ASSIGN LD_totprem = PD_Premium * PI_Term.
                  ELSE ASSIGN LD_totprem = ( PD_Premium * ( 1 - EXP(LD_VarRate,PI_Term))) / (1 - LD_VarRate).   

IF LD_totprem = ? THEN ASSIGN LD_totprem = 0.
IF PD_SI = ?      THEN ASSIGN PD_SI = 0.

ASSIGN PD_SI      = ROUND(PD_SI,0).
ASSIGN PD_TOTAMT  = ROUND(LD_totprem,0).

RETURN "".
