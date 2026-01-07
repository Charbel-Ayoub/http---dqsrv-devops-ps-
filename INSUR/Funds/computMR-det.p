/* Compute Funds Mathematical Reserve into FUNDMR table for a certain date */

DEFINE INPUT  PARAMETER PD_PROCS_DATE AS DATE  NO-UNDO.
DEFINE INPUT  PARAMETER PC_RATETYPE   AS CHAR  NO-UNDO. /* M = MIDDLE RATE, P = ASK RATE OR BID RATE DEPEND ON BALANCE */
DEFINE OUTPUT PARAMETER PC_MSG        AS CHAR  NO-UNDO.

{incl\sysvar.i}
{insur\funds\gen_actg.i}

DEFINE VAR LD_SALUNIT    AS DEC  NO-UNDO.
DEFINE VAR LD_PURUNIT    AS DEC  NO-UNDO.           
DEFINE VAR LD_BALUNIT    AS DEC  NO-UNDO.
DEFINE VAR LD_SALVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_PURVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_BALVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_HoldUNIT   AS DEC  NO-UNDO.
DEFINE VAR LD_ACTVALUE   AS DEC  NO-UNDO.
DEFINE VAR LD_BID        AS DEC  NO-UNDO.
DEFINE VAR LD_ASK        AS DEC  NO-UNDO.
DEFINE VAR ld_brate      AS DEC  NO-UNDO.
DEFINE VAR LC_MSG        AS CHAR NO-UNDO.
DEFINE VAR LC_WORK       AS CHAR NO-UNDO.
DEFINE VAR LC_MRTYPE     AS CHAR NO-UNDO.

/**************** for the report***************************/
&SCOPED-DEFINE PAGE_WIDTH   150
&SCOPED-DEFINE PAGE_LENGTH  60
&SCOPED-DEFINE HEADER_SIZE  7
&SCOPED-DEFINE TEST-MODE    yes

DEF VAR LC_FUNDCODE     AS CHAR     NO-UNDO.
DEF VAR Ld_nbrunit      AS DEC      NO-UNDO.
DEF VAR Ld_RATE         AS DEC      NO-UNDO.
DEF VAR Ld_cost         AS DEC      NO-UNDO.
DEF VAR Ld_value_fd     AS DEC      NO-UNDO.
DEF VAR Ld_value_pol    AS DEC      NO-UNDO.
DEF VAR Ld_value_loc    AS DEC      NO-UNDO.
DEF VAR LC_CoName       AS CHAR     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR     NO-UNDO.
DEF VAR LC_BordDATE     AS CHAR     NO-UNDO.
DEF VAR Ld_GNR_TOT      AS DEC      NO-UNDO.
DEF VAR Ld_GNR_prd      AS DEC      NO-UNDO.
DEF VAR Ld_PRD_TOT      AS DEC      NO-UNDO.
DEF VAR Ld_LOC_TOT      AS DEC      NO-UNDO.
DEF VAR LD_RATE1        AS DEC      NO-UNDO.
DEF VAR LC_RATE1        AS CHAR     NO-UNDO.
DEF VAR LD_BAL_LOC      AS DEC      NO-UNDO.
DEF VAR LC_REPNAME      AS CHAR     NO-UNDO.
DEF VAR LC_LC           AS CHAR     NO-UNDO.
DEF VAR LC_RATE2        AS CHAR     NO-UNDO.
DEF VAR LD_RATE2        AS DEC      NO-UNDO.
DEF VAR LC_PROD         AS CHAR     NO-UNDO.
DEF VAR LC_timdate      AS CHAR     NO-UNDO.
DEF VAR LC_pol          AS CHAR     NO-UNDO.
DEF VAR ll_display      AS LOG      NO-UNDO.
DEF VAR LC_CUR          AS CHAR     NO-UNDO.
DEF VAR LC_CUR1         AS CHAR     NO-UNDO.

DEF BUFFER T-CURRENCY FOR CURRENCY.
DEF VAR LC_filedoc  AS CHAR NO-UNDO.

