import std/strutils

import times
import std/os

type
  Coroutine = iterator(): int {.closure.}  
  Scheduler = object
    coroutines: array[2, Coroutine]
    sleepUntil: array[2, float]

template sleep(ms: int): untyped =
  yield ms

proc addTask*(self: var Scheduler, coroutine: Coroutine) =
  for i in 0..<self.coroutines.len:
    if self.coroutines[i] == nil:
      self.coroutines[i] = coroutine
      self.sleepUntil[i] = 0.0
      break

proc run*(self: var Scheduler) =
  let startTime = epochTime()
  
  while true:
    let currentTime = epochTime() - startTime
    
    for i in 0..<self.coroutines.len:
      if self.coroutines[i] != nil and currentTime >= self.sleepUntil[i]:
        try:
          let sleepTime = self.coroutines[i]()
          if sleepTime > 0:
            self.sleepUntil[i] = currentTime + (sleepTime.float / 1000.0)
        except:
          echo "Something went wrong with coroutine:", i, ": ", getCurrentExceptionMsg()
          self.sleepUntil[i] = currentTime + (2)
    
    os.sleep(10)

# Coroutine with while true loop and yield - marked as closure
iterator helloCoroutine(): int {.closure.} =
  var a: array[0..2, string] = ["1", "2", "x"]
  var i = 0
  while true:
    echo "hello(", getTime().format("HH:mm:ss"), ")", " parse:", a[i].parseInt()
    i += 1
    sleep 1000

iterator worldCoroutine(): int {.closure.} =
  while true:
    echo "world(", getTime().format("HH:mm:ss"), ")"
    sleep 1500

when isMainModule:
  var sched = Scheduler()
  sched.addTask(helloCoroutine)
  sched.addTask(worldCoroutine)
  
  sched.run()

