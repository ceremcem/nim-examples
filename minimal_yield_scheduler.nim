# simple_scheduler.nim
# Compile with: nim c --mm:none simple_scheduler.nim

import times

type
  Coroutine = iterator(): int
  Scheduler = object
    coroutines: array[2, Coroutine]
    sleepUntil: array[2, float]

var scheduler: Scheduler

proc addTask*(self: var Scheduler, coroutine: Coroutine) =
  ## Add a coroutine task
  for i in 0..<self.coroutines.len:
    if self.coroutines[i] == nil:
      self.coroutines[i] = coroutine
      self.sleepUntil[i] = 0.0
      break

proc run*(self: var Scheduler) =
  ## Run the scheduler
  let startTime = epochTime()
  
  while true:
    let currentTime = epochTime() - startTime
    
    for i in 0..<self.coroutines.len:
      if self.coroutines[i] != nil and currentTime >= self.sleepUntil[i]:
        let sleepTime = self.coroutines[i]()  # Run coroutine until yield
        if sleepTime > 0:
          self.sleepUntil[i] = currentTime + (sleepTime / 1000.0)
    
    sleep(10)  # Prevent busy waiting

# Coroutine with while true loop and yield
iterator helloCoroutine(): int =
  while true:
    echo "hello (", getTime().format("HH:mm:ss"), ")"
    yield 5000  # Yield 5 seconds

# Coroutine with while true loop and yield
iterator worldCoroutine(): int =
  while true:
    echo "world (", getTime().format("HH:mm:ss"), ")"
    yield 3000  # Yield 3 seconds

when isMainModule:
  # Create scheduler
  var sched = Scheduler()
  
  # Add coroutines
  sched.addTask(helloCoroutine)
  sched.addTask(worldCoroutine)
  
  echo "Simple Scheduler Started!"
  echo "hello every 5s, world every 3s"
  echo "Press Ctrl+C to stop"
  echo ""
  
  # Run scheduler
  sched.run()
Minimal Version
nim
# minimal_scheduler.nim
import times

type Coroutine = iterator(): int

var
  coroutines: array[2, Coroutine]
  sleepUntil: array[2, float]

proc addTask(coro: Coroutine) =
  for i in 0..coroutines.high:
    if coroutines[i] == nil:
      coroutines[i] = coro
      sleepUntil[i] = 0.0
      break

proc runScheduler() =
  let start = epochTime()
  while true:
    let now = epochTime() - start
    for i in 0..coroutines.high:
      if coroutines[i] != nil and now >= sleepUntil[i]:
        let sleepTime = coroutines[i]()
        sleepUntil[i] = now + (sleepTime / 1000.0)
    sleep(10)

# Coroutines with while true and direct yield
iterator helloTask(): int =
  while true:
    echo "hello"
    yield 5000

iterator worldTask(): int =
  while true:
    echo "world"
    yield 3000

when isMainModule:
  addTask(helloTask)
  addTask(worldTask)
  runScheduler()