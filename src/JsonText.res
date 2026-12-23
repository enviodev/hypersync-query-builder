// A JSON string with light syntax colours. The text itself is unchanged.
let tokenize: string => array<(string, string)> = %raw(`(json) => {
  const re = /("(?:\\.|[^"\\])*")(?=\s*:)|("(?:\\.|[^"\\])*")|(-?\d+(?:\.\d+)?|true|false|null)/g;
  const out = [];
  let last = 0;
  for (const m of json.matchAll(re)) {
    if (m.index > last) out.push(["text-slate-500", json.slice(last, m.index)]);
    out.push([m[1] ? "text-slate-900" : m[2] ? "text-amber-700" : "text-[#c9b0f2]", m[0]]);
    last = m.index + m[0].length;
  }
  if (last < json.length) out.push(["text-slate-500", json.slice(last)]);
  return out;
}`)

@react.component
let make = (~json: string) =>
  tokenize(json)
  ->Array.mapWithIndex(((className, text), i) =>
    <span key={Int.toString(i)} className> {text->React.string} </span>
  )
  ->React.array
