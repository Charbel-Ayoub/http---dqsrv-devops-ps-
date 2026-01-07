/*    File: util\AutoBackup-AS.p
   Purpose: Backup Automation at BSF by generating a DOS Batch file and
            Running it.
 Procedure: 1) Check & Log List of Still Logged in users
            2) Perform Unconditional Shutdown of the DB
            3) Disable After-Imaging
            4) PROBKUP the DB
            5) PROREST DB with BlockByBlok Verification (-vf)
            6) COPY *.ai *.lg and *.lic files 
            7) ENABLE After-Imaging
            8) Restart DB
> dbman -host localhost -port 20931 -database aic -config defaultconfiguration -start
> wtbman -name AIC -start
> nsman -name NS1 -start
*/

{incl\sysvar.i "NEW" "GLOBAL"}
{TheCompanyName.i}
FUNCTION getDateTime RETURNS CHARACTER
      ( INPUT pd_date AS DATE, INPUT pi_time AS INT )  FORWARD.

&SCOPED-DEFINE CoDir            {&TheCompanyName}

/* *** DB CONNECT VARIABLES *** */

DEF VAR LC_DBName  AS CHAR NO-UNDO.
DEF VAR LC_Connect AS CHAR NO-UNDO.
DEF VAR LC_Network AS CHAR NO-UNDO.
DEF VAR LC_Develop AS CHAR NO-UNDO.
DEF VAR LC_Param   AS CHAR NO-UNDO.
DEF VAR cPwd AS CHAR NO-UNDO.

/* *** BACKUP PROCEDURE VARIABLES *** */
DEF VAR cAdminDBName  AS CHAR NO-UNDO.
DEF VAR LL_DBRunning  AS LOG  NO-UNDO.
DEF VAR cDLCPath      AS CHAR NO-UNDO.
DEF VAR cHostName     AS CHAR NO-UNDO.
DEF VAR cLOGDir       AS CHAR NO-UNDO.
DEF VAR cLOGFile      AS CHAR NO-UNDO.
DEF VAR cMailFile     AS CHAR NO-UNDO.
DEF VAR cDBPath       AS CHAR NO-UNDO.
DEF VAR cDBName       AS CHAR NO-UNDO.
DEF VAR cDatabase     AS CHAR NO-UNDO.
DEF VAR cBackupMode   AS CHAR NO-UNDO.
DEF VAR cBakPath      AS CHAR NO-UNDO.
DEF VAR cBakFile      AS CHAR NO-UNDO.
DEF VAR cAIPath       AS CHAR NO-UNDO.
DEF VAR cAIFile       AS CHAR NO-UNDO.
DEF VAR cAIBackupPath AS CHAR NO-UNDO.
DEF VAR cAIBackupFile AS CHAR NO-UNDO.
DEF VAR cLGBackupFile AS CHAR NO-UNDO.
DEF VAR cLICBackupFile AS CHAR NO-UNDO.
DEF VAR cAIBackupFileName AS CHAR NO-UNDO.

DEF VAR cLGBackupFileName AS CHAR NO-UNDO.
DEF VAR cLICBackupFileName AS CHAR NO-UNDO.
DEF VAR cScriptDrive  AS CHAR NO-UNDO.
DEF VAR cScriptPath   AS CHAR NO-UNDO.
DEF VAR cScriptFile   AS CHAR NO-UNDO.
DEF VAR cMailScript   AS CHAR NO-UNDO.
DEF VAR cCopyToDir    AS CHAR NO-UNDO.
DEF VAR cSaveEOMBackup AS CHAR NO-UNDO.
DEF VAR cEOMBackupFile AS CHAR NO-UNDO.
DEF VAR cSaveEOWeekDay AS CHAR NO-UNDO.
DEF VAR cEOWBackupFile AS CHAR NO-UNDO.
DEF VAR cRetainNBofDays AS CHAR NO-UNDO.

DEFINE VARIABLE LI_NB-WBroker AS INTEGER    NO-UNDO.
DEFINE VARIABLE LC_WorkBroker AS CHARACTER  NO-UNDO.

DEF VAR i AS INT NO-UNDO.
DEF VAR iRetain AS INT NO-UNDO.
DEF VAR cDate        AS CHAR NO-UNDO.
DEF VAR dEOMDate AS DATE NO-UNDO.
DEF VAR iWOY AS INT NO-UNDO.
DEF VAR cOSCommand   AS CHAR NO-UNDO.
DEF VAR iChar        AS INT  NO-UNDO.
DEF VAR cToLog       AS CHAR NO-UNDO.
DEF VAR cRedundancy  AS CHAR NO-UNDO.
DEF VAR cRunScript AS CHAR INIT "NO" NO-UNDO.
DEF VAR cRunAI AS CHAR INIT "NO" NO-UNDO.
DEF VAR LL_RunAfterImage AS LOG NO-UNDO.
DEF VAR cBIGrow AS CHAR INIT "0" NO-UNDO.
DEF VAR cPort AS CHAR INIT "20933" NO-UNDO.
DEF VAR cConfigName AS CHAR INIT "defaultconfiguration" NO-UNDO.
DEF VAR cVerifyLog AS CHAR NO-UNDO.

DEF VAR cWSBroker AS CHAR NO-UNDO.
DEF VAR cASBroker AS CHAR NO-UNDO.
DEF VAR cmdASBMAN AS CHAR NO-UNDO.
DEF VAR cmdWTBMAN AS CHAR NO-UNDO.
DEF VAR cmdDBMAN AS CHAR NO-UNDO.
DEF VAR cmdPROUTIL AS CHAR NO-UNDO.
DEF VAR cmdRFUTIL AS CHAR NO-UNDO.
DEF VAR cmdPROBKUP AS CHAR NO-UNDO.
DEF VAR cmdPROREST AS CHAR NO-UNDO.
DEF VAR cmdProWin32 AS CHAR NO-UNDO.
DEF VAR cmdPROSHUT AS CHAR NO-UNDO.

