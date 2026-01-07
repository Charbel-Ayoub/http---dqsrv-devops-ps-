/*---------------------------------------------------------------------
         File: insur\AgtPyr.csc
      Purpose: Used in insur\Agents.w for AGTPYR child table special code
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
  DO WITH FRAME CHILD-UPDATE-FRAME:
    IF AGTPYR.UH_Code <> "" 
       THEN Run lib\GetAName.p (AGTPYR.UH_Code, no, OUTPUT LC_UnitHead).
       ELSE LC_UnitHead = "".
    IF AGTPYR.CN_Code <> "" 
       THEN Run lib\GetAName.p (AGTPYR.CN_Code, no, OUTPUT LC_Consultant).
       ELSE LC_Consultant = "".
    IF AGTPYR.SL_Code <> "" 
       THEN Run lib\GetAName.p (AGTPYR.SL_Code, no, OUTPUT LC_Salesman).
       ELSE LC_Salesman = "".
    DISPLAY LC_Salesman
            LC_Consultant
            LC_UnitHead.
    IF LC_Action = "Edit" THEN DO:
       RUN Check-Parents.
       IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
    END.
  END.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:

END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:

   FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.Agt_Code
                           AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                           AND CHILD-BUFFER.Level    <> AGTPYR.Level:
       Assign CHILD-BUFFER.Is_Active = no.
   END.
   Assign AGTPYR.Is_Active = yes.
   RETURN "".
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:
   DO WITH FRAME CHILD-UPDATE-FRAME:
        AGTPYR.Is_Active:SENSITIVE = NOT AGTPYR.Is_Active.
   END.
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
     IF AGTPYR.Is_Active THEN DO:
           FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = AGTPYR.Agt_Code
                                   AND CHILD-BUFFER.Pyr_ID   = AGTPYR.Pyr_ID
                                   AND CHILD-BUFFER.Level    <> AGTPYR.Level:
               Assign CHILD-BUFFER.Is_Active = no.
           END.
     END.
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:
   Assign LC_PyrID = AGTPYR.Pyr_ID
          LC_Agent = AGTPYR.Agt_Code.
   CASE AGTPYR.Level:
        WHEN "1" THEN DO:
           IF CAN-FIND(FIRST CHILD-BUFFER 
                             WHERE CHILD-BUFFER.Pyr_ID = AGTPYR.Pyr_ID
                               AND CHILD-BUFFER.UH_Code = AGTPYR.Agt_Code)
              THEN 
              {incl\MsgErr.i "AP0031"}
         END.
        WHEN "2" THEN DO:
           FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.Pyr_ID = AGTPYR.Pyr_ID
                                   AND CHILD-BUFFER.UH_Code = AGTPYR.UH_Code
                                    NO-LOCK:
               IF CHILD-BUFFER.CN_Code = AGTPYR.Agt_Code THEN
                  {incl\MsgErr.i "AP0032"}
           END.
         END.
        WHEN "3" THEN DO:
           FOR EACH CHILD-BUFFER WHERE CHILD-BUFFER.Pyr_ID = AGTPYR.Pyr_ID
                                   AND CHILD-BUFFER.UH_Code = AGTPYR.UH_Code
                                    NO-LOCK:
               IF CHILD-BUFFER.SL_Code = AGTPYR.Agt_Code THEN
                  {incl\MsgErr.i "AP0033"}
           END.
         END.
   END CASE.
   RETURN "".
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:
   FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Agt_Code = LC_Agent
                             AND CHILD-BUFFER.Pyr_ID   = LC_PyrID
                              EXCLUSIVE NO-WAIT NO-ERROR.
   IF AVAILABLE CHILD-BUFFER THEN
      Assign CHILD-BUFFER.Is_Active = yes.
   Assign LC_Agent = ""
          LC_PyrID = "".
END PROCEDURE.

/* EOF */
