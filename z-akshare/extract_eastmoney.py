"""
脚本功能：从 ak_interfaces_all.txt 中提取“东方财富”相关接口并生成 Markdown 文档
输入文件：E:\finance\1-guide\z-akshare\output\ak_interfaces_all.txt
输出文件：E:\finance\1-guide\z-akshare\接口\东方财富\东方财富.md
"""

import os
import re

def extract_eastmoney_interfaces():
    input_file = r"E:\finance\1-guide\z-akshare\output\ak_interfaces_all.txt"
    output_dir = r"E:\finance\1-guide\z-akshare\接口\东方财富"
    output_file = os.path.join(output_dir, "东方财富.md")

    if not os.path.exists(output_dir):
        os.makedirs(output_dir)

    print(f"正在读取文件: {input_file}")
    
    try:
        with open(input_file, 'r', encoding='utf-8') as f:
            content = f.read()
            
        # 按行分割
        lines = content.split('\n')
        
        eastmoney_interfaces = []
        current_interface = None
        
        # 简单的状态机解析：假设格式是
        # interface_name
        #     docstring
        
        for i in range(len(lines)):
            line = lines[i]
            
            # 这是一个接口名（假设没有缩进）
            if line and not line.startswith(' '):
                current_interface = line.strip()
                
            # 这是一个文档行（假设有缩进）
            elif line and line.startswith('    ') and current_interface:
                doc = line.strip()
                # 检查文档中是否包含 "东方财富" 或 "EastMoney"
                if "东方财富" in doc or "EastMoney" in doc or "eastmoney" in doc.lower():
                    eastmoney_interfaces.append({
                        "name": current_interface,
                        "doc": doc
                    })
                    current_interface = None # 防止重复添加同一接口的多行文档
                    
        print(f"找到 {len(eastmoney_interfaces)} 个东方财富相关接口")
        
        # 分类逻辑
        categories = {
            "股票": [],
            "基金": [],
            "债券": [],
            "期货": [],
            "外汇": [],
            "指数": [],
            "能源": [],
            "其他": []
        }
        
        for item in eastmoney_interfaces:
            name = item['name']
            if name.startswith('stock_'):
                if 'index' in name:
                     categories["指数"].append(item)
                else:
                     categories["股票"].append(item)
            elif name.startswith('fund_'):
                categories["基金"].append(item)
            elif name.startswith('bond_'):
                categories["债券"].append(item)
            elif name.startswith('futures_') or name.startswith('option_'):
                categories["期货"].append(item)
            elif name.startswith('forex_') or name.startswith('currency_'):
                categories["外汇"].append(item)
            elif name.startswith('index_'):
                categories["指数"].append(item)
            elif name.startswith('energy_'):
                categories["能源"].append(item)
            else:
                categories["其他"].append(item)

        # 生成 Markdown 内容
        md_content = "# 东方财富 (East Money) 接口列表\n\n"
        md_content += f"> 自动生成于: {os.path.basename(input_file)}\n"
        md_content += f"> 接口总数: {len(eastmoney_interfaces)}\n\n"
        
        # 目录导航
        md_content += "## 目录\n\n"
        for category, items in categories.items():
            if items:
                md_content += f"- [{category} ({len(items)})](#{category})\n"
        md_content += "\n---\n\n"

        # 生成分类内容 (表格格式)
        for category, items in categories.items():
            if not items:
                continue
                
            md_content += f"## {category}\n\n"
            md_content += f"> 共 {len(items)} 个接口\n\n"
            
            md_content += "| 接口名称 | 描述 |\n"
            md_content += "| :--- | :--- |\n"
            
            for item in items:
                name = item['name']
                doc = item['doc']
                
                # 尝试分离 URL
                url_match = re.search(r'(https?://\S+)', doc)
                url_str = ""
                if url_match:
                    url = url_match.group(1)
                    doc = doc.replace(url, "").strip()
                    url_str = f"<br />{url}"
                
                # 处理参数和返回值 (使用 <br /> 换行)
                doc = doc.replace(" :param", "<br />**param**")
                doc = doc.replace(" :type", " **type**")
                doc = doc.replace(" :return", "<br />**return**")
                doc = doc.replace(" :rtype", " **rtype**")
                
                # 转义表格符号
                clean_doc = doc.replace('|', '\|')
                
                # 组合内容: 描述 + URL (使用 <code> 标签包裹整个内容会破坏 Markdown 链接和加粗，因此直接使用纯文本配合 <br />)
                # 如果用户非常需要代码样式，可以使用 `<code>` 但需要手动处理 HTML 实体和链接
                # 这里采用最稳健的方式：纯文本 + <br />
                full_doc = f"{clean_doc}{url_str}"
                
                md_content += f"| {name} | {full_doc} |\n"
            
            md_content += "\n"
            
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(md_content)
            
        print(f"✅ 已生成文档: {output_file}")
        
    except FileNotFoundError:
        print(f"❌ 找不到输入文件: {input_file}")
    except Exception as e:
        print(f"❌ 发生错误: {str(e)}")

if __name__ == "__main__":
    extract_eastmoney_interfaces()
