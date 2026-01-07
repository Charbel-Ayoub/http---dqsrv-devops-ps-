   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE "Invalid Date!  Please Retry." SKIP(1)
         VIEW-AS ALERT-BOX ERROR
        TITLE "Date Error".
      RETURN NO-APPLY.
   END.
