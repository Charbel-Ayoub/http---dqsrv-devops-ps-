PROCEDURE PrinTechSheet:

&SCOPED-DEFINE L-MARGIN       10
&SCOPED-DEFINE R-MARGIN       125


DEF INPUT PARAMETER iPolSerNo   AS INT  NO-UNDO.
DEF INPUT PARAMETER cRnwNotes   AS CHAR NO-UNDO.

DEF VAR LC_PolSIGNED            AS CHAR NO-UNDO.

IF iPolSerNo > 0 THEN DO:
   FIND PERSONS  WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
     IF NOT AVAILABLE  PERSONS  THEN RETURN "ERROR".
   FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
     IF NOT AVAILABLE  CURRENCY THEN RETURN "ERROR".
   FIND USERS    WHERE USERS.USER_NO = POLCOM.USER_NO NO-LOCK NO-ERROR.
     IF NOT  AVAILABLE USERS    THEN RETURN "ERROR".
   FIND PRODUCT  WHERE PRODUCT.PRODUCT = POLCOM.PRODUCT NO-LOCK NO-ERROR.
     IF NOT  AVAILABLE PRODUCT  THEN RETURN "ERROR".
END.
ASSIGN LI_NPrinted = LI_NPrinted + 1
       REP-MSG1 = "Printing: " + POLCOM.PRODUCT + "/" + TRIM(STRING(POLCOM.POLICY_NO,">>>>>>>9")) +
                  " Record no: " + TRIM(STRING(LI_NPrinted))
       REP-MSG2 = (IF LENGTH(REP-MSG2) > 49 THEN ">" ELSE REP-MSG2 + ">")
       LI_PageNo = 0.
