
/*------------------------------------------------------------------------------
  Purpose:   Duplicate Product  with all relted tables
  Parameters: Source Product Code (i.e. the code of the product you want to duplicate)
  Notes:       
  Created on : August 27, 2003
------------------------------------------------------------------------------*/
DEF INPUT PARAMETER PC_CODE AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_NewCode      AS CHAR NO-UNDO. /*SH to return the new product code*/

DEF BUFFER B-PRODUCT   FOR PRODUCT.
DEF BUFFER B-PRODSTR   FOR PRODSTR.
DEF BUFFER B-PRODTMPL  FOR PRODTMPL.
DEF BUFFER B-PRODRI    FOR PRODRI.
DEF BUFFER B-PRODCOND  FOR PRODCOND.
DEF BUFFER B-PRODSPCL  FOR PRODSPCL.
DEF BUFFER B-PRODSTAT  FOR PRODSTAT.
DEF BUFFER B-PRODRATE  FOR PRODRATE.
DEF BUFFER B-ACCESS    FOR ACCESS.
DEF BUFFER B-PRODCLMRQ FOR PRODCLMRQ.
DEF BUFFER B-TABLES    FOR TABLES.
DEF BUFFER B-CODES     FOR CODES.
DEF VAR    PC_Prodesc  AS CHAR NO-UNDO.
DEF VAR    PD_EffDate  AS DATE NO-UNDO.
DEF VAR    lC_Val      AS CHAR NO-UNDO.
DEF VAR    PL_Cancel   AS LOG  NO-UNDO.
DEF VAR    li_count    AS INT  NO-UNDO.
DEF VAR    LL_Work     AS LOG NO-UNDO.
DEF VAR    LC_Source   AS CHAR NO-UNDO.
DEF VAR    LC_Target   AS CHAR NO-UNDO.
{incl\sysvar.i}
{incl\getprog.I}

/*DEF VAR PC_CODE          AS CHAR NO-UNDO.*/
  
  ASSIGN PC_prodesc = ""
         PC_NewCode = "".

  RUN UTIL\INPchar.W("Enter The Product Code","Product Duplication","x(3)",
                     "Please Enter the Code of the NEW Product you are Creating.",
                     INPUT-OUTPUT PC_NewCode,INPUT-OUTPUT pl_cancel).
  IF pl_cancel OR PC_Newcode = "" THEN DO:
     MESSAGE "New Product Code is Mandatory!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "".
  END.
  FIND B-PRODUCT WHERE B-PRODUCT.Product = PC_NewCode NO-LOCK NO-ERROR.
  IF AVAILABLE B-PRODUCT THEN DO:
      MESSAGE "Entered Product Code:" PC_NewCode "Already Exists!" SKIP(1)
              "Please Use another Product Code OR" SKIP(1)
              "Delete the Product:" PC_NewCode "and RETRY." SKIP(1)
         VIEW-AS ALERT-BOX ERROR.
      RETURN "ERROR".
  END.
  IF LOOKUP(PC_Newcode, "GRA,GRH,GRL,XPR") > 0 THEN DO:
     MESSAGE "Product Code:" PC_NewCode "is Reserved to Group Products!" SKIP(1)
             "Please Use Another Product Code." SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
  RUN UTIL\INPchar.W("Enter The Description","Product Description","x(50)",
                      "Please Enter the Product Description ",
                       INPUT-OUTPUT Pc_prodesc,INPUT-OUTPUT pl_cancel).
  IF pl_cancel OR PC_prodesc = "" THEN DO:
     MESSAGE "New Product Desciption is Mandatory!" SKIP(1)
        VIEW-AS ALERT-BOX ERROR.
     RETURN "ERROR".
  END.
   
  ASSIGN pd_eFFdATE = TODAY.
  /*****Effective Date*********/
  RUN UTIL\INPDATE.W("Enter The Effective Date","Effective Date","99/99/9999",
                      "Please Enter the Effective Date ",
                       INPUT-OUTPUT PD_EffDate).

  IF RETURN-VALUE <> "" OR PD_EffDate = ? THEN DO:
     MESSAGE "You must enter the Effective Date !".
     RETURN "ERROR".
  END.
  /******************/  

COPYING:
DO ON ERROR  UNDO COPYING, RETURN "ERROR"
   ON ENDKEY UNDO COPYING, RETURN "ERROR"
   ON QUIT   UNDO COPYING, RETURN "ERROR"  
   ON STOP   UNDO COPYING, RETURN "ERROR":

   FIND PRODUCT WHERE PRODUCT.product = PC_CODE NO-LOCK NO-ERROR.
   IF NOT AVAILABLE PRODUCT THEN UNDO COPYING, RETURN "Could not Find Product: " + pc_code.
   LL_Work = NO.
   MESSAGE "You are about to COPY Product:" PC_Code "-" PRODUCT.Prod_Desc SKIP(1)
           "Creating the New Product:" PC_NewCode "-" PC_Prodesc SKIP(1)
           "         Would you Like to Proceed?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Copying a Product..." 
    UPDATE LL_Work.
   IF NOT LL_Work THEN UNDO COPYING, RETURN "ERROR".

