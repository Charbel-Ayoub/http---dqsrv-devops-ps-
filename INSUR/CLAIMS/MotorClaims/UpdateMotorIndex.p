DEF PARAM BUFFER ClmDetails FOR Clmdetails.
DEF PARAM BUFFER Claims     FOR Claims.
DEF PARAM BUFFER Polcom     FOR Polcom.

DEF INPUT-OUTPUT PARAM PC_MedIndex AS CHAR.

DEF VAR LC_ClaimantNo   AS CHAR NO-UNDO.
DEF VAR LC_PlateNo      AS CHAR NO-UNDO.
DEF VAR LC_Loc          AS CHAR NO-UNDO.
DEF VAR LC_Chassis      AS CHAR NO-UNDO.
DEF VAR LC_Engine       AS CHAR NO-UNDO.
DEF VAR LC_Brand        AS CHAR NO-UNDO.
DEF VAR LC_Driver       AS CHAR NO-UNDO.
DEF VAR LC_PoliceReport AS CHAR NO-UNDO.
DEF VAR LC_ThirdParty   AS CHAR NO-UNDO.
DEF VAR LC_Holder       AS CHAR NO-UNDO.
DEF VAR LC_Date         AS CHAR NO-UNDO.
DEF VAR LC_Delimiter    AS CHAR NO-UNDO.
DEF VAR LC_Month        AS CHAR NO-UNDO INIT "JAN,FEB,MAR,APR,MAY,JUN,JUL,AUG,SEP,OCT,NOV,DEC".
DEF VAR j               AS INT  NO-UNDO.
DEF VAR LC_BrandName    AS CHAR NO-UNDO.
DEF VAR LC_DriverName   AS CHAR NO-UNDO.
DEF VAR LC_HolderName   AS CHAR NO-UNDO.
DEF VAR LC_MotorReport  AS CHAR NO-UNDO.

FIND MotorClaim WHERE MotorClaim.ClaimSerNo = Claims.ClaimSerNo NO-LOCK NO-ERROR.
IF NOT AVAIL MotorClaim THEN
    ASSIGN LC_MotorReport = "".
ELSE  ASSIGN LC_MotorReport = MotorClaim.PoliceReport.

IF NUM-ENTRIES(ClmDetails.PlateNo,"-") >= 2 THEN
    ASSIGN LC_PlateNo = trim(entry(1,clmdetails.plateno,"-")). /* trim(entry(1,clmdetails.plateno,"-")) +  TRIM(REPLACE(ENTRY(2,ClmDetails.PlateNo,"-"), " ", "")) .*/
ELSE
    ASSIGN LC_PlateNo = TRIM(REPLACE(ClmDetails.PlateNo, " ", "")) .

ASSIGN LC_ClaimantNo   = TRIM(STRING(ClmDetails.ClaimantNo,"99"))   
       LC_Loc          = TRIM(ClmDetails.TLLocation)
       LC_Chassis      = TRIM(REPLACE(ClmDetails.ChassisNo, " ", "")) 
       LC_Engine       = TRIM(REPLACE(ClmDetails.EngineNo, " ", "")) 
       LC_Brand        = TRIM(ClmDetails.Brand) 
       LC_Driver       = TRIM(ClmDetails.DriverName) 
       LC_PoliceReport = TRIM(REPLACE(LC_MotorReport, " ", "")) 
       LC_ThirdParty   = (IF ClmDetails.ClaimantNo = 1 THEN "N" ELSE "Y")
       LC_Holder       = Polcom.PolicyName 
       LC_Date         = TRIM(STRING(YEAR(Claims.DateOccured)),"9999") 
                       + TRIM(STRING(ENTRY(MONTH(Claims.DateOccured),LC_Month)))
                       + TRIM(STRING(DAY(Claims.DateOccured),"99"))  
       LC_Delimiter    = "|".

IF LC_Brand  <> "" THEN RUN FixString(LC_Brand,  OUTPUT LC_BrandName).
IF LC_Driver <> "" THEN RUN FixString(LC_Driver, OUTPUT LC_DriverName).
IF LC_Holder <> "" THEN RUN FixString(LC_Holder, OUTPUT LC_HolderName).

ASSIGN PC_MedIndex = PC_MedIndex + "NO#" + LC_ClaimantNo + " TYP#V"
                   + (IF LC_PlateNo <> "" THEN " PL#" + LC_PlateNo ELSE "")
                   + (IF LC_Loc <> "" THEN " LOC#" + LC_Loc ELSE "")
                   + (IF LC_Chassis <> "" THEN " CHS#" + LC_Chassis ELSE "")
                   + (IF LC_Engine <> "" THEN " EG#" + LC_Engine ELSE "")
                   + (IF LC_PoliceReport <> "" THEN " REP#" + LC_PoliceReport ELSE "") 
                   + " TP#" + LC_ThirdParty
                   + (IF LC_Date <> "" THEN " DAT#" + LC_Date ELSE "") .

IF LC_BrandName <> "" THEN
    DO j = 1 TO NUM-ENTRIES(LC_BrandName, " "):
        ASSIGN PC_MedIndex = PC_MedIndex + " BRD#" + ENTRY(j,LC_BrandName," ").
    END.

IF LC_DriverName <> "" THEN
    DO j = 1 TO NUM-ENTRIES(LC_DriverName, " "):
        ASSIGN PC_MedIndex = PC_MedIndex + " DRV#" + ENTRY(j,LC_DriverName," ").
    END.

IF LC_HolderName <> "" THEN
    DO j = 1 TO NUM-ENTRIES(LC_HolderName, " "):
        ASSIGN PC_MedIndex = PC_MedIndex + " HLD#" + ENTRY(j,LC_HolderName," ").
    END.

/*ASSIGN PC_MedIndex = PC_MedIndex + LC_Delimiter.*/

PROCEDURE FixString:
    DEF INPUT  PARAM cString  AS CHAR NO-UNDO.
    DEF OUTPUT PARAM cFString AS CHAR NO-UNDO.

    DEF VAR i        AS INT  NO-UNDO.
    DEF VAR nEntries AS INT  NO-UNDO.
    DEF VAR LC_Entry AS CHAR NO-UNDO.
    
    ASSIGN nEntries = NUM-ENTRIES(cString, " ").
    DO i = 1 TO nEntries:
        ASSIGN LC_Entry = ENTRY(i,cString," ").
        IF LENGTH(LC_Entry) < 3 THEN NEXT.
        ASSIGN cFString = cFString + " " + LC_Entry. 
    END.
    ASSIGN cFString = TRIM(cFString).
    RETURN cFString.


END PROCEDURE.
