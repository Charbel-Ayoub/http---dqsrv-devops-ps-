/*   File: insur\group\CrGrpPol.p
  Purpose: Create Group Policy 
*/

DEF PARAMETER BUFFER GROUPS      FOR  GROUPS.
DEF PARAMETER BUFFER GRPPOL      FOR  GRPPOL.

{incl\sysvar.i}

&SCOPED-DEFINE GovernmentAgency "9900"

DEF VAR i             AS INT     NO-UNDO.
DEF VAR j             AS INT     NO-UNDO.
DEF VAR LC_Work       AS CHAR    NO-UNDO.
DEF VAR LI_Work       AS INT     NO-UNDO.
DEF VAR LC_PayFrq     AS CHAR    NO-UNDO.
DEF VAR LC_PayMode    AS CHAR    NO-UNDO.
DEF VAR LI_PolicyNo   AS INT     NO-UNDO.

DEF BUFFER B-POLCOM FOR POLCOM.
DEF BUFFER B-GRPBNF FOR GRPBNF.

FIND PERSONS WHERE PERSONS.PIN = GROUPS.PIN NO-LOCK NO-ERROR.
  IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".

ASSIGN LC_Work = "01".

CASE GROUPS.Bord_Frq:
     WHEN "12" THEN LC_PayFrq = "M".
     WHEN "04" THEN LC_PayFrq = "Q".
     WHEN "02" THEN LC_PayFrq = "H".
     WHEN "01" THEN LC_PayFrq = "Y".
END CASE.
CASE GROUPS.Who_Pays:
     WHEN "AA" OR WHEN "CA" THEN LC_PayMode = "A".
     OTHERWISE                   LC_PayMode = "C".
END CASE.

