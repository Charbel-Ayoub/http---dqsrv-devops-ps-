/*   File: insur\tech\MVI-VAR.i
  Purpose: Define MOTOR VEHICLE INSURANCE Strategy Parameters 
*/

DEF {1} SHARED VAR LC_ACY    AS CHAR NO-UNDO. /* Basic Currency Code                      D  */
DEF {1} SHARED VAR LD_ATBP   AS DEC  NO-UNDO. /* TPL Basic Premium                        D  */
DEF {1} SHARED VAR LD_ATMP   AS DEC  NO-UNDO. /* - TPL Minimum Premium                    D  */
DEF {1} SHARED VAR LD_AUBI   AS DEC  NO-UNDO. /* Unlimited Body Injury Loading            D  */
DEF {1} SHARED VAR LC_BSOS   AS CHAR NO-UNDO. /* TPL SOS Cover Exists?                    CB */
DEF {1} SHARED VAR LD_BSOSP  AS DEC  NO-UNDO. /* - TPL SOS Cover Premium                  D  */
DEF {1} SHARED VAR LC_CMP    AS CHAR NO-UNDO. /* Comprehensive Coverage?                  CB */
DEF {1} SHARED VAR LD_CMPA   AS DEC  NO-UNDO. /* - Comprehensive Max. Vehicle Age         D  */
DEF {1} SHARED VAR LD_CMPR   AS DEC  NO-UNDO. /* - Comprehensive Basic Rate               D  */
DEF {1} SHARED VAR LD_CMPRM  AS DEC  NO-UNDO. /* - Comprehensive Minimum Premium          D  */
DEF {1} SHARED VAR LC_CMPS   AS CHAR NO-UNDO. /* - Comprehensive SOS Cover?               CB */
DEF {1} SHARED VAR LD_CMPSP  AS DEC  NO-UNDO. /* - Comprehensive SOS Cover Premium        D  */
DEF {1} SHARED VAR LC_CMPT   AS CHAR NO-UNDO. /* - Comprehensive TPL Coverage             C  */
DEF {1} SHARED VAR LC_CMPTB  AS CHAR NO-UNDO. /* - Comprehensive Body Injury?             CB */
DEF {1} SHARED VAR LD_DTFTR  AS DEC  NO-UNDO. /* - Theft Coverage Basic Rate              D  */
DEF {1} SHARED VAR LD_DTFTS  AS DEC  NO-UNDO. /* - Theft Cover Minimum Premium            D  */
DEF {1} SHARED VAR LD_EHLDR  AS DEC  NO-UNDO. /* - Hold-Up Cover Basic Rate               D  */
DEF {1} SHARED VAR LD_EHLDS  AS DEC  NO-UNDO. /* - Hold-Up Cover Minimum Premium          D  */

/* eof insur\tech\mvi-var.i */

