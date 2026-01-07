
/*------------------------------------------------------------------------------
  Purpose:   Duplicate Strategy 
----------------------------------------------------------------------------*/

DEF INPUT PARAMETER PC_OLDPRDCODE       AS CHAR     NO-UNDO.
DEF INPUT PARAMETER PC_NEWPRDCODE       AS CHAR     NO-UNDO.

DEF BUFFER B-PRODUCT  FOR PRODUCT.
DEF BUFFER B-PRODSTR  FOR PRODSTR.
DEF BUFFER B-PRODTMPL FOR PRODTMPL.
    
DEF VAR LC_ProdCode      AS CHAR NO-UNDO.
DEF VAR Li_FrStr         AS INT  NO-UNDO.
DEF VAR LC_WORK          AS CHAR NO-UNDO.
DEF VAR LC_DESC          AS CHAR NO-UNDO.
DEF VAR LI_NewStr        AS INT  NO-UNDO.

DEF VAR PC_PROD AS CHAR NO-UNDO.
DEF VAR PI_STR  AS INT  NO-UNDO.

DEFINE TEMP-TABLE t-alp NO-UNDO LIKE ALPARAMS
       field ktgValue   as char
       field DeplParam  as log
       field ChangParam as log
       INDEX PRIMARY PARAMKEY.

DEFINE TEMP-TABLE T-ALPSTR NO-UNDO LIKE ALPSTR.

DEFINE TEMP-TABLE t-str NO-UNDO LIKE ALPARAMS
       field ktgValue  as char
       field DeplParam as log
       field ChangParam as log
       FIELD HIDPAR AS LOG
       INDEX PRIMARY RELATEDKEY KTGvALUE PARAMKEY.
  
ASSIGN LC_ProdCode = PC_OLDPRDCODE.

COPYING:
DO ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
       FIND Product WHERE product.product = LC_ProdCode NO-LOCK NO-ERROR.
       IF NOT AVAILABLE product THEN UNDO COPYING,RETURN "Could not Find Product: " + LC_ProdCode.

       /*
       FIND PRODSTR WHERE PRODSTR.Product  = PRODUCT.Product 
                      AND PRODSTR.STR_NO   = PRODUCT.PROD_Str NO-LOCK NO-ERROR. /*INDEX DESCEDNING */
       IF NOT AVAILABLE PRODSTR THEN UNDO COPYING,RETURN "Could not Find PRODSTR".
      

       CREATE B-PRODSTR.
       BUFFER-COPY PRODSTR TO B-PRODSTR .
       ASSIGN B-PRODSTR.Product   = PC_NEWPRDCODE
              B-PRODSTR.Str_Date  = TODAY
              B-PRODSTR.STR_NO    = 1  .
       RELEASE B-PRODSTR.

       FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product 
                           AND PRODTMPL.Str_No  = PRODSTR.STR_NO NO-LOCK: /*OLD STR*/
           CREATE B-PRODTMPL.
           BUFFER-COPY PRODTMPL TO B-PRODTMPL 
           ASSIGN B-PRODTMPL.Product = PC_NEWPRDCODE
                  B-PRODTMPL.STR_NO  = LI_NewStr .
       END.*/
       
       
       /* create alpstr */
       FIND LAST ALPSTR WHERE ALPSTR.PRODUCT = LC_ProdCode 
                          AND ALPSTR.STR_NO  = PRODUCT.PROD_Str NO-LOCK NO-ERROR.
       IF NOT AVAILABLE ALPSTR THEN RETURN "NO-ALPSTR".
       ASSIGN Li_FrStr = ALPSTR.STR_NO
              PC_PROD  = PC_NEWPRDCODE
              PI_STR   = 1.

       RUN LOADSTR (LC_ProdCode,Li_FrStr).
       IF RETURN-VALUE <> "" THEN UNDO COPYING,RETURN "LOADSTR-ERROR".
       RUN FILL_TEMP (LC_ProdCode,Li_FrStr).
       IF RETURN-VALUE <> "" THEN UNDO COPYING,RETURN "FILL_TEMP-ERROR".
       RUN SAVETEMP.
       IF RETURN-VALUE <> "" THEN UNDO COPYING,RETURN "SAVETEMP-ERROR".

END.   
RETURN "".

PROCEDURE LOADSTR:

DEF INPUT PARAMETER pProd AS CHAR NO-UNDO.
DEF INPUT PARAMETER iStr  AS INT  NO-UNDO.
DEF BUFFER B-PRODFUND FOR PRODFUND.
DEF BUFFER B-PRFIPROF FOR PRFIPROF.

FOR EACH T-ALPSTR:
   DELETE T-ALPSTR.
END.
FOR EACH ALPSTR WHERE ALPSTR.Product = pProd
                  AND ALPSTR.Str_no  = iStr NO-LOCK:
   CREATE T-ALPSTR.
   BUFFER-COPY ALPSTR TO T-ALPSTR.
