/* =======================================================================
      FILE: lib\SysParam.p
   PURPOSE: Get System Parameter from CODES Table
            Same as lib\GetParam.p but w/o the ERROR Message in case the
            Parameter is not Found.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_Table LIKE CODES.Tbl_Name NO-UNDO.
DEF INPUT  PARAMETER P_Code  LIKE CODES.Code     NO-UNDO.
DEF OUTPUT PARAMETER P_RetVal  AS CHAR           NO-UNDO.

DEF        VAR LC_WORK AS CHAR   NO-UNDO.

FIND CODES WHERE CODES.Tbl_Name = P_Table
             AND CODES.Code = P_Code NO-LOCK NO-ERROR.
IF NOT AVAILABLE CODES THEN RETURN "ERROR".
  
ASSIGN P_RetVal = TRIM(ENTRY(2,CODES.Eng_Full, "=")).

RETURN "".

/* eof lib\SysParam.p */
