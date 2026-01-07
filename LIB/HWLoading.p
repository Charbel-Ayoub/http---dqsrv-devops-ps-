DEF INPUT  PARAM Lc-Table     AS CHAR NO-UNDO.
DEF INPUT  PARAM Li-Pol_serno AS INT  NO-UNDO.
DEF OUTPUT PARAM Ld-Loading   AS DEC  NO-UNDO.
DEF OUTPUT PARAM Ll-Reject    AS LOG  NO-UNDO.

DEF VAR HFldNo  AS CHAR NO-UNDO. 
DEF VAR WFldNo  AS CHAR NO-UNDO.
DEF VAR THeight AS INT  NO-UNDO.
DEF VAR TWeight AS INT  NO-UNDO.
DEF VAR Li      AS INT  NO-UNDO.

DEF TEMP-TABLE T-LOADING NO-UNDO
    FIELD T-LIMIT    AS INT
    FIELD T-DECISION AS CHAR
INDEX T-LOADING T-LIMIT ASC.

find codes where codes.tbl_name = "web-defaults"
			 and codes.code     = "life-height" no-lock no-error.
if avail codes then assign HFldNo = codes.eng_short.			 
find codes where codes.tbl_name = "web-defaults"
			 and codes.code     = "life-weight" no-lock no-error.
if avail codes then assign WFldNo = codes.eng_short.

FOR EACH CODES WHERE CODES.tbl_Name = (Lc-Table + "-LOADING") NO-LOCK:
    CREATE T-LOADING.
    ASSIGN T-LIMIT    = INTEGER(CODES.CODE)
           T-DECISION = CODES.ENG_SHORT.
END.
FIND POLSDATA WHERE POLSDATA.POL_SERNO = LI-Pol_Serno AND
                    POLSDATA.SMA_NO    = 1            AND
                    POLSDATA.FieldNo   = INTEGER(HFldNo) NO-LOCK NO-ERROR.
IF AVAILABLE POLSDATA THEN THeight = INTEGER(POLSDATA.FieldValue).
ELSE DO: 
    Ll-Reject = ?. 
    RETURN.
END.

FIND POLSDATA WHERE POLSDATA.POL_SERNO = LI-Pol_Serno AND
                    POLSDATA.SMA_NO    = 1            AND
                    POLSDATA.FieldNo   = INTEGER(WFldNo) NO-LOCK NO-ERROR.
IF AVAILABLE POLSDATA THEN TWeight = INTEGER(POLSDATA.FieldValue).
ELSE DO: 
    Ll-Reject = ?. 
    RETURN.
END.

Li = TWeight - (THeight - 100).

FIND FIRST T-LOADING WHERE T-LIMIT >= Li NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-LOADING THEN DO:
    Ll-Reject = TRUE. 
    RETURN.
END.

IF T-LOADING.T-DECISION = "D" THEN
   Ll-Reject  = TRUE. 
ELSE DO:
   Ld-Loading = ROUND((DECIMAL(T-LOADING.T-DECISION) / 100) + 1 ,2).
   Ll-Reject = FALSE. 
END.
RETURN.   
