/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: insur\re\Uwqst_upd.csc
      Purpose: CHILD Special code 
                
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
   RUN child_display.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
   
END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
        ASSIGN  CODES.Arb_Full  = (IF not T-ARB THEN "." ELSE ED-ARB)
                CODES.Eng_Full  = (IF not T-Eng THEN "." ELSE ED-Eng)
                CODES.Frn_Full  = (IF not T-Frn THEN "." ELSE ED-Frn)
                CODES.Eng_Short = STRING(F_SHORT,"99").
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:

END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
    RUN CHILD-AFTER-ADD.
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
