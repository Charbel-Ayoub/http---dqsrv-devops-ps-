/*---------------------------------------------------------------------
         File: acc\gl\DPrvDupl.p
       AUTHOR: Nabil J. Salloum
         DATE: July 22nd, 1996
      Purpose: Create a NEW G/L Document Duplicate of Passed RECID
               IN PREVIOUS YEAR.
    Parameter: DOC-RECID    RECID(GLDOCHDR)
         Note: Document Must not be Posted.

----------------------------------------------------------------------*/
{incl\sysvar.i}

DEF INPUT  PARAMETER DOC-RECID     AS RECID NO-UNDO.
DEF OUTPUT PARAMETER NEW-RECID     AS RECID NO-UNDO.
   
   DEF VAR LC_WORK                 AS CHAR  NO-UNDO.
   DEF VAR LI_NewDoc LIKE GLDOCHDR.Doc_No   NO-UNDO.
   DEF VAR LD_FC_Rate              AS DEC   NO-UNDO.
   DEF VAR LD_OC_Rate              AS DEC   NO-UNDO.
   DEF VAR LC_FCDec                AS INT   NO-UNDO.
   DEF VAR LC_PFiscal              AS CHAR  NO-UNDO.
   
   DEF BUFFER DOC-BUFFER           FOR     GLDOCHDR.
   DEF BUFFER DET-BUFFER           FOR     GLDOCDET.
   
   {incl\GetCur.i}
         
   MAKE-DUPL:
   DO TRANSACTION 
      ON ERROR   UNDO MAKE-DUPL, RETURN "ERROR"
      ON QUIT    UNDO MAKE-DUPL, RETURN "ERROR"
      ON STOP    UNDO MAKE-DUPL, RETURN "ERROR"
      ON ENDKEY  UNDO MAKE-DUPL, RETURN "ERROR":
      ASSIGN LC_PFiscal = STRING(INTEGER(GC_Fiscal) - 1, "9999").
      FIND LAST  DOC-BUFFER WHERE DOC-BUFFER.Fiscal_Year = LC_PFiscal
                              AND DOC-BUFFER.Station_No  = INTEGER(GC_Station) 
                               NO-LOCK NO-ERROR.
      IF AVAILABLE DOC-BUFFER THEN
         LI_NewDoc = DOC-BUFFER.Doc_No + 1.
      ELSE 
         LI_NewDoc = 1.
         
      FIND DOC-BUFFER WHERE RECID(DOC-BUFFER) = DOC-RECID 
                      EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE DOC-BUFFER THEN DO:
         RUN AppMsg IN DQ-LIB1 ("GL0801", "I", OUTPUT LC_WORK).
         UNDO MAKE-DUPL, RETURN "ERROR".
      END.

      CREATE GLDOCHDR.
      ASSIGN  GLDOCHDR.Fiscal_Year  = LC_PFiscal
              GLDOCHDR.Station_No   = INTEGER(GC_Station)
              GLDOCHDR.Doc_No       = LI_NewDoc
              GLDOCHDR.Doc_Date     = DATE(12,31,INTEGER(LC_PFiscal))
              GLDOCHDR.Doc_Source   = (IF DOC-BUFFER.Doc_Source = "96"
                                          THEN "96" ELSE "99")
              GLDOCHDR.Doc_Desc     = "*** Duplicate of Doc# " +
                string(Year(DOC-BUFFER.Doc_Date),"9999") + "/" +
                string(DOC-BUFFER.Station_no,"9999") + "/" +
                string(DOC-BUFFER.Doc_No,"9999999") + " ***" + chr(13) + chr(10) +
                                      DOC-BUFFER.Doc_Desc
              GLDOCHDR.LC_Credit    = 0
              GLDOCHDR.LC_Debit     = 0
              GLDOCHDR.Link_Type    = DOC-BUFFER.Link_Type
              GLDOCHDR.Link_Refer   = DOC-BUFFER.Link_Refer
              GLDOCHDR.Nbr_Details  = DOC-BUFFER.Nbr_Details
              GLDOCHDR.User_No      = GI_UserNo
              GLDOCHDR.Balanced     = DOC-BUFFER.Balanced
              GLDOCHDR.Posted       = no
              GLDOCHDR.Reversed     = no
              GLDOCHDR.AgencyNo     = INTEGER(GC_Agency)
              NEW-RECID             = RECID(GLDOCHDR).

      FOR EACH DET-BUFFER OF DOC-BUFFER NO-LOCK:
          CREATE GLDOCDET.
          ASSIGN GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                 GLDOCDET.Station_No  = GLDOCHDR.Station_No
                 GLDOCDET.Doc_No      = GLDOCHDR.Doc_No
                 GLDOCDET.Doc_Seq     = DET-BUFFER.Doc_Seq
                 GLDOCDET.Doc_Date    = GLDOCHDR.Doc_Date
                 GLDOCDET.Third_Party = DET-BUFFER.Third_Party
                 GLDOCDET.PIN         = DET-BUFFER.PIN
                 GLDOCDET.PIN_Seq     = DET-BUFFER.PIN_Seq
                 GLDOCDET.GL_No       = DET-BUFFER.GL_No
                 GLDOCDET.Cur_Code    = DET-BUFFER.Cur_Code
                 GLDOCDET.Doc_Libelle = DET-BUFFER.Doc_Libelle
                 GLDOCDET.FC_Amount   = DET-BUFFER.FC_Amount
                 GLDOCDET.LC_Amount   = DET-BUFFER.LC_Amount
                 GLDOCDET.OC_Amount   = DET-BUFFER.OC_Amount
                 GLDOCDET.Org_Cur     = DET-BUFFER.Org_Cur
                 GLDOCDET.Anl_Status  = ""
                 GLDOCDET.Formula_ID  = DET-BUFFER.Formula_ID.

          IF GLDOCDET.Org_Cur = CY_LC_Code THEN 
             LD_OC_Rate = 1.
          ELSE DO:
             RUN lib\GetCYRat.p (GLDOCDET.Doc_Date, 
                                 GLDOCDET.Org_Cur, OUTPUT LD_OC_Rate).
          END.
          IF GLDOCDET.LC_Amount < 0 THEN
             ASSIGN GLDOCDET.LC_Amount = 
                         - Round(GLDOCDET.OC_Amount * LD_OC_Rate, CY_LC_DEC).
          ELSE 
             ASSIGN GLDOCDET.LC_Amount = 
                           Round(GLDOCDET.OC_Amount * LD_OC_Rate, CY_LC_DEC).

          IF GLDOCDET.Cur_Code = CY_LC_Code THEN 
             ASSIGN LD_FC_Rate = 1
                    LC_FCDec   = CY_LC_DEC.
          ELSE DO:
             RUN lib\GetCYRat.p (GLDOCDET.Doc_Date, 
                                 GLDOCDET.Cur_Code, OUTPUT LD_FC_Rate).
             FIND CURRENCY WHERE CURRENCY.Cur_Code = GLDOCDET.Cur_Code NO-LOCK NO-ERROR.
             IF NOT AVAILABLE CURRENCY THEN UNDO MAKE-DUPL, RETURN "ERROR".
             LC_FCDec = CURRENCY.Nbr_Dec.
          END.
          ASSIGN GLDOCDET.FC_Amount = 
                           Round(GLDOCDET.LC_Amount / LD_FC_Rate, 2).

          IF GLDOCDET.Cur_Code = CY_CC_Code THEN
             ASSIGN GLDOCDET.CC_Amount = GLDOCDET.FC_Amount.
          ELSE
             IF GLDOCDET.Org_Cur = CY_CC_Code THEN
                ASSIGN GLDOCDET.CC_Amount = GLDOCDET.OC_Amount.
             ELSE DO:
                RUN lib\GetCYRat.p (GLDOCDET.Doc_Date, 
                                     CY_CC_Code, OUTPUT LD_FC_Rate).
                ASSIGN GLDOCDET.CC_Amount = Round(GLDOCDET.LC_Amount / LD_FC_Rate,CY_CC_DEC).
             END.
          IF GLDOCDET.LC_Amount < 0 THEN
             GLDOCHDR.LC_Debit  = GLDOCHDR.LC_Debit  - GLDOCDET.LC_Amount.
          ELSE 
             GLDOCHDR.LC_Credit = GLDOCHDR.LC_Credit + GLDOCDET.LC_Amount.
      END.

      ASSIGN GLDOCHDR.Balanced = (GLDOCHDR.LC_Debit = GLDOCHDR.LC_Credit).
                          
   END.
   
RETURN "".

/* EOF acc\gl\DPrvDupl.p */
