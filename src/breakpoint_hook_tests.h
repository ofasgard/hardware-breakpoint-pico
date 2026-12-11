#include "cpltest.h"

WINBASEAPI DWORD WINAPI KERNEL32$GetCurrentProcessId();

void test_hook_address() {
	BOOL result;
	DWORD pid = KERNEL32$GetCurrentProcessId();
	result = hook_process(pid, (uintptr_t) payload);
	ASSERT(result == TRUE, "test_hook_address: Failed to set breakpoint on all threads");
	unhook_process(pid);
}

void test_unhook_address() {
	BOOL result;
	DWORD pid = KERNEL32$GetCurrentProcessId();
	result = hook_process(pid, (uintptr_t) payload);
	ASSERT(result == TRUE, "test_unhook_address: Failed to hook the address in the first place");
	result = unhook_process(pid);
	ASSERT(result == TRUE, "test_unhook_address: Failed to unset breakpoint on all threads");
}

void breakpoint_hook_tests() {
	TESTFUNCS tests = initTests();
	addTest(&tests, test_hook_address);
	addTest(&tests, test_unhook_address);
	runTests(&tests);
	freeTests(&tests);
}
