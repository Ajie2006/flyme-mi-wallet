#!/system/bin/sh
# Flyme 适配：情非得己a | 上游：烁云辉霞 (shuoYun114)
MODDIR=${0%/*}
STATE=/data/system/qfdy_flyme_mi_wallet
mkdir -p "$STATE"
chmod 755 "$MODDIR/service.sh" "$MODDIR/post-fs-data.sh" "$MODDIR/action.sh" 2>/dev/null
log -t QfdyFlymeWallet "0.3.2-flyme service start"
while [ "$(getprop sys.boot_completed)" != "1" ]; do sleep 2; done
install_one() {
  name="$2"
  apk="$1"
  if [ ! -f "$apk" ]; then
    printf "%s\n" "missing-apk:$apk" > "$STATE/${name}-install.txt"
    log -t QfdyFlymeWallet "missing $apk"
    return 1
  fi
  result=$(pm install -r --force-sdk "$apk" 2>&1)
  code=$?
  printf "%s\n" "$result" > "$STATE/${name}-install.txt"
  if [ "$code" -ne 0 ]; then
    log -t QfdyFlymeWallet "install $name failed: $result"
    return 1
  fi
  pm path "$name" > "$STATE/${name}-path.txt" 2>&1
  return 0
}
if ! cmd package list libraries | grep -q "micloud-sdk"; then
  log -t QfdyFlymeWallet "micloud-sdk not registered"
  printf "%s\n" "missing-micloud-sdk" > "$STATE/status"
  exit 1
fi
if ! pm path com.android.nfc >/dev/null 2>&1; then
  printf "%s\n" "missing-nfc" > "$STATE/status"
  exit 1
fi
if ! pm path com.android.se >/dev/null 2>&1; then
  printf "%s\n" "missing-secure-element" > "$STATE/status"
  exit 1
fi
install_one "$MODDIR/payload/miuisystem.apk" com.miui.system || exit 1
install_one "$MODDIR/payload/flyme-mi-wallet-compat-0.3.2-qfdy.apk" cn.syhx.lunariswalletcompat || exit 1
install_one "$MODDIR/payload/MIUIXiaomiAccount.apk" com.xiaomi.account || exit 1
install_one "$MODDIR/payload/MINextpay.apk" com.miui.nextpay || exit 1
install_one "$MODDIR/payload/MiPayWallet.apk" com.mipay.wallet || exit 1
install_one "$MODDIR/payload/MITSMClient-isolated2-signed.apk" com.miui.tsmclient || exit 1
sleep 2
for pkg in com.xiaomi.account com.miui.tsmclient com.mipay.wallet; do
  dumpsys deviceidle whitelist "+$pkg" >/dev/null 2>&1 || true
  cmd appops set "$pkg" RUN_IN_BACKGROUND allow >/dev/null 2>&1 || true
  cmd appops set "$pkg" RUN_ANY_IN_BACKGROUND allow >/dev/null 2>&1 || true
  cmd deviceidle tempwhitelist -d 15000 "$pkg" >/dev/null 2>&1 || true
done
am start-service -n com.xiaomi.account/.authenticator.XmAuthenticationService >/dev/null 2>&1 || true
am start-service -n com.mipay.wallet/com.mipay.counter.MipayService >/dev/null 2>&1 || true
printf "%s\n" "ready" > "$STATE/status"
log -t QfdyFlymeWallet "0.3.2-flyme install and autostart complete"
