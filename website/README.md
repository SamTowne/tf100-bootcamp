# Local Website Prototype

This is a static website prototype for the TF100 learning path. It has no
signup form, analytics, external assets, or backend.

From the workspace root, run:

```sh
python3 -m http.server 8000 --bind 127.0.0.1 --directory out/website
```

Open [http://127.0.0.1:8000](http://127.0.0.1:8000). Stop the server with
`Ctrl+C`.

All course content links point to the existing Markdown files under
`out/courses/`. This prototype is intended for local review; it is not a
production website or an enrollment system.