/***********************************************************/
{incl\DQ-LOOKUP.I}
DEF STREAM R-STREAM.
/************* GET LOCAL CUR*******************************/
RUN LIB\GETPARAM.P("_SYSTEM.INI","_documents-dir",OUTPUT LC_filedoc).
IF RETURN-VALUE <> "" OR LC_filedoc = "" THEN do:
   MESSAGE "Could not Define Documents Directory".
   RETURN "error".
END.
lc_filedoc = lc_filedoc + "\FUNDMR\".
FIND SYSENV WHERE   SYSENV.Co_No = GC_CoNo NO-LOCK NO-ERROR.
IF NOT AVAILABLE SYSENV THEN DO:
    IF LOCKED SYSENV THEN DO:
        MESSAGE "Please Try Again Later".
        RETURN "error".
    END.
    ELSE DO:
        MESSAGE "Please Contact Your Data Administration".
        RETURN "error".
    END.
END.
ASSIGN LC_lc =   SYSENV.Base_Cur.

/* ASSIGN LI_Page = 1. */

IF PD_PROCS_DATE = ? THEN DO:
   PC_MSG = "Invalid Date!".
   RETURN "Error".
END.
ASSIGN LC_RepName  = lc_filedoc + "MR" + STRING(YEAR(PD_PROCS_DATE),"9999") + 
                                     STRING(MONTH(PD_PROCS_DATE),"99") + 
                                     STRING(DAY(PD_PROCS_DATE),"99") + ".PRN"
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_BordDATE = STRING(PD_PROCS_DATE,"99/99/9999")
       LC_CoName   = GC_CoName.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName) PAGED PAGE-SIZE {&PAGE_LENGTH}.
/********************************* forms*******************************************/
FORM HEADER
     LC_CoName                               AT 2    FORMAT "X(40)"
     "Date:"                                 AT 120
     LC_RepDate                               FORMAT "X(10)" 
     SKIP(1)
     "Mathematical Reserve As At: "           AT 45
     LC_BordDATE                                FORMAT "X(10)"
     "Page:"                                 AT 120
    TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"   
     SKIP
     LC_timdate                              AT 46 FORMAT "X(45)" 
     SKIP(1)
    "                                                                                    Value in        Value in                         " AT 1 
    "  F\I Code    Number OF Units     Fund Rate      Fund C\Y Cost in Fund C\Y          Fund C/Y        Policy C\Y        Value in Local C\Y " AT 1 
    " ---------- ------------------- ---------------- -------- ----------------- ----------------- --------------------- -------------------- " AT 1
/*    XXXXXXXXX. -999,999,999.999999 9999,999.9999999   xxxx   -99999,999,999.99 -99999,999,999.99 -99999,999,999.99 -999,999,999,999.99*/
      
    WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/*    VIEW STREAM R-STREAM FRAME REP-Header. */

FORM 
    LC_PROD                 AT 2 FORMAT "X(50)" NO-LABEL
    LC_pol                  AT 2 FORMAT "X(50)" NO-LABEL
    WITH FRAME REP-hdr DOWN WIDTH {&PAGE_WIDTH}
     NO-BOX USE-TEXT STREAM-IO. 
/* FORM                                                                                                        */
/*      /*LC_PRODUCT              AT 2     FORMAT "X(13)" NO-LABEL*/                                           */
/*      LC_FUNDCODE             AT 16    FORMAT "X(10)" NO-LABEL                                               */
/*      Ld_nbrunit              AT 27    FORMAT "->>>,>>>,>>9.9<<<<<" NO-LABEL  /*"->>>,>>>,>>9.9<<<<<<<"*/    */
/*      Ld_RATE                 AT 47    FORMAT ">>>>,>>9.9<<<<<<"      NO-LABEL  /*">>>>,>>9.9<<<<<<"     */  */
/*      Ld_cost                 AT 64    FORMAT "->>>>>,>>>,>>9.99"   NO-LABEL  /*"->>>,>>>,>>>,>>9.99"  */    */
/*      Ld_value_fd             AT 82    FORMAT "->>>>>,>>>,>>9.99"   NO-LABEL  /*"->>>,>>>,>>>,>>9.99"  */    */
/*      Ld_value_pol            AT 100   FORMAT "->>>>>,>>>,>>9.99"   NO-LABEL  /*"->>>,>>>,>>>,>>9.99"  */    */
/*      Ld_value_loc            AT 118   FORMAT "->>>,>>>,>>>,>>9.99"   NO-LABEL  /*"->>>,>>>,>>>,>>9.99"  */  */
/*      WITH FRAME REP-DETAIL DOWN WIDTH {&PAGE_WIDTH}                                                         */
/*                 NO-BOX USE-TEXT STREAM-IO.                                                                  */


