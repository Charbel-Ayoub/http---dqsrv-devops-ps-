/*   File: util\CalDone.p
  Purpose: Flag a Given Recurring Calendar Entry as Done and,
            - Log it to DBSysLog (if required),
            - Notify Listes Users (if required),
            - Recur it (if Applicable).
*/
DEF PARAMETER BUFFER SYSCAL FOR SYSCAL.

{incl\sysvar.i}

DEF VAR dDate AS DATE NO-UNDO.
DEF VAR iMonths AS INT NO-UNDO.
DEF VAR cMessage AS CHAR NO-UNDO.

DEF BUFFER B-SYSCAL FOR SYSCAL.
DEF BUFFER C-SYSCAL FOR SYSCAL.
DEF VAR LI_CalSerNo AS INT NO-UNDO.

   ADD-BLOCK:
   DO TRANSACTION
      ON ERROR  UNDO ADD-BLOCK, RETURN "ERROR"
      ON ENDKEY UNDO ADD-BLOCK, RETURN "ERROR"
      ON QUIT   UNDO ADD-BLOCK, RETURN "ERROR"
      ON STOP   UNDO ADD-BLOCK, RETURN "ERROR":
      FIND CURRENT SYSCAL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE SYSCAL THEN DO:
         IF LOCKED SYSCAL THEN RETURN "REC-LOCKED".
            ELSE RETURN "REC-NOT-FOUND".
      END.
      ASSIGN SYSCAL.RecStatus  = "1".
      IF SYSCAL.Recurring AND 
         SYSCAL.MainSerNo = 0 THEN
         SYSCAL.MainSerNo = SYSCAL.CalSerNo.

      IF SYSCAL.LogEvent THEN DO:
         cMessage = "Calendar Entry# " + TRIM(STRING(SYSCAL.CalSerNo)) +
                    " " + SYSCAL.CalSubject + ", Dated: " + STRING(SYSCAL.Maturity,"99/99/9999") +
                    " was DONE.".
         IF SYSCAL.Recurring THEN DO:
            cMessage = cMessage + chr(10) +
                       " - Reccuring Every " + TRIM(STRING(SYSCAL.RecurUnits)) +
                       " " + SYSCAL.RecurFrq.
         END.
         IF SYSCAL.NotifyUsers THEN DO:
            cMessage = cMessage + chr(10) +
                       " - Notified Users: " + REPLACE(SYSCAL.UsersList,",", " + ").
         END.
         RUN DBSysLog IN DQ-LIB1 ("SysCal", "CalAction", 5, cMessage).
      END.
      
      /* Notify Users */
      IF SYSCAL.NotifyUsers THEN DO:
         RUN NotifyUsers.
      END.
      IF NOT SYSCAL.Recurring THEN RETURN "".
      
      /* Create Recurring Entry */
      CREATE C-SYSCAL.
      ASSIGN C-SYSCAL.CalSerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).
      GET-CALSERNO:
      REPEAT:
         FIND LAST B-SYSCAL USE-INDEX SYSCAL NO-LOCK NO-ERROR.
         LI_CalSerNo = (IF NOT AVAILABLE B-SYSCAL THEN 1 ELSE B-SYSCAL.CalSerNo + 1).
         ASSIGN C-SYSCAL.CalSerNo = LI_CalSerNo NO-ERROR.
         IF NOT ERROR-STATUS:ERROR AND
            LI_CalSerNo > 0 THEN LEAVE GET-CALSERNO.
      END.
      BUFFER-COPY   SYSCAL
               TO C-SYSCAL
           ASSIGN C-SYSCAL.CalSerNo  = LI_CalSerNo
                  C-SYSCAL.MainSerNo = (IF SYSCAL.MainSerNo = 0
                                           THEN SYSCAL.CalSerNo
                                           ELSE SYSCAL.MainSerNo)
                  C-SYSCAL.RecStatus  = "0"
                  C-SYSCAL.CreatedOn  = TODAY
                  C-SYSCAL.CreatedBy  = GI_UserNo.
      /* Read Main Entry */
      FIND B-SYSCAL WHERE B-SYSCAL.CalSerNo = C-SYSCAL.MainSerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE B-SYSCAL THEN RETURN "MAIN-NOT-FOUND".

      ASSIGN C-SYSCAL.CalSubject = "*Recurred* " + B-SYSCAL.CalSubject.

      CASE SYSCAL.RecurFrq:
           WHEN "D" THEN DO:
                C-SYSCAL.Maturity = C-SYSCAL.Maturity + C-SYSCAL.RecurUnits.
            END.
           WHEN "W" THEN DO:
                C-SYSCAL.Maturity = C-SYSCAL.Maturity + (C-SYSCAL.RecurUnits * 7).
            END.
           WHEN "M" THEN DO:
                dDate = C-SYSCAL.Maturity.
                RUN lib\AddMth.p (INPUT-OUTPUT dDate, C-SYSCAL.RecurUnits).
                ASSIGN C-SYSCAL.Maturity = dDate.
            END.
           WHEN "Y" THEN DO:
                ASSIGN dDate = C-SYSCAL.Maturity
                       iMonths = C-SYSCAL.RecurUnits * 12.
                RUN lib\AddMth.p (INPUT-OUTPUT dDate, iMonths).
                ASSIGN C-SYSCAL.Maturity = dDate.
            END.
      END CASE.
      /* If Day has changed since Original Record, then try to reset it
         if possible */
      IF SYSCAL.RecurFrq = "M" OR
         SYSCAL.RecurFrq = "Y" THEN DO:
         IF DAY(B-SYSCAL.Maturity) <> DAY(C-SYSCAL.Maturity) THEN DO:
            dDate = DATE(MONTH(C-SYSCAL.Maturity),
                         DAY  (B-SYSCAL.Maturity),
                         YEAR (C-SYSCAL.Maturity)) NO-ERROR.
            IF NOT ERROR-STATUS:ERROR THEN DO:
               ASSIGN C-SYSCAL.Maturity = dDate.
            END.
         END.
      END.
   END.
RETURN "".

PROCEDURE NotifyUsers:
DEF VAR nUsers AS INT NO-UNDO.
DEF VAR cUserID AS CHAR NO-UNDO.
DEF VAR cMsg AS CHAR NO-UNDO.
DEF VAR i AS INT NO-UNDO.

ASSIGN nUsers = NUM-ENTRIES(SYSCAL.UsersList).
DO i = 1 TO nUsers:
   ASSIGN cUserID = ENTRY(i, SYSCAL.UsersList)
          cMsg = SYSCAL.CalSubject + " was Done on: " +
                     STRING(SYSCAL.Maturity,"99/99/9999").
   /* RUN MailUser (cUserID, cMsg). */
   /* MESSAGE "Sending Mail to:" cUserID SKIP(1)
           "Message:" cMsg SKIP(1). */
END.
RETURN "".
END PROCEDURE.
