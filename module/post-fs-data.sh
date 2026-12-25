#!/system/bin/sh
# Flyme 适配：情非得己a | 上游：烁云辉霞 (shuoYun114)
MODDIR=${0%/*}
chmod 755 "$MODDIR/post-fs-data.sh" "$MODDIR/service.sh" "$MODDIR/action.sh" 2>/dev/null
if command -v set_perm_recursive >/dev/null 2>&1; then
  set_perm_recursive "$MODDIR" 0 0 0755 0644
  set_perm "$MODDIR/post-fs-data.sh" 0 0 0755
  set_perm "$MODDIR/service.sh" 0 0 0755
  set_perm "$MODDIR/action.sh" 0 0 0755
fi
