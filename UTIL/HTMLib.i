/* File: util\HTMLib.i */
PROCEDURE HTMCopyright:
   PUT STREAM HTMLStream UNFORMATTED '<hr WIDTH="100%"></h1></center>' SKIP.
   PUT STREAM HTMLStream UNFORMATTED "<TR>" SKIP.
   PUT STREAM HTMLStream UNFORMATTED "<TD COLSPAN=2 WIDTH=516>" SKIP.
   PUT STREAM HTMLStream UNFORMATTED '<P><CENTER><align=center><font face=Times size=-2>Copyright © 1999, <A HREF="http://www.dq.com.lb"> Data Quest sal</A>, Beirut - LEBANON.</CENTER></font>' SKIP.
   PUT STREAM HTMLStream UNFORMATTED '<CENTER><align=center><font face=Times size=-2>All Rights Reserved.<BR></CENTER></font></P>' SKIP.
   PUT STREAM HTMLStream UNFORMATTED "</TD></TR>"SKIP.
RETURN "".   
END PROCEDURE.

PROCEDURE HTMOpenText:
   DEF INPUT PARAMETER cFontFace  AS CHAR NO-UNDO.
   DEF INPUT PARAMETER iFontSize  AS INT  NO-UNDO.
   DEF INPUT PARAMETER cTextColor AS CHAR NO-UNDO.
   DEF VAR cHeader  AS CHAR NO-UNDO.
   cHeader = "<PRE><font " +
             (IF cFontFace  <> "" THEN " face=" + cFontFace ELSE "") +
             (IF iFontSize  <> 0  THEN " size=" + TRIM(STRING(iFontSize)) ELSE "") +
             (IF cTextColor <> "" THEN " color=" + cTextColor ELSE "") + ">".
   PUT STREAM HTMLStream UNFORMATTED cHeader SKIP.
END PROCEDURE.

PROCEDURE HTMCloseText:
   PUT STREAM HTMLStream UNFORMATTED '</font></PRE>' SKIP.
END PROCEDURE.

PROCEDURE HTMeMailDataQuest:
   RUN HTMOpenText ("Arial", 1, {&DBLUE-COLOR}).
   PUT STREAM HTMLStream UNFORMATTED '<TABLE><B>DATA QUEST sal</B>, Tabaris square - SNA Building - 3rd floor, Beirut - LEBANON.' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'POBox: <B>11-4805</B> Voice/Fax: <B>(961) 1-335 435       1-329 140</B>' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'email:<I> <A HREF="mailto:dqteam@dq.com.lb" >dqteam@dq.com.lb</I></A></TABLE>' SKIP.   
   RUN HTMCloseText.
END PROCEDURE.

PROCEDURE HTMDisclaimer:
   PUT STREAM HTMLStream UNFORMATTED '<P><font color={&DRED-COLOR} face=Arial size=2>The trademarks and registered trademarks of the corporations' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'mentioned in this publication are the property of their respective holders.' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'Unless otherwise noted, the entire contents of this publication are copyrighted' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'by <B>' + CAPS(GC_CoName) + ' &copy;</B>, and may not be reproduced, stored in a retrieval' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'system, or transmitted in any form or by any means without prior written' SKIP.
   PUT STREAM HTMLStream UNFORMATTED 'consent of the publisher.</FONT></P>' SKIP.
END PROCEDURE.

PROCEDURE HTMCoCopyright:
   PUT STREAM HTMLStream UNFORMATTED '<P><font color={&DRED-COLOR} face=Arial size=2>Unless otherwise noted, the entire contents of this publication are copyrighted ' +
                                     'by <B>' + CAPS(GC_CoName) + ' &copy;</B>, and may not be reproduced, stored in a retrieval ' +
                                     'system, or transmitted in any form or by any means without prior written ' +
                                     'consent of the publisher.</FONT></P>' SKIP.
END PROCEDURE.
