/*   File: insur\re\ChkEQLim.p
  Purpose: Check R/I Path Earthquake Limits with IN-FORCE Portfolio:
           - Update the EQEXPOSUR Table, and
           - Log any Warnings about Excess by Location.
*/

{incl\sysvar.i}
&IF {&BATCH-MODE} &THEN
DEF PARAMETER BUFFER SYSCAL FOR SYSCAL.
&ENDIF

DEF VAR cLogMsg AS CHAR INIT "" NO-UNDO.
DEF VAR iError AS INT NO-UNDO.
DEF VAR cEQCover AS CHAR NO-UNDO.
DEF VAR dCurRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dSumAtRisk AS DEC No-UNDO.
DEF VAR dFacShare AS DEC No-UNDO.
DEF VAR dTTYShare AS DEC No-UNDO.
DEF VAR dPolRate AS DEC DECIMALS 6 NO-UNDO.
DEF VAR dDate AS DATE NO-UNDO.
DEF VAR iEQLevel AS INT NO-UNDO.
DEF VAR cFileName AS CHAR NO-UNDO.
DEF VAR cMsg AS CHAR NO-UNDO.
DEF VAR iPage AS INT INIT 0 NO-UNDO.
DEF VAR iLine AS INT NO-UNDO.

DEF STREAM R-STREAM.
DEF BUFFER B-CYRATES FOR CYRATES.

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

OUTPUT STREAM R-STREAM TO VALUE(cFileName) PAGED PAGE-SIZE 80.

