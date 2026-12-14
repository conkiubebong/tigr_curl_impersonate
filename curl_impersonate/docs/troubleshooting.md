# Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `BackendError: cannot load ...` | Put the DLL next to the `.exe` or set `CURL_IMPERSONATE_DLL` to an absolute path; use the x64 build. |
| `... is not a libcurl-impersonate DLL` | The path points at an ordinary libcurl or another DLL. |
| `ImpersonateError` | The target name is not in this library version ([targets](impersonation.md)). |
| `SSLError` with code 60 | The certificate is not trusted. Add the CA to the Windows store or use `ca_bundle`. |
| `ExternCall is not supported in the evaluator` | Use `daomai build`, not `tigr run`. |
| Build error about a missing import | Add `--path` for each dependency. |
| A different proxy than expected | `http_proxy` / `https_proxy` in the environment are honoured. |

`daomai build --strict` (ownership checking) does not accept this module or its `tigr_json`
dependency; build without `--strict`.