DEF VAR cmailProgram AS CHAR NO-UNDO.
DEF VAR cmailServer AS CHAR NO-UNDO.
DEF VAR cmailFrom AS CHAR NO-UNDO.
DEF VAR cmailTo AS CHAR NO-UNDO.
DEF VAR cmailCC AS CHAR NO-UNDO.
DEF VAR cmailuser AS CHAR NO-UNDO.
DEF VAR cmailpwd AS CHAR NO-UNDO.
DEF VAR cmailCommand AS CHAR NO-UNDO.
DEF VAR cmailSubject AS CHAR NO-UNDO.
DEF VAR cBatchCommand AS CHAR NO-UNDO.

DEF VAR cRunJobScheduler AS CHAR NO-UNDO.
DEF VAR cINIFile AS CHAR NO-UNDO.
DEF VAR cIMSProgDrive AS CHAR NO-UNDO.
DEF VAR cIMSProgDir AS CHAR NO-UNDO.
DEF VAR cWeekDays AS CHAR INIT "Sun,Mon,Tue,Wed,Thu,Fri,Sat" NO-UNDO.

DEF VAR lDebug AS LOG INIT NO NO-UNDO.  /* Set YES for Debug Mode */

DEFINE NEW SHARED TEMP-TABLE T-OffLine 
    FIELD T_Name  AS CHARACTER
    FIELD T_Date  AS DATE
    FIELD T_Time  AS INTEGER
    FIELD T_cTime AS CHARACTER
    FIELD T_Day   AS CHARACTER
    FIELD T_FileSize AS DECIMAL
    INDEX T_index IS PRIMARY T_Date T_Time .

DEFINE NEW SHARED TEMP-TABLE T-AllOLI 
    FIELD T_Name  AS CHARACTER
    FIELD T_Date  AS DATE
    FIELD T_Time  AS INTEGER
    FIELD T_cTime AS CHARACTER
    FIELD T_Day   AS CHARACTER
    FIELD T_FileSize AS DECIMAL
    INDEX T_index IS PRIMARY T_Date T_Time.

DEF STREAM B-STREAM.
DEF STREAM M-STREAM.
DEF STREAM I-STREAM.

IF lDebug THEN DO:
   LC_Param = "OfflineBackup-ADIR.INI".
   LOAD LC_Param DIR "util\Backup" BASE-KEY "INI".
END.
ELSE DO:
   ASSIGN LC_Param = (IF SESSION:PARAMETER = "" 
                         THEN ("BACKUP-" + "{&CoDir}" + ".INI") 
                         ELSE SESSION:PARAMETER).
   LOAD LC_Param DIR "util\Backup" BASE-KEY "INI".
END.
/*
MESSAGE "LC_Param:" LC_Param SKIP 
        "SESSION:PARAMETER:" SESSION:PARAMETER VIEW-AS ALERT-BOX INFORMATION.
*/

USE LC_Param.

GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY    "DBAdminName"
              VALUE   cAdminDBName.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "DBName"
              VALUE   LC_DBName.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "ConnectParam"
              VALUE   LC_Connect.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "DQRunScript"
              VALUE   cRunScript.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "DLCPath"
              VALUE   cDLCPath.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "Hostname"
              VALUE   cHostName.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "BackupMode"
              VALUE   cBackupMode.

GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "ScriptDrive"
              VALUE   cScriptDrive.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "ScriptPath"
              VALUE   cScriptPath.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "BackupPath"
              VALUE   cBakPath.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "AIBackupPath"
              VALUE   cAIBackupPath.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "LogPath"
              VALUE   cLOGDir.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "Redundancy"
              VALUE   cRedundancy.

GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "DBPath"
              VALUE   cDBPath.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "RunAfterImage"
              VALUE   cRunAI.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "BIGrow"
              VALUE   cBIGrow.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "AIFile"
              VALUE   cAIFile.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "AIPath"
              VALUE   cAIPath.

GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "Port"
              VALUE   cPort.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "ConfigName"
              VALUE   cConfigName.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "WSBroker"
              VALUE   cWSBroker.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "ASBroker"
              VALUE   cASBroker.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "CopyToDir"
              VALUE   cCopyToDir.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "SaveEOMBackup"
              VALUE   cSaveEOMBackup.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "SaveEOWeekDay"
              VALUE   cSaveEOWeekDay.
GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "RetainNBofDays"
              VALUE   cRetainNBofDays.

GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "mailProgram"
              VALUE   cmailProgram.

IF cmailProgram <> ? THEN DO:
   GET-KEY-VALUE SECTION "BACKUP-DB"
                 KEY     "mailServer"
                 VALUE   cmailServer.
   GET-KEY-VALUE SECTION "BACKUP-DB"
                 KEY     "mailFrom"
                 VALUE   cmailFrom.
   GET-KEY-VALUE SECTION "BACKUP-DB"
                 KEY     "mailTo"
                 VALUE   cmailTo.
   GET-KEY-VALUE SECTION "BACKUP-DB"
                 KEY     "mailCC"
                 VALUE   cmailCC.
   GET-KEY-VALUE SECTION "BACKUP-DB"
                 KEY     "mailuser"
                 VALUE   cmailuser.
   GET-KEY-VALUE SECTION "BACKUP-DB"
                 KEY     "mailpwd"
                 VALUE   cmailpwd.

END.
ELSE DO:
   cmailProgram = "".
END.

GET-KEY-VALUE SECTION "BACKUP-DB"
              KEY     "RunJobScheduler"
              VALUE   cRunJobScheduler.
/*
MESSAGE
    "cAdminDBName:" cAdminDBName SKIP
    "cCopyToDir:" cCopyToDir SKIP
    "cmailServer:" cmailServer SKIP
    "cmailFrom:" cmailFrom SKIP
    "cmailTo:" cmailTo SKIP
    "cmailCC:" cmailCC
    VIEW-AS ALERT-BOX INFORMATION.
*/

