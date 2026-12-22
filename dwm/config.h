/* ~/.local/src/dwm/config.h - my dwm config (based on dwm's config.def.h) */
#include <X11/XF86keysym.h>   /* media keys: volume, brightness */

/* ---- appearance ---------------------------------------------------- */
static const unsigned int borderpx  = 3;   /* window border width */
static const unsigned int gappx     = 10;  /* gap between windows and screen edges */
static const unsigned int snap      = 32;  /* snap distance for floating windows */
static const int showbar            = 1;   /* show the bar */
static const int topbar             = 1;   /* bar at the top */
static const char *fonts[]          = { "JetBrainsMono Nerd Font:size=11", "Noto Color Emoji:size=11" };
static const char dmenufont[]       = "JetBrainsMono Nerd Font:size=11";

/* Colours come from the wallpaper (wallust writes colors-dwm.h) */
#include "colors-dwm.h"
static const char *colors[][3]      = {
	/*               fg         bg         border   */
	[SchemeNorm] = { col_gray3, col_gray1, col_gray2 },
	[SchemeSel]  = { col_gray4, col_cyan,  col_cyan  },
};

/* ---- tags (workspaces) --------------------------------------------- */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };

/* ---- automatic window placement ------------------------------------ */
/* Find an app's class: run `xprop | grep WM_CLASS` and click its window.
 * tags mask: 1 << 0 = tag 1, 1 << 1 = tag 2, ... 0 = current tag.        */
static const Rule rules[] = {
	/* class                  instance  title                 tags mask  isfloating  monitor */
	{ "firefox",              NULL,     NULL,                 0     ,    0,          -1 }, /* Firefox opens on tag 2 */
	{ "Gimp",                 NULL,     NULL,                 0,         1,          -1 },
	{ "Yad",                  NULL,     NULL,                 0,         1,          -1 }, /* volume slider */
	{ "Pavucontrol",          NULL,     NULL,                 0,         1,          -1 }, /* sound settings */
	{ "Nm-connection-editor", NULL,     NULL,                 0,         1,          -1 }, /* network settings */
	{ "feh",                  NULL,     NULL,                 0,         1,          -1 }, /* image viewer */
	{ NULL,                   NULL,     "Picture-in-Picture", 0,         1,          -1 }, /* video popout */
};

/* ---- layouts ------------------------------------------------------- */
static const float mfact     = 0.55; /* master area size */
static const int nmaster     = 1;    /* windows in master area */
static const int resizehints = 0;    /* 0 = no gaps around terminals */
static const int lockfullscreen = 1; /* keep focus on fullscreen windows */
static const int refreshrate = 120;  /* move/resize refresh rate */

static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "[]=",      tile },    /* tiled (default) */
	{ "><>",      NULL },    /* floating */
	{ "[M]",      monocle }, /* one window fullscreen */
};

/* ---- my window functions ------------------------------------------- */
/* Win+V: pop the window out (float, centered, 60% of the screen).
 * Press again to put it back into the tiles.                            */
static void
popout(const Arg *arg)
{
	Client *c = selmon->sel;
	int w, h;

	if (!c || c->isfullscreen)
		return;
	togglefloating(NULL);
	if (c->isfloating) {
		w = selmon->ww * 0.6;
		h = selmon->wh * 0.6;
		resize(c, selmon->wx + (selmon->ww - w) / 2,
		          selmon->wy + (selmon->wh - h) / 2, w, h, 0);
	}
}

/* Win+arrows move, Win+Shift+arrows resize a floating window.
 * A tiled window pops out first.  arg = { move x, move y, grow w, grow h } */
static void
moveresize(const Arg *arg)
{
	Client *c = selmon->sel;
	const int *d = arg->v;

	if (!c || c->isfullscreen)
		return;
	if (!c->isfloating)
		popout(NULL);
	resize(c, c->x + d[0], c->y + d[1], c->w + d[2], c->h + d[3], 1);
}

/* ---- keys ---------------------------------------------------------- */
#define MODKEY Mod4Mask   /* Windows / Super key */
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                       KEY,      view,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask,           KEY,      toggleview,     {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,             KEY,      tagview,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY,      toggletag,      {.ui = 1 << TAG} },

/* run a shell command */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

/* ---- commands ------------------------------------------------------ */
static char dmenumon[8]; /* used by dwm internally - keep */
static const char *dmenucmd[]   = { "dmenu_run", "-m", dmenumon, "-fn", dmenufont, "-nb", col_gray1, "-nf", col_gray3, "-sb", col_cyan, "-sf", col_gray4, NULL };
static const char *termcmd[]    = { "kitty", NULL };
static const char *roficmd[]    = { "rofi", "-show", "drun", NULL };
static const char *browsercmd[] = { "firefox", NULL };

