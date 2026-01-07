/*should be under insur/" and it will be identical to the bancassurance procedure*/
DEF INPUT PARAMETER LI_PolSerno AS INT NO-UNDO.

DEF NEW SHARED VAR LL_CanEdit       AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_1UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_2UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LL_3UWMember     AS LOG  NO-UNDO.
DEF NEW SHARED VAR LI_UWLevel       AS INT  NO-UNDO.
DEF NEW SHARED VAR lMainFleet AS LOG NO-UNDO.
DEF NEW SHARED VAR lFleetMbr AS LOG NO-UNDO.
DEF NEW SHARED VAR cFleetMain AS CHAR NO-UNDO.
DEF NEW SHARED VAR cFleetStr AS CHAR NO-UNDO.
DEF NEW SHARED VAR iFleetStrNo AS INT NO-UNDO.
DEF NEW SHARED VAR cFleetPaySchedule AS CHAR NO-UNDO.

DEF VAR LL_FleetPolicy AS LOG NO-UNDO INIT no. 
DEF VAR LI_UwLvl       AS INT NO-UNDO INIT 3.

DEF VAR POLCOM-RECID    AS RECID NO-UNDO.
DEF VAR ORGPOL-RECID    AS RECID NO-UNDO.

DEF VAR LC_Action       AS CHAR  NO-UNDO.
DEF VAR LC_HolderSex    AS CHAR  NO-UNDO.
DEF VAR LI_Errors       AS INT   NO-UNDO.
DEF VAR LC_Errors       AS CHAR  NO-UNDO.
DEF VAR LD_WDate        AS DATE  NO-UNDO.
DEF VAR LC_PolStatus    AS CHAR  NO-UNDO.
DEF VAR LL_CanEditName  AS LOG   NO-UNDO.
DEF VAR LL_CanEditAgent AS LOG   NO-UNDO.
DEF VAR LL_CanPrint     AS LOG   NO-UNDO.

DEF VAR LL_Proposal   AS LOG   NO-UNDO.
DEF VAR LL_Renewal    AS LOG   NO-UNDO.
DEF VAR LD_PolCurRate AS DEC   NO-UNDO.
DEF VAR LD_LimCurRate AS DEC   NO-UNDO.
DEF VAR LC_LimCurCode AS CHAR  NO-UNDO.
DEF VAR LD_StpRate    AS DEC   NO-UNDO.
DEF VAR LD_TaxRate    AS DEC   NO-UNDO.
DEF VAR LD_1CopyLC    AS DEC   NO-UNDO.
DEF VAR LI_RoundUp    AS INT   NO-UNDO.
DEF VAR LD_CYDate     AS DATE  NO-UNDO.
DEF VAR LI_Insured    AS INT   NO-UNDO.

DEF VAR LC_Pyramid    AS CHAR  NO-UNDO.
DEF VAR LC_FrqList    AS CHAR  NO-UNDO.
DEF VAR LD_Com1Rate   AS DEC   NO-UNDO.
DEF VAR LI_Com2Period AS INT   NO-UNDO.
DEF VAR LD_Com2Rate   AS DEC   NO-UNDO.
DEF VAR LI_Com3Period AS INT   NO-UNDO.
DEF VAR LD_Com3Rate   AS DEC   NO-UNDO.

DEF VAR LL_OldSMA     AS LOG   NO-UNDO.
DEF VAR LL_OldSpcl    AS LOG   NO-UNDO.
DEF VAR LL_OldUWReq   AS LOG   NO-UNDO.
DEF VAR LL_OldRICess  AS LOG   NO-UNDO.
DEF VAR LL_OldFaCess  AS LOG   NO-UNDO.

DEF VAR LL_ProductSMA AS LOG   NO-UNDO.
DEF VAR LL_Marine     AS LOG   NO-UNDO.
DEF VAR LL_OpenCover  AS LOG   NO-UNDO.
DEF VAR LI_RoundFixed AS INT   NO-UNDO.
DEF VAR LC_OrgAgent   AS CHAR  NO-UNDO.
DEF VAR LC_OrgIntro   AS CHAR  NO-UNDO.
DEF VAR LC_OrgName    AS CHAR  NO-UNDO.
DEF VAR LI_OrgIns     AS INT   NO-UNDO.

DEF VAR LL_1stTimeSpcl AS LOG   NO-UNDO.
DEF VAR LL_Certificate AS LOG   NO-UNDO.

DEF VAR SLC_Lang           LIKE POLCOM.Lang NO-UNDO.
DEF VAR SLD_Inception      LIKE POLCOM.Inception NO-UNDO.
DEF VAR SLD_Expiry         LIKE POLCOM.Expiry NO-UNDO.
DEF VAR SLC_Cur_Code       LIKE POLCOM.Cur_Code NO-UNDO.
DEF VAR SLI_InsPIN         LIKE POLCOM.InsPIN NO-UNDO.
DEF VAR SLI_Nbr_Copies     LIKE POLCOM.Nbr_Copies NO-UNDO.
DEF VAR SLI_Nbr_Risks      LIKE POLCOM.Nbr_Risks NO-UNDO.
DEF VAR SLL_PropSigned     LIKE POLCOM.PropSigned NO-UNDO.
DEF VAR SLD_FirstInception LIKE POLCOM.FirstInception NO-UNDO.
DEF VAR SLD_Next_Premium   LIKE POLCOM.Next_Premium NO-UNDO.
DEF VAR SLI_Und_Yr         LIKE POLCOM.Und_Yr NO-UNDO.
DEF VAR SLC_Src_of_Bus     LIKE POLCOM.Src_of_Bus NO-UNDO.
DEF VAR SLD_AB_Share       LIKE POLCOM.AB_Share NO-UNDO.
DEF VAR SLC_AB_Ref         LIKE POLCOM.AB_Ref NO-UNDO.
DEF VAR SLC_Pay_Frq        LIKE POLCOM.Pay_Frq NO-UNDO.
DEF VAR SLC_Agt_Code       LIKE POLCOM.Agt_Code NO-UNDO.
DEF VAR SLC_Agt_Area       LIKE POLCOM.Agt_Area NO-UNDO.
DEF VAR SLC_Agt_Type       LIKE POLCOM.Agt_Type NO-UNDO.
DEF VAR SLI_Level          LIKE POLCOM.Level NO-UNDO.
DEF VAR SLD_Com1_Rate      LIKE POLCOM.Com1_Rate NO-UNDO.
DEF VAR SLD_Com2_Rate      LIKE POLCOM.Com2_Rate NO-UNDO.
DEF VAR SLI_Com2_Period    LIKE POLCOM.Com2_Period NO-UNDO.
DEF VAR SLD_Com3_Rate      LIKE POLCOM.Com3_Rate NO-UNDO.
DEF VAR SLI_Com3_Period    LIKE POLCOM.Com3_Period NO-UNDO.
DEF VAR SLI_Acc_PIN        LIKE POLCOM.Acc_PIN NO-UNDO.
DEF VAR SLC_PremFormat     LIKE POLCOM.PremFormat NO-UNDO.
DEF VAR SLC_PolicyName     LIKE POLCOM.PolicyName NO-UNDO.
DEF VAR SLD_ChangeDate     LIKE POLCOM.Change_Date NO-UNDO.
DEF VAR SLL_CoInsurance    AS LOG  NO-UNDO.

DEF VAR LI_MaxPolicyPeriod AS INT  NO-UNDO.
DEF VAR LC_Program         AS CHAR          NO-UNDO.
DEF VAR LC_OldAction       AS CHAR          NO-UNDO.

DEF VAR LL_OldSystem       AS LOG           NO-UNDO.

DEF VAR LD_AmendPrem       AS DEC           NO-UNDO.
DEF VAR LL_OCAmendment     AS LOG           NO-UNDO.
DEF VAR LL_Amendment       AS LOG           NO-UNDO.
DEF VAR LI_InceptBack      AS INT           NO-UNDO.
DEF VAR LL_PremiumPressed  AS LOG           NO-UNDO.

