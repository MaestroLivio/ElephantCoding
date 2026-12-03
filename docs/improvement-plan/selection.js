"use strict";

const backlog = window.improvementBacklog;
const items = backlog.items;
const byId = new Map(items.map(item => [item.id, item]));
const categories = [...new Set(items.map(item => item.category))];
const requested = new Set();
const cards = new Map();
const groups = new Map();
const $ = id => document.getElementById(id);
let selected = new Set();
let conflicts = [];

function node(tag, text, className) {
  const element = document.createElement(tag);
  if (text) element.textContent = text;
  if (className) element.className = className;
  return element;
}

function requiredBy(id) {
  return items.filter(item => selected.has(item.id) && item.dependencies.includes(id));
}

function resolveDependencies() {
  selected = new Set(requested);
  const pending = [...requested];
  for (const id of pending) {
    for (const dependency of byId.get(id).dependencies) {
      if (!selected.has(dependency)) {
        selected.add(dependency);
        pending.push(dependency);
      }
    }
  }
  const pairs = new Set();
  for (const id of selected) {
    for (const incompatible of byId.get(id).incompatibilities) {
      if (selected.has(incompatible)) pairs.add([id, incompatible].sort().join(" / "));
    }
  }
  conflicts = [...pairs];
}

function updateSelection() {
  resolveDependencies();
  for (const item of items) {
    const { checkbox, status } = cards.get(item.id);
    checkbox.checked = selected.has(item.id);
    const parents = requiredBy(item.id);
    checkbox.disabled = !!parents.length && !requested.has(item.id);
    status.textContent = parents.length
      ? `Necessario per: ${parents.map(parent => parent.id).join(", ")}.`
      : "";
  }
  for (const { checkbox, visibleItems } of groups.values()) {
    const checked = visibleItems.filter(item => selected.has(item.id)).length;
    checkbox.disabled = visibleItems.length === 0;
    checkbox.checked = checked > 0 && checked === visibleItems.length;
    checkbox.indeterminate = checked > 0 && checked < visibleItems.length;
  }
  const implicit = [...selected].filter(id => !requested.has(id));
  const chosen = items.filter(item => selected.has(item.id));
  const missing = items.filter(item => item.priority === "P0" && !selected.has(item.id));
  const optional = new Set(chosen.flatMap(item => item.recommended_dependencies).filter(id => !selected.has(id)));
  const totals = [0, 0];
  for (const item of chosen) {
    totals[0] += item.effort_days[0];
    totals[1] += item.effort_days[1];
  }
  $("counts").textContent = `${chosen.length} di ${items.length} miglioramenti (${implicit.length} inclusi per dipendenza). Stima: ${totals[0]}–${totals[1]} giornate-persona.`;
  $("warning").textContent = conflicts.length
    ? `Scelta incompatibile: ${conflicts.join("; ")}. Deseleziona una delle alternative.`
    : missing.length ? `P0 esclusi: ${missing.map(item => item.id).join(", ")}.` : "Tutti i P0 sono inclusi nella selezione.";
  $("suggested").textContent = optional.size ? `Consigliati ma non aggiunti: ${[...optional].join(", ")}.` : "";
  $("benefits").hidden = !chosen.length;
  $("benefit-list").replaceChildren(...chosen.map(item => {
    const parents = implicit.includes(item.id) ? requiredBy(item.id).map(parent => parent.id) : [];
    const dependency = parents.length ? ` Incluso perché richiesto da ${parents.join(", ")}.` : "";
    return node("li", `${item.id}: ${item.benefit}${dependency}`);
  }));
  $("confirm").disabled = chosen.length === 0 || conflicts.length > 0;
  $("prepared").hidden = true;
}

function filter() {
  const search = $("query").value.trim().toLocaleLowerCase("it");
  const sorters = {
    priority: (a, b) => a.priority.localeCompare(b.priority) || b.impact - a.impact,
    impact: (a, b) => b.impact - a.impact,
    complexity: (a, b) => a.complexity - b.complexity,
    title: (a, b) => a.title.localeCompare(b.title, "it")
  };
  let visible = 0;
  for (const [category, group] of groups) {
    const ordered = items.filter(item => item.category === category).sort(sorters[$("sort").value]);
    group.visibleItems = ordered.filter(item => {
      const words = [item.id, item.title, item.problem, item.benefit].join(" ").toLocaleLowerCase("it");
      return words.includes(search) && ["priority", "impact", "complexity"].every(key => !$(key).value || $(key).value === String(item[key]));
    });
    visible += group.visibleItems.length;
    group.wrapper.hidden = group.visibleItems.length === 0;
    for (const item of ordered) {
      const { card } = cards.get(item.id);
      card.hidden = !group.visibleItems.includes(item);
      group.wrapper.append(card);
    }
    group.checkboxLabel.textContent = `Seleziona tutti i ${group.visibleItems.length} risultati visibili`;
  }
  $("none").hidden = visible > 0;
  updateSelection();
}

