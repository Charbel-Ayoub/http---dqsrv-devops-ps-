/***************************************************************************************
         File: incl\CreateButt.i
  Description: Dynamic Buttons creation for the PivotTbl program
  
  Author : Wassim EL-DEEK.
  
  notes: this include file is placed in the main block of "PivotTbl.w" to create the 
         buttons dynamically.

*****************************************************************************************/

DEF VAR I    AS  INT             NO-UNDO.
DEF VAR J    AS  DEC             NO-UNDO. 
DEF VAR K    AS  DEC             NO-UNDO.
     
ASSIGN Num_Butt = NUM-ENTRIES(pButtons) - 1
       Num_ButtD = NUM-ENTRIES(pData) - 1.

IF Num_Butt = 0 OR Num_ButtD = 0 THEN DO:
    MESSAGE "At least one Col or Row Button and one Data Button should exist !." VIEW-AS ALERT-BOX ERROR.
    LEAVE.
END.
   
IF Num_Butt > 12 OR Num_ButtD > 12 THEN DO:
       MESSAGE "Number of Buttons exceeds maximum limit!" VIEW-AS ALERT-BOX ERROR.
       LEAVE.
END.
          
IF Num_Butt > 8 OR Num_ButtD > 8 THEN
     ASSIGN FRAME MAIN-FRAME:WIDTH = 140
            RECT-82:WIDTH = 80
            Btn_Cancel:COL = 127
            Btn_Close:COL = 121
            RECT-83:WIDTH = 80.
             
ELSE IF Num_Butt > 4 OR Num_ButtD > 4 THEN 
             ASSIGN FRAME MAIN-FRAME:WIDTH = 121
                    RECT-82:WIDTH = 62
                    Btn_Cancel:COL = 109
                    Btn_Close:COL = 103
                    RECT-83:WIDTH = 62.
                   

IF Num_Butt > 8 THEN
        ASSIGN RECT-81:WIDTH = 56.
ELSE IF Num_Butt > 4 THEN 
        ASSIGN RECT-81:WIDTH = 38.

IF Num_ButtD > 8 THEN 
        ASSIGN RECT-84:WIDTH = 56.
ELSE IF Num_ButtD > 4 THEN 
        ASSIGN RECT-84:WIDTH = 40.
      
   
ASSIGN ColCount = 0
       RowCount = 0
       DATACount = 0
       RectFlag = "OneROW"
       J = 0.2
       K = 0.2.
   
DO I = 1 TO Num_Butt:
   IF I > 0 THEN DO:
         FIND FIRST CRBUTTONS WHERE CRBUTTONS.Butt-Name = "BUTTON" + STRING(I) NO-LOCK NO-ERROR.
         IF NOT AVAILABLE CRBUTTONS THEN DO:
             CREATE CRBUTTONS.
                       ASSIGN CRBUTTONS.Butt-Numb = I
                              CRBUTTONS.Butt-Name = "BUTTON" + STRING(I)
                              CRBUTTONS.Butt-Label = ENTRY(1,ENTRY(I,pButtons),";")
                              CRBUTTONS.Butt-Type = ENTRY(2,ENTRY(I,pButtons),";")
                              CRBUTTONS.Butt-ROW = (IF I <= 4 THEN  I + RECT-81:ROW - 0.92 + J ELSE 
                                                   (IF I <= 8 THEN I + RECT-81:ROW + J - 5.7 ELSE I + RECT-81:ROW + J - 10.45))  
                              CRBUTTONS.Butt-COL = (IF I <= 4 THEN 80 ELSE IF I <= 8 THEN 98 ELSE 116).
         END.
                             
         CREATE BUTTON Btn1
                 
                ASSIGN ROW = (IF I <= 4 THEN  I + RECT-81:ROW - 0.92 + J ELSE 
                             (IF I <= 8 THEN I + RECT-81:ROW + J - 5.7 ELSE I + RECT-81:ROW + J - 10.45))
                       COL = (IF I <= 4 THEN 80 ELSE IF I <= 8 THEN 98 ELSE 116)
                       LABEL = ENTRY(1,ENTRY(I,pButtons),";")
                       FRAME = FRAME MAIN-FRAME:HANDLE
                       SENSITIVE = TRUE
                       VISIBLE = TRUE
                       MOVABLE = TRUE
                       FONT = 1
                       WIDTH = 16
                       HEIGHT = 1.19
                       NAME = "BUTTON" + STRING(I)
                       TRIGGERS:
                            ON SELECTION,CHOOSE
                                    PERSISTENT RUN PROCESS_SEL(Btn1).
                                
                            ON START-MOVE
                                    persistent RUN Process_StMove(Btn1).
                                
                            ON END-MOVE
                                    persistent RUN Process_EndMove ( Btn1, CRBUTTONS.Butt-Numb,CRBUTTONS.Butt-ROW ,CRBUTTONS.Butt-COL).                                    
                                    
                        END TRIGGERS.    
           ASSIGN CRBUTTONS.Butt-HANDLE = Btn1.
          
     END.
       ASSIGN J = J + 0.19.           
END.


DO I = 1 TO Num_ButtD:
   IF I > 0 THEN DO:
         CREATE DBUTTONS.
                   ASSIGN DBUTTONS.Butt-Numb = I
                          DBUTTONS.Butt-Name = "BUTTOND" + STRING(I) 
                          DBUTTONS.Butt-Label = ENTRY(1,ENTRY(I,pData),";")
                          DBUTTONS.Butt-Type = ENTRY(2,ENTRY(I,pData),";")
                          DBUTTONS.Butt-ROW = (IF I <= 4 THEN  I + RECT-84:ROW - 0.92 + k  ELSE 
                                               (IF I <= 8 THEN I + RECT-84:ROW + k - 5.7 ELSE I + RECT-84:ROW + k - 10.45))  
                          DBUTTONS.Butt-COL = (IF I <= 4 THEN 80 ELSE IF I <= 8 THEN 98 ELSE 116).
                          
         CREATE BUTTON Btn1
                  ASSIGN ROW = (IF I <= 4 THEN  I + RECT-84:ROW - 0.92 + k  ELSE 
                               (IF I <= 8 THEN I + RECT-84:ROW + k - 5.7 ELSE I + RECT-84:ROW + k - 10.45))
                         COL = (IF I <= 4 THEN 80 ELSE IF I <= 8 THEN 98 ELSE 116)
                         LABEL = ENTRY(1,ENTRY(I,pData),";")
                         FRAME = FRAME MAIN-FRAME:HANDLE
                         SENSITIVE = TRUE
                         VISIBLE = TRUE
                         MOVABLE = TRUE
                         FONT = 1
                         WIDTH = 16
                         HEIGHT = 1.19
                         NAME = "BUTTOND" + STRING(I)
                         TRIGGERS:
                              ON SELECTION,CHOOSE
                                    PERSISTENT RUN PROCESS_DataSEL(Btn1).  
                              ON START-MOVE
                                    persistent RUN Process_StMove(Btn1).
                              ON END-MOVE
                                    persistent RUN Process_DTEndMove ( Btn1, DBUTTONS.Butt-Numb,DBUTTONS.Butt-ROW ,DBUTTONS.Butt-COL).                                    
                         END TRIGGERS.    
           ASSIGN DBUTTONS.Butt-HANDLE = Btn1.
     END.
     ASSIGN k = k + 0.19.           

END.