DEF VAR LI_SubSerNo        AS INT           NO-UNDO.
DEF VAR LC_DocType         AS CHAR          NO-UNDO.
DEF VAR LL_ReadyToIssue    AS LOG           NO-UNDO.
DEF VAR LL_IssueEdited     AS LOG           NO-UNDO.
DEF VAR LI_RoundPolCur     AS INT           NO-UNDO.
DEF VAR LI_CurDec          AS INT           NO-UNDO.
DEF VAR LI_LCDec           AS INT           NO-UNDO.

DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DEF VAR LC_Eagle     AS CHAR NO-UNDO.

DEF VAR LI_StpFrq       AS INT  NO-UNDO.
DEF VAR LI_TaxFrq       AS INT  NO-UNDO.
DEF VAR LC_Refund       AS CHAR NO-UNDO.
DEF VAR LD_WHAmtFC      AS DEC  NO-UNDO.
DEF VAR LD_WHAmtLC      AS DEC  NO-UNDO.
DEF VAR LC_Product      AS CHAR NO-UNDO.

DEF VAR LL_Package           AS LOG          NO-UNDO.
DEF VAR LL_MainFleet         AS LOG  INIT NO NO-UNDO.
DEF VAR cPackageMain         AS CHAR         NO-UNDO.  /* Main Product in a Package */
DEF VAR iStrNo               AS INT          NO-UNDO.
DEF VAR iPackNbrPol          AS INT          NO-UNDO.
DEF VAR iPackageSerNo        AS INT          NO-UNDO.  /* Package Main Policy SerNo */
DEF VAR cMainPolicy          AS CHAR         NO-UNDO. /* as Product/PolicyNo */
DEF VAR nPackageProposals    AS INT          NO-UNDO.
DEF VAR iPackComboIndex      AS INT          NO-UNDO.
DEF VAR LL_PartiallyIssued   AS LOG          NO-UNDO.
DEF VAR LL_CompulsoryPackage AS LOG          NO-UNDO.
DEF VAR LL_RIAmendment       AS LOG          NO-UNDO.
DEF VAR cEntryRecType        AS CHAR         NO-UNDO.
DEF VAR LL_TPPROD            AS LOG          NO-UNDO.
DEF VAR cProdStr             AS CHAR         NO-UNDO.
DEF VAR cProdName            AS CHAR         NO-UNDO.

DEF BUFFER B-POLCOM  FOR POLCOM.
DEF BUFFER B-CESSION FOR CESSION.
DEF BUFFER B-PRODSTR FOR PRODSTR.
DEF BUFFER B-PRODUCT FOR PRODUCT.
DEF BUFFER E-POLCOM  FOR POLCOM.
DEF BUFFER R-POLCOM  FOR POLCOM.
DEF NEW SHARED TEMP-TABLE P-FACESS NO-UNDO LIKE FACESS.

DEF VAR LC_Entity       AS CHAR NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LL_Work         AS LOG  NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR LD_RIPrmDif     AS DEC  NO-UNDO.
DEF VAR LC_CurCode      AS CHAR NO-UNDO.
DEF VAR LI_PIN          AS INT  NO-UNDO.
DEF VAR LC_PinName      AS CHAR NO-UNDO.
DEF VAR LC_InsuredName  AS CHAR NO-UNDO.
DEF VAR LC_GCondRef     AS CHAR NO-UNDO.
DEF VAR P_Action        AS CHAR NO-UNDO INIT "Edit".
DEF VAR cWebMsg         AS CHAR NO-UNDO.


{incl\OfferPIN.i}
{INCL\SYSVar.i}
{incl\GetProg.i}
/* MESSAGE "...insur\IssueProposal.p (" + STRING(LI_PolSerno) + ")".* marie */
    
FIND polcom WHERE polcom.pol_serno = LI_PolSerno NO-ERROR.
IF NOT AVAILABLE POLCOM THEN DO:
   /*cWebMsg = "Policy s/n: " + TRIM(STRING(LI_PolSerNo)) + " was Not Found!".
   MESSAGE cWebMsg.*/
   RETURN "ERROR".
END.

RUN SetTables.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".
RUN RenewalStatus.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN  LC_Entity = (IF LL_Amendment OR LL_OCAmendment
                    THEN "Endorsement" 
                    ELSE (IF LL_Certificate THEN "Certificate" ELSE "Policy"))
       LC_Entity = (IF LL_OldSystem THEN "Old Policy" ELSE LC_Entity).

RUN CheckUndYear.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ASSIGN LC_Program = (IF LL_Amendment OR LL_OCAmendment
                       THEN "insur\IssueAmd.p" 
                       ELSE (IF LL_Certificate THEN "insur\IssueCrt.p" 
                                               ELSE "insur\IssuePol.p"))
      LC_Program = (IF LL_OldSystem THEN "insur\IssuePol.p" ELSE LC_Program).
      LC_Program = GetProgram(LC_Program, GL_Develop).
      
IF LL_Amendment OR LL_OCAmendment THEN DO:
  RUN CheckRefund.
  IF RETURN-VALUE <> "" OR 
     LC_Refund = "4" THEN RETURN "ERROR".
END.
RUN CheckPackage.
IF RETURN-VALUE <> "" THEN RETURN "ERROR".

ISSUE-IT:
DO TRANSACTION 
  ON ERROR     UNDO ISSUE-IT,  RETURN "ERROR"
  ON ENDKEY    UNDO ISSUE-IT,  RETURN "ERROR"
  ON STOP      UNDO ISSUE-IT,  RETURN "ERROR"
  ON QUIT      UNDO ISSUE-IT,  RETURN "ERROR":
  FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID 
                  EXCLUSIVE-LOCK NO-ERROR.
  IF NOT AVAILABLE POLCOM THEN DO:
     RUN LockedMsg.
     UNDO ISSUE-IT, RETURN "ERROR".
  END.
  
  POLCOM.PolicySigned = (IF GC_CODIR = "ADIR" AND LL_Renewal THEN NO ELSE YES).	 

  FIND product WHERE product.product = polcom.product  NO-LOCK NO-ERROR.
  IF NOT AVAILABLE product THEN DO:
    cWebMsg = "Could not find Product".
    MESSAGE cWebMsg.
    UNDO ISSUE-IT, RETURN cWebMsg.
  END.
  FIND prodstr WHERE prodstr.product = cProdStr 
                 AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE prodstr THEN DO:
    cWebMsg = "Could not find Prodstr".
    MESSAGE cWebMsg.
    UNDO ISSUE-IT, RETURN cWebMsg.
  END.
  FIND sysenv  WHERE sysenv.Co_No    = GC_CoNo         NO-LOCK NO-ERROR.
  IF NOT AVAILABLE sysenv THEN DO:
    cWebMsg = "Could not find sysenv".
    MESSAGE cWebMsg.
    UNDO ISSUE-IT, RETURN cWebMsg.
  END.
  RUN CheckAddress.
  /*MESSAGE "RETURN-VALUE " RETURN-VALUE.*/
  IF RETURN-VALUE <> "" THEN UNDO ISSUE-IT, RETURN "ERROR".
  IF LI_UWLevel = 3 THEN DO:
     RUN CheckWarnings.
     IF RETURN-VALUE <> "" THEN UNDO ISSUE-IT, RETURN "ERROR".
  END.
  /* cWebMsg = "Issuing Policy - Please wait...".
  MESSAGE cWebMsg.
  */
                    
  IF LL_Amendment OR
     LL_OCAmendment THEN DO:
     LD_AmendPrem = ROUND(DECIMAL(ENTRY(1,POLCOM.EndPrem)), LI_CurDec).
     RUN insur\RIAmend.p (BUFFER POLCOM, BUFFER PRODUCT, LD_AmendPrem, 
                          yes, OUTPUT LD_RIPrmDif).
     IF RETURN-VALUE = "ERROR" THEN DO:
        cWebMsg = "Error from insur\RIAmend.p".
        MESSAGE cWebMsg.
        UNDO ISSUE-IT, RETURN cWebMsg.
     END.
  END.

  IF LL_Amendment OR
     LL_OCAmendment THEN DO:
     RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT, 
                            BUFFER PRODSTR, BUFFER SYSENV,
                            LD_WHAmtFC, LD_WHAmtLC, LC_Refund).
  END.
  ELSE DO: 
         RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT, 
                                BUFFER PRODSTR, BUFFER SYSENV).
     END.
  ASSIGN LC_Work = RETURN-VALUE.
  /*****ADDED to charge the amd cost on Adir for 'mba' having 'mbi' to be removed later***
  IF LL_Amendment OR LL_OCAmendment then do:
     IF GC_CODIR = "ADIR" AND POLCOM.PRODUCT = "MBA" THEN do:
	    run insur\MbaMbi.p(buffer polcom).
		if return-value <> "" then do:
		   cWebMsg = "Error: [" + return-value + "] Occured During the Issuing Process" +
					 " - Policy was NOT ISSUED.".
		   MESSAGE cWebMsg.
		   UNDO ISSUE-IT, RETURN "ERROR".
		end.
 	 end.
  end.
  *****************************/
  FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
  IF LC_Work = "" THEN DO:
  END.
  ELSE DO:
     cWebMsg = "Error: [" + LC_Work + "] Occured During the Issuing Process" +
             " - Policy was NOT ISSUED.".
     MESSAGE cWebMsg.
     UNDO ISSUE-IT, RETURN cWebMsg.
  END.
