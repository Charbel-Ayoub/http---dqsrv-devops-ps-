/*    File: insur\Attachmt.p
   Purpose: Contstruct Policy Attachements
*/
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF INPUT  PARAMETER PC_DocType  AS CHAR.
DEF INPUT  PARAMETER PI_SubSerNo AS INT.
DEF INPUT  PARAMETER PI_Length   AS INT.
DEF INPUT  PARAMETER PL_Save     AS LOG.
DEF INPUT  PARAMETER PL_POLSMA   AS LOG.
DEF OUTPUT PARAMETER PC_String   AS CHAR.

DEF SHARED TEMP-TABLE T-DOCDET NO-UNDO LIKE DOCDET.
DEF SHARED VAR Gc_CoDir        AS CHAR NO-UNDO.

DEF VAR LC_Work                AS CHAR .
DEF VAR LC_SMADetails          AS CHAR .
DEF VAR LC_SpecialNotes        AS CHAR .
DEF VAR LC_PrefixList          AS CHAR .
DEF VAR LC_PolSpclType         AS CHAR .
DEF VAR LC_String              AS CHAR .
DEF VAR LC_Clause              AS CHAR .
DEF VAR LC_Details             AS CHAR .
DEF VAR LC_Prefix              AS CHAR .
DEF VAR CRLF                   AS CHAR .

DEF VAR LI_Work                AS INT  .
DEF VAR LI_Section             AS INT  .
DEF VAR LI_Length              AS INT  .
DEF VAR LI_Indent              AS INT  .
DEF VAR LI_NbrAttachments      AS INT  .
DEF VAR LI_NbrClauses          AS INT  .
DEF VAR LI_NbrSpNotes          AS INT  .
DEF VAR i                      AS INT  .
DEF VAR LC_Section             AS CHAR .
DEF VAR LC_SecName             AS CHAR .
DEF VAR LC_CRCValue            AS CHAR .
DEF VAR iSubSerNo              AS INT  .
DEF VAR cDocType               AS CHAR .

DEF VAR LC_Beneficiary         AS CHAR .
DEF VAR LC_NetPrem             AS CHAR .
DEF VAR LC_Charges             AS CHAR .
DEF VAR LC_Cost                AS CHAR .
DEF VAR LC_Taxable             AS CHAR .
DEF VAR LC_NCopies             AS CHAR .
DEF VAR LC_FixedStamps         AS CHAR .
DEF VAR LC_PropStamps          AS CHAR .
DEF VAR LC_Taxes               AS CHAR .
DEF VAR LC_TotalPrem           AS CHAR .
DEF VAR LD_TotalPrem           AS DEC  .
DEF VAR LC_Discount            AS CHAR .
DEF VAR LC_TotalDesc           AS CHAR .
DEF VAR LC_PolInception        AS CHAR .
DEF VAR LC_PolExpiry           AS CHAR .
DEF VAR LC_EndInception        AS CHAR .
DEF VAR LC_PrmFrequency        AS CHAR .
DEF VAR LC_PaymentMode         AS CHAR .
DEF VAR LC_EndNo               AS CHAR .
DEF VAR LC_IssuedOn            AS CHAR .
DEF VAR LC_CurShort            AS CHAR .
DEF VAR LC_CurLong             AS CHAR .
DEF VAR LC_AttachHeader        AS CHAR .
DEF VAR LC_Attachements        AS CHAR .
DEF VAR LC_FrqPrem             AS CHAR .

