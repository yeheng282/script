#!/bin/bash

# 创建快照
create_snapshot(){
    snapshots_dir="/.snapshots/$1"
    snapshots_name=$(date "+%Y-%m-%d")
    if ! test -d ${snapshots_dir}
    then
        $(mkdir -p ${snapshots_dir})
    fi

    if test -d ${snapshots_dir}/${snapshots_name}
    then
        echo $(btrfs subvolume delete ${snapshots_dir}/${snapshots_name})
    fi

    source='/'
    if [ $1 != "root" ]
    then
        source='/'$1
    fi
    echo $(btrfs subvolume snapshot -r ${source} ${snapshots_dir}/${snapshots_name})
}

# 清理快照
clean_snapshot(){
    i=0
    # keep num
    keepNum=5
    snapshots_dir="/.snapshots/$1"
    snapshots_list=$(ls -r ${snapshots_dir})
    for file in ${snapshots_list}
    do
        if [ $i -ge $keepNum ]
        then
            echo $(btrfs subvolume delete ${snapshots_dir}/${file})
        fi
        i=`expr $i + 1`
    done
}

# 鉴权
if [ $(id -u) -ne 0 ]
then
    echo "Must be run as root"
    exit -1
fi

# 备份root
create_snapshot root
clean_snapshot root
# 备份home
create_snapshot home
clean_snapshot home



