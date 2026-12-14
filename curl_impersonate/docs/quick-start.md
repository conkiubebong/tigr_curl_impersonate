# Quick start

1. Get `libcurl-impersonate.dll` ([how](library.md)) and copy it next to where your `.exe`
   will be.
2. Write a program:

   ```python
   from curl_impersonate import RequestException, Response, get


   def main() -> None:
       try:
           r: Response = get("https://tls.browserleaks.com/json", impersonate="chrome")
           r.raise_for_status()
           print(r.text)
       except RequestException as error:
           print("request failed:", str(error))


   main()
   ```

3. Build it with `daomai build` (`tigr run` cannot call native code) with a `--path` for this
   repository and for each dependency: `tigr_url`, `tigr_json`, `tigr_cookie`, `tigr_charset`,
   `tigr_process`.

Next: [Requests](requests.md), [Sessions and cookies](sessions-and-cookies.md).
