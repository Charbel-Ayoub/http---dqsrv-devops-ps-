/*   File: insur\prod\MVI-VAR.i
  Purpose: Define AROPE MOTOR VEHICLE INSURANCE Strategy Parameters 
            - Preprocessors and
            - Variables
*/

&GLOBAL-DEFINE BASIC-CY            LC_ACY
&GLOBAL-DEFINE ALLOW-PSG-COVER     LC_APSG
&GLOBAL-DEFINE PSG-MED-EXP         LD_APSH
&GLOBAL-DEFINE PSG-MAX-LIAB        LD_APSI
&GLOBAL-DEFINE PSG-MAX-LIAB-MX     LD_APSJ
&GLOBAL-DEFINE BI-COVER-ONLY       LC_ATBI
&GLOBAL-DEFINE TARIF-BASED         LC_ATBP
&GLOBAL-DEFINE TPL-BASIC-PREMIUM   LD_ATBPR
&GLOBAL-DEFINE TPL-MIN-PREMIUM     LD_ATMP
&GLOBAL-DEFINE ULIMITED-BI-MODE    LC_AUB1
&GLOBAL-DEFINE ULIMITED-BI         LD_AUBI
&GLOBAL-DEFINE ULIMITED-BI-LOADING LD_AUBL
&GLOBAL-DEFINE TPL-SOS-COVER       LC_BSOS
&GLOBAL-DEFINE TPL-SOS-PREMIUM     LD_BSOSP
&GLOBAL-DEFINE TPL-EXT-COVER       LC_BSYR
&GLOBAL-DEFINE TPL-EXT-PREMIUM     LD_BSYRP
&GLOBAL-DEFINE ALL-RISKS-COVER     LC_CMP
&GLOBAL-DEFINE AR-MAX-VEH-AGE      LD_CMPA
&GLOBAL-DEFINE AR-BASIC-RATE       LD_CMPR
&GLOBAL-DEFINE AR-MIN-PREMIUM      LD_CMPRM
&GLOBAL-DEFINE AR-SOS-COVER        LC_CMPS
&GLOBAL-DEFINE AR-SOS-PREMIUM      LD_CMPSP
&GLOBAL-DEFINE AR-TPL-COVER        LC_CMPT
&GLOBAL-DEFINE AR-ULIMITED-BI      LC_CMPTB
&GLOBAL-DEFINE FIRE-RATE           LD_DAFIR
&GLOBAL-DEFINE DED-PCT-FIRE        LD_DEDFR
&GLOBAL-DEFINE DED-PCT-VEH         LD_DEDPV
&GLOBAL-DEFINE DED-TOTAL-LOSS      LD_DEDTL
&GLOBAL-DEFINE THEFT-RATE          LD_DTFTR
&GLOBAL-DEFINE THEFT-MIN-PREM      LD_DTFTS
&GLOBAL-DEFINE HOLDUP-RATE         LD_EHLDR
&GLOBAL-DEFINE HOLDUP-MIN-PREM     LD_EHLDS
&GLOBAL-DEFINE CMP-PSG-MED-EXP     LD_PMXL
&GLOBAL-DEFINE CMP-PSG-MAX-LMX     LD_PMXX