FOR EACH CLOFBUS WHERE CLOFBUS.EQRisks = yes NO-LOCK,
    EACH RIPATH WHERE RIPATH.Class_Code = CLOFBUS.Class_Code
                  AND RIPATH.ActivePath = yes 
                  AND (RIPATH.Und_Year = YEAR(dDate) OR
                       RIPATH.UY_Based = yes) NO-LOCK,
    EACH CURRENCY FIELDS (CURRENCY.Cur_Desc) WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK,
    EACH CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(dDate),"9999")
                   AND CYRATES.Cur_Code    = RIPATH.Path_Cur
                   AND CYRATES.Cur_Month   = MONTH(dDate) NO-LOCK:
    IF NOT CAN-FIND(FIRST RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class_Code
                                   AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK) 
       THEN NEXT.
    FOR EACH EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                        AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq:
        DELETE EQXPOSUR.
    END.
    iEQLevel = INTEGER(RIPATH.EQLevel).
    FOR EACH RIEQLIM WHERE RIEQLIM.Class_Code = RIPATH.Class
                       AND RIEQLIM.Path_Seq = RIPATH.Path_Seq NO-LOCK:
        CREATE EQXPOSUR.
        ASSIGN EQXPOSUR.Class_Code = RIEQLIM.Class_Code
               EQXPOSUR.Path_Seq   = RIEQLIM.Path_Seq
               EQXPOSUR.Loc_Code = RIEQLIM.Loc_Code
               EQXPOSUR.Exposure = RIEQLIM.EQLimit
               EQXPOSUR.Remaining = RIEQLIM.EQLimit
               EQXPOSUR.ShieldPct = RIEQLIM.ShieldPct
               EQXPOSUR.WrittenSoFar = 0 
               EQXPOSUR.FacShare = 0
               EQXPOSUR.TreatyShare = 0
               EQXPOSUR.RunDate = dDate
               EQXPOSUR.NbrRisks = 0
               EQXPOSUR.FacNbrRisks = 0
               EQXPOSUR.TTYNbrRisks = 0.
    END.

    /* SCAN RELATED PORTFOLIO */
    FOR EACH PRODRI FIELDS (PRODRI.Product) WHERE PRODRI.Class_Code = CLOFBUS.Class_Code NO-LOCK,
        EACH POLCOM FIELDS (POLCOM.Policy_No POLCOM.Cur_Code POLCOM.Fac_Share)
                    WHERE POLCOM.Rec_Type = "1"
                      AND POLCOM.Product  = PRODRI.Product
                      AND POLCOM.Status_Code = "I"
                      AND POLCOM.Expiry > dDate NO-LOCK,
        EACH POLATM FIELDS (POLATM.SI_Amt) 
                     WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                       AND POLATM.Cover = cEQCover
                       AND POLATM.Class_Code = RIPATH.Class_Code NO-LOCK,
        EACH POLSMA FIELD (POLSMA.Loc_Code) 
                    WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND POLSMA.SMA_No = POLATM.SMA_No NO-LOCK:
        IF iEQLevel > 0 THEN DO:
           FIND EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                           AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq
                           AND EQXPOSUR.Loc_Code = SUBSTR(POLSMA.Loc_Code,1,iEQLevel) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        END.
        ELSE DO:
           FIND FIRST EQXPOSUR WHERE EQXPOSUR.Class_Code = RIPATH.Class_Code
                                AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        END.
        IF NOT AVAILABLE EQXPOSUR THEN DO:
           cLogMsg = (IF iEQLevel = 0
                         THEN "Country Wide Earthquake Limit"
                         ELSE ("Earthquake Limit for Location: " + SUBSTR(POLSMA.Loc_Code,1,iEQLevel))) +
                     " was Not Found!".
           RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 55, cLogMsg).
           LEAVE.
        END.
        ASSIGN dCurRate = CYRATES.Cur_Rate[DAY(dDate)].    
        IF POLCOM.Cur_Code <> RIPATH.Path_Cur THEN DO:
           dSumAtRisk = POLATM.SI_Amt.
        END.
        ELSE DO:
           FIND B-CYRATES WHERE B-CYRATES.Fiscal_Year = STRING(YEAR(dDate),"9999")
                            AND B-CYRATES.Cur_Code    = POLCOM.Cur_Code
                            AND B-CYRATES.Cur_Month   = MONTH(dDate) NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-CYRATES THEN NEXT.
           ASSIGN dPolRate = B-CYRATES.Cur_Rate[DAY(dDate)]
                  dSumAtRisk = ROUND(POLATM.SI_Amt * dPolRate / dCurRate, 0).
        END.
        ASSIGN dFacShare = ROUND(dSumAtRisk * POLCOM.Fac_Share / 100, 0)
               dTTYShare = dSumAtRisk - dFacShare
               EQXPOSUR.WrittenSoFar = EQXPOSUR.WrittenSoFar + dSumAtRisk
               EQXPOSUR.FacShare = EQXPOSUR.FacShare + dFacShare
               EQXPOSUR.TreatyShare = EQXPOSUR.TreatyShare + dTTYShare
               EQXPOSUR.Remaining = MAXIMUM(0, EQXPOSUR.Remaining - dTTYShare)
               EQXPOSUR.NbrRisks = EQXPOSUR.NbrRisks + 1
               EQXPOSUR.FacNbrRisks = EQXPOSUR.FacNbrRisks + (IF dFacShare > 0 THEN 1 ELSE 0)
               EQXPOSUR.TTYNbrRisks = EQXPOSUR.TTYNbrRisks + (IF dTTYShare > 0 THEN 1 ELSE 0).
    END. /* FOR EACH POLCOM... */

    RUN PrintReport.

END. /* FOR EACH CLOFBUS... */

OUTPUT STREAM R-STREAM CLOSE.
cLogMsg = "Check Earthquake Limits Ended.".
RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 1, cLogMsg) NO-ERROR.
RETURN "".

