/* =======================================================================
      FILE: lib\GetUserID.p
   PURPOSE: Get User ID from User No.
    AUTHOR: N. Salloum
==========================================================================*/
DEF INPUT  PARAMETER P_UserNo     LIKE USERS.User_No NO-UNDO.
DEF OUTPUT PARAMETER P_UserID     LIKE USERS.User_ID NO-UNDO.

DEF SHARED VAR DQ-LIB1 AS HANDLE NO-UNDO.
DEF        VAR LC_WORK AS CHAR   NO-UNDO.

FIND USERS WHERE USERS.User_No = P_UserNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE USERS
   THEN P_UserID = "NotFound".
   ELSE P_UserID = USERS.User_ID.
   
RETURN "".

/* EOF lib\GetUserID.p */
