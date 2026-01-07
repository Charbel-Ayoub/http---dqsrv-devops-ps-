/*   File: winapi\OpenDocument.p
  Purpose: Open a Document based on Windows association.
*/
{winapi\windows.i}

DEF INPUT PARAMETER document AS CHAR NO-UNDO.

DEF VAR executable AS CHAR NO-UNDO.
DEF VAR hInstance  AS INT  NO-UNDO.
  
  /* find the associated executable in registry */  
  Executable = fill("x", 255). /* =allocate memory */
  run FindExecutable{&A} in hpApi (document,
                                   "",
                                   INPUT-output Executable,
                                   output hInstance).

  /* if not found, show the OpenAs dialog from the Explorer */
  if hInstance>=0 and hInstance<=32 then  
     run ShellExecute{&A} in hpApi(0,
                                  "open",
                                  "rundll32.exe",
                                  "shell32.dll,OpenAs_RunDLL " + document,
                                  "",
                                  1,
                                  output hInstance).

  /* now open the document. If the user canceled the OpenAs dialog,
     this ShellExecute call will silently fail */
  run ShellExecute{&A} in hpApi  (0,
                                  "open",
                                  document,
                                  "",
                                  "",
                                  1,
                                  output hInstance).
RETURN "".


