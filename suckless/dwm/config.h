/* See LICENSE file for copyright and license details. */
#include "../themes/current.h"
#include <X11/XF86keysym.h>

/* appearance */
static const unsigned int borderpx  = 2;        /* border pixel of windows */
static const unsigned int snap      = 32;       /* snap pixel */
static const int swallowfloating    = 0;        /* 1 means swallow floating windows by default */
static const int showbar            = 1;        /* 0 means no bar */
static const int topbar             = 1;        /* 0 means bottom bar */
static const int usealtbar      = 1;            /* use the Quickshell bar */
static const char *altbarclass  = "quickshell"; /* window class, checked in step 5 */
static const char *altbarcmd    = "pgrep -x quickshell >/dev/null || quickshell &"; /* the & is required: dwm runs this with system() and waits for it; pgrep: don't start a second one when dwm restarts */
static const char *fonts[]          = { "JetBrains Mono:size=10", "Noto Color Emoji:size=10" };
static const char dmenufont[]       = "JetBrains Mono:size=10";
static const char *colors[][3]      = {
	/*               fg        bg        border   */
	[SchemeNorm] = { C_MUTED,  C_BG,     C_BG_ALT },
	[SchemeSel]  = { C_FG,     C_BG_ALT, C_ACCENT },
};


/* tagging */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };

static const Rule rules[] = {
	/* xprop(1):
	 *	WM_CLASS(STRING) = instance, class
	 *	WM_NAME(STRING) = title
	 */
	/* class     instance  title           tags mask  isfloating  isfullscreen  isterminal  noswallow  monitor */
	{ "st-256color", NULL, NULL,           0,         0,          0,            1,           0,        -1 }, /* swallow GUI apps started from st */
	{ NULL,      NULL,     "Event Tester", 0,         0,          0,            0,           1,        -1 }, /* xev */
};

/* layout(s) */
static const float mfact     = 0.55; /* factor of master area size [0.05..0.95] */
static const int nmaster     = 1;    /* number of clients in master area */
static const int resizehints = 1;    /* 1 means respect size hints in tiled resizals */
static const int lockfullscreen = 1; /* 1 will force focus on the fullscreen window */
static const int refreshrate = 60;   /* refresh rate (per second) for client move/resize */

static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[]=",      tile },    /* first entry is default */
	{ "><>",      NULL },    /* no layout function means floating behavior */
	{ "[M]",      monocle },
};

/* key definitions */
#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                       KEY,      view,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask,           KEY,      toggleview,     {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,             KEY,      tag,            {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY,      toggletag,      {.ui = 1 << TAG} },

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

/* commands */
static char dmenumon[2] = "0"; /* keep: dwm's spawn() writes the monitor number here */
static const char *dmenucmd[] = { "dmenu_run", "-m", dmenumon, "-fn", dmenufont,
	"-nb", C_BG, "-nf", C_FG, "-sb", C_ACCENT, "-sf", C_BG, NULL };
