/* Program: util\UpdatePINForm.p
*/
DEF SHARED TEMP-TABLE T-Pin NO-UNDO
    FIELD Pin AS INT 
    FIELD Printed AS LOG
    FIELD DatePrinted AS DATE FORMAT "99/99/9999"
    FIELD GivenTo AS CHAR
    FIELD MemberPIN AS INT
    FIELD ActiveBrList AS CHAR
    INDEX T-PRINTED Printed PIN. 
DEF INPUT PARAM Pc_Lang AS CHAR NO-UNDO. 
DEF INPUT PARAM PC_OutputFile AS CHAR NO-UNDO.
DEF INPUT PARAM PC_Agent AS CHAR NO-UNDO.

DEF TEMP-TABLE T-Persons
    FIELD Per_TITLE  AS CHAR 
    FIELD FirstName  AS CHAR 
    FIELD Father     AS CHAR 
    FIELD Family     AS CHAR 
    FIELD Pin        AS INT
    FIELD NAME       AS CHAR 
    FIELD Maiden     AS CHAR 
    FIELD DOB        AS CHAR
    FIELD Marital    AS CHAR
    FIELD Profession AS CHAR 
    FIELD PhoneNo    AS char
    FIELD Fax        AS CHAR 
    FIELD Mobile     AS CHAR
    FIELD email      AS CHAR
    FIELD AdrLine1   AS CHAR
    FIELD AdrLine2   AS CHAR 
    FIELD AdrLine3   AS char
    FIELD Location   AS CHAR 
    FIELD Region     AS CHAR
    FIELD Country    AS CHAR 
    FIELD POBox      AS CHAR 
    FIELD ActiveBrList AS CHAR.

DEF BUFFER B-PERSONS FOR PERSONS.

  /*Word variables */
DEF VAR Li_Work         AS INT  NO-UNDO.
DEF VAR LC_DataFileName AS CHAR NO-UNDO.
DEF VAR LC_DocName      AS CHAR NO-UNDO.
DEF VAR LC_Header       AS CHAR NO-UNDO.
DEF VAR Lc_WordCaption  AS CHAR NO-UNDO.
/*Header fields are taken from the .txt " .*/

/*Other variables */
DEF VAR LC_MaritalDesc AS CHAR NO-UNDO.
DEF VAR LC_MaritalCode AS CHAR NO-UNDO.
DEF VAR LC_Name        AS CHAR NO-UNDO.
DEF VAR Ld_Date        AS DATE NO-UNDO.
DEF VAR cDate AS CHAR NO-UNDO.
DEF VAR cFinalMailMerge AS CHAR NO-UNDO.
DEF VAR cGroupName AS CHAR NO-UNDO.
DEF VAR cAgent AS CHAR NO-UNDO.

{incl\Sysvar.i}
{incl\GetProg.i}
{incl\WordDef3.i}
{incl\WordMail2.i}

IF PC_OutputFile = "" THEN DO:
   PC_OutputFile = "c:\ims\" + CAPS(GC_CoDir) + "-PINFormMailMerge.doc".
