/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: insur\re\ripthrsk.csc
      Purpose: CHILD Special code in RIPATH.w
                
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
   Run Compute_Total.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:

END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:

END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:

END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:

END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:
  IF CAN-FIND(FIRST CESSION WHERE CESSION.Class_Code = RIPTHRSK.Class_Code
                              AND CESSION.Path_Seq   = RIPTHRSK.Path_Seq) THEN 
     {incl\RetErr.i "RI0700"}

  FOR EACH RICOBRSK WHERE RICOBRSK.Class_Code = RIPTHRSK.Class_Code
                      AND RICOBRSK.Path_Seq   = RIPTHRSK.Path_Seq:
      DELETE RICOBRSK.
  END.
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
