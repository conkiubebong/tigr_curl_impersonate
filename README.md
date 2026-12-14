# tigr_curl_impersonate

HTTP requests for Tigr with a real browser's TLS and HTTP/2 fingerprint: a port of the request
API of Python's [curl_cffi](https://github.com/lexiforest/curl_cffi), on the same engine,
[libcurl-impersonate](https://github.com/lexiforest/curl-impersonate).

```python
from curl_impersonate import Response, get


def main() -> None:
    r: Response = get("https://tls.browserleaks.com/json", impersonate="chrome")
    r.raise_for_status()
    print(r.status_code, r.http_version)
    print(r.text)


main()
```

- `get` / `post` / `put` / `patch` / `delete` / `head` / `options` / `request`, and `Session`
  with cookies and connection reuse.
- `impersonate="chrome"`, `"firefox"`, `"safari"`, `"edge"`, `"tor"` or a concrete version,
  with the browser's default headers.
- `params`, `data`, `body`, `content`, `json`, `headers`, `cookies`, `auth`, `proxy`/`proxies`,
  `timeout`, `verify`, redirects, `raise_for_status`, repeated response headers, HTTP/2, HTTP/3.
- Windows x64. Linux x86-64 also works, with a more limited test run.

Not included: WebSocket, async or concurrent requests, streaming, multipart upload, custom
JA3/Akamai strings.

## You need the DLL

The module does not contain libcurl-impersonate. Download it from its official releases and
put `libcurl-impersonate.dll` next to your program, or set `CURL_IMPERSONATE_DLL` to its
absolute path. See [The native library](curl_impersonate/docs/library.md).

## Install

Not released yet. Build against a checkout. The dependency names with `_` need DaoMai 0.2.11 or
later (older releases only accept `tigr-<name>`):

```powershell
daomai install tigr_url
daomai install tigr_json
daomai install tigr_cookie
daomai install tigr_charset
daomai install tigr_process
daomai build app.tg -o app.exe --path <this repository> --path modules\tigr_url --path modules\tigr_json --path modules\tigr_cookie --path modules\tigr_charset --path modules\tigr_process
```

## Documentation

[Index](curl_impersonate/docs/README.md) -
[Quick start](curl_impersonate/docs/quick-start.md) -
[Requests](curl_impersonate/docs/requests.md) -
[Sessions and cookies](curl_impersonate/docs/sessions-and-cookies.md) -
[Impersonation](curl_impersonate/docs/impersonation.md) -
[Troubleshooting](curl_impersonate/docs/troubleshooting.md)

## Tests

```powershell
powershell -File tests\run_tests.ps1 -Dll <path>\libcurl-impersonate.dll -Modules modules -Online
```