DISPLAY REP-MSG1 REP-MSG2
  WITH FRAME MAIN-FRAME.
 CASE POLCOM.Rec_Type:
      WHEN "0" THEN LC_String = (IF POLCOM.Proposal > 0 AND
                                    POLCOM.Endors_No = POLCOM.Proposal
                                    THEN "RENEWAL:"
                                    ELSE "PROPOSAL:").
      WHEN "1" THEN LC_String = "POLICY:".
      WHEN "2" THEN LC_String = "HISTORY:".
 END CASE.
 RUN lib\GetPName.P (POLCOM.PIN,    no, OUTPUT LC_HOLDDESC).
 RUN lib\GetPName.P (POLCOM.INSPIN, no, OUTPUT LC_INSDESC).
 RUN lib\GetFull.p ("_POL-STATUS", POLCOM.STATUS_CODE, "0", no, OUTPUT LC_Status).
 ASSIGN LC_SIGNED      = STRING(POLCOM.PropSigned,  "[X]/[ ]") + " PROPOSAL SIGNED"
        LC_PolSIGNED   = STRING(POLCOM.PolicySigned,"[X]/[ ]") + " POLICY SIGNED"
        LC_CUR1        = CURRENCY.CUR_SHORT 
        LC_CUR         = CURRENCY.CUR_DESC
        LC_Status      = CAPS(LC_Status)
        LC_PRODDESC    = CAPS(POLCOM.PRODUCT + " - " + TRIM(PRODUCT.PROD_DESC)) +
                         " S#" + TRIM(STRING(POLCOM.Str_No,">>>9")) 
        LI_PINHOLD     = POLCOM.PIN 
        LI_PININS      = POLCOM.INSPIN 
        LC_PRODCOD     = POLCOM.PRODUCT
        LI_STR         = POLCOM.STR_NO
        LD_ISSUEDATE   = POLCOM.ISSUED
        LD_INCDATE     = POLCOM.INCEPTION
        LD_EXPDATE     = POLCOM.EXPIRY
        LD_1STDATE     = POLCOM.FIRSTINCEPTION             
        LD_NEXTR       = POLCOM.NEXT_PREMIUM
        LI_SERNO       = POLCOM.POL_SERNO
        LD_ENDORS      = POLCOM.ENDORS_NO
        LI_SERNO       = POLCOM.POL_SERNO
        LC_OldSys      = STRING(POLCOM.OldSystem,"[X]/[ ]") + " OLD SYSTEM"
        LI_Work        = INDEX("YHQMS", POLCOM.Pay_Frq)
        LC_Frequency   = ENTRY(LI_Work, "YEARLY,HEAF-YEARLY,QUARTERLY,MONTHLY,SINGLE PREMIUM")
        LI_Work        = INDEX("CABK", POLCOM.Pay_Mode)
        LC_PaidMode    = ENTRY(LI_Work, "CASH/CHECK,IN ACCOUNT,BANK ORDER,CREDIT CARD")
        LI_Work        = INDEX("CA3", POLCOM.Who_Pays)
        LC_PaidBy      = ENTRY(LI_Work, "CLIENT,AGENT,3RD-PARTY")
        LC_SPC         = STRING(POLCOM.Spc_Com,"YES/")
        LC_PrintFormat = ENTRY(INTEGER(POLCOM.PremFormat), "Details,Total Only,As Agreed")
        .
 CASE POLCOM.Pay_Mode:
      WHEN "C" THEN ASSIGN LC_PaidBy = LC_PaidBy + " PIN: " + TRIM(STRING(POLCOM.Acc_PIN, ">>>>>>>9")).
      WHEN "A" THEN ASSIGN LC_PaidBy = LC_PaidBy + " A/C: " + TRIM(STRING(POLCOM.Acc_PIN, ">>>>>>>9")) + "-"     + STRING(POLCOM.Acc_PIN_Seq,"99").
      WHEN "B" THEN ASSIGN LC_PaidBy = LC_PaidBy + " PIN: " + TRIM(STRING(POLCOM.Acc_PIN, ">>>>>>>9")) + " BR: " + STRING(POLCOM.Acc_PIN_Seq,"999").
      WHEN "K" THEN ASSIGN LC_PaidBy = LC_PaidBy + " PIN: " + TRIM(STRING(POLCOM.Acc_PIN, ">>>>>>>9")) + " NO: " + STRING(POLCOM.Acc_PIN_Seq,"99").
 END CASE.

 IF POLCOM.SRC_OF_BUS = "1" THEN DO: 
    ASSIGN LC_SRC    = "ACCEPTED"
           LC_REFLBL = "Ref:" 
           LC_SHRLBL = "O/Share:" 
           LC_REF    = POLCOM.AB_REF
           LC_SHARE  = TRIM(STRING(POLCOM.AB_SHARE,">>9.99<%")).
 END.
 ELSE DO: 
    ASSIGN LC_SRC    = "DIRECT"
           LC_REF    = ""
           LC_SHARE  = ""
           LC_REFLBL = ""
           LC_SHRLBL = "".
 END.
                       
 /******************************OBLIGATORY INFORMATION********************************************/           
 RUN NEW-PAGE.
 DISPLAY STREAM R-STREAM 
         "PRODUCT       : "              AT {&L-MARGIN}
            LC_PRODDESC                  FORMAT "X(60)"
            "First Inception:"  TO 105 POLCOM.FirstInception  FORMAT "99/99/9999"
         "PROPOSAL NO   : "              AT {&L-MARGIN}
            POLCOM.PROPOSAL    FORMAT ">>>>>>>>"
            "   "   LC_OLDSYS    FORMAT "X(14)" WHEN NOT LL_ExternalCopy
            LC_SIGNED    AT 62 FORMAT "X(19)"   WHEN NOT LL_ExternalCopy
            "Policy Inception:" TO 105 POLCOM.Inception       FORMAT "99/99/9999"
         "POLICY NO     : "              AT {&L-MARGIN}
            TRIM(POLCOM.PRODUCT) + "/" + TRIM(STRING(POLCOM.POLICY_NO,">>>>>>>9"))
                                         FORMAT "X(15)"
            "YEAR:" AT 44
              SUBSTR(STRING(POLCOM.POLICY_SEQ + 100,"9999"),1,2)  FORMAT "X(2)"
            LC_PolSIGNED    AT 62 FORMAT "X(19)"  WHEN NOT LL_ExternalCopy
            "Expiry:"           TO 105 POLCOM.Expiry          FORMAT "99/99/9999"
         "ENDORSEMENT   : "              AT {&L-MARGIN}
            LD_ENDORS FORMAT ">>>>>>>>"
            "AMND:" AT 44
              SUBSTR(STRING(POLCOM.POLICY_SEQ,"9999"),3,4)    FORMAT "X(2)"
            "Endorsement Inception:" TO 105 WHEN POLCOM.EndInception <> ? 
             POLCOM.EndInception FORMAT "99/99/9999" WHEN POLCOM.EndInception <> ? 
         "SOURCE        : "              AT {&L-MARGIN}
            LC_SRC                       FORMAT "X(8)"    
            LC_REFLBL FORMAT "X(4)"  WHEN POLCOM.SRC_OF_BUS = "1"
            LC_REF    FORMAT "X(21)" WHEN POLCOM.SRC_OF_BUS = "1"
            LC_SHRLBL FORMAT "X(8)"  AT 65 WHEN POLCOM.SRC_OF_BUS = "1"
            LC_SHARE  FORMAT "X(8)" WHEN POLCOM.SRC_OF_BUS = "1"
            "Next Renewal:" TO 105 WHEN PRODUCT.WholePeriod = no
            POLCOM.Next_Premium FORMAT "99/99/9999" WHEN PRODUCT.WholePeriod = no
         "STATUS        : "              AT {&L-MARGIN}
            LC_STATUS  FORMAT "X(23)"
            "   AS AT:" TO 64
            POLCOM.STATUS_DATE  FORMAT "99/99/9999"
            "REASON:" WHEN POLCOM.CancelReason <> "" AND INDEX("CX",POLCOM.Status_Code) > 0 AND NOT LL_ExternalCopy
            POLCOM.CancelReason FORMAT "XX" WHEN POLCOM.CancelReason <> "" AND INDEX("CX",POLCOM.Status_Code) > 0 AND NOT LL_ExternalCopy
            "Next R/I Premium:" TO 105 WHEN POLCOM.NextRIPrem <> ? AND POLCOM.NextRIPrem <> POLCOM.Expiry AND NOT LL_ExternalCopy
            POLCOM.NextRIPrem FORMAT "99/99/9999" WHEN POLCOM.NextRIPrem <> ? AND POLCOM.NextRIPrem <> POLCOM.Expiry AND NOT LL_ExternalCopy
            SKIP(1)
    WITH FRAME REP-DD1 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME REP-DD1.
 IF POLCOM.AGT_COD <> "" THEN DO:
    RUN lib\GetAName.p (POLCOM.AGT_COD,NO,OUTPUT LC_AGTDESC).
 END.
 ELSE DO:
    LC_AGTDESC = "** UNDEFINED **".
 END.
 IF POLCOM.INTRODAGT <> "" THEN DO:
    LC_INTCODE = POLCOM.INTRODAGT.
    RUN lib\GetAName.p (POLCOM.INTRODAGT,NO , OUTPUT LC_INTDESC).      
 END.
 ELSE DO:
    ASSIGN LC_INTCODE = "" 
           LC_INTDESC = "".
 END.
 ASSIGN LC_AGTCOD  = POLCOM.AGT_CODE
        LC_AGTTYPE = POLCOM.AGT_TYPE
        LC_AGTREG  = POLCOM.AGT_AREA
        LI_COM1    = POLCOM.COM1_RATE
        LI_COM2    = POLCOM.COM2_RATE
        LI_COM3    = POLCOM.COM3_RATE
        LI_PERIOD2 = POLCOM.COM2_PERIOD             
        LI_PERIOD3 = POLCOM.COM3_PERIOD
        LD_INTCOM1 = POLCOM.INTRODCOM[1]
        LD_INTCOM2 = POLCOM.INTRODCOM[2]
        LC_COLDESC = POLCOM.COL_CODE .
 RUN lib\GetFull.p ("Agent Area", POLCOM.AGT_AREA, "0", no, OUTPUT LC_AGTREG).
 RUN lib\GetFull.p ("Agent Type", POLCOM.AGT_TYPE, "0", no, OUTPUT LC_AGTTYPE).
 RUN AGENT-PIN (OUTPUT P-PIN).
 IF POLCOM.COL_CODE = "" THEN  DO:
    LC_COLDESC = "AGENT".
 END.
 ELSE DO:
    FIND COLLECTOR WHERE COLLECTOR.COL_CODE = POLCOM.COL_CODE NO-LOCK NO-ERROR.
    IF AVAILABLE COLLECTOR THEN DO:
       RUN lib\GetPName.p(COLLECTOR.PIN, no, OUTPUT LC_Work).
       LC_COLDESC = LC_COLDESC + " " + LC_Work.
    END.                            
 END.
 ASSIGN LC_ADRLBL = "LEGAL ADDRESS :"
        LC_FOUND = "NO ".
 FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN 
                AND ADDRESS.ADR_SEQ = POLCOM.ADR_SEQ NO-LOCK NO-ERROR.
 IF AVAILABLE ADDRESS THEN 
    ASSIGN LC_LINE1  = ADDRESS.ADR_LINE1
           LC_LINE2  = ADDRESS.ADR_LINE2
           LC_LINE3  = ADDRESS.ADR_LINE3
           LC_ADRLBL = "LEGAL ADDRESS : "
           LC_FOUND  = "YES".
 IF LC_FOUND = "NO " THEN DO:
    FIND ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN
                   AND ADDRESS.ADR_SEQ = PERSONS.COL_ADR NO-LOCK NO-ERROR.
    IF AVAILABLE ADDRESS THEN DO:
       ASSIGN LC_LINE1  = ADDRESS.ADR_LINE1
              LC_LINE2  = ADDRESS.ADR_LINE2
              LC_LINE3  = ADDRESS.ADR_LINE3
              LC_ADRLBL = "DEFAULT ADDRSS: ".
    END. 
    ELSE DO:
      ASSIGN LC_LINE1  = ""
             LC_LINE2  = ""
             LC_LINE3  = "".
    END. 
 END.

 RUN GENERAL-INFO.                           /*****GENERAL INFORMATION.*******/
 IF cRnwNotes <> "" THEN DO:
    RUN PrintRenewalNotes(cRnwNotes).        /*****RENEWAL NOTES.*************/
 END.
 IF LL_Agent      THEN RUN AGENT-INFO.       /*****AGENT INFORMATION.*********/
 IF LL_Premium    THEN RUN PREM-VENT.        /*****PREMIUMS VETILATION.*******/
 IF LL_Covers     THEN RUN INS-COVERS.       /*****INSURANCE COVERS.**********/
 IF LL_Components THEN RUN POL-COMPONENTS.   /*****POLICY COMPONENTS**********/

 IF LC_SMA > "1" THEN DO:                    /*****SUBJECT MATTER ASSURED*****/
    CASE PRODUCT.TEMPLATE:
         WHEN "MEDIC" THEN RUN PROC-MSMADEP.
         WHEN "TLA"   THEN RUN PROC-SMALIFE.
         WHEN "AMI"   THEN RUN PROC-SMAMVI.
         WHEN "PA"    THEN RUN PROC-SMAPA.
      /* WHEN "GRMED" THEN RUN PROC-???????. */
         OTHERWISE    DO:
              IF CAN-FIND(FIRST PRODSMA WHERE PRODSMA.Product = POLCOM.Product
                                          AND PRODSMA.Str_No  = POLCOM.Str_No NO-LOCK) THEN DO:
                 RUN PROC-POLSMA.
              END.
              ELSE DO:
              END.
         END.
    END CASE. 
 END.
      
 IF LC_RI > "1" THEN DO:
    RUN POL-RI-DIST.                         /*****REINSURANCE DISTRIBUTION***/
    IF LC_RI = "3" THEN DO:                  /*****FACULTATIVE CESSIONS*******/
       IF CAN-FIND(FIRST FACESS WHERE FACESS.POL_SERNO = POLCOM.POL_SERNO
                                  AND FACESS.CSign < 4 NO-LOCK) THEN DO:
          RUN POL-FAC-INFO.
       END.
       ELSE DO:
       END.
    END.
 END.

 RUN LAST-LINE.                              /*****LAST LINE *****************/

