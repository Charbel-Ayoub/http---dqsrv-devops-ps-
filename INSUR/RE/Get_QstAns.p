/**********************
 *   insur\re\Get_QstAns.p
 *
 ***********************/
&SCOPED-DEFINE ARABIC_YES              "äÜÚÜã"
&SCOPED-DEFINE ARABIC_NO               "ßÜáÇ"

    DEF INPUT  PARAMETER PI_SERNO     as INT  no-undo.
    DEF INPUT  PARAMETER PI_PIN       as INT  no-undo.
    DEF INPUT  PARAMETER PC_RCODE     as CHAR no-undo. 
    DEF INPUT  PARAMETER PC_OUTTYP    AS CHAR NO-UNDO.
    DEF INPUT  PARAMETER Pi_length    as INT  no-undo. 
    
    DEF SHARED TEMP-TABLE T-QSTANS LIKE UWQANSWER.
    DEF BUFFER BT-QSTANS  FOR T-QSTANS.
    DEF BUFFER B-UWQSTION FOR UWQSTION.
    DEF VAR LI_ss       AS INT                  NO-UNDO.
    DEF VAR LI_WORK     AS INT                  NO-UNDO.
    DEF VAR LC_WORK     AS CHAR                 NO-UNDO.
    DEF VAR LL_WORK     AS LOG                  NO-UNDO.
    DEF VAR LC_DOC      AS CHAR                 NO-UNDO.
    DEF VAR LC_LANG     AS CHAR                 NO-UNDO.
    DEF VAR LC_QST      AS CHAR                 NO-UNDO.
    DEF VAR LC_ANS      AS CHAR                 NO-UNDO.
    DEF VAR LL_NEXTLINE AS LOG                  NO-UNDO.
    def var lc_space    AS CHAR                 NO-UNDO.
    DEF VAR LC_QS       AS CHAR                 NO-UNDO.
    DEF VAR LI_QS       AS INT                  NO-UNDO.
    DEF VAR LL_QS       AS LOG                  NO-UNDO.
    DEF VAR LC_QSTABLE  AS CHAR                 NO-UNDO.
    DEF VAR LC_QSType   AS CHAR                 NO-UNDO.
    DEF VAR LC_BOLD     AS CHAR                 NO-UNDO.
    DEF VAR LC_UBOLD    AS CHAR                 NO-UNDO.
	DEF VAR LC_RCODE    AS CHAR				    NO-UNDO.
    {INCL\SYSVAR.I}
    {INCL\DQ-LOOKUP.I}
    LC_RCODE = ENTRY(1,PC_RCODE).

    FIND POLCOM WHERE POLCOM.POL_SERNO = PI_SERNO NO-LOCK NO-ERROR.
    IF NOT AVAILABLE POLCOM THEN RETURN "ERROR".
    
    FIND CODES WHERE CODES.TBL_NAME = "_UWREQ-LINK"
                 AND CODES.CODE = LC_RCODE + "-" + POLCOM.PRODUCT NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN RETURN "ERROR".

    ASSIGN LC_QSTABLE = TRIM(CODES.ENG_SHORT).
    FIND CODES WHERE CODES.TBL_NAME = "_UWREQ-QSTION"
                  AND CODES.CODE = LC_QSTABLE NO-LOCK NO-ERROR.
    IF NOT AVAILABLE CODES THEN RETURN "ERROR".
    ASSIGN LC_QSType  = TRIM(CODES.ENG_SHORT).
 
    FIND PERSONS WHERE PERSONS.PIN = PI_PIN NO-LOCK NO-ERROR.
    IF NOT AVAILABLE PERSONS THEN RETURN "ERROR".
    ASSIGN LC_LANG  = (IF NUM-ENTRIES(PC_RCODE) > 1 THEN ENTRY(2,PC_RCODE) ELSE PERSONS.Cor_Lang)
           lc_space = (IF LC_LANG = "2" THEN chr(254) else "").
    IF PC_OUTTYP = "HTM" THEN DO:
       ASSIGN LC_BOLD  = "<B>"
              LC_UBOLD = "</B>".
    END.
    FOR EACH T-QSTANS:
        DELETE T-QSTANS.
    END.
    
    FOR EACH CODES WHERE CODES.Tbl_Name = "_UWQST-" + LC_QSTABLE NO-LOCK,
        EACH UWQSTION WHERE UWQSTION.UR_CODE = LC_QSTYPE
                        AND UWQSTION.QS_CODE = CODES.CODE NO-LOCK
        BREAK BY CODES.Eng_Short
              BY UWQSTION.QS_CODE
              BY UWQSTION.QS_SCODE:
        

        FIND UWQANSWER WHERE UWQANSWER.POL_SERNO = PI_SERNO
                         AND UWQANSWER.PIN       = PI_PIN
                         AND UWQANSWER.UR_Code   = LC_RCODE
                         AND UWQANSWER.QS_CODE   = UWQSTION.QS_CODE NO-LOCK NO-ERROR.
                   
        IF NOT AVAILABLE UWQANSWER THEN DO:
           /*MESSAGE "NOT AVAILABLE UWQANSWER".*/
           NEXT.
        END.
        IF UWQSTION.QS_SCODE = "00" THEN DO:
           LL_NEXTLINE = TRUE.
           LC_DOC = TRIM(UWQANSWER.UW_ANSWER).
           IF UWQSTION.QS_TYPE <> "Grp" OR INDEX(UWQSTION.QS_LIST,"SAME-LINE") = 0 THEN DO:
              RUN CREAT_TEMP.
           END.
        END.
        ELSE DO:
           FIND B-UWQSTION WHERE B-UWQSTION.UR_CODE = LC_QSTYPE
                             AND B-UWQSTION.QS_CODE = UWQSTION.QS_CODE
                             AND B-UWQSTION.QS_SCODE = "00" NO-LOCK NO-ERROR.
           IF NOT AVAILABLE B-UWQSTION THEN DO:
              NEXT.
           END.
           IF B-UWQSTION.QS_TYPE = "Grp" OR 
              (UWQANSWER.UW_ANSWER <> "" AND UWQANSWER.UW_ANSWER <> B-UWQSTION.QS_ANSWER) THEN DO:
              LL_WORK = (INDEX(UWQSTION.QS_LIST,"SAME-LINE") > 0 OR INDEX(B-UWQSTION.QS_LIST,"SAME-LINE") > 0).
              LL_NEXTLINE = (NOT LL_WORK).
              LC_DOC = TRIM(DQ-LOOKUP (UWQSTION.QS_SCODE,UWQANSWER.UW_detail, "", "@|")).
              RUN CREAT_TEMP.
           END.
        END.
    END.
    IF Pi_length <> 0 THEN DO:
       FOR EACH T-QSTANS:
            IF LENGTH(T-QSTANS.UW_detail) <= Pi_length THEN NEXT.
            IF NUM-ENTRIES(T-QSTANS.QS_CODE,"-") > 2 THEN NEXT.
            ASSIGN LC_QS = REPLACE(T-QSTANS.UW_DETAIL,CHR(13),"")
                   LC_QS = REPLACE(LC_QS,CHR(10),"")
                   LL_QS = TRUE
                   LI_ss = 1.
            REPEAT: 
                ASSIGN LC_WORK = ""
                       LI_QS = 0.
                DO LI_WORK = 1 TO NUM-ENTRIES(LC_QS," "):
                   IF LENGTH(LC_WORK + " " + ENTRY(LI_WORK,LC_QS," ")) > Pi_length THEN DO:
                      LEAVE.
                   END.
                   ASSIGN LC_WORK = LC_WORK + " " + ENTRY(LI_WORK,LC_QS," ")
                          LI_QS = LI_WORK.
                END.
                DO LI_WORK = 1 TO LI_QS:
                   ASSIGN ENTRY(1,LC_QS," ") = ""
                          LC_QS = TRIM(LC_QS).
                END.
                IF LL_QS THEN DO:
                   ASSIGN T-QSTANS.UW_detail = LC_WORK + LC_SPACE
                          LL_QS = FALSE.
                END.
                ELSE DO:
                    CREATE BT-QSTANS.
                    BUFFER-COPY T-QSTANS TO BT-QSTANS ASSIGN BT-QSTANS.QS_CODE   = T-QSTANS.QS_CODE + "-" + STRING(LI_ss,"999")
                                                             BT-QSTANS.UW_ANSWER = ""
                                                             BT-QSTANS.UW_detail = LC_WORK + LC_SPACE.
                    LI_ss = LI_ss + 1.
                END.
                IF TRIM(LC_QS) = "" THEN LEAVE.
            END.
       END.
    END.
    RETURN "".

