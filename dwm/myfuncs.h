/* myfuncs.h - extra dwm functions, included from config.h */

/* Alt+Shift+N: move the window to tag N AND go there with it */
static void
tagview(const Arg *arg)
{
	tag(arg);
	view(arg);
}

/* Ctrl+Shift+F5: load new colours from wallust without restarting dwm,
 * so every window keeps its place, size and floating state.            */
static void
reloadcolors(const Arg *arg)
{
	char path[512], c[5][16];
	const char *norm[3], *sel[3];
	FILE *f;
	Monitor *m;
	Client *cl;
	int i;

	snprintf(path, sizeof path, "%s/.cache/wallust/dwm-colors.txt", getenv("HOME"));
	if (!(f = fopen(path, "r")))
		return;
	for (i = 0; i < 5; i++) {
		/* each line must be a colour like #1a2b3c, otherwise do nothing */
		if (fscanf(f, "%15s", c[i]) != 1 || c[i][0] != '#' || strlen(c[i]) != 7) {
			fclose(f);
			return;
		}
	}
	fclose(f);

	/* file order: bar bg, unfocused border, bar text, selected text, accent */
	norm[0] = c[2]; norm[1] = c[0]; norm[2] = c[1];   /* fg, bg, border */
	sel[0]  = c[3]; sel[1]  = c[4]; sel[2]  = c[4];

	free(scheme[SchemeNorm]);
	free(scheme[SchemeSel]);
	scheme[SchemeNorm] = drw_scm_create(drw, norm, 3);
	scheme[SchemeSel]  = drw_scm_create(drw, sel, 3);

	/* repaint every window border and the bar */
	for (m = mons; m; m = m->next)
		for (cl = m->clients; cl; cl = cl->next)
			XSetWindowBorder(dpy, cl->win,
				scheme[cl == selmon->sel ? SchemeSel : SchemeNorm][ColBorder].pixel);
	drawbars();
}

/* Click on the bar's status text: open the popup for the part under
 * the mouse, at a fixed spot right under that part (via barpopup).
 * Parts are separated by "|" (see ~/.local/bin/statusbar) and are
 * recognised by their icon.                                            */
static void
clickstatus(const Arg *arg)
{
	char buf[256], part[256];
	static char cmd[512];
	static const char *argv[] = { "/bin/sh", "-c", cmd, NULL };
	const char *p, *name = NULL;
	int x, y, di, textx, offset, i, start = 0, found = 0;
	int left = 0, right = 0, n = strlen(stext);
	unsigned int dui;
	Window dw;
	Arg a;

	if (!XQueryPointer(dpy, root, &dw, &dw, &x, &y, &di, &di, &dui))
		return;
	/* the status text ends 2px before the bar's right edge (see drawbar) */
	textx = selmon->wx + selmon->ww - 2 - (int)drw_fontset_getwidth(drw, stext);
	offset = x - textx;
	if (offset < 0)
		return;

	/* walk the parts between '|' marks; remember where the clicked one
	 * starts and ends, so its popup always opens at the same spot       */
	for (i = 0; i <= n && !found; i++) {
		if (stext[i] != '|' && stext[i] != '\0')
			continue;
		memcpy(buf, stext, i);
		buf[i] = '\0';
		right = i > 0 ? (int)drw_fontset_getwidth(drw, buf) : 0;
		if (i > 0 && offset <= right) {
			memcpy(part, stext + start, i - start);
			part[i - start] = '\0';
			memcpy(buf, stext, start);
			buf[start] = '\0';
			left = start > 0 ? (int)drw_fontset_getwidth(drw, buf) : 0;
			found = 1;
		}
		start = i + 1;
	}
	if (!found)
		return;
	for (p = part; *p == ' '; p++)
		;

#define STARTS(s) (!strncmp(p, (s), strlen(s)))
	if (STARTS("󰂚") || STARTS("󰂛"))
		name = "notifpanel";
	else if (STARTS("󰖩") || STARTS("󰖪") || STARTS("󰈀"))
		name = "wifimenu";
	else if (STARTS("󰕾") || STARTS("󰝟") || STARTS("󰃠") || STARTS("󰁹"))
		name = "quicksettings";
	else if (STARTS("󰃭"))
		name = "calpopup";
	else if (STARTS("󰐥"))
		name = "powermenu";
	else if (STARTS("󰂯") || STARTS("󰂲"))
		name = "btmenu";
	else if (STARTS("󰎆") || STARTS("󰏤"))
		name = "mediapopup";
#undef STARTS
	if (!name)
		return;
	snprintf(cmd, sizeof cmd, "\"$HOME/.local/bin/barpopup\" %s %d %d %d %d",
	         name, textx + left, textx + right, selmon->by + bh,
	         selmon->wx + selmon->ww);
	a.v = argv;
	spawn(&a);
}
