/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: incl\CHLDVoid.i
      Purpose: IF Program Requires no Special Processing this file will
               execute NO CODE and is included in ALL TEMPLATES.
               In case Special processing is required then:
                 a) Copy this file to a file named <<table>>.CSC under the
                    same directory where the program exists (".CSC" stands 
                    for "CHILD Special Code") eg: root\access.csc,
                 b) Insert the required code wherever required,
                 c) Change the {incl\CHLDVoid.i} with {root\access.csc}
                 
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:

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

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
