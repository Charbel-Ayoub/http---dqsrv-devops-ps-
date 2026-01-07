/*   File: util\PolicyLog.p
  Purpose: Log a Passed Message in POLSPCL of a given Policy Image
           With: RecType "6" (U/w) 
                 RecNo = 1
                 UserDefined = no.
*/
DEF INPUT PARAMETER PI_PolSerNo LIKE POLCOM.Pol_SerNo NO-UNDO.
DEF INPUT PARAMETER PC_Message  AS CHAR NO-UNDO.
DEF VAR cMessage AS CHAR NO-UNDO.

DO:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = PI_PolSerNo 
                  AND POLSPCL.RecType = "6"
                  AND POLSPCL.RecNo = 1
                  AND POLSPCL.UserDefined = NO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      IF NOT LOCKED POLSPCL THEN DO:
          CREATE POLSPCL.
          ASSIGN POLSPCL.Pol_SerNo = PI_PolSerNo 
                 POLSPCL.RecType = "6"
                 POLSPCL.RecNo = 1
                 POLSPCL.UserDefined = NO.
      END.
      ELSE DO:
          RETURN "".
      END.
   END.
   
   ASSIGN cMessage = POLSPCL.Details + CHR(10) + PC_Message
          POLSPCL.Details = (IF SUBSTR(cMessage,1,1) = CHR(10) 
                                THEN SUBSTR(cMessage,2)
                                ELSE cMessage).
   
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = PI_PolSerNo 
                  AND POLSPCL.RecType = "6"
                  AND POLSPCL.RecNo = 0
                  AND POLSPCL.UserDefined = NO NO-LOCK NO-ERROR.
END.
RETURN "".
