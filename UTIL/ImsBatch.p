/* =======================================================================
   FILE: util\ImsBatch.p
PURPOSE: INSURANCE MANAGEMENT SYSTEM 
         Batch Startup Program. 
==========================================================================*/

/* *** APPLICATION SYSTEM VARIABLES ****************** */
{incl\sysvar.i "NEW" "GLOBAL"}
{incl\InBatch.i yes}

DEF VAR LC_DBName  AS CHAR NO-UNDO.
DEF VAR LC_Connect AS CHAR NO-UNDO.
DEF VAR LC_Network AS CHAR NO-UNDO.
DEF VAR LC_Develop AS CHAR NO-UNDO.
DEF VAR LC_Param   AS CHAR NO-UNDO.
DEF VAR cLogMsg    AS CHAR NO-UNDO.
DEF VAR LC_Work    AS CHAR NO-UNDO.

ASSIGN LC_Param = IF SESSION:PARAMETER = "" 
                     THEN "ims2.ini" ELSE SESSION:PARAMETER.
       
/* *** PHYSICAL DATABASE NAME ************************ */

LOAD LC_Param BASE-KEY "INI".
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQDBName"
              VALUE   LC_DBName.
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQConnect"
              VALUE   LC_Connect.
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQNetwork"
              VALUE   LC_Network.
ASSIGN GL_Network = (LC_Network = "yes").
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQDevelop"
              VALUE   LC_Develop.

IF NOT CONNECTED("ims") THEN DO:
   /* MESSAGE "Parameter:" LC_Param SKIP
           "DB Name:" LC_DBName SKIP
           "Connect:" LC_Connect SKIP
           "Develop:" LC_Develop SKIP
           "Network:" LC_Network SKIP. */
   CONNECT VALUE(LC_DBName) VALUE(LC_Connect) -ld ims -U AppUser -P nopassword.
   ASSIGN SESSION:TIME-SOURCE = "ims".   /* Use DB Server Date & Time */
END.
RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.

ASSIGN SESSION:APPL-ALERT-BOXES = false
       SESSION:DATE-FORMAT = "dmy"
       SESSION:SYSTEM-ALERT-BOXES = false
       SESSION:TIME-SOURCE = "ims"
       GC_CoNo = "01"
       GC_UserID ="Batch"
       GL_Develop = no.
       
FIND USERS WHERE USERS.User_Id = "Batch" NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN DO:
   cLogMsg = "Batch User ID Not Found!".
   RUN DBSysLog IN DQ-LIB1 ("BATCH", "Login", 90, cLogMsg).
   QUIT.
END.
ASSIGN GC_LANGUAGE  = USERS.Language 
       GI_UserLevel = USERS.Level 
       GC_UserUnits = USERS.Units 
       GC_UserDept  = USERS.Unit_ID 
       GI_UserNo    = USERS.User_No. 

RUN lib\GetParam.p ("_SYSTEM.INI", "_BATCH-STNO", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN DO:
   cLogMsg = "Batch Station Not Found!".
   RUN DBSysLog IN DQ-LIB1 ("BATCH", "Login", 90, cLogMsg).
   QUIT.
END.
ASSIGN GC_Station = LC_Work.

FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN DO:
   QUIT.
END.
ASSIGN GC_License = SYSENV.Liscence_No
       GI_CoPIN   = SYSENV.Co_PIN
       GC_DIR     = SESSION:TEMP-DIRECTORY
       GC_Fiscal   = STRING(SYSENV.Fiscal_Year,"9999")
       GC_CoName   = SYSENV.Co_Name
       GC_License  = SYSENV.Liscence_No
       GC_CoDir    = SYSENV.Co_Dir
       GI_RUNNING  = 0
       GC_STACK    = "".
RUN lib\GetParam.p ("_SYSTEM.INI", "_LOG-FILES-DIR", OUTPUT LC_Work).
IF RETURN-VALUE <> "" THEN LC_Work = "".
ASSIGN GC_LogFile = LC_Work + "\LOG\" + SUBSTR(GC_UserID,1,8) + ".LOG".
cLogMsg = ">> Batch Login Station: " + GC_Station.
RUN DBSysLog IN DQ-LIB1 ("BATCH", "Login", 1, cLogMsg).
RUN SYSLOG   IN DQ-LIB1 (cLogMsg).

RUN util\Batch.p.

cLogMsg = ">> Batch Logout Station: " + GC_Station.
RUN DBSysLog IN DQ-LIB1 ("BATCH", "Logout", 1, cLogMsg).
RUN SYSLOG   IN DQ-LIB1 (cLogMsg).

QUIT.


DELETE PROCEDURE DQ-LIB1.
DISCONNECT ims.
QUIT.

/* eof util\ImsBatch.p */
