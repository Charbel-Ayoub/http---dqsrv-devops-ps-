DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.

DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.

DEF VAR LD_BAL_VALUE        AS DEC      NO-UNDO.
DEF VAR LD_BAL_UNIT         AS DEC      NO-UNDO.
DEF VAR LD_ALERT            AS DEC      NO-UNDO.
DEF VAR LC_MSG              AS CHAR     NO-UNDO.
DEF VAR LD_NO_SHORT         AS DEC      NO-UNDO.
DEF VAR LD_FBAL             AS DEC      NO-UNDO.
DEF VAR LD_RATE             AS DEC      NO-UNDO.

{INCL\SYSVAR.I}

FOR EACH DOCDET WHERE DOCDET.DocType   = "STKPOS-" + GC_STATION:
   DELETE DOCDET.
END.

   
   FOR EACH FUNDS    WHERE FUNDS.FundType = "2"  NO-LOCK,
       EACH FUNDBAL  WHERE FUNDBAL.Fiscal_Year   = GC_FISCAL
                       AND FUNDBAL.PIN           = 0
                       AND FUNDBAL.Acc_Key       = ""
                       AND FUNDBAL.FundCode      = FUNDS.FundCode NO-LOCK:
       
      ASSIGN LD_BAL_UNIT  = FUNDBAL.FD_PurUnit[14]  - FUNDBAL.FD_SalUnit[14]
             LD_BAL_VALUE = FUNDBAL.FD_PurValue[14] - FUNDBAL.FD_SalValue[14].

      FIND FUNDRATE WHERE FUNDRATE.RateYear  = GC_FISCAL
                      AND FUNDRATE.FundCode  = FUNDS.FundCode
                      AND FUNDRATE.FundMonth = MONTH(TODAY)
                    NO-LOCK NO-ERROR.
      IF AVAILABLE FUNDRATE THEN DO:
         ASSIGN LD_RATE = FUNDRATE.SBIDValue[DAY(TODAY)].
      END.
      ASSIGN LD_FBAL = LD_RATE * ABS(LD_BAL_UNIT).
      IF LD_BAL_UNIT < 0 AND ABS(LD_FBAL) > FUNDS.ShortLimit THEN DO:
        ASSIGN LD_NO_SHORT = (LD_FBAL - FUNDS.ShortLimit) / LD_RATE
               LC_MSG = "Short In " + string(ld_no_short,">>>,>>>,>>9.9<<<<<<<<<") + "  No Of Units".
        
      END.
      else lc_msg = "".
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "STKPOS-" + GC_STATION
             /*DOCDET.Det_Seq     =  
             DOCDET.Det_Section = */
             DOCDET.Det_Fld1    = FUNDS.FundCode  + " / " + FUNDS.FundDesc
             DOCDET.Det_Fld2    = STRING(LD_BAL_UNIT,"->>>,>>>,>>9.9<<<<<<<<<")
             DOCDET.Det_Fld3    = STRING(LD_BAL_VALUE,"->>>,>>>,>>>,>>9.99<")
             DOCDET.Det_Fld4    = STRING(FUNDBAL.FD_HoldUnit[14],"->>>,>>>,>>9.9<<<<<<<<<")
             DOCDET.Det_Fld5    = LC_MSG.
             /*DOCDET.Det_Fld6    = 
             DOCDET.Det_Fld7    = 
             DOCDET.Det_Fld8    = */
    end. 
    find first DOCDET where DOCDET.DocType     = "STKPOS-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "".
    end.
    
    ASSIGN LC_DocType = "STKPOS-" + GC_STATION
           LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
           LC_Report  = "STK-POS"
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
