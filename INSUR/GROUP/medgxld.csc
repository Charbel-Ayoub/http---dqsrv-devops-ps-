/*---------------------------------------------------------------------
         File: insur\group\medgxld.csc
      Purpose: Used in insur\group\medgnxl.w as child table special code
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
   FIND MEDEXCL WHERE MEDEXCL.ExclCode = MEDGXLD.ExclCode NO-LOCK NO-ERROR.
   cExclusion = (IF NOT AVAILABLE MEDEXCL
                    THEN "*** EXCLUSION CODE NOT FOUND! ***"
                    ELSE MEDEXCL.ExclDesc).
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
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:

END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

RETURN "".
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
