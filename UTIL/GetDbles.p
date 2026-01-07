/*   File: util\GetDbles.p 
  Purpose: Find Doubles of a Certain PIN
*/
DEF INPUT   PARAMETER P_PIN      AS INT  NO-UNDO.
DEF INPUT   PARAMETER P_Gender   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_First    AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Father   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Family   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Maiden   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Day      AS INT  NO-UNDO.
DEF INPUT   PARAMETER P_Month    AS INT  NO-UNDO.
DEF INPUT   PARAMETER P_Year     AS INT  NO-UNDO.
DEF OUTPUT  PARAMETER P_PINList  AS CHAR NO-UNDO.

DEF VAR LC_String     AS CHAR NO-UNDO.
DEF VAR LC_PINS       AS CHAR NO-UNDO.
DEF VAR LC_PIN        AS CHAR NO-UNDO.
DEF VAR LI_PIN        AS INT  NO-UNDO.
DEF VAR LC_Result     AS CHAR NO-UNDO.
DEF VAR LC_Criteria   AS CHAR NO-UNDO.
DEF VAR LC_FAMILY     AS CHAR NO-UNDO.
DEF VAR LC_FIRST      AS CHAR NO-UNDO.
DEF VAR LI_Nbr        AS INT  NO-UNDO.

  CASE P_Gender:
       WHEN "M" THEN LC_Criteria = "$M".
       WHEN "F" THEN LC_Criteria = "$F".
       WHEN "J" THEN LC_Criteria = "$J".
       WHEN "B" THEN LC_Criteria = "$B".
       WHEN "I" THEN LC_Criteria = "$I".
       WHEN "H" THEN LC_Criteria = "($O #H)".
       WHEN "G" THEN LC_Criteria = "$G".
       WHEN "O" THEN LC_Criteria = "$O".
  END CASE.

  ASSIGN LC_String = ""
         LC_FAMILY = ""
         LC_FIRST  = "".

  IF INDEX("MF", P_Gender) > 0 THEN DO:
    
     RUN Adjust_Token (P_Family, " %3", OUTPUT LC_Result).
     IF LC_Result <> "" THEN DO:
        Assign LC_FAMILY = "(" + LC_Result.
        RUN Adjust_Token (P_Maiden, " %3", OUTPUT LC_Result).
        IF LC_Result <> ""
           THEN Assign LC_FAMILY = LC_FAMILY + " ^ (" + LC_Result + ")".
        Assign LC_Family = LC_Family + ")".
     END.

     IF TRIM(P_First) <> "" THEN DO:
        RUN Adjust_Token (P_First, " %1", OUTPUT LC_Result).
        IF LC_Result <> "" THEN DO:
           Assign LC_First = LC_First + "(" + LC_Result + ")".
           RUN Adjust_Token (P_Father, " %2", OUTPUT LC_Result).
           IF LC_Result <> "" 
              THEN Assign LC_String = LC_String + "(" + LC_Result + " ^ %2_)".
        END.
     END.   
     
     IF INDEX( LC_First, "^") > 0 OR  INDEX( LC_FAMILY, "^") = 0 THEN DO:
        LC_STRING = TRIM(LC_FAMILY) + " " + TRIM(LC_FIRST) + " " + TRIM(LC_STRING).
     END.   
     ELSE DO:
        LC_STRING = TRIM(LC_FIRST) + " " + TRIM(LC_FAMILY) + " " + TRIM(LC_STRING).
     END.

     /* ONLY Year of Birth */
     IF P_Year > 0 THEN DO:
        LC_String = LC_String + " (%Y" + string(P_Year, "9999") + " ^ %Y_)".
     END. 
     /* Apply Whole Date of Birth
     IF P_Year > 0 THEN DO:
        LC_String = LC_String + " (%Y" + string(P_Year, "9999") + " ^ %Y_)".
        IF P_Month <> 1 AND P_Day <> 1 THEN DO:
           IF P_Month > 0 THEN DO:
              LC_String = LC_String + " (%M" + string(P_Month, "99") + " ^ %M_)".
              IF P_Day > 0 THEN 
                 LC_String = LC_String + " (%D" + string(P_Day, "99") + " ^ %D_)".
           END.
        END.
     END. */

     ASSIGN LC_String = LC_Criteria + " " + LC_String .

  END.
  ELSE DO:
     IF P_Gender = "J" THEN DO:
        ASSIGN LC_Criteria = "$J".
        RUN Adjust_Token (P_First, " %1", OUTPUT LC_Result).
        IF LC_Result <> "" 
           THEN Assign LC_String = LC_Criteria + " (" + LC_Result + ")".
     END.
     ELSE DO:
        ASSIGN LC_Criteria = " ($O ^ $I ^ $B ^ $G)".
        RUN Adjust_Token (P_First, " %1", OUTPUT LC_Result).
        IF LC_Result <> "" THEN
           LC_String = LC_Result.
        RUN Adjust_Token (P_Maiden, " %1", OUTPUT LC_Result).
        IF LC_Result <> "" THEN DO:
           IF LC_String <> "" THEN DO:
              LC_String = "((" + LC_String + ") ^ (" + LC_Result + "))".
           END.
           ELSE DO:
              LC_String = "(" + LC_Result + ")".
           END.
        END.
        IF LC_String <> "" THEN DO:
           LC_String = LC_String + LC_Criteria.
        END.
        ELSE DO:
           P_PINList = "".
           RETURN "".
        END.
     END.
  END.
  /*
  MESSAGE "PIN:"    P_PIN       SKIP
          "Gender:" P_Gender    SKIP
          "First:"  P_First     SKIP
          "Father:" P_Father    SKIP
          "Family:" P_Family    SKIP
          "Maiden:" P_Maiden    SKIP
          "DOB:"    P_Day P_Month P_Year SKIP
          "String:" LC_String. */
  ASSIGN LC_PINS = ""
         LC_PIN  = ""
         LI_Nbr  = 0.
  
  FOR EACH PERSONS WHERE Word_Index CONTAINS LC_String NO-LOCK:
      IF PERSONS.Status_Code = "7" THEN NEXT. /* Disregard Doubles */
      /*
      MESSAGE "Inside For Each Persons..."  SKIP(1)
              "PIN:"    PERSONS.PIN         SKIP
              "Gender:" PERSONS.Gender      SKIP
              "First:"  PERSONS.FirstName   SKIP
              "Father:" PERSONS.Father      SKIP
              "Family:" PERSONS.Family      SKIP
              "Maiden:" PERSONS.Maiden      SKIP(1)
              "WIndex:" PERSONS.Word_Index. */
      IF PERSONS.PIN <> P_PIN THEN DO:
         IF P_Father <> "" AND 
            PERSONS.Father <> "" AND
            LENGTH(TRIM(P_Father)) < 3 AND 
            SUBSTR(PERSONS.Father,1,1) <> SUBSTR(P_Father,1,1) THEN
            NEXT.
         ELSE DO:
            ASSIGN LC_PINS = LC_PINS + " , " + TRIM(STRING(PERSONS.PIN, ">>>>>>>9"))
                   LI_Nbr  = LI_Nbr + 1.
            IF LI_Nbr > 50 THEN LEAVE.
         END.
      END.
  END.
  /*
  MESSAGE "Leaving FOR EACH PERSONS..." SKIP(1)
          "String: " LC_String SKIP
          LC_PINS
     VIEW-AS ALERT-BOX.
  */
  IF LC_PINS <> ""
     THEN LC_PINS = SUBSTR(LC_PINS,3).

  ASSIGN P_PINList = LC_PINS.
RETURN "".

PROCEDURE Adjust_Token:
{lib\AdjToken.i}
END PROCEDURE.

/* eof util\GetDbles.p */
