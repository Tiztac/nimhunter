import asyncdispatch, net, tables, strformat, httpclient, json, strutils, os

# جدول نتایج
var foundSubs = initTable[string, bool]()

# wrapper غیر بلاکینگ برای getAddrInfo
proc resolveHostAsync(hostname: string): Future[seq[string]] {.async.} =
  # spawn -> اجرا در یک thread جدا
  return await spawn:
    var res: seq[string] = @[]
    try:
      for ai in getAddrInfo(hostname):
        res.add($ai.addr)
    except OSError:
      discard
    res

# نمونه استفاده در asyncMain
asyncMain:
  let target = "example.com"
  let ips = await resolveHostAsync(target)
  echo "IPs for ", target, ": ", ips
