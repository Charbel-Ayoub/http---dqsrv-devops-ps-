/*    File: root\Citizenship.i
   Purpose: Validate Citizenship based on Country where Deployed
*/

CASE cDeployedIn:
     WHEN "368" THEN DO:   /* IRAQ */
      END.
     WHEN "400" THEN DO:   /* JORDAN */
      END.
     WHEN "414" THEN DO:   /* KUWAIT */
      END.
     WHEN "422" THEN DO:   /* LEBANON */
          LD_Work = DECIMAL(LC_Work) NO-ERROR.
          IF ERROR-STATUS:ERROR THEN RETURN "ERROR".
          PERSONS.ID_Card:SCREEN-VALUE = TRIM(STRING(LD_Work,">>>>>>>>>>>9")).
          IF LD_Work = 0 THEN DO:
             MESSAGE "Invalid Citizenship no:" PERSONS.ID_Card:SCREEN-VALUE SKIP(1)
                     "Cannot be NIL - Please Retry." SKIP(1)
                VIEW-AS ALERT-BOX ERROR.
             RETURN "NO-MSG".
          END.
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
