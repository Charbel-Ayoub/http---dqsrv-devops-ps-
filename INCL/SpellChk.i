/*   File: incl\SpellChk.i
  Purpose: Spell check the contents of an Editor Widget passed as {1}
  Example: incl\SpellChk.i LC_Editor
*/
    DEF VAR wordAppl AS COM-HANDLE  NO-UNDO.
    DEF VAR i        AS INT         NO-UNDO.
    /*
     * First we need to determine if we are running on a system with Word for 
     * Office 95 or Office 97 since the Automation Objects are dramatically 
     * different. We do this by looking for a particular Object and if it fails
     * then we try the other version. This is done by accessing the system 
     * registry
     */

    LOAD "Word.Application" BASE-KEY "HKEY_CLASSES_ROOT" NO-ERROR. /* Open Registry key */
    IF error-status:error THEN DO:
        /* Office 95 Word 
      	  * When the Spell Check button is pressed, create an Automation Object 
      	  * for Word.Basic
	  * 
	  * Copy the text from cTest and put into a new file created in Word.
	  * The spelling check is done on that Word file and all changes are put
	  * into that unnamed file. This is all done by the ToolsSpelling() method.
	  *
	  * Once that completes, we take the updated contents of the unnamed file 
	  * and copy it back into the edit control on the Progress frame. We then 
	  * close the Automation Object without saving the file.
	  */
        CREATE "Word.Basic" wordAppl.
        NO-RETURN-VALUE wordAppl:FileNew.
        ASSIGN {1}.
        NO-RETURN-VALUE wordAppl:Insert({1}).
        ASSIGN i = wordAppl:ToolsSpelling NO-ERROR.
        NO-RETURN-VALUE wordAppl:AppHide("Microsoft Word").
        NO-RETURN-VALUE wordAppl:EditSelectAll.
        {1}:SCREEN-VALUE = wordAppl:Selection().
        NO-RETURN-VALUE wordAppl:FileClose(2).
        NO-RETURN-VALUE wordAppl:AppClose("Microsoft Word").
    END. 

    ELSE DO: 
        UNLOAD "Word.Application". /* Close Registry key */
        /* Office 97 Word
         * When the Spell Check button is pressed,create an Automation Object for 
         * Word.Application
         * Copy the text from {1} and put into a new document in an OLE 
         * Collection.  The spelling check is done on that document and all 
         * changes are put into that document. This is all done by the 
         * CheckGrammar() method.
         * Once that completes, we take the updated contents of the document 
         * and copy it back into the edit control on the Progress frame. We then 
         * quit the Automation Object.
         */

        CREATE "Word.Application" wordAppl.
        wordAppl:Documents:Add().
        ASSIGN {1}.
        wordAppl:Documents:Item(1):Range(0,0):InsertAfter({1}).
        wordAppl:Options:CheckGrammarWithSpelling = TRUE.
        wordAppl:Documents:Item(1):CheckGrammar().
        wordAppl:Visible = FALSE.
        {1}:SCREEN-VALUE=wordAppl:Documents:Item(1):Range(0,wordAppl:Documents:Item(1):Characters:Count):Text.
        /* 
         * The following two lines demonstrate a different way to do the 
         * selection of the text.
         *       wordAppl:Documents:Item(1):Select. 
         *       {1}:SCREEN-VALUE=wordAppl:Selection:Text.
         */
        wordAppl:Quit(0).
    END.
    RELEASE OBJECT wordAppl.

/* eof incl\SpellChk.i */
