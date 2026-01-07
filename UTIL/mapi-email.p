&ANALYZE-SUSPEND _VERSION-NUMBER UIB_v8r12
&ANALYZE-RESUME
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Procedure 
/*--------------------------------------------------------------------------
    File        : mapi-email.p
    Purpose     : sending emails by mapi in windows 32 bit OS

    Syntax      : RUN mapi-email.p (INPUT  "{sender}", /* charater .. maximam 254 characters .. leave blank to use default sender */
                                    INPUT  "{mailto list}", /* recipients list.. comma seperated string ..  limited entries */  
                                    INPUT  "{cc: list}",    /* cc list .. comma seperated string ..  limited entries */  
                                    INPUT  "{bcc: list}",   /* bcc list.. comma seperated string ..  limited entries */  
                                    INPUT  "{subject}",  /* charater .. maximam 254 characters*/  
                                    INPUT  "{message body}",  /* charater .. */
                                    INPUT  "{attachments}", /* attachments .. comma seperated string ..  limited entries */ 
                                    OUTPUT {your variable}  /* Error Message output variable */
                                    ) NO-ERROR.
              

    Description : sending emails by using windows mapi (32 bit version)

    Author(s)   : Allen Chang (Chinsien@aol.com)
    Created     : 01/01/2000
    Notes       : original code from http://www.global-shared.com/api
    
  ------------------------------------------------------------------------*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

DEFINE INPUT  PARAMETER ip-Sender      AS CHARACTER  NO-UNDO.
DEFINE INPUT  PARAMETER ip-Mailto      AS CHARACTER  NO-UNDO.
DEFINE INPUT  PARAMETER ip-CC          AS CHARACTER  NO-UNDO.
DEFINE INPUT  PARAMETER ip-BCC         AS CHARACTER  NO-UNDO.
DEFINE INPUT  PARAMETER ip-Subject     AS CHARACTER  NO-UNDO.
DEFINE INPUT  PARAMETER ip-Body        AS CHARACTER  NO-UNDO.
DEFINE INPUT  PARAMETER ip-AttachFiles AS CHARACTER  NO-UNDO.
DEFINE OUTPUT PARAMETER op-ErrorMsg    AS CHARACTER  NO-UNDO.

/**** this program only works with windows 32 bit version */
PROCEDURE MAPISendMail EXTERNAL "mapi32" :
  DEFINE INPUT  PARAMETER lhSession  AS LONG.
  DEFINE INPUT  PARAMETER ulUIParam  AS LONG.
  DEFINE INPUT  PARAMETER lpMessage  AS LONG. /* get-pointer-value(memptr) */
  DEFINE INPUT  PARAMETER flFlags    AS LONG.
  DEFINE INPUT  PARAMETER ulReserved AS LONG.
  DEFINE RETURN PARAMETER wretcode   AS LONG.
END PROCEDURE.


/******************* program configuration ********************/

&GLOBAL-DEFINE MAX-MAILTO   20  /* maximum number of mailto recipients allowed */
&GLOBAL-DEFINE MAX-CC       10  /* maximum number of cc recipients allowed */
&GLOBAL-DEFINE MAX-BCC      10  /* maximum number of bcc recipients allowed */
&GLOBAL-DEFINE MAX-FILE      5  /* maximum number of attached files allowed */

&GLOBAL-DEFINE Login         1  /* 1 enable  0 disable */
&GLOBAL-DEFINE NewSession    2  /* 2 enable  0 disable */
&GLOBAL-DEFINE AutoSend      0  /* 8 disable 0 enable */

/******************* program configuration ********************/

/***  message meme define ***/
DEFINE VARIABLE m-SubjPtr             AS MEMPTR.
DEFINE VARIABLE m-TextPtr             AS MEMPTR.

/*** use default ----->
DEFINE VARIABLE m-SenderPtr           AS MEMPTR.
DEFINE VARIABLE m-OriginDescPtr       AS MEMPTR.
<------- *************/

DEFINE VARIABLE m-RecipDescPtr        AS MEMPTR.
DEFINE VARIABLE m-FileDescPtr         AS MEMPTR.
DEFINE VARIABLE m-MessageDescPtr      AS MEMPTR.

