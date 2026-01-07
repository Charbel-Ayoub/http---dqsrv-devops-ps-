/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: \dqprog\util\codes.csc
      Purpose: \dqprog\util\Tables.w
                 
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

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
   RUN CHILD-AFTER-EDIT.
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
  IF CODES.Tbl_Name < "_" AND 
     CODES.Code_Status = yes THEN DO:
     ASSIGN CODES.WordIndex = "%" + CODES.Tbl_Name + "% " +
            (IF GC_APPLANG = "0" 
                THEN CODES.Eng_Full
                ELSE (IF GC_APPLANG = "1" 
                         THEN CODES.Frn_Full
                         ELSE CODES.Arb_Full)).
  END.
  ELSE DO:
     ASSIGN CODES.WordIndex = "".
  END.    
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
