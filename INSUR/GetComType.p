/*  File: insur\GetComType.p
 Purpose: Based on Passed POLCOM BUFFER, Returns the Agent's Commission Type
   Logic: 1- Look in AGTPRCOM for a Valid Record for the Agent/Product/Date
             where date is TODAY if NEW Business, or POLCOM.Issued otherwise.
          2- If a Record is Found then return the Record's Com_TYpe, 
             Otherwise PROCEED with step 3.
          3- Check the Agent's Record - IF AGENTS.ComType = "" (Net Basis)
             then RETURN "", Otherwise PROCEED with Step 4.
          4- RETURN PRODSTR.Com_Type (Watch for Fleet/BancAssurance Products)
*/
DEF PARAMETER BUFFER POLCOM  FOR POLCOM.
DEF PARAMETER BUFFER PRODUCT FOR PRODUCT.
DEF PARAMETER BUFFER PRODSTR FOR PRODSTR.
DEF OUTPUT PARAMETER ll_SpcCom AS LOG NO-UNDO.
DEF OUTPUT PARAMETER cComType AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER dCom1Rate AS DEC NO-UNDO.
DEF OUTPUT PARAMETER dCom2Rate AS DEC NO-UNDO.
DEF OUTPUT PARAMETER dCom3Rate AS DEC NO-UNDO.
 

DEF VAR dDate AS DATE NO-UNDO.

ASSIGN cComType  = ""                 /* Set to Net Premium Basis */
       dCom1Rate = PRODSTR.Com1_Rate 
       dCom2Rate = PRODSTR.Com2_Rate 
       dCom3Rate = PRODSTR.Com3_Rate
       dDate = POLCOM.Issued.

IF POLCOM.Agt_Code = "" THEN RETURN "".

IF POLCOM.Rec_Type = "0" AND
   POLCOM.Policy_Seq = 0 THEN
   dDate = TODAY.

FIND FIRST AGTPRCOM WHERE AGTPRCOM.Agt_Code = POLCOM.Agt_Code
                      AND AGTPRCOM.Product  = POLCOM.Product
                      AND AGTPRCOM.Effective <= dDate USE-INDEX BYPROD NO-LOCK NO-ERROR.
IF AVAILABLE AGTPRCOM AND
   AGTPRCOM.StatusCode = "" THEN DO:    /* Set to Agent's Contract Record */
   ASSIGN ll_SpcCom = TRUE
          cComType  = AGTPRCOM.Com_Type
          dCom1Rate = AGTPRCOM.ComRate
          dCom2Rate = AGTPRCOM.ComRate
          dCom3Rate = AGTPRCOM.ComRate.
   RETURN "".
END.
ELSE LL_SpcCom = FALSE.

FIND AGENTS WHERE AGENTS.Agt_Code = POLCOM.Agt_Code NO-LOCK NO-ERROR.
  IF NOT AVAILABLE AGENTS THEN RETURN "NO-AGENT".
IF AGENTS.ComType = "" THEN RETURN "".   /* Net Premium Basis */

IF PRODSTR.Com_Type = "" THEN RETURN "". /* Net Premium Basis */

ASSIGN cComType  = PRODSTR.Com_Type      /* Set to Strategy Commission Basis */
       dCom1Rate = PRODSTR.FCom1_Rate 
       dCom2Rate = PRODSTR.FCom2_Rate 
       dCom3Rate = PRODSTR.FCom3_Rate.
RETURN "".