/*** recipients mem define ***/
DEFINE VARIABLE m-MailtoPtr           AS MEMPTR     EXTENT {&MAX-MAILTO}.
DEFINE VARIABLE m-CCPtr               AS MEMPTR     EXTENT {&MAX-CC}.
DEFINE VARIABLE m-BCCPtr              AS MEMPTR     EXTENT {&MAX-BCC}.

/*** attached files define ***/
DEFINE VARIABLE m-AttachFilePtr       AS MEMPTR     EXTENT {&MAX-FILE}.
DEFINE VARIABLE m-FileNamePtr         AS MEMPTR     EXTENT {&MAX-FILE}.

DEFINE VARIABLE v-Mailto-Count        AS INTEGER    NO-UNDO.
DEFINE VARIABLE v-CC-Count            AS INTEGER    NO-UNDO.
DEFINE VARIABLE v-BCC-Count           AS INTEGER    NO-UNDO.

DEFINE VARIABLE v-RecipCount          AS INTEGER    NO-UNDO.
DEFINE VARIABLE v-FileCount           AS INTEGER    NO-UNDO.

DEFINE VARIABLE v-index               AS INTEGER    NO-UNDO.
DEFINE VARIABLE v-Pointer             AS INTEGER    NO-UNDO.

DEFINE VARIABLE v-ReturnNumber        AS INTEGER    NO-UNDO.    

DEFINE VARIABLE v-StackSize           AS INTEGER    INITIAL 24 NO-UNDO.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Procedure



/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD GetCode Procedure 
FUNCTION GetCode RETURNS CHARACTER
  ( INPUT ip-Code AS INTEGER )  FORWARD.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Procedure
   Allow: 
   Frames: 0
   Add Fields to: Neither
   Other Settings: CODE-ONLY COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* *************************  Create Window  ************************** */

&ANALYZE-SUSPEND _CREATE-WINDOW
/* DESIGN Window definition (used by the UIB) 
  CREATE WINDOW Procedure ASSIGN
         HEIGHT             = .58
         WIDTH              = 40.
/* END WINDOW DEFINITION */
                                                                        */
&ANALYZE-RESUME
 



&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Procedure 


/* ***************************  Main Block  *************************** */

