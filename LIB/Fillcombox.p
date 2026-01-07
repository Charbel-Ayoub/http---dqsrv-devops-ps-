DEF INPUT        PARAMETER P_Table    AS CHAR NO-UNDO.
DEF INPUT        PARAMETER P_cbox     AS WIDGET-HANDLE NO-UNDO.
DEF INPUT        PARAMETER P_Language AS CHAR NO-UNDO.
DEF VAR LC_Codes                      AS CHAR NO-UNDO.   
DEF VAR LC_List                       AS CHAR NO-UNDO.   

ASSIGN LC_List  = ""
       LC_Codes = "".
FOR EACH Codes WHERE Codes.Tbl_Name = P_Table NO-LOCK:
    ASSIGN LC_Codes = LC_Codes + "," + CODES.Code
           LC_List  = LC_List  + "," + 
                      (IF P_Language = "0" OR P_Language = "" 
                          THEN CODES.Eng_Full
                          ELSE (IF P_Language = "1" 
                                   THEN CODES.Frn_Full
                                   ELSE CODES.Arb_Full)).
END.
IF LC_Codes <> "" 
THEN ASSIGN LC_Codes = SUBSTR(LC_Codes,2)
            LC_List  = SUBSTR(LC_List,  2)
            P_cbox:PRIVATE-DATA = LC_List + "|" + LC_Codes.
RETURN "".

