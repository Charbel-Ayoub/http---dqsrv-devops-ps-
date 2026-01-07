/*   File: insur\group\CrInsurd.p
  Purpose: Create Group Insured */
DEF PARAMETER BUFFER GROUPS    FOR GROUPS.
DEF INPUT  PARAMETER PI_PIN    AS INT   NO-UNDO.
DEF INPUT  PARAMETER PI_CertNo AS INT   NO-UNDO.
DEF INPUT  PARAMETER PI_DepNo  AS INT   NO-UNDO.

DO TRANSACTION
   ON ENDKEY UNDO, RETURN "ERROR"
   ON ERROR  UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   CREATE INSURED.
   ASSIGN INSURED.Product   = "_GR"
          INSURED.Policy_No = GROUPS.Grp_SerNo
          INSURED.PIN       = PI_PIN
          INSURED.CertNo    = PI_CertNo
          INSURED.Dep_no    = PI_DepNo
          INSURED.InsStatus = "1".                /* Covered */
END.
RETURN "".
/* eof insur\group\CRInsurd.p */