ASSIGN GL_Network = FALSE
    LL_DBRunning = YES
    cRedundancy = (IF cRedundancy = ? THEN "" ELSE cRedundancy)
    cWSBroker = (IF cWSBroker = ? THEN "" ELSE cWSBroker)
    cASBroker = (IF cASBroker = ? THEN "" ELSE cASBroker)
    cSaveEOMBackup = (IF cSaveEOMBackup = ? THEN "NO" ELSE cSaveEOMBackup)
    cSaveEOWeekDay = (IF cSaveEOWeekDay = ? THEN "0"  ELSE cSaveEOWeekDay)
    cCopyToDir = (IF cCopyToDir = ? THEN "" ELSE cCopyToDir)
    cRunScript = (IF cRunScript = ? THEN "NO" ELSE cRunScript)
    cRunJobScheduler = (IF cRunJobScheduler = ? THEN "NO" ELSE cRunJobScheduler)
    cBIGrow = (IF cBIGrow = ? THEN "0" ELSE cBIGrow)
    cmailServer = (IF cmailServer = ? THEN "" ELSE cmailServer)
    cmailFrom = (IF cmailFrom = ? THEN "" ELSE cmailFrom)
    cmailTo = (IF cmailTo = ? THEN "" ELSE cmailTo)
    cmailCC = (IF cmailCC = ? THEN "" ELSE cmailCC)
    .
ASSIGN iRetain = INT(cRetainNBofDays) NO-ERROR.
IF LOOKUP(LC_DBName, {util\SecCoList.i}) > 0 THEN DO:
   IF LC_DBName = "BSF" THEN DO:
      ASSIGN cPwd = "ASF../..".
   END.
   ELSE DO:
      ASSIGN cPwd = CAPS(TRIM(SUBSTR(LC_DBName,1,5))) + "../..".
   END.
END.
ELSE DO:
   ASSIGN cPwd = "nopassword".
   IF LC_DBName = "BSF" THEN cPwd = "ASF../..".
END.

ASSIGN cDate = STRING(YEAR(TODAY), "9999") +
               STRING(MONTH(TODAY), "99") +
               STRING(DAY(TODAY), "99") + "-" + 
               REPLACE(STRING(TIME, "HH:MM:SS"), ":", "")
    cMailFile = cLOGDir + LC_DBName + "-MAIL-" + cDate + ".txt"
    cMailScript = cScriptPath + LC_DBName + "-BLAT-" + cDate + ".bat"
    cLOGFile = cLOGDir + LC_DBName + "-LOG-" + cDate + ".txt"
    cToLog   = ">>" + cLogFile.

IF lDebug THEN DO:
   MESSAGE "Mail File:" cMailFile SKIP
           "Mail Script:" cMailScript SKIP
           "Log File:" cLogFile SKIP
           "cToLog:" cToLog SKIP(1)
           "DB Name:" LC_DBName SKIP
           "Password:" cPwd SKIP(1)
           "Backup Mode:" cBackupMode SKIP(1)
           "Week Day:" ENTRY(WEEKDAY(TODAY), cWeekDays) SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
    RETURN "".
END.

IF cBackupMode <> "OffLine" THEN DO:
   RUN SendMail ("Off-Line Backup - Wrong Parameter [" + cBackupMode + "] in INI File: " + LC_Param).
   QUIT.
END.

IF NOT CONNECTED("ims") THEN DO:
   CONNECT VALUE(LC_DBName) VALUE(LC_Connect) -ld ims -U AppUser -P VALUE(cPwd) NO-ERROR.
   IF CONNECTED ("ims") THEN DO:
      ASSIGN SESSION:TIME-SOURCE = "ims"   /* Use DB Server Date & Time */
             LL_DBRunning = YES.
   END.
   ELSE DO:
      ASSIGN LL_DBRunning = NO.
   END.
END.

IF LL_DBRunning = NO THEN DO:
   RUN SendMail ("Off-Line Backup - Could not connect to Database: " + LC_DBName).
   QUIT.
END.

RUN LastEOMDate (OUTPUT dEOMDate, OUTPUT iWOY).
ASSIGN i = WEEKDAY(TODAY)
    cDate = cDate + "-" + STRING(i ,"9") + "-" + ENTRY(i, cWeekDays)
    cDLCPath  = cDLCPath + "BIN\"
    cDBName   = LC_DBName
    cBakFile       = LC_DBName + "-DB-" + cDate + ".DBK"
    cEOMBackupFile = LC_DBName + "-DB-EOM-" + STRING(MONTH(TODAY),"99") + ".DBK"
    cEOWBackupFile = LC_DBName + "-DB-EOWEEK-" + STRING(iWOY,"99") + ".DBK"
    cAIBackupFile  = cAIFile   + "-AI-"  + cDate + ".ai"
    cLGBackupFile  = LC_DBName + "-LG-"  + cDate + ".lg"
    cLICBackupFile = LC_DBName + "-LIC-" + cDate + ".lic"
    cLOGFile    = cLOGDir     + LC_DBName + "-BLOG-" + cDate + ".txt"
    cToLog      = ">>" + cLogFile
    cMailFile   = cLOGDir     + LC_DBName + "-MAIL-" + cDate + ".txt"
    cScriptFile = cScriptPath + LC_DBName + "-BKUP-" + cDate + ".bat"
    cMailScript = cScriptPath + LC_DBName + "-BLAT-" + cDate + ".bat"
    cDatabase = cDBPath + cDBName
    cAIBackupFileName  = cAIBackupPath + cAIBackupFile
    cLGBackupFileName  = cBakPath + cLGBackupFile
    cLICBackupFileName = cBakPath + cLICBackupFile
    LL_RunAfterImage = (CAPS(cRunAI) = "YES")
    cVerifyLog = cLOGDir + LC_DBName + "-BVER-" + cDate + ".txt"
       .

