/*   File: insur\group\RelatPIN.p
  Purpose: Relate 2 Group PINS with a Relation */

DEF INPUT PARAMETER PI_PIN      AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_Parent   AS INT   NO-UNDO.
DEF INPUT PARAMETER PC_Relation AS CHAR  NO-UNDO.
DEF INPUT PARAMETER PI_CertNo   AS INT   NO-UNDO.
DEF INPUT PARAMETER PI_DepNo    AS INT   NO-UNDO.

DEF VAR LC_Notes                AS CHAR  NO-UNDO.
DEF VAR LI_Work                 AS INT   NO-UNDO.

DO TRANSACTION
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   
   ASSIGN LI_Work = INTEGER(PC_Relation).
   /* MSMADED       DESCRIPTION     RELATIONS   DESCRIPTION
      -------       -----------     ---------   -----------
         1          Spouse              S       Spouse
         2          Child               C       Child
         3          Parent              P       Parent
         4          Other               F       Family Member
         5          Employee            E       Employee
   */
   
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_PIN
                    AND RELATIONS.To_PIN = PI_Parent NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN      = PI_PIN
             RELATIONS.To_PIN   = PI_Parent
             RELATIONS.Relation = ENTRY(LI_Work, "S,C,P,F,E")
             LC_Notes           = "Cert# " + TRIM(STRING(PI_CertNo,">>>>>9")) + 
                                  " - Dep# "  + TRIM(STRING(PI_DepNo,">9"))
             RELATIONS.Notes    = LC_Notes.
   END. 
   FIND RELATIONS WHERE RELATIONS.PIN    = PI_Parent
                    AND RELATIONS.To_PIN = PI_PIN NO-LOCK NO-ERROR.
   IF NOT AVAILABLE RELATIONS THEN DO:
      CREATE RELATIONS.
      ASSIGN RELATIONS.PIN      = PI_Parent
             RELATIONS.To_PIN   = PI_PIN
             RELATIONS.Relation = ENTRY(LI_Work, "S,P,C,F,E")
             LC_Notes           = "Cert# " + TRIM(STRING(PI_CertNo,">>>>>9")) + 
                                  " - Dep# "  + TRIM(STRING(PI_DepNo,">9"))
             RELATIONS.Notes    = LC_Notes.
   END.
END.
RETURN "".
/* eof insur\group\RelatPIN.p */
