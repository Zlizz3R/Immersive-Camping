// immersive-camping-update.asi: brings a newer version of Immersive Camping from its page on GitHub. A script can't reach the net, so
// this does it, and only when the script asks: it looks when you open the camping catalogue and loads when you press the button there.
// Without this file the mod works as before, it just does not know about new versions: whoever does not want it deletes it.
//
// It talks to nobody but github.com/Zlizz3R/Immersive-Camping, and sends nothing but the question. A release has a small file update.txt
// that says which version it is, what is new, and where in the zip its list of files begins. From that list only the files are loaded
// that differ from the ones here (the voices, nearly all of the 90 MB, hardly ever do). Each one is checked before it counts.
//
// VISE loads a changed script again at once, in the middle of the game, and that is no time to exchange a whole mod. So what was loaded
// waits in the folder "immersive-camping-update" beside "scripts", and is put in place at the next start of the game: plugins are loaded
// in the order of their names, this one before vise-luau.asi, so no script runs yet. What was there before stays in its folder "old".
#ifndef UPDATE_TEST
#include <vise.hpp>
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <winhttp.h>
#include <bcrypt.h>

#include <algorithm>
#include <atomic>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <functional>
#include <iterator>
#include <mutex>
#include <string>
#include <string_view>
#include <vector>

#ifndef UPDATE_FROM // only the tests ask somebody else
#define UPDATE_FROM L"https://github.com/Zlizz3R/Immersive-Camping/releases/"
#endif

namespace {
namespace fs = std::filesystem;
using Bytes = std::vector<std::uint8_t>;
std::atomic<bool> g_stop{false};

// ---- the net ----------------------------------------------------------------------------------------------------------------

struct Net {
    HINTERNET h;
    explicit Net(HINTERNET x) : h(x) {}
    ~Net() { if (h) WinHttpCloseHandle(h); }
    Net(const Net&) = delete;
    Net& operator=(const Net&) = delete;
};
// len 0: all of it. most: it may not be longer than that. Links are followed, but never from https to http.
bool fetch(const std::wstring& url, std::uint64_t from, std::uint64_t len, std::size_t most, Bytes& out, const std::function<void(std::size_t)>& came = {})
{
    out.clear();
    URL_COMPONENTS u{};
    u.dwStructSize = sizeof u;
    wchar_t host[256]{}, path[2048]{};
    u.lpszHostName = host; u.dwHostNameLength = static_cast<DWORD>(std::size(host));
    u.lpszUrlPath = path; u.dwUrlPathLength = static_cast<DWORD>(std::size(path));
    if (!WinHttpCrackUrl(url.c_str(), 0, 0, &u)) return false;
    const Net session(WinHttpOpen(L"Immersive-Camping", WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, nullptr, nullptr, 0));
    if (!session.h) return false;
    WinHttpSetTimeouts(session.h, 8000, 8000, 15000, 20000);
    const Net to(WinHttpConnect(session.h, host, u.nPort, 0));
    if (!to.h) return false;
    const Net ask(WinHttpOpenRequest(to.h, L"GET", path, nullptr, nullptr, nullptr, u.nScheme == INTERNET_SCHEME_HTTPS ? WINHTTP_FLAG_SECURE : 0));
    if (!ask.h) return false;
    wchar_t part[96] = L"";
    if (len) swprintf_s(part, L"Range: bytes=%llu-%llu\r\n", static_cast<unsigned long long>(from), static_cast<unsigned long long>(from + len - 1));
    if (!WinHttpSendRequest(ask.h, len ? part : nullptr, static_cast<DWORD>(-1), nullptr, 0, 0, 0) || !WinHttpReceiveResponse(ask.h, nullptr)) return false;
    DWORD status = 0, n = sizeof status;
    WinHttpQueryHeaders(ask.h, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, nullptr, &status, &n, nullptr);
    if (status != (len ? 206u : 200u)) return false;
    for (;;) {
        if (g_stop) return false;
        DWORD here = 0;
        if (!WinHttpQueryDataAvailable(ask.h, &here)) return false;
        if (!here) break;
        const std::size_t at = out.size();
        if (at + here > most) return false;
        out.resize(at + here);
        DWORD got = 0;
        if (!WinHttpReadData(ask.h, out.data() + at, here, &got)) return false;
        out.resize(at + got);
        if (!got) break;
        if (came) came(got);
    }
    return !len || out.size() == len;
}

// ---- checking and unpacking -------------------------------------------------------------------------------------------------

std::string sha256(const Bytes& b)
{
    std::uint8_t h[32]{};
    if (BCryptHash(BCRYPT_SHA256_ALG_HANDLE, nullptr, 0, const_cast<PUCHAR>(b.data()), static_cast<ULONG>(b.size()), h, sizeof h) != 0) return {};
    std::string s;
    char two[3];
    for (const auto x : h) { std::snprintf(two, sizeof two, "%02x", x); s += two; }
    return s;
}
std::uint32_t crc32(const std::uint8_t* p, std::size_t n, std::uint32_t c = 0)
{
    static const auto table = [] {
        std::vector<std::uint32_t> t(256);
        for (std::uint32_t i = 0; i < 256; ++i) { std::uint32_t x = i; for (int k = 0; k < 8; ++k) x = x & 1 ? 0xEDB88320u ^ (x >> 1) : x >> 1; t[i] = x; }
        return t;
    }();
    c = ~c;
    while (n--) c = table[(c ^ *p++) & 0xFF] ^ (c >> 8);
    return ~c;
}
// Deflate, as in RFC 1951. False: that is not a whole packed file of exactly this size.
class Inflate {
public:
    Inflate(const std::uint8_t* p, std::size_t n, std::size_t size) : in_(p), end_(p + n), size_(size) { out.reserve(size); }
    Bytes out;
    bool run()
    {
        for (bool last = false; !last;) {
            last = bits(1) != 0;
            const int kind = bits(2);
            if (bad_ || !(kind == 0 ? stored() : kind == 1 ? fixed() : kind == 2 && dynamic())) return false;
        }
        return !bad_ && out.size() == size_;
    }

private:
    struct Codes { std::uint16_t count[16], symbol[288]; };
    const std::uint8_t *in_, *end_;
    std::size_t size_;
    std::uint32_t hold_ = 0;
    int held_ = 0;
    bool bad_ = false;

