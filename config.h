/* See LICENSE file for copyright and license details. */
/* Default settings; can be overriden by command line. */
#include "../themes/current.h"
static int topbar = 1;                      /* -b  option; if 0, dmenu appears at bottom     */
static int fuzzy  = 1;                      /* -F  option; if 0, dmenu doesn't use fuzzy matching */
static int centered = 0;                    /* -c option; centers dmenu on screen */
static int min_width = 500;                 /* minimum width when centered */
static const float menu_height_ratio = 4.0f; /* vertical position when centered */
/* -fn option overrides fonts[0]; default X11 font or font set */
static const char *fonts[] = { "JetBrains Mono:size=10" };
static const char *prompt      = NULL;      /* -p  option; prompt to the left of input field */
static const char *colors[SchemeLast][2] = {
	/*               fg     bg       */
	[SchemeNorm] = { C_FG,  C_BG     },
	[SchemeSel]  = { C_BG,  C_ACCENT },
	[SchemeOut]  = { C_BG,  C_6      },
};
/* -l option; if nonzero, dmenu uses vertical list with given number of lines */
static unsigned int lines      = 0;

/*
 * Characters not considered part of a word while deleting words
 * for example: " /?\"&[]"
 */
static const char worddelimiters[] = " ";
