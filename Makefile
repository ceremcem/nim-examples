GEN_C_FILES=--genScript --nimcache:./nimcache
RELEASE=-d:release

OPTS=c --outdir:bin 

all: simple_yield 

minimal_yield:
	nim $(OPTS) minimal_yield_scheduler.nim

simple_yield:
	nim $(OPTS) simple_yield_scheduler.nim
	./bin/simple_yield_scheduler

let_it_crash:
	nim $(OPTS) --panics:on let_it_crash.nim
	./bin/let_it_crash



