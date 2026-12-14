# Requests

`get`, `head`, `options`, `delete` take: `params`, `headers`, `cookies`, `auth`, `proxy`,
`proxies`, `timeout`, `verify`, `allow_redirects`, `impersonate`.

`post`, `put`, `patch` also take `data`, `body`, `content`, `json`.

`request(method, url, ...)` takes all of those plus `remove_headers`, `proxy_auth`,
`ca_bundle`, `max_redirects`, `default_headers`, `http_version`, `referer`.

The module functions use a new `Session` per call; use a [Session](sessions-and-cookies.md) to
keep connections and cookies.

## Parameters and bodies

```python
from curl_impersonate import Response, post
from tigr_json_value import SjVal, sj_map, sj_set, sj_str


def main() -> None:
    post("https://httpbin.org/post", params={"page": "2"}, data={"name": "a b"})   # form
    post("https://httpbin.org/post", body="plain text", headers={"Content-Type": "text/plain"})
    raw: list[u8] = [u8(1), u8(2)]
    post("https://httpbin.org/post", content=raw)
    value: SjVal = sj_map()
    sj_set(value, "k", sj_str("v"))
    post("https://httpbin.org/post", json=value)


main()
```

Differences from curl_cffi: a form is `data=`, but text is `body=` and bytes are `content=`,
because a Tigr parameter has one type. `json=` takes a `tigr_json_value.SjVal`. Give only one
of the four.

## Headers

`headers={...}` overrides a browser default of the same name. An empty value sends an empty
header. `request(..., remove_headers=["sec-ch-ua"])` stops one from being sent at all. Names
and values containing CR, LF or NUL raise `InvalidURL`.

## Authentication and proxies

- `auth=("user", "password")` is HTTP basic. Credentials in the URL work too. They are not
  forwarded to another scheme, host or port by a redirect.
- `proxy="http://host:port"`, or `proxies={"https": "...", "http": "...", "all": "..."}`.
  Credentials go in the proxy URL or `proxy_auth=`. Without either, libcurl reads the
  `http_proxy`, `https_proxy` and `no_proxy` environment variables.
- Tested: plain HTTP through a proxy. HTTPS through a CONNECT proxy and SOCKS proxies are
  libcurl features that this module's tests do not exercise.

## TLS, timeout, redirects

- Certificates are verified against the Windows certificate store. `ca_bundle="C:\\ca.pem"`
  uses a PEM file instead; `verify=False` turns verification off.
- `timeout` is in seconds for the whole request including redirects (default 30, `0` for none).
- Redirects are followed (up to 30). 303 becomes GET, 301/302 turn POST into GET, 307/308
  repeat the request. `allow_redirects=False` returns the 3xx response.
- `http_version`: `"v1"`, `"v2"`, `"v2tls"`, `"v3"`, `"v3only"`; default is what the target uses.