FORM LC_FUNDCODE             AT 2     FORMAT "X(10)"                 NO-LABEL     
     Ld_nbrunit              AT 13    FORMAT "->>>,>>>,>>9.9<<<<<"   NO-LABEL  
     Ld_RATE                 AT 33    FORMAT ">>>>,>>9.9<<<<<<"      NO-LABEL
     lc_cur                  AT 50    FORMAT "X(4)"                  NO-LABEL
     Ld_cost                 AT 59    FORMAT "->>>>>,>>>,>>9.99"     NO-LABEL  
     Ld_value_fd             AT 77    FORMAT "->>>>>,>>>,>>9.99"     NO-LABEL  
     Ld_value_pol            AT 95    FORMAT "->>>>>,>>>,>>9.99"     NO-LABEL  
     LC_CUR1                 AT 113   FORMAT "X(4)"                  NO-LABEL
     Ld_value_loc            AT 118   FORMAT "->>>,>>>,>>>,>>9.99"   NO-LABEL
     WITH FRAME REP-DETAIL DOWN WIDTH {&PAGE_WIDTH}
                NO-BOX USE-TEXT STREAM-IO.  
FORM 
    SKIP(1)
    "***Totals:*** "           AT 75
     Ld_prd_tot          AT 95        FORMAT "->>>>>,>>>,>>9.99"    NO-LABEL
     LC_CUR1             AT 113       FORMAT "X(4)"                 NO-LABEL
     Ld_loc_tot          AT 118       FORMAT "->>>,>>>,>>>,>>9.99"  NO-LABEL
     WITH FRAME REP-SUMMARY DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.  

FORM 
    SKIP(1)
    "**Total\Product:** "         AT 90
    Ld_GNR_prd                    AT 118     FORMAT "->>>,>>>,>>>,>>9.99"
    WITH FRAME REP-SUMMARY2 DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
FORM 
    SKIP(1)
    "**General Total In LBP:** "  AT 90
    Ld_gnr_tot                    AT 118    FORMAT "->>>,>>>,>>>,>>9.99"
     
    WITH FRAME REP-SUMMARY1 DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.  
/**********************************************************************************/

ASSIGN LC_MRTYPE  = "M"
       Ld_gnr_tot = 0
       Ld_GNR_prd = 0.

FOR EACH T-FUNDMR:
    DELETE T-FUNDMR.
END.
FOR EACH T-FUNDMR_DET:
    DELETE T-FUNDMR_DET.
END.

FIND FIRST FUNDMR WHERE FUNDMR.MR_TYPE = LC_MRTYPE AND 
                        FUNDMR.MR_DATE = PD_PROCS_DATE NO-LOCK NO-ERROR.
IF AVAILABLE FUNDMR THEN DO:
   CREATE T-FUNDMR.
   BUFFER-COPY FUNDMR TO T-FUNDMR.
END.
ELSE DO:
   CREATE T-fundmr.
   ASSIGN T-fundmr.mr_type   = lc_mrtype
          T-fundmr.mr_date   = PD_PROCS_DATE
          T-fundmr.mr_status = "C".
