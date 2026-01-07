/*    File: root\WorkPermit.i
   Purpose: Validate Work Permit based on Country where Deployed
*/

CASE cDeployedIn:
     WHEN "368" THEN DO:   /* IRAQ */
      END.
     WHEN "400" THEN DO:   /* JORDAN */
      END.
     WHEN "414" THEN DO:   /* KUWAIT */
      END.
     WHEN "422" THEN DO:   /* LEBANON */
      END.
     WHEN "682" THEN DO:   /* SAUDI ARABIA */
      END.
     WHEN "760" THEN DO:   /* SYRIA */
      END.
     WHEN "784" THEN DO:   /* UAE */
      END.
     WHEN "788" THEN DO:   /* YUNISIA */
      END.
     WHEN "818" THEN DO:   /* EGYPT */
      END.
END CASE.
