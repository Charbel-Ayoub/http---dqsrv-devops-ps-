/* *************************************************************************    
       File: insur\prod\SMALIB01.i
    Purpose: Library for all SMA programs based on Strategy Like MV or PA 
             and USING COMBO-BOX, RADIO-SET, TOGGLE BOX and FILL-IN
      Notes: This library deals with Screen Objects and handles their
             PRIVATE-DATA as following:
             a) PRIVATE-DATA Structure: 
                Entry# Description
                ------ ----------- 
                  1    Table-Key/Section Code originally PUT by Programmer
                  2    Runtime Value Code
                  3    Loading/Premium Runtime Value
                  4    Codes List
                  5    Values List (Loadings/Premiums)
                  6    Order of Runtime Value Code in Codes List

 Procedures: Name               Purpose
             ------------       -------
             ListItems          - Load COMBO-BOX List Items from TEMPSTR and
                                  Initialize COMBO-BOX PRIVATE-DATA and SCREEN-VALUE 
                                  to Passed VALUE using a Passed MODE.
             OtherWidget        - Load FILL-IN or RADIO-SET Objects Values from TEMPSTR 
                                  and Initialize their PRIVATE-DATA and SCREEN-VALUE 
                                  to Passed VALUE using a Passed MODE.
             CBUpdate           - ON VALUE-CHANGED OF a COMBO-BOX Widget.
             RadioUpdate        - ON VALUE-CHANGED of a RADIO-SET Widget.
             ToggleUpdate       - ON VALUE-CHANGED of a TOGGLE-BOX Widget.
             DecFill-inUpdate   - ON LEAVE OF a DECIMAL FILL-IN Widget
             GetItemValues      - Get Item's Loading & Premium Decimal 
                                  Values from TEMPSTR given the Section code.
             SetCombo           - Set COMBO-BOX Screen-Value based on ENTRY# 6 of
                                  its PRIVATE-DATA.
             
************************************************************************* */

/* ***********************************************************
     Purpose: Load COMBO-BOX List Items from TEMPSTR and
              Initialize COMBO-BOX PRIVATE-DATA and SCREEN-VALUE 
              to Passed VALUE using a Passed MODE.
  Parameters: INPUT  COMBO-BOX:Handle
              INPUT  PC_Value   - Initial CHAR Value usually from file
              INPUT  PC_Mode    - "V"   Find EXACT Value in List, or
                                  "R"   Scan List as a Range.
        Note: Refer to PRIVATE-DATA Structure at Top of this file.
  ********************************************************* */
PROCEDURE ListItems:

DEF INPUT PARAMETER LH_Combo AS WIDGET-HANDLE NO-UNDO.
DEF INPUT PARAMETER PC_Value AS CHAR          NO-UNDO.
DEF INPUT PARAMETER PC_Mode  AS CHAR          NO-UNDO.

DEF VAR   LC_Key             AS CHAR          NO-UNDO.
DEF VAR   LC_Val             AS CHAR          NO-UNDO.
DEF VAR   LD_Val             AS DEC           NO-UNDO.
DEF VAR   LI_Nbr             AS INT           NO-UNDO.
DEF VAR   i                  AS INT           NO-UNDO.

    ASSIGN LC_Key = LH_Combo:PRIVATE-DATA
           LH_Combo:DELIMITER    = "|".
    FIND TEMPSTR WHERE TEMPSTR.T-Section = LC_Key NO-ERROR.
    IF AVAILABLE TEMPSTR THEN DO:
       IF PC_Mode = "V" THEN DO:    /* Find Exact Value */
          ASSIGN LI_Work = LOOKUP(PC_Value, TEMPSTR.T-CodList).
          IF LI_Work > 0
             THEN ASSIGN LC_Val = ENTRY(LI_Work, TEMPSTR.T-ValList)
                         LD_Val = DECIMAL(LC_Val)
                         TEMPSTR.T-Value = PC_Value.
             ELSE ASSIGN LC_Val = "0"
                         LD_Val = 0
                         TEMPSTR.T-Value = "".
       END.
       ELSE DO:        /* Scan List as a Range of Values to Find 1st > */
          ASSIGN LI_Nbr = NUM-ENTRIES(TEMPSTR.T-CodList)
                 LC_Val = "0"
                 TEMPSTR.T-Value = PC_Value.
          DO i = 1 TO LI_Nbr:
             IF PC_Value <= ENTRY(i,TEMPSTR.T-CodList) THEN DO:
                ASSIGN LC_Val  = ENTRY(i, TEMPSTR.T-ValList)
                       LI_Work = i.
                LEAVE.
             END.
          END.
          ASSIGN LD_Val = DECIMAL(LC_Val).
       END.
       IF TEMPSTR.T-Type = "Loading"
          THEN TEMPSTR.T-Loading = DECIMAL(LC_Val).
          ELSE TEMPSTR.T-Premium = DECIMAL(LC_Val).

       ASSIGN LH_Combo:LIST-ITEMS   = T-LblList
              LH_Combo:INNER-LINES  = MINIMUM(MAXIMUM(3, NUM-ENTRIES(T-LblList,"|")),10)
              LH_Combo:PRIVATE-DATA = LC_Key + "|" + TEMPSTR.T-Value + "|" + LC_Val + "|" +
                                      T-CodList + "|" + T-ValList + "|" +
                                      TRIM(STRING(LI_WORK,">>9")).
    END.
    ELSE DO:
       ASSIGN LH_Combo:LIST-ITEMS   = ""
              LH_Combo:PRIVATE-DATA = LC_Key + "|" + PC_Value + "||||0".
       RETURN "ERROR".
    END.
