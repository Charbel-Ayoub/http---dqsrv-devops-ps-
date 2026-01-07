/*
     File: incl\tabSecur.i
  Purpose: create module record for the  tabs programs.

*/
        FIND MODULES WHERE MODULES.Module = LC_MODULE NO-LOCK NO-ERROR.
        IF NOT AVAILABLE MODULES THEN DO:
            CREATE MODULES.
           ASSIGN MODULES.Module        = LC_MODULE
                  MODULES.Module_Desc   = "*** " + LC_MODULE
                  MODULES.Pathname      = "lib\"
                  MODULES.Program       = "NotYet.p"
                  MODULES.Author        = "999"
                  MODULES.Module_Status = 1
                  MODULES.Installed     = TODAY.
          &IF DEFINED(UIB_is_Running) NE 0 &THEN
/*            ASSIGN MODULES.Pathname = ""                   */
/*                   MODULES.Program  = LC(LC_MODULE) + ".w" */
          &ENDIF
        END.

        FIND ACCESS WHERE ACCESS.Module = LC_MODULE
                      AND ACCESS.Button = "VIEW" NO-LOCK NO-ERROR.
        IF AVAILABLE ACCESS THEN
           
           SECURITY-CHECK:
           DO:
              /* Security Check */
              IF GL_DEVELOP THEN DO:
                 LC_RESULT = "1,N".
                 LEAVE SECURITY-CHECK.
              END.
              LC_RESULT = "0,N".
              IF GI_UserLevel < ACCESS.Level OR
                 NOT CAN-DO(ACCESS.Users, GC_UserID) 
                 THEN LEAVE SECURITY-CHECK.

              IF NOT CAN-DO(ACCESS.Units, GC_UserDept) THEN DO:
                 /*** Does user have access Thru his UnitsList? ***/
                 LC_RESULT = "0".
                 IF GC_UserUnits = "*"  THEN LC_RESULT = "1".
                 ELSE 
                    IF GC_UserUnits <> "" THEN 
                       CHECK-DEPTS:
                       DO LC_SEC_i = 1 TO NUM-ENTRIES(GC_UserUnits):
                          lc_Dept = ENTRY(LC_SEC_i, GC_UserUnits).
                          IF CAN-DO(ACCESS.Units, lc_Dept) THEN DO:
                             LC_RESULT = "1".
                             LEAVE CHECK-DEPTS.
                          END.
                       END.
              END.
              ELSE LC_RESULT = "1".
              
              LC_RESULT = LC_RESULT + "," + 
                          (IF ACCESS.Log_Event THEN "Y" ELSE "N") +
                          ACCESS.Password.
           END.

        ELSE DO:
            LC_RESULT = "1,N".
            IF YES OR
               GL_Develop THEN DO:
                CREATE ACCESS.
               ASSIGN ACCESS.Module       = LC_MODULE
                      ACCESS.Button       = "VIEW"
                      ACCESS.Button_Desc  = "Menu Access"
                      ACCESS.Calls_Module = ""
                      ACCESS.Level        = 1
                      ACCESS.Log_Event    = no
                      ACCESS.Password     = ""
                      ACCESS.Units        = "*"
                      ACCESS.Users        = "*".
            END.
        END.
