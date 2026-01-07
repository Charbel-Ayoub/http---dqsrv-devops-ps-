/*   File: insur\group\CopyGrp.i 
  Purpose: Duplicate Group
  Used in: insur\groups\...\GROUPS.w
*/
DEF VAR LC_FromGroupID  LIKE GROUPS.Group_ID    NO-UNDO.
DEF VAR LI_FromSerNo      AS INT                NO-UNDO.
DEF VAR LI_PolSerial      AS INT                NO-UNDO.
DEF VAR LI_MTrfSerNo      AS INT                NO-UNDO.
DEF VAR LC_MedProd        AS CHAR               NO-UNDO.

ASSIGN LL_Work      = no
       LI_FromSerNo = MAIN-BUFFER.Grp_SerNo
       LI_PolSerial = B-GRPPOL.GRP_Serial
       LC_MedProd   = "".

MESSAGE "Sure you wish to Overwrite the " + CAPS(GROUPS.Group_ID) + " Group's" SKIP
        "Structure by the Most Recent Structure of " + CAPS(LC_FromGroup) + "?" SKIP(1)
        "Note: This will delete the Whole Current Structure." SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm"
    UPDATE LL_Work.
IF NOT LL_Work THEN RETURN "ERROR".

COPY-BLOCK:
DO TRANSACTION
   ON ERROR  UNDO COPY-BLOCK, RETURN "ERROR"
   ON ENDKEY UNDO COPY-BLOCK, RETURN "ERROR"
   ON STOP   UNDO COPY-BLOCK, RETURN "ERROR"
   ON QUIT   UNDO COPY-BLOCK, RETURN "ERROR"
   WITH FRAME MAIN-FRAME:
   /* SUB-GROUPS */
   FOR EACH B-GRPSUB WHERE B-GRPSUB.Grp_SerNo = GROUPS.Grp_SerNo:
       DELETE B-GRPSUB.
   END.
   FOR EACH GRPSUB WHERE GRPSUB.Grp_SerNo = LI_FromSerNo NO-LOCK:
       CREATE      B-GRPSUB.
       BUFFER-COPY   GRPSUB
                TO B-GRPSUB
            ASSIGN B-GRPSUB.Grp_SerNo = GROUPS.Grp_SerNo NO-ERROR.
       IF ERROR-STATUS:ERROR THEN DO:
          RUN BUF-COPY-ERROR ("Sub-Group").
          UNDO COPY-BLOCK, RETURN "ERROR".
       END.
   END.
   /* GROUP COLUMS */
   FOR EACH B-GRPCOL WHERE B-GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo:
       DELETE B-GRPCOL.
   END.
   FOR EACH GRPCOL WHERE GRPCOL.Grp_SerNo = LI_FromSerNo NO-LOCK:
       CREATE      B-GRPCOL.
       BUFFER-COPY   GRPCOL
                TO B-GRPCOL
            ASSIGN B-GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo NO-ERROR.
       IF ERROR-STATUS:ERROR THEN DO:
          RUN BUF-COPY-ERROR ("Group Bordereau Column").
          UNDO COPY-BLOCK, RETURN "ERROR".
       END.
   END.
   /* GROUP CATEGORIES*/
   FOR EACH B-GRPKTG WHERE B-GRPKTG.Grp_SerNo = GROUPS.Grp_SerNo:
       DELETE B-GRPKTG.
   END.
   FOR EACH GRPKTG WHERE GRPKTG.Grp_SerNo = LI_FromSerNo NO-LOCK:
       CREATE      B-GRPKTG.
       BUFFER-COPY   GRPKTG
                TO B-GRPKTG
            ASSIGN B-GRPKTG.Grp_SerNo = GROUPS.Grp_SerNo NO-ERROR.
       IF ERROR-STATUS:ERROR THEN DO:
          RUN BUF-COPY-ERROR ("Group Category").
          UNDO COPY-BLOCK, RETURN "ERROR".
       END.
   END.

   /* GROUP BENEFITS */
   FOR EACH B-GRPBNF WHERE B-GRPBNF.Grp_Serial = GRPPOL.Grp_Serial:
       FOR EACH POLCOM WHERE POLCOM.Pol_SerNo = B-GRPBNF.Pol_SerNo:
           FOR EACH POLATM WHERE POLATM.Pol_SerNo = POLCOM.Pol_SerNo:
               DELETE POLATM.
           END.
           FOR EACH POLSPCL WHERE POLSPCL.Pol_SerNo = POLSPCL.Pol_SerNo:
               DELETE POLSPCL.
           END.
           DELETE POLCOM.
       END.
       DELETE B-GRPBNF.
   END.
   FOR EACH GRPBNF WHERE GRPBNF.Grp_Serial = LI_PolSerial NO-LOCK:
       CREATE      B-GRPBNF.
       BUFFER-COPY   GRPBNF
                TO B-GRPBNF
            ASSIGN B-GRPBNF.Grp_Serial = GRPPOL.Grp_Serial 
                   B-GRPBNF.Pol_SerNo  = 0 NO-ERROR.
       IF ERROR-STATUS:ERROR THEN DO:
          RUN BUF-COPY-ERROR ("Group Benefit").
          UNDO COPY-BLOCK, RETURN "ERROR".
       END.
       IF GRPBNF.Major_Benefit = "6" AND 
          LC_MedProd = "" THEN
          ASSIGN LC_MedProd = GRPBNF.Product.
   END.

   /* GROUP COVERAGES */
   FOR EACH B-GRPCVR WHERE B-GRPCVR.Grp_Serial = GRPPOL.Grp_Serial:
       DELETE B-GRPCVR.
   END.
   FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = LI_PolSerial NO-LOCK:
       CREATE      B-GRPCVR.
       BUFFER-COPY   GRPCVR
                TO B-GRPCVR
            ASSIGN B-GRPCVR.Grp_Serial = GRPPOL.Grp_Serial NO-ERROR.
       IF ERROR-STATUS:ERROR THEN DO:
          RUN BUF-COPY-ERROR ("Group Cover").
          UNDO COPY-BLOCK, RETURN "ERROR".
       END.
       ASSIGN B-GRPCVR.Adj_Ratio  = 0
              B-GRPCVR.Avg_Age    = 0
              B-GRPCVR.Avg_Rate   = 0
              B-GRPCVR.Avg_SI     = 0
              B-GRPCVR.Catas_Load = 0
              B-GRPCVR.Final_Rate = 0
              B-GRPCVR.Geo_Load   = 0 
              B-GRPCVR.NbrInsured = 0 
              B-GRPCVR.Rate_AL    = 0
              B-GRPCVR.Rate_BL    = 0
              B-GRPCVR.TotPrem    = 0
              B-GRPCVR.Vol_Disc   = 0.
   END.
   /* GROUP MEDICAL TARIF */
   IF LC_MedProd <> "" THEN DO:
      FOR EACH B-PRODTRF WHERE B-PRODTRF.Product = LC_MedProd
                           AND B-PRODTRF.Str_No  = GRPPOL.Grp_Serial:
          DELETE B-PRODTRF.
      END.
      FOR EACH PRODTRF WHERE PRODTRF.Product = LC_MedProd
                         AND PRODTRF.Str_No  = LI_PolSerial NO-LOCK:
          CREATE      B-PRODTRF.
          BUFFER-COPY   PRODTRF
                   TO B-PRODTRF
               ASSIGN B-PRODTRF.Str_No = GRPPOL.Grp_Serial NO-ERROR.
          IF ERROR-STATUS:ERROR THEN DO:
             RUN BUF-COPY-ERROR ("Group Medical Tarif").
             UNDO COPY-BLOCK, RETURN "ERROR".
          END.
      END.
   END.
END.  
RETURN "".
