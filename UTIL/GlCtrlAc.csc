/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: \dqprog\util\GlCtrlAc.csc
      Purpose: \dqprog\util\GlCtrlAc.w
                 
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
   IF CODES.Repl_With <> "PRD" THEN DO:
      FIND FIRST CHART WHERE CHART.GL_NO BEGINS CODES.Eng_Short NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CHART THEN DO:
         ASSIGN LC_GLNo  = ""
                LC_Chart = "*** Error - Chart Not Found ***".
      END.
      ELSE DO:
         ASSIGN LC_AcNo  = CHART.GL_NO
                LC_Chart = CHART.GL_Desc.
      END.
   END.
   ELSE DO:
      FOR EACH T-BRANCH:
          ASSIGN LI_Work = LOOKUP(T-BRANCH.Br_Code, CODES.Frn_Full).
          IF LI_Work = 0 THEN
             ASSIGN T-BRANCH.Frn_Desc = "".
          ELSE
             ASSIGN T-BRANCH.Frn_Desc = ENTRY(LI_Work + 1, CODES.Frn_Full).
      END.
   END.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
   RUN PRE-CHILD-DISPLAY.
   IF LC_Action = "View" THEN
      APPLY "ENTRY" TO B_OK_CHILD IN FRAME CHILD-UPDATE-FRAME.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
  FOR EACH T-BRANCH:
      ASSIGN T-BRANCH.Frn_Desc = "".
  END.
END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
  DO WITH FRAME CHILD-UPDATE-FRAME:
     ASSIGN CODES.Code_Status = yes 
            CODES.Protected   = yes.
     RUN CHILD-AFTER-EDIT.
     IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
  END.
RETURN "".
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
  DO WITH FRAME CHILD-UPDATE-FRAME:
     ASSIGN CODES.Frn_Full = "".
     IF CODES.Repl_With = "PRD" THEN DO:
        FOR EACH T-BRANCH NO-LOCK:
            ASSIGN CODES.Frn_Full = CODES.Frn_Full + "," + T-BRANCH.Br_Code +
                                                     "," + T-BRANCH.Frn_Desc.
        END.
        ASSIGN CODES.Frn_Full = SUBSTR(CODES.Frn_Full,2).
     END.
  END.
RETURN "".
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
