# simple_yield_scheduler.nim
# Compile with: nim c --gc:none simple_yield_scheduler.nim

import times

type
  Coroutine = iterator(): int
  Scheduler = object
    coroutines: array[10, Coroutine]
    sleepUntil: array[10, float]
    count: int

var scheduler: Scheduler

# Sleep function that returns time to yield
proc sleep(ms: int): int {.inline.} =
  result = ms

# Yield function (does nothing but makes code clear)
proc yield() {.inline.} =
  discard

proc addTask*(self: var Scheduler, coroutine: Coroutine) =
  ## Add a coroutine task
  if self.count < self.coroutines.len:
    self.coroutines[self.count] = coroutine
    self.sleepUntil[self.count] = 0.0
    self.count += 1

proc run*(self: var Scheduler) =
  ## Run the scheduler
  let startTime = epochTime()
  
  while true:
    let currentTime = epochTime() - startTime
    
    for i in 0..<self.count:
      if currentTime >= self.sleepUntil[i]:
        let sleepTime = self.coroutines[i]()  # Run coroutine until yield
        if sleepTime > 0:
          self.sleepUntil[i] = currentTime + (sleepTime / 1000.0)
    
    sleep(10)  # Prevent busy waiting

# Coroutine with while true loop and yield sleep
iterator helloCoroutine(): int =
  while true:
    echo "hello (", getTime().format("HH:mm:ss"), ")"
    yield sleep(5000)  # Sleep for 5 seconds

# Coroutine with while true loop and yield sleep
iterator worldCoroutine(): int =
  while true:
    echo "world (", getTime().format("HH:mm:ss"), ")"
    yield sleep(3000)  # Sleep for 3 seconds

when isMainModule:
  # Create scheduler
  var sched = Scheduler()
  
  # Add coroutines
  sched.addTask(helloCoroutine)
  sched.addTask(worldCoroutine)
  
  echo "Yield-Based Scheduler Started!"
  echo "hello every 5s, world every 3s"
  echo "Press Ctrl+C to stop"
  echo ""
  
  # Run scheduler
  sched.run()