    int bits(int n)
    {
        while (held_ < n) {
            if (in_ == end_) { bad_ = true; return 0; }
            hold_ |= static_cast<std::uint32_t>(*in_++) << held_;
            held_ += 8;
        }
        const int v = static_cast<int>(hold_ & ((1u << n) - 1));
        hold_ >>= n; held_ -= n;
        return v;
    }
    static bool make(Codes& c, const std::uint8_t* length, int n)
    {
        std::memset(c.count, 0, sizeof c.count);
        for (int i = 0; i < n; ++i) ++c.count[length[i]];
        if (c.count[0] == n) return true;
        int left = 1;
        for (int i = 1; i < 16; ++i) { left = (left << 1) - c.count[i]; if (left < 0) return false; }
        std::uint16_t at[16]{};
        for (int i = 1; i < 15; ++i) at[i + 1] = static_cast<std::uint16_t>(at[i] + c.count[i]);
        for (int i = 0; i < n; ++i) if (length[i]) c.symbol[at[length[i]]++] = static_cast<std::uint16_t>(i);
        return true;
    }
    int symbol(const Codes& c)
    {
        int code = 0, first = 0, index = 0;
        for (int i = 1; i < 16; ++i) {
            code |= bits(1);
            if (bad_) return -1;
            const int n = c.count[i];
            if (code - n < first) return c.symbol[index + code - first];
            index += n; first = (first + n) << 1; code <<= 1;
        }
        return -1;
    }
    bool stored()
    {
        hold_ = 0; held_ = 0;
        if (end_ - in_ < 4) return false;
        const unsigned n = in_[0] | in_[1] << 8, m = in_[2] | in_[3] << 8;
        in_ += 4;
        if (n != (~m & 0xFFFF) || static_cast<std::size_t>(end_ - in_) < n || out.size() + n > size_) return false;
        out.insert(out.end(), in_, in_ + n);
        in_ += n;
        return true;
    }
    bool codes(const Codes& letters, const Codes& ways)
    {
        static constexpr std::uint16_t base[] = {3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258};
        static constexpr std::uint8_t more[] = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0};
        static constexpr std::uint16_t far_[] = {1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577};
        static constexpr std::uint8_t far_more[] = {0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13};
        for (;;) {
            int s = symbol(letters);
            if (s < 0) return false;
            if (s == 256) return true;
            if (s < 256) { if (out.size() >= size_) return false; out.push_back(static_cast<std::uint8_t>(s)); continue; }
            s -= 257;
            if (s >= 29) return false;
            const std::size_t n = base[s] + static_cast<std::size_t>(bits(more[s]));
            const int w = symbol(ways);
            if (w < 0 || w >= 30) return false;
            const std::size_t back = far_[w] + static_cast<std::size_t>(bits(far_more[w]));
            if (bad_ || back > out.size() || out.size() + n > size_) return false;
            for (std::size_t i = 0; i < n; ++i) out.push_back(out[out.size() - back]);
        }
    }
    bool fixed()
    {
        std::uint8_t l[288];
        for (int i = 0; i < 288; ++i) l[i] = i < 144 ? 8 : i < 256 ? 9 : i < 280 ? 7 : 8;
        Codes letters, ways;
        make(letters, l, 288);
        std::memset(l, 5, 30);
        make(ways, l, 30);
        return codes(letters, ways);
    }
    bool dynamic()
    {
        static constexpr std::uint8_t order[] = {16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15};
        const int a = bits(5) + 257, b = bits(5) + 1, c = bits(4) + 4;
        if (bad_ || a > 286 || b > 30) return false;
        std::uint8_t l[320]{};
        for (int i = 0; i < c; ++i) l[order[i]] = static_cast<std::uint8_t>(bits(3));
        Codes letters, ways;
        if (!make(letters, l, 19)) return false;
        std::memset(l, 0, sizeof l);
        for (int i = 0; i < a + b;) {
            const int s = symbol(letters);
            if (s < 0) return false;
            if (s < 16) { l[i++] = static_cast<std::uint8_t>(s); continue; }
            if (s == 16 && i == 0) return false;
            const std::uint8_t same = s == 16 ? l[i - 1] : 0;
            int n = s == 16 ? 3 + bits(2) : s == 17 ? 3 + bits(3) : 11 + bits(7);
            if (bad_ || i + n > a + b) return false;
            while (n--) l[i++] = same;
        }
        if (!l[256]) return false;
        std::uint8_t w[30]{};
        std::memcpy(w, l + a, static_cast<std::size_t>(b));
        return make(letters, l, a) && make(ways, w, b) && codes(letters, ways);
    }
};

