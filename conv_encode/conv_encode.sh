#!/bin/bash
if [ $# -ne 1 ];then
	echo 'Missing parameter!'
	echo 'Example: conv_encode file/dir'
	exit;
fi

src_file=$1
dst_encode=UTF-8

Conv_File(){
	file=`echo $1 | tr "\#" " "`;
	encoding=$(file --mime-encoding "$file" | awk -F: '{print $2}')
	src_encode=GBK
	if [ $encoding = 'utf-8' ];then
		src_encode=UTF-8
	fi

	iconv -f "${src_encode}" -t "${dst_encode}" "${file}" -o "${file}.bak"
	mv "${file}.bak" "${file}"
	echo "${file} encoding:${encoding} to ${dst_encode}"
}

Conv_Dir(){
	for file in `find $1 -type f | tr " " "\#"`; do
		Conv_File $file
	done
}

if [ -d "$src_file" ];then
	Conv_Dir $src_file
elif [ -f "$src_file" ];then
	Conv_File $src_file
fi
