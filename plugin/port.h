// The few things besitz.cpp needs from the system it runs on, so that one source serves both: Windows (besitz.asi) and Linux, where
// PengVIn runs the game natively (../pengvin). On Windows everything here is what besitz.cpp always used.
// Include it after all other headers.
#pragma once

#include <cstddef>
#include <cstdint>

#ifdef _WIN32

#define GAME_CALL __cdecl // how the game's own functions are called

// Can [at, at + n) be read? Here a wrong address is caught by __try, so nobody has to ask first.
inline bool readable(const void*, std::size_t) { return true; }

// Writes n bytes over code of a script.
inline bool write_over(void* at, const void* bytes, std::size_t n)
{
    DWORD old = 0;
    if (!VirtualProtect(at, n, PAGE_READWRITE, &old)) return false;
    std::memcpy(at, bytes, n);
    VirtualProtect(at, n, old, &old);
    return true;
}

// Keeps the keyboard from the game for one frame; VISE's own ViceHook.dll can do that.
inline void hold_keyboard()
{
    using Block = void(std::uint32_t);
    constexpr std::uint32_t kKeyboard = 1;
    static Block* block = nullptr;
    if (!block)
        if (const HMODULE m = GetModuleHandleW(L"ViceHook.dll")) block = reinterpret_cast<Block*>(GetProcAddress(m, "blockGameInput"));
    if (block) block(kKeyboard);
}

#else // PengVIn: these are in ../pengvin/src/port.cpp

#include <ctime>

#define GAME_CALL __attribute__((ms_abi)) // the game is still the Windows one

bool readable(const void* at, std::size_t n);
bool write_over(void* at, const void* bytes, std::size_t n);
void hold_keyboard();

using ULONGLONG = std::uint64_t;
inline ULONGLONG GetTickCount64()
{
    timespec t{};
    clock_gettime(CLOCK_MONOTONIC, &t);
    return static_cast<ULONGLONG>(t.tv_sec) * 1000u + static_cast<ULONGLONG>(t.tv_nsec) / 1000000u;
}
#define strtok_s strtok_r

// There is no __try on Linux. VISE guards its events and ticks itself, and ends the plugin when one fails; so what may be wrong is
// asked of readable() before. (The standard library has a __try of its own, which is done with here.)
#undef __try
#undef __except
#define __try if (true)
#define __except(what) else

#endif
