/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: insur\re\GBOPTION.csc
      Purpose: CHILD Special code in GBOPTION.w
                
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
DO WITH FRAME CHILD-UPDATE-FRAME:
   ASSIGN SEL-Covers:LIST-ITEMS = GBOPTION.CoverList
          SEL-Covers = ENTRY(1, GBOPTION.CoverList).
END.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
   RUN PRE-CHILD-DISPLAY.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
   ASSIGN GBOPTION.GB_Minor = GBENEFIT.GB_Minor.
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
  IF CAN-FIND(FIRST GTTYRATE WHERE GTTYRATE.GB_Minor = GBOPTION.GB_Minor
                               AND GTTYRATE.GB_OptID = GBOPTION.GB_OptID) THEN
     {incl\MsgErr.i "GR0809"}
  ELSE RETURN "".
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