END.  /* End Transaction */

IF NOT LL_Amendment AND LL_Package THEN DO:
  ASSIGN nPackageProposals = nPackageProposals - 1
         cMainPolicy = TRIM(POLCOM.Product) + "/" + TRIM(STRING(POLCOM.Policy_No)).

  IF nPackageProposals = 0 THEN DO:
     ASSIGN LL_PartiallyIssued = NO
            cWebMsg = "The Complete Package is ISSUED.".
     MESSAGE cWebMsg.
  END.
  ELSE DO:
     ASSIGN cWebMsg = LC_Entity + " was ISSUED. Still to Issue Proposals: " + STRING(iPackNbrPol - nPackageProposals,">9")
            iPackComboIndex = (IF iPackComboIndex = iPackNbrPol 
                                  THEN 1
                                  ELSE (iPackComboIndex + 1)).
  END.
END.
ELSE DO:
  cWebMsg = LC_Entity + " was ISSUED.".
  /*MESSAGE cWebMsg.*/
END.

FIND polcom WHERE polcom.pol_serno = LI_PolSerno NO-ERROR.
cWebMsg = "Issue Proposal: next premium: " + string(POLCOM.Next_Premium, "99/99/9999").
/*MESSAGE cWebMsg.*/
/*
MESSAGE "after issue: gi_userno = " gi_userno.
MESSAGE "after issue: polcom.user_no = " polcom.USER_no.*/
RETURN "".



/***************************************internal procedures*************************************/
/***********************************************************************************************/

PROCEDURE SetTables:

ASSIGN POLCOM-RECID = RECID(POLCOM)
       LL_OldSMA = yes  
       LL_OldSpcl = yes  
       LL_OldUWReq = yes  
       LL_OldRICess = yes
       LL_OldFaCess = yes  
       LL_1stTimeSpcl = yes  
       LL_IssueEdited = no
       LC_Work = "SMA,SPCL,UWReq,RICess,FaCess"
       LI_MaxPolicyPeriod = 2  
       LL_MainFleet = no  
       LL_FleetPolicy = no 
       lMainFleet = no
       lFleetMbr = no  
       cFleetMain = "/"  
       cFleetStr = ""  
       iFleetStrNo = POLCOM.Str_No
       cProdStr = POLCOM.Product  
       iStrNo = POLCOM.Str_No 
       LL_CompulsoryPackage = no
       iPackNbrPol = 0  
       nPackageProposals = 0  
       LL_PartiallyIssued = no
       LL_RIAmendment = no.

IF NUM-ENTRIES(POLCOM.OtherData) > 5 THEN
   LL_RIAmendment = (ENTRY(5,POLCOM.OtherData) = "RI").
FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
ASSIGN LC_Product = PRODUCT.Prod_Desc
       LL_Marine = (PRODUCT.Category = "M")
       LL_OpenCover = PRODUCT.Open_Cover
       LL_Package = PRODUCT.Package
       cPackageMain = ""  
       iPackageSerNo = 0.
IF LL_Package THEN DO:
   ASSIGN cPackageMain = POLCOM.Product
          iPackageSerNo = POLCOM.Pol_SerNo.
   {insur\PackageMbr.i LL_Package}
   IF NOT LL_Package THEN ASSIGN cPackageMain = ""  iPackageSerNo = 0.
END.
ELSE DO:
   {insur\PackageMbr.i LL_Package}
END.
IF LL_Package /*AND CB_Product:LIST-ITEMS = "Empty"*/ THEN DO:
   FIND PACKAGES WHERE PACKAGES.Rec_Type = POLCOM.Rec_Type
                   AND PACKAGES.Product = POLCOM.Product
                   AND PACKAGES.Policy_No = POLCOM.Policy_No NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PACKAGES THEN RETURN "NO-PACK-REC".
   ASSIGN cMainPolicy = PACKAGES.MainPolicy
          LC_Work = ""  
          iPackNbrPol = 0  
          LI_Work = 0.
   FOR EACH PACKAGES WHERE PACKAGES.MainPolicy = cMainPolicy NO-LOCK:
       ASSIGN iPackNbrPol = iPackNbrPol + 1.
       IF PACKAGES.Rec_Type = "0" THEN DO:
          nPackageProposals = nPackageProposals + 1.
       END.
       IF PACKAGES.Product = POLCOM.Product AND
          PACKAGES.Policy_No = POLCOM.Policy_No THEN DO:
          LI_Work = iPackNbrPol.
       END.
       RUN lib\GetProd.p (PACKAGES.Product, no, OUTPUT cProdName).
       ASSIGN cProdName = REPLACE(cProdName, ",", " ")
              cProdName = REPLACE(cProdName, "-", " ")
              cProdName = REPLACE(cProdName, "/", " ").
       LC_Work = LC_Work + "," + TRIM(PACKAGES.Product) + "/" +
                     TRIM(STRING(PACKAGES.Policy_No)) + " - " + cProdName +
                     (IF PACKAGES.MainFlag = "0" 
                         THEN " (Main)"
                         ELSE "").
       IF PACKAGES.MainFlag = "0" THEN DO:
          cPackageMain = PACKAGES.Product.
          FIND B-PRODUCT WHERE B-PRODUCT.Product = cPackageMain NO-LOCK NO-ERROR.
          IF NOT AVAILABLE B-PRODUCT THEN RETURN "NO-MAIN-PRODUCT-" + cPackageMain.
          LL_CompulsoryPackage = PRODUCT.PackageCompulsory.
          IF LI_Work <> iPackNbrPol THEN DO:
             FIND B-POLCOM WHERE B-POLCOM.Rec_Type = PACKAGES.Rec_Type
                             AND B-POLCOM.Product  = PACKAGES.Product
                             AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK NO-ERROR.
             IF NOT AVAILABLE B-POLCOM THEN RETURN "NO-MAIN-PACK".
             ASSIGN iPackageSerNo = B-POLCOM.Pol_SerNo.
          END.
          ELSE DO:
             ASSIGN iPackageSerNo = POLCOM.Pol_SerNo.
          END.        
       END.
   END.
   ASSIGN LL_PartiallyIssued = (nPackageProposals > 0) AND (nPackageProposals <> iPackNbrPol)
          LC_Program = "insur\PSpcList.p".
          LC_Program = GetProgram(LC_Program, GL_Develop).
   RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, OUTPUT LC_WORK).
END.
ELSE DO:
   /*ASSIGN CB_Product:LIST-ITEMS = TRIM(POLCOM.Product) + "/" +
                        TRIM(STRING(POLCOM.Policy_No)) + " - " + LC_Product
          CB_Product = ENTRY(1, CB_Product:LIST-ITEMS).*/
