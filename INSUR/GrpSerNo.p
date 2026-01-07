/* ----------------------------------------------------------
     File: insur\GrpSerNo.p
  Purpose: Get Group Insurance SerNo based on POLCOM.Pol_SerNo
  -----------------------------------------------------------*/

DEF INPUT  PARAMETER PI_PolSerNo    AS INT   NO-UNDO.
DEF OUTPUT PARAMETER PI_GrpSerNo    AS DEC   NO-UNDO.

FIND FIRST GRPBNF WHERE GRPBNF.Pol_SerNo = PI_PolSerNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPBNF THEN RETURN "ERROR".
FIND FIRST GRPPOL WHERE GRPPOL.Grp_Serial = GRPBNF.Grp_Serial NO-LOCK NO-ERROR.
  IF NOT AVAILABLE GRPPOL THEN RETURN "ERROR".
ASSIGN PI_GrpSerNo = GRPPOL.Grp_SerNo.

RETURN "".

/* eof insur\GrpSerNo.p */
