# logger.nim (resolver)
import ../../utils/logger_base

proc resolverLog(msg: string) =
  logger_base.log("[resolver] " & msg)
