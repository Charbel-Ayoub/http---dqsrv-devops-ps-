/*   File: insur\re\ChkEQLim.p
  Purpose: Check R/I Path Earthquake Limits with IN-FORCE Portfolio:
           - Update the EQEXPOSUR Table, and
           - Log any Warnings about Excess by Location.
*/

{incl\sysvar.i}
&IF {&BATCH-MODE} &THEN
DEF PARAMETER BUFFER SYSCAL FOR SYSCAL.
&ENDIF

DEF VAR cClass AS CHAR INIT "" NO-UNDO.
DEF VAR nNbr AS INT INIT 0 NO-UNDO.
DEF VAR cLogMsg AS CHAR INIT "" NO-UNDO.
DEF VAR iError AS INT NO-UNDO.
DEF VAR iPathSeq AS INT NO-UNDO.
DEF VAR cPathName AS CHAR NO-UNDO.
DEF VAR cEQCover AS CHAR NO-UNDO.
DEF VAR cCur AS CHAR NO-UNDO.
DEF VAR cCurDesc AS CHAR NO-UNDO.
DEF VAR dCurRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dSumAtRisk AS DEC No-UNDO.
DEF VAR dPolRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DEF VAR iEQLevel AS INT NO-UNDO.
DEF VAR cFileName AS CHAR NO-UNDO.
DEF VAR cMsg AS CHAR NO-UNDO.

DEF STREAM R-STREAM.

ASSIGN dDate = TODAY.
cLogMsg = "Check Earthquake Limits Started...".
RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 1, cLogMsg) NO-ERROR.
IF ERROR-STATUS:ERROR THEN DO:
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 1, cLogMsg) NO-ERROR.
END.

RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT cFileName).
cFileName = cFileName + "\ri\EQLimits.prn".

RUN lib\GetParam.p ("_SYSTEM.INI", "RI-EQ-COVER", OUTPUT cEQCover).
IF RETURN-VALUE <> "" THEN DO:
   cLogMsg = "Earthquake Cover is Not Yet Defined".
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg).
   RETURN "ERROR".
END.

FOR EACH CLOFBUS WHERE CLOFBUS.EQRisks = yes NO-LOCK:
    ASSIGN cClass = cClass + "," + CLOFBUS.Class_Code.
    FOR EACH RIPATH WHERE RIPATH.Class_Code = CLOFBUS.Class_Code
                      AND RIPATH.ActivePath = yes 
                      AND RIPATH.Und_Year = YEAR(dDate) NO-LOCK:
        ASSIGN iPathSeq = RIPATH.Path_Seq
               iEQLevel = INTEGER(RIPATH.EQLevel)
               cPathName = RIPATH.RIPathName
               cCur = RIPATH.Path_Cur
               nNbr = nNbr + 1.
    END.
END.
IF cClass = "" THEN DO:
   cLogMsg = "Checking Earthquake Limits - No Class of Business Requires it".
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg).
   RETURN "ERROR".
END.
cClass = SUBSTR(cClass,2).
FIND CURRENCY WHERE CURRENCY.Cur_Code = cCur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN DO:
   cLogMsg = "R/I Path Currency: " + cCur + " Not Found in CURRENCY Table!".
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg).
   RETURN "ERROR".
END.
ASSIGN cCurDesc = CURRENCY.Cur_Desc.
FIND CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(dDate),"9999")
               AND CYRATES.Cur_Code    = cCur
               AND CYRATES.Cur_Month   = MONTH(dDate) NO-LOCK NO-ERROR.
IF NOT AVAILABLE CYRATES THEN DO:
   cLogMsg =  "No C/Y Rates found for: " + cCur.
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg).
   RETURN "ERROR".
END.
ASSIGN dCurRate = CYRATES.Cur_Rate[DAY(dDate)].

RUN lib\GetCYRat.p (dDate, cCur, OUTPUT dCurRate).

