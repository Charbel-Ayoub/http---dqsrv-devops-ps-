/* File: incl\RollBack.i */
DEF VAR LL_RollBack  AS LOG NO-UNDO.
RUN lib\CanDoIt.p  ("Liscence", "RollBack", OUTPUT LL_RollBack).
ASSIGN LL_RollBack  = LL_RollBack OR GL_Develop.
/* eof incl\RollBack.i */
