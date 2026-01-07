/*   File: insur\SelCol.i
  Purpose: Change Collector/Dispatcher
  Used in: insur\UnpAgt.w and insur\UnpPol.w
*/
DEF VAR cHeader    AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   ASSIGN LL_Work = no
          LC_Work = "3"
          cHeader = (IF SUBSTR(UNPAID.CollectorCode,1,1) = "_" THEN "Dispatcher" ELSE "Collector").
   RUN util\InpRadio.w("23", 
                       "Changing " + cHeader + " on Premium Record...",
                       "Set Agent " + UNPAID.Agt_Code + " as " + cHeader + ", Select a New " + cHeader + ", Do Nothing - I Have Changed my Mind|1,2,3",
                       (IF cHeader = "Collector" 
                           THEN "Current Collector is: " + LC_ColName:SCREEN-VALUE
                           ELSE "ATTENTION! Premium is Collected by " + LC_CollectorName:SCREEN-VALUE + " and Documents are Dispatched by: " + LC_ColName:SCREEN-VALUE),
                       INPUT-OUTPUT LC_Work,
                       INPUT-OUTPUT LL_Work).
   IF LL_Work OR LC_Work = "3" THEN RETURN "ERROR".
   IF LC_Work = "1" THEN DO:
      ASSIGN LC_NewColCode = "%" + UNPAID.Agt_Code
             LC_Work = LC_AgtName.
   END.
   ELSE DO:
      LC_Work = "".
      RUN help/col_code.w(True, INPUT-OUTPUT LC_Work).
      IF LC_Work <> "" AND
         LC_Work <> ? AND
         LC_Work <> UNPAID.Col_Code THEN DO:
         ASSIGN LC_NewColCode = ENTRY(1,LC_Work).
         RUN lib\GetColct.p (LC_NewColCode, no, OUTPUT LC_Work).
         IF RETURN-VALUE <> "" THEN RETURN "ERROR".
      END.
      ELSE DO:
         RETURN "ERROR".
      END.
   END.
   LL_Work = no.
   MESSAGE "You are Changing the Premium Collector" SKIP(1)
           "From:" UNPAID.Col_Code " - " LC_ColName:SCREEN-VALUE SKIP
           "  To:" LC_NewColCode " - " LC_Work SKIP(1)
           "Would you like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Changing Premium " + cHeader
    UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR".
   RUN ChangeCollector.
END.
RETURN "".
