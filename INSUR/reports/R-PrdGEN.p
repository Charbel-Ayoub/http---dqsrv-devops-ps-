/* Program: insur\reports\R-Products.p
   Purpose: Insurance Products
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "GENERATOR"
&SCOPED-DEFINE REP_DESC         "Insurance Products Numbers Generators"
&SCOPED-DEFINE REP_TABLE        POLGEN
&SCOPED-DEFINE WHERE-CLAUSE     
&SCOPED-DEFINE REP_SCOPE        T
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       105
&SCOPED-DEFINE PAGE_LENGTH      100
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "insur\reports\"
&SCOPED-DEFINE PROG_NAME        "R-PrdGen.p"
&SCOPED-DEFINE REP_TEMP         "ProdGen.PRN"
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
DEF VAR LC_Contd        AS CHAR                     NO-UNDO.

DEF VAR LC_Desc         AS CHAR                     NO-UNDO.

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
        "INSURANCE PRODUCTS NUMBERS GENERATORS" AT 27
          "Page:"                      AT 85
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        " " SKIP(1)
        "Generator :" AT 5
        POLGEN.PolGenerator 
        " - "
        POLGEN.PolFamily  FORMAT "!(40)"
        "    Prefix:"  AT 5
        POLGEN.PolPrefix 
        "   Policies:"  
        POLGEN.Pol_SeqGen  FORMAT ">>,>>>,>>9"
        " Endorsements:" 
        POLGEN.End_SeqGen  FORMAT ">>,>>>,>>9"
        " Receipts:"
        POLGEN.Rnw_SeqGen  FORMAT ">>,>>>,>>9"
        "" SKIP(1)
   WITH FRAME REP-Generator WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM
        PRODUCT.Product    AT 5 COLUMN-LABEL "Product"
        LC_Desc                 COLUMN-LABEL "Description" FORMAT "X(50)"
        PRODUCT.Issue_Unit      COLUMN-LABEL "Issuing Unit" 
        PRODUCT.Group_Pol       COLUMN-LABEL "Group"      FORMAT "yes/"
        PRODUCT.Long_Term       COLUMN-LABEL "Long Term"  FORMAT "yes/"
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

/* END OF FORMS DEFINITION:   **************************************/

FOR EACH POLGEN NO-LOCK,
    EACH  PRODUCT WHERE PRODUCT.PolGenerator = POLGEN.PolGenerator NO-LOCK
    BREAK BY PRODUCT.PolGenerator
          BY PRODUCT.Product:
    IF FIRST-OF(PRODUCT.PolGenerator) THEN DO:
       DISPLAY STREAM R-STREAM
           POLGEN.PolGenerator 
           POLGEN.PolFamily 
           POLGEN.PolPrefix POLGEN.Pol_SeqGen  POLGEN.End_SeqGen  POLGEN.Rnw_SeqGen
       WITH FRAME REP-GENERATOR.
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
              DISPLAY STREAM R-STREAM
           POLGEN.PolGenerator 
           POLGEN.PolFamily 
           POLGEN.PolPrefix POLGEN.Pol_SeqGen POLGEN.End_SeqGen POLGEN.Rnw_SeqGen
       WITH FRAME REP-GENERATOR.
    END.
    LC_DESC = TRIM(CAPS(PRODUCT.Prod_Desc)) + " ".
    DISPLAY STREAM R-STREAM
        PRODUCT.Product  
        LC_DESC
        PRODUCT.Issue_Unit
        PRODUCT.Group_Pol 
        PRODUCT.Long_Term 
       WITH FRAME REP-Detail.
    DOWN STREAM R-STREAM  WITH FRAME REP-Detail.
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

