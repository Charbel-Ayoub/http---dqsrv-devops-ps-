/*   File: acc\gl\CtlCheck.p
  Purpose: Check Control Accounts Integrity
    Notes: CODES Record Structure
           CODES.Eng_Full  = Control Account Description
           CODES.Repl_With = Type of G/L Accounts: CY  Foreign C/y
                                                   LC  Local C/y
                                                   PRD By Branch Code
           CODES.Eng_Short = G/L Acc# in case CODES.Repl_Code = "CY" or "LC"
           CODES.Frn_Short = "TPA" means w/Third-Party A/c "" w/o TPA
           CODES.Frn_Full  = CSL of Couples (Branch, G/L) 
*/

{incl\sysvar.i}

DEF VAR LC_Type         AS CHAR NO-UNDO.
DEF VAR LC_GLNO         AS CHAR NO-UNDO.
DEF VAR LI_GLNO         AS INT  NO-UNDO.
DEF VAR LC_Work         AS CHAR NO-UNDO.
DEF VAR LC_Chapter      AS CHAR NO-UNDO.
DEF VAR LC_ChDesc       AS CHAR NO-UNDO.
DEF VAR LC_Branch       AS CHAR NO-UNDO.
DEF VAR LC_FileName     AS CHAR NO-UNDO.
DEF VAR LI_Work         AS INT  NO-UNDO.
DEF VAR i               AS INT  NO-UNDO.
DEF VAR LI_Error        AS INT  NO-UNDO.

DEF STREAM R-STREAM.
ASSIGN LC_FileName = GC_Dir + "CtrlGLAc.PRN".
OUTPUT STREAM R-STREAM TO VALUE(LC_FileName) NO-ECHO PAGED PAGE-SIZE 66.
/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        SKIP
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      AT 115
          TODAY                            FORMAT "99/99/9999"     SKIP(1)
        "CHECKING CONTROL ACCOUNTS INTEGRITY"      AT 40
        "-----------------------------------"      AT 40
          "Page:"                      AT 115
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
        "C a t e g o r y           D  e  s  c  r  i  p  t  i  o  n          General Ledger Account    -   R e m a r k s" AT 1
        "------------------------- ---------------------------------------- -----------------------------------------------------------------" AT 1 SKIP
        LC_Chapter       FORMAT "X(25)"  AT 1
        LC_ChDesc        FORMAT "X(40)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH 132
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* VIEW STREAM R-STREAM FRAME REP-Header. */

