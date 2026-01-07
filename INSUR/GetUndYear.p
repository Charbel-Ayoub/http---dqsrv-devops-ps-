/*   File: insur\GetUndYear.p
  Purpose: Get Policy U/Year based on Related Product's PRODRI
           Note that the Main Class of Business defines the
           Und.Year which must be Validated with all
           remaining Classes to be the Same.
*/
DEF INPUT  PARAMETER PC_Product   AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PD_IssueDate AS DATE NO-UNDO.
DEF INPUT  PARAMETER PD_Inception AS DATE NO-UNDO.
DEF INPUT  PARAMETER LL_Msg       AS LOG NO-UNDO.
DEF INPUT-OUTPUT PARAMETER PI_UndYr     AS INT  NO-UNDO.

DEF VAR iIssueYear AS INT NO-UNDO.
DEF VAR iIncYear   AS INT NO-UNDO.
DEF VAR iUndYear   AS INT NO-UNDO.

DEF VAR dExpiry  AS DATE NO-UNDO.
DEF VAR LC_Work  AS CHAR NO-UNDO.
DEF VAR LL_Work  AS LOG  NO-UNDO.
DEF VAR LL_Error AS LOG  NO-UNDO.
DEF VAR LI_Error AS INT  NO-UNDO.
DEF VAR LC_Warning AS CHAR NO-UNDO.
DEF VAR LL_Warning AS LOG  NO-UNDO.
DEF VAR LI_Warning AS INT  NO-UNDO.

DEF BUFFER B-RIPATH FOR RIPATH.

FIND PRODRI WHERE PRODRI.Product = PC_Product
              AND PRODRI.OrderNo = 1 NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODRI THEN RETURN "NO-MAIN-RI".

FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code
                    AND RIPATH.Path_Date <= PD_IssueDate NO-LOCK NO-ERROR.
IF NOT AVAILABLE RIPATH THEN DO: 
    IF LL_Msg THEN DO:
        MESSAGE "Could Not Find R/I Path for Class:" TRIM(PRODRI.Class_Code) SKIP(1)
                "To Accomodate the Business Based on its Issue Date:" STRING(PD_IssueDate, "99/99/9999") SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
    END.
    RETURN "ERROR".
END.
ASSIGN iIssueYear = RIPATH.Und_Year.
FIND B-RIPATH WHERE B-RIPATH.Class_Code = PRODRI.Class_Code
                AND B-RIPATH.Path_Seq = RIPATH.Path_Seq + 1 NO-LOCK NO-ERROR.
IF AVAILABLE B-RIPATH THEN DO:
   dExpiry = B-RIPATH.Path_Date - 1.
END.
ELSE DO:
    dExpiry = DATE(MONTH(RIPATH.Path_Date), 
                   DAY(RIPATH.Path_Date), 
                   YEAR(RIPATH.Path_Date) + 1) - 1.
END.
IF dExpiry < PD_IssueDate THEN DO:
   IF LL_Msg THEN DO:
       MESSAGE "R/I Path:" TRIM(RIPATH.Class_Code) + "-" + STRING(RIPATH.Path_Seq, "999") 
               "Expires on:" STRING(dExpiry,"99/99/9999") SKIP(1)
               "It Cannot Accomodate a Business Issued on:" STRING(PD_IssueDate, "99/99/9999") SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
   END.
   RETURN "ERROR".
END.

FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code
                    AND RIPATH.Path_Date <= PD_Inception NO-LOCK NO-ERROR.
IF NOT AVAILABLE RIPATH THEN DO:
    IF LL_Msg THEN DO:
        MESSAGE "Could Not Find R/I Path for Class:" TRIM(PRODRI.Class_Code) SKIP(1)
                "To Accomodate the Business Based on its Inception Date:" STRING(PD_IssueDate, "99/99/9999") SKIP(1)
           VIEW-AS ALERT-BOX ERROR.
    END.
    RETURN "ERROR".
END.
ASSIGN iIncYear = RIPATH.Und_Year.
FIND B-RIPATH WHERE B-RIPATH.Class_Code = PRODRI.Class_Code
                AND B-RIPATH.Path_Seq = RIPATH.Path_Seq + 1 NO-LOCK NO-ERROR.
