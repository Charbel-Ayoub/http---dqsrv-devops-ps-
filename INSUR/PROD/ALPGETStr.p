DEF INPUT  PARAMETER PC_PROD     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_STR      AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_VARID    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_VARKEY   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_VALUE    AS CHAR NO-UNDO.


DEF VAR LI_RELKEY AS INT  NO-UNDO.
DEF VAR LC_RELVAL AS CHAR NO-UNDO.
DEF BUFFER B-alparams FOR alparams.

        FIND ALPARAMS WHERE ALPARAMS.VARID = PC_VARID NO-LOCK NO-ERROR. 
        IF NOT AVAILABLE ALPARAMS THEN RETURN "ERROR".
        ASSIGN LI_RELKEY = 0
               LC_RELVAL = "".
        CASE ALPARAMS.Category:
           WHEN "T" THEN DO:
           END.
           WHEN "F" THEN DO:
                FIND B-alparams WHERE B-alparams.ParamKey = alparams.RelatedKey NO-LOCK NO-ERROR.
                IF NOT AVAILABLE B-alparams THEN RETURN "ERROR".
                IF B-alparams.TABLEKey <> 0 THEN DO:
                    LI_RELKEY = B-alparams.TABLEKey.
                    FIND B-alparams WHERE B-alparams.ParamKey = LI_RELKEY NO-LOCK NO-ERROR.
                    IF NOT AVAILABLE B-alparams THEN RETURN "ERROR".
                    LC_RELVAL = PC_VARKEY.
                END.
           END.
           OTHERWISE RETURN "".
        END.
        PC_VALUE = ALPARAMS.VarInitial.
        FIND ALPSTR WHERE ALPSTR.Product    = ENTRY(1,PC_Prod,"/")
                      AND ALPSTR.Str_no     = PI_STR
                      AND ALPSTR.TABLEKey   = LI_RELKEY
                      AND ALPSTR.TABLEValue = LC_RELVAL
                      AND ALPSTR.ParamKey   = ALPARAMS.ParamKey NO-LOCK NO-ERROR.
        IF AVAILABLE ALPSTR THEN DO:
           PC_VALUE = ALPSTR.VarValue.
        END.
        IF NUM-ENTRIES(PC_Prod,"/") > 1 AND ALPARAMS.Profile <> "0" THEN DO:
            IF NUM-ENTRIES(PC_Prod,"/") > 2 THEN DO:
                FIND ALPSTR WHERE ALPSTR.Product    = entry(1,PC_Prod,"/") + "/" + entry(3,PC_Prod,"/")
                              AND ALPSTR.Str_no     = 0
                              AND ALPSTR.TABLEKey   = LI_RELKEY
                              AND ALPSTR.TABLEValue = LC_RELVAL
                              AND ALPSTR.ParamKey   = ALPARAMS.ParamKey NO-LOCK NO-ERROR.
                IF AVAILABLE ALPSTR THEN DO:
                    PC_VALUE = ALPSTR.VarValue.
                END.
            END.
            IF NUM-ENTRIES(PC_Prod,"/") = 2 OR ALPARAMS.Profile = "2" THEN DO:
                FIND ALPSTR WHERE ALPSTR.Product    = entry(1,PC_Prod,"/") + "/" + entry(2,PC_Prod,"/")
                              AND ALPSTR.Str_no     = 0
                              AND ALPSTR.TABLEKey   = LI_RELKEY
                              AND ALPSTR.TABLEValue = LC_RELVAL
                              AND ALPSTR.ParamKey   = ALPARAMS.ParamKey NO-LOCK NO-ERROR.
                IF AVAILABLE ALPSTR THEN DO:
                   PC_VALUE = ALPSTR.VarValue.
                END.
            END.
        END.        
RETURN "".
