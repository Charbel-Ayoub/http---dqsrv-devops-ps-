/*---------------------------------------------------------------------
         File: acc\gl\DPrvRevr.p
       AUTHOR: Nabil J. Salloum
         DATE: July 22nd, 1996
      Purpose: Reverse Previous Year G/L Document.
    Parameter: DOC-RECID    RECID(GLDOCHDR)
         Note: Document Must not be Posted.
               DOC_SOURCE = "97"

----------------------------------------------------------------------*/
{incl\sysvar.i}

   DEF INPUT         PARAMETER DOC-RECID  AS RECID.
   DEF OUTPUT        PARAMETER NEW-DOCNO  AS CHAR.
   DEF OUTPUT        PARAMETER NEW_RECID  AS RECID.
      
   DEF VAR NEW-RECID  AS RECID NO-UNDO.
   DEF VAR LC_WORK    AS CHAR  NO-UNDO.
   DEF VAR LI_NewDoc LIKE GLDOCHDR.Doc_No NO-UNDO.
   DEF VAR LC_PFiscal AS CHAR  NO-UNDO.
   
   DEF BUFFER DOC-BUFFER FOR GLDOCHDR.
   DEF BUFFER DET-BUFFER FOR GLDOCDET.
      
   MAKE-REVERSE:
   DO TRANSACTION 
      ON ERROR   UNDO MAKE-REVERSE, RETURN "ERROR"
      ON QUIT    UNDO MAKE-REVERSE, RETURN "ERROR"
      ON STOP    UNDO MAKE-REVERSE, RETURN "ERROR"
      ON ENDKEY  UNDO MAKE-REVERSE, RETURN "ERROR":
      ASSIGN LC_PFiscal = STRING(INTEGER(GC_Fiscal) - 1, "9999").
      FIND LAST  DOC-BUFFER 
           WHERE DOC-BUFFER.Fiscal_Year = LC_PFiscal
             AND DOC-BUFFER.Station_No  = INTEGER(GC_Station) NO-LOCK NO-ERROR.
      IF AVAILABLE DOC-BUFFER
         THEN LI_NewDoc = DOC-BUFFER.Doc_No + 1.
         ELSE LI_NewDoc = 1.
         
      FIND DOC-BUFFER WHERE RECID(DOC-BUFFER) = DOC-RECID 
                    EXCLUSIVE NO-WAIT NO-ERROR.
      IF NOT AVAILABLE DOC-BUFFER THEN DO:
         RUN AppMsg IN DQ-LIB1 ("GL0801", "I", OUTPUT LC_WORK).
         UNDO MAKE-REVERSE, RETURN "ERROR".
      END.
      IF YEAR(DOC-BUFFER.Doc_Date) <> INTEGER(LC_PFiscal) THEN DO:
         MESSAGE "Programming Error!" SKIP(1)
                 "Wrong Call to this Routine..." SKIP(1)
            VIEW-AS ALERT-BOX ERROR.
         UNDO MAKE-REVERSE, RETURN "ERROR".
      END.
      CREATE GLDOCHDR.
                    /* ....+....1....+....2....+....3....+....4.
                       Doc# 99/9999999 Dated: 99/99/9999 Reversed */
      ASSIGN GLDOCHDR.Doc_Desc = "Doc# " +
                 string(YEAR(DOC-BUFFER.Doc_Date),"9999") + "/" +
                 string(DOC-BUFFER.Station_No,"9999") + "/" + 
                 string(DOC-BUFFER.Doc_No,"9999999") + 
                 " Dated: "+ string(DOC-BUFFER.Doc_Date, "99/99/9999") +
                 " Reverse Document" + chr(13) + chr(10) +
                 DOC-BUFFER.Doc_Desc
             NEW-DOCNO = LC_PFiscal + "/" + string(INTEGER(GC_Station),"9999") + 
                        "/" + string(LI_NewDoc,"9999999")
             DOC-BUFFER.Doc_Desc = "Reversed by Doc# " + NEW-DOCNO +
                    chr(13) + chr(10) + DOC-BUFFER.Doc_Desc
             DOC-BUFFER.Reversed = yes
             GLDOCHDR.Fiscal_Year  = LC_PFiscal
             GLDOCHDR.Station_No   = INTEGER(GC_Station)
             GLDOCHDR.Doc_No       = LI_NewDoc
             GLDOCHDR.Doc_Date     = DATE(12,31,INTEGER(LC_PFiscal))
             GLDOCHDR.Doc_Source   = "97"         /* Reverse Document */
             GLDOCHDR.LC_Credit    = DOC-BUFFER.LC_Credit
             GLDOCHDR.LC_Debit     = DOC-BUFFER.LC_Debit
             GLDOCHDR.Link_Type    = DOC-BUFFER.Link_Type
             GLDOCHDR.Link_Refer   = DOC-BUFFER.Link_Refer
             GLDOCHDR.Nbr_Details  = DOC-BUFFER.Nbr_Details
             GLDOCHDR.User_No      = GI_UserNo
             GLDOCHDR.Balanced     = DOC-BUFFER.Balanced
             GLDOCHDR.Posted       = no
             GLDOCHDR.Reversed     = no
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
                 GLDOCDET.Doc_Libelle = "Rev." + DET-BUFFER.Doc_Libelle
                 GLDOCDET.Org_Cur     = DET-BUFFER.Org_Cur
                 GLDOCDET.OC_Amount   =   DET-BUFFER.OC_Amount
                 GLDOCDET.FC_Amount   = - DET-BUFFER.FC_Amount
                 GLDOCDET.LC_Amount   = - DET-BUFFER.LC_Amount
                 GLDOCDET.CC_Amount   = - DET-BUFFER.CC_Amount
                 GLDOCDET.Anl_Status  = ""
                 GLDOCDET.Formula_ID  = DET-BUFFER.Formula_ID.
      END.

      /*** POST Reversal Document ***/
      
      RUN acc\gl\Doc-Post.p (NEW-RECID).
      IF RETURN-VALUE <> "" THEN DO:
         UNDO MAKE-REVERSE, RETURN "ERROR".
      END.
      ASSIGN NEW_RECID = NEW-RECID.
      /* ************************************************************
         Since we're Posting a Document in Previous Year Then we need to
            UPDATE All Involved Accounts BBF in Current Year.
         ************************************************************ */
      RUN acc\gl\UpAccBBF.p (NEW-RECID).
      ASSIGN LC_WORK = RETURN-VALUE.
      IF LC_WORK <> "" THEN DO:
         UNDO MAKE-REVERSE, RETURN "ERROR".
      END.
      
   END.
   
RETURN "".

/* EOF acc\gl\DPrvRevr.p */
