/* *************************************************************************    
       File: insur\prod\SMADEF.i
    Purpose: Definitions for all SMA programs based on Strategy Like MV or PA 
************************************************************************* */
DEF VAR LC_Directory              AS CHAR NO-UNDO.
DEF VAR LC_Lang                   AS CHAR NO-UNDO.
DEF VAR LC_Action                 AS CHAR NO-UNDO.
DEF VAR POLCOM-RECID              AS RECID NO-UNDO.
DEF VAR LC_ProdKey                AS CHAR NO-UNDO.
DEF VAR LC_ProdStr                AS CHAR NO-UNDO.
DEF VAR LH_Widget                 AS WIDGET-HANDLE NO-UNDO.
DEF VAR LI_Error                  AS INT NO-UNDO.

&IF DEFINED(UIB_is_Running) EQ 0 &THEN
 DEF SHARED VAR lMainFleet AS LOG NO-UNDO.
 DEF SHARED VAR lFleetMbr AS LOG NO-UNDO.
 DEF SHARED VAR cFleetMain AS CHAR NO-UNDO.
 DEF SHARED VAR cFleetStr AS CHAR NO-UNDO.
 DEF SHARED VAR iFleetStrNo AS INT NO-UNDO.
&ELSE
 DEF VAR lMainFleet AS LOG NO-UNDO.
 DEF VAR lFleetMbr AS LOG NO-UNDO.
 DEF VAR cFleetMain AS CHAR NO-UNDO.
 DEF VAR cFleetStr AS CHAR NO-UNDO.
 DEF VAR iFleetStrNo AS INT NO-UNDO.
&ENDIF

DEF VAR XLC_CCurCode              AS CHAR NO-UNDO.
DEF VAR XLC_CCurDesc              AS CHAR NO-UNDO.
DEF VAR XLD_CCurRate              AS DEC  NO-UNDO.
DEF VAR XLC_LimCurDesc            AS CHAR NO-UNDO.
DEF VAR XLD_LimCurRate            AS DEC  NO-UNDO.
DEF VAR XLC_PolCurDesc            AS CHAR NO-UNDO.
DEF VAR XLD_PolCurRate            AS DEC  NO-UNDO.
DEF VAR XLD_CYDate                AS DATE NO-UNDO.
DEF VAR XLD_RIDate                AS DATE NO-UNDO.
DEF VAR XLI_RoundUp               AS INT  NO-UNDO.
DEF VAR XLI_PolicyYear            AS INT  NO-UNDO.
DEF VAR XLL_Amendment             AS LOG  NO-UNDO.
DEF VAR XLL_Proposal              AS LOG  NO-UNDO.
DEF VAR XLL_Renewal               AS LOG  NO-UNDO.
DEF VAR XLC_Beneficiary           AS CHAR NO-UNDO.
DEF VAR XLC_WordPol               AS CHAR NO-UNDO.
DEF VAR XLC_Message               AS CHAR NO-UNDO.

DEF VAR LD_RIPremium      AS DEC  NO-UNDO. /* Used in SetCover */ 

{incl\OfferPIN.i}

{insur\tech\TEMPSTR.i NEW}       /* Define TEMP-TABLE TEMPSTR */

DEF NEW SHARED TEMP-TABLE SMARATES LIKE SMARATES.
/*
&IF DEFINED(UIB_is_Running) NE 0 &THEN
{insur\prod\SMADebug.i}
&ENDIF
*/
IF GL_Develop THEN DO:
 {insur\prod\SMADebug.i}
END.

/* eof insur\prod\SMADef.i */
