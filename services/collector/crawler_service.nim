import asyncdispatch, httpbeast, logging, strutils, times, asyncnet, uri, xmltree
import logger

var logger = newLogger("file.log", LogLevel.Debug)

# تعریف لاگر اختصاصی این بخش

const
  userAgent = "NimHunter-Crawler/1.0"
  maxRetries = 3
  retryDelayMs = 2000

# تابع async برای دریافت صفحه وب با مدیریت خطا و Retry
proc fetchPage*(url: string): Future[string] {.async.} =
  var retryCount = 0
  var lastError = ""
  while retryCount < maxRetries:
    try:
      var client = newAsyncHttpClient()
      let headers = newHttpHeaders()
      headers.add("User-Agent", userAgent)
      let resp = await client.get(url, headers = headers)
      if resp.status == 200:
        logger.info("Fetched page: " & url)
        return resp.body.toString()
      else:
        logger.warn("Failed to fetch page " & url & ", status: " & $resp.status)
        retryCount.inc()
        await sleepAsync(retryDelayMs)
    except OSError as e:
      lastError = $e
      logger.error("Network error fetching page " & url & ": " & lastError)
      retryCount.inc()
      await sleepAsync(retryDelayMs)
  logger.error("Exceeded retries for fetching: " & url & ", last error: " & lastError)
  return ""

# تابع استخراج لینک‌ها از محتوی HTML (ساختی ساده و موتور HTML - xmltree)
proc extractLinks*(htmlContent: string, baseUrl: string): seq[string] =
  var links: seq[string] = @[]
  try:
    # پارسینگ HTML ساده با xmltree (پیشنهاد استفاده از کتابخانه HTML parser بهتر)
    let doc = parseHtml(htmlContent)
    for node in doc.findall("a"):
      if node.hasKey("href"):
        var href = node["href"]
        # لینک‌های نسبی را تبدیل به لینک کامل کنیم
        if not href.startswith("http"):
          if baseUrl.endswith("/"):
            href = baseUrl & href
          else:
            href = baseUrl & "/" & href
        links.add(href)
  except Exception as e:
    logger.error("Error parsing HTML or extracting links: " & $e)
  return links

# تابع اصلی برای اجرای خزیدن وب با کنترل عمق و مسیرهای مجاز
proc crawl*(startUrl: string, maxDepth: int = 2) {.async.} =
  var visited = initTable[string, bool]()
  var toVisit = @[startUrl]

  for depth in 0..<maxDepth:
    var nextRound: seq[string] = @[]
    for url in toVisit:
      if visited.getOrDefault(url, false):
        continue
      let pageContent = await fetchPage(url)
      if pageContent.len == 0:
        continue
      visited[url] = true
      let links = extractLinks(pageContent, url)
      logger.info(&"Depth {depth}, URL {url}: Found {links.len} links")
      # اضافه کردن لینک‌ها به لیست بازدید بعدی
      for link in links:
        if not visited.getOrDefault(link, false):
          nextRound.add(link)
    toVisit = nextRound

# این تابع در main.nim بخش collector فراخوانی و مدیریت می‌شود
