/************************************
  File insur\prod\adir\alpNextDate.p
       compute Next Premium date.
       A.El-Khoury
*************************************/   
   DEF INPUT        PARAMETER PC_FRQ    AS CHAR NO-UNDO.
   DEF INPUT        PARAMETER PD_INCP   AS DATE NO-UNDO.
   DEF INPUT        PARAMETER PD_endor  AS DATE NO-UNDO.
   DEF INPUT        PARAMETER PI_DOM    AS INT  NO-UNDO.
   DEF INPUT        PARAMETER PI_BRK    AS INT  NO-UNDO.
   DEF INPUT        PARAMETER PI_MAX    AS INT  NO-UNDO.
   DEF INPUT-OUTPUT PARAMETER PD_Next   AS DATE NO-UNDO.

   DEF VAR LD_DATE  AS DATE NO-UNDO.
   DEF VAR LD_MDATE as date no-undo.
   DEF VAR LD_XDATE as date no-undo.
   DEF VAR LI_MNTHS AS INT NO-UNDO.
   DEF VAR LI_DAY   AS INT NO-UNDO.
   ASSIGN LD_DATE = PD_INCP
          LI_DAY = (IF PI_DOM = 0 THEN DAY(LD_DATE) ELSE PI_DOM)
          PI_MAX = MIN(PI_MAX,12).
   
   IF PC_FRQ = "M" OR PC_FRQ = "S" THEN DO:
      ASSIGN LI_MNTHS = (IF DAY(LD_DATE) < PI_BRK THEN 1 ELSE 2).
   END.
   ELSE DO:
      ASSIGN LI_MNTHS = index("  Q  H     Y",PC_FRQ).
   END. 
   LD_MDATE = DATE(MONTH(LD_DATE),LI_DAY,YEAR(LD_DATE)).
   IF PD_endor = ? THEN PD_endor = LD_MDATE.
   REPEAT WHILE LD_MDATE <= pd_endor:
      RUN lib\addmth.p (INPUT-OUTPUT LD_MDATE , LI_MNTHS ).
      IF PC_FRQ = "M" OR PC_FRQ = "S" THEN ASSIGN LI_MNTHS = 1.
   END.
   
   IF PD_Next = ? THEN PD_Next = LD_MDATE.
   ELSE DO:
       IF DAY(PD_Next) <> LI_DAY THEN PD_Next = DATE(MONTH(PD_Next),LI_DAY,YEAR(PD_Next)).
       ASSIGN LI_MNTHS = (IF DAY(LD_DATE) < PI_BRK THEN 1 ELSE 2)
              LD_XDATE = DATE(MONTH(LD_DATE),LI_DAY,YEAR(LD_DATE)).
       REPEAT WHILE LD_XDATE <= pd_endor:
          RUN lib\addmth.p (INPUT-OUTPUT LD_XDATE , LI_MNTHS ).
          IF PC_FRQ = "M" OR PC_FRQ = "S" THEN ASSIGN LI_MNTHS = 1.
       END.
       IF PD_Next < LD_XDATE THEN PD_Next = LD_MDATE.

       IF PD_Next <> LD_MDATE THEN DO:
          LD_XDATE = DATE(MONTH(LD_DATE),LI_DAY,YEAR(LD_DATE)).
          RUN lib\addmth.p (INPUT-OUTPUT LD_XDATE , PI_MAX ).
          LD_XDATE = MAX(LD_XDATE,LD_MDATE).
          IF PD_Next > LD_XDATE THEN DO:
             assign PD_Next = LD_MDATE.
          END.
       END.
   END.
RETURN "".