/*----------------   END LOOP         ----------------------------*/

RETURN "VIEW".
END PROCEDURE.

/******************************************PROCEDURES****************************************/
PROCEDURE PrintRenewalNotes:
DEF INPUT PARAMETER cRnwNotes AS CHAR NO-UNDO.

DEF VAR i       AS INT  NO-UNDO.
DEF VAR nLines  AS INT  NO-UNDO.
DEF VAR cLine   AS CHAR NO-UNDO.
   nLines = NUM-ENTRIES(cRnwNotes,chr(10)).
   RUN NEW-PAGE-RNW.
   DO i = 1 TO nLines:
      cLine = ENTRY(i, cRnwNotes,chr(10)).
      IF TRIM(cLine) = "" THEN NEXT.
      IF SUBSTR(cLine,1,2) = " -" THEN DO:
         DISPLAY STREAM R-STREAM
                 cLine AT {&L-MARGIN} FORMAT "X(100)" 
            WITH FRAME REP-RNW-01 DOWN WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
         DOWN STREAM R-STREAM WITH FRAME REP-RNW-01.
      END.
      ELSE DO:
         cLine = TRIM(cLine).
         DISPLAY STREAM R-STREAM
                 cLine AT 31 FORMAT "X(100)" 
            WITH FRAME REP-RNW-02 DOWN WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
         DOWN STREAM R-STREAM WITH FRAME REP-RNW-02.
      END.
   END.
   DOWN STREAM R-STREAM 1 WITH FRAME REP-RNW-01.
