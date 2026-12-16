#! /bin/sh
# -*- ksh -*-

# Dummy test that verifies that there are no stupid syntax errors
# in the contributions.

. ./defs || exit 1

for prog in card fixps pdiff lp2
do
  for opt in --version --help
  do
    # There should be nothing on stderr, nor failing
    $verbose "Running $prog $opt"
    err=`${top_builddir}/contrib/$prog $opt 2>&1 1>&5` || exit 1
    test "x$err" != x && exit 1
  done
done

# A Ghostscript rewrite must leave a setup section for a2ps to insert
# duplex and other page device requests (Savannah bug #68298, reported by g1).
if test "$gs_path" != no; then
  printf '%s\n' '%!PS' '<< /PageSize [300 400] >> setpagedevice' showpage |
    GHOSTSCRIPT="$gs_path" "$top_builddir/contrib/fixps" -q > "$tmpdir/fixed.ps"
  "$AWK" '
    /^%%EndProlog$/ { prolog = NR }
    /^%%BeginSetup$/ { begin_setup = NR }
    /^%%EndSetup$/ { end_setup = NR }
    /^%%Page:/ && !page { page = NR }
    END { exit !(prolog && prolog < begin_setup && begin_setup < end_setup && end_setup < page) }
  ' "$tmpdir/fixed.ps"
fi

exit 0
