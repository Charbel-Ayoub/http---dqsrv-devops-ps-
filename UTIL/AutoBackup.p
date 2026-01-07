/*    File: util\AutoBackup.p
   Purpose: Backup Automation at BSF by generating a DOS Batch file and
            Running it.
 Procedure: 1) Check & Log List of Still Logged in users
            2) Perform Unconditional Shutdown of the DB
            3) Disable After-Imaging
            4) PROBKUP the DB
            5) PROREST DB with BlockByBlok Verification (-vf)
            6) XCOPY *.ai *.lg and *.lic files 
            7) ENABLE After-Imaging
            8) Restart DB
*/

{incl\sysvar.i "NEW" "GLOBAL"}


/* *** DB CONNECT VARIABLES *** */

DEF VAR LC_DBName  AS CHAR NO-UNDO.
DEF VAR LC_Connect AS CHAR NO-UNDO.
DEF VAR LC_Network AS CHAR NO-UNDO.
DEF VAR LC_Develop AS CHAR NO-UNDO.
DEF VAR LC_Param   AS CHAR NO-UNDO.

/* *** BACKUP PROCEDURE VARIABLES *** */
DEF VAR LL_DBRunning  AS LOG  NO-UNDO.
DEF VAR cDLCPath      AS CHAR NO-UNDO.
DEF VAR cHostName     AS CHAR NO-UNDO.
DEF VAR cServiceName  AS CHAR NO-UNDO.
DEF VAR cLOGDir       AS CHAR NO-UNDO.
DEF VAR cLOGFile      AS CHAR NO-UNDO.
DEF VAR cDBPath       AS CHAR NO-UNDO.
DEF VAR cDBName       AS CHAR NO-UNDO.
DEF VAR cDatabase     AS CHAR NO-UNDO.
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

DEF VAR cDate        AS CHAR NO-UNDO.
DEF VAR cOSCommand   AS CHAR NO-UNDO.
DEF VAR iChar        AS INT  NO-UNDO.
DEF VAR cToLog       AS CHAR NO-UNDO.

DEF STREAM B-STREAM.


ASSIGN LC_Param = IF SESSION:PARAMETER = "" 
                     THEN "BAS2.ini" ELSE SESSION:PARAMETER.
       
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
LL_DBRunning = yes.
IF NOT CONNECTED("ims") THEN DO:
   /* MESSAGE "Parameter:" LC_Param SKIP
           "DB Name:" LC_DBName SKIP
           "Connect:" LC_Connect SKIP
           "Develop:" LC_Develop SKIP
           "Network:" LC_Network SKIP. */
   SESSION:SET-WAIT-STATE("GENERAL").
   CONNECT VALUE(LC_DBName) VALUE(LC_Connect) -ld ims -U AppUser -P nopassword NO-ERROR.
   SESSION:SET-WAIT-STATE("").
   IF CONNECTED ("ims") THEN DO:
      ASSIGN SESSION:TIME-SOURCE = "ims"   /* Use DB Server Date & Time */
             LL_DBRunning = yes.
      DISCONNECT ims.
   END.
   ELSE DO:
      ASSIGN LL_DBRunning = no.
   END.
END.

ASSIGN cDLCPath  = "d:\dlc83d\bin\"
       cHostName = "NS-NBOOK"
       cServiceName = "bsfdb"
       cDate = STRING(YEAR (TODAY),"9999") +
               STRING(MONTH(TODAY),  "99") +
               STRING(DAY  (TODAY),  "99")

       cScriptDrive = "e:"
       cScriptPath = "e:\bsf\scripts"
       cDBPath   = "e:\bsf\"
       cDBName   = "bas"
       cBakPath  = "e:\bsf-bak\"
       cBakFile = "BSF-DB" + cDate + ".DBK"
       cAIPath  = "e:\bsf-ai\"
       cAIFile  = "BSF-AI"
       cAIBackupPath = "e:\bsf-AIB\"
       cAIBackupFile = "BSF-AI" + cDate + ".ai"
       cLGBackupFile = "BSF-LG" + cDate + ".lg"
       cLICBackupFile = "BSF-LIC" + cDate + ".lic"
       cLOGDir  = "e:\bsf-log"
       cLOGFile = cLOGDir + "\BSF-LG" + cDate + ".DLG"
       cToLog   = ">>" + cLogFile
       cScriptFile = cScriptPath + "\BKS-" + cDate + ".bat"
       cDatabase = cDBPath + cDBName
       cAIBackupFileName  = cAIBackupPath + cAIBackupFile
       cLGBackupFileName  = cBakPath + cLGBackupFile
       cLICBackupFileName = cBakPath + cLICBackupFile
       .
