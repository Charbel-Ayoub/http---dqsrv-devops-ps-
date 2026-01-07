/* Program: acc\gl\R-AcDoc.p
   Purpose: Generate Accounting Document
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "ACCDOC"
&SCOPED-DEFINE REP_DESC         "Accounting Document"
&SCOPED-DEFINE REP_TABLE        GLDOCHDR
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE    
&SCOPED-DEFINE REP_SCOPE        R
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       105
&SCOPED-DEFINE PAGE_LENGTH      40
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "acc\reports\"
&SCOPED-DEFINE PROG_NAME        "P-ACDOC.P"
&SCOPED-DEFINE REP_TEMP         "ACDOC.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes    COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ELSE
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID    AS RECID NO-UNDO.
 &ELSE
  DEF INPUT  PARAMETER P_RECID    AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/

DEF VAR REP-MSG1        AS CHAR                     NO-UNDO.
DEF VAR REP-MSG2        AS CHAR                     NO-UNDO.
DEF VAR LC_UserDir      AS CHAR                     NO-UNDO.
DEF VAR LC_RepName      AS CHAR                     NO-UNDO.
DEF VAR LC_RepDate      AS CHAR FORMAT "X(10)" LABEL "Date" NO-UNDO.
DEF VAR LC_RepTime      AS CHAR FORMAT "X(5)"  LABEL "Time" NO-UNDO.
DEF VAR LC_Fill         AS CHAR                     NO-UNDO.
DEF VAR P_Filename      AS CHAR  NO-UNDO.
DEF VAR LI_Page         AS INT   NO-UNDO.
DEF VAR LI_Work         AS INT   NO-UNDO.

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 100)
       LI_Page     = 1.

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR LC_NewCntr      AS CHAR                     NO-UNDO.

DEF VAR LC_PINAcc       AS CHAR                     NO-UNDO.
DEF VAR LC_FullName     AS CHAR                     NO-UNDO.
DEF VAR LC_LocalCY      AS CHAR                     NO-UNDO.
DEF VAR LC_LocalCYDB    AS CHAR                     NO-UNDO.
DEF VAR LC_LocalCYCR    AS CHAR                     NO-UNDO.
DEF VAR LC_OCY          AS CHAR                     NO-UNDO.
DEF VAR LC_FCY          AS CHAR                     NO-UNDO.
DEF VAR LC_DEBIT        AS CHAR                     NO-UNDO.
DEF VAR LC_CREDIT       AS CHAR                     NO-UNDO.
DEF VAR LC_CurCValues   AS CHAR                     NO-UNDO.
DEF VAR LC_OCurValue    AS CHAR                     NO-UNDO.
DEF VAR LC_FCurValue    AS CHAR                     NO-UNDO.
DEF VAR LC_DocDesc1     AS CHAR                     NO-UNDO.
DEF VAR LC_DocDesc2     AS CHAR                     NO-UNDO.
DEF VAR LC_DocDesc3     AS CHAR                     NO-UNDO.
DEF VAR LC_LineDesc     AS CHAR                     NO-UNDO.
DEF VAR i               AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.

/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR NO-UNDO.

FIND GLDOCHDR WHERE RECID(GLDOCHDR) = P_RECID NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN DO:
   MESSAGE "Could not Find Accounting Document!"
      VIEW-AS ALERT-BOX ERROR
          IN WINDOW REPORT-WIN.
   RETURN "ERROR".
END.
FIND GLDOCSRC OF GLDOCHDR NO-LOCK NO-ERROR.
IF NOT AVAILABLE GLDOCHDR THEN RETURN "ERROR".

RUN lib\GetCYdes.p ("01", no, OUTPUT LC_LocalCY).
   ASSIGN LC_LocalCY   = ENTRY(2, LC_LocalCY)
          LC_LocalCYDB = LC_LocalCY
          LC_LocalCYCR = LC_LocalCY.
   
ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY
       LI_Nbr     = 0
       LC_Work    = TRIM(GLDOCHDR.Doc_Desc)
       LC_WORK    = REPLACE(LC_Work, CHR(13), " ")
       LC_WORK    = REPLACE(LC_Work, CHR(10), " ").
IF LENGTH(LC_Work) > 70 THEN DO:
   ASSIGN i = 70.
   DO WHILE SUBSTR(LC_Work,i,1) <> "":
      ASSIGN i = i - 1.
   END.
   ASSIGN LC_DocDesc1 = SUBSTR(LC_Work,1,i)
          LC_Work     = SUBSTR(LC_Work,i + 1).
   IF LENGTH(LC_Work) > 70 THEN DO:
      ASSIGN i = 70.
      DO WHILE SUBSTR(LC_Work,i,1) <> "":
         ASSIGN i = i - 1.
      END.
      ASSIGN LC_DocDesc2 = SUBSTR(LC_Work,1,i)
             LC_DocDesc3 = SUBSTR(LC_Work,i + 1).
   END.
   ELSE DO:
      ASSIGN LC_DocDesc2 = LC_Work.
   END.
END.
ELSE DO:
   ASSIGN LC_DocDesc1 = LC_Work.
END.

OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      AT 85
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "ACCOUNTING DOCUMENT NO:"      AT 30
          GLDOCHDR.Fiscal_Year FORMAT "9999" "/"
          GLDOCHDR.Station_No  FORMAT "9999"  "-" 
          GLDOCHDR.Doc_No      FORMAT "9999999"
        "---------------------------------------------"          
                                       AT 30
          "Page:"                      AT 85
          LI_Page                      FORMAT ">>9"  SKIP(1)
        "Dated:"                       AT  7 
          GLDOCHDR.Doc_Date            FORMAT "99/99/9999"
          "Reference:"                 AT 30
          GLDOCHDR.Link_Type                     FORMAT "X(4)"
          GLDOCHDR.Link_Refer                    FORMAT "X(20)"
          "Created by:"                AT 79
          GLDOCHDR.User_No             FORMAT ">>>>>9" SKIP(1)
        "Source:"                      AT  6
          GLDOCHDR.Doc_Source                   FORMAT "XX"
          GLDOCSRC.Eng_Name            AT 21    FORMAT "X(40)"     SKIP
        "Description:"                 AT  1
          LC_DocDesc1                           FORMAT "X(70)"
          "["                          AT 87
          GLDOCHDR.Balanced            FORMAT "X/"
          "] BALANCED"                                             SKIP
          LC_DocDesc2                  AT 14    FORMAT "X(70)"
          "["                          AT 87
          GLDOCHDR.Posted              FORMAT "X/"
          "] POSTED"                                               SKIP
          LC_DocDesc3                  AT 14    FORMAT "X(70)"
          "["                          AT 87
          GLDOCHDR.Reversed            FORMAT "X/"
          "] REVERSED"                                             SKIP
        "----------------------------------------------------" AT 49
        "----------------------------------------------- TOTALS:"
                                       AT  1
          LC_LocalCY                             FORMAT "X(4)"
          GLDOCHDR.LC_Debit                      FORMAT ">>>,>>>,>>>,>>9.99<"
          GLDOCHDR.LC_Credit                     FORMAT ">>>,>>>,>>>,>>9.99<"
        "   L    I    B    E    L    L    E"
                                       AT  1                       
        "------------ ---------------------------------------"
                                       AT 49                       SKIP
        "No Account No. Account Description                      C/Y     D E B I T /"
                                       AT  1
          LC_LocalCYDB                           FORMAT "X(4)"
          "C R E D I T /"              AT 83
          LC_LocalCYCR                           FORMAT "X(4)"
        "-- ----------- ---------------------------------------- ---- ------------------- -------------------"
                                       AT  1                       SKIP
   WITH FRAME REP-Header COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   

   FORM 
        GC_CoName                      AT  1    FORMAT "X(40)"
          "Date:"                      AT 85
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "ACCOUNTING DOCUMENT NO:"      AT 30
          GLDOCHDR.Fiscal_Year FORMAT "9999" "/"
          GLDOCHDR.Station_No  FORMAT "9999"  "-" 
          GLDOCHDR.Doc_No      FORMAT "9999999"
          "Page:"                      AT 85
          LI_Page FORMAT ">>9" SKIP
        "----------------------------------------------------" AT 49
        "----------------------------------------------- TOTALS:"
                                       AT  1
          LC_LocalCY                             FORMAT "X(4)"
          GLDOCHDR.LC_Debit                      FORMAT ">>>,>>>,>>>,>>9.99<"
          GLDOCHDR.LC_Credit                     FORMAT ">>>,>>>,>>>,>>9.99<"
        "   L    I    B    E    L    L    E"
                                       AT  1                       
        "------------ ---------------------------------------"
                                       AT 49                       SKIP
        "No Account No. Account Description                      C/Y     D E B I T /"
                                       AT  1
          LC_LocalCYDB                           FORMAT "X(4)"
          "C R E D I T /"              AT 83
          LC_LocalCYCR                           FORMAT "X(4)"
        "-- ----------- ---------------------------------------- ---- ------------------- -------------------"
                                       AT  1                       SKIP
   WITH FRAME REP-Header1 COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM 
        LC_FILL                  AT  1  FORMAT "X(100)" SKIP
        "#Details: "             AT  1
        LI_Nbr                          FORMAT ">>9"
        "Printed by:"            AT 83
        LI_User                  TO 100 FORMAT ">>>>>9"
   WITH FRAME REP-Footer COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        GLDOCDET.Doc_Seq     FORMAT ">9"           AT  1
        LC_LineDesc          FORMAT "X(50)"
   WITH FRAME REP-Detail-LIB DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        " "                  AT  1
        LC_LineDesc          FORMAT "X(50)"
   WITH FRAME REP-SubDetail-LIB DOWN WIDTH {&PAGE_WIDTH}
        NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        GLDOCDET.GL_No       FORMAT "99-999-99.9"  AT  4
        CHART.GL_Desc        FORMAT "X(40)"
        LC_FCY               FORMAT "X(4)"
        LC_Debit             FORMAT "X(19)"
        LC_Credit            FORMAT "X(19)"
   WITH FRAME REP-Detail-GL  DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_PINAcc            FORMAT "X(11)"        AT  4
        LC_FullName          FORMAT "X(45)"
   WITH FRAME REP-Detail-PIN DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   FORM
        LC_CurCValues        FORMAT "X(60)"        AT  4
   WITH FRAME REP-Detail-CUR DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        "CC:"                                      AT 4
        GLDOCDET.CC_Amount   FORMAT ">>>,>>>,>>>,>>9.99< DR"
   WITH FRAME REP-Detail-DEV DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/
   DISPLAY STREAM R-STREAM
           GC_CoName
           LC_RepDate
           GLDOCHDR.Fiscal_Year
           GLDOCHDR.Station_No
           GLDOCHDR.Doc_No
           LI_Page
           GLDOCHDR.Doc_Date
           GLDOCHDR.Link_Type
           GLDOCHDR.Link_Refer
           GLDOCHDR.User_No
           GLDOCHDR.Doc_Source
           GLDOCSRC.Eng_Name
           LC_DocDesc1      
           GLDOCHDR.Balanced
           LC_DocDesc2      
           GLDOCHDR.Posted
           LC_DocDesc3
           GLDOCHDR.Reversed
           LC_LocalCY
           GLDOCHDR.LC_Debit
           GLDOCHDR.LC_Credit
           LC_LocalCYDB
           LC_LocalCYCR
      WITH FRAME REP-Header.

FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                    AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                    AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK,
    EACH CHART    WHERE CHART.GL_NO = GLDOCDET.GL_NO NO-LOCK:
    
    RUN lib\GetCYdes.p (GLDOCDET.Cur_Code, no, OUTPUT LC_FCY).
        ASSIGN LC_FCY = ENTRY(2, LC_FCY).

    IF GLDOCDET.LC_Amount < 0 THEN
       ASSIGN LC_DEBIT  = String(- GLDOCDET.LC_Amount, ">>>,>>>,>>>,>>9.99<")
              LC_CREDIT = "".
    ELSE
       ASSIGN LC_DEBIT  = ""
              LC_CREDIT = String(GLDOCDET.LC_Amount, ">>>,>>>,>>>,>>9.99<").

    ASSIGN REP-MSG1 = ""
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9")).
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    IF LINE-COUNTER(R-STREAM) > ({&PAGE_LENGTH} - 7) THEN DO:
       PAGE STREAM R-STREAM.
       LI_Page = LI_Page + 1.
       DISPLAY STREAM R-STREAM
               GC_CoName
               LC_RepDate
               GLDOCHDR.Fiscal_Year 
               GLDOCHDR.Station_No
               GLDOCHDR.Doc_No
               LI_Page
               LC_LocalCY
               GLDOCHDR.LC_Debit
               GLDOCHDR.LC_Credit
               LC_LocalCYDB
               LC_LocalCYCR
         WITH FRAME REP-Header1.
    END.

    LC_Work = GLDOCDET.Doc_Libelle.
    
    RUN lib\WrapStr.p (50, 0, INPUT-OUTPUT LC_Work).
    LC_Work     = REPLACE(LC_Work,CHR(13),"").
    DO li_work = 1 TO NUM-ENTRIES(LC_Work,CHR(10)):
       LC_linedesc = ENTRY(li_work,LC_work,CHR(10)).
       IF li_work = 1 THEN DO:
           DISPLAY STREAM R-STREAM
               GLDOCDET.Doc_Seq
               LC_LineDesc
               WITH FRAME REP-Detail-LIB.
           DOWN STREAM R-STREAM  WITH FRAME REP-Detail-LIB.
       END.
       ELSE DO:
           DISPLAY STREAM R-STREAM
               "  "
               LC_LineDesc
               WITH FRAME REP-Detail-LIB.
           DOWN STREAM R-STREAM  WITH FRAME REP-SubDetail-LIB.
       END.
    END.
   
    DISPLAY STREAM R-STREAM
            GLDOCDET.GL_No
            CHART.GL_Desc
            LC_FCY 
            LC_DEBIT
            LC_CREDIT
       WITH FRAME REP-Detail-GL.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail-GL.

    IF GLDOCDET.PIN > 0 THEN DO:
       ASSIGN LC_PINAcc = STRING(GLDOCDET.PIN, ">>>>>>>9") + "-" + STRING(GLDOCDET.PIN_Seq,"99").
       RUN lib\GetPName.p (GLDOCDET.PIN, no, OUTPUT LC_FullName).
       DISPLAY STREAM R-STREAM
               LC_PINAcc
               LC_FullName
          WITH FRAME REP-Detail-PIN.
       DOWN STREAM R-STREAM  WITH FRAME REP-Detail-PIN.
    END.

    IF GLDOCDET.Org_Cur  <> "01" OR
       GLDOCDET.Cur_Code <> "01" OR
       GL_Develop THEN DO:
       RUN lib\GetCYdes.p (GLDOCDET.Org_Cur,  no, OUTPUT LC_OCY).
           ASSIGN LC_OCY = ENTRY(2, LC_OCY).
       ASSIGN LC_OCurValue  = (IF GLDOCDET.Org_Cur = "01" AND NOT GL_Develop THEN "" 
                                  ELSE ("(O/" + LC_OCY + " " +
                                        TRIM(STRING(GLDOCDET.OC_Amount, ">>>,>>>,>>>,>>9.99<")) + ") "))
              LC_FCurValue  = (IF GLDOCDET.Cur_Code = "01" AND NOT GL_Develop THEN "" 
                                  ELSE ("(A/" + LC_FCY + " " +
                                        TRIM(STRING(ABSOLUTE(GLDOCDET.FC_Amount), ">>>,>>>,>>>,>>9.99<")) + ")")).
       IF GLDOCDET.Org_Cur = GLDOCDET.Cur_Code THEN
          ASSIGN LC_CurCValues = LC_OCurValue.
       ELSE
          ASSIGN LC_CurCValues = LC_OCurValue + " " + LC_FCurValue.

       DISPLAY STREAM R-STREAM
               LC_CurCValues
          WITH FRAME REP-Detail-CUR.
       DOWN STREAM R-STREAM  WITH FRAME REP-Detail-CUR.
    END.

    IF GL_Develop THEN DO:
       DISPLAY STREAM R-STREAM
               GLDOCDET.CC_Amount
          WITH FRAME REP-Detail-DEV.
       DOWN STREAM R-STREAM  WITH FRAME REP-Detail-DEV.
    END.

    DISPLAY STREAM R-STREAM
            LC_Empty
       WITH FRAME REP-Detail-E.    
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail-E.

END.

DISPLAY STREAM R-STREAM 
        LC_Fill
        LI_Nbr
        LI_User
   WITH FRAME REP-Footer.

OUTPUT STREAM R-STREAM CLOSE.

IF GL_Develop THEN RUN DumpDocument.

ASSIGN  REP-MSG1 = "Total Records Printed: " + TRIM(STRING(LI_Nbr, ">>>,>>9"))
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated."
      VIEW-AS ALERT-BOX INFORMATION
       IN WINDOW REPORT-WIN.

 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.

DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
                             ACCOUNTING DOCUMENT NO: 9999/99-9999999                Date: dd/mm/yyyy
                             ---------------------------------------                Page: >>>9

      Dated: dd/mm/yyyy      Reference: xxxx - xxxxxxxxx.xxxxxxxxx.           Created by: >>>>>9

     Source: xx     xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.
Description: xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.   [ X ] BALANCED
             xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.   [ X ] POSTED
             xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.xxxxxxxxx.   [ X ] REVERSED
                                                ----------------------------------------------------
----------------------------------------------- TOTALS: XXXX >>>,>>>,>>>,>>9.99< >>>,>>>,>>>,>>9.99< 
   L    I    B    E    L    L    E              ------------ ---------------------------------------
No Account No. Account Description                      C/Y     D E B I T / XXXX  C R E D I T / XXXX
-- ----------- ---------------------------------------- ---- ------------------- -------------------
>9 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXX
   99-999-99.9 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX. XXXX >>>,>>>,>>>,>>9.99< >>>,>>>,>>>,>>9.99< 
   >>>>>>>9-99 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX. XXXX
   (O/XXXX >>>,>>>,>>>,>>9.99<) (A/XXXX ->>>,>>>,>>>,>>9.99<)

>9 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XX         
   99-999-99.9 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX. XXXX >>>,>>>,>>>,>>9.99< >>>,>>>,>>>,>>9.99< 
   >>>>>>>9-99 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX. XXXX
   (O/XXXX >>>,>>>,>>>,>>9.99<) (A/XXXX ->>>,>>>,>>>,>>9.99<)
   
>9 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XX         
   99-999-99.9 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX. XXXX >>>,>>>,>>>,>>9.99< >>>,>>>,>>>,>>9.99< 
   >>>>>>>9-99 XXXXXXXXX.XXXXXXXXX.XXXXXXXXX.XXXXXXXXX. XXXX
   (O/XXXX >>>,>>>,>>>,>>9.99<) (A/XXXX ->>>,>>>,>>>,>>9.99<)

----------------------------------------------------------------------------------------------------
#Details: >>>,>>9                                                                 Printed by: >>>>>9
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

PROCEDURE DumpDocument:
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
       PAGED PAGE-SIZE {&PAGE_LENGTH} APPEND.

   PAGE STREAM R-STREAM.
   DISPLAY STREAM R-STREAM 
           "DOCUMENT HEADER" SKIP(1)
      WITH FRAME DOC-00 DOWN NO-BOX NO-LABELS STREAM-IO WIDTH 340.
   DISPLAY STREAM R-STREAM 
           GLDOCHDR
      WITH FRAME DOC-01 SIDE-LABELS 1 COL NO-BOX STREAM-IO WIDTH 440.
   FOR EACH GLDOCDET WHERE GLDOCDET.Fiscal_Year = GLDOCHDR.Fiscal_Year
                       AND GLDOCDET.Station_No  = GLDOCHDR.Station_No
                       AND GLDOCDET.Doc_No      = GLDOCHDR.Doc_No NO-LOCK:
       DISPLAY STREAM R-STREAM "" SKIP(1)
          WITH FRAME SKIP-FRAME.
       DISPLAY STREAM R-STREAM 
               GLDOCDET
          WITH FRAME DOC-02 SIDE-LABELS 1 COL NO-BOX STREAM-IO WIDTH 440.
   END.
OUTPUT STREAM R-STREAM CLOSE.
END.
   
