/* =======================================================================
         FILE: util\Main.P
      PURPOSE: Main Startup Program. 
               - Invokes Menu.W.
==========================================================================*/

{incl\sysvar.i}          /* GLOBAL SYSTEM VARIABLES    */

DEF VAR             LC_WORK      AS CHAR         NO-UNDO.
DEF VAR             LC_MsgFile   AS CHAR         NO-UNDO.
DEF VAR             LL_WORK      AS LOG          NO-UNDO.
DEF VAR             LC_LOGDir    AS CHAR         NO-UNDO.
/* CHECK THAT THE IMS DATABASE IS RUNNING WITH ENABLED CRASH PROTECTION */
FIND FIRST _startup NO-LOCK NO-ERROR.
IF NOT AVAILABLE _startup THEN DO:
   MESSAGE "Startup Parameters Record was Not Found!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "QUIT".
END.
/* _Startup-CrashProt = 1   ENABLED */
IF _startup._Startup-CrashProt <> 1 THEN DO:
   MESSAGE "Database is Running with CRASH PROTECTION DISABLED!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "QUIT".
END.

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN RETURN "QUIT".

ASSIGN GC_Fiscal   = STRING(SYSENV.Fiscal_Year,"9999")
       GC_CoName   = SYSENV.Co_Name
       GC_License  = SYSENV.Liscence_No
       GC_CoDir    = SYSENV.Co_Dir
       GI_RUNNING  = 0
       GC_STACK    = "".

/* *** Function Keys Definition ************************** */
   ON SHIFT-INS PASTE.
   ON SHIFT-DEL CUT.
/* *** End of FUNCTION KEYS Definition ******************* */

LOGIN-LOOP:
DO TRANSACTION
   ON ERROR  UNDO LOGIN-LOOP, RETRY LOGIN-LOOP
   ON ENDKEY UNDO LOGIN-LOOP, RETRY LOGIN-LOOP:
   FIND USERS WHERE USERS.User_ID = GC_USERID 
              EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF AVAILABLE USERS THEN DO:
      ASSIGN GL_ADMIN     = (GC_UserID = "ADMIN")
             GI_UserLevel = (IF GL_Admin THEN 89 ELSE GI_UserLevel)
             GL_Develop   = (IF GL_Admin THEN no ELSE GL_Develop)
             GL_Admin     = GL_Admin OR GL_Develop
             LC_MsgFile   = "PROMSGS"
             LC_WORK      = (IF USERS.Logoff_Date = ? 
                                THEN ". (Previous Session: " + 
                                     STRING(USERS.Login_Date, "99/99/9999") +
                                     " " + USERS.Login_Time + " Abnormal Exit)" 
                                ELSE ".")
             USERS.Login_Date  = TODAY
             USERS.Login_Time  = STRING(Time,"HH:MM AM")
             USERS.Logoff_Date = ?
             USERS.Logoff_Time = "".
      FIND USERS WHERE USERS.User_ID = GC_USERID NO-LOCK NO-ERROR.
      CASE GC_Language:
           WHEN "0" THEN LC_MsgFile = "promsgs".        /* English */
           WHEN "1" THEN LC_MsgFile = "promsgs".        /* French  */
           WHEN "2" THEN LC_MsgFile = "promsgs".        /* Arabic  */
      END CASE.
      IF SEARCH(LC_MsgFile) <> ?
         THEN PROMSGS = LC_MsgFile.
      ELSE DO:
         MESSAGE "Cannot find " + LC_MsgFile SKIP(1)
                 "Check with System Administrator."
            VIEW-AS ALERT-BOX ERROR
           TITLE "Missing Progress Messages File".
         RETURN "QUIT".
      END.
   END.
   ELSE DO:
      IF LOCKED USERS THEN UNDO, RETRY LOGIN-LOOP.
      RETURN "QUIT".
   END.
END.

IF GL_DEVELOP THEN DO:
   ON F11 ANYWHERE RUN util\DQDebug.w.    /* DQ Debugging Utility  */
END.

ON F12 ANYWHERE RUN util\Support.w.       /* DQ Support Form  */

RUN lib\GetParam.p ("_SYSTEM.INI", "_LOG-FILES-DIR", OUTPUT LC_LOGDir).
IF RETURN-VALUE = "ERROR" THEN LC_LOGDIR = "".
ASSIGN GC_LogFile = LC_LOGDir + "\LOG\" + SUBSTR(GC_UserID,1,8) + ".LOG".
RUN SYSLOG IN DQ-LIB1 (">> Login Station: " + GC_Station + LC_WORK).
IF SEARCH(GC_LogFile) = ? THEN DO:
   MESSAGE "Log File Not Found - Cannot Proceed." SKIP(1)
           " Please, Inform System Administrator" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   IF NOT GL_Develop THEN RETURN "QUIT".
END.
LC_WORK = "".
IF GI_UserNo > 10 AND GC_UserDept = "99" THEN DO:
   ASSIGN GC_LogFile = LC_LOGDir + "\LOG\" + "IMS2.LOG".
   RUN SYSLOG IN DQ-LIB1 ("**** P4GL/MDBA Bypass - User# " + 
                          Trim(String(GI_UserNo,">>>>>9")) +
                          " - Unit: " + GC_UserDept +
                          " from St# " + GC_Station + LC_WORK).
   /* Confuse User */
   MESSAGE "User ID and Password do not Match!" SKIP(1)
      VIEW-AS ALERT-BOX ERROR.
   RETURN "QUIT".
END.

RUN util\Menu.w.

LOGOFF-LOOP:
DO TRANSACTION 
   ON ERROR  UNDO LOGOFF-LOOP, RETRY LOGOFF-LOOP
   ON ENDKEY UNDO LOGOFF-LOOP, RETRY LOGOFF-LOOP:

   FIND USERS WHERE USERS.User_ID = GC_USERID 
              EXCLUSIVE NO-WAIT NO-ERROR.
   IF AVAILABLE USERS THEN DO:
      RUN SYSLOG IN DQ-LIB1 ("<< Logged out - Session started on " +
                             STRING(USERS.Login_Date, "99/99/9999") + 
                             " at " + USERS.Login_Time).
      ASSIGN USERS.Logoff_Date    = TODAY
             USERS.Logoff_Time    = STRING(Time,"HH:MM:SS").
      FIND USERS WHERE USERS.User_ID = GC_USERID NO-LOCK NO-ERROR.
      /* Release Station Record */
      FIND STATIONS WHERE STATIONS.Stno = GC_Station EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE STATIONS THEN UNDO LOGOFF-LOOP, RETRY LOGOFF-LOOP.
      ASSIGN STATIONS.User_No    = 0
             STATIONS.LogoutDate = TODAY
             STATIONS.LogoutTime = USERS.Logoff_Time
             STATIONS.IsActive   = no.
      FIND STATIONS WHERE STATIONS.Stno = GC_Station NO-LOCK NO-WAIT NO-ERROR.
   END.
   ELSE DO:
      IF LOCKED USERS THEN UNDO LOGOFF-LOOP, RETRY LOGOFF-LOOP.
      RETURN "QUIT".
   END.
END.

/* eof util\Main.P */
