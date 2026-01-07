/* File: insur\reports\TchAgnt.i */
PROCEDURE AGENT-INFO:
 DISPLAY STREAM R-STREAM
         "SOURCE OF BUS.   CODE        D E S C R I P T I O N             COM-Y1 COM-Y2 #YR COM-Y3 #YR Spl" AT {&L-MARGIN}
         "==============   ---- ---------------------------------------  ------ ------ --- ------ --- ---" AT {&L-MARGIN}
         SKIP
         "AGENT/BROKER  : "                      AT {&L-MARGIN}
            LC_AGTCOD                               FORMAT "X(4)"
            LC_AGTDESC                              FORMAT "X(41)"
            LI_COM1                                 FORMAT ">9.99"
            LI_COM2    WHEN LI_COM2 > 0             FORMAT ">>9.99"
            LI_PERIOD2 WHEN LI_PERIOD2 > 0          FORMAT ">>9"
            LI_COM3    WHEN LI_COM3 > 0             FORMAT ">>9.99"
            LI_PERIOD3 WHEN LI_PERIOD3 > 0          FORMAT ">>9" 
            LC_SPC                                  FORMAT "X(3)"
         "INTRODUCER    : "                      AT {&L-MARGIN}
            LC_INTCODE                              FORMAT "X(4)"
            LC_INTDESC                              FORMAT "X(41)"
            LD_INTCOM1 WHEN LD_INTCOM1 > 0          FORMAT ">9.99" 
            LD_INTCOM2 WHEN LD_INTCOM2 > 0          FORMAT ">>9.99" 
         "AGENT TYPE    : "                      AT {&L-MARGIN}
            LC_AGTTYPE                           FORMAT "X(41)"
         "AGENT BORD.   : "                      AT {&L-MARGIN}
            LC_BORDERAU_AGT                      FORMAT "X(4)"
            LC_AGTBRD                            FORMAT "X(41)"
         "REGION        : "                      AT {&L-MARGIN}
            LC_AGTREG                            FORMAT "X(30)"
         "COLLECTOR     : "                      AT {&L-MARGIN}
            LC_COLDESC                           FORMAT "X(50)"
         "DISCOUNT AMT. :"                       AT {&L-MARGIN}
            POLCOM.DISCAMT FORMAT ">>>,>>>,>>>"
            " DISC% :"       WHEN POLCOM.Disc_Type <> "0"
             POLCOM.Disc_Pct WHEN POLCOM.Disc_Type <> "0"
            " DISC. TYPE :"  WHEN POLCOM.Disc_Type <> "0"
            (IF POLCOM.Disc_Type         = "0" THEN "" 
                ELSE IF POLCOM.Disc_Type = "1" THEN "DISCOUNTED" 
                ELSE IF POLCOM.Disc_Type = "2" THEN "FIRST YEAR ON PAYMENT" 
                                               ELSE "RENEWABLE ON PAYMENT") FORMAT "X(30)"
         SKIP(1)
         WITH FRAME REP-D2 WIDTH 245 NO-LABELS NO-BOX STREAM-IO.
         DOWN STREAM R-STREAM WITH FRAME REP-D2.    
RETURN "".      
END PROCEDURE.
