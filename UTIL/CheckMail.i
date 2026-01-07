/* File: util\CheckMail.i 
   Note: The following Variables must be already defined
         DEF VAR LC_Mail    AS CHAR NO-UNDO.
         IMG-MAIL   AS WIDGET-IMAGE
*/
DEF VAR LC_MailBox   AS CHAR    NO-UNDO.
DEF VAR LC_MailRead  AS CHAR    NO-UNDO.
DEF VAR LI_NewMail   AS INT     NO-UNDO.
DEF VAR LC_NewMail   AS CHAR    NO-UNDO.

DO WITH FRAME {&MY-FRAME}:
   ASSIGN LC_MailBox  = "_IN-MAIL (" + GC_UserID + " ^ U" + GC_UserDept + ")"
          LC_MailRead = ""
          LI_NewMail  = 0.
   FIND CODES WHERE CODES.Tbl_Name = "_MAIL-BOX"
                AND CODES.Code = GC_UserID NO-LOCK NO-ERROR.
   IF AVAILABLE CODES THEN 
      LC_MailRead = CODES.Eng_Full.
   FOR EACH CODES WHERE CODES.WordIndex CONTAINS LC_MailBox NO-LOCK:
       IF LOOKUP(CODES.Code, LC_MailRead) = 0 AND
          CODES.Eng_Short <> GC_UserID THEN
          LI_NewMail = LI_NewMail + 1.
   END. 
   IF LI_NewMail > 0 THEN DO:
      ASSIGN LC_Mail = " " + GC_UserID + ", you've got " + TRIM(STRING(LI_NewMail)) +
                                " New Mail" + (IF LI_NewMail > 1 THEN "s." ELSE ".").
      DISPLAY IMG-MAIL /* LC_Mail */ WITH FRAME {&MY-FRAME}.
      ENABLE  IMG-MAIL WITH FRAME {&MY-FRAME}.
   END.
   ELSE DO:
      LC_Mail = "".
      IF (GL_Admin AND NOT GL_Develop) OR 
         (GL_Develop AND
          LOOKUP(GC_UserID, "Nabil,Michel") > 0) THEN DO:
         DISPLAY IMG-MAIL /* LC_Mail */ WITH FRAME {&MY-FRAME}.
         ENABLE  IMG-MAIL WITH FRAME {&MY-FRAME}.
      END.
      ELSE
         HIDE IMG-MAIL LC_Mail IN FRAME {&MY-FRAME}.
   END.
END.
RETURN "".