IF AVAILABLE B-RIPATH THEN DO:
   dExpiry = B-RIPATH.Path_Date - 1.
END.
ELSE DO:
    dExpiry = DATE(MONTH(RIPATH.Path_Date), 
                   DAY(RIPATH.Path_Date), 
                   YEAR(RIPATH.Path_Date) + 1) - 1.
END.
IF dExpiry < PD_Inception THEN DO:
   IF LL_Msg THEN DO:
       MESSAGE "R/I Path:" TRIM(RIPATH.Class_Code) + "-" + STRING(RIPATH.Path_Seq, "999") 
               "Expires on:" STRING(dExpiry,"99/99/9999") SKIP(1)
               "It Cannot Accomodate a Business w/Inception:" STRING(PD_Inception, "99/99/9999") SKIP(1)
          VIEW-AS ALERT-BOX ERROR.
   END.
   RETURN "ERROR".
END.

ASSIGN iUndYear = iIssueYear.
IF iIncYear <> iIssueYear THEN DO:
   ASSIGN LC_Work = (IF PI_UndYr = iIssueYear THEN "1"
                        ELSE (IF PI_UndYr = iIncYear 
                                 THEN "2"
                                 ELSE "3"))
          LL_Work = NO.
   IF LC_Work = "3" THEN PI_UndYr = 0.
   RUN util\InpRadio.w ("23",
                        "Please Select Underwriting Year to use...",
                        (STRING(iIssueYear, "9999") + " Based on Issue Date: " + STRING(PD_IssueDate, "99/99/9999") + "," +
                         STRING(iIncYear,   "9999") + " Based on Inception: "  + STRING(PD_Inception, "99/99/9999") + "," +
                         "Cancel|1,2,3"),
                        ("Issue and Inception Dates Result in the Business being Possibly Accomodated by TWO (2) Different Underwriting Years." + CHR(10) + 
                         "Please Select Underwriting which must be Considered for the Policy you are Writing."),
                        INPUT-OUTPUT LC_Work,
                        INPUT-OUTPUT LL_Work).
   IF LL_Work OR
      LC_Work = "3" THEN DO:
      MESSAGE "No Underwriting Year was Selected!" SKIP(1)
              "Operation will be Cancelled based on your Request." SKIP(1)
         VIEW-AS ALERT-BOX WARNING.
      RETURN "ERROR".
   END.
   IF LC_Work = "2" THEN DO:
      ASSIGN iUndYear = iIncYear.
   END.
END.

