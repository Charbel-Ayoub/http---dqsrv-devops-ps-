/*****************************************************************************
Purpose:     Order Of Currencies
Parameters:  First  Currecny
             Second Currency
             Output:  list of 2 entries first c\y then second c\y
*****************************************************************************/

DEF INPUT  PARAMETER PC_CUR1     AS CHAR     NO-UNDO.
DEF INPUT  PARAMETER PC_CUR2     AS CHAR     NO-UNDO.
DEF OUTPUT PARAMETER PC_LST      AS CHAR     NO-UNDO.

DEF VAR FST_CUR  AS CHAR    NO-UNDO.
DEF VAR SCD_CUR  AS CHAR    NO-UNDO.
DEF VAR WEK_CUR  AS CHAR    NO-UNDO.
DEF VAR OTH_CUR  AS CHAR    NO-UNDO.

ASSIGN FST_CUR = "02"
       SCD_CUR = "29"
       WEK_CUR = "01"
       PC_LST  = "".

CASE PC_CUR1:
    WHEN FST_CUR THEN DO:
        ASSIGN PC_LST = PC_CUR1 + "," + PC_CUR2.
    END.
    WHEN SCD_CUR THEN DO:
        IF PC_CUR2 = FST_CUR THEN ASSIGN PC_LST = PC_CUR2 + "," + PC_CUR1.
                             ELSE ASSIGN PC_LST = PC_CUR1 + "," + PC_CUR2.
    END.
    WHEN WEK_CUR THEN DO:
        ASSIGN PC_LST = PC_CUR2 + "," + PC_CUR1.
    END.
    OTHERWISE DO:
        IF PC_CUR2 = WEK_CUR THEN ASSIGN PC_LST = PC_CUR1 + "," + PC_CUR2.
            ELSE IF PC_CUR2 = SCD_CUR THEN ASSIGN PC_LST = PC_CUR2 + "," + PC_CUR1.
                 ELSE DO:
                    IF INT(PC_CUR1) < INT(PC_CUR2) THEN ASSIGN PC_LST = PC_CUR1 + "," + PC_CUR2.
                                                   ELSE ASSIGN PC_LST = PC_CUR2 + "," + PC_CUR1.
                 END.
        END.
END.