RETURN "".
END PROCEDURE.

/***************************GENERAL INFORMATION***************************************************/          
PROCEDURE GENERAL-INFO:
 DISPLAY STREAM R-STREAM
         "POLICY HOLDER : "                     AT {&L-MARGIN}
            TRIM(STRING(LI_PINHOLD))
            LC_HOLDDESC                         FORMAT "X(60)"
            "U/Year:" TO 105
            POLCOM.Und_Yr FORMAT "9999"
         " - TO PRINT AS: "                     AT {&L-MARGIN}
            POLCOM.POLICYNAME                   FORMAT "X(80)"
         "INSURED       : "                     AT {&L-MARGIN}
            TRIM(STRING(LI_PININS))                 
            LC_INSDESC                          FORMAT "X(65)"
         "LANGUAGE      : "                     AT {&L-MARGIN}
            (IF POLCOM.LANG = "0" THEN "ENGLISH" ELSE IF POLCOM.LANG = "1" THEN "FRENCH" ELSE "ARABIC")
            (IF POLCOM.COMPUTATION THEN "  [X] TAX EXEMPT" ELSE "") FORMAT "X(17)"  
            (IF POLCOM.StpExempt   THEN "  [X] STAMPS EXEMPT" ELSE "") FORMAT "X(20)"
            "Print Premium:" TO 105        WHEN NOT LL_ExternalCopy
            LC_PrintFormat  FORMAT "X(10)" WHEN NOT LL_ExternalCopy
         "PAYMENT       : "                     AT {&L-MARGIN}
            LC_FREQUENCY                        FORMAT "X(11)"
            "MODE:" AT 44 WHEN NOT LL_ExternalCopy
            LC_PaidMode FORMAT "X(11)" WHEN NOT LL_ExternalCopy
            "BY:"   AT 62 WHEN NOT LL_ExternalCopy
            LC_PaidBy   FORMAT "X(45)" WHEN NOT LL_ExternalCopy
         "CURRENCY      : "                     AT {&L-MARGIN}
             LC_CUR                             FORMAT "X(20)" 
             "To Change on:" TO 105 WHEN POLCOM.Change_Date <> ? AND NOT LL_ExternalCopy
             POLCOM.Change_Date FORMAT "99/99/9999" WHEN POLCOM.Change_Date <> ? AND NOT LL_ExternalCopy
         LC_ADRLBL                              AT {&L-MARGIN} FORMAT "X(16)"
            STRING(POLCOM.ADR_SEQ,"99") + " - " FORMAT "X(4)" 
            LC_LINE1                            AT 34 FORMAT "X(50)"
            LC_LINE2                            AT 34 FORMAT "X(50)"
            LC_LINE3                            AT 34 FORMAT "X(50)"
            SKIP(1)
    WITH FRAME REP-D200 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME REP-D200.    
