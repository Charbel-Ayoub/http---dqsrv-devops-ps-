/* =======================================================================
   FILE: util\ims.p
PURPOSE: INSURANCE MANAGEMENT SYSTEM 
         Startup Program. 
==========================================================================*/

/* *** APPLICATION SYSTEM VARIABLES ****************** */
{incl\sysvar.i "NEW" "GLOBAL"}
/*
run WinAPI\wSplash.w PERSISTENT(INPUT "Insurance Management System v2.0",
                         INPUT chr(169) + " 1997, Data Quest sal. All rights reserved",
                         INPUT 5).
*/
DEF VAR LC_DBName  AS CHAR NO-UNDO.
DEF VAR LC_Connect AS CHAR NO-UNDO.
DEF VAR LC_Network AS CHAR NO-UNDO.
DEF VAR LC_Develop AS CHAR NO-UNDO.
DEF VAR LC_Param   AS CHAR NO-UNDO.
DEF VAR dSpaceLeft AS DEC  NO-UNDO.

DEF VAR dTotalSpace AS DEC  NO-UNDO.

/* Check Space Left on Drive C: */

RUN util\VolumeSpace.p ("C","MB", OUTPUT dSpaceLeft, OUTPUT dTotalSpace).
IF RETURN-VALUE <> "" THEN DO:
   RUN util\VolSpace.p ("C", OUTPUT dSpaceLeft).
END.
IF dSpaceLeft < 50 THEN DO:
   MESSAGE "Space Left on Drive C:" dSpaceLeft "< 50 MBytes" SKIP(1)
           "At least 50 MBytes of Free Space are" SKIP
           " Required on Drive C: to run IMS.2"
      VIEW-AS ALERT-BOX ERROR
     TITLE "Drive C: Space Left Not Enough".
   RETURN.
END.

ASSIGN LC_Param = IF SESSION:PARAMETER = "" 
                     THEN "ims2.ini" ELSE SESSION:PARAMETER.
       
/* *** PHYSICAL DATABASE NAME ************************ */

LOAD LC_Param BASE-KEY "INI".
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQDBName"
              VALUE   LC_DBName.
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQConnect"
              VALUE   LC_Connect.
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQNetwork"
              VALUE   LC_Network.
ASSIGN GL_Network = (LC_Network = "yes").
GET-KEY-VALUE SECTION "DQ-Setup"
              KEY     "DQDevelop"
              VALUE   LC_Develop.

IF NOT CONNECTED("ims") THEN DO:
   /* MESSAGE "Parameter:" LC_Param SKIP
           "DB Name:" LC_DBName SKIP
           "Connect:" LC_Connect SKIP
           "Develop:" LC_Develop SKIP
           "Network:" LC_Network SKIP. */
   CONNECT VALUE(LC_DBName) VALUE(LC_Connect) -ld ims -U AppUser -P nopassword.
   ASSIGN SESSION:TIME-SOURCE = "ims".   /* Use DB Server Date & Time */
END.

/* *** CHECK LICENSE AGREEMENT AND LOGIN ************* */

RUN util\liscence.w.

IF GC_UserID <> ? THEN DO:
   ASSIGN SESSION:TIME-SOURCE = "ims"
          SESSION:TOOLTIPS    = yes
          GL_Develop = (caps(encode(substr(GC_License,5,16))) = LC_Develop) AND
                       (GI_UserNo < 10) AND (GC_UserDept = "99")
          GL_Develop = (IF GL_Develop = ? THEN no ELSE GL_Develop).
   /* MESSAGE "Develop:" caps(encode(substr(GC_License,5,16))) SKIP
           ".INI:"  LC_Develop SKIP
           "Developer?" GL_Develop. */
   /* Check if Not Developer and Application is Already Running: 
      - For Non Terminal Server: Pass the Application Name "IMS"
      - For Terminal Server: Pass then App.Name + User.Terminal.Station#
        Note that USERS table must include a TSStno > 0 for those users
        allowed to use Terminal Server Access. 
   */
   IF NOT GL_Develop THEN DO:
      RUN winApi\RunOnce.p ("IMS"  + GC_Station).
      IF RETURN-VALUE <> "" THEN DO:
         QUIT.
      END.
   END.
 IF GL_Develop THEN SESSION:TIME-SOURCE = "". 
   RUN util\main.p.
   IF GL_DEVELOP 
      THEN RETURN. /* To Procedure Editor w/Connection */
END.

DELETE PROCEDURE DQ-LIB1.
DISCONNECT ims.
QUIT.

/* eof util\ims.p */
