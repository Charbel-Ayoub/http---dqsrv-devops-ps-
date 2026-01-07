DEF INPUT PARAMETER  PC_REF        AS CHAR     NO-UNDO.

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

{INCL\SYSVAR.I}

FOR EACH DOCDET WHERE DOCDET.DocType   = "FXORD-" + GC_STATION:
   DELETE DOCDET.
END.
DEF BUFFER T-CURRENCy FOR CURRENCY.

   
   /*
   MESSAGE "Sure you want to Print?" SKIP(1)
      VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
     TITLE "Please Confirm..."
    UPDATE LL_WORK.
   IF NOT LL_WORK THEN RETURN "".
   */
   FOR EACH ORDSUM WHERE ORDSUM.SUM_REF = PC_REF NO-LOCK,
       EACH CURRENCY   WHERE CURRENCY.Cur_Code   = ORDSUM.Fst_CurCode NO-LOCK,
       EACH T-CURRENCY WHERE T-CURRENCY.Cur_Code = ORDSUM.Scd_CurCode NO-LOCK:
                       
      IF ORDSUM.Sum_Act = "S" THEN ASSIGN LD_CAmount = round(ORDSUM.Bal_Amount * ORDSUM.Sum_Rate,CURRENCY.Nbr_Dec).
                              ELSE ASSIGN LD_CAmount = round(ORDSUM.Bal_Amount / ORDSUM.Sum_Rate,t-CURRENCY.Nbr_Dec).

      CREATE DOCDET.
      ASSIGN DOCDET.DocType     = "FXORD-" + GC_STATION
             DOCDET.Det_Seq     = ORDSUM.Sum_Seq
             DOCDET.Det_Fld1    = (IF (ORDSUM.Sum_Act = "P") THEN ("Pur.") ELSE ("Sale")) + " " + 
                                  CURRENCY.Cur_Short + "/" + T-CURRENCY.Cur_Short
             DOCDET.Det_Fld2    = STRING(ORDSUM.Sum_Rate,">>>,>>9.999999")
             DOCDET.Det_Fld3    = STRING(ORDSUM.Bal_Amount,">>>,>>>,>>>,>>9.99<")                                
             DOCDET.Det_Fld4    = STRING(LD_CAmount,">>>,>>>,>>>,>>9.99<") 
             DOCDET.Det_Fld5    = CURRENCY.Cur_Short
             DOCDET.Det_Fld6    = T-CURRENCY.Cur_Short 
             DOCDET.Det_Fld7    = (IF ORDSUM.Exc_Amount <> 0 THEN "Yes" ELSE "No").
             DOCDET.Det_Fld8    = "Ref:(" + STRING(INT(ORDSUM.SUM_REF)) + ")".
    end. 
    find first DOCDET where DOCDET.DocType     = "FXORD-" + GC_STATION no-lock no-error.
    if not available docdet then do:
       /* message "Nothing To Print".*/
        return "".
    end.

      ASSIGN LC_DocType = "FXORD-" + GC_STATION
             LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
             LC_Report  = "ODR-FX"
             lc_work    = "insur\reports\Reports.prl"
             LC_Program = LC_WORK   /*GetProgram(LC_Work, GL_Develop)*/ .
             
      
      /* Call Report Engine Here */
         RUN util\R-Print.w (LC_Program,    /* Library Name */
                             LC_Report,     /* Report Name */
                             "Orders Forex Processing Printing...",
                             "O",           /* Override Filter */
                             LC_Filter,     /* Filter */
                             "",            /* Parameters */
                             0).            /* #Copies */
RETURN "".
