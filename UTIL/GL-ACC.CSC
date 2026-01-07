/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: \dqprog\util\GL-Acc.csc
      Purpose: \dqprog\util\GL-Acc.w
                 
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
   FIND FIRST CHART WHERE CHART.GL_NO BEGINS CODES.Eng_Short NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CHART THEN DO:
      ASSIGN LC_GLNo  = ""
             LC_Chart = "*** Error - Chart Not Found ***".
   END.
   ELSE DO:
      ASSIGN LC_AcNo  = CHART.GL_NO
             LC_Chart = CHART.GL_Desc.
   END.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
   RUN PRE-CHILD-DISPLAY.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:

END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
  DO WITH FRAME CHILD-UPDATE-FRAME:
     ASSIGN CODES.Code_Status = yes 
            CODES.Protected   = yes.
  END.
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:
  IF LC_Action = "Edit" 
     THEN IF NOT (GL_Develop OR GL_Admin) AND CODES.Protected 
             THEN RETURN "ERROR".
  RETURN "".
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:

END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
