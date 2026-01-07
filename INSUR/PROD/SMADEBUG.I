/*    File: insur\prod\SMADebug.i
   Purpose: Include Product SMA Debugging FRAME
            Products like SMAMVI: Motor Vehicle Insurance and 
                          SMAPA : Personal Accident Insurance, etc...
            1) SMARATES TEMP-TABLE is created by calling 
                        insur\prod\CrCvRate.p (Product, Strategy#).
            2) TEMPSTR  TEMP-TABLE structure is shown in 
                        insur\tech\TEMPSTR.i and is created by calling
                        insur\tech\BuildStr.p (ProductKey, ProdStr), 
                             where e.g. ProductKey  _MVI-UW or _PA
                                        ProdStr     MVI0001 or PHO0001
                                        
            3) RATES-BRW shows the PRODUCT Template ($CVR records) and
                               the R/I Path ($RIP records)
            4) DEBUG-BRW shows the Strategy Parameters.
*/

DEFINE BUTTON Btn_Done DEFAULT 
     LABEL "&Done":L 
     SIZE 12 BY 1
     BGCOLOR 8 .

DEFINE BUTTON Btn_Strategy
     LABEL "&Strategy":L 
     SIZE 12 BY 1
     BGCOLOR 8 .

DEFINE BUTTON Btn_Print
     LABEL "&Print":L 
     SIZE 12 BY 1
     BGCOLOR 8 .

DEFINE BUTTON Btn_Rates
     LABEL "&Rates":L 
     SIZE 12 BY 1
     BGCOLOR 8 .

DEFINE QUERY  RATES-BRW FOR SMARATES SCROLLING.
DEFINE BROWSE RATES-BRW QUERY RATES-BRW NO-LOCK DISPLAY 
       SMARATES.FieldID    FORMAT "X(6)"     COLUMN-LABEL "Type"
       SMARATES.Cover      FORMAT "X(15)"    COLUMN-LABEL "Cover/RIP"
       SMARATES.CvrName    FORMAT "X(50)"    COLUMN-LABEL "Description"
       SMARATES.Class_Code FORMAT "X(8)"     COLUMN-LABEL "Class"
       SMARATES.Path_Seq   FORMAT "999"      COLUMN-LABEL "Seq"
       SMARATES.Path_Acc   FORMAT ">>9"      COLUMN-LABEL "A/c"
       SMARATES.DefRate    FORMAT "yes/no"   COLUMN-LABEL "Def?"
       SMARATES.AddToSI    FORMAT "yes/no"   COLUMN-LABEL "Add?"
       SMARATES.SumIns     FORMAT ">>>,>>>,>>>,>>9"   COLUMN-LABEL "Sum Insured"
       SMARATES.Rate       FORMAT ">>9.999"  COLUMN-LABEL "R a t e"
       SMARATES.Premium    FORMAT ">>>,>>>,>>>,>>9"   COLUMN-LABEL "Premium"
       SMARATES.RIPremium  FORMAT ">>>,>>>,>>>,>>9"   COLUMN-LABEL "R/I Premium"
    WITH SEPARATORS SIZE 149 BY 16.76
         FGCOLOR 1 FONT 8.

DEFINE QUERY  DEBUG-BRW FOR TEMPSTR  SCROLLING.
DEFINE BROWSE DEBUG-BRW QUERY DEBUG-BRW NO-LOCK DISPLAY 
       T-Section    FORMAT "X(12)"  COLUMN-LABEL "Section"
       T-SecName    FORMAT "X(50)"  COLUMN-LABEL "Section Name"
       T-Value      FORMAT "X(12)"  COLUMN-LABEL "Value"
       T-Type       FORMAT "X(14)"  COLUMN-LABEL "Type"
       T-Cover      FORMAT "X(10)"   COLUMN-LABEL "Cover"
       T-SumInsured FORMAT ">>>,>>>,>>>,>>9"  COLUMN-LABEL "Sum Insured"
       T-Premium    FORMAT ">>>,>>>,>>9.999"  COLUMN-LABEL "Premium"
       T-RIPremium  FORMAT ">>>,>>>,>>9.999"  COLUMN-LABEL "R/IPremium"
       T-Loading    FORMAT "->>9.999"         COLUMN-LABEL "Loading"
       T-CodList    FORMAT "X(25)"  COLUMN-LABEL "Codes List"
       T-LblList    FORMAT "X(80)"  COLUMN-LABEL "Labels List"
       T-ValList    FORMAT "X(60)"  COLUMN-LABEL "Values List"
       T-List       FORMAT "X(60)"  COLUMN-LABEL "Actual List"
    WITH SEPARATORS SIZE 149 BY 16.76
         FGCOLOR 1 FONT 8.

DEFINE FRAME DEBUG-FRAME
     DEBUG-BRW AT ROW 1.0 COL 1.00
     RATES-BRW AT ROW 1.0 COL 1.00
     Btn_Done      AT ROW 18 COL 6.00
     Btn_Strategy  AT ROW 18 COL 19.00
     Btn_Rates     AT ROW 18 COL 32.00
     Btn_Print     AT ROW 18 COL 45.00
    WITH 1 DOWN KEEP-TAB-ORDER OVERLAY 
         SIDE-LABELS NO-UNDERLINE THREE-D 
         AT COL 1 ROW 1
         SIZE 151 BY 19.10
         FONT 8
         TITLE "UIB Debugging"
         DEFAULT-BUTTON Btn_Done.

ON CHOOSE OF Btn_Done IN FRAME DEBUG-FRAME /* Done */
DO:
   HIDE FRAME DEBUG-FRAME.
END.

ON CHOOSE OF Btn_Strategy IN FRAME DEBUG-FRAME /* Done */
DO:
 DO WITH FRAME DEBUG-FRAME:
    OPEN QUERY DEBUG-BRW FOR EACH TEMPSTR.
    ASSIGN RATES-BRW:VISIBLE = no
           DEBUG-BRW:VISIBLE = yes
           Btn_Strategy:SENSITIVE = no
           FRAME DEBUG-FRAME:TITLE = "UIB Debugging - Product Strategy Parameters".
    DISPLAY DEBUG-BRW
            Btn_Done.
    ENABLE  DEBUG-BRW
            Btn_Rates
            Btn_Print
            Btn_Done.
    APPLY "ENTRY" TO DEBUG-BRW.
 END.
END.

ON CHOOSE OF Btn_Rates IN FRAME DEBUG-FRAME /* Done */
DO:
 DO WITH FRAME DEBUG-FRAME:
    OPEN QUERY RATES-BRW FOR EACH SMARATES.
    ASSIGN DEBUG-BRW:VISIBLE = no
           RATES-BRW:VISIBLE = yes
           Btn_Rates:SENSITIVE = no
           FRAME DEBUG-FRAME:TITLE = "UIB Debugging - Product Template and R/I Paths".
    DISPLAY RATES-BRW
            Btn_Done.
    ENABLE  RATES-BRW
            Btn_Strategy
            Btn_Print
            Btn_Done.
    APPLY "ENTRY" TO RATES-BRW.
 END.
END.

ON CHOOSE OF Btn_Print IN FRAME DEBUG-FRAME /* Done */
DO:
 DO WITH FRAME DEBUG-FRAME:
    IF DEBUG-BRW:VISIBLE THEN DO:
       RUN insur\tech\PrintStr.p.
    END.
 END.
END.

/* eof insur\prod\SMADebug.i */
