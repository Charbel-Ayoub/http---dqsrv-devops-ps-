/* File: incl\MakeRep.i     */

DO TRANSACTION:
   IF GL_DEVELOP AND 
      NOT CAN-FIND(REPORTS WHERE REPORTS.Rep_Name = {&REP_NAME}) THEN DO:
      CREATE REPORTS.
      ASSIGN REPORTS.Rep_Name      = {&REP_NAME}
             REPORTS.Nbr_Reports   = 1
             REPORTS.Page_Length   = {&PAGE_LENGTH}
             REPORTS.Page_Width    = {&PAGE_WIDTH}
             REPORTS.Path_Name     = {&PATH_NAME}
             REPORTS.Prog_Name     = {&PROG_NAME}
             REPORTS.Rep_Desc[1]   = {&REP_DESC}
             REPORTS.Rep_Scope     = "{&REP_SCOPE}"
             REPORTS.Rep_Table     = "{&REP_TABLE}"
             REPORTS.Rep_Temp      = {&REP_TEMP}
             REPORTS.Rep_Type      = {&REP_TYPE}.
      IF NOT CAN-FIND(ACCESS WHERE ACCESS.Module = "Reports-SA"
                               AND ACCESS.Button = {&REP_NAME}) THEN DO:
         CREATE ACCESS.
         ASSIGN ACCESS.Module      = "REPORTS-SA"
                ACCESS.Button      = {&REP_NAME}
                ACCESS.Button_Desc = {&REP_DESC}
                ACCESS.Level       = 1
                ACCESS.Users       = "*".
      END.
   END.
END.

/*EOF incl\MakeRep.i */
