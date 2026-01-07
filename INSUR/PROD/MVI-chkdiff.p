
DEF INPUT PARAMETER PI_Polserno     AS INT  NO-UNDO.
DEF INPUT PARAMETER PC_SESSION_KEY  AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_type         AS CHAR NO-UNDO.
DEF INPUT PARAMETER PC_ref          AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_result      AS CHAR NO-UNDO.

DEF VAR LC_frq      AS CHAR NO-UNDO.   
DEF VAR LC_detail   AS CHAR NO-UNDO.
DEF VAR LC_Delm     AS CHAR NO-UNDO.
DEF VAR LC_old      AS CHAR NO-UNDO.
DEF VAR LC_PAIDBY   AS CHAR NO-UNDO.
DEF VAR lc_nwdetail                 AS CHAR NO-UNDO.

DEF VAR LD_Sum                      AS DEC  NO-UNDO. 
DEF VAR LC_Type     AS CHAR NO-UNDO.
ASSIGN LC_delm = "^".
        
{incl\VarFunctions.i}

IF NUM-ENTRIES(PC_Type,",") > 1 THEN DO: 
    ASSIGN LC_Type = ENTRY(2,PC_Type,",")
           PC_Type = ENTRY(1,PC_Type,",").
END.
ELSE ASSIGN LC_Type = "C".

FIND POLCOM WHERE POLCOM.POL_SERNO = PI_PolSerno EXCLUSIVE-LOCK no-wait NO-ERROR.
IF NOT AVAIL POLCOM THEN DO:
    IF LOCKED POLCOM THEN do:
        MESSAGE "Policy record is locked by another user.".
        RETURN "ERROR". 
    end.
    ELSE do:
        MESSAGE "Policy record is not available.".
        RETURN "ERROR". 
    end.
END. /*IF NOT AVAIL POLCOM*/
ELSE do:
    ASSIGN lc_Frq = POLCOM.Pay_Frq. 
    IF POLCOM.CC_SEQ > 0 THEN DO:
		FIND CRCARDS WHERE CRCARDS.PIN     = POLCOM.ACC_PIN
					   AND CRCARDS.CC_SEQ  = POLCOM.CC_SEQ NO-LOCK NO-ERROR.
 	    IF AVAIL CRCARDS THEN ASSIGN LC_PAIDBY =  string(CRCARDS.CC_NO).
	END.

    FIND SMAMVI WHERE SMAMVI.POL_SERNO = PI_POLSERNO EXCLUSIVE-LOCK no-wait no-error.
    IF AVAIL SMAMVI THEN DO:
      ASSIGN lc_detail = string(SMAMVI.DriverName)   + LC_delm +  /*LC_PHOLDER*/
                         string(SMAMVI.BIRTHYEAR)    + LC_delm + /*DOB */
                         string(SMAMVI.BrandName)    + LC_delm + /*Brand*/
                         string(SMAMVI.YearMade)     + LC_delm + /*year*/
                         string(SMAMVI.HorsePower)   + LC_delm + /*horse power */
                         string(SMAMVI.VehUsage)     + LC_delm + /*Vehicul Usage */
                         string(SMAMVI.BodyType)     + LC_delm + /*Body type */
                         string(SMAMVI.NbrSeats)     + LC_delm + /*No of seats */
                         string(SMAMVI.MotorNo)      + LC_delm + /*Motor number */
                         string(SMAMVI.PlateNo)      + LC_delm + /*Plate number */
                         string(SMAMVI.ChassisNo)    + LC_delm + /*Chassis no */
                         string(SMAMVI.MarketValue)  + LC_delm + /*Market value */
                         string(SMAMVI.CoverType)    + LC_delm + /*Cover Type */
                         string(SMAMVI.TPLCover)     + LC_delm + /*3rd Party Liability */
                         string(SMAMVI.UnlimitedBI)  + LC_delm + /*Unlimited Body Injury */
                         string(SMAMVI.Theft)        + LC_delm + /*Theft */
                         string(SMAMVI.HoldUp)       + LC_delm + /*Hold Up */
                         string(SMAMVI.PsgrSI)       + LC_delm + /*Passenger Sum Insured*/
                         string(SMAMVI.PsgrScope)    + LC_delm + /*Passenger Scope */ 
                         string(SMAMVI.SOSCover)     + LC_delm + 
                         string(smamvi.LicenseNo)	 + LC_delm + 
                         string(smamvi.LicenseYear)  + LC_delm + 
                         string(LC_frq)              + LC_delm + /*Frequency*/      
                         STRING(LC_PAIDBY)           + LC_delm + /*Account No*/
                         STRING(polcom.rec_type)     + LC_delm + /* Rec type*/
                         STRING(polcom.policy_no)    + LC_delm + /* Policy no*/
                         STRING(polcom.product).                 /* Product*/
    END. /*IF AVAIL */
    ELSE RETURN "error".
END.


RUN insur\prod\getascisum.p (LC_detail,2, OUTPUT ld_sum).
ASSIGN LC_detail = STRING(ld_sum).


IF PC_type = "crt" THEN DO:
    IF pc_ref = "compare" THEN DO:
       FIND FIRST polspcl WHERE polspcl.pol_serno = pi_polserno 
                             AND polspcl.rectype = LC_Type 
                             and POLSPCL.RecNo  = 1 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE polspcl THEN DO:
             CREATE polspcl.
             ASSIGN polspcl.pol_serno = pi_polserno
                     polspcl.rectype   = LC_Type
                    POLSPCL.RecNo     = 1.
       END.
        IF LC_Type = "UW" THEN ASSIGN ENTRY(3,POLSPCL.DETAILS,"#")  = LC_detail.
                          ELSE ASSIGN POLSPCL.DETAILS = LC_detail.
    END.
    ELSE DO:
        Set_Str(PC_SESSION_KEY,"","compdetails",string(lc_detail)).
    END.
end.
/*CMP = compare */
IF PC_type = "cmp" THEN DO: 
   IF pc_ref = "compare" THEN DO:
       FIND FIRST polspcl WHERE polspcl.pol_serno = pi_polserno 
                            AND polspcl.rectype   = LC_Type 
                            AND POLSPCL.RecNo = 1 NO-LOCK NO-ERROR.

       IF AVAILABLE POLSPCL THEN ASSIGN LC_Old = (IF LC_Type = "UW" THEN ENTRY(3,POLSPCL.DETAILS,"#") /*signature*/
                                                                    ELSE POLSPCL.DETAILS).
       
       IF TRIM(LC_old) <> TRIM(LC_detail) THEN ASSIGN PC_result = "D". /* DIfferent*/
       ELSE ASSIGN PC_result = "S". /*Same */ 
   END.
   ELSE DO:
       ASSIGN LC_nwdetail = Get_Str(PC_SESSION_KEY,"","compdetails").
       IF trim(LC_nwdetail) <> trim(LC_detail) THEN DO:
          ASSIGN PC_result = "D".
       END.
       ELSE DO: 
          ASSIGN pc_result = "S".
       END.
   END.
END.
RETURN "".
