// Besitz: what a mod has made can be taken away again.
// A vehicle made with VISE::_CREATE_VEHICLE carries the game's mark "belongs to a mission", but nobody is written down as its
// owner. SET_ENTITY_AS_MISSION_ENTITY skips such a one, DELETE_VEHICLE only takes what belongs to the script that asks, and so it
// stays for ever. This closes the gap: when a script claims such a thing, it is claimed the way the game claims a car of the
// street. Everything else is left to the game, and nothing happens unless a script claims something.
// And a second thing: while a script says "camp_life:typing", the letters you type do not reach the game, so nobody kicks or walks
// off while you give a name. VISE's own ViceHook.dll can hold the keyboard back; it does so for one frame, so this asks again in
// every frame, and as soon as the script stops saying it, the keys are the game's again.
// And a third: it lets a script play the game's own scenes (camp_life_scene.luau), like the one at a safehouse's bed. The game
// has a command that makes a scene, but what is done with it afterwards are methods of an object, and those a script can't call.
// Found by watching the game; that it works in a camper was first shown by sjackp's "Sleeping Around - RV Camper".
// And a fourth: the game offers its kettlebell workout at any kettlebell, also at one a mod has put there, but its script then
// asks for the kettlebell among the things of the map, does not find it and gives up. It is told which one is meant.
// And a fifth: a workshop lets a camper in. Before the gate opens, the game asks whether the vehicle carries a certain tag; all four
// campers do, and the gate stays shut. For them, and for this one question, the answer is no. Everything behind the gate is the game's.
// The same question, asked in a second way, decides whether "Register" at Pay 'n' Spray takes a vehicle; it gets the same answer.
// And a sixth: a bag you left in the camp comes back with what was in it. The game's command that puts a thing into an inventory wants a
// record with the game's own heading, and a script can't make one.
// For version 1.0.2.1 only.
#include <vise.hpp>
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <iterator>
#include <string>
#include <string_view>

#include "port.h"

