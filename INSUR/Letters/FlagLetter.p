DEF INPUT   PARAMETER   PC_ltrref       AS CHAR     NO-UNDO.
DEF INPUT   PARAMETER   PC_Stat         AS CHAR     NO-UNDO.
DEF INPUT   PARAMETER   PC_FBACK        AS CHAR     NO-UNDO.


DEF VAR LI_retry    AS INT INIT 0 NO-UNDO.

DEF VAR LL_WORK AS LOG  NO-UNDO.
DEF VAR LC_WORK AS CHAR NO-UNDO.
DEF VAR LC_DESC AS CHAR NO-UNDO.
DEF VAR LC_rectype   AS CHAR NO-UNDO.
DEF VAR lc_lang   AS CHAR NO-UNDO.
DEF VAR LC_ref AS CHAR NO-UNDO.
DEF BUFFER B-PERSONS FOR PERSONS.
    LC_ref = SUBSTRING(PC_ltrref, LENGTH(ENTRY(1,PC_ltrref,"/")) + 2).
    CREAT-LTR:
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
        FIND LETTERS WHERE LETTERS.LtrType      = ENTRY(1,PC_ltrref,"/")
                       AND LETTERS.LtrRef       = LC_ref       EXCLUSIVE NO-WAIT NO-ERROR.
        IF NOT AVAILABLE LETTERS THEN DO:
           IF LOCKED LETTERS THEN DO:
              LI_retry = LI_retry + 1.
              UNDO, RETRY.
           END.
           UNDO, RETURN "NOT AVAILABLE Letter".
        END.
        ASSIGN Letters.Status_code  = PC_STAT.
        IF PC_STAT = "P" THEN Letters.SentOn  = TODAY.
        ASSIGN Letters.FeedBack = PC_FBACK.
        
        RELEASE LETTERS.
    END.
RETURN "".
