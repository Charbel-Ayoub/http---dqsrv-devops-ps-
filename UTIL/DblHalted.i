/* File: util\DblHalted.i */    
    IF LL_Halted THEN DO:
       ASSIGN LC_Running = "Process was Interrupted by User.".
       RUN LogMsg(LC_Running, YES).
       DISPLAY LC_Running WITH FRAME Dialog-Frame.
       RETURN "ERROR".
    END.