RETURN "".
END.

{insur\reports\TchAgnt.i}     /* Agent's Information */
{insur\reports\TchPrem.i}     /* Premium Ventilation */
{insur\reports\TchCovr.i}     /* Insurance Covers    */
{insur\reports\TchComp.i}     /* Policy Components   */
                              /* SUBJECT MATTER ASSURED */
{insur\reports\TchGSMA.i}        /* General SMA         */
{insur\reports\TchPA.i}          /* Personal Accident   */
{insur\reports\TchMED.i}         /* Individual Medical  */
{insur\reports\TchMotor.i}       /* Motor Insurance     */
{insur\reports\TchLife.i}        /* Technical Life      */

{insur\reports\TchRIFac.i}    /* Reinsurance Data    */

/**************************** MISC. PROCEDURES ********************************/

PROCEDURE AGENT-PIN:
DEF OUTPUT PARAMETER    PI-PIN AS INT   NO-UNDO.
   LC_AGTBRD = "".
   FIND AGENTS WHERE AGENTS.AGT_CODE = POLCOM.AGT_CODE NO-LOCK NO-ERROR.
   IF AVAILABLE AGENT THEN DO:
      ASSIGN PI-PIN = AGENTS.PIN.
             LC_BORDERAU_AGT = AGENTS.BORDERAU_AGT.
      IF AGENTS.BORDERAU_AGT <> "" THEN DO:
         RUN lib\GetAName.p (AGENTS.BORDERAU_AGT, no, OUTPUT LC_AGTBRD).      
      END.
      ELSE DO:  
        LC_AGTBRD = "Self".   
      END.
   END.