END.
IF T-fundmr.mr_status = "C" THEN DO:
   ASSIGN T-fundmr.mr_stat_date = TODAY
          T-FUNDMR.MR_CURLIST   = "".
          
   FOR EACH CURRENCY NO-LOCK:
       FIND CYRATES WHERE CYRATES.Fiscal_Year   = STRING(YEAR(PD_PROCS_DATE),"9999") AND
                          CYRATES.Cur_Code      = CURRENCY.Cur_Code   AND
                          CYRATES.Cur_Month     = MONTH(PD_PROCS_DATE)
                          NO-LOCK NO-ERROR.
       IF NOT AVAILABLE CYRATES THEN DO:
          PC_MSG = "Currency Rate not found for: " + CURRENCY.Cur_Short.
          RETURN "Error".
       END.
       ASSIGN T-FUNDMR.MR_CURLIST = T-FUNDMR.MR_CURLIST + CURRENCY.Cur_Code + "=" + 
                                    STRING(CYRATES.Cur_Rate[DAY(PD_PROCS_DATE)]) + " # ".
    END.
END.
IF t-FUNDMR.MR_RUNDATE <> ? THEN ASSIGN LC_timdate = "Run Date:" + STRING(T-FUNDMR.MR_RUNDATE,"99/99/9999") + " " + 
                                                     "Run Time:" + STRING(T-FUNDMR.MR_RUNTIME).
                             ELSE ASSIGN LC_timdate = "".

VIEW STREAM R-STREAM FRAME REP-Header.

ASSIGN PC_MSG = "".

FOR EACH PRODUCT WHERE PRODUCT.ALProduct OR PRODUCT.ULProduct NO-LOCK,
    EACH POLCOM  WHERE POLCOM.REC_TYPE = "1" AND
                       POLCOM.PRODUCT  = PRODUCT.PRODUCT NO-LOCK 
    BREAK BY POLCOM.Product 
          BY POLCOM.Policy_No:
         ASSIGN LC_PROD = "Product: " + PRODUCT.Product          + "   " + PRODUCT.Prod_Desc
                LC_POL  = "Policy : " + STRING(POLCOM.POLICY_NO) + "   " + POLCOM.PolicyName.
    IF FIRST-OF(POLCOM.Product) THEN ASSIGN Ld_GNR_prd = 0.
    IF FIRST-OF(POLCOM.Policy_No) THEN DO:
       ASSIGN Ld_PRD_TOT = 0
              Ld_LOC_TOT = 0
              ll_display = TRUE.
    END.
    ASSIGN LC_WORK     = POLCOM.PRODUCT + "/" + STRING(POLCOM.POLICY_NO) + "/".
    FIND T-CURRENCY WHERE T-CURRENCY.CUR_CODE = POLCOM.Cur_Code NO-LOCK NO-ERROR.
    ASSIGN LC_CUR1 = T-CURRENCY.Cur_Short.       
    FOR EACH FUNDBAL WHERE fundbal.fiscal_year  = string(year(PD_PROCS_DATE),"9999") AND
                           fundbal.pin          = polcom.pin AND 
                           fundbal.acc_key      BEGINS LC_work  NO-LOCK,
        EACH funds    WHERE funds.fundcode    = fundbal.fundcode NO-LOCK,
        EACH currency WHERE currency.cur_code = funds.cur_code   NO-LOCK:
    
        ASSIGN LC_FUNDCODE = funds.fundcode
               LC_cur      = CURRENCY.Cur_Short.

        RUN insur\funds\getfundat.p (BUFFER fundbal, pd_procs_date,OUTPUT LD_SALUNIT,OUTPUT LD_PURUNIT,
                                     OUTPUT LD_BALUNIT,OUTPUT LD_SALVALUE,OUTPUT LD_PURVALUE,OUTPUT LD_BALVALUE,
                                     OUTPUT LD_HoldUNIT).
        IF RETURN-VALUE <> "" THEN DO:
           assign LC_MSG = "Could not get fund balance a/c: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode.
           if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
           NEXT.
        END.
        RUN insur\funds\getBrfundat.p (BUFFER fundbal, pd_procs_date,OUTPUT LD_SALUNIT,OUTPUT LD_PURUNIT,
                                      OUTPUT LD_BALVALUE, OUTPUT ld_brate).
        IF RETURN-VALUE <> "" THEN DO:
           assign LC_MSG = "Could not get fund balance a/c: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode.
           if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
           NEXT.
        END.
        ASSIGN LD_BALVALUE = ROUND(LD_BALVALUE,2)
               Ld_nbrunit  = LD_BALUNIT  /*STRING(LD_BALUNIT,"->>>,>>>,>>9.9<<<<<<<")*/
               Ld_cost     = LD_BALVALUE.  /*,"->>>,>>>,>>>,>>9.99<").*/

        IF LD_BALUNIT = 0 THEN NEXT.
