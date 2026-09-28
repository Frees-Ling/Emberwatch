extends RefCounted
## 过场与对话的纯数据工具：把章节文本切成对话层可播放的行，避免界面层解析数据。
static func normalize(lines: Array) -> Array:
	var result: Array = []
	for line in lines:
		if line is Dictionary:
			result.append({"who": str(line.get("who", "")), "text": str(line.get("text", ""))})
		else:
			result.append({"who": "", "text": str(line)})
	return result

static func joined(lines: Array) -> String:
	var parts: Array[String] = []
	for line in normalize(lines):
		if line.who == "":
			parts.append(line.text)
		else:
			parts.append("%s：%s" % [line.who, line.text])
	return "\n".join(parts)
