DEF VAR LC_Covers   AS CHAR NO-UNDO.
DEF VAR LC_Bnf      AS CHAR NO-UNDO.
DEF VAR LD_BSI      AS DEC  NO-UNDO.
DEF VAR i           AS INT  NO-UNDO.
DEF VAR j           AS INT  NO-UNDO.

DEF TEMP-TABLE T_POLATM NO-UNDO LIKE POLATM.

for each grpmbr no-lock:
    ASSIGN LC_Covers = GRPMBR.BnfList.
    DO i = 1 TO NUM-ENTRIES(LC_Covers):
       ASSIGN LC_Bnf = ENTRY(i, LC_Covers)
              LD_BSI = DECIMAL(ENTRY(i, GRPMBR.BnfSIList)).
       FIND GBOPTION WHERE GBOPTION.GB_Minor = SUBSTR(LC_Bnf,1,2)
                       AND GBOPTION.GB_OptID = SUBSTR(LC_Bnf,3,2) NO-LOCK NO-ERROR.
       IF NOT AVAILABLE GBOPTION THEN DO:
          MESSAGE "Group Benefit:" STRING(LC_Bnf,"XX-XX") "Not Found!"
             VIEW-AS ALERT-BOX ERROR.
          NEXT.
       END.
       DO j = 1 TO NUM-ENTRIES(GBOPTION.CoverList):
          CREATE T_POLATM.
          ASSIGN T_POLATM.Pol_SerNo = GRPMBR.Grp_SerNo
                 T_POLATM.SMA_No    = GRPMBR.Grp_CertNo 
                 T_POLATM.Cover     = ENTRY(j, GBOPTION.CoverList)
                 T_POLATM.SI_Amt    = LD_BSI.
       END.
    END. 
END.
FOR EACH T_POLATM NO-LOCK,
    EACH COVERAGE OF T_POLATM NO-LOCK:
    DISPLAY T_POLATM.Pol_SerNo 
            T_POLATM.SMA_No
            T_POLATM.Cover
            COVERAGE.Eng_Desc FORMAT "X(50)"
            T_POLATM.SI_Amt
       WITH FRAME xxx DOWN STREAM-IO WIDTH 240.
END.