IF NUM-ENTRIES(cClass) > 1 OR
   nNbr > 1 THEN DO:
   cLogMsg = "Checking Earthquake Limits. " +
             "Found " + TRIM(STRING(NUM-ENTRIES(cClass))) + " Classes and " +
                        TRIM(STRING(nNbr)) + " R/I Path(s) " +
             "Which have Such Requirement." + chr(10) +
             "This is NOT Possible, ONLY One Class and One R/I Path must have such Requirement." +
             " Please Check with Reinsurance Manager.".
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg).
   RETURN "".
END.
FOR EACH EQXPOSUR:
    DELETE EQXPOSUR.
END.

FOR EACH RIEQLIM WHERE RIEQLIM.Class_Code = cClass
                   AND RIEQLIM.Path_Seq = iPathSeq NO-LOCK:
    CREATE EQXPOSUR.
    ASSIGN EQXPOSUR.Loc_Code = RIEQLIM.Loc_Code
           EQXPOSUR.Exposure = RIEQLIM.EQLimit
           EQXPOSUR.WrittenSoFar = 0 
           EQXPOSUR.Remaining = RIEQLIM.EQLimit. 
END.

/* OUTPUT TO VALUE(GC_Dir + "EQLimit.prn"). */

FOR EACH PRODRI FIELDS (PRODRI.Product) WHERE PRODRI.Class_Code = cCLass NO-LOCK,
    EACH POLCOM FIELDS (POLCOM.Policy_No POLCOM.Cur_Code)
                 WHERE POLCOM.Rec_Type = "1"
                   AND POLCOM.Product  = PRODRI.Product
                   AND POLCOM.Status_Code = "I"
                   AND POLCOM.Expiry > dDate NO-LOCK,
    EACH POLATM FIELDS (POLATM.SI_Amt) 
                 WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLATM.Cover = cEQCover NO-LOCK,
    EACH POLSMA FIELD (POLSMA.Loc_Code) 
                WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                  AND POLSMA.SMA_No = POLATM.SMA_No NO-LOCK,
    EACH EQXPOSUR WHERE EQXPOSUR.Loc_Code = SUBSTR(POLSMA.Loc_Code,1,iEQLevel) SHARE-LOCK:
    IF POLCOM.Cur_Code <> cCur THEN DO:
       dSumAtRisk = POLATM.SI_Amt.
    END.
    ELSE DO:
       FIND CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(dDate),"9999")
                      AND CYRATES.Cur_Code    = POLCOM.Cur_Code
                      AND CYRATES.Cur_Month   = MONTH(dDate) NO-LOCK NO-ERROR.
       IF NOT AVAILABLE CYRATES THEN NEXT.
       ASSIGN dPolRate = CYRATES.Cur_Rate[DAY(dDate)]
              dSumAtRisk = ROUND(POLATM.SI_Amt * dPolRate / dCurRate, 0).
    END.
    ASSIGN EQXPOSUR.WrittenSoFar = EQXPOSUR.WrittenSoFar + dSumAtRisk
           EQXPOSUR.Remaining    = MAXIMUM(0, EQXPOSUR.Remaining - dSumAtRisk).
    /* DISABLED BECAUSE IT MIGHT RUN IN BATCH MODE....
    DISPLAY PRODRI.Product 
            POLCOM.Policy_No 
            POLCOM.Cur_Code 
            POLATM.SI_Amt 
            dSumAtRisk FORMAT ">>>,>>>,>>>,>>9"
            POLSMA.Loc_Code
            EQXPOSUR.Loc_Code
            EQXPOSUR.WrittenSoFar
            EQXPOSUR.Remaining
       WITH FRAME XXX DOWN STREAM-IO WIDTH 240.
    */
