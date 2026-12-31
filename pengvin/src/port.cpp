// What ../../plugin/besitz.cpp needs from PengVIn (see ../../plugin/port.h), and a second small plugin that tells the scripts the
// player's settings. It is a plugin of its own so that the settings also work when besitz finds another mod in its place.
#include <pengvin_mod.h>
#include <vise.hpp>

#include <atomic>
#include <cstddef>
#include <cstdint>

#include "../../plugin/port.h"

extern "C" std::size_t camp_options(char* out, std::size_t room); // lib.rs: the settings as JSON

namespace {
const pengvin_host_api_t* g_pengvin = nullptr;
vise::Host g_vise(nullptr);
std::atomic<bool> g_changed{false};

// "camp_life:options" is answered at once by "camp_life:options_say"; it is said again whenever the player changes something.
void say()
{
    char text[512];
    const std::size_t n = camp_options(text, sizeof text);
    if (n && n < sizeof text) (void)g_vise.emit_event("camp_life:options_say", std::string_view(text, n));
}
void VISE_CALL on_options(void*, vise_str_view_t, vise_str_view_t) { say(); }
void VISE_CALL on_tick(void*, double) { if (g_changed.exchange(false)) say(); }
} // namespace

bool readable(const void* at, std::size_t n)
{
    const auto a = reinterpret_cast<std::uintptr_t>(at);
    return a >= 0x10000 && g_pengvin && g_pengvin->memory.is_readable(a, n);
}
bool write_over(void* at, const void* bytes, std::size_t n)
{
    return g_pengvin && g_pengvin->memory.write(reinterpret_cast<std::uintptr_t>(at), static_cast<const std::uint8_t*>(bytes), n);
}
void hold_keyboard()
{
    if (g_pengvin && g_pengvin->input.block_title) g_pengvin->input.block_title(g_pengvin->input.ctx, PENGVIN_BLOCK_KEYBOARD);
}

extern "C" {
void camp_set_host(const pengvin_host_api_t* host) { g_pengvin = host; }
void camp_options_changed() { g_changed = true; }

vise_status_t VISE_CALL camp_options_init(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host api(host);
    if (const auto st = api.check(); st != VISE_OK) return st;
    if (const auto st = vise::fill_info(info, "immersive-camping-options", "1.0.0", "Immersive Camping"); st != VISE_OK) return st;
    g_vise = api;
    g_changed = true; // the scripts may be there already
    vise_handle_t asked{}, tick{};
    if (const auto st = api.subscribe_event("camp_life:options", &on_options, nullptr, &asked); st != VISE_OK) return st;
    return api.register_tick(&on_tick, nullptr, &tick);
}
void VISE_CALL camp_options_shutdown(const vise_host_api_v1*) { g_vise = vise::Host(nullptr); }
}
