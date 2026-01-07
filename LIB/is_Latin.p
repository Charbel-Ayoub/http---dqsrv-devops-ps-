/* =======================================================================
      FILE: lib\Is_Latin.p
   PURPOSE: Check if the field is Latin
==========================================================================*/
DEF INPUT  PARAMETER P_ANAME       AS CHAR   NO-UNDO.
DEF OUTPUT PARAMETER PL_OK         AS LOG    NO-UNDO.

DEF VAR LC_NAME                   AS CHAR   NO-UNDO.
DEF VAR LC_FCHAR                  AS CHAR   NO-UNDO.
DEF VAR LI_32                     AS INT    NO-UNDO.
DEF VAR LI_126                    AS INT    NO-UNDO.
DEF VAR I                         AS INT    NO-UNDO.
DEF VAR LI_CHAR                   AS INT    NO-UNDO.

ASSIGN LC_NAME = TRIM(P_ANAME)
       LC_FCHAR = SUBSTR(LC_NAME,1,1)
       LI_CHAR = ASC(STRING(LC_FCHAR)).

ASSIGN LI_32 = 32
       LI_126 = 126.

IF (LI_CHAR >= LI_32 AND LI_CHAR <= LI_126) THEN ASSIGN PL_OK = YES.

RETURN "".
