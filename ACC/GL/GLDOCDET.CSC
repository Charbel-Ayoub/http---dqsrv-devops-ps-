/*---------------------------------------------------------------------
     TEMPLATE: PARCHILD.w
       AUTHOR: DATA QUEST - Nabil J. Salloum
         DATE: October 11, 1995.

         File: acc\gl\gldocdet.csc
----------------------------------------------------------------------*/
/*  BEFORE DISPLAYING CHILD-UPDATE-FRAME --------------------*/
PROCEDURE PRE-CHILD-DISPLAY:

END PROCEDURE.

/*  AFTER MOVE IN CHILD-UPDATE-FRAME ------------------------*/
PROCEDURE CHILD-AFTER-MOVE:
    Run Set_Child_Frame.
END PROCEDURE.

/*  BEFORE ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-PRE-ADD:
   DEF VAR LI_SeqNo LIKE GLDOCHDR.Doc_No.
 
   FIND LAST  CHILD-BUFFER 
        WHERE CHILD-BUFFER.Fiscal_Year = GLDOCHDR.Fiscal_Year
          AND CHILD-BUFFER.Station_No  = GLDOCHDR.Station_No
          AND CHILD-BUFFER.Doc_No      = GLDOCHDR.Doc_No
            NO-LOCK NO-ERROR.
   IF AVAILABLE CHILD-BUFFER
      THEN LI_SeqNo = CHILD-BUFFER.Doc_Seq + 1.
      ELSE LI_SeqNo = 1.
 
   Assign GLDOCDET.Third_Party = no
          GLDOCDET.Doc_Seq  = LI_SeqNo
          GLDOCDET.PIN = 0
          GLDOCDET.PIN_Seq = 0
          GLDOCDET.GL_NO = ""
          GLDOCDET.Anl_Status = ""
          GLDOCDET.Cur_Code = CY_LC_Code
          GLDOCDET.Doc_Libelle = ""
          GLDOCDET.FC_Amount = 0
          GLDOCDET.LC_Amount = 0
          GLDOCDET.Org_Cur = ""
          GLDOCDET.OC_Amount = 0
          GLDOCDET.Formula_ID = "".
   RUN Set_Child_Frame.
END PROCEDURE.

/*  AFTER  ADDING a CHILD ---------------------------------- */
PROCEDURE CHILD-AFTER-ADD:
    RUN CHILD-AFTER-EDIT.
END PROCEDURE.

/*  BEFORE EDITING a CHILD --------------------------------- */

PROCEDURE CHILD-PRE-EDIT:
   RUN Set_Child_Frame.
END PROCEDURE.

/*  AFTER  EDITING a CHILD --------------------------------- */
PROCEDURE CHILD-AFTER-EDIT:
DEF VAR LD_CCAMT LIKE GLDOCDET.CC_AMOUNT NO-UNDO.
DO WITH FRAME CHILD-UPDATE-FRAME:   
   IF LC_Action = "Edit" THEN
      IF GLDOCDET.LC_Amount > 0
         THEN Assign LD_LCCR = LD_LCCR - GLDOCDET.LC_Amount.
         ELSE Assign LD_LCDB = LD_LCDB + GLDOCDET.LC_Amount.
         
   Assign GLDOCDET.FC_Amount = IF LD_FCDebit > 0 THEN - LD_FCDebit
                                                 ELSE   LD_FCCredit
          GLDOCDET.LC_Amount = IF LD_LCDebit > 0 THEN - LD_LCDebit
                                                 ELSE   LD_LCCredit
          LD_CCAMT           = IF LD_LCDebit > 0 THEN - LD_LCDebit
                                                 ELSE   LD_LCCredit
          GLDOCDET.CC_Amount = 
              (IF CY_CC_CODE = GLDOCDET.Cur_Code
                  THEN GLDOCDET.FC_Amount
                  ELSE ROUND(LD_CCAMT / LD_CCRate, 2))
          LL_DETAILS = yes.
   
   IF GLDOCDET.LC_Amount > 0
         THEN Assign LD_LCCR = LD_LCCR + GLDOCDET.LC_Amount.
         ELSE Assign LD_LCDB = LD_LCDB - GLDOCDET.LC_Amount.
   Assign LD_Diff = LD_LCCR - LD_LCDB
          LD_Diff:BGCOLOR = (IF LD_Diff < 0 THEN 4 ELSE 1)
          LD_Diff = (IF LD_Diff < 0 THEN - LD_Diff ELSE LD_Diff). 

END.
END PROCEDURE.

/*  BEFORE DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-PRE-DELETE:

END PROCEDURE.

/*  AFTER  DELETING a CHILD -------------------------------- */
PROCEDURE CHILD-AFTER-DELETE:

END PROCEDURE.

/* EOF */
