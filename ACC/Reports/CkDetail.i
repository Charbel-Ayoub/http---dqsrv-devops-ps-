/*   File: acc\reports\CkDetail.i
  Purpose: Print Check Details
*/
DEF VAR LC_Filter    AS CHAR  NO-UNDO.
DO WITH FRAME MAIN-FRAME:
    ASSIGN LC_Program = GetProgram("acc\reports\accrep.prl", GL_Develop)
           LC_Filter  = "CFLOWDET.CFYEAR = " + STRING(CFLOWDET.CFYEAR,"9999") + 
                        " AND CFLOWDET.CFDocNo = " + STRING(CFLOWDET.CFDocNo,"99999999999").
    IF GL_Develop OR GC_UserID = "Nabil" THEN DO:
       MESSAGE "Printing From:" SKIP(1)
               " - Library:" LC_Program SKIP
               " - Filter:"  LC_Filter. 
    END.
    /* Call Report Engine Here */
    IF GL_NetWork THEN DO: 
       RUN util\R-Print.w (LC_Program,      /* Library Name */
                           "Check_Details", /* Report Name */
                           "Checks Details Printing...",
                           "O",           /* Override Filter */
                           LC_Filter,     /* Filter */
                           "",            /* Parameters */
                           0).            /* #Copies */
    END.
END.
RETURN "".
