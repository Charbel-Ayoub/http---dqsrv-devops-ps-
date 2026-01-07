DEF INPUT PARAMETER pAction AS CHAR NO-UNDO.
DEF INPUT PARAMETER pSubject AS CHAR NO-UNDO.
DEF INPUT PARAMETER pMaturity AS DATE NO-UNDO.
DEF INPUT PARAMETER pcNotes AS CHAR NO-UNDO.
DEF INPUT PARAMETER plNotifyUsers AS LOG NO-UNDO.
DEF INPUT PARAMETER pcNotifyUsers AS CHAR NO-UNDO.
DEF INPUT PARAMETER plToRun AS LOG NO-UNDO.
DEF INPUT PARAMETER pcToTunTime AS CHAR NO-UNDO.
DEF INPUT PARAMETER pcParam AS CHAR NO-UNDO.
DEF INPUT PARAMETER plRecurring AS LOG NO-UNDO.
DEF INPUT PARAMETER pcRecurFrq AS CHAR NO-UNDO.
DEF INPUT PARAMETER piRecurUnits AS INT NO-UNDO.

{incl\sysvar.i}

DEF BUFFER B-SYSCAL FOR SYSCAL.
DEF VAR LI_CalSerNo AS INT NO-UNDO.

   ADD-BLOCK:
   DO TRANSACTION
      ON ERROR  UNDO ADD-BLOCK, RETURN "ERROR"
      ON ENDKEY UNDO ADD-BLOCK, RETURN "ERROR"
      ON QUIT   UNDO ADD-BLOCK, RETURN "ERROR"
      ON STOP   UNDO ADD-BLOCK, RETURN "ERROR":
      CREATE SYSCAL.
      ASSIGN SYSCAL.CalSerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station)).
      GET-CALSERNO:
      REPEAT:
         FIND LAST B-SYSCAL USE-INDEX SYSCAL NO-LOCK NO-ERROR.
         LI_CalSerNo = (IF NOT AVAILABLE B-SYSCAL THEN 1 ELSE B-SYSCAL.CalSerNo + 1).
         ASSIGN SYSCAL.CalSerNo = LI_CalSerNo NO-ERROR.
         IF NOT ERROR-STATUS:ERROR AND
            LI_CalSerNo > 0 THEN LEAVE GET-CALSERNO.
      END.
      ASSIGN SYSCAL.ActionType = pAction
             SYSCAL.RecStatus  = "0"
             SYSCAL.CreatedBy  = GI_UserNo
             SYSCAL.CreatedOn  = TODAY
             SYSCAL.LogEvent   = no
             SYSCAL.Maturity   = pMaturity
             SYSCAL.Product    = ""
             SYSCAL.Policy_No  = 0
             SYSCAL.MainSerNo  = 0
             SYSCAL.RecurFrq   = pcRecurFrq
             SYSCAL.Recurring  = plRecurring
             SYSCAL.RecurUnits = piRecurUnits
             SYSCAL.ToRun      = plToRun
             SYSCAL.ToRunTime  = pcToTunTime
             SYSCAL.RunProgram = pcNotes
             SYSCAL.PassParam  = pcParam
             SYSCAL.NotifyUsers = plNotifyUsers
             SYSCAL.UsersList  = pcNotifyUsers.
   END.
RETURN "".
