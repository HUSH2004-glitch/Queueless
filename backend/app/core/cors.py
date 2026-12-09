"""CORS origin policy parsing for configured origins and local dev ports."""

import re


def cors_origin_options(configured_origins: str) -> dict[str, object]:
    """Translate comma-separated origins; `:*` permits numeric local ports."""
    exact_origins: list[str] = []
    port_patterns: list[str] = []
    for item in configured_origins.split(","):
        origin = item.strip()
        if not origin:
            continue
        if origin.endswith(":*"):
            port_patterns.append(f"{re.escape(origin[:-2])}:[0-9]+")
        elif "*" in origin:
            raise ValueError("CORS wildcard is supported only for origin ports")
        else:
            exact_origins.append(origin)

    allow_origin_regex = (
        f"^(?:{'|'.join(port_patterns)})$" if port_patterns else None
    )
    return {
        "allow_origins": exact_origins,
        "allow_origin_regex": allow_origin_regex,
        "allow_credentials": True,
        "allow_methods": ["*"],
        "allow_headers": ["*"],
    }
