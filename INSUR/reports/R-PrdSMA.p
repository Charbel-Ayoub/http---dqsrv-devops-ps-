/* Program: insur\reports\R-Products.p
   Purpose: Insurance Products
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "PRODSMA"
&SCOPED-DEFINE REP_DESC         "Insurance Products Subject Matter Assured Design"
&SCOPED-DEFINE REP_TABLE        PRODUCT
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE    
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       105
&SCOPED-DEFINE PAGE_LENGTH      100
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "insur\reports\"
&SCOPED-DEFINE PROG_NAME        "R-PrdSma.p"
&SCOPED-DEFINE REP_TEMP         "ProdSMA.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes    COMMENT THIS LINE TO IMPLEMENT */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  DEF VAR P_Filename     AS CHAR  NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
  DEF VAR P_Filename AS CHAR  NO-UNDO.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID    AS RECID NO-UNDO.
  DEF OUTPUT PARAMETER P_Filename AS CHAR  NO-UNDO.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
  DEF VAR P_Filename AS CHAR  NO-UNDO.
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

ASSIGN LC_UserDir  = GC_Dir 
       LC_RepName  = LC_UserDir + {&REP_TEMP}
       P_Filename  = LC_RepName
       LC_RepDate  = STRING(TODAY, "99/99/9999")
       LC_RepTime  = STRING(TIME, "HH:MM")
       LC_Fill     = FILL("-", 100).

DEF STREAM R-STREAM.

{incl\Rep-Win.i}

/* N  O  T  E:          DO NOT ADD ANYTHING ABOVE THIS LINE *********/

/* REPORT VARIABLES:    *********************************************/

DEF VAR LI_Nbr          AS INT                      NO-UNDO.
DEF VAR LD_Date         AS DATE FORMAT "99/99/9999" NO-UNDO.
DEF VAR LI_User         LIKE USERS.User_No  LABEL "User" NO-UNDO.
DEF VAR i               AS INT                      NO-UNDO.
DEF VAR LC_Work         AS CHAR                     NO-UNDO.
DEF VAR LC_Type         AS CHAR                     NO-UNDO.
DEF VAR LC_Contd        AS CHAR                     NO-UNDO.
DEF VAR LC_Description  AS CHAR                     NO-UNDO.
DEF VAR LC_PremType     AS CHAR                     NO-UNDO.
DEF VAR LL_AddSAR       AS LOG                      NO-UNDO.
DEF VAR LC_STRING       AS CHAR                     NO-UNDO.
DEF VAR LC_Cover        AS CHAR                     NO-UNDO.
DEF VAR LC_CvrHdr       AS CHAR                     NO-UNDO.
DEF VAR LI_Page         AS INT                      NO-UNDO.

/* END VARIABLES.           *****************************************/

{incl\MakeRep.i}            /*****  DO NOT REMOVE THIS LINE  ********/

/* REPORT LOGIC STARTS HERE *****************************************/

DEF VAR LC_Empty        AS CHAR NO-UNDO.

ASSIGN LI_User    = GI_UserNo
       LD_Date    = TODAY
       LI_Nbr     = 0.
OUTPUT STREAM R-STREAM TO VALUE(LC_RepName)
        PAGED PAGE-SIZE {&PAGE_LENGTH}.

/* FORMS DEFINITION:    *********************************************/

   FORM HEADER
        CAPS(GC_CoName)                AT  1    FORMAT "X(40)"
          "Date:"                      AT 85
          LC_RepDate                            FORMAT "X(10)"     SKIP(1)
        "INSURANCE PRODUCTS SUBJECT MATTER ASSURED DESIGN"          AT 20
          "Page:"                      AT 85
          TRIM(STRING(LI_Page,">>9")) FORMAT "X(3)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        " " SKIP(1)
        "Product:" AT 5
          PRODUCT.Product "-"
          PRODUCT.Prod_Desc FORMAT "!(50)"
          LC_Contd          SKIP(1)
        "Order Description                                     Req ? Type      Codes Table          w/SI" AT 5
        "----- ----------------------------------------------- ----- --------- -------------------- ----" AT 5
   WITH FRAME REP-Product WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        PRODSMA.FieldOrder      AT 5 COLUMN-LABEL "Order" FORMAT ">>>>9"
        LC_Description          COLUMN-LABEL "Description" FORMAT "X(47)"
        PRODSMA.IsMandatory     COLUMN-LABEL "Mand-!atory" FORMAT " yes/"
        LC_Type                 COLUMN-LABEL "Type"        FORMAT "X(9)"
        SMAFIELD.Tbl_Name       COLUMN-LABEL "Codes Table" FORMAT "X(20)"
        SMAFIELD.GetSI          COLUMN-LABEL "w/SI" FORMAT " yes/"
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX NO-LABELS USE-TEXT STREAM-IO.

   FORM
        "Covers:" AT 5
         PRODSMA.CoversList 
   WITH FRAME REP-COVERS WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

