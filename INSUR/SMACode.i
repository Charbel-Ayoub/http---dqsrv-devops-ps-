/*------------------------------------------------------------------------------
  Program: insur\SMACode.i
  Used in: insur\PolSMA.w       Policy Subject Matter Assured, and
           insur\InpSMAf.w      Input Subject Matter Assured Field
           
  Purpose: Get a Code Description based on Passed Argument 
    Notes: - To be Included in a Procedure
           - PC_HelpType Argument Values are:
               [TABLE:<TableName>]
               [PIN:<FilterString>]
               [EXPERT:<BranchCode>]
               [C/Y]
               [LOCATION]
               [PROFESSION]
           - PC_Field           is the Code Value (Field)
           - PC_HelpDesc        is the Code Description.
           - RETURNS "ERROR"    if Invalid Code.
------------------------------------------------------------------------------*/
DEF INPUT  PARAMETER PC_HelpType     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field        AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_HelpDesc     AS CHAR NO-UNDO.

DEF VAR LC_Type      AS CHAR NO-UNDO.
DEF VAR LC_Argument  AS CHAR NO-UNDO.
DEF VAR LC_RETURN    AS CHAR NO-UNDO.
DEF VAR LC_Gender    AS CHAR NO-UNDO.
DEF VAR LL_Error     AS LOG  NO-UNDO.
DEF VAR LI_PIN       AS INT  NO-UNDO.

ASSIGN LL_Error = no.
DO WITH FRAME Main-Dlg:
   IF NUM-ENTRIES(PC_HelpType, ":") = 1 THEN
      ASSIGN LC_Type     = PC_HelpType
             LC_Argument = "".
   ELSE
      ASSIGN LC_Type     = ENTRY(1, PC_HelpType, ":") + "]"
             LC_Argument = REPLACE(ENTRY(2, PC_HelpType, ":"), "]", "").

   CASE LC_Type:
        WHEN "[TABLE]" THEN DO:
             RUN lib\GetFull.p (LC_Argument, PC_Field, POLCOM.Lang, yes, OUTPUT LC_RETURN).
         END.
        WHEN "[PIN]"    OR
        WHEN "[EXPERT]" THEN DO:
             ASSIGN LI_PIN = INTEGER(PC_Field) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN DO:
                LC_RETURN = LC_RETURN + " (Error: Invalid PIN!)".
                RETURN "ERROR".
             END.
             RUN lib\GetPName.p(LI_PIN, yes, OUTPUT LC_RETURN).
             ASSIGN LL_Error = (RETURN-VALUE = "ERROR").
             IF LC_Argument <> "" THEN DO:
                RUN lib\GetPSex.p(LI_PIN, OUTPUT LC_Gender).
                IF INDEX(LC_Argument,LC_Gender) = 0 THEN 
                   LC_RETURN = LC_RETURN + " (Error: Invalid Gender!)".
             END.
         END.
        WHEN "[C/Y]" THEN DO:
             RUN lib\GetCYDes.p(PC_Field, yes, OUTPUT LC_RETURN).
             ASSIGN LC_RETURN = ENTRY(1, LC_RETURN). /* Description Only */
         END.
        WHEN "[LOCATION]" THEN DO:
             RUN lib\GetLoc.p (PC_Field, yes, OUTPUT LC_RETURN).
         END.
        WHEN "[PROFESSION]" THEN DO:
             ASSIGN LI_PIN = INTEGER(PC_Field) NO-ERROR.
             IF ERROR-STATUS:ERROR THEN DO:
                LC_RETURN = LC_RETURN + " (Error: Invalid Code!)".
                RETURN "ERROR".
             END.
             RUN lib\GetProf.p (LI_PIN, yes, OUTPUT LC_RETURN).
             ASSIGN LC_RETURN = ENTRY(1, LC_RETURN). /* Description Only */
         END.
   END CASE.
   ASSIGN LL_Error    = (RETURN-VALUE = "ERROR") OR LL_Error
          PC_HelpDesc = LC_RETURN.
END.
IF LL_Error THEN RETURN "ERROR".

RETURN "".
