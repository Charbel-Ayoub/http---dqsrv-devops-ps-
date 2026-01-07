DEF INPUT PARAMETER  PI_REF        AS INT    NO-UNDO.

Define SHARED temp-table T-ORDTRN no-undo LIKE ORDTRN.
DEFINE SHARED TEMP-TABLE T-OrdDet NO-UNDO LIKE ORDDET.

DEF BUFFER ORDTRN FOR T-ORDTRN.

DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DEF VAR LC_DocType   AS CHAR NO-UNDO.

DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.
DEF VAR DESC_PIN     AS CHAR NO-UNDO.
DEF VAR LC_STATUS    AS CHAR NO-UNDO.
DEF VAR LL_PLACE     AS LOG  NO-UNDO.
DEF VAR lc_fundesc   AS CHAR NO-UNDO.
DEF VAR LC_TRANS     AS CHAR NO-UNDO.
DEF VAR LC_AGC       AS CHAR NO-UNDO.
DEF VAR LC_PRICE     AS CHAR NO-UNDO.
DEF VAR ld_hdate     AS DATE NO-UNDO.

DEF BUFFER B-CODES FOR CODES.

{INCL\SYSVAR.I}
FOR EACH DOCDET WHERE DOCDET.DocType   = "ORDDET-" + GC_STATION:
   DELETE DOCDET.
END.
   FOR EACH ORDTRN     NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code   = ORDTRN.Acc_CurCode NO-LOCK :
                       /*BREAK BY ORDTRN.Acc_CurCode BY ORDTRN.PIN:*/
       
       IF ORDTRN.Acc_Key = "" OR SUBSTR(TRIM(ORDTRN.Acc_Key),1,1) = "#" THEN NEXT.
       
       FIND funds WHERE FUNDS.FundCode = ORDTRN.FundCode NO-LOCK NO-ERROR.
       IF AVAILABLE funds THEN DO:
            IF FUNDS.FundType <> "2" THEN NEXT.
            ASSIGN lc_fundesc = FUNDS.FundDesc.
       END.
       ELSE NEXT. /*ASSIGN lc_fundesc =  "".*/

       find persons where persons.pin = ORDTRN.PIN no-lock no-error.
       if available persons then ASSIGN DESC_PIN  = /*STRING(ORDTRN.PIN) + "-" +*/ {incl\fullname.i}.
                            ELSE ASSIGN DESC_PIN  = "".
                            
/*       FIND T-ORDDET WHERE T-ORDDET.Fiscal_Year  = ORDTRN.Fiscal_Year
 *                        AND T-ORDDET.Station_No   = ORDTRN.Station_No
 *                        AND T-ORDDET.Order_No     = ORDTRN.Order_No
 *                        AND T-ORDDET.Order_Seq    = ORDTRN.Order_Seq
 *                      NO-LOCK NO-ERROR.
 *        
 *         if not available t-orddet then next.
 *        
 *        IF AVAILABLE T-ORDDET THEN ASSIGN LC_TRANS = (IF (T-ORDDET.OrdDet_Type  = "P") THEN "Purchase" 
 *                                                                                       ELSE "Sale" )
 *                                          ld_hdate = t-ORDDET.MinTrnDate.*/

                                                assign ld_hdate = ORDTRN.OP_DATE.
       IF ORDTRN.OrdTrn_Unit > 0 THEN ASSIGN LC_TRANS = "Purchase".
       ELSE DO:
           ASSIGN LC_TRANS = "Sale".
           IF ENTRY(1,ORDTRN.ORDTRN_TYPE,"-") = "8" then ASSIGN LC_TRANS = "Switching".
       END.
/*
 *        IF T-ORDDET.OrdDet_Type  = "S" THEN DO:
 *            ASSIGN LC_TRANS = (IF ENTRY(1,ORDTRN.ORDTRN_TYPE,"-") = "8" THEN "Switching" ELSE LC_TRANS).
 *        END. 
 * */
       LC_price = string(ORDTRN.OrdTrn_Rate,">>>,>>>,>>9.9<<<<<<").


       FIND FIRST POLCOM WHERE POLCOM.REC_TYPE  = "1"
                           AND POLCOM.PRODUCT   = ENTRY(1,ORDTRN.Acc_Key,"/")
                           AND POLCOM.POLICY_NO = INT(TRIM(ENTRY(2,ORDTRN.Acc_Key,"/")))
                         NO-LOCK NO-ERROR.
       IF AVAILABLE POLCOM THEN ASSIGN LC_AGC  = STRING(POLCOM.AgencyNo).
                           ELSE ASSIGN LC_AGC  = "00".
                                
       CREATE DOCDET.
       ASSIGN DOCDET.DocType     = "ORDDET-" + GC_STATION
              DOCDET.Det_Seq     = ORDTRN.PIN
              DOCDET.Det_Section = CURRENCY.Cur_Short + ORDTRN.FundCode
              DOCDET.Det_Fld1    = (ORDTRN.FundCode + "-" + lc_fundesc)
              DOCDET.Det_Fld2    = (LC_TRANS + "^" + STRING(ORDTRN.OrdTrn_Unit) + "^" + 
                                    STRING(ORDTRN.OrdTrn_Value) + "^" + string(today,"99/99/9999"))
              DOCDET.Det_Fld3    = LC_PRICE
              DOCDET.Det_Fld4    = DESC_PIN
              DOCDET.Det_Fld5    = (IF PI_REF = 0 THEN "Detail Order Placement As Of: " else 
                                   "Detail Order Confirmation As Of: ")
              DOCDET.Det_Fld6    = CURRENCY.Cur_Short
              DOCDET.Det_Fld7    = STRING(ld_hdate,"99/99/9999")              
              DOCDET.DET_FLD8    = ENTRY(1,ORDTRN.Acc_Key,"/") + "/" + LC_AGC + "/" + ENTRY(2,ORDTRN.Acc_Key,"/") + "^" + 
                                   STRING(LC_AGC,"999") + STRING(ENTRY(2,ORDTRN.Acc_Key,"/"),"99999999").
     end. 
     find first DOCDET where DOCDET.DocType     = "ORDDET-" + GC_STATION no-lock no-error.
     if not available docdet then do:
        message "Nothing To Print".
        return "".
     end.
     ASSIGN  LC_DocType = "ORDDET-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "ORD-DET"
             lc_work    = "insur\FUNDS\FUNDS.prl"
             LC_Program = LC_WORK   .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Place Orders Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
RETURN "".
