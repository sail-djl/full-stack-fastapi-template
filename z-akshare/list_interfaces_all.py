"""
列出当前 akshare 版本中所有的公开接口
用法:
    python list_interfaces_all.py --show-doc
"""

from __future__ import annotations

import argparse
from pathlib import Path

import akshare as ak


def list_interfaces(keyword: str) -> list[str]:
    keyword = keyword.lower()
    # 过滤掉私有属性（以 _ 开头）并匹配关键字
    return sorted([name for name in dir(ak) if not name.startswith("_") and keyword in name.lower()])


def dump_to_file(entries: list[str], keyword: str, output_dir: Path, show_doc: bool):
    output_dir.mkdir(parents=True, exist_ok=True)
    
    # 如果没有关键字，文件名为 ak_interfaces_all.txt
    filename_suffix = keyword if keyword else "all"
    out_path = output_dir / f"ak_interfaces_{filename_suffix}.txt"

    lines = []
    for name in entries:
        lines.append(name)
        if show_doc:
            try:
                doc = getattr(ak, name).__doc__ or ""
                # 简单处理 docstring：去除首尾空格，将换行替换为空格，截取前 200 字符防止过长
                doc = doc.strip().replace("\n", " ")
                lines.append(f"    {doc}")
            except Exception:
                lines.append("    (无法获取文档)")

    out_path.write_text("\n".join(lines), encoding="utf-8")
    print(f"✅ 已写入 {out_path}（{len(entries)} 条）")


def parse_args():
    parser = argparse.ArgumentParser(description="AKShare 所有接口导出工具")
    parser.add_argument("--keyword", "-k", default="", help="匹配关键字（默认空，即列出所有）")
    parser.add_argument("--show-doc", action="store_true", help="显示 docstring 摘要")
    parser.add_argument(
        "--output-dir",
        default=str(Path(__file__).resolve().parent / "output"),
        help="输出目录（默认脚本同级 output）",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    print(f"正在扫描 AKShare 接口 (关键字: '{args.keyword}')...")
    entries = list_interfaces(args.keyword)
    
    if not entries:
        print(f"⚠️ 未找到包含关键字“{args.keyword}”的接口")
        return
        
    output_dir = Path(args.output_dir)
    dump_to_file(entries, args.keyword, output_dir, args.show_doc)


if __name__ == "__main__":
    main()
