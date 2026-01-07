DEF INPUT  PARAMETER PC_Prod  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_Str   AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Sec   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Val   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Pc_param AS CHAR NO-UNDO.

DEF VAR LC_Work    AS CHAR NO-UNDO.
DEF VAR LC_Key     AS CHAR NO-UNDO.
DEF VAR j          AS INT  NO-UNDO.
DEF VAR LC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_ProdStr AS CHAR NO-UNDO.


FIND PRODUCT WHERE PRODUCT.PRODUCT = entry(1,PC_Prod,"-") NO-LOCK NO-ERROR.
IF AVAIL PRODUCT THEN DO:
   ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
          LC_ProdStr = "_(" + LC_ProdKey + ")" + PC_PROD 
                       + "-" + string(PI_Str,"9999").
END.                                      

IF PC_SEC = "" OR PC_SEC = ? THEN ASSIGN PC_SEC = "A01".

FIND CODES WHERE CODES.Tbl_Name = LC_ProdStr 
             AND CODES.Code     = PC_Sec
             /*AND CODES.Code_Status*/ NO-LOCK NO-ERROR.

IF NOT AVAILABLE CODES THEN RETURN "ERROR".


ASSIGN LC_Key = "\" + Pc_Val
            j = LOOKUP(LC_Key, CODES.Eng_Full)
     PC_Param = (IF j = 0 THEN "" ELSE ENTRY(j + 1, CODES.Eng_Full)).

RETURN pc_param.



