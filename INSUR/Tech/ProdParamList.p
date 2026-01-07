DEF INPUT  PARAMETER PC_Prod  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_Str   AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Sec   AS CHAR NO-UNDO.

DEF OUTPUT PARAMETER Pc_LblList AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER Pc_ValList AS CHAR NO-UNDO.

DEF VAR LC_ProdKey AS CHAR NO-UNDO.
DEF VAR LC_ProdStr AS CHAR NO-UNDO.
DEF BUFFER b-codes FOR codes.
/*MESSAGE "product list " pc_prod.*/
FIND PRODUCT WHERE PRODUCT.PRODUCT = entry(1,PC_Prod,"-") NO-LOCK NO-ERROR.
IF AVAIL PRODUCT THEN DO:
    ASSIGN LC_ProdKey = "_$" + PRODUCT.TemplateCode
           LC_ProdStr = "_(" + LC_ProdKey + ")" + pc_prod 
                       + "-" + string(PI_Str,"9999").
END.                                      
/*MESSAGE LC_ProdStr SKIP pc_sec.*/
FIND b-codes WHERE b-CODES.Tbl_Name = LC_ProdStr 
               AND b-CODES.Code     = entry(1,PC_Sec,"-") NO-LOCK NO-ERROR.

ASSIGN PC_LblList = ""
       PC_ValList = "".

FOR EACH CODES WHERE CODES.Tbl_Name = LC_ProdKey 
                 AND CODES.code BEGINS PC_Sec NO-LOCK:
    IF INDEX(b-CODES.ENG_FULL,"\" + ENTRY(2,CODES.CODE,"-") + ",999") = 0 THEN 
        ASSIGN PC_LblList = PC_LblList + "|" + CODES.Eng_Full
               PC_ValList = PC_ValList + "|" + ENTRY(2,CODES.CODE,"-").
END.
IF PC_LblList <> "" THEN 
   ASSIGN PC_LblList = SUBSTRING(PC_LblList,2)
          PC_ValList = SUBSTRING(PC_ValList,2).
/*MESSAGE  PC_LblList SKIP PC_ValList.*/
RETURN "".