END PROCEDURE.

/* ***********************************************************
     Purpose: Load FILL-IN or RADIO-SET Objects Values from TEMPSTR 
              and Initialize their PRIVATE-DATA and SCREEN-VALUE 
              to Passed VALUE using a Passed MODE.
  Parameters: INPUT  COMBO-BOX:Handle
              INPUT  PC_Value   - Initial CHAR Value usually from file
              INPUT  PC_Mode    - "V"   Find EXACT Value in List, or
                                  "R"   Scan List as a Range.
        Note: Refer to PRIVATE-DATA Structure at Top of this file.
  ********************************************************* */
PROCEDURE OtherWidget:

DEF INPUT PARAMETER LH_Widget AS WIDGET-HANDLE NO-UNDO.
DEF INPUT PARAMETER PC_Value  AS CHAR          NO-UNDO.
DEF INPUT PARAMETER PC_Mode   AS CHAR          NO-UNDO.

DEF VAR   LC_Key             AS CHAR          NO-UNDO.
DEF VAR   LC_Val             AS CHAR          NO-UNDO.
DEF VAR   LD_Val             AS DEC           NO-UNDO.
DEF VAR   LI_Nbr             AS INT           NO-UNDO.
DEF VAR   i                  AS INT           NO-UNDO.

    ASSIGN LC_Key = LH_Widget:PRIVATE-DATA.
    FIND TEMPSTR WHERE TEMPSTR.T-Section = LC_Key NO-LOCK NO-ERROR.
    IF AVAILABLE TEMPSTR THEN DO:
       IF PC_Mode = "V" THEN DO:    /* Find Exact Value */
          ASSIGN LI_Work = LOOKUP(PC_Value, TEMPSTR.T-CodList).
          IF LI_Work > 0
             THEN ASSIGN LC_Val = ENTRY(LI_Work, TEMPSTR.T-ValList)
                         LD_Val = DECIMAL(LC_Val)
                         TEMPSTR.T-Value = PC_Value.
             ELSE ASSIGN LC_Val = "0"
                         LD_Val = 0
                         TEMPSTR.T-Value = "".
       END.
       ELSE DO:        /* Scan List as a Range of Values to Find 1st > */
          ASSIGN LI_Nbr = NUM-ENTRIES(TEMPSTR.T-CodList)
                 LC_Val = "0"
                 TEMPSTR.T-Value = PC_Value.
          DO i = 1 TO LI_Nbr:
             IF PC_Value <= ENTRY(i,TEMPSTR.T-CodList) THEN DO:
                ASSIGN LC_Val  = ENTRY(i, TEMPSTR.T-ValList)
                       LI_Work = i.
                LEAVE.
             END.
          END.
          ASSIGN LD_Val = DECIMAL(LC_Val).
       END.

       IF TEMPSTR.T-Type = "Loading"
          THEN TEMPSTR.T-Loading = DECIMAL(LC_Val).
          ELSE TEMPSTR.T-Premium = DECIMAL(LC_Val).

       ASSIGN LH_Widget:PRIVATE-DATA = LC_Key + "|" + TEMPSTR.T-Value + "|" + LC_Val + "|" +
                                        T-CodList + "|" + T-ValList + "|" +
                                       TRIM(STRING(LI_WORK,">>9")).
    END.
    ELSE DO:
       ASSIGN LH_Widget:PRIVATE-DATA = LC_Key + "|" + PC_Value + "||||0".
       RETURN "ERROR".
    END.
