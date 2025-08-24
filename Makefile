

minimal_yield:
	nim c --mm:none --outdir:bin minimal_yield_scheduler.nim

simple_yield:
	nim c --mm:none --outdir:bin simple_yield_scheduler.nim

all: simple_yield minimal_yield