END.
IF PRODUCT.FleetPolicy THEN DO:    /* Is it a Fleet Policy? */
   {insur\FleetPolicy.i LL_FleetPolicy}
   IF LL_FleetPolicy THEN DO:
      ASSIGN LL_MainFleet = yes  
             lMainFleet = yes.
      FIND FIRST FLEETPOL WHERE FLEETPOL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK NO-ERROR.
      IF NOT AVAILABLE FLEETPOL THEN "NO-MAIN-FLEET".
      ASSIGN cFleetStr = TRIM(STRING(FLEETPOL.Pol_SerNo))
             cProdStr = POLCOM.Product + "-" + cFleetStr
             iStrNo = FLEETPOL.Str_No.
   END.
   ELSE DO:
      RUN insur\GetFleetData.p (BUFFER POLCOM, OUTPUT lFleetMbr,
                                OUTPUT cFleetMain, OUTPUT cFleetStr, OUTPUT iFleetStrNo).
      
      IF RETURN-VALUE <> "" THEN RETURN "NO-FLEET-MAIN".
      ASSIGN LL_FleetPolicy = lFleetMbr.
     /*marie
      IF LL_FleetPolicy THEN DO:
         ASSIGN lMainFleet = no
                cProdStr = POLCOM.Product + "-" + cFleetStr
                iStrNo = iFleetStrNo.
         FIND FLEETPOL WHERE FLEETPOL.Pol_SerNo = INTEGER(cFleetStr) 
                         AND FLEETPOL.FleetSeq  = iFleetStrNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE FLEETPOL THEN RETURN "NO-FLEETMAIN".
         FIND R-POLCOM WHERE R-POLCOM.Pol_SerNo = FLEETPOL.Pol_SerNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE R-POLCOM THEN RETURN "NO-FLEET-POLCOM".
         cFleetPaySchedule = R-POLCOM.PaymentSchedule.
         /*IF FLEETPOL.PIN = 1 THEN
            LL_FleetPolicy:LABEL = "Fleet Tarif# " + TRIM(STRING(iFleetStrNo)) + " (" + cFleetMain + ")".*/
      END. End Marie*/
   END.
END.

FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
               AND POLSPCL.RecType   = "X"
               AND POLSPCL.RecNo     = 1 NO-LOCK NO-ERROR.
LL_OldSystem = (AVAILABLE POLSPCL AND 
                INTEGER(SUBSTR(ENTRY(1,POLSPCL.Details),12)) = POLCOM.Proposal).

IF LOOKUP(GC_Codir, "SNA,Nisr") > 0 THEN DO:
   FIND CODES WHERE CODES.Tbl_Name = "_LIFE-PRODUCTS"
                AND CODES.Code = "EAGLE" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN
      LC_Eagle = CODES.Eng_Full.
END.

IF POLCOM.OldSystem THEN DO:
   FIND CODES WHERE CODES.Tbl_Name = "_OLD-SYSTEM-PRODUCT"
                AND CODES.Code     = POLCOM.Product NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN DO:
      LC_Work = CODES.Frn_Full.
      ASSIGN LL_OldSMA    = (LOOKUP("SMA",    LC_Work) > 0)
             LL_OldSpcl   = (LOOKUP("Spcl",   LC_Work) > 0) OR
                            CAN-FIND(FIRST POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK)
             LL_OldUWReq  = (LOOKUP("UWReq",  LC_Work) > 0)
             LL_OldRICess = (LOOKUP("RICess", LC_Work) > 0)
             LL_OldFaCess = (LOOKUP("FaCess", LC_Work) > 0).
   END.
END.