END PROCEDURE.

/* ***********************************************************
     Purpose: ON VALUE-CHANGED of a COMBO-BOX Widget 
  Parameters:  INPUT COMBO-BOX:Handle
        Note:  All COMBO-BOX work on EXACT Values,
                   No Scan is to be Considered here.
  ********************************************************* */
PROCEDURE CBUpdate:

DEF INPUT PARAMETER  LH_Combo AS WIDGET-HANDLE NO-UNDO.

DEF VAR LC_PData     AS CHAR NO-UNDO.
DEF VAR LC_Value     AS CHAR NO-UNDO.
DEF VAR LC_Code      AS CHAR NO-UNDO.
DEF VAR LD_Val       AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME: 
   /*MESSAGE LH_Combo:PRIVATE-DATA SKIP
           "Before". */
   ASSIGN LC_PData = LH_Combo:PRIVATE-DATA
          LC_Code  = LH_Combo:SCREEN-VALUE
          LI_Work  = MAXIMUM(LH_Combo:LOOKUP(LC_Code),1)
          LC_Code  = ENTRY(LI_Work,ENTRY(4,LC_PData,"|"))
          LC_Value = ENTRY(LI_Work,ENTRY(5,LC_PData,"|"))
          LC_WORK  = ENTRY(1,LC_PData,"|")         
          ENTRY(2, LC_PData, "|") = LC_Code
          ENTRY(3, LC_PData, "|") = LC_Value
          ENTRY(6, LC_PData, "|") = TRIM(STRING(LI_Work,">>9"))
          LH_Combo:PRIVATE-DATA = LC_PData.

   FIND TEMPSTR WHERE TEMPSTR.T-Section = LC_Work NO-ERROR.
   IF NOT AVAILABLE TEMPSTR THEN DO:
      MESSAGE "Not in Sync. with Strategy (a)" SKIP
              "[" LC_Work "] Not Found in Combo" SKIP
              "Label:" LH_Combo:LABEL SKIP
              "Name:"  LH_Combo:NAME SKIP
         VIEW-AS ALERT-BOX ERROR
        TITLE "Programming Error".
   END.
   ELSE DO:
      ASSIGN TEMPSTR.T-Value = LC_Code.
      IF TEMPSTR.T-Type = "Loading"
         THEN TEMPSTR.T-Loading = DECIMAL(LC_Value).
         ELSE TEMPSTR.T-Premium = DECIMAL(LC_Value).
   END.
   /*
   MESSAGE "Code:" LC_Code SKIP
           "Value:" LC_Value SKIP
           "Key:" LC_WORK SKIP
           LH_Combo:PRIVATE-DATA. */
END.  
END PROCEDURE.

/* ***********************************************************
     Purpose: ON VALUE-CHANGED of a RADIO-SET Widget 
  Parameters: INPUT RADIO-SET:Handle
        Note: All RADIO-SET work on EXACT Values,
                  No Scan is to be Considered here.
  ********************************************************* */
PROCEDURE RadioUpdate:

DEF INPUT PARAMETER  LH_Radio AS WIDGET-HANDLE NO-UNDO.

DEF VAR LC_PData     AS CHAR NO-UNDO.
DEF VAR LC_Value     AS CHAR NO-UNDO.
DEF VAR LC_Code      AS CHAR NO-UNDO.
DEF VAR LD_Val       AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME: 
   /* MESSAGE LH_Radio:PRIVATE-DATA SKIP
           "Before". */
   ASSIGN LC_PData = LH_Radio:PRIVATE-DATA
          LC_Code  = LH_Radio:SCREEN-VALUE
          LI_Work  = LOOKUP(LC_Code,ENTRY(4,LC_PData,"|"))
          LC_Code  = ENTRY(LI_Work,ENTRY(4,LC_PData,"|"))
          LC_Value = ENTRY(LI_Work,ENTRY(5,LC_PData,"|"))
          LC_WORK  = ENTRY(1,LC_PData,"|")         
          ENTRY(2, LC_PData, "|") = LC_Code
          ENTRY(3, LC_PData, "|") = LC_Value
          ENTRY(6, LC_PData, "|") = TRIM(STRING(LI_Work,">>9"))
          LH_Radio:PRIVATE-DATA = LC_PData.

   FIND TEMPSTR WHERE TEMPSTR.T-Section = LC_Work NO-ERROR.
   IF NOT AVAILABLE TEMPSTR THEN DO:
      MESSAGE "Not in Sync. with Strategy (b)" SKIP
              "[" LC_Work "] Not Found in Radio" SKIP
              "Label:" LH_Radio:LABEL SKIP
              "Name:"  LH_Radio:NAME SKIP
         VIEW-AS ALERT-BOX ERROR
        TITLE "Programming Error".
   END.
   ELSE DO:
      ASSIGN TEMPSTR.T-Value = LC_Code.
      IF TEMPSTR.T-Type = "Loading"
         THEN TEMPSTR.T-Loading = DECIMAL(LC_Value).
         ELSE TEMPSTR.T-Premium = DECIMAL(LC_Value).
   END.
   /*
   MESSAGE "Code:" LC_Code SKIP
           "Value:" LC_Value SKIP
           "Key:" LC_WORK SKIP
           LH_Radio:PRIVATE-DATA. */