namespace {
constexpr std::uint64_t kClaim = 0x01852BB0;     // the work behind SET_ENTITY_AS_MISSION_ENTITY: (handle, a, from others too, script)
constexpr std::uint8_t kClaimStart[] = {0x41, 0x57, 0x41, 0x56, 0x41, 0x54, 0x56, 0x57, 0x55, 0x53, 0x48, 0x83, 0xEC, 0x50};
constexpr std::uint64_t kEntity = 0x007BA630;    // a handle's entity, or null
constexpr std::uint64_t kExtension = 0x04E8F430; // what is written down about an entity: (entity + 0x10, which kind)
constexpr std::uint64_t kScriptKind = 0x0AAE383C;
constexpr int kKind = 0xE8, kShift = 18;         // why it is in the world, four bits: 5 the street, 7 a mission
constexpr std::uint32_t kStreet = 5, kMission = 7;

vise::Host g_host(nullptr);
std::uint64_t g_base = 0;
using Claim = void GAME_CALL(std::uint64_t*, std::uint32_t, std::uint32_t, void*);
using Entity = std::uint8_t* GAME_CALL(std::uint64_t*);
using Extension = void* GAME_CALL(std::uint8_t*, std::uint32_t);
Claim* g_claim = nullptr;
vise_handle_t g_hook{};
unsigned g_n = 0;

void* owner_of(std::uint8_t* e) { return reinterpret_cast<Extension*>(g_base + kExtension)(e + 0x10, *reinterpret_cast<const std::uint32_t*>(g_base + kScriptKind)); }
// True when it was one of those and belongs to the script now.
bool close_gap(std::uint64_t* handle, std::uint32_t a, std::uint32_t grab, void* script)
{
    __try {
        std::uint64_t h[2] = {handle[0], handle[1]};
        std::uint8_t* const e = h[0] ? reinterpret_cast<Entity*>(g_base + kEntity)(h) : nullptr;
        if (!e) return false;
        auto* const kind = reinterpret_cast<std::uint32_t*>(e + kKind);
        const std::uint32_t was = *kind;
        if ((was >> kShift & 15u) != kMission || owner_of(e)) return false;
        *kind = (was & ~(15u << kShift)) | kStreet << kShift;
        h[0] = handle[0]; h[1] = handle[1];
        g_claim(h, a, grab, script);
        if (owner_of(e)) return true;
        *kind = was; // the game did not want it
        return false;
    } __except (EXCEPTION_EXECUTE_HANDLER) { return false; }
}
void GAME_CALL on_claim(std::uint64_t* handle, std::uint32_t a, std::uint32_t grab, void* script)
{
    std::uint64_t h[2] = {handle ? handle[0] : 0, handle ? handle[1] : 0};
    g_claim(handle, a, grab, script);
    if (!script || !h[0] || !close_gap(h, a, grab, script)) return;
    if (++g_n <= 3 || g_n % 100 == 0) { char s[80]; std::snprintf(s, sizeof s, "[besitz] %u made by mods have an owner now", g_n); g_host.log(VISE_LOG_INFO, s); }
}

// ---- typing ---------------------------------------------------------------------------------------------------------------

ULONGLONG g_typing = 0; // when a script last said so; everything here runs on the scripts' thread
void VISE_CALL on_typing(void*, vise_str_view_t, vise_str_view_t) { g_typing = GetTickCount64(); hold_keyboard(); }

// ---- scenes ---------------------------------------------------------------------------------------------------------------
// "camp_life:scene" { q = "<what> <place 0-7> <cells in hex>" } is answered at once by "camp_life:scene_says" { r = "<cell> <cell>" },
// or r = "no". Only what is in this list can be called.

struct Ctx { std::uint64_t* args; std::uint64_t* result; std::int32_t argc; std::int32_t resc; };
struct Way { const char* what; std::uint64_t at; int cells; std::uint64_t fixed[3]; int nfixed; };
constexpr std::uint64_t kMake = 0x04BF3120; // ANIMSCENE::CREATE_ANIM_SCENE
constexpr Way kWays[] = {
    {"load", 0x019AB850, 0, {}, 0},       {"loaded", 0x04BFD760, 0, {0}, 1},  {"place", 0x04BFF370, 4, {2}, 1}, // y|x, z, ry|rx, rz
    {"role", 0x04BFFC30, 3, {0}, 1},      {"knows", 0x04BFFAD0, 1, {}, 0},    {"thing", 0x04BFFF30, 1, {0}, 1},
    {"start", 0x04BFE460, 0, {}, 0},      {"running", 0x04BFE6D0, 0, {0}, 1}, {"flag", 0x04C00420, 2, {0}, 1},
    {"number", 0x04C00BA0, 2, {0}, 1},    {"signal", 0x05BB5700, 2, {0}, 1},  {"stop", 0x04BFE0E0, 0, {1, 1, 1}, 3},
    {"who", 0x04C01540, 0, {}, 0},        {"fraction", 0x01ADA9F0, 2, {0, 0}, 2}, // the scene as a thing, for TASK_ENTER_ANIM_SCENE; a number with a fraction
};
std::uint64_t g_scene[8][4]{}; // what the game's own object holds: its kind, its functions, the scene's number

using AnyCommand = void GAME_CALL(Ctx*);
bool call(std::uint64_t at, Ctx* c) { __try { reinterpret_cast<AnyCommand*>(g_base + at)(c); return true; } __except (EXCEPTION_EXECUTE_HANDLER) { return false; } }
// The game clears away an object no script holds, and the scene with it. So its number is kept here and taken off the object.
bool hold(std::uint64_t object, std::uint64_t* to)
{
    __try {
        auto* const o = reinterpret_cast<std::uint64_t*>(object);
        if (!o || !readable(o, 24) || !o[2]) return false;
        to[0] = o[0]; to[1] = o[1]; to[2] = o[2];
        o[2] = 0;
        return true;
    } __except (EXCEPTION_EXECUTE_HANDLER) { return false; }
}
void VISE_CALL on_scene(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view p(payload.data, static_cast<std::size_t>(payload.len));
    const auto from = p.find("\"q\":\"");
    if (from == p.npos) return;
    std::string q(p.substr(from + 5));
    q.resize(q.find('"') == q.npos ? q.size() : q.find('"'));
    char* next = nullptr;
    const char* const what = strtok_s(q.data(), " ", &next);
    const char* const place = what ? strtok_s(nullptr, " ", &next) : nullptr;
    char out[96] = "{\"r\":\"no\"}";
    if (place && *place >= '0' && *place <= '7') {
        std::uint64_t* const own = g_scene[*place - '0'];
        std::uint64_t cells[12]{reinterpret_cast<std::uint64_t>(own)}, res[4]{};
        int n = 1;
        for (const char* w; n < 8 && (w = strtok_s(nullptr, " ", &next)) != nullptr;) cells[n++] = std::strtoull(w, nullptr, 16);
        bool ok = false;
        if (std::string_view(what) == "make") {
            std::uint64_t a[5] = {cells[1], cells[2], 0, 0, 0}; // which scene, and for some what kind
            Ctx c{a, res, 5, 1};
            ok = (n == 2 || n == 3) && call(kMake, &c) && hold(res[0], own);
        } else for (const Way& w : kWays) {
            if (std::string_view(what) != w.what || n != w.cells + 1 || !own[2]) continue;
            for (int i = 0; i < w.nfixed; ++i) cells[n++] = w.fixed[i];
            Ctx c{cells, res, n, 2};
            ok = call(w.at, &c);
            break;
        }
        if (ok) std::snprintf(out, sizeof out, "{\"r\":\"%llX %llX\"}", static_cast<unsigned long long>(res[0]), static_cast<unsigned long long>(res[1]));
    }
    (void)g_host.emit_event("camp_life:scene_says", out);
}

// ---- subtitles -------------------------------------------------------------------------------------------------------------
// Visitors speak for themselves; whether their words are written down as well is the player's own choice in the game's settings.
// "camp_life:subtitles" is answered at once by "camp_life:subtitles_say" { on = 0 or 1 }.

constexpr std::uint64_t kSubtitles = 0x0035F500; // are they on? asked by the game before each line
constexpr unsigned char kSubtitlesStart[] = {0x48, 0x83, 0xEC, 0x28, 0xE8};
void VISE_CALL on_subtitles(void*, vise_str_view_t, vise_str_view_t)
{
    int on = -1;
    __try {
        const auto* const f = reinterpret_cast<const unsigned char*>(g_base + kSubtitles);
        if (std::memcmp(f, kSubtitlesStart, sizeof kSubtitlesStart) == 0) on = reinterpret_cast<bool (GAME_CALL*)()>(g_base + kSubtitles)() ? 1 : 0;
    } __except (EXCEPTION_EXECUTE_HANDLER) { on = -1; }
    if (on >= 0) (void)g_host.emit_event("camp_life:subtitles_say", on ? "{\"on\":1}" : "{\"on\":0}");
}

// ---- the list ----------------------------------------------------------------------------------------------------------------
// Which row of the game's list menu (a fridge, a cupboard) is marked, no command says; a script has to count the presses, and a
// quick one or a turn of the mouse wheel it does not see. "camp_life:list" is answered at once by "camp_life:list_say"
// { row = 1 for the first, 0 while no list is open }. Read only.

constexpr std::uint64_t kList = 0x074F8AE8;       // where the game keeps the menu
constexpr int kListRow = 0x154, kListRows = 0x16C; // the marked row and how many there are; two empty ones stand before and two after them
constexpr std::uint64_t kListGet = 0x004C2BA0, kListMark = 0x023AE515; // the code these were read from
constexpr unsigned char kListGetIs[] = {0x48, 0x8B, 0x05, 0x41, 0x5F, 0x03, 0x07, 0xC3}, kListMarkIs[] = {0x39, 0xBE, 0x24, 0x01, 0x00, 0x00};
void VISE_CALL on_list(void*, vise_str_view_t, vise_str_view_t)
{
    int row = -1;
    __try {
        if (std::memcmp(reinterpret_cast<const void*>(g_base + kListGet), kListGetIs, sizeof kListGetIs) == 0
            && std::memcmp(reinterpret_cast<const void*>(g_base + kListMark), kListMarkIs, sizeof kListMarkIs) == 0) {
            const auto* menu = *reinterpret_cast<const std::uint8_t* const*>(g_base + kList);
            if (menu && !readable(menu, kListRows + 4)) menu = nullptr;
            const int at = menu ? *reinterpret_cast<const std::int32_t*>(menu + kListRow) - 2 : -1;
            const int rows = menu ? *reinterpret_cast<const std::int32_t*>(menu + kListRows) - 4 : 0;
            row = at >= 0 && at < rows ? at + 1 : 0;
        }
    } __except (EXCEPTION_EXECUTE_HANDLER) { row = -1; }
    char out[32];
    std::snprintf(out, sizeof out, "{\"row\":%d}", row);
    if (row >= 0) (void)g_host.emit_event("camp_life:list_say", out);
}

// ---- wardrobe ---------------------------------------------------------------------------------------------------------------
// The clothes menu of a safehouse is a service of the story script: it is made ready, started with a place, a way to look and
// who it is for, and let go again. It asks for nothing of a house. "camp_life:wardrobe" { q = "ready" }, { q = "prepare" },
// { q = "open <y|x> <z> <heading> <character> <y|x> <z>" } (the last two: where the camera looks from, seen from the person) and
// { q = "release" }. It can only be spoken to when the story script has just been running, so that is waited for: the answer
// "camp_life:wardrobe_says" { q = "<what>", r = "<cell>" } (or r = "no") comes a moment later.

constexpr std::uint32_t kStory = 0x5B5EEFFE, kLibrary = 0x08D17348; // the story script, and the part of it that has the service
constexpr std::uint64_t kRun = 0x03DE1F10;                          // runs a function of a script: (machine, { place, program }, how many, cells, answer)
constexpr std::uint64_t kScope = 0x00644B10, kUnscope = 0x00644920;  // around it, as the game does when it calls a script itself
constexpr std::uint64_t kServiceKind = 0xEDF78, kServiceHash = 0x3EDA3A7ABD0045D0;
constexpr std::uint64_t kHolder = 0x5540, kInHolder = 0x88;
constexpr std::uint64_t kCode = 0xE8; // where a program has its code
constexpr std::uint32_t kPrepare = 0x65CCB5, kOpen = 0x167C57, kRelease = 0x167CD6;
struct Place { std::uint32_t at; std::uint32_t pad; std::uint64_t program; };

using Run = std::uint64_t GAME_CALL(std::uint64_t, Place*, std::uint32_t, std::uint64_t*, std::uint64_t*, std::uint32_t);
Run* g_run = nullptr; // the game's own, past our look at it
vise_handle_t g_run_hook{};
struct Job { char what[12]; std::uint64_t in[6]; int n; };
Job g_job{};
std::atomic<int> g_asked{0}; // 1: there is something to do

template <class T> T& cell(std::uint64_t a) { return *reinterpret_cast<T*>(a); }
bool there(std::uint64_t a, std::size_t n) { return readable(reinterpret_cast<const void*>(a), n); }
// The program with the service, and the service; false when this is not the story script or anything is not as expected.
bool find_service(std::uint64_t vm, std::uint64_t& program, std::uint64_t& service)
{
    __try {
        if (!there(vm, 0x64)) return false;
        const std::uint64_t own = cell<std::uint64_t>(vm + 0x20);
        if (!own || !there(own, 0x150) || cell<std::uint32_t>(own + 0x10) != kStory || cell<std::uint32_t>(vm + 0x60) != 0) return false; // not in the middle of something
        const std::uint64_t parts = cell<std::uint64_t>(own + 0x148), statics = cell<std::uint64_t>(vm + 0x18);
        const std::uint32_t n = cell<std::uint32_t>(own + 0x144);
        for (std::uint32_t i = 0; i < n && i < 64; ++i) {
            const std::uint64_t e = parts + 24ull * i;
            if (!there(e, 24)) return false;
            if (cell<std::uint32_t>(e + 8) != kLibrary) continue;
            program = cell<std::uint64_t>(e);
            if (!there(program, kCode + 8)) return false;
            const std::uint64_t kind = cell<std::uint64_t>(program + 0x30) + kServiceKind;
            service = 0;
            if (!there(kind, 0x18) || cell<std::uint32_t>(program + 0x10) != kLibrary || cell<std::uint64_t>(kind + 0x10) != kServiceHash) return true;
            const std::uint64_t held = statics + cell<std::uint32_t>(e + 12) + kHolder;
            const std::uint64_t holder = there(held, 8) ? cell<std::uint64_t>(held) : 0;
            const std::uint64_t s = holder && there(holder + kInHolder, 8) ? cell<std::uint64_t>(holder + kInHolder) : 0;
            if (s && there(s, 8) && cell<std::uint64_t>(s) == kind) service = s;
            return true;
        }
        return false;
    } __except (EXCEPTION_EXECUTE_HANDLER) { return false; }
}
bool run_script(std::uint64_t vm, std::uint64_t program, std::uint32_t at, std::uint32_t n, std::uint64_t* cells, std::uint64_t* answer)
{
    __try {
        Place where{at, 0, program};
        std::uint64_t scope[8]{};
        const std::uint8_t was = cell<std::uint8_t>(vm + 0x10);
        reinterpret_cast<void (GAME_CALL*)(void*, std::uint32_t)>(g_base + kScope)(scope, 2);
        cell<std::uint8_t>(vm + 0x10) = 1;
        g_run(vm, &where, n, cells, answer, 1);
        cell<std::uint8_t>(vm + 0x10) = was;
        reinterpret_cast<void (GAME_CALL*)(void*)>(g_base + kUnscope)(scope);
        return true;
    } __except (EXCEPTION_EXECUTE_HANDLER) { return false; }
}
// The menu first puts together the list of all clothes, 400 small steps a frame, and that takes three seconds. In a house the game
// begins with it long before; here there is no before. So while ours opens it may take twenty times as many, then it is as it was.
constexpr std::uint32_t kSteps = 0x006B1BE7;                               // in the library: "if (++steps > 400) wait for the next frame"
constexpr unsigned char kFew[6] = {0xF6, 0xC2, 0x55, 0xF1, 0xA7, 0xB6};    // the number 400, as the scripts write it
constexpr unsigned char kMany[6] = {0xF6, 0xC2, 0xC5, 0xAF, 0xA7, 0xB6};   // 8000
constexpr ULONGLONG kHurry = 5000;
std::uint64_t g_steps = 0; // where it was changed
ULONGLONG g_steps_since = 0;
bool set_steps(std::uint64_t at, const unsigned char (&was)[6], const unsigned char (&now)[6])
{
    __try {
        void* const p = reinterpret_cast<void*>(at);
        if (!readable(p, sizeof was) || std::memcmp(p, was, sizeof was) != 0) return false;
        return write_over(p, now, sizeof now);
    } __except (EXCEPTION_EXECUTE_HANDLER) { return false; }
}
void hurry(std::uint64_t program)
{
    if (!g_steps) {
        __try { g_steps = cell<std::uint64_t>(program + kCode) + kSteps; } __except (EXCEPTION_EXECUTE_HANDLER) { return; }
        if (!set_steps(g_steps, kFew, kMany)) { g_steps = 0; return; }
    }
    g_steps_since = GetTickCount64();
}
void calm_down()
{
    if (!g_steps) return;
    g_host.log(VISE_LOG_INFO, set_steps(g_steps, kMany, kFew) ? "[besitz] the clothes are there, the list has its old pace again" : "[besitz] the pace of the clothes list was not ours any more");
    g_steps = 0;
}
void do_job(std::uint64_t vm)
{
    std::uint64_t program = 0, service = 0, answer = 0;
    if (!find_service(vm, program, service)) return; // another script's turn
    g_asked = 0;
    const Job& j = g_job;
    const std::string_view what = j.what;
    bool ok = service != 0;
    if (ok && what == "ready") answer = service;
    else if (ok && what == "prepare") { std::uint64_t c[2] = {service, 1}; ok = run_script(vm, program, kPrepare, 2, c, &answer); }
    else if (ok && what == "release") { std::uint64_t c[1] = {service}; ok = run_script(vm, program, kRelease, 1, c, &answer); }
    else if (ok && what == "open" && j.n == 6) { std::uint64_t c[9] = {service, 2, j.in[0], j.in[1], j.in[2], j.in[3], j.in[4], j.in[5], 0}; ok = run_script(vm, program, kOpen, 9, c, &answer); if (ok) hurry(program); }
    else ok = false;
    char out[96];
    if (ok) std::snprintf(out, sizeof out, "{\"q\":\"%s\",\"r\":\"%llX\"}", j.what, static_cast<unsigned long long>(answer));
    else std::snprintf(out, sizeof out, "{\"q\":\"%s\",\"r\":\"no\"}", j.what);
    (void)g_host.emit_event("camp_life:wardrobe_says", out, VISE_EVENT_EMIT_DEFERRED);
}
std::uint64_t GAME_CALL on_run(std::uint64_t vm, Place* where, std::uint32_t n, std::uint64_t* cells, std::uint64_t* answer, std::uint32_t m)
{
    const std::uint64_t r = g_run(vm, where, n, cells, answer, m);
    if (g_asked.load(std::memory_order_relaxed)) do_job(vm);
    return r;
}
void VISE_CALL on_wardrobe(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view p(payload.data, static_cast<std::size_t>(payload.len));
    const auto from = p.find("\"q\":\"");
    if (from == p.npos || !g_run || g_asked) return;
    std::string q(p.substr(from + 5));
    q.resize(q.find('"') == q.npos ? q.size() : q.find('"'));
    char* next = nullptr;
    const char* const w = strtok_s(q.data(), " ", &next);
    if (!w || std::strlen(w) >= sizeof g_job.what) return;
    g_job = {};
    std::memcpy(g_job.what, w, std::strlen(w));
    for (const char* c; g_job.n < 6 && (c = strtok_s(nullptr, " ", &next)) != nullptr;) g_job.in[g_job.n++] = std::strtoull(c, nullptr, 16);
    g_asked = 1;
}

void VISE_CALL on_tick(void*, double)
{
    if (g_typing && GetTickCount64() - g_typing < 250) hold_keyboard();
    if (g_steps && GetTickCount64() - g_steps_since > kHurry) calm_down();
}

// ---- kettlebells ----------------------------------------------------------------------------------------------------------
// The work behind PIN_CLOSEST_MAP_ENTITY(model, place, what), which gives a number, and behind the three commands that take that
// number: is it there, which one is it, let it go. Only for the five kettlebells, and only when the map has none at that place.

constexpr std::uint64_t kPin = 0x019F44C0, kPinned = 0x03C2BB40, kGetPinned = 0x03C2DFC0, kUnpin = 0x03C22000;
constexpr std::uint64_t kClosest = 0x04C132F0; // OBJECT::GET_CLOSEST_OBJECT_OF_TYPE
constexpr std::uint64_t kBells[] = {0x3E9D75CCDF81B7A3, 0x97E36ECF6715B6D0, 0xE832B97ADC169217, 0xD9D032F54AB9474C, 0xBCA662B1C7A7196D};
constexpr std::uint32_t kOurs = 0x6B311000; // the numbers given out here; the game's own are small
using Pin = std::int32_t GAME_CALL(std::uint64_t, const float*, std::uint32_t);
using Pinned = bool GAME_CALL(std::uint32_t);
using GetPinned = std::uint64_t* GAME_CALL(std::uint64_t*, std::uint32_t);
using Unpin = std::uint64_t GAME_CALL(std::uint32_t);
Pin* g_pin = nullptr;
Pinned* g_pinned = nullptr;
GetPinned* g_get_pinned = nullptr;
Unpin* g_unpin = nullptr;
std::uint64_t g_bells[8][2]{};
std::uint32_t g_bell = 0;

std::uint64_t* ours(std::uint32_t id) { return id >= kOurs && id < kOurs + std::size(g_bells) ? g_bells[id - kOurs] : nullptr; }
std::int32_t GAME_CALL on_pin(std::uint64_t model, const float* at, std::uint32_t what)
{
    const bool bell = at && std::find(std::begin(kBells), std::end(kBells), model) != std::end(kBells);
    const float where[4] = {bell ? at[0] : 0, bell ? at[1] : 0, bell ? at[2] : 0, 0.3f};
    const std::int32_t id = g_pin(model, at, what);
    if (!bell || (id && g_pinned(static_cast<std::uint32_t>(id)))) return id;
    std::uint64_t cells[6]{}, found[4]{};
    std::memcpy(&cells[0], where, 8);      // x, y
    std::memcpy(&cells[1], &where[2], 4);  // z
    std::memcpy(&cells[2], &where[3], 4);  // how near
    cells[3] = model;
    Ctx look{cells, found, 6, 2};
    if (!call(kClosest, &look) || !found[0]) return id;
    if (id) g_unpin(static_cast<std::uint32_t>(id));
    const std::uint32_t n = g_bell++ % static_cast<std::uint32_t>(std::size(g_bells));
    g_bells[n][0] = found[0];
    g_bells[n][1] = found[1];
    g_host.log(VISE_LOG_INFO, "[besitz] the workout gets the kettlebell of a mod");
    return static_cast<std::int32_t>(kOurs + n);
}
bool GAME_CALL on_pinned(std::uint32_t id) { const std::uint64_t* const b = ours(id); return b ? b[0] != 0 : g_pinned(id); }
// The command that asks it, and the only one that does: taken where the function itself can't be, it is very short (so on PengVIn).
constexpr std::uint64_t kPinnedCommand = 0x03C0ED20;
constexpr std::uint8_t kPinnedCommandStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x28, 0x83, 0x79, 0x10, 0x00};
AnyCommand* g_pinned_command = nullptr;
void GAME_CALL on_pinned_command(Ctx* c)
{
    const std::uint64_t* const b = c->argc >= 0 ? ours(static_cast<std::uint32_t>(c->args[0])) : nullptr;
    if (b) c->result[0] = b[0] != 0;
    else g_pinned_command(c);
}
std::uint64_t* GAME_CALL on_get_pinned(std::uint64_t* to, std::uint32_t id)
{
    const std::uint64_t* const b = ours(id);
    if (!b) return g_get_pinned(to, id);
    to[0] = b[0]; to[1] = b[1];
    return to;
}
std::uint64_t GAME_CALL on_unpin(std::uint32_t id)
{
    std::uint64_t* const b = ours(id);
    if (!b) return g_unpin(id);
    b[0] = b[1] = 0;
    return 0;
}