END.

/*IF pProd <> PC_PROD OR iStr <> PI_str THEN DO:   */
   FOR EACH B-PRODFUND WHERE B-PRODFUND.PRODUCT = PC_PROD
                         AND B-PRODFUND.Str_No  = PI_str  EXCLUSIVE:
       DELETE B-PRODFUND.
   END.
   FOR EACH PRODFUND WHERE PRODFUND.PRODUCT = pProd
                       AND PRODFUND.Str_No  = iStr NO-LOCK:
       CREATE B-PRODFUND.
       BUFFER-COPY PRODFUND TO B-PRODFUND
       ASSIGN B-PRODFUND.PRODUCT = PC_PROD
              B-PRODFUND.Str_No  = PI_str  .
   END.
   FOR EACH B-PRFIPROF WHERE B-PRFIPROF.Product = PC_Prod
                         AND B-PRFIPROF.Str_No  = PI_Str EXCLUSIVE:
       DELETE B-PRFIPROF.
   END.
   FOR EACH PRFIPROF WHERE PRFIPROF.PRODUCT = pProd
                       AND PRFIPROF.Str_No  = iStr NO-LOCK:
       CREATE B-PRFIPROF.
       BUFFER-COPY PRFIPROF TO B-PRFIPROF
                   ASSIGN B-PRFIPROF.PRODUCT = PC_PROD
                          B-PRFIPROF.Str_No  = PI_str  .
   END.
/*END.*/

END PROCEDURE.




PROCEDURE FILL_TEMP:
DEF INPUT PARAMETER pProd AS CHAR NO-UNDO.
DEF INPUT PARAMETER iStr  AS INT  NO-UNDO.


DEF BUFFER B-alparams FOR alparams.

DEF VAR LI_I AS INT NO-UNDO.

FOR EACH T-ALP:
   DELETE T-ALP.
END.
FOR EACH T-STR:
   DELETE T-STR.
END.
FOR EACH T-ALPSTR WHERE T-ALPSTR.Product = pProd
                    AND T-ALPSTR.Str_no  = iStr NO-LOCK,
   EACH ALPARAMS WHERE ALPARAMS.ParamKey = T-ALPSTR.ParamKey NO-LOCK:

   IF T-ALPSTR.TABLEKey = 0 THEN DO:
      CASE ALPARAMS.CATEGORY:
            WHEN "P" THEN DO:
               FIND FIRST T-ALP WHERE T-ALP.ParamKey = ALPARAMS.ParamKey NO-ERROR.
               IF NOT AVAILABLE T-ALP THEN DO:
                  CREATE T-ALP.
                  BUFFER-COPY ALPARAMS TO T-ALP
                             ASSIGN T-ALP.KtgValue   = ""
                                    T-alp.VarInitial = "".
               END.
               T-ALP.ORDER       = T-ALPSTR.ORDER.
               T-ALP.DEPLPARAM   = T-ALPSTR.DEPLPARAM.
               T-ALP.CHANGPARAM  = T-ALPSTR.CHANGPARAM.
            END.
            WHEN "F" THEN DO:
               FIND FIRST T-ALP WHERE T-ALP.ParamKey = ALPARAMS.RelatedKey NO-ERROR.
               IF NOT AVAILABLE T-ALP THEN DO:
               END.
               CREATE T-STR.
               BUFFER-COPY ALPARAMS TO T-STR
                          ASSIGN T-STR.KtgValue   = ""
                                 t-STR.VarInitial = T-ALPSTR.VarValue
                                 T-STR.ORDER      = T-ALPSTR.ORDER
                                 T-STR.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                                 T-STR.CHANGPARAM = T-ALPSTR.CHANGPARAM
                                 T-STR.VARHIDDEN  = (ALPARAMS.VARHIDDEN OR T-ALPSTR.VARHIDDEN)
                                 T-STR.HIDPAR     = ALPARAMS.VARHIDDEN.
            
            END.
            OTHERWISE DO:
               CREATE T-ALP.
               BUFFER-COPY ALPARAMS TO T-ALP
                          ASSIGN t-alp.VarInitial = T-ALPSTR.VarValue
                                 T-ALP.ORDER      = T-ALPSTR.ORDER
                                 T-ALP.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                                 T-ALP.CHANGPARAM  = T-ALPSTR.CHANGPARAM.
               IF INDEX("TE",ALPARAMS.CATEGORY) > 0 THEN DO:
                  IF T-ALP.ProgName <> "" THEN DO:
                     LC_WORK = t-alp.VarInitial.
                     RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, pProd, iStr, "D", OUTPUT LC_DESC).
                  END.
                  ELSE LC_DESC = t-alp.VarInitial.
                  DO LI_I = 1 TO NUM-ENTRIES(t-alp.VarInitial):
                     CREATE T-STR.
                     BUFFER-COPY ALPARAMS TO T-STR
                                ASSIGN T-STR.RELATEDKEY = ALPARAMS.ParamKey
                                       T-STR.VarDesc    = ENTRY(LI_I,LC_DESC)
                                       T-STR.KtgValue   = ""
                                       T-STR.VarInitial = ENTRY(LI_I,t-alp.VarInitial)
                                       T-STR.ORDER      = T-ALPSTR.ORDER
                                       T-STR.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                                       T-STR.CHANGPARAM = T-ALPSTR.CHANGPARAM
                                       T-STR.VARHIDDEN  = (ALPARAMS.VARHIDDEN OR T-ALPSTR.VARHIDDEN)
                                       T-STR.HIDPAR     = ALPARAMS.VARHIDDEN.
                  END.
               END.
            END.
      END.
   END.
   ELSE DO:
      FIND FIRST T-ALP WHERE T-ALP.ParamKey = ALPARAMS.RelatedKey NO-ERROR.
      IF NOT AVAILABLE T-ALP THEN DO:
         find b-alparams WHERE b-alparams.ParamKey = ALPARAMS.RelatedKey NO-LOCK NO-ERROR.
         CREATE T-ALP.
         BUFFER-COPY B-ALPARAMS TO T-ALP
                    ASSIGN T-ALP.KtgValue   = T-ALPSTR.TABLEValue
                           t-alp.VarInitial = "".
      END.
      else do:
          if lookup(T-ALPSTR.TABLEValue,T-ALP.KtgValue) = 0 then
             T-ALP.KtgValue = (IF T-ALP.KtgValue <> "" THEN T-ALP.KtgValue + "," ELSE "") + T-ALPSTR.TABLEValue.
             
      end.
      CREATE T-STR.
      BUFFER-COPY ALPARAMS TO T-STR
                 ASSIGN T-STR.KtgValue   = T-ALPSTR.TABLEValue
                        T-STR.VarInitial = T-ALPSTR.VarValue
                        T-STR.ORDER      = T-ALPSTR.ORDER
                        T-STR.DEPLPARAM  = T-ALPSTR.DEPLPARAM
                        T-STR.CHANGPARAM = T-ALPSTR.CHANGPARAM
                        T-STR.VARHIDDEN  = (ALPARAMS.VARHIDDEN OR T-ALPSTR.VARHIDDEN)
                        T-STR.HIDPAR     = ALPARAMS.VARHIDDEN.
   END.
