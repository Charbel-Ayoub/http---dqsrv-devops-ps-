DEF VAR LC_Report           AS CHAR     NO-UNDO.
DEF VAR LC_Filter           AS CHAR     NO-UNDO.
DEF VAR LC_DocType          AS CHAR     NO-UNDO.
DEF VAR LC_PROGRAM          AS CHAR     NO-UNDO.
DEF VAR lc_work             AS CHAR     NO-UNDO.
DEF VAR LD_BAL_VALUE        AS DEC      NO-UNDO.
DEF VAR LD_BAL_UNIT         AS DEC      NO-UNDO.
DEF VAR LD_ALERT            AS DEC      NO-UNDO.
DEF VAR LC_MSG              AS CHAR     NO-UNDO.
DEF VAR LD_NO_SHORT         AS DEC      NO-UNDO.
DEF VAR LD_FBAL             AS DEC      NO-UNDO.
DEF VAR LD_RATE             AS DEC      NO-UNDO.
DEF VAR LC_FDMNG            AS CHAR     NO-UNDO.
DEF VAR DESC_PIN            AS CHAR     NO-UNDO.
DEF VAR LD_BSFEES           AS CHAR     NO-UNDO.
DEF VAR LC_BRATE            AS CHAR     NO-UNDO.
DEF VAR LC_ARATE            AS CHAR     NO-UNDO.
DEF VAR LD_BRATE            AS DEC      NO-UNDO.
DEF VAR LD_ARATE            AS DEC      NO-UNDO.
DEF VAR LC_BKRATE           AS CHAR     NO-UNDO.
DEF VAR LC_ACTION           AS CHAR     NO-UNDO.
DEF VAR LD_NPARTS           AS DEC      NO-UNDO.
DEF VAR LC_PRFLSS           AS CHAR     NO-UNDO.
DEF VAR LC_MINSHRT          AS CHAR     NO-UNDO.
DEF VAR LC_MINLONG          AS CHAR     NO-UNDO.
DEF VAR LD_PRFLSS           AS DEC      NO-UNDO.
DEF VAR LC_NPARTS           AS CHAR     NO-UNDO.

{INCL\SYSVAR.I}

FOR EACH DOCDET WHERE DOCDET.DocType   = "STKPOS-" + GC_STATION:
   DELETE DOCDET.
