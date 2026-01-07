/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: acc\cdtcard.csc
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

FIND PERSONS WHERE PERSONS.PIN = {&CHILD-TABLE}.PIN NO-LOCK NO-ERROR.   
IF AVAILABLE PERSONS THEN    
     ASSIGN LC_FullName2 = {incl\FullName.i}
            LC_CardHolder = LC_FullName2. 
ELSE {incl\MsgErr.i "AC0101"}

ASSIGN LC_CardName2 = {&MAIN-TABLE}.CC_NAME. 

END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
    RUN PRE-CHILD-DISPLAY. 
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:

ASSIGN LC_FullName2 = "".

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
