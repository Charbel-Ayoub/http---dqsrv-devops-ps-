/*  Buttons in pushed state (2)
This example has some advantages over the older example Buttons in pushed state 
This example shows an easy way to create buttons that can have a "pushed" state.
These buttons are actually toggle-box widgets with an alternative layout. 
That is convenient because you don't need any special code to read and set 
the logical value: the usual statement toggle-1=TRUE will be sufficient to 
show the button in pushed state. 

Width and height are set high enough to fit the image. 
You can simply use the UIB/AB to do this. 
You don't really need to put images on these buttons: just don't use the 
    BS_ICON style (or BS_BITMAP) if you want to keep the label. 

Note: I could not manage to get a NO-FOCUS effect. 
      If you have ideas about this please let me know. 
   
run ToggleToButton (toggle-1:hwnd).


/* show an icon or bitmap on the button. There are several ways of 
   doing this. I got lazy so I chose this method for 32x32 icons. */

run SetIcon (toggle-1:hwnd, 'winupd.ico').
*/
{winapi\windows.i}
{winapi\proextra.i}
&GLOBAL-DEFINE GWL_HINSTANCE -6  
&GLOBAL-DEFINE GWL_STYLE -16
&GLOBAL-DEFINE BS_PUSHLIKE 4096
&GLOBAL-DEFINE BS_ICON 64
&GLOBAL-DEFINE BS_BITMAP 128
&GLOBAL-DEFINE BM_SETIMAGE 247
&GLOBAL-DEFINE IMAGE_ICON 1
&GLOBAL-DEFINE IMAGE_BITMAP 0
&GLOBAL-DEFINE BM_SETSTYLE 244

    
PROCEDURE ToggleToButton :                   
/* -------------------------------------------------------------------
   purpose: convert a toggle-box widget to a button.
   note   : don't call this more than once for each toggle-box widget 
   ------------------------------------------------------------------- */
  DEFINE INPUT PARAMETER hwnd AS INTEGER.
  
  def var styles      as integer no-undo.
  def var returnvalue as integer no-undo.

  /* find the current style and add some extra flags to it */
  run GetWindowLongA(hwnd, {&GWL_STYLE}, output styles).
  styles = styles + {&BS_ICON} + {&BS_PUSHLIKE}.
  
  /* according to MSDN you should apply the new style 
     using SendMessage(hwnd,BM_SETSTYLE,....) but it does not work for me */
  run SetWindowLongA(hwnd, {&GWL_STYLE}, styles, output styles).
  
  /* force a repaint: */
  run InvalidateRect(hwnd,0,1,output returnvalue).
 
END PROCEDURE.

 
    
PROCEDURE SetIcon :
  DEFINE INPUT PARAMETER hwnd         AS INTEGER.
  DEFINE INPUT PARAMETER IconFilename AS CHAR.
  
  def var hInstance   as integer no-undo.
  def var OldIcon     as integer no-undo.
  def var hIcon       as integer no-undo.

  RUN GetWindowLongA(hwnd,
                     {&GWL_HINSTANCE},
                     OUTPUT hInstance).
  RUN ExtractIconA (hInstance, IconFilename, 0, output hIcon).
  
  run SendMessageA( hwnd, 
                    {&BM_SETIMAGE}, 
                    {&IMAGE_ICON}, 
                    hIcon, 
                    output OldIcon).
      
/* free resources when the window closes, or earlier:
     run DestroyIcon (hIcon). */

   if OldIcon NE 0 then 
      run DestroyIcon (OldIcon).
   
END PROCEDURE.
       
PROCEDURE ExtractIconA EXTERNAL "shell32.dll" :
  DEFINE INPUT  PARAMETER hInst AS LONG.
  DEFINE INPUT  PARAMETER lpszExeFileName AS CHAR.
  DEFINE INPUT  PARAMETER nIconIndex AS LONG.
  DEFINE RETURN PARAMETER hIcon  AS LONG.
END PROCEDURE.

PROCEDURE DestroyIcon EXTERNAL "user32.dll" :
  DEFINE INPUT PARAMETER hIcon AS LONG.
END PROCEDURE.
  
PROCEDURE GetWindowLongA EXTERNAL "user32.dll" :
  DEFINE INPUT  PARAMETER phwnd       AS LONG.
  DEFINE INPUT  PARAMETER cindex      AS LONG.
  DEFINE RETURN PARAMETER currentlong AS LONG.
END PROCEDURE.

PROCEDURE SetWindowLongA EXTERNAL "user32.dll" :
  DEFINE INPUT  PARAMETER phwnd   AS LONG.
  DEFINE INPUT  PARAMETER cindex  AS LONG.
  DEFINE INPUT  PARAMETER newlong AS LONG.
  DEFINE RETURN PARAMETER oldlong AS LONG.
END PROCEDURE.

PROCEDURE InvalidateRect EXTERNAL "user32.dll" :
  DEFINE INPUT  PARAMETER hWnd        AS LONG.
  DEFINE INPUT  PARAMETER lpRect      AS LONG.
  DEFINE INPUT  PARAMETER bErase      AS LONG.
  DEFINE RETURN PARAMETER ReturnValue AS LONG.
END PROCEDURE.

PROCEDURE SendMessageA EXTERNAL "user32.dll" :
  DEFINE INPUT  PARAMETER hwnd        AS LONG.
  DEFINE INPUT  PARAMETER umsg        AS LONG.
  DEFINE INPUT  PARAMETER wparam      AS LONG.
  DEFINE INPUT  PARAMETER lparam      AS LONG.
  DEFINE RETURN PARAMETER ReturnValue AS LONG.
END PROCEDURE.

 

