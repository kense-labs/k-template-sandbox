namespace template_sandbox;

import std;
import .internal.template_sandbox_core;

struct SandboxPolicy {
    max_steps: i64 = 64,
    max_bytes: i64 = 128,
}

struct SandboxOut {
    text:       u8[..128] = "",
    steps_used: i64       = 0,
}

fn sandbox_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unclosed_tag"; }
    if rc == 2 { return "blocked_identifier"; }
    return "sandbox_budget_exceeded";
}

fn render_limited(tpl: const u8[:], safe_val: const u8[:], pol: SandboxPolicy&, out: SandboxOut&) -> i64 {
    out = SandboxOut { .. };
    var buf:   u8[>..] = [];
    var steps: i64     = 0;
    var p:     i64     = 0;

    while p < tpl.len {
        steps += 1;
        if steps > pol.max_steps {
            return 3;
        }
        if starts_with(template_sandbox_core::_k_sub(tpl[..], p, tpl.len), "{{") {
            let rel = find(template_sandbox_core::_k_sub(tpl[..], p + 2, tpl.len), "}}");
            if rel <= 0 { return 1; }
            let ident = trim(template_sandbox_core::_k_sub(tpl[..], p + 2, p + 2 + rel));
            p = p + 4 + rel;
            if template_sandbox_core::is_blocked_ident(ident) {
                return 2;
            }
            buf.append(safe_val);
        } else {
            buf.push(tpl[p]);
            p += 1;
        }
        if buf.len > pol.max_bytes || buf.len > 128 {
            return 3;
        }
    }
    out = SandboxOut { text: buf[..], steps_used: steps };
    return 0;
}
