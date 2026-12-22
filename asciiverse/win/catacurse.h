/* Asciiverse, Windows only: upstream's Windows build used Cataclysm's own
 * curses, catacurse, which is not in the source. This stands in for it with
 * PDCurses, which draws in the Windows console. The game's line-drawing
 * glyphs (LINE_XOXO and so on in window.h) are ncurses' values, the
 * alternate-character-set bit (0x400000) on a VT100 line letter; PDCurses
 * keeps that bit elsewhere, so the two calls that draw them translate it. */
#ifndef AV_CATACURSE_H
#define AV_CATACURSE_H
#include <curses.h>
#include <time.h> /* main.cpp relies on curses.h bringing it in, as ncurses does */

static inline chtype av_acs(long ch)
{
	if (ch & 0x400000L)
		return (chtype)(ch & 0x7f) | A_ALTCHARSET;
	return (chtype)ch;
}
#undef mvwaddch
#define mvwaddch(w, y, x, ch) (mvwaddch)((w), (y), (x), av_acs(ch))
#undef wborder
#define wborder(w, ls, rs, ts, bs, tl, tr, bl, br) \
	(wborder)((w), av_acs(ls), av_acs(rs), av_acs(ts), av_acs(bs), \
	          av_acs(tl), av_acs(tr), av_acs(bl), av_acs(br))
#endif
