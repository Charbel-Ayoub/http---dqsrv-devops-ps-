/*     File: util\VolSpace.p
    Purpose: Get Disk Free Space
   Function: GetDiskFreeSpace

INTRODUCTION:
=============
The following sample code shows how to call the Win32 API function
called GetDiskFreeSpace.  This function returns the format information
about a disk along with the number of free clusters.

This code has been tested on Windows NT 4.0 Workstation only.

The following shows what the information returned from the function
call means:

intSectorsPerCluster = The number of sectors per cluster.  A sector
                       is a contiguous group of bytes stored on disk.
                       A cluster is a block of sectors.

intBytesPerSector    = The number of bytes per sector.  To determine
                       the number of bytes per cluster, simply
                       multiply the value returned in intSectorsPer-
                       Cluster by the value is intBytesPerSector.

intFreeClusters      = The number of free clusters.  Multiply this
                       times the number of sectors per cluster and
                       the number of bytes per sector to determine
                       the free space remaining on the disk.  Please
                       remember that turning on data compression will
                       skew these values significantly.

intClusters          = The total number of clusters on the drive.
*/

DEF INPUT  PARAMETER cDriveLetter    AS CHAR      NO-UNDO.
DEF OUTPUT PARAMETER dSizeinMB       AS DEC       NO-UNDO.

DEFINE VARIABLE intSectorsPerCluster AS INTEGER   NO-UNDO.
DEFINE VARIABLE intBytesPerSector    AS INTEGER   NO-UNDO.
DEFINE VARIABLE intFreeClusters      AS INTEGER   NO-UNDO.
DEFINE VARIABLE intClusters          AS INTEGER   NO-UNDO.
DEFINE VARIABLE intBytesFree         AS INTEGER   NO-UNDO.
DEFINE VARIABLE intResult            AS INTEGER   NO-UNDO.

RUN GetDiskFreeSpaceA (INPUT  (cDriveLetter + ":\"),
                       OUTPUT intSectorsPerCluster,
                       OUTPUT intBytesPerSector,
                       OUTPUT intFreeClusters,
                       OUTPUT intClusters,
                       OUTPUT intResult).

IF intResult = 1 THEN DO:
   ASSIGN intBytesFree = intFreeClusters *
                         intSectorsPerCluster * /* intBytesPerCluster * */
                         intBytesPerSector
          dSizeinMB    = ROUND(intBytesFree / 1024000,3).
   IF dSizeinMB < 0 THEN dSizeinMB = - dSizeinMB.
   /* MESSAGE TRIM(STRING(intBytesFree,"->>>,>>>,>>>,>>9"))
              "Bytes Free" SKIP
           dSizeinMB "MBytes Free on Drive:" cDriveLetter SKIP(1)
      VIEW-AS ALERT-BOX. */
END.
ELSE DO:
   ASSIGN dSizeinMB = -1.
   /* MESSAGE "Function Failed! Drive:[" cDriveLetter "] Most Likely Doesn't Exist"
      VIEW-AS ALERT-BOX ERROR. */
END.
RETURN "".

PROCEDURE GetDiskFreeSpaceA EXTERNAL "KERNEL32.DLL":
    DEFINE INPUT  PARAMETER chrRootPathName      AS CHARACTER.
    DEFINE OUTPUT PARAMETER intSectorsPerCluster AS LONG.
    DEFINE OUTPUT PARAMETER intBytesPerSector    AS LONG.
    DEFINE OUTPUT PARAMETER intFreeClusters      AS LONG.
    DEFINE OUTPUT PARAMETER intClusters          AS LONG.
    DEFINE RETURN PARAMETER intResult            AS SHORT.
END PROCEDURE.
