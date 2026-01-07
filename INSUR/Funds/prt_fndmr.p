DEF INPUT PARAMETER  PC_TYPE     AS CHAR     NO-UNDO.
DEF INPUT PARAMETER  PD_DATE     AS DATE     NO-UNDO.
DEF INPUT PARAMETER  PC_OPTION   AS CHAR     NO-UNDO.
DEF INPUT PARAMETER  PC_FDCODE   AS CHAR     NO-UNDO.

/* DEF VAR PD_DATE AS DATE INIT 08/20/2002 NO-UNDO. */
/* DEF VAR PC_FDCODE  AS CHAR  INIT "*" NO-UNDO.    */

DEF VAR LC_Report    AS CHAR    NO-UNDO.
DEF VAR LC_Filter    AS CHAR    NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR    NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR    NO-UNDO.
DEF VAR LC_Lang      AS CHAR    NO-UNDO.
DEF VAR LL_Exists    AS LOG     NO-UNDO.
DEF VAR LC_DocType   AS CHAR    NO-UNDO.
DEF VAR LC_FDDES     AS CHAR    NO-UNDO.
DEF VAR LC_PRDDES    AS CHAR    NO-UNDO.
DEF VAR LC_CUR       AS CHAR    NO-UNDO.
DEF VAR LC_UNIT_BAL  AS CHAR    NO-UNDO.
DEF VAR LC_MR_VAL    AS CHAR    NO-UNDO.
DEF VAR LC_VAL_BAL   AS CHAR    NO-UNDO.
DEF VAR LC_prvfsc    AS CHAR    NO-UNDO.
DEF VAR LC_MR_RATE   AS CHAR    NO-UNDO.
DEF VAR lc_work      AS CHAR    NO-UNDO.
DEF VAR LC_Program   AS CHAR    NO-UNDO.
DEF VAR LD_BAL       AS DEC     NO-UNDO.
DEF VAR LD_BAL_LOC   AS DEC     NO-UNDO.
DEF VAR LD_RATE      AS DEC     NO-UNDO.
DEF VAR LC_RATE      AS CHAR    NO-UNDO.
DEF VAR LC_processed AS CHAR    NO-UNDO.
DEF VAR LC_lc        AS CHAR    NO-UNDO.
DEF VAR LC_GN_PROD   AS CHAR    NO-UNDO.
DEF VAR LC_today_value    AS CHAR       NO-UNDO.

{INCL\SYSVAR.I}
{incl\DQ-LOOKUP.I}
DEF SHARED TEMP-TABLE t-fundmr_DET NO-UNDO LIKE fundmr_DET.
DEF SHARED TEMP-TABLE t-fundmr     NO-UNDO LIKE fundmr.
DEF BUFFER FUNDMR_DET FOR T-FUNDMR_DET.
DEF BUFFER FUNDMR     FOR T-FUNDMR.
FOR EACH DOCDET WHERE DOCDET.DocType   = "FUNDMR-" + GC_STATION:
   DELETE DOCDET.
END.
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
FIND CURRENCY   WHERE CURRENCY.Cur_Code  = SYSENV.Base_Cur NO-LOCK NO-ERROR.
IF NOT AVAILABLE CURRENCY THEN DO:
    MESSAGE "Local Currency Not Available".
    RETURN "ERROR".
