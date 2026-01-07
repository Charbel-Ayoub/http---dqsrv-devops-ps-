/*---------------------------------------------------------------------
         File: insur\cobrisk.csc
      Purpose: Used in insur\clofbus.w as child table special code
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
   RUN CHILD-AFTER-EDIT.
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
   DEF VAR LC_INDEX AS CHAR NO-UNDO.
   DEF VAR LC_LIST  AS CHAR NO-UNDO.
   DEF VAR I AS INT NO-UNDO.
   DEF VAR J AS INT NO-UNDO.
   DEF VAR LC_SOUND AS CHAR NO-UNDO.
   ASSIGN COBRISK.Risk_Word = "C$" + CLOFBUS.Class_Code
          LC_LIST = ""
          LC_INDEX = COBRISK.Risk_Name + " " + Risk_Notes.
   {insur\AdjStr.i LC_Index}
   ASSIGN J = NUM-ENTRIES(LC_INDEX, " ").
   DO I = 1 TO J:
      LC_WORK = ENTRY(I, LC_INDEX, " ").
      IF LENGTH(LC_WORK) > 2 THEN DO:
         /* RUN LIB\SOUNDEX.P(LC_WORK, OUTPUT LC_SOUND).
         LC_LIST = LC_LIST + " " + LC_SOUND.*/
         LC_LIST = LC_LIST + " " + LC_WORK.
      END.
   END.
   ASSIGN COBRISK.Risk_Word = COBRISK.Risk_Word + " " + LC_LIST.
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:
  IF CAN-FIND(FIRST RICOBRSK WHERE RICOBRSK.Class_Code = COBRISK.Class_Code
                               AND RICOBRSK.Risk_No    = COBRISK.Risk_No
                               USE-INDEX RICOBRSK NO-LOCK) THEN DO:
     MESSAGE "Risk is Related to R/I Path Risk(s)" SKIP
             "            Cannot Delete!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
RETURN "".
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
