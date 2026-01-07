DEF VAR lc_Names  AS CHAR NO-UNDO.
DEF VAR lc_Words  AS CHAR NO-UNDO.
DEF VAR lc_work   AS CHAR NO-UNDO.
DEF VAR lc_work1  AS CHAR NO-UNDO.
DEF VAR lc_IDCard AS CHAR NO-UNDO.
DEF VAR i         AS INT  NO-UNDO.

/*DO WITH FRAME MAIN-FRAME:   */
for each persons: 
   IF PERSONS.Status_Code = "7" then next.
   IF PERSONS.Gender = "M" OR
      PERSONS.Gender = "F" THEN DO:
      ASSIGN LC_Words = ""
             LC_Work  = "".
      RUN lib\adjtoken.p (PERSONS.FirstName, INPUT-OUTPUT LC_WORK).
      DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
         ASSIGN LC_Words = LC_Words + " %1" + ENTRY(i, LC_WORK," ").
      END.
      IF TRIM(PERSONS.Father) = ""
         THEN ASSIGN LC_Words = LC_Words + " %2_".
         ELSE DO:
                 RUN lib\adjtoken.p (PERSONS.Father, INPUT-OUTPUT LC_WORK).
                 DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
                    ASSIGN LC_Words = LC_Words + " %2" + ENTRY(i, LC_WORK," ").
                 END.
              END.
      RUN lib\adjtoken.p (PERSONS.Family, INPUT-OUTPUT LC_WORK).
      DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
         ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
      END.
      IF TRIM(PERSONS.Maiden) <> "" THEN DO:
         RUN lib\adjtoken.p (PERSONS.Maiden, INPUT-OUTPUT LC_WORK).
         DO i = 1 TO NUM-ENTRIES(LC_WORK, " "):
            ASSIGN LC_Words = LC_Words + " %3" + ENTRY(i, LC_WORK," ").
         END.
      END.                                                            
      IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
         RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
         ASSIGN LC_Words = LC_Words + " %I" + PERSONS.ID_Type + "%" + LC_IDCard.
      END.
      ASSIGN LC_Words = LC_Words +
             " %D" + (IF Persons.DOB_Day > 0 THEN string(PERSONS.DOB_Day, "99") ELSE "_") +
             " %M" + (IF Persons.DOB_Month > 0 THEN string(PERSONS.DOB_Month, "99") ELSE "_") +
             " %Y" + (IF Persons.DOB_Year > 0 THEN string(PERSONS.DOB_Year, "9999") ELSE "_").
      IF TRIM(PERSONS.BA_Code) <> "" THEN
         ASSIGN lc_Words = lc_Words + " %A" + PERSONS.BA_Code.
      IF PERSONS.Prof_Code > 0 THEN
         ASSIGN lc_Words = lc_Words + 
                           " %P" + trim(string(PERSONS.Prof_Code, ">>>>>9")).
   END.
   ELSE DO:                     
         ASSIGN LC_Words = ""
                LC_Work  = ""
                LC_Names = PERSONS.FirstName + " " + PERSONS.Maiden.
         RUN lib\adjtoken.p (LC_Names, INPUT-OUTPUT LC_WORK1).
         DO i = 1 TO NUM-ENTRIES(LC_WORK1, " "):
            LC_Work = "%1" + ENTRY(i, LC_WORK1, " ").
            IF LOOKUP(LC_Work, LC_Words) = 0 THEN         /* Consider Token Once */
               ASSIGN LC_Words = LC_Words + " " + LC_Work.
         END. 
         IF TRIM(PERSONS.ID_Card) <> "" THEN DO:
            RUN lib\AdjIDCrd.p (PERSONS.ID_Card, INPUT-OUTPUT LC_IDCard).
            ASSIGN LC_Words = LC_Words + " %IR%" + LC_IDCard.
         END.
          IF TRIM(PERSONS.BA_Code) <> "" THEN
             ASSIGN LC_Words = LC_Words + " %A" + PERSONS.BA_Code.
   END.
           
   ASSIGN LC_Words = LC_Words + " $" + PERSONS.Gender.
      
   IF PERSONS.Status_Code = "8"           /* Black-listed */
      THEN ASSIGN LC_Words = LC_Words + " #B".
      
   IF CAN-FIND(FIRST AGENTS WHERE AGENTS.PIN = PERSONS.PIN) 
      THEN ASSIGN LC_Words = LC_Words + " #A".
      
   IF CAN-FIND(FIRST HOSPITAL WHERE HOSPITAL.PIN = PERSONS.PIN) OR
      PERSONS.Gender = "O" AND PERSONS.BA_Code = "HMC"
      THEN ASSIGN LC_Words = LC_Words + " #H".

   /* Profession Codes under Category 245 (245000 - 245999) 
        are reserved for Medical Doctors */
   
   IF CAN-FIND(FIRST DOCTORS WHERE DOCTORS.PIN = PERSONS.PIN) OR
      (PERSONS.Gender = "M" OR PERSONS.Gender = "F") AND 
      (PERSONS.Prof_Code >= 245000 AND PERSONS.Prof_Code <= 245999)
      THEN ASSIGN LC_Words = LC_Words + " #D".
            
   ASSIGN PERSONS.Word_index = lc_Words.  
END.
/*END.*/

