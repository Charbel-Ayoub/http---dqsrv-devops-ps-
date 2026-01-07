/*    File: lib\AdjAddress.p
   Purpose: Adjust Address String (Used in insur\SMAWord.p)
*/
DEF INPUT  PARAMETER  cInString  AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER  cResult    AS CHAR NO-UNDO.

DEF VAR cAntiWords   AS CHAR NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.
DEF VAR nTokens      AS INT  NO-UNDO.
DEF VAR cToken       AS CHAR NO-UNDO.
DEF VAR LC_Tokens    AS CHAR NO-UNDO.
DEF VAR cEntry       AS CHAR NO-UNDO.

ASSIGN cAntiWords = "AND ETAJ ETJ FLOR FLR SUIT TEL FON " +
                    "1er 2em 3em 4em 5em 6em 7em 8em 9em 10em 11em 12em " +
                    "1st 2nd 3rd 4th 5th 6th 7th 8th 9th 10th 11th 12th".

ASSIGN cInString = REPLACE(cInString, '"', "")
       cInString = REPLACE(cInString, "'", "")
       cInString = REPLACE(cInString, "é", "e")
       cInString = REPLACE(cInString, "è", "e")
       cInString = REPLACE(cInString, "ê", "e")
       cInString = REPLACE(cInString, "â", "a")
       cInString = REPLACE(cInString, "à", "a")
       cResult   = "".
RUN lib\AdjToken.p (cInString, INPUT-OUTPUT LC_Tokens).
ASSIGN nTokens = NUM-ENTRIES(LC_Tokens, " ").
DO i = 1 TO nTokens:
   ASSIGN cToken = ENTRY(i, LC_Tokens, " ").
   IF LENGTH(cToken) < 3 THEN NEXT.
   IF LOOKUP(cToken, cAntiWords, " ") > 0 THEN NEXT.
   cEntry = "A$" + cToken.
   IF LOOKUP(cEntry, cResult, " ") = 0 THEN 
      cResult = cResult + " " + cEntry.
END.

RETURN "".
