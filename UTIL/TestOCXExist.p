
{util\IsOCXRegistered.p}

DEF VAR lOCX AS LOG NO-UNDO.
lOCX = AreControlsRegistered("TreeView4GL").
MESSAGE lOCX
   VIEW-AS ALERT-BOX.
