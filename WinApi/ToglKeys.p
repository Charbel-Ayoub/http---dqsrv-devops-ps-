{\dqprog\winapi\windows.i}

def var CapsLockToggle as logical.
def var NumLockToggle as logical.
def var InsertToggle as logical.

run GetKeyToggleState (output CapsLockToggle, 
                       output NumLockToggle, 
                       output InsertToggle).

/* alter all three of them, for demonstration purposes */
run SetKeyToggleState (not CapsLockToggle, 
                       not NumLockToggle, 
                       not InsertToggle).

&GLOB  VK_CAPITAL 20
&GLOB  VK_INSERT 45
&GLOB  VK_NUMLOCK 144

procedure GetKeyToggleState :

  def output parameter CapsLockToggle as logical.
  def output parameter NumLockToggle as logical.
  def output parameter InsertToggle as logical.

  DEFINE VARIABLE KBState as MEMPTR.
  DEFINE VARIABLE CL as int.
  SET-SIZE(KBState) = 256.

  /* Get the current state of the keyboard */
  RUN GetKeyboardState(OUTPUT KBState).

  CapsLockToggle = get-byte(KBState, 1 + {&VK_CAPITAL}) MOD 2 = 1.
  NumLockToggle  = get-byte(KBState, 1 + {&VK_NUMLOCK}) MOD 2 = 1.
  InsertToggle   = get-byte(KBState, 1 + {&VK_INSERT})  MOD 2 = 1.

  SET-SIZE(KBState) = 0.	

end procedure.

/* ======================================================= */

procedure SetKeyToggleState :

   def input parameter CapsLockToggle as logical.
   def input parameter NumLockToggle as logical.
   def input parameter InsertLockToggle as logical.

   DEFINE VARIABLE KBState as MEMPTR.
   DEFINE VARIABLE CL as int.
   SET-SIZE(KBState) = 256.

   /* Get the current state of the keyboard */
   RUN GetKeyboardState(OUTPUT KBState).

   put-byte(KBState,1 + {&VK_CAPITAL})  = if CapsLockToggle then 1 else 0.
   put-byte(KBState,1 + {&VK_NUMLOCK})  = if NumLockToggle then 1 else 0.
   put-byte(KBState,1 + {&VK_INSERT})   = if InsertLockToggle then 1 else 0.
   
   RUN SetKeyboardState(INPUT KBState).
   SET-SIZE(KBState) = 0.	

end procedure.

PROCEDURE GetKeyboardState EXTERNAL {&USER}:
   DEFINE OUTPUT PARAMETER KBState as MEMPTR.
END PROCEDURE.

PROCEDURE SetKeyboardState EXTERNAL {&USER} :
   DEFINE INPUT PARAMETER KBState as MEMPTR.
END PROCEDURE.
