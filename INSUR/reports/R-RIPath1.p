/* Program: insur\reports\R-Products.p
   Purpose: Insurance Products
        
 REPORT DEFINITION: *************************************************/

{incl\sysvar.i}

&SCOPED-DEFINE REP_NAME         "RIPATHS1"
&SCOPED-DEFINE REP_DESC         "Selected Reinsurance Path Structure"
&SCOPED-DEFINE REP_TABLE        RIPATH
&SCOPED-DEFINE WHERE-CLAUSE     REP_TABLE    
&SCOPED-DEFINE REP_SCOPE        R
&SCOPED-DEFINE PASS_RECID       yes
&SCOPED-DEFINE REP_TYPE         "2"
&SCOPED-DEFINE PAGE_WIDTH       105
&SCOPED-DEFINE PAGE_LENGTH      100
&SCOPED-DEFINE HEADER_SIZE      16
&SCOPED-DEFINE PATH_NAME        "insur\reports\"
&SCOPED-DEFINE PROG_NAME        "R-RIPath1.p"
&SCOPED-DEFINE REP_TEMP         "RIPath1.PRN"
&SCOPED-DEFINE STOP-AT-END      no

/* &SCOPED-DEFINE TEST-MODE    yes    /* COMMENT THIS LINE TO IMPLEMENT */ */

/* END REPORT DEFINITION.   *****************************************/

&IF DEFINED(TEST-MODE) &THEN
 &IF "{&REP_SCOPE}" = "R" &THEN 
  DEF VAR P_RECID        AS RECID NO-UNDO.
  FIND LAST {&REP_TABLE} NO-LOCK NO-ERROR.
  IF AVAILABLE {&REP_TABLE} 
     THEN P_RECID = RECID({&REP_TABLE}).
  ELSE DO: MESSAGE "NO RECORD". RETURN. END.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
 &ENDIF
&ELSE
 &IF "{&REP_SCOPE}" = "R" &THEN
  DEF INPUT  PARAMETER P_RECID    AS RECID NO-UNDO.
 &ELSE
  DEF VAR P_RECID    AS RECID NO-UNDO.
 &ENDIF
&ENDIF

/* DEFINITIONS: *****************************************************/
DEF VAR P_Filename      AS CHAR                     NO-UNDO.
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

