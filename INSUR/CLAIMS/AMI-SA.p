/*   File: insur\claims\AMI-SA.p
  Purpose: SMAMVI Claim SMADesc
*/

DEF INPUT  PARAMETER PI_PolSerNo AS INT  NO-UNDO.
DEF INPUT  PARAMETER PI_SMANo    AS INT  NO-UNDO.   
DEF OUTPUT PARAMETER PC_SMADesc  AS CHAR NO-UNDO.

DEF VAR CRLF        AS CHAR  NO-UNDO.
DEF VAR LD_Date     AS DATE  NO-UNDO.
DEF VAR LC_Date     AS CHAR  NO-UNDO.
DEF VAR LI_Age      AS INT   NO-UNDO.
DEF VAR LC_Driver   AS CHAR  NO-UNDO.

  ASSIGN PC_SMADesc = ""
         CRLF = chr(13) + chr(10).
  FIND SMAMVI WHERE SMAMVI.Pol_SerNo = PI_PolSerNo
                AND SMAMVI.SMA_No    = PI_SMANo NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMAMVI THEN RETURN "".

  FIND PERSONS WHERE PERSONS.PIN = SMAMVI.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "".
  IF PERSONS.DOB_Year > 0 THEN DO:
     ASSIGN LD_Date = DATE(MAXIMUM(PERSONS.DOB_Month, 1),
                      MAXIMUM(PERSONS.DOB_Day,1), PERSONS.DOB_Year).
            LC_Date = STRING(LD_Date,"99/99/9999").
     RUN lib\Get-Age.p (LD_Date, TODAY, "0", OUTPUT LI_Age).
  END.
  ELSE DO:
     IF SMAMVI.BirthYear = 0 THEN 
        ASSIGN LD_Date = ?
               LI_Age  = 0
               LC_Date = "Unknown".
     ELSE DO:
        ASSIGN LD_Date = DATE(1,1, SMAMVI.BirthYear)
               LC_Date = STRING(SMAMVI.BirthYear,"9999").
        RUN lib\Get-Age.p (LD_Date, TODAY, "0", OUTPUT LI_Age).
     END.
  END.
  LC_Driver = (IF SMAMVI.SingleDriver 
                  THEN ("Single Driver: " + SMAMVI.DriverName + CRLF)
                  ELSE "").
  ASSIGN PC_SMADesc = LC_Driver +
                      "Vehicle: " + SMAMVI.BrandName + " (" + STRING(SMAMVI.YearMade,"9999") + ")" + CRLF +
                      "Plate no: " + SMAMVI.PlateNo + CRLF +
                      "Chassis no: " + SMAMVI.ChassisNo + CRLF +
                      "Motor no: " + SMAMVI.MotorNo.
RETURN "".

/* eof insur\claims\AMI-SA.p */
