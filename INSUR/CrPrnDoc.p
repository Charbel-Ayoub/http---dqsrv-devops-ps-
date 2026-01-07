/*   File: insur\CrPrnDoc.p
  Purpose: Create DOCPRINT Record
    Notes: POLCOM Record is Passed with a SHARE-LOCK Status (we can update),
           DocType      Meaning
           -------      -------
           01           Policy/Amendment
           02           R/I Slip
           03           Premium Receipt
           11           Policy Cancellation
           12           R/I Slip Cancellation
           13           Premium Cancellation
           21           Non-Technical Endorsement
           31           Cancellation Notice
*/

DEF PARAMETER BUFFER POLCOM         FOR  POLCOM.
DEF INPUT  PARAMETER PC_DocType     AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PI_SubSerNo    AS INT  NO-UNDO.
DEF INPUT  PARAMETER PC_NTEndDoc    AS CHAR NO-UNDO.
{incl\sysvar.i}

DEF VAR LC_WordHdr                  AS CHAR NO-UNDO.
DEF VAR LC_WordDoc                  AS CHAR NO-UNDO.
DEF VAR LC_DocTypeVG                AS CHAR NO-UNDO.
DEF VAR LC_Lang                     AS CHAR NO-UNDO.
DEF VAR LC_ColCode                  AS CHAR NO-UNDO.
DEF VAR LC_PayMode                  AS CHAR NO-UNDO.
DEF VAR LD_PremiumMBI               AS DEC  NO-UNDO.
DEF VAR LC_wordingMBI               AS CHAR NO-UNDO.
DEF VAR LC_WordHdrMBI               AS CHAR NO-UNDO.
DEF VAR LC_WordDocMBI               AS CHAR NO-UNDO.


ASSIGN LC_Lang = (IF POLCOM.Lang = "0" THEN "E" 
                     ELSE (IF POLCOM.Lang = "1" THEN "F" ELSE "A")).
CASE PC_DocType:
     WHEN "01" THEN DO:
          IF POLCOM.Src_of_Bus = "0" THEN DO:   /* Direct Business */
             ASSIGN LC_WordHdr = STRING(POLCOM.Product,"XXX") + "-" + LC_Lang
                    LC_WordDoc = LC_WordHdr.
          END.
          ELSE DO:                              /* Accepted Business */
             ASSIGN LC_WordHdr = "ACCBUS"
                    LC_WordDoc = "ACCBUS".
          END.
      END.
     WHEN "03" THEN DO:
          ASSIGN LC_WordHdr = "PRMRCPT"
                 LC_WordDoc = "PRMRCPT".
      END.
     WHEN "11" THEN DO:
          ASSIGN LC_WordHdr = "POLCANC"
                 LC_WordDoc = "POLCANC" + LC_Lang.
      END.
     WHEN "13" THEN DO:
          ASSIGN LC_WordHdr = "PRMCANC"
                 LC_WordDoc = "PRMCANC" + LC_Lang.
      END.
     WHEN "21" THEN DO:
          ASSIGN LC_WordHdr = PC_NTEndDoc
                 LC_WordDoc = PC_NTEndDoc + LC_Lang.
      END.
     WHEN "31" THEN DO:
          ASSIGN LC_WordHdr = "CANCNOT"
                 LC_WordDoc = "CANCNOT" + LC_Lang.
      END.
END CASE.

DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR":

   CREATE DOCPRINT.
   ASSIGN DOCPRINT.DocType     = PC_DocType
          DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
          DOCPRINT.Sub_SerNo   = PI_SubSerNo
          DOCPRINT.Product     = POLCOM.Product
          DOCPRINT.WordDoc     = LC_WordDoc
          DOCPRINT.WordHdr     = LC_WordHdr
          DOCPRINT.CreatedOn   = TODAY
          DOCPRINT.DocLang     = (IF PC_DocType = "03" THEN "0" ELSE POLCOM.Lang)
          DOCPRINT.IsPrinted   = no
          DOCPRINT.PrintedBy   = 0
          DOCPRINT.PrintedOn   = ?
          DOCPRINT.ReprintBy   = 0
          DOCPRINT.ReprintOn   = ?
          DOCPRINT.Reprints    = 0.

   IF PC_DocType = "01" OR
      PC_DocType = "21" AND
      (POLCOM.Src_of_Bus = "0") THEN DO:
      LC_PayMode = "".
      IF PI_SubSerNo > 0 THEN DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = PI_SubSerNo NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN
            LC_PayMode = (IF SUBFYL.Sub_Status = "W" THEN "K" ELSE "").
      END.
      ELSE DO:
         LC_PayMode = POLCOM.Pay_Mode.
      END.
      
      IF LC_PayMode <> "K" THEN DO:
            CREATE DOCPRINT.
            ASSIGN DOCPRINT.DocType     = "03"        /* Premium Receipt */
                   DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                   DOCPRINT.Sub_SerNo   = PI_SubSerNo
                   DOCPRINT.Product     = POLCOM.Product
                   DOCPRINT.WordDoc     = "PRMRCPT"
                   DOCPRINT.WordHdr     = "PRMRCPT"
                   DOCPRINT.CreatedOn   = TODAY
                   DOCPRINT.DocLang     = "0"
                   DOCPRINT.IsPrinted   = no
                   DOCPRINT.PrintedBy   = 0
                   DOCPRINT.PrintedOn   = ?
                   DOCPRINT.ReprintBy   = 0
                   DOCPRINT.ReprintOn   = ?
                   DOCPRINT.Reprints    = 0.
            FIND CODES WHERE CODES.Tbl_Name = "_ID-CARDS"
                         AND CODES.Code     = POLCOM.Product NO-LOCK NO-ERROR.
            IF AVAILABLE CODES THEN DO:
               IF (POLCOM.Policy_Seq MODULO 100) = 0 OR
                  ENTRY(2,CODES.Eng_Short) = "A" THEN DO:
                  CREATE DOCPRINT.
                  ASSIGN DOCPRINT.DocType     = "ID"        /* ID Card */
                         DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                         DOCPRINT.Sub_SerNo   = PI_SubSerNo
                         DOCPRINT.Product     = POLCOM.Product
                         DOCPRINT.WordDoc     = ENTRY(1, CODES.Eng_Short)
                         DOCPRINT.WordHdr     = DOCPRINT.WordDoc
                         DOCPRINT.CreatedOn   = TODAY
                         DOCPRINT.DocLang     = POLCOM.Lang
                         DOCPRINT.IsPrinted   = no
                         DOCPRINT.PrintedBy   = 0
                         DOCPRINT.PrintedOn   = ?
                         DOCPRINT.ReprintBy   = 0
                         DOCPRINT.ReprintOn   = ?
                         DOCPRINT.Reprints    = 0.
               END.
            END.
            FIND CODES WHERE CODES.Tbl_Name = "MBI_PRODUCT"
                         AND CODES.Code     = POLCOM.Product NO-LOCK NO-ERROR.
            IF AVAILABLE CODES THEN DO:
                    ASSIGN LD_PremiumMBI = POLCOM.Total_Premium
                           LC_ColCode    = POLCOM.COL_Code.
                    IF PI_SubSerNo <> 0 THEN DO:
                       FIND SUBFYL WHERE SUBFYL.Pol_SerNo = POLCOM.Pol_SerNo 
                                     AND SUBFYL.Sub_SerNo = PI_SubSerNo NO-LOCK NO-ERROR.
                       IF AVAILABLE SUBFYL THEN ASSIGN LD_PremiumMBI = SUBFYL.FC_Total.
                    END.
                    FIND CURRENCY WHERE CURRENCY.Cur_Code = POLCOM.Cur_Code NO-LOCK NO-ERROR.
                    IF AVAILABLE CURRENCY THEN DO:
                        IF POLCOM.LANG = "1"  THEN DO:
                           RUN lib\DecTFWrd.P(LD_PremiumMBI, OUTPUT LC_WORDINGMBI).
                           LC_WORDINGMBI = "(" + LC_WORDINGMBI + " " + CURRENCY.Cur_FDesc + " " + "Seulement.)".
                        END.
                        ELSE DO:
                           RUN lib\DecTOWrd.P(LD_PremiumMBI, OUTPUT LC_WORDINGMBI).
                           LC_WORDINGMBI = "(Only " + LC_WORDINGMBI + " " + CURRENCY.Cur_Desc + " " + ")".
                        END.
                        ASSIGN LC_DOCTYPEVG = "VG".
                        ASSIGN LC_WorddocMBI = STRING(POLCOM.Expiry,"99/99/9999")   
                               LC_WordhdrMBI = STRING(LD_PremiumMBI,">>>,>>>,>>9.99") + "|" + LC_WORDINGMBI + "|".
                        CREATE DOCPRINT.
                        ASSIGN DOCPRINT.DocType     = LC_DOCTYPEVG       /* Vignette */
                               DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                               DOCPRINT.Sub_SerNo   = PI_SubSerNo
                               DOCPRINT.Product     = POLCOM.Product
                               DOCPRINT.WordDoc     = CODES.Frn_Full + LC_lang
                               DOCPRINT.WordHdr     = DOCPRINT.WordDoc
                               DOCPRINT.Data1       = LC_WorddocMBI
                               DOCPRINT.Data2       = LC_WordhdrMBI
                               DOCPRINT.CreatedOn   = TODAY
                               DOCPRINT.DocLang     = POLCOM.Lang
                               DOCPRINT.IsPrinted   = no
                               DOCPRINT.PrintedBy   = 0
                               DOCPRINT.PrintedOn   = ?
                               DOCPRINT.ReprintBy   = 0
                               DOCPRINT.ReprintOn   = ?
                               DOCPRINT.Reprints    = 0.
                    END.
               END.
           END.
      END.

   
   IF (PC_DocType = "01" OR             /* Policy/Amendment */
       PC_DocType = "11") AND           /* Policy Cancellation */
      CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_Serno
                              AND (FACESS.FCStatus >= "5" OR
                                   FACESS.FCStatus <= "6") NO-LOCK) THEN DO:
      CREATE DOCPRINT.
      ASSIGN DOCPRINT.DocType     = "02"        /* Facult R/I Placement */
             DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
             DOCPRINT.Sub_SerNo   = PI_SubSerNo
             DOCPRINT.Product     = POLCOM.Product
             DOCPRINT.WordDoc     = "FACPLAC"
             DOCPRINT.WordHdr     = "FACPLAC"
             DOCPRINT.CreatedOn   = TODAY
             DOCPRINT.DocLang     = POLCOM.Lang
             DOCPRINT.IsPrinted   = no
             DOCPRINT.PrintedBy   = 0
             DOCPRINT.PrintedOn   = ?
             DOCPRINT.ReprintBy   = 0
             DOCPRINT.ReprintOn   = ?
             DOCPRINT.Reprints    = 0.
   END.
END.
RETURN "".