IF SEARCH(cAIBackupFileName) <> ? THEN DO:
   iChar = 65.
   AI-LOOP:
   REPEAT:
      ASSIGN cAIBackupFile = "BSF-AI" + cDate + LC(chr(iChar)) + ".ai"
             cAIBackupFileName = cAIBackupPath + cAIBackupFile.
      IF SEARCH(cAIBackupFileName) = ? THEN LEAVE AI-LOOP.
      iChar = iChar + 1.
   END.
END.

IF SEARCH(cLGBackupFileName) <> ? THEN DO:
   iChar = 65.
   LG-LOOP:
   REPEAT:
      ASSIGN cLGBackupFile = "BSF-LG" + cDate + LC(chr(iChar)) + ".lg"
             cLGBackupFileName = cBakPath + cLGBackupFile.
      IF SEARCH(cLGBackupFileName) = ? THEN LEAVE LG-LOOP.
      iChar = iChar + 1.
   END.
END.

IF SEARCH(cLICBackupFileName) <> ? THEN DO:
   iChar = 65.
   LIC-LOOP:
   REPEAT:
      ASSIGN cLICBackupFile = "BSF-LIC" + cDate + LC(chr(iChar)) + ".lic"
             cLICBackupFileName = cBakPath + cLICBackupFile.
      IF SEARCH(cLICBackupFileName) = ? THEN LEAVE LIC-LOOP.
      iChar = iChar + 1.
   END.
END.

OUTPUT STREAM B-STREAM TO VALUE(cScriptFile).
PUT STREAM B-STREAM UNFORMATTED
    "@echo off" SKIP
    "ECHO AUTOMATED BACKUP Procedure for Database: " + cDatabase + SUBSTR(cToLog,2) SKIP
    "ECHO GENERATED ON: " + STRING(TODAY,"99/99/9999") + " @ " + STRING(TIME, "HH:MM:SS") + cToLog SKIP
    "ECHO EXECUTED ON: " + cToLog SKIP
    "ECHO|DATE /T" + cToLog SKIP
    "ECHO TIME : " + cToLog SKIP
    "ECHO|TIME /T" + cToLog SKIP
    "ECHO RUN FROM: " + cScriptPath + cToLog SKIP
    cScriptDrive SKIP
    "CD " + cScriptPath SKIP
    .

IF LL_DBRunning THEN DO:
   PUT STREAM B-STREAM UNFORMATTED
    "ECHO ----" + cToLog SKIP
    "ECHO ---- UNCONDITIONAL DATABASE SHUTDOWN ----" + cToLog SKIP
    "CALL   " + cDLCPath + "proshut "  + cDatabase + "<proshut-2.ans"  + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ---- DISABLE AFTER-IMAGING ----"  + cToLog SKIP
    "CALL   " + cDLCPath + "rfutil  "  + cDatabase + " -C aimage end"  + cToLog SKIP     .
END.

PUT STREAM B-STREAM UNFORMATTED
    