function makeCard(item) {
  const card = node("article");
  const label = node("label");
  const checkbox = node("input");
  checkbox.type = "checkbox";
  checkbox.setAttribute("aria-describedby", `${item.id}-meta ${item.id}-required`);
  label.append(checkbox, node("span", `${item.id} — ${item.title}`));
  const meta = node("p", "", "meta");
  meta.id = `${item.id}-meta`;
  meta.append(node("span", item.priority, "badge"), ` · Impatto ${item.impact}/5 · Complessità ${item.complexity}/5 · ${item.effort_days.join("–")} gg${item.quick_win ? " · Quick win" : ""}`);
  const status = node("p", "", "meta");
  status.id = `${item.id}-required`;
  const details = node("details");
  details.append(
    node("summary", "Problema, soluzione e verifica"),
    node("p", item.problem),
    node("p", item.solution),
    node("p", `Verifica: ${item.acceptance}`),
    node("p", `Obbligatori: ${item.dependencies.join(", ") || "nessuno"}. Consigliati: ${item.recommended_dependencies.join(", ") || "nessuno"}.`)
  );
  card.append(label, meta, node("p", item.benefit), details, status);
  checkbox.addEventListener("change", () => {
    if (checkbox.checked) requested.add(item.id);
    else requested.delete(item.id);
    updateSelection();
  });
  cards.set(item.id, { card, checkbox, status });
}

function summaryData() {
  return {
    schema: 1,
    product: backlog.product,
    baseline_commit: backlog.baseline_commit,
    requested: items.filter(item => requested.has(item.id)).map(item => item.id),
    resolved: items.filter(item => selected.has(item.id)).map(item => item.id),
    missing_p0: items.filter(item => item.priority === "P0" && !selected.has(item.id)).map(item => item.id),
    confirmation: $("confirm").textContent
  };
}

for (const category of categories) {
  const wrapper = node("section");
  const label = node("label", "", "group-label");
  const checkbox = node("input");
  const checkboxLabel = node("span");
  checkbox.type = "checkbox";
  label.append(checkbox, checkboxLabel);
  wrapper.append(node("h2", category), label);
  $("groups").append(wrapper);
  const group = { wrapper, checkbox, checkboxLabel, visibleItems: [] };
  groups.set(category, group);
  checkbox.addEventListener("change", () => {
    for (const item of group.visibleItems) {
      if (checkbox.checked) requested.add(item.id);
      else requested.delete(item.id);
    }
    updateSelection();
  });
}
items.forEach(makeCard);
for (const [key, values] of Object.entries({ priority: ["P0", "P1", "P2", "P3"], impact: [1, 2, 3, 4, 5], complexity: [1, 2, 3, 4, 5] })) {
  for (const value of values) $(key).add(new Option(String(value), String(value)));
  $(key).addEventListener("change", filter);
}
$("query").addEventListener("input", filter);
$("sort").addEventListener("change", filter);
for (const button of document.querySelectorAll("[data-preset]")) {
  button.addEventListener("click", () => {
    const preset = button.dataset.preset;
    requested.clear();
    for (const item of items) {
      if (preset === "all" || item[preset] === true || (preset === "essential" && ["P0", "P1"].includes(item.priority))) requested.add(item.id);
    }
    updateSelection();
  });
}
$("confirm").addEventListener("click", () => {
  const data = summaryData();
  const implicit = data.resolved.filter(id => !requested.has(id));
  $("message").value = [
    data.confirmation,
    `Proposte richieste: ${data.requested.join(", ")}.`,
    `Dipendenze obbligatorie aggiunte: ${implicit.join(", ") || "nessuna"}.`,
    `P0 esclusi: ${data.missing_p0.join(", ") || "nessuno"}.`
  ].join("\n");
  $("prepared").hidden = false;
  $("copy-status").textContent = "";
  $("message").focus();
});
$("copy").addEventListener("click", async () => {
  try {
    await navigator.clipboard.writeText($("message").value);
    $("copy-status").textContent = "Conferma copiata.";
  } catch {
    $("message").focus();
    $("message").select();
    $("copy-status").textContent = "Il browser non consente la copia automatica. Il testo è selezionato: copialo con la tastiera.";
  }
});
$("download").addEventListener("click", () => {
  const url = URL.createObjectURL(new Blob([JSON.stringify(summaryData(), null, 2) + "\n"], { type: "application/json" }));
  const link = node("a");
  link.href = url;
  link.download = "elephantcoding-selezione.json";
  link.click();
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
});
filter();
