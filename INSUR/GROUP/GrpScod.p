/*   File: insur\group\GrpSCod.p
  Purpose: Update a Group Status Code
   Status: Note: 1st Character is the Letter "O" and not Zero.
           O0 Benefits Undefined      
           O1 SubGroup/Category Undefined
           O2 
           O3 Ready for Data Entry
           O4 Free Cover Computed
           O5 Ready to Print
           O6 Vacant
           O7 Waiting for Client
           O8 Vacant
           O9 Lost Business
           P1 First year Policy
           P2 Renewed Policy
           P4 Amendment in Process
           P6 Cancelled Policy
           P8 Expired Policy
*/  

DEF PARAMETER BUFFER    GROUPS FOR GROUPS.
DEF PARAMETER BUFFER    GRPPOL FOR GRPPOL.
DEF OUTPUT PARAMETER    PC_Status  AS CHAR  NO-UNDO.
DEF OUTPUT PARAMETER    PC_Errors  AS CHAR  NO-UNDO.

DEF VAR LC_Work         AS CHAR   NO-UNDO.
DEF VAR LI_Work         AS INT    NO-UNDO.
DEF VAR LI_From         AS INT    NO-UNDO.
DEF VAR LI_To           AS INT    NO-UNDO.
DEF VAR LI_Error        AS INT    NO-UNDO.
DEF VAR LC_Error        AS CHAR   NO-UNDO.
DEF VAR CRLF            AS CHAR   NO-UNDO.
DEF VAR LL_NoFinalRate  AS LOG    NO-UNDO.

ASSIGN LI_Error = 0
       LC_Error = ""
       CRLF = chr(13) + chr(10)
       PC_Status = GROUPS.Grp_Status.

IF PC_Status > "O3" THEN RETURN "".

IF NOT CAN-FIND (FIRST GRPBNF WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial) OR
   NOT CAN-FIND (FIRST GRPCVR WHERE GRPCVR.Grp_Serial = GRPPOL.Grp_Serial) THEN
   RETURN "".

ASSIGN LL_NoFinalRate = no.
FOR EACH GRPCVR WHERE GRPCVR.Grp_Serial = GRPPOL.Grp_Serial NO-LOCK,
    EACH GBENEFIT WHERE GBENEFIT.GB_Minor = GRPCVR.GCV_BnfID NO-LOCK,
    EACH GRPBNF WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial
                  AND GRPBNF.Major_Benefit = SUBSTR(GRPCVR.GCV_BnfID,1,1) 
                   NO-LOCK:
    IF GRPCVR.Col_no = 0 THEN DO:
       ASSIGN PC_Errors = PC_Errors + CRLF +
                          "- Coverage:" + GRPCVR.GCV_BnfID + "." + GRPCVR.GCV_OptID +
                                " is Not Related to a Bordereau Column!"
              LI_Error  = LI_Error + 1.
    END.

    IF GBENEFIT.GB_Prem  = "T" THEN DO:
       LC_Work = (IF GRPCVR.GCV_BnfID = "61" 
                     THEN "I"
                     ELSE "O").
       IF NOT CAN-FIND (FIRST PRODTRF WHERE PRODTRF.Product = GRPBNF.Product 
                                        AND PRODTRF.Str_No  = GRPBNF.Grp_Serial 
                                        AND PRODTRF.ZValue  = LC_Work NO-LOCK) THEN DO:
          ASSIGN PC_Errors = PC_Errors + CRLF +
                             "- " + LC_Work + "/P Medical Tarif Not Defined!"
                 LI_Error  = LI_Error + 1
                 PC_Status = "O0".
       END.
    END.
    ELSE DO:
       IF GBENEFIT.GB_Prem  = "Q" AND
          GRPCVR.QxTable = "" THEN DO:
          ASSIGN PC_Errors = PC_Errors + CRLF +
                             "- Coverage:" + GRPCVR.GCV_BnfID + "." + GRPCVR.GCV_OptID +
                             " is Missing the Age Related Table!"
                 LI_Error  = LI_Error + 1
                 PC_Status = "O0".
       END.
       IF GRPCVR.Final_Rate = 0 THEN
          LL_NoFinalRate = yes.
    END.
END.

FOR EACH GRPBNF WHERE GRPBNF.Grp_Serial = GRPPOL.Grp_Serial NO-LOCK:
    IF NOT CAN-FIND(FIRST GRPCVR WHERE GRPCVR.Grp_Serial = GRPPOL.Grp_Serial
                                   AND GRPCVR.GCV_BnfID BEGINS GRPBNF.Major_Benefit NO-LOCK)
       THEN DO:
       ASSIGN PC_Errors = PC_Errors + CRLF +
                          "- Benefit:" + GRPBNF.Major_Benefit +
                             " has No Defined Covers!"
                 LI_Error  = LI_Error + 1
                 PC_Status = "O0".
    END.
END.
IF LI_Error > 0 THEN RETURN "".

/* Check Subgroups, Categories and Bordereau Columns */
ASSIGN PC_Status = "O1".
IF NOT CAN-FIND (FIRST GRPSUB WHERE GRPSUB.Grp_SerNo = GROUPS.Grp_SerNo) OR
   NOT CAN-FIND (FIRST GRPKTG WHERE GRPKTG.Grp_SerNo = GROUPS.Grp_SerNo) OR
   NOT CAN-FIND (FIRST GRPCOL WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo) THEN
   RETURN "".

FOR EACH GRPCOL WHERE GRPCOL.Grp_SerNo = GROUPS.Grp_SerNo
                  AND GRPCOL.Col_Type  = "2" NO-LOCK: /* Cover Sum Insured */
    IF GRPCOL.Col_Cover = "" THEN DO:
       ASSIGN PC_Errors = PC_Errors + CRLF +
                          "- Bordereau Column:" + STRING(GRPCOL.Col_No,"99") +
                                " has an Invalid Cover Code!"
              LI_Error  = LI_Error + 1.
    END.
END.
IF LI_Error > 0 THEN RETURN "".
ASSIGN PC_Status = (IF LL_NoFinalRate THEN "O3" ELSE "O4").

RETURN "".   
