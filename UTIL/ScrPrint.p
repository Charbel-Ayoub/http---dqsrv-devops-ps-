    DEFINE VARIABLE chWordApplication AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chDocument        AS COM-HANDLE NO-UNDO.
    DEFINE VARIABLE chRange           AS COM-HANDLE NO-UNDO.
    RUN adecomm\_setcurs.p ("WAIT").
    LOAD "Word.Application" BASE-KEY "HKEY_CLASSES_ROOT" NO-ERROR. /* Open Registry key */
    IF error-status:error THEN DO:
      UNLOAD "Word.Application". /* Close Registry key */
      RUN adecomm\_setcurs.p ("").
      message "You must have Microsoft Word 95 or Microsoft Word 97" skip
              "loaded on your computer before Print Screen will work."
              view-as alert-box.
      return.
    END.
    UNLOAD "Word.Application". /* Close Registry key */
    CREATE "Word.Application" chWordApplication.
    chWordApplication:Visible = true.
    chDocument = chWordApplication:Documents:Add().
    chRange = chDocument:Range().
    chRange:Paste().
    chDocument:PrintPreview().
     pause 5.
     chWordApplication:Quit(0). /* 0 for do not save changes to document */
    RELEASE OBJECT chWordApplication.
    RELEASE OBJECT chDocument.
    RELEASE OBJECT chRange.
    RUN adecomm\_setcurs.p ("").     