FOR EACH  PRODUCT NO-LOCK,
    EACH  PRODSMA WHERE PRODSMA.Product = PRODUCT.Product
                    AND PRODSMA.Str_No  = PRODUCT.Prod_Str NO-LOCK,
    EACH  SMAFIELD OF PRODSMA NO-LOCK
    BREAK BY PRODSMA.Product
          BY PRODSMA.FieldOrder:
    IF FIRST-OF(PRODSMA.Product) THEN DO:
       ASSIGN LI_Page = 1
              LC_Contd = "".
       PAGE STREAM R-STREAM.
       DISPLAY STREAM R-STREAM
              PRODUCT.Product
              PRODUCT.Prod_Desc 
              LC_Contd
          WITH FRAME REP-Product.
    END.
    ASSIGN REP-MSG1 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9"))
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 65 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

    IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
       ASSIGN LI_Page = LI_Page + 1
              LC_Contd = "(Cont'd)".
       DISPLAY STREAM R-STREAM
              PRODUCT.Product
              PRODUCT.Prod_Desc 
              LC_Contd
          WITH FRAME REP-Product.
    END.
    LC_Description = SUBSTR("----------",1,PRODSMA.FIELDLEVEL) + SMAFIELD.EngLabel.
    CASE SMAFIELD.FIELDTYPE:
       WHEN "T" THEN ASSIGN LC_Type = "Text".
       WHEN "N" THEN ASSIGN LC_TYPE = "Numeric".
       WHEN "D" THEN ASSIGN LC_TYPE = "Date".
       WHEN "L" THEN ASSIGN LC_TYPE = "Logical".
       WHEN "C" THEN ASSIGN LC_TYPE = "Code".
       WHEN "E" THEN ASSIGN LC_TYPE = "Long Text".
       WHEN "H" THEN ASSIGN LC_TYPE = "Header".
       WHEN "V" THEN ASSIGN LC_TYPE = "".
    END CASE.   
    DISPLAY STREAM R-STREAM
            PRODSMA.FieldOrder
            LC_Description
            PRODSMA.IsMandatory 
            LC_Type              
            SMAFIELD.Tbl_Name
            SMAFIELD.GetSI  
       WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
    IF SMAFIELD.GetSI THEN DO:
       DO i = 1 TO NUM-ENTRIES(PRODSMA.CoversList):
          IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
             ASSIGN LI_Page = LI_Page + 1
                    LC_Contd = "(Cont'd)".
             PAGE STREAM R-STREAM.
             VIEW STREAM R-STREAM FRAME REP-Header.       
             DISPLAY STREAM R-STREAM
                     PRODUCT.Product PRODUCT.Prod_Desc LC_Contd
                WITH FRAME REP-Product.
          END.
          ASSIGN LC_Cover  = ENTRY(i,PRODSMA.CoversList)
                 LC_CvrHdr = (IF i = 1          THEN "COVERAGES:"
                                    ELSE (IF i = 2 THEN "---------" ELSE "")).
          FIND COVERAGE WHERE COVERAGE.Cover = LC_Cover NO-LOCK NO-ERROR.
          DISPLAY STREAM R-STREAM
                  LC_CvrHdr  FORMAT "X(10)" AT 20
                  LC_Cover   FORMAT "X(5)"
                  "-"
                  COVERAGE.Eng_Desc FORMAT "!(40)"
             WITH FRAME CVR-Frame DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
          DOWN STREAM R-STREAM 1 WITH FRAME CVR-Frame.
       END.
    END.
/*  IF PRODSMA.CoversList <> "" THEN DO:
       DISPLAY STREAM R-STREAM
               PRODSMA.CoversList
       WITH FRAME REP-COVERS.
       DOWN STREAM R-STREAM  WITH FRAME REP-Covers.
    END.*/
END.

OUTPUT STREAM R-STREAM CLOSE.

ASSIGN  REP-MSG1 = "Total Records Printed: " + TRIM(STRING(LI_Nbr, ">>>,>>9"))
        REP-MSG2 = "Printing Terminated.".

DISPLAY REP-MSG1
        REP-MSG2
   WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.

IF {&STOP-AT-END} THEN
   MESSAGE "Report Terminated."
      VIEW-AS ALERT-BOX INFORMATION
       IN WINDOW REPORT-WIN.

/* &IF DEFINED(TEST-MODE) &THEN */
 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.
/* &ENDIF */
DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