IF cmailProgram <> "" THEN DO:
   ASSIGN cmailSubject = LC_DBName + " IMS DB OFF-LINE Backup (" + STRING(TODAY,"99/99/9999") + ") "
          cmailCommand = cmailProgram + " " + SUBSTR(cToLog, 3) + " -to " + cmailTo + 
                         (IF cmailCC = "" THEN "" ELSE (" -cc " + cmailCC)) +
                         (IF cmailuser = ? OR cmailuser = "" THEN "" ELSE (" -u " + cmailuser)) +
                         (IF cmailpwd = ? OR cmailpwd = "" THEN "" ELSE (" -pw " + cmailpwd)) +
                         " -subject " + '"' + cmailSubject + '"' +
                         " -server " + cmailServer + 
                         " -f " + cmailFrom + " -q -priority 1 -debug".
END.

/* DISABLED FOR NOW 
IF LL_RunAfterImage THEN DO:
    IF (cAIBackupPath =  "" OR cAIBackupPath = ?) OR
       (cAIPath = "" OR cAIPath = ?) OR
       (cAIFile = "" OR cAIFile = ?) THEN DO:
       QUIT.
    END.
END.
*/

IF NUM-ENTRIES(cDLCPath, " ") > 1 THEN DO:
   ASSIGN
       cmdPROSHUT  = '"' + cDLCPath + '_mprshut"'
       cmdASBMAN   = '"' + cDLCPath + 'asbman"'
       cmdWTBMAN   = '"' + cDLCPath + 'wtbman"'
       cmdDBMAN    = '"' + cDLCPath + 'dbman"'
       cmdPROUTIL  = '"' + cDLCPath + '_proutil"'
       cmdRFUTIL   = '"' + cDLCPath + 'rfutil"'
       cmdPROBKUP  = '"' + cDLCPath + '_dbutil"'
       cmdPROREST  = '"' + cDLCPath + '_dbutil"'
       cmdProWin32 = '"' + cDLCPath + 'Prowin32"'.
END.
ELSE DO:
    ASSIGN
        cmdPROSHUT = cDLCPath + "_mprshut"
        cmdASBMAN  = cDLCPath + "asbman"
        cmdWTBMAN  = cDLCPath + "wtbman"
        cmdDBMAN   = cDLCPath + "dbman"
        cmdPROUTIL = cDLCPath + "_proutil"
        cmdRFUTIL  = cDLCPath + "rfutil"
        cmdPROBKUP = cDLCPath + "_dbutil"
        cmdPROREST = cDLCPath + "_dbutil"
        cmdProWin32 = cDLCPath + "Prowin32".
END.
OUTPUT STREAM B-STREAM TO VALUE(cScriptFile).

PUT STREAM B-STREAM UNFORMATTED
    "@echo off" SKIP
    "ECHO AUTOMATED OFF-LINE BACKUP SCRIPT FOR DATABASE: " + cDatabase + SUBSTR(cToLog,2) SKIP
    "ECHO (c) 2000-" + STRING(YEAR(TODAY),"9999") + ", Data Quest sal. All rights reserved."  + cToLog SKIP
    "ECHO SCRIPT GENERATED ON: " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME, "HH:MM:SS") + cToLog SKIP
    "ECHO SCRIPT  EXECUTED ON: %date%   AT: %time%" + cToLog SKIP
    "ECHO RUNNING FROM: " + cScriptPath + cToLog SKIP
    cScriptDrive SKIP
    "CD " + cScriptPath SKIP
    .
IF iRetain > 0  THEN DO:
   RUN DEL_old_bkp(cBakPath,iRetain).
END.

IF LL_DBRunning THEN DO:
   DISCONNECT ims.
   /*IF cWSBroker <> "" THEN DO:
      PUT STREAM B-STREAM UNFORMATTED
          "ECHO [ ---- STOP WebSpeed Broker: " + cWSBroker + " ----" + cToLog SKIP
          "CALL   " + cmdWTBMAN + " -name "  + cWSBroker + " -stop" + cToLog SKIP
          "ECHO ]" + cToLog SKIP.
   END.*/

   IF cWSBroker <> "" THEN DO:
       DO LI_NB-WBroker = 1 TO NUM-ENTRIES(cWSBroker,","):
           LC_WorkBroker = ENTRY(LI_NB-WBroker,cWSBroker).
           IF LC_WorkBroker <> "" THEN DO:
               PUT STREAM B-STREAM UNFORMATTED
                   "ECHO [ ---- STOP WebSpeed Broker: " + LC_WorkBroker + " ----" + cToLog SKIP
                   "CALL   " + cmdWTBMAN + " -name "  + LC_WorkBroker + " -stop" + cToLog SKIP
                   "ECHO ]" + cToLog SKIP.
           END.
       END.
   END.
   /*IF cASBroker <> "" THEN DO:
      PUT STREAM B-STREAM UNFORMATTED
          "ECHO [ ---- STOP AppServer Broker: " + cASBroker + " ----" + cToLog SKIP
          "CALL   " + cmdASBMAN + " -name "  + cASBroker + " -stop" + cToLog SKIP
          "ECHO ]" + cToLog SKIP.
   END.*/
    IF cASBroker <> "" THEN DO:
        DO LI_NB-WBroker = 1 TO NUM-ENTRIES(cASBroker,","):
            LC_WorkBroker = ENTRY(LI_NB-WBroker,cASBroker).
            IF LC_WorkBroker <> "" THEN DO:
                PUT STREAM B-STREAM UNFORMATTED
                    "ECHO [ ---- STOP AppServer Broker: " + LC_WorkBroker + " ----" + cToLog SKIP
                    "CALL   " + cmdASBMAN + " -name "  + LC_WorkBroker + " -stop" + cToLog SKIP
                    "ECHO ]" + cToLog SKIP.

            END.
        END.
   END.
   
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- UNCONDITIONAL DATABASE SHUTDOWN ----" + cToLog SKIP
       "CALL   " + cmdDBMAN + " -host " + cHostName + " -port " + cPort + 
                              " -database " + cAdminDBName + 
                              " -config " + cConfigName + " -stop"
                                          + cToLog SKIP
       "ECHO ]" + cToLog SKIP
       "set ctr=0" SKIP
       ":checkbusy" SKIP
       cmdPROUTIL + " " + cDatabase + " -C busy>NUL" SKIP
       ' if "%errorlevel%"=="0" goto isdown' SKIP
       " set /a Value=%ctr%" SKIP
       " set /a value+=1" SKIP
       " set ctr=%value$" SKIP
       ' if %ctr%=="60" goto enough' SKIP
       " goto checkbusy" SKIP
       ":enough" SKIP
       "ECHO %ctr% Attempts were made and DB is STILL BUSY!" + cToLog SKIP
       'if "%errorlevel%"=="64" goto starting' SKIP
       'if "%errorlevel%"=="6" goto online' SKIP
       ":isdown" SKIP
       "ECHO [ ---- DATABASE IS DOWN ---- %date% - %time%]" + cToLog SKIP
       "set ctr=" SKIP.

   IF LL_RunAfterImage THEN DO:
       PUT STREAM B-STREAM UNFORMATTED
           "ECHO [ ---- Copying " + cAIPath  + cAIFile + ".ai " +  "----" + cToLog SKIP
           "COPY  " + cAIPath  + cAIFile + ".a* " + cAIBackupPath + " /v /y" + cToLog SKIP
           "ECHO ]" + cToLog SKIP
           "ECHO [ ---- DISABLE AFTER-IMAGING ----"  + cToLog SKIP
           "CALL   " + cmdRFUTIL + " "  + cDatabase + " -C aimage end"  + cToLog SKIP
           "ECHO ]" + cToLog SKIP.
   END.
   ELSE DO:
      PUT STREAM B-STREAM UNFORMATTED
          "ECHO [ ---- NOTE: AFTER-IMAGING NOT RUNNING ---- ]"  + cToLog SKIP.
   END.
