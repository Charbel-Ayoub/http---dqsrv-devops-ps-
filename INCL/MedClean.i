/*   File: incl\MedClean.i
  Purpose: Clean Medical Illness Search String */
DEF INPUT  PARAMETER IN_String  AS CHAR.
DEF OUTPUT PARAMETER OUT_String AS CHAR.

DEF VAR lc_Buffer  AS CHAR NO-UNDO.
DEF VAR lc_String  AS CHAR NO-UNDO.
DEF VAR lc_Rule    AS CHAR NO-UNDO.
DEF VAR lc_Token   AS CHAR NO-UNDO.
DEF VAR lc_char    AS CHAR NO-UNDO.
                                               
DEF VAR Noise_Char AS CHAR NO-UNDO INIT "~`!@#$%^&*()_+={}|[]\:;'<>?,.Ü".
DEF VAR li_length      AS INT NO-UNDO.
DEF VAR li_TokenLength AS INT NO-UNDO.
DEF VAR i              AS INT NO-UNDO.
DEF VAR j              AS INT NO-UNDO.
   
   ASSIGN LI_Length = LENGTH(Noise_Char)
          LC_Buffer = REPLACE(IN_String, "/", " ")       /* Case AND/OR */
          LC_Buffer = REPLACE(LC_Buffer, " and ", " ")   /* Disregard   */
          LC_Buffer = REPLACE(LC_Buffer, " or " , " ")   /* Disregard   */
          LC_Buffer = REPLACE(LC_Buffer, " et " , " ")   /* Disregard   */
          LC_Buffer = REPLACE(LC_Buffer, " ou " , " ")   /* Disregard   */
          /* Special Disregards for Medical Codes */
          LC_Buffer = REPLACE(LC_Buffer, "(s)" , "")
          LC_Buffer = REPLACE(LC_Buffer, "(es)" , "")
          LC_Buffer = REPLACE(LC_Buffer, " requiring " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " with " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " without " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " into " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " per " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " for " , " ")
          LC_Buffer = REPLACE(LC_Buffer, " than " , " ").

   /* Eliminate Noise characters */
   DO i = 1 TO LI_Length:
      ASSIGN LC_Char   = SUBSTR(Noise_Char, i , 1)
             LC_Buffer = REPLACE(LC_Buffer, LC_Char, "").
   END.
   
   ASSIGN 
          {incl\WIdxRule.i}
          LC_Buffer = REPLACE(LC_Buffer, "-", " ")
          LI_Length = NUM-ENTRIES(LC_BUFFER, " ")        /* #Tokens */
          LC_String = "".

   PROCESS-STRING:
   DO i = 1 TO LI_Length:                                /* For each Token */
      LC_Token = ENTRY(i, LC_BUFFER, " ").

      /* Check Minimum Token Length */
      
      IF LENGTH(LC_Token) < 3 THEN NEXT PROCESS-STRING.
      
      /* Find WHOLE TOKEN */
      

      /* Eliminate DOUBLE Letters and Last Character if {e,h or eh} AND
            LENGTH of Token > 3  */
      RUN lib\TokenAdj.p (INPUT-OUTPUT LC_Token).

      ASSIGN LC_String = LC_String + " " + LC_Token.         

   END.
            
   ASSIGN OUT_String = SUBSTR(LC_String, 2).

RETURN "".
