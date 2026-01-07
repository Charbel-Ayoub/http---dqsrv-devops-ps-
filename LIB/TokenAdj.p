/*    File: lib\TokenAdj.p
   Purpose: Eliminate DOUBLE Letters and Last Character is {e,h} AND
            LENGTH of Token > 3 
      Note: Works on Passed Variable PC_Token
*/
DEF INPUT-OUTPUT PARAMETER PC_Token AS CHAR NO-UNDO.
DEF VAR i           AS      INT     NO-UNDO.
DEF VAR LC_Char     AS      CHAR    NO-UNDO.
DEF VAR LC_Prev     AS      CHAR    NO-UNDO.
DEF VAR LC_Result   AS      CHAR    NO-UNDO.
IF LENGTH(PC_Token) > 3 THEN DO:
   LC_Char = SUBSTR(PC_Token,(LENGTH(TRIM(PC_Token)) - 1)). /* Remove (eh) from end */
   IF LC_Char = "eh" THEN
      PC_Token = SUBSTR(PC_Token,1,LENGTH(TRIM(PC_Token)) - 2).
   ELSE DO:     /* Trim Last Character if (e) of (h) */
      LC_Char = SUBSTR(PC_Token,LENGTH(TRIM(PC_Token))).
      IF INDEX("Áeh", LC_Char) > 0 THEN DO:
         PC_Token = SUBSTR(PC_Token,1,LENGTH(TRIM(PC_Token)) - 1).
      END.
      /* CAN THIS BE HERE */
      CASE LC_Char:
         WHEN "É" OR WHEN "Ê" OR WHEN "å" THEN 
              PC_Token = SUBSTR(PC_Token,1,LENGTH(TRIM(PC_Token)) - 1) + "É".
         WHEN "Æ" OR WHEN "í" OR WHEN "ì" THEN
              PC_Token = SUBSTR(PC_Token,1,LENGTH(TRIM(PC_Token)) - 1) + "Ç".
         WHEN "Ä" THEN 
              PC_Token = SUBSTR(PC_Token,1,LENGTH(TRIM(PC_Token)) - 1) + "æ".
      END.
   END.
   ASSIGN LC_Prev   = SUBSTR(PC_Token,1,1)
          LC_Result = LC_Prev.
   DO i = 2 TO LENGTH(PC_Token):
      ASSIGN LC_Char = SUBSTR(PC_Token,i,1).
      IF INDEX("0123456789", LC_Char) > 0 OR 
         LC_Char <> LC_Prev THEN
         ASSIGN LC_Result = LC_Result + LC_Char
                LC_Prev   = LC_Char.
   END.
   ASSIGN LC_Result = REPLACE(LC_Result, "g",   "j"  )
          LC_Result = REPLACE(LC_Result, "Ã",   "Ç"  )
          LC_Result = REPLACE(LC_Result, "oua", "wa" ) 
          PC_Token  = REPLACE(LC_Result, "oui", "wi" ).

END.
RETURN "".

/* eof lib\TokenAdj.p */