END.  
END PROCEDURE.

/* ***********************************************************
     Purpose: ON VALUE-CHANGED of a TOGGLE-BOX Widget
  Parameters: INPUT TOGGLE:Handle
              INPUT PC_Code (Interpreted to a Code of the TOGGLE 
                             Logical Value)
        Note: All TOGGLE work on EXACT Values,
                  No Scan is to be Considered here.
  ********************************************************* */
PROCEDURE ToggleUpdate:

DEF INPUT PARAMETER  LH_Toggle AS WIDGET-HANDLE NO-UNDO.
DEF INPUT PARAMETER  PC_Code   AS CHAR          NO-UNDO.
 
DEF VAR LC_PData     AS CHAR NO-UNDO.
DEF VAR LC_Value     AS CHAR NO-UNDO.
DEF VAR LC_Code      AS CHAR NO-UNDO.
DEF VAR LD_Val       AS DEC  NO-UNDO.

DO WITH FRAME MAIN-FRAME: 
   /* MESSAGE LH_Toggle:PRIVATE-DATA SKIP
           "Before". */
   ASSIGN LC_PData = LH_Toggle:PRIVATE-DATA
          LC_Code  = PC_Code
          LI_Work  = LOOKUP(LC_Code,ENTRY(4,LC_PData,"|"))
          LC_Code  = ENTRY(LI_Work,ENTRY(4,LC_PData,"|"))
          LC_Value = ENTRY(LI_Work,ENTRY(5,LC_PData,"|"))
          LC_WORK  = ENTRY(1,LC_PData,"|")         
          ENTRY(2, LC_PData, "|") = LC_Code
          ENTRY(3, LC_PData, "|") = LC_Value
          ENTRY(6, LC_PData, "|") = TRIM(STRING(LI_Work,">>9"))
          LH_Toggle:PRIVATE-DATA = LC_PData.

   FIND TEMPSTR WHERE TEMPSTR.T-Section = LC_Work NO-ERROR.
   IF NOT AVAILABLE TEMPSTR THEN DO:
      MESSAGE "Not in Sync. with Strategy (c)" SKIP
              "[" LC_Work "] Not Found in Toggle" SKIP
              "Label:" LH_Toggle:LABEL SKIP
              "Name:"  LH_Toggle:NAME SKIP
         VIEW-AS ALERT-BOX ERROR
        TITLE "Programming Error".
   END.
   ELSE DO:
      ASSIGN TEMPSTR.T-Value = LC_Code.
      IF TEMPSTR.T-Type = "Loading"
         THEN TEMPSTR.T-Loading = DECIMAL(LC_Value).
         ELSE TEMPSTR.T-Premium = DECIMAL(LC_Value).
   END.

   /* MESSAGE "Code:" LC_Code SKIP
           "Value:" LC_Value SKIP
           "Key:" LC_WORK SKIP
           LH_Toggle:PRIVATE-DATA. */
END.    
END PROCEDURE.

/* ***********************************************************
     Purpose:  ON LEAVE OF DECIMAL FILL-IN Widget
  Parameters:  INPUT FILL-IN:Handle
               INPUT PC_Value STRING Format of FILL-IN VALUE
        Note:  All DECIMAL FILL-IN work on SCAN Values
                   So Scan is to be Considered here.
  ********************************************************* */
PROCEDURE DecFill-inUpdate:

DEF INPUT PARAMETER  LH_Fill-In AS WIDGET-HANDLE NO-UNDO.
DEF INPUT PARAMETER  PC_Value   AS CHAR          NO-UNDO.
 