END.

/* Copy All Database Files to Defined Directory */
IF cCopyToDir <> "" THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- BACKUP PROGRESS DB USING XCOPY ---- %date% - %time%"  + cToLog SKIP
       "XCOPY " + cDBPath + "*.* " + 
                  cCopyToDir + " /V /Q /Y " + cToLog SKIP
       "ECHO   ." + cToLog SKIP
       "ECHO   --- XCOPY DONE --- %date% - %time%"  + cToLog SKIP.
END.

PUT STREAM B-STREAM UNFORMATTED
    "ECHO [ ---- BACKUP PROGRESS DB USING PROBKUP ---- %date% - %time%"  + cToLog SKIP
    cmdPROBKUP + " probkup "  + cDatabase + " " + 
                                cBakPath + cBakFile + " -com " + cRedundancy + cToLog SKIP
    "ECHO   ." + cToLog SKIP
    "ECHO   --- VERIFY THE BACKUP DONE BLOCK BY BLOCK --- %date% - %time%"  + cToLog SKIP
    cmdPROREST + " prorest "  + cDatabase + " " + 
                               cBakPath + cBakFile + " -vf >>" + cVerifyLog SKIP.

PUT STREAM B-STREAM UNFORMATTED
    "call :check-verify" SKIP
    "set /a Value=%Failed%" SKIP
    'if "%Value%"=="0" goto backup-ok' SKIP
    "ECHO   ." + cToLog SKIP
    "ECHO   ****" + cToLog SKIP
    "ECHO   * A T T E N T I O N !" + cToLog SKIP
    "ECHO   *" + cToLog SKIP
    "ECHO   [ Failed Found [%Failed%] Time(s) in: " + cVerifyLog + "]" + cToLog SKIP
    "ECHO   * Backup Verification FAILED. [%Value%]" + cToLog SKIP
    "ECHO   *" + cToLog SKIP
    "ECHO   * Please Check the file: " + cVerifyLog + cToLog SKIP
    "ECHO   * " + cToLog SKIP
    "ECHO   *" + cToLog SKIP
    "ECHO   **** ]" + cToLog SKIP
    "goto restart-db" SKIP
    .

PUT STREAM B-STREAM UNFORMATTED
    ":backup-ok" SKIP
    "ECHO   ---- BACKUP VERIFICATION PASSED ---- %date% - %time%]" + cToLog SKIP
    "ECHO [ ---- BACKUP OF THE LG AND LIC FILES USING OS COPY ----" + cToLog SKIP.

IF (TODAY = dEOMDate) AND
   (CAPS(cSaveEOMBackup) = "YES") THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- TODAY IS EOM DAY: SAVE DB BACKUP TO: " + cEOMBackupFile + " ---- %date% - %time%"  + cToLog SKIP
       "COPY  "+ cBakPath + cBakFile + " " + cBakPath + cEOMBackupFile + " /v /y" + cToLog SKIP
       "ECHO ]" + cToLog SKIP.
END.
ELSE DO:
   IF cSaveEOWeekDay <> "0" THEN DO:
      IF STRING(WEEKDAY(TODAY),"9") = cSaveEOWeekDay THEN DO:
          PUT STREAM B-STREAM UNFORMATTED
              "ECHO [ ---- TODAY IS WEEK DAY: " + cSaveEOWeekDay + " OF YEAR WEEK# " + STRING(iWOY,"99") + 
                    " - SAVE DB BACKUP TO: " + cEOWBackupFile + " ---- %date% - %time%"  + cToLog SKIP
              "COPY  "+ cBakPath + cBakFile + " " + cBakPath + cEOWBackupFile + " /v /y" + cToLog SKIP
              "ECHO ]" + cToLog SKIP.
      END.
   END.
END.

