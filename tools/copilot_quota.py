"""Read-only account.getQuota over Copilot's SDK stdio transport (no AI turn)."""
import json
import math
from pathlib import Path
import queue
import subprocess
import threading
import time


def quota_decision(result: dict) -> dict:
    if not isinstance(result, dict):
        return {"status": "quota_unknown", "eligible": False}
    snapshots = result.get("quotaSnapshots", {})
    snapshot = snapshots.get("premium_interactions") if isinstance(snapshots, dict) else None
    if not isinstance(snapshot, dict):
        return {"status": "quota_unknown", "eligible": False}
    entitlement, used = snapshot.get("entitlementRequests"), snapshot.get("usedRequests")
    if any(isinstance(x, bool) or not isinstance(x, (int, float)) or not math.isfinite(x) for x in (entitlement, used)) or used < 0:
        return {"status": "quota_unknown", "eligible": False}
    if entitlement < 0 and entitlement != -1:
        return {"status": "quota_unknown", "eligible": False}
    allowed = entitlement == -1 or entitlement > used
    return {"status": "available" if allowed else "quota_exhausted", "eligible": allowed, "entitlement": entitlement, "used": used, "remaining": None if entitlement == -1 else max(0, entitlement - used), "reset_date": snapshot.get("resetDate")}


def probe(executable: Path, env: dict, cwd: Path, timeout: int = 15) -> dict:
    process = None
    messages = queue.Queue()
    try:
        process = subprocess.Popen([str(executable), "--headless", "--stdio", "--no-auto-update"], cwd=cwd, env=env, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))

        def read_messages():
            try:
                while True:
                    headers = {}
                    while True:
                        line = process.stdout.readline()
                        if not line:
                            raise EOFError()
                        if line in (b"\r\n", b"\n"):
                            break
                        key, value = line.decode("ascii").split(":", 1)
                        headers[key.lower()] = value.strip()
                    length = int(headers["content-length"])
                    if length < 0 or length > 1024 * 1024:
                        raise ValueError("Invalid RPC frame")
                    data = bytearray()
                    while len(data) < length:
                        chunk = process.stdout.read(length - len(data))
                        if not chunk:
                            raise EOFError()
                        data.extend(chunk)
                    messages.put(json.loads(data))
            except Exception:
                messages.put(None)

        threading.Thread(target=read_messages, daemon=True).start()

        def request(ident, method):
            data = json.dumps({"jsonrpc": "2.0", "id": ident, "method": method, "params": {}}).encode()
            process.stdin.write(f"Content-Length: {len(data)}\r\n\r\n".encode() + data)
            process.stdin.flush()
            deadline = time.monotonic() + timeout
            while True:
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    raise queue.Empty()
                message = messages.get(timeout=remaining)
                if message is None:
                    raise EOFError()
                if not isinstance(message, dict):
                    continue
                if message.get("id") == ident:
                    return message

        ping = request(1, "ping")
        if "error" in ping:
            return {"status": "quota_protocol_unavailable", "eligible": False}
        reply = request(2, "account.getQuota")
        if "error" in reply:
            text = str(reply["error"]).lower()
            status = "authentication_required" if any(word in text for word in ["auth", "login", "logged", "signed", "token"]) else "quota_unavailable"
            return {"status": status, "eligible": False}
        return quota_decision(reply.get("result", {}))
    except queue.Empty:
        return {"status": "quota_timeout", "eligible": False}
    except (OSError, EOFError, ValueError, TypeError):
        return {"status": "quota_unavailable", "eligible": False}
    finally:
        if process is not None:
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
            for stream in [process.stdin, process.stdout]:
                if stream:
                    stream.close()