DEFINE VARIABLE LL_MDI AS LOGICAL    NO-UNDO.
   /* Build Attachements */
   ASSIGN CRLF = chr(13) + chr(10)
          LI_NbrSpNotes = 0
          LI_Length  = PI_Length
          LC_Section = "X"
          LI_Section = 0
          iSubSerNo  = PI_SubSerNo
          cDocType   = PC_DocType
          LC_SpecialNotes = "7"
          LC_PrefixList   = (IF POLCOM.Lang < "2" 
                                THEN "ABCDEFGHIJKLM"
                                ELSE "ÇÈÌÏåæÐ").
   FOR EACH T-DOCDET WHERE T-DOCDET.DocType     = cDocType
                       AND T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
                       AND T-DOCDET.Sub_SerNo   = iSubSerNo
                       AND SUBSTR(T-DOCDET.Det_Section,1,1) = "X":
       DELETE T-DOCDET.
   END.
   RUN lib\GetFull.p ("_PRINTING","POLSPCLTYPE", POLCOM.Lang, no, OUTPUT LC_PolSpclType).
   RUN lib\GetFull.p ("_PRINTING","ATTACHEMENTS",POLCOM.Lang, no, OUTPUT LC_AttachHeader).
   /*
   ASSIGN LC_AttachHeader = (IF POLCOM.Lang = "0" THEN "ATTACHEMENTS"
                                ELSE (IF POLCOM.Lang = "1" THEN "ANNEXES"
                                         ELSE " ÇáãáÍÞÜÜÜÇÊ "))
          LC_PolSpclType  = LC_Work.
   */
   /* CASE POLCOM.Lang:
        WHEN "0" THEN ASSIGN LC_SMADetails  = "ATTACHEMENTS"
                             LC_PolSpclType = "Special Conditions,Special Clauses,Exclusions,Payment Notes," +
                                              "Medical Exclusions,U/w Notes,Special Provisions,Beneficiary".
        WHEN "1" THEN ASSIGN LC_SMADetails  = "ANNEXES"
                             LC_PolSpclType = "Conditions Speciales,Clauses Speciales,Exclusions,Notes de Paiments," +
                                              "Exclusions Medicales,Notes u/w,Provisions Speciales,Beneficiaire".
        WHEN "2" THEN ASSIGN LC_SMADetails  = " - ÇáãáÍÞÜÜÜÇÊ "
                             LC_PolSpclType = "Special Conditions,Special Clauses,Exclusions,Payment Notes," +
                                              "Medical Exclusions,U/w Notes,Special Notes,Beneficiary".
   END. */

   ASSIGN LC_SMADetails = CRLF + LC_SMADetails
          LI_NbrAttachments = 0
          LC_Attachements = "".

   FIND FIRST POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo AND 
                            POLSPCL.RECTYPE = LC_SpecialNotes AND
                            POLSPCL.RecNo   > 1 NO-LOCK NO-ERROR.
   IF AVAILABLE POLSPCL AND GC_CODIR = "SNA" THEN LI_SECTION = LI_SECTION + 1.
   LL_MDI = NO.

   IF GC_CODIR = "SNA" AND POLCOM.Product = "MDI" THEN DO:
       RUN lib\GetFull.p ("_PRINTING","MDI-ATTACHMENTS", POLCOM.Lang, no, OUTPUT LC_Work). 
       RUN CreateClause (LC_Section, "SHD", 0, "", LC_work, "","","","").
       LL_MDI = YES.
   END.

   FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                      AND ((POLSPCL.RecType < "4" AND LENGTH(POLSPCL.RecType) = 1) OR
                           (INDEX(LC_SpecialNotes,POLSPCL.RecType) > 0 AND
                            POLSPCL.RecNo > 1) OR
                           (POLSPCL.RecType = "5" AND POLSPCL.RecNo = 0 AND GC_CODIR <> "SNA" ))NO-LOCK
         BREAK BY POLSPCL.RecType: 
       IF FIRST-OF(POLSPCL.RecType) AND NOT LL_MDI THEN DO:
          
         ASSIGN LI_Section    = LI_Section + 1
                 LC_Prefix     = SUBSTR(LC_PrefixList,LI_Section,1).

          IF GC_CODIR = "SNA" AND (INDEX(LC_SpecialNotes,POLSPCL.RecType) > 0 AND
              POLSPCL.RecNo > 1) THEN DO:
             LI_SECTION = LI_SECTION - 1. 
             LC_Prefix  = SUBSTR(LC_PrefixList,1,1).
          END.    
          
          ASSIGN LC_Section    = "X" + LC_Prefix
                 LC_SecName    = CAPS(ENTRY(INTEGER(POLSPCL.RecType),LC_PolSpclType))
                 LC_SMADetails = LC_SMADetails + CRLF + CRLF + CRLF + LC_Prefix  + "  - " +
                                 LC_SecName + (IF POLCOM.Lang = "2" THEN " " ELSE ":") + CRLF
                 LI_Work = 0.
          IF PL_Save AND
             INDEX(LC_SpecialNotes,POLSPCL.RecType) = 0 THEN DO:
             RUN CreateClause (LC_Section, "SHD", 0,
                               LC_Prefix, LC_SecName, "","","","").
             /* RUN CreateClause (LC_Section, "B", 1,"","","","","",""). */
          END.
       END.
       IF LL_MDI AND LOOKUP(POLSPCL.Rectype,"2,3") = 0 THEN NEXT. /* only special clauses and exclusions */

       IF NOT POLSPCL.UserDefined THEN DO:
          ASSIGN LI_NbrClauses = NUM-ENTRIES(POLSPCL.Details).
          DO i = 1 TO LI_NbrClauses:
             ASSIGN LI_Work = LI_Work + 1
                    LC_Work = ENTRY(i, POLSPCL.Details).
             FIND GENCOND WHERE GENCOND.RecType  = POLSPCL.RecType
                            AND GENCOND.GCondRef = LC_Work NO-LOCK NO-ERROR.
             IF NOT AVAILABLE GENCOND THEN
                ASSIGN LC_Clause  = "*** Not Found ***"
                       LC_Details = "".
             ELSE DO:
                ASSIGN LC_Clause  = GENCOND.EngName
                       LC_Details = GENCOND.EngDetails.
                IF POLCOM.Lang = "1" THEN DO:
                   IF GENCOND.FrnName <> "" THEN
                      ASSIGN LC_Clause  = GENCOND.FrnName
                             LC_Details = GENCOND.FrnDetails.
                END.
                ELSE DO:
                   IF POLCOM.Lang = "2" THEN DO:
                      IF GENCOND.ArbName <> "" THEN
                         ASSIGN LC_Clause  = GENCOND.ArbName
                                LC_Details = GENCOND.ArbDetails.
                   END.
                END.
                IF GENCOND.PhysicalAttachement THEN
                   ASSIGN LI_NbrAttachments = LI_NbrAttachments + 1
                          LC_Attachements = LC_Attachements + "|" +
                                            GENCOND.GCondRef.

             END.

             ASSIGN LC_Clause = (IF LC_Clause = "" THEN GENCOND.EngName ELSE LC_Clause)
                    LC_Work   = LC_Prefix + TRIM(STRING(LI_Work, ">9")) +
                                (IF LI_Work > 9 THEN "- " ELSE " - ") +
                                LC_Work + (IF POLCOM.Lang = "2" THEN " " ELSE ": ").
             IF PL_Save THEN DO:
                RUN CreateClause (LC_Section, "AD", (LI_Work * 10),
                                  LC_Work, 
                                  LC_Clause, "","","","").
                IF LC_Details <> "" THEN DO:
                   RUN CreateClause (LC_Section, "AT", ((LI_Work * 10) + 1),
                                     "", 
                                     LC_Details, "","","","").
                END.
             END.
             ASSIGN LC_Clause = LC_Work + LC_Clause +
                                (IF LC_Details = "" 
                                    THEN "" 
                                    ELSE (CRLF + LC_Details))
                    LI_Indent = LENGTH(TRIM(LC_Work)) + 1.
             IF PL_POLSMA THEN DO:
                RUN lib\WrapStr.p (LI_Length, LI_Indent, INPUT-OUTPUT LC_Clause).
                ASSIGN LC_SMADetails = LC_SMADetails + CRLF +  (IF LENGTH(LC_Clause) < 500 THEN LC_CLAUSE
                                                                    ELSE SUBSTR(LC_CLause,1,500) + "...").
             END.
          END.
       END.
       ELSE DO: /* user Defined */
          IF INDEX(LC_SpecialNotes,POLSPCL.RecType) > 0 AND
             POLSPCL.RecNo < 2 THEN NEXT.
          ASSIGN LI_Work = LI_Work + 1
                 LC_String = LC_Prefix + TRIM(STRING(LI_Work, ">9")) +
                             (IF LI_Work > 9 THEN "- " ELSE " - ") + POLSPCL.Details
                 LI_Indent = 5
                 LI_NbrSpNotes = LI_NbrSpNotes + (IF INDEX(LC_SpecialNotes,POLSPCL.RecType) > 0 THEN 1 ELSE 0).
          IF PL_Save THEN DO:
             IF INDEX(LC_SpecialNotes,POLSPCL.RecType) = 0 THEN DO:
                RUN CreateClause (LC_Section, "AD", (LI_Work * 10),
                                  (LC_Prefix + TRIM(STRING(LI_Work,">>9")) +
                                  (IF LI_Work > 9 THEN "-" ELSE " -")),
                                  POLSPCL.Details, "","","","").
             END.
             ELSE DO:
                RUN CreateClause (LC_Section, "AD", ((LI_Work * 10) + 1),
                                  TRIM(STRING(LI_NbrSpNotes,">>9")), 
                                  POLSPCL.Details, "","","","").
             END.
          END.
          IF PL_POLSMA THEN DO:
             RUN lib\WrapStr.p (LI_Length, LI_Indent, INPUT-OUTPUT LC_String).
             ASSIGN LC_SMADetails = LC_SMADetails + CRLF + (IF LENGTH(LC_Clause) < 500 THEN LC_STRING
                                                                    ELSE SUBSTR(LC_STRING,1,500) + "...").
          END.
       END.
   END.
   IF LL_MDI THEN DO:
       FIND MSMADEP WHERE MSMADEP.Product = POLCOM.Product
                      AND MSMADEP.Policy_no = POLCOM.Pol_serno
                      AND MSMADEP.Certno    = 0
                      AND MSMADEP.Dep_no    = 0 NO-LOCK NO-ERROR.
       IF AVAIL MSMADEP THEN DO:
           IF MSMADEP.noClaimBonus > 0 THEN DO:
               RUN lib\GetFull.p ("_PRINTING","MDI-NoClmBonus", POLCOM.Lang, no, OUTPUT LC_Work). 
               RUN CreateClause (LC_Section, "AD", LI_Work, "","- " + LC_work + ": " + STRING(MSMADEP.noClaimBonus,">>9%"), "","","","").
               LI_Work = LI_Work + 1.
           END.

           /*IF dec(entry(1,MSMADEP.extraData,"|")) > 0 THEN DO:
               RUN lib\GetFull.p ("_PRINTING","MDI-AddDiscount", POLCOM.Lang, no, OUTPUT LC_Work). 
               RUN CreateClause (LC_Section, "AD", LI_Work, "","- " + LC_work + ": " + STRING(dec(entry(1,MSMADEP.extraData,"|")),">>9%"), "","","","").
           END.*/
       END.
       ELSE DO:
           MESSAGE "N/A Dep".
       END.
   END.
   IF PL_Save THEN DO:
      IF LI_NbrSpNotes > 0 THEN DO:
         RUN CreateClause (LC_Section, "SHD", 0,
                           LC_Prefix, LC_SecName, "","","","").
         /* RUN CreateClause (LC_Section, "B", 1,"","","","","",""). */
      END.
      IF LI_NbrAttachments > 0 THEN DO:
         /*
         RUN lib\GetFull.p ("_PRINTING","None",POLCOM.Lang, no, OUTPUT LC_Work).
         ASSIGN LC_SMADetails = LC_SMADetails + CRLF + CRLF + LC_Work.
         RUN CreateClause ("XA", "SHD", 0,
                           LC_Work, "", "","","","").
         */
         ASSIGN LI_Section    = LI_Section + 1
                LC_Prefix     = SUBSTR(LC_PrefixList,LI_Section,1).
         RUN CreateClause ("XZ", "SHD", 0,
                           LC_Prefix, LC_AttachHeader, "","","","").
         /*
         RUN CreateClause ("XZ", "HDR", 0,
                           "", LC_AttachHeader, 
                           "","","",""). */
         ASSIGN LC_Attachements = SUBSTR(LC_Attachements,2).
         DO i = 1 TO NUM-ENTRIES(LC_Attachements,"|"):
            RUN CreateClause ("XZ", "AD", i,
                              (" - " + ENTRY(i, LC_Attachements, "|")),
                              "","","","","").
         END.
      END.
      LC_CRCValue = "REF: "  + CAPS(Gc_CoDir) + "-" +
                       TRIM(STRING(POLCOM.Pol_SerNo,">>>>>>>>9")) + "-" +
                       (IF cDocType = "00" 
                           THEN ("OFFER-" + TRIM(STRING(POLCOM.Proposal,">>>>>>>>9")))
                           ELSE (TRIM(STRING(PI_SubSerNo,">>>>>>>>9")) +
                                 (IF POLCOM.Endors_No = 0 
                                     THEN ""
                                     ELSE ("-E" + TRIM(STRING(POLCOM.Endors_No,">>>>>>>>9")))
                                 )
                                )
                       ) +
                       (IF POLCOM.Nbr_Risks = 1 THEN ""
                           ELSE ("-SA" + TRIM(STRING(POLCOM.Nbr_Risks,">>>>>9")))) +
                       "-F" + (IF POLCOM.Fac_Share > 0 
                                  THEN STRING(POLCOM.Fac_Share * 100 ,"99999")
                                  ELSE "NA") +
                       (IF POLCOM.Issued <> ? 
                           THEN ("-I" + STRING(POLCOM.Issued,"99/99/9999")) 
                           ELSE "-NYI") +
                       "-P" + STRING(TODAY,"99/99/9999") +
                       "-S:" + POLCOM.Agt_Code +
                              (IF POLCOM.IntrodAgt <> "" 
                                  THEN ("/" + POLCOM.IntrodAgt)
                                  ELSE "") +
                       "-PM" + POLCOM.Pay_Mode + POLCOM.Who_Pays +
                               TRIM(STRING(POLCOM.Acc_PIN,">>>>>>>9")) + "-" +
                               TRIM(STRING(POLCOM.Acc_PIN_Seq,">99")) +
                       "-C:"  + (IF POLCOM.Col_Code = "" 
                                   THEN "AG" 
                                   ELSE (IF POLCOM.Pay_Mode = "K"
                                            THEN "EC"
                                            ELSE TRIM(POLCOM.Col_Code))) +
                       "-U" + TRIM(STRING(POLCOM.User_No,">>>>>9")) +
                        "L" + STRING(POLCOM.UWLevel,"9").
      /* RUN CreateClause ("Z", "B", 0,"","","","","",""). */
      RUN CreateClause ("Z", "CRC", 1,
                        LC_CRCValue, "","","","","").
      IF NOT PL_POLSMA THEN 
         RUN CreatePremium.
   END.
   
