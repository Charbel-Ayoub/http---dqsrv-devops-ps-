
PROCEDURE DistributeRisk :

DEF VAR LL_Shield      AS LOG  NO-UNDO.
DEF VAR LD_TTYLimit    AS DEC  NO-UNDO.
DEF VAR LD_PolCYRate   AS DEC  NO-UNDO.
DEF VAR LD_LimCYRate   AS DEC  NO-UNDO.
DEF VAR LC_Program     AS CHAR NO-UNDO.

DEF VAR LINSPIN        AS INT  NO-UNDO.

FOR EACH CESSION WHERE CESSION.Product = POLCOM.Product
                  AND CESSION.Policy_No = POLCOM.Policy_No
                  AND CESSION.Pol_SerNo = POLCOM.Pol_SerNo
                  AND CESSION.Rec_Sign = "0":
   FIND PRODRI WHERE PRODRI.Product    = CESSION.Product
                 AND PRODRI.Class_Code = CESSION.Class_Code NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODRI THEN RETURN "NO-PRODRI".

   /* new */
   ASSIGN LINSPIN = (IF CESSION.PIN = 0 THEN POLCOM.INSPIN ELSE CESSION.PIN).

   ASSIGN LL_AccumPIN  = no
          LD_AccumSAR  = 0
          LC_AccumList = (IF CESSION.AccumList <> "" 
                             THEN CESSION.AccumList
                             ELSE "0,0,0,0,0,0,0,0,0")
          LC_Program   = "insur\prod\PINAccum.p"
          LC_Program   = GetProgram(LC_Program, GL_Develop).
   IF PRODUCT.Ins_Person AND 
      PRODUCT.Category <> "H" THEN DO:
      RUN VALUE(LC_Program) (LINSPIN, PRODRI.Class_Code, POLCOM.Pol_SerNo,
                             OUTPUT LC_AccumList).
   END.
   ASSIGN LD_AccumSAR = DECIMAL(ENTRY(1,LC_AccumList))
          LL_AccumPIN = (LD_AccumSAR > 0).
   RUN DistributePath.
   IF RETURN-VALUE <> "" THEN DO:
      LC_Work = RETURN-VALUE.
      RETURN LC_Work.
   END.
   LL_Shield = no.
   IF PRODRI.TTYShieldLimit > 0 THEN DO:
      IF POLCOM.Cur_code = PRODUCT.Cur_Code THEN DO:
         LD_TTYLimit = PRODRI.TTYShieldLimit.
      END.
      ELSE DO:
         RUN lib\GetCYRat.p (TODAY, POLCOM.Cur_Code,  OUTPUT LD_PolCYRate).
         RUN lib\GetCYRat.p (TODAY, PRODUCT.Cur_Code, OUTPUT LD_LimCYRate).
         ASSIGN LD_TTYLimit = ROUND(PRODRI.TTYShieldLimit * LD_LimCYRate / LD_PolCYRate, 0).
      END.
      IF LD_TTYLimit < (CESSION.Sum_at_Risk - CESSION.FacSAR) THEN DO:
         LL_Shield = yes.
      END.
   END.
   IF LL_Shield THEN RETURN "SHIELD-TTY-LIMIT".
END.

RETURN "".
END PROCEDURE.