RETURN "".
END PROCEDURE.

PROCEDURE NEW-PAGE:
 PAGE STREAM R-STREAM.
 LI_PageNo = LI_PageNo + 1.
 DISPLAY STREAM R-STREAM 
         CAPS(GC_CoName)  AT {&L-MARGIN}  FORMAT "X(45)"
         LC_OptLabel      AT  61 FORMAT "X(30)"
         "Date:"          TO 105
         TODAY            FORMAT "99/99/9999" 
         LC_OptLine       AT  61 FORMAT "X(30)"
         "User:"          TO 105 WHEN NOT LL_ExternalCopy
         TRIM(STRING(POLCOM.USER_NO,">>>>>9")) FORMAT "X(6)" WHEN NOT LL_ExternalCopy
         " L" + STRING(POLCOM.UWLevel,"9") FORMAT "X(3)" WHEN NOT LL_ExternalCopy
         TRIM(LC_STRING) + " " +       
         POLCOM.PRODUCT + "/" + TRIM(STRING(POLCOM.POLICY_NO)) +
          (IF POLCOM.Endors_No = 0 THEN "" 
              ELSE ("/" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>>"))))
              AT {&L-MARGIN}  FORMAT "X(31)"
         "   S/N:"  TRIM(STRING(POLCOM.POL_SERNO)) FORMAT "X(9)"
         " C/Y:"   LC_CUR1  FORMAT "X(4)"
         "Page:" TO 105
            TRIM(STRING(LI_PageNo,">>9")) FORMAT "X(3)" 
         LC_Fill AT {&L-MARGIN} FORMAT "X(107)"
         SKIP
    WITH FRAME DUMMY-FRAME1 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME  DUMMY-FRAME1.
RETURN "".
END PROCEDURE.

PROCEDURE NEW-PAGE-COV:
 IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 5) THEN RUN NEW-PAGE.
 DISPLAY STREAM R-STREAM        
         "INSURANCE COVERS" AT {&L-MARGIN}
         "================" AT {&L-MARGIN}
         "NO SEQ COVER DESCRIPTION                        SUM INSURED   RATE/MIL ANNUAL PREMIUM DEDUCTIBLE MIN.DEDCT" AT {&L-MARGIN}
         "-- --- ----- ------------------------------ --------------- - -------- -------------- ---------- ---------" AT {&L-MARGIN}
    WITH FRAME DUMMY-FRAME2 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME  DUMMY-FRAME2.
RETURN "".
END PROCEDURE.

PROCEDURE NEW-PAGE-SPCL:
 IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 5) THEN RUN NEW-PAGE.
 DISPLAY STREAM R-STREAM        
         SKIP(1)
         "POLICY COMPONENTS"         AT {&L-MARGIN}
         "================="         AT {&L-MARGIN}
   WITH FRAME DUMMY-FRAME3 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME DUMMY-FRAME3.
