
/*  File: util\ShowSPar.p
 Purpose: Show Progress SESSION Parameters
*/
MESSAGE 
"Current Language:" CURRENT-LANGUAGE SKIP(1)
        "- Character Set (CHARSET):" SESSION:CHARSET SKIP
        "- Case table (CPCASE):" SESSION:CPCASE SKIP
        "- Collation table (CPCOLL):" SESSION:CPCOLL SKIP
        "- Internal Code Page (CPINTERNAL):" SESSION:CPINTERNAL SKIP
        "- Log Code Page (CPLOG):" SESSION:CPLOG SKIP
        "- Print Code Page (CPPRINT):" SESSION:CPPRINT SKIP
        "- .r Code In (CPRCODEIN):" SESSION:CPRCODEIN SKIP
        "- .r Code Out (CPRCODEOUT):" SESSION:CPRCODEOUT SKIP
        "- Streams Code Page (CPSTREAM):" SESSION:CPSTREAM SKIP
        "- Terminal Code Page (CPTERM):" SESSION:CPTERM SKIP
        "- Stream (STREAM):" SESSION:STREAM SKIP(1)
        "- Data Entry Mode (DATA-ENTRY-RETURN)?" SESSION:DATA-ENTRY-RETURN SKIP
        "- Date Format (DATE-FORMAT):" SESSION:DATE-FORMAT SKIP
        "- Numeric Format (NUMERIC-FORMAT):" SESSION:NUMERIC-FORMAT SKIP
        "- Display Type (DISPLAY-TYPE):" SESSION:DISPLAY-TYPE SKIP
        "- Immediate Display (IMMEDIATE-DISPLAY)?" SESSION:IMMEDIATE-DISPLAY SKIP
        "- Suppress Warnings (SUPPRESS-WARNINGS)?" SESSION:SUPPRESS-WARNINGS SKIP
        "- Application Messages (APPL-ALERT-BOXES):" SESSION:APPL-ALERT-BOXES SKIP
        "- System Alert Boxes(SYSTEM-ALERT-BOXES)?" SESSION:SYSTEM-ALERT-BOXES SKIP
        "- Temporary Directory (TEMP-DIRECTORY):" SESSION:TEMP-DIRECTORY SKIP
        "- 3D Display (THREE-D)?" SESSION:THREE-D SKIP
        "- Time Source (TIME-SOURCE):" SESSION:TIME-SOURCE SKIP
        "- Show Tooltips (TOOLTIPS)?" SESSION:TOOLTIPS SKIP
        "- Widget Type (TYPE):" SESSION:TYPE SKIP
        "- Height in Characters (HEIGHT-CHARS):" SESSION:HEIGHT-CHARS SKIP
        "- Width in Characters (WIDTH-CHARS):" SESSION:WIDTH-CHARS SKIP
        "- Height in Pixels (HEIGHT-PIXELS):" SESSION:HEIGHT-PIXELS SKIP
        "- Width in Pixels (WIDTH-PIXELS):" SESSION:WIDTH-PIXELS SKIP
        "- Window System (WINDOW-SYSTEM):" SESSION:WINDOW-SYSTEM SKIP
        "- Year Offset (YEAR-OFFSET):" SESSION:YEAR-OFFSET SKIP(1)
    VIEW-AS ALERT-BOX INFORMATION
   TITLE "Progress Session Parameters...".
RETURN "".