/*    RUN DEL_TABLES.                             */
/*    IF RETURN-VALUE <> "" THEN DO:              */
/*       UNDO COPYING, RETURN "DELETING-TABLES".  */
/*    END.                                        */

   CREATE B-PRODUCT.
   BUFFER-COPY PRODUCT TO B-PRODUCT
   ASSIGN B-PRODUCT.Product   = PC_NewCODE              
        /*B-PRODUCT.Group_Pol = NO      */
          B-PRODUCT.Prod_Desc = PC_Prodesc  
          B-PRODUCT.Arab_Desc = PC_Prodesc   
          B-PRODUCT.PROD_Str  = 1 NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "ERROR".

   FOR EACH PRODSTR WHERE PRODSTR.Product = PRODUCT.Product 
                      AND PRODSTR.Str_No  = PRODUCT.Prod_Str NO-LOCK:
       CREATE B-PRODSTR.
       BUFFER-COPY PRODSTR TO B-PRODSTR 
       ASSIGN B-PRODSTR.Product   = PC_NewCODE
              B-PRODSTR.Str_Date  = PD_EffDate
              B-PRODSTR.STR_NO    = B-PRODUCT.PROD_Str NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "ERROR - Could Not Create PRODSTR ".
       IF PRODUCT.TemplateCode <> "" THEN DO:
          ASSIGN LC_Source = "_(_$" + PRODUCT.TemplateCode + ")" + PRODSTR.Product + "-" + STRING(PRODSTR.Str_No, "9999")
                 LC_Target = "_(_$" + PRODUCT.TemplateCode + ")" + B-PRODSTR.Product + "-" + STRING(B-PRODSTR.Str_No, "9999").
          FOR EACH CODES WHERE CODES.Tbl_Name = LC_Source NO-LOCK:
              BUFFER-COPY CODES TO B-CODES
                     ASSIGN B-CODES.Tbl_Name = LC_Target.
          END.
          CREATE B-TABLES.
          ASSIGN B-TABLES.Tbl_Name = LC_Target.
          FIND TABLES WHERE TABLES.Tbl_Name = LC_Source NO-LOCK NO-ERROR.
          IF AVAIL TABLES THEN DO:
             BUFFER-COPY TABLES EXCEPT TABLES.Tbl_Name TO B-TABLES .
          END.
       END.
       RELEASE B-PRODSTR.
   END.

   FOR EACH PRODTMPL WHERE PRODTMPL.Product = PRODUCT.Product 
                       AND PRODTMPL.Str_No  = PRODUCT.Prod_Str NO-LOCK:
       CREATE B-PRODTMPL.
       BUFFER-COPY PRODTMPL TO B-PRODTMPL 
       ASSIGN B-PRODTMPL.Product = PC_NewCODE 
              B-PRODTMPL.STR_NO  = B-PRODUCT.PROD_Str NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "ERROR - Could Not Create PRODTMPL".
       RELEASE B-PRODTMPL.
   END.

   FOR EACH PRODRI WHERE PRODRI.Product = PRODUCT.Product NO-LOCK:
       CREATE B-PRODRI.
       BUFFER-COPY PRODRI TO B-PRODRI 
       ASSIGN B-PRODRI.Product = PC_NewCODE NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "ERROR - Could Not Create PRODRI ".
       RELEASE B-PRODRI.
   END.

   /*FOR EACH PRODCOND WHERE PRODCOND.Product = PRODUCT.Product NO-LOCK:*/
   FIND FIRST PRODCOND WHERE PRODCOND.Product = PRODUCT.Product NO-LOCK NO-ERROR.
   IF AVAILABLE PRODCOND THEN DO:
       CREATE B-PRODCOND.
       BUFFER-COPY PRODCOND TO B-PRODCOND 
       ASSIGN B-PRODCOND.Product    = PC_NewCODE 
              B-PRODCOND.EffectDate = PD_EffDate NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-PRODCOND".
       RELEASE B-PRODCOND.
   END.

   FOR EACH PRODSPCL WHERE PRODSPCL.Product = PRODUCT.Product NO-LOCK:
       CREATE B-PRODSPCL.
       BUFFER-COPY PRODSPCL TO B-PRODSPCL
       ASSIGN B-PRODSPCL.Product = PC_NewCODE NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-PRODSPCL".
       RELEASE B-PRODSPCL.
   END.
   FOR EACH PRODRATE WHERE PRODRATE.Product = PRODUCT.Product NO-LOCK:
       CREATE B-PRODRATE.
       BUFFER-COPY PRODRATE TO B-PRODRATE
       ASSIGN B-PRODRATE.Product = PC_NewCODE NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-PRODRATE".
       RELEASE B-PRODRATE.
   END.

   FOR EACH PRODCLMRQ WHERE PRODCLMRQ.Product = PRODUCT.Product NO-LOCK:
       CREATE B-PRODCLMRQ.
       BUFFER-COPY PRODCLMRQ TO B-PRODCLMRQ
       ASSIGN B-PRODCLMRQ.Product = PC_NewCODE NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-PRODCLMRQ".
       RELEASE B-PRODSPCL.
   END.

   FOR EACH ACCESS WHERE ACCESS.Module = "UWREQ-1ST-GROUP"
                     AND ACCESS.Button = PRODUCT.Product NO-LOCK:
       CREATE B-ACCESS.
       BUFFER-COPY ACCESS TO B-ACCESS
       ASSIGN B-ACCESS.Button = PC_NewCODE NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-ACCESS-UW1".
       RELEASE B-ACCESS.
   END.

   FOR EACH ACCESS WHERE ACCESS.Module = "UWREQ-2ND-GROUP"
                     AND ACCESS.Button = PRODUCT.Product NO-LOCK:
       CREATE B-ACCESS.
       BUFFER-COPY ACCESS TO B-ACCESS 
       ASSIGN B-ACCESS.Button = PC_NewCODE  NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-ACCESS-UW2".
       RELEASE B-ACCESS.
   END.

   FOR EACH ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                     AND ACCESS.Button = PRODUCT.Product NO-LOCK:
       CREATE B-ACCESS.
       BUFFER-COPY ACCESS TO B-ACCESS
       ASSIGN B-ACCESS.Button = PC_NewCODE NO-ERROR.
       IF ERROR-STATUS:ERROR THEN UNDO COPYING, RETURN "COPYING-ACCESS-UW1".
       RELEASE B-ACCESS.
   END.

   IF B-PRODUCT.ALProduct THEN do:
       RUN VALUE(getprogram("insur\prod\alp\alp-duplstr.p", gl_develop)) (PC_CODE,PC_NewCODE).
       IF RETURN-VALUE <> "" THEN UNDO COPYING, RETURN "COPYING-PRODSTR". 
   END.