DEF {1} SHARED VAR LC_ACY    AS CHAR NO-UNDO. /* Basic Currency Code                      D  */
DEF {1} SHARED VAR LC_APSG   AS CHAR NO-UNDO. /* Allow Passengers Cover?                     */
DEF {1} SHARED VAR LD_APSH   AS DEC  NO-UNDO. /* Passenger Med. Exp Limit/head as % SI    D  */
DEF {1} SHARED VAR LD_APSI   AS DEC  NO-UNDO. /* Passengers Max. Liability/year Death     D  */
DEF {1} SHARED VAR LD_APSJ   AS DEC  NO-UNDO. /* Passengers Max. Liability/year Med.Exp   D  */
DEF {1} SHARED VAR LC_ATBI   AS CHAR NO-UNDO. /* Allow Passengers Cover?                     */
DEF {1} SHARED VAR LC_ATBP   AS CHAR NO-UNDO. /* TPL Tarif Based                          C  */
DEF {1} SHARED VAR LD_ATBPR  AS DEC  NO-UNDO. /* TPL Basic Premium                        D  */
DEF {1} SHARED VAR LD_ATMP   AS DEC  NO-UNDO. /* - TPL Minimum Premium                    D  */
DEF {1} SHARED VAR LC_AUB1   AS CHAR NO-UNDO. /* Unlimited Body Injury Mode               C  */
DEF {1} SHARED VAR LD_AUBI   AS DEC  NO-UNDO. /* Unlimited Body Injury Premium            D  */
DEF {1} SHARED VAR LD_AUBL   AS DEC  NO-UNDO. /* Unlimited Body Injury Loading % TPL Prem.D  */
DEF {1} SHARED VAR LC_BSOS   AS CHAR NO-UNDO. /* TPL SOS Cover Exists?                    CB */
DEF {1} SHARED VAR LD_BSOSP  AS DEC  NO-UNDO. /* - TPL SOS Cover Premium                  D  */
DEF {1} SHARED VAR LC_BSYR   AS CHAR NO-UNDO. /* TPL Syria Cover Exists?                    CB */
DEF {1} SHARED VAR LD_BSYRP  AS DEC  NO-UNDO. /* - TPL Syria Cover Premium                  D  */
DEF {1} SHARED VAR LC_CMP    AS CHAR NO-UNDO. /* Comprehensive Coverage?                  CB */
DEF {1} SHARED VAR LD_CMPA   AS DEC  NO-UNDO. /* - Comprehensive Max. Vehicle Age         D  */
DEF {1} SHARED VAR LD_CMPR   AS DEC  NO-UNDO. /* - Comprehensive Basic Rate               D  */
DEF {1} SHARED VAR LD_CMPRM  AS DEC  NO-UNDO. /* - Comprehensive Minimum Premium          D  */
DEF {1} SHARED VAR LC_CMPS   AS CHAR NO-UNDO. /* - Comprehensive SOS Cover?               CB */
DEF {1} SHARED VAR LD_CMPSP  AS DEC  NO-UNDO. /* - Comprehensive SOS Cover Premium        D  */
DEF {1} SHARED VAR LC_CMPT   AS CHAR NO-UNDO. /* - Comprehensive TPL Coverage             C  */
DEF {1} SHARED VAR LC_CMPTB  AS CHAR NO-UNDO. /* - Comprehensive Body Injury?             CB */
DEF {1} SHARED VAR LD_DAFIR  AS DEC  NO-UNDO. /* - Fire  Coverage Basic Rate              D  */
DEF {1} SHARED VAR LD_DEDFR  AS DEC  NO-UNDO. /* - Fire Deductible  as % of Vehicle       D  */
DEF {1} SHARED VAR LD_DEDPV  AS DEC  NO-UNDO. /* - Theft/Holduo Ded. as % of Vehicle      D  */
DEF {1} SHARED VAR LD_DEDTL  AS DEC  NO-UNDO. /* - Total Loss Ded. as % of Vehicle        D  */
DEF {1} SHARED VAR LD_DTFTR  AS DEC  NO-UNDO. /* - Theft Coverage Basic Rate              D  */
DEF {1} SHARED VAR LD_DTFTS  AS DEC  NO-UNDO. /* - Theft Cover Minimum Premium            D  */
DEF {1} SHARED VAR LD_EHLDR  AS DEC  NO-UNDO. /* - Hold-Up Cover Basic Rate               D  */
DEF {1} SHARED VAR LD_EHLDS  AS DEC  NO-UNDO. /* - Hold-Up Cover Minimum Premium          D  */
DEF {1} SHARED VAR LD_PMXL   AS DEC  NO-UNDO. /* - Passenger Med.Exp Limit/head           D  */
DEF {1} SHARED VAR LD_PMXX   AS DEC  NO-UNDO. /* - Passengers Max.Med.Exp.Liab./year /Cl  D  */

/* eof insur\prod\mvi-var.i */

