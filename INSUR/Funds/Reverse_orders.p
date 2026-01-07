/* =======================================================================
      FILE: insur\Funds\Reverse_Orders.p
      PURPOSE: Reverse Orders 
==========================================================================*/
{INCL\SYSVAR.I}
{incl\getprog.i}
DEFINE INPUT PARAMETER PC_Fiscal    AS CHAR NO-UNDO.
DEFINE INPUT PARAMETER PC_Station   AS CHAR NO-UNDO.
DEFINE INPUT PARAMETER PI_OrdNo     AS INT  NO-UNDO.

DEF VAR LI_ORDNO        AS INT   NO-UNDO.
DEF VAR LI_SEQ          AS INT   NO-UNDO.
DEF VAR LR_RECID        AS RECID NO-UNDO.

DEF BUFFER b-ordtrn  FOR ordtrn.
DEF BUFFER bb-ordtrn FOR ordtrn.

    
RUN Reverse_Ord .
IF RETURN-VALUE <> "" THEN RETURN RETURN-VALUE.

RETURN "".


PROCEDURE reverse_ord:
RVRS-TRN:
DO TRANSACTION
    ON ERROR  UNDO RVRS-TRN, RETURN "ERROR-RVRS-TRN"
    ON ENDKEY UNDO RVRS-TRN, RETURN "ENDKEY-RVRS-TRN"
    ON STOP   UNDO RVRS-TRN, RETURN "STOP-RVRS-TRN"
    ON QUIT   UNDO RVRS-TRN, RETURN "QUIT-RVRS-TRN":

    ASSIGN LI_ORDNO = 0
           LI_SEQ   = 0.
    FOR EACH B-ORDTRN WHERE B-ORDTRN.OrdTrn_FiscaL   = PC_Fiscal   /* bT-ORDTRN.OrdTrn_FiscaL  */
                        AND B-ORDTRN.OrdTrn_Station  = PC_Station  /* bT-ORDTRN.OrdTrn_Station*/ 
                        AND B-ORDTRN.OrdTrn_No       = PI_OrdNo    /* bT-ORDTRN.OrdTrn_No     */
                        AND LOOKUP("REVERSED",B-ORDTRN.OrdTrn_stlref) = 0 
                       /*AND B-ORDTRN.OrdTrn_Seq      = bT-ORDTRN.OrdTrn_Seq*/ NO-LOCK

        BREAK by B-ORDTRN.Ordtrn_Fiscal 
               by B-ORDTRN.Ordtrn_STATION
               by B-ORDTRN.OrdTrn_No     
               BY B-ORDTRN.OrdTrn_Seq :

        IF FIRST-OF(B-ORDTRN.Ordtrn_Fiscal) OR FIRST-OF(B-ORDTRN.Ordtrn_STATION) OR
           FIRST-OF(B-ORDTRN.OrdTrn_No) THEN ASSIGN LI_SEQ = 0.

        IF LI_SEQ = 0 THEN do:
           FIND LAST BB-ORDTRN WHERE BB-ORDTRN.Ordtrn_Fiscal  = B-ORDTRN.Ordtrn_Fiscal  AND
                                     BB-ORDTRN.Ordtrn_STATION = B-ORDTRN.Ordtrn_STATION NO-LOCK NO-ERROR.
           IF AVAILABLE BB-ORDTRN then assign LI_ORDNO = BB-ORDTRN.OrdTrn_No.
           LI_ORDNO = LI_ORDNO + 1.
        END.   

        ASSIGN LI_SEQ   = LI_SEQ   + 1 . 

        CREATE ORDTRN.
        BUFFER-COPY B-ORDTRN TO ORDTRN
            ASSIGN ORDTRN.OrdTrn_No      = LI_ORDNO    
                   ORDTRN.OrdTrn_Seq     = LI_SEQ     
                   ORDTRN.Ordtrn_RecSeq  = NEXT-VALUE(ordtrn_seq) 
                   ORDTRN.OrdTrn_Value   = - B-ORDTRN.OrdTrn_Value
                   ORDTRN.OrdTrn_Unit    = - B-ORDTRN.OrdTrn_Unit 
                   ORDTRN.ORDTRN_BR_VALUE = - B-ORDTRN.ORDTRN_BR_VALUE
                   ORDTRN.OrdTrn_stlref  = ",REVERSED"
                   ORDTRN.REFERCODE      = "".

        ASSIGN LR_RECID = RECID(B-ORDTRN).
        RUN  VALUE(GetProgram("INSUR\FUNDS\SETFUNDBAL.P", GL_Develop))(BUFFER ORDTRN).
        IF RETURN-VALUE <> "" THEN DO:
            UNDO RVRS-TRN, RETURN RETURN-VALUE.
        END.

        FIND LAST BB-ORDTRN WHERE RECID(BB-ORDTRN) = LR_RECID EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF AVAILABLE BB-ORDTRN then assign BB-ORDTRN.REFERCODE = ""
                                           BB-ORDTRN.OrdTrn_stlref  = ",REVERSED".

    END.
END.
RETURN "".
END PROCEDURE.