RUN initialize NO-ERROR.
IF ERROR-STATUS:ERROR THEN RETURN ERROR.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE build_attach_files Procedure 
PROCEDURE build_attach_files :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  

  DEFINE VARIABLE v-FullName      AS CHARACTER NO-UNDO.
  DEFINE VARIABLE v-FileName      AS CHARACTER NO-UNDO.
  DEFINE VARIABLE v-FileMemSize   AS INTEGER   NO-UNDO.
  DEFINE VARIABLE v-Position      AS INTEGER   NO-UNDO.    
    
  
  ASSIGN v-FileCount             = NUM-ENTRIES(ip-AttachFiles)
         v-Pointer               = 1
         v-Position              = LENGTH(ip-Body) + 2
         v-FileMemSize           = v-Pointer + v-FileCount * v-StackSize
         SET-SIZE(m-FileDescPtr) = v-FileMemSize
  NO-ERROR.
  
  IF ERROR-STATUS:ERROR THEN RUN getError.
  
  DO v-index = 1 TO v-FileCount
  ON ERROR UNDO, RETURN ERROR:
     
     ASSIGN v-FullName = ENTRY(v-index, ip-AttachFiles)
            SET-SIZE(m-AttachFilePtr[v-index])     = LENGTH(v-FullName) + 1  /* maximum = 255 */
            PUT-STRING(m-AttachFilePtr[v-index],1) = v-FullName              /* File pathname */
            /* extract v-FileName (starting on last \) from filefullname p.s. first five chars always blank */
            v-FileName = "     ":U  + SUBSTRING(v-FullName,R-INDEX(v-FullName,"\":U) + 1)
            SET-SIZE(m-FileNamePtr[v-index]) = LENGTH(v-FileName) + 1 /* maximum = 255 */          
            PUT-STRING(m-FileNamePtr[v-index],1) = v-FileName /* File name */         

            PUT-LONG(m-FileDescPtr,v-Pointer)      = 0 /* Reserved */ 
            PUT-LONG(m-FileDescPtr,v-Pointer + 4)  = 0 /* Flags 0 = data file */
            PUT-LONG(m-FileDescPtr,v-Pointer + 8)  = v-Position  /* Position */
            PUT-LONG(m-FileDescPtr,v-Pointer + 12) = GET-POINTER-VALUE(m-AttachFilePtr[v-index])  /* PathName */
            PUT-LONG(m-FileDescPtr,v-Pointer + 16) = GET-POINTER-VALUE(m-FileNamePtr[v-index]) /* v-FileName */ 
            PUT-LONG(m-FileDescPtr,v-Pointer + 20) = v-index /* File ID */
            v-Pointer  = v-Pointer  + v-StackSize
            v-Position = v-Position + LENGTH(v-FullName)
     NO-ERROR.
     
     IF ERROR-STATUS:ERROR THEN RUN getError.

  END. /* repeat files */
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE build_email Procedure 
PROCEDURE build_email :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  

  /* ---------------- Build Subject ------------------------ */
 
  ASSIGN SET-SIZE(m-SubjPtr) = LENGTH(ip-Subject) + 1 /* maximum = 255 */ 
         PUT-STRING(m-SubjPtr,1) = ip-Subject 
  NO-ERROR.
  IF ERROR-STATUS:ERROR THEN RUN getError.


  /* ---------------- Build Body details ------------------------ */
  /* basically, there is no limit on these.. unless ur machine can't find the block big enough in memory */
  ASSIGN SET-SIZE(m-TextPtr) = LENGTH(ip-Body) + 1 + (IF ip-AttachFiles = "":U THEN 0 ELSE 3)
         /* if file attached place at end of ip-Body with line skip */
         PUT-STRING(m-TextPtr,1) = ip-Body + (IF ip-AttachFiles = "":U THEN "":U ELSE CHR(10) + CHR(10) + " ":U) 
  NO-ERROR.  
  IF ERROR-STATUS:ERROR THEN RUN getError.
                                    

  /* ---------------- Build Originator details ------------------------ */

  /****  it's always good to use default ------>
  ASSIGN SET-SIZE(m-SenderPtr) = LENGTH(ip-Sender) + 1  /* maximum = 255 */
         PUT-STRING(m-SenderPtr,1) = ip-Sender   /* Sender name */
         SET-SIZE(m-OriginDescPtr)    = 25.
         PUT-LONG(m-OriginDescPtr,1)  = 0. /* Reserved */ 
         PUT-LONG(m-OriginDescPtr,5)  = 0. /* RecipClass 0 = MAPI_ORIG */ 
         PUT-LONG(m-OriginDescPtr,9)  = GET-POINTER-VALUE(m-SenderPtr).  /* Name */
         PUT-LONG(m-OriginDescPtr,13) = 0. /* Address */ 
         PUT-LONG(m-OriginDescPtr,17) = 0. /* EID Size */ 
         PUT-LONG(m-OriginDescPtr,21) = 0. /* Entry ID */
  NO-ERROR.
  IF ERROR-STATUS:ERROR THEN RUN getError.

  <---------------****************************/
 
  /* ----------------Build Recipient details -------------------------- */

  RUN build_recipients NO-ERROR. 
  IF ERROR-STATUS:ERROR THEN RETURN ERROR.
 
  /* --------------- Build Attached File Details ------------------- */
  IF ip-AttachFiles <> "":U THEN 
  DO:
     RUN build_attach_files NO-ERROR. 
     IF ERROR-STATUS:ERROR THEN RETURN ERROR.
  END. /* attachment file */
 
 
  /* ---------- Build Message Details ------------------- */

  ASSIGN SET-SIZE(m-MessageDescPtr)    = 49
         PUT-LONG(m-MessageDescPtr,1)  = 0  /* Reserved */
         PUT-LONG(m-MessageDescPtr,5)  = GET-POINTER-VALUE(m-SubjPtr)  /* ip-Subject */
         PUT-LONG(m-MessageDescPtr,9)  = GET-POINTER-VALUE(m-TextPtr)  /* Text */
         PUT-LONG(m-MessageDescPtr,13) = 0 /* MessageType */ 
         PUT-LONG(m-MessageDescPtr,17) = 0 /* DateReceived */ 
         PUT-LONG(m-MessageDescPtr,21) = 0 /* ConversationID */ 
         PUT-LONG(m-MessageDescPtr,25) = 1  /* Flags */
         PUT-LONG(m-MessageDescPtr,29) = 0 /* GET-POINTER-VALUE(m-OriginDescPtr) */  /* Originator */ 
         PUT-LONG(m-MessageDescPtr,33) = v-RecipCount  /* RecipCount */
         PUT-LONG(m-MessageDescPtr,37) = GET-POINTER-VALUE(m-RecipDescPtr)  /* Recips */
         PUT-LONG(m-MessageDescPtr,41) = (IF ip-AttachFiles = "":U THEN 0 ELSE v-FileCount)  /* FileCount */
         PUT-LONG(m-MessageDescPtr,45) = (IF ip-AttachFiles = "":U THEN 0 ELSE GET-POINTER-VALUE(m-FileDescPtr))
  NO-ERROR. /* Files */
  
  IF ERROR-STATUS:ERROR THEN RUN getError.
  
  /* EO Build Message Details */
 
 
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE build_recipients Procedure 
PROCEDURE build_recipients :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  
  DEFINE VARIABLE v-RecipSize           AS INTEGER    NO-UNDO.
  DEFINE VARIABLE v-OneRecip            AS CHARACTER  NO-UNDO. 
  
 
  /* ----------------Build Recipient details -------------------------- */

  ASSIGN v-Mailto-Count           = NUM-ENTRIES(ip-mailto)       
         v-CC-Count               = NUM-ENTRIES(ip-cc)
         v-BCC-Count              = NUM-ENTRIES(ip-bcc)
         v-Pointer                = 1
         v-RecipCount             = v-Mailto-Count + v-CC-Count + v-BCC-Count 
         v-RecipSize              = v-Pointer + (v-Mailto-Count + v-CC-Count + v-BCC-Count) * v-StackSize
         SET-SIZE(m-RecipDescPtr) = v-RecipSize
  NO-ERROR.
  
  IF ERROR-STATUS:ERROR THEN RUN getError.
  
  
  /* --------- build Mailto details --------- */
     
  DO v-index = 1 TO v-mailto-Count
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN v-OneRecip = ENTRY(v-index, ip-Mailto)
            SET-SIZE(m-MailtoPtr[v-index])           = LENGTH(v-OneRecip) + 1 /* maximum = 255 */ 
            PUT-STRING(m-MailtoPtr[v-index],1)       = v-OneRecip /* Recipient name */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer)       = 0. /* Reserved */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 4)   = 1. /* RecipClass 1 = MAPI_TO, 2 = CC Class, 3 BCC Class (if supported) */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 8)   = GET-POINTER-VALUE(m-MailtoPtr[v-index]).  /* Name */
            PUT-LONG(m-RecipDescPtr,v-Pointer + 12)  = 0. /* Address */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 16)  = 0. /* EID Size */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 20)  = v-index. /* Entry ID */
            v-Pointer = v-Pointer + v-StackSize
     NO-ERROR.
     
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END. /* repeat mailto */

  
  /* --------- build CC details --------- */
  
  
  DO v-index = 1 TO v-CC-Count
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN v-OneRecip = ENTRY(v-index, ip-cc)
            SET-SIZE(m-CCPtr[v-index])               = LENGTH(v-OneRecip) + 1 /* maximum = 255 */ 
            PUT-STRING(m-CCPtr[v-index],1)           = v-OneRecip /* Recipient name */
            PUT-LONG(m-RecipDescPtr,v-Pointer)       = 0. /* Reserved */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 4)   = 2. /* RecipClass 1 = MAPI_TO, 2 = CC Class, 3 BCC Class (if supported) */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 8)   = GET-POINTER-VALUE(m-CCPtr[v-index]).  /* Name */
            PUT-LONG(m-RecipDescPtr,v-Pointer + 12)  = 0. /* Address */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 16)  = 0. /* EID Size */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 20)  = v-index. /* Entry ID */
            v-Pointer = v-Pointer + v-StackSize 
     NO-ERROR.
     
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END. /* CC mailto */
  
  /* --------- build BCC details --------- */

  .
  
  DO v-index = 1 TO v-bcc-Count
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN v-OneRecip = ENTRY(v-index, ip-bcc)
            SET-SIZE(m-bccPtr[v-index])              = LENGTH(v-OneRecip) + 1 /* maximum = 255 */ 
            PUT-STRING(m-bccPtr[v-index],1)          = v-OneRecip /* Recipient name */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer)       = 0. /* Reserved */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 4)   = 3. /* RecipClass 1 = MAPI_TO, 2 = CC Class, 3 BCC Class (if supported) */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 8)   = GET-POINTER-VALUE(m-BCCPtr[v-index]).  /* Name */
            PUT-LONG(m-RecipDescPtr,v-Pointer + 12)  = 0. /* Address */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 16)  = 0. /* EID Size */ 
            PUT-LONG(m-RecipDescPtr,v-Pointer + 20)  = v-index. /* Entry ID */
            v-Pointer = v-Pointer + v-StackSize
     NO-ERROR.
     
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END. /* repeat mailto */

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE FreeMemory Procedure 
PROCEDURE FreeMemory :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    
  /* ------- Free memory ------------ */
  
  ASSIGN SET-SIZE(m-SubjPtr)         = 0
         SET-SIZE(m-TextPtr)         = 0 
  
         /*** use default ----->
         SET-SIZE(m-SenderPtr)       = 0
         SET-SIZE(m-OriginDescPtr)   = 0
         <------- *************/
         
         SET-SIZE(m-RecipDescPtr)    = 0
         SET-SIZE(m-FileDescPtr)     = 0
         SET-SIZE(m-MessageDescPtr)  = 0

  No-ERROR.
  IF ERROR-STATUS:ERROR THEN RUN getError.
  
  DO v-index = 1 TO v-MailTo-Count
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN SET-SIZE(m-MailtoPtr[v-index]) = 0 NO-ERROR.
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END.      
  
  DO v-index = 1 TO v-CC-Count
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN SET-SIZE(m-CCPtr[v-index]) = 0 NO-ERROR.
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END.
  
  DO v-index = 1 TO v-BCC-Count
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN SET-SIZE(m-BCCPtr[v-index]) = 0 NO-ERROR.
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END.
  
  DO v-index = 1 TO v-FileCount
  ON ERROR UNDO, RETURN ERROR:
     ASSIGN SET-SIZE(m-AttachFilePtr[v-index]) = 0 
            SET-SIZE(m-FileNamePtr[v-index]) = 0 
     NO-ERROR.
     IF ERROR-STATUS:ERROR THEN RUN getError.
  END.
              
            
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getError Procedure 
PROCEDURE getError :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
   
   DEFINE VARIABLE v-count AS INTEGER NO-UNDO.
   
   DO v-count = 1 TO ERROR-STATUS:NUM-MESSAGES:
      op-ErrorMsg = op-ErrorMsg + (IF op-ErrorMsg = "" THEN "" ELSE CHR(13)) + ERROR-STATUS:GET-MESSAGE(v-count).
   END.
   
   RETURN ERROR.
   
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE GetReturnCode Procedure 
PROCEDURE GetReturnCode :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  
 
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE initialize Procedure 
PROCEDURE initialize :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  
  
  initial-blk:
  DO ON ERROR UNDO, RETURN ERROR
     ON STOP  UNDO, RETURN ERROR
     ON QUIT  UNDO, RETURN ERROR:
  
     /*****  always good to use default ----->
     IF LENGTH(ip-sender) > 254 THEN
     DO:
        op-ErrorMsg = "Sender's email address is too long. Maximum length allowed is 254".
        RETURN ERROR.  
     END. /* check sender info */
     
     <----- *********************************/
     
     IF LENGTH(ip-Subject) > 254 THEN
     DO:
        op-ErrorMsg = "Subject is too long. Maximum length allowed is 254".
        RETURN ERROR.  
     END. /* check subject */
     
     IF NUM-ENTRIES(ip-Mailto) > {&MAX-Mailto}  OR 
        NUM-ENTRIES(ip-CC)     > {&MAX-CC}      OR
        NUM-ENTRIES(ip-BCC)    > {&MAX-BCC}     THEN
     DO:
        op-ErrorMsg = "Number of recipients exceeds the limit!".
        RETURN ERROR.
     END. /* too many recipients */
     
     IF NUM-ENTRIES(ip-AttachFiles) > {&MAX-File} THEN
     DO:
        op-ErrorMsg = "Number of attached files exceeds the limit!".
        RETURN ERROR.
     END. /* too many attached files */     
            
            
     /* -------- Send Message ------------ */
     
     RUN build_email NO-ERROR.
     IF ERROR-STATUS:ERROR THEN RETURN ERROR.
     

     RUN MAPISendMail (INPUT  0, /* seesion ID */
                       INPUT  0,
                       INPUT  GET-POINTER-VALUE(m-MessageDescPtr),
                       INPUT  {&Login} + {&NewSession} + {&AutoSend}, /* 1 = MAPI_LOGON_UI + 2 = MAPI_NEW_SESSION + 8 = MAPI_DIALOG */
                       INPUT  0,     
                       OUTPUT v-ReturnNumber)
     NO-ERROR. 
     
     IF ERROR-STATUS:ERROR THEN RETURN ERROR.
     IF v-ReturnNumber <> 0 THEN  /* 0 = Success */ 
        op-ErrorMsg = GetCode(v-ReturnNumber).
        
     RUN FreeMemory NO-ERROR.
     IF ERROR-STATUS:ERROR THEN RETURN ERROR.
 
  END. /* initial-blk */
  
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION GetCode Procedure 
FUNCTION GetCode RETURNS CHARACTER
  ( INPUT ip-Code AS INTEGER ) :
