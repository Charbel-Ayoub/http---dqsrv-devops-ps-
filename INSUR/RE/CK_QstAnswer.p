DEF INPUT  PARAMETER PI_SERNO     as INT  no-undo.
DEF INPUT  PARAMETER PI_PIN       as INT  no-undo.
DEF INPUT  PARAMETER PC_RCODE     as CHAR no-undo.
DEF INPUT  PARAMETER PL_MSG       as LOG  no-undo.
DEF OUTPUT PARAMETER PL_ANSWERED  as LOG  no-undo.

DEF VAR LI_WORK     AS INT                  NO-UNDO.
DEF VAR LC_WORK     AS CHAR                 NO-UNDO.
DEF VAR LL_WORK     AS LOG                  NO-UNDO.
DEF VAR LC_DOC      AS CHAR                 NO-UNDO.
DEF VAR LC_QSTYP    AS CHAR INIT "MQ,SQ"    NO-UNDO.
DEF VAR LC_ERR      AS CHAR                 NO-UNDO.
DEF VAR LC_QSTABLE  AS CHAR                 NO-UNDO.
DEF VAR LC_QSType   AS CHAR                 NO-UNDO.

{INCL\SYSVAR.I}
{INCL\DQ-LOOKUP.I}

DEF BUFFER B-UWQSTION FOR UWQSTION.
FIND UWREQ WHERE UWREQ.UR_Code = PC_RCODE NO-LOCK NO-ERROR.
IF NOT AVAILABLE UWREQ OR NOT CAN-DO(LC_QSTYP,UWREQ.REQ_TYPE) THEN DO:
   LC_ERR = "<<" + PC_RCODE + ">> is not a Questionnaire".
   IF PL_MSG THEN MESSAGE LC_ERR.
   RETURN LC_ERR.
END.
    
    FIND POLCOM WHERE POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN do:
        LC_ERR = "Policy not Found".
        IF PL_MSG THEN MESSAGE LC_ERR.
        RETURN LC_ERR.
    END.
    
    FIND CODES WHERE CODES.TBL_NAME = "_UWREQ-LINK"
                 AND CODES.CODE = PC_RCODE + "-" + POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO: 
        LC_ERR = "U/W Link not Found".
        IF PL_MSG THEN MESSAGE LC_ERR.
        RETURN LC_ERR.
    END.
    ASSIGN LC_QSTABLE = TRIM(CODES.ENG_SHORT).

    FIND CODES WHERE CODES.TBL_NAME = "_UWREQ-QSTION"
                  AND CODES.CODE = LC_QSTABLE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN DO:
        LC_ERR = "U/W Questionnaire not Found".
        IF PL_MSG THEN MESSAGE LC_ERR.
        RETURN LC_ERR.
    END.
    ASSIGN LC_QSType  = TRIM(CODES.ENG_SHORT).

    FOR EACH CODES WHERE CODES.Tbl_Name = "_UWQST-" + LC_QSTABLE NO-LOCK,
        EACH UWQSTION WHERE UWQSTION.UR_CODE = LC_QSTYPE
                        AND UWQSTION.QS_CODE = CODES.CODE NO-LOCK:
        FIND UWQANSWER WHERE UWQANSWER.POL_SERNO = PI_SERNO
                         AND UWQANSWER.PIN       = PI_PIN
                         AND UWQANSWER.UR_Code   = PC_RCODE
                         AND UWQANSWER.QS_CODE   = UWQSTION.QS_CODE NO-LOCK NO-ERROR.
                   
        IF NOT AVAILABLE UWQANSWER THEN DO:
           LC_ERR = LC_ERR + CHR(10) + "Missing Question <<" + UWQSTION.QS_CODE + ">>".
           NEXT.
        END.
        IF UWQSTION.QS_SCODE = "00" THEN DO:
           IF UWQSTION.QS_TYPE <> "Grp" and UWQANSWER.UW_ANSWER = "" THEN DO:
              LC_ERR = LC_ERR + CHR(10) + "No Answer for Question <<" + UWQSTION.QS_CODE  + ">>".
              NEXT.
           END.
        END.
        ELSE DO:
           FIND B-UWQSTION WHERE B-UWQSTION.UR_CODE = LC_QSTYPE
                             AND B-UWQSTION.QS_CODE = UWQSTION.QS_CODE
                             AND B-UWQSTION.QS_SCODE = "00" NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-UWQSTION THEN DO:
              LC_ERR = LC_ERR + CHR(10) + "Question <<" + UWQSTION.QS_CODE  + ">> Not Found.".
              NEXT.
           END.
           IF B-UWQSTION.QS_TYPE = "Grp" OR 
              (UWQANSWER.UW_ANSWER <> "" AND UWQANSWER.UW_ANSWER <> B-UWQSTION.QS_ANSWER) THEN DO:
              LC_DOC = DQ-LOOKUP (UWQSTION.QS_SCODE,UWQANSWER.UW_detail, "", "@|").
              IF LC_DOC = "" THEN DO:
                 LC_ERR = LC_ERR + CHR(10) + "No Answer for Question <<" + UWQSTION.QS_CODE  + ">>:" + TRIM(REPLACE(UWQSTION.QS_DESC,CHR(13),"")).
                 NEXT.
              END.
           END.
        END.
    END.
IF LC_ERR <> "" AND PL_MSG THEN DO:
   LC_WORK = LC_ERR.
   RUN UTIL\ViewEdit.w ("Validate Error","", LC_WORK).
END.
IF LC_ERR = "" THEN PL_ANSWERED = TRUE.

RETURN LC_ERR.
