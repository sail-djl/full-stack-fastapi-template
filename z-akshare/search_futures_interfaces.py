"""
搜索 akshare 中所有期货相关的接口
"""
import akshare as ak

# 搜索关键字列表
keywords = ['future', '期货', 'cffex', '中金', 'if', 'ih', 'ic', 'im', 'futures']

all_interfaces = dir(ak)
futures_interfaces = []

for interface in all_interfaces:
    interface_lower = interface.lower()
    for keyword in keywords:
        if keyword in interface_lower:
            futures_interfaces.append(interface)
            break

# 去重并排序
futures_interfaces = sorted(set(futures_interfaces))

print(f"找到 {len(futures_interfaces)} 个期货相关接口：\n")
for i, interface in enumerate(futures_interfaces, 1):
    try:
        doc = getattr(ak, interface).__doc__ or "无文档"
        doc = doc.strip().split('\n')[0]  # 只取第一行
        print(f"{i}. {interface}")
        print(f"   {doc}\n")
    except:
        print(f"{i}. {interface}\n")


