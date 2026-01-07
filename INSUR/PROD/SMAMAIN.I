/* *************************************************************************    
       File: insur\prod\SMAMAIN.i
    Purpose: MAIN-BLOCK Housekeeping Code for all SMA programs based on a
             Strategy Like MV or PA 

      Notes: This Library assumes the followings:
             1) includes the file insur\prod\SMALIB.i
             2) MAIN-FRAME Contains an EDITOR Named LC_Message that will
                display any u/writing Errors/Warnings
             3) MAIN-FRAME Contains an INTEGER FILL-IN named LI_NbrErr that
                hold and display the Nbr. of u/w Errors.
             4) The Calling Program contains the following INTERNAL 
                PROCEDUREs of its own.
             Procedure           Purpose
             ------------------  -------
             CreateRecord        - Create the {PRODUCT-TABLE} Record when this
                                   record is Not Found (Case of a NEW).
             InitializeVariables - Initialise Strategy Variables.
             SaveRecord (*)      - Save the data to the {PRODUCT-TABLE} Record 
             
         (*) - This Procedure may have a different name but for consitency let's
               try not to change it,
             - This Procedure MUST RUN the following 2 PROCEDURES using the
               Code Structure below:
               
               DO ON ERROR  UNDO, RETURN "ERROR"
                  ON ENDKEY UNDO, RETURN "ERROR"
                  ON STOP   UNDO, RETURN "ERROR"
                  ON QUIT   UNDO, RETURN "ERROR"
                  WITH FRAME MAIN-FRAME:
                  
                  ASSIGN {&LIST-2}
                         XLC_Message = LC_Message.
                  ASSIGN .... your shot
                  ...etc...
                  
                  /* Update ALL Sections that HOLD a COVER Code using */
                  RUN SetCover (<Section>, <SumInsured>, <Rate>, <Premium>).
                  RUN SetCover (<Section>, <SumInsured>, <Rate>, <Premium>).
                  etc...

                  RUN CreateCovers.
                  
                  RUN UpdateError.
                  IF RETURN-VALUE = "ERROR" THEN
                     UNDO, RETURN "ERROR".
                  RETURN "".
               END.  
               END PROCEDURE.
************************************************************************* */
RUN lib\GetParam.p ("_SYSTEM.INI", "_DOCUMENTS-DIR", OUTPUT LC_Directory).
ASSIGN LC_Directory = LC_Directory + "\Insur\" + GC_CoDir + "\Worddoc\".

ASSIGN XLC_CCurCode = SYSENV.Budget_Cur.
IF POLCOM.Src_of_Bus = "1" THEN
   ASSIGN XLI_RoundUp = 0.
ELSE DO:
  /*insur\GetRound.i POLCOM.Cur_Code XLI_RoundUp */
  ASSIGN XLI_RoundUP = POLCOM.RoundTo.
END.

ASSIGN POLCOM-RECID    = RECID(POLCOM)
       LI_Work         = POLCOM.Policy_Seq MODULO 100
       XLL_Proposal    = (POLCOM.Rec_Type = "0")
       XLL_Amendment   = (POLCOM.Rec_Type <> "1") AND (LI_Work > 0)
       XLL_Renewal     = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0)
       XLI_PolicyYear  = POLCOM.Policy_Seq / 100.

IF XLL_Proposal THEN
   ASSIGN XLD_CYDate   = TODAY
          XLD_RIDate   = POLCOM.Inception.
ELSE
   IF XLL_Amendment THEN
      ASSIGN XLD_CYDate   = POLCOM.EndInception
             XLD_RIDate   = POLCOM.EndInception.
   ELSE
      ASSIGN XLD_CYDate   = POLCOM.Issued
             XLD_RIDate   = POLCOM.Inception.

/* Check Old System Policy Rates Date */
IF POLCOM.OldSystem THEN DO:
   FIND CYRATES WHERE CYRATES.Fiscal_Year = STRING(YEAR(XLD_CYDate),"9999")
                  AND CYRATES.Cur_Code    = POLCOM.Cur_Code 
                  AND CYRATES.Cur_Month   = Month(XLD_CYDate) NO-LOCK NO-ERROR.
   IF NOT AVAILABLE CYRATES THEN DO:
      IF P_Action <> "View" THEN 
         MESSAGE "No C/Y Rates were Found for:" XLD_CYDate SKIP(1)
                 "Today's Rates are Considered." SKIP
            VIEW-AS ALERT-BOX WARNING.
      ASSIGN XLD_CYDate = TODAY.
   END.
END.


RUN insur\prod\CRCVRate.p (BUFFER POLCOM, XLD_RIDate). 
ASSIGN LC_ProdKey     = {&TEMPLATE-KEY}
       LC_ProdStr     = "_(" + LC_ProdKey + ")" + 
                        PRODUCT.Product + 
                        (IF cFleetStr <> "" THEN ("-" + cFleetStr) ELSE "") +
                        "-" + STRING(PRODSTR.Str_No,"9999")
       LC_Lang        = POLCOM.Lang
       LC_Product     = PRODUCT.Prod_Desc
       LI_PIN         = POLCOM.PIN
       LL_Offer       = (POLCOM.InsPIN = LI_OfferPIN)
       LC_PINName     = POLCOM.PolicyName. /*
       P_Action       = (IF LI_UWLevel = 0 THEN "View" ELSE P_Action). */

