CC=i686-w64-mingw32-gcc
CC_64=x86_64-w64-mingw32-gcc
CFLAGS=-O1 -fno-jump-tables -shared -Wall -Wno-pointer-arith

dirs:
	mkdir -p bin out

libtcg: lib/libtcg/
	cd lib/libtcg && make all

libcpltest: lib/LibCPLTest/
	cd lib/LibCPLTest && make all

pico: dirs make_pico.spec src/breakpoint_hook.c  src/payload.c
	$(CC_64) -DWIN_X64 $(CFLAGS) -c src/breakpoint_hook.c -o bin/breakpoint_hook.o
	$(CC_64) -DWIN_X64 $(CFLAGS) -c src/payload.c -o bin/payload.o
	cpl build ./make_pico.spec x64 out/hwbp_pico.o

runner: dirs libtcg pico make_runner.spec src/runner.c
	$(CC_64) -DWIN_X64 $(CFLAGS) -c src/runner.c -o bin/runner.o
	cpl build ./make_runner.spec x64 out/runner.bin

tester: dirs libtcg libcpltest runner make_tester.spec src/runner.c
	$(CC_64) -DWIN_X64 $(CFLAGS) -DCPLTESTS -c src/breakpoint_hook.c -o bin/breakpoint_hook.o
	$(CC_64) -DWIN_X64 $(CFLAGS) -DCPLTESTS -c src/payload.c -o bin/payload.o
	cpl build ./make_pico.spec x64 out/hwbp_pico.test.o
	cpl build ./make_tester.spec x64 out/tester.bin

clean: lib/libtcg/ lib/LibCPLTest/
	rm -rf bin/
	rm -rf out/
	cd lib/libtcg && make clean
	cd lib/LibCPLTest && make clean
