
DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT  PARAMETER PC_Sec   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Val   AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Pc_param AS CHAR NO-UNDO.

DEF VAR LC_Work    AS CHAR NO-UNDO.
DEF VAR LC_Key     AS CHAR NO-UNDO.
DEF VAR j          AS INT  NO-UNDO.
DEF VAR LC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_ProdStr AS CHAR NO-UNDO.


DEF VAR cProduct   AS CHAR NO-UNDO.
DEF VAR iStrNo     AS INT  NO-UNDO.

FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
ASSIGN cProduct = POLCOM.Product
       iStrNo   = POLCOM.Str_No.

RUN insur\prod\GetFleetPrd.p(BUFFER POLCOM, OUTPUT cProduct, OUTPUT iStrNo).
ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
       LC_ProdStr = "_(" + LC_ProdKey + ")" + cProduct 
                    + "-" + string(iStrNo,"9999").

IF PC_SEC = "" OR 
   PC_SEC = ? THEN 
   ASSIGN PC_SEC = "A01".

FIND CODES WHERE CODES.Tbl_Name = LC_ProdStr 
             AND CODES.Code     = PC_Sec
             AND CODES.Code_Status NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CODES THEN RETURN "NO-SECTION".

ASSIGN LC_Key = "\" + Pc_Val
            j = LOOKUP(LC_Key, CODES.Eng_Full)
       PC_Param = (IF j = 0 THEN "" ELSE ENTRY(j + 1, CODES.Eng_Full)).

RETURN "".



