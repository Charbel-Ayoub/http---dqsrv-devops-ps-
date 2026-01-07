/*   File: insur\prod\DrgFeeStruct.P
  Purpose: Derogation Fees Structure
*/

DEF INPUT-OUTPUT PARAMETER PC_List     AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_PROD     LIKE ALPSTR.Product  NO-UNDO.
DEF INPUT        PARAMETER PI_str      LIKE ALPSTR.Str_no   NO-UNDO.
DEF INPUT        PARAMETER PC_TblValue AS CHAR NO-UNDO.
DEF INPUT        PARAMETER PC_ACTION   AS CHAR NO-UNDO.

DEF VAR LI_I    AS INT  NO-UNDO.
DEF VAR LC_WORK AS CHAR NO-UNDO.

    LC_WORK = (IF PC_ACTION = "U" THEN "EDIT" ELSE "VIEW").
    RUN insur\DrgFeeStruct.W (LC_Work,PC_TblValue, INPUT-OUTPUT PC_LIST).
    IF RETURN-VALUE <> "" THEN RETURN "ERROR".
RETURN "".

/* eof insur\prod\DrgFeeStruct.p */