END.

FOR EACH T-ALP WHERE T-alp.CATEGORY = "P" NO-LOCK:
    DO LI_I = 1 TO MAX(1,NUM-ENTRIES(T-ALP.KtgValue)):
       FOR EACH B-alparams WHERE B-alparams.RelatedKey = T-ALP.PARAMKEY NO-LOCK:
           FIND T-STR WHERE T-STR.RelatedKey = B-alparams.RelatedKey
                        AND T-STR.KtgValue   = ENTRY(LI_I,T-ALP.KtgValue)
                        AND T-STR.PARAMKEY   = B-alparams.PARAMKEY
                      NO-LOCK NO-ERROR.
           IF NOT AVAILABLE T-STR THEN DO:
              CREATE T-STR.
              BUFFER-COPY B-alparams TO T-STR
                        ASSIGN T-STR.KtgValue = ENTRY(LI_I,T-ALP.KtgValue).
              RELEASE T-STR.
           END.
       END.
    END.
END.

END PROCEDURE.


PROCEDURE SAVETEMP:
   
DEF BUFFER BT-STR FOR T-STR.
DEF VAR LI_ORD AS INT NO-UNDO.

DEF BUFFER BB-ALPSTR FOR ALPSTR.


do transaction:
  /*IF GL_DEVELOP THEN DO:*/
     FOR EACH ALPSTR WHERE ALPSTR.Product = PC_PROD
                       AND ALPSTR.Str_no  = PI_STR :
         delete alpstr.
     end.
  /*END.*/

  FOR EACH T-ALP NO-LOCK,
      EACH ALPARAMS WHERE ALPARAMS.ParamKey = T-ALP.ParamKey NO-LOCK:
      FIND ALPSTR WHERE ALPSTR.Product    = PC_PROD
                    AND ALPSTR.Str_no     = PI_STR
                    AND ALPSTR.TABLEKEY = 0
                    AND ALPSTR.TABLEValue   = ""
                    AND ALPSTR.ParamKey   = T-ALP.ParamKey EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE ALPSTR THEN DO:
         IF LOCKED ALPSTR THEN UNDO, RETRY.
         CREATE ALPSTR.
         ASSIGN ALPSTR.Product    = PC_PROD
                ALPSTR.Str_no     = PI_STR
                ALPSTR.TABLEKEY = 0
                ALPSTR.TABLEValue   = ""
                ALPSTR.ParamKey   = T-ALP.ParamKey.
      END.
      ASSIGN ALPSTR.VarValue   = T-ALP.VarInitial
             ALPSTR.ORDER      = T-ALP.ORDER
             ALPSTR.DEPLPARAM  = T-ALP.DEPLPARAM
             ALPSTR.CHANGPARAM = T-ALP.CHANGPARAM.
      IF T-ALP.CATEGORY = "E" THEN DO:
         LC_WORK = T-ALP.VarInitial.
         RUN VALUE(T-ALP.ProgName) (INPUT-OUTPUT LC_WORK, PC_PROD, PI_STR, "S", OUTPUT LC_DESC).
      END.
      IF T-ALP.CATEGORY = "P" THEN DO:
         IF T-ALP.TABLEKEY <> 0 AND NUM-ENTRIES(T-ALP.KtgValue) > 1 THEN DO:
            FOR EACH T-STR WHERE T-STR.RelatedKey = T-ALP.paramKey 
                             AND T-STR.KtgValue   = ENTRY(1,T-ALP.KtgValue) NO-LOCK:
                DO LI_ORD = 2 TO NUM-ENTRIES(T-ALP.KtgValue):
                   FIND BT-STR WHERE BT-STR.RelatedKey = T-ALP.paramKey
                                 AND BT-STR.KtgValue   = ENTRY(LI_ORD,T-ALP.KtgValue) 
                                 AND BT-STR.PARAMKEY   = T-STR.PARAMKEY NO-WAIT NO-ERROR.
                   IF AVAILABLE BT-STR THEN DO:
                      ASSIGN BT-STR.ORDER = T-STR.ORDER
                             BT-STR.DEPLPARAM  = T-STR.DEPLPARAM
                             BT-STR.CHANGPARAM = T-STR.CHANGPARAM.
                      IF NOT T-STR.HIDPAR THEN BT-STR.VARHIDDEN  = T-STR.VARHIDDEN.
                   END.
                END.
            END.          
         END.
         FOR EACH T-STR WHERE T-STR.RelatedKey = T-ALP.paramKey NO-LOCK:
            IF T-ALP.TABLEKEY = 0 OR INDEX(T-ALP.KtgValue,T-STR.KtgValue) > 0 THEN DO:
                FIND ALPSTR WHERE ALPSTR.Product    = PC_PROD
                              AND ALPSTR.Str_no     = PI_STR
                              AND ALPSTR.TABLEKEY   = T-ALP.TABLEKEY
                              AND ALPSTR.TABLEValue = T-STR.KtgValue
                              AND ALPSTR.ParamKey   = T-STR.ParamKey EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE ALPSTR THEN DO:
                   IF LOCKED ALPSTR THEN UNDO, RETRY.
                   CREATE ALPSTR.
                   ASSIGN ALPSTR.Product    = PC_PROD
                          ALPSTR.Str_no     = PI_STR
                          ALPSTR.TABLEKEY   = T-ALP.TABLEKEY
                          ALPSTR.TABLEValue = T-str.KtgValue
                          ALPSTR.ParamKey   = T-STR.ParamKey.
                END.
                ASSIGN ALPSTR.VarValue   = T-STR.VarInitial
                       ALPSTR.ORDER      = T-STR.ORDER
                       ALPSTR.DEPLPARAM  = T-STR.DEPLPARAM
                       ALPSTR.CHANGPARAM = T-STR.CHANGPARAM.
                IF NOT T-STR.HIDPAR THEN ALPSTR.VARHIDDEN  = T-STR.VARHIDDEN.
            END.
         END.


         /****CLEAN ALPSTR***/
         FOR EACH T-STR WHERE T-STR.RelatedKey = T-ALP.paramKey NO-LOCK:
            IF T-ALP.TABLEKEY <> 0 AND INDEX(T-ALP.KtgValue,T-STR.KtgValue) = 0 THEN DO:
                FIND ALPSTR WHERE ALPSTR.Product    = PC_PROD
                              AND ALPSTR.Str_no     = PI_STR
                              AND ALPSTR.TABLEKEY   = T-ALP.TABLEKEY
                              AND ALPSTR.TABLEValue = T-STR.KtgValue
                              AND ALPSTR.ParamKey   = T-STR.ParamKey EXCLUSIVE NO-WAIT NO-ERROR.
                IF NOT AVAILABLE ALPSTR THEN DO:
                   IF LOCKED ALPSTR THEN UNDO, RETRY.
                END.
                ELSE DO:
                   DELETE ALPSTR.
                END.
            END.
         END.
         /************/
      END.
  END.

end.
END PROCEDURE.


