# Varnish VCL — HOPE AI Edge Cache
# High-performance caching layer for HOPE AI Hosting
# Cache-hit target: >= 95%

vcl 4.1;

backend default {
    .host = "moderation";
    .port = "80";
}

backend ai_core {
    .host = "triton";
    .port = "8000";
}

# ============================================================
# ACL for HOPE AI internal network
# ============================================================
acl hopenet {
    "localhost";
    "172.16.0.0"/12;
    "10.0.0.0"/8;
}

# ============================================================
# Incoming Request
# ============================================================
sub vcl_recv {
    # Add HOPE AI headers
    set req.http.X-HOPE-Cache = "varnish";

    # Route AI inference requests to Triton
    if (req.url ~ "^/v2/" || req.url ~ "^/models/") {
        set req.backend_hint = ai_core;
    }

    # Cache moderation responses for 60 seconds
    if (req.method == "POST" && req.url == "/moderate") {
        return (pass);  # Don't cache moderation POST
    }

    # Cache GET requests
    if (req.method == "GET" || req.method == "HEAD") {
        return (hash);
    }

    return (pass);
}

# ============================================================
# Cache lookup
# ============================================================
sub vcl_backend_response {
    # Cache successful responses for 60s
    if (beresp.status == 200) {
        set beresp.ttl = 60s;
        set beresp.grace = 30s;
    }

    # Don't cache errors
    if (beresp.status >= 400) {
        set beresp.ttl = 0s;
    }
}

# ============================================================
# Deliver response
# ============================================================
sub vcl_deliver {
    # Add cache status header
    if (obj.hits > 0) {
        set resp.http.X-Cache = "HIT";
    } else {
        set resp.http.X-Cache = "MISS";
    }

    # Add HOPE AI headers
    set resp.http.X-HOPE-AI = "cached";
    set resp.http.X-CGT = "Clean Genuine Technologies";
}
