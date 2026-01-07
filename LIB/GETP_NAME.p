/* =======================================================================
      FILE: lib\GetP_Name.p
   PURPOSE: Get Persons Full Name + Title given the PIN.
==========================================================================*/
DEF INPUT  PARAMETER P_PIN      LIKE PERSONS.PIN NO-UNDO.
DEF INPUT  PARAMETER P_LANG     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER P_Message  AS LOG  NO-UNDO.
DEF OUTPUT PARAMETER P_NAME     AS CHAR NO-UNDO.

DEF VAR LL_latin                AS LOG NO-UNDO.
DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF VAR LC_WORK AS CHAR   NO-UNDO.
DEF VAR LC_TITLE AS CHAR   NO-UNDO.
DEF VAR LL_NOTITLE              AS LOG    NO-UNDO.
DEF VAR lc_arb                  AS CHAR NO-UNDO.   

FIND PERSONS WHERE PERSONS.PIN = P_PIN NO-LOCK NO-ERROR.
IF NOT AVAILABLE PERSONS THEN DO:
   P_NAME = "*** ERROR ***".
   IF P_Message THEN
      {incl\Message.i "AC0101"}         /* Person Not Found */
   RETURN "ERROR".
END.
IF NUM-ENTRIES(P_LANG,"|") > 1 THEN DO:
   LL_NOTITLE = (IF ENTRY(2,P_LANG,"|") = "Y" THEN YES ELSE NO).
   P_LANG = ENTRY(1,P_LANG,"|").
END.                  

IF P_LANG = "" THEN P_LANG = PERSONS.COR_LANG.
lc_arb = (IF PERSONS.Arab_Name <> "" THEN PERSONS.Arab_Name ELSE Arb_FirstName + " " + Arb_Father + " " + Arb_Family).

IF P_LANG = "2" and lc_arb <> "" THEN do:
   RUN LIB\is_latin.p(lc_arb, OUTPUT LL_latin).
   IF RETURN-VALUE <> "" THEN RETURN "ERROR".
end.  
else LL_LATIN = TRUE.          

LC_TITLE = PERSONS.Per_Title.

IF LC_TITLE = "" THEN do:
   CASE P_LANG:
       WHEN "2" THEN DO:
            ASSIGN LC_TITLE = "«·”Ìœ" .
            IF persons.gender = "F" THEN ASSIGN LC_TITLE = "«·”Ìœ…" .
       END.
       OTHERWISE DO:
           ASSIGN LC_TITLE = "Mr.".
           IF persons.gender = "F" THEN ASSIGN LC_TITLE = "Mrs." . 
       END.
   END CASE .
    
END.

IF LL_LATIN THEN DO:
   ASSIGN P_NAME = (IF LL_NOTITLE THEN "" ELSE LC_TITLE + " ") + {incl\FullName.i}.
END.
ELSE do:
   RUN Lib\GETFULL.p ("TITLE", LC_TITLE, P_LANG ,P_Message, OUTPUT LC_WORK).
   IF RETURN-VALUE = "ERROR" THEN LC_WORK = LC_TITLE.
   ASSIGN P_NAME = (IF LL_NOTITLE THEN "" ELSE LC_WORK + " ") + lc_arb.
end.

RETURN "".

/* EOF lib\GetP_Name.p */
