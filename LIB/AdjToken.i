/* File: \dqprog\lib\AdjToken.i */

DEF INPUT  PARAMETER P_String AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_Prefix AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER P_Result AS CHAR NO-UNDO.

DEF VAR LC_First   AS CHAR NO-UNDO.
DEF VAR LC_String  AS CHAR NO-UNDO.
DEF VAR LC_Tokens  AS CHAR NO-UNDO.
DEF VAR i          AS INT  NO-UNDO.

IF TRIM(P_String) <> "" THEN DO:
   LC_First = P_String.
   RUN lib\AdjToken.p (LC_First, INPUT-OUTPUT LC_Tokens).
   DO i = 1 TO NUM-ENTRIES(LC_Tokens, " "):
      LC_String = LC_String + P_Prefix + ENTRY(i, LC_Tokens, " ").
   END.
END.
ELSE 
   LC_String = "".
Assign P_Result = LC_String.
RETURN "".