RUN lib\GetParam.p ("_SYSTEM.INI", "INCEPTION-BACK-DATE", OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN LI_InceptBack = 60.
LI_InceptBack = INTEGER(LC_Work).
IF GC_CoDir = "nisr" THEN DO:
   RUN lib\SysParam.p ("_SYSTEM.INI", "MAX-POLICY-PERIOD", OUTPUT LC_Work).
   IF RETURN-VALUE = "" THEN LI_MaxPolicyPeriod = INTEGER(LC_Work).
END.
ELSE DO:
   RUN lib\SysParam.p ("_SYSTEM.INI", "_MAX-POLICY-PERIOD", OUTPUT LC_Work).
   IF RETURN-VALUE = "" THEN LI_MaxPolicyPeriod = INTEGER(LC_Work).

END.
FIND PERSONS WHERE PERSONS.PIN = POLCOM.PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "NO-POLCOM-PIN".
FIND PRODSTR WHERE PRODSTR.Product = cProdStr
               AND PRODSTR.Str_No  = iStrNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PRODSTR THEN DO: 
      MESSAGE "Product Strategy is not available ".
      RETURN "NO-PRODSTR-" + cProdStr + "-" + STRING(iStrNo,"9999").

  END.
ASSIGN LC_Pyramid     = PRODSTR.Pyr_ID
       LD_Com1Rate    = PRODSTR.Com1_Rate 
       LI_Com2Period  = PRODSTR.Com2_Period 
       LD_Com2Rate    = PRODSTR.Com2_Rate 
       LI_Com3Period  = PRODSTR.Com3_Period 
       LD_Com3Rate    = PRODSTR.Com3_Rate
       LL_Offer       = (LI_OfferPIN = POLCOM.PIN)
       LL_ProductSMA  = CAN-FIND(FIRST PRODSMA WHERE PRODSMA.Product = POLCOM.Product
                                                 AND PRODSMA.STR_NO  = POLCOM.STR_NO).
FIND SYSENV WHERE SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
  IF NOT AVAILABLE SYSENV THEN RETURN "ERROR".
  ASSIGN LI_Work    = INDEX("YHQM", SYSENV.Stamp_Frq)
         LI_StpFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1"))
         LI_Work    = INDEX("YHQM", SYSENV.Tax_Frq)
         LI_TaxFrq  = INTEGER(ENTRY(LI_Work, "12,6,3,1")).
RUN SetTaxRates.
RUN lib\GetCYDes.p ("01", no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".
ASSIGN LI_LCDec = INTEGER(ENTRY(3,LC_Work)).
RUN lib\GetCYDes.p (POLCOM.Cur_Code, no, OUTPUT LC_Work).
ASSIGN LC_CurCode = ENTRY(1,LC_Work)
       LI_CurDec  = INTEGER(ENTRY(3,LC_Work)).

IF POLCOM.Src_of_Bus = "1" THEN
   ASSIGN LI_RoundUp = 0
          LI_RoundFixed = LI_CurDec.
ELSE DO:
   /* insur\GetRound.i POLCOM.Cur_Code LI_RoundUp */
   ASSIGN LI_RoundUP = POLCOM.RoundTo.
   ASSIGN LI_RoundFixed = 2.
END.
RUN lib\GetCYDes.p (PRODUCT.Cur_Code, no, OUTPUT LC_Work).
 IF RETURN-VALUE = "ERROR" THEN RETURN "ERROR".

ASSIGN LC_LimCurCode    = ENTRY(1,LC_Work)
       LI_RoundPolCur   = INTEGER(ENTRY(3,LC_Work))
       LC_FrqList       = PRODSTR.Frq_List
       LI_PIN           = PERSONS.PIN
       LC_HolderSex     = PERSONS.Gender
       LC_PINName       = {incl\FullName.i}
       LI_Insured       = POLCOM.InsPIN
       LC_InsuredName   = ""
       LI_Work          = (POLCOM.Policy_Seq MODULO 100)
       LL_Renewal       = (POLCOM.Policy_Seq > 0) AND (LI_WORK = 0) AND NOT POLCOM.OldSystem
       LL_Proposal      = (POLCOM.Rec_Type = "0")
       LL_Amendment     = (LI_Work > 0) OR (LL_Renewal AND PRODUCT.Long_Term)
       LL_OCAmendment   = no
       LC_Work          = (IF LL_Proposal 
                              THEN (IF LL_Amendment 
                                       THEN "Policy Amendment" 
                                       ELSE (IF LL_Renewal 
                                                THEN "Policy Renewal"
                                                ELSE "New Business Proposal"))
                              ELSE (IF POLCOM.Rec_Type = "1"
                                       THEN "Most Recent Policy"
                                       ELSE "Policy History"))
       LD_CYDate        = (IF LL_Proposal THEN TODAY 
                              ELSE (IF POLCOM.Issued <> ? 
                                       THEN POLCOM.Issued
                                       ELSE POLCOM.Status_Date)).
IF LL_Marine AND LL_OpenCover THEN DO:
   ASSIGN LL_Amendment  = no
          LL_Renewal    = no
          LD_CYDate     = (IF LL_Proposal THEN TODAY ELSE POLCOM.Issued).
   IF POLCOM.Policy_Seq = 0 THEN
         ASSIGN LL_Certificate = no.
   ELSE DO:
      ASSIGN LL_Certificate = yes.
      IF CAN-FIND(B-POLCOM WHERE B-POLCOM.Rec_Type    = "1"
                             AND B-POLCOM.Product     = POLCOM.Product
                             AND B-POLCOM.Policy_No   = POLCOM.Policy_No
                             AND B-POLCOM.Policy_Seq  = POLCOM.Policy_Seq NO-LOCK)
         THEN LL_OCAmendment = yes.
   END.
END.

{insur\OldSysD.i P_Action}
RUN lib\GetCYRat.p (LD_CYDate, POLCOM.Cur_Code,  OUTPUT LD_PolCurRate).
RUN lib\GetCYRat.p (LD_CYDate, PRODUCT.Cur_Code, OUTPUT LD_LimCurRate).   

IF LI_Insured = LI_PIN THEN 
   LC_InsuredName = LC_PINName.
ELSE DO:
   IF LI_Insured > 0 THEN
      RUN lib\GetPName.p (LI_Insured, no, OUTPUT LC_InsuredName).
END.
IF LOOKUP(Gc_Codir,"SNA") = 0 THEN 
    RUN lib\GetGCond.p (POLCOM.Product, POLCOM.FirstInception, POLCOM.Inception, OUTPUT LC_GCondRef).
ELSE 
    RUN lib\GetGCond.p (POLCOM.Product, POLCOM.Inception, OUTPUT LC_GCondRef).
RUN lib\CanDoIt.p  ("PolCom",         "Edit_All",      OUTPUT LL_CanEdit).
RUN lib\CanDoIt.p  ("PolCom",         "EditName",      OUTPUT LL_CanEditName).
RUN lib\CanDoIt.p  ("PolCom",         "EditAgent",     OUTPUT LL_CanEditAgent).
RUN lib\CanDoIt.p  ("PolCom",         "CanPrint",      OUTPUT LL_CanPrint).
RUN lib\CanDoIt.p  ("UWREQ-1ST-GROUP", POLCOM.Product, OUTPUT LL_1UWMember).
RUN lib\CanDoIt.p  ("UWREQ-2ND-GROUP", POLCOM.Product, OUTPUT LL_2UWMember).
RUN lib\CanDoIt.p  ("UWREQ-3RD-GROUP", POLCOM.Product, OUTPUT LL_3UWMember).

IF LL_3UWMember      THEN LI_UWLevel = 3.
ELSE IF LL_2UWMember THEN LI_UWLevel = 2.
ELSE IF LL_1UWMember THEN LI_UWLevel = 1.
ELSE               ASSIGN LI_UWLevel = 0.

ASSIGN LL_CanEdit = LL_3UWMember OR LL_CanEdit
       LL_CanEditAgent = LL_3UWMember  OR LL_CanEditAgent
       LC_Action = (IF POLCOM.Rec_Type = "0" THEN P_Action ELSE "View")
       LI_UwLvl   = LI_UWLevel.
IF P_Action <> "View" THEN DO:
   IF LL_Amendment OR
      LL_Renewal THEN DO:
      ASSIGN LC_OrgAgent = POLCOM.Agt_Code
             LC_OrgName  = TRIM(POLCOM.PolicyName)
             LI_OrgIns   = POLCOM.InsPIN 
             LC_OrgIntro = POLCOM.IntrodAgt.
   END.
   ELSE DO:
      ASSIGN LC_OrgAgent = ""
             LC_OrgName  = TRIM(POLCOM.PolicyName)
             LI_OrgIns   = 0
             LC_OrgIntro = "".
   END.
   /*RUN SetPremiumPressed. 
   LL_PremiumPressed = (IF LL_Package THEN LL_PremiumPressed ELSE no).*/
END.
RETURN "".
END PROCEDURE.
/********end of SetTables************/

PROCEDURE RenewalStatus:
IF LL_Renewal AND
  POLCOM.Proposal > 0 THEN DO:
  IF POLCOM.Proposal = POLCOM.Policy_No OR
     POLCOM.Issued = ? THEN DO:
     cWebMsg = "This Policy Renewal Cannot be ISSUED from Here! USE the TENTATIVE Renewals Process Instead.".
     MESSAGE cWebMsg.
     RETURN "ERROR".
  END.
  IF POLCOM.Proposal = POLCOM.Endors_No THEN DO:
     cWebMsg = "This Policy Renewal Cannot be ISSUED From this Process!".
     MESSAGE cWebMsg.
     RETURN "ERROR".
  END.
END.

RETURN "".
END PROCEDURE.
/********end of RenewalStatus************/

PROCEDURE CheckUndYear:
DEF VAR LI_NewPath  AS INT NO-UNDO.
   IF POLCOM.OldSystem THEN RETURN "".
   IF LL_OpenCover AND POLCOM.Policy_Seq > 0 THEN RETURN "".
   IF LL_Renewal AND PRODUCT.Long_Term THEN RETURN "".
   IF LL_Renewal OR NOT LL_Amendment THEN LL_Work = no.
   ELSE DO:
      RETURN "".
   END.
   IF POLCOM.Und_Yr = YEAR(TODAY) THEN RETURN "".
   cWebMsg = "Risk was first written with U/year: " + STRING(POLCOM.Und_Yr,"9999") + "and, " +
             "since it'll be issued Today, U/year becomes: " + STRING(YEAR(TODAY), "9999") +
             "then of course, you need to RE-Write the Risk.".
   MESSAGE cWebMsg.
   /* UPDATE LL_Work.
   IF NOT LL_Work THEN RETURN "ERROR". */
   UPDATE-UYEAR:
   DO TRANSACTION
      ON ERROR  UNDO UPDATE-UYEAR, RETURN "ERROR"
      ON STOP   UNDO UPDATE-UYEAR, RETURN "ERROR"
      ON QUIT   UNDO UPDATE-UYEAR, RETURN "ERROR"
      ON ENDKEY UNDO UPDATE-UYEAR, RETURN "ERROR":

      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE POLCOM THEN DO:
         RUN LockedMsg.
         UNDO UPDATE-UYEAR, RETURN "ERROR".
      END.
      ASSIGN POLCOM.Und_Yr = YEAR(TODAY)
             POLCOM.Status_Code = "3"
             POLCOM.Status_Date = TODAY.

      FOR EACH CESSION WHERE CESSION.Product    = POLCOM.Product
                         AND CESSION.Policy_No  = POLCOM.Policy_No
                         AND CESSION.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK:
          RUN VALUE(GetProgram("insur\GetRISeq.p",Gl_Develop))(CESSION.Class_Code, TODAY, POLCOM.Und_Yr, OUTPUT LI_NewPath).
          IF RETURN-VALUE <> "" THEN UNDO UPDATE-UYEAR, RETURN "ERROR".
          FIND B-CESSION WHERE RECID(B-CESSION) = RECID(CESSION) 
                         EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-CESSION THEN DO:
             cWebMsg = "R/I Cessions are locked by another User. " +
                       "Operation was Aborted - Try sometimes later!".
             MESSAGE cWebMsg.
             UNDO UPDATE-UYEAR, RETURN "ERROR".
          END.
          ASSIGN B-CESSION.Path_Seq = LI_NewPath.
      END.
      RUN UpdatePremium.
      ASSIGN POLCOM.Status_Code = "3"
             POLCOM.Status_Date = TODAY.
      FIND POLCOM WHERE RECID(POLCOM) = POLCOM-RECID NO-LOCK NO-ERROR.
  END.

RETURN "ERROR".
END PROCEDURE.
/********end of CheckUndYear************/


PROCEDURE CheckRefund:
DEF VAR LD_WHStampsFC   AS DEC  NO-UNDO.
DEF VAR LD_WHStampsLC   AS DEC  NO-UNDO.
DEF VAR LD_WHTaxFC      AS DEC  NO-UNDO.
DEF VAR LD_WHTaxLC      AS DEC  NO-UNDO.
DEF VAR LI_RefundStp    AS INT  NO-UNDO.
DEF VAR LI_RefundTax    AS INT  NO-UNDO.
DEF VAR LL_RefundStp    AS LOG  NO-UNDO.
DEF VAR LL_RefundTax    AS LOG  NO-UNDO.
DEF VAR LD_OldCurRate   AS DEC  NO-UNDO.
DEF VAR LD_EndPrem      AS DEC  NO-UNDO.
DEF VAR LD_Issued       AS DATE NO-UNDO.
DEF VAR LC_RefProg      AS CHAR NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType = "P"
                  AND POLSPCL.RecNo = 1
                  AND POLSPCL.UserDefined = yes NO-LOCK NO-ERROR.
   IF NOT AVAILABLE POLSPCL THEN DO:
      cWebMsg = "Could not find Issued Premium Details!".
      MESSAGE cWebMsg.
      RETURN "ERROR".
   END.
   ASSIGN LD_EndPrem = DECIMAL(ENTRY(1, POLSPCL.Details, "|")) +
                       DECIMAL(ENTRY(2, POLSPCL.Details, "|"))
          LD_Issued  = DATE(ENTRY(2,POLCOM.EndPrem))
          LL_RefundStp = no
          LL_RefundTax = no
          LD_WHStampsFC = 0
          LD_WHStampsLC = 0
          LD_WHTaxFC    = 0
          LD_WHTaxLC    = 0
          LD_WHAmtFC    = 0
          LD_WHAmtLC    = 0.
          LC_Refund     = "".
   IF LD_EndPrem > 0 THEN RETURN "".
   IF GC_CoDir = "Nisr" THEN RETURN "".
   ASSIGN LC_RefProg = "lib\YRefund.p"
         LC_RefProg = GetProgram("lib\YRefund.p", GL_Develop).
   RUN VALUE(LC_RefProg) (LD_Issued, TODAY, LI_StpFrq, OUTPUT LL_RefundStp).
   RUN VALUE(LC_RefProg) (LD_Issued, TODAY, LI_TaxFrq, OUTPUT LL_RefundTax).
   IF LL_RefundTax AND LL_RefundStp THEN RETURN "".
   RUN lib\GetCYRat.p (LD_Issued, POLCOM.Cur_Code,  OUTPUT LD_OldCurRate).
   ASSIGN LD_EndPrem    = - LD_EndPrem
          LI_RefundStp  = (IF LL_RefundStp THEN 1 ELSE 0)
          LI_RefundTax  = (IF LL_RefundTax THEN 1 ELSE 0)
          LD_WHStampsFC = ROUND(LD_EndPrem * LD_StpRate / 100, LI_CurDec) * (1 - LI_RefundStp)
          LD_WHStampsLC = ROUND(LD_WHStampsFC * LD_OldCurRate,  LI_LCDec)
          LD_WHTaxFC    = ROUND(LD_EndPrem * LD_TaxRate / 100, LI_CurDec) * (1 - LI_RefundTax)
          LD_WHTaxLC    = ROUND(LD_WHTaxFC * LD_OldCurRate,  LI_LCDec)
          LD_WHAmtFC    = LD_WHStampsFC + LD_WHTaxFC
          LD_WHAmtLC    = LD_WHStampsLC + LD_WHTaxLC.
          /*LC_RefProg = GetProgram("insur\RfStpTax.w", GL_Develop).
   RUN VALUE(LC_RefProg) (BUFFER POLCOM, LC_AgentName, 
                          LD_EndPrem, LD_WHStampsFC, LD_WHTaxFC, POLCOM.Com1_Rate,
                          OUTPUT LC_Refund).
   IF LC_Refund > "2" THEN DO:
      ASSIGN LD_WHAmtFC = 0
             LD_WHAmtLC = 0.*/
   END.
RETURN "".
END PROCEDURE.

/********end of CheckRefund************/


PROCEDURE CheckPackage:
DEF VAR LL_Error AS LOG NO-UNDO.

IF NOT LL_Package THEN RETURN "".
   IF LL_Proposal AND
      POLCOM.Policy_Seq = 0 THEN DO:
      IF PRODUCT.Package THEN DO:
         LL_Error = no.
         FOR EACH PACKAGES WHERE PACKAGES.MainPolicyNo = cMainPolicy 
                             AND PACKAGES.MainFlag = "1" 
                             AND PACKAGES.Rec_Type = cEntryRecType NO-LOCK:
             FIND B-POLCOM WHERE B-POLCOM.Rec_Type = PACKAGES.Rec_Type
                             AND B-POLCOM.Product = PACKAGES.Product
                             AND B-POLCOM.Policy_No = PACKAGES.Policy_No NO-LOCK NO-ERROR.
             IF NOT AVAILABLE B-POLCOM THEN DO:
                cWebMsg = "Could Not Find Proposal Record for: " + TRIM(PACKAGES.Product) + "/" + TRIM(STRING(PACKAGES.Policy_No)).
                MESSAGE cWebMsg.
                RETURN "ERROR".
             END.
             IF B-POLCOM.Status_Code <> "9" THEN DO:
                cWebMsg = "Proposal: " + TRIM(PACKAGES.Product) + "/" + TRIM(STRING(PACKAGES.Policy_No)) +
                          " IS NOT READY FOR ISSUANCE - Status: " + B-POLCOM.Status_Code.
                MESSAGE cWebMsg.
                RETURN "ERROR".
             END.
             RUN CheckBRICessions.
             IF RETURN-VALUE <> "" THEN DO:
                cWebMsg = "Proposal: " + TRIM(PACKAGES.Product) + "/" + TRIM(STRING(PACKAGES.Policy_No)) +
                          " IS NOT READY FOR ISSUANCE - Incomplete R/I Cessions.".
                MESSAGE cWebMsg.
                RETURN "ERROR".
             END.
         END.
         RETURN "".
      END.
      FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = iPackageSerNo NO-LOCK NO-ERROR.
      IF B-POLCOM.Rec_Type = "0" OR
         B-POLCOM.Status_Code <> "I" THEN DO:
         cWebMsg = "This Proposal is a Child of Package Policy, " +
                   "and in order to issue this Proposal, the MAIN" +
                   "Proposal: " + cMainPolicy + "which MUST be ISSUED First!".
         MESSAGE cWebMsg.
         RETURN "ERROR".
      END.
   END.
RETURN "".
END PROCEDURE.
/********end of CheckPackage************/

PROCEDURE LockedMsg:
  cWebMsg =  "Policy Record is Currently Locked by Another User, Please, Try Sometimes Later".
  MESSAGE cWebMsg.
  FIND CURRENT POLCOM NO-LOCK NO-ERROR.
END PROCEDURE.
/********end of LockedMsg************/


PROCEDURE CheckAddress:

DEF VAR iAdrNo LIKE ADDRESS.Adr_Seq NO-UNDO.
DEF VAR iNbr AS INT NO-UNDO.
   IF POLCOM.Adr_Seq <> 0 OR LL_RIAmendment THEN RETURN "".
   ASSIGN iAdrNo = 0   iNbr = 0.
   FOR EACH ADDRESS WHERE ADDRESS.PIN = POLCOM.PIN NO-LOCK:
       ASSIGN iAdrNo = ADDRESS.Adr_Seq
              iNbr = iNbr + 1.
   END.
   IF iNbr = 1 THEN DO:
      ASSIGN POLCOM.Adr_Seq = iAdrNo.
      RETURN "".
   END.
   cWebMsg = "Legal Address is Still Undefined, " +
             "with Policyholder having " + TRIM(STRING(iNbr)) + " Address(es) Defined!".
   MESSAGE cWebMsg.
   RETURN "ERROR".
RETURN "".
END PROCEDURE.
/********end of CheckAddress************/


PROCEDURE CheckWarnings:

/*DEF VAR LL_Proceed AS LOG NO-UNDO.
   IF LOOKUP("Warnings",SEL-SPCL:LIST-ITEMS) > 0 THEN DO:
      LL_Proceed = no.
      MESSAGE "ATTENTION" GC_UserID SKIP(1)
              "Proposal Contains Warnings, that you need to Check!" SKIP(1)
              "Would you like to Proceed despite these Warnings?" SKIP(1)
         VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
        TITLE "Warnings Exist..."
       UPDATE LL_Proceed.
      IF NOT LL_Proceed THEN RETURN "ERROR".
      RUN DBSysLog IN DQ-LIB1 ("U/w", "3UW-Rules", 51,
               GC_UserID + " Issued Proposal despite Warning(s)").
   END.*/
RETURN "".
END PROCEDURE.
/********end of CheckWarnings************/


PROCEDURE SetTaxRates:

IF POLCOM.Computation THEN DO:      /* Tax Exempted */
  ASSIGN LD_TaxRate = 0.
END.
ELSE DO:
  {insur\GetStpTx.i "T" PRODSTR.Tax_RegNo   LD_TaxRate}
END.

IF POLCOM.StpExempt THEN DO:       /* Stamps Exempted */
  ASSIGN LD_StpRate = 0.
  IF LOOKUP(GC_CoDir, "Medgulf") > 0 THEN 
     ASSIGN LD_1CopyLC = SYSENV.LC_Fxd_Stp.
  ELSE 
     ASSIGN LD_1CopyLC = 0.
END.
ELSE DO:
  ASSIGN LD_1CopyLC  = SYSENV.LC_Fxd_Stp.
  {insur\GetStpTx.i "S" PRODSTR.Stamp_RegNo LD_StpRate}
END.
RETURN "".
END PROCEDURE.
/********end of SetTaxRates************/

PROCEDURE UpdatePremium:

DEF VAR LL_CreateRI    AS LOG  NO-UNDO.
DEF VAR LD_Charges     AS DEC  NO-UNDO.
DEF VAR LD_Stamps      AS DEC  NO-UNDO.
DEF VAR LD_Tax         AS DEC  NO-UNDO.
DEF VAR LD_Total       AS DEC  NO-UNDO.
DEF VAR LC_Status      AS CHAR NO-UNDO.
DEF VAR LI_NCovers     AS INT  NO-UNDO.
DEF VAR LD_TotPrem     AS DEC  NO-UNDO.
DEF VAR LD_Ratio       AS DEC  NO-UNDO.
DEF VAR LD_IncDate     AS DATE NO-UNDO.
DEF VAR LD_Expiry      AS DATE NO-UNDO.
DEF VAR LC_SRC_OF_BUS  AS CHAR NO-UNDO.

LC_SRC_OF_BUS = (IF POLCOM.SRC_OF_BUS = "0"  
                   THEN "0" ELSE POLCOM.SRC_OF_BUS).

ASSIGN LL_CreateRI = no.
FOR EACH POLATM   WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
   IF POLATM.AnnCvrPrem > 0 THEN DO:
      LL_CreateRI = yes.
      LEAVE.
   END.
END.
RUN SetPackagePool.   
ASSIGN LC_Status      = POLCOM.Status_Code
       POLCOM.UW_Eval = (IF LI_UWLevel > 0 AND LI_UWLevel < 3 THEN 5 ELSE POLCOM.UW_Eval)
       LC_Program = "insur\ValidPrp.p"
       LC_Program = GetProgram(LC_Program, GL_Develop).
RUN VALUE(LC_Program) (BUFFER POLCOM,  BUFFER PRODUCT,
                      BUFFER PRODSTR, BUFFER SYSENV,
                      LI_UWLevel,
                      LL_CreateRI,
                      OUTPUT LI_NCovers,
                      OUTPUT LD_TotPrem,
                      OUTPUT LC_Status).
RUN SetTaxRates.

ASSIGN POLCOM.Nbr_Covers   = LI_NCovers
       POLCOM.Net_Premium  = LD_TotPrem
       POLCOM.Anl_Premium  = LD_TotPrem
       POLCOM.Fixed_Stamps = (IF POLCOM.StpExempt AND (LOOKUP(GC_CoDir, "ADIR,Medgulf") = 0)
                                THEN 0
                                ELSE ROUND((POLCOM.Nbr_Copies * LD_1CopyLC / LD_PolCurRate), LI_RoundFixed)).
      
IF LC_Src_of_Bus = "0" THEN DO:
  ASSIGN POLCOM.Charges = ROUND((LD_TotPrem * POLCOM.ChargesPct / 100), LI_CurDec)
         LD_Charges     = POLCOM.Charges
         LI_RoundUp     = POLCOM.RoundTo.
END.
ELSE DO:
  ASSIGN POLCOM.Policy_Cost = 0
         POLCOM.Charges     = 0
         LD_Charges         = 0
         LI_RoundUp         = 0.
END.

ASSIGN LC_Program = "lib\Premium.p"
       LC_Program = GetProgram(LC_Program, GL_Develop).

RUN VALUE(LC_Program) (POLCOM.Src_of_Bus, 
                      POLCOM.Cur_Code, 
                      POLCOM.Net_Premium, 
                      INPUT-OUTPUT LD_Charges, 
                      POLCOM.Policy_Cost,
                      POLCOM.Fixed_Stamps,
                      LD_StpRate,
                      LD_TaxRate,
                      LI_RoundUp,
                      OUTPUT  LD_Stamps,
                      OUTPUT  LD_Tax,
                      OUTPUT  LD_Total).

ASSIGN POLCOM.Charges       = LD_Charges
      POLCOM.Stamps        = LD_Stamps
      POLCOM.Tax           = LD_Tax
      POLCOM.Total_Premium = LD_Total
      POLCOM.UWLevel       = LI_UWLevel
      LC_Program = "insur\PSpcList.p"
      LC_Program = GetProgram(LC_Program, GL_Develop).

RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, OUTPUT LC_WORK).

RETURN "".  
END PROCEDURE.
/********end of UpdatePremium************/

PROCEDURE SetPackagePool:

IF NOT LL_Package THEN RETURN "".
IF cPackageMain = POLCOM.Product THEN RETURN "".

FIND B-POLCOM WHERE B-POLCOM.Pol_SerNo = iPackageSerNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE B-POLCOM THEN DO:
   cWebMsg = "Could not Find Package Main Policy: " + cMainPolicy.
   MESSAGE cWebMsg.
   RETURN "ERROR".
END.

ASSIGN POLCOM.AB_Ref = B-POLCOM.AB_Ref
      POLCOM.AB_Share = B-POLCOM.AB_Share
      POLCOM.Acc_PIN = B-POLCOM.Acc_PIN
      POLCOM.Acc_PIN_Seq = B-POLCOM.Acc_PIN_Seq
      POLCOM.Adr_Seq = B-POLCOM.Adr_Seq
      POLCOM.Agt_Area = B-POLCOM.Agt_Area
      POLCOM.Agt_Code = B-POLCOM.Agt_Code
      POLCOM.Agt_Type = B-POLCOM.Agt_Type
      POLCOM.CC_Seq = B-POLCOM.CC_Seq
      POLCOM.Col_Code = B-POLCOM.Col_Code
      POLCOM.Computation = B-POLCOM.Computation
      POLCOM.Cur_Code = B-POLCOM.Cur_Code
   /* POLCOM.EndInception = B-POLCOM.EndInception */
      POLCOM.Expiry = B-POLCOM.Expiry
      POLCOM.Inception = B-POLCOM.Inception
      POLCOM.InsPIN = B-POLCOM.InsPIN 
      POLCOM.IntrodAgt = B-POLCOM.IntrodAgt
      POLCOM.Lang = B-POLCOM.Lang 
      POLCOM.Level = B-POLCOM.Level
      POLCOM.Nbr_Copies = B-POLCOM.Nbr_Copies
      POLCOM.Pay_Frq = B-POLCOM.Pay_Frq 
      POLCOM.Pay_Mode = B-POLCOM.Pay_Mode 
      POLCOM.PIN = B-POLCOM.PIN 
      POLCOM.PolicyName = B-POLCOM.PolicyName 
      POLCOM.PremFormat = B-POLCOM.PremFormat 
      POLCOM.PropSigned = B-POLCOM.PropSigned 
      POLCOM.Src_of_Bus = B-POLCOM.Src_of_Bus 
      POLCOM.StpExempt = B-POLCOM.StpExempt 
      POLCOM.Who_Pays = B-POLCOM.Who_Pays
      POLCOM.PaymentSchedule = B-POLCOM.PaymentSchedule
      POLCOM.OtherData = B-POLCOM.OtherData.
RUN SetAgentCom.
RETURN "".
END PROCEDURE.
/********end of SetPackagePool************/

PROCEDURE SetAgentCom:

 FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
 IF AVAILABLE AGENTS THEN DO:
    IF POLCOM.Policy_Seq = 0 OR NOT PRODUCT.Long_Term THEN 
       ASSIGN POLCOM.Agt_Area = AGENTS.Agt_Area 
              POLCOM.Agt_Type = AGENTS.Agt_Type.
    IF POLCOM.Who_Pays = "A" THEN POLCOM.Acc_PIN = AGENTS.PIN.
    IF POLCOM.Agt_Type = "M" THEN DO:
       FIND FIRST AGTPYR WHERE AGTPYR.Agt_Code = POLCOM.Agt_Code
                           AND AGTPYR.Pyr_ID   = LC_Pyramid NO-LOCK NO-ERROR.
       IF NOT AVAILABLE AGTPYR THEN DO:
          cWebMsg  = "Agent Pyramid Record was Not Found!".
          MESSAGE cWebMsg.
          RETURN "ERROR".
       END.
       IF POLCOM.Policy_Seq = 0 OR NOT PRODUCT.Long_Term THEN 
          ASSIGN POLCOM.Level       = AGTPYR.Level
                 POLCOM.Com1_Rate   = LD_Com1Rate
                 POLCOM.Com2_Rate   = LD_Com2Rate
                 POLCOM.Com2_Period = LI_Com2Period
                 POLCOM.Com3_Rate   = LD_Com3Rate
                 POLCOM.Com3_Period = LI_Com3Period.
    END.
    ELSE DO:
       ASSIGN POLCOM.Level = "1".
       FIND PYRCATEG WHERE PYRCATEG.Pyr_ID = LC_Pyramid
                       AND PYRCATEG.Agt_Type = POLCOM.Agt_Type NO-LOCK NO-ERROR.
       IF NOT AVAILABLE PYRCATEG THEN DO:
          cWebMsg = "Agent type: " + POLCOM.Agt_Type +
                    " For Pyramid" + LC_Pyramid + " was Not Found!".
          MESSAGE cWebMsg.
          RETURN "ERROR".              
       END.
       ASSIGN POLCOM.Com1_Rate = ROUND(LD_Com1Rate * PYRCATEG.Com_Pct / 100,2)
              POLCOM.Com2_Rate   = ROUND(LD_Com2Rate * PYRCATEG.Com_Pct / 100,2)
              POLCOM.Com2_Period = LI_Com2Period
              POLCOM.Com3_Rate   = ROUND(LD_Com3Rate * PYRCATEG.Com_Pct / 100,2)
              POLCOM.Com3_Period = LI_Com3Period.
    END.
 END.
RETURN "".
END PROCEDURE.
/********end of SetAgentCom************/

PROCEDURE CheckBRICessions :

DEF VAR cError    AS CHAR NO-UNDO.
DEF VAR LD_TotSAR AS DEC  NO-UNDO.
DEF VAR LD_TRIPrm AS DEC  NO-UNDO.

ASSIGN cError = "" 
      LI_Work = 0.
FOR EACH CESSION WHERE CESSION.Product   = B-POLCOM.Product
                  AND CESSION.Policy_No = B-POLCOM.Policy_No
                  AND CESSION.Pol_SerNo = B-POLCOM.Pol_SerNo NO-LOCK:      
   LI_Work = LI_Work + 1.
   IF CESSION.CessStatus <> "9" OR
      CESSION.Sum_at_Risk <= 0 OR
      CESSION.Sum_at_Risk  = ? OR
      CESSION.Sum_Insured <= 0 OR
      CESSION.Sum_Insured  = ? OR
      CESSION.RI_Ret <= 0 OR
      CESSION.QsSAR   = ? OR
      CESSION.QsPct   = ? OR
      CESSION.NetPremium = 0 OR
      CESSION.NetPremium = ? OR
      CESSION.Path_Seq <= 0 OR
      CESSION.Risk_No = 0 OR
      CESSION.FacPct  = ? OR
      CESSION.Class_Code = "" OR
      CESSION.Class_Code = ? THEN DO:
      ASSIGN cError = "CESSION-ERROR".
      LEAVE.
   END.
   ASSIGN LD_TotSAR = CESSION.QsSAR    + CESSION.FacSAR   + 
                      CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] +
                      CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]
          LD_TRIPrm = LD_TRIPrm + CESSION.NetPremium.
   IF LD_TotSAR <> CESSION.Sum_at_Risk OR
      LD_TotSAR = ? THEN DO:
      ASSIGN cError = "DIF-SAR".
      LEAVE.
   END.
