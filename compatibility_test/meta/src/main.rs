//! `meta_test program FILE services/<name>`: Rust finds the metadata in a program that Blood built, unpacks it,
//! and gets the same files and the same hash as when it packs that folder itself.
//!
//! `meta_test docs OSCHEMAS SERVICE FILE`: FILE is what `oschema docs` says; Rust makes the same documents, word for word.
//!
//! `meta_test ids SERVICE FILE`: the id of each method in FILE, as Rust makes it. For the list in `cases/cases_tests.blood`.
use herolib_oschema::{intent, oschema};
use herolib_rpc::meta;
use serde_json::Value;
use std::path::Path;

fn program(file: &str, dir: &str) -> Result<String, String> {
    let bytes = std::fs::read(file).map_err(|e| format!("{file}: {e}"))?;
    let found: Vec<_> = meta::find(&bytes).collect();
    let [one] = found.as_slice() else { return Err(format!("{file} has {} times metadata, and not once", found.len())) };
    let files = meta::unpack(one.packed, &one.hash).map_err(|e| e.to_string())?;
    let own = meta::read_dir(Path::new(dir)).map_err(|e| e.to_string())?;
    if files != own { return Err(format!("the files in {file} are not those of {dir}")); }
    if meta::hash(&own) != one.hash { return Err("Rust gives another hash".into()); }
    Ok(format!("{} files in {file}, the same as Rust packs", files.len()))
}

fn docs(root: &str, service: &str, file: &str) -> Result<String, String> {
    let text = std::fs::read_to_string(file).map_err(|e| format!("{file}: {e}"))?;
    let blood: serde_json::Map<String, Value> = serde_json::from_str(&text).map_err(|e| format!("{file}: {e}"))?;
    let intents = intent::load_root(Path::new(root)).map_err(|e| e.to_string())?;
    let domains = oschema::domain::resolve_domains(Path::new(root)).map_err(|e| e.to_string())?;
    if domains.len() != blood.len() { return Err(format!("{} domains, and Blood has {}", domains.len(), blood.len())); }
    let mut methods = 0;
    for d in &domains {
        let mut doc = d.source.parse().map_err(|e| e.to_string())?.try_to_openrpc()?;
        if let Some(i) = intents.domains.get(&d.name).filter(|i| i.module == service) {
            intent::inject_into_spec(&mut doc, i, &intent::domain_hash(&d.source.dir).map_err(|e| e.to_string())?);
        }
        methods += doc["methods"].as_array().map_or(0, Vec::len);
        let mine = blood.get(&d.name).ok_or(format!("Blood has no domain {}", d.name))?;
        if let Some(what) = other("", &doc, mine) { return Err(format!("{}{what}", d.name)); }
    }
    Ok(format!("{} domains and {methods} methods of {root}, the same as Rust writes", domains.len()))
}

/// The first place where two values differ.
fn other(at: &str, a: &Value, b: &Value) -> Option<String> {
    match (a, b) {
        (Value::Object(x), Value::Object(y)) => {
            if let Some(k) = x.keys().find(|k| !y.contains_key(*k)) { return Some(format!("{at}/{k}: not in Blood")); }
            if let Some(k) = y.keys().find(|k| !x.contains_key(*k)) { return Some(format!("{at}/{k}: only in Blood")); }
            x.iter().find_map(|(k, v)| other(&format!("{at}/{k}"), v, &y[k]))
        }
        (Value::Array(x), Value::Array(y)) if x.len() == y.len() => x.iter().zip(y).enumerate().find_map(|(i, (v, w))| other(&format!("{at}/{i}"), v, w)),
        _ if a == b => None,
        _ => Some(format!("{at}: Rust {a}, Blood {b}")),
    }
}

/// The id of each method, as Rust makes it from the documents in FILE.
fn ids(service: &str, file: &str) -> Result<String, String> {
    let json = std::fs::read(file).map_err(|e| format!("{file}: {e}"))?;
    let api = herolib_rpc::ServiceApi::from_meta(service, &json).map_err(|e| e.to_string())?;
    for m in api.methods() {
        println!("{} {}", api.full_name(m), m.id.as_ref().iter().map(|b| format!("{b:02x}")).collect::<String>());
    }
    Ok(format!("{} methods", api.methods().len()))
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let args: Vec<&str> = args.iter().map(String::as_str).collect();
    let said = match args.as_slice() {
        ["program", file, dir] => program(file, dir),
        ["docs", root, service, file] => docs(root, service, file),
        ["ids", service, file] => ids(service, file),
        _ => Err("meta_test program FILE services/<name> | meta_test docs OSCHEMAS SERVICE FILE | meta_test ids SERVICE FILE".into()),
    };
    match said {
        Ok(what) => println!("ok: {what}"),
        Err(what) => { eprintln!("WRONG: {what}"); std::process::exit(1) }
    }
}
