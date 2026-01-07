/*    File: util\OnLine-Backup.p
   Purpose: IMS Online Backup Automation by generating a DOS Batch file and
            Running it.
 Procedure: 1) DB must be Online
            2) Connect to DB
            3) If Full Backup <Destination> = dbname-date-time-FULL.OFB
               else <Destination> = dbname-date-inc#.OFB
            4) PROBKUP online DB <incrmental> <destination>
            5) COPY *.ai *.lg and *.lic files 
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
DEF VAR lFullBackup   AS LOG  NO-UNDO.
DEF VAR cFullBackup   AS CHAR NO-UNDO.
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

DEF VAR i AS INT NO-UNDO.
DEF VAR iRetain AS INT NO-UNDO.
DEF VAR cDate        AS CHAR NO-UNDO.
DEF VAR cTime        AS CHAR NO-UNDO.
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
   LC_Param = "OLI-Backup-BSF.INI".
   LOAD LC_Param DIR "util\Backup\ASF" BASE-KEY "INI".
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

ASSIGN cFullBackup = STRING(YEAR(TODAY), "9999") +
                     STRING(MONTH(TODAY), "99") +
                     STRING(DAY(TODAY), "99")
    cTime = REPLACE(STRING(TIME, "HH:MM:SS"), ":", "")
    cFullBackup = cFullBackup + "-" + cTime
    cMailFile = cLOGDir + LC_DBName + "-MAIL-" + cFullBackup + ".txt"
    cMailScript = cScriptPath + LC_DBName + "-BLAT-" + cFullBackup + ".bat"
    cLOGFile = cLOGDir + LC_DBName + "-LOG-" + cFullBackup + ".txt"
    cToLog   = ">>" + cLogFile.

IF lDebug THEN DO:
   MESSAGE "Mail File:" cMailFile SKIP
           "Mail Script:" cMailScript SKIP
           "Log File:" cLogFile SKIP
           "cToLog:" cToLog SKIP(1)
           "DB Name:" LC_DBName SKIP
           "Password:" cPwd SKIP(1)
           "Backup Mode:" cBackupMode SKIP(1)
      VIEW-AS ALERT-BOX INFORMATION.
   RETURN "".
END.

IF NUM-ENTRIES(cBackupMode, "-") <> 2 THEN DO:
   RUN SendMail ("On-Line Backup - Wrong Parameter [" + cBackupMode + "] in INI File: " + LC_Param).
   QUIT.
END.
ELSE DO:
    IF ENTRY(1, cBackupMode, "-") <> "OnLine" OR 
       (ENTRY(2, cBackupMode, "-") <> "FULL" AND
        ENTRY(2, cBackupMode, "-") <> "INCR") THEN DO:
       RUN SendMail ("On-Line Backup - Wrong Structure for Parameter [" + cBackupMode + "] in INI File: " + LC_Param).
       QUIT.
    END.
END.

ASSIGN cFullBackup = STRING(YEAR(TODAY), "9999") +
                     STRING(MONTH(TODAY), "99") +
                     STRING(DAY(TODAY), "99")
    cTime = REPLACE(STRING(TIME, "HH:MM:SS"), ":", "")
    lFullBackup = (ENTRY(2, cBackupMode, "-") = "FULL")
    cFullBackup = (IF lFullBackup THEN "OLF-" ELSE "OLI-") + 
                  cFullBackup + "-" + cTime.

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
   RUN SendMail ("On-Line Backup - Could not connect to Database: " + LC_DBName).
   QUIT.
END.

RUN LastEOMDate (OUTPUT dEOMDate, OUTPUT iWOY).
ASSIGN i = WEEKDAY(TODAY)
    cDate = STRING(i ,"9") + "-" + ENTRY(i, cWeekDays)
    cDLCPath  = cDLCPath + "BIN\"
    cDBName   = LC_DBName
    cBakFile = LC_DBName + "-DB-" + cFullBackup + ".DBK"
    /*
    cEOMBackupFile = LC_DBName + "-DB-EOM-" + STRING(MONTH(TODAY),"99") + ".DBK"
    cEOWBackupFile = LC_DBName + "-DB-EOWEEK-" + STRING(iWOY,"99") + ".DBK"
    cAIBackupFile  = cAIFile   + "-AI-"  + cDate + ".ai"
    cLGBackupFile  = LC_DBName + "-LG-" + cFullBackup + ".lg"
    cLICBackupFile = LC_DBName + "-LIC-" + cDate + ".lic"
    */
    cLOGFile = cLOGDir + LC_DBName + "-BLOG-" + cFullBackup + ".txt"
    cToLog   = ">>" + cLogFile
    cMailFile = cLOGDir + LC_DBName + "-MAIL-" + cFullBackup + ".txt"
    cScriptFile = cScriptPath + LC_DBName + "-BKUP-" + cFullBackup + ".bat"
    cMailScript = cScriptPath + LC_DBName + "-BLAT-" + cFullBackup + ".bat"
    cDatabase = cDBPath + cDBName
    /*
    cAIBackupFileName  = cAIBackupPath + cAIBackupFile
    cLGBackupFileName  = cBakPath + cLGBackupFile
    cLICBackupFileName = cBakPath + cLICBackupFile
    LL_RunAfterImage = (CAPS(cRunAI) = "YES")
    cVerifyLog = cLOGDir + LC_DBName + "-BVER-" + cDate + ".txt"
    */
    .