// ---- what a release says ----------------------------------------------------------------------------------------------------

struct News { // update.txt: a word and what belongs to it in each line; "en" and "de" may come several times
    std::string version, zip, sha, en, de;
    std::uint64_t size = 0, list = 0; // of the zip, and where its list of files begins; sha is that of everything from there on
};
bool plain(std::string_view s, std::string_view also) // only what can't do any harm in a link or a path
{
    return !s.empty() && s.size() < 200 && std::all_of(s.begin(), s.end(), [&](char c) { return (c >= '0' && c <= '9') || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || also.find(c) != also.npos; });
}
bool newer(const std::string& a, const std::string& b) // "1.10.0" is newer than "1.9.2"
{
    const char *p = a.c_str(), *q = b.c_str();
    for (int i = 0; i < 4; ++i) {
        char *pe = nullptr, *qe = nullptr;
        const auto x = std::strtoul(p, &pe, 10), y = std::strtoul(q, &qe, 10);
        if (x != y) return x > y;
        p = *pe == '.' ? pe + 1 : pe;
        q = *qe == '.' ? qe + 1 : qe;
    }
    return false;
}
bool read_news(const Bytes& b, News& n)
{
    std::string all(b.begin(), b.end());
    for (std::size_t at = 0; at < all.size();) {
        const std::size_t end = std::min(all.find('\n', at), all.size());
        std::string line = all.substr(at, end - at);
        at = end + 1;
        while (!line.empty() && (line.back() == '\r' || line.back() == ' ')) line.pop_back();
        const std::size_t gap = line.find(' ');
        if (gap == line.npos) continue;
        const std::string key = line.substr(0, gap), value = line.substr(gap + 1);
        if (key == "version") n.version = value;
        else if (key == "zip") n.zip = value;
        else if (key == "sha256") n.sha = value;
        else if (key == "size") n.size = std::strtoull(value.c_str(), nullptr, 10);
        else if (key == "list") n.list = std::strtoull(value.c_str(), nullptr, 10);
        else if (key == "en" || key == "de") { std::string& to = key == "en" ? n.en : n.de; if (!to.empty()) to += '\n'; to += value; }
    }
    return plain(n.version, ".") && plain(n.zip, "._-") && n.sha.size() == 64 && n.size && n.list < n.size && n.size - n.list < 8'000'000;
}
struct File { std::string name; std::uint32_t crc = 0; std::uint64_t packed = 0, size = 0, at = 0; int how = 0; };
std::uint32_t u32(const Bytes& b, std::size_t i) { return b[i] | b[i + 1] << 8 | b[i + 2] << 16 | static_cast<std::uint32_t>(b[i + 3]) << 24; }
std::uint32_t u16(const Bytes& b, std::size_t i) { return b[i] | static_cast<std::uint32_t>(b[i + 1]) << 8; }
bool may_go_there(const std::string& n)
{
    if (!plain(n, "._-/") || n.find("..") != n.npos || n.find("//") != n.npos || n.front() == '/') return false;
    const auto ends = [&](std::string_view e) { return n.size() > e.size() && n.compare(n.size() - e.size(), e.size(), e) == 0; };
    if (n.rfind("plugins/", 0) == 0) return ends(".asi") && n.find('/', 8) == n.npos;
    return n.rfind("scripts/", 0) == 0 && (ends(".luau") || ends(".png") || ends(".jpg") || ends(".opus"));
}
bool read_list(const Bytes& b, std::uint64_t begins, std::vector<File>& files) // the zip's own list, in the order in which the files lie in it
{
    std::size_t i = 0;
    while (i + 46 <= b.size() && u32(b, i) == 0x02014B50) {
        File f;
        const std::size_t name = u16(b, i + 28), rest = u16(b, i + 30) + u16(b, i + 32);
        if (i + 46 + name + rest > b.size()) return false;
        f.how = static_cast<int>(u16(b, i + 10)); f.crc = u32(b, i + 16); f.packed = u32(b, i + 20); f.size = u32(b, i + 24); f.at = u32(b, i + 42);
        f.name.assign(reinterpret_cast<const char*>(b.data()) + i + 46, name);
        if (f.at + 30 + f.packed > begins || f.size > 64'000'000 || (f.how != 0 && f.how != 8)) return false;
        if (may_go_there(f.name)) files.push_back(f);
        i += 46 + name + rest;
    }
    std::sort(files.begin(), files.end(), [](const File& x, const File& y) { return x.at < y.at; });
    return !files.empty() && i + 4 <= b.size() && u32(b, i) == 0x06054B50;
}

