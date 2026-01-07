
/*     File: util\LockWindow.p
    Purpose: Lock Window for Changing its contents without flashing
 Parameters: hWndLock  specify a windows handle to request a lock for that window. 
                       Specify 0 to clear the lock.
             IsLocked  returns 0 if the function fails, nonzero if 
                       the function succeeds. 
      Notes: LockWindowUpdate temporarily disables drawing in the specified window. 
             While a window is locked you can change the appearance of the window 
             or the appearance and/or positions of its child windows (widgets). 
             These changes will not be drawn until the window is unlocked. 
             When the window is unlocked its area will be invalidated and will 
             eventually receive a WM_PAINT message. LockWindowUpdate will improve 
             the overall performance of a drawing operation when you need to modify 
             several widgets. 
             You should not move, resize, or hide/view the locked window while it 
             has a lock. If you do you will see the desktop or other surrounding 
             windows flash. 
             Only one window at a time can be locked.
             If LockWindowUpdate failed (returned IsLocked=0) it may be because 
             an other window owns the lock. This means you should not call 
             LockWindowUpdate(0,..) if you didn't get the lock in the first place, 
             because you may inadvertently unlock a different window
*/
PROCEDURE LockWindowUpdate EXTERNAL "user32.dll" :
  DEFINE INPUT  PARAMETER hWndLock AS LONG.
  DEFINE RETURN PARAMETER IsLocked AS LONG.
END PROCEDURE.

