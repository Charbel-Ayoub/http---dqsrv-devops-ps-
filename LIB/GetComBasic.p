/*------------------------------------------------------------------------------
  Purpose: Calculate commission basic according to commission type
           POLCOM.Com_Type 
           ""  = Net Premium
           "1" = Net+Charges
           "2" = Net+Charges+Cost
           "3" = Gross Premium
  A.El-Khoury @ 17/02/2004

   run lib\GetComBasic.p (buffer polcom, buffer subfyl, "",output dComBasisAmt, output dComBasisAmtLC).

------------------------------------------------------------------------------*/
DEF        PARAM BUFFER POLCOM FOR POLCOM.
DEF        PARAM BUFFER subfyl FOR subfyl.
DEF INPUT  PARAM        cOption     AS CHAR NO-UNDO.
DEF OUTPUT PARAM        dBasisAmt   AS DEC  NO-UNDO.
DEF OUTPUT PARAM        dBasisAmtLC AS DEC  NO-UNDO.

DEF VAR LC_Work            AS CHAR NO-UNDO.
DEF VAR LD_Work            AS DEC  NO-UNDO.
DEF VAR LC_OPT             AS CHAR NO-UNDO.
DEF VAR LD_SHARE           AS DEC  NO-UNDO.
DEF VAR LD_ByRate          AS DEC  init 1 NO-UNDO.
DEF VAR LD_ovrRate         AS DEC  init 1 NO-UNDO.
DEF VAR LC_PRDLST          AS CHAR NO-UNDO.
DEF VAR LI_PRDLST          AS INT  NO-UNDO.
ASSIGN LC_OPT = ENTRY(1,cOption,"|").
IF NUM-ENTRIES(cOption,"|") > 1 THEN LD_SHARE   = DEC(ENTRY(2,cOption,"|")).
IF NUM-ENTRIES(cOption,"|") > 2 THEN LD_ByRate  = DEC(ENTRY(3,cOption,"|")).
IF NUM-ENTRIES(cOption,"|") > 3 THEN LD_ovrRate = DEC(ENTRY(4,cOption,"|")).
IF POLCOM.COM_TYPE = "3" THEN DO:
   FIND CODES WHERE CODES.TBL_NAME = "_PRODUCT-EXTENDED"
                AND CODES.CODE     = "_COMGROSSSTAMPS" NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN LC_PRDLST = CODES.FRN_FULL.
   LI_PRDLST = LOOKUP(POLCOM.PRODUCT,LC_PRDLST).
END.
IF LC_OPT = "P" then do:
   CASE POLCOM.COM_TYPE:
       WHEN ""  THEN ASSIGN dBasisAmt = POLCOM.Net_Premium.
       WHEN "1" THEN ASSIGN dBasisAmt = POLCOM.Net_Premium + POLCOM.Charges.
       WHEN "2" THEN ASSIGN dBasisAmt = POLCOM.Net_Premium + POLCOM.Charges + POLCOM.Policy_Cost.
       WHEN "3" THEN DO:
           ASSIGN dBasisAmt = POLCOM.Total_Premium.
           IF LI_PRDLST > 0 THEN ASSIGN dBasisAmt = dBasisAmt - (IF POLCOM.Total_Premium < 0 AND POLCOM.Fixed_stamps > 0 THEN 0 ELSE POLCOM.Fixed_stamps).
       END.
   END CASE.
end.
else do:
   CASE POLCOM.Com_Type:
       WHEN ""  THEN ASSIGN dBasisAmt   =  SUBFYL.FC_Net
                            dBasisAmtLC =  SUBFYL.LC_Net.
       WHEN "1" THEN ASSIGN dBasisAmt   =  SUBFYL.FC_Net + SUBFYL.FC_Charges 
                            dBasisAmtLC =  SUBFYL.LC_Net + SUBFYL.LC_Charges.
       WHEN "2" THEN ASSIGN dBasisAmt   =  SUBFYL.FC_Net + SUBFYL.FC_Charges + SUBFYL.FC_Cost 
                            dBasisAmtLC =  SUBFYL.LC_Net + SUBFYL.LC_Charges + SUBFYL.LC_Cost.
       WHEN "3" THEN DO:
           ASSIGN dBasisAmt   =  SUBFYL.FC_Total 
                  dBasisAmtLC =  SUBFYL.LC_Total.
           IF LI_PRDLST > 0 THEN ASSIGN dBasisAmt   = dBasisAmt   - (IF SUBFYL.FC_Total < 0 AND SUBFYL.FC_Fixed > 0 THEN 0 ELSE SUBFYL.FC_Fixed)
                                        dBasisAmtLC = dBasisAmtLC - (IF SUBFYL.FC_Total < 0 AND SUBFYL.FC_Fixed > 0 THEN 0 ELSE SUBFYL.LC_Fixed).
       END.
   END CASE.
end.
IF LD_SHARE <> 0 THEN DO:
   ASSIGN dBasisAmt   = dBasisAmt   * LD_SHARE
          dBasisAmtLC = dBasisAmtLC * LD_SHARE.
END.
if LD_ByRate <> 1 or LD_ovrRate <> 1 then do:
   assign dBasisAmt = round(dBasisAmt * LD_ByRate / LD_ovrRate ,2).
end.
return "".

