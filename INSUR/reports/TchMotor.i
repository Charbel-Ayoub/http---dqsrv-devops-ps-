/* File: incl\reports\TchMotor.i */
PROCEDURE PROC-SMAMVI:
DEF VAR i           AS INT   NO-UNDO.
DEF VAR CRLF        AS CHAR  NO-UNDO.
DEF VAR LC_CUR-A1   AS CHAR  NO-UNDO.
DEF VAR LC_VehUsage AS CHAR  NO-UNDO.
DEF VAR LC_VehType  AS CHAR  NO-UNDO.
DEF VAR LC_VehClass AS CHAR  NO-UNDO.
DEF VAR LC_OccClass AS CHAR  NO-UNDO.

    ASSIGN CRLF = chr(13) + chr(10)
           LC_CUR-A1 = LC_CUR1.
    FIND SMAMVI WHERE SMAMVI.POL_SERNO = POLCOM.POL_SERNO 
                  AND SMAMVI.SMA_No = 1 NO-LOCK NO-ERROR.
    IF NOT AVAILABLE SMAMVI THEN DO:
       IF POLCOM.Src_of_Bus = "1" THEN RETURN "".
       IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 6) THEN RUN NEW-PAGE.
       DISPLAY STREAM R-STREAM        
               SKIP(1)
              "SUBJECT MATTER ASSURED" AT {&L-MARGIN}
                   "*** WAS NOT FOUND ***"
              "======================" AT {&L-MARGIN}
          WITH FRAME REP-D41-NF WIDTH 245  NO-LABELS NO-BOX STREAM-IO.
       DOWN STREAM R-STREAM WITH FRAME REP-D41-NF.
       RETURN "ERROR".
    END.
    RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "VUS-" + SMAMVI.VEHUSAGE, "0", no, OUTPUT LC_VehUsage).
    RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "VTY-" + SMAMVI.VEHTYPE,  "0", no, OUTPUT LC_VehType).
    RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "VBC-" + SMAMVI.VEHCLASS, "0", no, OUTPUT LC_VehClass).
    RUN lib\GetFull.p ("_$" + PRODUCT.TemplateCode, "DOC-" + SMAMVI.OCCUPCLASS, "0", no, OUTPUT LC_OccClass).
    IF LINE-COUNTER (R-STREAM) >= (LI_PageSize - 32) THEN RUN NEW-PAGE.
    DISPLAY STREAM R-STREAM        
            SKIP(1)
            "SUBJECT MATTER ASSURED"         AT {&L-MARGIN}
               "        "
               SMAMVI.MANUALRATING FORMAT "[X]/[ ]"
               "MANUAL RATING"
            "======================"              AT {&L-MARGIN}
            SMAMVI.SINGLEDRIVER FORMAT "[X]/[ ]"  AT 26
                   "SINGLE DRIVER"
                   "NAMED:"          WHEN SMAMVI.SingleDriver
                   SMAMVI.DRIVERNAME WHEN SMAMVI.SingleDriver
            "GENDER        :"     AT {&L-MARGIN}
               "[" + SMAMVI.Gender + "]" FORMAT "X(3)"
               "BIRTH YEAR    :"  AT 85
               SMAMVI.BIRTHYEAR      FORMAT ">>>>"
            "MARITAL STATUS:"    AT {&L-MARGIN}
               "[" + SMAMVI.Marital + "]" FORMAT "X(3)"
               "LICENSE YEAR  :" AT 85
               SMAMVI.LICENSEYEAR  FORMAT ">>>>"
            "OCCUPATION    :" AT {&L-MARGIN}
               "[" + SMAMVI.OCCUPCLASS + "]" FORMAT "X(4)"
               CAPS(LC_OccClass) FORMAT "X(40)"
               "LICENSE NO.   :" AT 85
               SMAMVI.LICENSENO 
            SKIP(1)
            "BRAND NAME    :"    AT {&L-MARGIN}
               SMAMVI.BRANDNAME  FORMAT "X(40)"
               "PLATE NO.     :" AT 85
               SMAMVI.PLATENO    FORMAT "X(40)"
            "YEAR MADE     :"    AT {&L-MARGIN}
               SMAMVI.YEARMADE   FORMAT ">>>>"
               "H/POWER:"
               SMAMVI.HORSEPOWER FORMAT ">>>9"
               SMAMVI.NBRSEATS   FORMAT ">>>>>9" "SEATS"
               "BODY TYPE     :"    AT 85
               SMAMVI.BODYTYPE   FORMAT "X(20)"
            "USAGE         :"    AT {&L-MARGIN}
               "[" + SMAMVI.VEHUSAGE + "]" FORMAT "X(4)"
               CAPS(LC_VehUsage) FORMAT "X(40)"
               "CHASSIS NO.   :" AT 85
               SMAMVI.CHASSISNO  FORMAT "X(40)"
            "VEHICULE TYPE :"    AT {&L-MARGIN}
               "[" + SMAMVI.VEHTYPE + "]" FORMAT "X(4)"
               CAPS(LC_VehType) FORMAT "X(40)"
               "MOTOR NO.     :" AT 85
               SMAMVI.MOTORNO   FORMAT "X(40)"
            "VEHICULE CLASS:"    AT {&L-MARGIN}
               "[" + SMAMVI.VEHCLASS + "]" FORMAT "X(4)"
               CAPS(LC_VehClass) FORMAT "X(40)"
            "MARKET VALUE  :"    AT 85
                SMAMVI.MARKETVALUE FORMAT ">>>,>>>,>>>"
                LC_CUR1 FORMAT "X(4)"
            SKIP(1)
            "ADJUSTMENT BY :"    AT {&L-MARGIN}
                SMAMVI.SUBSTANDARD FORMAT "->>9.99 %"
                "NET PREMIUM" AT 85 
                "DEDUCTIBLE" TO 115
                "-----------" AT 85
                "----------" TO 115
            "TPL  S/INSURED:"    AT {&L-MARGIN}
                SMAMVI.TPLSI 
                LC_CUR-A1 FORMAT "X(4)"
                SMAMVI.UNLIMITEDBI  FORMAT "[X]/[ ]" AT 50
                "UNLIMITED BODY INJURY"
                SMAMVI.TPLPREM   AT 85 
            "PASSENGER S/I :"    AT {&L-MARGIN}
                SMAMVI.PsgrSIVal WHEN SMAMVI.PsgrSIVal > 0
                /* SMAMVI.PSGRMAXSI WHEN SMAMVI.PSGRMAXSI > 0 */
                SMAMVI.PSGRPREM  AT 85 FORMAT ">>>,>>>,>>9" WHEN SMAMVI.PSGRPREM > 0
            "  - MAX LIMIT :"     AT {&L-MARGIN}
                SMAMVI.PSGRMXLIMIT WHEN SMAMVI.PsgrSIVal > 0
            "  - MAX MEDIC.:"     AT {&L-MARGIN}
                SMAMVI.PSGRMAXMED WHEN SMAMVI.PsgrSIVal > 0
                SMAMVI.SOSCOVER  FORMAT "[X]/[ ]" AT 50
                "SOS COVER"
                SMAMVI.SOSPREM   AT 85 FORMAT ">>>,>>>,>>9" WHEN SMAMVI.SOSPrem > 0
                SMAMVI.EXTCOVER  FORMAT "[X]/[ ]" AT 50
                "TERRITORIAL EXTENTION"
                SMAMVI.EXTPREM   AT 85 FORMAT ">>>,>>>,>>9" WHEN SMAMVI.ExtPrem > 0
            "COMPREHENSIVE :"    AT {&L-MARGIN}
                SMAMVI.CMPRPREM  AT 85 WHEN SMAMVI.CMPRPREM > 0
                SMAMVI.DEDUCTAMT TO 115 WHEN SMAMVI.DEDUCTAMT > 0
            "FIRE PREMIUM  :"    AT {&L-MARGIN}
                SMAMVI.FIREPREM  AT 85 WHEN SMAMVI.FIREPREM > 0
                SMAMVI.FIREDED   TO 115 FORMAT ">>9 %" WHEN SMAMVI.FIREDED > 0
                SMAMVI.THEFT  FORMAT "[X]/[ ]" AT 50
                "THEFT"
                SMAMVI.THEFTPREM   AT 85 WHEN SMAMVI.THEFTPREM > 0
                SMAMVI.THFDED    TO 115 FORMAT ">>9 %" WHEN SMAMVI.THFDED > 0
                SMAMVI.HOLDUP FORMAT "[X]/[ ]" AT 50
                "HOLD UP"
                SMAMVI.HOLDUPPREM  AT 85 WHEN SMAMVI.HOLDUPPREM > 0
                "-----------"      AT 85
                SMAMVI.TotalPrem   AT 85 FORMAT ">>>,>>>,>>9"
            SKIP(1)
            "U/W NOTES     :"    AT {&L-MARGIN}
            SMAMVI.UWNOTES FORMAT "X(100)"
       WITH FRAME REP-D41 WIDTH 245  NO-LABELS NO-BOX STREAM-IO.
    DOWN STREAM R-STREAM WITH FRAME  REP-D41.
    IF SMAMVI.UWNOTES <> "" THEN DO:
       LI_Work = NUM-ENTRIES(SMAMVI.UWNOTES, CRLF).
       DO i = 1 TO LI_WORK:
          LC_Work = ENTRY(i,SMAMVI.UWNOTES, CRLF).
          DISPLAY STREAM R-STREAM
                  LC_WORK FORMAT "X(120)" AT {&L-MARGIN}
             WITH FRAME REP-D41A DOWN WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
       END.
    END.
RETURN "".
END PROCEDURE.