ASSIGN PC_String = LC_SMADetails.
RETURN "".

PROCEDURE CreatePremium:
DEF VAR LC_Work     AS CHAR NO-UNDO.
DEF VAR LI_Dec      AS INT  NO-UNDO.
DEF VAR LC_Format   AS CHAR NO-UNDO.

   ASSIGN LC_NetPrem      = " "   LC_Charges      = " "   LC_Cost        = " "
          LC_Taxable      = " "   LC_NCopies      = " "   LC_FixedStamps = " "
          LC_PropStamps   = " "   LC_Taxes        = " "   LC_TotalPrem   = " "
          LC_Discount     = " "   LC_TotalDesc    = " "   LD_TotalPrem   = 0
          LC_EndNo        = " "   LC_EndInception = " "   LC_IssuedOn    = " "
          LC_Beneficiary  = ""
          LC_PolInception = STRING(POLCOM.Inception, "99/99/9999")
          LC_PolExpiry    = STRING(POLCOM.Expiry,    "99/99/9999")
          LC_EndInception = STRING(POLCOM.EndInception, "99/99/9999").
   FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                  AND POLSPCL.RecType   = "8" NO-LOCK NO-ERROR.
   IF AVAILABLE POLSPCL THEN LC_Beneficiary = POLSPCL.Details.

   IF INDEX("SY", POLCOM.Pay_Frq) > 0 THEN
      LC_PrmFrequency = (IF GC_CoDir = "ADIR" THEN POLCOM.Pay_Frq ELSE " ").
   ELSE DO:
      LC_Work = ENTRY(INDEX("HQM",POLCOM.Pay_Frq), "2,3,4").
      RUN lib\GetFull.p ("Frq_Code",LC_Work,POLCOM.Lang, no, OUTPUT LC_PrmFrequency).
   END.

   RUN lib\GetCYDes.p ((POLCOM.Cur_Code + POLCOM.Lang),no, OUTPUT LC_Work).
   ASSIGN LC_CurLong  = ENTRY(1,LC_Work)
          LC_CurShort = ENTRY(2,LC_Work)
          LI_Dec      = INTEGER(ENTRY(3,LC_Work))
          LC_Format   = "->>>,>>>,>>>,>>9" + 
                        (IF LI_Dec = 0 THEN "" 
                         ELSE "." + FILL("9",LI_Dec)).
   IF LC_CurLong = "" OR
      LC_CurShort = "" THEN DO:
      RUN lib\GetCYDes.p (POLCOM.Cur_Code + POLCOM.Lang, no, OUTPUT LC_Work).
      ASSIGN LC_CurLong  = ENTRY(1,LC_Work)
             LC_CurShort = ENTRY(2,LC_Work).
   END.

   IF iSubSerNo > 0 THEN DO:
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = iSubSerNo NO-LOCK NO-ERROR.
      IF AVAILABLE SUBFYL THEN DO:
         ASSIGN LC_EndNo        = TRIM(STRING(SUBFYL.Endors_No,">>>>>>>>"))
                LC_EndInception = (IF SUBFYL.Endors_No > 0 THEN
                                      STRING(POLCOM.EndInception, "99/99/9999")
                                      ELSE "")
                LC_IssuedOn     = STRING(SUBFYL.Issued, "99/99/9999").
      END.
   END.
   
   IF POLCOM.PremFormat = "3" THEN DO:
      RUN lib\GetFull.p ("_PRINTING","AS AGREED",POLCOM.Lang, no, OUTPUT LC_TotalPrem).
      LC_NCopies   = STRING(POLCOM.Nbr_Copies,"9").
   END.
   ELSE DO:
      FIND POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo
                     AND POLSPCL.RecType   = "P" NO-LOCK NO-ERROR.
      IF iSubSerNo = 0 THEN DO:
         IF NOT AVAILABLE POLSPCL THEN DO:
            LC_TotalPrem = "**ERROR**".
         END.
         ELSE DO:
            ASSIGN LC_NetPrem     = TRIM(STRING(DECIMAL(ENTRY( 1, POLSPCL.Details, "|")), LC_Format))
                   LC_Charges     = TRIM(STRING(DECIMAL(ENTRY( 2, POLSPCL.Details, "|")), LC_Format))
                   LC_Cost        = TRIM(STRING(DECIMAL(ENTRY( 3, POLSPCL.Details, "|")), LC_Format))
                   LC_Taxable     = TRIM(STRING(DECIMAL(ENTRY( 4, POLSPCL.Details, "|")), LC_Format))
                   LC_NCopies     = ENTRY( 5, POLSPCL.Details, "|")
                   LC_FixedStamps = TRIM(STRING(DECIMAL(ENTRY( 6, POLSPCL.Details, "|")), LC_Format))
                   LC_PropStamps  = TRIM(STRING(DECIMAL(ENTRY( 7, POLSPCL.Details, "|")), LC_Format))
                   LC_Taxes       = TRIM(STRING(DECIMAL(ENTRY( 8, POLSPCL.Details, "|")), LC_Format))
                   LD_TotalPrem   = DECIMAL(ENTRY( 9, POLSPCL.Details, "|"))
                   LC_TotalPrem   = TRIM(STRING(LD_TotalPrem, LC_Format))
                   LC_Discount    = TRIM(STRING(DECIMAL(ENTRY(10, POLSPCL.Details, "|")), LC_Format)).
            IF NUM-ENTRIES(POLSPCL.Details, "|") > 10 THEN 
               ASSIGN LC_FrqPrem    = TRIM(STRING(DECIMAL(ENTRY(11, POLSPCL.Details, "|")), LC_Format)).
            ELSE
               ASSIGN LC_FrqPrem    = "". 
         END.
      END.
      ELSE DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = iSubSerNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE SUBFYL THEN DO:
            LC_TotalPrem = "**ERROR**".
         END.
         ELSE DO:
            IF POLCOM.PremFormat = "1" THEN DO:
               ASSIGN LC_NetPrem     = TRIM(STRING(SUBFYL.FC_Net, LC_Format))
                      LC_Charges     = TRIM(STRING(SUBFYL.FC_Charges, LC_Format))
                      LC_Cost        = TRIM(STRING(SUBFYL.FC_Cost, LC_Format))
                      LC_Taxable     = TRIM(STRING((SUBFYL.FC_Net + SUBFYL.FC_Charges + SUBFYL.FC_Cost), LC_Format))
                      LC_FixedStamps = TRIM(STRING(SUBFYL.FC_Fixed, LC_Format))
                      LC_PropStamps  = TRIM(STRING(SUBFYL.FC_Stamps, LC_Format))
                      LC_Taxes       = TRIM(STRING(SUBFYL.FC_Tax, LC_Format)).
            END.
            IF AVAILABLE POLSPCL THEN DO:
               IF NUM-ENTRIES(POLSPCL.Details, "|") > 10 THEN 
                  ASSIGN LC_FrqPrem    = TRIM(STRING(DECIMAL(ENTRY(11, POLSPCL.Details, "|")), LC_Format)).
               ELSE
                  ASSIGN LC_FrqPrem    = "". 
            END.
            ASSIGN LD_TotalPrem = SUBFYL.FC_Total
                   LC_TotalPrem = TRIM(STRING(SUBFYL.FC_Total, LC_Format))
                   LC_Discount  = TRIM(STRING(SUBFYL.Discount, LC_Format))
                   LC_NCopies   = STRING(POLCOM.Nbr_Copies,"9").
         END.
      END.

      IF LC_TotalPrem <> "**ERROR**" THEN DO:
         CASE POLCOM.Lang:
              WHEN "0" THEN DO:
                   RUN lib\DecToWrd.p (ABSOLUTE(LD_TotalPrem), OUTPUT LC_TotalDesc).
               END.
              WHEN "1" THEN DO:
                   RUN lib\DecTFWrd.p (ABSOLUTE(LD_TotalPrem), OUTPUT LC_TotalDesc).
               END.
              WHEN "2" THEN DO:
                   RUN lib\DecTaWrd.p (ABSOLUTE(LD_TotalPrem), OUTPUT LC_TotalDesc).
               END.
         END CASE.
         RUN lib\GetFull.p ("_PRINTING","Only",POLCOM.Lang, no, OUTPUT LC_Work).
         ASSIGN LC_TotalDesc = LC_Work + " " + LC_TotalDesc + " " + LC_CurLong + (IF POLCOM.Lang = "2" THEN " " ELSE ".").
      END.
   END.
   RUN CreateClause ("A00", "Data", 0,
                     LC_PolInception,
                     LC_PolExpiry,
                     LC_EndInception,
                     LC_EndNo,
                     LC_IssuedOn, 
                     LC_Beneficiary).
   RUN CreateClause ("A01", "Prm", 1,
                     (LC_NetPrem + "|" + LC_Charges + "|" + LC_Cost + "|" + LC_Taxable),
                     (LC_NCopies + "|" + LC_FixedStamps + "|" + LC_PropStamps + "|" + LC_Taxes),
                     LC_TotalPrem,
                     LC_Discount,
                     LC_TotalDesc, 
                     (LC_CurShort + "|" + LC_PrmFrequency + "|" + POLCOM.Pay_Mode 
                                  + "|" + POLCOM.Who_Pays + "|" + LC_FrqPrem)).

