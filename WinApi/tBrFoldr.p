/* a test/demo program */
def var folder as char no-undo.
def var canceled as logical no-undo.

run winapi\BrFolder.p ("choose the directory where you want to dump your data",
                       output folder, 
                       output canceled).

message "folder=" folder skip
        "canceled=" canceled
         view-as alert-box.

