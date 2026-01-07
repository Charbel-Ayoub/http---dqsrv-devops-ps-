/*   File: lib\CheckBList.p
  Purpose: Check Black List
     Code: List of  1 = Morality
                    2 = Financial
                    3 = Health
                    4 = Disabled
                    9 = Others
                    A = Any
*/
DEF INPUT  PARAMETER iPIN    LIKE PERSONS.PIN NO-UNDO.
DEF INPUT  PARAMETER cCode   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER lFound  AS LOG  NO-UNDO.

DEF VAR i AS INT  NO-UNDO.
DEF VAR n AS INT  NO-UNDO.
DEF VAR c AS CHAR NO-UNDO.

ASSIGN lFound = no.
IF NOT CAN-FIND(FIRST BLACKLST WHERE BLACKLST.PIN = iPIN 
                                 AND BLACKLST.Rec_Status = "1" NO-LOCK) THEN RETURN "".
IF cCode = "A" THEN DO:
   ASSIGN lFound = CAN-FIND(FIRST BLACKLST WHERE BLACKLST.PIN = iPIN 
                                             AND BLACKLST.Rec_Status = "1" NO-LOCK).
   RETURN "".
END.
ASSIGN n = LENGTH(cCode).
DO i = 1 TO n:
   ASSIGN c = SUBSTR(cCode,i,1)
          lFound = CAN-FIND(FIRST BLACKLST WHERE BLACKLST.PIN = iPIN 
                                             AND BLACKLST.Src_Type = c 
                                             AND BLACKLST.Rec_Status = "1" NO-LOCK).
   IF lFound THEN LEAVE.
END.
RETURN "".
