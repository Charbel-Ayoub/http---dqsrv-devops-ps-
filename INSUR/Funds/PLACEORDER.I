DEF {1} SHARED TEMP-TABLE PLACEORDER NO-UNDO
FIELD PLORD_DATE         AS DATE     FORMAT "99/99/9999"     /* Date Order Placed */
FIELD PLORD_ACCKEY       AS CHAR     FORMAT "X(20)"          /* Account */
FIELD PLORD_ACCCUR       AS CHAR     FORMAT "X(2)"           /* Account Cur_Code */
FIELD PLORD_PIN          AS INT      FORMAT ">>>>>>>9"       /* PIN - Exists Account <> "" */
FIELD PLORD_PRODUCT      AS CHAR     FORMAT "X(3)"           /* Product (Optional) */
FIELD PLORD_PRODSTR      AS INT      FORMAT ">>>9"           /* Strategy# (Optional) */
FIELD PLORD_TRNSTYP      AS CHAR     FORMAT "X(1)"           /* 1=Premium Setl, 2=Mgt.Fees, 3=Switching,*/
                                                             /* 4=Risk Premium, 5=Surrunder */
FIELD PLORD_DETTRNSACT   AS CHAR     FORMAT "X(1)"           /* S=Sale, P=Purchase */
FIELD PLORD_LIBELE       AS CHAR     FORMAT "X(200)"         /* Libelle */
FIELD PLORD_OPDATE       AS DATE     FORMAT "99/99/9999"     /* Payment Date */
FIELD PLORD_OPDATEFIX    AS CHAR     FORMAT "X(1)"           /* Yes To force Value Date to Payment Date */
FIELD PLORD_AMOUNT       AS DEC      FORMAT "->>>,>>>,>>>,>>9.99<"   /* Amount (if Purchase) */
FIELD PLORD_AMTCUR       AS CHAR     FORMAT "X(2)"           /* Amount Cur_Code */
FIELD PLORD_UNITS        AS DEC      FORMAT "->>>,>>>,>>>,>>9.9<<<<<<<<<"   /* #Units (if NOT Purchase) */
FIELD PLORD_FUNDS        AS CHAR     FORMAT "X(200)"         /* FundCodes CSL */ 
FIELD PLORD_FUNDPCT      AS CHAR     FORMAT "X(200)"         /* FundPct CSL */
FIELD PLORD_FEESADJ      AS INT      FORMAT "999.99"         /* Fees Adjustment structure% */
FIELD PLORD_NOFEES       AS LOG                              /* Do not consider Fees and commissions  */
FIELD PLORD_REFER        AS CHAR     FORMAT "X(4)"           /* Reference code */
FIELD PLORD_Serial       AS INT      FORMAT ">>>>>>>>9"      /* Serial Number as Subserno  */
FIELD PLORD_ALT_ACCKEY   AS CHAR     FORMAT "X(20)"          /* Alternate Account */
FIELD PLORD_FISCAL       AS CHAR     FORMAT "9999"           /* Returned Fiscal_Year */
FIELD PLORD_STATION      AS CHAR     FORMAT "9999"           /* Returned Station# */
FIELD PLORD_ORDNO        AS INT      FORMAT ">>>>>>9"        /* Returned Order# */
INDEX PLACEORDER PLORD_DATE    ASCENDING
                 PLORD_ACCKEY  ASCENDING
                 PLORD_PIN     ASCENDING.