END.   

PROCEDURE DEL_TABLES:
DELETING:
DO ON ERROR  UNDO DELETING, RETURN "ERROR"
   ON ENDKEY UNDO DELETING, RETURN "ERROR"
   ON QUIT   UNDO DELETING, RETURN "ERROR"  
   ON STOP   UNDO DELETING, RETURN "ERROR":
   FIND B-PRODUCT WHERE B-PRODUCT.PRODUCT = PC_NewCode NO-LOCK NO-ERROR.
   IF AVAILABLE B-PRODUCT THEN DO:
      UNDO DELETING, RETURN "PRODUCT-EXISTS".
   END.
   
   FOR EACH PRODSTR WHERE PRODSTR.Product = PC_NewCode:
       DELETE PRODSTR.
   END.
   FOR EACH PRODTMPL WHERE PRODTMPL.Product = PC_NewCode:
       DELETE PRODTMPL.
   END.
   FOR EACH PRODRI WHERE PRODRI.Product = PC_NewCode:
       DELETE PRODRI.
   END.
   FOR EACH PRODCOND WHERE PRODCOND.Product = PC_NewCode:
       DELETE PRODCOND.
   END.
   FOR EACH PRODSPCL WHERE PRODSPCL.Product = PC_NewCode:
       DELETE PRODSPCL.
   END.
   FOR EACH PRODCLMRQ WHERE PRODCLMRQ.Product = PC_NewCode:
       DELETE PRODCLMRQ.
   END.   
   FOR EACH ACCESS WHERE ACCESS.Module = "UWREQ-1ST-GROUP"
                     AND ACCESS.Button = PC_NewCode:
       DELETE ACCESS.
   END.
   FOR EACH ACCESS WHERE ACCESS.Module = "UWREQ-2ND-GROUP"
                     AND ACCESS.Button = PC_NewCode:
       DELETE ACCESS.
   END.
   FOR EACH ACCESS WHERE ACCESS.Module = "UWREQ-3RD-GROUP"
                     AND ACCESS.Button = PC_NewCode:
       DELETE ACCESS.
   END.
   /*
   FOR EACH ALPSTR WHERE ALPSTR.Product = PC_NewCode
                     AND ALPSTR.STR_NO = 1:
       FIND ALPARAMS WHERE ALPARAMS.PARAMKEY = ALPSTR.PARAMKEY NO-LOCK NO-ERROR.
       IF ALPARAMS.VarID = "FUNDLIST" THEN DO:
            DO li_count = 1 TO NUM-ENTRIES(ALPSTR.VarValue):
                FIND FUNDS WHERE FUNDS.FundCode = ENTRY(LI_count,ALPSTR.VarValue)
                           EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
                DELETE FUNDS.
            END.
       END.
       DELETE ALPSTR.
    END.            
    */
END.
RETURN "".
END PROCEDURE.


