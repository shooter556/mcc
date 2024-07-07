#!/bin/bash

# 1st argument is the disk size, 2nd argument is the swap size
tgt_disk="/dev/hda"

# CHS=?? cylinders; 16 heads; 63 sectors
# Unit: MB
disk_size=${1:-}
final_cyl=$(( disk_size * 1024 * 1024 / (16*63*512) ))
swap_size=${2:-}
swap_cyl=$(( swap_size * 1024 * 1024/ (16*63*512) ))

function Gen_cmd () {
    local input="$1"
    IFS='|'
    array=()
    while read -r -d "|" element
    do
        array+=("$element")
    done <<< "${input}|"

    local final_str="( "
    for item in "${array[@]}"; do
        final_str="${final_str}echo $item; "
    done
    final_str="${final_str}) | fdisk ${tgt_disk}"
    echo "${final_str}"
}

Gen_cmd "n|p|1|1|${swap_cyl}|n|p|2|$((swap_cyl+1))|${final_cyl}|t|1|82|t|2|83|w"
