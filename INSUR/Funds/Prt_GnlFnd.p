
DEFINE SHARED TEMP-TABLE T-OrdDet NO-UNDO LIKE ORDDET.
DEF INPUT PARAMETER PC_OPTION     AS CHAR      NO-UNDO.

DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.
DEF VAR LC_STAT      AS CHAR NO-UNDO.
DEF VAR LC_TITLE     AS CHAR NO-UNDO.
DEF VAR LC_fdesc     AS CHAR NO-UNDO.

{INCL\SYSVAR.I}

FOR EACH DOCDET   WHERE DOCDET.DocType     = "GNRFND-" + GC_STATION:
   DELETE DOCDET.
END.
FIND FIRST T-ORDDET WHERE T-ORDDET.OrdDet_Status = "P"     NO-LOCK NO-ERROR.
IF AVAILABLE T-ORDDET THEN DO:
    FIND FIRST ORDDET WHERE ORDDET.Fiscal_Year  = T-ORDDET.Fiscal_Year
                        AND ORDDET.Station_No   = T-ORDDET.Station_No
                        AND ORDDET.Order_No     = T-ORDDET.Order_No
                        AND ORDDET.Order_Seq    = T-ORDDET.Order_Seq NO-LOCK NO-ERROR.
    IF AVAILABLE ORDDET THEN ASSIGN LC_STAT = (IF ORDDET.OrdDet_Status = "P" THEN "" ELSE "(Tentative)").
END.
   
   FOR EACH T-ORDDET WHERE T-ORDDET.OrdDet_Status = "P"     NO-LOCK,
       EACH FUNDS    WHERE FUNDS.FundCode = T-ORDDET.FundCode
                       AND FUNDS.FundType = "1"                   NO-LOCK:
       
      FIND CURRENCY WHERE CURRENCY.CUR_CODE = T-OrdDet.Acc_CurCode NO-LOCK NO-ERROR.
      IF NOT AVAILABLE CURRENCY THEN lc_work = "".
      else lc_work = CURRENCY.Cur_Short.
      ASSIGN LC_fdesc = FUNDS.FundDesc.
      find DOCDET where DOCDET.DocType = "GNRFND-" + GC_STATION and
                        DOCDET.Det_Section = T-ORDDET.FundCode
                  no-wait no-error.
      if not available DOCDET then CREATE DOCDET.
      /*IF  T-ORDDET.Actg_Fiscal_Year = "" AND T-ORDDET.Actg_Station_No = 0 AND T-ORDDET.Actg_Doc_No = 0
          THEN ASSIGN LC_STAT = "(Tentative)".
          ELSE ASSIGN LC_STAT = "".*/
    /*  ASSIGN LC_TITLE = (IF PC_OPTION = "A" THEN "General Funds Transactions As At: "
                                            ELSE "General Funds Transactions For: ").*/
      CASE pc_option:
          WHEN "A" THEN ASSIGN LC_title = "General Funds Transactions As At: ".
          WHEN "T" THEN ASSIGN LC_title = "General Funds Accounting Transactions As At: ".
          OTHERWISE ASSIGN LC_title =  "General Funds Transactions For: ".
      END CASE.
        
      ASSIGN DOCDET.DocType     = "GNRFND-" + GC_STATION
             DOCDET.Det_Section = T-ORDDET.FundCode
             DOCDET.Det_Fld8    = string(t-ORDDET.MinTrnDate,"99/99/9999") + "^" + LC_work + "^" + LC_STAT + "^" + LC_TITLE + "^" + LC_fdesc /*CURRENCY.Cur_Short*/ .
             
      if t-ORDDET.OrdDet_Type = "P" THEN DO:
         ASSIGN DOCDET.Det_Fld1    = STRING(DECIMAL(DOCDET.Det_Fld1) + T-ORDDET.OrdDet_Unit,">>>,>>>,>>9.99<<<<<<<<") 
                DOCDET.Det_Fld2    = STRING(DECIMAL(DOCDET.Det_Fld2) + T-ORDDET.OrdDet_Amount,">>>,>>>,>>>,>>9.99<").
      END.
      ELSE DO:
         ASSIGN DOCDET.Det_Fld3    = STRING(DECIMAL(DOCDET.Det_Fld3) + T-ORDDET.OrdDet_Unit,">>>,>>>,>>9.99<<<<<<<<") 
                DOCDET.Det_Fld4    = STRING(DECIMAL(DOCDET.Det_Fld4) + T-ORDDET.OrdDet_Amount,">>>,>>>,>>>,>>9.99<").
      END.
      
      ASSIGN DOCDET.Det_Fld5  = STRING(ABS(DECIMAL(DOCDET.Det_Fld1) - DEC(DOCDET.Det_Fld3)),">>>,>>>,>>9.99<<<<<<<<") 
             DOCDET.Det_Fld6  = STRING(ABS(DECIMAL(DOCDET.Det_Fld2) - DEC(DOCDET.Det_Fld4)) ,">>>,>>>,>>>,>>9.99<")
             DOCDET.Det_Fld7  = (IF (DECIMAL(DOCDET.Det_Fld1) - DEC(DOCDET.Det_Fld3)) < 0 THEN "Sale" ELSE "Purchase").
      
   end. 
    find first DOCDET where DOCDET.DocType     = "GNRFND-" + GC_STATION no-lock no-error.
    if not available DOCDET then do:
        /*message "Nothing To Print".*/
        return "".
    end.
      ASSIGN LC_DocType = "GNRFND-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = (IF pc_option <> "t" THEN "GNR-FND" ELSE "GNR-FND-Acctg")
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
