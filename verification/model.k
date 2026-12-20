import std;
import template_sandbox from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for id_i in 4 {
        for max_b in 2 {
            for max_s in 2 {
                for closed in 2 {
                    let ident = if id_i == 0 { "name" } else if id_i == 1 { "env" } else if id_i == 2 { "exec" } else { "__class__" };
                    var tpl = str("A{{");
                    tpl.append(ident);
                    if closed == 1 { tpl.append("}}B"); }
                    let pol = template_sandbox::SandboxPolicy {
                        max_steps: if max_s == 1 { 16 } else { 2 },
                        max_bytes: if max_b == 1 { 16 } else { 3 },
                    };
                    // Output is "AokB" (4 bytes), steps = 3 ('A', tag, 'B')
                    let expected = id_i == 0 && closed == 1 && max_b == 1 && max_s == 1;
                    var out = template_sandbox::SandboxOut { .. };
                    let rc = template_sandbox::render_limited(tpl[..], "ok", pol, out);
                    let actual = rc == 0;
                    let post = if expected {
                        out.text[..] == "AokB" && out.steps_used == 3
                    } else {
                        out.steps_used == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