IF cmailProgram <> "" THEN DO:
   ASSIGN cmailSubject = LC_DBName + " IMS DB ON-LINE " + (IF lFullBackup THEN "FULL" ELSE "INCREMENTAL") +
                         " Backup (" + STRING(TODAY,"99/99/9999") + 
                         " at: " + STRING(TIME, "HH:MM:SS") + ") "
          cmailCommand = cmailProgram + " " + SUBSTR(cToLog, 3) + " -to " + cmailTo + 
                         (IF cmailCC = "" THEN "" ELSE (" -cc " + cmailCC)) +
                         (IF cmailuser = ? OR cmailuser = "" THEN "" ELSE (" -u " + cmailuser)) +
                         (IF cmailpwd = ? OR cmailpwd = "" THEN "" ELSE (" -pw " + cmailpwd)) +
                         " -subject " + '"' + cmailSubject + '"' +
                         " -server " + cmailServer + 
                         " -f " + cmailFrom + " -q -priority 1 -debug".
END.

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
    "ECHO AUTOMATED ON-LINE BACKUP SCRIPT FOR DATABASE: " + cDatabase + SUBSTR(cToLog,2) SKIP
    "ECHO (c) 2000-" + STRING(YEAR(TODAY),"9999") + ", Data Quest sal. All rights reserved."  + cToLog SKIP
    "ECHO SCRIPT GENERATED ON: " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME, "HH:MM:SS") + cToLog SKIP
    "ECHO SCRIPT  EXECUTED ON: %date%   AT: %time%" + cToLog SKIP
    "ECHO RUNNING FROM: " + cScriptPath + cToLog SKIP
    cScriptDrive SKIP
    "CD " + cScriptPath SKIP
    .
IF iRetain > 0 and lFullBackup THEN DO:
   RUN DEL_old_bkp(cBakPath,iRetain).
END.
IF lFullBackup THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- ON-LINE FULL BACKUP ---- %date% - %time%"  + cToLog SKIP
       cmdPROSHUT + " "  + cDatabase + " -C backup online " + 
                                   cBakPath + cBakFile + " -com " + cRedundancy + cToLog SKIP
       "ECHO   ." + cToLog SKIP.
END.
ELSE DO:
   PUT STREAM B-STREAM UNFORMATTED
       "ECHO [ ---- ON-LINE INCREMENTAL BACKUP ---- %date% - %time%"  + cToLog SKIP
       cmdPROSHUT + " "  + cDatabase + " -C backup online incremental " + 
                                   cBakPath + cBakFile + " -com " + cRedundancy + cToLog SKIP
       "ECHO   ." + cToLog SKIP.
END.


PUT STREAM B-STREAM UNFORMATTED
    "ECHO ] " + cToLog SKIP
    "ECHO [ AUTOMATED ON-LINE BACKUP ENDED ON: %date% AT: %time% ]" + cToLog SKIP
    .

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
    "exit" SKIP.
OUTPUT STREAM B-STREAM CLOSE.

/* *** SAVE SCRIPT TO LOG DIRECTORY *** */
OS-COPY VALUE(cScriptFile) VALUE(cLOGDir).
IF CAPS(cRunScript) = "YES" THEN DO:
    OS-COMMAND NO-WAIT VALUE('START "IMS DB BACKUP..." /B /MIN /HIGH' + " " + cScriptFile).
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
      ASSIGN cmailSubject = "*** FAILED *** " + LC_DBName + " IMS DB ON-LINE Backup (" + STRING(TODAY,"99/99/9999") + ") "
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

    IF(NUM-ENTRIES(LC_File_Name,".") >= 2) AND (NUM-ENTRIES(LC_File_Name,"-") >= 3) THEN DO:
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
/* EOF OnLine-Backup.p */