FOR EACH TABLES WHERE TABLES.Tbl_Name BEGINS "_GL" NO-LOCK,
    EACH CODES  WHERE CODES.Tbl_Name = TABLES.Tbl_Name NO-LOCK
    BREAK BY TABLES.Tbl_Name:
    IF FIRST-OF(TABLES.Tbl_Name) THEN DO:
       ASSIGN LC_Chapter = CAPS(SUBSTR(CODES.Tbl_Name,5))
              LC_ChDesc  = CAPS(TABLES.Tbl_Desc)
              LC_Work    = "".
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.
    END.
    
    CASE CODES.Repl_With:
         WHEN "LC" THEN DO:
              ASSIGN LC_GLNO = CODES.Eng_Short.
              FIND CHART WHERE CHART.GL_NO = LC_GLNO NO-LOCK NO-ERROR.
              IF NOT AVAILABLE CHART THEN DO:
                 ASSIGN LI_Error = LI_Error + 1
                        LC_Work = STRING(LC_GLNO, "99-999-99.9") + " - Not Found in Chart of a/c.".
                 DISPLAY STREAM R-STREAM
                         CODES.Code      AT 5 FORMAT "X(21)" WHEN GL_Develop
                         CODES.Eng_Full       FORMAT "X(40)"
                         LC_Work              FORMAT "X(65)"
                    WITH FRAME DET-FRAME DOWN NO-BOX NO-LABELS WIDTH 132 STREAM-IO.
              END.
              LC_Work = STRING(LC_GLNO, "99-999-99.9") + " " + CHART.GL_Desc.
              DISPLAY STREAM R-STREAM
                      CODES.Code      AT 5 FORMAT "X(21)" WHEN GL_Develop
                      CODES.Eng_Full       FORMAT "X(40)"
                      LC_Work              FORMAT "X(65)"
                    WITH FRAME DET-FRAME DOWN NO-BOX NO-LABELS 
                         WIDTH 132 USE-TEXT STREAM-IO.
              ASSIGN LC_Work = "".
              IF NOT CHART.GL_Detail THEN
                 LC_Work = LC_Work + "- " + "NOT a Detail a/c".
              IF CHART.Cur_Code <> "01" THEN
                 LC_Work = LC_Work + "- " + "C/Y Must be Local C/Y".
              IF LC_Work <> "" THEN DO:
                 LI_Error = LI_Error + 1.
                 DISPLAY STREAM R-STREAM
                         LC_Work      AT 70 FORMAT "X(60)"
                 WITH FRAME ERR-FRAME DOWN NO-BOX NO-LABELS 
                      WIDTH 132 USE-TEXT STREAM-IO.
              END.
          END.
         WHEN "CY" THEN DO:
              ASSIGN LC_GLNO = CODES.Eng_Short.
              FIND CHART WHERE CHART.GL_NO = LC_GLNO NO-LOCK NO-ERROR.
              IF NOT AVAILABLE CHART THEN DO:
                 ASSIGN LI_Error = LI_Error + 1
                        LC_Work = STRING(LC_GLNO, "99-999-99.9") + " - Not Found in Chart of a/c.".
                 DISPLAY STREAM R-STREAM
                         CODES.Code      AT 5 FORMAT "X(21)" WHEN GL_Develop
                         CODES.Eng_Full       FORMAT "X(40)"
                         LC_Work              FORMAT "X(65)"
                    WITH FRAME DET-FRAME DOWN NO-BOX NO-LABELS 
                         WIDTH 132 USE-TEXT STREAM-IO.
              END.
              LC_Work = STRING(LC_GLNO, "99-999-99.9") + " " + CHART.GL_Desc.
              DISPLAY STREAM R-STREAM
                      CODES.Code      AT 5 FORMAT "X(21)" WHEN GL_Develop
                      CODES.Eng_Full       FORMAT "X(40)"
                      LC_Work              FORMAT "X(65)"
                    WITH FRAME DET-FRAME DOWN NO-BOX NO-LABELS 
                         WIDTH 132 USE-TEXT STREAM-IO.
              ASSIGN LC_Work = "".
              IF CODES.Frn_Short = "TPA" THEN DO:
                 IF NOT CHART.GL_Grp_3rdP THEN
                    LC_Work = "- Must be a Group of 3rd-Party a/c".
              END.
              ELSE DO:
                 IF NOT CHART.GL_Grp_Detail THEN
                    LC_Work = "- Must be a Group of Detail a/c with C/y".
              END.
              IF LC_Work <> "" THEN DO:
                 LI_Error = LI_Error + 1.
                 DISPLAY STREAM R-STREAM
                         LC_Work      AT 70 FORMAT "X(60)"
                 WITH FRAME ERR-FRAME DOWN NO-BOX NO-LABELS 
                      WIDTH 132 USE-TEXT STREAM-IO.
              END.
          END.
         WHEN "PRD" THEN DO:
              ASSIGN LC_Work = "- By Branch:".
              DISPLAY STREAM R-STREAM
                      CODES.Code      AT 5 FORMAT "X(21)" WHEN GL_Develop
                      CODES.Eng_Full       FORMAT "X(40)"
                      LC_Work              FORMAT "X(65)"
                 WITH FRAME DET-FRAME DOWN NO-BOX NO-LABELS 
                      WIDTH 132 USE-TEXT STREAM-IO.
              ASSIGN LI_Work = NUM-ENTRIES(CODES.Frn_Full).
              IF LI_Work = 0 THEN DO:
                 ASSIGN LI_Error = LI_Error + 1
                        LC_Work = "- No Accounts are Defined!".
                 DISPLAY STREAM R-STREAM
                         LC_Work      AT 70 FORMAT "X(60)"
                 WITH FRAME ERR-FRAME DOWN NO-BOX NO-LABELS 
                      WIDTH 132 USE-TEXT STREAM-IO.
                 NEXT.
              END.
              DO i = 1 TO LI_Work BY 2:
                 ASSIGN LC_Branch = ENTRY(i, CODES.Frn_Full)
                        LC_GLNO   = ENTRY(i + 1, CODES.Frn_Full) + "00".
                 FIND BRANCH WHERE BRANCH.Br_Code = LC_Branch NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE BRANCH THEN DO:
                    ASSIGN LI_Error = LI_Error + 1
                           LC_Work = "- Branch:" + LC_Branch + " Not Found!".
                    DISPLAY STREAM R-STREAM
                            LC_Work      AT 70 FORMAT "X(60)"
                       WITH FRAME ERR-FRAME DOWN NO-BOX NO-LABELS 
                            WIDTH 132 USE-TEXT STREAM-IO.
                    NEXT.
                 END.
                 ASSIGN LI_GLNO = INTEGER(LC_GLNO).
                 RUN lib\CkGld.p (INPUT-OUTPUT LI_GLNO).
                 ASSIGN LC_GLNO = STRING(LI_GLNO,"99999999").
                 FIND CHART WHERE CHART.GL_NO = LC_GLNO NO-LOCK NO-ERROR.
                 IF NOT AVAILABLE CHART THEN DO:
                    ASSIGN LI_Error = LI_Error + 1
                           LC_Work = STRING(LC_GLNO, "99-999-99.9") + " - Not Found in Chart of a/c.".
                    DISPLAY STREAM R-STREAM
                            LC_Branch     AT 30  FORMAT "X(1)"
                            BRANCH.Eng_Desc      FORMAT "X(37)"
                            LC_Work              FORMAT "X(60)"
                       WITH FRAME BRANCH-FRAME DOWN NO-BOX NO-LABELS 
                            WIDTH 132 USE-TEXT STREAM-IO.
                    DOWN STREAM R-STREAM 1 WITH FRAME BRANCH-FRAME.
                    NEXT.
                 END.
                 LC_Work = STRING(LC_GLNO, "99-999-99.9") + " " + CHART.GL_Desc.
                 IF NOT CHART.GL_Grp_RCenter THEN DO:
                    ASSIGN LI_Error = LI_Error + 1
                           LC_Work  = LC_Work + " - Not Group(Cost/Rev)".
                 END.
                 DISPLAY STREAM R-STREAM 
                         LC_Branch     AT 30  FORMAT "X(1)"
                         BRANCH.Eng_Desc      FORMAT "X(37)"
                         LC_Work              FORMAT "X(60)"
                    WITH FRAME BRANCH-FRAME DOWN NO-BOX NO-LABELS 
                         WIDTH 132 USE-TEXT STREAM-IO.
                 DOWN STREAM R-STREAM 1 WITH FRAME BRANCH-FRAME.
              END.
          END.
    END.