// ---- things for an inventory ----------------------------------------------------------------------------------------------
// "camp_life:put" { q = "<inventory> <thing> <how many> <the four words of what it lies in> <place in it>" }, all in hex but the number, is
// answered at once by "camp_life:put_says" { r = what the game says }. It is there three or four ticks later, or not: the script looks.

constexpr std::uint64_t kPut = 0x03E89270; // INVENTORY::_INVENTORY_ADD_ITEM_BY_GUID(inventory, record)
constexpr std::uint32_t kMoved = 0x9E01FDAB; // the reason: moved from one inventory to another
struct Heading { std::uint64_t a, b, id; };
struct Record { const Heading* heading; std::uint32_t reason, none[6], thing; std::int32_t n; std::uint32_t in[4], place, rest[2]; std::uint64_t extra; };
static_assert(sizeof(Record) == 0x50 && offsetof(Record, thing) == 0x24 && offsetof(Record, in) == 0x2C && offsetof(Record, place) == 0x3C);
constexpr Heading kHeading{0, 0, 0xD21B3990DF027728};
Record g_record{};
void VISE_CALL on_put(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view p(payload.data, static_cast<std::size_t>(payload.len));
    const auto from = p.find("\"q\":\"");
    if (from == p.npos) return;
    const std::string q(p.substr(from + 5, 120));
    unsigned inventory = 0, thing = 0, in[4]{}, place = 0;
    int n = 0;
    char out[48] = "{\"r\":\"no\"}";
    if (std::sscanf(q.c_str(), "%x %x %d %x %x %x %x %x", &inventory, &thing, &n, &in[0], &in[1], &in[2], &in[3], &place) == 8 && n > 0 && n <= 5000) {
        g_record = Record{&kHeading, kMoved, {}, thing, n, {in[0], in[1], in[2], in[3]}, place, {}, 0};
        std::uint64_t args[4] = {inventory, reinterpret_cast<std::uint64_t>(&g_record)}, result[4]{};
        Ctx c{args, result, 2, 1};
        if (call(kPut, &c)) std::snprintf(out, sizeof out, "{\"r\":\"%X\"}", static_cast<unsigned>(result[0]));
    }
    (void)g_host.emit_event("camp_life:put_says", out);
}

