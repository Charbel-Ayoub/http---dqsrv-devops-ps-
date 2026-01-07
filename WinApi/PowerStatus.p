&SCOPED-DEFINE AC_LINE_OFFLINE            0     /* &H0    */
&SCOPED-DEFINE AC_LINE_ONLINE             1     /* &H1    */
&SCOPED-DEFINE AC_LINE_BACKUP_POWER       2     /* &H2    */
&SCOPED-DEFINE AC_LINE_UNKNOWN            255   /* &HFF   */
&SCOPED-DEFINE BATTERY_FLAG_HIGH          1     /* &H1    */
&SCOPED-DEFINE BATTERY_FLAG_LOW           2     /* &H2    */
&SCOPED-DEFINE BATTERY_FLAG_CRITICAL      4     /* &H4    */
&SCOPED-DEFINE BATTERY_FLAG_CHARGING      8     /* &H8    */
&SCOPED-DEFINE BATTERY_FLAG_NO_BATTERY    128   /* &H80   */
&SCOPED-DEFINE BATTERY_FLAG_UNKNOWN       255   /* &HFF   */
&SCOPED-DEFINE BATTERY_PERCENTAGE_UNKNOWN 255   /* &HFF   */
&SCOPED-DEFINE BATTERY_LIFE_UNKNOWN       -1  /* &HFFFFFFFF */

DEFINE VARIABLE mSYSTEM_POWER_STATUS AS MEMPTR  NO-UNDO.
DEFINE VARIABLE iReturnValue         AS INTEGER NO-UNDO.

SET-SIZE(mSYSTEM_POWER_STATUS) = 12. /* 4 * Byte + 2 * Long */

RUN GetSystemPowerStatus(OUTPUT mSYSTEM_POWER_STATUS,
                         OUTPUT iReturnValue).

IF GET-BYTE(mSYSTEM_POWER_STATUS, 1) = 1 THEN DO:
   MESSAGE "System is Running on A/C Power Line" SKIP(1)
        /* "- Battery Flag:" GET-BYTE(mSYSTEM_POWER_STATUS, 2) SKIP /* Byte */
           "- Battery Life Percent:" GET-BYTE(mSYSTEM_POWER_STATUS, 3) SKIP /* Byte */ */
      VIEW-AS ALERT-BOX INFORMATION
     TITLE "               A/C Power Line is ON".
END.
ELSE DO:
   MESSAGE "System is Running on BATTERY Power" SKIP(1)
           "BATTERY POWER STATUS:" SKIP(1)
        /* " - Flag:"         GET-BYTE(mSYSTEM_POWER_STATUS, 2) SKIP /* Byte */
           " - Life Percent:"  GET-BYTE(mSYSTEM_POWER_STATUS, 3) SKIP /* Byte */ */
           " - LifeTime:"     STRING(GET-LONG(mSYSTEM_POWER_STATUS, 5),"HH:MM:SS") SKIP /* Long */
           " - Full LifeTime:" STRING(GET-LONG(mSYSTEM_POWER_STATUS, 9),"HH:MM:SS") SKIP(1) /* Long */
           STRING(GET-LONG(mSYSTEM_POWER_STATUS, 5) * 100 / GET-LONG(mSYSTEM_POWER_STATUS, 9), "->>9.99 %") "Remaining."
      VIEW-AS ALERT-BOX WARNING
     TITLE "               A/C Power Line is OFF".
END.
PROCEDURE GetSystemPowerStatus EXTERNAL "kernel32":
  DEFINE OUTPUT PARAMETER lpSystemPowerStatus AS MEMPTR.
  DEFINE RETURN PARAMETER ReturnValue         AS LONG.
END PROCEDURE.