END.

/*  PAYABLE / RECEIVABLE INVOICES:
    Notes: CODES Record Structure
           CODES.Code      = Reference
           CODES.Eng_Full  = Invoice Reference Description
           CODES.Repl_With = "yes" if Fixed "no" if Not
           CODES.Eng_Short = Default G/L
           CODES.Frn_Short = Begins G/L
*/
DO i = 1 TO 2:
  IF i = 1 THEN
     ASSIGN LC_Chapter = "PAYABLE"
            LC_ChDesc  = CAPS("Payable Invoices")
            LC_Type    = "_INV-REFER-P".
  ELSE
     ASSIGN LC_Chapter = "RECEIVABLE"
            LC_ChDesc  = CAPS("Receivable Invoices")
            LC_Type    = "_INV-REFER-R".

  PAGE STREAM R-STREAM.
  VIEW STREAM R-STREAM FRAME REP-Header.
   
  FOR EACH CODES  WHERE CODES.Tbl_Name = LC_Type NO-LOCK:
    IF CODES.Frn_Short = "" THEN DO:
       ASSIGN LC_GLNO = CODES.Eng_Short
              LC_Work = (IF CODES.Repl_With = "yes" THEN "F I X E D  G/L: " ELSE "NOT FIXED  G/L: ") +
                        STRING(LC_GLNO,"99-999-99.9").
       IF LC_GLNO <> "" THEN DO:
          FIND CHART WHERE CHART.GL_NO = LC_GLNO NO-LOCK NO-ERROR.
          IF NOT AVAILABLE CHART THEN
             ASSIGN LI_Error = LI_Error + 1
                       LC_Work = LC_Work + " - Not Found!".
          ELSE DO:
             LC_Work = LC_Work + " " + CHART.GL_Desc.
             IF NOT CHART.GL_Detail THEN 
                ASSIGN LI_Error = LI_Error + 1
                       LC_Work = LC_Work + " - Must be a Detail A/c!".
          END.
       END.
       LC_Work = "- USER WILL DEFINE G/L NO.".
    END.
    ELSE DO:
       IF CAN-FIND(FIRST CHART WHERE CHART.GL_NO BEGINS CODES.Frn_Short NO-LOCK) THEN DO:
          ASSIGN LC_GLNO = CODES.Frn_Short + FILL("0", (7 - LENGTH(TRIM(CODES.Frn_Short)))).
                 LI_GLNO = INTEGER(LC_GLNO).
          RUN lib\CkGld.p (INPUT-OUTPUT LI_GLNO).
          ASSIGN LC_GLNO = STRING(LI_GLNO,"99999999").
          FIND CHART WHERE CHART.GL_NO = LC_GLNO NO-LOCK NO-ERROR.
          IF NOT AVAILABLE CHART THEN DO:
             ASSIGN LI_Error = LI_Error + 1
                    LC_Work = "- CHILDREN OF G/L: " + STRING(LC_GLNO,"99-999-99.9") + " Not Found!".
          END.
          ELSE DO:
             LC_Work = "- CHILDREN OF G/L: " + STRING(LC_GLNO,"99-999-99.9") + " " + GL_Desc.
             IF NOT CAN-FIND(FIRST CHART WHERE CHART.GL_Parent = LC_GLNO 
                                           AND CHART.GL_Detail NO-LOCK) THEN 
                ASSIGN LI_Error = LI_Error + 1
                       LC_Work = LC_Work + " (NONE WAS FOUND!)".
          END.
       END.
       ELSE DO:
          ASSIGN LI_Error = LI_Error + 1
                 LC_Work = "- ERROR - NO G/L FOUND BEGINNING WITH: " + CODES.Frn_Short.
       END.
    END.
    DISPLAY STREAM R-STREAM
            CODES.Code      AT 5 FORMAT "X(21)" 
            CODES.Eng_Full       FORMAT "X(40)"
            LC_Work              FORMAT "X(65)"
       WITH FRAME INV-FRAME DOWN NO-BOX NO-LABELS WIDTH 132 STREAM-IO.
    DOWN STREAM R-STREAM 1 WITH FRAME INV-FRAME.
 END.
END.

IF LI_Error = 0 THEN
   LC_Work = "RESULT: EVERYTHING IS OK - NO ERROR FOUND.".
ELSE
   LC_Work = "RESULT: " + TRIM(STRING(LI_Error,">>>,>>9")) +
             " Error(s) Found - CORRECT BEFORE USING IMS.2".
DISPLAY STREAM R-STREAM
        SKIP(1)
        LC_Work         AT 5 FORMAT "X(90)"
   WITH FRAME ERROR-FRAME DOWN NO-BOX NO-LABELS WIDTH 132 STREAM-IO.
DOWN STREAM R-STREAM 1 WITH FRAME ERROR-FRAME.
OUTPUT STREAM R-STREAM CLOSE.
RUN SysLog IN DQ-LIB1 ("GL-INTEGRITY CHECK - " + LC_Work).
MESSAGE LC_Work
   VIEW-AS ALERT-BOX INFORMATION.
RUN util\ViewFilD.w (LC_FileName).
