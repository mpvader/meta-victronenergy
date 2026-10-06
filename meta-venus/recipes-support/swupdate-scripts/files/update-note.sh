# Sourced by /etc/profile: tell whoever logs in that changes don't survive a
# firmware update, since the rootfs is replaced as a whole.

case $- in
    *i*) ;;
    *) return 0 ;;
esac

auto=$(dbus-send --print-reply=literal --system --reply-timeout=1000 \
           --dest=com.victronenergy.settings /Settings/System/AutoUpdate \
           com.victronenergy.BusItem.GetValue 2>/dev/null | awk '{ print $3 }')

echo
case $auto in
    1)   echo "Automatic firmware updates are on." ;;
    0|2) echo "Automatic firmware updates are off." ;;  # 2: check only
esac
echo "Note: a firmware update removes all changes outside /data."
echo "How to keep your changes: https://www.victronenergy.com/live/ccgx:root_access"
echo

unset auto
