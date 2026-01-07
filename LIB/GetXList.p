/* =======================================================================
      FILE: lib\GetXList.p
   PURPOSE: Get Exclusion List of Surgical Procedures & Medical Treatments
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Code AS CHAR NO-UNDO.        /* Exclusion Code */
DEF OUTPUT PARAMETER P_List AS CHAR NO-UNDO.

DEF VAR LC_Work      AS CHAR   NO-UNDO.
DEF VAR LI_Work       AS INT    NO-UNDO.
DEF VAR i             AS INT    NO-UNDO.
DEF VAR LC_MedCases   AS CHAR   NO-UNDO.
DEF VAR LC_Exceptions AS CHAR   NO-UNDO.
DEF VAR LC_CaseList   AS CHAR   NO-UNDO.
DEF VAR LC_XCode      AS CHAR   NO-UNDO.
DEF VAR LI_NbrExcept  AS INT    NO-UNDO.
DEF VAR k             AS INT    NO-UNDO.

FIND CODES WHERE CODES.Tbl_Name = "_MED-EXCLUSIONS"
             AND CODES.Code     = P_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN DO:
   P_List = "".
   RETURN "ERROR".
END.
ASSIGN P_List = CODES.Frn_Full +
                (IF CODES.Arb_Full = "" 
                    THEN ""
                    ELSE ("," + CODES.Arb_Full))
       LC_Exceptions = CODES.Frn_Short
       LI_NbrExcept  = NUM-ENTRIES(LC_Exceptions)
       LC_MedCases   = CODES.Arb_Short.

IF LC_MedCases <> "" THEN DO:   /* Any Medical Cases? */
   ASSIGN LI_Work = NUM-ENTRIES(LC_MedCases).
   DO i = 1 TO LI_Work:
      LC_Work = ENTRY(i, LC_MedCases).
      FIND CODES WHERE CODES.Tbl_Name = "_MEDICAL-CASE"
                   AND CODES.Code     = LC_Work NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         /* Check if Exceptionnally Included OR is Already Listed */
         IF LOOKUP(CODES.Code, LC_Exceptions) > 0 OR
            LOOKUP(CODES.Code, P_List) > 0 THEN NEXT.
         LC_CaseList = "".
         IF CODES.Frn_Full <> "" THEN
            LC_CaseList = CODES.Frn_Full. /* Surgical Procedures */
         IF CODES.Arb_Full <> "" THEN
            LC_CaseList = LC_CaseList +
                          (IF LC_CaseList = ""
                              THEN ""
                              ELSE ",") +
                          CODES.Arb_Full. /* Medical Treatments */
         IF LC_CaseList <> "" THEN DO:
            IF LI_NbrExcept = 0 THEN DO:
               P_List = P_List + "," + LC_CaseList.
            END.
            ELSE DO:
               DO k = 1 TO LI_NbrExcept:
                  ASSIGN LC_XCode = ENTRY(k, LC_Exceptions)
                         LC_CaseList = REPLACE(LC_CaseList, LC_XCode, "")
                         LC_CaseList = REPLACE(LC_CaseList, ",," , ",").
               END.
               IF SUBSTR(LC_CaseList,1,1) = "," THEN
                  LC_CaseList = SUBSTR(LC_CaseList,2).
               IF SUBSTR(LC_CaseList,LENGTH(LC_CaseList),1) = "," THEN
                  LC_CaseList = SUBSTR(LC_CaseList,1, LENGTH(LC_CaseList) - 1).
            END.
            P_List = P_List + "," + LC_CaseList.
         END.
      END.
   END.
END.

IF SUBSTR(P_List,1,1) = "," THEN
   P_List = SUBSTR(P_List,2).
  
RETURN "".

/* EOF lib\GetXList.p */
