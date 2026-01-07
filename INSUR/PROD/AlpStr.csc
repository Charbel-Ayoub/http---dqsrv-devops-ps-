/*---------------------------------------------------------------------
         File: insur\AlpStr.csc
      Purpose: 
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:
    run CHILD-AFTER-MOVE.
END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
    DO WITH FRAME MAIN-FRAME:
       lc_work = cb_list:screen-value.
       if lc_work = ? then lc_work = "".
    end.  
    DO WITH FRAME CHILD-UPDATE-FRAME:
        lc_kvalue:screen-value = lc_work.
        assign LC_WORK = t-str.VarInitial.
     
        CASE t-str.VarType:
             WHEN "Chr" THEN DO:
                  ASSIGN LC_cValue  = LC_WORK.
              END.
             WHEN "Int" THEN DO:
                  ASSIGN LI_cValue  = INTEGER(LC_WORK).
              END.
             WHEN "Dec" THEN DO:
                  ASSIGN LD_cValue  = DECIMAL(LC_WORK).
              END.
             WHEN "Dat" THEN DO:
                  ASSIGN LD_cDate   = DATE(LC_WORK).
              END.
             WHEN "Log" THEN DO:
                  ASSIGN LL_cValue  = (LC_WORK = "yes").
              END.
        END CASE.
    END.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
   assign LC_cValue = ""
          LI_cValue = 0
          LD_cValue = 0
          LD_cDate  = TODAY
          LL_cValue = no
          LL_Cfirst = true.
END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
  LL_CHANGES = TRUE.  
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:
    LL_Cfirst = true.
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
   DEF BUFFER BT-STR FOR T-STR.
   DEF VAR LC_ifield AS CHAR NO-UNDO.
   DEF VAR LI_F AS INT NO-UNDO.
   CASE T-str.VarType:
        WHEN "Chr" THEN LC_WORK = LC_cValue.
        WHEN "Int" THEN LC_WORK = TRIM(STRING(LI_cValue,">>>>>>>>9")).
        WHEN "Dec" THEN LC_WORK = TRIM(STRING(LD_cValue,replace(T-STR.VarFormat,"%",""))).
        WHEN "Dat" THEN LC_WORK = IF LD_cDate <> ? THEN STRING(LD_cDate, "99/99/9999") ELSE "".
        WHEN "Log" THEN LC_WORK = (IF LL_cValue THEN "yes" ELSE "no").
   END CASE.
   assign T-str.VarInitial = LC_WORK.
   LC_ifield = DQ-LOOKUP ("INITFIELDS",        T-STR.Valueslist, "",   ":;").
   IF NUM-ENTRIES(LC_IFIELD) > 0 THEN DO:
      DO LI_F = 1 TO NUM-ENTRIES(LC_IFIELD):
         FIND BT-STR WHERE BT-STR.VARID = ENTRY(LI_F,LC_IFIELD) NO-WAIT NO-ERROR.
         IF AVAILABLE BT-STR THEN DO:
            CASE BT-str.VarType:
                 WHEN "Chr" THEN LC_WORK = "".
                 WHEN "Int" THEN LC_WORK = TRIM(STRING(0,">>>>>>>>9")).
                 WHEN "Dec" THEN LC_WORK = TRIM(STRING(0,">>>>>>>>>>>9.99<<")).
                 WHEN "Dat" THEN LC_WORK = "".
                 WHEN "Log" THEN LC_WORK = "no".
            END CASE.
            ASSIGN BT-STR.VarInitial = LC_WORK.
         END.
      END.
   END.
   LL_CHANGES = TRUE.  
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:
DEF BUFFER BT-alp FOR T-alp.
DEF BUFFER BT-STR FOR T-STR.
DEF VAR LI AS INT NO-UNDO.
DEF VAR LC_NEWLST AS CHAR NO-UNDO.
IF AVAILABLE T-STR THEN DO:
   IF T-ALP.ParamKey = 3 THEN DO:
      IF NUM-ENTRIES(PC_Prod,"-") = 1 THEN DO:
         FIND FIRST POLCOM WHERE POLCOM.PRODUCT   = ENTRY(1,PC_Prod,"-") 
                             AND POLCOM.STR_NO    = PI_STR
                             AND POLCOM.CUR_CODE  = T-STR.VarInitial NO-LOCK NO-ERROR.
         IF AVAILABLE POLCOM THEN DO:
            MESSAGE "Can not delete this parameter".
            RETURN "ERROR".
         END.
      END.
      ELSE DO:
         FOR EACH FLEETDET WHERE FLEETDET.Pol_SerNo = INT(ENTRY(2,PC_Prod,"-"))
                             AND FLEETDET.PRODUCT   = ENTRY(1,PC_Prod,"-")
                             AND FLEETDET.FleetSeq  = PI_STR NO-LOCK,
             EACH POLCOM   WHERE POLCOM.Rec_Type  = FLEETDET.Rec_Type 
                             and POLCOM.Product   = FLEETDET.Product  
                             and POLCOM.Policy_No = FLEETDET.Policy_No
                             AND POLCOM.CUR_CODE  = T-STR.VarInitial  NO-LOCK:
             MESSAGE "Can not delete this parameter".
             RETURN "ERROR".
         END.
      END.
   END.
   IF T-ALP.category = "T" then do:
      FIND FIRST BT-STR WHERE BT-str.RELATEDKEY = T-str.RELATEDKEY
                          AND BT-str.KTGvALUE   = T-str.KTGvALUE
                          AND BT-str.PARAMKEY   = T-str.PARAMKEY
                          AND RECID(BT-STR) <> RECID(T-STR) NO-LOCK NO-ERROR.
      IF NOT AVAILABLE BT-STR THEN DO:
         MESSAGE "At Least on parameter is needed under this section".
         RETURN "ERROR".
      END.
      Find BT-ALP WHERE BT-ALP.PARAMKEY   = T-str.PARAMKEY no-wait no-error.
      LI = LOOKUP(T-STR.VarInitial,BT-ALP.VarInitial).
      IF LI > 0 THEN DO:
         IF LI = NUM-ENTRIES(BT-ALP.VarInitial) THEN 
            ASSIGN BT-ALP.VarInitial = REPLACE(BT-ALP.VarInitial,"," + T-STR.VarInitial,"").
         ELSE
            ASSIGN BT-ALP.VarInitial = REPLACE(BT-ALP.VarInitial,T-STR.VarInitial + ",","").
      END.
      LC_NEWLST = BT-ALP.VarInitial.
      FOR EACH BT-ALP WHERE BT-ALP.TableKey = T-str.RELATEDKEY :
          BT-ALP.KtgValue = LC_NEWLST.
          FOR EACH BT-STR WHERE BT-STR.RelatedKey = BT-ALP.PARAMKEY
                            AND BT-STR.KtgValue = T-STR.VarInitial:
              DELETE BT-STR.
          END.
      END.
   end.
END.
END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:
   LL_CHANGES = TRUE.  
END PROCEDURE.

/* EOF */
