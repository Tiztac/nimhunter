# logger.nim (analyzer)
import ../../utils/logger_base

proc analyzerLog(msg: string) =
  logger_base.log("[analyzer] " & msg)
