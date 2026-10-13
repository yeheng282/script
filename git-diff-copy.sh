#!/bin/bash

# 设置错误时退出
set -e

# 显示使用说明
usage() {
    echo "用法: $0 <commit-hash> <output-dir-name>"
    echo "示例: $0 abc123 my-build"
    echo "说明: 比较指定提交与其父提交的差异，复制变更的class文件到目标目录"
    exit 1
}

# 校验参数个数
if [ $# -ne 2 ]; then
    echo "错误: 需要2个参数，实际提供了$#个"
    usage
fi

# 校验第一个参数：commit hash
commit_hash="$1"
if ! git rev-parse --quiet --verify "$commit_hash" >/dev/null 2>&1; then
    echo "错误: 无效的提交哈希: $commit_hash"
    usage
fi

# 检查父提交是否存在
if ! git rev-parse --quiet --verify "$commit_hash~" >/dev/null 2>&1; then
    echo "错误: 提交 $commit_hash 没有父提交（可能是初始提交）"
    usage
fi

# 校验第二个参数：输出目录名（只允许字母、数字、下划线和连字符）
output_name="$2"
if [[ ! "$output_name" =~ ^[a-zA-Z0-9_-]+$ ]]; then
    echo "错误: 输出目录名只能包含字母、数字、下划线和连字符: $output_name"
    usage
fi

# 获取变更文件列表
echo "正在获取 $commit_hash 的变更文件..."
files=$(git diff --name-only "$commit_hash~..$commit_hash")

if [ -z "$files" ]; then
    echo "警告: 提交 $commit_hash 没有变更文件"
    exit 0
fi

# 统计文件数量
file_count=$(echo "$files" | wc -l)
echo "发现 $file_count 个变更文件"

# 设置输出目录
output_dir=~/Desktop/"$output_name"

# 清理并创建输出目录
if [[ -d "$output_dir" ]]; then
    echo "清理已存在的目录: $output_dir"
    rm -rf "$output_dir"
fi

echo "创建输出目录: $output_dir"
mkdir -p "$output_dir"

# 处理文件：转换路径并复制
echo "开始复制文件..."
echo "$files" | \
  sed -e 's#^src/#WebContent/WEB-INF/classes/#g' -e 's/\.java$/\.class/g' | \
  while IFS= read -r file; do
    if [ -f "$file" ]; then
        cp --parents "$file" "$output_dir"
        echo "  ✓ 已复制: $file"
    else
        echo "  ✗ 警告: 文件不存在，跳过: $file"
    fi
  done

# 统计复制结果
copied_count=$(find "$output_dir" -type f -name "*.class" 2>/dev/null | wc -l)
echo "完成！共复制 $copied_count 个class文件到: $output_dir"
