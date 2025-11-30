# main_controller.nim
# کنترل چرخه اسکن و هماهنگی بین بخش‌ها
import asyncdispatch

proc main() {.async.} =
  echo "Orchestrator: starting controllers..."
  # spawn startCollector()
  # spawn startResolver()
  # spawn startAnalyzer()
  # spawn startOutput()
  echo "Orchestrator: all services launched (skeleton)"

when isMainModule:
  asyncCheck main()
