/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
         DATE: November 13, 1996.
         File: {&DIR}HOSPCONT.csc
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/

PROCEDURE PRE-CHILD-DISPLAY:        
   RUN LoadRates.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:             
   RUN LoadRates.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
    ASSIGN HOSPCONT.Effective_Date = TODAY.
    FOR EACH T-CONTRACT:
        ASSIGN T-CONTRACT.DiscRate = 0
               T-CONTRACT.EPDisc   = no
               T-CONTRACT.PayTo    = no.
    END.
END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
   RUN SaveData.
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-PRE-EDIT:

END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
   RUN SaveData.
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
