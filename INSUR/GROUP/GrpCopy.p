/*   File: insur\Group\GrpCopy.p
  Purpose: Copy Group Policy Tree
*/

DEF PARAMETER BUFFER POLCOM FOR  POLCOM.
DEF OUTPUT PARAMETER PI_PolSerNo AS INT    NO-UNDO.
DEF VAR LC_Program               AS CHAR   NO-UNDO.
DEF VAR LI_FromSMANo             AS INT    NO-UNDO.
DEF VAR LI_ToSMANo               AS INT    NO-UNDO.
DEF VAR i                        AS INT    NO-UNDO.
DEF VAR LC_Work                  AS CHAR   NO-UNDO.
DEF VAR LI_Work                  AS INT    NO-UNDO.
DEF VAR LL_Work                  AS LOG    NO-UNDO.
DEF VAR LC_Msg                   AS CHAR   NO-UNDO.
DEF VAR LC_NewList               AS CHAR   NO-UNDO.
DEF VAR LC_Cover                 AS CHAR   NO-UNDO.
DEF VAR LI_PathSeq               AS INT    NO-UNDO.
DEF VAR iRepeat                  AS INT    NO-UNDO.

{incl\sysvar.i}
{incl\GetProg.i}

DEF BUFFER S-POLCOM   FOR POLCOM.
DEF BUFFER B-POLCOM   FOR POLCOM.
DEF BUFFER B-POLATM   FOR POLATM.
DEF BUFFER B-POLSPCL  FOR POLSPCL.

COPY-POLICY:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   
   FIND PRODUCT WHERE PRODUCT.Product = POLCOM.Product NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
   FIND PRODSTR WHERE PRODSTR.Product = PRODUCT.Product 
                  AND PRODSTR.Str_No  = PRODUCT.Prod_Str NO-LOCK NO-ERROR.
     IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODSTR".
   /* For Open Cover Policy we just Copy the First SMA since the 
      rest represents the Certificates */
   ASSIGN LI_FromSMANo = 1
          LI_ToSMANo   = (IF PRODUCT.Open_Cover THEN 1 ELSE 999999999)
          LC_Program = "".

   CREATE B-POLCOM.
   BUFFER-COPY   POLCOM
            TO B-POLCOM
        ASSIGN B-POLCOM.Pol_SerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
               B-POLCOM.Rec_Type  = "0"
               B-POLCOM.OldSystem = no
               B-POLCOM.Fac_Share  = 0
               B-POLCOM.Status_Code = "5"
               B-POLCOM.Status_Date = TODAY 
               B-POLCOM.User_No     = GI_UserNo
               B-POLCOM.Str_No    = (IF POLCOM.OldSystem
                                        THEN PRODUCT.Prod_Str
                                        ELSE POLCOM.Str_No).

   iRepeat = 0.
   GET-POLSERNO:
   REPEAT:
      FIND LAST S-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
      IF AVAILABLE S-POLCOM THEN DO:
         ASSIGN PI_PolSerNo  = S-POLCOM.Pol_SerNo + 1.
         ASSIGN B-POLCOM.Pol_SerNo = PI_PolSerNo NO-ERROR.
         IF NOT ERROR-STATUS:ERROR THEN LEAVE GET-POLSERNO.
      END.
      iRepeat = iRepeat + 1.
      IF iRepeat > 10000 THEN DO:
         MESSAGE "Something Wrong is taking place!" SKIP(1)
                  "10,000 retries were made to Create" SKIP
                  "a Proposal without Success.!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING
              TITLE "Contention on Policy File".
         PI_PolSerNo = 0.
         UNDO COPY-POLICY, RETURN "CONTENTION".
      END.
   END.      

   FOR EACH POLATM  WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo NO-LOCK:
       CREATE B-POLATM.
       BUFFER-COPY   POLATM
                TO B-POLATM
            ASSIGN B-POLATM.Pol_SerNo = PI_PolSerNo.
   END.

   /* Copy User-Defined Records Only */
   FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo 
                      AND POLSPCL.UserDefined = yes NO-LOCK:
       CREATE B-POLSPCL.
       BUFFER-COPY   POLSPCL
                TO B-POLSPCL
       ASSIGN B-POLSPCL.Pol_SerNo = PI_PolSerNo.
   END.      
END.
RETURN "".

/* eof insur\group\GrpCopy.p */