// ---- files ------------------------------------------------------------------------------------------------------------------

fs::path g_root; // the folder with "scripts" and "plugins"
fs::path box() { return g_root / L"immersive-camping-update"; }
constexpr const char* kMain = "scripts/immersive_camping.luau";

bool same_as(const fs::path& p, const File& f)
{
    std::error_code e;
    if (fs::file_size(p, e) != f.size || e) return false;
    std::ifstream in(p, std::ios::binary);
    std::vector<char> part(1 << 16);
    std::uint32_t c = 0;
    while (in) { in.read(part.data(), static_cast<std::streamsize>(part.size())); c = crc32(reinterpret_cast<const std::uint8_t*>(part.data()), static_cast<std::size_t>(in.gcount()), c); }
    return c == f.crc;
}
bool write(const fs::path& p, const void* data, std::size_t n)
{
    std::error_code e;
    fs::create_directories(p.parent_path(), e);
    std::ofstream out(p, std::ios::binary | std::ios::trunc);
    out.write(static_cast<const char*>(data), static_cast<std::streamsize>(n));
    out.close();
    return !out.fail();
}
bool move(const fs::path& from, const fs::path& to)
{
    std::error_code e;
    fs::create_directories(to.parent_path(), e);
    return MoveFileExW(from.c_str(), to.c_str(), MOVEFILE_REPLACE_EXISTING) != 0;
}
// Everything below "new" + part takes its place, what was there goes to "old". All of it or nothing.
bool exchange(const wchar_t* part)
{
    const fs::path fresh = box() / L"new", old = box() / L"old";
    std::error_code e;
    std::vector<fs::path> names;
    for (fs::recursive_directory_iterator it(fresh / part, e), end; !e && it != end; it.increment(e)) if (it->is_regular_file(e)) names.push_back(fs::relative(it->path(), fresh, e));
    if (e) return names.empty() && !fs::exists(fresh / part);
    std::vector<std::pair<fs::path, bool>> done;
    for (const auto& n : names) {
        const bool was = fs::exists(g_root / n, e);
        if (was && !move(g_root / n, old / n)) break;
        if (!move(fresh / n, g_root / n)) { if (was) move(old / n, g_root / n); break; }
        done.emplace_back(n, was);
    }
    if (done.size() == names.size()) return true;
    for (auto it = done.rbegin(); it != done.rend(); ++it) {
        move(g_root / it->first, fresh / it->first);
        if (it->second) move(old / it->first, g_root / it->first);
    }
    return false;
}
// At the start of the game. 1: a new version is in place now; 0: there was none; -1: it did not work this time.
int put_in_place()
{
    std::error_code e;
    const fs::path fresh = box() / L"new";
    if (!fs::exists(fresh / L"ready", e)) return 0;
    if (!exchange(L"scripts")) return -1;
    std::ifstream gone(fresh / L"gone"); // files of the old version that the new one no longer has
    for (std::string n; std::getline(gone, n);) if (may_go_there(n)) move(g_root / fs::path(n), box() / L"old" / fs::path(n));
    gone.close();
    fs::remove_all(fresh, e);
    return 1;
}

