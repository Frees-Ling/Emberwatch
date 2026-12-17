extends RefCounted
## 只处理采样值，不拉起播放器。测量中断会清空连续时长，但不等于信号恢复。
const LOW_DB := -65.0
const RETRY_AFTER := 1.25
var gap := 0.0
var _scope := ""
var _retried := false

func reset() -> void:
	gap = 0.0
	_scope = ""
	_retried = false

func sample(dt: float, measurable: bool, peak_db: float, scope: String) -> bool:
	if scope != _scope:
		reset()
		_scope = scope
	if not measurable or scope.is_empty() or not is_finite(peak_db) or not is_finite(dt) or dt <= 0.0:
		gap = 0.0
		return false
	if peak_db >= LOW_DB:
		gap = 0.0
		_retried = false
		return false
	gap += dt
	if _retried or gap <= RETRY_AFTER:
		return false
	_retried = true
	return true
