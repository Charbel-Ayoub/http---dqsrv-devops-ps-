/* ===========================================================================
         FILE:  LIB\getPeriod.P
      PURPOSE:  Returns the period number type and description
   PARAMETERS:  INPUT-OUTPUT PERIOD
                OUTPUT       I_PRD
                             C_PRD
                             DESC
       AUTHOR:  A. El-Khoury
      CREATED:  31/07/2000 

============================================================================= */
DEF INPUT-OUTPUT PARAMETER PC_PERIOD AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PI_PRD    AS INT  NO-UNDO.
DEF OUTPUT       PARAMETER PC_PRD    AS CHAR NO-UNDO.
DEF OUTPUT       PARAMETER PC_DESC   AS CHAR NO-UNDO.

DEF VAR LC_LIST  AS CHAR            NO-UNDO.
DEF VAR LC_LSTD  AS CHAR            NO-UNDO.
DEF VAR LI_ENTRY AS INT             NO-UNDO.
DEF VAR LL_CORR  AS LOG  INIT FALSE NO-UNDO.
ASSIGN LC_LIST = "D,W,M,Q,H,Y"
       LC_LSTD = "Day,Week,Month,Quarter,Half-year,Year".
 ASSIGN PI_PRD = INTEGER(PC_PERIOD) NO-ERROR.
 IF PI_PRD <> 0 OR PC_PERIOD = "0" THEN
    ASSIGN PC_PRD = "D"
           PI_PRD = INT(PC_PERIOD).
 ELSE DO:
    ASSIGN PC_PRD = SUBSTR( PC_PERIOD, LENGTH(PC_PERIOD), 1).
    IF LOOKUP(PC_PRD,LC_LIST) = 0 THEN ASSIGN PC_PRD = "D"
                                              LL_CORR = TRUE.
    IF LENGTH(PC_PERIOD) = 1 THEN PI_PRD = 1.
    ELSE IF SUBSTR( PC_PERIOD, 1 , LENGTH(PC_PERIOD) - 1 ) = "-" THEN PI_PRD = - 1.
         ELSE PI_PRD = INT(SUBSTR( PC_PERIOD, 1 , LENGTH(PC_PERIOD) - 1 ) ).
 END.
 RUN LIB\DECTOWRD.P(ABS(PI_PRD), OUTPUT PC_DESC).
 IF LL_CORR THEN
    ASSIGN PC_PERIOD = STRING(PI_PRD) + PC_PRD.
 ASSIGN LI_ENTRY = LOOKUP(PC_PRD,LC_LIST)
        PC_DESC = (IF PI_PRD < 0 THEN "- " ELSE "") +
                  PC_DESC +
                  " "     + 
                  ENTRY(LI_ENTRY,LC_LSTD) +
                  (IF ABS(PI_PRD) > 1 THEN "s" ELSE "").

RETURN "".
/* EOF GETPERIOD.P */