/******* Created SUBFYL Record ********************/
ISSUE-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON STOP   UNDO ISSUE-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO ISSUE-BLOCK, RETURN "ERROR":
   FIND CURRENT GROUPS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GROUPS THEN DO:
      MESSAGE "Someone else is Locking the Same Group" SKIP(1)
              "Please Try Sometimes later."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO ISSUE-BLOCK, RETURN "GROUP-LOCKED".
   END.

   FIND CURRENT GRPPOL EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
   IF NOT AVAILABLE GRPPOL THEN DO:
      MESSAGE "Someone else is Locking the Same Group Policy" SKIP(1)
              "Please Try Sometimes later."
         VIEW-AS ALERT-BOX INFORMATION.
      UNDO ISSUE-BLOCK, RETURN "GRPPOL-LOCKED".
   END.
   
   FOR EACH GRPBNF  WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial NO-LOCK,
       EACH PRODUCT WHERE PRODUCT.Product   = GRPBNF.Product NO-LOCK,
       EACH AGENTS  WHERE AGENTS.Agt_Code   = GROUPS.Agt_Code NO-LOCK,
       EACH BRANCH  WHERE BRANCH.Br_Code    = PRODUCT.Br_Code NO-LOCK
       ON ERROR UNDO ISSUE-BLOCK, RETURN "ERROR":
       FIND B-GRPBNF WHERE RECID(B-GRPBNF) = RECID(GRPBNF) EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
       IF NOT AVAILABLE B-GRPBNF THEN DO:
          MESSAGE "Someone else is Locking the Group Benefits" SKIP(1)
                  "      Please, Try Sometimes Later."
             VIEW-AS ALERT-BOX INFORMATION.
          UNDO ISSUE-BLOCK, RETURN "BNF-LOCKED".
       END.
       IF GRPBNF.Pol_SerNo = 0 THEN DO:
          FIND LAST B-POLCOM USE-INDEX POLSERNO EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE B-POLCOM THEN DO:
             MESSAGE "Resources to Proceed are Not Available Now!" SKIP(1)
                     "      Please Retry in a Few Seconds."
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO ISSUE-BLOCK, RETURN "POLCOM-LOCKED".
          END.
          ASSIGN LI_Work     = B-POLCOM.Pol_SerNo + 1
                 LI_PolicyNo = 0.
          CREATE POLCOM.
          ASSIGN POLCOM.Rec_Type     = "0"         /* Proposal */
                 POLCOM.Product      = PRODUCT.Product
                 POLCOM.Policy_No    = LI_Work
                 POLCOM.Policy_Seq   = 0
                 POLCOM.Pol_SerNo    = LI_Work
                 POLCOM.AgencyNo     = INTEGER(GC_Agency)
                 B-GRPBNF.Policy_No  = 0
                 B-GRPBNF.Pol_SerNo  = POLCOM.Pol_SerNo.
       END.
       ELSE DO:
          FIND POLCOM WHERE POLCOM.Pol_SerNo = GRPBNF.Pol_SerNo EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
          IF NOT AVAILABLE POLCOM THEN DO:
             MESSAGE "Could Not Find Policy of:" GRPBNF.Product "s/n:" GRPBnf.Pol_SerNo SKIP(1)
                     "Policy No:" GRPBNF.Policy_No SKIP(1)
                VIEW-AS ALERT-BOX INFORMATION.
             UNDO ISSUE-BLOCK, RETURN "NO-POLCOM".
          END.
          ASSIGN POLCOM.Rec_Type     = "0"         /* Proposal */
                 POLCOM.Product      = PRODUCT.Product
                 POLCOM.Policy_Seq   = 0.
       END.

       RELEASE B-POLCOM.
       FIND B-GRPBNF WHERE RECID(B-GRPBNF) = RECID(GRPBNF) NO-LOCK NO-ERROR.
       ASSIGN POLCOM.Proposal     = GROUPS.Grp_SerNo
              POLCOM.PIN          = GROUPS.PIN
              POLCOM.InsPIN       = 0
              POLCOM.RoundTo      = INTEGER(GROUPS.Rounding)
              POLCOM.PolicySigned = no
              POLCOM.PropSigned   = no
              POLCOM.Src_of_Bus   = "0"
              POLCOM.AB_Ref       = ""
              POLCOM.AB_Share     = 0
              POLCOM.Fac_Share    = 0
              POLCOM.Acc_PIN      = GROUPS.Acc_PIN
              POLCOM.Acc_PIN_Seq  = GROUPS.Acc_PIN_Seq
              POLCOM.Adr_Seq      = GROUPS.Adr_Seq
              POLCOM.Agt_Area     = AGENTS.Agt_Area
              POLCOM.Agt_Code     = GROUPS.Agt_Code
              POLCOM.Agt_Type     = AGENTS.Agt_Type
              POLCOM.Anl_Premium  = 0
              POLCOM.CancelReason = ""
              POLCOM.PolicyName   = {incl\FullName.i}
              POLCOM.CC_Seq       = 0
              POLCOM.Change_Date  = ?
              POLCOM.Charges      = 0
              POLCOM.ChargesPct   = 0
              POLCOM.Claim        = no
              POLCOM.Col_Code     = ""
              POLCOM.Com1_Rate    = GROUPS.Agt_Com[1]
              POLCOM.Com2_Period  = 1
              POLCOM.Com2_Rate    = GROUPS.Agt_Com[1]
              POLCOM.Com3_Period  = 1
              POLCOM.Com3_Rate    = GROUPS.Agt_Com[1]
              POLCOM.Computation  = (PERSONS.BA_Code >= {&GovernmentAgency})
              POLCOM.StpExempt    = (PERSONS.BA_Code >= {&GovernmentAgency})
              POLCOM.Cur_Code     = GROUPS.Cur_Code
              POLCOM.DiscAmt      = 0
              POLCOM.Disc_Pct     = 0
              POLCOM.Disc_Type    = "0"
              POLCOM.EndInception = ?
              POLCOM.Endors_No    = 0
              POLCOM.Expiry       = GRPPOL.Expiry
              POLCOM.FirstInception = GROUPS.F_Inception
              POLCOM.Fixed_Stamps = 0
              POLCOM.Inception    = GRPPOL.Inception
              POLCOM.IntrodAgt    = GROUPS.Intro_Code
              POLCOM.IntrodCom[1] = GROUPS.Intro_Com[1]
              POLCOM.IntrodCom[2] = GROUPS.Intro_Com[1]
              POLCOM.Issued       = ?
              POLCOM.Lang         = GC_AppLang
              POLCOM.NbrAmend     = 0
              POLCOM.Nbr_Copies   = 2
              POLCOM.Nbr_Covers   = 0
              POLCOM.Nbr_Risks    = 0
              POLCOM.Net_Frq      = 0
              POLCOM.Net_Period   = 0
              POLCOM.Net_Premium  = 0
              POLCOM.Next_Premium = GRPPOL.Expiry
              POLCOM.Policy_Cost  = 0
              POLCOM.Stamps       = 0
              POLCOM.Pay_Frq      = LC_PayFrq
              POLCOM.Pay_Mode     = LC_PayMode
              POLCOM.Spc_Com      = yes
              POLCOM.Status_Code  = "5"
              POLCOM.Status_Date  = TODAY
              POLCOM.Str_No       = PRODUCT.Prod_Str
              POLCOM.Und_Yr       = YEAR(POLCOM.Inception)
              POLCOM.User_No      = GI_UserNo
              POLCOM.Who_Pays     = SUBSTR(GROUPS.Who_Pays,1,1)
              POLCOM.UW_Eval      = 0
              POLCOM.UWLevel      = 0
              POLCOM.UWReq        = ""
              POLCOM.Tax          = 0
              POLCOM.Total_Premium = 0.

       FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = GRPPOL.Grp_Serial
                         AND GRPCVR.GCV_BnfID  BEGINS GRPBNF.Major_Benefit NO-LOCK,
           EACH GBOPTION WHERE GBOPTION.GB_Minor = GRPCVR.GCV_BnfID
                           AND GBOPTION.GB_OptID = GRPCVR.GCV_OptID NO-LOCK:
           DO i = 1 TO NUM-ENTRIES(GBOPTION.CoverList):
              FIND PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product
                              AND PRODTMPL.Str_No  = PRODUCT.Prod_Str
                              AND PRODTMPL.Cover   = ENTRY(i, GBOPTION.CoverList) 
                               NO-LOCK NO-ERROR.
              IF NOT AVAILABLE PRODTMPL THEN DO:
                 MESSAGE "Product Template for:" PRODUCT.Product "-" PRODUCT.Prod_Str SKIP(1)
                         "Cover:" ENTRY(i, GBOPTION.CoverList) "was NOT FOUND!" SKIP(1)
                    VIEW-AS ALERT-BOX ERROR.
                 UNDO ISSUE-BLOCK, RETURN "ERROR".
              END.
              FIND POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo
                            AND POLATM.SMA_No    = 1
                            AND POLATM.Cover     = ENTRY(i, GBOPTION.CoverList)
                            EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
              IF NOT AVAILABLE POLATM THEN DO:
                 IF LOCKED POLATM THEN DO:
                    MESSAGE "Someone else is Updating the same Group" SKIP
                            "       Please Try Sometimes later."
                       VIEW-AS ALERT-BOX INFORMATION.
                    UNDO ISSUE-BLOCK, RETURN "ERROR".
                 END.
                 CREATE POLATM.
                 ASSIGN POLATM.Pol_SerNo   = POLCOM.Pol_SerNo
                        POLATM.SMA_No      = 1
                        POLATM.Cover       = ENTRY(i, GBOPTION.CoverList)
                        POLATM.SI_Amt      = 0
                        POLATM.Deduct_Mode = "0"
                        POLATM.SMAData     = GRPCVR.GCV_BnfID + GRPCVR.GCV_OptID
                        POLATM.Path_Seq    = 0.
              END.
              ASSIGN POLATM.Class_Code  = PRODTMPL.Class_Code
                     POLATM.SMAData     = GRPCVR.GCV_BnfID + GRPCVR.GCV_OptID.
           END.
       END.
   END.
   FIND CURRENT GROUPS NO-LOCK NO-ERROR.
   FIND CURRENT GRPPOL NO-LOCK NO-ERROR.
END. /* ISSUE-BLOCK */

RETURN "".

/* eof insur\group\CrGrpPol.p */
