DEF INPUT   PARAMETER   PC_TYPE         AS CHAR     NO-UNDO.
DEF         PARAMETER   BUFFER B-POLCOM FOR POLCOM.
DEF INPUT   PARAMETER   PC_DETAIL       AS CHAR     NO-UNDO.
DEF INPUT   PARAMETER   PL_PENDING      AS LOG      NO-UNDO.
DEF OUTPUT  PARAMETER   PC_LtrRef       AS CHAR     NO-UNDO.


DEF VAR LI_retry    AS INT INIT 0 NO-UNDO.

DEF VAR LL_WORK      AS LOG  NO-UNDO.
DEF VAR LC_WORK      AS CHAR NO-UNDO.
DEF VAR LC_DESC      AS CHAR NO-UNDO.
DEF VAR LC_rectype   AS CHAR NO-UNDO.
DEF VAR lc_lang      AS CHAR NO-UNDO.
DEF BUFFER B-PERSONS FOR PERSONS.
    IF NUM-ENTRIES(PC_TYPE) > 1 THEN DO:
       ASSIGN lc_lang = ENTRY(2,PC_TYPE)
              PC_TYPE = ENTRY(1,PC_TYPE). 
    END.
   
    FIND FIRST B-PERSONS WHERE B-PERSONS.PIN        = B-POLCOM.PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-PERSONS THEN RETURN "ERROR".
    RUN LIB\GETFULL.P("_LETTERS_TYPE",PC_TYPE,"0",NO, OUTPUT LC_DESC).
    IF RETURN-VALUE = "ERROR" OR LC_DESC = "" THEN LC_DESC = "<<" + PC_TYPE + ">>".
    IF lc_lang = "" THEN lc_lang = B-POLCOM.Lang.
    IF LC_lang = "" THEN LC_lang = b-persons.cor_lang.
    CREAT-LTR:
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
        CREATE LETTERS.
        ASSIGN LETTERS.LtrType      = PC_type
               LETTERS.LtrRef       = STRING(YEAR(TODAY),"9999") + "/" + STRING(NEXT-VALUE(LtrRefSeq),"999999999")
               LETTERS.LtrDate      = TODAY
               LETTERS.REC_TYPE     = B-POLCOM.REC_TYPE
               LETTERS.PRODUCT      = B-POLCOM.Product
               LETTERS.Policy_No    = B-POLCOM.Policy_No
               LETTERS.COR_LANG     = Lc_lang
               LETTERS.Pol_SerNo    = B-POLCOM.Pol_SerNo
               LETTERS.Details      = PC_DETAIL
               Letters.AgencyNo     = B-POLCOM.AgencyNo.
               Letters.Status_code  = (IF PL_PENDING THEN "W" ELSE "D").                                                                   
        PC_LtrRef =  PC_type + "/" + LETTERS.LtrRef. 
        RELEASE LETTERS.
    END.
RETURN "".
