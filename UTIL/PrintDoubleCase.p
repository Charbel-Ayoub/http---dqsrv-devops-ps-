/* Print Doubles List Case */

{incl\SYSVAR.i}
DEF INPUT PARAMETER PI_PIN LIKE PERSONS.PIN NO-UNDO.

DEF VAR cFilePath   AS CHAR NO-UNDO.
DEF VAR ctodate     AS CHAR NO-UNDO.
DEF VAR cTitle      AS CHAR NO-UNDO.
Def VAR lBuff       AS LOG  NO-UNDO.
DEF VAR cBuff       AS CHAR NO-UNDO.
DEF VAR cDblName    AS CHAR NO-UNDO.
DEF VAR cName       AS CHAR NO-UNDO.
DEF VAR cDblDob     AS CHAR NO-UNDO.
DEF VAR cDoB        AS CHAR NO-UNDO.
DEF VAR cDblGender  AS CHAR NO-UNDO.
DEF VAR cFiller     AS CHAR NO-UNDO.
DEF VAR cGender     AS CHAR NO-UNDO.
DEF VAR iKeypin     AS INT  NO-UNDO.
DEF VAR ipin        AS INT  NO-UNDO.
DEF VAR idblpin     AS INT  NO-UNDO.
DEF VAR cBranch     AS CHAR NO-UNDO.
DEF VAR cAgent      AS CHAR NO-UNDO.
DEF VAR LC_Branches AS CHAR NO-UNDO.


DEF VAR i           AS INT  NO-UNDO.
DEF VAR ictr        AS INT  NO-UNDO.

DEF BUFFER B-Persons FOR Persons.
DEFINE SHARED STREAM OUT-STREAM.
DEF BUFFER B-DOUBLES FOR DOUBLES.

   ASSIGN cFilePath  = GC_Dir +  "DoubleCase-" + TRIM(STRING(PI_PIN))+ ".prn".
   OUTPUT STREAM OUT-STREAM TO VALUE(cFilePath)
            PAGED PAGE-SIZE 100.

   cToDate  = STRING(TODAY, "99/99/9999") + "-" + STRING(TIME, "HH:MM").

   FOR EACH BRANCH NO-LOCK:
       LC_Branches = LC_Branches + BRANCH.Br_Code + "=" + BRANCH.Eng_Desc + CHR(10).
   END. 
        
/************************* Header Declaration ************************/

        FORM HEADER
        SKIP(3)
        "Date: "     AT 1
         cTodate  FORMAT "X(18)" Skip(1)
         "PIN DOUBLES REPORT"  AT 30  
         "------------------"  AT 30 
        "Page:" AT 70 
           PAGE-NUMBER(OUT-STREAM) FORMAT ">>>>9" SKIP(1)
        LC_Branches FORMAT "X(240)" SKIP(1)
        "   PIN   N A M E                                                                     D.O.B      Gender     Agent BranchList          " AT 1 
        "-------- --------------------------------                                            ---------- ---------- ----- --------------------" AT 1
   WITH FRAME Page-Header PAGE-TOP COLUMN 1 WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

     FORM 
        DOUBLES.PIN AT 1     FORMAT ">>>>>>>9"
        cName       AT 10    FORMAT "X(75)"
        cDoB                 FORMAT "X(10)"
        cGender              FORMAT "X(10)"
        cAgent               FORMAT "X(5)"           
        cBranch              FORMAT "X(20)"           
        WITH FRAME Rec-Data  DOWN WIDTH 240
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.

   FORM cTitle         AT 10  FORMAT "X(12)"
        WITH FRAME Rec-title  DOWN WIDTH 120
              NO-LABELS NO-BOX USE-TEXT STREAM-IO.


   VIEW STREAM OUT-STREAM FRAME Page-Header.          
   SESSION:SET-WAIT-STATE("GENERAL").
   For Each Doubles WHERE DOUBLES.PIN = PI_PIN NO-LOCK,
       Each Persons WHERE Persons.Pin = Doubles.Pin NO-LOCK.
       /*ictr = ictr + 1.
       IF ictr > 10  THEN LEAVE.*/
       Assign cName = PERSONS.FirstName + " " + PERSONS.Father + " " + PERSONS.Family +
                      (IF PERSONS.Maiden <> "" THEN "(" + PERSONS.Maiden + ")" ELSE "")
              cDoB = ((if PERSONS.DOB_Day = 0 then "__/" else string(PERSONS.DOB_Day,"99/")) + 
                     (if PERSONS.DOB_Month = 0 then "__/" else string(PERSONS.DOB_Month,"99/")) +
                     (IF PERSONS.DOB_Year = 0 THEN "____" ELSE string(PERSONS.DOB_Year,">>>>")))
           cAgent  = ""
           cBranch = "".  
