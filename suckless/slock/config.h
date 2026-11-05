#include "../themes/current.h"

/* user and group to drop privileges to */
static const char *user  = "nobody";
static const char *group = "nobody";        /* Fedora has no "nogroup" */

static const char *colorname[NUMCOLS] = {
	[INIT] =   C_BG,        /* after initialization */
	[INPUT] =  C_ACCENT,    /* during input */
	[FAILED] = C_URGENT,    /* wrong password */
};

/* treat a cleared input like a wrong password (color) */
static const int failonclear = 1;

/* time in seconds before the monitor shuts down */
static const int monitortime = 30;
