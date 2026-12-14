# Impersonation

`impersonate=` sets the TLS ClientHello, the HTTP/2 settings and, unless
`default_headers=False`, the browser's request headers in the browser's order.

## Targets

| Alias | Target used |
| --- | --- |
| `chrome` | `chrome154` |
| `edge` | `edge101` |
| `safari`, `safari_beta` | `safari270` |
| `safari_ios`, `safari_ios_beta` | `safari270_ios` |
| `chrome_android` | `chrome131_android` |
| `firefox` | `firefox160` |
| `tor` | `tor145` |

Concrete names accepted by the 2.4.2 library include `chrome99` to `chrome154`, `edge99`,
`edge101`, `firefox133` to `firefox160`, `safari153` to `safari270_ios` and `tor145`. The
full list is in the
[curl-impersonate README](https://github.com/lexiforest/curl-impersonate). An unknown name
raises `ImpersonateError`. The aliases follow curl_cffi and are fixed in this module, so a
newer library does not move them.

The default headers come from the library; `chrome` identifies itself as Chrome on macOS.

## Verified

`tests/test_online.tg`, 2026-12-15, against tls.peet.ws, on Windows (Linux gave the same JA4):

| `impersonate` | JA4 | HTTP/2 (Akamai) fingerprint |
| --- | --- | --- |
| (none) | `t13d2712h2_b4f9224df7c1_cbb9361b6bf9` | `1:65536;2:0;4:6291456;6:262144\|15663105\|0\|m,a,s,p` |
| `chrome` | `t13d1517h2_8daaf6152771_cb7bf5808d99` | same as above |
| `firefox` | `t13d1517h2_8daaf6152771_3cbfd9057e0d` | `1:65536;2:0;4:131072;5:16384\|12517377\|0\|m,p,a,s` |
| `safari` | `t13d2013h2_a09f3c656075_7f0f34a4126d` | `2:0;3:100;4:2097152;9:1\|10420225\|0\|m,s,a,p` |

tls.browserleaks.com reported the same JA4 for `chrome`. Without `impersonate` the TLS
fingerprint is libcurl's own and no User-Agent is sent, but the HTTP/2 settings of this build
already look like Chrome's.

What was not verified: a comparison against captures from the real browsers, HTTP/3
fingerprints, and whether any particular site accepts the requests. Fingerprinting is one of
several things anti-bot systems check; this module does not run JavaScript.
