/*   File: root\UpdateIDCard.p
  Purpose: Update Person's PERFORID Record for Either his
           1- Citizenship Card (Type #1) or
           2- Work Permit no (Type #2)
*/       

DEF INPUT PARAMETER PI_PIN LIKE PERSONS.PIN NO-UNDO.
DEF INPUT PARAMETER PC_Nationality LIKE PERSONS.Nationality NO-UNDO.
DEF INPUT PARAMETER PC_IDCard LIKE PERSONS.ID_Card NO-UNDO.

{incl\sysvar.i}

DEF VAR iCitizenPIN LIKE PERSONS.PIN NO-UNDO.
DEF VAR iWorkPermitPIN LIKE PERSONS.PIN NO-UNDO.
DEF VAR iSourcePIN LIKE PERSONS.PIN NO-UNDO.
DEF VAR cHostCountry AS CHAR NO-UNDO.
DEF VAR cMsg AS CHAR NO-UNDO.

RUN lib\SysParam.p ("_SYSTEM.INI", "_INSTALLED-IN", OUTPUT cHostCountry).
cMsg = "".
RUN lib\SysParam.p ("_SYSTEM.INI", "_CITIZEN-PIN", OUTPUT cMsg).
IF RETURN-VALUE = "" AND
   cMsg <> "" THEN DO:
   iCitizenPIN = INTEGER(cMsg) NO-ERROR.
   FIND PERSONS WHERE PERSONS.PIN = iCitizenPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN iCitizenPIN = 0.
END.
cMsg = "".
RUN lib\SysParam.p ("_SYSTEM.INI", "_WORKPERMIT-PIN", OUTPUT cMsg).
IF RETURN-VALUE = "" AND
   cMsg <> "" THEN DO:
   iWorkPermitPIN = INTEGER(cMsg) NO-ERROR.
   FIND PERSONS WHERE PERSONS.PIN = iWorkPermitPIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN iWorkPermitPIN = 0.
END.

UPDATE-BLOCK:
DO ON ERROR UNDO UPDATE-BLOCK, RETURN "ERROR"
   ON QUIT  UNDO UPDATE-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO UPDATE-BLOCK, RETURN "ERROR"
   ON STOP UNDO UPDATE-BLOCK, RETURN "ERROR":
   FIND PERSONS WHERE PERSONS.PIN = PI_PIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE PERSONS THEN DO:
      IF LOCKED PERSONS THEN DO:
         cMsg = "PIN: " + TRIM(STRING(PI_PIN)) + " WAS LOCKED - NOT UPDATED!".
         RUN DBSysLog IN DQ-LIB1 ("CFM","ID-CARD",20,cMsg).
         RETURN "ERROR".
      END.
   END.
   IF PC_Nationality <> PERSONS.Nationality THEN DO:
      IF PERSONS.Nationality = "" THEN DO:
         PERSONS.Nationality = PC_Nationality.
      END.
      ELSE DO:
         IF PERSONS.Nationality2 = "" THEN DO:
            PERSONS.Nationality2 = PC_Nationality.
         END.
         ELSE DO:
            IF PERSONS.Nationality2 <> PC_Nationality THEN DO:
               cMsg = "PIN: " + TRIM(STRING(PI_PIN)) + " Already Have 2 Nationalities: " + PERSONS.Nationality +
                      " and " + PERSONS.Nationality2 + ", New Nationality: " +
                      PC_Nationality + " was Not UPDATED on Person Record.".
               RUN DBSysLog IN DQ-LIB1 ("CFM","ID-CARD",20,cMsg).
            END.
         END.
      END.
      IF PERSONS.ID_Card = "" THEN DO:
         IF PC_Nationality <> cHostCountry THEN DO:
            ASSIGN PERSONS.ID_Type = "2"
                   PERSONS.ID_Card = TRIM(PC_IDCard)
                   iSourcePIN = iCitizenPIN.
         END.
         ELSE DO:
            ASSIGN PERSONS.ID_Type = "1"
                   PERSONS.ID_Card = TRIM(PC_IDCard)
                   iSourcePIN = iWorkPermitPIN.
         END.
       END.
       ELSE DO:
           cMsg = "PIN: " + TRIM(STRING(PI_PIN)) + "Already Have an ID Card - " +
                  "Card-Type: " + PERSONS.ID_Type + " Card ID: " + PERSONS.ID_Card + 
                  "Could Not Update New " + 
                  (IF PC_Nationality <> cHostCountry THEN "Work Permit# " ELSE "Citizenship# ") +
                  PC_IDCard.
           RUN DBSysLog IN DQ-LIB1 ("CFM","ID-CARD",20,cMsg).
       END.
       IF iSourcePIN > 0 THEN DO:
          FIND FIRST PERFORID WHERE PERFORID.PIN = PI_PIN
                                AND PERFORID.SourcePIN = iSourcePIN EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE PERFORID THEN DO:
             IF LOCKED PERFORID THEN DO:
                FIND FIRST PERFORID WHERE PERFORID.PIN = PI_PIN
                                AND PERFORID.SourcePIN = iSourcePIN NO-LOCK NO-ERROR.
                IF AVAILABLE PERFORID THEN DO:
                   IF PERFORID.PersonID <> PC_IDCard THEN DO:
                      cMsg = "Could Not Update Relation with Source PIN: " +
                             TRIM(STRING(iSourcePIN)) + "To Replace ID Card: " + 
                             PERFORID.PersonID + " by: " + PC_IDCard + " - REASON: Record was LOCKED".
                      RUN DBSysLog IN DQ-LIB1 ("CFM","ID-CARD",20,cMsg).
                   END.
                END.
             END.
             ELSE DO:
                CREATE PERFORID.
                ASSIGN PERFORID.SourcePIN = iSourcePIN
                       PERFORID.PIN = PI_PIN
                       PERFORID.PersonID = TRIM(PC_IDCard).
             END.
          END.
          ELSE DO:
             IF PERFORID.PersonID <> PC_IDCard THEN DO:
                ASSIGN cMsg = "Old ID Card: " + PERFORID.PersonID + " for Source PIN: " +
                               TRIM(STRING(iSourcePIN)) + " was REPLACED by: " + 
                               PC_IDCard
                       PERFORID.PersonID = TRIM(PC_IDCard).
                RUN DBSysLog IN DQ-LIB1 ("CFM","ID-CARD",20,cMsg).
             END.
          END.
       END.
   END.
END.

