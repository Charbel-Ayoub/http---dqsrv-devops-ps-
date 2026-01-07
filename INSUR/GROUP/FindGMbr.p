DEF INPUT   PARAMETER P_Gender   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_First    AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Father   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Family   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Maiden   AS CHAR NO-UNDO.
DEF INPUT   PARAMETER P_Day      AS INT  NO-UNDO.
DEF INPUT   PARAMETER P_Month    AS INT  NO-UNDO.
DEF INPUT   PARAMETER P_Year     AS INT  NO-UNDO.
DEF OUTPUT  PARAMETER P_PINList  AS CHAR NO-UNDO.


DEF SHARED VAR GC_Dir AS CHAR NO-UNDO.
DEF VAR LC_String     AS CHAR NO-UNDO.
DEF VAR LC_PINS       AS CHAR NO-UNDO.
DEF VAR LC_PIN        AS CHAR NO-UNDO.
DEF VAR LI_PIN        AS INT  NO-UNDO.
DEF VAR LC_Result     AS CHAR NO-UNDO.
DEF VAR LC_DOBStr     AS CHAR NO-UNDO.
DEF VAR LC_Criteria   AS CHAR NO-UNDO.
DEF VAR LI_Nbr        AS INT  NO-UNDO.
DEF VAR LL_Debug      AS LOG  NO-UNDO.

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
         LC_DOBStr  = "".  
  IF INDEX("MF", P_Gender) > 0 THEN DO:

     RUN Adjust_Token (P_Family, " %3", OUTPUT LC_Result).
     IF LC_Result <> "" THEN DO:
        Assign LC_String = LC_String + " ( " + LC_Result.
        /* MESSAGE "F:" LC_String. */
        RUN Adjust_Token (P_Maiden, " %3", OUTPUT LC_Result).
        IF LC_Result <> ""
           THEN Assign LC_String = LC_String + " ^( " + LC_Result + " ) ".
        Assign LC_String = LC_String + ") ".
        /* MESSAGE "M:" LC_String. */
     END.

     IF TRIM(P_First) <> "" THEN DO:
        RUN Adjust_Token (P_First, " %1", OUTPUT LC_Result).
        IF LC_Result <> "" THEN DO:
           Assign LC_String = LC_String + " ( " + LC_Result + " ) ".
           /* MESSAGE "1:" LC_String. */
           /*
           IF P_Father <> "" THEN DO:
              RUN Adjust_Token (P_Father, " %2", OUTPUT LC_Result).
              IF LC_Result <> ""
                 THEN Assign LC_String = LC_String + " (" + LC_Result + " ^ %2_) ".
              /* MESSAGE "AF:" LC_String SKIP
                      "F:" LC_Result. */
           END.
           */
        END.
     END.   
     ASSIGN LC_String = LC_String + " " + LC_Criteria.
     /* MESSAGE "R:" LC_String. */
     /* Ignore DOB
     IF P_Year > 0 THEN DO:
        LC_String = LC_String + " (%Y" + string(P_Year, "9999") + " ^%Y_)".
     END.*/
     /*
     IF P_Year > 0 THEN DO:
        LC_DOBStr = LC_DOBStr + " (%Y" + string(P_Year, "9999") + " ^%Y_)".
        /* IF P_Month > 0 THEN DO:
           LC_DOBStr = LC_DOBStr + " (%M" + string(P_Month, "99") + " ^%M_)".
           IF P_Day > 0 THEN 
              LC_DOBStr = LC_DOBStr + " (%D" + string(P_Day, "99") + " ^%D_)".
        END. */
        LC_String = LC_String + " " + LC_DOBStr.
     END.
     */
  END.
  ELSE DO:
     ASSIGN P_PINList = "ERROR".
     RETURN "ERROR".
  END.
  ASSIGN LC_PINS = ""
         LC_PIN  = ""
         LI_Nbr  = 0.
         LL_Debug = NO.
  IF SEARCH("c:\ims\ListFound.txt") <> ? THEN DO:
     LL_Debug = YES.
  END.
  IF LL_Debug THEN DO:
      OUTPUT TO VALUE(GC_Dir + "wordbug.prn") APPEND.
      DISPLAY LC_String AT 3 FORMAT "X(100)" 
         WITH FRAME XXX DOWN NO-LABELS STREAM-IO WIDTH 200.
  END.
  FOR EACH PERSONS WHERE Word_Index CONTAINS LC_String NO-LOCK:
      IF LL_Debug THEN DO:
          DISPLAY PERSONS.PIN AT 10
                  STRING(PERSONS.DOB_Day,">>") + "/" + STRING(PERSONS.DOB_Month,">>") + "/" +
                  STRING(PERSONS.DOB_Year,">>>>") FORMAT "X(10)"
                  PERSONS.FirstName + " " + 
                   (IF PERSONS.Father <> "" THEN (PERSONS.Father + " ") ELSE "") + 
                   PERSONS.Family +
                   (IF PERSONS.Maiden <> "" THEN (" (" + PERSONS.Maiden + ")") ELSE "") + 
                   "WX: " + Word_Index FORMAT "X(200)" 
             WITH FRAME XXX-1 DOWN NO-LABELS STREAM-IO WIDTH 320.
      END.
      ASSIGN LI_Nbr = LI_Nbr + 1 
             LC_PINS = LC_PINS + "," + TRIM(STRING(PERSONS.PIN, "->>>>>>>9")).
      IF LI_Nbr > 20 THEN LEAVE.
  END.
  IF LL_Debug THEN DO:
     OUTPUT CLOSE.
  END.
  /*
  MESSAGE "String: " LC_String SKIP
          LC_PINS
     VIEW-AS ALERT-BOX.
  */
  IF SUBSTR(LC_PINS,1,1) = ","
     THEN LC_PINS = SUBSTR(LC_PINS,2).

  ASSIGN P_PINList = LC_PINS.
RETURN "".

PROCEDURE Adjust_Token:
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
END PROCEDURE.
