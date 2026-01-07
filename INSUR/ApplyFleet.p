/*   File: insur\ApplyFleet.p
  Purpose: Apply Fleet Master Policy Rules
*/
DEF PARAMETER BUFFER FLEETPOL FOR FLEETPOL.
DEF PARAMETER BUFFER POLCOM FOR POLCOM.

DEF BUFFER M-POLCOM  FOR POLCOM.
DEF BUFFER B-POLSPCL FOR POLSPCL.

FIND M-POLCOM WHERE M-POLCOM.Pol_SerNo = FLEETPOL.Pol_SerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE M-POLCOM THEN RETURN "NO-MASTER".

ASSIGN POLCOM.Str_No = M-POLCOM.Str_No.

FIND PRODSTR WHERE PRODSTR.Product = FLEETPOL.Product + "-" + TRIM(STRING(FLEETPOL.Pol_SerNo))
               AND PRODSTR.Str_No  = FLEETPOL.FleetSeq NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODSTR THEN RETURN "NO-FLEET-STRATEGY".

IF FLEETPOL.SameCurrency THEN
   POLCOM.Cur_Code = M-POLCOM.Cur_Code.

IF FLEETPOL.PIN <> 1 THEN DO:
   IF FLEETPOL.SamePolicyHolder THEN
      ASSIGN POLCOM.PIN = M-POLCOM.PIN
             POLCOM.StpExempt = M-POLCOM.StpExempt
             POLCOM.Computation = M-POLCOM.Computation.
   IF FLEETPOL.SameExpiry THEN
      POLCOM.Expiry = M-POLCOM.Expiry.
END.

IF FLEETPOL.SameAgent THEN DO:
   ASSIGN POLCOM.Agt_Code = M-POLCOM.Agt_Code
          POLCOM.Agt_Area = M-POLCOM.Agt_Area
          POLCOM.Agt_Type = M-POLCOM.Agt_Type
          POLCOM.Level    = M-POLCOM.Level
          POLCOM.Com_Type = M-POLCOM.Com_Type.
   IF FLEETPOL.SameCommission THEN
      ASSIGN POLCOM.Spc_Com = M-POLCOM.Spc_Com
             POLCOM.Com1_Rate = M-POLCOM.Com1_Rate
             POLCOM.Com2_Rate = M-POLCOM.Com2_Rate
             POLCOM.Com2_Period = M-POLCOM.Com2_Period
             POLCOM.Com3_Rate = M-POLCOM.Com3_Rate
             POLCOM.Com3_Period = M-POLCOM.Com3_Period.
END.

IF FLEETPOL.SameIntroducer THEN DO:
   POLCOM.IntrodAgt = M-POLCOM.IntrodAgt.
   IF FLEETPOL.SameIntCom THEN
      ASSIGN POLCOM.IntrodCom[1] = M-POLCOM.IntrodCom[1]
             POLCOM.IntrodCom[2] = M-POLCOM.IntrodCom[2].
END.

IF FLEETPOL.SameCollector THEN
   POLCOM.Col_Code = M-POLCOM.Col_Code.

IF FLEETPOL.SamePayFrq THEN
   POLCOM.Pay_Frq = M-POLCOM.Pay_Frq.

IF FLEETPOL.SamePayMode THEN DO:
   ASSIGN POLCOM.Pay_Mode = M-POLCOM.Pay_Mode.
END.

CASE FLEETPOL.WhoPays:
     WHEN "S" THEN DO:
        ASSIGN POLCOM.Who_Pays = M-POLCOM.Who_Pays
               POLCOM.Acc_PIN = M-POLCOM.Acc_PIN
               POLCOM.Acc_PIN_Seq = M-POLCOM.Acc_PIN_Seq
               POLCOM.CC_Seq = M-POLCOM.CC_Seq.
      END.
     WHEN "P" THEN DO:
        /* Serge: Request # 3660 27/06/2006 */
        ASSIGN POLCOM.Who_Pays = "C"
               POLCOM.Acc_PIN = POLCOM.PIN 
               POLCOM.Acc_PIN_Seq = POLCOM.Acc_PIN_Seq
               POLCOM.CC_Seq = POLCOM.CC_Seq.
      END.
     WHEN "A" THEN DO:
        ASSIGN POLCOM.Who_Pays = "A"
               POLCOM.Acc_PIN = M-POLCOM.Acc_PIN
               POLCOM.Acc_PIN_Seq = M-POLCOM.Acc_PIN_Seq
               POLCOM.CC_Seq = M-POLCOM.CC_Seq.
      END.
     WHEN "I" THEN DO:
        ASSIGN POLCOM.Who_Pays = "3"
               POLCOM.Acc_PIN = POLCOM.InsPIN
               POLCOM.Acc_PIN_Seq = 0
               POLCOM.CC_Seq = 0.
      END.
     WHEN "D" THEN DO:
      END.
END CASE.

IF FLEETPOL.SamePolicyCost THEN
   POLCOM.Policy_Cost = M-POLCOM.Policy_Cost.

IF FLEETPOL.SameCharges OR
   FLEETPOL.PIN = 1 THEN
   POLCOM.ChargesPct = PRODSTR.Charges_Pct.

IF FLEETPOL.SameRounding THEN
   POLCOM.RoundTo = M-POLCOM.RoundTo.

IF FLEETPOL.ForceNbrCopies THEN
   POLCOM.Nbr_Copies = FLEETPOL.Nbr_Copies.


IF FLEETPOL.PIN <> 1 THEN DO:
   IF FLEETPOL.SameUndYear THEN
      POLCOM.Und_Yr = M-POLCOM.Und_Yr.
END.
/* Copy User-Defined Components 
   "Special Condition"  "1" 
   "Special Clause"     "2" 
   "Exclusion"          "3" 
   "Payment Note"       "4" 
   "Medical Note"       "5" 
   "U/w Note"           "6" 
   "Special Notes"      "7"
   "Beneficiary"        "8"
*/
IF FLEETPOL.CopyUDFSCond THEN DO:
   RUN CopyComponents ("1").
END.
IF FLEETPOL.CopyUDFSClauses THEN DO:
   RUN CopyComponents ("2").
END.
IF FLEETPOL.CopyUDFExclusions THEN DO:
   RUN CopyComponents ("3").
END.

IF FLEETPOL.CopyPaymentNotes THEN DO:
   RUN CopyComponents ("4").
END.

IF FLEETPOL.CopyMedicalNotes THEN DO:
   RUN CopyComponents ("5").
END.

IF FLEETPOL.CopyUWNotes THEN DO:
   RUN CopyComponents ("6").
END.

IF FLEETPOL.CopySpcNotes THEN DO:
   RUN CopyComponents ("7").
END.

IF FLEETPOL.CopyBeneficiary THEN DO:
   RUN CopyComponents ("8").
END.

RETURN "".


PROCEDURE CopyComponents:
DEF INPUT PARAMETER cRecType AS CHAR NO-UNDO.
FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = M-POLCOM.Pol_SerNo
                   AND POLSPCL.RecType = cRecType
                   AND POLSPCL.UserDefined = yes NO-LOCK:
    CREATE B-POLSPCL.
    BUFFER-COPY   POLSPCL
             TO B-POLSPCL
         ASSIGN B-POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo.
END.
RETURN "".
END PROCEDURE.
