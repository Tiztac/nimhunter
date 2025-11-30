# main.nim (output manager)
import asyncdispatch

proc startOutput() {.async.} =
  echo "Output manager started"