PUT STREAM B-STREAM UNFORMATTED
    "ECHO    ---- Copying " + cDatabase + ".lg " +  "---- %date% - %time%" + cToLog SKIP
    "COPY  " + cDatabase + ".lg " + cBakPath + cLGBackupFile + " /v /y" + cToLog SKIP
    "ECHO    ---- Copying " + cDatabase + ".lic " +  "---- %date% - %time%" + cToLog SKIP
    "COPY  " + cDatabase + ".lic " + cBakPath + cLICBackupFile + " /v /y" + cToLog SKIP
    "ECHO ]" + cToLog SKIP
    ":restart-db" SKIP.

IF LL_RunAfterImage THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- RESTARTING AFTER-IMAGING ---- %date% - %time%" + cToLog SKIP
       "CALL   " + cmdRFUTIL + " " + cDatabase + " -C aimage begin" + cToLog SKIP
       "ECHO ]" + cToLog SKIP.
   IF cBIGrow <> "0" THEN DO:
       PUT STREAM B-STREAM UNFORMATTED
           "ECHO [ ---- GROWING BEFORE-IMAGE BY " + cBIGrow + " ADDITIONAL CLUSTERS ---- %date% - %time%" + cToLog SKIP
           cmdPROUTIL + " " + cDatabase + " -C bigrow " + cBIGrow + cToLog SKIP
           "ECHO        DONE: %date% - %time% ]" + cToLog SKIP.
   END.
END.

PUT STREAM B-STREAM UNFORMATTED
    "ECHO [ ---- RESTARTING THE DATABASE ---- %date% - %time%" + cToLog SKIP
    "CALL   " + cmdDBMAN + " -host " + cHostName + " -port " + cPort + 
                           " -database " + cAdminDBName + 
                           " -config " + cConfigName + " -start"
                                       + cToLog SKIP
    "ECHO ]" + cToLog SKIP.
/*IF cWSBroker <> "" THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- RESTARTING WebSpeed Broker ---- %date% - %time%" + cToLog SKIP
       "CALL   " + cmdWTBMAN + " -name "  + cWSBroker + " -start" + cToLog SKIP
       "ECHO ]" + cToLog SKIP.
END.*/

IF cWSBroker <> "" THEN DO:
    DO LI_NB-WBroker = 1 TO NUM-ENTRIES(cWSBroker,","):
       LC_WorkBroker = ENTRY(LI_NB-WBroker,cWSBroker).
       IF LC_WorkBroker <> "" THEN DO:
           PUT STREAM B-STREAM UNFORMATTED
               "ECHO [ ---- RESTARTING WebSpeed Broker ---- %date% - %time%" + cToLog SKIP
               "CALL   " + cmdWTBMAN + " -name "  + LC_WorkBroker + " -start" + cToLog SKIP
               "ECHO ]" + cToLog SKIP.
       END.
    END.
END.

/*IF cASBroker <> "" THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- RESTARTING AppServer Broker ---- %date% - %time%" + cToLog SKIP
       "CALL   " + cmdASBMAN + " -name "  + cASBroker + " -start" + cToLog SKIP
       "ECHO ]" + cToLog SKIP.
END.*/
IF cASBroker <> "" THEN DO:
    DO LI_NB-WBroker = 1 TO NUM-ENTRIES(cASBroker,","):
        LC_WorkBroker = ENTRY(LI_NB-WBroker,cASBroker).
        IF LC_WorkBroker <> "" THEN DO:
            PUT STREAM B-STREAM UNFORMATTED
                "ECHO [ ---- RESTARTING AppServer Broker ---- %date% - %time%" + cToLog SKIP
                "CALL   " + cmdASBMAN + " -name "  + LC_WorkBroker + " -start" + cToLog SKIP
                "ECHO ]" + cToLog SKIP.
        END.
    END.
END.

PUT STREAM B-STREAM UNFORMATTED
    "goto end" SKIP
    ":starting" SKIP
    "ECHO ." + cToLog SKIP
    "ECHO ************************" + cToLog SKIP
    "ECHO * DATABASE IS STARTING *" + cToLog SKIP
    "ECHO ************************" + cToLog SKIP
    "goto end" SKIP
    ":online" SKIP
    "ECHO ." + cToLog SKIP
    "ECHO ********************" + cToLog SKIP
    "ECHO * DATABASE IS BUSY *" + cToLog SKIP
    "ECHO ********************" + cToLog SKIP
    ":end" SKIP
    "ECHO [ AUTOMATED OFF-LINE BACKUP ENDED ON: %date% AT: %time% ]" + cToLog SKIP
    .


/* Run Job Scheduler? */

IF NO AND CAPS(cRunJobScheduler) = "YES" THEN DO:
/*    cBatchCommand = "AT " + SUBSTR(cToLog, 3) + " -to " + cmailTo +             */
/*                          (IF cmailCC = "" THEN "" ELSE (" -cc " + cmailCC)) +  */
/*                          " -subject " + '"' + cmailSubject + '"' +             */
/*                          " -server " + cmailServer +                           */
/*                          " -f " + cmailFrom + " -q -priority 1".               */
   ASSIGN 
       cINIFile = "{&CoDir}" + "-Local9.ini"
       cIMSProgDrive = "E:"
       cIMSProgDir = "\IMSBKP\Scripts".
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO ." + cToLog SKIP
       "ECHO ***************************" + cToLog SKIP
       "ECHO *  RESTART Job Scheduler  *" + cToLog SKIP
       "ECHO ***************************" + cToLog SKIP
       cIMSProgDrive SKIP
       "CD " + cIMSProgDir SKIP
       /*
       "CALL " + cmdProWin32 + " -b -p util\batch\BatchJobs.p -ininame " + cINIFile + " -pf Batch.pf -param " + cINIFile SKIP
       */
       "CALL " + "{&CoDir}" + "-RunJobScheduler.bat" SKIP
       .
