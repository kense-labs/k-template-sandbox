import std;
import template_sandbox from "..";

fn main() {
    let pol = template_sandbox::SandboxPolicy { max_steps: 32, max_bytes: 32 };
    var out = template_sandbox::SandboxOut { .. };
    assert(template_sandbox::render_limited("Hello {{user}}!", "Roy", pol, out) == 0);
    assert(out.text[..] == "Hello Roy!");

    // Blocked identifier rejected
    let rc_b = template_sandbox::render_limited("{{__proto__}}", "x", pol, out);
    assert(rc_b == 2 && template_sandbox::sandbox_diagnostic(rc_b) == "blocked_identifier" && out.text[..] == "");

    // Byte budget exceeded
    let tight = template_sandbox::SandboxPolicy { max_steps: 32, max_bytes: 4 };
    assert(template_sandbox::render_limited("Hello {{user}}", "World", tight, out) == 3);

    // Step budget exceeded & diagnostic
    let low_steps = template_sandbox::SandboxPolicy { max_steps: 2, max_bytes: 32 };
    let rc_s = template_sandbox::render_limited("abcdef", "x", low_steps, out);
    assert(rc_s == 3 && template_sandbox::sandbox_diagnostic(rc_s) == "sandbox_budget_exceeded");
    print("E2E OK");
}