PROCEDURE PrintReport:
    ASSIGN iLine = 100
           iError = 0.
    FOR EACH EQXPOSUR WHERE EQXPOSUR.CLass_Code = RIPATH.Class_Code
                        AND EQXPOSUR.Path_Seq = RIPATH.Path_Seq NO-LOCK,
        EACH LOCATION WHERE LOCATION.Loc_Code = EQXPOSUR.Loc_Code NO-LOCK
        WITH FRAME EQ-FRAME:
        ASSIGN dSumAtRisk = ROUND(EQXPOSUR.Exposure * (100 - EQXPOSUR.ShieldPct) / 100, 0)
               cMsg = "".
        IF EQXPOSUR.Remaining < dSumAtRisk THEN DO:
           ASSIGN iError = iError + 1
              cMsg = "*** SHIELD EXCEEDED".
        END.
        IF iLine > 60 THEN DO:
           RUN PrintHeader.
        END.
        DISPLAY STREAM R-STREAM
                LOCATION.Loc_Code     AT 5 COLUMN-LABEL "Location" FORMAT "X(10)"
                LOCATION.Latin_Name   COLUMN-LABEL "Description" FORMAT "X(40)"
                EQXPOSUR.Exposure     COLUMN-LABEL "R/I Path Limit" FORMAT ">>>,>>>,>>>,>>9"
                EQXPOSUR.ShieldPct    COLUMN-LABEL "Shield%" FORMAT ">,>>9 %"
                dSumAtRisk            COLUMN-LABEL "Shield Limit" FORMAT ">>>,>>>,>>>,>>9"
                EQXPOSUR.WrittenSoFar COLUMN-LABEL "Written So Far" FORMAT ">>>,>>>,>>>,>>9"
                EQXPOSUR.Remaining    COLUMN-LABEL "Remaining" FORMAT ">>>,>>>,>>>,>>9"
                EQXPOSUR.NbrRisks     COLUMN-LABEL "# Risks" FORMAT ">>>,>>9"
                cMsg                  COLUMN-LABEL "N o t e s" FORMAT "X(20)"
           WITH FRAME EQ-FRAME STREAM-IO NO-BOX  WIDTH 240.
    END.
    IF iError = 0 THEN DO:
       ASSIGN cLogMsg = "Earthquake Limits Checking Completed Normally for: " +
                 RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999") + " - " +
                 RIPATH.RIPathName + " without Any Warning. Reported in: " + cFileName
              cMsg = "Portfolio Checked without Warning.".
       RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 1, cLogMsg) NO-ERROR.
       DISPLAY STREAM R-STREAM
               "" SKIP
               cMsg AT 5 FORMAT "X(100)"
          WITH FRAME EQ-END STREAM-IO NO-BOX NO-LABEL WIDTH 240.
    END.
    ELSE DO:
       ASSIGN cLogMsg = "Earthquake Limits Checking Completed Normally for: " +
                 RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999") + " - " +
                 RIPATH.RIPathName + 
                 " with " + TRIM(STRING(iError)) + " Warning(s). Reported in: " + cFileName
              cMsg = "Portfolio Checked with " + TRIM(STRING(iError)) + " Warning(s).".
       RUN DBSysLog IN DQ-LIB1 ("R/I", "EQLimits", 1, cLogMsg) NO-ERROR.
       DISPLAY STREAM R-STREAM
               "" SKIP
               cMsg AT 5 FORMAT "X(100)"
          WITH FRAME EQ-END STREAM-IO NO-BOX NO-LABEL WIDTH 240.
    END.
RETURN "".
END PROCEDURE.

PROCEDURE PrintHeader:
DO:
   iPage = iPage + 1.
   PAGE STREAM R-STREAM.
   DISPLAY STREAM R-STREAM
           "Checking R/I Path Earthquate Limits on:" AT 5
              dDate FORMAT "99/99/9999"
              "at:" STRING(TIME,"HH:MM:SS") 
              space(20)
              "Page:" iPage FORMAT ">>9" SKIP(1)
           "R/I Path:" AT 5 
              RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999") FORMAT "X(8)"
              "-" RIPATH.RIPathName FORMAT "X(50)" SKIP
           "Effective:" AT 5 
              RIPATH.Path_Date FORMAT "99/99/9999"
              "   U/Year:" RIPATH.Und_Year FORMAT "9999"
              RIPATH.UY_Based FORMAT "[X]/[ ]" "U/Year Based" 
           "Currency:" AT 5
               CURRENCY.Cur_Desc FORMAT "X(50)" SKIP(1)
      WITH FRAME EQ-HDR NO-BOX NO-LABELS STREAM-IO WIDTH 240.
    iLine = 0.
END.
RETURN "".
END PROCEDURE.    

/* EOF insur\re\ChkEQLim.p */

