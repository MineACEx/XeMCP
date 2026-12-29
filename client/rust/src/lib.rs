pub fn normalize_device_name(value: &str) -> String {
    let mut out = String::with_capacity(value.len() + 8);
    for ch in value.chars() {
        let c = ch.to_ascii_lowercase();
        if c.is_ascii_alphanumeric() {
            out.push(c);
        } else if c == '+' {
            if !out.ends_with(' ') {
                out.push(' ');
            }
            out.push_str("plus");
        } else if !out.ends_with(' ') {
            out.push(' ');
        }
    }
    out.trim().to_string()
}

pub fn device_candidates(maker: &str, model: &str, market: &str) -> Vec<String> {
    let mut raw: Vec<String> = Vec::new();
    let mut add = |s: String| {
        let t = s.trim().to_string();
        if !t.is_empty() && !raw.contains(&t) {
            raw.push(t);
        }
    };
    add(market.to_string());
    if !maker.trim().is_empty() && !market.trim().is_empty() {
        add(format!("{} {}", maker.trim(), market.trim()));
    }
    if !maker.trim().is_empty() && !model.trim().is_empty() {
        add(format!("{} {}", maker.trim(), model.trim()));
    }
    add(model.to_string());
    let mut out: Vec<String> = Vec::new();
    for s in raw {
        let n = normalize_device_name(&s);
        if !n.is_empty() && !out.contains(&n) {
            out.push(n);
        }
    }
    out
}


#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn aliases() {
        assert_eq!(device_candidates("REDMI", "K90", "K90"), ["k90", "redmi k90"]);
        assert_eq!(normalize_device_name(" Phone-X+ "), "phone x plus");
        assert!(device_candidates("", "", "").is_empty());
    }
}
