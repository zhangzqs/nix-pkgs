/*
 * Snipaste 的 Snipper 主窗口以 override-redirect 方式创建，KWin 不会把它当作
 * 可激活的窗口（unmanaged）。截图时 Wayland 键盘焦点仍留在原来的原生窗口，
 * KWin 的 XWayland eavesdropping 会把带修饰键的按键同时发送给 XWayland，
 * 因此按 Ctrl+C 会同时终止终端里的前台进程。
 *
 * 该 preload 去掉 Snipaste 进程中第一个 override-redirect 窗口（即 Snipper 主窗口）
 * 的 override-redirect 标志，使其成为 KWin 管理的普通窗口。后续对该窗口的属性
 * 修改也会同步去掉该标志；工具栏等其它 override-redirect 浮层窗口保持不变。
 *
 * 需要配合桌面环境中强制 Snipper 全屏的 KWin 窗口规则使用，
 * 否则被 KWin 管理的 Snipper 会被限制在工作区大小（而非整个屏幕）。
 */
#define _GNU_SOURCE
#include <dlfcn.h>
#include <limits.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>

typedef struct xcb_connection_t xcb_connection_t;
typedef uint32_t xcb_window_t;
typedef struct xcb_void_cookie_t {
    unsigned int sequence;
} xcb_void_cookie_t;

typedef xcb_void_cookie_t (*create_window_fn)(xcb_connection_t *, uint8_t, xcb_window_t, xcb_window_t,
                                              int16_t, int16_t, uint16_t, uint16_t, uint16_t, uint16_t,
                                              uint32_t, uint32_t, const void *);
typedef xcb_void_cookie_t (*change_attributes_fn)(xcb_connection_t *, xcb_window_t, uint32_t, const void *);

#define XCB_CW_OVERRIDE_REDIRECT (1u << 9)

static int is_snipaste_process(void)
{
    static int cached = -1;
    if (cached >= 0) {
        return cached;
    }
    char exe[PATH_MAX];
    ssize_t n = readlink("/proc/self/exe", exe, sizeof(exe) - 1);
    cached = 0;
    if (n > 0) {
        exe[n] = '\0';
        const char *base = strrchr(exe, '/');
        base = base ? base + 1 : exe;
        cached = strcmp(base, "Snipaste") == 0;
    }
    return cached;
}

static xcb_window_t snipper_window;

static uint32_t strip_override_redirect(uint32_t mask, const uint32_t *values, uint32_t *stripped)
{
    int n = 0;
    for (int bit = 0; bit < 15; bit++) {
        if (mask & (1u << bit)) {
            uint32_t value = *values++;
            if (bit != 9) {
                stripped[n++] = value;
            }
        }
    }
    return mask & ~XCB_CW_OVERRIDE_REDIRECT;
}

static int should_strip_create(uint32_t value_mask, xcb_window_t wid)
{
    if (!is_snipaste_process() || snipper_window) {
        return 0;
    }
    if (!(value_mask & XCB_CW_OVERRIDE_REDIRECT)) {
        return 0;
    }
    snipper_window = wid;
    return 1;
}

static int should_strip_change(xcb_window_t wid, uint32_t value_mask)
{
    return wid == snipper_window && (value_mask & XCB_CW_OVERRIDE_REDIRECT);
}

xcb_void_cookie_t xcb_create_window(xcb_connection_t *c, uint8_t depth, xcb_window_t wid, xcb_window_t parent,
                                    int16_t x, int16_t y, uint16_t width, uint16_t height, uint16_t border_width,
                                    uint16_t class_, uint32_t visual, uint32_t value_mask, const void *value_list)
{
    static create_window_fn real;
    if (!real) {
        real = (create_window_fn)dlsym(RTLD_NEXT, "xcb_create_window");
    }
    if (should_strip_create(value_mask, wid)) {
        uint32_t values[16];
        uint32_t mask = strip_override_redirect(value_mask, value_list, values);
        return real(c, depth, wid, parent, x, y, width, height, border_width, class_, visual, mask, values);
    }
    return real(c, depth, wid, parent, x, y, width, height, border_width, class_, visual, value_mask, value_list);
}

xcb_void_cookie_t xcb_create_window_checked(xcb_connection_t *c, uint8_t depth, xcb_window_t wid,
                                            xcb_window_t parent, int16_t x, int16_t y, uint16_t width,
                                            uint16_t height, uint16_t border_width, uint16_t class_,
                                            uint32_t visual, uint32_t value_mask, const void *value_list)
{
    static create_window_fn real;
    if (!real) {
        real = (create_window_fn)dlsym(RTLD_NEXT, "xcb_create_window_checked");
    }
    if (should_strip_create(value_mask, wid)) {
        uint32_t values[16];
        uint32_t mask = strip_override_redirect(value_mask, value_list, values);
        return real(c, depth, wid, parent, x, y, width, height, border_width, class_, visual, mask, values);
    }
    return real(c, depth, wid, parent, x, y, width, height, border_width, class_, visual, value_mask, value_list);
}

xcb_void_cookie_t xcb_change_window_attributes(xcb_connection_t *c, xcb_window_t wid, uint32_t value_mask,
                                               const void *value_list)
{
    static change_attributes_fn real;
    if (!real) {
        real = (change_attributes_fn)dlsym(RTLD_NEXT, "xcb_change_window_attributes");
    }
    if (should_strip_change(wid, value_mask)) {
        uint32_t values[16];
        uint32_t mask = strip_override_redirect(value_mask, value_list, values);
        return real(c, wid, mask, values);
    }
    return real(c, wid, value_mask, value_list);
}

xcb_void_cookie_t xcb_change_window_attributes_checked(xcb_connection_t *c, xcb_window_t wid, uint32_t value_mask,
                                                       const void *value_list)
{
    static change_attributes_fn real;
    if (!real) {
        real = (change_attributes_fn)dlsym(RTLD_NEXT, "xcb_change_window_attributes_checked");
    }
    if (should_strip_change(wid, value_mask)) {
        uint32_t values[16];
        uint32_t mask = strip_override_redirect(value_mask, value_list, values);
        return real(c, wid, mask, values);
    }
    return real(c, wid, value_mask, value_list);
}
