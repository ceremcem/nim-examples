GEN_C_FILES=--genScript --nimcache:./nimcache
OPTS=c --mm:none --outdir:bin 

all: simple_yield 

minimal_yield:
	nim $(OPTS) minimal_yield_scheduler.nim

simple_yield:
	nim $(OPTS) simple_yield_scheduler.nim
	./bin/simple_yield_scheduler

