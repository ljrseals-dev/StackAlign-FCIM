# stackalign-fcim (HTTP/2 telemetry module)

Observation-only nginx dynamic module plus hardening config for StackAlign.

## What it is
- Logs, per request: connection number, HTTP version, duration, per-connection
  bytes sent, request bytes in. WARNs when a request exceeds `fcim_log_warn_duration`.
- Never blocks, modifies, or terminates anything.

## What it is NOT
- Not a detector or mitigation for flow-control accounting bugs. Per-stream
  `send_window`, frame counts and refund events live inside nginx's HTTP/2 state
  machine and are not exposed to modules. A slow, low-volume attack produces nothing here.
- Not compiled or tested by its author. Build against your own tree and run `nginx -t`.

## Real mitigation
Take your vendor's patched nginx release. If none exists for your version line,
disable HTTP/2 on affected server blocks. Verify advisories against nginx.org
and your distro; no CVE identifiers are asserted in this repo.

## Build
    scripts/build.sh /path/to/nginx-src     # source version should match your binary
    cp objs/ngx_http_fcim_log_module.so /etc/nginx/modules/
    # top of nginx.conf: load_module modules/ngx_http_fcim_log_module.so;
    nginx -t && nginx -s reload

Optional: `-DFCIM_WITH_STREAM_ID` (add to CFLAGS) logs `stream->id`; member
names differ across versions, so it is opt-in.

## Config
    fcim_log on;                  # default off (opt-in), main/server
    fcim_log_warn_duration 30s;   # default 30s

Set `error_log ... info;` to see the per-request lines.
See `conf/stackalign-h2-hardening.conf` for general limits.

## Verify before trusting
`r->connection->number`, `r->connection->sent`, `r->request_length`,
`ngx_conf_set_msec_slot` and `ngx_conf_merge_msec_value` are standard but unchecked
against your exact version. The compile is the test.
