---
layout: null
---
// The texts of the scripts in the language of the page, from _data/lang.
const all = { {% for code in site.languages %}{% assign l = site.data.lang[code] %}{% if l %}
  {{ l.tag | jsonify }}: { search_docs: {{ l.search_docs | jsonify }}, home: {{ l.home.close | jsonify }}, ...{{ l.js | jsonify }} },{% endif %}{% endfor %}
}
export const tag = document.documentElement.lang, words = all[tag]
// "{n} days" and { n: 3 } make "3 days".
export const fill = (text, values) => text.replace(/\{(\w+)\}/g, (_, k) => values[k])
