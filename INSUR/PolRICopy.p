/*   File: insur\PolRICopy.p
  Purpose: Copy Policy Tree when Renewing R/I Cession for Single Premium Policies
    Notes: IF PRODUCT.TemplateCode  is Empty then
              THEN No SMA Record Exists
              ELSE RUN insur\prod\XXXXXCPY.p   where
                   XXXXX = TRIM(PRODUCT.TemplateCode).
*/

DEF PARAMETER BUFFER POLCOM FOR  POLCOM.

DEF PARAMETER BUFFER PRODUCT FOR  PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR  PRODSTR.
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
DEF BUFFER B-POLSMA   FOR POLSMA.
DEF BUFFER B-POLSDATA FOR POLSDATA.


DEF BUFFER B-FLEETDET FOR FLEETDET.
DEF BUFFER B-FLEETPOL FOR FLEETPOL.
DEF BUFFER B-PRODSTR  FOR PRODSTR.
DEF BUFFER S-PRODSTR  FOR PRODSTR.
DEF BUFFER B-PRODTRF  FOR PRODTRF.

COPY-POLICY:
DO TRANSACTION
   ON ERROR  UNDO, RETURN "ERROR"
   ON QUIT   UNDO, RETURN "ERROR"
   ON ENDKEY UNDO, RETURN "ERROR"
   ON STOP   UNDO, RETURN "ERROR":
   
   ASSIGN LI_FromSMANo = 1
          LI_ToSMANo   = 999999999
          LC_Program = "".
   IF PRODUCT.TemplateCode <> "" THEN DO:
      ASSIGN LC_Program = "insur\prod\" + TRIM(PRODUCT.TemplateCode) + "Cpy.p"
             LC_Program = GetProgram(LC_Program, GL_Develop).
      IF SEARCH(LC_Program) = ? THEN DO:
         MESSAGE "Copy Program for Product SMA" SKIP
                 "is Not Found - Cannot Copy Policy"
            VIEW-AS ALERT-BOX ERROR.
         UNDO COPY-POLICY, RETURN "NO-COPYPRG".
      END.
   END.
   CREATE B-POLCOM.
   BUFFER-COPY   POLCOM
            TO B-POLCOM
        ASSIGN B-POLCOM.Pol_SerNo = - ((GI_UserNo * 1000) + INTEGER(GC_Station))
               B-POLCOM.Rec_Type  = "1"
               B-POLCOM.OldSystem = no                
               B-POLCOM.Policy_Seq = POLCOM.Policy_Seq + 1.
   iRepeat = 0.
   GET-POLSERNO:
   REPEAT:
      FIND LAST S-POLCOM USE-INDEX POLSERNO NO-LOCK NO-ERROR.
      IF AVAILABLE S-POLCOM THEN DO:
         ASSIGN PI_PolSerNo  = S-POLCOM.Pol_SerNo + 1.
         ASSIGN B-POLCOM.Pol_SerNo = PI_PolSerNo NO-ERROR.
         IF NOT ERROR-STATUS:ERROR AND
            PI_PolSerNo > 0 THEN LEAVE GET-POLSERNO.
      END.
      iRepeat = iRepeat + 1.
      IF iRepeat > 1000 THEN DO:
         MESSAGE "Something Wrong is taking place!" SKIP(1)
                  "1,000 retries were made to Create" SKIP
                  "a Proposal without Success.!" SKIP(1)
               VIEW-AS ALERT-BOX WARNING
              TITLE "Contention on Policy File".
         PI_PolSerNo = 0.
         UNDO COPY-POLICY, RETURN "CONTENTION".
      END.
   END.      

   FOR EACH POLATM  WHERE POLATM.Pol_SerNo  = POLCOM.Pol_SerNo 
                      AND POLATM.SMA_No    >= LI_FromSMANo
                      AND POLATM.SMA_No    <= LI_ToSMANo NO-LOCK:
       CREATE B-POLATM.
       BUFFER-COPY   POLATM
                TO B-POLATM
            ASSIGN B-POLATM.Pol_SerNo = PI_PolSerNo.
   END.

   /* Copy User-Defined Records Only */
   FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       CREATE B-POLSPCL.
       BUFFER-COPY   POLSPCL
                TO B-POLSPCL
       ASSIGN B-POLSPCL.Pol_SerNo = PI_PolSerNo.
   END.      

   FOR EACH POLSMA WHERE POLSMA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       CREATE B-POLSMA.
       BUFFER-COPY   POLSMA
                TO B-POLSMA
       ASSIGN B-POLSMA.Pol_SerNo  = PI_PolSerNo.
   END.      

   FOR EACH POLSDATA WHERE POLSDATA.Pol_SerNo = POLCOM.Pol_SerNo NO-LOCK:
       CREATE B-POLSDATA.
       BUFFER-COPY   POLSDATA
                TO B-POLSDATA
       ASSIGN B-POLSDATA.Pol_SerNo = PI_PolSerNo.
   END.      

   IF LC_Program = "" OR
      B-POLCOM.Src_of_Bus = "1" THEN RETURN "".
   RUN VALUE(LC_Program) (POLCOM.Pol_SerNo, PI_PolSerNo, yes).
   IF RETURN-VALUE = "LOCKED" THEN DO:
      MESSAGE "Record is Locked by Another User" SKIP
              "Please, Try Sometimes Later."
         VIEW-AS ALERT-BOX ERROR.
      UNDO COPY-POLICY, RETURN "ERROR".
   END.
   ELSE DO:
      IF RETURN-VALUE = "NOT-FOUND" THEN DO:
         MESSAGE "No Subject Matter Assured Record was Found!"
            VIEW-AS ALERT-BOX ERROR.
         UNDO COPY-POLICY, RETURN "ERROR".
      END.
   END.
END.
RETURN "".


/* eof insur\PolRICopy.p */
