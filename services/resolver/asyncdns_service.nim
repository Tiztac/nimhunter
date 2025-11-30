# asyncdns_service.nim
# DNS resolver asynchronous
import asyncdispatch, dns

proc resolveAsync(name: string) {.async.} =
  echo "resolveAsync: ", name