/*------------------------------------------------------------------------------
  Purpose:  
    Notes:  
------------------------------------------------------------------------------*/
  CASE v-ReturnNumber:
     WHEN  0 THEN RETURN "".
     WHEN  1 THEN RETURN "User Abort".
     WHEN  2 THEN RETURN "Failure".
     WHEN  3 THEN RETURN "Login Failure".
     WHEN  4 THEN RETURN "Disk Full".
     WHEN  5 THEN RETURN "Insufficient Memory".
     WHEN  6 THEN RETURN "Blk Too Small".
     WHEN  8 THEN RETURN "Too Many Sessions".
     WHEN  9 THEN RETURN "Too Many Files".
     WHEN 10 THEN RETURN "Too Many Recipients".
     WHEN 11 THEN RETURN "Attachment Not Found".
     WHEN 12 THEN RETURN "Attachment Open Failure".
     WHEN 13 THEN RETURN "Attachment Write Failure".
     WHEN 14 THEN RETURN "Unknown Recipient".
     WHEN 15 THEN RETURN "Bad Recipient type".
     WHEN 16 THEN RETURN "No Messages".
     WHEN 17 THEN RETURN "Invalid Message".
     WHEN 18 THEN RETURN "Bodytext Too Large".
     WHEN 19 THEN RETURN "Invalid Session".
     WHEN 20 THEN RETURN "Type Not Supported".
     WHEN 21 THEN RETURN "Ambiguous Recipient".
     WHEN 22 THEN RETURN "Message in use".
     WHEN 23 THEN RETURN "Network failure".
     WHEN 24 THEN RETURN "Invalid edit fields".
     WHEN 25 THEN RETURN "Invalid recipients".
     WHEN 26 THEN RETURN "Feature not supported".
     OTHERWISE RETURN "Unknown error".
  END CASE.
  
END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


