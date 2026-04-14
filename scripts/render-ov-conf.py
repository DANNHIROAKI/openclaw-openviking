#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path


def env(name: str, default: str | None = None) -> str | None:
    value = os.environ.get(name, default)
    if value is None:
        return None
    value = value.strip()
    return value if value else None


def required(name: str) -> str:
    value = env(name)
    if value is None:
        raise SystemExit(f"Missing required environment variable: {name}")
    return value


def main() -> int:
    parser = argparse.ArgumentParser(description="Render ~/.openviking/ov.conf from environment variables.")
    parser.add_argument("--output", default=str(Path.home() / ".openviking" / "ov.conf"))
    args = parser.parse_args()

    output = Path(os.path.expanduser(args.output)).resolve()
    output.parent.mkdir(parents=True, exist_ok=True)

    home = Path.home()
    workspace = env("OPENVIKING_STORAGE_WORKSPACE", str(home / ".openviking" / "data"))
    server_host = env("OPENVIKING_SERVER_HOST", "127.0.0.1")
    server_port = int(env("OPENVIKING_SERVER_PORT", "1933") or "1933")
    memory_scope = env("OPENVIKING_MEMORY_AGENT_SCOPE_MODE", "user+agent")

    config = {
        "server": {
            "host": server_host,
            "port": server_port,
        },
        "storage": {
            "workspace": workspace,
            "agfs": {"backend": "local"},
            "vectordb": {"backend": "local"},
        },
        "embedding": {
            "dense": {
                "provider": env("OPENVIKING_EMBED_PROVIDER", "openai"),
                "api_key": required("OPENVIKING_EMBED_API_KEY"),
                "api_base": env("OPENVIKING_EMBED_API_BASE", "https://api.openai.com/v1"),
                "model": required("OPENVIKING_EMBED_MODEL"),
                "dimension": int(env("OPENVIKING_EMBED_DIMENSION", "3072") or "3072"),
            }
        },
        "vlm": {
            "provider": env("OPENVIKING_VLM_PROVIDER", "openai"),
            "api_key": required("OPENVIKING_VLM_API_KEY"),
            "api_base": env("OPENVIKING_VLM_API_BASE", "https://api.openai.com/v1"),
            "model": required("OPENVIKING_VLM_MODEL"),
        },
        "memory": {
            "agent_scope_mode": memory_scope,
        },
    }

    output.write_text(json.dumps(config, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {output}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
