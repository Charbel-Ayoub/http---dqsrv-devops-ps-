/*
         File:  lib\MenuCre.i
  Description:  - Creates a Dynamic Menu passed as a List (menu_desc) and,
                - Links it to an Object (par_handle) as a BAR-MENU if this
                  Object is a WINDOW or as a POPUP-MENU otherwise,
                - Menu Items are seperated by (main-del) Delimiter,
                - Each Menu Item may contain up to 3 Entries seperated by
                  (detail_del) Delimiter:
                    o Item Label preceeded by (-...) for levels,
                    o Item Flags, 2 CHAracters where:

                      C1 C2      Meaning
                      -- --      ------------------------------------------
                      H          Hide after Run
                      N          No Security Check (used for Help)
                      R          RULE,
                      S          SKIP,
                         C       Item is a CHECK-BOX originally CHECKED,
                         U       Item is a CHECK-BOX originally UNCHECKD,
                       
                      NOTes:
                      -----
                      1) DRS are Mutually Exclusive, and same for CU.
                      2) Menu Items running a Program must NOT have a
                         empty Flag since this program will determine
                         whether it is DISABLED or NOT.
                      3) The order in which these 2 CHAracters are used
                         is NOT important,
                      4) NOT CASe Sensitive,

                    o Module Name that would have a record in MODULES table.
                    
                CASE PROGRAM:     (FLAG contains no "CU")
                
                 IF Module does NOT exist in MODULES table OR
                   (Module is Empty AND Label <> "EXIT") , THEN:
                   - IF GL_DEVELOP    it will be CREATEd along with an
                     EMPTY record in ACCESS table to establish Security
                     access from the Menu Level.
                     
                   - IF NOT GL_DEVELOP THEN this Item will be excluded
                     from the Menu.
                     
                 ELSE (Module exists in MODULES) THEN:
                   - IF MODULES.Module_Status < 3 THEN 
                        IF NOT GL_DEVELOP it will be Excluded from Menu,
                        ELSE it will be Included,
                   ELSE (MODULES.Module_Status = 3 (Available) THEN
                        - FIND ACCESS with empty BUTTON and check
                          Security to Disable/Hide the Menu item).
                
                CASE CHECK-BOX:   (FLAG contains "CU")
                     

   Parameters:  INPUT       menu_desc   Menu Structure List,
                INPUT       par_handle  Parent Handle (Object),
                INPUT       main_del    Menu Items Delimiter,
                INPUT       detail_del  Item Entries Delimiter
                
       Author:  N. Salloum
      CREATEd:  09/15/95 -  7:39 pm
-------------------------------------------------------------*/

DEF VAR par_handle  AS WIDGET NO-UNDO.
DEF VAR main_del    AS CHA INIT ","   NO-UNDO. /* ITEM Delimiter CHAr */
DEF VAR detail_del  AS CHA INIT "|"   NO-UNDO. /* ENTRY Delimiter CHAr */

DEF VAR i         AS INT no-undo INIT 1.
DEF VAR j         AS INT NO-UNDO.
DEF VAR num_items AS INT NO-UNDO.
  
DEF VAR next_level  AS INT    NO-UNDO.
DEF VAR next_ENTRY  AS CHA    NO-UNDO.
DEF VAR next_label  AS CHA    NO-UNDO.
DEF VAR main_ENTRY  AS CHA    NO-UNDO.
DEF VAR main_label  AS CHA    NO-UNDO.
DEF VAR flags       AS CHA    no-undo INIT ",H,N,R,S,C,U,HN,NH".
DEF VAR flag        AS CHA    NO-UNDO.
DEF VAR mh          AS WIDGET NO-UNDO.
DEF VAR mb          AS WIDGET NO-UNDO.
DEF VAR pgm         AS CHA    NO-UNDO.
DEF VAR lbl         AS CHA    NO-UNDO.


/* EOF lib\MenuCre.i */