/*         IF LD_BALUNIT < 0 /*OR LD_BALVALUE < 0 */ THEN DO:                                                    */
/*            assign LC_MSG = "Negative Balance for a/c: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode. */
/*            if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.               */
/*            NEXT.                                                                                              */
/*         END.                                                                                                  */
        
        FIND t-fundmr_det WHERE t-fundmr_det.mr_type    = lc_mrtype        AND
                                t-fundmr_det.mr_date    = pd_procs_date    AND
                                t-fundmr_det.fundcode   = fundbal.fundcode AND
                                t-fundmr_det.product    = product.product 
                                EXCLUSIVE NO-WAIT NO-ERROR.
        IF  NOT AVAILABLE t-fundmr_det THEN DO:
            IF T-fundmr.mr_status <> "C" THEN DO:
                FIND fundmr_det WHERE fundmr_det.mr_type    = lc_mrtype AND
                                      fundmr_det.mr_date    = pd_procs_date AND
                                      fundmr_det.fundcode   = fundbal.fundcode AND
                                      fundmr_det.product    = product.product 
                                      NO-LOCK NO-ERROR.
                IF NOT AVAILABLE FUNDMR_DET THEN DO:
                   assign LC_MSG = "Discrepancy Between Computed Mathematical Reserve and Contract: " + fundbal.acc_key + " fundcode: " + fundbal.fundcode.
                   if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
                   NEXT.
                END.
                CREATE T-FUNDMR_DET.
                BUFFER-COPY FUNDMR_DET TO T-FUNDMR_DET.
            END.
            ELSE DO:
                CREATE t-fundmr_det.
                ASSIGN t-fundmr_det.mr_type       = lc_mrtype
                       t-fundmr_det.mr_date       = pd_procs_date
                       t-fundmr_det.fundcode      = fundbal.fundcode
                       t-fundmr_det.product       = product.product
                       t-fundmr_det.fund_ac_type  = (IF funds.fundtype = "3" THEN 0 ELSE funds.fund_ac_type)
                       t-fundmr_det.cur_code      = funds.cur_code.
                RUN insur\funds\getfdrate.p (BUFFER funds, pd_procs_date,OUTPUT LD_bid,OUTPUT LD_ask).
                IF RETURN-VALUE <> "" AND SUBSTR(RETURN-VALUE,1,1) <> "2" THEN DO:
                   assign LC_MSG = RETURN-VALUE.
                   if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
                   NEXT.
                END.
                ASSIGN t-fundmr_det.mr_rate  = LD_bid.
                IF PC_RATETYPE = "M"   THEN ASSIGN t-fundmr_det.mr_rate = ROUND((LD_BID + LD_ASK) / 2,7).
            END.
        END.
        ASSIGN LD_ACTVALUE = ROUND(LD_BALUNIT * t-fundmr_det.mr_rate,CURRENCY.Nbr_Dec)
               Ld_value_fd = LD_ACTVALUE
               Ld_RATE     = t-fundmr_det.mr_rate.
        
        IF T-fundmr.mr_status = "C" THEN DO:
           ASSIGN t-fundmr_det.FD_Unit_Bal   = t-fundmr_det.FD_Unit_Bal  + LD_BALUNIT
                  t-fundmr_det.FD_Value_Bal  = t-fundmr_det.FD_Value_Bal + LD_BALVALUE
                  t-fundmr_det.mr_value      = t-fundmr_det.mr_value     + LD_ACTVALUE.
        END.


         ASSIGN LC_RATE1     = DQ-LOOKUP(T-FUNDMR_DET.Cur_Code,  T-FUNDMR.MR_CURLIST, "", "=#") 
                LD_RATE1     = DEC(LC_RATE1)
                LD_BAL_LOC   = ROUND(Ld_value_fd * LD_RATE1,2)
                Ld_value_loc = LD_BAL_LOC
                Ld_LOC_TOT   = Ld_LOC_TOT   + LD_BAL_LOC.
        

        IF      POLCOM.Cur_Code = LC_LC                 THEN ASSIGN Ld_value_pol = Ld_value_loc.
        ELSE IF POLCOM.Cur_Code = T-FUNDMR_DET.Cur_Code THEN ASSIGN Ld_value_pol = T-FUNDMR_DET.MR_Value.
        ELSE DO:
            ASSIGN LC_RATE2     = DQ-LOOKUP(POLCOM.Cur_Code,  T-FUNDMR.MR_CURLIST, "", "=#") 
                   LD_RATE2     = DEC(LC_RATE2)
                   Ld_value_pol = round(Ld_value_loc / LD_RATE2,2).
        END.
        ASSIGN Ld_PRD_TOT   = round(Ld_PRD_TOT   + Ld_value_pol,2).
        IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH}  THEN DO:
           PAGE STREAM R-STREAM.
           VIEW STREAM R-STREAM FRAME REP-Header.       
           ll_display = TRUE.
        END.

        IF ll_display AND Ld_value_loc <> 0 THEN DO:
            DISPLAY STREAM R-STREAM
                LC_PROD
                LC_pol
            WITH FRAME REP-HDR.
            DOWN STREAM R-STREAM  WITH FRAME REP-HDR.
        END.
        DISPLAY STREAM R-STREAM
                LC_FUNDCODE
                Ld_nbrunit 
                Ld_RATE
                LC_cur
                Ld_cost
                Ld_value_fd
                Ld_value_pol
                LC_CUR1
                Ld_value_loc    
           WITH FRAME REP-DETAIL.
        DOWN STREAM R-STREAM  WITH FRAME REP-DETAIL .    
        ASSIGN ll_display = FALSE.    
    END. /* for each fundbal*/  

    IF LAST-OF(POLCOM.Policy_No) THEN DO:
        ASSIGN Ld_gnr_tot = round(Ld_gnr_tot + Ld_LOC_TOT,2)
               Ld_gnr_PRD = round(Ld_gnr_PRD + Ld_LOC_TOT,2).
        IF Ld_loc_tot <> 0 THEN DO:
            DISPLAY STREAM R-STREAM
                    Ld_prd_tot
                    LC_CUR1
                    Ld_loc_tot
           WITH FRAME REP-SUMMARY.
           DOWN STREAM R-STREAM  WITH FRAME REP-SUMMARY.
        END.
    END.
    IF LAST-OF(POLCOM.Product) THEN DO:
         ASSIGN Ld_GNR_prd = round(Ld_gnr_PRD ,2).
       IF ld_gnr_prd <> 0 THEN DO:
           DISPLAY STREAM R-STREAM
                          Ld_GNR_prd
           WITH FRAME REP-SUMMARY2.
           DOWN STREAM R-STREAM  WITH FRAME REP-SUMMARY1.
       END.
    END.

END.

DISPLAY STREAM R-STREAM
               Ld_gnr_tot
WITH FRAME REP-SUMMARY1.
DOWN STREAM R-STREAM  WITH FRAME REP-SUMMARY1.

FIND FIRST T-FUNDMR_DET NO-LOCK NO-ERROR.
IF NOT AVAILABLE T-FUNDMR_DET THEN DO:
   assign LC_MSG = "No Mathematical Reserve value ".
   if lookup(PC_msg,lc_msg,chr(10)) = 0 then assign PC_msg = PC_msg + chr(10) + lc_msg.
   NEXT.
END.
IF PC_MSG <> "" THEN RETURN "ERROR".
OUTPUT STREAM R-STREAM CLOSE.
/*RUN util\ViewFile.w (LC_RepName).*/

RETURN "".
