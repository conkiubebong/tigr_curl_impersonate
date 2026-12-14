# Module map

| File | Contents | curl_cffi counterpart |
| --- | --- | --- |
| `__init__.tg` | public exports | `curl_cffi/requests/__init__.py` |
| `_session.tg` | `Session`, request functions, redirects | `requests/session.py` |
| `_types.tg` | `Response`, `Headers`, `Cookies` | `requests/models.py`, `headers.py`, `cookies.py` |
| `_errors.tg` | exceptions | `requests/exceptions.py` |
| `_targets.tg` | target aliases | `requests/impersonate.py` |
| `_backend.tg` | backend boundary | none |
| `_curl.tg` | libcurl option set-up | `curl.py`, `requests/utils.py` |
| `_curl_win.tg`, `_curl_linux.tg`, `linux.tg` | platform bindings | `_wrapper` |

Dependencies: `tigr_url` (parsing, redirects, form encoding), `tigr_json` (`json=`,
`Response.json()`), `tigr_cookie` (jar), `tigr_charset` (latin-1 and utf-16 text),
`tigr_process` (`proc_getenv`).

Missing compared with curl_cffi: `AsyncSession`, WebSocket, `stream=True`, multipart
uploads, `ja3=` / `akamai=` / `extra_fp`, connect-timeout tuple, `interface`, client
certificates, the low-level `Curl` object.

Not ported as libraries because Tigr has no way to: `with` blocks, `**kwargs`.
