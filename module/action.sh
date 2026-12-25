#!/system/bin/sh
# Flyme 适配：情非得己a | 上游：烁云辉霞 (shuoYun114)
MODDIR=${0%/*}
CUR=$(settings get global syhx_tsm_power_shortcut 2>/dev/null)
if [ "$CUR" = "1" ]; then
  settings put global syhx_tsm_power_shortcut 0
  echo "========================================"
  echo "[已关闭] 双击电源键劫持"
  echo "已恢复 Flyme 原生双击电源键行为（实时生效，无需重启）"
  echo "========================================"
else
  settings put global syhx_tsm_power_shortcut 1
  echo "========================================"
  echo "[已开启] 双击电源键劫持 -> 小米钱包刷卡页"
  echo "亮屏/熄屏双击电源键直达刷卡页（实时生效，无需重启）"
  echo "========================================"
fi