END.


IF cmailProgram <> "" THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO ." + cToLog SKIP
       "ECHO ************************" + cToLog SKIP
       "ECHO *  NOTIFY USING eMail  *" + cToLog SKIP
       "ECHO ************************" + cToLog SKIP
       cmailCommand SKIP
       .
END.

PUT STREAM B-STREAM UNFORMATTED
    "exit" SKIP
    ":check-verify" SKIP
    'for /f "tokens=3" %%A in ( ' + "'" +
            'find /C /I ' + '"FAILED" ' + cVerifyLog + "' ) do set Failed=%%A" SKIP
    "goto exit" SKIP
    ":exit" SKIP
    "set Value=" SKIP
    .

OUTPUT STREAM B-STREAM CLOSE.

/* *** SAVE SCRIPT TO LOG DIRECTORY *** */
OS-COPY VALUE(cScriptFile) VALUE(cLOGDir).
IF CAPS(cRunScript) = "YES" THEN DO:
    OS-COMMAND NO-WAIT VALUE('START "IMS DB BACKUP..." /B /MIN /HIGH' + " " + cScriptFile).
    IF NO AND CAPS(cRunJobScheduler) = "YES" THEN DO:
       /*
       OS-COMMAND NO-WAIT VALUE("E:\IMSBKP\Scripts\" + "{&CoDir}" + "-RunJobScheduler.bat").
       */
       OS-COMMAND SILENT START VALUE("E:\IMSBKP\Scripts\" + "{&CoDir}" + "-RunJobScheduler.bat").
    END.
END.

DISCONNECT ims NO-ERROR.
QUIT.

PROCEDURE LastEOMDate:
DEF OUTPUT PARAMETER dDate AS DATE NO-UNDO.
DEF OUTPUT PARAMETER iWeekOfYear AS INT NO-UNDO.

DEF VAR iDay AS INT  NO-UNDO.
DEF VAR iMonth AS INT  NO-UNDO.
DEF VAR iYear AS INT  NO-UNDO.
DEF VAR nDaysSince AS INT NO-UNDO.

DO:
   ASSIGN dDate = TODAY
       iDay = DAY(dDate)
       iMonth = MONTH(dDate)
       iYear = YEAR(dDate)
       nDaysSince = TODAY - DATE(1,1, iYear) + 1
       iWeekOfYear =TRUNC(nDaysSince / 7,0) + 1.
   IF iMonth = 12 THEN DO:
       dDate = DATE(1,1,(iYear + 1)) - 1.
   END.
   ELSE DO:
       dDate = DATE((iMonth + 1), 1, iYear) - 1.
   END.
END.
RETURN.
END PROCEDURE.

PROCEDURE SendMail:
DEF INPUT PARAMETER cMessage AS CHAR NO-UNDO.
DO:
   IF cmailProgram <> "" THEN DO:
      OUTPUT STREAM M-STREAM TO VALUE(cMailFile).
      PUT STREAM M-STREAM UNFORMATTED
          cMessage.
      OUTPUT STREAM M-STREAM CLOSE.
      ASSIGN cmailSubject = "*** FAILED *** " + LC_DBName + " IMS DB OFF-LINE Backup (" + STRING(TODAY,"99/99/9999") + ") "
             cmailCommand = cmailProgram + " " + cMailFile + " -to " + cmailTo + 
                            (IF cmailCC = "" THEN "" ELSE (" -cc " + cmailCC)) +
                            " -subject " + '"' + cmailSubject + '"' +
                            " -server " + cmailServer + 
                            " -f " + cmailFrom + " -q -priority 1".
      OUTPUT STREAM M-STREAM TO VALUE(cMailScript).
      PUT STREAM M-STREAM UNFORMATTED
          "ECHO ." + cToLog SKIP
          "ECHO ************************" + cToLog SKIP
          "ECHO *  NOTIFY USING eMail  *" + cToLog SKIP
          "ECHO ************************" + cToLog SKIP
          cmailCommand SKIP
          .
      PUT STREAM M-STREAM UNFORMATTED
          "exit" SKIP.
      OUTPUT STREAM M-STREAM CLOSE.
      OS-COMMAND NO-WAIT VALUE('START "IMS DB BACKUP..." /B /MIN /HIGH' + " " + cMailScript).
   END.
END.
RETURN "".
END PROCEDURE.

PROCEDURE DEL_old_BKP:
DEF INPUT PARAMETER PC_Path AS CHAR NO-UNDO.
DEF INPUT PARAMETER PI_Retain AS INT NO-UNDO.
DEF VAR LC_File_Name AS CHAR NO-UNDO.
DEF VAR LD_DATE AS DATE NO-UNDO.
DEFINE VARIABLE LD_FromDate AS DATE     NO-UNDO.
DEFINE VARIABLE LD_ToDate   AS DATE     NO-UNDO.
DEFINE VARIABLE LI_FromTime AS INTEGER  NO-UNDO.
DEFINE VARIABLE LI_ToTime   AS INTEGER  NO-UNDO.

DEF BUFFER bT-OffLine FOR T-OffLine.

INPUT STREAM I-STREAM FROM OS-DIR (PC_Path)  NO-ATTR-LIST .
REPEAT:
    LC_File_Name = "".
    IMPORT STREAM I-STREAM LC_File_Name.

    IF(NUM-ENTRIES(LC_File_Name,".") = 2) AND (NUM-ENTRIES(LC_File_Name,"-") >= 3) THEN DO:
        IF (ENTRY(2,LC_File_Name,".") = "DBK") AND (NUM-ENTRIES(LC_File_Name,"-") = 6 OR ENTRY(3,LC_File_Name,"-") = "OLF") THEN DO: /*offline*/
           IF ENTRY(3,LC_File_Name,"-") = "OLF" THEN DO:
               CREATE T-OffLine.
               ASSIGN T-OffLine.T_Name = LC_File_Name.
               ASSIGN T-OffLine.T_Date = DATE(SUBSTRING(ENTRY(4,LC_File_Name,"-"),7,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),5,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),1,4)).
               ASSIGN T-OffLine.T_cTime = ENTRY(5,ENTRY(1,LC_File_Name,"."),"-")
                      T-OffLine.T_Time  = INT(T-OffLine.T_cTime)
                      T-OffLine.T_cTime = SUBSTR(T-OffLine.T_cTime,1,2) + ":" + SUBSTR(T-OffLine.T_cTime,3,2) + ":" + SUBSTR(T-OffLine.T_cTime,5,2)
                      .
           END.
           ELSE DO:
               CREATE T-OffLine.
               ASSIGN T-OffLine.T_Name = LC_File_Name.
               ASSIGN T-OffLine.T_Date = DATE (SUBSTRING(ENTRY(3,LC_File_Name,"-"),7,2) + "/" + SUBSTRING(ENTRY(3,LC_File_Name,"-"),5,2) + "/" + SUBSTRING(ENTRY(3,LC_File_Name,"-"),1,4)).
               ASSIGN T-OffLine.T_cTime = ENTRY(4,LC_File_Name,"-")
                      T-OffLine.T_Time  = INT(T-OffLine.T_cTime)
                      T-OffLine.T_cTime = SUBSTR(T-OffLine.T_cTime,1,2) + ":" + SUBSTR(T-OffLine.T_cTime,3,2) + ":" + SUBSTR(T-OffLine.T_cTime,5,2)
                      .
           END.
        END.
        ELSE IF (ENTRY(2,LC_File_Name,".") = "DBK") AND (ENTRY(3,LC_File_Name,"-") = "OLI") THEN DO:
            CREATE T-AllOLI.
            ASSIGN T-AllOLI.T_Name  = LC_File_Name.
            ASSIGN T-AllOLI.T_Date  = DATE(SUBSTRING(ENTRY(4,LC_File_Name,"-"),7,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),5,2) + "/" + SUBSTRING(ENTRY(4,LC_File_Name,"-"),1,4)).
            ASSIGN T-AllOLI.T_cTime = ENTRY(5,ENTRY(1,LC_File_Name,"."),"-")
                   T-AllOLI.T_Time  = INT(T-AllOLI.T_cTime)
                   T-AllOLI.T_cTime = SUBSTR(T-AllOLI.T_cTime,1,2) + ":" + SUBSTR(T-AllOLI.T_cTime,3,2) + ":" + SUBSTR(T-AllOLI.T_cTime,5,2).

        END.
    END.
