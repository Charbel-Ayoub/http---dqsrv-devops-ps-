/* Subject : Partial/Total Surrender or Switching Printing for one transaction
   Author : J.Roukoz 
   Date   : 17/01/2003 */
   
/**** Define Variables ****/
{incl\sysvar.i}
{incl\getprog.i}

DEF PARAMETER BUFFER B-UlPTRANS FOR UlPTRANS.

DEF VAR LC_DocType   AS CHAR NO-UNDO.
DEF VAR LC_report    AS CHAR NO-UNDO.
DEF VAR LC_filter    AS CHAR NO-UNDO.
DEF VAR LC_Work      AS CHAR NO-UNDO.
DEF VAR LC_Program   AS CHAR NO-UNDO.
DEF VAR LL_Work      AS LOG NO-UNDO.

IF NOT AVAILABLE b-ulptrans THEN DO:
    RETURN "error".
END.
/**** Procedure Logic ****/
RUN Clear_DocDet.
CASE b-ulptrans.trn_typ :
    WHEN "9" OR WHEN "T" THEN DO:
        RUN Insur\Funds\SurrenderPrint.p (BUFFER B-ulptrans).  
        IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.
    END.
    WHEN "8" THEN DO:
        RUN Insur\Funds\SwitchingPrint.p (BUFFER B-ulptrans).    
        IF RETURN-VALUE <> ""  THEN RETURN RETURN-VALUE.
    END.
END CASE.


RUN Printing.
IF b-ULPTRANS.TRN_RECTYP = "3" THEN DO:
   LL_Work = no.
   MESSAGE "Transaction Printing Normally?"
            VIEW-AS ALERT-BOX QUESTION BUTTONS YES-NO
            TITLE "Please Confirm..."
    UPDATE LL_Work.
    IF NOT LL_Work THEN RETURN "".
    DO TRANSACTION
        ON ERROR  UNDO, RETURN "ERROR"
        ON ENDKEY UNDO, RETURN "ERROR"
        ON STOP   UNDO, RETURN "ERROR"
        ON QUIT   UNDO, RETURN "ERROR":
        FIND CURRENT B-ULPTRANS EXCLUSIVE-LOCK NO-WAIT NO-ERROR.
        IF AVAILABLE B-ULPTRANS THEN
           ASSIGN B-ULPTRANS.TRN_RECTYP = "5".
        ELSE MESSAGE "Transaction was Locked by another user" SKIP
                     "Could not flag transaction as Normally Printed".
    END.
END.
RETURN "".


/*****************************Internal Procedures***************************************/

PROCEDURE Clear_DocDet:
    FOR EACH DOCDET   WHERE DOCDET.DocType  BEGINS "Trns-" + GC_STATION:
        DELETE DOCDET.
    END.             
END PROCEDURE.

PROCEDURE Printing:
ASSIGN LC_DocType = "Trns-" + GC_STATION + (IF b-ulptrans.trn_typ = "9" OR b-ulptrans.trn_typ = "T" THEN "-9" ELSE (IF b-ulptrans.trn_typ = "8" THEN "-8" ELSE ""))
       LC_Filter  = "DOCDET.DocType = " + '"' + LC_DocType + '"'
       LC_Report  = (IF b-ulptrans.trn_typ = "9" OR b-ulptrans.trn_typ = "T" THEN "Surrender" ELSE (IF b-ulptrans.trn_typ = "8" THEN "Switch-evidence" ELSE ""))
       LC_program = "Insur\Reports\Transaction.prl".
     
/* Call Report Engine Here */
                                                                                                                                                          
RUN util\R-Print.w (LC_Program,    /* Library Name */
                    LC_Report,     /* Report Name */
                    lc_report + "...",
                    "O",           /* Override Filter */
                    LC_Filter,     /* Filter */
                    "",            /* Parameters */
                    0).            /* #Copies */
END PROCEDURE.