END.
ASSIGN LC_lc = CURRENCY.Cur_Short.
   FOR EACH FUNDMR     WHERE FUNDMR.MR_TYPE = PC_TYPE
                         AND FUNDMR.MR_DATE = PD_DATE                  NO-LOCK,
       EACH FUNDMR_DET WHERE FUNDMR_DET.MR_DATE = FUNDMR.MR_DATE       
                         AND (IF PC_OPTION = "F" THEN CAN-DO(PC_FDCODE,FUNDMR_DET.FUNDCODE) 
                                                 ELSE CAN-DO(PC_FDCODE,FUNDMR_DET.PRODUCT))
                       NO-LOCK,
       EACH FUNDS      WHERE FUNDS.FUNDCODE     = FUNDMR_DET.FUNDCODE  NO-LOCK,
       /*EACH PRODUCT    WHERE PRODUCT.PRODUCT    = FUNDMR_DET.PRODUCT  OUTER-JOIN NO-LOCK,*/
       EACH CURRENCY   WHERE CURRENCY.Cur_Code  = FUNDMR_DET.CUR_CODE  NO-LOCK 
                       BREAK BY (IF PC_OPTION = "F" THEN FUNDMR_DET.FUNDCODE ELSE FUNDMR_DET.PRODUCT):
       
       IF PC_TYPE = "M" THEN DO:
           FIND PRODUCT  WHERE PRODUCT.PRODUCT  = FUNDMR_DET.PRODUCT NO-LOCK NO-ERROR.
           IF AVAILABLE PRODUCT THEN ASSIGN LC_GN_PROD = (FUNDMR_DET.PRODUCT  + " / " + PRODUCT.Prod_Desc).
                                ELSE ASSIGN LC_GN_PROD = "".
       END.
       ELSE LC_GN_PROD = "".
       ASSIGN LC_FDDES    = (IF PC_OPTION = "F" THEN (FUNDMR_DET.FUNDCODE + " / " + FUNDS.FundDesc)
                                                ELSE LC_GN_PROD )
              LC_PRDDES   = (IF PC_OPTION = "F" THEN LC_GN_PROD
                                                ELSE (FUNDMR_DET.FUNDCODE + " / " + FUNDS.FundDesc))
              LC_CUR      = CURRENCY.Cur_Short
              LC_UNIT_BAL = STRING(FUNDMR_DET.FD_Unit_Bal, "->>>,>>>,>>9.9<<<<<<<<<")
              LC_MR_VAL   = STRING(FUNDMR_DET.MR_VALUE,    "->>>,>>>,>>>,>>9.99<")
              LC_VAL_BAL  = STRING(FUNDMR_DET.FD_Value_Bal,"->>>,>>>,>>>,>>9.99<")
              LC_MR_RATE  = STRING(FUNDMR_DET.MR_Rate,     "->>>,>>>,>>9.9<<<<<<")
              LC_today_value = STRING((FUNDMR_DET.FD_Unit_Bal * FUNDMR_DET.MR_Rate),"->>>,>>>,>>>,>>9.99<").
           /*LC_today_value = STRING((FUNDMR_DET.FD_Value_Bal + FUNDMR_DET.MR_VALUE),"->>>,>>>,>>>,>>9.99<").*/
          
      ASSIGN LD_BAL     = FUNDMR_DET.MR_Value 
             LC_RATE    = DQ-LOOKUP(FUNDMR_DET.Cur_Code,  FUNDMR.MR_CURLIST, "", "=#") 
             LD_RATE    = DEC(LC_RATE)
             LD_BAL_LOC = /*LD_BAL_LOC +*/ (FUNDMR_DET.MR_Value * LD_RATE).
      IF FUNDMR.MR_RUNDATE <> ?  
                 THEN LC_processed = "Processed On: " + STRING(FUNDMR.MR_RUNDATE,"99/99/9999") + "   Time: " +
                                 STRING(FUNDMR.MR_RUNTIME).
                 ELSE LC_PROCESSED = "                    Not Processed".
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "FUNDMR-" + GC_STATION
             /*DOCDET.Det_Seq     =  */
             DOCDET.Det_Section = (IF PC_OPTION = "F" THEN CURRENCY.CUR_CODE ELSE FUNDMR_DET.PRODUCT)
             DOCDET.Det_Fld6    = LC_FDDES
             DOCDET.Det_Fld1    = LC_PRDDES + "^" + LC_CUR + "^" + LC_processed + "^" + LC_lc + "^" + CURRENCY.Cur_Desc
             DOCDET.Det_Fld2    = LC_UNIT_BAL + "^" + LC_MR_VAL
             DOCDET.Det_Fld3    = LC_VAL_BAL  + "^" + LC_MR_RATE + "^" + LC_today_value
             DOCDET.Det_Fld4    = STRING(LD_BAL_LOC,"->>>>>>>>>>>9.99")
             DOCDET.Det_Fld5    = STRING(LD_BAL,    "->>>>>>>>>>>9.99")
             DOCDET.Det_Fld8    = STRING(PD_DATE,"99/99/9999")
             DOCDET.Det_Fld7    = STRING(LD_BAL_LOC,"->>>,>>>,>>>,>>9.99")
             /*DOCDET.Det_Fld8    = STRING(LD_BAL    ,">>>,>>>,>>>,>>9.99<")*/ .
    end. 
    find first DOCDET where DOCDET.DocType     = "FUNDMR-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "".
    end.
      ASSIGN LC_DocType = "FUNDMR-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = (IF PC_TYPE = "M" THEN (IF PC_OPTION = "F" THEN "FND-MR" ELSE "PRD-MR")
                                            ELSE "FRV-MR")
             lc_work    = "insur\reports\Reports.prl"
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Place Orders Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
RETURN "".