END.
INPUT STREAM I-STREAM CLOSE.
LD_DATE = TODAY - PI_Retain.
PUT STREAM B-STREAM UNFORMATTED
    "ECHO [ ---- Apply Retain Rule on Backups before: " + STRING (ld_date,"99/99/9999") + " ----" + cToLog SKIP.

FOR EACH T-OffLine WHERE T-OffLine.T_Date < LD_DATE NO-LOCK:
    ASSIGN LD_FromDate = T-OffLine.T_Date
           LI_FromTime = T-OffLine.T_Time.
    
    FOR EACH bT-OffLine WHERE bT-OffLine.T_Date >= T-OffLine.T_Date NO-LOCK:
        IF getDateTime(bT-OffLine.T_Date,bT-OffLine.T_Time) > getDateTime(T-OffLine.T_Date,T-OffLine.T_Time) THEN LEAVE.
    END.

    IF AVAILABLE bT-OffLine THEN
        ASSIGN LD_ToDate = bT-OffLine.T_Date
               LI_ToTime = bT-OffLine.T_Time.
    ELSE
        ASSIGN LD_ToDate = TODAY
               LI_ToTime = int(replace(string(TIME,"hh:mm:ss"),":","")).

    FOR EACH T-AllOLI WHERE T-AllOLI.T_Date >= LD_FromDate 
                        AND T-AllOLI.T_Date <= LD_ToDate NO-LOCK:
        IF getDateTime(T-AllOLI.T_Date,T-AllOLI.T_Time) < getDateTime(LD_FromDate,LI_FromTime) THEN NEXT.
        IF getDateTime(T-AllOLI.T_Date,T-AllOLI.T_Time) >= getDateTime(LD_ToDate,LI_ToTime)    THEN NEXT.
        PUT STREAM B-STREAM UNFORMATTED
            "ECHO   [ ---- Delete old incr file: " + T-AllOLI.T_Name + " ----" + cToLog SKIP
            "DEL " + PC_Path + T-AllOLI.T_Name + cToLog SKIP
            "ECHO   ]" + cToLog SKIP.
    END.
    PUT STREAM B-STREAM UNFORMATTED
        "ECHO  [ ---- Delete old file: " + T-OffLine.T_Name + " ----" + cToLog SKIP
        "DEL " + PC_Path + T-OffLine.T_Name + cToLog SKIP
        "DEL " + PC_Path + replace(replace(T-OffLine.T_Name,".dbk",".lg"),"-db-","-LG-") + cToLog SKIP
        "DEL " + PC_Path + replace(replace(T-OffLine.T_Name,".dbk",".lic"),"-db-","-lic-") + cToLog SKIP
        "ECHO  ]" + cToLog SKIP.
END.
PUT STREAM B-STREAM UNFORMATTED
    "ECHO ]" + cToLog SKIP.

RETURN "".
END PROCEDURE.

FUNCTION getDateTime RETURNS CHARACTER
  ( INPUT pd_date AS DATE, INPUT pi_time AS INT ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  DEF VAR LC_return AS CHAR.
  LC_return = STRING(YEAR(pd_date),"9999") + STRING(MONTH(pd_date),"99") + STRING(DAY(pd_date),"99") + STRING(pi_time,"9999999").
  RETURN LC_return.   /* Function return value. */

END FUNCTION.

/* EOF AutoBackup-AS.p */
