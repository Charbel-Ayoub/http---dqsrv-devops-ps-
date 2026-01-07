/*---------------------------------------------------------------------
         File: insur\OQ-Branc.i
        Table: BRANCH
         Date: July 12, 1996.
      Purpose: Other Indexes Processing used in Internal Procedure 
               "Open_Query" referenced by incl\TM-IPOQr.i
----------------------------------------------------------------------*/
          WHEN "2" THEN DO:
            OPEN QUERY MAIN-BRW 
                 FOR EACH {&MAIN-TABLE}
                     {&MAIN-WHERE} NO-LOCK
                     {&MAIN-BY-2}.
          END.
          WHEN "3" THEN DO:
            OPEN QUERY MAIN-BRW 
                 FOR EACH {&MAIN-TABLE}
                     {&MAIN-WHERE} NO-LOCK
                     {&MAIN-BY-3}.
          END.
          OTHERWISE DO:
          END.
