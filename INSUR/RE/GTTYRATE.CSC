/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: insur\re\gttyrate.csc
      Purpose: CHILD Special code in gttyrate.w
                
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
  DO WITH FRAME CHILD-UPDATE-FRAME:
     RUN lib\GetGBnf.p(GTTYRATE.GB_Minor, no, OUTPUT LC_Benefit).
     RUN lib\GetGBOpt.p(GTTYRATE.GB_Minor, GTTYRATE.GB_OptID, no, 
                                              OUTPUT LC_Option).
     FIND GBENEFIT WHERE GBENEFIT.GB_Minor = GTTYRATE.GB_Minor 
                      NO-LOCK NO-ERROR.
     IF AVAILABLE GBENEFIT THEN DO:
        LC_type = IF GBENEFIT.GB_Prem <> "C" 
                     THEN "Loading" ELSE "Rate/1000".
     END.
  END.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
   RUN PRE-CHILD-DISPLAY.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
   ASSIGN GTTYRATE.GT_Year = GRPTTY.GT_Year.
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