RETURN "".
END PROCEDURE.

PROCEDURE CreateClause:
DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DetType  AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SeqNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_Field1   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field2   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field3   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field4   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field5   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Field6   AS CHAR NO-UNDO.

DO:
   CREATE T-DOCDET.
   ASSIGN T-DOCDET.DocType     = cDocType
          T-DOCDET.Pol_SerNo   = POLCOM.Pol_SerNo
          T-DOCDET.Sub_SerNo   = iSubSerNo
          T-DOCDET.Det_Section = PC_Section
          T-DOCDET.Det_Seq     = PI_SeqNo
          T-DOCDET.Det_Type    = PC_DetType
          T-DOCDET.Det_Fld1    = PC_Field1
          T-DOCDET.Det_Fld2    = PC_Field2
          T-DOCDET.Det_Fld3    = PC_Field3
          T-DOCDET.Det_Fld4    = PC_Field4
          T-DOCDET.Det_Fld5    = PC_Field5
          T-DOCDET.Det_Fld6    = PC_Field6.

  /* MESSAGE "T-DOCDET.DocType    "   T-DOCDET.DocType       SKIP 
           "T-DOCDET.Pol_SerNo  "   T-DOCDET.Pol_SerNo     SKIP
           "T-DOCDET.Sub_SerNo  "   T-DOCDET.Sub_SerNo     SKIP
           "T-DOCDET.Det_Section"   T-DOCDET.Det_Section   SKIP
           "T-DOCDET.Det_Seq    "   T-DOCDET.Det_Seq       SKIP
           "T-DOCDET.Det_Type   "   T-DOCDET.Det_Type      SKIP
           "T-DOCDET.Det_Fld1   "   T-DOCDET.Det_Fld1      SKIP  
           "T-DOCDET.Det_Fld2   "   T-DOCDET.Det_Fld2      SKIP  
           "T-DOCDET.Det_Fld3   "   T-DOCDET.Det_Fld3      SKIP  
           "T-DOCDET.Det_Fld4   "   T-DOCDET.Det_Fld4      SKIP  
           "T-DOCDET.Det_Fld5   "   T-DOCDET.Det_Fld5      SKIP  
           "T-DOCDET.Det_Fld6   "   T-DOCDET.Det_Fld6       .*/
END.
RETURN "".
END PROCEDURE.