END.
/* OUTPUT CLOSE. */
OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 80.
DISPLAY STREAM R-STREAM
        "Checking R/I Path Earthquate Limits on:" AT 5
           dDate FORMAT "99/99/9999"
           "at:" STRING(TIME,"HH:MM:SS") SKIP(1)
        "R/I Path:" AT 5 
           cClass + "-" + STRING(iPathSeq,"999") FORMAT "X(8)"
           "-" cPathName FORMAT "X(50)" SKIP
        "Currency:" AT 5
           cCurDesc FORMAT "X(50)" SKIP(1)
   WITH FRAME EQ-HDR NO-BOX NO-LABELS STREAM-IO WIDTH 240.
iError = 0.
FOR EACH EQXPOSUR NO-LOCK,
    EACH RIEQLIM WHERE RIEQLIM.Class_Code = cClass
                   AND RIEQLIM.Path_Seq = iPathSeq
                   AND RIEQLIM.Loc_Code = EQXPOSUR.Loc_Code NO-LOCK,
    EACH LOCATION WHERE LOCATION.Loc_Code = EQXPOSUR.Loc_Code NO-LOCK
    WITH FRAME EQ-FRAME:
    ASSIGN dSumAtRisk = ROUND(EQXPOSUR.Exposure * (100 - RIEQLIM.ShieldPct) / 100, 0)
           cMsg = "".
    IF EQXPOSUR.Remaining < dSumAtRisk THEN DO:
       ASSIGN iError = iError + 1
          cMsg = "*** WATCH IT ***"
          cLogMsg = "Location: " + LOCATION.Loc_Code + " - " + LOCATION.Latin_Name +
                    " has EXCEEDED Treaty Shield Limit:" + chr(10) +
                    " - Treaty Limit: " + TRIM(STRING(EQXPOSUR.Exposure,">>>>>>>>>>>9")) + " " + CURRENCY.Cur_Short + chr(10) +
                    " - Written So Far: " + TRIM(STRING(EQXPOSUR.WrittenSoFar,">>>>>>>>>>>9")) + " " + CURRENCY.Cur_Short + chr(10) +
                    " - Remaining: " + TRIM(STRING(EQXPOSUR.Remaining,">>>>>>>>>>>9")) + " " + CURRENCY.Cur_Short.
       RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg) NO-ERROR.
    END.
    DISPLAY STREAM R-STREAM
            LOCATION.Loc_Code     AT 5 COLUMN-LABEL "Location" FORMAT "X(10)"
            LOCATION.Latin_Name   COLUMN-LABEL "Description" FORMAT "X(50)"
            EQXPOSUR.Exposure     COLUMN-LABEL "R/I Path Limit" FORMAT ">>>,>>>,>>>,>>9"
            EQXPOSUR.WrittenSoFar COLUMN-LABEL "Written So Far" FORMAT ">>>,>>>,>>>,>>9"
            EQXPOSUR.Remaining    COLUMN-LABEL "Remaining" FORMAT ">>>,>>>,>>>,>>9"
            dSumAtRisk            COLUMN-LABEL "Shield Limit" FORMAT ">>>,>>>,>>>,>>9"
            cMsg                  COLUMN-LABEL "N o t e s" FORMAT "X(20)"
       WITH FRAME EQ-FRAME STREAM-IO NO-BOX  WIDTH 240.
END.
IF iError = 0 THEN DO:
   cLogMsg = "Earthquake Limits Checking Completed Normally without Any Warning.".
   RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 1, cLogMsg) NO-ERROR.
   DISPLAY STREAM R-STREAM
           "" SKIP
           cLogMsg AT 5 FORMAT "X(100)"
      WITH FRAME EQ-END STREAM-IO NO-BOX NO-LABEL WIDTH 240.
END.
ELSE DO:
   cLogMsg = "Earthquake Limits Checking Completed Normally with " +
             TRIM(STRING(iError)) + " Warning(s).".
   DISPLAY STREAM R-STREAM
           "" SKIP
           cLogMsg AT 5 FORMAT "X(100)"
      WITH FRAME EQ-END STREAM-IO NO-BOX NO-LABEL WIDTH 240.
END.
OUTPUT STREAM R-STREAM CLOSE.

/* EOF insur\re\ChkEQLim.p */