END.
   
   FOR EACH FUNDS    WHERE FUNDS.FundType = "2"  NO-LOCK,
       EACH CURRENCY WHERE CURRENCY.CUR_CODE = FUNDS.CUR_CODE NO-LOCK,
       EACH FUNDBAL  WHERE FUNDBAL.Fiscal_Year   = GC_FISCAL
                       AND FUNDBAL.PIN           = 0
                       AND FUNDBAL.Acc_Key       = ""
                       AND FUNDBAL.FundCode      = FUNDS.FundCode NO-LOCK BREAK BY FUNDS.FundSrcPIN:
       
      ASSIGN LD_BAL_UNIT  = FUNDBAL.FD_PurUnit[14]  - FUNDBAL.FD_SalUnit[14]
             LD_BAL_VALUE = FUNDBAL.FD_PurValue[14] - FUNDBAL.FD_SalValue[14].

      RUN INSUR\FUNDS\GETFDRATE.P(BUFFER FUNDS, TODAY,OUTPUT ld_brate, OUTPUT ld_arate).
      IF RETURN-VALUE <> "" THEN DO:
         MESSAGE RETURN-VALUE.
         NEXT.
      END.
      IF LD_BAL_UNIT < 0 THEN ASSIGN LD_FBAL = ROUND(LD_BAL_UNIT * ld_arate,CURRENCY.Nbr_Dec).
                         ELSE ASSIGN LD_FBAL = ROUND(LD_BAL_UNIT * ld_brate,CURRENCY.Nbr_Dec).
      
      ASSIGN lc_msg     = "".
      IF LD_BAL_UNIT < 0 AND ABS(LD_FBAL) > FUNDS.ShortLimit THEN DO:
         ASSIGN LD_NO_SHORT = (ABS(LD_FBAL) - FUNDS.ShortLimit) / ld_arate
                     LC_MSG = "Short In " + string(ld_no_short,">>>,>>>,>>9.9<<<<<<") + " Units".
      END.
      ASSIGN LC_ACTION = (IF LD_BAL_UNIT > 0 THEN "S" ELSE "P")
             LD_NPARTS = LD_BAL_UNIT / MAX(FUNDS.OfferCoefficient,1)
             LD_NPARTS = LD_NPARTS * MAX(FUNDS.MAXFRACTION,1).
      IF TRUNCATE(LD_NPARTS,0) <> LD_NPARTS AND LC_ACTION = "P" 
         THEN ASSIGN LD_NPARTS = (TRUNCATE(LD_NPARTS,0) + 1) / MAX(FUNDS.MAXFRACTION,1).
         ELSE ASSIGN LD_NPARTS = TRUNCATE(LD_NPARTS,0) / MAX(FUNDS.MAXFRACTION,1).
      IF LD_NPARTS = 0 THEN LC_ACTION = " ".
      ASSIGN LC_NPARTS = STRING(LD_NPARTS,"->>,>>>,>>9.9<<<<<<").
      find persons where persons.pin = FUNDS.FundSrcPIN no-lock no-error.
      if available persons then ASSIGN DESC_PIN  = {incl\fullname.i}.
                           ELSE ASSIGN DESC_PIN  = "".
      ASSIGN LC_FDMNG  = STRING(FUNDS.FundSrcPIN,">>>>>>9") + "    " + DESC_PIN
             LC_BKRATE = STRING(FUNDBAL.FD_BookRate,"->>>>>,>>9.9<<<<<<")
             LC_BRATE  = STRING(LD_BRATE,">>>,>>9.9<<<<<<")
             LC_ARATE  = STRING(LD_ARATE,">>>,>>9.9<<<<<<").

/********
STILL HAVE TO ASSIGN VAR FOR PROFIT AND LOSS AND MIN SHORT, MIN LONG
             PROFLOSS = LD_FBAL  - (LD_BAL_UNIT * FUNDBAL.FD_BookRate )
             IF PROFLOSS < 0 THEN LOSS ELSE PROFIT.
************/

      ASSIGN LD_PRFLSS  = LD_FBAL - LD_BAL_VALUE
           /*LD_PRFLSS  = LD_FBAL  - (LD_BAL_UNIT * FUNDBAL.FD_BookRate )*/
             LC_PRFLSS  =  STRING(LD_PRFLSS,"->>>,>>>,>>>,>>9.99")
             LC_MINSHRT = ""
             LC_MINLONG = "".
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "STKPOS-" + GC_STATION
             /*DOCDET.Det_Seq     = */ 
             DOCDET.Det_Section = LC_FDMNG
             DOCDET.Det_Fld1    = FUNDS.FundCode  + " / " + FUNDS.FundDesc
             DOCDET.Det_Fld2    = STRING(LD_BAL_UNIT,"->>,>>>,>>9.9<<<<<<<")
             DOCDET.Det_Fld3    = STRING(LD_BAL_VALUE,"->>>,>>>,>>>,>>9.99") 
             DOCDET.Det_Fld4    = STRING(FUNDBAL.FD_HoldUnit[14],"->>>,>>>,>>9.9<<<<<<<<<")
             DOCDET.Det_Fld5    = LC_MSG 
             DOCDET.Det_Fld6    = LC_BKRATE + "^" + LC_BRATE   + "^" + LC_ARATE
             DOCDET.Det_Fld7    = LC_PRFLSS + "^" + LC_MINSHRT + "^" + LC_MINLONG
             DOCDET.Det_Fld8    = STRING(LD_FBAL,"->>>,>>>,>>>,>>9.99") + "^" + LC_NPARTS + "^" + LC_action.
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