END.
ASSIGN cAgent = (IF PC_Agent BEGINS " G/" THEN "" ELSE PC_Agent)
    cFinalMailMerge = PC_OutputFile
    LC_WordCaption  = "Caption"
    LC_DocName    = GetProgram("util\excel\" + GC_CoDir + "-UpdatePINForm-" + PC_Lang + ".doc", GL_Develop).
OS-COPY VALUE(LC_DocName) VALUE("c:\ims\" + CAPS(GC_CoDir) + "-PINForm.doc").
ASSIGN LC_DocName = "c:\ims\" + CAPS(GC_CoDir) + "-PINForm.doc"
    LC_DataFileName = "C:\ims\Test.txt"
    LC_MaritalDesc  = "Single,Married,Divorced,Widow(er),Separated,Unknown"
    Lc_MaritalCode  = "1,2,3,4,5,9".

  FOR EACH T-PIN WHERE T-PIN.Printed = NO,
      EACH PERSONS WHERE Persons.Pin = T-Pin.Pin NO-LOCK :
      FIND T-Persons WHERE T-Persons.Pin = Persons.Pin NO-LOCK NO-ERROR.
      IF AVAIL T-Persons THEN NEXT.
      IF Persons.Dob_Year = 0 THEN DO:
         cDate = "Unknown".
      END.
      ELSE DO: 
         IF PERSONS.DOB_Month = 0 THEN DO:
            cDate = "___ / ___ / " + STRING(PERSONS.DOB_Year, "9999").
         END.
         ELSE DO:
            IF PERSONS.DOB_Day = 0 THEN DO:
               cDate = "___ / " + STRING(PERSONS.DOB_Month, "99") + " / " + STRING(PERSONS.DOB_Year, "9999").
            END.
            ELSE DO:
               cDate = STRING(PERSONS.DOB_Day, "99") + " / " + STRING(PERSONS.DOB_Month, "99") + " / " + STRING(PERSONS.DOB_Year, "9999").
            END.
         END.
      END.
      CREATE T-Persons.
      ASSIGN T-Persons.Pin          = Persons.Pin       
             T-Persons.Per_Title    = Persons.Per_TITLE     
             T-Persons.FirstName    = Persons.FirstName 
             T-Persons.Father       = Persons.Father    
             T-Persons.Family       = Persons.Family    
             T-Persons.Maiden       = Persons.Maiden    
             T-Persons.DOB          = cDate    
             T-Persons.Mobile       = Persons.Mobile    
             T-Persons.email        = Persons.email  
             T-Persons.Marital      = ENTRY(LOOKUP(Persons.Marital,LC_MaritalCode),LC_MaritalDesc)
             T-Persons.Name         = (IF T-PIN.GivenTo <> "" 
                                          THEN ""
                                          ELSE (Persons.Per_Title + " ")) + 
                                      Persons.FirstName + " " + Persons.Father 
                                      + (IF Persons.Father <> "" THEN " " ELSE "") +
                                      Persons.Family + CHR(9) + "P# " + STRING(Persons.Pin).
      IF T-PIN.GivenTo <> "" THEN DO:
         FIND B-PERSONS WHERE B-PERSONS.PIN = INTEGER(T-PIN.GivenTo) NO-LOCK NO-ERROR.
         IF AVAILABLE B-PERSONS THEN DO:
            ASSIGN cGroupName = B-PERSONS.Per_Title + "" + B-PERSONS.FirstName + CHR(9) + "P# " + TRIM(STRING(B-PERSONS.PIN)) + 
                                CHR(10) + CHR(10).
            IF T-PIN.MemberPIN > 0 THEN DO:
               FIND B-PERSONS WHERE B-PERSONS.PIN = T-PIN.MemberPIN NO-LOCK NO-ERROR.
               IF AVAILABLE B-PERSONS THEN DO:
                  cGroupName = cGroupName + 
                               CHR(9) + "Member Name: " + B-PERSONS.FirstName + " " + B-PERSONS.Father 
                                          + (IF B-PERSONS.Father <> "" THEN " " ELSE "") +
                                          B-PERSONS.Family + CHR(9) + "P# " + STRING(B-PERSONS.Pin) + CHR(10).
               END.
            END.
                T-Persons.NAME =  cGroupName + 
                                 CHR(9) + "Requesting Data about: " + T-Persons.NAME.
         END.
      END.
      ASSIGN T-PIN.Printed = YES
             T-PIN.DatePrinted = TODAY.

      FIND Profession WHERE Profession.Prof_code = Persons.Prof_code NO-LOCK NO-ERROR.
      IF AVAIL Profession  THEN DO:
         T-Persons.Profession   = Profession.Prof_Desc.
      END.
          
      FIND Address WHERE Address.Pin = Persons.Pin 
                     AND Address.Adr_Seq = Persons.COL_Adr NO-LOCK NO-ERROR.
      IF NOT AVAIL Address  THEN DO:
          FIND FIRST Address WHERE Address.Pin = Persons.Pin NO-LOCK NO-ERROR.
          IF NOT AVAIL Address  THEN NEXT.
      END.
      ASSIGN T-Persons.AdrLine1     = Address.Adr_Line1  
             T-Persons.AdrLine2     = Address.Adr_Line2  
             T-Persons.AdrLine3     = Address.Adr_Line3 
             T-Persons.PhoneNo      = Address.Adr_Phone[1] + (IF Address.Adr_Phone[2] <> "" THEN " " + Address.Adr_Phone[2] ELSE "")
                                      + (IF Address.Adr_Phone[3] <> "" THEN " " + Address.Adr_Phone[3] ELSE "")
             T-Persons.Fax          = Address.Adr_Fax[1] +  (IF Address.Adr_Fax[2] <> "" THEN " " + Address.Adr_Fax[2] ELSE "") 
                                      +  (IF Address.Adr_Fax[3] <> "" THEN " " + Address.Adr_Fax[3] ELSE "")
             T-Persons.POBox        = Address.Adr_PoBox.
      FIND Location WHERE Location.Loc_Code = Address.Loc_Code NO-LOCK NO-ERROR.
      IF AVAIL Location THEN DO:
             ASSIGN T-Persons.Location     = Location.Latin_Name .
             IF Location.Loc_Code BEGINS "0" THEN
                  T-Persons.Country = "Lebanon".
             ELSE DO: 
                 FIND Codes WHERE Codes.Tbl_Name = "_Countries"
                              AND Codes.CODE     = TRIM(SUBSTR(Location.Loc_Code,2,4)) NO-LOCK NO-ERROR.
                 IF AVAIL Codes  THEN 
                     ASSIGN T-Persons.Country = Codes.Eng_Full.
             END.

      END.
      ASSIGN T-Persons.ActiveBrList = " - A/Br: " +
                         (IF TRIM(T-PIN.ActiveBrList) <> "" 
                             THEN (REPLACE(T-PIN.ActiveBrList, ",", "  "))
                             ELSE "None").
             /*T-Persons.Region       = Persons.Region    
             T-Persons.Country      = Persons.Country    */

  END. /*for each */
  
  OUTPUT TO VALUE(LC_DataFileName).
    EXPORT DELIMITER "," "Title" "FirstName" "Father" "Family" "Pin" "Name" "Maiden" "DOB" "Marital" "Profession"
                       "PhoneNo" "Fax" "Mobile" "email" "AdrLine1" "AdrLine2" "AdrLine3" "Location" "Region" 
                       "Country" "POBox" "Agent" "ABrList".
    FOR EACH T-Persons NO-LOCK :
        EXPORT DELIMITER "," T-Persons.Per_Title  T-Persons.FirstName T-Persons.Father    T-Persons.Family     
                             T-Persons.Pin        T-Persons.NAME T-Persons.Maiden     T-Persons.DOB        T-Persons.Marital    
                             T-Persons.Profession T-Persons.PhoneNo    T-Persons.Fax        T-Persons.Mobile     
                             T-Persons.email      T-Persons.AdrLine1   T-Persons.AdrLine2   T-Persons.AdrLine3   
                             T-Persons.Location   T-Persons.Region     T-Persons.Country    T-Persons.POBox
                             cAgent T-Persons.ActiveBrList  .

    END.
  OUTPUT CLOSE.
  
  ASSIGN    cDocument      =  lc_DocName   /*name of Original word document */ 
            cDataFile      =  lc_DataFileName  /*that holds the info */
            cMailMergeFile =  cFinalMailMerge  /* "c:\myDOcuments\mergemail1.DOc"*/
            cHeaderFile    = LC_Header
            cHeaderFields  = "" /*can be empty */ 
            CMAILSUBJECT   = ""
            cMailDestination = 0. /*(IF send_by = "Mail" OR send_by = "Only Mail" THEN 0 else  2).*/

  RUN MSWORd(cDocument,          /* Main DOcument */
             cHeaderFile,       /* File to use foR Header DOcument */
             cHeaderFields,     /* Fields In this Header DOcument */
             cDataFile,         /* File that holds all the data */
             cMailMergeFile,    /* File to hold new mail merge Document */
             LC_WORdCaption ,
             cmailsubject,
             cMailDestination).

RETURN "".
