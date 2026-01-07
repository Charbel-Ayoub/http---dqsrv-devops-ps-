{incl\sysvar.i}
DEF VAR cLogMsg AS CHAR NO-UNDO.
DEF VAR LC_Work AS CHAR NO-UNDO.
FIND USERS WHERE USERS.User_Id = GC_UserID NO-LOCK NO-ERROR.
IF NOT AVAILABLE USERS THEN DO:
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
