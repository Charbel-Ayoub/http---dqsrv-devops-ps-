/* PlaySoundA
   PlaySoundA plays a waveform sound. 
   This function replaces the obsolete function sndPlaySoundA. */

&GLOB SND_ASYNC 1
&GLOB SND_NODEFAULT 2
&GLOB SND_LOOP 8
&GLOB SND_APPLICATION 128
&GLOB SND_ALIAS 65536
&GLOB SND_FILENAME 131072
&GLOB SND_RESOURCE 262148

PROCEDURE PlaySoundA EXTERNAL "winmm.dll" PERSISTENT :
  DEFINE INPUT PARAMETER  pszSound    AS CHAR.
  DEFINE INPUT PARAMETER  hmod        AS LONG.
  DEFINE INPUT PARAMETER  fdwSound    AS LONG.
  DEFINE RETURN PARAMETER ReturnValue AS LONG.
END PROCEDURE.

 
/* Notice the 'persistent' option: if the procedure is not declared as 
   persistent it will not be possible to use the SND_ASYNC flag. 
   Examples:
   In the first example, the first parameter is interpreted as a filename. 
   De default system sound ('ting') will be played if the specified filename 
   can not be found, because the flag SND_NODEFAULT is not specified. 

DEFINE VARIABLE ReturnValue AS INTEGER NO-UNDO.
RUN PlaySoundA ("c:\windows\media\logoff.wav", 
                0, 
                {&SND_FILENAME},
                OUTPUT ReturnValue). 
 

   The next example plays the system sound associated in Registry with eventname 
   "SystemExit". 
   This sound and others are found in registry key 
   "HKCU\AppEvents\Schemes\Apps\.Default". 

DEFINE VARIABLE ReturnValue AS INTEGER NO-UNDO.
RUN PlaySoundA ("SystemExit", 
                0, 
                {&SND_ALIAS} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).


   The next example plays an application-specific sound event.
   These can be registered in key "HKCU\AppEvents\Schemes\Apps\prowin32". 

DEFINE VARIABLE ReturnValue AS INTEGER NO-UNDO.
RUN PlaySoundA ("CUSTOMER_DELETED", 
                0, 
                {&SND_APPLICATION} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).


   It is also possible to link WAV resources into an executable or DLL. 
   Suppose the DLL is identified by handle hSounds and contains a sound 
   resource named "LOGIN_REJECTED" : 

DEFINE VARIABLE ReturnValue AS INTEGER NO-UNDO.
RUN PlaySoundA ("LOGIN_REJECTED", 
                hSounds, 
                {&SND_RESOURCE} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).


   The last example is submitted by Nenad Orlovic [norlovic@zg.tel.hr]. 
   Sounds should always be played asynchronous, especially when it is a long 
   sound clip, so the program can continue while the sound is playing. 
   This is done by adding the SND_ASYNC flag. This is only possible when the 
   PlaySoundA procedure is declared as persistent: otherwise Progress would 
   free the winmm.dll library immediately which would cause the sound to stop. 
   
   The example also uses SND_LOOP to repeat the sound. 
   SND_LOOP can not be used without SND_ASYNC. 
   
DEFINE VARIABLE ReturnValue AS INTEGER NO-UNDO.
RUN PlaySoundA ("c:\windows\media\logoff.wav",
                0,
                {&SND_FILENAME} + {&SND_ASYNC} + {&SND_LOOP},
                OUTPUT ReturnValue).

MESSAGE "Press OK to stop the music" VIEW-AS ALERT-BOX.

/* pass an invalid string to stop the music. 
   You should actually pass NULL, but then 
   pszSound should have been defined as LONG or MEMPTR: */
RUN PlaySoundA ("",
                0,
                {&SND_FILENAME} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).
MESSAGE "The music stopped" VIEW-AS ALERT-BOX.

 
Actually, Nenad submitted the more correct source where pszSound is 
declared as LONG. 
This allows to specify 0 instead of "" for stopping a sound but involves 
more work when you want to pass a string. 
Anyway, the point is: you have to use PERSISTENT if you want to use SND_ASYNC. 

*/