// ---- the workshop -----------------------------------------------------------------------------------------------------------

constexpr std::uint64_t kAnyTag = 0x04A80E20; // VEHICLE::_DOES_VEHICLE_HAVE_ANY_TAG(vehicle, list), as the scripts call it
constexpr std::uint8_t kAnyTagStart[] = {0x56, 0x57, 0x48, 0x83, 0xEC, 0x38, 0x83, 0x79, 0x10, 0x00};
constexpr std::uint64_t kAllTags = 0x04A80DB0; // VEHICLE::_DOES_VEHICLE_HAVE_ALL_TAGS(vehicle, list): asked before a vehicle can be registered
constexpr std::uint64_t kModel = 0x03C0A460;  // ENTITY::GET_ENTITY_MODEL
constexpr std::uint32_t kKeptOut = 0xD21F1E31; // the tag; its name is not known
constexpr std::uint64_t kCampers[] = {0x21D5061307A28EDC, 0x071F190F26C024CC, 0x2D3AD15FD56BCBC0, 0x2559BA9E0E35B891}; // Journey, Moocher, Voyager, Trotter
struct Tags { void* kind; std::uint32_t count, room; std::uint64_t a, b; void* c; std::uint32_t first; }; // a script's list
static_assert(offsetof(Tags, first) == 0x28);
using AnyTag = void GAME_CALL(Ctx*);
AnyTag* g_any_tag = nullptr;
AnyTag* g_all_tags = nullptr;
bool asks_for_it(const Ctx* c, bool all)
{
    __try {
        if (c->argc < 0) return false; // the game only wants to know the command's name
        const auto* const l = reinterpret_cast<const Tags*>(c->args[2]);
        if (!l || l->count < 1 || l->count > (all ? 8u : 1u)) return false; // "all of these": without the one it is no, whatever else is asked for
        return std::find(&l->first, &l->first + l->count, kKeptOut) != &l->first + l->count;
    } __except (EXCEPTION_EXECUTE_HANDLER) { return false; }
}
// "camp_life:stay_out" { q = "<handle> <handle>" }, 32 hex digits each: these campers only stand in for registered ones at their camps. To
// the game they are strangers; it would pay for them while the real one stays yours. So for them its own answer holds, and the gate
// stays shut. "camp_life:kept_out" tells the script when one is asked about.
struct Who { std::uint64_t a, b; };
Who g_outside[4]{};
std::atomic<int> g_outsides{0};
int handles_of(vise_str_view_t payload, Who* out, int most) // { q = "<handle> <handle>" }; -1: nothing said
{
    const std::string_view p(payload.data, static_cast<std::size_t>(payload.len));
    const auto from = p.find("\"q\":\"");
    if (from == p.npos) return -1;
    const std::string q(p.substr(from + 5));
    int n = 0;
    for (std::size_t at = 0; n < most && at + 32 <= q.size(); at += 33) {
        unsigned char one[16];
        int k = 0;
        for (unsigned v = 0; k < 16 && std::sscanf(q.c_str() + at + k * 2, "%2x", &v) == 1; ++k) one[k] = static_cast<unsigned char>(v);
        if (k < 16) break;
        std::memcpy(&out[n++], one, 16);
    }
    return n;
}
void VISE_CALL on_stay_out(void*, vise_str_view_t, vise_str_view_t payload)
{
    Who w[4]{};
    const int n = handles_of(payload, w, 4);
    if (n < 0) return;
    g_outsides = 0;
    std::copy(w, w + n, g_outside);
    g_outsides = n;
}
bool stands_in(const std::uint64_t* who)
{
    for (int i = 0, n = g_outsides; i < n; ++i) if (g_outside[i].a == who[0] && g_outside[i].b == who[1]) return true;
    return false;
}
void answer(Ctx* c, AnyTag* game, bool all)
{
    const bool it = asks_for_it(c, all);
    std::uint64_t who[4] = {it ? c->args[0] : 0, it ? c->args[1] : 0}, model[4]{}; // the answer may lie where the question was
    game(c);
    if (!it || !c->result[0]) return;
    Ctx m{who, model, 2, 1};
    if (!call(kModel, &m) || std::find(std::begin(kCampers), std::end(kCampers), model[0]) == std::end(kCampers)) return;
    if (stands_in(who)) {
        static std::uint64_t last = 0;
        if (const auto now = GetTickCount64(); now - last > 1000) { last = now; (void)g_host.emit_event("camp_life:kept_out", "{}", VISE_EVENT_EMIT_DEFERRED); }
        return;
    }
    c->result[0] = 0;
    static std::uint64_t said = 0;
    if (said != who[1]) { said = who[1]; g_host.log(VISE_LOG_INFO, "[besitz] a camper may into the workshop"); }
}
// ---- the lamps ----------------------------------------------------------------------------------------------------------------
// The wheel with the radio has a page "vehicle": headlights, hazard lights, and on a pick-up with a light bar "lights" with the steps
// automatic, off and on. For each of these the game asks whether the vehicle may do it, and for that one it asks for the light bar.
// "camp_life:lamps" { q = "<handle> <handle>" }: these campers have lamps a mod has put on them, so for them the answer is yes. The step
// is kept by the game, on the vehicle; the script looks and lights the lamps.
constexpr std::uint64_t kMay = 0x0067E5B0; // (vehicle, action, where you sit, where the driver sits)
constexpr std::uint8_t kMayStart[] = {0x41, 0x57, 0x41, 0x56, 0x41, 0x54, 0x56, 0x57, 0x55, 0x53, 0x48, 0x83, 0xEC, 0x40};
constexpr std::uint32_t kLamps = 0x76E383B7;
using May = bool GAME_CALL(void*, std::uint32_t, void*, void*);
May* g_may = nullptr;
std::atomic<void*> g_lit[6]{};
bool GAME_CALL on_may(void* vehicle, std::uint32_t action, void* seat, void* driver)
{
    const bool yes = g_may(vehicle, action, seat, driver);
    if (yes || action != kLamps || !vehicle || seat != driver) return yes;
    return std::any_of(std::begin(g_lit), std::end(g_lit), [&](const auto& one) { return one.load() == vehicle; });
}
void* entity_of(const Who& w)
{
    __try {
        std::uint64_t h[2] = {w.a, w.b};
        return w.a ? reinterpret_cast<Entity*>(g_base + kEntity)(h) : nullptr;
    } __except (EXCEPTION_EXECUTE_HANDLER) { return nullptr; }
}
void VISE_CALL on_lamps(void*, vise_str_view_t, vise_str_view_t payload)
{
    Who w[6]{};
    if (handles_of(payload, w, 6) < 0) return;
    for (int i = 0; i < 6; ++i) g_lit[i] = entity_of(w[i]);
}
void GAME_CALL on_any_tag(Ctx* c) { answer(c, g_any_tag, false); }
void GAME_CALL on_all_tags(Ctx* c) { answer(c, g_all_tags, true); }
} // namespace

VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host api(host);
    if (const auto st = api.check(); st != VISE_OK) return st;
    if (!api.has_hooks()) return VISE_ERR_NOT_SUPPORTED;
    if (const auto st = vise::fill_info(info, "besitz", "1.8.0", "Camp Life"); st != VISE_OK) return st;
    vise_target_image_info_v1 im{};
    im.size = sizeof im;
    if (const auto st = host->target_image(host->ctx, &im); st != VISE_OK) return st;
    if (std::string_view(im.build.data, static_cast<std::size_t>(im.build.len)) != "1.0.2.1") return VISE_ERR_NOT_SUPPORTED;
    g_base = im.base_address;
    g_host = api;
    vise_handle_t typing{}, tick{};
    if (api.subscribe_event("camp_life:typing", &on_typing, nullptr, &typing) == VISE_OK) (void)api.register_tick(&on_tick, nullptr, &tick);
    vise_handle_t scene{};
    (void)api.subscribe_event("camp_life:scene", &on_scene, nullptr, &scene);
    vise_handle_t subtitles{};
    (void)api.subscribe_event("camp_life:subtitles", &on_subtitles, nullptr, &subtitles);
    vise_handle_t list{};
    (void)api.subscribe_event("camp_life:list", &on_list, nullptr, &list);
    vise_handle_t wardrobe{};
    if (api.register_hook(kRun, &on_run, &g_run, &g_run_hook) == VISE_OK) (void)api.subscribe_event("camp_life:wardrobe", &on_wardrobe, nullptr, &wardrobe);
    else g_host.log(VISE_LOG_INFO, "[besitz] no wardrobe: another mod is in its place");
    vise_handle_t bells[4]{};
    bool pinned = api.register_hook(kPinned, &on_pinned, &g_pinned, &bells[0]) == VISE_OK;
    if (!pinned) {
        g_pinned = reinterpret_cast<Pinned*>(g_base + kPinned);
        pinned = api.register_hook(kPinnedCommand, &on_pinned_command, &g_pinned_command, &bells[0], kPinnedCommandStart) == VISE_OK;
    }
    if (!pinned || api.register_hook(kGetPinned, &on_get_pinned, &g_get_pinned, &bells[1]) != VISE_OK
        || api.register_hook(kUnpin, &on_unpin, &g_unpin, &bells[2]) != VISE_OK || api.register_hook(kPin, &on_pin, &g_pin, &bells[3]) != VISE_OK)
        g_host.log(VISE_LOG_INFO, "[besitz] no workout at a mod's kettlebell: another mod is in its place");
    vise_handle_t put{};
    (void)api.subscribe_event("camp_life:put", &on_put, nullptr, &put);
    vise_handle_t outside{};
    (void)api.subscribe_event("camp_life:stay_out", &on_stay_out, nullptr, &outside);
    vise_handle_t lamps{}, lit{};
    if (api.register_hook(kMay, &on_may, &g_may, &lamps, kMayStart) == VISE_OK) (void)api.subscribe_event("camp_life:lamps", &on_lamps, nullptr, &lit);
    else g_host.log(VISE_LOG_INFO, "[besitz] no switch for a camper's lamps: another mod is in its place");
    vise_handle_t shop{};
    if (api.register_hook(kAnyTag, &on_any_tag, &g_any_tag, &shop, kAnyTagStart) != VISE_OK) g_host.log(VISE_LOG_INFO, "[besitz] no campers in the workshop: another mod is in its place");
    vise_handle_t papers{};
    if (api.register_hook(kAllTags, &on_all_tags, &g_all_tags, &papers) != VISE_OK) g_host.log(VISE_LOG_INFO, "[besitz] no papers for campers: another mod is in its place");
    const auto st = api.register_hook(kClaim, &on_claim, &g_claim, &g_hook, kClaimStart);
    g_host.log(VISE_LOG_INFO, st == VISE_OK ? "[besitz] ready" : "[besitz] not possible here");
    return st;
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*) { calm_down(); }
