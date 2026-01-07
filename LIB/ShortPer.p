/* =======================================================================
      FILE: lib\ShortPer.p
   PURPOSE: Apply Short Period Policy Rule
     NOTES: 1) cProduct can be the Product Code for Simple Products
                         where Data exists in CODES, or
                     can be a Passed as PRD-PolSerNo for Fleet Policies
                         where the Short Period strategy is defined in 
                         the related FLEETPOL Record itself.
            2) Depending on the System Parameter "_SHORT-PERIOD-DAYS"
                in SYSTEM.INI the Returned Value is to be interpreted as:
                _SHORT-PERIOD-DAYS = yes   then in Nbr of Days, or
                _SHORT-PERIOD-DAYS = no    then as % of Annual Net Premium.
==========================================================================*/
DEF INPUT        PARAMETER cProduct  AS CHAR NO-UNDO.
DEF INPUT        PARAMETER iSeq      AS INT  NO-UNDO.
DEF INPUT        PARAMETER lCancel   AS LOG  NO-UNDO.
DEF INPUT-OUTPUT PARAMETER iNbrDays  AS INT  NO-UNDO.

DEF VAR i           AS INT  NO-UNDO.
DEF VAR LI_Days     AS INT  NO-UNDO.
DEF VAR nDays       AS INT  NO-UNDO.
DEF VAR cDaysList   AS CHAR NO-UNDO.
DEF VAR iPolSerNo   AS INT  NO-UNDO.

IF NUM-ENTRIES(cProduct,"-") = 1 THEN DO:
   FIND CODES WHERE CODES.Tbl_Name = "_SHORT-PERIODS"
                AND CODES.Code     = cProduct NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CODES THEN RETURN "".
   cDaysList = (IF lCancel THEN CODES.Frn_Full ELSE CODES.Eng_Full).
END.
ELSE DO:
   iPolSerNo = INTEGER(ENTRY(2,cProduct,"-")).
   FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = iPolSerNo
                   AND FLEETPOL.FleetSeq = iSeq NO-LOCK NO-ERROR.
   IF NOT AVAILABLE FLEETPOL THEN RETURN "".
   IF NOT FLEETPOL.ShortPeriod THEN RETURN "".
   cDaysList = (IF lCancel THEN FLEETPOL.ShortPeriodNList ELSE FLEETPOL.ShortPeriodList).
END.
DO i = 1 TO 12:
   ASSIGN LI_Days = INTEGER(ENTRY(i, cDaysList))
          nDays   = i * 30.
   IF iNbrDays <= nDays THEN DO:
      iNbrDays = LI_Days.
      LEAVE.
   END.
END.
RETURN "".

/* eof lib\ShortPer.p */