// ---- the work, in a thread of its own ---------------------------------------------------------------------------------------

enum class State { quiet, looking, current, offered, loading, ready, failed };
std::mutex g_lock; // for the two below
News g_news;
const char* g_why = "";
std::atomic<State> g_state{State::quiet};
std::atomic<int> g_share{0};
HANDLE g_thread = nullptr;
std::string g_have;

void look()
{
    Bytes b;
    News n;
    if (!fetch(UPDATE_FROM L"latest/download/update.txt", 0, 0, 16'000, b) || !read_news(b, n)) { g_state = State::quiet; return; } // no net, no word about it
    const bool is = newer(n.version, g_have);
    { const std::lock_guard l(g_lock); g_news = n; }
    g_state = is ? State::offered : State::current;
}
const char* load() // nullptr: done; else what went wrong: "net", "file" (not what it should be) or "disk"
{
    News n;
    { const std::lock_guard l(g_lock); n = g_news; }
    std::error_code e;
    const fs::path fresh = box() / L"new", old = box() / L"old";
    fs::remove_all(fresh, e);
    fs::remove_all(old, e);
    const std::wstring url = UPDATE_FROM L"download/v" + std::wstring(n.version.begin(), n.version.end()) + L"/" + std::wstring(n.zip.begin(), n.zip.end());
    Bytes b;
    std::vector<File> all, want;
    if (!fetch(url, n.list, n.size - n.list, 8'000'000, b)) return "net";
    if (sha256(b) != n.sha || !read_list(b, n.list, all)) return "file";
    if (std::none_of(all.begin(), all.end(), [](const File& f) { return f.name == kMain; })) return "file";
    std::uint64_t sum = 1, came = 0;
    for (const auto& f : all) { if (g_stop) return "net"; if (!same_as(g_root / fs::path(f.name), f)) { want.push_back(f); sum += f.packed; } }
    // files that lie together in the zip come together, as long as not too much between them is loaded for nothing
    for (std::size_t i = 0; i < want.size();) {
        std::size_t k = i + 1;
        const auto end = [&](std::size_t x) { return std::min(want[x].at + 30 + want[x].name.size() + want[x].packed, n.list); };
        while (k < want.size() && want[k].at - end(k - 1) < 200'000 && end(k) - want[i].at < 8'000'000) ++k;
        const std::uint64_t from = want[i].at;
        bool ok = false;
        for (int turn = 0; turn < 3 && !ok && !g_stop; ++turn) {
            std::uint64_t part = 0;
            ok = fetch(url, from, end(k - 1) - from, 80'000'000, b, [&](std::size_t x) { part += x; g_share = static_cast<int>(std::min<std::uint64_t>(99, (came + part) * 100 / sum)); });
        }
        if (!ok) return "net";
        for (; i < k; ++i) {
            const File& f = want[i];
            const std::size_t at = static_cast<std::size_t>(f.at - from);
            if (at + 30 > b.size() || u32(b, at) != 0x04034B50 || u16(b, at + 26) != f.name.size() || u16(b, at + 28) != 0) return "file";
            const std::size_t data = at + 30 + f.name.size();
            if (data + f.packed > b.size()) return "file";
            Bytes out;
            if (f.how == 0) out.assign(b.begin() + static_cast<std::ptrdiff_t>(data), b.begin() + static_cast<std::ptrdiff_t>(data + f.packed));
            else { Inflate u(b.data() + data, static_cast<std::size_t>(f.packed), static_cast<std::size_t>(f.size)); if (!u.run()) return "file"; out = std::move(u.out); }
            if (out.size() != f.size || crc32(out.data(), out.size()) != f.crc) return "file";
            if (!write(fresh / fs::path(f.name), out.data(), out.size())) return "disk";
            came += f.packed;
        }
    }
    std::string gone;
    for (const char* d : {"scripts/lib", "scripts/camp_life_voices"}) {
        for (fs::directory_iterator it(g_root / fs::path(d), e), last; !e && it != last; it.increment(e)) {
            const std::string name = d + std::string("/") + it->path().filename().string();
            if (it->path().filename().wstring().rfind(L"camp_life", 0) != 0 && std::strcmp(d, "scripts/lib") == 0) continue; // another mod's
            if (may_go_there(name) && std::none_of(all.begin(), all.end(), [&](const File& f) { return f.name == name; })) gone += name + "\n";
        }
    }
    if (!write(fresh / L"gone", gone.data(), gone.size())) return "disk";
    // The plugins now: they are in memory, so only their files change places, and at the next start they are there before the scripts.
    if (!exchange(L"plugins")) return "disk";
    if (!write(fresh / L"ready", n.version.data(), n.version.size())) return "disk";
    return nullptr;
}
DWORD WINAPI work(void* what)
{
    if (!what) { look(); return 0; }
    const char* why = "disk";
    try { why = load(); } catch (...) {}
    if (why) { std::error_code e; fs::remove_all(box() / L"new", e); const std::lock_guard l(g_lock); g_why = why; }
    g_state = why ? State::failed : State::ready;
    return 0;
}
void begin(State s, bool loading)
{
    if (g_thread) { if (WaitForSingleObject(g_thread, 0) != WAIT_OBJECT_0) return; CloseHandle(g_thread); }
    const State was = g_state;
    g_state = s;
    g_share = 0;
    g_thread = CreateThread(nullptr, 0, &work, loading ? &g_share : nullptr, 0, nullptr);
    if (!g_thread) g_state = was;
}
void quoted(std::string& to, std::string_view s)
{
    to += '"';
    for (const char c : s) {
        if (c == '"' || c == '\\') { to += '\\'; to += c; }
        else if (c == '\n') to += "\\n";
        else if (static_cast<unsigned char>(c) >= 32) to += c;
    }
    to += '"';
}
// q: "look 1.0.1" (that is the version here), "load" or "say"; the answer is how far it is.
std::string answer(std::string_view q)
{
    State s = g_state;
    if (q.rfind("look ", 0) == 0 && plain(q.substr(5), ".") && (s == State::quiet || s == State::current)) { g_have = q.substr(5); begin(State::looking, false); }
    else if (q == "load" && (s == State::offered || s == State::failed)) begin(State::loading, true);
    s = g_state;
    static constexpr const char* names[] = {"quiet", "looking", "current", "offered", "loading", "ready", "failed"};
    const std::lock_guard l(g_lock);
    std::string a = "{\"state\":";
    quoted(a, names[static_cast<int>(s)]);
    a += ",\"share\":" + std::to_string(g_share.load());
    if (s >= State::offered) {
        a += ",\"version\":"; quoted(a, g_news.version);
        a += ",\"en\":"; quoted(a, g_news.en);
        a += ",\"de\":"; quoted(a, g_news.de);
        a += ",\"why\":"; quoted(a, g_why);
    }
    return a + "}";
}
void stop()
{
    g_stop = true;
    if (g_thread) { WaitForSingleObject(g_thread, 3000); CloseHandle(g_thread); g_thread = nullptr; }
}
} // namespace

#ifndef UPDATE_TEST
namespace {
vise::Host g_host(nullptr);
void VISE_CALL on_ask(void*, vise_str_view_t, vise_str_view_t payload)
{
    const std::string_view p(payload.data, static_cast<std::size_t>(payload.len));
    const auto from = p.find("\"q\":\"");
    if (from == p.npos) return;
    const std::string_view q = p.substr(from + 5);
    (void)g_host.emit_event("camp_life:update_says", answer(q.substr(0, q.find('"'))));
}
bool find_root()
{
    HMODULE me = nullptr;
    wchar_t path[1024]{};
    if (!GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, reinterpret_cast<const wchar_t*>(&find_root), &me)) return false;
    const DWORD n = GetModuleFileNameW(me, path, static_cast<DWORD>(std::size(path)));
    if (!n || n >= std::size(path)) return false;
    g_root = fs::path(path).parent_path().parent_path();
    std::error_code e;
    return fs::exists(g_root / kMain, e) && fs::exists(g_root / L"plugins", e);
}
} // namespace
VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host api(host);
    if (const auto st = api.check(); st != VISE_OK) return st;
    if (const auto st = vise::fill_info(info, "immersive-camping-update", "1.0.0", "Immersive Camping"); st != VISE_OK) return st;
    g_host = api;
    if (!find_root()) { api.log(VISE_LOG_INFO, "[camping-update] not beside the mod's scripts, so no updates"); return VISE_OK; }
    // Only once in a run of the game: VISE can load a plugin anew in the middle of it, and then the scripts are running.
    if (!GetEnvironmentVariableW(L"IMMERSIVE_CAMPING_UPDATE", nullptr, 0)) {
        SetEnvironmentVariableW(L"IMMERSIVE_CAMPING_UPDATE", L"1");
        const int r = put_in_place();
        if (r) api.log(VISE_LOG_INFO, r > 0 ? "[camping-update] the new version is in place" : "[camping-update] the new version could not be put in place, next time then");
    }
    vise_handle_t ask{};
    return api.subscribe_event("camp_life:update", &on_ask, nullptr, &ask);
}
VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1*) { stop(); }
#endif