DEF VAR LC_RIPath       AS CHAR                     NO-UNDO.
DEF VAR LC_LinkPath     AS CHAR                     NO-UNDO.
DEF VAR LC_PathType     AS CHAR                     NO-UNDO.
DEF VAR LC_PathStatus   AS CHAR                     NO-UNDO.
DEF VAR LL_AddSAR       AS LOG                      NO-UNDO.
DEF VAR LI_TOTLIM       AS DECIMAL                  NO-UNDO.
DEF VAR LC_CUR1         AS CHAR                     NO-UNDO.
DEF VAR LC_CUR2         AS CHAR                     NO-UNDO.
DEF VAR LC_CUR3         AS CHAR                     NO-UNDO.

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
        "REINSURANCE PATH STRUCTURE"          AT 34
          "Page:"                      AT 85
          TRIM(STRING(PAGE-NUMBER(R-STREAM),">>9")) FORMAT "X(3)"  SKIP(1)
   WITH FRAME REP-Header PAGE-TOP COLUMN 1 WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   VIEW STREAM R-STREAM FRAME REP-Header.

   FORM
        " " SKIP(1)
        "R/I Path:" AT 5
            LC_RIPath FORMAT "X(7)" "-" 
            RIPATH.RIPathName 
            RIPATH.ActivePath FORMAT "Active/Inactive" SKIP(1)
          "    Type:" AT 5 LC_PathType FORMAT "X(11)"
              "Linked to:" 
              LC_LinkPath FORMAT "X(7)" "-" 
              RIPATH.HeaderName SKIP(1)
          " Effective:" AT 15 RIPATH.Path_Date FORMAT "99/99/9999"
                 "U/Year:" TO 55 RIPATH.Und_Year
                  "Basis:"  TO 70 RIPATH.UY_Based FORMAT "Und.Year/Clean Cut"
          "Limits C/Y:" AT 15 CURRENCY.Cur_Short
              "#Accounts:" TO 55 RIPATH.Nbr_Acc
              "   Status:" TO 70 LC_PathStatus FORMAT "X(20)" SKIP(1)
          "   Q/SHARE:" AT 15 RIPATH.Quota_Share FORMAT "[X]/[ ]"
              "Accepted Business:" TO 55 RIPATH.QS_AccBus FORMAT ">>9%" SKIP(1)
          "             SURPLUS    ------- FACOB -------" AT 22
          "              #Lines   #Lines  Acc.Bus Get OK" AT 22
          " TTY LAYER#   ------   ------  ------- ------" AT 22
          "       1     " AT 22 RIPATH.Surplus[1] " " RIPATH.Facob_Lines[1] "   " RIPATH.Facob_ABP[1] FORMAT ">>9%" "  " RIPATH.Facob_Mode[1]
          "       2     " AT 22 RIPATH.Surplus[2] " " RIPATH.Facob_Lines[2] "   " RIPATH.Facob_ABP[2] FORMAT ">>9%" "  " RIPATH.Facob_Mode[2]
          "       3     " AT 22 RIPATH.Surplus[3] " " RIPATH.Facob_Lines[3] "   " RIPATH.Facob_ABP[3] FORMAT ">>9%" "  " RIPATH.Facob_Mode[3] SKIP(1)
   WITH FRAME REP-RIPath WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
         "- WORKING X/LOSS:" AT 18 SKIP
          "              Limit    in Excess of" AT 22 SKIP
                         RIPATH.WXoLimit[1] AT 26 RIPATH.WXoLPriority SKIP
                         RIPATH.WXoLimit[2] AT 26 SKIP
                         RIPATH.WXoLimit[3] AT 26 SKIP
   WITH FRAME REP-EXCESS WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
          "- CATASTROPHY X/LOSS:" AT 18 SKIP
          "              Limit    in Excess of" AT 22 SKIP
                         RIPATH.CXoLimit[1] AT 26 RIPATH.CXoLPriority SKIP
                         RIPATH.CXoLimit[2] AT 26 SKIP
                         RIPATH.CXoLimit[3] AT 26 SKIP
   WITH FRAME REP-CEXCESS WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
          "- STOP LOSS:" AT 18 SKIP
          "              L/Ratio    in Excess of" AT 22 SKIP
                         RIPATH.SLMaxLR[1] AT 26 RIPATH.SLMinLR SKIP
                         RIPATH.SLMaxLR[2] AT 26 SKIP
                         RIPATH.SLMaxLR[3] AT 26 SKIP
   WITH FRAME REP-STOP WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
              
   FORM
   WITH FRAME REP-Detail  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.

   FORM
        LC_Empty            FORMAT "X(1)"       AT  1
   WITH FRAME REP-Detail-E DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM 
        "*** Risk ID:"          AT 10
        RIPTHRSK.Risk_ID
        " - "
        RIPTHRSK.Descr SKIP(1)
        "Very  Bad    Bad    Acceptable   Good   Very Good              Limit:" AT 14 
        RIPTHRSK.QS_Limit FORMAT ">>>>,>>>,>>9" CURRENCY.Cur_Short SKIP
        "--------- --------- --------- --------- ---------           Corridor:" AT 14
        RIPTHRSK.Corridor FORMAT ">>>>,>>>,>>9" LC_CUR1 SKIP
        RIPTHRSK.QS_Ratio[1] FORMAT "   999%  " AT 14
        RIPTHRSK.QS_Ratio[2] FORMAT "   999%  "
        RIPTHRSK.QS_Ratio[3] FORMAT "   999%  "
        RIPTHRSK.QS_Ratio[4] FORMAT "   999%  "
        RIPTHRSK.QS_Ratio[5] FORMAT "   999%  " 
        " Min Q/S Retention:" RIPTHRSK.QS_Min FORMAT ">>>>,>>>,>>9" LC_CUR2 SKIP(1)
        "         Excl.   Layer #1     Excl.   Layer #2     Excl.   Layer #3"    AT 14 SKIP
        "-------- ----- -------------  ----- -------------  ----- -------------" AT 14 SKIP
        "SURPLUS  " AT 14 
        RIPTHRSK.Excluded[1] FORMAT "yes/... " RIPTHRSK.Limit[1] FORMAT ">>>>>,>>>,>>9" " "
        RIPTHRSK.Excluded[2] FORMAT "yes/... " RIPTHRSK.Limit[2] FORMAT ">>>>>,>>>,>>9" " "
        RIPTHRSK.Excluded[3] FORMAT "yes/... " RIPTHRSK.Limit[3] FORMAT ">>>>>,>>>,>>9" SKIP
        "FACOB    " AT 14
        RIPTHRSK.Excluded[4] FORMAT "yes/... " RIPTHRSK.Limit[4] FORMAT ">>>>>,>>>,>>9" " "
        RIPTHRSK.Excluded[5] FORMAT "yes/... " RIPTHRSK.Limit[5] FORMAT ">>>>>,>>>,>>9" " "
        RIPTHRSK.Excluded[6] FORMAT "yes/... " RIPTHRSK.Limit[6] FORMAT ">>>>>,>>>,>>9" SKIP
        ".........  T O T A L  L I M I T : " AT 10 LI_TOTLIM FORMAT ">>>>>,>>>,>>9" LC_CUR3 SKIP(1) 
   WITH FRAME REP-RISK DOWN WIDTH {&PAGE_WIDTH}
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.
   
   FORM
        RICOBRSK.Risk_No    AT 14  COLUMN-LABEL "Risk No"
        COBRISK.Risk_Name          COLUMN-LABEL "Description" 
   WITH FRAME REP-COBRSK  DOWN WIDTH {&PAGE_WIDTH}
              NO-BOX USE-TEXT STREAM-IO.
                   
