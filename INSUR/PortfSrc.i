
/* insur\PortfSrc.i
   Purpose: Update POLPORTF on Policy Issuing
*/
IF CAN-FIND (POLPORTF WHERE POLPORTF.Product = "0" + POLCOM.Product
                           AND POLPORTF.Policy_No = POLCOM.Pol_SerNo NO-LOCK) THEN DO:
   FIND POLPORTF WHERE POLPORTF.Product = "0" + POLCOM.Product
                   AND POLPORTF.Policy_No = POLCOM.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLPORTF THEN DO:
         UNDO ISSUE-BLOCK, RETURN "MISSING-PORTFOLIO-SRC".
      END.
      ASSIGN POLPORTF.Product   = POLCOM.Product
             POLPORTF.Policy_No = POLCOM.Policy_No.
END.