RETURN "".
END PROCEDURE.

PROCEDURE NEW-PAGE-FAC:
 IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 5) THEN RUN NEW-PAGE.
 DISPLAY STREAM R-STREAM        
      SKIP(1)
      "FACULTATIVE INFORMATION" AT {&L-MARGIN}
      "=======================" AT {&L-MARGIN}
    WITH FRAME DUMMY-FRAME4 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME DUMMY-FRAME4.
RETURN "".
END PROCEDURE.

PROCEDURE NEW-PAGE-SMA:
 IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 5) THEN RUN NEW-PAGE.
 DISPLAY STREAM R-STREAM        
         SKIP(1)
         "SUBJECT MATTER INSURED"    AT {&L-MARGIN}
         "NO."                       WHEN POLCOM.Nbr_Risks > 1
          STRING(POLSMA.SMA_NO,">9") WHEN POLCOM.Nbr_Risks > 1
          (IF POLCOM.Nbr_Risks > 1 
              THEN "============================="
              ELSE "======================") FORMAT "X(34)"  AT {&L-MARGIN}
    WITH FRAME DUMMY-FRAME5 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME DUMMY-FRAME5.
RETURN "".
END.

PROCEDURE LAST-LINE:
  DISPLAY STREAM R-STREAM 
          SKIP(2)
          "#PRINTED PAGES:" AT 1 
          TRIM(STRING(LI_PageNo,">>9")) FORMAT "X(3)"
          "SIGNED BY: _________________________________" TO 116
     WITH FRAME DUMMY-FRAME6 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
  DOWN STREAM R-STREAM WITH FRAME DUMMY-FRAME6.
RETURN "".
END PROCEDURE.

PROCEDURE NEW-PAGE-RNW:
 IF LINE-COUNTER(R-STREAM) >= (LI_PageSize - 5) THEN RUN NEW-PAGE.
 DISPLAY STREAM R-STREAM        
         "RENEWAL NOTES" AT {&L-MARGIN}
         "=============" AT {&L-MARGIN}
    WITH FRAME DUMMY-FRAME-RNW WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
 DOWN STREAM R-STREAM WITH FRAME DUMMY-FRAME-RNW.
RETURN "".
END PROCEDURE.
