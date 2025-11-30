# main.nim (resolver manager)
import asyncdispatch

proc startResolver() {.async.} =
  echo "Resolver manager started"
