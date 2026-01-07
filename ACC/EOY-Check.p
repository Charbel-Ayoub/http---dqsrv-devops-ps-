

DEF STREAM R-STREAM.
DEF STREAM X-STREAM.
DEF VAR LC_FILE_D AS CHAR NO-UNDO.
DEF VAR LC_FILE_T AS CHAR NO-UNDO.
DEF VAR LC_Periods AS CHAR NO-UNDO.
DEF VAR LC_mnth    AS CHAR NO-UNDO.
DEF VAR LC_work    AS CHAR NO-UNDO.
DEF VAR LL_prv_closed AS LOG NO-UNDO.
DEF VAR LC_prv_closed AS CHAR NO-UNDO.
DEF VAR LL_view AS LOG NO-UNDO.
DEF VAR LC_prv_period AS CHAR NO-UNDO.
DEF VAR li_prv_yr     AS INT NO-UNDO.
DEF VAR li_i AS INT NO-UNDO.

LC_Periods = "January ,February,March   ,April   ,May     ,Jun     ,July    ,August  ,Sepember,October ,November,December".
FIND sysenv WHERE sysenv.co_no = "01" NO-LOCK NO-ERROR.
LC_FILE_D = "C:\IMS\" + SYSENV.Co_Dir + "-LICENSED.D".
LC_FILE_T = "C:\IMS\" + SYSENV.Co_Dir + "-LICENSED.TXT".
OUTPUT STREAM X-STREAM TO VALUE(LC_FILE_D).
EXPORT STREAM X-STREAM SYSENV.


OUTPUT STREAM R-STREAM TO VALUE(LC_FILE_T).
ASSIGN LL_prv_closed = sysenv.prev_year_closed
       LC_prv_period = SYSENV.PrvYr_Periods
       li_prv_yr = sysenv.fiscal_year - 1.


LC_prv_closed = IF LL_prv_closed THEN "" ELSE "   * Previous Year (" + string(li_prv_yr) + ") not Closed".
PUT STREAM R-STREAM UNFORMATTED
    "Dear M/s " SYSENV.CO_NAME " (" SYSENV.CO_NO ")," SKIP(1)
    "Please note the following:" SKIP(1).
IF NOT LL_prv_closed THEN DO:
    PUT STREAM R-STREAM UNFORMATTED LC_prv_closed SKIP(1).
    ll_view = TRUE.
END.
LC_work = "Previous Year month of ".
DO li_i = 1 TO 12:
   LC_mnth = SUBSTR(LC_prv_period,li_i,1).
   IF LC_mnth = ""  THEN PUT STREAM R-STREAM UNFORMATTED "   * " lc_work ENTRY(li_i,LC_periods) " not Closed" SKIP.
   IF LC_mnth = "x" THEN PUT STREAM R-STREAM UNFORMATTED "   * " LC_work ENTRY(li_i,LC_periods) " not Printed" SKIP.
   IF LC_mnth <> "p" THEN assign ll_view = TRUE
                                 LC_work = FILL(" ",LENGTH(LC_work)).
END.
IF LOOKUP("ALP",SYSENV.CRCField,"-") > 0 THEN DO:
    PUT STREAM R-STREAM UNFORMATTED "   " SKIP.
    FIND CODES WHERE CODES.Tbl_name = "_Semaphores"
                 AND CODES.CODE     = "ALP-RNW" NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        EXPORT STREAM X-STREAM CODES.
        IF NOT (CODES.Eng_Full = "12/" + string(sysenv.fiscal_year) AND Codes.Frn_Full = "2,Done") THEN DO:
           PUT STREAM R-STREAM UNFORMATTED "   * Advance life renewal      of December not Processed " SKIP.
           assign ll_view = TRUE.
        END.
    END.
    FIND CODES WHERE CODES.Tbl_name = "_Semaphores"
                 AND CODES.CODE     = "RISKPREMIUM" NO-LOCK NO-ERROR.
    IF AVAILABLE CODES THEN DO:
        EXPORT STREAM X-STREAM CODES.
        IF NOT (CODES.Eng_Full = "12/" + string(sysenv.fiscal_year) ) THEN DO:
           PUT STREAM R-STREAM UNFORMATTED "   * Advance life Risk Premium of December not Processed " SKIP.
           assign ll_view = TRUE.
        END.
    END.
END.

IF LL_View THEN DO:
   PUT STREAM R-STREAM UNFORMATTED SKIP(1)
       "   Check above to allow smooth End of Year (" sysenv.fiscal_year ") Closing." SKIP(1).
END.
ELSE DO:
    PUT STREAM R-STREAM UNFORMATTED SKIP(1)
        "   Take a copy of your datadase and send it to DataQuest sal." SKIP(1).

END.
PUT STREAM R-STREAM UNFORMATTED
       "    Send the following files to DataQuest:" SKIP
       "      " LC_FILE_D SKIP
       "      " LC_FILE_T
       SKIP(1).

PUT STREAM R-STREAM UNFORMATTED SKIP(1) "Best regards," SKIP.

OUTPUT STREAM R-STREAM CLOSE.
OUTPUT STREAM X-STREAM CLOSE.
 
RUN util\viewfild.w (LC_FILE_T).

/*
MESSAGE "Please Send the following files to DataQuest" SKIP(1)
        LC_FILE_D SKIP
        LC_FILE_T.
*/
