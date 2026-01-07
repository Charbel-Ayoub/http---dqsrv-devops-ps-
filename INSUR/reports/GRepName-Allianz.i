/*   File: insur\reports\GRepName.i
*/
DEF INPUT  PARAMETER PC_DocType    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_WordDoc    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_Product    AS CHAR NO-UNDO.
DEF INPUT  PARAMETER PC_DocLang    AS CHAR NO-UNDO.
DEF OUTPUT PARAMETER PC_RepName    AS CHAR NO-UNDO.
DEF VAR LC_Report  AS CHAR NO-UNDO.
DO WITH FRAME MAIN-FRAME:
   PC_RepName = "***".
   CASE PC_WordDoc:
        WHEN "ACCBUS" THEN DO:
             ASSIGN LC_Program = GetProgram("insur\reports\Allianz-AccBus" + PC_DocLang + ".prl", GL_Develop)
                    LC_Report  = "AccPol".
        END.
        WHEN "POLCANCE" OR
        WHEN "POLCANCF" OR 
        WHEN "POLCANCA" THEN DO:
             ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                    LC_Report  = "CancellationForm".
        END.
        WHEN "NTENDE" OR
        WHEN "NTENDF" OR
        WHEN "NTENDA" OR
        WHEN "POLEND" THEN DO:
             ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                    LC_Report  = "NTEndorsement".
        END.
        WHEN "FACPLAC" THEN DO:
             ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                    LC_Report  = "Facultative_Reinsurance".
        END.
        WHEN "PRMRCPT" THEN DO:
             ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                    LC_Report  = "DueFrom".
        END.
       WHEN "VIGNETTEE" OR
       WHEN "VIGNETTEF" THEN DO:
           ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                  LC_Report  = "Vignette".
       END.
        OTHERWISE DO:
             IF PC_DocType = "ID" THEN DO:
                ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                       LC_Report  = PC_WordDoc
                       PC_RepName = PC_DocType + "|" + LC_Program + "|" + LC_Report.
                RETURN "".
             END.
             FIND PRODUCT WHERE PRODUCT.Product = PC_Product NO-LOCK NO-ERROR.
             IF NOT AVAILABLE PRODUCT THEN RETURN "ERROR".
             IF PRODUCT.SAR_Code = "" OR
                NUM-ENTRIES(PRODUCT.SAR_Code,"|") <> 2 THEN DO:
                ASSIGN LC_Program = GetProgram("insur\reports\Allianz-Reports" + PC_DocLang + ".prl", GL_Develop)
                       LC_Report  = "GenPolicy".
             END.
             ELSE DO:
                ASSIGN LC_Work    = "insur\reports\Allianz-" + ENTRY(1,PRODUCT.SAR_Code,"|") + PC_DocLang + ".prl"
                       LC_Program = GetProgram(LC_Work, GL_Develop)
                       LC_Report  = ENTRY(2,PRODUCT.SAR_Code,"|").
             END.    
        END.
   END CASE.
   ASSIGN PC_RepName = PC_DocType + "|" + LC_Program + "|" + LC_Report.
END.
RETURN "".
