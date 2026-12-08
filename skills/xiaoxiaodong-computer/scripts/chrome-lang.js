// osascript -l JavaScript chrome-lang.js profiles <Local State>
// osascript -l JavaScript chrome-lang.js read  <Preferences>
// osascript -l JavaScript chrome-lang.js write <Preferences> <fallback language, e.g. zh-CN>
// Puts English first in a Chromium profile's languages, keeping the others after it. Chrome keeps the user's list in
// intl.selected_languages and rebuilds intl.accept_languages from it at startup, so both are set. Only those strings
// change; the rest of the file is left byte for byte. The browser must be closed.
ObjC.import("Foundation");

function load(path) {
  const s = $.NSString.stringWithContentsOfFileEncodingError(path, $.NSUTF8StringEncoding, null);
  if (s.isNil()) throw new Error("cannot read " + path);
  return s.js;
}

function intl(text, key) {
  const o = JSON.parse(text).intl;
  return o && typeof o[key] === "string" ? o[key] : "";
}

function put(text, key, want) {
  const set = new RegExp('("intl"\\s*:\\s*\\{[^{}]*?"' + key + '"\\s*:\\s*")[^"]*"');
  if (set.test(text)) return text.replace(set, (_, head) => head + want + '"');
  if (/"intl"\s*:\s*\{\s*\}/.test(text)) return text.replace(/"intl"\s*:\s*\{\s*\}/, '"intl":{"' + key + '":"' + want + '"}');
  if (/"intl"\s*:\s*\{/.test(text)) return text.replace(/("intl"\s*:\s*\{)/, '$1"' + key + '":"' + want + '",');
  return text.replace(/^\s*\{/, '{"intl":{"' + key + '":"' + want + '"},');
}

// "Local State" -> one line per profile: folder, tab, the name the user sees, tab, "last" for the last used one.
function profiles(path) {
  const p = JSON.parse(load(path)).profile || {};
  const cache = p.info_cache || {};
  return Object.keys(cache).map((dir) => [dir, cache[dir].name || dir, dir === p.last_used ? "last" : ""].join("\t")).join("\n");
}

function run(argv) {
  const [cmd, path, fallback] = argv;
  if (cmd === "profiles") return profiles(path);
  const text = load(path);
  const now = intl(text, "selected_languages") || intl(text, "accept_languages");
  if (cmd === "read") return now;

  const rest = (now || fallback || "").split(",").map((x) => x.trim()).filter((x) => x && !/^en(-|$)/i.test(x));
  const want = ["en-US", "en", ...rest].join(",");
  let out = put(text, "selected_languages", want);
  if (intl(text, "accept_languages")) out = put(out, "accept_languages", want);
  if (intl(out, "selected_languages") !== want) throw new Error("could not edit " + path + "; left unchanged");
  if (!$(out).writeToFileAtomicallyEncodingError(path, true, $.NSUTF8StringEncoding, null)) throw new Error("cannot write " + path);
  return want;
}
