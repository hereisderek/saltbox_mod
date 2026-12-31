# rclone copy /mnt/remote/media/Media/ \
# :smb,host='feiniu.<domain>',port=4445,user='<user>',pass='<obscured-password>':/media/ \
# --include "/Movies/**" \
# --include "/Music/**" \
# --include "/TV/**" \
# --progress --size-only --checkers 8 --transfers 8


# rclone copy /mnt/remote/media/Media/ \
# :smb,host='<nas-ipv6>',port=4445,user='<user>',pass='<obscured-password>':/media/ \
# --include "/Movies/**" \
# --include "/Music/library/**" \
# --include "/TV/**" \
# --progress --size-only


# rclone copy /mnt/remote/media/Media/ \
# feiniu-ipv6:/media/ \
# --include "/Movies/**" \
# --include "/Music/library/**" \
# --include "/TV/**" \
# --progress --size-only --checkers 8 --transfers 8

rclone copy /mnt/remote/media/Media/ \
feiniu:/media/ \
--include "/Movies/**" \
--include "/Music/library/**" \
--include "/TV/**" \
--progress --size-only --checkers 8 --transfers 8