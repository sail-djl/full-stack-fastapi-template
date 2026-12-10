"""
列出当前 akshare 版本中匹配关键字的接口（默认列出 macro 开头）
用法:
    python list_interfaces.py --keyword macro --show-doc
"""

from __future__ import annotations

import argparse
from pathlib import Path

import akshare as ak


def list_interfaces(keyword: str) -> list[str]:
    keyword = keyword.lower()
    return sorted([name for name in dir(ak) if keyword in name.lower()])


def dump_to_file(entries: list[str], keyword: str, output_dir: Path, show_doc: bool):
    output_dir.mkdir(parents=True, exist_ok=True)
    out_path = output_dir / f"ak_interfaces_{keyword}.txt"

    lines = []
    for name in entries:
        lines.append(name)
        if show_doc:
            doc = getattr(ak, name).__doc__ or ""
            doc = doc.strip().replace("\n", " ")
            lines.append(f"    {doc}")

    out_path.write_text("\n".join(lines), encoding="utf-8")
    print(f"✅ 已写入 {out_path}（{len(entries)} 条）")


def parse_args():
    parser = argparse.ArgumentParser(description="AKShare 接口关键字搜索")
    parser.add_argument("--keyword", "-k", default="macro", help="匹配关键字（默认 macro）")
    parser.add_argument("--show-doc", action="store_true", help="显示 docstring 摘要")
    parser.add_argument(
        "--output-dir",
        default=str(Path(__file__).resolve().parent / "output"),
        help="输出目录（默认脚本同级 output）",
    )
    return parser.parse_args()


def main():
    args = parse_args()
    entries = list_interfaces(args.keyword)
    if not entries:
        print(f"⚠️ 未找到包含关键字“{args.keyword}”的接口")
        return
    output_dir = Path(args.output_dir)
    dump_to_file(entries, args.keyword, output_dir, args.show_doc)


if __name__ == "__main__":
    main()

