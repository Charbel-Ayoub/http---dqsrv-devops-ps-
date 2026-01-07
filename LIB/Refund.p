DEF INPUT  PARAMETER PD_Issued  AS DATE     NO-UNDO.
DEF INPUT  PARAMETER PD_Today   AS DATE     NO-UNDO.
DEF INPUT  PARAMETER PI_DeclFrq AS INT      NO-UNDO.
DEF OUTPUT PARAMETER PL_Refund  AS LOG      NO-UNDO.
DEF VAR    LD_DeclDate          AS DATE     NO-UNDO.
DEF VAR    LD_WorkDate          AS DATE     NO-UNDO.
DEF VAR    LD_PrevDate          AS DATE     NO-UNDO.
DEF VAR    i                    AS INT      NO-UNDO.

ASSIGN PL_Refund = no.
IF YEAR(PD_Issued) <> YEAR(PD_Today) THEN RETURN.

ASSIGN LD_DeclDate = DATE(1,1,YEAR(PD_Issued)).
       
REPEAT: 
   ASSIGN LD_PrevDate = LD_DeclDate.
   RUN lib\AddMth.p (INPUT-OUTPUT LD_DeclDate, PI_DeclFrq).
   ASSIGN LD_WorkDate = LD_DeclDate - 1.
   IF PD_Today <= LD_WorkDate THEN DO:
      ASSIGN LD_DeclDate = LD_PrevDate - 1.
      LEAVE.
   END.
END.
/* MESSAGE "Control Date:" STRING(LD_DeclDate,"99/99/9999"). */
IF PD_Issued <= LD_DeclDate THEN RETURN.
ASSIGN PL_Refund = yes.
RETURN.