/* END OF FORMS DEFINITION:   **************************************/

FIND RIPATH WHERE RECID(RIPATH) = P_RECID NO-LOCK NO-ERROR.
  IF NOT AVAILABLE RIPATH THEN RETURN.
FIND CURRENCY WHERE CURRENCY.Cur_Code = RIPATH.Path_Cur NO-LOCK NO-ERROR.
  IF NOT AVAILABLE CURRENCY THEN RETURN.
    ASSIGN LC_RIPath   = (RIPATH.Class_Code + "-" + STRING(RIPATH.Path_Seq,"999"))
           LC_LinkPath = (RIPATH.LinkClass  + "-" + STRING(RIPATH.LinkSeq, "999"))
           LC_Pathtype = ENTRY(INTEGER(RIPATH.PathType), "Standalone,Header,Child")
           REP-MSG1 = "Printing Record No: "+ TRIM(STRING(LI_Nbr, ">>>,>>9"))
           LI_Nbr   = LI_Nbr + 1
           REP-MSG2 = (IF LENGTH(TRIM(REP-MSG2)) >= 65 THEN "" ELSE REP-MSG2) + ">".
    DISPLAY REP-MSG1
            REP-MSG2
       WITH FRAME REPORT-FRAME IN WINDOW REPORT-WIN.
    RUN lib\GetFull.p ("_RI-PATH-STATUS", RIPATH.Path_Status, "0", no, OUTPUT LC_PathStatus).
    /* IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO: */
       PAGE STREAM R-STREAM.
       VIEW STREAM R-STREAM FRAME REP-Header.       
    /* END.*/

    DISPLAY STREAM R-STREAM
            LC_RIPath
            RIPATH.RIPathName 
            RIPATH.ActivePath 
            LC_LinkPath
            RIPATH.HeaderName 
            LC_PathType 
            RIPATH.Path_Date
            CURRENCY.Cur_Short  
            RIPATH.Nbr_Acc 
            LC_PathStatus 
            RIPATH.Und_Year 
            RIPATH.UY_Based
            RIPATH.Quota_Share    RIPATH.QS_AccBus
            RIPATH.Surplus[1] RIPATH.Facob_Lines[1] RIPATH.Facob_ABP[1] RIPATH.Facob_Mode[1]
            RIPATH.Surplus[2] RIPATH.Facob_Lines[2] RIPATH.Facob_ABP[2] RIPATH.Facob_Mode[2]
            RIPATH.Surplus[3] RIPATH.Facob_Lines[3] RIPATH.Facob_ABP[3] RIPATH.Facob_Mode[3]
       WITH FRAME REP-RIPath.
     DOWN STREAM R-STREAM  WITH FRAME REP-RIPath.
     
     IF Wxolimit[1] > 0 THEN DO:
        DISPLAY STREAM R-STREAM
               RIPATH.WXoLimit[1] RIPATH.WXoLPriority RIPATH.WXoLimit[2] RIPATH.WXoLimit[3]   
          WITH FRAME REP-EXCESS.
        DOWN STREAM R-STREAM  WITH FRAME REP-EXCESS.     
     END.

     IF CXOlimit[1] > 0 THEN DO:
        DISPLAY STREAM R-STREAM
               RIPATH.CXOLimit[1] RIPATH.CXOLpriority RIPATH.CXOLimit[2] RIPATH.CXOLimit[3]
          WITH FRAME REP-CEXCESS.
        DOWN STREAM R-STREAM  WITH FRAME REP-CEXCESS.     
     END.

     IF SLMaxLr[1] > 0 THEN DO:
        DISPLAY STREAM R-STREAM
               RIPATH.SLMaxLr[1] RIPATH.SLMinLr RIPATH.SLMaxLr[2] RIPATH.SLMaxLr[3]
          WITH FRAME REP-STOP.
        DOWN STREAM R-STREAM  WITH FRAME REP-STOP.     
     END.
     ASSIGN LC_CUR1 = CURRENCY.CUR_SHORT
            LC_CUR2 = CURRENCY.CUR_SHORT
            LC_CUR3 = CURRENCY.CUR_SHORT.
     FOR EACH RIPTHRSK OF RIPATH NO-LOCK:
        ASSIGN LI_TOTLIM = RIPTHRSK.Limit[1] + RIPTHRSK.Limit[2] + RIPTHRSK.Limit[3] + RIPTHRSK.Limit[4] + 
                           RIPTHRSK.Limit[5] + RIPTHRSK.Limit[6] + RIPTHRSK.QS_Limit.
        IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} - 5 THEN DO:
           PAGE STREAM R-STREAM.
           VIEW STREAM R-STREAM FRAME REP-Header.       
        END.
        DISPLAY STREAM R-STREAM
               RIPTHRSK.Corridor RIPTHRSK.Descr RIPTHRSK.Excluded[1] 
               RIPTHRSK.Excluded[2] RIPTHRSK.Excluded[3] RIPTHRSK.Excluded[4] RIPTHRSK.Excluded[5] 
               RIPTHRSK.Excluded[6] RIPTHRSK.Limit[1] RIPTHRSK.Limit[2] RIPTHRSK.Limit[3] 
               RIPTHRSK.Limit[4] RIPTHRSK.Limit[5] RIPTHRSK.Limit[6] RIPTHRSK.QS_Limit RIPTHRSK.QS_Min 
               RIPTHRSK.QS_Ratio[1] RIPTHRSK.QS_Ratio[2] RIPTHRSK.QS_Ratio[3] RIPTHRSK.QS_Ratio[4] 
               RIPTHRSK.QS_Ratio[5] RIPTHRSK.Risk_ID CURRENCY.Cur_Short LC_CUR1 LC_CUR2 LC_CUR3 LI_TOTLIM
           WITH FRAME REP-RISK.     
        DOWN STREAM R-STREAM  WITH FRAME REP-RISK.     
        FOR EACH RICOBRSK OF RIPTHRSK NO-LOCK,
            EACH COBRISK  OF RICOBRSK NO-LOCK:
            DISPLAY STREAM R-STREAM
               RICOBRSK.Risk_No 
               COBRISK.Risk_Name
            WITH FRAME REP-COBRSK.
            DOWN STREAM R-STREAM  WITH FRAME REP-COBRSK.     
            IF LINE-COUNTER(R-STREAM) > {&PAGE_LENGTH} - {&HEADER_SIZE} THEN DO:
               PAGE STREAM R-STREAM.
               VIEW STREAM R-STREAM FRAME REP-Header.       
            END.
        END.
        DISPLAY STREAM R-STREAM
        WITH FRAME REP-Detail-E.
        DOWN STREAM R-STREAM  WITH FRAME REP-DETAIL-E.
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

 ASSIGN REPORT-WIN:VISIBLE = no.
 RUN util\ViewFile.w (LC_RepName).
 ASSIGN REPORT-WIN:VISIBLE = yes.

DELETE WIDGET REPORT-WIN.
RETURN "".

/* EOF insur\tech\R-PRDSTR.p  */


/* REPORT LAYOUT DESIGN:    ****************************************************
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
....+....1....+....2....+....3....+....4....+....5....+....6....+....7....+....8....+....9....+....0
END REPORT LAYOUT DESIGN.   ***************************************************/