/*                     cAgent  = DOUBLES.Agt_Code
                     cBranch = DOUBLES.BranchList. */
      CASE PERSONS.Gender:
          WHEN "M" THEN cGender = "Male".
          WHEN "F" THEN cGender = "Female".
          WHEN "I" THEN cGender = "Insurance".
          WHEN "B" THEN cGender = "Bank".
          WHEN "G" THEN cGender = "Holding".
          WHEN "J" THEN cGender = "Joint".
          WHEN "O" THEN cGender = "Company".
      END CASE.
      DISPLAY STREAM OUT-STREAM
               DOUBLES.PIN
               cName
               cDob
               cGender
               cAgent 
               cBranch
          WITH FRAME Rec-Data.
      DOWN STREAM OUT-STREAM 1 WITH FRAME Rec-Data.
/*       RUN util\WherePINisUsed.p (DOUBLES.PIN, NO).  */

      IF DuplicateList <> "" THEN DO:
         DOWN 1 WITH FRAME Rec-Title.
         ctitle = "POSSIBLE DOUBLES".
          DISPLAY STREAM OUT-STREAM
                  ctitle FORMAT "X(30)" WITH FRAME Rec-title.
          DOWN STREAM OUT-STREAM 1 WITH FRAME Rec-title.
          ctitle = "---------------".
           DISPLAY STREAM OUT-STREAM
                   ctitle FORMAT "X(30)" WITH FRAME Rec-title.
           DOWN STREAM OUT-STREAM 1 WITH FRAME Rec-title.

         DO i = 1 TO NUM-ENTRIES(DuplicateList):
            iKeyPin = INT(Entry(i,DuplicateList)) NO-ERROR.
            IF ERROR-STATUS:ERROR THEN LEAVE.
            RUN GetPerson(iKeyPin,"").
/*             RUN util\WherePINisUsed.p (iKeyPin, NO).  */
         END. /* end of do I */
      END. /* end of IF DuplicateList */
      IF newPin > 0 THEN RUN GetPerson(Doubles.NewPin,"** ").

    End. /* end of for each Doubles */

OUTPUT STREAM OUT-STREAM CLOSE.
SESSION:SET-WAIT-STATE("GENERAL").
RUN util\ViewFilD.w (cFilePath).
RETURN "".


PROCEDURE GetPerson :
    DEF INPUT PARAMETER P_Pin AS INT NO-UNDO.
    DEF INPUT PARAMETER P_flag AS char NO-UNDO.

    Find B-Persons WHERE B-Persons.Pin = P_Pin  NO-LOCK NO-ERROR.
    IF NOT AVAILABLE B-Persons 
    THEN ASSIGN cDblName = "NOT FOUND"
                cdblDoB = ""
                cdblGender = "".
    ELSE
    ASSIGN  cName = Fill(" ",9) + P_Flag + STRING(p_Pin,">>>>>>>9") + " - " +
                    B-PERSONS.FirstName + " " + B-PERSONS.Father + " " + B-PERSONS.Family +
                    (IF B-PERSONS.Maiden <> "" THEN "(" + B-PERSONS.Maiden + ")" ELSE "")
            cDoB   = ((if B-PERSONS.DOB_Day = 0 then "__/" else string(B-PERSONS.DOB_Day,"99/")) + 
                      (if B-PERSONS.DOB_Month = 0 then "__/" else string(B-PERSONS.DOB_Month,"99/")) +
                      (IF B-PERSONS.DOB_Year = 0 THEN "____" ELSE string(B-PERSONS.DOB_Year,">>>>"))).

      CASE B-PERSONS.Gender:
          WHEN "M" THEN cGender = "Male".
          WHEN "F" THEN cGender = "Female".
          WHEN "I" THEN cGender = "Insurance".
          WHEN "B" THEN cGender = "Bank".
          WHEN "G" THEN cGender = "Holding".
          WHEN "J" THEN cGender = "Joint".
          WHEN "O" THEN cGender = "Company".
      END CASE.

    ASSIGN cBranch = ""
           cAgent  = "".
    FIND B-DOUBLES WHERE B-DOUBLES.PIN = B-PERSONS.PIN NO-LOCK NO-ERROR.
    IF AVAIL B-DOUBLES THEN
        ASSIGN cBranch = ""
               cAgent  = "".
 /*   ASSIGN cBranch = B-DOUBLES.BranchList
           cAgent  = B-DOUBLES.Agt_Code. */
    DISPLAY STREAM OUT-STREAM
            cName 
            cDob            
            cGender         
            cAgent        
            cBranch       
            WITH FRAME Rec-Data.
    DOWN STREAM OUT-STREAM 1 WITH FRAME Rec-Data.

    If LINE-COUNTER(OUT-STREAM)  > 85 THEN DO:
        PAGE STREAM OUT-STREAM.
        LC_Branches = "".
        VIEW STREAM OUT-STREAM FRAME Page-Header.
    END.

    RETURN "".
END PROCEDURE.
