/*
 * 企业微信通过 FlashWindowEx 提示新消息，Wine 会把它转换成
 * _NET_WM_STATE_DEMANDS_ATTENTION 的 X11 ClientMessage。KWin 只在状态变化时发出
 * demandsAttentionChanged，未读状态持续期间会漏掉后续消息，所以这里直接监听
 * ClientMessage，并把企业微信主窗口的事件转发为桌面通知。
 * 背景：https://github.com/pujx233/wecom-linux/issues/14
 */
#define _POSIX_C_SOURCE 200809L

#include <X11/Xatom.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <signal.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>
#include <strings.h>
#include <sys/types.h>
#include <unistd.h>

#ifndef NOTIFY_SEND
#error "NOTIFY_SEND must be defined at build time"
#endif

static int ignore_x_error(Display *display, XErrorEvent *event)
{
    (void)display;
    (void)event;
    return 0;
}

static bool get_utf8_property(Display *display, Window window, Atom property, Atom requested_type,
                              char *buffer, size_t size)
{
    Atom actual_type;
    int actual_format;
    unsigned long item_count;
    unsigned long bytes_after;
    unsigned char *data = NULL;

    if (XGetWindowProperty(display, window, property, 0, 64, False, requested_type,
                           &actual_type, &actual_format, &item_count, &bytes_after,
                           &data) != Success) {
        return false;
    }

    bool valid = data && actual_type == requested_type && actual_format == 8 &&
                 bytes_after == 0 && item_count < size;
    if (valid) {
        memcpy(buffer, data, item_count);
        buffer[item_count] = '\0';
    }
    if (data) {
        XFree(data);
    }
    return valid;
}

static bool is_wecom_main_window(Display *display, Window window, Atom net_wm_name, Atom utf8_string)
{
    XClassHint class_hint = {0};
    if (!XGetClassHint(display, window, &class_hint)) {
        return false;
    }

    bool is_wecom = (class_hint.res_class && strcasecmp(class_hint.res_class, "wxwork.exe") == 0) ||
                    (class_hint.res_name && strcasecmp(class_hint.res_name, "wxwork.exe") == 0);
    if (class_hint.res_class) {
        XFree(class_hint.res_class);
    }
    if (class_hint.res_name) {
        XFree(class_hint.res_name);
    }
    if (!is_wecom) {
        return false;
    }

    char title[128] = {0};
    if (!get_utf8_property(display, window, net_wm_name, utf8_string, title, sizeof(title))) {
        char *legacy_title = NULL;
        if (XFetchName(display, window, &legacy_title) && legacy_title) {
            snprintf(title, sizeof(title), "%s", legacy_title);
            XFree(legacy_title);
        }
    }

    return strcmp(title, "企业微信") == 0 || strcmp(title, "WeCom") == 0;
}

static Window active_window(Display *display, Window root, Atom active_window_atom)
{
    if (active_window_atom == None) {
        return None;
    }

    Atom actual_type;
    int actual_format;
    unsigned long item_count;
    unsigned long bytes_after;
    unsigned char *data = NULL;
    Window active = None;

    if (XGetWindowProperty(display, root, active_window_atom, 0, 1, False, XA_WINDOW,
                           &actual_type, &actual_format, &item_count, &bytes_after,
                           &data) == Success) {
        if (data && actual_type == XA_WINDOW && actual_format == 32 && item_count >= 1) {
            active = *(Window *)data;
        }
        if (data) {
            XFree(data);
        }
    }
    return active;
}

static void notify_new_message(void)
{
    pid_t pid = fork();
    if (pid == 0) {
        execl(NOTIFY_SEND, "notify-send",
              "-a", "企业微信",
              "-i", "com.qq.wecom.spark",
              "-h", "string:desktop-entry:com.qq.wecom.spark",
              "企业微信", "有新的未读消息",
              (char *)NULL);
        perror("wecom-notify: notify-send");
        _exit(127);
    }
    if (pid < 0) {
        perror("wecom-notify: fork");
    }
}

int main(void)
{
    signal(SIGCHLD, SIG_IGN);

    Display *display = XOpenDisplay(NULL);
    if (!display) {
        fprintf(stderr, "wecom-notify: cannot open X display\n");
        return 1;
    }
    XSetErrorHandler(ignore_x_error);

    Window root = DefaultRootWindow(display);
    Atom net_wm_state = XInternAtom(display, "_NET_WM_STATE", False);
    Atom demands_attention = XInternAtom(display, "_NET_WM_STATE_DEMANDS_ATTENTION", False);
    Atom net_wm_name = XInternAtom(display, "_NET_WM_NAME", False);
    Atom utf8_string = XInternAtom(display, "UTF8_STRING", False);
    Atom active_window_atom = XInternAtom(display, "_NET_ACTIVE_WINDOW", False);

    XSelectInput(display, root, SubstructureNotifyMask);

    for (;;) {
        XEvent event;
        XNextEvent(display, &event);
        if (event.type != ClientMessage) {
            continue;
        }

        const XClientMessageEvent *message = &event.xclient;
        if (message->message_type != net_wm_state || message->format != 32) {
            continue;
        }
        if (message->data.l[0] != 1) {
            continue;
        }
        if ((Atom)message->data.l[1] != demands_attention &&
            (Atom)message->data.l[2] != demands_attention) {
            continue;
        }

        Window window = message->window;
        if (!is_wecom_main_window(display, window, net_wm_name, utf8_string)) {
            continue;
        }
        if (window == active_window(display, root, active_window_atom)) {
            continue;
        }
        notify_new_message();
    }
}
