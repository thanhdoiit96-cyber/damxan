"""Record a review actually performed by the current Codex session; never invokes an API."""
import argparse
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def record(run: Path, review_file: Path) -> None:
    run = run.resolve()
    if not run.is_relative_to((ROOT / ".godot/test-runs").resolve()):
        raise ValueError("Run must be under .godot/test-runs")
    content = review_file.read_text(encoding="utf-8-sig").strip()
    if not content:
        raise ValueError("Review is empty")
    path = run / "report.json"
    report = json.loads(path.read_text(encoding="utf-8"))
    if report["review"].get("fallback") != "codex_current_session":
        raise ValueError("This run has no Codex handoff")
    (run / "codex-review.md").write_text(content + "\n", encoding="utf-8")
    report["review"]["fallback_status"] = "completed"
    report["review"]["fallback_evidence"] = "codex-review.md"
    path.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding="utf-8")
    print("Recorded current-session Codex review; test results unchanged.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("run", type=Path)
    parser.add_argument("review_file", type=Path)
    args = parser.parse_args()
    record(args.run, args.review_file)