PROCEDURE CREAT_TEMP:
   IF NOT LL_NEXTLINE THEN DO:
      FIND LAST T-QSTANS WHERE T-QSTANS.POL_SERNO = PI_SERNO
                           AND T-QSTANS.PIN       = PI_PIN
                           AND T-QSTANS.UR_Code   = LC_RCODE
                           AND T-QSTANS.QS_CODE   BEGINS CODES.Eng_Short + "-" 
                           AND T-QSTANS.QS_CODE   < CODES.Eng_Short + "-ZZ" NO-LOCK NO-ERROR.
   END.
   IF LL_NEXTLINE OR NOT AVAILABLE T-QSTANS THEN DO:
      IF UWQSTION.QS_SCODE = "00" OR NOT LL_NEXTLINE THEN DO:
         CREATE T-QSTANS.
         ASSIGN T-QSTANS.POL_SERNO = PI_SERNO
                T-QSTANS.PIN       = PI_PIN
                T-QSTANS.UR_Code   = LC_RCODE
                T-QSTANS.QS_CODE   = CODES.Eng_Short + "-" + "ZZ".
      END.
      CREATE T-QSTANS.
      ASSIGN T-QSTANS.POL_SERNO = PI_SERNO
             T-QSTANS.PIN       = PI_PIN
             T-QSTANS.UR_Code   = LC_RCODE
             T-QSTANS.QS_CODE   = CODES.Eng_Short + "-" + UWQSTION.QS_SCODE.
      IF UWQSTION.QS_SCODE = "00" OR NOT LL_NEXTLINE THEN DO:
         IF PC_OUTTYP = "RB" AND LC_LANG = "2" THEN
            ASSIGN T-QSTANS.UW_ANSWER = "-" + lc_space + " " + string(int(CODES.Eng_Short),">9") + lc_space.
         ELSE
            ASSIGN T-QSTANS.UW_ANSWER = lc_space + string(int(CODES.Eng_Short),">9") + " " + (IF LC_LANG = "2" THEN "-" ELSE "-")  + lc_space.
      END.
      ELSE ASSIGN T-QSTANS.UW_ANSWER = lc_space + "     "  + (IF LC_LANG = "2" THEN "-" ELSE "-") + lc_space.
   END.
   ASSIGN LC_QST = (IF LC_LANG = "2" THEN UWQSTION.QS_ADESC ELSE UWQSTION.QS_DESC)
          LC_WORK = DQ-LOOKUP ((IF LC_LANG = "2" THEN "ARB_LABEL" ELSE "LAT_LABEL"),UWQSTION.QS_LIST, "-1", "=;").
   IF LC_WORK <> "-1" THEN LC_QST = LC_WORK.

   ASSIGN LC_ANS = "".
   IF LC_DOC <> "" THEN DO:
      IF UWQSTION.QS_Type = "Log" THEN DO:
         LL_WORK = (LC_DOC = "yes" OR LC_DOC = "TRUE").
         LC_WORK = (IF LC_LANG = "2" THEN (IF LL_WORK THEN {&ARABIC_YES} ELSE {&ARABIC_NO})
                                     ELSE LC_DOC).
         LC_ANS = " [" + LC_BOLD + LC_WORK + LC_UBOLD + "]" + lc_space.
      END.
      ELSE DO:
         LC_WORK = LC_DOC.
         IF LC_LANG = "2" AND UWQSTION.QS_Type = "Dat" AND NUM-ENTRIES(LC_DOC,"/") > 2 then do:
            LC_WORK = ENTRY(3,LC_DOC,"/") + "/" + ENTRY(2,LC_DOC,"/") + "/" + ENTRY(1,LC_DOC,"/").
         END.
         LC_ANS = " : " + LC_BOLD + LC_WORK + LC_UBOLD + lc_space. 
         LC_WORK = DQ-LOOKUP ((IF LC_LANG = "2" THEN "ARB_AFTER" ELSE "LAT_AFTER"),UWQSTION.QS_LIST, "-1", "=;").
         IF LC_WORK <> "-1" THEN LC_ANS = LC_ANS + " " + TRIM(LC_WORK).
      END.
   END.
   ASSIGN T-QSTANS.UW_detail = T-QSTANS.UW_detail + 
                               (IF T-QSTANS.UW_detail <> "" THEN "    " ELSE "") + 
                               LC_QST + LC_ANS.
END.    
