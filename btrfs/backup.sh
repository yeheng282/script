#!/bin/bash
# 创建快照
create_snapshot(){
    snapshots_dir="$basePath/.snapshots/$1"
    if ! test -d ${snapshots_dir}
    then
        $(mkdir -p ${snapshots_dir})
    fi

    snapshots_name=$(date "+%Y-%m-%d_%H")
    if test -d ${snapshots_dir}/${snapshots_name}
    then
        echo $(btrfs subvolume delete ${snapshots_dir}/${snapshots_name})
    fi

    source="$basePath/$1"
    echo $(btrfs subvolume snapshot -r ${source} ${snapshots_dir}/${snapshots_name})
}

# 清理快照
clean_snapshot(){
    i=0
    # keep num
    keepNum=1
    snapshots_dir="$basePath/.snapshots/$1"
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

# 验证参数
if (( $# < 2 ))
then
    echo "Missing parameter!"
    exit -2;
fi

basePath="$1"
# 临时挂载
# mount $basePath
# 创建快照
for dir in $*
do
    if [[ $dir != "$1" && -d $basePath/$dir ]]
    then
        create_snapshot $dir
        clean_snapshot $dir
    fi
done
# 取消挂载
# umount $basePath
