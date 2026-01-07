DEF INPUT PARAMETER  PI_REF        AS INT    NO-UNDO.

Define SHARED temp-table T-ORDPLACE no-undo LIKE ORDPLACE.
DEF BUFFER ORDPLACE FOR T-ORDPLACE.

DEF VAR LC_Report    AS CHAR NO-UNDO.
DEF VAR LC_Filter    AS CHAR NO-UNDO.
DEF VAR LC_WordHdr   AS CHAR NO-UNDO.
DEF VAR LC_WordDoc   AS CHAR NO-UNDO.
DEF VAR LC_Lang      AS CHAR NO-UNDO.
DEF VAR LL_Exists    AS LOG  NO-UNDO.

DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LD_CAmount   AS DEC  NO-UNDO.
DEF VAR LC_PROGRAM   AS CHAR NO-UNDO.
DEF VAR lc_work      AS CHAR NO-UNDO.
DEF VAR DESC_PIN     AS CHAR NO-UNDO.
DEF VAR LC_STATUS    AS CHAR NO-UNDO.
DEF VAR LL_PLACE     AS LOG  NO-UNDO.

DEF BUFFER B-CODES FOR CODES.

{INCL\SYSVAR.I}

FOR EACH DOCDET WHERE DOCDET.DocType   = "ORDPLC-" + GC_STATION:
   DELETE DOCDET.
END.

   
   FOR EACH ORDPLACE   WHERE ORDPLACE.ORDPLACE_NO = PI_REF          NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code   = ORDPLACE.CurCode NO-LOCK:
       
       find persons where persons.pin = ORDPLACE.PIN no-lock no-error.
       if available persons then ASSIGN DESC_PIN  = {incl\fullname.i}.
                            ELSE ASSIGN DESC_PIN  = "".
       FIND B-CODES WHERE B-CODES.TBL_NAME = "ORDER_STATUS"
                      AND B-CODES.CODE     = ORDPLACE.ORDPLACE_Status NO-LOCK NO-ERROR.
       IF AVAILABLE B-CODES THEN ASSIGN LC_STATUS = B-CODES.Eng_Full.
                            ELSE ASSIGN LC_STATUS = "".
      FIND FUNDS WHERE FUNDS.FundCode = ORDPLACE.FundCode NO-LOCK NO-ERROR.
      ASSIGN LL_PLACE = (IF AVAILABLE FUNDS THEN FUNDS.PlaceByAmt ELSE NO).
      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "ORDPLC-" + GC_STATION
             DOCDET.Det_Seq     = ORDPLACE.PIN 
             DOCDET.Det_Section = ORDPLACE.FundCode
             DOCDET.Det_Fld1    = (IF (ORDPLACE.Placed_Trns = "P") THEN ("Purchase") ELSE ("Sale")) 
             DOCDET.Det_Fld2    = STRING(ORDPLACE.Placed_Part,">>>,>>>,>>9.99<<<<<<<<")
             DOCDET.Det_Fld3    = STRING(ORDPLACE.Placed_Amounts,">>>,>>>,>>9.99<")
             DOCDET.Det_Fld4    = LC_STATUS
             DOCDET.Det_Fld5    = (IF ORDPLACE.ORDPLACE_NO = 0 THEN ""
                                   ELSE (STRING(ORDPLACE.ORDPLACE_NO,">>>>>>>>>9") + "/" + 
                                         STRING(ORDPLACE.ORDPLACE_SEQ,">>>>9")))
             DOCDET.Det_Fld6    = CURRENCY.Cur_Short
             DOCDET.Det_Fld7    = DESC_PIN
             DOCDET.Det_Fld8    = STRING(ORDPLACE.ORDPLACE_DATE,"99/99/9999")
             DOCDET.Det_Type    = (IF LL_PLACE THEN "Yes" else "No").
    end. 
    find first DOCDET where DOCDET.DocType     = "ORDPLC-" + GC_STATION no-lock no-error.
    if not available docdet then do:
        message "Nothing To Print".
        return "ERROR".
    end.

      ASSIGN LC_DocType = "ORDPLC-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "ORD-PLC"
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
