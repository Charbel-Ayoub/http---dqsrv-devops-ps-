/*----------------------------------------------------------------------
     File: lib\CountUser.p 
  Purpose: Count Users that are Logged in.
----------------------------------------------------------------------*/
DEF OUTPUT PARAMETER PI_Users    AS INT      NO-UNDO.
DEF SHARED VAR GC_Station        AS CHAR     NO-UNDO.

ASSIGN PI_Users = 0.
FOR EACH STATIONS WHERE STATIONS.IsActive = yes 
                    AND STATIONS.Stno < "9991" NO-LOCK,
    EACH AGENCY WHERE AGENCY.AgencyNo = STATIONS.AgencyNo
                  AND AGENCY.AgencyAccess < "2" NO-LOCK:
    IF STATIONS.Stno <> GC_Station THEN
       ASSIGN PI_Users = PI_Users + 1.
END.
RETURN "".