FIND PRODUCT WHERE PRODUCT.Product = PC_Product NO-LOCK NO-ERROR.
IF NOT AVAILABLE PRODUCT THEN RETURN "NO-PRODUCT".
IF PRODUCT.Group_Pol = NO THEN DO:
    ASSIGN LL_Error = NO   LL_Warning = NO
           LI_Error = 0    LI_Warning = 0
           LC_Work  = "".
    FOR EACH PRODRI WHERE PRODRI.Product =  PC_Product
                      AND PRODRI.OrderNo > 1 NO-LOCK:
        IF NOT CAN-FIND (FIRST PRODTMPL WHERE PRODTMPL.Class_Code = PRODRI.Class_Code
                                          AND PRODTMPL.Product = PRODRI.Product
                                          AND PRODTMPL.Str_No = PRODUCT.Prod_Str NO-LOCK)
            THEN NEXT.
        FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code
                            AND RIPATH.Path_Date <= PD_IssueDate NO-LOCK NO-ERROR.
        IF NOT AVAILABLE RIPATH THEN DO:
           ASSIGN LI_Error = LI_Error + 1
                  LC_Work  = LC_Work + chr(10) + 
                             TRIM(STRING(LI_Error)) + "- " + PRODRI.Class_Code + " R/I Path Not Found based on Issue Date!".
                  LL_Error = YES.
           NEXT.
        END.
        ASSIGN iIssueYear = RIPATH.Und_Year.
        FIND B-RIPATH WHERE B-RIPATH.Class_Code = PRODRI.Class_Code
                        AND B-RIPATH.Path_Seq = RIPATH.Path_Seq + 1 NO-LOCK NO-ERROR.
        IF AVAILABLE B-RIPATH THEN DO:
           dExpiry = B-RIPATH.Path_Date - 1.
        END.
        ELSE DO:
           dExpiry = DATE(MONTH(RIPATH.Path_Date), 
                          DAY(RIPATH.Path_Date), 
                          YEAR(RIPATH.Path_Date) + 1) - 1.
        END.
        IF dExpiry < PD_IssueDate THEN DO:
           ASSIGN LI_Error = LI_Error + 1
                  LC_Work  = LC_Work + chr(10) + 
                             TRIM(STRING(LI_Error)) + "- R/I Path: " + TRIM(PRODRI.Class_Code) + "-" + STRING(RIPATH.Path_Seq,"999") +
                             " Expires on: " + STRING(dExpiry,"99/99/9999") + " Prior to Issue Date!".
                  LL_Error = YES.
           NEXT.
        END.

        FIND FIRST RIPATH WHERE RIPATH.Class_Code = PRODRI.Class_Code
                            AND RIPATH.Path_Date <= PD_Inception NO-LOCK NO-ERROR.
        IF NOT AVAILABLE RIPATH THEN DO:
           ASSIGN LI_Error = LI_Error + 1
                  LC_Work  = LC_Work + chr(10) + 
                             TRIM(STRING(LI_Error)) + "- " + PRODRI.Class_Code + " R/I Path Not Found based on Inception!".
                  LL_Error = YES.
           NEXT.
        END.
        ASSIGN iIncYear = RIPATH.Und_Year.
        FIND B-RIPATH WHERE B-RIPATH.Class_Code = PRODRI.Class_Code
                        AND B-RIPATH.Path_Seq = RIPATH.Path_Seq + 1 NO-LOCK NO-ERROR.
        IF AVAILABLE B-RIPATH THEN DO:
           dExpiry = B-RIPATH.Path_Date - 1.
        END.
        ELSE DO:
           dExpiry = DATE(MONTH(RIPATH.Path_Date), 
                          DAY(RIPATH.Path_Date), 
                          YEAR(RIPATH.Path_Date) + 1) - 1.
        END.
        IF dExpiry < PD_Inception THEN DO:
           ASSIGN LI_Error = LI_Error + 1
                  LC_Work  = LC_Work + chr(10) + 
                             TRIM(STRING(LI_Error)) + "- " + PRODRI.Class_Code + "- R/I Path: " + STRING(RIPATH.Path_Seq,"999") +
                            " Expires Prior to Inception!".
                  LL_Error = YES.
           NEXT.
        END.
        IF iIncYear   = iUndYear OR
           iIssueYear = iUndYear THEN DO:
           NEXT.
        END.
        ELSE DO:
            ASSIGN LI_Warning = LI_Warning + 1
                   LC_Warning  = LC_Warning + chr(10) + 
                                 TRIM(STRING(LI_Warning)) + "- Business Can be Ceded to: " + PRODRI.Class_Code + 
                                                            (IF iIncYear = iIssueYear
                                                                THEN (" U/Year:" + STRING(iIncYear, "9999")) 
                                                                ELSE (" U/Years: " + STRING(iIssueYear, "9999") + " OR " + STRING(iIncYear, "9999"))) +
                                 ", Which is Different From Main R/I Path U/Year: " + STRING(iUndYear, "9999")
                   LL_Warning = YES.
            NEXT.
        END.
    END.
    IF LL_Error THEN DO:
       IF LL_Msg THEN DO:
           MESSAGE "The Following ERRORS were Found:" SKIP
                   LC_Work SKIP(1)
              VIEW-AS ALERT-BOX ERROR.
       END.
       PI_UndYr = 0.
       RETURN "ERROR".
    END.
    IF LL_Warning THEN DO:
       IF LL_Msg THEN DO:
           MESSAGE "The Following WARNINGS were Found:" SKIP
                   LC_Warning SKIP(1)
              VIEW-AS ALERT-BOX WARNING.
       END.
    END.
END.
PI_UndYr = iUndYear.
RETURN "".
