/*   File: lib\PlaySnd.p - Plays a waveform sound. 
     Note: This function replaces the obsolete function sndPlaySoundA. 
    Usage: RUN lib\PlaySnd.p ("sounds\Ringin.wav").
*/

&SCOP SND_ASYNC 1
&SCOP SND_NODEFAULT 2
&SCOP SND_APPLICATION 128
&SCOP SND_ALIAS 65536
&SCOP SND_FILENAME 131072
&SCOP SND_RESOURCE 262148

DEF INPUT PARAMETER WaveFile   AS CHAR    NO-UNDO.
DEF VAR             PlayStatus AS INTEGER NO-UNDO.

RUN PlaySoundA (WaveFile, 
                0, 
                {&SND_FILENAME},
                OUTPUT PlayStatus). 
RETURN "".

PROCEDURE PlaySoundA EXTERNAL "winmm.dll":
  DEFINE INPUT  PARAMETER  pszSound    AS CHAR.
  DEFINE INPUT  PARAMETER  hmod        AS LONG.
  DEFINE INPUT  PARAMETER  fdwSound    AS LONG.
  DEFINE RETURN PARAMETER  RetVal      AS LONG.
END PROCEDURE.


/* ADDITIONAL NOTES ****

a) The next example plays the system sound associated in Registry with 
   eventname "SystemExit". 
   This sound and others are found in registry key 
   "HKCU\AppEvents\Schemes\Apps\.Default". 

RUN PlaySoundA ("SystemExit", 
                0, 
                {&SND_ALIAS} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).


b) The next example plays an application-specific sound event.
   These can be registered in key "HKCU\AppEvents\Schemes\Apps\prowin32". 


RUN PlaySoundA ("CUSTOMER_DELETED", 
                0, 
                {&SND_APPLICATION} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).


c) It is also possible to link WAV resources into an executable or DLL. 
   Suppose the DLL is identified by handle hSounds and contains a sound resource 
   named "LOGIN_REJECTED" : 

RUN PlaySoundA ("LOGIN_REJECTED", 
                hSounds, 
                {&SND_RESOURCE} + {&SND_NODEFAULT},
                OUTPUT ReturnValue).

What about SND_ASYNC
--------------------
Sounds should be played asynchronous, especially when it is a long sound clip. 
Unfortunately I never succeeded in using the SND_ASYNC flag. 
If you know how to use SND_ASYNC please let me know? 
*/
