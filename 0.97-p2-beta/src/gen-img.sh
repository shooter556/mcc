#!/bin/bash

Copy_to_image () {
    local image=$1
    local file=$2
    local temp_dir="fd"
    local src_file="./${file}"
    mkdir -p ../"${temp_dir}"
    sudo mount -t minix -o loop ../"${image}" ../"${temp_dir}"
    if [[ "${file}" =~ "patch" ]]
    then
        local dst_file="../${temp_dir}/${file}"
    else
        local dst_file="../${temp_dir}/bin/${file}"
    fi
    if [ ! -f "${dst_file}" ]
    then
        echo "${file} 1st time copied to image ${image}."
        sudo cp "${src_file}" "${dst_file}"
    else
        if [[ $(sudo sha256sum "${src_file}" "${dst_file}" | awk '{print $1}' | uniq | wc -l) != "1" ]]
        then
            sudo cp "${src_file}" "${dst_file}"
            echo "${file} copied to the image ${image}."
        else
            echo "${file} no change. Skipped."
        fi
    fi
    sudo umount ../"${temp_dir}"
    if [[ $? == 0 ]]
    then
        rm -rf ../"${temp_dir}"
    else
        echo "Umount error."
        exit 1
    fi
}

Copy_to_image 6-patch.flp install_patch 
Copy_to_image root.flp install_root 
Copy_to_image root.flp install_post 
Copy_to_image root.flp qinstall 
Copy_to_image root.flp ffdisk 
Copy_to_image root.flp fwrap 