END.
IF LI_Work = 0 THEN
  cError = "NO-CESSION".
IF cError <> "" THEN RETURN cError.
RETURN cError.
END PROCEDURE.
/********end of CheckBRICessions************/

PROCEDURE CheckRICessions :

DEF VAR cError    AS CHAR NO-UNDO.
DEF VAR LD_TotSAR AS DEC  NO-UNDO.
DEF VAR LD_TRIPrm AS DEC  NO-UNDO.

ASSIGN cError = "" 
      LI_Work = 0.
FOR EACH CESSION WHERE CESSION.Product   = POLCOM.Product
                  AND CESSION.Policy_No = POLCOM.Policy_No
                  AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:      
   LI_Work = LI_Work + 1.
   IF CESSION.CessStatus <> "9" OR
      CESSION.Sum_at_Risk <= 0 OR
      CESSION.Sum_at_Risk  = ? OR
      CESSION.Sum_Insured <= 0 OR
      CESSION.Sum_Insured  = ? OR
      CESSION.RI_Ret <= 0 OR
      CESSION.QsSAR   = ? OR
      CESSION.QsPct   = ? OR
      CESSION.NetPremium = 0 OR
      CESSION.NetPremium = ? OR
      CESSION.Path_Seq <= 0 OR
      CESSION.Risk_No = 0 OR
      CESSION.FacPct  = ? OR
      CESSION.Class_Code = "" OR
      CESSION.Class_Code = ? THEN DO:
      ASSIGN cError = "CESSION-ERROR".
      LEAVE.
   END.
   ASSIGN LD_TotSAR = CESSION.QsSAR    + CESSION.FacSAR   + 
                      CESSION.SnSAR[1] + CESSION.SnSAR[2] + CESSION.SnSAR[3] +
                      CESSION.FoSAR[1] + CESSION.FoSAR[2] + CESSION.FoSAR[3]
          LD_TRIPrm = LD_TRIPrm + CESSION.NetPremium.
   IF LD_TotSAR <> CESSION.Sum_at_Risk OR
      LD_TotSAR = ? THEN DO:
      ASSIGN cError = "DIF-SAR".
      LEAVE.
   END.
END.
IF LI_Work = 0 THEN
  cError = "NO-CESSION".
IF cError <> "" THEN RETURN cError.
/* IF LD_TRIPrm <> T-POLCOM.Net_Premium OR
  LD_TRIPrm = ? THEN
  ASSIGN cError = "DIF-PRM". */
RETURN cError.
END PROCEDURE.
/********end of CheckRICessions************/




