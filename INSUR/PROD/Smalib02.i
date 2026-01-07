/* *************************************************************************    
       File: insur\prod\SMALIB02.i
    Purpose: Same as SMALIB01.i but used for BATCH Processing therefore
             Replacing Widgets:PRIVATE-DATA with a String Variable.
             Library for all SMA programs based on Strategy Like MV or PA 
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
             GetItemValues      - Get Item's Loading & Premium Decimal 
                                  Values from TEMPSTR given the Section code.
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

DEF INPUT PARAMETER LH_Combo AS CHAR          NO-UNDO.
DEF INPUT PARAMETER PC_Value AS CHAR          NO-UNDO.
DEF INPUT PARAMETER PC_Mode  AS CHAR          NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_List AS CHAR    NO-UNDO.

DEF VAR   LC_Key             AS CHAR          NO-UNDO.
DEF VAR   LC_Val             AS CHAR          NO-UNDO.
DEF VAR   LD_Val             AS DEC           NO-UNDO.
DEF VAR   LI_Nbr             AS INT           NO-UNDO.
DEF VAR   i                  AS INT           NO-UNDO.

    ASSIGN LC_Key = LH_Combo.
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

       ASSIGN PC_List = LC_Key + "|" + TEMPSTR.T-Value + "|" + LC_Val + "|" +
                                      T-CodList + "|" + T-ValList + "|" +
                                      TRIM(STRING(LI_WORK,">>9")).
    END.
    ELSE DO:
       ASSIGN PC_List = LC_Key + "|" + PC_Value + "||||0".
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

DEF INPUT PARAMETER LH_Widget AS CHAR          NO-UNDO.
DEF INPUT PARAMETER PC_Value  AS CHAR          NO-UNDO.
DEF INPUT PARAMETER PC_Mode   AS CHAR          NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PC_List AS CHAR     NO-UNDO.

DEF VAR   LC_Key             AS CHAR          NO-UNDO.
DEF VAR   LC_Val             AS CHAR          NO-UNDO.
DEF VAR   LD_Val             AS DEC           NO-UNDO.
DEF VAR   LI_Nbr             AS INT           NO-UNDO.
DEF VAR   i                  AS INT           NO-UNDO.

    ASSIGN LC_Key = LH_Widget.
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

       ASSIGN PC_List = LC_Key + "|" + TEMPSTR.T-Value + "|" + LC_Val + "|" +
                                        T-CodList + "|" + T-ValList + "|" +
                                       TRIM(STRING(LI_WORK,">>9")).
    END.
    ELSE DO:
       ASSIGN PC_List = LC_Key + "|" + PC_Value + "||||0".
       RETURN "ERROR".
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

