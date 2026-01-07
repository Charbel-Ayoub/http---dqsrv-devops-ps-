/*    File: acc\IsCashOk.p 
   Purpose: Check whether Station/User may act as Cash Station? */

{incl\sysvar.i}

FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-ERROR.
  IF NOT AVAILABLE STATIONS THEN RETURN "ERROR".
IF NOT STATIONS.CashStation OR
   LOOKUP(GC_UserID, STATIONS.CashUsers) = 0 THEN RETURN "ERROR".
RETURN "".
/* eof acc\IsCashOk.p */
