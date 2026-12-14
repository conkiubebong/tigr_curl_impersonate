# Responses and errors

## Response

| Member | Meaning |
| --- | --- |
| `status_code`, `reason`, `ok` | `ok` is `status_code < 400` |
| `url`, `method` | of the last request after redirects |
| `headers` | `Headers` |
| `content` | `list[u8]`, decompressed |
| `text`, `encoding` | decoded by the charset of Content-Type (utf-8, latin-1, utf-16; others as utf-8) |
| `json()` | `tigr_json_value.SjVal`; raises `RequestException` if not JSON |
| `cookies` | `dict[str, str]` set by this request, redirects included |
| `elapsed` | seconds |
| `http_version` | `"1.0"`, `"1.1"`, `"2"`, `"3"` |
| `history`, `redirect_count`, `primary_ip` | |
| `raise_for_status()` | raises `HTTPError` for 4xx and 5xx |

The whole body is held in memory; there is no streaming.

## Headers

Case-insensitive and ordered. `get(name, default="")` joins repeated fields with `", "`;
`get_list(name)` returns each one (use it for `set-cookie`). Also `headers["name"]`,
`"name" in headers`, `items()`, `names`, `values`.

```python
from curl_impersonate import Response, get


def main() -> None:
    r: Response = get("https://github.com/")
    for line in r.headers.get_list("set-cookie"):
        print(line)


main()
```

## Errors

All derive from `RequestException`, whose `code` is the libcurl error number.

| Exception | When |
| --- | --- |
| `Timeout` | the time limit passed |
| `ConnectError` | name resolution or connection failed (curl_cffi: `ConnectionError`) |
| `SSLError` | TLS or certificate failure |
| `ProxyError` | proxy not resolved or tunnel refused |
| `InvalidURL` | not http/https, or a forbidden character |
| `TooManyRedirects` | over `max_redirects` |
| `ImpersonateError` | unknown target |
| `BackendError` | the library cannot be loaded |
| `HTTPError` | `raise_for_status()`; has `status_code`, `url` |
