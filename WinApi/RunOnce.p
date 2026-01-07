/*   File: winapi\RunOnce.p
  Purpose: Disallowing multiple instances of your application
    Notes: Based on an example from Microsofts whitepaper 
           'Optimizing Applications for Windows NT Server Terminal Server 
           Edition, version 4.0'
           Suppose you want to prevent your Progress application to be launched 
           more than once on each computer. 
           The startup procedure would contain something like this: 
           
           IF IsAppAlreadyRunning(No, "MyProgressApplication") THEN DO:
              MESSAGE "'MyProgressApplication' is already running on this machine," SKIP
                      "only one instance is allowed."
                 view-as alert-box.
              QUIT.
           END.

           ...

           RUN LetAnotherInstanceRun("MyProgressApplication").
           
           There are several ways to implement this functionality. 
           This topic will use a mutex. A mutex is an object that can only be 
           owned by one thread at a time. 
           The general purpose of a mutex is to synchronize threads, ie to have 
           other threads wait until the mutex is released. So if your application 
           creates and owns a named mutex, other applications can not get 
           ownership of the same mutex. 
           
           Function  IsAppAlreadyRunning creates a named mutex, 
           procedure LetAnotherInstanceRun closes the mutex. 
*/

{winapi\windows.i}

DEF INPUT PARAMETER cAppName   AS CHAR NO-UNDO.

DEF VAR hAppRunningMutex AS INTEGER NO-UNDO INITIAL 0.

/* Function ValidateProductSuite checks if the application is installed on and 
            running on a Windows Terminal Server machine. There will be a 
            high-level API call for checking Product Suites in NT 5.0 but now 
            we will just have to read the registry ourselves: 

{winapi\windows.i}
*/

FUNCTION ValidateProductSuite RETURN LOGICAL (SuitName as char):

   def var key-hdl        as integer no-undo.
   def var lpBuffer       as memptr  no-undo.
   def var lth            as integer no-undo.
   def var datatype       as integer no-undo.
   def var ReturnValue    as integer no-undo.
   def var retval         as logical no-undo initial false.

   run RegOpenKeyA in hpApi 
                  ( {&HKEY_LOCAL_MACHINE},
                    "System\CurrentControlSet\Control\ProductOptions",
                    output key-hdl,
                    output ReturnValue).

   if ReturnValue NE {&ERROR_SUCCESS} then
      return FALSE.

   /* make buffer large enough
     The maximum size is supposed to be MAX_PATH + 1 */

   assign lth                = {&MAX_PATH} + 1
          set-size(lpBuffer) = lth.

   run RegQueryValueExA in hpApi 
                       ( key-hdl,
                         "ProductSuite",
                         0, /* reserved, must be 0 */
                         output datatype,
                         get-pointer-value(lpBuffer),
                         input-output lth,
                         output ReturnValue).
 
   if ReturnValue = {&ERROR_SUCCESS} then
       retval =  (get-string(lpBuffer,1)=SuitName).
   set-size(lpBuffer)=0.
   if key-hdl NE 0 then 
      run RegCloseKey in hpApi (key-hdl,output ReturnValue).
   return retval.
      
end function.


FUNCTION IsAppAlreadyRunning RETURN LOGICAL
   (p-OnePerSystem AS LOGICAL, p-AppName AS CHAR):
  
  DEF VAR ReturnValue AS INTEGER NO-UNDO.
  DEF VAR MutexName   AS CHAR    NO-UNDO.
  MutexName = ''.
  
  IF p-OnePerSystem AND 
     ValidateProductSuite ("Terminal Server") THEN 
     MutexName = MutexName + "Global\".
  MutexName = MutexName + p-AppName + ' is running'.
  RUN CreateMutexA in hpApi(0,0,MutexName, OUTPUT hAppRunningMutex).
  IF hAppRunningMutex NE 0 THEN DO:
     
     /* we should check GetLastError = ERROR_ALREADY_EXISTS, 
        but unfortunately GetLastError doesn't work with Progress until 9.0B */
     /* Instead we will try to get ownership of the Mutex.
        This will be easy if we created the mutex, but will be impossible if 
        another instance created the mutex (and still holds ownership) */
     RUN WaitForSingleObject in hpApi (hAppRunningMutex,100, OUTPUT ReturnValue).
     IF NOT (ReturnValue={&WAIT_ABANDONED} OR 
             ReturnValue={&WAIT_OBJECT_0}) THEN DO:
        RUN CloseHandle in hpApi(hAppRunningMutex, OUTPUT ReturnValue).
        hAppRunningMutex = 0.
     END.
  END.
  RETURN (hAppRunningMutex=0).  
END.



/* The first parameter, p-OnePerSystem specifies if the application is allowed 
   to run more than once per system. This is useful when the application is 
   installed on Microsoft Windows Terminal Server hosting multiple users. 
   If p-OnePerSystem = No, the application can be launched once by each user. 
   If p-OnePerSystem = Yes the application can run only once on the entire 
   Terminal Server system, in other words: by only one user at a time. 
   This might be useful for batch processes perhaps? 
   
   Procedure LetAntotherInstanceRun closes the mutex, making it available to 
   other threads. This decreases the usage-count of the mutex. If the usage-count 
   decreases to zero (like now) the mutex will be deleted. 
   It is not very important to run this procedure because the mutex will be 
   closed automatically by Windows when the Progress session quits. 
*/

IF IsAppAlreadyRunning(Yes, cAppName) THEN DO:
   MESSAGE cAppName " is already running on this machine," SKIP
           "Only ONE instance is Allowed."
      VIEW-AS ALERT-BOX WARNING.
   RETURN "ERROR".
END.
RETURN "".

PROCEDURE LetAnotherInstanceRun :
  DEFINE INPUT PARAMETER p-AppName AS CHAR NO-UNDO.
  DEF  VAR ReturnValue AS INTEGER NO-UNDO.
  IF hAppRunningMutex NE 0 THEN DO:
        RUN CloseHandle in hpApi(hAppRunningMutex, OUTPUT ReturnValue).
        hAppRunningMutex = 0.
  END.
END PROCEDURE.