DEF VAR LC_PData     AS CHAR NO-UNDO.
DEF VAR LC_Value     AS CHAR NO-UNDO.
DEF VAR LC_Code      AS CHAR NO-UNDO.
DEF VAR LD_Val       AS DEC  NO-UNDO.
DEF VAR LI_Nbr       AS INT  NO-UNDO.
DEF VAR i            AS INT  NO-UNDO.

DO WITH FRAME MAIN-FRAME: 
   /* MESSAGE LH_Fill-In:PRIVATE-DATA SKIP
           "Before". */
   ASSIGN LC_PData = LH_Fill-In:PRIVATE-DATA
          LC_Work  = ENTRY(1, LC_PData, "|").

   FIND TEMPSTR WHERE TEMPSTR.T-Section = LC_Work NO-ERROR.
   IF NOT AVAILABLE TEMPSTR THEN DO:
      MESSAGE "Not in Sync. with Strategy (d)" SKIP
              "[" LC_Work "] Not Found in Fill-in" SKIP
              "Label:" LH_Fill-In:LABEL SKIP
              "Name:"  LH_Fill-In:NAME SKIP
         VIEW-AS ALERT-BOX ERROR
        TITLE "Programming Error".
      RETURN "ERROR".
   END.
   ASSIGN LC_Code    = PC_Value
          LI_Nbr     = NUM-ENTRIES(TEMPSTR.T-CodList)
          LC_Value   = "0"
          TEMPSTR.T-Value = PC_Value.
   DO i = 1 TO LI_Nbr:
      IF PC_Value <= ENTRY(i,TEMPSTR.T-CodList) THEN DO:
         ASSIGN LC_Value = ENTRY(i, TEMPSTR.T-ValList)
                LI_Work  = i.
         LEAVE.
      END.
   END.
   ASSIGN LD_Val = DECIMAL(LC_Value)
          ENTRY(2, LC_PData, "|") = LC_Code
          ENTRY(3, LC_PData, "|") = LC_Value
          ENTRY(6, LC_PData, "|") = TRIM(STRING(LI_Work,">>9"))
          LH_Fill-In:PRIVATE-DATA = LC_PData.
   IF TEMPSTR.T-Type = "Loading"
      THEN TEMPSTR.T-Loading = DECIMAL(LC_Value).
      ELSE TEMPSTR.T-Premium = DECIMAL(LC_Value).

   /* MESSAGE "Code:" LC_Code SKIP
           "Value:" LC_Value SKIP
           "Key:" LC_WORK SKIP
           LH_Fill-In:PRIVATE-DATA. */
END.    
END PROCEDURE.

/* ***********************************************************
     Purpose: Get Item's Loading & Premium
  Parameters: INPUT  PC_Section
              OUTPUT PD_Loading
              OUTPUT PD_Premium
  ********************************************************* */
PROCEDURE GetItemValues:

  DEF INPUT  PARAMETER PC_Section  AS CHAR NO-UNDO.
  DEF OUTPUT PARAMETER PD_Loading  AS DEC  NO-UNDO.
  DEF OUTPUT PARAMETER PD_Premium  AS DEC  NO-UNDO.
  
  FIND TEMPSTR WHERE TEMPSTR.T-Section = PC_Section NO-LOCK NO-ERROR.
  IF AVAILABLE TEMPSTR THEN
     ASSIGN PD_Premium = T-Premium
            PD_Loading = T-Loading.
  ELSE DO:
     ASSIGN PD_Premium = 0
            PD_Loading = 0.
     RETURN "ERROR".
  END.
  RETURN "".
END PROCEDURE.

/* ***********************************************************
     Purpose: Set COMBO-BOX Screen-Value based on ENTRY# 6 of
              its PRIVATE-DATA.
  Parameters: INPUT  COMBO-BOX:Handle
  ********************************************************* */
PROCEDURE SetCombo:

DEF INPUT PARAMETER LH_Combo AS WIDGET-HANDLE NO-UNDO.

DO WITH FRAME MAIN-FRAME:
   LI_Work = INTEGER(ENTRY(6,LH_Combo:PRIVATE-DATA,"|")).
   /*MESSAGE LH_Combo:PRIVATE-DATA skip li_work SKIP .*/
   IF LI_Work = 0 THEN DO:
      LH_Combo:SCREEN-VALUE = ?.
   END.
   ELSE DO:
      LH_Combo:SCREEN-VALUE = LH_Combo:ENTRY(LI_Work).
   END.
END.  
END PROCEDURE.

