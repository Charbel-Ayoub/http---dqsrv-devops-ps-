/*   File: util\UpdUser.p
  Purpose: Update User Name in PROGRESS DB
*/
{incl\sysvar.i}
DEF PARAMETER BUFFER USERS FOR USERS.
   FIND _USER WHERE _USER._USERID = USERS.User_ID NO-LOCK NO-ERROR.
   IF AVAILABLE _USER AND
      _USER._USER-NAME = USERS.User_Name THEN RETURN "".
   FIND _USER WHERE _USER._USERID = USERS.User_ID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE _USER THEN DO:
      MESSAGE "User Record is Currentlly Not Available!" SKIP
              "       Please, Try Sometimes Later."
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   ASSIGN _USER._USER-NAME = USERS.User_Name NO-ERROR.
   IF ERROR-STATUS:ERROR THEN RETURN "ERROR".

RETURN "".
/* eof ustil\UpdUser.p */
