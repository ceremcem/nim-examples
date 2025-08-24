# simple_scheduler.nim
import times
import std/os

type
  Coroutine = iterator(): int {.closure.}  # Added {.closure.}
  Scheduler = object
    coroutines: array[2, Coroutine]
    sleepUntil: array[2, float]

var scheduler: Scheduler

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
        let sleepTime = self.coroutines[i]()
        if sleepTime > 0:
          self.sleepUntil[i] = currentTime + (sleepTime.float / 1000.0)
    
    os.sleep(10)

# Coroutine with while true loop and yield - marked as closure
iterator helloCoroutine(): int {.closure.} =
  while true:
    echo "hello (", getTime().format("HH:mm:ss"), ")"
    sleep 5000

iterator worldCoroutine(): int {.closure.} =
  while true:
    echo "world (", getTime().format("HH:mm:ss"), ")"
    sleep 3000

when isMainModule:
  var sched = Scheduler()
  sched.addTask(helloCoroutine)
  sched.addTask(worldCoroutine)
  
  echo "Simple Scheduler Started!"
  echo "hello every 5s, world every 3s"
  echo "Press Ctrl+C to stop"
  echo ""
  
  sched.run()