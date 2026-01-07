/*   File: insur\reports\SendToQ.p
  Purpose: Send Printinf Records to Queue 
  Same as: insur\CrPrnDoc.p (Create DOCPRINT Record)
    Notes: POLCOM Record is Passed with a NO-LOCK Status (we CANNOT update),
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

DEF VAR LC_WordHdr                  AS CHAR NO-UNDO.
DEF VAR LC_WordDoc                  AS CHAR NO-UNDO.
DEF VAR LC_Lang                     AS CHAR NO-UNDO.
DEF VAR LC_PayMode                  AS CHAR NO-UNDO.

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

   FIND DOCPRINT WHERE DOCPRINT.DocType     = PC_DocType
                   AND DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                   AND DOCPRINT.Sub_SerNo   = PI_SubSerNo NO-LOCK NO-ERROR.
   IF NOT AVAILABLE DOCPRINT THEN DO:
      FIND DOCPRINT WHERE DOCPRINT.DocType     = PC_DocType
                      AND DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                      AND DOCPRINT.Sub_SerNo   = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
      IF NOT AVAILABLE DOCPRINT THEN DO:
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
      END.
      ELSE DO:
         ASSIGN DOCPRINT.Sub_SerNo = PI_SubSerNo.
         FOR EACH DOCDET WHERE DOCDET.DocType = DOCPRINT.DocType
                           AND DOCDET.Pol_SerNo = DOCPRINT.Pol_SerNo
                           AND DOCDET.Sub_SerNo = 0:
             DELETE DOCDET.
         END.
      END.
   END.
   IF PC_DocType = "01" AND
      (POLCOM.Src_of_Bus = "0") THEN DO:
      IF PI_SubSerNo > 0 THEN DO:
         FIND SUBFYL WHERE SUBFYL.Sub_SerNo = PI_SubSerNo NO-LOCK NO-ERROR.
         IF AVAILABLE SUBFYL THEN
            LC_PayMode = (IF SUBFYL.Sub_Status = "W" THEN "K" ELSE "").
      END.
      ELSE DO:
         LC_PayMode = POLCOM.Pay_Mode.
      END.
      IF LC_PayMode <> "K" THEN DO:
         FIND DOCPRINT WHERE DOCPRINT.DocType     = "03"
                         AND DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                         AND DOCPRINT.Sub_SerNo   = PI_SubSerNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE DOCPRINT THEN DO:
            FIND DOCPRINT WHERE DOCPRINT.DocType     = "03"
                            AND DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                            AND DOCPRINT.Sub_SerNo   = 0 EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
            IF AVAILABLE DOCPRINT THEN DO:
               FOR EACH DOCDET WHERE DOCDET.DocType = DOCPRINT.DocType
                                 AND DOCDET.Pol_SerNo = DOCPRINT.Pol_SerNo
                                 AND DOCDET.Sub_SerNo = 0:
                   DELETE DOCDET.
               END.
               DELETE DOCPRINT.
            END.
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
         END.
      END.
      FIND CODES WHERE CODES.Tbl_Name = "_ID-CARDS"
                   AND CODES.Code     = POLCOM.Product NO-LOCK NO-ERROR.
      IF AVAILABLE CODES THEN DO:
         IF (POLCOM.Policy_Seq MODULO 100) = 0 OR
            ENTRY(2,CODES.Eng_Short) = "A" THEN DO:
            FIND DOCPRINT WHERE DOCPRINT.DocType     = "ID"
                            AND DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                            AND DOCPRINT.Sub_SerNo   = 0 NO-LOCK NO-ERROR.
            IF NOT AVAILABLE DOCPRINT THEN DO:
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
      END.
   END.
   IF (PC_DocType = "01" OR             /* Policy/Amendment OR */
       PC_DocType = "11") THEN DO:      /* Policy Cancellation */
      FIND SUBFYL WHERE SUBFYL.Sub_SerNo = PI_SubSerNo NO-LOCK NO-ERROR.
      IF AVAILABLE SUBFYL AND
         CAN-FIND(FIRST FACESS WHERE FACESS.Pol_SerNo = POLCOM.Pol_Serno
                                 AND FACESS.FCStatus >= "5" 
                                 AND FACESS.CSign <= 3
                                 AND FACESS.StatusDate = SUBFYL.Issued NO-LOCK) THEN DO:
         FIND DOCPRINT WHERE DOCPRINT.DocType     = "02"
                         AND DOCPRINT.Pol_SerNo   = POLCOM.Pol_SerNo
                         AND DOCPRINT.Sub_SerNo   = PI_SubSerNo NO-LOCK NO-ERROR.
         IF NOT AVAILABLE DOCPRINT THEN DO:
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
   END.
END.
RETURN "".
