# minimal_scheduler.nim
import times
import std/os

type Coroutine = iterator(): int {.closure.}  # Added {.closure.}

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
        sleepUntil[i] = now + (float(sleepTime) / 1000.0)
    sleep(10)

# Coroutines with while true and direct yield - marked as closure
iterator helloTask(): int {.closure.} =
  while true:
    echo "hello (", getTime().format("HH:mm:ss.s"), ")"
    yield 5000

iterator worldTask(): int {.closure.} =
  while true:
    echo "world (", getTime().format("HH:mm:ss.s"), ")"
    yield 3000

when isMainModule:
  addTask(helloTask)
  addTask(worldTask)
  runScheduler()