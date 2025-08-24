OPTS=c --mm:none --genScript --outdir:bin --nimcache:./nimcache

minimal_yield:
	nim $(OPTS) minimal_yield_scheduler.nim

simple_yield:
	nim $(OPTS) simple_yield_scheduler.nim

all: simple_yield minimal_yield