/*  Get Policy C/Y Desc & Rate *************/
    RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN XLC_PolCurDesc = ENTRY(2,LC_Work).
    RUN lib\GetCYRat.p (XLD_CYDate, POLCOM.Cur_Code, OUTPUT XLD_PolCurRate).

/*  Get Product Limits C/Y Desc & Rate *************/
    RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
    ASSIGN XLC_LimCurDesc = ENTRY(2,LC_Work).
    RUN lib\GetCYRat.p (XLD_CYDate, PRODUCT.Cur_Code, OUTPUT XLD_LimCurRate).

/*  Get Budget C/Y Desc & Rate *************/
    RUN lib\GetCYDes.p  (XLC_CCurCode, no, OUTPUT LC_Work).
    ASSIGN XLC_CCurDesc = ENTRY(2,LC_Work).
    RUN lib\GetCYRat.p (XLD_CYDate, XLC_CCurCode, OUTPUT XLD_CCurRate).

/*  Create TEMP-TABLE Strategy File & Initialize Variables *************/
    RUN insur\tech\BuildStr.p (LC_ProdKey, LC_ProdStr).
    RUN InitialiseVariables.

/*  Get POLSPCL Error Record 0 ******/
    FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                   AND POLSPCL.RecType   = "9"   /* Error */
                   AND POLSPCL.RecNo     = 0 NO-LOCK NO-ERROR.
    IF AVAILABLE POLSPCL THEN
       ASSIGN XLC_Message = POLSPCL.Details.
    ELSE
       ASSIGN XLC_Message = "".

   IF PRODUCT.Beneficiary THEN DO:
      /*  Get Beneficiary Record if Required ***/
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType     = "8"   /* Beneficiary */
                     AND POLSPCL.RecNo       = 1 NO-LOCK NO-ERROR.       
      IF AVAILABLE POLSPCL THEN
         ASSIGN XLC_Beneficiary = POLSPCL.Details.
      ELSE
         ASSIGN XLC_Beneficiary = "".
   END.
    
    
/*  SEEK SMA Record or Create it if NEW *************/
   &IF DEFINED(MEDICAL) NE 0 &THEN
    IF P_Action = "View" THEN 
       FIND MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                      AND MSMADEP.Policy_No = POLCOM.Pol_SerNo 
                      AND MSMADEP.CertNo    = 0
                      AND MSMADEP.Dep_no    = 0
                      AND MSMADEP.RecType   = "1" NO-LOCK NO-ERROR.
    ELSE
       FIND MSMADEP WHERE MSMADEP.Product   = POLCOM.Product
                      AND MSMADEP.Policy_No = POLCOM.Pol_SerNo 
                      AND MSMADEP.CertNo    = 0
                      AND MSMADEP.Dep_no    = 0
                      AND MSMADEP.RecType   = "1" EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   &ELSE
    
       &IF DEFINED(GROUPPA) NE 0 &THEN
         IF P_Action = "View" THEN 
            FIND PSMADEP WHERE PSMADEP.Pol_Serno = Polcom.Pol_Serno
                           AND PSMADEP.Pin       = Polcom.InsPin
                           NO-LOCK NO-ERROR.
         ELSE
             FIND PSMADEP WHERE PSMADEP.Pol_Serno = Polcom.Pol_Serno
                            AND PSMADEP.Pin       = Polcom.InsPin
                            EXCLUSIVE-LOCK NO-WAIT NO-ERROR.

       &ELSE
       
            IF P_Action = "View" THEN 
                FIND {&PRODUCT-TABLE} WHERE {&PRODUCT-TABLE}.Pol_SerNo = POLCOM.Pol_SerNo 
                                        NO-LOCK NO-ERROR.
            ELSE
               FIND {&PRODUCT-TABLE} WHERE {&PRODUCT-TABLE}.Pol_SerNo = POLCOM.Pol_SerNo 
                                       EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       &ENDIF
   &ENDIF
   
    
    IF NOT AVAILABLE {&PRODUCT-TABLE} THEN DO:
       CASE P_Action:
            WHEN "View" THEN DO:
                 MESSAGE "Subject Matter Assured Record Not Found!"
                    VIEW-AS ALERT-BOX ERROR.
                 RETURN "ERROR".
             END.
            OTHERWISE DO:
                &IF DEFINED(MEDICAL) NE 0 &THEN
                   IF LOCKED MSMADEP THEN DO:
                &ELSE
                   &IF DEFINED(GROUPPA) NE 0 &THEN
                      IF LOCKED PSMADEP THEN DO:
                   &ELSE
                      IF LOCKED {&PRODUCT-TABLE} THEN DO:
                   &ENDIF
                &ENDIF
                    MESSAGE "Record is Currently Locked by another user," SKIP
                            "       Please try sometimes later." SKIP(1)
                       VIEW-AS ALERT-BOX INFORMATION.
                    RETURN "ERROR".
                 END.
                 RUN CreateRecord.
             END.
       END CASE.
    END.

/* eof insur\prod\SMAMain.i */
