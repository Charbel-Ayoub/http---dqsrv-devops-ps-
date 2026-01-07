/* File: Create ALP Product Include files
         XXX-Str.i       Variables Definition
         XXX-LoadStr.i   Load Product Strategy Variables Values
*/
DEF INPUT PARAMETER pProduct LIKE PRODUCT.Product NO-UNDO.
DEF INPUT PARAMETER pStrNo   LIKE PRODSTR.Str_No  NO-UNDO.
DEF INPUT PARAMETER pCoDir   AS CHAR NO-UNDO.

DEF VAR cAS AS CHAR NO-UNDO.
DEF VAR cVar AS CHAR NO-UNDO.
DEF VAR cVarKey AS CHAR NO-UNDO.
DEF VAR cValue  AS CHAR NO-UNDO.

OUTPUT TO VALUE("insur\prod\" + pCoDir + "\" + TRIM(pProduct) + "-Str.i").
for each ALPSTR WHERE ALPSTR.Product = pProduct
                  AND ALPSTR.Str_no = pStrNo
                  AND ALPSTR.TableValue = "" NO-LOCK,
    each ALPARAMS WHERE ALPARAMS.ParamKey = ALPSTR.Paramkey 
                    AND index("HP", ALPARAMS.Category) = 0 NO-LOCK:
    ASSIGN cVar = ALPARAMS.VarID
           cAS = (IF ALPARAMS.VarType = "Chr" 
                     THEN "CHAR" 
                     ELSE (IF ALPARAMS.VarType = "Dat"
                              THEN "DATE"
                              ELSE CAPS(ALPARAMS.VarType))).
    PUT UNFORMATTED
        "DEF " + chr(123) + "1" + chr(125) + " SHARED VAR " + cVar + " AS " + cAS + " NO-UNDO." +
                 "   /* " + ALPARAMS.VarDesc + 
                 (IF ALPARAMS.Category = "T" THEN (" [ Table: " + STRING(ALPSTR.ParamKey) + " ]") ELSE "") +
                 " */" SKIP.
end.

PUT UNFORMATTED SKIP(1) "/* Tables Variables */" SKIP.

for each ALPSTR WHERE ALPSTR.Product = pProduct
                  AND ALPSTR.Str_no = pStrNo
                  AND ALPSTR.TableValue <> "" NO-LOCK,
    each ALPARAMS WHERE ALPARAMS.ParamKey = ALPSTR.Paramkey 
                    AND index("HP", ALPARAMS.Category) = 0 NO-LOCK
         BREAK BY ALPARAMS.VarID: 
    IF FIRST-OF(ALPARAMS.VarID) THEN DO:
       ASSIGN cVar = ALPARAMS.VarID
              cAS = (IF ALPARAMS.VarType = "Chr" 
                        THEN "CHAR" 
                        ELSE (IF ALPARAMS.VarType = "Dat"
                                 THEN "DATE"
                                 ELSE CAPS(ALPARAMS.VarType))).
       PUT UNFORMATTED
           "DEF " + chr(123) + "1" + chr(125) + " SHARED VAR " + cVar + " AS " + cAS + " NO-UNDO." +
                    "   /* " + ALPARAMS.VarDesc + " Element of [ Table: " + STRING(ALPSTR.TableKey) + " ]"
                    " */" SKIP.

    END.
end.

OUTPUT CLOSE. 

OUTPUT TO VALUE("insur\prod\" + pCoDir + "\" + TRIM(pProduct) + "-LoadStr.i").

PUT UNFORMATTED SKIP(1) "/* Load Strategy Variables */" SKIP.

for each ALPSTR WHERE ALPSTR.Product = pProduct
                  AND ALPSTR.Str_no = pStrNo
                  AND ALPSTR.TableValue = "" NO-LOCK,
    each ALPARAMS WHERE ALPARAMS.ParamKey = ALPSTR.Paramkey 
                    AND index("HP", ALPARAMS.Category) = 0 NO-LOCK:
    ASSIGN cVar = ALPARAMS.VarID
           cVarKey = (IF ALPSTR.TableValue = "" THEN '""' ELSE "vcCurCode").
    CASE ALPARAMS.VarType:
         WHEN "Chr" THEN cValue = "LC_Work.".
         WHEN "Int" THEN cValue = "INTEGER(LC_Work) NO-ERROR.".
         WHEN "Dec" THEN cValue = "DECIMAL(LC_Work) NO-ERROR.".
         WHEN "Dat" THEN cValue = "DATE(LC_Work) NO-ERROR.".
         WHEN "Log" THEN DO:
              cValue = "(LC_Work = " + 
                       (IF ALPARAMS.VarFormat = "" 
                           THEN '"yes").'
                           ELSE ('"' + (ENTRY(1, ALPARAMS.VarFormat, "/")) + '").')
                       ).
          END.
    END CASE.
    PUT UNFORMATTED
        "RUN insur\prod\ALPGetStr.p (vcProduct, viStrNo, " + 
                 '"' + cVar + '", ' + cVarKey + ", OUTPUT LC_Work)." SKIP.
    PUT UNFORMATTED
        "    ASSIGN " + cVar + " = " + cValue SKIP.
    IF ALPARAMS.VarType <> "Chr" THEN DO:
       PUT UNFORMATTED
           "           LL_Work = ERROR-STATUS:ERROR." SKIP.
    END.
end.

for each ALPSTR WHERE ALPSTR.Product = pProduct
                  AND ALPSTR.Str_no = pStrNo
                  AND ALPSTR.TableValue <> "" NO-LOCK,
    each ALPARAMS WHERE ALPARAMS.ParamKey = ALPSTR.Paramkey 
                    AND index("HP", ALPARAMS.Category) = 0 NO-LOCK
         BREAK BY ALPARAMS.VarID: 
    IF FIRST-OF(ALPARAMS.VarID) THEN DO:
     ASSIGN cVar = ALPARAMS.VarID
            cVarKey = (IF ALPSTR.TableValue = "" THEN '""' ELSE "vcCurCode").
     CASE ALPARAMS.VarType:
          WHEN "Chr" THEN cValue = "LC_Work.".
          WHEN "Int" THEN cValue = "INTEGER(LC_Work) NO-ERROR.".
          WHEN "Dec" THEN cValue = "DECIMAL(LC_Work) NO-ERROR.".
          WHEN "Dat" THEN cValue = "DATE(LC_Work) NO-ERROR.".
          WHEN "Log" THEN DO:
               cValue = "(LC_Work = " + 
                        (IF ALPARAMS.VarFormat = "" 
                            THEN '"yes").'
                            ELSE ('"' + (ENTRY(1, ALPARAMS.VarFormat, "/")) + '").')
                        ).
           END.
     END CASE.
     PUT UNFORMATTED         
         "RUN insur\prod\ALPGetStr.p (vcProduct, viStrNo, " + 
                  '"' + cVar + '", ' + cVarKey + ", OUTPUT LC_Work)." SKIP.

     PUT UNFORMATTED
         "    ASSIGN " + cVar + " = " + cValue SKIP.
     IF ALPARAMS.VarType <> "Chr" THEN DO:
        PUT UNFORMATTED
            "           LL_Work = ERROR-STATUS:ERROR." SKIP.
     END.
    END.
end.

OUTPUT CLOSE. 

OUTPUT TO VALUE("insur\prod\" + pCoDir + "\" + TRIM(pProduct) + "-DumpStr.i").
PUT UNFORMATTED
    "OUTPUT TO VALUE(" + '"' + "c:\ims\" + pCoDir + "-" + TRIM(pProduct) + "-DumpStr.txt" + '").' SKIP.

PUT UNFORMATTED "DISPLAY" SKIP.
PUT UNFORMATTED '"STRATEGY PARAMETERS OF:" AT 1 "' + TRIM(pProduct) + "-" + STRING(pStrNo,"9999") + '"' SKIP.
for each ALPSTR WHERE ALPSTR.Product = pProduct
                  AND ALPSTR.Str_no = pStrNo
                  AND ALPSTR.TableValue = "" NO-LOCK,
    each ALPARAMS WHERE ALPARAMS.ParamKey = ALPSTR.Paramkey 
                    AND index("HP", ALPARAMS.Category) = 0 NO-LOCK:
    ASSIGN cVar = ALPARAMS.VarID.
    PUT UNFORMATTED         
           ('"- ') + cVar + (' = " AT 3 ') + cVar + 
           (IF ALPARAMS.VarType = "Chr" OR ALPARAMS.VarFormat = ""
               THEN (' FORMAT "X(120)"')
               ELSE (" FORMAT " + ('"') + ALPARAMS.VarFormat + ('"'))
           ) SKIP.
end.

for each ALPSTR WHERE ALPSTR.Product = pProduct
                  AND ALPSTR.Str_no = pStrNo
                  AND ALPSTR.TableValue <> "" NO-LOCK,
    each ALPARAMS WHERE ALPARAMS.ParamKey = ALPSTR.Paramkey 
                    AND index("HP", ALPARAMS.Category) = 0 NO-LOCK
         BREAK BY ALPARAMS.VarID: 
    IF FIRST-OF(ALPARAMS.VarID) THEN DO:
     ASSIGN cVar = ALPARAMS.VarID.
     PUT UNFORMATTED         
            ('"- ') + cVar + (' = " AT 3 ') + cVar + 
            (IF ALPARAMS.VarType = "Chr" OR ALPARAMS.VarFormat = ""
                THEN (' FORMAT "X(120)"')
                ELSE (" FORMAT " + ('"') + ALPARAMS.VarFormat + ('"'))
            ) SKIP.
    END.
end.
PUT UNFORMATTED '"*** END ***" AT 1' SKIP. 
PUT UNFORMATTED " WITH FRAME STR-FRAME NO-LABEL STREAM-IO WIDTH 240." SKIP.
PUT UNFORMATTED "OUTPUT CLOSE." SKIP.

OUTPUT CLOSE. 