"ECHO ----" + cToLog SKIP
    "ECHO ---- BACKUP PROGRESS DB USING PROBKUP ----"  + cToLog SKIP
    "CALL   " + cDLCPath + "probkup "  + cDatabase + " " + 
                                         cBakPath + cBakFile + " -com" + cToLog SKIP
    "ECHO ---" + cToLog SKIP
    "ECHO --- VERIFY THE BACKUP DONE BLOCK BY BLOCK ---"  + cToLog SKIP
    "CALL   " + cDLCPath + "prorest "  + cDatabase + " " + 
                                         cBakPath + cBakFile + " -vf" + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ****" + cToLog SKIP
    "ECHO * A T T E N T I O N !" + cToLog SKIP
    "ECHO *" + cToLog SKIP
    "ECHO * Please Verify that the Backup Verification Process is OK" + cToLog SKIP
    "ECHO * and Ended Withour Errors." + cToLog SKIP
    "ECHO *" + cToLog SKIP
    "ECHO * In Case an Error Occurred Then the Backup Procedure must" + cToLog SKIP
    "ECHO * be Re-executed after investigating the Resulting Error(s)." + cToLog SKIP
    "ECHO *" + cToLog SKIP
    "ECHO ****" + cToLog SKIP
    .


PUT STREAM B-STREAM UNFORMATTED
    "ECHO ----" + cToLog SKIP
    "ECHO ---- BACKUP OF THE AI, LG AND LIC FILES USING OS XCOPY ----" + cToLog SKIP
    "XCOPY  " + cAIPath  + cAIFile + ".ai " + cAIBackupPath + " /v /y" + cToLog SKIP
    "RENAME " + cAIBackupPath + cAIFile + ".ai " + cAIBackupFile + cToLog SKIP
    "XCOPY  " + cDatabase + ".lg " + cBakPath + " /v /y" + cToLog SKIP
    "RENAME " + cBakPath  + cDBName + ".lg " + cLGBackupFile + cToLog SKIP
    "XCOPY  " + cDatabase + ".lic " + cBakPath + " /v /y" + cToLog SKIP
    "RENAME " + cBakPath  + cDBName + ".lic " + cLICBackupFile + cToLog SKIP    
    "ECHO -" + cToLog SKIP
    "ECHO ---- RESTARTING THE AFTER-IMAGING ----" + cToLog SKIP
    "CALL   " + cDLCPath + "rfutil "   + cDatabase + " -C aimage begin"
                                         " -a " + cAIPath + cAIFile + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ---- RESTARTING THE BAS.2 DATABASE ----" + cToLog SKIP
    "CALL   " + cDLCPath + "proserve " + cDatabase + 
                                         " -H " + cHostName +
                                         " -S " + cServiceName +
                                         " -N TCP" +
                                         " -a " + cAIPath + cAIFile +
                                         " -aibufs 5 -B 50000 -L 5000 -d dmy -Mn 5 -n 33 -cpinternal 1256 -cpstream 1256"
                                         " -ld ims"
                                       + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ---- RUNNING THE ASYNCHRONEOUS PAGE WRITER ----" + cToLog SKIP
    "CALL   " + cDLCPath + "proapw  "  + cDatabase + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ---- RUNNING THE BEFORE-IMAGE WRITER ----" + cToLog SKIP
    "CALL   " + cDLCPath + "probiw  "  + cDatabase + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ---- RUNNING THE AFTER-IMAGE WRITER ----" + cToLog SKIP
    "CALL   " + cDLCPath + "proaiw  "  + cDatabase + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ---- RUNNING THE PROGRESS WATCHDOG ----" + cToLog SKIP
    "CALL   " + cDLCPath + "prowdog "  + cDatabase + cToLog SKIP
    "ECHO ----" + cToLog SKIP
    "ECHO ENDED ON: " + cToLog SKIP
    "ECHO|DATE /T" + cToLog SKIP
    "ECHO AT: " + cToLog SKIP
    "ECHO|TIME /T" + cToLog SKIP
    "EXIT" SKIP
     .
 OUTPUT STREAM B-STREAM CLOSE.


/* *** SAVE SCRIPT TO LOG DIRECTORY *** */
OS-COPY VALUE(cScriptFile) VALUE(cLOGDir).

OS-COMMAND VALUE(cScriptFile).

QUIT.

/* EOF AutoBackup.p */
