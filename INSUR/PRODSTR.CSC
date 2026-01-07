/*---------------------------------------------------------------------
         File: insur\ProdStr.csc
      Purpose: Used in insur\Product.w as child table special code
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
  DO WITH FRAME CHILD-UPDATE-FRAME:
    Assign LL_Yearly        = (INDEX(PRODSTR.Frq_List, "Y") > 0)
           LL_HalfYearly    = (INDEX(PRODSTR.Frq_List, "H") > 0)
           LL_Quarterly     = (INDEX(PRODSTR.Frq_List, "Q") > 0)
           LL_Monthly       = (INDEX(PRODSTR.Frq_List, "M") > 0)
           LL_SinglePremium = (INDEX(PRODSTR.Frq_List, "S") > 0)
           LC_Current = IF PRODSTR.Str_No = PRODUCT.Prod_Str
                           THEN "Current Strategy" ELSE "".
           
    RUN lib\GetFull.p("FRQCHG", STRING(PRODSTR.Frq_Strategy, "999"),
                      GC_Language, no, OUTPUT LC_FrqStr).
    IF RETURN-VALUE = "ERROR" 
       THEN LC_FrqStr = "*** Error ***".
    RUN lib\GetTaxRl.p ("S", PRODSTR.Stamp_RegNo, no, OUTPUT LC_StpReg).
    RUN lib\GetTaxRl.p ("T", PRODSTR.Tax_RegNo, no, OUTPUT LC_TaxReg).

    FIND PYRAMID WHERE PYRAMID.Pyr_ID = PRODSTR.Pyr_ID NO-LOCK NO-ERROR.
    IF AVAILABLE PYRAMID 
    THEN LC_Pyramid = PYRAMID.Pyr_Name.
    ELSE LC_Pyramid = "*** Error ***".
  END.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
  RUN PRE-CHILD-DISPLAY.
  DO WITH FRAME CHILD-UPDATE-FRAME:
    DISPLAY LC_Pyramid
            LL_Yearly
            LL_HalfYearly
            LL_Quarterly
            LL_Monthly
            LL_SinglePremium
            LC_FrqStr.
    IF PRODUCT.Category = "H" THEN
       DISPLAY PRODSTR.MedExclRef.
  END.
RETURN "".
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
   FIND FIRST CHILD-BUFFER WHERE CHILD-BUFFER.Product = PRODUCT.Product
                           NO-LOCK NO-ERROR.
   IF AVAILABLE CHILD-BUFFER 
   THEN Assign PRODSTR.Str_No = CHILD-BUFFER.Str_No + 1.
   ELSE Assign PRODSTR.Str_No = 1.
   Assign PRODSTR.Str_Date  = TODAY
          LL_Yearly         = yes
          LL_HalfYearly     = no
          LL_Quarterly      = no
          LL_Monthly        = no
          LL_SinglePremium  = no.
RETURN "".
END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
DEF VAR LC_From    AS CHAR NO-UNDO.
DEF VAR LC_To      AS CHAR NO-UNDO.
DEF BUFFER B-CODES    FOR  CODES.
DEF BUFFER B-PRODSMA  FOR  PRODSMA.
DEF BUFFER B-PRODTMPL FOR  PRODTMPL.
DEF BUFFER B-PRODTRF  FOR  PRODTRF.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   IF PRODSTR.Str_No > 1 THEN DO:
      FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODSTR.Product
                          AND PRODTMPL.Str_No  = (PRODSTR.Str_No - 1) NO-LOCK:
          BUFFER-COPY   PRODTMPL
                   TO B-PRODTMPL
               ASSIGN B-PRODTMPL.Str_No = PRODSTR.Str_No.
      END.
      IF PRODUCT.TemplateCode = "" THEN DO:
         IF PRODUCT.Tech_Program = "" THEN DO:
            FOR EACH PRODSMA WHERE PRODSMA.Product = PRODSTR.Product
                               AND PRODSMA.Str_No  = (PRODSTR.Str_No - 1) NO-LOCK:
                BUFFER-COPY   PRODSMA
                         TO B-PRODSMA
                     ASSIGN B-PRODSMA.Str_No = PRODSTR.Str_No.
            END.
         END.
      END.
      ELSE DO:
         ASSIGN LC_Work = "_(_$" + PRODUCT.TemplateCode + ")" + PRODSTR.Product + "-"
                LC_From = LC_Work + STRING(PRODSTR.Str_No - 1, "9999")
                LC_To   = LC_Work + STRING(PRODSTR.Str_No    , "9999").
         FOR EACH CODES WHERE CODES.Tbl_Name = LC_From NO-LOCK:
             BUFFER-COPY   CODES
                      TO B-CODES
                  ASSIGN B-CODES.Tbl_Name = LC_To.
         END.
         FOR EACH PRODTRF WHERE PRODTRF.Product = PRODSTR.Product
                            AND PRODTRF.Str_No  = (PRODSTR.Str_No - 1) NO-LOCK:
             CREATE B-PRODTRF.
             BUFFER-COPY   PRODTRF
                      TO B-PRODTRF
                  ASSIGN B-PRODTRF.Str_No = PRODSTR.Str_No.
         END.
      END.
   END.
   RUN CHILD-AFTER-EDIT.
END.
RETURN "".
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:
    Assign LL_Yearly        = (INDEX(PRODSTR.Frq_List, "Y") > 0)
           LL_HalfYearly    = (INDEX(PRODSTR.Frq_List, "H") > 0)
           LL_Quarterly     = (INDEX(PRODSTR.Frq_List, "Q") > 0)
           LL_Monthly       = (INDEX(PRODSTR.Frq_List, "M") > 0)
           LL_SinglePremium = (INDEX(PRODSTR.Frq_List, "S") > 0).
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
   Assign PRODSTR.Frq_List = ((IF LL_Yearly THEN ",Y" ELSE "") +
                              (IF LL_HalfYearly THEN ",H" ELSE "") +
                              (IF LL_Quarterly THEN ",Q" ELSE "") +
                              (IF LL_Monthly THEN ",M" ELSE "") +
                              (IF LL_SinglePremium THEN ",S" ELSE "") )
          PRODSTR.Frq_List = SUBSTR(PRODSTR.Frq_List,2).
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:
DEF VAR LC_From    AS CHAR NO-UNDO.

DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODSTR.Product
                       AND PRODTMPL.Str_No  = PRODSTR.Str_No:
       DELETE PRODTMPL.
   END.
   IF PRODUCT.TemplateCode = "" THEN DO:
      IF PRODUCT.Tech_Program = "" THEN DO:
         FOR EACH PRODSMA WHERE PRODSMA.Product = PRODSTR.Product
                            AND PRODSMA.Str_No  = PRODSTR.Str_No:
             DELETE PRODSMA.
         END.
      END.
   END.
   ELSE DO:
      ASSIGN LC_Work = "_(_$" + PRODUCT.TemplateCode + ")" + PRODSTR.Product + "-"
             LC_From = LC_Work + STRING(PRODSTR.Str_No, "9999").
      FOR EACH CODES WHERE CODES.Tbl_Name = LC_From:
          DELETE CODES.
      END.
      FOR EACH PRODTRF WHERE PRODTRF.Product = PRODSTR.Product
                         AND PRODTRF.Str_No  = PRODSTR.Str_No:
          DELETE PRODTRF.
      END.
   END.
END.   
RETURN "".
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
