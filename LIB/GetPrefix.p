/****************************************************************
         File:  elib\GetPrefix.p
  Description:  Get Product Code Prefix for applications,contracts & proposals
   Parameters:  INPUT       Pc_product  /*Product code*/
                INPUT       Pi_typopr   /*Type of operation: "1" SMA/ZPAGE/GOTO-Prod ; "2" Contract ; "3" Proposal */
                OUTPUT      Pc_Prefix  /*Prefix for product code*/
       Author:  J.Roukoz
      Created:  05/05/03 -  10:13 am
-------------------------------------------------------------*/

DEF INPUT  PARAMETER pc_product AS CHAR NO-UNDO.
DEF INPUT  PARAMETER pi_typopr  AS INT  NO-UNDO.
DEF OUTPUT PARAMETER pc_prefix  AS CHAR NO-UNDO.
pc_prefix = pc_product.
FIND codes WHERE codes.tbl_name = "_Prod_Prefix"
             AND codes.CODE     = pc_product NO-LOCK NO-ERROR.
IF AVAIL codes THEN DO:
   IF Pi_typopr <> 0 AND num-entries(codes.eng_full) >= Pi_typopr THEN 
      pc_prefix = ENTRY(pi_typopr,codes.eng_full).
END.
RETURN "".