static const char *termcmd[]  = { "st", NULL };
static const char *lockcmd[]  = { "slock", NULL };
static const char *volup[]    = { "wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SINK@", "5%+", NULL };
static const char *voldown[]  = { "wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "5%-", NULL };
static const char *volmute[]  = { "wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle", NULL };
static const char *micmute[]  = { "wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle", NULL };
static const char *brup[]     = { "brightnessctl", "set", "5%+", NULL };
static const char *brdown[]   = { "brightnessctl", "set", "5%-", NULL };

#include "movestack.c"

static const Key keys[] = {
	/* modifier                     key        function        argument */
	{ 0,                XF86XK_AudioRaiseVolume,  spawn, {.v = volup } },
	{ 0,                XF86XK_AudioLowerVolume,  spawn, {.v = voldown } },
	{ 0,                XF86XK_AudioMute,         spawn, {.v = volmute } },
	{ 0,                XF86XK_AudioMicMute,      spawn, {.v = micmute } },
	{ 0,                XF86XK_MonBrightnessUp,   spawn, {.v = brup } },
	{ 0,                XF86XK_MonBrightnessDown, spawn, {.v = brdown } },
	{ MODKEY|ShiftMask, XK_l,     spawn, {.v = lockcmd } },
	{ MODKEY|Mod1Mask,  XK_l,     spawn, {.v = lockcmd } },  /* same as Niri; Keychron M2 */
	{ MODKEY|Mod1Mask,  XK_w,     spawn, SHCMD("win11") },   /* Windows 11 VM over RDP; same as Niri */
	{ MODKEY|ShiftMask, XK_w,     spawn, SHCMD("firefox") },
	{ MODKEY|ShiftMask, XK_e,     spawn, SHCMD("pcmanfm") },
	{ 0,                XK_Print, spawn, SHCMD("maim -s | xclip -selection clipboard -t image/png") },
	{ ShiftMask,        XK_Print, spawn, SHCMD("maim ~/Pictures/$(date +%F_%H%M%S).png") },
	{ MODKEY,                       XK_p,      spawn,          {.v = dmenucmd } },
	{ MODKEY,                       XK_slash,  spawn,          SHCMD("dwm-keys") },
	{ MODKEY,                       XK_c,      spawn,          SHCMD("quickshell ipc call cc toggle") },
	{ MODKEY,                       XK_n,      spawn,          SHCMD("quickshell ipc call notifs toggle") },
	{ MODKEY|ShiftMask,             XK_n,      spawn,          SHCMD("quickshell ipc call notifs dnd") },
	{ MODKEY|ShiftMask,             XK_Return, spawn,          {.v = termcmd } },
	{ MODKEY,                       XK_b,      togglebar,      {0} },
	{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } },
	{ MODKEY,                       XK_k,      focusstack,     {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_j,      movestack,      {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_k,      movestack,      {.i = -1 } },
	{ MODKEY,                       XK_i,      incnmaster,     {.i = +1 } },
	{ MODKEY,                       XK_d,      incnmaster,     {.i = -1 } },
	{ MODKEY,                       XK_h,      setmfact,       {.f = -0.05} },
	{ MODKEY,                       XK_l,      setmfact,       {.f = +0.05} },
	{ MODKEY,                       XK_Return, zoom,           {0} },
	{ MODKEY,                       XK_Tab,    view,           {0} },
	{ MODKEY|ShiftMask,             XK_c,      killclient,     {0} },
	{ MODKEY,                       XK_t,      setlayout,      {.v = &layouts[0]} },
	{ MODKEY,                       XK_f,      setlayout,      {.v = &layouts[1]} },
	{ MODKEY,                       XK_m,      setlayout,      {.v = &layouts[2]} },
	{ MODKEY,                       XK_space,  setlayout,      {0} },
	{ MODKEY|ShiftMask,             XK_space,  togglefloating, {0} },
	{ MODKEY|ShiftMask,             XK_f,      togglefullscr,  {0} },
	{ MODKEY,                       XK_0,      view,           {.ui = ~0 } },
	{ MODKEY|ShiftMask,             XK_0,      tag,            {.ui = ~0 } },
	{ MODKEY,                       XK_comma,  focusmon,       {.i = -1 } },
	{ MODKEY,                       XK_period, focusmon,       {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_comma,  tagmon,         {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_period, tagmon,         {.i = +1 } },
	TAGKEYS(                        XK_1,                      0)
	TAGKEYS(                        XK_2,                      1)
	TAGKEYS(                        XK_3,                      2)
	TAGKEYS(                        XK_4,                      3)
	TAGKEYS(                        XK_5,                      4)
	TAGKEYS(                        XK_6,                      5)
	TAGKEYS(                        XK_7,                      6)
	TAGKEYS(                        XK_8,                      7)
	TAGKEYS(                        XK_9,                      8)
	/* ~/.xinitrc restarts dwm whenever it quits, unless $XDG_RUNTIME_DIR/dwm-stop exists */
	{ MODKEY|ControlMask,           XK_q,      quit,           {0} },  /* restart dwm, windows stay open */
	{ MODKEY|ShiftMask,             XK_q,      spawn,          SHCMD("touch $XDG_RUNTIME_DIR/dwm-stop && dwm-msg run_command quit") },  /* log out */
};

/* button definitions */
/* click can be ClkTagBar, ClkLtSymbol, ClkStatusText, ClkWinTitle, ClkClientWin, or ClkRootWin */
static const Button buttons[] = {
	/* click                event mask      button          function        argument */
	/* the Quickshell bar handles its own clicks; dwm only needs the window ones */
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },
};

static const char *ipcsockpath = "/tmp/dwm.sock";
static IPCCommand ipccommands[] = {
  IPCCOMMAND(  view,                1,      {ARG_TYPE_UINT}   ),
  IPCCOMMAND(  toggleview,          1,      {ARG_TYPE_UINT}   ),
  IPCCOMMAND(  tag,                 1,      {ARG_TYPE_UINT}   ),
  IPCCOMMAND(  toggletag,           1,      {ARG_TYPE_UINT}   ),
  IPCCOMMAND(  tagmon,              1,      {ARG_TYPE_UINT}   ),
  IPCCOMMAND(  focusmon,            1,      {ARG_TYPE_SINT}   ),
  IPCCOMMAND(  focusstack,          1,      {ARG_TYPE_SINT}   ),
  IPCCOMMAND(  zoom,                1,      {ARG_TYPE_NONE}   ),
  IPCCOMMAND(  incnmaster,          1,      {ARG_TYPE_SINT}   ),
  IPCCOMMAND(  killclient,          1,      {ARG_TYPE_SINT}   ),
  IPCCOMMAND(  togglefloating,      1,      {ARG_TYPE_NONE}   ),
  IPCCOMMAND(  setmfact,            1,      {ARG_TYPE_FLOAT}  ),
  IPCCOMMAND(  setlayoutsafe,       1,      {ARG_TYPE_PTR}    ),
  IPCCOMMAND(  quit,                1,      {ARG_TYPE_NONE}   )
};