#include "myfuncs.h"  /* tagview + reloadcolors */

static const Key keys[] = {
	/* F7 displays, F8 airplane, F9 Discord, F12 wallpapers, screenshots */
	{ 0,                  XF86XK_Display,      spawn, SHCMD("$HOME/.local/bin/displaymenu") },
	{ 0,                  XF86XK_RFKill,       spawn, SHCMD("$HOME/.local/bin/airplane") },
	{ 0,                  XF86XK_Messenger,    spawn, SHCMD("vesktop") },
	{ 0,                  XF86XK_Favorites,    spawn, SHCMD("$HOME/.local/bin/wallpick") },
	{ 0,                  XK_Print,            spawn, SHCMD("$HOME/.local/bin/screenshot full") },
	{ ShiftMask,          XK_Print,            spawn, SHCMD("$HOME/.local/bin/screenshot area") },
	{ ControlMask,        XK_Print,            spawn, SHCMD("$HOME/.local/bin/screenshot window") },
	{ MODKEY|ShiftMask,   XK_s,                spawn, SHCMD("$HOME/.local/bin/screenshot area") },
	/* keyboard volume / mic / brightness / player keys */
	{ 0, XF86XK_AudioRaiseVolume,    spawn, SHCMD("$HOME/.local/bin/mediakey volup") },
	{ 0, XF86XK_AudioLowerVolume,    spawn, SHCMD("$HOME/.local/bin/mediakey voldown") },
	{ 0, XF86XK_AudioMute,           spawn, SHCMD("$HOME/.local/bin/mediakey mute") },
	{ 0, XF86XK_AudioMicMute,        spawn, SHCMD("$HOME/.local/bin/mediakey micmute") },
	{ 0, XF86XK_MonBrightnessUp,     spawn, SHCMD("$HOME/.local/bin/mediakey brightup") },
	{ 0, XF86XK_MonBrightnessDown,   spawn, SHCMD("$HOME/.local/bin/mediakey brightdown") },
	{ 0, XF86XK_AudioPlay,           spawn, SHCMD("$HOME/.local/bin/mediakey play") },
	{ 0, XF86XK_AudioPause,          spawn, SHCMD("$HOME/.local/bin/mediakey play") },
	{ 0, XF86XK_AudioNext,           spawn, SHCMD("$HOME/.local/bin/mediakey next") },
	{ 0, XF86XK_AudioPrev,           spawn, SHCMD("$HOME/.local/bin/mediakey prev") },
	{ MODKEY,                       XK_l,      spawn,          SHCMD("$HOME/.local/bin/lock") }, /* lock */
	{ MODKEY,                       XK_Tab,    spawn,          SHCMD("rofi -show window -kb-cancel 'Escape,Alt+Escape' -kb-accept-entry '!Alt-Tab,!Alt+Alt_L,Return' -kb-row-down 'Alt+Tab,Down' -kb-row-up 'Alt+ISO_Left_Tab,Up'") }, /* Alt+Tab: switch windows */
	{ MODKEY,                       XK_k,      spawn,          SHCMD("$HOME/.local/bin/displaymenu") }, /* display modes */
	{ MODKEY,                       XK_x,      spawn,          SHCMD("$HOME/.local/bin/powermenu") },   /* power menu */
	{ MODKEY,                       XK_e,      spawn,          SHCMD("kitty -e yazi") },   /* file manager (terminal) */
	{ MODKEY|ShiftMask,             XK_e,      spawn,          SHCMD("thunar") },          /* file manager (graphical) */
	{ MODKEY,                       XK_o,      spawn,          SHCMD("$HOME/.local/bin/transmenu") }, /* opacity menu */
	{ ControlMask|ShiftMask,        XK_F5,     reloadcolors,   {0} }, /* live colour reload (used by setwall) */
	/* modifier                     key        function        argument */
	/* apps */
	{ MODKEY,                       XK_Return, spawn,          {.v = termcmd } },    /* terminal */
	{ MODKEY,                       XK_p,      spawn,          {.v = roficmd } },    /* app menu */
	{ MODKEY|ShiftMask,             XK_p,      spawn,          {.v = dmenucmd } },   /* old dmenu */
	{ MODKEY|ShiftMask,             XK_b,      spawn,          {.v = browsercmd } }, /* firefox */
	{ MODKEY,                       XK_w,      spawn,          SHCMD("$HOME/.local/bin/wallpick") },  /* wallpaper picker */
	{ MODKEY|ShiftMask,             XK_w,      spawn,          SHCMD("getwall") },   /* download wallpaper */
	{ MODKEY,                       XK_n,      spawn,          SHCMD("wifimenu") },  /* Wi-Fi menu */
	{ MODKEY|ShiftMask,             XK_v,      spawn,          SHCMD("volslider") }, /* volume slider */
	/* media keys */
	{ 0,              XF86XK_AudioRaiseVolume, spawn,          SHCMD("pamixer -i 5") },
	{ 0,              XF86XK_AudioLowerVolume, spawn,          SHCMD("pamixer -d 5") },
	{ 0,              XF86XK_AudioMute,        spawn,          SHCMD("pamixer -t") },
	{ 0,              XF86XK_MonBrightnessUp,  spawn,          SHCMD("brightnessctl set 5%+") },
	{ 0,              XF86XK_MonBrightnessDown, spawn,         SHCMD("brightnessctl set 5%-") },
	/* pop out / move / resize windows */
	{ MODKEY,                       XK_v,      popout,         {0} },
	{ MODKEY,                       XK_Left,   moveresize,     {.v = (const int[]){ -40,   0,   0,   0 } } },
	{ MODKEY,                       XK_Right,  moveresize,     {.v = (const int[]){  40,   0,   0,   0 } } },
	{ MODKEY,                       XK_Up,     moveresize,     {.v = (const int[]){   0, -40,   0,   0 } } },
	{ MODKEY,                       XK_Down,   moveresize,     {.v = (const int[]){   0,  40,   0,   0 } } },
	{ MODKEY|ShiftMask,             XK_Left,   moveresize,     {.v = (const int[]){   0,   0, -40,   0 } } },
	{ MODKEY|ShiftMask,             XK_Right,  moveresize,     {.v = (const int[]){   0,   0,  40,   0 } } },
	{ MODKEY|ShiftMask,             XK_Up,     moveresize,     {.v = (const int[]){   0,   0,   0, -40 } } },
	{ MODKEY|ShiftMask,             XK_Down,   moveresize,     {.v = (const int[]){   0,   0,   0,  40 } } },
	/* windows */
	{ MODKEY,                       XK_b,      togglebar,      {0} },
	{ MODKEY,                       XK_j,      focusstack,     {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_k,      focusstack,     {.i = -1 } },
	{ MODKEY,                       XK_i,      incnmaster,     {.i = +1 } },
	{ MODKEY,                       XK_d,      incnmaster,     {.i = -1 } },
	{ MODKEY,                       XK_h,      setmfact,       {.f = -0.05} },
	{ MODKEY|ShiftMask,                       XK_l,      setmfact,       {.f = +0.05} },
	{ MODKEY|ShiftMask,             XK_Return, zoom,           {0} },
	{ MODKEY,                       XK_grave,  view,           {0} },
	{ MODKEY|ShiftMask,             XK_c,      killclient,     {0} },
	{ MODKEY,                       XK_t,      setlayout,      {.v = &layouts[0]} },
	{ MODKEY,                       XK_f,      setlayout,      {.v = &layouts[1]} },
	{ MODKEY,                       XK_m,      setlayout,      {.v = &layouts[2]} },
	{ MODKEY,                       XK_space,  setlayout,      {0} },
	{ MODKEY|ShiftMask,             XK_space,  togglefloating, {0} },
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
	{ MODKEY|ShiftMask,             XK_q,      quit,           {0} },
};

/* ---- mouse --------------------------------------------------------- */
static const Button buttons[] = {
	{ ClkStatusText,        0,              Button1,        clickstatus,    {0} }, /* click a part of the bar */
	/* click                event mask      button          function        argument */
	{ ClkLtSymbol,          0,              Button1,        setlayout,      {0} },
	{ ClkLtSymbol,          0,              Button3,        setlayout,      {.v = &layouts[2]} },
	{ ClkWinTitle,          0,              Button2,        zoom,           {0} },
	{ ClkStatusText,        0,              Button2,        spawn,          {.v = termcmd } },
	{ ClkStatusText,        0,              Button4,        spawn,          SHCMD("pamixer -i 5") }, /* scroll up */
	{ ClkStatusText,        0,              Button5,        spawn,          SHCMD("pamixer -d 5") }, /* scroll down */
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },  /* Win+drag: move */
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },  /* Win+right-drag: resize */
	{ ClkTagBar,            0,              Button1,        view,           {0} },
	{ ClkTagBar,            0,              Button3,        toggleview,     {0} },
	{ ClkTagBar,            MODKEY,         Button1,        tag,            {0} },
	{ ClkTagBar,            MODKEY,         Button3,        toggletag,      {0} },
};
