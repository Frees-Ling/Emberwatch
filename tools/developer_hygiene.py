#!/usr/bin/env python3
"""先审计、再清理明确可再生且Git忽略的本工程缓存；不结束未知进程。"""
import argparse,json,shutil,subprocess,time
from pathlib import Path
from project_identity import require_root
ROOT=Path(require_root()["root"])
def audit(apply=False):
    rows=[]
    for line in subprocess.check_output(["ps","-axo","pid,ppid,rss,comm"],text=True,errors="replace").splitlines()[1:]:
        parts=line.strip().split(None,3)
        if len(parts)==4: rows.append({"pid":int(parts[0]),"parent":int(parts[1]),"rss_kib":int(parts[2]),"program":parts[3]})
    rows.sort(key=lambda r:r["rss_kib"],reverse=True)
    before=shutil.disk_usage(ROOT).free; candidates=[]
    for p in sorted(ROOT.glob("tools/**/__pycache__")):
        if not p.is_dir() or p.is_symlink(): continue
        if subprocess.run(["git","check-ignore","-q",str(p.relative_to(ROOT))],cwd=ROOT).returncode: continue
        size=sum(f.stat().st_size for f in p.rglob("*") if f.is_file())
        candidates.append({"path":str(p.relative_to(ROOT)),"bytes":size,"purpose":"Python interpreter generated cache","removed":bool(apply)})
        if apply: shutil.rmtree(p)
    return {"timestamp":time.strftime("%Y-%m-%d %H:%M:%S"),"root":str(ROOT),"apply":apply,"disk_free_before":before,"disk_free_after":shutil.disk_usage(ROOT).free,"candidate_bytes":sum(r["bytes"] for r in candidates),"candidates":candidates,"top_processes":rows[:20],"godot_instances":[r for r in rows if r["program"].endswith("/Godot")],"processes_terminated":[],"notes":"Unknown user editors/browsers/servers and original assets/credentials/player data preserved. Godot cache is not deleted with editor open. RSS audit is a snapshot, not proof of reduced RAM."}
if __name__=="__main__":
    p=argparse.ArgumentParser();p.add_argument("--apply",action="store_true");p.add_argument("--output",type=Path,required=True);args=p.parse_args()
    report=audit(args.apply);args.output.parent.mkdir(parents=True,exist_ok=True)
    args.output.write_text(json.dumps(report,ensure_ascii=False,indent=2)+"\n",encoding="utf8")
    print(json.dumps({k:v for k,v in report.items() if k not in ["top_processes","godot_instances"]},ensure_ascii=False))
