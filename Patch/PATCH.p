&SCOPED-DEFINE PatchTitle           "Adjust Quota Share Percentage for Group Indevco"
&SCOPED-DEFINE PatchVersion         15
&SCOPED-DEFINE PatchDate            "25/11/2008"
&SCOPED-DEFINE PatchNeedsBckup      NO

DEF INPUT  PARAMETER PI_VERSION AS INT  NO-UNDO.
DEF OUTPUT PARAMETER PC_RETURN  AS CHAR NO-UNDO.
{INCL\SYSVAR.I}
DEF BUFFER P-CODES FOR CODES.
DEF BUFFER B-DOCPRINT FOR DOCPRINT.
DEF BUFFER B-DOCDET   FOR DOCDET.
/******************/
{Patch\PatchBeg.i}
/******************/
DEF BUFFER B-Codes FOR Codes.

/************************************************/
FIND CODES WHERE CODES.TBL_NAME = "_PATCHES"
             AND CODES.CODE     = "_00000"   NO-LOCK NO-ERROR.
IF CODES.ENG_Short = "Started" THEN DO:
   DO TRANSACTION
       ON ERROR  UNDO, RETURN "ERROR"
       ON QUIT   UNDO, RETURN "ERROR"
       ON ENDKEY UNDO, RETURN "ERROR"
       ON STOP   UNDO, RETURN "ERROR":

       /**Insert your Code here***/

       FOR EACH CESSION WHERE CESSION.Product   = "grh"
                         AND CESSION.Policy_No > 0
                         AND CESSION.Pol_SerNo = 697923
                         AND CESSION.CSerNo    = 0
                         AND CESSION.Rec_Sign  = "0":
           ASSIGN CESSION.Sum_Insured = 100
                  CESSION.Sum_at_Risk = 100
                  CESSION.QsPct       = 100
                  CESSION.QsSAR       = 100.
       END.

       /** **/
       RUN LogPatch("Phase2").
   END.
END.
/******************/
{Patch\PatchEnd.i}
RETURN "".

{Patch\Patch.i}

