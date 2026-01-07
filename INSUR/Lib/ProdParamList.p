DEF PARAMETER BUFFER POLCOM FOR POLCOM.
DEF INPUT  PARAMETER PC_Sec   AS CHAR NO-UNDO.

DEF OUTPUT PARAMETER Pc_LblList AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Pc_ValList AS CHAR NO-UNDO.

DEF VAR LC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_ProdStr AS CHAR NO-UNDO.
DEF VAR cProduct   AS CHAR NO-UNDO.
DEF VAR iStrNo     AS INT  NO-UNDO. 
DEF BUFFER B-CODES FOR CODES.

FIND PRODUCT WHERE PRODUCT.PRODUCT = POLCOM.Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
ASSIGN cProduct = POLCOM.Product
       iStrNo   = POLCOM.Str_No.
RUN insur\prod\GetFleetPrd.p(BUFFER POLCOM, OUTPUT cProduct, OUTPUT iStrNo).
ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
       LC_ProdStr = "_(" + LC_ProdKey + ")" + cProduct 
                    + "-" + string(iStrNo,"9999").
ASSIGN PC_LblList = ""
       PC_ValList = "".
FIND B-CODES WHERE B-CODES.Tbl_Name = LC_ProdStr 
               AND B-CODES.Code     = entry(1,PC_Sec,"-") NO-LOCK NO-ERROR.

  IF NOT AVAILABLE B-CODES THEN RETURN "NO-PRODSTR".

FOR EACH CODES WHERE CODES.Tbl_Name = LC_ProdKey 
                 AND CODES.code BEGINS PC_Sec + "-" NO-LOCK:
    IF INDEX(B-CODES.ENG_FULL,"\" + ENTRY(2,CODES.CODE,"-") + ",999") = 0 THEN 
        ASSIGN PC_LblList = PC_LblList + "|" + CODES.Eng_Full
               PC_ValList = PC_ValList + "|" + ENTRY(2,CODES.CODE,"-").
END.
IF PC_LblList <> "" THEN 
   ASSIGN PC_LblList = SUBSTRING(PC_LblList,2)
          PC_ValList = SUBSTRING(PC_ValList,2).

RETURN "".





