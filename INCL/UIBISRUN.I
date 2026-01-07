/* =======================================================================
         FILE: incl\UIBisRun.i
      PURPOSE: Initialize GLOBAL System Variables
               IF UIS_IS_RUNNING in order to Test Program from UIB.
   PARAMETERS: None
      RETURNS: 
==========================================================================*/
   RUN lib\DQ-LIB01.p PERSISTENT SET DQ-LIB1.
   FIND FIRST SYSENV NO-LOCK NO-ERROR.
   ASSIGN GI_UserLevel = 10
          GI_UserNo    = 001
          GI_CoPIN     = SYSENV.Co_PIN
          GC_CoNo      = "01"
          GC_CoName    = SYSENV.Co_Name 
          GC_CoDir     = SYSENV.Co_Dir 
          GC_Agency    = (IF LOOKUP(SYSENV.Co_Dir,"SNA,NISR") > 0 THEN "000" ELSE "001")
          GC_UserDept  = "11"
          GC_UserUnits = "*"
          GC_UserID    = "Developr"
          GC_Language  = "0"
          GL_ADMIN     = yes
          GL_DEVELOP   = yes
          GC_APPLANG   = "0"
          GL_DEMO      = no
          GC_LogFile   = "\IMS2LOG\LOG\developr.log"
          GC_FISCAL    = string(YEAR(TODAY),"9999").
/* END OF UIBisRun.i */
