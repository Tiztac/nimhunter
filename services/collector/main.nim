import std/logging, asyncdispatch
import crtsh_service, shodan_service, virustotal_service, censys_service,
    passive_service, crawler_service
import logger

var logger = newLogger("file.log", LogLevel.Debug)

# لاگر استاندارد Nim (لاگ به کنسول)
var collectorLogger = newConsoleLogger()

# تابع async برای اجرای تمامی سرویس‌های collector
proc runCollectorServices*() {.async.} =
  collectorLogger.info("Starting all collector services")

  let crtshTask = asyncCheck crtsFetch() {.onError = proc (e: Exception) =
    collectorLogger.error("crtsh_service error: " & e.msg).}
  let shodanTask = asyncCheck shodan_service.queryShodan(
      "example.com") {.onError = proc (e: Exception) =
    collectorLogger.error("shodan_service error: " & e.msg).}
  let vtTask = asyncCheck virustotal_service.fetchVTData(
      "examplefilehash") {.onError = proc (e: Exception) =
    collectorLogger.error("virustotal_service error: " & e.msg).}
  let censysTask = asyncCheck censys_service.censysSearch(
      "services.http.response.html_title:Example") {.onError = proc (e: Exception) =
    collectorLogger.error("censys_service error: " & e.msg).}
  let passiveTask = asyncCheck passive_service.collectMultiplePassiveSources(@[
      "https://api1.com/data", "https://api2.com/data"]) {.onError = proc (e: Exception) =
    collectorLogger.error("passive_service error: " & e.msg).}
  let crawlerTask = asyncCheck crawler_service.crawl("https://example.com",
      maxDepth = 2) {.onError = proc (e: Exception) =
    collectorLogger.error("crawler_service error: " & e.msg).}

  await crtshTask
  await shodanTask
  await vtTask
  await censysTask
  await passiveTask
  await crawlerTask

  collectorLogger.info("All collector services finished successfully")

proc main() {.async.} =
  collectorLogger.info("Collector main started")
  await runCollectorServices()
  collectorLogger.info("Collector main ended")

waitFor main()
