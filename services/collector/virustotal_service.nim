import asyncdispatch, httpbeast, json, strutils, logging, times
import logger

var logger = newLogger("file.log", LogLevel.Debug)

# تعریف لاگر اختصاصی این سرویس

const
  vtAPIBase = "https://www.virustotal.com/api/v3"
  apiKey = "Your_VirusTotal_API_Key"
  maxRetries = 3
  retryDelayMs = 3000

type
  # ساختار برای نتیجه اسکن VT (نمونه ساده)
  VTScanResult = object
    id*: string
    type*: string
    attributes*: JsonNode

# تابع اصلی برای ارسال درخواست به VT API
proc vtGetRequest*(endpoint: string): Future[string] {.async.} =
  var retryCount = 0
  let url = &"$vtAPIBase/$endpoint"
  
  while retryCount < maxRetries:
    try:
      var client = newAsyncHttpClient()
      let resp = await client.get(url, headers = {"x-apikey": apiKey})
      if resp.status == 200:
        logger.info("VirusTotal API request successful: " & endpoint)
        return resp.body.toString()
      elif resp.status == 429:
        logger.warn("VirusTotal rate limited, retrying after delay...")
        await sleepAsync(retryDelayMs)
        retryCount.inc()
      else:
        logger.warn("VirusTotal API response status not OK: " & $resp.status)
        return ""
    except OSError as e:
      logger.error("Network error querying VirusTotal: " & $e)
      retryCount.inc()
      await sleepAsync(retryDelayMs)
  logger.error("Failed to query VirusTotal after retries: " & endpoint)
  return ""

# تابع پارس کردن نتیجه JSON به VTScanResult (نمادین)
proc parseVTResponse(jsonResponse: string): VTScanResult =
  try:
    let data = parseJson(jsonResponse)
    return VTScanResult(
      id: data["data"]["id"].getStr(),
      type: data["data"]["type"].getStr(),
      attributes: data["data"]["attributes"]
    )
  except JsonParsingError as e:
    logger.error("Error parsing VirusTotal JSON response: " & $e)
    return VTScanResult(id: "", type: "", attributes: nil)

# تابع high-level برای جستجوی فایل یا دامنه در VirusTotal
proc fetchVTData*(query: string, isFileHash: bool = true): Future[VTScanResult] {.async.} =
  let endpoint = if isFileHash:
    "files/" & query
  else:
    "domains/" & query
  let response = await vtGetRequest(endpoint)
  if response.len > 0:
    return parseVTResponse(response)
  else:
    # در صورت خطا، نتیجه خالی بازگردانده می‌شود
    return VTScanResult(id: "", type: "", attributes: nil)
